#!/bin/sh
# Fetches the pinned dependencies when missing, then builds ./syspulse. Options go to `blood build`.
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
command -v blood >/dev/null || { echo "error: Blood 0.0.23 isn't on PATH; see README.md" >&2; exit 1; }
# Checked first because Blood 0.0.23 can stay stuck after a failed C compile; see README.md.
clang=${SYSPULSE_CLANG:-clang}
version=$("$clang" -dumpversion 2>/dev/null) || { echo "error: can't run $clang; install Clang 19 or newer" >&2; exit 1; }
[ "${version%%.*}" -ge 19 ] || { echo "error: $clang is version $version; SysPulse needs 19 or newer. Set SYSPULSE_CLANG to a newer one." >&2; exit 1; }
./tools/fetch-blood-ui.sh
./tools/fetch-wgpu.sh
BLOOD_CC="$root/tools/cc" blood build --release "$@" syspulse.app.main -o syspulse
