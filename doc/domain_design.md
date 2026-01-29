# Domain Design Documentation

## Entities

### UserProfile
**Archivo**: `lib/domain/entities/user_profile.dart`
**Descripción**: Representa la identidad principal del usuario en el sistema.

#### Atributos:
- `id` (String): Identificador único (UUID).
- `name` (String): Nombre visible del usuario.
- `currency` (String): Moneda base seleccionada para reportes (ej. USD, COP).
- `privacyLevel` (Enum): Nivel de privacidad (`public`, `private`).

#### Value Objects (Planeados):
- `UserId`: Para encapsular validación de UUID.
- `MonetaryAmount`: Para manejar dinero de forma segura.

#### Decisiones de Diseño:
- Se usa `Equatable` para asegurar comparación por valor, vital para los Blocs.
- Se mantiene libre de dependencias externas (Clean Architecture).

### Repositorios (Interfaces)

#### IUserRepository
**Archivo**: `lib/domain/repositories/i_user_repository.dart`
**Descripción**: Contrato para acceder a los datos de perfil.
- `getUser()`: Devuelve `Either<Failure, UserProfile>`.
- `saveUser(user)`: Permite guardar cambios.

### UseCases (Casos de Uso)

#### GetUserProfile
**Archivo**: `lib/domain/usecases/get_user_profile.dart`
**Descripción**: Orquestador para obtener la identidad del usuario.
- **Input**: `NoParams`.
- **Output**: `Either<Failure, UserProfile>`.
- **Lógica**: Simplemente delega al repositorio, pero en el futuro podría incluir validaciones adicionales o caché.

### Error Handling (Core)

**Archivo**: `lib/core/error/failures.dart`
**Clase**: `Failure` (Abstracta). Implementa `Equatable` para fácil comparación en tests.

### DataSources (Implementación)

#### UserLocalDataSource (Drift)
**Archivo**: `lib/data/datasources/local/user_local_data_source_impl.dart`
**Tecnología**: `Drift` (SQLite).
**Tabla**: `UserProfiles`.
- `id` (PK)
- `googleId` (Nullable)
- `email` (Nullable)
- `birthDate` (Nullable)
- `currency`
- `privacyLevel`
**Mapper**: Convierte de `UserProfileData` (Drift Gen) a `UserProfile` (Domain).


