#!/bin/bash
# usage: Scripts/test-ui.sh [simulator name] [extra xcodebuild args]
# Runs the demo's UI tests (XCUITest) on a booted or bootable simulator; default: iPhone 15 on the newest runtime.
cd "$(dirname "$0")/.." || exit 1
name="${1:-iPhone 15}"; shift
xcodebuild test -quiet -project Demo/ZTronTabViewDemo.xcodeproj -scheme ZTronTabViewDemo \
  -destination "platform=iOS Simulator,name=$name" -derivedDataPath Demo/DerivedData CODE_SIGNING_ALLOWED=NO "$@"
