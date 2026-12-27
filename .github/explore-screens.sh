#!/bin/bash
# Temporary: photographs Explore's states for claude/project-thread-3x9td6.
set -u
out=screens
app=com.joaodibba.matcha12
mkdir -p "$out"

shot() {
  sleep "${2:-2}"
  xcrun simctl io "$UDID" screenshot "$out/$1.png" >/dev/null 2>&1
  axe describe-ui --minimal-keys --udid "$UDID" >"$out/$1.json" 2>"$out/$1.err"
  jq -r --arg shot "$1" '.. | objects | select(.AXLabel? != null and .AXLabel != "") | "UI \($shot) \(.role // .type) \(.AXLabel | .[0:50]) = \(.AXValue // "" | tostring | .[0:40]) \(.AXFrame // "")"' "$out/$1.json" | head -60
}
tap() { echo "tap $*"; axe tap "$@" --wait-timeout 5 --udid "$UDID" || echo "FAILED tap $*"; }
swipe() {
  echo "swipe $*"
  axe swipe --start-x "$1" --start-y "$2" --end-x "$3" --end-y "$4" --udid "$UDID" || echo "FAILED swipe $*"
}
launch() {
  xcrun simctl terminate "$UDID" "$app" 2>/dev/null
  xcrun simctl launch "$UDID" "$app" -sampleScenario normal -hasCompletedOnboarding YES
  sleep 6
  tap --label Explore
}

xcrun simctl install "$UDID" "$(find DerivedData/Build/Products -maxdepth 2 -name 'Matcha*.app' -path '*iphonesimulator*' | head -1)"
xcrun simctl privacy "$UDID" grant location "$app"
xcrun simctl location "$UDID" set 38.7139,-9.1450
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryLevel 100
axe displays --udid "$UDID"
xcrun simctl spawn "$UDID" log stream --style compact --predicate 'process == "Matcha"' >"$out/app.log" 2>&1 &
logger=$!

launch
shot 01-resting 8
swipe 340 640 60 640
shot 02-shelf-scrolled-sideways
swipe 200 600 200 200
shot 03-raised
swipe 200 700 200 300
shot 04-raised-scrolled
tap --label "Show map"
shot 05-lowered-by-handle
swipe 200 600 200 480
shot 06-short-drag
tap --label "Show list"
shot 07-raised-by-handle
swipe 200 300 200 750
shot 08-pulled-down

tap --element-type SearchField --label "Search restaurants"
shot 09-search-page
axe type 'sea' --udid "$UDID"
shot 10-suggestions
axe key 40 --udid "$UDID"
shot 11-submitted 3
tap --label Close
shot 12-search-closed

xcrun simctl ui "$UDID" appearance dark
launch
shot 13-dark-resting 5
swipe 200 600 200 200
shot 14-dark-raised
xcrun simctl ui "$UDID" appearance light
xcrun simctl ui "$UDID" content_size accessibility-large
launch
shot 15-large-text 5
xcrun simctl ui "$UDID" content_size large

kill "$logger"
echo "cycles: $(grep -c 'AttributeGraph: cycle' "$out/app.log")"
ls "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -i matcha
exit 0
