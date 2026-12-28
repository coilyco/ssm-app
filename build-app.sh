#!/usr/bin/env bash
# Build SSM.app from the SwiftPM package. Usage: [VERSION=x.y.z] build-app.sh [--no-open]
# A universal binary (arm64, x86_64) from Command Line Tools. Ad-hoc signed.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app="$here/.build/SSM.app"
version="${VERSION:-0.0.0-dev}"

# One build per arch, joined with lipo, since that needs no Xcode. ARCHS overrides.
slices=()
for arch in ${ARCHS:-arm64 x86_64}; do
  triple="$arch-apple-macosx14.0"
  swift build -c release --package-path "$here" --product SsmApp --triple "$triple"
  slices+=("$(swift build -c release --package-path "$here" --triple "$triple" --show-bin-path)/SsmApp")
done

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${slices[@]}" -output "$app/Contents/MacOS/SSM"
# A committed .icns, since SwiftPM under Command Line Tools cannot build an asset catalog.
cp "$here/Resources/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>CFBundleName</key><string>SSM</string>
    <key>CFBundleDisplayName</key><string>SSM</string>
    <key>CFBundleIdentifier</key><string>me.coilysiren.ssm</string>
    <key>CFBundleExecutable</key><string>SSM</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${version}</string>
    <key>CFBundleVersion</key><string>${version}</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
  </dict>
</plist>
PLIST
codesign --force --sign - "$app"

echo "Built $app"
if [ "${1:-}" != "--no-open" ]; then
  open "$app"
fi
