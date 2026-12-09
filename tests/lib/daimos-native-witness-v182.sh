# Shared native guest-witness compilation; source this in a private test runner.
# Callers supply DAIMOS_REPO, PDP10_PREFIX and a fresh output directory.
# The production startup ABI differs between GCC and KCC.
record_witness_init_v182()
{
    witness_dir=$1
    witness_incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
    for witness_sub in boot core drivers fs mm modules proc storage; do
        witness_incs="$witness_incs -I$DAIMOS_REPO/system/kernel/$witness_sub"
    done
    case "$2" in
        kcc) witness_cc=$PDP10_PREFIX/bin/kcc; witness_flags='-Pgnu99 -O -x=pdp6 -m=gas'; witness_startup=; witness_lib=;;
        gcc) witness_cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc; witness_flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; witness_startup=gcc_startup; witness_lib=$("$witness_cc" -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name);;
        *) return 2;;
    esac
    for witness_part in crt0 syscall $witness_startup; do
        das -C -F -O "$witness_dir/$witness_part.dobj" "$DAIMOS_REPO/userland/libc/$witness_part.s"
    done
    "$witness_cc" $witness_flags $witness_incs -S "$DAIMOS_REPO/userland/libc/u.c" -o "$witness_dir/u.s"
    das -C -F -O "$witness_dir/u.dobj" "$witness_dir/u.s"
    das -C -F -O "$witness_dir/uint-s6.dobj" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s"
    das -C -F -O "$witness_dir/s6_uint.dobj" "$DAIMOS_REPO/userland/libc/s6_uint-v1.s"
}
record_witness_link_v182()
{
    witness_src=$1; witness_tag=$2
    "$witness_cc" $witness_flags $witness_incs -S "$witness_src" -o "$witness_dir/$witness_tag.s"
    das -C -F -O "$witness_dir/$witness_tag.dobj" "$witness_dir/$witness_tag.s"
    set -- "$witness_dir/crt0.dobj" "$witness_dir/syscall.dobj" "$witness_dir/u.dobj" "$witness_dir/uint-s6.dobj" "$witness_dir/s6_uint.dobj"
    if [ -n "$witness_startup" ]; then set -- "$@" "$witness_dir/$witness_startup.dobj"; fi
    dlink -b 020 -o "$witness_dir/$witness_tag.dxr" -M "$witness_dir/$witness_tag.map" "$@" "$witness_dir/$witness_tag.dobj" $witness_lib
    dxrcheck "$witness_dir/$witness_tag.dxr"
}
