#!/usr/bin/env bash
set -Eeuo pipefail
binary="${1:?usage: live-labwc-smoke.sh /path/to/minelinux-shell}"
tmp="$(mktemp -d)"
runtime="$tmp/runtime"
mkdir -p "$runtime"
chmod 700 "$runtime"
export XDG_RUNTIME_DIR="$runtime"
export WAYLAND_DISPLAY="minelinux-test-wayland"
export WLR_BACKENDS=headless
export WLR_LIBINPUT_NO_DEVICES=1
export WLR_RENDERER=pixman
export QT_QPA_PLATFORM=wayland
export QT_QUICK_BACKEND=software

# Some restricted CI container runtimes reject execve() of the labwc ELF
# itself with EPERM. Invoke its declared ELF interpreter instead; this keeps
# the same installed labwc binary and does not relax container security.
labwc_bin="$(command -v labwc)"
labwc_loader="$(readelf -l "$labwc_bin" | sed -n 's/.*interpreter: \(.*\)]/\1/p')"
if [[ -z "$labwc_loader" || ! -x "$labwc_loader" ]]; then
  echo "Could not resolve the ELF interpreter for $labwc_bin." >&2
  exit 1
fi
"$labwc_loader" "$labwc_bin" --version
"$labwc_loader" "$labwc_bin" -d >"$tmp/labwc.log" 2>&1 &
compositor_pid=$!
cleanup() {
  kill "$compositor_pid" 2>/dev/null || true
  wait "$compositor_pid" 2>/dev/null || true
  rm -rf "$tmp"
}
trap cleanup EXIT
for _ in $(seq 1 100); do
  [[ -S "$runtime/$WAYLAND_DISPLAY" ]] && break
  kill -0 "$compositor_pid" 2>/dev/null || { cat "$tmp/labwc.log"; exit 1; }
  sleep 0.1
done
if [[ ! -S "$runtime/$WAYLAND_DISPLAY" ]]; then
  cat "$tmp/labwc.log" >&2
  echo "labwc did not create its Wayland socket." >&2
  exit 1
fi
set +e
timeout --signal=TERM 8s "$binary" >"$tmp/shell.log" 2>&1
status=$?
set -e
if [[ "$status" -ne 124 && "$status" -ne 143 ]]; then
  cat "$tmp/shell.log" >&2
  echo "MineLinux shell exited unexpectedly under labwc (status $status)." >&2
  exit 1
fi
if grep -E 'QQmlApplicationEngine failed|Error loading QML|Failed to create.*(window|context)|Could not create.*window' "$tmp/shell.log"; then
  exit 1
fi
printf 'MineLinux shell remained running in a headless labwc Wayland session.\n'
