param (
    [string]$Version = "",
    [string]$ReleaseNotes = "Release v$Version"
)

if ($Version -eq "") {
    Write-Error "Debes especificar una versión (ej. 1.2.0)"
    exit 1
}

$ErrorActionPreference = "Stop"

Write-Host "🚀 Iniciando publicación en GitHub para v$Version..."

# 1. Definir rutas
$InstallerPath = "build\windows\runner\Release\LifeOS_Personal_Setup.exe" # Ajustar a la ruta real de salida de Inno Setup
if (-not (Test-Path $InstallerPath)) {
    # Intento buscarlo en la carpeta raíz si Inno Setup lo dejó ahí
    $InstallerPath = "LifeOS_Personal_Setup.exe"
}

if (-not (Test-Path $InstallerPath)) {
    Write-Error "❌ No se encontró el instalador en $InstallerPath. Asegúrate de correr build_relex.ps1 primero."
    exit 1
}

# 2. Verificar autenticación de GH
try {
    & gh auth status
}
catch {
    Write-Error "❌ No estás autenticado en GitHub CLI. Corre 'gh auth login'."
    exit 1
}

# 3. Crear Release y Subir Asset
Write-Host "📦 Creando release en GitHub y subiendo instalador..."
& gh release create "v$Version" $InstallerPath --title "Life OS Finance v$Version" --notes "$ReleaseNotes"

Write-Host "✅ Release v$Version publicado con éxito en GitHub!"
Write-Host "🔗 Ver en: $(& gh repo view --web)"
