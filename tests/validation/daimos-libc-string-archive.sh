#!/bin/sh
# Each string symbol must extract exactly its own archive member.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libc-string-archive.XXXXXX")
echo "String archive evidence: $w"
make -s -C "$DAIMOS_REPO/userland/libc" CC=kcc BUILD_ROOT="$w/build" build
q="$w/build/libc"
for name in strcpy strncpy strcat strncat strchr strrchr strcspn strtok; do
    sym=$name
    cat > "$w/$name-call.s" <<ASM
        .text
        .globl _start
        .extern $sym
        .entry _start
_start:
        pushj 17,$sym
        popj 17,
ASM
    das -F -C -O "$w/$name-call.dobj" "$w/$name-call.s"
    dlink -b 020 -o "$w/$name-direct.dxr" "$w/$name-call.dobj" "$q/$name.dobj"
    dlink -b 020 -M "$w/$name-archive.map" -o "$w/$name-archive.dxr" "$w/$name-call.dobj" "$q/libc.a"
    cmp "$w/$name-direct.dxr" "$w/$name-archive.dxr"
    echo "$sym: exact single member PASS"
done
