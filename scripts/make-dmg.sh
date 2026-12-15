#!/bin/bash
# Builds a Release copy of Block and packages it as build/Block-<version>.dmg,
# with an Applications shortcut so it installs by drag and drop.
set -euo pipefail

cd "$(dirname "$0")/.."

xcodegen
xcodebuild -scheme Block -configuration Release -destination 'generic/platform=macOS' \
  -derivedDataPath build build

app="build/Build/Products/Release/Block.app"
version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")
dmg="build/Block-$version.dmg"

staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT
cp -R "$app" "$staging/"
ln -s /Applications "$staging/Applications"

rm -f "$dmg"
hdiutil create -volname "Block $version" -srcfolder "$staging" -fs HFS+ -format UDZO "$dmg"
echo "$dmg"
