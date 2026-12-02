#!/usr/bin/env bash
set -euo pipefail

VERSION="${VERSION:-1.0.0}"
SIGN_IDENTITY="${CODESIGN_IDENTITY:--}"
TEAM_ID="${DEVELOPMENT_TEAM:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"

DERIVED_DATA="build/DerivedData"
DIST_DIR="dist"
APP_NAME="TUIWorldClock.app"
APP_SRC="${DERIVED_DATA}/Build/Products/Release/${APP_NAME}"
ZIP_OUT="${DIST_DIR}/TUIWorldClock-${VERSION}-macos-universal.zip"
DMG_OUT="${DIST_DIR}/TUIWorldClock-${VERSION}-macos-universal.dmg"

rm -rf "${DIST_DIR}"
mkdir -p "${DIST_DIR}"

echo "==> Running unit tests..."
xcodebuild \
  -project TUIWorldClock.xcodeproj \
  -scheme TUIWorldClock \
  -destination "platform=macOS" \
  -derivedDataPath "${DERIVED_DATA}" \
  test

echo "==> Building universal Release binary (arm64 + x86_64)..."
xcodebuild \
  -project TUIWorldClock.xcodeproj \
  -scheme TUIWorldClock \
  -configuration Release \
  -derivedDataPath "${DERIVED_DATA}" \
  ARCHS="arm64 x86_64" \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_IDENTITY="${SIGN_IDENTITY}" \
  DEVELOPMENT_TEAM="${TEAM_ID}" \
  MARKETING_VERSION="${VERSION}" \
  build

cp -R "${APP_SRC}" "${DIST_DIR}/${APP_NAME}"

if [[ -n "${NOTARY_PROFILE}" && "${SIGN_IDENTITY}" != "-" ]]; then
  echo "==> Submitting for Apple notarization (profile: ${NOTARY_PROFILE})..."
  ditto -c -k --keepParent "${DIST_DIR}/${APP_NAME}" "${ZIP_OUT}"
  xcrun notarytool submit "${ZIP_OUT}" --keychain-profile "${NOTARY_PROFILE}" --wait
  xcrun stapler staple "${DIST_DIR}/${APP_NAME}"
fi

echo "==> Packaging ZIP and DMG..."
rm -f "${ZIP_OUT}" "${DMG_OUT}"
ditto -c -k --keepParent "${DIST_DIR}/${APP_NAME}" "${ZIP_OUT}"

DMG_STAGE="build/dmg-stage"
rm -rf "${DMG_STAGE}"
mkdir -p "${DMG_STAGE}"
cp -R "${DIST_DIR}/${APP_NAME}" "${DMG_STAGE}/"
ln -s /Applications "${DMG_STAGE}/Applications"
hdiutil create -volname "TUI World Clock" -srcfolder "${DMG_STAGE}" -ov -format UDZO "${DMG_OUT}"

shasum -a 256 "${ZIP_OUT}" "${DMG_OUT}" > "${DIST_DIR}/SHA256SUMS.txt"

echo "==> Release artifacts ready in ${DIST_DIR}/:"
ls -lh "${DIST_DIR}"
