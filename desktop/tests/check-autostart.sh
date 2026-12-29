#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT
mkdir -p "$TEMP_DIR/bin"
export TEST_RESULT="$TEMP_DIR/result"

cat > "$TEMP_DIR/bin/minelinux-shell" <<'SH'
#!/bin/sh
exit 23
SH
cat > "$TEMP_DIR/bin/foot" <<'SH'
#!/bin/sh
printf '%s\n' "${MINELINUX_SHELL_EXIT:-missing}" > "$TEST_RESULT"
printf '%s\n' "$*" >> "$TEST_RESULT"
SH
chmod +x "$TEMP_DIR/bin/minelinux-shell" "$TEMP_DIR/bin/foot"
export PATH="$TEMP_DIR/bin:/usr/bin:/bin"

sh "$ROOT/session/autostart"
for attempt in $(seq 1 50); do
    [[ -s "$TEST_RESULT" ]] && break
    sleep 0.1
done
test -s "$TEST_RESULT"
grep -qx '23' "$TEST_RESULT"
grep -q -- '--title=MineLinux-Recovery' "$TEST_RESULT"

rm "$TEMP_DIR/bin/minelinux-shell"
rm "$TEST_RESULT"
sh "$ROOT/session/autostart"
for attempt in $(seq 1 50); do
    [[ -s "$TEST_RESULT" ]] && break
    sleep 0.1
done
test -s "$TEST_RESULT"
grep -qx '127' "$TEST_RESULT"

printf 'MineLinux labwc autostart recovery tests passed.\n'
