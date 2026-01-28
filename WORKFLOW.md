# 🔄 Flujo de Trabajo - Life OS Finance Personal

Este documento describe el flujo de trabajo estándar para desarrollo y releases.

---

## 📋 Tabla de Contenidos

1. [Desarrollo Diario](#desarrollo-diario)
2. [Preparación para Release](#preparación-para-release)
3. [Crear Release](#crear-release)
4. [Post-Release](#post-release)
5. [Convenciones](#convenciones)

---

## 🛠️ Desarrollo Diario

### Antes de Empezar
```bash
# 1. Asegurarse de estar en main
git checkout main
git pull origin main

# 2. Verificar estado limpio
git status
```

### Durante el Desarrollo
```bash
# 1. Hacer cambios en el código (carpeta lib/)
# 2. Ejecutar tests frecuentemente
flutter test

# 3. Verificar linting
flutter analyze

# 4. Commits frecuentes con mensajes semánticos
git add .
git commit -m "feat: descripción del cambio"
```

### Mensajes de Commit (Conventional Commits)
- `feat:` - Nueva feature
- `fix:` - Bug fix
- `docs:` - Cambios en documentación
- `style:` - Formato, sin cambios de código
- `refactor:` - Refactorización
- `test:` - Agregar o modificar tests
- `chore:` - Mantenimiento, builds, etc.

---

## 🎯 Preparación para Release

### Checklist Pre-Release

- [ ] **Código limpio**
  ```bash
  flutter analyze
  # Resultado esperado: No issues found!
  ```

- [ ] **Tests pasando**
  ```bash
  flutter test
  # Resultado esperado: All tests passed!
  ```

- [ ] **Funcionalidad verificada**
  ```bash
  flutter run -d windows --release
  # Probar manualmente las nuevas features
  ```

- [ ] **CHANGELOG actualizado**
  - Editar `CHANGELOG.md` en la raíz
  - Listar todas las features/fixes desde último release

- [ ] **Versión decidida**
  - MAJOR: Cambios incompatibles
  - MINOR: Nuevas features compatibles
  - PATCH: Bug fixes

---

## 🚀 Crear Release

### Paso 1: Actualizar Versión (si es necesario)

Si necesitas cambiar MAJOR o MINOR (no solo build):

```yaml
# Editar pubspec.yaml manualmente
version: 1.1.0+1  # Cambiar de 1.0.0+X a 1.1.0+1
```

### Paso 2: Ejecutar Script de Release

```powershell
# Navegar a scripts
cd scripts

# Ejecutar script
.\build_release_mvp.ps1 -MissionName "NombreMision"

# Ejemplo:
.\build_release_mvp.ps1 -MissionName "WalletEngine"
```

### Paso 3: Revisar Output

El script automáticamente:
1. ✅ Incrementa build number
2. ✅ Compila Flutter release
3. ✅ Genera instalador
4. ✅ Crea carpeta `releases/archive/v{VERSION}/`
5. ✅ Genera documentación (CHANGELOG, METADATA, SHA256SUMS, README)
6. ✅ Actualiza `releases/current/`
7. ✅ Hace commit y tag en Git

### Paso 4: Completar Documentación

```bash
# Editar el CHANGELOG generado
notepad ..\releases\archive\v1.0.0\CHANGELOG.md

# Agregar cambios detallados:
# - Nuevas features
# - Bug fixes
# - Breaking changes
# - Notas importantes
```

### Paso 5: Probar Instalador

```powershell
# Ejecutar el instalador generado
..\releases\archive\v1.0.0\LifeOS_Personal_v1.0.0_Setup.exe

# Verificar:
# - Instalación exitosa
# - Aplicación abre correctamente
# - Funcionalidades principales funcionan
```

---

## 📤 Post-Release

### Push a Git

```bash
# Push del commit y tag
git push origin main
git push origin v1.0.0

# Verificar en GitHub/GitLab que el tag aparece
```

### Distribución

1. **Compartir instalador**
   - Ubicación: `releases/archive/v{VERSION}/`
   - Incluir SHA256SUMS para verificación

2. **Actualizar documentación**
   - README.md principal
   - ROADMAP si es necesario

3. **Notificar usuarios** (si aplica)
   - Release notes
   - Instrucciones de actualización

---

## 📏 Convenciones

### Versionado Semántico

```
v{MAJOR}.{MINOR}.{PATCH}+{BUILD}

Ejemplo: v1.2.3+15
- MAJOR: 1 (cambios incompatibles)
- MINOR: 2 (nuevas features)
- PATCH: 3 (bug fixes)
- BUILD: 15 (auto-incrementado)
```

### Estructura de Carpetas

```
Life OS Finance Personal/
├── lib/                    ← CÓDIGO MADRE (trabajar aquí)
├── test/                   ← Tests
├── releases/
│   ├── current/           ← Último release (copia)
│   └── archive/
│       ├── v1.0.0/        ← Release 1.0.0
│       ├── v1.1.0/        ← Release 1.1.0
│       └── v2.0.0/        ← Release 2.0.0
├── installer/             ← Config Inno Setup
└── scripts/               ← Scripts de automatización
```

### Reglas de Oro

1. **NUNCA editar código en `releases/`** - Solo en `lib/`
2. **NUNCA commitear archivos .exe** - Solo metadata
3. **SIEMPRE usar el script** - No crear releases manualmente
4. **SIEMPRE probar antes de release** - `flutter analyze && flutter test`
5. **SIEMPRE actualizar CHANGELOG** - Antes de cada release

---

## 🐛 Troubleshooting

### Error: "Flutter Build Failed"
```bash
# Limpiar y rebuild
flutter clean
flutter pub get
flutter build windows --release
```

### Error: "Inno Setup not found"
- Instalar Inno Setup 6
- Ubicación: `C:\Program Files (x86)\Inno Setup 6\`

### Error: "Version already exists"
- Incrementar versión manualmente en `pubspec.yaml`
- O eliminar carpeta de release anterior (no recomendado)

### Error: "Git tag already exists"
```bash
# Eliminar tag local y remoto
git tag -d v1.0.0
git push origin :refs/tags/v1.0.0

# Recrear tag
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

---

## 📞 Soporte

**Documentación:**
- `releases/README.md` - Sistema de releases
- `installer/README.md` - Configuración instalador
- `scripts/README.md` - Scripts disponibles

**Contacto:**
- MeStocker Team
- Email: support@mestocker.com

---

**Última actualización:** 2026-01-28  
**Versión del documento:** 1.0
