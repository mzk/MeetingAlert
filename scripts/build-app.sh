#!/bin/bash
# Builds build/MeetingAlert.app (and build/MeetingAlert.zip).
#   ./scripts/build-app.sh            build only
#   ./scripts/build-app.sh --install  build, copy to /Applications and launch
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v swift >/dev/null 2>&1; then
  echo "Swift not found. Install Xcode Command Line Tools: xcode-select --install"
  exit 1
fi

APP="MeetingAlert.app"
OUT="build/$APP"

echo "→ Building (release)…"
swift build -c release
BIN="$(swift build -c release --show-bin-path)/MeetingAlert"

echo "→ Creating app bundle…"
rm -rf build
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
cp "$BIN" "$OUT/Contents/MacOS/MeetingAlert"
cp App/Info.plist "$OUT/Contents/Info.plist"
cp -R App/*.lproj "$OUT/Contents/Resources/"

echo "→ Signing (ad-hoc)…"
codesign --force --deep --sign - "$OUT"

ditto -c -k --keepParent "$OUT" build/MeetingAlert.zip
echo "✓ $OUT"

if [[ "${1:-}" == "--install" ]]; then
  echo "→ Installing to /Applications…"
  pkill -x MeetingAlert 2>/dev/null || true
  rm -rf "/Applications/$APP"
  ditto "$OUT" "/Applications/$APP"
  open "/Applications/$APP"
  echo "✓ Installed. Look for 📅 in the menu bar."
fi
