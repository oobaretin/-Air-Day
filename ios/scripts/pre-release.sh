#!/usr/bin/env bash
# Quick pre-TestFlight gate: core tests, scheme sanity, iOS Simulator build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
IOS="$ROOT/ios"

echo "==> AirDayCore unit tests"
(cd "$ROOT/AirDayCore" && swift test)

echo "==> Xcode scheme targets"
"$IOS/scripts/verify-scheme-targets.sh"

echo "==> Build AirDay (iOS Simulator)"
(cd "$IOS" && xcodebuild -scheme AirDay -destination 'generic/platform=iOS Simulator' build)

echo "OK — ready for Archive when Developer account + signing are set."