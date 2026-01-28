<#
.SYNOPSIS
    Compiles a new MVP Release (v1.0.0-XXX).
    - Auto-increments Build Number in pubspec.yaml.
    - Updates Inno Setup Version.
    - Builds Flutter Release (Windows).
    - Compiles Installer.
    - Moves artifacts to releases/ folder.

.PARAMETER MissionName
    Optional name of the mission or task (e.g., "IronVault"). Used in folder naming.

.EXAMPLE
    .\build_release_mvp.ps1 -MissionName "IronVault"
#>

param (
    [string]$MissionName = "Update"
)

$ErrorActionPreference = "Stop"

# --- CONFIGURATION ---
$PubspecPath = "..\pubspec.yaml"
$IssPath = "..\installer\setup.iss"
$BaseVersion = "1.0.0" # Fixed for MVP as requested

# --- 1. READ & UPDATE VERSION ---
Write-Host "🔍 Reading pubspec.yaml..." -ForegroundColor Cyan

$Content = Get-Content $PubspecPath
$VersionLine = $Content | Where-Object { $_ -match "^version: " }
if (-not $VersionLine) {
    Write-Error "Could not find version in pubspec.yaml"
}

# Parse current version (e.g., version: 1.1.0+11)
$VersionString = $VersionLine -replace "version: ", ""
$Parts = $VersionString -split "\+"
$CurrentBuildNumber = [int]$Parts[1]

# Increment
$NewBuildNumber = $CurrentBuildNumber + 1
$NewBuildString = "{0:D3}" -f $NewBuildNumber # 001, 002...

# User Format: v1.0.0-00X
$UserVersionLabel = "v$BaseVersion-$NewBuildString"
$PubspecVersion = "$BaseVersion+$NewBuildNumber"

Write-Host "New Version Detected: $UserVersionLabel -- Standard: $PubspecVersion" -ForegroundColor Green

# Update pubspec.yaml
$NewContent = $Content -replace "^version: .*", "version: $PubspecVersion"
$NewContent | Set-Content $PubspecPath

Write-Host "✅ pubspec.yaml updated." -ForegroundColor Gray

# --- 2. BUILD FLUTTER ---
Write-Host "🔨 Building Flutter Windows Release..." -ForegroundColor Cyan
Set-Location ".."
& flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "Flutter Build Failed" }
Set-Location "scripts"

# --- 3. COMPILE INSTALLER ---
Write-Host "📦 Compiling Installer with Inno Setup..." -ForegroundColor Cyan

# Check for ISCC
if (-not (Get-Command "iscc" -ErrorAction SilentlyContinue)) {
    Write-Warning "ISCC (Inno Setup) not found in PATH. Checking standard locations..."
    $IsccPath = "${env:ProgramFiles(x86)}\Inno Setup 6\iscc.exe"
    if (-not (Test-Path $IsccPath)) {
        throw "Inno Setup Compiler (iscc.exe) not found. Please install Inno Setup 6."
    }
    Set-Alias iscc $IsccPath
}

# Compile with override params
# We override AppVersion and OutputBaseFilename
$InstallerName = "LifeOS_MVP_${UserVersionLabel}_${MissionName}_Setup"
& iscc "/DAppVersion=$BaseVersion" "/DOutputBaseFilename=$InstallerName" $IssPath
if ($LASTEXITCODE -ne 0) { throw "Installer Compilation Failed" }

# --- 4. ORGANIZE ARTIFACTS ---
$ReleaseFolder = "..\releases\${UserVersionLabel}_${MissionName}"
if (-not (Test-Path $ReleaseFolder)) {
    New-Item -ItemType Directory -Path $ReleaseFolder | Out-Null
}

# Move Installer (Default Inno output is usually "Output" inside installer folder)
$InnoOutputDir = "..\installer\Output"
$InstallerFile = "$InnoOutputDir\$InstallerName.exe"

if (Test-Path $InstallerFile) {
    Move-Item -Path $InstallerFile -Destination $ReleaseFolder -Force
    Write-Host "✅ Installer moved to: $ReleaseFolder" -ForegroundColor Green
}
else {
    Write-Error "Installer file not found at $InstallerFile"
}

# Optional: Zip the executable (Portable)
# ... skipping for now to keep script simple

Write-Host "🎉 RELEASE COMPLETE: $UserVersionLabel" -ForegroundColor Magenta
Write-Host "📂 Location: $ReleaseFolder"
