# Block

A macOS menu bar app that blocks the sites you list, only in the browsers you pick.

Once a second, while blocking is on, Block reads the tab URLs of each picked browser that is running. A tab on a blocked site is sent to a bundled "blocked" page. Supported browsers are Safari, Chrome, Brave, Edge, Vivaldi, Opera and Arc. Firefox has no scriptable tab access, so it is not supported.

## Install

```sh
brew tap li-brandon/tap
brew trust --cask li-brandon/tap/block
brew install --cask block
```

Or download the .dmg from the [latest release](https://github.com/li-brandon/block/releases/latest), open it and drag Block into Applications.

## Build

Requires macOS 14 or later, Xcode, and [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
xcodegen
xcodebuild -scheme Block -destination 'platform=macOS' -derivedDataPath build test
open build/Build/Products/Debug/Block.app
```

## Make an installer

```sh
scripts/make-dmg.sh
```

This builds a universal (Apple Silicon and Intel) Release copy and writes `build/Block-<version>.dmg`. On the other Mac, open the .dmg and drag Block into Applications.

The app is not notarized, so the first launch is blocked. To allow it, open System Settings, Privacy & Security, and click Open Anyway next to the Block message. Or run `xattr -dr com.apple.quarantine /Applications/Block.app`.

## Permissions

The first time Block reads a browser's tabs, macOS asks whether Block may control that browser. If you decline, the browser's icon shows an orange dot. Click the dot to open System Settings, Privacy & Security, Automation, and allow it there.

Builds are signed ad hoc, so macOS ties the permission to each build. After a rebuild it asks again, or shows the dot. To clear old entries, run `tccutil reset AppleEvents dev.block.Block`.
