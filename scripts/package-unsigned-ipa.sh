#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROJECT="Phone.xcodeproj"
SCHEME="Phone"
ARCHIVE="build/Phone.xcarchive"
DERIVED_DATA="build/DerivedData"
STAGING="build/ipa"
ARTIFACTS="artifacts"
BUILD_NUMBER="${GITHUB_RUN_NUMBER:-1}"

rm -rf "$ARCHIVE" "$STAGING"
mkdir -p build "$ARTIFACTS"

xcodebuild archive \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  2>&1 | tee build/archive.log

APP="$ARCHIVE/Products/Applications/Phone.app"
if [[ ! -d "$APP" ]]; then
  echo "error: archive did not contain Phone.app" >&2
  exit 1
fi

BUNDLE_ID="$(plutil -extract CFBundleIdentifier raw -o - "$APP/Info.plist")"
if [[ "$BUNDLE_ID" != "com.myphone.ios27" ]]; then
  echo "error: unexpected bundle identifier: $BUNDLE_ID" >&2
  exit 1
fi

VERSION="$(plutil -extract CFBundleShortVersionString raw -o - "$APP/Info.plist")"
NAME="Phone-unsigned-${VERSION}-${BUILD_NUMBER}"
IPA="$ROOT/$ARTIFACTS/$NAME.ipa"

mkdir -p "$STAGING/Payload"
ditto "$APP" "$STAGING/Payload/Phone.app"
(
  cd "$STAGING"
  ditto -c -k --sequesterRsrc --keepParent Payload "$IPA"
)

(
  cd "$ARTIFACTS"
  shasum -a 256 "$NAME.ipa" > "$NAME.ipa.sha256"
)
{
  echo "name=$NAME"
  echo "ipa=$IPA"
  echo "version=$VERSION"
  echo "bundle_id=$BUNDLE_ID"
  echo "commit=${GITHUB_SHA:-local}"
  echo "xcode=$(xcodebuild -version | tr '\n' ' ')"
} | tee "$ARTIFACTS/build-info.txt"

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "ipa=$IPA"
    echo "name=$NAME"
    echo "version=$VERSION"
  } >> "$GITHUB_OUTPUT"
fi
