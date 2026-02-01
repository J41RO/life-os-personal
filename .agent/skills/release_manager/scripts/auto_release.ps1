# Life OS Global Release
param (
    [string]$Type = "patch",
    [string]$Notes = "Update"
)

$WebPath = "c:\Users\ARKADIA-HOME\Desktop\WorkSpace\mestocker-web"
$WebAppConfig = "$WebPath\src\data\apps-config.ts"

# 1. Calidad
Write-Host "Running Flutter Analyze..."
flutter analyze
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "Running Flutter Test..."
flutter test
if ($LASTEXITCODE -ne 0) { exit 1 }

# 2. Version
$content = Get-Content "pubspec.yaml"
$newV = ""
foreach ($line in $content) {
    if ($line -match "^version:\s+([\d\.]+)\+(\d+)") {
        $v = $Matches[1].Split(".")
        $maj = [int]$v[0]
        $min = [int]$v[1]
        $pat = [int]$v[2]
        $bld = [int]$Matches[2]
        if ($Type -eq "major") { $maj++; $min = 0; $pat = 0 }
        elseif ($Type -eq "minor") { $min++; $pat = 0 }
        else { $pat++ }
        $bld++
        $newV = "$maj.$min.$pat"
        $newFull = "$newV+$bld"
    }
}
$raw = Get-Content "pubspec.yaml" -Raw
$raw = $raw -replace "^version: .*", "version: $newFull"
$raw | Set-Content "pubspec.yaml"

# Assets
$meta = "{`"version`":`"$newV`",`"notes`":`"$Notes`"}"
if (-not (Test-Path "assets")) { mkdir "assets" }
$meta | Set-Content "assets/version_info.json"

# Changelog
$d = Get-Date -Format "yyyy-MM-dd"
$header = "## [$newV] - $d"
$body = "### Contenido"
$old = ""
if (Test-Path "CHANGELOG.md") { $old = Get-Content "CHANGELOG.md" -Raw }
$newLog = "$header`n$body`n$Notes`n`n$old"
$newLog | Set-Content "CHANGELOG.md"

# 3. Web
if (Test-Path $WebAppConfig) {
    $w = Get-Content $WebAppConfig -Raw
    $w = $w -replace "version: 'v[\d\.]+ BETA'", "version: 'v$newV BETA'"
    $w = $w -replace "Life_OS_Finance_v[\d\.]+_Windows\.zip", "Life_OS_Finance_v$newV`_Windows.zip"
    $w = $w -replace "/download/v[\d\.]+", "/download/v$newV"
    $w | Set-Content $WebAppConfig
}

# 4. Git
git add .
$m = "Release v$newV"
git commit -m $m
git tag -a "v$newV" -m $m
git push origin main --tags

if (Test-Path $WebPath) {
    Set-Location $WebPath
    git add .
    git commit -m "Update v$newV"
    git push origin main
}

# 5. Build & Package
Set-Location $PSScriptRoot\..\..\..\
Write-Host "Building Windows Release..."
flutter build windows --release
if ($LASTEXITCODE -ne 0) { exit 1 }

$BuildDir = "build\windows\x64\runner\Release"
$ZipName = "Life_OS_Finance_v$newV`_Windows.zip"
$ZipPath = "releases\$ZipName"

if (-not (Test-Path "releases")) { mkdir "releases" }
if (Test-Path $ZipPath) { Remove-Item $ZipPath }

Write-Host "Compressing to $ZipPath..."
Compress-Archive -Path "$BuildDir\*" -DestinationPath $ZipPath

# 6. GitHub Release info
$Repo = git remote get-url origin
$Repo = $Repo -replace "\.git$", ""
$Repo = $Repo -replace "git@github.com:", "https://github.com/"
$ReleaseUrl = "$Repo/releases/new?tag=v$newV&title=v$newV&body=$Notes"

Write-Host "---------------------------------------------------"
Write-Host "[OK] Release v$newV Ready!"
Write-Host "Zip File: $ZipPath"
Write-Host "Create GitHub Release: $ReleaseUrl"
Write-Host "---------------------------------------------------"
