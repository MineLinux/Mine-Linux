#!/usr/bin/env bash
set -Eeuo pipefail
binary="${1:?usage: live-labwc-smoke.sh /path/to/minelinux-shell /path/to/minelinux-window-tracker}"
tracker="${2:?usage: live-labwc-smoke.sh /path/to/minelinux-shell /path/to/minelinux-window-tracker}"
tmp="$(mktemp -d)"
runtime="$tmp/runtime"
mkdir -p "$runtime"
chmod 700 "$runtime"
export XDG_RUNTIME_DIR="$runtime"
# wlroots allocates its own display name and exports it to labwc's process.
# Do not preseed WAYLAND_DISPLAY: doing so can make the compositor choose a
# different socket name than the client expects.
unset WAYLAND_DISPLAY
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

wayland_socket=""
for _ in $(seq 1 100); do
  wayland_socket="$(find "$runtime" -maxdepth 1 -type s -name 'wayland-*' -print -quit)"
  [[ -n "$wayland_socket" ]] && break
  kill -0 "$compositor_pid" 2>/dev/null || { cat "$tmp/labwc.log"; exit 1; }
  sleep 0.1
done
if [[ -z "$wayland_socket" ]]; then
  cat "$tmp/labwc.log" >&2
  echo "labwc did not create a Wayland socket in XDG_RUNTIME_DIR." >&2
  exit 1
fi
export WAYLAND_DISPLAY="${wayland_socket##*/}"
printf 'Using labwc Wayland socket: %s\n' "$WAYLAND_DISPLAY"

timeout --signal=TERM 20s "$binary" >"$tmp/shell.log" 2>&1 &
shell_pid=$!
for attempt in $(seq 1 120); do
  grep -q 'MineLinux shell: root QML window loaded.' "$tmp/shell.log" && break
  if ! kill -0 "$shell_pid" 2>/dev/null; then
    set +e
    wait "$shell_pid"
    shell_status=$?
    set -e
    cat "$tmp/shell.log" >&2
    echo "MineLinux shell exited before loading its root QML window (status $shell_status)." >&2
    exit 1
  fi
  sleep 0.1
done
grep -q 'MineLinux shell: root QML window loaded.' "$tmp/shell.log" || {
  cat "$tmp/shell.log" >&2
  echo "MineLinux shell did not create its root QML window." >&2
  exit 1
}
set +e
timeout --signal=TERM 3s "$tracker" >"$tmp/tracker.log" 2>&1
tracker_status=$?
set -e
kill "$shell_pid" 2>/dev/null || true
wait "$shell_pid" 2>/dev/null || true
if [[ "$tracker_status" -ne 124 && "$tracker_status" -ne 143 ]]; then
  cat "$tmp/tracker.log" >&2
  echo "MineLinux window tracker exited unexpectedly (status $tracker_status)." >&2
  exit 1
fi
grep -q '"available":true' "$tmp/tracker.log" || { cat "$tmp/tracker.log" >&2; echo "Tracker did not publish an available snapshot." >&2; exit 1; }
grep -q '"appId"' "$tmp/tracker.log" || { cat "$tmp/tracker.log" >&2; echo "Tracker snapshot omitted application IDs." >&2; exit 1; }
if grep -E 'QQmlApplicationEngine failed|Error loading QML|Failed to create.*(window|context)|Could not create.*window' "$tmp/shell.log"; then
  cat "$tmp/shell.log" >&2
  exit 1
fi
printf 'MineLinux shell and native window tracker passed the headless labwc smoke test.\n'
