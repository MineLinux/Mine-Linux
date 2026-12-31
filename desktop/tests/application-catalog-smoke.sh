#!/usr/bin/env bash
set -Eeuo pipefail
test -x "${1:?application catalog test binary required}"
"$1"
