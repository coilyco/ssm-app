#!/usr/bin/env bash
# Build the app and zip it for a release. Usage: VERSION=x.y.z scripts/package.sh
# Writes dist/SSM-<version>-universal.zip and its .sha256, and prints the zip path.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
: "${VERSION:?set VERSION to the release version, for example 0.1.0}"
zip="$root/dist/SSM-${VERSION}-universal.zip"

VERSION="$VERSION" bash "$root/build-app.sh" --no-open
# The release claim is both slices, so read them back before zipping.
info="$(lipo -info "$root/.build/SSM.app/Contents/MacOS/SSM")"
echo "$info" >&2
for arch in arm64 x86_64; do
  [[ "$info" == *"$arch"* ]] || { echo "package: the binary lacks $arch: $info" >&2; exit 1; }
done
mkdir -p "$root/dist"
rm -f "$zip" "$zip.sha256"
ditto -c -k --keepParent "$root/.build/SSM.app" "$zip"
(cd "$root/dist" && shasum -a 256 "$(basename "$zip")" > "$(basename "$zip").sha256")
echo "$zip"
