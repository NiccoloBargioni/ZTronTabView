#!/bin/bash
# usage: Scripts/parity/dump.sh <udid> <out.txt> [launch args...]
# Relaunches the demo with -ZTDump 1 and copies the view-hierarchy dump it writes (frames, fonts, colours, effects
# of every view) to <out.txt>. ZT_APPEARANCE=dark|light switches the appearance; ZT_SKIP_INSTALL=1 skips the install.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?out.txt}"; shift 2
app=Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app
bundle=dev.ztron.ZTronTabViewDemo
[ -n "$ZT_APPEARANCE" ] && xcrun simctl ui "$udid" appearance "$ZT_APPEARANCE" >/dev/null
[ "$ZT_SKIP_INSTALL" = 1 ] || xcrun simctl install "$udid" "$app"
container=$(xcrun simctl get_app_container "$udid" "$bundle" data) || exit 1
rm -f "$container/Documents/dump.txt"
xcrun simctl terminate "$udid" "$bundle" >/dev/null 2>&1
xcrun simctl launch "$udid" "$bundle" -ZTDump 1 "$@" >/dev/null
for _ in $(seq 1 "${ZT_WAIT:-60}"); do [ -f "$container/Documents/dump.txt" ] && break; sleep 0.5; done
sleep 0.3
mkdir -p "$(dirname "$out")"
cp "$container/Documents/dump.txt" "$out" 2>/dev/null && echo "$out"
