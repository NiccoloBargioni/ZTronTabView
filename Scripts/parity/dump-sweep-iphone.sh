#!/bin/bash
# usage: Scripts/parity/dump-sweep-iphone.sh <udid> <outdir>
# Dumps the native bar's view hierarchy for several tab counts and container widths on one simulator.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?outdir}"; mkdir -p "$out"
export ZT_SKIP_INSTALL=1
xcrun simctl install "$udid" Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app || exit 1
export ZT_APPEARANCE=light
for n in 2 3 4 5 6 7; do Scripts/parity/dump.sh "$udid" "$out/n$n.txt" -ZTEngine native -ZTTabs $n; done
for w in 300 320 340 360 375 385; do
  Scripts/parity/dump.sh "$udid" "$out/n5-w$w.txt" -ZTEngine native -ZTTabs 5 -ZTWidth $w
  Scripts/parity/dump.sh "$udid" "$out/n4-w$w.txt" -ZTEngine native -ZTTabs 4 -ZTWidth $w
done
for w in 260 280 300 310; do Scripts/parity/dump.sh "$udid" "$out/n3-w$w.txt" -ZTEngine native -ZTTabs 3 -ZTWidth $w; done
for w in 200 220; do Scripts/parity/dump.sh "$udid" "$out/n2-w$w.txt" -ZTEngine native -ZTTabs 2 -ZTWidth $w; done
Scripts/parity/dump.sh "$udid" "$out/n4-search.txt" -ZTEngine native -ZTTabs 4 -ZTSearch 1
Scripts/parity/dump.sh "$udid" "$out/n5-search.txt" -ZTEngine native -ZTTabs 5 -ZTSearch 1
Scripts/parity/dump.sh "$udid" "$out/n5-badge.txt" -ZTEngine native -ZTTabs 5 -ZTBadge 1
Scripts/parity/dump.sh "$udid" "$out/n5-sel2.txt" -ZTEngine native -ZTTabs 5 -ZTSelect 2
Scripts/parity/dump.sh "$udid" "$out/n5-list.txt" -ZTEngine native -ZTTabs 5 -ZTBackground list
ZT_APPEARANCE=dark Scripts/parity/dump.sh "$udid" "$out/n5-dark.txt" -ZTEngine native -ZTTabs 5
xcrun simctl ui "$udid" appearance light >/dev/null
echo SWEEP-DONE
