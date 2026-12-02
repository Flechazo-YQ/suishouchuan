#!/bin/bash
set -euo pipefail
mkdir -p build
device=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; d=json.load(sys.stdin); print(next(x["udid"] for g in d["devices"].values() for x in g if x["name"]=="iPhone 18 Pro"))')
{
  xcrun simctl boot "$device" || true
  xcrun simctl bootstatus "$device" -b
  xcrun simctl status_bar "$device" override --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState discharging --batteryLevel 100
  xcrun simctl ui "$device" appearance dark
  xcrun simctl addmedia "$device" apps/ios/App/StoreArtworkFixtures/*.jpg
} > build/artwork-simulator.log 2>&1 &
simulator=$!
xcodebuild build-for-testing -project apps/ios/CommandV.xcodeproj -scheme CommandV \
  -destination "platform=iOS Simulator,id=$device" -derivedDataPath build/DerivedData \
  CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=YES \
  'CODE_SIGN_LOCAL_EXECUTION_IDENTITY=Ad Hoc' PROVISIONING_PROFILE_SPECIFIER= \
  AppIdentifierPrefix=65635WN76L. CURRENT_PROJECT_VERSION="${GITHUB_RUN_NUMBER:-1}" 2>&1 | tee build/ios-build.log
wait "$simulator"
xcodebuild test-without-building -project apps/ios/CommandV.xcodeproj -scheme CommandV \
  -destination "platform=iOS Simulator,id=$device" -parallel-testing-enabled NO \
  -only-testing:CommandVUITests/LaunchTests/testStoreArtwork \
  -derivedDataPath build/DerivedData -resultBundlePath build/ios-tests.xcresult 2>&1 | tee build/ios-test.log
xcrun xcresulttool get test-results summary --path build/ios-tests.xcresult > build/test-summary.json
