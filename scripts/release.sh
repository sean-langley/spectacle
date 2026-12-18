#!/bin/bash
# Local signing is intentionally opt-in per checkout. Never silently switch identities.
set -euo pipefail
cd "$(dirname "$0")/.."
fail() { echo "$*" >&2; exit 1; }
mode=${1:-local}
case "$mode" in
  local)
    identity=$(git config --local --get spectacle.localSigningIdentity) ||
      fail "Set spectacle.localSigningIdentity in this checkout to your signing certificate SHA-1."
    ;;
  notarized)
    identity=${DEVELOPER_ID_SHA1:?Provide the Developer ID Application certificate SHA-1}
    team=${APPLE_TEAM_ID:?Provide your Apple Developer team ID}
    profile=${NOTARY_PROFILE:?Provide your notarytool keychain profile name}
    [[ "$team" =~ ^[A-Z0-9]{10}$ ]] || fail "Invalid team ID"
    ;;
  *) fail "Usage: scripts/release.sh [local|notarized]" ;;
esac
[[ "$identity" =~ ^[a-fA-F0-9]{40}$ ]] || fail "Invalid certificate fingerprint"
identity=$(echo "$identity" | tr '[:lower:]' '[:upper:]')
signer=$(security find-identity -p codesigning | awk -v id="$identity" '$2 == id {print}')
[[ -n "$signer" ]] || fail "Signing identity unavailable. Restore the original identity before updating."
if [[ "$mode" == notarized ]]; then
  [[ "$signer" == *"Developer ID Application:"*"($team)"* ]] || fail "Wrong Developer ID or team"
  xcrun notarytool history --keychain-profile "$profile" >/dev/null
fi

mkdir -p build/releases
stage=$(mktemp -d "$PWD/build/release.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
xcodebuild -project Spectacle.xcodeproj -scheme Spectacle -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build/ReleaseData build
app="$stage/Spectacle.app"
ditto build/ReleaseData/Build/Products/Release/Spectacle.app "$app"
plist="$app/Contents/Info.plist"
bundle=io.github.sean-langley.Spectacle
[[ "$(plutil -extract CFBundleIdentifier raw "$plist")" == "$bundle" ]] || fail "Bundle ID changed"
version=$(plutil -extract CFBundleShortVersionString raw "$plist")
if [[ "$mode" == local ]]; then
  codesign --force --sign "$identity" --options runtime --timestamp=none "$app"
  requirement="identifier \"$bundle\" and certificate leaf = H\"$identity\""
else
  codesign --force --sign "$identity" --options runtime --timestamp "$app"
  requirement="identifier \"$bundle\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists"
fi
codesign --verify --all-architectures --strict -R="$requirement" "$app"
codesign -d -r- "$app"
scripts/verify.sh "$app"
if [[ "$mode" == notarized ]]; then
  ditto -c -k --keepParent "$app" "$stage/submission.zip"
  xcrun notarytool submit "$stage/submission.zip" --keychain-profile "$profile" \
    --wait --output-format json > "$stage/result.json"
  cat "$stage/result.json"
  [[ "$(plutil -extract status raw "$stage/result.json")" == Accepted ]] || fail "Apple did not accept the submission"
  xcrun stapler staple "$app"
  xcrun stapler validate "$app"
  spctl --assess --type execute --verbose "$app"
fi
archive="build/releases/Spectacle-$version-$mode.zip"
ditto -c -k --keepParent "$app" "$stage/release.zip"
mv "$stage/release.zip" "$archive"
echo "$archive"
