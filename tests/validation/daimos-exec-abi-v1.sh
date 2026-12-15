#!/bin/sh
set -eu

: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
tag=daimos-exec-abi-v1
sh="$DAIMOS_REPO/system/kernel/proc/syscall.h"
sd="$DAIMOS_REPO/system/kernel/proc/syscall_dispatch_pdp6.s"
dh="$DAIMOS_REPO/userland/libc/dsys.h"
ss="$DAIMOS_REPO/userland/libc/syscall.s"
ex="$DAIMOS_REPO/system/kernel/proc/exec_lowmem_pdp6.s"
load="$DAIMOS_REPO/system/kernel/proc/exec_load.s"

# EXEC is an extension of UUO 077 so the already-full monitor UUO bank does not
# grow another ABI.  Successful EXEC must reset the saved user context in the
# existing u-area rather than returning to the caller's old image.
grep -q '#define SYS_EXT_EXEC[[:space:]]*022U' "$sh" || {
        echo "$tag: SYS_EXT_EXEC ABI missing" >&2; exit 1;
}
grep -q 'int dsys_exec(struct sys_exec_args \*args);' "$dh" || {
        echo "$tag: dsys_exec declaration missing" >&2; exit 1;
}
grep -q '^dsys_exec:' "$ss" || {
        echo "$tag: dsys_exec veneer missing" >&2; exit 1;
}
# The production dispatch table uses the resident wall_time36 gateway.
# pclk_time36 was retired earlier; assert the actual stable UUO 077 slot.
grep -Eq '[.]word[[:space:]]+native_sys_exec,,wall_time36' "$sd" || {
        echo "$tag: EXEC not dispatched by UUO 077" >&2; exit 1;
}
grep -q '^exec_replace_current:' "$ex" || {
        echo "$tag: current-image replacement implementation missing" >&2; exit 1;
}
grep -q '^exec_load_process:' "$load" || {
        echo "$tag: executable loader implementation missing" >&2; exit 1;
}

printf '%s\n' "$tag: PASS (EXEC ABI and current-image replacement plumbing)"
