# Privacy policy

_Effective 2 December 2026 · applies to Nothing Island for Windows_

Nothing Island is a free, open-source app by Amith (Zevox). It is built to keep everything on your PC.
**There are no accounts, no ads, no analytics and no tracking, and we run no servers.** We never
receive any of your data.

## What the app reads on your PC

To show what the island shows, the app reads the following from Windows while it runs. It is used
on the spot and is **never sent anywhere**.

| What | Why |
|---|---|
| The song or video that is playing (title, artist, app, cover art) | Media controls and the island's "now playing" |
| Volume, mute, output devices, screen brightness, dark mode, battery | The control panel |
| Wi-Fi networks in range and your saved ones | The Wi-Fi picker. On Windows 11 24H2 and later, Windows only lists nearby networks to apps with location access. Nothing Island **does not read your location**. |
| Paired Bluetooth devices | The Bluetooth picker |
| Which apps are using your microphone or camera | The privacy dot |
| Your Windows notification history (read-only) | Showing new notifications on the island. Nothing is stored or sent. |
| Whether a full-screen app is in front | Hiding the island over games and videos |
| How long you've been at the PC today (not locked, asleep or idle) | Optional break reminders |

## What the app stores on your PC

All in `%APPDATA%\Nothing Island` on your own PC:

- **Settings** (`settings.json`), including your **calendar link**, which is encrypted with Windows
  (DPAPI) so other user accounts and copied files can't read it.
- **Your own calendar events and marked days** (`calendar-local.json`).
- **Today's screen-time total** (`screen-time.json`). It resets every day.
- **A small helper program** (`engine\`) that the app builds on first launch with the C# compiler
  included in Windows, and its build log.

**Wi-Fi passwords** you type are handed straight to Windows, which stores them like any other saved
network. Nothing Island never writes them to disk or logs.

## When the app uses the internet

Only in these cases:

1. **Your calendar link**, if you add one. The app downloads it from the address you gave
   (Google, Outlook or similar) about every 5 minutes, over HTTPS only, without cookies. That provider
   sees a normal request from your PC, as with any calendar app. Remove the link in Settings to stop it.
2. **Meeting links**, only when you click **Join**. They open in your web browser and only for
   known meeting services (Google Meet, Zoom, Teams, Webex, Whereby, Jitsi).

The app has no automatic updates and sends no usage statistics or crash reports.

## Diagnostics

The tray menu item **Copy mic/camera diagnostics** copies a report to your clipboard (device names,
apps using the microphone or camera, Windows version). It is only created when you click it, and it
only goes where you paste it.

## Deleting your data

- Uninstall Nothing Island from **Settings > Apps** and answer **Yes** when asked whether to remove
  your settings and data, or
- delete the folder `%APPDATA%\Nothing Island` yourself.

## Children

The app collects no personal data from anyone, including children.

## Changes

Changes to this policy are published in this file on GitHub, with a new effective date.

## Contact

Questions: open an issue at https://github.com/amitheffect/nothing-island-win/issues.
Security problems: please report them privately, as described in [SECURITY.md](SECURITY.md).
