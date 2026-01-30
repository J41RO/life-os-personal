# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 0 (INFRAESTRUCTURA & DEVOPS)

> **Responsable:** Lead Architect & DevOps Engineer
> **Estado:** Draft v1.0
> **Objetivo:** Establecer el entorno de desarrollo, reglas de calidad, CI/CD y gestión de dependencias para una aplicación de grado industrial.

---

## 🏗️ 1. ENTORNO Y CONFIGURACIÓN

### 1.1. Gestión de Versionado (Git Flow Estricto)
*   **Ramas Permanentes:**
    *   `main`: Producción estable (Tags `vX.Y.Z`). Protegida (requiere PR).
    *   `develop`: Integración de features. Inestable pero compilable. Protegida.
*   **Ramas Temporales:**
    *   `feature/feat-name`: Nuevas funcionalidades.
    *   `fix/bug-name`: Corrección de errores.
    *   `chore/task-name`: Mantenimiento (deps, docs).
    *   `release/vX.Y.Z`: Preparación de versión.
*   **Convención de Commits:** [Conventional Commits](https://www.conventionalcommits.org/) obligatorio.
    *   `feat: add invisible wallet engine`
    *   `fix: resolve crash on transaction parsing`
    *   `docs: update readme`
    *   `chore: bump dependencies`

### 1.2. Gestión de Entornos (Flavors)
La app debe comportarse diferente según el entorno.
*   **Development (`dev`):**
    *   App ID: `com.lifeos.finance.dev`
    *   Nombre: "Life OS Dev"
    *   API: Mock / Localhost.
    *   Logs: Verbose (Todo).
    *   Banner: "DEBUG" visible.
*   **Staging (`stg`):**
    *   App ID: `com.lifeos.finance.stg`
    *   Nombre: "Life OS Beta"
    *   API: Servidor de Pruebas.
    *   Logs: Info/Error.
*   **Production (`prod`):**
    *   App ID: `com.lifeos.finance`
    *   Nombre: "Life OS Finance"
    *   API: Servidor Real.
    *   Logs: Error only (Sentry/Crashlytics).
    *   **Seguridad:** Ofuscación de código activada.

### 1.3. Gestión de Secretos
*   **Herramienta:** `envied` o `flutter_dotenv`.
*   **Archivo `.env` (GitIgnored):**
    *   `API_KEY_COINGECKO`
    *   `SENTRY_DSN`
    *   `ENCRYPTION_SALT` (Solo para dev, en prod se inyecta en CI).
*   **Archivo `.env.example`:** Plantilla pública con valores vacíos.

---

## 🛠️ 2. CALIDAD DE CÓDIGO (QUALITY GATE)

### 2.1. Análisis Estático (Linter)
*   **Paquete Base:** `very_good_analysis` (El estándar más estricto de la industria Flutter).
*   **Reglas Personalizadas (`analysis_options.yaml`):**
    *   `strong-mode: implicit-casts: false`
    *   `strong-mode: implicit-dynamic: false`
    *   `missing_return`: error
    *   `dead_code`: error
    *   `unused_import`: warning
    *   `await_only_futures`: true

### 2.2. Pre-Commit Hooks
*   **Herramienta:** `lefthook` o script git nativo.
*   **Acciones antes de commit:**
    1.  `dart format . --set-exit-if-changed` (Falla si el formato está mal).
    2.  `flutter analyze` (Falla si hay warnings/errors).
    3.  `flutter test` (Corre tests unitarios rápidos).

---

## 🏗️ 3. ARQUITECTURA DE SOFTWARE (SCAFFOLDING)

### 3.1. Estructura de Directorios (Clean Architecture)
```
lib/
├── main_dev.dart
├── main_prod.dart
├── core/                  # Utilidades transversales
│   ├── config/            # Env, Flavors
│   ├── error/             # Failures, Exceptions
│   ├── di/                # Inyección de Dependencias
│   ├── theme/             # Colores, Texto
│   └── utils/             # Extensions, Helpers
├── features/              # Módulos Funcionales
│   ├── finance_core/      # Módulo 1
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── education/         # Módulo 2
│   └── gamification/      # Módulo 3
└── shared/                # Widgets compartidos
    ├── buttons/
    ├── inputs/
    └── dialogs/
```

### 3.2. Inyección de Dependencias (DI)
*   **Librerías:** `get_it` (Service Locator) + `injectable` (Code Gen).
*   **Estrategia:**
    *   `@singleton`: Servicios sin estado (AuthService, NetworkClient).
    *   `@lazySingleton`: Repositorios (TransactionRepository).
    *   `@injectable`: BLoCs/Cubits (se crean por pantalla).
*   **Ambientes:** Registrar módulos distintos para `test` (Mocks) y `prod` (Impl Real).

### 3.3. Gestión de Estado
*   **Librería:** `flutter_bloc`.
*   **Patrón:**
    *   Eventos: `TransactionCreated`, `FilterChanged`.
    *   Estados: `TransactionInitial`, `TransactionLoading`, `TransactionSuccess`, `TransactionFailure`.
    *   Uso de `freezed` para Union Types en estados (opcional pero recomendado para exhaustividad).

---

## 🚀 4. CI/CD (PIPELINE DE ENTREGA)

### 4.1. Build Automation Script (`scripts/build_release.ps1`)
Script de PowerShell (ya que estás en Windows) para estandarizar el build.
*   **Input:** Flavor (`dev`|`prod`), Versión.
*   **Pasos:**
    1.  Limpiar cache (`flutter clean`).
    2.  Instalar dependencias (`flutter pub get`).
    3.  Generar código (`dart run build_runner build`).
    4.  Ejecutar tests (`flutter test`).
    5.  Compilar Release (`flutter build windows` / `flutter build apk`).
    6.  Comprimir artefactos zip.

### 4.2. GitHub Actions (Workflow)
Archivo `.github/workflows/main.yml`.
*   **Triggers:** Push a `main`, Pull Request a `main`.
*   **Jobs:**
    *   `quality_check`: Format + Analyze + Test.
    *   `build_android`: Generar APK (solo en push a main).
    *   `build_windows`: Generar EXE (solo en push a main).

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 0

### 🟢 FASE 1: Setup Inicial
*   **Tarea 1.1:** Inicializar repositorio y `.gitignore` profesional.
*   **Tarea 1.2:** Configurar `pubspec.yaml` con dependencias base (`flutter_bloc`, `get_it`, `drift`, `go_router`).
*   **Tarea 1.3:** Configurar Linter estricto y resolver issues iniciales.

### 🔵 FASE 2: Arquitectura Base
*   **Tarea 2.1:** Crear estructura de carpetas `core/`, `features/`, `shared/`.
*   **Tarea 2.2:** Configurar `Injectable` y `GetIt` (Main Module).
*   **Tarea 2.3:** Configurar `GoRouter` para navegación tipada.

### 🔴 FASE 3: Scripts & Automation
*   **Tarea 3.1:** Crear script `run_dev.bat` y `run_prod.bat`.
*   **Tarea 3.2:** Crear script de generación de código (`watch.bat`).
*   **Tarea 3.3:** Crear script de Quality Check (`check.bat`).

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para considerar el Módulo 0 completado:
1.  **Cero Errores:** El proyecto compila en modo release sin errores.
2.  **Cero Warnings:** El linter no reporta ninguna advertencia.
3.  **DI Funcional:** Se puede inyectar una dependencia de prueba y funciona.
4.  **Entornos Separados:** Se puede correr la app en modo Dev y Prod con configuraciones distintas.
