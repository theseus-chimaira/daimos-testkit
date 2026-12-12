#!/bin/sh
set -eu

tag=daimos-proc-uarea-layout-v1
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"

ph="$DAIMOS_REPO/system/kernel/proc/proc.h"
pa="$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s"
fh="$DAIMOS_REPO/system/kernel/fs/file.h"

c_define()
{
        name=$1
        awk -v n="$name" '$1 == "#define" && $2 == n { v=$3; sub(/UL$/, "", v); sub(/U$/, "", v); print v; exit }' "$ph"
}

a_equ()
{
        name=$1
        awk -F, -v n="$name" '$1 ~ "^[[:space:]]*\\.equ[[:space:]]+" n "$" { gsub(/[[:space:]]/, "", $2); print $2; exit }' "$pa"
}

file_nfile=`awk '$1 == "#define" && $2 == "FILE_NFILE" { v=$3; sub(/U$/, "", v); print v; exit }' "$fh"`
uarea=`c_define PROC_UAREA_WORDS`
fdctl=`c_define PROC_FDCTL_OFFSET`
cwd=`c_define PROC_FILE_CWD_OFFSET`
table=`c_define PROC_FILE_TABLE_OFFSET`
cred=`c_define PROC_CRED_OFFSET`
finalize=`c_define PROC_FINALIZE_OFFSET`
umaskshift=`c_define PROC_UMASK_SHIFT`
stack=`c_define PROC_USTACK_BASE`
atable=`a_equ PROC_FILE_TABLE_OFFSET`
astack=`a_equ PROC_USTACK_BASE`
kstack=`a_equ PROC_KSTACK_WORDS`

[ "$uarea" = 0510 ] || { echo "$tag: unexpected PROC_UAREA_WORDS=$uarea" >&2; exit 1; }
[ "$fdctl" = 0024 ] || { echo "$tag: unexpected fdctl offset=$fdctl" >&2; exit 1; }
[ "$cwd" = 0025 ] || { echo "$tag: unexpected cwd offset=$cwd" >&2; exit 1; }
[ "$table" = 0026 ] || { echo "$tag: unexpected table offset=$table" >&2; exit 1; }
[ "$cred" = 0066 ] || { echo "$tag: unexpected credential offset=$cred" >&2; exit 1; }
[ "$finalize" = 067 ] || { echo "$tag: unexpected finalizer offset=$finalize" >&2; exit 1; }
[ "$umaskshift" = 9 ] || { echo "$tag: unexpected packed umask shift=$umaskshift" >&2; exit 1; }
[ "$stack" = 0070 ] || { echo "$tag: unexpected stack offset=$stack" >&2; exit 1; }
[ "$atable" = 026 ] || { echo "$tag: assembly table offset=$atable" >&2; exit 1; }
[ "$astack" = 070 ] || { echo "$tag: assembly stack offset=$astack" >&2; exit 1; }
[ "$kstack" = 0415 ] || { echo "$tag: assembly stack words=$kstack" >&2; exit 1; }
[ "$file_nfile" = 16 ] || { echo "$tag: FILE_NFILE=$file_nfile" >&2; exit 1; }

# 0000-0023 is exactly 0024 words of overlaid scheduler/syscall context:
# AC0..AC17, one shared user/kernel PI return word, KSP, saved user SP, and
# the sleeping syscall's JSR word.  FDCTL occupies 0024, CWD 0025, sixteen
# two-word descriptors 0026-0065, credentials/umask 0066, and the
# deferred-finalizer marker 0067. The
# stack begins at 0070.  Word 0506 retains executable backing metadata while
# swapped, and word 0507 holds the process break; the stack remains 0415 words.
[ $((0$cwd)) -eq $((0$fdctl + 1)) ] || exit 1
[ $((0$table)) -eq $((0$cwd + 1)) ] || exit 1
[ $((0$cred)) -eq $((0$table + file_nfile * 2)) ] || exit 1
[ $((0$finalize)) -eq $((0$cred + 1)) ] || exit 1
[ $((0$stack)) -eq $((0$finalize + 1)) ] || exit 1
[ $((0$uarea - 0$stack - 3)) -eq $((00315)) ] || exit 1
grep -A1 '^#define PROC_SWAP_BACKING_OFFSET' "$ph" | \
    grep -q '0506UL' || {
        echo "$tag: swap backing is not at 0506" >&2
        exit 1
}
grep -q '^#define PROC_BRK_OFFSET[[:space:]]*0507UL' "$ph" || {
        echo "$tag: process break is not at 0507" >&2
        exit 1
}
grep -A1 '^#define PROC_KSTACK_WORDS' "$ph" | \
    grep -q 'PROC_SWAP_BACKING_OFFSET - PROC_USTACK_BASE - 1UL' || {
        echo "$tag: C stack bound does not exclude swap backing word" >&2
        exit 1
}

if grep -q 'PROC_KCTX_WORDS' "$ph" "$pa"; then
        echo "$tag: obsolete PROC_KCTX_WORDS returned" >&2
        exit 1
fi

if grep -q 'CTX_K_AC0\|CTX_K_PC\|CTX_U_PC' "$pa"; then
        echo "$tag: separate user/kernel saved context returned" >&2
        exit 1
fi
grep -q '^[[:space:]]*\.equ[[:space:]]*CTX_PC,020' "$pa" || {
        echo "$tag: shared PI return word is missing" >&2
        exit 1
}

if grep -q 'PROC_PID_MASK\|PROC_PID(' "$ph"; then
        echo "$tag: redundant descriptor PID storage returned" >&2
        exit 1
fi

pl="$DAIMOS_REPO/system/kernel/proc/proc_late.c"
ex="$DAIMOS_REPO/system/kernel/proc/proc_run.s"
si="$DAIMOS_REPO/system/kernel/proc/syscall_procinfo_v20261211_32.s"
if grep -q 'PROC_PID_MASK' "$pl" "$ex"; then
        echo "$tag: process creation stores redundant PID state" >&2
        exit 1
fi
grep -q 'pid is the process-table slot' "$si" || {
        echo "$tag: PROCINFO no longer documents slot-derived PID" >&2
        exit 1
}

printf '%s\n' "$tag: PASS (context=0024 fdctl=1 cwd=1 file=0040 cred+umask=1 finalize=1 stack=0415 swap=1 break=1 total=0510 octal words)"
