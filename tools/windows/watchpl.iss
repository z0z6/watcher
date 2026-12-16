; Instalator Windows (Inno Setup 6). Budowany przez workflow build.yml:
;   iscc /DAppVersion=0.2.0 /DSourceDir=...\build\windows\x64\runner\Release /DOutDir=... watchpl.iss
; Instalacja dla bieżącego użytkownika (bez uprawnień administratora), do %LOCALAPPDATA%\Programs\WatchPL.
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{8C1F4E2A-5B7D-4C3E-9A61-2F0D7B9E4A11}
AppName=WatchPL
AppVersion={#AppVersion}
AppPublisher=z0z6
AppPublisherURL=https://github.com/z0z6/watcher
DefaultDirName={localappdata}\Programs\WatchPL
DefaultGroupName=WatchPL
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir={#OutDir}
OutputBaseFilename=WatchPL-{#AppVersion}-setup
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\watchpl.exe
Compression=lzma2/max
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern

[Languages]
Name: "polish"; MessagesFile: "compiler:Languages\Polish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\WatchPL"; Filename: "{app}\watchpl.exe"
Name: "{autodesktop}\WatchPL"; Filename: "{app}\watchpl.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\watchpl.exe"; Description: "{cm:LaunchProgram,WatchPL}"; Flags: nowait postinstall skipifsilent
