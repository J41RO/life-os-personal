# Releases de Life OS Finance Personal

Esta carpeta contiene todos los releases oficiales de la aplicación.

## 📁 Estructura

```
releases/
├── README.md           → Este archivo
├── current/            → Último release estable (symlink o copia)
└── archive/
    ├── v1.0.0/        → Release inicial
    ├── v1.1.0/        → Primer release con features
    └── v2.0.0/        → Próximas versiones...
```

## 🏷️ Convención de Nombres

- **Formato:** `v{MAJOR}.{MINOR}.{PATCH}`
- **Ejemplos:** `v1.0.0`, `v1.1.0`, `v2.0.0`

### Versionado Semántico
- **MAJOR** (1.x.x): Cambios incompatibles, nueva arquitectura
- **MINOR** (x.1.x): Nuevas features, compatible hacia atrás
- **PATCH** (x.x.1): Bug fixes, mejoras menores

## 📦 Contenido de Cada Release

Cada carpeta `v{VERSION}/` contiene:

| Archivo | Descripción |
|---------|-------------|
| `LifeOS_Personal_v{VERSION}_Setup.exe` | Instalador de Windows |
| `CHANGELOG.md` | Lista de cambios de esta versión |
| `METADATA.json` | Información técnica (features, roadmap, métricas) |
| `SHA256SUMS` | Checksums para verificación de integridad |
| `README.md` | Notas específicas de esta versión |

## 🚀 Cómo Crear un Nuevo Release

```powershell
# Desde la raíz del proyecto
cd scripts
.\build_release_mvp.ps1 -MissionName "NombreMision"
```

El script automáticamente:
1. Incrementa el build number en `pubspec.yaml`
2. Compila Flutter en modo release
3. Genera el instalador con Inno Setup
4. Organiza todos los archivos en `releases/archive/v{VERSION}/`
5. Actualiza `releases/current/` con el nuevo release
6. Hace commit y crea tag en Git

## ⚠️ Reglas Importantes

1. **NO crear carpetas manualmente** - Usar siempre el script
2. **NO editar archivos en archive/** - Son snapshots inmutables
3. **NO commitear archivos .exe** - Solo en releases/
4. **SÍ actualizar CHANGELOG.md** - Antes de cada release

## 📝 Historial de Releases

| Versión | Fecha | Descripción |
|---------|-------|-------------|
| v1.1.0 | 2026-01-28 | Zero Tolerance Cleanup - Código production-ready |
| v1.0.0 | TBD | MVP Inicial (próximo release limpio) |

---

**Última actualización:** 2026-01-28  
**Mantenido por:** MeStocker Team
