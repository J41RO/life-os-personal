param (
    [string]$Version = "0.9.8",
    [int]$BuildNumber = 1,
    [string]$CommitMessage = "chore: release v$Version+$BuildNumber"
)

$ErrorActionPreference = "Stop"

Write-Host "Starting Project Relex Build Process (v$Version+$BuildNumber)..."

# 1. auto-update pubspec.yaml version (Simple regex replacement)
$PubspecPath = "pubspec.yaml"
$Content = Get-Content $PubspecPath -Raw
$NewContent = $Content -replace 'version: .*', "version: $Version+$BuildNumber"
Set-Content -Path $PubspecPath -Value $NewContent
Write-Host "Updated pubspec.yaml to v$Version+$BuildNumber"

# 2. Flutter Build
Write-Host "Building Flutter App (Release)..."
$BuildArgs = @("build", "windows", "--release", "--build-name=$Version", "--build-number=$BuildNumber")
Write-Host "Running: flutter $BuildArgs"
& flutter $BuildArgs

if ($LASTEXITCODE -ne 0) {
    Write-Error "Flutter Build Failed!"
    exit $LASTEXITCODE
}

# 3. Inno Setup Compiler
Write-Host "Compiling Installer..."
$PossiblePaths = @(
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe"
)

$ISCC = $null
foreach ($path in $PossiblePaths) {
    if (Test-Path $path) {
        $ISCC = $path
        break
    }
}

if ($null -eq $ISCC) {
    try {
        $ISCC = (Get-Command "ISCC" -ErrorAction SilentlyContinue).Source
    }
    catch {}
}

if ($null -eq $ISCC) {
    Write-Error "Inno Setup Compiler (ISCC.exe) not found. Please install Inno Setup 6."
    exit 1
}

$InstallerScript = "windows\installer\installer.iss"
if (-not (Test-Path $InstallerScript)) {
    Write-Error "Installer script not found at $InstallerScript"
    exit 1
}

# Run ISCC with custom output name
$OutputFileName = "LifeOS_v$($Version)_Setup"
& $ISCC "/DMyAppVersion=$Version" "/O." "/F$OutputFileName" $InstallerScript

if ($LASTEXITCODE -ne 0) {
    Write-Error "Installer Compilation Failed!"
    exit $LASTEXITCODE
}

# Ensure the 'releases' directory exists in the root
$ReleasesDir = "..\releases"
if (-not (Test-Path $ReleasesDir)) {
    New-Item -ItemType Directory -Path $ReleasesDir
}

# Move the created installer to the 'releases' directory if it's currently in windows/installer or root
# Note: ISCC /O. places it in the current directory of the script if not careful.
# Let's verify where it landed and move it to the official releases folder.
$CreatedInstaller = "$OutputFileName.exe"
if (Test-Path $CreatedInstaller) {
    Move-Item -Path $CreatedInstaller -Destination "releases\$OutputFileName.exe" -Force
}

Write-Host "Installer created and saved to releases/$OutputFileName.exe"

# 4. Git Automation
Write-Host "Git Automation..."
git add .
git commit -m "$CommitMessage"
git tag "v$Version"
Write-Host "Changes committed and tagged as v$Version"

Write-Host "Pushing to remote..."
git push origin HEAD
git push origin "v$Version"

Write-Host "Relex Cycle Complete! v$Version is live on GitHub."
