#!/bin/sh
# Exercise READLINK through the real native syscall and D6FS provider.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/readlink-native.XXXXXX")
echo "READLINK evidence: $work"
cat > "$work/probes" <<'PROBES'
probe readlink-relative
command READLINK /CONFIG/RLREL; ECHO STATUS:$?
line ^RLFILE$
line ^STATUS:0$
end
probe readlink-absolute
command READLINK /CONFIG/RLABS; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe readlink-dangling
command READLINK /CONFIG/RLDAN; ECHO STATUS:$?
line ^RLMISSING$
line ^STATUS:0$
end
probe realpath-relative
command READLINK -F /CONFIG/RLREL; ECHO STATUS:$?
line ^/CONFIG/RLFILE$
line ^STATUS:0$
end
probe realpath-dangling
command READLINK -F /CONFIG/RLDAN; ECHO STATUS:$?
line ^STATUS:1$
end
probe readlink-regular
command READLINK /CONFIG/RLFILE; ECHO STATUS:$?
line ^STATUS:1$
end
PROBES
: > "$work/empty.words"
export D6FS_EXTRA_ARGS="${D6FS_EXTRA_ARGS:-} -f /CONFIG/RLFILE:$work/empty.words:444:binwords -l /CONFIG/RLREL:RLFILE:777 -l /CONFIG/RLABS:/CONFIG/RLFILE:777 -l /CONFIG/RLDAN:RLMISSING:777"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
