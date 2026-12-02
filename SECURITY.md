# Security policy

## Reporting a vulnerability

Please **don't open a public issue** for security problems.

Report them privately on GitHub: **Security → Report a vulnerability**
([direct link](https://github.com/amitheffect/nothing-island-win/security/advisories/new)).

Include what you found, how to reproduce it, and what an attacker could do with it. You'll get a reply
within a week. Once a fix is released, you'll be credited in the advisory unless you'd rather not be.

## Supported versions

Only the latest release and the `main` branch get security fixes.

## What's in scope

Nothing Island runs with your normal user rights and talks to Windows on your behalf, so these matter most:

- Anything that lets a web page, calendar file (ICS), notification or other outside input run code,
  read files, or call engine commands it shouldn't.
- Getting around the IPC allowlist (`SYS_ALLOWED` in `main.js`) or the engine's own argument checks
  (`bridge.cs`, `bridge.ps1`, `devices.cs`).
- Leaking the calendar link (stored encrypted with Windows DPAPI) or Wi-Fi passwords.
- Loading a fake `powershell.exe`, `csc.exe` or engine DLL from somewhere other than where the app expects it.

## How the app is hardened

- The UI runs with `contextIsolation`, `sandbox`, no Node integration and a strict Content-Security-Policy.
  It can't navigate, open windows, attach webviews or get any permission.
- IPC is only accepted from the app's own top frame. Every engine command is allowlisted and its argument is
  checked in `main.js` **and** again in the engine.
- `open` only accepts `ms-settings:` pages. **JOIN** only opens Meet / Zoom / Teams / Webex / Whereby / Jitsi
  links that are in one of your calendar events.
- The calendar link is encrypted with `safeStorage` (DPAPI). It's fetched over https only, with a 20 s
  timeout and a 10 MB limit.
- Wi-Fi passwords go straight to Windows' Wi-Fi API (`WlanSetProfile`). They're never written to disk or logs.
- External programs are started with `execFile`/`spawn` from full `C:\Windows\...` paths, never through a shell.
- The compiled engine is reused only if its source hash and output hash both match what was built.

## Dependencies

The app has **no runtime npm dependencies**. It ships Electron and its own files only.
`electron-builder` is a build tool and isn't included in the app.
Dependabot watches npm and GitHub Actions, and CodeQL scans the JavaScript on every push.
Vulnerable packages that electron-builder pulls in are pinned to fixed versions with `overrides` in
`package.json`. `npm audit` should report **0 vulnerabilities**. If it doesn't, please open an issue
(it's public information, so a normal issue is fine).
