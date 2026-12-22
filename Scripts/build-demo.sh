#!/bin/bash
# usage: Scripts/build-demo.sh [extra xcodebuild args]
# Builds the demo app for the iOS Simulator into Demo/DerivedData (product: Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app).
cd "$(dirname "$0")/.." || exit 1
xcodebuild build -quiet -project Demo/ZTronTabViewDemo.xcodeproj -scheme ZTronTabViewDemo \
  -destination "generic/platform=iOS Simulator" -derivedDataPath Demo/DerivedData CODE_SIGNING_ALLOWED=NO "$@" 2>&1 \
  | grep -v "^$" | grep -vi "warning: .*AppIntents\|note:" || true
test -d Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app
