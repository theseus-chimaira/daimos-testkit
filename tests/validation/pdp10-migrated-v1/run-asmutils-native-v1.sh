#!/bin/sh
set -eu

fail()
{
    echo "run-asmutils-native-v1: $*" >&2
    exit 1
}

TEST_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PDP10_PREFIX=${PDP10_PREFIX:?set PDP10_PREFIX}
DAIMOS_REPO=${DAIMOS_REPO:?set DAIMOS_REPO}
DAS_ROOT=${DAS_ROOT:?set DAS_ROOT}
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR

tag=asmutils-native-v1
work=$TMPDIR/$tag-$$
build=$work/build
user=$work/user
enc=$work/s6
script=$work/TEST.DSH
script_s6=$work/TEST.DSH.s6rec
text=$work/TEXT.S6
text_s6=$work/TEXT.S6.s6rec
extra=$work/extra.args
out=$work/simh.out
mkdir -p "$user" "$enc"
echo "Native tools guest evidence: $work"

kcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
das=$DAS_ROOT/das
dlink=$PDP10_PREFIX/bin/dlink
simh=$PDP10_PREFIX/bin/pdp6
s6text=$DAS_ROOT/s6text

for tool in "$kcc" "$das" "$dlink" "$simh" "$s6text"; do
    [ -x "$tool" ] || fail "missing tool: $tool"
done

incs="-I$DAIMOS_REPO/system/kernel/boot -I$DAIMOS_REPO/system/kernel/core -I$DAIMOS_REPO/system/kernel/drivers -I$DAIMOS_REPO/system/kernel/fs -I$DAIMOS_REPO/system/kernel/mm -I$DAIMOS_REPO/system/kernel/modules -I$DAIMOS_REPO/system/kernel/proc -I$DAIMOS_REPO/system/kernel/storage -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
"$kcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 ${ASMUTILS_CPPFLAGS:-} $incs -S \
    "$TEST_ROOT/asmutils-native-run-v1.c" -o "$user/init.s"
"$das" -F -C -O "$user/init.dobj" "$user/init.s"
"$das" -F -C -O "$user/crt0.dobj" "$DAIMOS_REPO/userland/libc/crt0.s"
"$das" -F -C -O "$user/syscall.dobj" "$DAIMOS_REPO/userland/libc/syscall.s"
"$das" -F -C -O "$user/syscall_helpers.dobj" \
    "$DAIMOS_REPO/userland/libc/syscall_helpers.s"
"$das" -F -C -O "$user/gcc_startup.dobj" "$DAIMOS_REPO/userland/libc/gcc_startup.s"
libgcc=$("$kcc" -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
"$dlink" --daimos-uuo-relax -b 020 -o "$user/init.dxr" -M "$user/init.map" \
    "$user/crt0.dobj" "$user/syscall.dobj" "$user/syscall_helpers.dobj" \
    "$user/gcc_startup.dobj" "$user/init.dobj" "$libgcc"

printf 'CD /TEMP/ASMUTILS OR EXIT 2\n' > "$script"
cat >> "$script" <<'EOF'
/SYSTEM/EXEC/ECHO TEST 1
/SYSTEM/EXEC/TRUE OR EXIT 40
/SYSTEM/EXEC/ECHO TEST 2
/SYSTEM/EXEC/FALSE AND EXIT 41
/SYSTEM/EXEC/ECHO TEST 3
/SYSTEM/EXEC/PRIME 7 OR EXIT 42
/SYSTEM/EXEC/ECHO TEST 4
/SYSTEM/EXEC/PRIME 8 AND EXIT 43
/SYSTEM/EXEC/ECHO TEST 5
/SYSTEM/EXEC/SLEEP 0 OR EXIT 44
/SYSTEM/EXEC/ECHO TEST 6
/SYSTEM/EXEC/TOUCH T OR EXIT 45
/SYSTEM/EXEC/ECHO TEST 7
/SYSTEM/EXEC/MV T T2 OR EXIT 46
/SYSTEM/EXEC/ECHO TEST 8
/SYSTEM/EXEC/RM T2 OR EXIT 47
/SYSTEM/EXEC/ECHO TEST 9
/SYSTEM/EXEC/MKDIR D OR EXIT 48
/SYSTEM/EXEC/ECHO TEST 10
/SYSTEM/EXEC/RMDIR D OR EXIT 49
/SYSTEM/EXEC/ECHO TEST 11
/SYSTEM/EXEC/DXRINFO /SYSTEM/EXEC/TRUE OR EXIT 50
/SYSTEM/EXEC/ECHO TEST 12
/SYSTEM/EXEC/DIS /SYSTEM/EXEC/TRUE > DIS.OUT OR EXIT 51
/SYSTEM/EXEC/ECHO TEST 13
/SYSTEM/EXEC/OD /SYSTEM/EXEC/TRUE > OD.OUT OR EXIT 52
/SYSTEM/EXEC/ECHO TEST 14
/SYSTEM/EXEC/SUM /SYSTEM/EXEC/TRUE > SUM.OUT OR EXIT 53
/SYSTEM/EXEC/ECHO TEST 15
/SYSTEM/EXEC/RAND 1 1 > RAND.OUT OR EXIT 54
/SYSTEM/EXEC/ECHO TEST 16
/SYSTEM/EXEC/FACTOR 12 > FACTOR.OUT OR EXIT 55
/SYSTEM/EXEC/ECHO TEST 17
/SYSTEM/EXEC/ARGS A B > ARGS.OUT OR EXIT 56
/SYSTEM/EXEC/ECHO TEST 18
/SYSTEM/EXEC/ECHO A B > ECHO.OUT OR EXIT 57
/SYSTEM/EXEC/ECHO TEST 19
/SYSTEM/EXEC/BENCH 10 > BENCH.OUT OR EXIT 58
/SYSTEM/EXEC/ECHO TEST 20
/SYSTEM/EXEC/REV < TEXT.S6 > REV.OUT OR EXIT 60
/SYSTEM/EXEC/ECHO TEST 21
/SYSTEM/EXEC/UNIQ < TEXT.S6 > UNIQ.OUT OR EXIT 61
/SYSTEM/EXEC/ECHO TEST 22
/SYSTEM/EXEC/SORT < TEXT.S6 > SORT.OUT OR EXIT 62
/SYSTEM/EXEC/ECHO TEST 23
/SYSTEM/EXEC/TR A B < TEXT.S6 > TR.OUT OR EXIT 63
/SYSTEM/EXEC/ECHO TEST 24
/SYSTEM/EXEC/SIX2ASCII < TEXT.S6 ! /SYSTEM/EXEC/ASCII2SIX > CONV.OUT OR EXIT 64
/SYSTEM/EXEC/CMP TEXT.S6 CONV.OUT OR EXIT 66
/SYSTEM/EXEC/ECHO TEST 25
/SYSTEM/EXEC/SIX2ASCII < TEXT.S6 ! /SYSTEM/EXEC/CRC > CRC.OUT OR EXIT 65
/SYSTEM/EXEC/CPUSPEED > CPUSPEED.OUT OR EXIT 67
/SYSTEM/EXEC/YES OK ! /SYSTEM/EXEC/HEAD -N 1 > YES.OUT OR EXIT 68
/SYSTEM/EXEC/ECHO OK > EXPECT.S6 OR EXIT 69
/SYSTEM/EXEC/CMP EXPECT.S6 YES.OUT OR EXIT 70
/SYSTEM/EXEC/ECHO 2 2 3 > EXPECT.S6 OR EXIT 71
/SYSTEM/EXEC/CMP EXPECT.S6 FACTOR.OUT OR EXIT 72
/SYSTEM/EXEC/ECHO 000000040716 > EXPECT.S6 OR EXIT 73
/SYSTEM/EXEC/CMP EXPECT.S6 RAND.OUT OR EXIT 74
/SYSTEM/EXEC/SLEEP 2185 AND EXIT 75
/SYSTEM/EXEC/FACTOR 262144 AND EXIT 76
EXIT 0
EOF

cat > "$text" <<'EOF'
BETA
ALPHA
ALPHA
EOF
"$s6text" --encode "$script" "$script_s6"
"$s6text" --encode "$text" "$text_s6"

: > "$extra"
printf '%s\n' '-D /TEMP/ASMUTILS:755' >> "$extra"
# Retain the source-copy/append storage prelude using a bounded S6REC fixture.
printf '%s\n' "-f /TEMP/ASMUTILS/ARGS.S:$text_s6:644:binwords" >> "$extra"
printf '%s\n' "-f /TEMP/ASMUTILS/TEST.DSH:$script_s6:644:binwords" >> "$extra"
printf '%s\n' "-f /TEMP/ASMUTILS/TEXT.S6:$text_s6:644:binwords" >> "$extra"

extra_args=$(tr '\n' ' ' < "$extra")
PATH="$PDP10_PREFIX/bin:$PATH" make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build/system/boot/pdp6" PDP10_PREFIX="$PDP10_PREFIX" \
    DAS="$PDP10_PREFIX/bin/das" DASFLAGS=-F DAS_REPO="$DAS_ROOT" \
    DSH_PROFILE="${DSH_PROFILE:-minimal}" \
    PROC_BOOT_USERS=1 D6FS_LOGSTORE_BLOCKS=010 D6FS_SWAP_TAIL_BLOCKS=010 \
    SYSTEM_INIT_DXR="$user/init.dxr" D6FS_EXTRA_ARGS="$extra_args" >/dev/null

boot=$build/system/boot/pdp6
set +e
(
    cd "$boot"
    TERM=dumb timeout -k 2s "${ASMUTILS_TIMEOUT:-600}s" stdbuf -o0 -e0 "$simh" boot.ini
) >"$out" 2>&1
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
    cat "$out" >&2
    fail "simulator failed: $rc"
fi
if ! tr -d '\r' < "$out" | grep -F 'ASMUTILS NATIVE PASS' >/dev/null; then
    cat "$out" >&2
    fail "native C utility contract failed"
fi
if tr -d '\r' < "$out" | grep -F 'ASMUTILS NATIVE FAIL' >/dev/null; then
    cat "$out" >&2
    fail "native assembler utility target reported failure"
fi

echo "native C utility runtime contract passed"
