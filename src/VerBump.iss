#define SourceDir    SourcePath
#ifndef PublishDir
#define PublishDir   SourceDir + "bin\Release\net10.0-windows\win-x64\publish"
#endif
#define AppName      "VerBump"
#define AppVersion   Trim(FileRead(FileOpen(SourceDir + "VERSION")))
#define AppPublisher "Michael Baas - http://mbaas.de"
#define AppExeName   "VerBump.exe"

; ── Setup ──────────────────────────────────────────────────────────────────────

[Setup]
AppId={{6F3A2B1C-4D7E-4F9A-8C2D-1E5B3A7F9D4E}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
OutputDir=..\installer
OutputBaseFilename=VerBump-Setup-{#AppVersion}
SetupIconFile=verbump.ico
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#AppExeName}

; ── Sprachen ───────────────────────────────────────────────────────────────────

[Languages]
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
de.ShellGroup=Explorer-Integration (aktueller Benutzer):
en.ShellGroup=Explorer integration (current user):
de.TaskContextMenu=Explorer-Kontextmenü: Ordner mit VerBump öffnen
en.TaskContextMenu=Explorer context menu: Open folder with VerBump
de.TaskVersionMenu=Explorer-Kontextmenü: VERSION-Datei öffnen oder direkt erhöhen
en.TaskVersionMenu=Explorer context menu: Open or bump VERSION file
de.TaskSettingsMenu=Explorer-Kontextmenü: verbump-settings.json in VerBump öffnen
en.TaskSettingsMenu=Explorer context menu: Open verbump-settings.json in VerBump
de.TaskDblClick=Doppelklick auf VERSION-Dateien öffnet VerBump (andere Dateien ohne Extension → Öffnen mit)
en.TaskDblClick=Double-click VERSION files to open in VerBump (other extensionless files → Open With)
de.MenuOpenFolder=Mit VerBump öffnen
en.MenuOpenFolder=Open with VerBump
de.MenuOpenFile=In VerBump öffnen
en.MenuOpenFile=Open in VerBump
de.MenuBumpVersion=Version erhöhen
en.MenuBumpVersion=Bump version

; ── Optionale Aufgaben ─────────────────────────────────────────────────────────

[Tasks]
Name: "desktopicon";  Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "contextmenu";  Description: "{cm:TaskContextMenu}";   GroupDescription: "{cm:ShellGroup}"; Flags: unchecked
Name: "versionmenu";  Description: "{cm:TaskVersionMenu}";   GroupDescription: "{cm:ShellGroup}"; Flags: unchecked
Name: "settingsmenu"; Description: "{cm:TaskSettingsMenu}";  GroupDescription: "{cm:ShellGroup}"; Flags: unchecked
Name: "dblclick";     Description: "{cm:TaskDblClick}";      GroupDescription: "{cm:ShellGroup}"; Flags: unchecked

; ── Registry (Explorer-Integration, HKCU — synchron mit VerBump-Einstellungen) ─

[Registry]
; Alte HKLM-Kontextmenü-Einträge aus v1.1.x bereinigen (werden jetzt sauber unter HKCU verwaltet)
Root: HKLM; Subkey: "Software\Classes\Directory\shell\VerBump";            Flags: deletekey dontcreatekey
Root: HKLM; Subkey: "Software\Classes\Directory\Background\shell\VerBump"; Flags: deletekey dontcreatekey
Root: HKLM; Subkey: "Software\Classes\*\shell\VerBump.Open";               Flags: deletekey dontcreatekey
Root: HKLM; Subkey: "Software\Classes\*\shell\VerBump.VERSION";            Flags: deletekey dontcreatekey
Root: HKLM; Subkey: "Software\Classes\*\shell\VerBump.Settings";           Flags: deletekey dontcreatekey

; Kontextmenü für Ordner (Rechtsklick auf Ordner & Ordner-Hintergrund)
Root: HKCU; Subkey: "Software\Classes\Directory\shell\VerBump";                    ValueType: string; ValueName: "";     ValueData: "{cm:MenuOpenFolder}"; Flags: uninsdeletekey; Tasks: contextmenu
Root: HKCU; Subkey: "Software\Classes\Directory\shell\VerBump";                    ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExeName},0"; Tasks: contextmenu
Root: HKCU; Subkey: "Software\Classes\Directory\shell\VerBump\command";            ValueType: string; ValueName: "";     ValueData: """{app}\{#AppExeName}"" ""%1"""; Tasks: contextmenu
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\VerBump";         ValueType: string; ValueName: "";     ValueData: "{cm:MenuOpenFolder}"; Flags: uninsdeletekey; Tasks: contextmenu
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\VerBump";         ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExeName},0"; Tasks: contextmenu
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\VerBump\command"; ValueType: string; ValueName: "";     ValueData: """{app}\{#AppExeName}"" ""%V"""; Tasks: contextmenu

; Kontextmenü für VERSION-Dateien: Öffnen + Untermenü "Version erhöhen"
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Open";                      ValueType: string; ValueName: "";          ValueData: "{cm:MenuOpenFile}"; Flags: uninsdeletekey; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Open";                      ValueType: string; ValueName: "Icon";      ValueData: "{app}\{#AppExeName},0"; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Open";                      ValueType: string; ValueName: "AppliesTo"; ValueData: "System.FileName:=""VERSION"""; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Open\command";              ValueType: string; ValueName: "";          ValueData: """{app}\{#AppExeName}"" ""%1"""; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION";                   ValueType: string; ValueName: "MUIVerb";     ValueData: "{cm:MenuBumpVersion}"; Flags: uninsdeletekey; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION";                   ValueType: string; ValueName: "Icon";        ValueData: "{app}\{#AppExeName},0"; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION";                   ValueType: string; ValueName: "AppliesTo";   ValueData: "System.FileName:=""VERSION"""; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION";                   ValueType: string; ValueName: "SubCommands"; ValueData: ""; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump1";       ValueType: string; ValueName: "MUIVerb";     ValueData: "Major +"; Flags: uninsdeletekey; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump1\command"; ValueType: string; ValueName: "";          ValueData: """{app}\{#AppExeName}"" ""%1"" --bump=1"; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump2";       ValueType: string; ValueName: "MUIVerb";     ValueData: "Minor +"; Flags: uninsdeletekey; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump2\command"; ValueType: string; ValueName: "";          ValueData: """{app}\{#AppExeName}"" ""%1"" --bump=2"; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump3";       ValueType: string; ValueName: "MUIVerb";     ValueData: "Patch +"; Flags: uninsdeletekey; Tasks: versionmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.VERSION\shell\Bump3\command"; ValueType: string; ValueName: "";          ValueData: """{app}\{#AppExeName}"" ""%1"" --bump=3"; Tasks: versionmenu

; Kontextmenü für verbump-settings.json
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Settings";                  ValueType: string; ValueName: "";          ValueData: "{cm:MenuOpenFile}"; Flags: uninsdeletekey; Tasks: settingsmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Settings";                  ValueType: string; ValueName: "Icon";      ValueData: "{app}\{#AppExeName},0"; Tasks: settingsmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Settings";                  ValueType: string; ValueName: "AppliesTo"; ValueData: "System.FileName:=""verbump-settings.json"""; Tasks: settingsmenu
Root: HKCU; Subkey: "Software\Classes\*\shell\VerBump.Settings\command";          ValueType: string; ValueName: "";          ValueData: """{app}\{#AppExeName}"" ""%1"""; Tasks: settingsmenu

; Doppelklick auf VERSION (Dateien ohne Extension, Smart-Fallback für andere Dateien)
Root: HKCU; Subkey: "Software\Classes\.";                                         ValueType: string; ValueName: ""; ValueData: "VerBump.VERSIONFile"; Flags: uninsdeletevalue; Tasks: dblclick
Root: HKCU; Subkey: "Software\Classes\VerBump.VERSIONFile";                       ValueType: string; ValueName: ""; ValueData: "VERSION file"; Flags: uninsdeletekey; Tasks: dblclick
Root: HKCU; Subkey: "Software\Classes\VerBump.VERSIONFile\DefaultIcon";           ValueType: string; ValueName: ""; ValueData: "{app}\{#AppExeName},0"; Tasks: dblclick
Root: HKCU; Subkey: "Software\Classes\VerBump.VERSIONFile\shell\open\command";    ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExeName}"" --open-extensionless ""%1"""; Tasks: dblclick

; ── Dateien ────────────────────────────────────────────────────────────────────

[Files]
; Hauptprogramm
Source: "{#PublishDir}\{#AppExeName}"; DestDir: "{app}"; Flags: ignoreversion

; Sprachdateien
Source: "{#PublishDir}\lang.de.json"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PublishDir}\lang.en.json"; DestDir: "{app}"; Flags: ignoreversion

; VerBump-settings.json wird beim ersten Start automatisch in %APPDATA%\VerBump\ erstellt

; ── Verknüpfungen ──────────────────────────────────────────────────────────────

[Icons]
Name: "{group}\{#AppName}";                    Filename: "{app}\{#AppExeName}"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{commondesktop}\{#AppName}";            Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

; ── Nach der Installation starten ─────────────────────────────────────────────

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; \
    Flags: nowait postinstall skipifsilent
