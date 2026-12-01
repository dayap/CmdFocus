<p align="center">
  <img src="CmdFocus/Assets.xcassets/AppIcon.appiconset/icon_128.png" width="96" height="96" alt="CmdFocus Icon">
</p>

<h1 align="center">CmdFocus</h1>

<p align="center">
  <strong>Instant window focus and raise on pointer hover with Command-key control for macOS.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2013%2B-blue?logo=apple" alt="Platform macOS 13+">
  <img src="https://img.shields.io/badge/language-Swift%205-orange?logo=swift" alt="Swift 5">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
  <a href="https://github.com/dayap/CmdFocus/releases">
    <img src="https://img.shields.io/github/v/release/dayap/CmdFocus" alt="Latest Release">
  </a>
</p>

---

## Why CmdFocus?

On macOS, clicking into an inactive window on a secondary monitor—or holding `⌘` to multi-select files in an unfocused Finder window—often requires an extra activation click or leaves the target window stuck behind other apps. Traditional Focus-Follows-Mouse tools switch focus indiscriminately whenever your cursor crosses a window boundary.

**CmdFocus** solves this by activating and raising the exact window beneath your cursor **only when you hold the Command (`⌘`) key** (with an optional configurable hover delay), giving you deliberate, clickless window focus without getting in the way.

## Features

- **Command-Key Trigger (`⌘`):** Focus and raise windows on hover only while `⌘` is held down, preventing accidental focus switches during normal mouse movement.
- **Multi-Monitor Finder Fix:** Properly activates the owning application and raises the exact window under your cursor across external displays and Sidecar.
- **Configurable Hover Delay:** Optional dwell timer (`50 ms` – `500 ms`) so brief cursor passes don't trigger unwanted switches.
- **Menu Bar Utility:** Lives quietly in the macOS menu bar with no Dock icon (`LSUIElement`).
- **Native Login Item:** One-click **Open at Login** toggle powered by `SMAppService`.

## Installation

1. Download **`CmdFocus-v1.0.0.zip`** from the [Releases](https://github.com/dayap/CmdFocus/releases) page.
2. Unzip the archive and drag **`CmdFocus.app`** into your **`/Applications`** folder.
3. **Bypass Gatekeeper (First Launch):** Because this build is not notarized with a paid Apple Developer certificate, macOS may block it on first open. Run the following in Terminal, or click **Open Anyway** in **System Settings > Privacy & Security**:
   ```bash
   xattr -cr /Applications/CmdFocus.app
   ```
4. **Grant Accessibility Permission:** Launch **CmdFocus** and enable it in **System Settings > Privacy & Security > Accessibility** so it can detect pointer coordinates and raise windows.

## Building from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/dayap/CmdFocus.git
   ```
2. Open `CmdFocus.xcodeproj` in **Xcode 15+**.
3. Select **Product > Run** (`⌘R`) to test locally, or **Product > Archive** to export a standalone `.app`.

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.
