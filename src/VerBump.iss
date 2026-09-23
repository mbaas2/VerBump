#define SourceDir    "C:\Users\mb\Documents\LibreAutomate\Main\exe\VerBump"
#define AppName      "VerBump"
#define AppVersion   Trim(FileRead(FileOpen("C:\Git\mb_settings\LibreAutomate\files\VerBump\VERSION")))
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
OutputDir=C:\Users\mb\Documents\LibreAutomate\Main\installer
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

; ── Optionale Aufgaben ─────────────────────────────────────────────────────────

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; ── Dateien ────────────────────────────────────────────────────────────────────

[Files]
; Hauptprogramm
Source: "{#SourceDir}\{#AppExeName}";  DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceDir}\VerBump.dll";    DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceDir}\Au.dll";         DestDir: "{app}"; Flags: ignoreversion

; Native Laufzeit-Komponenten (32-bit, 64-bit, ARM)
Source: "{#SourceDir}\32\*";           DestDir: "{app}\32"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SourceDir}\64\*";           DestDir: "{app}\64"; Flags: ignoreversion recursesubdirs createallsubdirs

; Sprachdateien
Source: "{#SourceDir}\lang.de.json";   DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceDir}\lang.en.json";   DestDir: "{app}"; Flags: ignoreversion

; Dokumentation
Source: "{#SourceDir}\README.de.md";   DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceDir}\README.en.md";   DestDir: "{app}"; Flags: ignoreversion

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

; ── .NET-Prüfung & Download ────────────────────────────────────────────────────

[Code]

// Prüft ob Microsoft.WindowsDesktop.App 8.x installiert ist
function IsDotNet8DesktopInstalled: Boolean;
var
  FindRec: TFindRec;
begin
  Result := False;
  if FindFirst(ExpandConstant('{pf}\dotnet\shared\Microsoft.WindowsDesktop.App\8.*'), FindRec) then begin
    Result := (FindRec.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0;
    FindClose(FindRec);
  end;
end;

// Versucht .NET 8 via winget zu installieren; gibt True zurück wenn erfolgreich
function InstallDotNet8ViaWinget: Boolean;
var
  resultCode: Integer;
begin
  Result := Exec(
    'winget',
    'install Microsoft.DotNet.DesktopRuntime.8 --accept-source-agreements --accept-package-agreements --silent',
    '', SW_SHOW, ewWaitUntilTerminated, resultCode);
  Result := Result and (resultCode = 0);
end;

function InitializeSetup: Boolean;
var
  answer: Integer;
  installed: Boolean;
begin
  Result := True;

  if IsDotNet8DesktopInstalled then
    Exit;

  // .NET 8 fehlt — Nutzer fragen
  answer := MsgBox(
    '.NET 8 Windows Desktop Runtime wurde nicht gefunden.' + #13#10#13#10 +
    'Soll die Installation jetzt automatisch über winget erfolgen?' + #13#10 +
    '(Erfordert Windows 10/11 mit winget)' + #13#10#13#10 +
    'Ja    = Jetzt über winget installieren' + #13#10 +
    'Nein  = Ich installiere .NET 8 selbst' + #13#10 +
    'Abbrechen = Setup beenden',
    mbConfirmation, MB_YESNOCANCEL);

  case answer of
    IDYES: begin
      installed := InstallDotNet8ViaWinget;
      if not installed then begin
        MsgBox(
          'winget konnte .NET 8 nicht installieren.' + #13#10#13#10 +
          'Bitte in einer Administrator-Eingabeaufforderung ausführen:' + #13#10 +
          'winget install Microsoft.DotNet.DesktopRuntime.8' + #13#10#13#10 +
          'Danach das Setup erneut starten.',
          mbError, MB_OK);
        Result := False;
      end;
    end;
    IDNO: begin
      // Weiter ohne .NET — Nutzer hat versprochen es selbst zu erledigen
    end;
    IDCANCEL: begin
      Result := False;
    end;
  end;
end;
