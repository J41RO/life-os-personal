<#
.SYNOPSIS
    Compiles a new Release for Life OS Finance Personal.
    - Auto-increments Build Number in pubspec.yaml.
    - Builds Flutter Release (Windows).
    - Compiles Installer with Inno Setup.
    - Organizes artifacts in releases/archive/v{VERSION}/.
    - Generates documentation (CHANGELOG, METADATA, SHA256SUMS).
    - Updates releases/current/ symlink.
    - Creates Git commit and tag.

.PARAMETER MissionName
    Optional name of the mission or feature (e.g., "WalletEngine"). Used in commit message.

.PARAMETER SkipGit
    Skip Git commit and tag creation.

.EXAMPLE
    .\build_release_mvp.ps1 -MissionName "WalletEngine"
    
.EXAMPLE
    .\build_release_mvp.ps1 -MissionName "BugFixes" -SkipGit
#>

param (
    [string]$MissionName = "Update",
    [switch]$SkipGit = $false
)

$ErrorActionPreference = "Stop"

# --- CONFIGURATION ---
$PubspecPath = "..\pubspec.yaml"
$IssPath = "..\installer\setup.iss"
$ProjectRoot = ".."

Write-Host "`n🚀 Life OS Finance - Release Builder" -ForegroundColor Cyan
Write-Host "=" * 50 -ForegroundColor Gray

# --- 1. READ & UPDATE VERSION ---
Write-Host "`n📖 Step 1: Reading version from pubspec.yaml..." -ForegroundColor Yellow

$Content = Get-Content $PubspecPath
$VersionLine = $Content | Where-Object { $_ -match "^version: " }
if (-not $VersionLine) {
    throw "Could not find version in pubspec.yaml"
}

# Parse current version (e.g., version: 1.0.0+1)
$VersionString = $VersionLine -replace "version: ", ""
$Parts = $VersionString -split "\+"
$BaseVersion = $Parts[0]  # e.g., "1.0.0"
$CurrentBuildNumber = [int]$Parts[1]

# Increment build number
$NewBuildNumber = $CurrentBuildNumber + 1
$NewVersion = "$BaseVersion+$NewBuildNumber"
$VersionLabel = "v$BaseVersion"

Write-Host "   Current: $VersionString" -ForegroundColor Gray
Write-Host "   New:     $NewVersion ($VersionLabel)" -ForegroundColor Green

# Update pubspec.yaml
$NewContent = $Content -replace "^version: .*", "version: $NewVersion"
$NewContent | Set-Content $PubspecPath
Write-Host "   ✅ pubspec.yaml updated" -ForegroundColor Green

# --- 2. CHECK IF VERSION EXISTS ---
Write-Host "`n🔍 Step 2: Checking if version already exists..." -ForegroundColor Yellow

$ReleaseFolder = "$ProjectRoot\releases\archive\$VersionLabel"
if (Test-Path $ReleaseFolder) {
    throw "Release folder already exists: $ReleaseFolder`nPlease increment version manually in pubspec.yaml"
}

# --- 3. BUILD FLUTTER ---
Write-Host "`n🔨 Step 3: Building Flutter Windows Release..." -ForegroundColor Yellow

Set-Location $ProjectRoot
& flutter build windows --release
if ($LASTEXITCODE -ne 0) { 
    Set-Location "scripts"
    throw "Flutter Build Failed" 
}
Set-Location "scripts"

Write-Host "   ✅ Flutter build completed" -ForegroundColor Green

# --- 4. COMPILE INSTALLER ---
Write-Host "`n📦 Step 4: Compiling Installer with Inno Setup..." -ForegroundColor Yellow

# Find ISCC
$IsccCmd = $null
$IsccPath = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if (Test-Path $IsccPath) {
    $IsccCmd = $IsccPath
}
elseif (Get-Command "iscc" -ErrorAction SilentlyContinue) {
    $IsccCmd = "iscc"
}
else {
    throw "Inno Setup Compiler (ISCC.exe) not found. Please install Inno Setup 6."
}

# Update setup.iss version
$IssContent = Get-Content $IssPath
$IssContent = $IssContent -replace '#define AppVersion ".*"', "#define AppVersion `"$BaseVersion`""
$IssContent | Set-Content $IssPath

# Compile installer
$InstallerName = "LifeOS_Personal_${VersionLabel}_Setup"
& $IsccCmd "/DOutputBaseFilename=$InstallerName" $IssPath
if ($LASTEXITCODE -ne 0) { throw "Installer Compilation Failed" }

Write-Host "   ✅ Installer compiled: $InstallerName.exe" -ForegroundColor Green

# --- 5. ORGANIZE ARTIFACTS ---
Write-Host "`n📁 Step 5: Organizing release artifacts..." -ForegroundColor Yellow

# Create release folder
New-Item -ItemType Directory -Path $ReleaseFolder -Force | Out-Null

# Move installer
$InnoOutputDir = "$ProjectRoot\installer\Output"
$InstallerFile = "$InnoOutputDir\$InstallerName.exe"

if (Test-Path $InstallerFile) {
    Move-Item -Path $InstallerFile -Destination "$ReleaseFolder\$InstallerName.exe" -Force
    Write-Host "   ✅ Installer moved to release folder" -ForegroundColor Green
}
else {
    throw "Installer file not found at $InstallerFile"
}

# --- 6. GENERATE DOCUMENTATION ---
Write-Host "`n📝 Step 6: Generating documentation..." -ForegroundColor Yellow

# Generate SHA256SUMS
$InstallerPath = "$ReleaseFolder\$InstallerName.exe"
$Hash = (Get-FileHash $InstallerPath -Algorithm SHA256).Hash
"$Hash  $InstallerName.exe" | Out-File "$ReleaseFolder\SHA256SUMS" -Encoding ASCII
Write-Host "   ✅ SHA256SUMS created" -ForegroundColor Green

# Generate METADATA.json
$Metadata = @{
    version     = $VersionLabel
    buildNumber = $NewBuildNumber
    releaseDate = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
    missionName = $MissionName
    installer   = @{
        filename = "$InstallerName.exe"
        sha256   = $Hash
        size     = (Get-Item $InstallerPath).Length
    }
} | ConvertTo-Json -Depth 10
$Metadata | Out-File "$ReleaseFolder\METADATA.json" -Encoding UTF8
Write-Host "   ✅ METADATA.json created" -ForegroundColor Green

# Generate CHANGELOG.md
$ChangelogContent = @"
# Changelog - $VersionLabel

**Release Date:** $(Get-Date -Format "yyyy-MM-dd")  
**Mission:** $MissionName

## Changes

- TODO: Add changes manually

## Installation

**File:** ``$InstallerName.exe``  
**SHA256:** ``$Hash``

---

For full history, see main CHANGELOG.md in project root.
"@
$ChangelogContent | Out-File "$ReleaseFolder\CHANGELOG.md" -Encoding UTF8
Write-Host "   ✅ CHANGELOG.md created" -ForegroundColor Green

# Generate README.md
$ReadmeContent = @"
# Release $VersionLabel

**Mission:** $MissionName  
**Date:** $(Get-Date -Format "yyyy-MM-dd")  
**Build:** $NewBuildNumber

## 📦 Files

| File | Size | SHA256 |
|------|------|--------|
| ``$InstallerName.exe`` | $([math]::Round((Get-Item $InstallerPath).Length / 1MB, 2)) MB | ``$Hash`` |

## 🚀 Installation

1. Download ``$InstallerName.exe``
2. Verify SHA256 checksum (see SHA256SUMS)
3. Run installer
4. Follow installation wizard

## 📝 Changes

See ``CHANGELOG.md`` for details.

---

**Previous Version:** v$($Parts[0] -replace '\d+$', ([int]($Parts[0] -split '\.')[-1] - 1))  
**Next Version:** TBD
"@
$ReadmeContent | Out-File "$ReleaseFolder\README.md" -Encoding UTF8
Write-Host "   ✅ README.md created" -ForegroundColor Green

# --- 7. UPDATE CURRENT SYMLINK ---
Write-Host "`n🔗 Step 7: Updating releases/current/..." -ForegroundColor Yellow

$CurrentFolder = "$ProjectRoot\releases\current"
if (Test-Path $CurrentFolder) {
    Remove-Item $CurrentFolder -Recurse -Force
}
Copy-Item -Path $ReleaseFolder -Destination $CurrentFolder -Recurse
Write-Host "   ✅ releases/current/ updated" -ForegroundColor Green

# --- 8. GIT COMMIT & TAG ---
if (-not $SkipGit) {
    Write-Host "`n🔖 Step 8: Creating Git commit and tag..." -ForegroundColor Yellow
    
    Set-Location $ProjectRoot
    
    # Add changes
    & git add pubspec.yaml installer/setup.iss
    
    # Commit
    $CommitMessage = "release: $VersionLabel - $MissionName`n`nAuto-generated release commit"
    & git commit -m $CommitMessage
    
    # Tag
    $TagMessage = "Release ${VersionLabel}: $MissionName"
    & git tag -a $VersionLabel -m $TagMessage -f
    
    Set-Location "scripts"
    
    Write-Host "   ✅ Git commit and tag created" -ForegroundColor Green
    Write-Host "   📌 Tag: $VersionLabel" -ForegroundColor Cyan
}
else {
    Write-Host "`nStep 8: Skipping Git operations (SkipGit flag)" -ForegroundColor Gray
}

# --- SUMMARY ---
Write-Host "--------------------------------------------------" -ForegroundColor Gray
Write-Host "RELEASE COMPLETE!" -ForegroundColor Magenta
Write-Host "Version:  $VersionLabel" -ForegroundColor Cyan
Write-Host "Build:    $NewBuildNumber" -ForegroundColor Cyan
Write-Host "Location: $ReleaseFolder" -ForegroundColor Cyan
Write-Host "Mission:  $MissionName" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Review CHANGELOG.md and add detailed changes"
Write-Host "   2. Test the installer"
if (-not $SkipGit) {
    Write-Host "   3. Push to Git: git push origin main"
    Write-Host "   4. Push Tags:   git push origin $VersionLabel"
}
Write-Host "--------------------------------------------------" -ForegroundColor Gray
