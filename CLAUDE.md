# Nothing Island

A Nothing OS–style Dynamic Island for **Windows**: a black pill at the top of the screen (music, timer,
meeting countdown, notifications, mic/camera dot, screen-time reminders) that opens into a control panel
(media, Wi-Fi, Bluetooth, volume + output picker, brightness, toggles, timer, battery, calendar).
Open source on GitHub: `amitheffect/nothing-island-win`. **Built by Amith / Zevox** — Amith is the author.

## Run it

- `start.bat` (or `npm start`) — first run does `npm install`. Windows only.
- Newer npm blocks dependency install scripts; `package.json` has `allowScripts: { electron: true }` and a
  `postinstall` that runs Electron's download, and `start.bat` repairs a missing `electron.exe`.
- `npm run dist` → `dist/Nothing-Island-Setup-<v>.exe` (assisted NSIS: welcome → MIT license → privacy policy →
  just me / everyone → folder → options: Start with Windows, desktop shortcut → finish) + `Nothing-Island-<v>-portable.exe`.
  Installer pages live in `build/installer.nsh`; makensis runs with `-WX`, so any NSIS warning fails the build.
  Silent test: `Setup.exe /S /currentuser /D=<dir>`, uninstall with `"Uninstall Nothing Island.exe" /S _?=<dir>`.
- Release: push tag `vX.Y.Z` (= package.json version) → `.github/workflows/release.yml` builds on windows-latest and
  publishes both exes + `SHA256SUMS.txt`. Not code-signed yet (SmartScreen warns).
- The C# engine is compiled on first launch into `%APPDATA%\Nothing Island\engine\` by Windows' own
  `csc.exe` as two builds: `bridge.cs` → `NothingIslandEngine.exe`, `devices.cs` → `NothingIslandDevices.dll`
  (loaded by the exe via reflection on first picker call, so a broken `devices.cs` only disables the pickers).
  Compile errors go to `engine\build-error.log`; each part rebuilds when its own source changes. The tray
  shows `Engine: Native / PowerShell (fallback)` and whether the pickers are unavailable.

## Layout

| Path | What |
|---|---|
| `main.js` | Electron main: window, click-through (cursor polling + hit-rect from renderer), tray, settings, IPC, calendar fetch + local events, notifications reader, screen-time tracker, engine launcher |
| `preload.js` | exposes `window.nothingIsland` (the only API the renderer has) |
| `renderer/index.html, style.css, app.js, dotmatrix.js` | the whole UI. `app.js` has a `mockApi()` used when opened in a plain browser |
| `bridge.cs` | native engine (JSON lines on stdin/stdout: `{id,cmd,arg}` → `{id,ok,data,error}`): media (SMTC), volume/mute (Core Audio), radios, brightness (WMI), dark mode, mic/cam use, fullscreen detection, toasts, memory trim |
| `devices.cs` | Wi-Fi list/connect (Native Wifi API), audio outputs (IPolicyConfig), paired Bluetooth (WinRT). Built into its own DLL and called from bridge.cs through `DevLib.Call` (reflection, no compile-time reference); loaded by `Add-Type -Path` in the PowerShell fallback |
| `bridge.ps1` | PowerShell fallback engine with the same commands |
| `calendar.js` | ICS parser (TZ, RRULE, EXDATE, RECURRENCE-ID) |
| `build/` | installer resources: `icon.ico`/`icon.png`, `installerSidebar.bmp` (164×314), `installerHeader.bmp` (150×57), `privacy.txt` (ASCII, shown in the installer), `installer.nsh` |
| `PRIVACY.md` | privacy policy — keep it and `build/privacy.txt` in step with what the app reads, stores and fetches |
| `lite/` | stale native WinForms edition, never compiled |
| `LICENSE`, `CONTRIBUTING.md`, `SECURITY.md`, `.github/` | MIT licence, contributor guide, security policy, issue templates, Dependabot, CodeQL workflow |

## Rules that matter

- **C# must stay C# 5** (no `$""`, `?.`, `out var`, `=>` members, tuples): Windows' built-in
  `csc.exe` v4 and PowerShell 5.1 `Add-Type` compile it. No NuGet.
- **Keep both engines in sync**: a new command goes in `bridge.cs` *and* `bridge.ps1`, plus the
  `SYS_ALLOWED` validator in `main.js`. Every argument from the UI is validated in main *and* the engine.
- **COM singletons**: create Core Audio objects by CLSID
  (`Activator.CreateInstance(Type.GetTypeFromCLSID(...))`) and cast to the interface. A second
  `[ComImport]` class for the same CLSID throws "Unable to cast ... ComObject".
- **Security**: `contextIsolation` + `sandbox` + CSP; IPC only from the trusted frame (`trusted()`);
  `open` only allows `ms-settings:` pages; calendar link encrypted with `safeStorage`; Wi-Fi passwords go
  straight to `WlanSetProfile`, never to disk or logs; external processes via `execFile`, never a shell.
- **Keyboard**: the app menu is removed and `blockedShortcut()` stops Ctrl+W/R, F5, DevTools, zoom,
  Alt+F4; the window only closes on tray → Quit (or Windows sign-out). Keep editing keys working.
- **Low-memory mode** (default) = software rendering. Keep animations transform/opacity only, no blur
  there (`S.software`), and repaint after animations; stale paint caused the "missing buttons" bug.
- **Panel** is 680 px wide, 4 rows (`grid-template-areas` in `style.css`); window is 740×500.
- **RAM matters** to the users: avoid new timers/polling; reuse the adaptive fast/slow polls.
- **App ID** `com.zevox.nothingisland` (`APP_ID` in main.js = `build.appId`) is also the Run-key value name for
  Start with Windows, shared with the installer. Brand only as Amith / Zevox: this is Amith's standalone project.
- **Privacy**: a new network call or new data read/stored must be added to `PRIVACY.md` and `build/privacy.txt`.

## Testing

- UI: open `renderer/index.html` in a browser — the mock API fakes all system data. Check every view
  (panel, Settings, Wi-Fi, Bluetooth, Sound output, Calendar, screen-time peek: `__screen(2)` in DevTools).
- `node --check main.js preload.js renderer/app.js calendar.js` before committing.
- On Windows, actually run it: engine build (`build-error.log`), sound output list, Wi-Fi list
  (24H2 needs location access), shortcuts, timer, quit without errors.

## Git & issues

- Commits are authored as **Amith S P <179675658+amitheffect@users.noreply.github.com>** (set in this
  repo's local git config). Never use anyone else's name or email as author.
- Reference issues in commit messages: `Fixes #N` closes them on push to `main`.
- Remote: `https://github.com/amitheffect/nothing-island-win.git` (`git remote add origin …` if missing).

## Dependencies

- Electron 45 (a supported line; take Dependabot's updates). No runtime npm dependencies.
- `overrides` in `package.json` pin patched `tar`, `cross-spawn` and `minimatch` pulled in by
  electron-builder; `npm audit` must stay at 0. Dev tooling needs Node 22+ (tar 8).
- `safeStorage` uses the async API (`encryptStringAsync` / `decryptStringAsync`); don't reintroduce the deprecated sync calls.
  Its key lives in `Local State` in the data folder, so a copied `settings.json` alone can't be decrypted.

## Open work (GitHub issues)

Done: #3, #4, #5 (`102cdfd`), #6 security triage, #7 devices DLL, #8 hotkey warning, #11 open-source basics,
#27 async safeStorage, #28 calendar view races. #23 security audit fixes. #9 installer + release
workflow and #10 auto-start path are built; still open for #9: first tagged release, testing on clean Win 10/11 PCs,
code signing or shipping the engine pre-compiled (SmartScreen / antivirus).
Backlog: #12 monitor choice, #13 DDC/CI brightness, #14 Bluetooth connect, #15 macOS/Linux, #16 Lite
edition. Check `gh issue list` for the current state.
