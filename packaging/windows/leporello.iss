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
CloseApplications=no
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
[UninstallDelete]
Type: files; Name: "{app}\*.old*"
Type: files; Name: "{app}\language.txt"
[UninstallRun]
Filename: "reg"; Parameters: "delete HKCU\Software\Microsoft\Windows\CurrentVersion\Run /v Leporello /f"; Flags: runhidden; RunOnceId: "autostart"
[Code]
// Updates arrive while Leporello, its service or an agent's connection is running. Windows lets a running
// program be renamed but not overwritten, so the old files step aside and go away with the next update.
function StepAside(Name: String): Boolean;
var
  Path: String;
  I: Integer;
begin
  Path := ExpandConstant('{app}\') + Name;
  Result := True;
  for I := 0 to 19 do DeleteFile(Path + '.old' + IntToStr(I));
  if not FileExists(Path) then Exit;
  for I := 0 to 19 do
    if not FileExists(Path + '.old' + IntToStr(I)) then begin
      Result := RenameFile(Path, Path + '.old' + IntToStr(I));
      Exit;
    end;
  Result := False;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not StepAside('Leporello-app.exe') or not StepAside('leporello.exe') then Result := 'Leporello is in use. Close it and try again.';
end;

// Leporello starts in the language chosen here.
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then SaveStringToFile(ExpandConstant('{app}\language.txt'), ActiveLanguage(), False);
end;

procedure PutBack(Name: String);
var
  Path: String;
  I: Integer;
begin
  Path := ExpandConstant('{app}\') + Name;
  for I := 0 to 19 do
    if not FileExists(Path) and FileExists(Path + '.old' + IntToStr(I)) then RenameFile(Path + '.old' + IntToStr(I), Path);
end;

procedure DeinitializeSetup();
begin
  // After an installation that didn't finish, the old version comes back.
  try
    PutBack('Leporello-app.exe');
    PutBack('leporello.exe');
  except
  end;
end;
