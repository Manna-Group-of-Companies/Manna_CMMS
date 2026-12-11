#!/bin/sh
# Builds the App Store upload (.ipa) for Manna CMMS. Mac only, with Xcode.
#
#   sh tool/build_ipa.sh                     version and build from pubspec.yaml
#   sh tool/build_ipa.sh --build-number 12   same version, next build number
#
# Anything after the script name is passed straight to `flutter build ipa`.
# The whole procedure, Apple's side included, is in docs/app-store.md.
set -e

cd "$(dirname "$0")/.."

if [ "$(uname)" != "Darwin" ]; then
  echo "An iOS build needs a Mac with Xcode. This is $(uname)." >&2
  exit 1
fi

# The app asks for location only while it is open, at an attendance punch.
# Without this the location plugin also compiles in the call that asks for
# "Always" access, and Apple then wants a reason for something the app never
# does. Read by geolocator_apple's Package.swift.
export BYPASS_PERMISSION_LOCATION_ALWAYS=1

# From clean, so that setting above is certain to reach the plugin and nothing
# is left over from a debug run.
flutter clean
flutter pub get
flutter build ipa --release "$@"

echo
echo "Built: $(pwd)/build/ios/ipa/"
ls build/ios/ipa/*.ipa 2>/dev/null || true
echo "Upload it with the Transporter app - see docs/app-store.md."
