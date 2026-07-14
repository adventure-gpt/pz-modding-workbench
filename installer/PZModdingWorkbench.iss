#define MyAppName "PZ Modding Workbench"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "PZ Modding Workbench contributors"
#define MyAppURL "https://github.com/adventure-gpt/pz-modding-workbench"

[Setup]
AppId={{8B9EDAF3-6214-4ACB-A91B-B66552F63A44}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={localappdata}\Programs\PZModdingWorkbench
DefaultGroupName=PZ Modding Workbench
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\release
OutputBaseFilename=PZ-Modding-Workbench-Setup-{#MyAppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes
UninstallDisplayIcon={app}\assets\workbench.ico
LicenseFile=..\LICENSE
ArchitecturesAllowed=x64compatible

[Files]
Source: "..\workbench\*"; DestDir: "{app}"; Excludes: "__pycache__\*;*.pyc;config\workbench.json;config\*.backup-*;state\*;cache\*;turns\open\*"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Workbench documentation"; Filename: "{app}\docs\INDEX.md"
Name: "{group}\Configure PZ Modding Workbench"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install\Configure-PZWorkbench.ps1"" -WorkbenchRoot ""{app}"""; WorkingDir: "{app}"
Name: "{group}\Run workbench doctor"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\pz-workbench.ps1"" doctor"; WorkingDir: "{app}"

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install\Configure-PZWorkbench.ps1"" -WorkbenchRoot ""{app}"" -WorkspaceRoot ""{code:GetWorkspaceRoot}"" -GameRoot ""{code:GetGameRoot}"" -CodexHome ""{code:GetCodexHome}"""; StatusMsg: "Configuring Codex and indexing your Project Zomboid workspace..."; Flags: waituntilterminated
Filename: "{app}\docs\INDEX.md"; Description: "Open the documentation index"; Flags: postinstall shellexec skipifsilent nowait

[UninstallRun]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install\Remove-PZWorkbenchIntegration.ps1"" -WorkbenchRoot ""{app}"""; RunOnceId: "RemoveCodexIntegration"; Flags: runhidden waituntilterminated

[Code]
var
  PathsPage: TInputDirWizardPage;

function DefaultGameRoot(): String;
var
  SteamRoot: String;
  Candidate: String;
begin
  Candidate := ExpandConstant('{pf32}\Steam\steamapps\common\ProjectZomboid');
  if FileExists(Candidate + '\projectzomboid.jar') then
  begin
    Result := Candidate;
    exit;
  end;
  if RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', SteamRoot) then
  begin
    Candidate := SteamRoot + '\steamapps\common\ProjectZomboid';
    if FileExists(Candidate + '\projectzomboid.jar') then
    begin
      Result := Candidate;
      exit;
    end;
  end;
  Result := '';
end;

procedure InitializeWizard();
var
  ParamValue: String;
begin
  PathsPage := CreateInputDirPage(wpSelectDir,
    'Connect your Project Zomboid workspace',
    'The installer found sensible defaults. Change only paths that differ on this PC.',
    'The source workspace contains the mods you author. The game folder must contain projectzomboid.jar. Codex Home receives the personal skill.',
    False, 'Select folder');
  PathsPage.Add('Mod source workspace:');
  PathsPage.Add('Project Zomboid game folder:');
  PathsPage.Add('Codex Home:');
  ParamValue := ExpandConstant('{param:WORKSPACE}');
  if ParamValue <> '' then PathsPage.Values[0] := ParamValue
  else PathsPage.Values[0] := ExpandConstant('{userprofile}\Zomboid\Workshop');
  ParamValue := ExpandConstant('{param:GAME}');
  if ParamValue <> '' then PathsPage.Values[1] := ParamValue
  else PathsPage.Values[1] := DefaultGameRoot();
  ParamValue := ExpandConstant('{param:CODEX}');
  if ParamValue <> '' then PathsPage.Values[2] := ParamValue
  else PathsPage.Values[2] := ExpandConstant('{userprofile}\.codex');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = PathsPage.ID then
  begin
    if not FileExists(PathsPage.Values[1] + '\projectzomboid.jar') then
    begin
      MsgBox('Select the Project Zomboid folder that contains projectzomboid.jar.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;

function GetWorkspaceRoot(Param: String): String;
begin
  Result := PathsPage.Values[0];
end;

function GetGameRoot(Param: String): String;
begin
  Result := PathsPage.Values[1];
end;

function GetCodexHome(Param: String): String;
begin
  Result := PathsPage.Values[2];
end;
