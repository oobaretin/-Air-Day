#!/bin/bash
# Confirms Xcode scheme BlueprintIdentifier values match pbxproj native targets.
set -euo pipefail
ROOT="/Users/osagieobaretin/idea2/ios"
APP_ID=$(python3 - <<'PY'
import re, pathlib
p = pathlib.Path("/Users/osagieobaretin/idea2/ios/AirDay.xcodeproj/project.pbxproj").read_text()
m = re.search(r'(\w{24}) /\* AirDay \*/ = \{isa = PBXNativeTarget', p)
print(m.group(1) if m else "")
PY
)
WIDGET_ID=$(python3 - <<'PY'
import re, pathlib
p = pathlib.Path("/Users/osagieobaretin/idea2/ios/AirDay.xcodeproj/project.pbxproj").read_text()
m = re.search(r'(\w{24}) /\* AirDayWidget \*/ = \{isa = PBXNativeTarget', p)
print(m.group(1) if m else "")
PY
)
AIRDAY_IN_SCHEME=$(grep -c "$APP_ID" "$ROOT/AirDay.xcodeproj/xcshareddata/xcschemes/AirDay.xcscheme" || true)
WIDGET_IN_SCHEME=$(grep -c "$WIDGET_ID" "$ROOT/AirDay.xcodeproj/xcshareddata/xcschemes/AirDay.xcscheme" || true)
STALE_D50=$( { grep -h 'D50DD696D2C147D5894C5A46' "$ROOT/AirDay.xcodeproj/xcshareddata/xcschemes/"*.xcscheme 2>/dev/null || true; } | wc -l | tr -d ' ')
if [ -z "$APP_ID" ] || [ -z "$WIDGET_ID" ]; then
  echo "Could not read target IDs from project.pbxproj"
  exit 1
fi
if [ "$AIRDAY_IN_SCHEME" -lt 1 ] || [ "$WIDGET_IN_SCHEME" -lt 1 ]; then
  echo "Scheme does not reference current targets (app refs=$AIRDAY_IN_SCHEME widget refs=$WIDGET_IN_SCHEME)"
  echo "Re-run: python3 ios/tools/generate_xcodeproj.py"
  exit 1
fi
if [ "$STALE_D50" != "0" ]; then
  echo "STALE scheme UUIDs still present (D50DD696...)"
  exit 1
fi
echo "Scheme targets OK (app=$APP_ID widget=$WIDGET_ID)"