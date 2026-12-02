; Nothing Island - additions to electron-builder's assisted NSIS installer.
;
; Install:   Welcome -> License (MIT) -> Privacy policy -> [Just me / all users] -> Folder
;            -> Setup options (Start with Windows, desktop shortcut) -> Install -> Finish (run now)
; Uninstall: removes the Start-with-Windows entry and offers to delete %APPDATA%\Nothing Island.
;
; electron-builder builds this with makensis -WX: every warning is an error, so keep it warning-free.

!include nsDialogs.nsh

!define NI_RUN_KEY "Software\Microsoft\Windows\CurrentVersion\Run"
!define NI_APPROVED_KEY "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
; Electron's app.setLoginItemSettings() stores the entry under this value name (main.js LOGIN_NAME),
; so the tray's "Start with Windows" tick and this installer agree.
!define NI_RUN_NAME "${APP_ID}"
; app.getPath('userData'): %APPDATA%\<productName>
!define NI_DATA_DIR "Nothing Island"

; ------------------------------------------------------------------ pages before the install mode
!macro customWelcomePage
  !define MUI_WELCOMEPAGE_TITLE "Welcome to Nothing Island"
  !define MUI_WELCOMEPAGE_TEXT "A Nothing-style Dynamic Island for Windows: music, timer, meetings, notifications and quick controls in a small pill at the top of your screen.$\r$\n$\r$\nEverything stays on this PC. There are no accounts, ads or tracking.$\r$\n$\r$\nOn first launch the app builds a small helper with the C# compiler that comes with Windows. This takes a few seconds and needs no download.$\r$\n$\r$\nClick Next to continue."
  !insertmacro MUI_PAGE_WELCOME

  !insertmacro skipPageIfUpdated
  !define MUI_PAGE_HEADER_TEXT "License"
  !define MUI_PAGE_HEADER_SUBTEXT "Nothing Island is free and open source (MIT License)."
  !define MUI_LICENSEPAGE_TEXT_TOP "Please read the license. Press Page Down to see the rest."
  !define MUI_LICENSEPAGE_TEXT_BOTTOM "Click I Agree to accept the license and continue."
  !insertmacro MUI_PAGE_LICENSE "${PROJECT_DIR}\LICENSE"

  !insertmacro skipPageIfUpdated
  !define MUI_PAGE_HEADER_TEXT "Privacy policy"
  !define MUI_PAGE_HEADER_SUBTEXT "What Nothing Island does with your data."
  !define MUI_LICENSEPAGE_TEXT_TOP "In short: everything stays on this PC. Please read the details."
  !define MUI_LICENSEPAGE_CHECKBOX
  !define MUI_LICENSEPAGE_CHECKBOX_TEXT "I have read and accept the privacy policy"
  !insertmacro MUI_PAGE_LICENSE "${BUILD_RESOURCES_DIR}\privacy.txt"
!macroend

; ------------------------------------------------------------------ setup options (after the folder page)
!macro customPageAfterChangeDir
  ; "" = page never shown (silent install): defaults are start with Windows, no desktop shortcut
  Var niStartup
  Var niDesktop
  Var niStartupBox
  Var niDesktopBox

  Page custom niOptionsShow niOptionsLeave

  Function niOptionsShow
    ${if} ${isUpdated}
      Abort
    ${endif}
    !insertmacro MUI_HEADER_TEXT "Setup options" "Choose how Nothing Island starts."
    nsDialogs::Create 1018
    Pop $0
    ${if} $0 == error
      Abort
    ${endif}

    ${NSD_CreateLabel} 0 0 100% 26u "The island sits at the top of your screen. Press Ctrl+Alt+Space or click it to open the control panel. You can change these later from the tray icon."
    Pop $0

    ${NSD_CreateCheckbox} 0 36u 100% 12u "&Start Nothing Island when I sign in to Windows (recommended)"
    Pop $niStartupBox
    ${if} $niStartup != "0"
      ${NSD_Check} $niStartupBox
    ${endif}

    ${NSD_CreateCheckbox} 0 54u 100% 12u "Create a &desktop shortcut"
    Pop $niDesktopBox
    ${if} $niDesktop == "1"
    ${orIf} ${FileExists} "$DESKTOP\${SHORTCUT_NAME}.lnk"
      ${NSD_Check} $niDesktopBox
    ${endif}

    nsDialogs::Show
  FunctionEnd

  Function niOptionsLeave
    ${NSD_GetState} $niStartupBox $0
    ${if} $0 == ${BST_CHECKED}
      StrCpy $niStartup "1"
    ${else}
      StrCpy $niStartup "0"
    ${endif}
    ${NSD_GetState} $niDesktopBox $0
    ${if} $0 == ${BST_CHECKED}
      StrCpy $niDesktop "1"
    ${else}
      StrCpy $niDesktop "0"
    ${endif}
  FunctionEnd
!macroend

; ------------------------------------------------------------------ install
!macro customInstall
  ${ifNot} ${isUpdated}
    ${if} $niStartup == "0"
      DeleteRegValue HKCU "${NI_RUN_KEY}" "${NI_RUN_NAME}"
    ${else}
      ; same format Electron writes: the quoted exe path, no arguments
      WriteRegStr HKCU "${NI_RUN_KEY}" "${NI_RUN_NAME}" '"$appExe"'
      ; the user just asked for it: clear an old "disabled" mark from Task Manager
      DeleteRegValue HKCU "${NI_APPROVED_KEY}" "${NI_RUN_NAME}"
    ${endif}

    ${if} $niDesktop == "1"
      CreateShortCut "$DESKTOP\${SHORTCUT_NAME}.lnk" "$appExe" "" "$appExe" 0 "" "" "${APP_DESCRIPTION}"
      WinShell::SetLnkAUMI "$DESKTOP\${SHORTCUT_NAME}.lnk" "${APP_ID}"
    ${elseif} $niDesktop == "0"
      Delete "$DESKTOP\${SHORTCUT_NAME}.lnk"
    ${endif}
  ${endif}
!macroend

; ------------------------------------------------------------------ uninstall
; An update (installing a new version over this one) runs this uninstaller with --updated: keep
; everything then. electron-builder's own uninstaller already removes the shortcuts.
!macro customUnInstall
  ${ifNot} ${isUpdated}
    DeleteRegValue HKCU "${NI_RUN_KEY}" "${NI_RUN_NAME}"
    DeleteRegValue HKCU "${NI_APPROVED_KEY}" "${NI_RUN_NAME}"

    ; silent uninstall (/S) keeps the data
    MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "Also delete your Nothing Island settings, calendar link, your own calendar events and screen-time data?$\r$\n$\r$\nChoose No to keep them for a later reinstall." /SD IDNO IDNO niKeepData
      ${if} $installMode == "all"
        SetShellVarContext current
      ${endif}
      RMDir /r "$APPDATA\${NI_DATA_DIR}"
      ${if} $installMode == "all"
        SetShellVarContext all
      ${endif}
    niKeepData:
  ${endif}
!macroend
