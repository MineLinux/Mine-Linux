#!/usr/bin/env bash
set -Eeuo pipefail

ISO="${1:?usage: qemu-smoke.sh ISO bios|uefi}"
MODE="${2:?usage: qemu-smoke.sh ISO bios|uefi}"
[[ -f "$ISO" ]]
[[ "$MODE" == "bios" || "$MODE" == "uefi" ]]

OUT_DIR="${OUT_DIR:-$(dirname "$ISO")}"
TMP="$(mktemp -d)"
MONITOR="$TMP/monitor.sock"
SERIAL="$OUT_DIR/qemu-$MODE-serial.log"
GREETER_IMAGE="$OUT_DIR/qemu-$MODE-greeter.ppm"
DESKTOP_IMAGE="$OUT_DIR/qemu-$MODE-desktop.ppm"
GREETER_TEXT="$OUT_DIR/qemu-$MODE-greeter.txt"
DESKTOP_TEXT="$OUT_DIR/qemu-$MODE-desktop.txt"
HEALTH_TEXT="$OUT_DIR/qemu-$MODE-health.txt"
QEMU="$(command -v qemu-system-x86_64)"
ARGS=(
    -cpu max
    -smp 2
    -m 3072
    -vga std
    -audio none
    -device qemu-xhci
    -device usb-kbd
    -device usb-mouse
    -netdev user,id=net0
    -device virtio-net-pci,netdev=net0
    -device virtio-scsi-pci,id=scsi0
    -drive "if=none,id=cd0,media=cdrom,readonly=on,file=$ISO"
    -device scsi-cd,drive=cd0,bus=scsi0.0
    -boot order=d
    -display vnc=127.0.0.1:1
    -monitor "unix:$MONITOR,server,nowait"
    -serial "file:$SERIAL"
    -no-reboot
)

if [[ "$MODE" == "uefi" ]]; then
    ARGS+=(-machine q35,smm=on,usb=on)
    FIRMWARE_DIRS=(/usr/share/OVMF /usr/share/ovmf /usr/share/edk2/x64 /usr/share/qemu)
    CODE=""
    VARS=""
    for dir in "${FIRMWARE_DIRS[@]}"; do
        [[ -d "$dir" ]] || continue
        CODE="$(find "$dir" -maxdepth 2 -type f \( -name 'OVMF_CODE_4M.fd' -o -name 'OVMF_CODE.fd' -o -name 'OVMF_CODE.4m.fd' -o -name 'OVMF_CODE.secboot.4m.fd' \) -print -quit)"
        VARS="$(find "$dir" -maxdepth 2 -type f \( -name 'OVMF_VARS_4M.fd' -o -name 'OVMF_VARS.fd' -o -name 'OVMF_VARS.4m.fd' \) -print -quit)"
        [[ -n "$CODE" && -n "$VARS" ]] && break
    done
    [[ -n "$CODE" && -n "$VARS" ]]
    cp "$VARS" "$TMP/OVMF_VARS.4m.fd"
    ARGS+=(
        -drive "if=pflash,format=raw,unit=0,file=$CODE,readonly=on"
        -drive "if=pflash,format=raw,unit=1,file=$TMP/OVMF_VARS.4m.fd"
    )
else
    ARGS+=(-machine q35)
fi

"$QEMU" "${ARGS[@]}" &
QEMU_PID=$!
cleanup() {
    kill "$QEMU_PID" 2>/dev/null || true
    wait "$QEMU_PID" 2>/dev/null || true
    rm -rf "$TMP"
}
trap cleanup EXIT

for _ in $(seq 1 30); do
    kill -0 "$QEMU_PID" 2>/dev/null || { cat "$SERIAL" 2>/dev/null || true; exit 1; }
    [[ -S "$MONITOR" ]] && break
    sleep 1
done
[[ -S "$MONITOR" ]]

# Poll for the greeter so slower software-emulated boots are not mistaken
# for a failure. Every capture is retained as a diagnostic artifact.
greeter_found=0
for _ in $(seq 1 90); do
    kill -0 "$QEMU_PID" 2>/dev/null || { cat "$SERIAL" 2>/dev/null || true; exit 1; }
    printf 'screendump %s\n' "$GREETER_IMAGE" | timeout 5s socat -u - "UNIX-CONNECT:$MONITOR" >/dev/null
    if [[ -s "$GREETER_IMAGE" ]]; then
        tesseract "$GREETER_IMAGE" stdout 2>/dev/null > "$GREETER_TEXT"
        # OCR varies across the runner's Tesseract build and font rasterization.
        # Require the MineLinux brand plus at least one real greeter control
        # phrase instead of one brittle exact three-string combination.
        if grep -Eiq 'MineLinux' "$GREETER_TEXT" && grep -Eiq 'Try|Password|Sign[[:space:]]+in|Choose' "$GREETER_TEXT"; then
            greeter_found=1
            break
        fi
    fi
    sleep 5
done
if [[ "$greeter_found" -ne 1 ]]; then
    cat "$GREETER_TEXT" >&2 2>/dev/null || true
    cat "$SERIAL" >&2 || true
    echo "MineLinux SDDM greeter was not detected in $MODE QEMU boot." >&2
    exit 1
fi

# Activate the actual "Try MineLinux (Live)" button. SDDM may restore
# focus to its normal sign-in button after its own focus initialization, so
# sending Return is not a reliable way to choose the live session. The QEMU
# std VGA test surface is 1280x800; the live button is centered at (640,532).
# QEMU's monitor mouse_move is relative, and the pointer starts at screen
# center (640,400). Click the live-session control explicitly.
sleep 2
printf 'mouse_move 0 132\nmouse_button 1\nmouse_button 0\n' | timeout 5s socat -u - "UNIX-CONNECT:$MONITOR" >/dev/null
sleep 3
printf 'screendump %s\n' "$DESKTOP_IMAGE" | timeout 5s socat -u - "UNIX-CONNECT:$MONITOR" >/dev/null
tesseract "$DESKTOP_IMAGE" stdout 2>/dev/null > "$DESKTOP_TEXT"
if grep -Eiq 'Choose your world\. Sign in to continue|Try MineLinux \(Live\)' "$DESKTOP_TEXT"; then
    echo "Live-session button click did not leave the SDDM greeter in $MODE mode." >&2
    cat "$DESKTOP_TEXT" >&2
    exit 1
fi
desktop_found=0
for _ in $(seq 1 30); do
    kill -0 "$QEMU_PID" 2>/dev/null || { cat "$SERIAL" 2>/dev/null || true; exit 1; }
    printf 'screendump %s\n' "$DESKTOP_IMAGE" | timeout 5s socat -u - "UNIX-CONNECT:$MONITOR" >/dev/null
    if [[ -s "$DESKTOP_IMAGE" ]]; then
        tesseract "$DESKTOP_IMAGE" stdout 2>/dev/null > "$DESKTOP_TEXT"
        if grep -Eiq 'FIRST RUN|Welcome to MineLinux|Language and input' "$DESKTOP_TEXT"; then
            desktop_found=1
            break
        fi
    fi
    sleep 5
done
if [[ "$desktop_found" -ne 1 ]]; then
    cat "$DESKTOP_TEXT" >&2 2>/dev/null || true
    cat "$SERIAL" >&2 || true
    echo "Mine Welcome was not detected after live login in $MODE QEMU boot." >&2
    exit 1
fi

# The guest health unit waits for the live user session, then checks NetworkManager
# connectivity, PipeWire/WirePlumber, the Mine Update read-only transaction and
# the installed desktop/recovery prerequisites. Its result is emitted on COM1.
health_found=0
for _ in $(seq 1 600); do
    kill -0 "$QEMU_PID" 2>/dev/null || { cat "$SERIAL" >&2 || true; exit 1; }
    if grep -q 'MINELINUX_QEMU_SYSTEM_HEALTH=FAIL' "$SERIAL"; then
        cat "$SERIAL" >&2
        echo "MineLinux live guest health checks failed in $MODE mode." >&2
        exit 1
    fi
    if grep -q 'MINELINUX_QEMU_SYSTEM_HEALTH=PASS' "$SERIAL"; then
        grep 'MINELINUX_QEMU_SYSTEM_HEALTH=PASS' "$SERIAL" > "$HEALTH_TEXT"
        health_found=1
        break
    fi
    sleep 1
done
if [[ "$health_found" -ne 1 ]]; then
    cat "$SERIAL" >&2 || true
    echo "Timed out waiting for live guest service/update health checks in $MODE mode." >&2
    exit 1
fi

echo "MineLinux $MODE QEMU boot, SDDM login, live services, recovery prerequisites and update check passed."
