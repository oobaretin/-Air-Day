#!/usr/bin/env bash
# Save a PNG from the booted iOS Simulator (App Store screenshot workflow).
# Usage: ./ios/scripts/capture-app-store-screenshot.sh [filename]
# Example: ./ios/scripts/capture-app-store-screenshot.sh 03-places.png

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT_DIR="$ROOT/docs/screenshots"
mkdir -p "$OUT_DIR"

NAME="${1:-screenshot-$(date +%Y%m%d-%H%M%S).png}"
case "$NAME" in
  *.png) ;;
  *) NAME="${NAME}.png" ;;
esac

DEST="$OUT_DIR/$NAME"

if ! xcrun simctl list devices booted 2>/dev/null | grep -q Booted; then
  echo "No booted simulator. Run the AirDay scheme on iPhone 15/16 Pro Max first." >&2
  exit 1
fi

xcrun simctl io booted screenshot "$DEST"
echo "Saved $DEST"
file "$DEST" 2>/dev/null || true