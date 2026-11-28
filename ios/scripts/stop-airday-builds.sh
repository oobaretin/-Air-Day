#!/bin/bash
# Clears stuck AirDay builds, installs, and debugger attaches (Xcode activity viewer pile-up).
set -euo pipefail

pkill -x XCBBuildService 2>/dev/null || true
pkill -f 'xcodebuild.*AirDay' 2>/dev/null || true
pkill -f 'lldb-rpc-server' 2>/dev/null || true
pkill -f 'debugserver' 2>/dev/null || true
pkill -f 'simctl install' 2>/dev/null || true

UDID="4625AE63-237E-42D5-BF3D-9BD554ACB589"
if xcrun simctl list devices booted 2>/dev/null | grep -q "$UDID"; then
  xcrun simctl shutdown "$UDID" 2>/dev/null || true
  sleep 2
  xcrun simctl boot "$UDID" 2>/dev/null || true
fi

echo "Stopped AirDay builds/debuggers. In Xcode: Product → Stop (⌘.), close the activity menu, wait 10s, then run once (⌘R)."