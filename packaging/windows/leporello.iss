; The Windows installer. Needs no administrator.
[Setup]
AppId=app.leporello
AppName=Leporello
AppVersion={#Version}
AppPublisher=Leporello
AppPublisherURL=https://github.com/magndotcc/leporello
DefaultDirName={autopf}\Leporello
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile=..\..\LICENSE
SetupIconFile=..\leporello.ico
UninstallDisplayIcon={app}\leporello.ico
OutputDir=..\..\dist
OutputBaseFilename=Leporello-{#Version}-windows-setup
WizardStyle=modern
[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
[Files]
Source: "..\..\build\Leporello-app.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\build\leporello.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\leporello.ico"; DestDir: "{app}"
Source: "..\..\LICENSE"; DestDir: "{app}"
Source: "..\..\THIRD-PARTY.md"; DestDir: "{app}"
Source: "..\..\tools\fonts\OFL.txt"; DestDir: "{app}"; DestName: "FONTS-OFL.txt"
[Icons]
Name: "{autoprograms}\Leporello"; Filename: "{app}\Leporello-app.exe"; IconFilename: "{app}\leporello.ico"
[Run]
Filename: "{app}\Leporello-app.exe"; Description: "Leporello"; Flags: nowait postinstall skipifsilent
[UninstallRun]
Filename: "reg"; Parameters: "delete HKCU\Software\Microsoft\Windows\CurrentVersion\Run /v Leporello /f"; Flags: runhidden; RunOnceId: "autostart"
