#!/bin/sh
# Downloads the official wgpu-native release that Blood 0.0.23's ui package needs into ./.deps,
# checking it against a pinned SHA-256. Nothing is installed system-wide.
set -eu

version=v29.0.1.1
zip=wgpu-linux-x86_64-release.zip
sha256=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
dest="$root/.deps/wgpu-native-$version"

if [ -f "$dest/lib/libwgpu_native.so" ]; then
  echo ".deps/ already holds wgpu-native $version"
  exit 0
fi
[ "$(uname -m)" = x86_64 ] || { echo "error: this script only knows the x86_64 release" >&2; exit 1; }

mkdir -p "$root/.deps"
work=$(mktemp -d "$root/.deps/.fetch.XXXXXX")
trap 'rm -rf "$work"' EXIT
curl -fsSL -o "$work/$zip" "https://github.com/gfx-rs/wgpu-native/releases/download/$version/$zip"
echo "$sha256  $work/$zip" | sha256sum -c - >/dev/null || { echo "error: checksum mismatch for $zip" >&2; exit 1; }
mkdir "$work/out"
bsdtar -xf "$work/$zip" -C "$work/out" 2>/dev/null || unzip -q "$work/$zip" -d "$work/out"
mv "$work/out" "$dest"
echo "fetched wgpu-native $version into .deps/"
