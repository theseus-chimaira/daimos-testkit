#!/bin/sh
# Real archive and native DAIMOS console tests for the bounded formatter.
# Every va_list stays within the compiler which constructed it.
set -eu
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-float-libc-v107.XXXXXXXX")
echo "Evidence: $work"
export PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
kcc=$PDP10_PREFIX/bin/kcc
das=$PDP10_PREFIX/bin/das
dlink=$PDP10_PREFIX/bin/dlink
libc=$DAIMOS_REPO/userland/libc
incs="-I$libc -I$PDP10_PREFIX/pdp10-dec-none/include"
for dir in core fs proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
incs="$incs -I$PDP10_PREFIX/include"
for compiler in kcc base pdp6; do
    if [ "$compiler" = kcc ]; then
        make -C "$libc" -j"${JOBS:-4}" build CC="$kcc" BUILD_ROOT="$work/lib-$compiler" PDP10_PREFIX="$PDP10_PREFIX" >"$work/lib-$compiler.log" 2>&1
        "$kcc" -Pgnu99 -O -x=pdp6 -m=gas -S "$base/daimos-float-libc-v107.c" -o "$work/client-$compiler.s"
    else
        make -C "$libc" -j"${JOBS:-4}" build CC="$gcc" CFLAGS="-std=gnu99 -Os -march=$compiler -mtune=pdp6 -fno-builtin" CPPFLAGS="$incs" BUILD_ROOT="$work/lib-$compiler" PDP10_PREFIX="$PDP10_PREFIX" >"$work/lib-$compiler.log" 2>&1
        "$gcc" -std=c99 -ffreestanding -fno-builtin -march="$compiler" -O2 -S "$base/daimos-float-libc-v107.c" -o "$work/client-$compiler.s"
    fi
    "$das" -F -C -O "$work/client-$compiler.dobj" "$work/client-$compiler.s"
done
"$das" -F -C -O "$work/crt-v107.dobj" "$libc/crt0.s"
"$das" -F -C -O "$work/startup-v107.dobj" "$libc/gcc_startup.s"
"$das" -F -C -O "$work/syscall-v107.dobj" "$libc/syscall.s"
extras=
probes=$work/probes.txt
: > "$probes"
count=0
for caller in kcc base pdp6; do
    for library in kcc base pdp6; do
        # When either compilation unit is explicitly PDP6, use its runtime.
        arch=base
        if [ "$caller" = pdp6 ] || [ "$library" = pdp6 ]; then arch=pdp6; fi
        libgcc=$("$gcc" -march="$arch" -print-libgcc-file-name)
        id=F107$count
        count=$((count+1))
        "$dlink" --daimos-uuo-relax -b 020 -o "$work/$id.dxr" -M "$work/$id.map" \
            "$work/crt-v107.dobj" "$work/startup-v107.dobj" "$work/client-$caller.dobj" \
            "$work/lib-$library/libc/libc.a" "$libgcc"
        for sym in sprintf vsprintf printf vprintf __daimos_fround0_v33; do grep -q "^$sym[[:space:]]" "$work/$id.map"; done
        if [ "$caller" != kcc ]; then
            for sym in __muldf3 __adddf3 __divdf3 __subdf3; do
                grep -q "^$sym[[:space:]]" "$work/$id.map"
            done
        fi
        printf '%s %s %s\n' "$caller" "$library" "$libgcc" >> "$work/libgcc-v107.trace"
        extras="$extras -f /CONFIG/$id:$work/$id.dxr:555:dxr"
        printf 'probe %s-%s\ncommand /CONFIG/%s; ECHO STATUS:$?\ncontains FLOAT-V107: -2 OK 5\ncontains STATUS:0\nend\n' "$caller" "$library" "$id" >> "$probes"
    done
done
# The separate GCC console adapter remains the v2 integer interface.
stdio=$PDP10_PREFIX/lib/gcc-lib/pdp10-dec-none/3.2/freestanding
for arch in base pdp6; do
    id=C107$arch
    "$gcc" -std=c99 -ffreestanding -fno-builtin -march="$arch" -O2 -I "$PDP10_PREFIX/pdp10-dec-none/include" -c "$base/daimos-gcc-stdio-console-guest-v1.c" -o "$work/$id.dobj"
    libgcc=$("$gcc" -march="$arch" -print-libgcc-file-name)
    "$dlink" --daimos-uuo-relax -b 020 -o "$work/$id.dxr" -M "$work/$id.map" "$work/crt-v107.dobj" "$work/startup-v107.dobj" "$work/$id.dobj" "$stdio/libp10stdio-daimos-v1.a" "$stdio/libp10stdio-v2.a" "$work/syscall-v107.dobj" "$libgcc"
    for sym in printf vprintf puts putchar sprintf __p10stdio_vformat_v2; do grep -q "^$sym[[:space:]]" "$work/$id.map"; done
    # D6FS SIXBIT names are uppercase.
    name=$(printf '%s' "$id" | tr '[:lower:]' '[:upper:]')
    extras="$extras -f /CONFIG/$name:$work/$id.dxr:555:dxr"
    printf 'probe console-%s\ncommand /CONFIG/%s; ECHO STATUS:$?\ncontains GCC-DAIMOS-STDIO-V1-PASS\ncontains STATUS:0\nend\n' "$arch" "$name" >> "$probes"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -o "$work/pty-v107" "$base/../../tools/pty-run-v1.c"
make -C "$DAIMOS_REPO/system/boot/pdp6" -j"${JOBS:-4}" image \
    BUILD="$work/boot-v107" PDP10_PREFIX="$PDP10_PREFIX" \
    DAS_REPO="${DAS_REPO:-$DAIMOS_REPO/../das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" \
    KCC_REPO="${KCC_REPO:-$DAIMOS_REPO/../kcc}" SIMH_CPU_KWORDS=256 \
    SIMH_DCS0_PORT="$((23000+$$%7000))" SIMH_GE0_PORT="$((43000+$$%7000))" \
    D6FS_EXTRA_ARGS="$extras" >"$work/boot-build.log" 2>&1 || { tail -40 "$work/boot-build.log" >&2; exit 1; }
# Default to SDL's headless drivers for automated guest tests. A caller
# can explicitly select another driver. The guest hardware is unchanged.
SDL_VIDEODRIVER=${SDL_VIDEODRIVER:-dummy} SDL_AUDIODRIVER=${SDL_AUDIODRIVER:-dummy} \
"$base/../../tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" \
    --dofile "$work/boot-v107/boot.ini" --pty-run "$work/pty-v107" --login ROOT \
    --boot-timeout 120 --timeout 30 --probes "$probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md" --isolate-media
