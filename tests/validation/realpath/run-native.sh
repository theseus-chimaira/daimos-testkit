#!/bin/sh
# Exercise REALPATH through the real native syscall and D6FS provider.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/realpath-native.XXXXXX")
echo "REALPATH evidence: $work"
cat > "$work/probes" <<'PROBES'
probe absolute
command REALPATH /CONFIG/RLFILE; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe relative-link
command REALPATH /CONFIG/RLREL; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe absolute-link
command REALPATH /CONFIG/RLABS; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe dot
command REALPATH /CONFIG/./RLFILE; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe dotdot
command REALPATH /CONFIG/../CONFIG/RLFILE; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe dangling
command REALPATH -Q /CONFIG/RLDAN; ECHO STATUS:$?
line ^STATUS:1$
end
probe missing
command REALPATH /CONFIG/RLMISSING; ECHO STATUS:$?
line ^STATUS:1$
end
probe root
command REALPATH /; ECHO STATUS:$?
line ^/$
line ^STATUS:0$
end
probe option-end
command REALPATH -- /CONFIG/RLFILE; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe relative-input
command CD /CONFIG; REALPATH RLFILE; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe loop
command REALPATH -Q /CONFIG/RLLOOP; ECHO STATUS:$?
line ^STATUS:1$
end
probe no-operand
command REALPATH; ECHO STATUS:$?
line ^STATUS:1$
end
PROBES
: > "$work/empty.words"
export D6FS_EXTRA_ARGS="${D6FS_EXTRA_ARGS:-} -f /CONFIG/RLFILE:$work/empty.words:444:binwords -l /CONFIG/RLREL:RLFILE:777 -l /CONFIG/RLABS:/CONFIG/RLFILE:777 -l /CONFIG/RLDAN:RLMISSING:777 -l /CONFIG/RLLOOP:RLLOOP:777"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
if [ -n "${REALPATH_KCC_DXR:-}" ]; then
    export D6FS_EXTRA_ARGS="$D6FS_EXTRA_ARGS -f /SYSTEM/EXEC/RPKCC:$REALPATH_KCC_DXR:555:dxr"
    sed 's/REALPATH /RPKCC /g; s/REALPATH;/RPKCC;/g; s/^probe /probe kcc-/' "$work/probes" > "$work/kcc-probes"
    cat "$work/kcc-probes" >> "$work/probes"
fi
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
