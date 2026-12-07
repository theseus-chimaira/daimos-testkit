#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
control=$1 # Original KCC assembly from the measured pre-change build.
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
w=$(mktemp -d "$TMPDIR/libc-string-speed-v73.XXXXXX")
echo "String speed evidence: $w"
kind=0
for name in strcpy-v2 strncpy-v2 strcat-v2 strncat-v2 strchr-v1 strrchr-v1 strcspn-v1 strtok-v1; do
    kind=$((kind+1))
    "$DSH_GCC" -std=gnu99 -fno-builtin -Os -march=pdp6 -mcpu=pdp6 -DKIND="$kind" -S "$base/daimos-libc-string-speed-20261207-v73.c" -o "$w/$name.s"
    for version in control native; do
        impl="$control"
        [ "$version" = control ] || impl="$lib/$name.s"
        p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$name-$version" --name string_speed_v73 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$name.s" "$impl" > "$w/$name-$version.log" 2>&1 || { tail -20 "$w/$name-$version.log"; exit 1; }
    done
    old=$(awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$name-control/string_speed_v73.report.txt")
    new=$(awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$name-native/string_speed_v73.report.txt")
    printf '%s %s %s\n' "$name" "$old" "$new"
done
