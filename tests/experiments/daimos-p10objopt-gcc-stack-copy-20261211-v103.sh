#!/bin/sh
# Use matched private compilers with the existing DAIMOS native runner.
# No install and no modification to the frozen V363 source tree.
set -eu
: "${PDP10_PREFIX:?}" "${V103_WORK:?}" "${V103_FROZEN:?}" "${V103_RESEARCH:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
driver=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
for tag in "$@"; do
 case "$tag" in baseline|candidate) ;; *) exit 2;; esac
 ccdir=$V103_WORK/$tag
 out=$V103_WORK/results-$tag
 mkdir "$out"
 test "$("$driver" -B"$ccdir/" -print-prog-name=cc1)" = "$ccdir/cc1"
 # Wrapper preserves the normal installed libgcc selection.
 cat > "$out/gcc-v103" <<WRAPPER
#!/bin/sh
exec "$driver" -B"$ccdir/" "\$@"
WRAPPER
 chmod +x "$out/gcc-v103"
 for cpu in pdp6 ka10; do
  "$out/gcc-v103" -std=gnu99 -Os -march="$cpu" -mcpu="$cpu" -S "$base/daimos-p10objopt-gcc-stack-copy-20261211-v103.c" -o "$out/fixture-$cpu.s"
  p10run --machine "$cpu" --mode deposit --exec-mode go --step-limit 2000000 --timeout 45 --workdir "$out/fixture-$cpu" --name "p10objopt-v103-$tag-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$out/fixture-$cpu.s"
 done
 # Extended-mode compile control only: no extended-mode runtime claim.
 "$out/gcc-v103" -std=gnu99 -Os -march=kl10 -mextended -S "$base/daimos-p10objopt-gcc-stack-copy-20261211-v103.c" -o "$out/fixture-kl10-extended.s"
 build=$out/build
 targets=
 for name in dsh make darc dlink objdump; do
  targets="$targets $build/userland/$name.dxr"
 done
 make -j2 -C "$V103_FROZEN/userland" BUILD_ROOT="$build" COMPILER=gcc DSH_PROFILE=minimal PDP10_GCC="$out/gcc-v103" $targets > "$out/build.log" 2>&1
 for name in dsh make darc dlink objdump; do
  dxrcheck "$build/userland/$name.dxr"
 done
done
