# Start MineDE only for the dedicated live user on the first virtual terminal.
if [ "$(id -un 2>/dev/null || true)" = "liveuser" ] &&
   [ "$(tty 2>/dev/null || true)" = "/dev/tty1" ] &&
   [ -z "${WAYLAND_DISPLAY:-}" ] && [ -z "${DISPLAY:-}" ]; then
    exec /usr/bin/minede-session
fi
