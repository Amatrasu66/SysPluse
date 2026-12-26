#!/bin/sh
# Builds and tests one SysPulse checkout on Linux, and says whether it passed.
#
#   tools/check-version.sh <checkout> [--no-window]
#
# <checkout> can be any version, including ones older than this script, so it
# is usually a git worktree of the branch being tested. Exit code 0 means every
# step passed. Logs go to a new folder under /tmp, named in the output.
set -u

usage() { echo "usage: $0 <checkout> [--no-window]" >&2; exit 2; }
[ $# -ge 1 ] || usage
dir=$1
window=yes
[ "${2:-}" = "--no-window" ] && window=no
[ -f "$dir/workspace.blood" ] || { echo "$dir isn't a SysPulse checkout" >&2; exit 2; }
dir=$(CDPATH='' cd -- "$dir" && pwd)

logs=$(mktemp -d "${TMPDIR:-/tmp}/syspulse-check.XXXXXX")
failed=0
report=""
note() { report="$report$(printf '%-8s %s' "$1" "$2")
"; }

# What is needed before anything can be judged.
version=$(blood --version 2>/dev/null | awk '{print $2}')
if [ "$version" != "0.0.23" ]; then
    echo "Blood 0.0.23 must be on PATH; found '${version:-nothing}'. See docs/install.md." >&2
    exit 3
fi

cd "$dir" || exit 2
commit=$(git rev-parse --short HEAD 2>/dev/null || echo unknown)
echo "Checking $dir at $commit. Logs: $logs"

# 1. Build. It also fetches pkg/ and .deps/, which the other steps need.
if ./tools/build.sh > "$logs/build.log" 2>&1 && [ -x ./syspulse ]; then
    note pass "build"
else
    note FAIL "build: see $logs/build.log"
    printf '%s' "$report"
    exit 1
fi

# 2. check, test and lint don't depend on each other, so they run together.
blood check app core probe > "$logs/check.log" 2>&1 & c=$!
blood test app core > "$logs/test.log" 2>&1 & t=$!
blood lint app core probe > "$logs/lint.log" 2>&1 & l=$!

if wait $c; then note pass "check"; else note FAIL "check: see $logs/check.log"; failed=1; fi

if wait $t && grep -q ' failed=0 ' "$logs/test.log"; then
    note pass "test: $(grep -o 'passed=[0-9]*' "$logs/test.log" | tail -1 | cut -d= -f2) passed"
else
    note FAIL "test: see $logs/test.log"; failed=1
fi

if wait $l && grep -q ' 0 lint findings' "$logs/lint.log"; then
    note pass "lint: 0 findings"
else
    note FAIL "lint: see $logs/lint.log"; failed=1
fi

# 3. One reading in the terminal, which must show CPU and memory figures.
if blood build --release syspulse.probe.main -o "$logs/syspulse-probe" > "$logs/probe.log" 2>&1 \
    && "$logs/syspulse-probe" >> "$logs/probe.log" 2>&1 \
    && grep -q '^cpu' "$logs/probe.log" && grep -q '^memory' "$logs/probe.log"; then
    note pass "probe"
else
    note FAIL "probe: see $logs/probe.log"; failed=1
fi

# 4. The window must open and stay open for 8 seconds. `timeout` then ends
#    the program it started itself, and reports 124.
if [ "$window" = no ]; then
    note skip "window: --no-window"
elif [ -z "${WAYLAND_DISPLAY:-}" ] && [ -z "${DISPLAY:-}" ]; then
    note skip "window: no Wayland or X11 session"
else
    timeout 8 ./syspulse > "$logs/window.log" 2>&1
    code=$?
    if [ $code -eq 124 ]; then note pass "window: stayed open 8 s"
    else note FAIL "window: ended with code $code, see $logs/window.log"; failed=1; fi
fi

printf '%s' "$report"
if [ $failed -eq 0 ]; then echo "PASSED $commit"; else echo "FAILED $commit"; fi
exit $failed
