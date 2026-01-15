$basePath = "$env:APPDATA\MeStocker"
Write-Host "Checking basePath: $basePath"

if (Test-Path $basePath) {
    Get-ChildItem -Path $basePath -Filter "MisFinanzas*" | ForEach-Object {
        Write-Host "Removing: $($_.FullName)"
        Remove-Item -Path $_.FullName -Recurse -Force
    }
} else {
    Write-Host "Base path not found."
}

# Also check for 'personal_finance' just in case the organization name wasn't picked up correctly in some builds
$altPath = "$env:APPDATA\personal_finance"
if (Test-Path $altPath) {
     Write-Host "Removing legacy/alt path: $altPath"
     Remove-Item -Path $altPath -Recurse -Force
}

Write-Host "Reset complete."
