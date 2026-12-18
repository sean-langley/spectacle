# Spectacle for Apple silicon and Intel

Move and resize Mac windows with keyboard shortcuts. Press **⌥⌘←** for the left half, **⌥⌘→** for the right half, and **⌥⌘Z** to undo a move.

**[Get the updated source and installation guide →](https://github.com/sean-langley/spectacle/tree/native-macos#install)**

Sean Langley’s fork runs natively on Apple silicon and Intel Macs with macOS 13 or later. It builds one universal app from source with Xcode. There is currently no public notarized download.

## Which branch should I use?

- [**native-macos**](https://github.com/sean-langley/spectacle/tree/native-macos) contains the updated app, build scripts, and current documentation.
- **master** preserves the original Spectacle source. A default clone starts here.

To check out the updated app directly, run the following command.

```sh
git clone --branch native-macos https://github.com/sean-langley/spectacle.git
```

## Using Spectacle

- [Build and install the app](https://github.com/sean-langley/spectacle/tree/native-macos#install)
- [Allow window control on your version of macOS](https://github.com/sean-langley/spectacle/tree/native-macos#allow-window-control)
- [View the default keyboard shortcuts](https://github.com/sean-langley/spectacle/tree/native-macos#default-shortcuts)
- [Move your existing shortcuts to the fork](https://github.com/sean-langley/spectacle/tree/native-macos#bring-over-shortcuts-from-the-original-spectacle)
- [Update Spectacle using a consistent signing identity](https://github.com/sean-langley/spectacle/tree/native-macos#update-spectacle)

## Credits and license

Sean Langley added native Apple silicon support and updated Spectacle for modern macOS. Eric Czarny created [the original Spectacle](https://github.com/eczarny/spectacle). Iiro Jäppinen designed the icons and artwork.

[MIT License](https://github.com/sean-langley/spectacle/blob/native-macos/LICENSE.md) · © 2026 Sean Langley · © 2017 Eric Czarny
