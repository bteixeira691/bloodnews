#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="$(sed -n 's/^pub const APP_VERSION: str = "\([^"]*\)".*/\1/p' model.blood | head -n1)"
if [[ -z "$VERSION" ]]; then
  echo "package-macos: could not read APP_VERSION from model.blood" >&2
  exit 1
fi

ARCH="$(uname -m)"
DIST="$ROOT/dist"
APP="$DIST/Bloodnews.app"
ZIP="$DIST/bloodnews-${VERSION}-macos-${ARCH}.zip"
IDENTITY="${CODESIGN_IDENTITY:--}"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$DIST"

echo "==> Building bloodnews ${VERSION} (${ARCH})"
blood build bloodnews.main -o "$APP/Contents/MacOS/bloodnews"
chmod 755 "$APP/Contents/MacOS/bloodnews"

cp packaging/macos/Info.plist "$APP/Contents/Info.plist"
cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${VERSION}" "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist" >/dev/null

if [[ "$IDENTITY" == "-" ]]; then
  if [[ "${REQUIRE_SIGNED:-0}" == "1" ]]; then
    echo "package-macos: REQUIRE_SIGNED=1 but CODESIGN_IDENTITY is not set" >&2
    exit 1
  fi
  echo "==> Ad-hoc signing (local use only; set CODESIGN_IDENTITY for distribution)"
  codesign --force --deep --sign - --timestamp=none "$APP"
else
  echo "==> Signing with ${IDENTITY} (hardened runtime)"
  codesign --force --deep --options runtime --timestamp --sign "$IDENTITY" "$APP"
fi

codesign --verify --deep --strict --verbose=2 "$APP"
"$APP/Contents/MacOS/bloodnews" --version

if [[ "$IDENTITY" != "-" ]]; then
  NOTARY_ZIP="$DIST/bloodnews-${VERSION}-macos-${ARCH}-notarize.zip"
  if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    echo "==> Notarizing with keychain profile ${NOTARY_PROFILE}"
    rm -f "$NOTARY_ZIP"
    ditto -c -k --keepParent "$APP" "$NOTARY_ZIP"
    xcrun notarytool submit "$NOTARY_ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
    rm -f "$NOTARY_ZIP"
    xcrun stapler staple "$APP"
    xcrun stapler validate "$APP"
  elif [[ -n "${NOTARY_APPLE_ID:-}" && -n "${NOTARY_TEAM_ID:-}" && -n "${NOTARY_PASSWORD:-}" ]]; then
    echo "==> Notarizing with Apple ID ${NOTARY_APPLE_ID}"
    rm -f "$NOTARY_ZIP"
    ditto -c -k --keepParent "$APP" "$NOTARY_ZIP"
    xcrun notarytool submit "$NOTARY_ZIP" --apple-id "$NOTARY_APPLE_ID" --team-id "$NOTARY_TEAM_ID" --password "$NOTARY_PASSWORD" --wait
    rm -f "$NOTARY_ZIP"
    xcrun stapler staple "$APP"
    xcrun stapler validate "$APP"
  elif [[ "${REQUIRE_NOTARIZED:-0}" == "1" ]]; then
    echo "package-macos: REQUIRE_NOTARIZED=1 but no notary credentials are configured" >&2
    exit 1
  else
    echo "==> Notarization skipped (set NOTARY_PROFILE or NOTARY_APPLE_ID/NOTARY_TEAM_ID/NOTARY_PASSWORD to enable)"
  fi
fi

codesign --verify --deep --strict --verbose=2 "$APP"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"
echo "==> Built $APP"
echo "==> Wrote $ZIP"
