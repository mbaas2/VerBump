#Requires -Version 5
<#
.SYNOPSIS
    Baut das Microsoft-Store-MSIX-Paket für VerBump (inkl. nativer Windows-11/10-Kontextmenü-DLL).

.PARAMETER SelfSign
    Erstellt bei Bedarf ein lokales Test-Zertifikat (passend zum Publisher im AppxManifest.xml)
    und signiert das MSIX-Paket für lokale Installationstests (Add-AppxPackage).
    Für den Upload ins Microsoft Partner Center NICHT setzen — der Store signiert das Paket selbst.
#>
param(
    [switch]$SelfSign
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root        = $PSScriptRoot
$SrcDir      = Join-Path $Root "src"
$MsixDir     = Join-Path $Root "msix"
$ShellExtDir = Join-Path $SrcDir "VerBumpShellExt"
$ShellBinDir = Join-Path $ShellExtDir "bin"
$StagingDir  = Join-Path $MsixDir "staging"
$OutDir      = Join-Path $Root "installer"

$RawVersion = (Get-Content (Join-Path $SrcDir "VERSION") -Raw).Trim()
$Parts      = $RawVersion.Split('.')
while ($Parts.Count -lt 4) { $Parts += '0' }
$MsixVersion = ($Parts[0..3] -join '.')

Write-Host ""
Write-Host "=== VerBump MSIX Build v$MsixVersion ===" -ForegroundColor Cyan
Write-Host ""

# ── Windows SDK & MSVC suchen ─────────────────────────────────────────────────
$SdkBin = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\10.*" -Directory -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending |
    Where-Object { Test-Path (Join-Path $_.FullName "x64\makeappx.exe") } |
    Select-Object -First 1 -ExpandProperty FullName
if (-not $SdkBin) { throw "Windows SDK (makeappx.exe) nicht gefunden." }
$MakeAppx = Join-Path $SdkBin "x64\makeappx.exe"
$SignTool = Join-Path $SdkBin "x64\signtool.exe"

$VcVars = Get-ChildItem "C:\Program Files\Microsoft Visual Studio\*\*\VC\Auxiliary\Build\vcvars64.bat",
                        "C:\Program Files (x86)\Microsoft Visual Studio\*\*\VC\Auxiliary\Build\vcvars64.bat" `
                        -ErrorAction SilentlyContinue |
    Sort-Object FullName -Descending |
    Select-Object -First 1 -ExpandProperty FullName
if (-not $VcVars) { throw "MSVC vcvars64.bat nicht gefunden." }

# ── 1. .NET 10 Publish (x64, self-contained) ─────────────────────────────────
Write-Host "[1/4] dotnet publish (win-x64)..." -ForegroundColor Yellow
dotnet publish "$SrcDir\VerBump.csproj" `
    -c Release -r win-x64 --self-contained true `
    -p:PublishSingleFile=true -p:DebugType=none `
    --nologo -v quiet
if ($LASTEXITCODE -ne 0) { throw "dotnet publish fehlgeschlagen." }
$PublishDir = Join-Path $SrcDir "bin\Release\net10.0-windows\win-x64\publish"
Write-Host "      OK" -ForegroundColor Green

# ── 2. Native C++ Explorer Context Menu DLL ──────────────────────────────────
Write-Host "[2/4] VerBumpShellExt.dll (MSVC x64)..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $ShellBinDir | Out-Null
$BuildCmd = Join-Path $ShellBinDir "_build.cmd"
$CmdBody = @"
@echo off
call "$VcVars" >nul
cd /d "$ShellBinDir"
cl.exe /nologo /O2 /MT /LD /W4 /EHsc /DUNICODE /D_UNICODE /FeVerBumpShellExt.dll "$ShellExtDir\VerBumpShellExt.cpp" /link /DEF:"$ShellExtDir\VerBumpShellExt.def" ole32.lib shell32.lib shlwapi.lib
"@
Set-Content -Path $BuildCmd -Value $CmdBody -Encoding ASCII
cmd /c "`"$BuildCmd`""
$ClExit = $LASTEXITCODE
Remove-Item $BuildCmd -ErrorAction SilentlyContinue
if ($ClExit -ne 0) { throw "Kompilierung von VerBumpShellExt.dll fehlgeschlagen." }
Write-Host "      OK" -ForegroundColor Green

# ── 3. MSIX Staging ──────────────────────────────────────────────────────────
Write-Host "[3/4] Staging-Verzeichnis vorbereiten..." -ForegroundColor Yellow
if (Test-Path $StagingDir) { Remove-Item -Recurse -Force $StagingDir }
New-Item -ItemType Directory -Force -Path $StagingDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $StagingDir "Assets") | Out-Null

Copy-Item (Join-Path $PublishDir "VerBump.exe")  $StagingDir
Copy-Item (Join-Path $PublishDir "lang.de.json") $StagingDir
Copy-Item (Join-Path $PublishDir "lang.en.json") $StagingDir
Copy-Item (Join-Path $ShellBinDir "VerBumpShellExt.dll") $StagingDir
Copy-Item (Join-Path $MsixDir "Assets\*") (Join-Path $StagingDir "Assets")

$ManifestRaw = Get-Content (Join-Path $MsixDir "AppxManifest.xml") -Raw -Encoding UTF8
$ManifestOut = $ManifestRaw.Replace("__VERSION__", $MsixVersion)
[System.IO.File]::WriteAllText((Join-Path $StagingDir "AppxManifest.xml"), $ManifestOut, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "      OK" -ForegroundColor Green

# ── 4. makeappx pack ─────────────────────────────────────────────────────────
Write-Host "[4/4] makeappx pack..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$MsixOut = Join-Path $OutDir "VerBump-$RawVersion-x64.msix"
& $MakeAppx pack /d $StagingDir /p $MsixOut /o | Out-Host
if ($LASTEXITCODE -ne 0) { throw "makeappx pack fehlgeschlagen." }
Write-Host "      OK  →  $MsixOut" -ForegroundColor Green

# ── Optional: Self-Sign für lokale Tests ─────────────────────────────────────
if ($SelfSign) {
    Write-Host ""
    Write-Host "[SelfSign] Signiere für lokalen Test..." -ForegroundColor Yellow
    [xml]$Xml = $ManifestOut
    $Publisher = $Xml.Package.Identity.Publisher
    $Cert = Get-ChildItem Cert:\CurrentUser\My |
        Where-Object { $_.Subject -eq $Publisher -and $_.EnhancedKeyUsageList.ObjectId -contains "1.3.6.1.5.5.7.3.3" } |
        Sort-Object NotAfter -Descending |
        Select-Object -First 1
    if (-not $Cert) {
        $Cert = New-SelfSignedCertificate -Type Custom -Subject $Publisher -KeyUsage DigitalSignature `
            -FriendlyName "VerBump MSIX Local Test" -CertStoreLocation "Cert:\CurrentUser\My" `
            -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}")
        Write-Host "      Neues Test-Zertifikat erstellt ($($Cert.Thumbprint))." -ForegroundColor DarkGray
        Write-Host "      Hinweis: Zum lokalen Installieren muss das Zertifikat einmalig unter 'Vertrauenswürdige Personen' (LocalMachine\TrustedPeople) importiert sein." -ForegroundColor DarkYellow
    }
    & $SignTool sign /fd SHA256 /sha1 $Cert.Thumbprint $MsixOut | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "signtool sign fehlgeschlagen." }
    Write-Host "      Signiert OK" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== MSIX fertig: $MsixOut ===" -ForegroundColor Green
Write-Host ""
