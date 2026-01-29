# Data Layer Design

**Estado**: 🚧 En Construcción

## Estructura Local (Drift/SQLite)

El sistema sigue un enfoque **Local First**. La fuente de verdad es la base de datos local embebida.

### 1. Configuración Drift
- **Archivo**: `lib/data/datasources/local/database.dart`
- **Tabla**: `UserProfiles`
    - `id`: PK (UUID)
    - `googleId`: Vinculación con cuenta Google.
    - `email`: Email verificado por Google.
    - `birthDate`: Dato requerido por negocio.
    - `privacyLevel`: Integer (Enum index).

### 2. DataSource Implementation
- **Clase**: `UserLocalDataSourceImpl`
- **Responsabilidad**: CRUD directo contra Drift.
- **Tests**: Cubiertos con `NativeDatabase.memory()` (TDD).

## Estructura Remota (Auth & Backup)

### 1. Auth (Google)
- **Contrato**: `IGoogleAuthDataSource`.
- **Responsabilidad**: Iniciar sesión, obtener token/email.
- **Orquestación**: `UserRepository` llama a `Auth`, obtiene partial profile, y luego busca/crea en `Local DB`.

### 2. Backup (Drive)

- *Pendiente de implementación*. Se usará `IGoogleDriveDataSource`.
