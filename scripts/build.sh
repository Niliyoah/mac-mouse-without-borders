#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product MWBMacClientApp
rel="$(swift build -c release --show-bin-path)"
app="dist/无界鼠标.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$rel/MWBMacClientApp" "$app/Contents/MacOS/"
cp App/Info.plist "$app/Contents/"
cp App/AppIcon.icns LICENSE LICENSES/PowerToys.txt "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign "${SIGN_IDENTITY:--}" "$app"
codesign --verify --strict --verbose=2 "$app"
echo "$PWD/$app"
