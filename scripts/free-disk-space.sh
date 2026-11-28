#!/bin/bash
# Reclaim space for Xcode indexing (safe dev caches only).
set -euo pipefail

echo "Before:" && df -h /System/Volumes/Data | tail -1

# Uncomment after quitting Xcode if you want the full dev cleanup:
# rm -rf "${HOME}/Library/Developer/Xcode/DerivedData"/*
# rm -rf "${HOME}/Library/Developer/CoreSimulator/Caches"/*
# xcrun simctl delete unavailable

rm -rf "$(dirname "$0")/../ios/.derivedData" 2>/dev/null || true
rm -rf "$(dirname "$0")/../AirDayCore/.build" 2>/dev/null || true

echo "After:" && df -h /System/Volumes/Data | tail -1
echo ""
echo "If you still need 15–20 GB, use  → System Settings → General → Storage:"
echo "  - Empty Trash"
echo "  - Large Files / Downloads"
echo "  - Remove unused Applications"
echo "  - iOS Files / device backups (if any)"
echo ""
echo "Optional (removes ALL simulator app data, keeps runtimes):"
echo "  xcrun simctl erase all"