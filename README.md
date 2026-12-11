# Block

A macOS menu bar app that blocks the sites you list, only in the browsers you pick.

Once a second, while blocking is on, Block reads the tab URLs of each picked browser that is running. A tab on a blocked site is sent to a bundled "blocked" page. Supported browsers are Safari, Chrome, Brave, Edge, Vivaldi, Opera and Arc. Firefox has no scriptable tab access, so it is not supported.

## Build

Requires macOS 14 or later, Xcode, and [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
xcodegen
xcodebuild -scheme Block -destination 'platform=macOS' -derivedDataPath build test
open build/Build/Products/Debug/Block.app
```

## Permissions

The first time Block reads a browser's tabs, macOS asks whether Block may control that browser. If you decline, the browser's icon shows an orange dot. Click the dot to open System Settings, Privacy & Security, Automation, and allow it there.

Builds are signed ad hoc, so macOS ties the permission to each build. After a rebuild it asks again, or shows the dot. To clear old entries, run `tccutil reset AppleEvents dev.block.Block`.
