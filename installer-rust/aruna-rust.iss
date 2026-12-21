; Inno Setup script for Aruna Ground Control Station (Rust + Slint), built by rust-windows.yml.
; Its own AppId and folder: Aruna Ground Control Station V2 stays installed next to it.
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SrcDir
  #define SrcDir "..\src-rust"
#endif

[Setup]
AppId={{69BE02B1-DB3E-4E85-8F9F-7996051BE03B}
AppName=Aruna Ground Control Station
AppVersion={#AppVersion}
AppPublisher=Aruna
DefaultDirName={autopf}\Aruna Ground Control Station Rust
UsePreviousAppDir=no
DefaultGroupName=Aruna Ground Control Station
UsePreviousGroup=no
UninstallDisplayIcon={app}\ArunaGCS.exe
OutputDir=Output
OutputBaseFilename=ArunaGCS-Rust-Setup-{#AppVersion}
SetupIconFile={#SrcDir}\assets\icon.ico
Compression=lzma2/max
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequiredOverridesAllowed=dialog
WizardStyle=modern
WizardImageFile=wizard_100.bmp,wizard_250.bmp
WizardSmallImageFile=wizard_small_100.bmp,wizard_small_250.bmp
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\dist\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; one Aruna Link package only: the one of this version
Type: files; Name: "{app}\link-update\*.zip"
; the old names with "(Rust)" (until 0.9.82): their shortcuts and Start menu folder
Type: files; Name: "{autodesktop}\Aruna Ground Control Station (Rust).lnk"
Type: filesandordirs; Name: "{autoprograms}\Aruna Ground Control Station Rust"

[Icons]
Name: "{group}\Aruna Ground Control Station"; Filename: "{app}\ArunaGCS.exe"
Name: "{group}\Uninstall Aruna Ground Control Station"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Aruna Ground Control Station"; Filename: "{app}\ArunaGCS.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\ArunaGCS.exe"; Description: "{cm:LaunchProgram,Aruna Ground Control Station}"; Flags: nowait postinstall skipifsilent

[Code]
// An Aruna GCS still running (also hidden in the tray) holds the files: stop it before copying / removing them.
procedure StopArunaGcs();
var
  R: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /T /IM ArunaGCS.exe', '', SW_HIDE, ewWaitUntilTerminated, R);
  Sleep(700);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopArunaGcs();
  Result := '';
end;

function InitializeUninstall(): Boolean;
begin
  StopArunaGcs();
  Result := True;
end;
