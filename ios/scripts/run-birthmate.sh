#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UDID="4625AE63-237E-42D5-BF3D-9BD554ACB589"
DERIVED="$ROOT/.derivedData"

xcodebuild \
  -project "$ROOT/AirDay.xcodeproj" \
  -scheme AirDay \
  -configuration Debug \
  -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath "$DERIVED" \
  build

APP="$DERIVED/Build/Products/Debug-iphonesimulator/AirDay.app"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl install "$UDID" "$APP"
xcrun simctl launch "$UDID" com.airday.app