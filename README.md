# Spectacle

Move and resize the active window with keyboard shortcuts. Press **⌥⌘←** to put a window on the left half of the screen, **⌥⌘→** to put it on the right, or **⌥⌘Z** to undo the last move.

This fork of [Eric Czarny’s Spectacle](https://github.com/eczarny/spectacle) runs natively on **Apple silicon and Intel Macs running macOS 13 or later**. One universal app supports both architectures.

[Install](#install) · [Allow window control](#allow-window-control) · [Shortcuts](#default-shortcuts) · [Update](#update-spectacle) · [Troubleshooting](#troubleshooting)

## Install

This fork currently ships as source. If you already have a trusted build, unzip it and skip to step 2. The fork has no public notarized download or automatic updater.

1. **Build the app** with full Xcode selected. These commands check out the updated branch, build both architectures, and verify the result.

   ```sh
   git clone --branch native-macos https://github.com/sean-langley/spectacle.git
   cd spectacle
   xcodebuild -project Spectacle.xcodeproj -scheme Spectacle -configuration Release \
     -destination 'generic/platform=macOS' -derivedDataPath build build
   ./scripts/verify.sh
   open build/Build/Products/Release
   ```

   This produces an ad hoc build. If you plan to build updates regularly, consider [signing with a consistent identity](#signing-for-personal-use) before the first launch.

2. **Quit any running copy of Spectacle.** Two copies can compete for the same shortcuts. If you want to keep the original app, move it somewhere safe first.
3. **Drag Spectacle.app into Applications** and open it there. Look for the glasses icon in the menu bar.

## Allow window control

Spectacle uses macOS Accessibility APIs to move windows in other apps. This permission grants broad control of your Mac. Only enable it for a build you trust.

Click **Open System Settings** in Spectacle’s guide. Turn on **Spectacle** and authenticate if prompted. The guide closes when macOS reports access.

If Settings opens elsewhere, go to **System Settings → Privacy & Security** and choose the pane for your version.

| macOS | Permission pane |
| --- | --- |
| 27 and later | Device Control and Data Access |
| 13 through 26 | Accessibility |

If Spectacle is missing or listed twice, click **Show in Finder** in the guide to identify the running copy. In the permission pane, click **+** and select that copy. Reopen Spectacle if macOS asks.

## Default shortcuts

Choose **Spectacle → Preferences** from the menu bar to change a shortcut or clear it to disable that action.

**⌥** Option · **⌘** Command · **⌃** Control · **⇧** Shift

| Action | Shortcut |
| --- | --- |
| Left or right half | ⌥⌘← or ⌥⌘→ |
| Top or bottom half | ⌥⌘↑ or ⌥⌘↓ |
| Upper left or upper right corner | ⌃⌘← or ⌃⌘→ |
| Lower left or lower right corner | ⌃⇧⌘← or ⌃⇧⌘→ |
| Center without resizing | ⌥⌘C |
| Fill the available screen | ⌥⌘F |
| Previous or next third | ⌃⌥← or ⌃⌥→ |
| Previous or next display | ⌃⌥⌘← or ⌃⌥⌘→ |
| Make smaller or larger | ⌃⌥⇧← or ⌃⌥⇧→ |
| Undo or redo a move | ⌥⌘Z or ⌥⇧⌘Z |

**Try it in Finder.** Press ⌥⌘← repeatedly. The window cycles through half, two thirds, and one third of the screen along the left edge.

### Bring over shortcuts from the original Spectacle

Launch the fork once to create its settings folder, then quit both apps. Back up the destination file before copying your original `Shortcuts.json` into the fork’s folder.

| Version | Shortcut file |
| --- | --- |
| Original | `~/Library/Application Support/Spectacle/Shortcuts.json` |
| This fork | `~/Library/Application Support/io.github.sean-langley.Spectacle/Shortcuts.json` |

## Update Spectacle

Quit Spectacle, replace the app in Applications with the new build, then reopen it. Your shortcuts live outside the app bundle.

If you build from source, run `git pull --ff-only` on `native-macos` and repeat your original build method. Switching signing identities or rebuilding with ad hoc signing can cause macOS to request access again.

### Signing for personal use

To help macOS recognize updates, keep the same signing identity and bundle ID (`io.github.sean-langley.Spectacle`). You need a code signing certificate and its private key in your login keychain. A self-signed build is for personal use and has no Apple notarization.

Run these commands once per checkout. Replace `YOUR_CERTIFICATE_SHA1` with the fingerprint of your chosen identity.

```sh
security find-identity -p codesigning
git config --local spectacle.localSigningIdentity YOUR_CERTIFICATE_SHA1
```

For the first build and every update, run `./scripts/release.sh local`. Install the app from **`build/releases/Spectacle-<version>-local.zip`**. The intermediate Xcode build uses ad hoc signing. Keep the original keychain identity, since a new certificate with the same name has a different fingerprint.

## Troubleshooting

- **No shortcuts work.** Check window-control access, quit other window managers, and try a shortcut in Finder. Check the menu bar for disabled shortcuts and Preferences for conflicting key combinations.
- **Only one app resists resizing.** Some windows have a minimum size or expose limited Accessibility controls. Terminal windows may snap to whole rows and columns.
- **The menu bar icon is hidden.** Open Spectacle again from Applications to bring up Preferences.

## Development and distribution

The app uses system frameworks. [The verification script](scripts/verify.sh) checks both architectures, the code signature, the standalone icon sizes, permission routing, and four window calculations. The historical SpectacleSpecs suite separately requires the dependencies in [Cartfile](Cartfile).

For a notarized distribution build, use a Developer ID Application certificate and a matching Keychain profile created with `xcrun notarytool store-credentials`. Set `DEVELOPER_ID_SHA1`, `APPLE_TEAM_ID`, and `NOTARY_PROFILE` in your environment. Run [`./scripts/release.sh notarized`](scripts/release.sh) to submit the app to Apple, staple and validate the accepted ticket, and check Gatekeeper before packaging.

## Credits and license

Sean Langley added native Apple silicon support and updated Spectacle for modern macOS. Eric Czarny created Spectacle. Iiro Jäppinen designed the icons and artwork.

[MIT License](LICENSE.md) · © 2026 Sean Langley · © 2017 Eric Czarny
