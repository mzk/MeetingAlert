#!/bin/bash
# Shortcut: build MeetingAlert, install to /Applications and launch.
exec bash "$(dirname "$0")/scripts/build-app.sh" --install
