#!/bin/sh
# Fetches Blood's official UI packages, unmodified, into ./pkg at the pinned v0.0.23 commit.
#
# Why not `Dep { source: .Blood }`: Blood 0.0.23 compiles downloaded packages with inline assembly
# disabled, and pkg/ui's Linux window host needs one `__asm__` directive (ui_linux.h,
# UI_LINUX_DEP_LIB), so the build is refused. Workspace members are trusted as the project's own
# source, so the same files build from here. See docs/architecture.md.
set -eu

commit=f3fc22cb0beab5bef698feaf274a7d472deb61af # tag v0.0.23
repo=https://github.com/anomalyco/blood.git

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
stamp="$root/pkg/.blood-commit"

if [ -f "$stamp" ] && [ "$(cat "$stamp")" = "$commit" ]; then
  echo "pkg/ already holds Blood $commit"
  exit 0
fi
if [ -e "$root/pkg" ]; then
  echo "error: $root/pkg exists but isn't at $commit; move it away and run this again" >&2
  exit 1
fi

work=$(mktemp -d "$root/.fetch-blood.XXXXXX")
trap 'rm -rf "$work"' EXIT
git init -q "$work"
git -C "$work" remote add origin "$repo"
git -C "$work" sparse-checkout set --no-cone /LICENSE /THIRD-PARTY-NOTICES.md /pkg/abi/ /pkg/ui/ /pkg/verify/
git -C "$work" fetch -q --depth 1 --filter=blob:none origin "$commit"
git -C "$work" -c advice.detachedHead=false checkout -q FETCH_HEAD
got=$(git -C "$work" rev-parse HEAD)
[ "$got" = "$commit" ] || { echo "error: fetched $got, expected $commit" >&2; exit 1; }

cp "$work/LICENSE" "$work/pkg/BLOOD-LICENSE"
cp "$work/THIRD-PARTY-NOTICES.md" "$work/pkg/BLOOD-THIRD-PARTY-NOTICES.md"
printf '%s\n' "$commit" > "$work/pkg/.blood-commit"
mv "$work/pkg" "$root/pkg"
echo "fetched Blood UI packages at $commit into pkg/"
