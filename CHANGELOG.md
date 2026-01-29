1# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.0.0-001] - 2026-01-28

### 🎉 Primera Versión Baseline - MVP

**Estado:** Aplicación estabilizada y lista para producción

### Fixed
- **Bug Crítico #1**: Eliminado import `sqflite_common_ffi_web` que causaba crash en Windows
  - Este paquete es exclusivo para web y causaba que la app se cerrara inmediatamente
  - Archivo afectado: `lib/data/datasources/local/database_helper.dart`
- **Bug Crítico #2**: Resuelto `FileNotFoundError` al cargar archivo `.env`
  - Implementado try-catch para hacer la carga de `.env` opcional
  - La app ahora puede funcionar sin archivo de configuración `.env`
  - Archivo afectado: `lib/main.dart`

### Technical
- ✅ 331 tests pasando
- ✅ `flutter analyze` sin issues
- ✅ Base de datos SQLite inicializando correctamente
- ✅ Migración automática de v17 a v21 funcionando

### Quality Assurance
- Diagnóstico profesional con captura de logs y análisis de stack trace
- Metodología de debugging: redirección de stderr/stdout para identificar errores de runtime
- Documentación completa en `MISSION_CONTROL.md`

---

## [v1.0.8] - 2026-01-27

### Added
- **Secure Self-Uninstall System**: Nuevo módulo de autodestrucción segura.
- **Zona de Peligro**: Nueva sección en Configuración para acciones destructivas.
- **Atomic Backup Verification**: Verificación de integridad de copias de seguridad en tiempo real.
- **In-App Error Reporting**: Diagnóstico detallado en diálogos de error.

### Changed
- **Backup Logic**: Migrado de "Check-After-Upload" a "Atomic Result Check" para evitar condiciones de carrera en Google Drive.
- **Installer**: Script de Inno Setup actualizado para incluir hook de `--backup-emergency`.

### Fixed
- Error "Backup verification failed" causado por latencia de indexado en Google Drive.
- Autenticación 401 en backups automáticos (Credenciales actualizadas).

---

## [v1.0.7] - 2026-01-27
*Internal RC for Secure Uninstall Verification*

---

## [v1.0.6] - 2026-01-26

### Added
- **Founders Program**: Dashboard exclusivo para fundadores con contador de slots y sistema de feedback.
- **Infrastructure**: Telemetría básica y sistema de actualizaciones automáticas.
- **Web Integration**: Proxy API para integración segura con landing page.

### Changed
- Actualizada configuración de puertos API (3001 para Core, 3000 para Web).
- Mejoras en la estabilidad de la sincronización con Google Drive.

---

## [v1.0.5] - 2026-01-25

### Added
- **Google Drive Sync**: Integración completa con Google Drive para backups (#TASK-060)
- **Auto-Backup**: Sincronización automática al cerrar la app (#TASK-065)
- **Conflict Resolution**: Sistema para elegir entre versión Local o Nube (#TASK-066)
- **AES-256 Encryption**: Cifrado de backups con contraseña maestra PBKDF2 (#TASK-067)

### Changed
- Credenciales de cloud movidas a FlutterSecureStorage
- Refactorizado sistema de backup para soportar múltiples proveedores

### Security
- Implementado PBKDF2 para derivación segura de claves
- Backups cifrados antes de subir a la nube
- IV aleatorio por cada operación de cifrado

---

## [v1.0.4] - 2026-01-24

### Added
- Budget deviation module
- Debt management system
- Recurring transactions

---

## [v1.0.3] - 2026-01-19
### Added
- Feature: Currency selection per account (USD, EUR, COP, etc.).
- Feature: Factory Reset (Delete All Data) in Settings.

## [v1.0.2] - 2026-01-189

### Added
- **Archivar Cuenta (Soft Delete)**: Nueva opción para archivar cuentas sin perder el historial de transacciones.
- **Modo Free Forever**: Eliminado el bloqueo y banner de "Periodo de Prueba". La licencia es ahora gratuita de por vida.
- **Telemetry**: Sistema de telemetría interno para diagnóstico de errores y uso (sin terceros).

### Fixed
- **UI**: Corregido bug donde el botón de eliminar era la única opción.
- **Navegación**: Validación de flujos al archivar cuentas.

---

## [1.0.1] - 2026-01-15

### Fixed
- **Instalador Windows**: Corregido error "VCRUNTIME140.dll not found" que impedía ejecutar la app en máquinas sin Visual C++ Redistributable
- Incluidas DLLs de Visual C++ Runtime directamente en el instalador:
  - `vcruntime140.dll`
  - `vcruntime140_1.dll`
  - `msvcp140.dll`

### Changed
- Instalador ahora detecta si VC++ Redistributable ya está instalado (evita reinstalación innecesaria)
- Tamaño del instalador: 48.3 MB

### Technical
- Actualizado `setup.iss` con sección `[Code]` para verificación de VC++ en registro de Windows

---

## [1.0.0] - 2026-01-14

### Added
- **Dashboard**: Vista principal con balance total y resumen de cuentas
- **Gestión de Cuentas**: Crear, editar, eliminar cuentas (Efectivo, Banco, Tarjeta, Inversión, Préstamo)
- **Transacciones**: Registro de gastos, ingresos y transferencias entre cuentas
- **Categorías**: Sistema jerárquico con 17 categorías padre y 80+ subcategorías predefinidas
- **Presupuestos**: Configuración de presupuestos mensuales por categoría
- **Filtros**: Búsqueda y filtrado de transacciones por fecha, tipo, categoría y cuenta
- **Configuración**: Tema claro/oscuro, selección de moneda, preferencias de usuario
- **Base de datos local**: SQLite 100% offline, datos almacenados localmente

### Technical
- Arquitectura: Clean Architecture + BLoC Pattern
- 260+ Unit Tests
- Dependency Injection con GetIt
- Soporte para idiomas: Español, Inglés

### Installer
- Instalador Inno Setup para Windows x64
- Incluye VC++ Redistributable y sqlite3.dll
- Accesos directos en Menú Inicio y Escritorio (opcional)

---

## [0.1.0] - 2025-12-31

### Added
- Created Flutter project with Windows support
- Implemented Clean Architecture structure
- Strict linting configuration
- Base dependencies (Riverpod, Equatable)
- Initial Documentation (README)

### Infrastructure
- Flutter SDK 3.16.9
- Visual Studio Build Tools 2022
- Windows Desktop enabled
