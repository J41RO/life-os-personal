# Configuración del Instalador

Esta carpeta contiene la configuración de Inno Setup para generar instaladores de Windows.

## 📁 Estructura

```
installer/
├── README.md              → Este archivo
├── setup.iss              → Script principal de Inno Setup
├── Output/                → Instaladores generados (temporal)
├── prerequisites/         → DLLs y dependencias
│   ├── vclibs/           → Visual C++ Runtime
│   └── sqlite3.dll       → SQLite database
└── images/                → Imágenes del instalador
    ├── wizard.bmp        → Imagen del asistente
    └── icon.ico          → Icono de la aplicación
```

## ⚙️ Archivo Principal: `setup.iss`

### Variables Importantes

```pascal
#define AppName "Life OS Personal"
#define AppVersion "1.0.0"          ← Actualizado automáticamente
#define AppPublisher "MeStocker"
#define AppExeName "personal_finance.exe"
```

## ⚠️ NO EDITAR MANUALMENTE

La versión en `setup.iss` se actualiza **automáticamente** por el script `scripts/build_release_mvp.ps1`.

**NO cambies manualmente:**
- `AppVersion` - Se sincroniza con `pubspec.yaml`
- `OutputBaseFilename` - Se genera dinámicamente

## 🔧 Dependencias Incluidas

### Visual C++ Runtime
- `vcruntime140.dll`
- `vcruntime140_1.dll`
- `msvcp140.dll`

### SQLite
- `sqlite3.dll` - Base de datos local

### Instalador de VC++ Redistributable
- `vc_redist.x64.exe` - Se instala si no está en el sistema

## 📦 Proceso de Compilación

El script `build_release_mvp.ps1` ejecuta:

```powershell
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" `
  /DAppVersion="1.0.0" `
  /DOutputBaseFilename="LifeOS_Personal_v1.0.0_Setup" `
  installer\setup.iss
```

## 🎯 Output

El instalador se genera en:
```
installer/Output/LifeOS_Personal_v{VERSION}_Setup.exe
```

Y luego se mueve automáticamente a:
```
releases/archive/v{VERSION}/
```

## 🛠️ Requisitos

- **Inno Setup 6** instalado en `C:\Program Files (x86)\Inno Setup 6\`
- Compilación de Flutter completada en `build/windows/x64/runner/Release/`

## 📝 Notas

- La carpeta `Output/` es temporal y se limpia en cada build
- Los archivos `.exe` NO se versionan en Git
- Solo se commitea la configuración (`setup.iss`)

---

**Última actualización:** 2026-01-28  
**Mantenido por:** MeStocker Team
