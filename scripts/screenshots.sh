#!/bin/bash
# Renders the README screenshots into docs/screenshots (uses the app's own views, no permissions needed).
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release
"$(swift build -c release --show-bin-path)/MeetingAlert" --render-screenshots docs/screenshots
