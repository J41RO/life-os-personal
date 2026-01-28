# Scripts de Automatización

Esta carpeta contiene scripts PowerShell para automatizar el proceso de release.

## 📜 Scripts Disponibles

### `build_release_mvp.ps1`

**Propósito:** Genera un nuevo release completo de forma automatizada.

**Uso:**
```powershell
.\build_release_mvp.ps1 -MissionName "NombreMision"
```

**Ejemplo:**
```powershell
.\build_release_mvp.ps1 -MissionName "WalletEngine"
```

## 🔄 Proceso Automatizado

El script ejecuta los siguientes pasos:

### 1. Preparación
- Lee `pubspec.yaml` para obtener versión actual
- Incrementa el build number automáticamente
- Actualiza `pubspec.yaml` con nueva versión

### 2. Compilación
```powershell
flutter build windows --release
```
- Compila la aplicación en modo release
- Genera ejecutable optimizado
- Incluye todas las dependencias

### 3. Generación de Instalador
```powershell
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\setup.iss
```
- Actualiza `setup.iss` con nueva versión
- Compila instalador con Inno Setup
- Incluye todas las DLLs necesarias

### 4. Organización de Artifacts
- Crea carpeta `releases/archive/v{VERSION}/`
- Mueve instalador a la carpeta de release
- Genera archivos de documentación:
  - `CHANGELOG.md`
  - `METADATA.json`
  - `SHA256SUMS`
  - `README.md`

### 5. Git
- Hace commit con mensaje semántico
- Crea tag `v{VERSION}`
- (Opcional) Push a remote

## 📋 Requisitos

- **PowerShell 5.1+**
- **Flutter SDK** en PATH
- **Inno Setup 6** instalado
- **Git** configurado

## ⚙️ Configuración

### Variables del Script

```powershell
$BaseVersion = "1.0.0"           # De pubspec.yaml
$CurrentBuildNumber = 11         # De pubspec.yaml
$NewBuildNumber = 12             # Incrementado automáticamente
$MissionName = "WalletEngine"    # Parámetro del usuario
```

### Convención de Nombres

**Versión:** `v{MAJOR}.{MINOR}.{PATCH}`  
**Carpeta:** `releases/archive/v{VERSION}/`  
**Instalador:** `LifeOS_Personal_v{VERSION}_Setup.exe`

## 🎯 Output Esperado

```
releases/archive/v1.0.0/
├── LifeOS_Personal_v1.0.0_Setup.exe
├── CHANGELOG.md
├── METADATA.json
├── SHA256SUMS
└── README.md
```

## ⚠️ Errores Comunes

### Error: "Inno Setup not found"
**Solución:** Instalar Inno Setup 6 en la ruta por defecto

### Error: "Flutter build failed"
**Solución:** Ejecutar `flutter doctor` y resolver problemas

### Error: "Version already exists"
**Solución:** Incrementar versión manualmente en `pubspec.yaml`

## 📝 Ejemplo Completo

```powershell
# 1. Navegar a scripts
cd scripts

# 2. Ejecutar script
.\build_release_mvp.ps1 -MissionName "ZeroTolerance"

# 3. Verificar output
cd ..\releases\archive\v1.0.0
dir

# 4. Push a Git (opcional)
git push origin main
git push origin v1.0.0
```

## 🔍 Debugging

Para ver el output detallado:
```powershell
$VerbosePreference = "Continue"
.\build_release_mvp.ps1 -MissionName "Test" -Verbose
```

---

**Última actualización:** 2026-01-28  
**Mantenido por:** MeStocker Team
