# Nothing Island — a Dynamic Island for Windows

**Built by Amith / Zevox**

> `lite/` holds an experimental native WinForms edition. It hasn't been built or tested yet ([#16](https://github.com/amitheffect/nothing-island-win/issues/16)), so use the main app.

A black pill that lives at the top-centre of your screen, styled after Nothing OS
(dot-matrix numbers, white / black / red tiles). Click it to open the control panel.

![preview](preview.png)

## What it does
| Collapsed pill | Expanded panel |
|---|---|
| Clock + date when idle | Now playing (any app: Spotify, YouTube in Chrome/Edge, Media Player…) with dot-halftone album art, prev / play-pause / next, progress |
| Album art + dot equaliser while music plays | Wi-Fi: tap the icon = on/off, tap the rest = **network list** (switch, join with password, disconnect, forget) |
| Red timer countdown while a timer runs | Bluetooth: tap the icon = on/off, tap the rest = **paired devices** + *Add device* |
| Volume / brightness HUD when you change them with your keyboard | Volume slider + mute + **›** to pick the **sound output** (speakers / headphones / monitor), brightness slider |
| Red pulsing "TIME'S UP" alarm with beeps | Timer (1 / 5 / 10 / 25 min presets, scroll the digits to set minutes) |
| Notification peek (app, title, message) for WhatsApp, Gmail, Teams… | Mic mute, dark mode, screenshot, lock PC, battery, analog clock |
| Charging animation when you plug in / unplug | |
| Hides itself while a fullscreen game / video / presentation is open | |
| Scroll on the pill = change volume | |

**New:**
- **Mic / camera dot** — orange dot while any app uses your microphone, green while one uses your camera (like a phone's privacy dots), with a short peek naming the app. Hover the island to see which apps.
- **Next meeting** — paste your calendar's secret ICS link in ⚙ (gear) → *Calendar*. The pill shows `• STANDUP 12M` from 15 minutes before, the time left while it's on, and pops up at 5 minutes and at start with a **JOIN** button for Meet / Zoom / Teams links.
- **Month calendar** — tap the date tile or the agenda. Browse months, see your linked calendar's events (dots), **add** your own events (time + length or all-day), **remove** them, and **mark** days (red dot). Your own events also count down on the pill like meetings. They're stored only on this PC (`calendar-local.json`). Events from a linked Google/Outlook link are read-only here.
- **Wi-Fi picker** — on Windows 11 24H2+, Windows only lists nearby networks to apps with location access; if you see that message, tap *Open location settings* and turn on “Let desktop apps access your location”.
- **Bluetooth** — shows paired devices and whether they're connected. Windows doesn't let other apps connect/disconnect a paired device directly, so tapping one opens Bluetooth settings; *+ Add device* opens Windows' pairing window.
- **Screen-time reminder** — counts the time you're actually at the PC today (not locked, asleep or idle 5+ min). Every 1 / 2 / 3 hours (⚙ → *Screen-time break reminder*, or OFF) the island shows a short animated peek with a dot ring and a break tip. It waits while the panel is open or a fullscreen app is running. Stays on this PC (`screen-time.json`).
- **Gestures** — swipe the pill left = next track, right = previous, hold = play/pause, two-finger trackpad swipe works too. A "now playing" peek shows the new song.

Two styles: **Island** (floating pill, like iPhone's Dynamic Island) and **Notch** (attached to the top edge, like a MacBook notch). Switch with the ISLAND/NOTCH button in the panel's bottom-right or from the tray menu; your choice is remembered.

Shortcuts: **Ctrl + Alt + Space** opens/closes it. **Esc** closes. Tray icon (bottom-right) has
*Show island*, *Start with Windows* and *Quit*.

## Install
Needs Windows 10 or 11 (64-bit). No Node.js or other downloads needed.

1. Download **`Nothing-Island-Setup-<version>.exe`** from the [latest release](https://github.com/amitheffect/nothing-island-win/releases/latest).
   Each release also lists SHA-256 checksums in `SHA256SUMS.txt`.
2. Run it. The installer shows the license and the [privacy policy](PRIVACY.md), lets you install just for
   yourself (no admin needed) or for everyone, and asks whether to **start with Windows** and add a desktop shortcut.
3. The island appears at the top of your screen. The first launch takes a few extra seconds while it builds its
   small helper with the C# compiler that comes with Windows.

The installer isn't code-signed yet, so Windows SmartScreen may say *"Windows protected your PC"*. Click
**More info → Run anyway** (only for a file you downloaded from the releases page above).

**Portable:** `Nothing-Island-<version>-portable.exe` runs without installing. Put it somewhere permanent before you
turn on *Start with Windows*.

**Uninstall:** Windows **Settings → Apps → Installed apps → Nothing Island → Uninstall**. It asks whether to also
delete your settings and data (`%APPDATA%Nothing Island`).

## Run from source (developers)
Needs [Node.js](https://nodejs.org) 22 or newer.

```
npm install
npm start
```
…or double-click `start.bat`, which installs on first run and starts the island without leaving a window open.
`Nothing Island.vbs` starts it with no window at all.

Build the installer and the portable exe (output in `dist/`):
```
npm run dist
```
Pushing a tag such as `v1.2.0` (it must match `version` in `package.json`) builds both on GitHub Actions and
publishes them as a release with checksums.

## How it works
- `main.js` — Electron window: frameless, transparent, always-on-top, click-through except over the island.
- `bridge.ps1` — one long-running Windows PowerShell process that talks to Windows:
  Core Audio (volume, mute, mic), the system media session (now playing + controls),
  the Radios API (Wi-Fi / Bluetooth on-off), WMI (brightness), registry (dark mode).
  No admin rights needed.
- `renderer/` — the UI. `dotmatrix.js` draws the dot-matrix type and halftone album art.

## Notes
- **Brightness** works on laptop/built-in screens. External monitors show "N/A" (Windows doesn't expose them through WMI).
- **Wi-Fi name**: on Windows 11 24H2+ the SSID may need *Location services* switched on; otherwise it shows "NOT CONNECTED" even while online. Toggling still works.
- If Wi-Fi/Bluetooth say "CAN'T TOGGLE", Windows blocked it (e.g. airplane mode or a company policy). Right-click opens Settings instead.
- **Notifications** are read from Windows' own notification history on your PC (read-only, nothing leaves the PC). They work in any language, even with banners off. If the history can't be read, the app falls back to reading the pop-up on screen. Click a notification to dismiss it; hover to keep it open.
- **Camera dot** needs a webcam that Windows can see. The diagnostics report lists any it finds under `webcamDevices`.
- **Fullscreen**: the island hides automatically and comes back when you leave fullscreen. A finished timer still shows.

## Memory use
- **Native engine:** on first launch the app compiles `bridge.cs` into a small helper (`NothingIslandEngine.exe` in your AppData) using the C# compiler that's built into Windows, so you don't need to install anything. The Wi-Fi, sound-output and Bluetooth pickers (`devices.cs`) are built into a separate `NothingIslandDevices.dll`, so a problem there only affects the pickers. The native engine replaces the PowerShell helper, which was the biggest memory user. If compiling fails, it uses PowerShell automatically, and `engine\build-error.log` explains why. The tray menu shows which engine is running.
- **Low-memory mode** (on by default): no separate GPU process, one renderer, no disk cache, limited JavaScript memory, and media-key and other unused Chromium services turned off.
- **While collapsed and idle:** about once a minute the app asks Windows to page out memory it isn't using. Hidden parts of the panel aren't drawn, album art is kept as a tiny 96px copy, the alarm's audio is released after it rings, and system checks slow down when you're not touching it.
- **Tray menu:** *Use native engine* and *Low-memory mode* can be switched off if anything misbehaves. If the island ever shows a black box instead of a transparent background, turn off low-memory mode.

## Privacy
Everything stays on your PC: no accounts, ads, analytics or tracking. The only internet use is your own calendar link (if you add one) and meeting links you click. Details: [PRIVACY.md](PRIVACY.md).

## Security
- The UI runs sandboxed with context isolation, no Node access and a strict Content-Security-Policy. It can't navigate, open windows or request permissions.
- The UI can only ask for a fixed list of system actions, and every value is checked: volume 0–100, Wi-Fi/Bluetooth On/Off, Windows Settings pages only.
- Wi-Fi: only networks that are in range right now can be joined; the name and password are checked (length, no control characters) and XML-escaped. The password goes straight to Windows' Wi-Fi API (which stores it encrypted) — it is never written to a file or a log.
- Sound output: only a device id the engine has just listed can be selected.
- Calendar: added events are length- and date-checked, and only your own events can be removed.
- **JOIN** only opens a link that is in one of your calendar events and points to Meet, Zoom, Teams, Webex, Whereby or Jitsi.
- Your secret calendar link is encrypted with Windows (DPAPI) in `settings.json`, never stored as plain text. The download has a 20 s timeout and a 10 MB limit, and only accepts https.
- PowerShell, netsh and rundll32 are started from their full `C:\Windows\System32` paths, so a fake `powershell.exe` in another folder can't be picked up.
- The app has no runtime npm dependencies, only Electron. `npm audit` should report 0 vulnerabilities: vulnerable packages that the build tool pulls in are pinned to fixed versions in `package.json`. Dependabot and CodeQL watch the repo.
- Found a security problem? Please report it privately. See [SECURITY.md](SECURITY.md).

## Mic / camera dot not showing?
Right-click the tray icon → **Copy mic/camera diagnostics**, then paste the result to whoever is helping you.
The mic is detected from Windows' live audio sessions. The camera is detected from Windows' privacy usage records (the same data behind *Settings → Privacy → Camera → Recent activity*).

## Known limits
- Windows 10/11 only for now. macOS / Linux are tracked in [#15](https://github.com/amitheffect/nothing-island-win/issues/15).
- The island always sits on the primary monitor ([#12](https://github.com/amitheffect/nothing-island-win/issues/12)).
- Brightness only works on built-in screens ([#13](https://github.com/amitheffect/nothing-island-win/issues/13)).
- Bluetooth devices can't be connected from the island, so tapping one opens Settings ([#14](https://github.com/amitheffect/nothing-island-win/issues/14)).
- The installer isn't code-signed yet, so SmartScreen warns on first run ([#9](https://github.com/amitheffect/nothing-island-win/issues/9)).

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md) for how to run it, where things live and the rules that matter.

## License
[MIT](LICENSE) © Amith / Zevox
