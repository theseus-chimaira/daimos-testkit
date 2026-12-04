#!/bin/sh
# Verify the split frontend's macro-only lookup preserves KPTB bytes
# and identifier diagnostics against the previous compiler sources.
set -eu
: "${KCC_BASELINE:?}"
: "${KCC_CANDIDATE:?}"
: "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-kcc-pp-symbol-v1.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
reg="$PDP10_TESTKIT/misc/kcc-regression"
sources=$(sed -n "s/^cpp_src='\(.*\)'/\1/p" "$reg/kcc-phase-byte-identity-20261006.sh")
test -n "$sources"
build()
{
    (cd "$1" && "${HOST_CC:-cc}" -std=c99 -funsigned-char -O2 \
        -DHOST_DAIMOS=1 -DHOST_UNIX=0 -DKCC_PHASE_CPP=1 \
        $sources "$reg/host-daimos-path-v1.c" -o "$2")
}
build "$KCC_BASELINE" "$work/old"
build "$KCC_CANDIDATE" "$work/new"
cd "$work"
cat > macros.c <<'SRC'
#define F(x) ((x)+1)
#define A B
#define B A
#define CAT(a,b) a##b
#define STR(a) #a
#define SELF(x) SELF(x)
#define X 3
int x=F(X), CAT(na,me)=A, f=F;
int SELF(7);
char *s=STR(F(X));
#undef X
int y=X;
#define X 9
int z=X;
#define \u03b1 4
int u=\u03b1;
#undef \u03b1
int \u03b1;
int __attribute__((unused)) q;
SRC
awk 'BEGIN { for (i=0;i<20000;i++) print "repeated_identifier + repeated_identifier;" }' > repeat.c
awk 'BEGIN { printf "int "; for(i=0;i<64;i++) printf "x"; print ";" }' > long.c
compare()
{
    name=$1
    shift
    for mode in old new; do
        rc=0
        "$work/$mode" -Pgnu99 -x=pdp6 -m=gas "$@" -o "$name.$mode.kpt" \
            "$name.c" > "$name.$mode.stdout" 2> "$name.$mode.stderr" || rc=$?
        printf '%s\n' "$rc" > "$name.$mode.status"
    done
    cmp "$name.old.status" "$name.new.status"
    cmp "$name.old.stderr" "$name.new.stderr"
    cmp "$name.old.kpt" "$name.new.kpt"
    printf 'PASS %s: identical KPT, status and diagnostics\n' "$name"
}
compare macros
compare repeat
test "$(cat repeat.new.status)" = 0
compare long
test "$(cat long.new.status)" != 0
# The same exact staged source and include paths are used on both sides.
if [ -n "${KCC_STAGED_SOURCE:-}" ]; then
    cp "$KCC_STAGED_SOURCE/ccpp.c" ./ccpp.c
    compare ccpp -DHOST_DAIMOS=1 -DHOST_UNIX=0 \
        -I"$KCC_STAGED_SOURCE/" -I"$KCC_STAGED_SOURCE/self/include/" \
        -H"$KCC_STAGED_SOURCE/self/include/" -I"$KCC_STAGED_SOURCE/ABI/"
    test "$(cat ccpp.new.status)" = 0
fi
echo 'daimos-kcc-pp-symbol-v1: PASS'
