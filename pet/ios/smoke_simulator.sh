#!/usr/bin/env bash
set -euo pipefail

app="generated/build/ios/iphonesimulator/Runner.app"
bundle_id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")
case "$bundle_id" in
  com.aivexus.*) ;;
  *) printf 'Unexpected bundle ID: %s\n' "$bundle_id" >&2; exit 1 ;;
esac
test "$(/usr/libexec/PlistBuddy -c 'Print CFBundleDisplayName' "$app/Info.plist")" = 'AIVEXUS Pet'
mkdir -p ios-artifacts
sim_udid=$(xcrun simctl list devices available --json | python3 -c '
import json
import sys
devices = json.load(sys.stdin)["devices"]
for runtime, entries in reversed(list(devices.items())):
    if ".iOS-" not in runtime:
        continue
    for device in entries:
        if device["isAvailable"] and device["name"].startswith("iPhone") and device["state"] == "Shutdown":
            print(device["udid"])
            raise SystemExit(0)
raise SystemExit("No shutdown iPhone simulator is available on this runner")
')
trap 'xcrun simctl shutdown "$sim_udid" >/dev/null 2>&1 || true' EXIT

xcrun simctl boot "$sim_udid"
xcrun simctl bootstatus "$sim_udid" -b
xcrun simctl install "$sim_udid" "$app"
launch=$(xcrun simctl launch "$sim_udid" "$bundle_id")
printf '%s\n' "$launch"
pid=${launch##*: }
case "$pid" in
  ''|*[!0-9]*) printf 'Simulator did not report a PID\n' >&2; exit 1 ;;
esac
sleep 5
kill -0 "$pid"
xcrun simctl io "$sim_udid" screenshot ios-artifacts/first-launch.png
ditto -c -k --sequesterRsrc --keepParent "$app" ios-artifacts/AIVEXUS-Pet-iOS-Simulator.zip
