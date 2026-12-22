#!/bin/bash
# usage: Scripts/parity/capture.sh <udid> <out.png> [launch args...]
# Installs the built demo on the booted simulator <udid>, relaunches it with the launch args, waits ZT_SETTLE seconds
# (default 2.5) and saves a PNG screenshot. Set ZT_APPEARANCE=dark|light to switch the simulator appearance first.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?out.png}"; shift 2
app=Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app
bundle=dev.ztron.ZTronTabViewDemo
[ -n "$ZT_APPEARANCE" ] && xcrun simctl ui "$udid" appearance "$ZT_APPEARANCE" >/dev/null
xcrun simctl status_bar "$udid" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName "" >/dev/null 2>&1
[ "$ZT_SKIP_INSTALL" = 1 ] || xcrun simctl install "$udid" "$app"
xcrun simctl terminate "$udid" "$bundle" >/dev/null 2>&1
xcrun simctl launch "$udid" "$bundle" "$@" >/dev/null
sleep "${ZT_SETTLE:-2.5}"
mkdir -p "$(dirname "$out")"
xcrun simctl io "$udid" screenshot --type=png "$out" >/dev/null 2>&1 && echo "$out"
