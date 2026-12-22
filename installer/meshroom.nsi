; NSIS script of the Windows installer of Meshroom (https://nsis.sourceforge.io).
; Packages a frozen Meshroom folder (e.g. the extracted Meshroom-<label>-windows-full.zip) into a single setup .exe:
;   makensis /DVERSION=2026.1.0 /DSOURCE_DIR=C:\path\to\Meshroom-2026.1.0-windows-full installer\meshroom.nsi
; Writes installer\Meshroom-<VERSION>-windows-setup.exe.
; Also built and tested by the "Manual build" workflow (.github/workflows/build-manual.yml).
;
; Installs for the current user only: local plugins are installed in the "plugins" folder next to the executable,
; which must stay writable without admin rights (not the case under Program Files).

!ifndef VERSION
  !error "Define the version: /DVERSION=<MAJOR.MINOR.PATCH>"
!endif
!ifndef SOURCE_DIR
  !error "Define the folder to package: /DSOURCE_DIR=<frozen Meshroom folder>"
!endif

!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Meshroom"

Unicode true
; Not /SOLID: the 32-bit makensis cannot map the solid block of the full build (> 2 GB uncompressed),
; "Internal compiler error #12345: error mmapping datablock"
SetCompressor lzma
RequestExecutionLevel user
Name "Meshroom ${VERSION}"
OutFile "Meshroom-${VERSION}-windows-setup.exe"
; Browsing for another folder appends "Meshroom" to it: the install folder is always dedicated to Meshroom
InstallDir "$LOCALAPPDATA\Programs\Meshroom"
; Upgrades go to the folder of the previous install
InstallDirRegKey HKCU "${UNINSTALL_KEY}" "InstallLocation"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!define MUI_ICON "..\meshroom\ui\img\meshroom.ico"
!define MUI_UNICON "..\meshroom\ui\img\meshroom.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Meshroom.exe"
!insertmacro MUI_PAGE_LICENSE "..\COPYING.md"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; Remove the application files (top-level folders of the frozen build, and the files at the root),
; but keep the user's "plugins" folder
!macro RemoveAppFiles
  RMDir /r "$INSTDIR\aliceVision"
  RMDir /r "$INSTDIR\bin"
  RMDir /r "$INSTDIR\git"
  RMDir /r "$INSTDIR\lib"
  RMDir /r "$INSTDIR\python"
  RMDir /r "$INSTDIR\qtPlugins"
  RMDir /r "$INSTDIR\share"
  Delete "$INSTDIR\*.*"
!macroend

Section
  SetShellVarContext current
  ; Installing over a previous version: remove its files so that no stale one is left
  ${If} ${FileExists} "$INSTDIR\Meshroom.exe"
    !insertmacro RemoveAppFiles
  ${EndIf}

  SetOutPath "$INSTDIR"
  File /r "${SOURCE_DIR}\*.*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Meshroom.lnk" "$INSTDIR\Meshroom.exe"

  ; Entry in "Installed apps" (current user)
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "Meshroom"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "AliceVision"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "URLInfoAbout" "https://alicevision.org"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\Meshroom.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  !insertmacro RemoveAppFiles
  Delete "$SMPROGRAMS\Meshroom.lnk"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  ; Only removed when empty: the user's plugins are kept
  RMDir "$INSTDIR"
SectionEnd
