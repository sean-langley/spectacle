# Spectacle for Intel and Apple silicon

This independent fork of [Spectacle](https://github.com/eczarny/spectacle) organizes macOS windows with keyboard shortcuts. Version 1.3.4 is a development build for macOS 13 and later. The Release app includes arm64 and x86_64 code.

## Build and verify

With full Xcode selected, run these commands from the repository root. The app uses system frameworks only.

```sh
xcodebuild -project Spectacle.xcodeproj -scheme Spectacle -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build build
./scripts/verify.sh
```

The script checks both architectures and the code signature, then exercises four window calculations using the bundled JavaScript on the host CPU. The historical SpectacleSpecs suite still requires the test dependencies in Cartfile.

## Sign updates

For personal builds, use the same dedicated local code signing certificate and bundle ID for every update. Set the certificate fingerprint once per checkout, then run the release script for each build. The certificate and private key must already exist in your keychain.

```sh
security find-identity -p codesigning
git config --local spectacle.localSigningIdentity YOUR_CERTIFICATE_SHA1
./scripts/release.sh local
```

Install the app from `build/releases/Spectacle-<version>-local.zip` in the same location each time. The first switch from ad hoc signing may require granting access again. A stable identity helps macOS recognize later versions. A self-signed build is for local use only and has no Apple notarization. Keep the original keychain identity. Creating another certificate with the same name changes the identity.

For distribution, use a Developer ID Application identity and a matching Apple notary service profile stored with `xcrun notarytool store-credentials`. Set `DEVELOPER_ID_SHA1`, `APPLE_TEAM_ID` and `NOTARY_PROFILE` in the environment, then run `./scripts/release.sh notarized`. This submits the signed app to Apple, checks acceptance, staples and validates the ticket, and runs Gatekeeper assessment before packaging. Switching to Developer ID may require fresh permission.

## Try the development build

1. Quit the original Spectacle so the two copies do not compete for global shortcuts.
2. Put `build/Build/Products/Release/Spectacle.app` in a stable location separate from the original, then open it. Direct Xcode builds use ad hoc signing. They have no Developer ID signature, notarization or automatic updates.
3. Click **Open System Settings** to jump to the permission pane. If Settings opens elsewhere, go to Privacy & Security and choose **Device Control and Data Access** on macOS 27 or later, or **Accessibility** on macOS 13–26. Turn on Spectacle and authenticate if asked. This grants broad control over other apps. If Spectacle is missing or appears twice, use **Show in Finder** in the guide to identify the running copy, then use **+** in Settings to select it. The guide closes when macOS reports access. Reopen Spectacle if prompted. Rebuilding can require granting access again.
4. In a resizable Finder window, try the left and right shortcuts, then undo. Check the menu bar preferences to see the active key bindings.

The fork uses `io.github.sean-langley.Spectacle` for preferences and stores shortcuts in `~/Library/Application Support/io.github.sean-langley.Spectacle/Shortcuts.json`. To reuse custom shortcuts, quit both apps and copy the original `~/Library/Application Support/Spectacle/Shortcuts.json` into the new folder, backing up any existing file first.

## Keyboard Shortcuts

Spectacle makes use of several [keyboard shortcuts][3] that trigger specific _window actions_. A window action is nothing more than a command that tells Spectacle how to change the size and/or position of a particular window.

A keyboard shortcut consists of one or more modifier keys paired with a character key. The common modifier keys Spectacle takes advantage of are:

| Symbol    | Key         |
|:---------:|:-----------:|
|  &#8984;  | Command Key |
|  &#8963;  | Control Key |
|  &#8997;  | Option Key  |
|  &#8679;  | Shift Key   |

The default keyboard shortcuts can be changed at any time. Use new key combinations to trigger window actions, or clear particular keyboard shortcuts to disable window actions entirely.

### Basic window actions

To move a window to the center of the screen use the &#8997;&#8984;C keyboard shortcut. Centered windows will __not__ have their size altered. Maximize a window using the &#8997;&#8984;F shortcut.

Windows can be moved to a number of predefined regions of the screen:

- _Move to the left half_ &#8212; &#8997;&#8984;&#8592;
- _Move to the right half_ &#8212; &#8997;&#8984;&#8594;
- _Move to the top half_ &#8212; &#8997;&#8984;&#8593;
- _Move to the bottom half_ &#8212; &#8997;&#8984;&#8595;
<br /><br />
- _Move to the upper left_ &#8212; &#8963;&#8984;&#8592;
- _Move to the lower left_ &#8212; &#8963;&#8679;&#8984;&#8592;
- _Move to the upper right_ &#8212; &#8963;&#8984;&#8594;
- _Move to the lower right_ &#8212; &#8963;&#8679;&#8984;&#8594;

Windows may also be resized between thirds using any of the shortcuts above. For example, to have a window resized between 1/3 and 2/3 of the left region of the screen simply activate the *left half* &#8997;&#8984;&#8592; keyboard shortcut more than once. Each time the shortcut is activated Spectacle will move the window between 1/3, 2/3, and back to 1/2 of the left side of the screen. This feature also applies to the upper left, lower left, upper right, and lower right shortcuts.

Spectacle can also move windows between horizontal and vertical thirds of the screen. The &#8963;&#8997;&#8594; keyboard shortcut will move a window to the next third of the screen, starting with the horizontal third region on the left of the screen. &#8963;&#8997;&#8592; will move a window to the previous third of the screen.

Resizing a window is just as easy. To make a window a bit larger use the &#8963;&#8997;&#8679;&#8594; keyboard shortcut; &#8963;&#8997;&#8679;&#8592; can be used to make a window smaller. Spectacle will always attempt to maintain contact between the edges of a window and the edges of the screen when resizing.

### Multiple displays

The &#8963;&#8997;&#8984;&#8594; keyboard shortcut will move a window to the next available display. &#8963;&#8997;&#8984;&#8592; can be used to move a window to the previous display.

### Window action history

Spectacle remembers where every window was prior to executing a window action. To undo a window action use the &#8997;&#8984;Z keyboard shortcut. Use the &#8997;&#8679;&#8984;Z shortcut to redo the window action once again.

## Common Issues

### Spectacle is requesting access to use accessibility features

Apple's [OS X Accessibility Protocol][4] makes Spectacle possible. This protocol allows assistive applications to _drive the user interface of another application running in OS X_. In order to do its job Spectacle must be granted access to use these accessibility features. Instructions to do so will be displayed if Spectacle determines it does not have sufficient privileges.

### Spectacle does not resize a particular window as expected

OS X allows applications to place constraints on the size of its windows. This allows application developers to design their user interfaces without needing to worry about supporting every possible window dimension. In these cases Spectacle will not be able to resize those windows to fit into the exact dimensions intended by the shortcut used.

As an example suppose a display has a 2880x1800 resolution and a window is being resized to fit the left half of the display. If the window has specified a minimum allowable width of 1600 pixels Spectacle will not be able to resize the window to fit the expected 1440 pixels. The constraints placed on windows will always be respected despite leading to potentially unexpected results; in this example Spectacle will resize the window's width to 1600 pixels.

### Spectacle behaves strangely with Terminal windows

Terminal (and other terminal emulation applications like iTerm 2) place constraints on how windows are resized so entire rows and columns are always visible. This behavior works great since it guarantees no rows or columns are truncated. Unfortunately it does mean that Spectacle needs to do some extra work to make these windows fit.

To work around the limitations imposed on Terminal windows Spectacle will first try to resize a window to match the desired dimensions. If a window cannot be resized to fit Spectacle will immediately try to make the window a little smaller. This process is repeated until the window can be made to fit with its constraints still in place. The result is a window that is centered within the desired dimensions at the cost of a slightly jittery experience.

### Spectacle does not work with all applications

Most applications built with the Cocoa frameworks can be readily manipulated via the _OS X Accessibility Protocol_; allowing Spectacle to interact with nearly every window it encounters. Unfortunately this is not always the case. Spectacle will be unable to manipulate the windows of applications that build their user interfaces in unexpected ways.

## Credits and license

Sean Langley added native Apple silicon support and updated Spectacle for modern macOS. Eric Czarny developed the original app. Iiro Jäppinen designed the icons and artwork.

Copyright (c) 2026 Sean Langley.

Copyright (c) 2017 Eric Czarny.

Spectacle is available under the [MIT License](LICENSE.md).

[3]: http://support.apple.com/kb/ht1343
[4]: https://developer.apple.com/library/mac/documentation/Accessibility/Conceptual/AccessibilityMacOSX/OSXAXmodel.html
