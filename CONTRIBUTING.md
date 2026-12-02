# Contributing to Nothing Island

Thanks for helping! Bug reports, ideas and pull requests are all welcome.

## Run it

You need Windows 10/11 and [Node.js LTS](https://nodejs.org) (22 or newer).

```
npm install
npm start
```

Or double-click `start.bat`. The first run installs everything. (Users get the installer from Releases; see the README.)

- **UI only:** open `renderer/index.html` in a browser. A mock API (`mockApi()` in `renderer/app.js`) fakes
  all the system data, so you can work on the UI on any OS. Check every view: panel, Settings, Wi-Fi,
  Bluetooth, Sound output, Calendar and the screen-time peek (`__screen(2)` in DevTools).
- **Engine:** on first launch, `bridge.cs` and `devices.cs` are compiled by Windows' own `csc.exe` into
  `%APPDATA%\Nothing Island\engine\` (`NothingIslandEngine.exe` + `NothingIslandDevices.dll`).
  Compile errors go to `engine\build-error.log`. The tray menu shows which engine is running.

## Where things live

| Path | What |
|---|---|
| `main.js` | Electron main process: window, click-through, tray, settings, IPC allowlist, calendar, notifications, screen time, engine launcher |
| `preload.js` | `window.nothingIsland`, the only API the UI gets |
| `renderer/` | The whole UI (`index.html`, `style.css`, `app.js`, `dotmatrix.js`) |
| `bridge.cs` | Native engine: media, volume, radios, brightness, dark mode, mic/camera use, fullscreen detection |
| `devices.cs` | Device pickers (Wi-Fi, sound outputs, Bluetooth), built as a separate DLL |
| `bridge.ps1` | PowerShell fallback engine with the same commands |
| `calendar.js` | ICS parser |

## Rules

- **C# 5 only** in `bridge.cs`, `devices.cs` and `bridge.ps1`. Windows' built-in compiler doesn't support
  `$""`, `?.`, `out var`, `=>` members or tuples. No NuGet.
- **New engine command?** Add it to `bridge.cs` *and* `bridge.ps1`, and to `SYS_ALLOWED` in `main.js`.
  Validate the argument in both places.
- **Security:** keep `contextIsolation`, `sandbox` and the CSP. Never use a shell to start processes. Never
  write secrets (calendar link, Wi-Fi passwords) to disk or logs. See [SECURITY.md](SECURITY.md).
- **Memory:** people use this because it's light. Avoid new timers and polling; reuse the existing
  fast/slow polls. In low-memory mode, animate only `transform` and `opacity`.

## Before you open a pull request

```
node --check main.js preload.js renderer/app.js calendar.js
npm audit
```

If you can, run it on Windows and check: the engine builds (no `build-error.log`), the sound output list,
the Wi-Fi list, keyboard shortcuts, the timer, and that Quit exits without errors.

## Commits

Short imperative subject line ("Fix sound output picker"). Reference issues with `Fixes #12` so they close
automatically. Keep unrelated changes in separate commits.

## Security problems

Please report them privately. See [SECURITY.md](SECURITY.md).

By contributing you agree that your work is released under the [MIT License](LICENSE).
