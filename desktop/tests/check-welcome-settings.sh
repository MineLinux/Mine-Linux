#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
HELPER="$ROOT/scripts/apply-welcome-settings"
test -s "$HELPER"
bash "$HELPER" --check en_US.UTF-8 "Default" "System default"
bash "$HELPER" --check en_GB.UTF-8 "English (UK)" Europe/London
bash "$HELPER" --check ml_IN.UTF-8 Malayalam Asia/Kolkata
bash "$HELPER" --check hi_IN.UTF-8 Hindi UTC
bash "$HELPER" --check ta_IN.UTF-8 Tamil America/New_York
bash "$HELPER" --check bn_IN.UTF-8 "English (US)" Asia/Tokyo
if bash "$HELPER" --check en_US.UTF-8 'us;rm -rf /' UTC; then
    echo "Unsafe keyboard layout unexpectedly accepted." >&2
    exit 1
fi
if bash "$HELPER" --check en_US.UTF-8 us "../../etc"; then
    echo "Unsafe timezone unexpectedly accepted." >&2
    exit 1
fi
echo "Mine Welcome system settings allowlist checks passed."
