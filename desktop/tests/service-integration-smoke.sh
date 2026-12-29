#!/usr/bin/env bash
set -Eeuo pipefail
binary="${1:?usage: service-integration-smoke.sh /path/to/test-binary}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
export MINELINUX_TEST_LOG="$tmp/commands.log"
cat > "$tmp/bin/nmcli" <<'MOCK'
#!/usr/bin/env bash
echo "nmcli $*" >> "$MINELINUX_TEST_LOG"
case "$*" in
  *"general") echo "enabled:connected" ;;
  *"connection show") echo "12345678-1234-1234-1234-123456789abc:MineLAN:wifi" ;;
esac
MOCK
cat > "$tmp/bin/wpctl" <<'MOCK'
#!/usr/bin/env bash
echo "wpctl $*" >> "$MINELINUX_TEST_LOG"
if [[ "$1" == "get-volume" ]]; then echo "Volume: 0.42 [MUTED]"; fi
MOCK
cat > "$tmp/bin/bluetoothctl" <<'MOCK'
#!/usr/bin/env bash
echo "bluetoothctl $*" >> "$MINELINUX_TEST_LOG"
case "$1" in
  show) printf 'Controller AA:BB:CC:DD:EE:FF (public)\n\tPowered: yes\n' ;;
  devices) echo "Device AA:BB:CC:DD:EE:FF Mine Headphones" ;;
esac
MOCK
cat > "$tmp/bin/wlr-randr" <<'MOCK'
#!/usr/bin/env bash
echo "wlr-randr $*" >> "$MINELINUX_TEST_LOG"
if [[ "$#" == 0 ]]; then
  printf 'eDP-1 "Internal Display"\n  1920x1080 px, 60.000000 Hz (current)\n  1280x720 px, 60.000000 Hz\n  Scale: 1.250000\n'
fi
MOCK
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
"$binary"
grep -q 'nmcli connection up uuid 12345678-1234-1234-1234-123456789abc' "$MINELINUX_TEST_LOG"
grep -q 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.64' "$MINELINUX_TEST_LOG"
grep -q 'bluetoothctl pair AA:BB:CC:DD:EE:FF' "$MINELINUX_TEST_LOG"
grep -q 'wlr-randr --output eDP-1 --mode 1280x720 --scale 1.50' "$MINELINUX_TEST_LOG"
grep -q 'wlr-randr --output eDP-1 --mode 1920x1080 --scale 1.25' "$MINELINUX_TEST_LOG"
if grep -q 'connection up uuid not-a-uuid' "$MINELINUX_TEST_LOG"; then
  echo "Invalid network UUID reached NetworkManager" >&2; exit 1
fi
printf 'MineLinux service command safety checks passed.\n'
