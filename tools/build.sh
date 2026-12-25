#!/bin/sh
# Fetches the pinned dependencies when missing, then builds ./syspulse.
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
command -v blood >/dev/null || { echo "error: Blood 0.0.23 isn't on PATH; see README.md" >&2; exit 1; }
./tools/fetch-blood-ui.sh
./tools/fetch-wgpu.sh
BLOOD_CC="$root/tools/cc" blood build --release syspulse.app.main -o syspulse
