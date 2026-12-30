#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
HELPER="$ROOT/scripts/apply-welcome-settings"
test -s "$HELPER"
bash "$HELPER" --check en_US.UTF-8 us "System default"
"$HELPER" --check en_GB.UTF-8 uk Europe/London
"$HELPER" --check ml_IN.UTF-8 in Asia/Kolkata
"$HELPER" --check hi_IN.UTF-8 in UTC
"$HELPER" --check ta_IN.UTF-8 in America/New_York
"$HELPER" --check bn_IN.UTF-8 in Asia/Tokyo
if "$HELPER" --check en_US.UTF-8 'us;rm -rf /' UTC; then
    echo "Unsafe keyboard layout unexpectedly accepted." >&2
    exit 1
fi
if "$HELPER" --check en_US.UTF-8 us "../../etc"; then
    echo "Unsafe timezone unexpectedly accepted." >&2
    exit 1
fi
echo "Mine Welcome system settings allowlist checks passed."
