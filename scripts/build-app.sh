#!/bin/bash
# Builds build/MeetingAlert.app and build/MeetingAlert.zip.
#   ./scripts/build-app.sh                       build for this Mac
#   ./scripts/build-app.sh --install             build, copy to /Applications and launch
#   ./scripts/build-app.sh --universal --dmg     Apple Silicon + Intel build, plus build/MeetingAlert.dmg
# VERSION=v1.2.0 sets the version shown in Finder / About.
set -euo pipefail
cd "$(dirname "$0")/.."

INSTALL=0; UNIVERSAL=0; DMG=0
for arg in "$@"; do
  case "$arg" in
    --install) INSTALL=1 ;;
    --universal) UNIVERSAL=1 ;;
    --dmg) DMG=1 ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

if ! command -v swift >/dev/null 2>&1; then
  echo "Swift not found. Install Xcode Command Line Tools: xcode-select --install"
  exit 1
fi

ARCH_ARGS=()
if [[ $UNIVERSAL == 1 ]]; then ARCH_ARGS=(--arch arm64 --arch x86_64); fi

APP="MeetingAlert.app"
OUT="build/$APP"

echo "→ Building (release)…"
swift build -c release ${ARCH_ARGS[@]+"${ARCH_ARGS[@]}"}
BIN="$(swift build -c release ${ARCH_ARGS[@]+"${ARCH_ARGS[@]}"} --show-bin-path)/MeetingAlert"

echo "→ Creating app bundle…"
rm -rf build
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
cp "$BIN" "$OUT/Contents/MacOS/MeetingAlert"
cp App/Info.plist "$OUT/Contents/Info.plist"
cp -R App/*.lproj "$OUT/Contents/Resources/"

# Without VERSION, use the latest git tag, so local builds compare correctly with releases.
if [[ -z "${VERSION:-}" ]]; then
  VERSION="$(git describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null || true)"
fi
if [[ -n "${VERSION:-}" ]]; then
  plutil -replace CFBundleShortVersionString -string "${VERSION#v}" "$OUT/Contents/Info.plist"
  plutil -replace CFBundleVersion -string "${GITHUB_RUN_NUMBER:-1}" "$OUT/Contents/Info.plist"
fi
lipo -info "$OUT/Contents/MacOS/MeetingAlert"

echo "→ Signing (ad-hoc, hardened runtime, App Sandbox)…"
# Sandbox + hardened runtime: even a compromised build could not reach the network or your files.
# NO_SANDBOX=1 skips both (for debugging only).
if [[ "${NO_SANDBOX:-}" == "1" ]]; then
  codesign --force --sign - "$OUT"
else
  codesign --force --sign - --options runtime --entitlements App/MeetingAlert.entitlements "$OUT"
fi
codesign --verify --strict "$OUT"

ditto -c -k --keepParent "$OUT" build/MeetingAlert.zip
echo "✓ build/MeetingAlert.zip"

if [[ $DMG == 1 ]]; then
  echo "→ Creating disk image…"
  mkdir -p build/dmg
  ditto "$OUT" "build/dmg/$APP"
  ln -s /Applications build/dmg/Applications
  hdiutil create -volname MeetingAlert -srcfolder build/dmg -ov -format UDZO build/MeetingAlert.dmg >/dev/null
  rm -rf build/dmg
  echo "✓ build/MeetingAlert.dmg"
fi

if [[ $INSTALL == 1 ]]; then
  echo "→ Installing to /Applications…"
  pkill -x MeetingAlert 2>/dev/null || true
  rm -rf "/Applications/$APP"
  ditto "$OUT" "/Applications/$APP"
  open "/Applications/$APP"
  echo "✓ Installed. Look for 📅 in the menu bar."
fi
