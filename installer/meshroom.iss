; Inno Setup script for the Windows installer of Meshroom (https://jrsoftware.org/isinfo.php).
; Packages a frozen Meshroom folder (e.g. the extracted Meshroom-<label>-windows-full.zip) into a single setup .exe:
;   iscc /DAppVersion=2026.1.0 /DSourceDir=C:\path\to\Meshroom-2026.1.0-windows-full installer\meshroom.iss
; The installer is written to installer\Output\.

#ifndef AppVersion
  #error Define the version: /DAppVersion=<MAJOR.MINOR.PATCH>
#endif
#ifndef SourceDir
  #error Define the folder to package: /DSourceDir=<frozen Meshroom folder>
#endif

[Setup]
; Never change the AppId: it identifies Meshroom, so that a new version installs over the previous one.
AppId={{1D7415C4-0707-4630-B8C7-3CC7D08293CC}
AppName=Meshroom
AppVersion={#AppVersion}
AppPublisher=AliceVision
AppPublisherURL=https://alicevision.org
DefaultDirName={autopf}\Meshroom
DefaultGroupName=Meshroom
; Per-user install by default: local plugins are installed in the "plugins" folder next to the executable,
; which must stay writable without admin rights (not the case under Program Files).
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile=..\COPYING.md
SetupIconFile=..\meshroom\ui\img\meshroom.ico
UninstallDisplayIcon={app}\Meshroom.exe
OutputBaseFilename=Meshroom-{#AppVersion}-windows-setup
Compression=lzma2
SolidCompression=yes
; The full bundle is larger than the ~2 GB a single setup .exe can hold: split into setup .exe + .bin files.
DiskSpanning=yes
WizardStyle=modern

[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; Installing over a previous version: remove its application files so that no stale one is left,
; but keep the user's "plugins" folder.
Type: filesandordirs; Name: "{app}\lib"
Type: filesandordirs; Name: "{app}\bin"
Type: filesandordirs; Name: "{app}\aliceVision"
Type: filesandordirs; Name: "{app}\qtPlugins"
Type: filesandordirs; Name: "{app}\python"
Type: filesandordirs; Name: "{app}\git"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\Meshroom"; Filename: "{app}\Meshroom.exe"
Name: "{group}\{cm:UninstallProgram,Meshroom}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Meshroom"; Filename: "{app}\Meshroom.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Meshroom.exe"; Description: "{cm:LaunchProgram,Meshroom}"; Flags: postinstall nowait skipifsilent
