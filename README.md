# SnipScreen

<p align="center">
  <img src="app/assets/snipscreen-icon.png" width="128" alt="SnipScreen app icon">
</p>

<p align="center">
  A lightweight screenshot and screen-recording tool for Windows, written in Rust,
  with markup, auto-save, and MP4 recording with system and microphone sound.
</p>

<p align="center">
  <a href="https://github.com/rteoo/snipscreen/releases/tag/v0.5.1"><img src="https://img.shields.io/badge/stable-v0.5.1-blue.svg" alt="Stable v0.5.1"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
</p>

Press Alt+Shift+S, pick an area, and the snip is on the clipboard and in
`Pictures\Screenshots`, with a Windows notification showing its preview. Click
the notification to open it in the editor, mark it up with pen, highlighter,
shapes, text, eraser, and crop, then copy or save it again. Switch to video to
record an area of the screen to MP4, with the computer's sound, your microphone,
or both. SnipScreen waits in the notification area and can start with Windows.

SnipScreen follows the Windows Snipping Tool's workflow in a single executable,
installed per user or run portable. It is a sibling of [SnipType](https://github.com/rteoo/sniptype) and
[SnipVoice](https://github.com/rteoo/snipvoice), with no shared data or settings.

## Highlights

- Rectangle, window, full-screen, and freeform snips.
- Delay timer (3, 5, or 10 seconds) with a visible countdown that Esc cancels.
- A notification with a preview after each snip; clicking it opens the snip in the editor, even after a restart.
- Lives in the notification area, optionally starts with Windows, and keeps one copy running.
- A small Settings window: the snip shortcut, what happens after a snip, auto-copy, auto-save, where snips and recordings are saved, and start with Windows.
- Pen (6 colours), a highlighter that blends into the picture (4 colours), shapes (arrow, line, rectangle, ellipse; rectangles and ellipses can be filled), text in Geist with a size slider and a contrasting outline, eraser, crop with a frame and handles, and 50-step undo/redo.
- Edit in Paint opens the snip, markup included, in Paint.
- Placed marks stay editable: the Select tool moves and resizes them, changes their colour, size, fill or outline, and deletes them. A placed text's words can be changed too: double-click it with Select, or click it with the Text tool.
- Scan text reads the text in a snip with Windows' own OCR (every installed language at once, so English and accented text both come out right), then copies all of it or the words you pick, as plain text or formatted: Markdown (the default), rich text for Word, Outlook and Teams, or WhatsApp's markup. Headings, paragraphs, lists and tables are kept.
- Each snip opens in its own editor window, so several can be open at once.
- What you see is what you save: the screen and the saved PNG use the same rasteriser.
- Zoom with Ctrl+wheel (anchored on the cursor) or Ctrl+Plus, Ctrl+Minus, and Ctrl+0.
- Automatic copy and auto-save, each with a toast that reports what really happened.
- Screen recording to MP4 (H.264 + AAC, 30 fps) with the computer's sound and a microphone, each picked from the recording bar (the Windows default, or a chosen device; a muted microphone is marked); the result window copies the video or its path.
- Recordings survive UAC prompts, the lock screen, full-screen apps, and resolution changes.
- A recording that stops early keeps everything captured up to that point.
- Portrait (rotated) monitors record upright.
- Per-user installation with no administrator rights, no telemetry, and no network access.

## Quick start

Download `SnipscreenSetup-0.5.1.exe` from the
[stable v0.5.1 release](https://github.com/rteoo/snipscreen/releases/tag/v0.5.1)
and run it, or extract the portable `Snipscreen-0.5.1-windows-x64.zip` and run
`snipscreen.exe`. To build from source with Rust and the MSVC build tools (which
include the Windows SDK) installed:

```powershell
git clone https://github.com/rteoo/snipscreen.git
cd snipscreen\app
cargo build --release
.\target\release\snipscreen.exe
```

Use `cargo run` for a development build.

### Releases and installer

The current stable release is
[`v0.5.1`](https://github.com/rteoo/snipscreen/releases/tag/v0.5.1):

| Platform | Package |
| --- | --- |
| Windows 10 2004+ x64 (Windows 11 recommended) | Per-user installer and portable ZIP |

The installer and executable are not publisher-signed, so Windows SmartScreen
may show **More info → Run anyway** on first launch. The installer needs no
administrator rights and installs for the current user in
`%LOCALAPPDATA%\Programs\SnipScreen`, with a Start menu entry and an optional
desktop shortcut; uninstall it from Windows Settings. Your snips and recordings
in Pictures and Videos are never removed. The portable ZIP needs no install:
keep `snipscreen.exe` anywhere and delete it to remove the app.

To build the installer, run `cargo build --release` in `app\`, then
`build_installer.bat` with [Inno Setup 6](https://jrsoftware.org/isdl.php)
installed; the result is in `installer\Output\`.

## First use

1. Start SnipScreen. The main window opens; closing it leaves SnipScreen in the notification area.
2. Choose the photo or video mode, a shape (rectangle, window, full screen, freeform), and an optional delay.
3. Click **New**, press Ctrl+N, or press Alt+Shift+S from any app.
4. Drag over an area, or click a window in window mode.
5. A notification shows the snip, already copied and saved to `Pictures\Screenshots`.
6. Click the notification to open the editor, mark it up, then press Ctrl+C to copy it again or Ctrl+S to save a copy elsewhere.

Open **Settings…** from the tray icon or the **…** menu to change the shortcut,
open the editor straight after a snip instead of the notification, turn
auto-copy or auto-save off, or start SnipScreen with Windows (it then starts
hidden in the tray). Choose **Quit** from the tray icon's menu to close it
completely.

## Shortcuts

| Keys | Action |
| --- | --- |
| Alt+Shift+S | New snip, from anywhere in Windows (change it in Settings) |
| Ctrl+N | New snip |
| Ctrl+C | Copy the snip with markup (with Scan text on and words picked: copy those words) |
| Ctrl+A | Pick every word (Scan text) |
| Ctrl+S | Save as PNG, or save the recording as MP4 |
| Ctrl+Z | Undo |
| Ctrl+Y or Ctrl+Shift+Z | Redo |
| Ctrl+wheel | Zoom around the cursor |
| Ctrl+Plus / Ctrl+Minus | Zoom in or out |
| Ctrl+0 | Fit the snip to the window |
| Shift (while drawing a shape) | Keep lines at 45° and boxes square |
| Delete or Backspace | Delete the selected mark (Select tool) |
| Enter | Place the text, or apply the crop |
| Shift+Enter | New line in the text |
| Left / Right, Home / End | Move the caret in the text (a click in the text puts it there too) |
| Delete | Delete the letter after the caret |
| Esc | Close a menu, or cancel the text, crop, mark drag or selection, countdown, picking, or recording bar; with Scan text on, drop the picked words, then turn it off |

Alt+Shift+S is the default because Win+Shift+S and Print Screen belong to the
system Snipping Tool. If another app already holds the shortcut, Settings says
so and keeps the one you had.

## Screen recording

Switch to video mode, pick an area, and press **Start** on the recording bar.
A dashed outline marks exactly what is being recorded and stays out of the video.

| Capability | Behavior |
| --- | --- |
| Area | Rectangle, window, or full screen on one monitor; the outline shows the area actually recorded |
| Format | MP4, H.264 video at 30 fps with AAC sound, up to 4096×2304 |
| Sound | The computer's sound (on by default, from the default or a chosen output) and a microphone (the default or a chosen one), each placed on the recording clock |
| Interruptions | Through UAC, the lock screen, full-screen apps, and resolution changes, the last image repeats until the screen is readable again |
| Devices | A microphone that is slow to start or unplugged leaves silence instead of stopping the recording; an unplugged one shows a "!" note on the bar |
| Errors | A recording that stops early is finalized and kept, and the toast says why |
| Files | `Screen Recording <timestamp>.mp4` in `Videos\Screen Recordings` (or the folder chosen in Settings), never overwriting an existing file |

## Data safety and privacy

SnipScreen writes only the files you create:

- Snips auto-save to `Snip <timestamp>.png` in `Pictures\Screenshots`, or the folder chosen in Settings.
- Recordings go to `Screen Recording <timestamp>.mp4` in `Videos\Screen Recordings`, or the folder chosen in Settings.
- Two files from the same second get ` (2)`, ` (3)`, and so on instead of overwriting each other.

Besides those, it keeps:

- Your choices in `%APPDATA%\SnipScreen\settings.ini`.
- Notification previews and snips you didn't auto-save in `%LOCALAPPDATA%\SnipScreen\recent`, pruned to the newest 20.
- Snips opened with Edit in Paint in `%LOCALAPPDATA%\SnipScreen\paint`, pruned to the newest 20. A copy you saved in Paint is never pruned.
- Per-user registry entries for start with Windows, notifications, and the `snipscreen:` link a notification opens. The uninstaller removes them.

It keeps no history or logs, and it makes no network requests.
The window hides before each snip, and the recording bar and outline exclude
themselves from capture, so none of them appear in your snips or videos.

## Platform status and limitations

SnipScreen is Windows-only: it uses Win32, DXGI Desktop Duplication, WASAPI, and
Media Foundation directly.

- **One monitor per recording:** an area that spans monitors is trimmed to the monitor under its centre, with a note on the recording bar.
- **Large displays:** frames are trimmed to 4096×2304 (H.264 level 5.2) rather than scaled, so a full-screen 5K or 6K recording loses its edges.
- **Display changes:** after a mode change mid-recording, the video keeps its original size and position.
- **GPU resets:** a driver update or GPU reset during a recording ends it; the video up to that point is kept.
- **Physical verification:** rotated monitors, Bluetooth microphones, and 5K+ displays are covered by unit and device tests on this machine, not by recordings on that hardware.

## Develop and build

The Cargo crate lives in [`app/`](app). Run from `app/`:

```powershell
cargo test                       # unit tests; no screen or sound device needed
cargo test -- --include-ignored  # adds device tests: sound, desktop capture, real-time encoding
cargo clippy --all-targets
cargo run -- --screenshot out.png
```

`--screenshot`, `--screenshot-editor`, and `--screenshot-settings` render a
window headlessly, write a PNG, and exit, which is how UI changes are checked
without driving the desktop.

| Path | What it is |
| --- | --- |
| `app/src/main.rs` | Home window, state machine, picker, recording bar, CLI |
| `app/src/editor.rs` | Editor windows: toolbar, canvas, copy and save |
| `app/src/markup.rs` | Snip document: marks (strokes, shapes, text), crop, undo, and the rasteriser |
| `app/src/ocr.rs` | Scan text: Windows OCR, and the text laid out as plain text, Markdown, rich text or WhatsApp markup |
| `app/src/tray.rs` | Tray icon, single instance, global shortcut, start with Windows |
| `app/src/notify.rs` | Windows notifications with a preview, and the `snipscreen:` link |
| `app/src/settings.rs`, `settings_window.rs` | Saved settings and the Settings window |
| `app/src/widgets.rs` | Shared look: colours, title bar, buttons, toasts |
| `app/src/recorder.rs` | MP4 recording through DXGI Desktop Duplication and Media Foundation |
| `app/src/audio.rs` | WASAPI loopback and microphone capture, and the device lists |
| `app/src/device_menu.rs` | The recording bar's sound device menus |
| `app/src/win.rs` | Win32: screen grab, clipboard, dialogs, title bar |
| `app/src/icons.rs` | Vector toolbar icons |
| `app/assets/` | Product icon spec, SVG and PNG renders, and the multi-size `snipscreen.ico` embedded in the `.exe` |

The app mark follows the [Teô Design System product icon rules](https://github.com/rteoo/design-system-teo/blob/main/DESIGN.md#product-icons) introduced in v3.2.1.
The amber sun also represents recording. The 16–24 px Windows variant,
`snipscreen-icon-small.svg`, is drawn by hand on SnipType's small-icon recipe: a
grey ring around the tile, and bold capture corners around the amber dot with no
landscape.
To regenerate the assets on Windows with Python and Edge, run this command from
the repository root with the path to your design system checkout. If needed,
pass `-Browser` with the path to another Chromium executable.

```powershell
.\app\assets\render-product-icons.ps1 -DesignSystem "C:\path\to\design-system-teo"
```

Contributor and agent conventions are in [AGENTS.md](AGENTS.md).

## License

SnipScreen is released under the [MIT License](LICENSE).

## Third-party notices

- **Geist** (Geist SemiBold, embedded for text marks) is © The Geist Project Authors and licensed under the [SIL Open Font License 1.1](app/assets/fonts/OFL.txt). The installer ships that licence as `licenses\Geist-OFL.txt` in the install folder.
- **Inter Tight** (Inter Tight Regular, the interface font) is © The Inter Project Authors and licensed under the [SIL Open Font License 1.1](app/assets/fonts/InterTight-OFL.txt), shipped as `licenses\InterTight-OFL.txt`.
- **Bootstrap Icons** (the toolbar icons) are © The Bootstrap Authors and licensed under the [MIT License](app/assets/icons/LICENSE), shipped as `licenses\BootstrapIcons-LICENSE.txt`.
- The Rust crates SnipScreen is built from (among them egui/eframe, skrifa and vello_cpu) are licensed under MIT and/or Apache-2.0; their notices are in each crate's source.
