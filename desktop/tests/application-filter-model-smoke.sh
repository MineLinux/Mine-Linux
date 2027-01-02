#!/usr/bin/env bash
set -Eeuo pipefail
test -x "${1:?application filter model test binary required}"
"$1"
