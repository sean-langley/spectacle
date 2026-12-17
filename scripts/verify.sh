#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="${1:-build/Build/Products/Release/Spectacle.app}"
binary="$app/Contents/MacOS/Spectacle"
archs=$(lipo -archs "$binary")
for arch in arm64 x86_64; do
  [[ " $archs " == *" $arch "* ]] || { echo "Missing $arch" >&2; exit 1; }
done
xcrun vtool -show-build "$binary"
codesign --verify --all-architectures --strict --verbose=2 "$app"

# Exercise the packaged calculations without registering hotkeys or moving windows.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$app/Contents/Resources/Window Position Calculations" "$tmp/"
xcrun clang -fobjc-arc -ISpectacle/Sources -framework Foundation -framework CoreGraphics \
  -framework JavaScriptCore scripts/SmokeTests.m \
  Spectacle/Sources/Spectacle{JavaScriptEnvironment,WindowAction,WindowPositionCalculat{or,ionRegistry,ionResult}}.m \
  -o "$tmp/SmokeTests"
"$tmp/SmokeTests"
