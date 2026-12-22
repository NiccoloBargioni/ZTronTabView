#!/bin/bash
# usage: Scripts/parity/dump-sweep-ipad-narrow.sh <udid> <outdir>
# The smallest pages of the iPad top bar: twelve tabs hosted in 560 to 400 pt (still a regular width class).
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?outdir}"; mkdir -p "$out"
export ZT_SKIP_INSTALL=1 ZT_APPEARANCE=light
for w in 560 500 450 400; do Scripts/parity/dump.sh "$udid" "$out/n12-w$w.txt" -ZTEngine native -ZTTabs 12 -ZTWidth $w; done
Scripts/parity/dump.sh "$udid" "$out/n3-w400.txt" -ZTEngine native -ZTTabs 3 -ZTWidth 400
Scripts/parity/dump.sh "$udid" "$out/n12-sel7.txt" -ZTEngine native -ZTTabs 12 -ZTSelect 7
echo NARROW-SWEEP-DONE
