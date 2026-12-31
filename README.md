<div align="center">

<img src="docs/icon.png" width="112" alt="Sidekit icon" />

# Sidekit

**A menu bar kit for the Mac: screen recording, screenshots, clipboard history, Windows-style mouse scrolling, and better video in Safari.**

Screenshots go straight to your clipboard instead of your desktop. Recordings capture system audio and, if you want, your mic. Everything stays on your Mac.

[![Download for macOS](https://img.shields.io/github/v/release/LyJohnny/sidekit?label=Download%20for%20macOS&style=for-the-badge&logo=apple&logoColor=white&color=1d1d1f)](../../releases/latest)

macOS 15 or later · Apple silicon · Free and open source

<br />

<img src="docs/screenshots/annotation.png" width="900" alt="The annotation editor marking up a screenshot" />

</div>

## See it in action

| Clipboard history | Safari video shortcuts | Settings |
|---|---|---|
| ![Clipboard history](docs/screenshots/clipboard.png) | ![Safari video shortcuts](docs/screenshots/safari.png) | ![Settings](docs/screenshots/settings.png) |

## What it does

- **Screen recording.** Record a display, a single window, or every display at once, with system audio and an optional microphone. A short countdown, then a quick trim step before it saves. Files are named by date and time in the folder you choose.
- **Screenshots that land on the clipboard.** Drag a region and it is on your clipboard instantly. Nothing is written to disk unless you choose Save. A corner thumbnail takes you straight into the editor.
- **Annotation editor.** Pen, highlighter, arrows and shapes, text with font and style controls, color, fill and thickness, undo and redo, crop. Then Copy or Save.
- **Clipboard history.** Everything you copy, kept for five hours by default (adjustable from one hour to a day), with thumbnails, All / Text / Images tabs, and one-click re-copy.
- **Windows-style scrolling for a mouse, trackpad untouched.** macOS ties the two together; this reverses only the mouse wheel. Turn it on in **Settings → Mouse**.
- **Safari video extension** (2.1 and later). Make a page's video fill the Safari window, crop black bars for an ultrawide screen (zoom keeps the proportions, stretch doesn't), or put the video full screen on one half of the display with another window on the other half. See [Safari video extension](#safari-video-extension).
- **Lives in the menu bar.** No Dock icon, optional launch at login, and shortcuts that stay out of the way of the system screenshot keys.
- **Private by design.** No analytics, no account. The only network use is a daily check for updates; **Check for Updates…** in the menu runs it on demand.

## Keyboard shortcuts

All three can be changed in **Settings → Shortcuts**. The defaults avoid the macOS screenshot bindings (⌘⇧3, ⌘⇧4, ⌘⇧5):

| Action | Default |
|---|---|
| Start or stop recording | <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>1</kbd> |
| Screenshot a region to the clipboard | <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>2</kbd> |
| Show clipboard history | <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> |

## Safari video extension

Sidekit Video comes with the app, from version 2.1. To turn it on:

1. Choose **Safari Video Extension…** in the Sidekit menu. Safari opens its **Settings → Extensions**.
2. Tick **Sidekit Video**, then allow it on the websites where you want it.

These work while a web page has focus, and can be changed in **Settings → Safari Video Shortcuts**:

| Action | Default |
|---|---|
| Crop black bars on or off | <kbd>⌘</kbd> <kbd>U</kbd> |
| Switch between zoom and stretch | <kbd>⇧</kbd> <kbd>⌘</kbd> <kbd>U</kbd> |
| Fill the window with the video | <kbd>⌃</kbd> <kbd>⇧</kbd> <kbd>F</kbd> |
| Full screen on the left or right half | <kbd>⇧</kbd> <kbd>⌘</kbd> <kbd>←</kbd> or <kbd>→</kbd> |
| Snap the window left or right | <kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>←</kbd> or <kbd>→</kbd> |

<kbd>Esc</kbd> leaves fill and split. While cropping, hold <kbd>⌥</kbd> and scroll to adjust the zoom. Split full screen works through Safari's own menus, so for now it needs Safari in English.

If something is left in an odd state, **Reset Safari Windows** in the Sidekit menu puts Safari back to normal.

## Permissions

macOS asks for each one the first time it is needed, and Sidekit works without the ones you skip.

| Feature | Needs |
|---|---|
| Screenshots and screen recording | Screen Recording |
| Your voice in a recording | Microphone |
| Windows-style mouse scrolling | Accessibility |
| Safari video extension | Access to the websites you allow, in Safari |
| Split full screen in Safari | Accessibility as well |

## Install

> The current download is still 0.7.0, under the old name (**Capture-Plus.dmg**, **Capture +**) and without the Safari extension. Sidekit 2.1 is the next release.

1. Download **Sidekit.dmg** from the [latest release](../../releases/latest).
2. Open it and drag **Sidekit** into **Applications**.
3. Open Sidekit from Applications. It is signed and notarized by Apple, so there is no warning to click through.
4. The first time you take a screenshot or recording, macOS asks for **Screen Recording** permission. Allow it; that is what lets Sidekit see your screen.

**Coming from Capture +?** Sidekit is the same app under a new name, and keeps your settings and save folders. An in-app update needs nothing from you, though the file in Applications keeps its old name. If you install from the disk image instead, quit Capture + and move it to the Trash first, so you don't end up running both.

Updates arrive inside the app: it checks once a day and offers new versions, or use **Check for Updates…** in the menu.

## Build from source

Requires macOS 15 or later and Xcode 16 or later.

```bash
# 1. Install the project generator
brew install xcodegen

# 2. Signing: the project expects a "Developer ID Application" certificate in
#    your keychain (Xcode → Settings → Accounts → Manage Certificates). To build
#    without an Apple Developer account, see SIGNING.md.

# 3. Build, sign, and install to /Applications
./scripts/build.sh

# 4. (Optional) Package a notarized disk image → dist/Sidekit.dmg
#    (needs the "capture-plus-notary" notarytool keychain profile, see the script)
./scripts/make-dmg.sh

# 5. (Maintainer) Cut a release: version bump, build, notarize, GitHub release, update feed
./scripts/release.sh 2.1.0 "Title" "Release notes"
```

`.xcodeproj` is generated by XcodeGen from [`project.yml`](project.yml) and is not checked in. Run `xcodegen generate` (or `build.sh`) after cloning.

## How it's built

| Area | Tech |
|---|---|
| UI | AppKit + SwiftUI, menu-bar (`LSUIElement`) app |
| Recording | [ScreenCaptureKit](https://developer.apple.com/documentation/screencapturekit) `SCStream` into our own `AVAssetWriter`, HEVC, fragmented so a crash never loses the whole file |
| Trimming | AVFoundation / `AVPlayerView` |
| Clipboard | `NSPasteboard` change-count polling; concealed and transient types are skipped |
| Global shortcuts | [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) by Sindre Sorhus |
| Mouse scrolling | `CGEventTap` that reverses wheel events only |
| Safari video | Safari web extension; split full screen presses Safari's menus through Accessibility |
| Updates | [Sparkle](https://sparkle-project.org) |

How I built it: with [Claude Code](https://claude.com/claude-code) as the coding agent.

## Signing and distribution

Releases are signed with an Apple Developer ID certificate and notarized, so macOS opens them with a double-click and keeps the app's permissions across updates. Updates are delivered in-app with Sparkle from the `appcast.xml` in this repo, pointing at the DMG attached to each GitHub release.

## License

[MIT](LICENSE) © 2026 Johnny Ly. Third-party notices in [THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md).

*A personal utility, shared in case it's useful. Not affiliated with any similarly named app.*
