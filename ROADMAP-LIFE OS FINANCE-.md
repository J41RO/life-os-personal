# 🦅 ROADMAP MAESTRO: LIFE OS FINANCE (THE ATOMIC BLUEPRINT)

> **Versión:** 2.0 (Molecular Execution Plan)
> **Visión:** Infraestructura de Confianza Descentralizada.
> **Alcance:** Desde `void main()` hasta la dominación global del ecosistema financiero.
> **Instrucciones:** Cada línea es una orden de ejecución. No se avanza sin el check verde.

---

## 📦 MÓDULO 0: INFRAESTRUCTURA, DEVOPS Y CALIDAD (FOUNDATION)
**Objetivo:** Establecer el entorno de desarrollo industrial-grade que soporte una Super App.

### 🏗️ FASE 0.1: Configuración del Entorno y Reglas de Juego
*   **Tarea 0.1.1: Control de Versiones y Repositorio**
    *   [ ] Inicializar Git con `main`, `develop` y ramas de `feature/*`.
    *   [ ] Configurar `.gitignore` estricto (excluyendo secretos, builds, temporales).
    *   [ ] Crear `HOOKS` de git (pre-commit) para impedir commits con errores de linter.
*   **Tarea 0.1.2: Análisis Estático y Linter (Strict Mode)**
    *   [ ] Instalar `very_good_analysis` o configurar `lints` oficiales al máximo nivel.
    *   [ ] Personalizar `analysis_options.yaml`:
        *   [ ] `always_declare_return_types`: true
        *   [ ] `always_specify_types`: true
        *   [ ] `avoid_print`: true (Usar Logger)
        *   [ ] `prefer_single_quotes`: true
    *   [ ] Resolver el 100% de los warnings iniciales.
*   **Tarea 0.1.3: Inyección de Dependencias (DI)**
    *   [ ] Implementar `get_it` como Service Locator.
    *   [ ] Implementar `injectable` para generación de código.
    *   [ ] Configurar módulos de DI: `AppModule`, `DataModule`, `DomainModule`.
    *   [ ] Registrar Singletons críticos: `Logger`, `Database`, `AuthService`.
*   **Tarea 0.1.4: Gestión de Entornos (Environments)**
    *   [ ] Configurar flavors: `dev`, `staging`, `prod`.
    *   [ ] Crear archivos de configuración `.env` seguros (usando `envied` o `flutter_dotenv`).
    *   [ ] Definir variables por entorno: `API_URL`, `FEATURE_FLAGS`.

### 🧪 FASE 0.2: Testing Strategy & CI/CD
*   **Tarea 0.2.1: Arquitectura de Pruebas**
    *   [ ] Definir estructura de `test/`: `unit`, `widget`, `integration`.
    *   [ ] Configurar `mocktail` para mocking de dependencias.
    *   [ ] Crear Helpers de prueba: `pumpApp()`, `mockHydratedStorage()`.
*   **Tarea 0.2.2: Pipeline de Integración Continua**
    *   [ ] Script local `scripts/check_quality.sh`: format + analyze + test.
    *   [ ] Configurar GitHub Actions / GitLab CI (Template):
        *   [ ] Job: Build & Test.
        *   [ ] Job: Check Code Coverage (>80%).

---

## 📦 MÓDULO 1: CORE FINANCIERO & ARQUITECTURA "ZERO-TRUST"
**Objetivo:** La base de datos y la lógica de negocio deben ser inexpugnables.

### 🏛️ FASE 1.1: Domain Layer (Reglas de Negocio Puras)
*   **Tarea 1.1.1: Definición de Entidades Core**
    *   [x] Crear `UserEntity`: `id`, `nickname`, `icScore`, `level`.
    *   [x] Crear `AccountEntity`: `id`, `name`, `type` (Fiat, Crypto, Asset), `balance`, `currency`.
    *   [x] Crear `TransactionEntity`: `id`, `amount`, `date`, `categoryId`, `accountId`, `note`, `evidencePath`.
    *   [x] Crear `CategoryEntity`: `id`, `name`, `icon`, `color`, `parentId`, `isCustom`.
    *   [ ] Crear `BudgetEntity`: `id`, `categoryId`, `limitAmount`, `period`.
*   **Tarea 1.1.2: Definición de Value Objects (Validación)**
    *   [ ] `MoneyAmount`: Validar no negativos, precisión decimal, moneda.
    *   [ ] `EmailAddress`: Validar regex estricto.
    *   [ ] `Password`: Validar complejidad (min 8 chars, symbols, numbers).
*   **Tarea 1.1.3: Definición de Interfaces (Repositorios Abstractos)**
    *   [ ] `IAuthRepository`: login, register, logout, biometrics.
    *   [ ] `IAccountRepository`: crud operations, balance calculation.
    *   [ ] `ITransactionRepository`: add, remove, filter by date/category.
    *   [ ] `ISyncRepository`: push/pull changes.
*   **Tarea 1.1.4: Casos de Uso (Use Cases)**
    *   [ ] `CreateTransactionUseCase`: Validar saldo suficiente, actualizar cuenta, emitir evento.
    *   [ ] `CalculateNetWorthUseCase`: Sumar activos, restar pasivos, convertir monedas.
    *   [ ] `ExportFinancialReportUseCase`: Generar PDF/CSV de rango de fechas.

### 💾 FASE 1.2: Data Layer (Persistencia & Seguridad)
*   **Tarea 1.2.1: Base de Datos Relacional (Drift/SQLite)**
    *   [ ] Configurar `drift`.
    *   [ ] **Tabla `accounts`:**
        *   [ ] `id` (UUID, PK)
        *   [ ] `name` (Text, Encrypted)
        *   [ ] `type` (Int/Enum)
        *   [ ] `currency_code` (Text: USD, COP)
        *   [ ] `balance` (Int - centavos para evitar float issues)
        *   [ ] `created_at` (DateTime)
    *   [ ] **Tabla `transactions`:**
        *   [ ] `id` (UUID, PK)
        *   [ ] `account_id` (FK -> accounts)
        *   [ ] `category_id` (FK -> categories)
        *   [ ] `amount` (Int)
        *   [ ] `type` (Income/Expense/Transfer)
        *   [ ] `note` (Text, Encrypted)
        *   [ ] `evidence_path` (Text, Local Path)
        *   [ ] `is_verified` (Bool)
    *   [ ] **Tabla `categories`:**
        *   [ ] `id` (UUID, PK)
        *   [ ] `name` (Text)
        *   [ ] `icon_codepoint` (Int)
        *   [ ] `color_hex` (Int)
        *   [ ] `parent_id` (FK -> categories, Nullable)
*   **Tarea 1.2.2: Capa de Encriptación (The Vault)**
    *   [ ] Implementar `EncryptionService` usando AES-256-GCM.
    *   [ ] Configurar `flutter_secure_storage` para guardar la Clave Maestra de DB.
    *   [ ] Implementar `TypeConverter` en Drift para encriptar/desencriptar al vuelo campos sensibles (`note`, `name`).
*   **Tarea 1.2.3: Invisible Wallet Engine (Web3 Core)**
    *   [ ] Importar librería `web3dart` o `bip39`.
    *   [ ] Método `generateMnemonic()`: Crear 12 palabras de forma segura.
    *   [ ] Método `getPrivateKey(mnemonic)`: Derivar llave privada.
    *   [ ] Método `getAddress(privateKey)`: Obtener dirección pública (ETH/Polygon).
    *   [ ] **IMPORTANTE:** Guardar Mnemonic SOLO en SecureStorage. Nunca en DB plana.

### 🎨 FASE 1.3: Presentation Layer (UI & State)
*   **Tarea 1.3.1: Design System & Theming**
    *   [ ] Definir Paleta de Colores Semántica: `primary`, `secondary`, `error`, `success`, `warning`.
    *   [ ] Definir Tipografía: `Headlines`, `Body`, `Captions`.
    *   [ ] Crear Widgets Atómicos Reusables:
        *   [ ] `PrimaryButton`, `SecondaryButton`, `GhostButton`.
        *   [ ] `CustomTextField` (con validación visual).
        *   [ ] `CurrencyCard` (Card de cuenta).
        *   [ ] `TransactionTile` (Item de lista).
*   **Tarea 1.3.2: Gestión de Estado (BLoC/Cubit)**
    *   [ ] `AuthBloc`: Estados `Unauthenticated`, `Authenticated`, `Locked`.
    *   [ ] `HomeBloc`: Cargar resumen financiero, manejar loading/error.
    *   [ ] `TransactionFormBloc`: Manejar validación de formulario de gasto.
*   **Tarea 1.3.3: Pantallas Core (Screens)**
    *   [ ] **SplashScreen:** Logo animado + Decisión de ruta (Auth/Home).
    *   [ ] **OnboardingScreen:** Slide de beneficios + Botón "Comenzar".
    *   [ ] **PinSetupScreen:** Configurar PIN de 4/6 dígitos.
    *   [ ] **DashboardScreen:**
        *   [ ] Header con Saldo Total (Ocultable "ojito").
        *   [ ] Gráfico circular de gastos del mes.
        *   [ ] Lista "Últimos Movimientos".
        *   [ ] FAB (Floating Action Button) central "+".
    *   [ ] **AddTransactionScreen:**
        *   [ ] Teclado numérico grande.
        *   [ ] Selector de Categoría (Grid).
        *   [ ] Selector de Cuenta.
        *   [ ] Campo de Nota.
        *   [ ] Botón Cámara (Adjuntar evidencia).

---

## 🛡️ MÓDULO 2: TRUST ENGINE & CERTIFICACIÓN (THE ALGORITHM)
**Objetivo:** Implementar la lógica matemática que convierte datos en reputación (IC).

### 🧮 FASE 2.1: El Algoritmo de Puntuación (IC Logic)
*   **Tarea 2.1.1: Definición de Pesos (Weights)**
    *   [ ] Crear constante `Map<String, double> IcWeights`:
        *   [ ] `identity_verified`: 10.0
        *   [ ] `income_stability`: 30.0
        *   [ ] `asset_proof`: 20.0
        *   [ ] `social_validation`: 15.0
        *   [ ] `behavioral_score`: 25.0
*   **Tarea 2.1.2: Calculadora de Puntos**
    *   [ ] Implementar servicio `ScoreCalculator`:
        *   [ ] Función `calculateIdentityScore(User)`: Verifica Tier de identidad.
        *   [ ] Función `calculateStabilityScore(List<Transaction>)`: Analiza varianza de ingresos últimos 6 meses.
        *   [ ] Función `calculateAssetScore(List<Asset>)`: Suma valor de activos certificados.
    *   [ ] Función maestra `getTotalIC()`: Suma ponderada normalizada a 0-100.
*   **Tarea 2.1.3: Persistencia del Score**
    *   [ ] Agregar campo `current_ic_score` a tabla `users`.
    *   [ ] Crear tabla `score_history` para graficar evolución: `date`, `score`, `delta_reason`.

### 🕵️ FASE 2.2: Mecanismos de Verificación (Anti-Fraud)
*   **Tarea 2.2.1: Verificación Documental Local**
    *   [ ] Implementar selector de archivos (PDF/Imagen).
    *   [ ] Implementar compresión de imagen (para no llenar storage).
    *   [ ] Lógica de "Pendiente de Revisión" -> "Verificado" (Simulado en MVP, luego OCR).
*   **Tarea 2.2.2: Pruebas de Vida (Liveness)**
    *   [ ] Implementar widget de cámara custom.
    *   [ ] Desafío aleatorio: "Sonríe" / "Guiña un ojo" (usando `google_ml_kit_face_detection`).
    *   [ ] Timestamp y marca de agua en la foto de prueba.
*   **Tarea 2.2.3: Geolocalización Pasiva (Geo-Proof)**
    *   [ ] Configurar permisos de ubicación "While in Use" (luego "Always" si necesario).
    *   [ ] Algoritmo "Home Base": Detectar coordenada donde el dispositivo pasa la noche (00:00 - 06:00).
    *   [ ] Comparar "Home Base" con Dirección Declarada.

---

## 🧠 MÓDULO 3: MOTOR DE EDUCACIÓN & DIAGNÓSTICO (THE DOCTOR)
**Objetivo:** El sistema debe entender la salud financiera mejor que el usuario.

### 🩺 FASE 3.1: Financial Health Score (FHS) - Signos Vitales
*   **Tarea 3.1.1: Ratio Engine**
    *   [ ] `SavingsRatio`: (Ingresos - Gastos) / Ingresos. Target: >20%.
    *   [ ] `DebtToIncomeRatio`: Pagos Deuda / Ingresos. Target: <30%.
    *   [ ] `EmergencyFundCoverage`: Activos Líquidos / Gastos Mensuales Promedio. Target: >6 meses.
*   **Tarea 3.1.2: Clasificador de Estados (Triage)**
    *   [ ] Definir Enums: `FinancialStatus.CRITICAL`, `FinancialStatus.VULNERABLE`, `FinancialStatus.STABLE`, `FinancialStatus.ROBUST`.
    *   [ ] Lógica de mapeo: Si `DebtToIncome > 50%` -> `CRITICAL`.
*   **Tarea 3.1.3: Visualización HUD**
    *   [ ] Widget `HealthBattery`: Batería que cambia de color (Rojo, Amarillo, Verde).
    *   [ ] Widget `VitalSigns`: Cards pequeñas con los ratios clave.

### 📚 FASE 3.2: Sistema de Contenido Inteligente (CMS)
*   **Tarea 3.2.1: Estructura de Datos Educativa**
    *   [ ] JSON local con lecciones: `id`, `title`, `content_md`, `min_fhs`, `max_fhs`, `trigger_event`.
    *   [ ] Ejemplo Trigger: "HIGH_DEBT".
*   **Tarea 3.2.2: Motor de Recomendación**
    *   [ ] Servicio `ContentRecommender`: Escucha cambios en FHS y selecciona lección.
    *   [ ] Lógica: Si `FHS` baja de 50 -> Mostrar lección "Cómo salir de deudas".
*   **Tarea 3.2.3: Reproductor de Lecciones**
    *   [ ] Pantalla `LessonView`: Renderizado de Markdown rico.
    *   [ ] Botón "Completado" -> Otorga XP.

---

## 🎮 MÓDULO 4: GAMIFICACIÓN & UX EVOLUTIVA (THE GAME)
**Objetivo:** Retención masiva mediante psicología de videojuegos.

### 🕹️ FASE 4.1: XP Engine (Motor de Experiencia)
*   **Tarea 4.1.1: Event Bus de Gamificación**
    *   [ ] Crear Stream `GameEvents` que escuche acciones de toda la app.
    *   [ ] Definir tabla de premios:
        *   [ ] `TRANSACTION_ADDED`: +10 XP
        *   [ ] `BUDGET_CREATED`: +50 XP
        *   [ ] `DOCUMENT_VERIFIED`: +200 XP
        *   [ ] `LESSON_READ`: +30 XP
*   **Tarea 4.1.2: Calculadora de Niveles**
    *   [ ] Fórmula curva exponencial: `XP_Required = Base * (Level ^ Factor)`.
    *   [ ] Servicio `LevelManager`: Chequea si `currentXP >= requiredXP` -> Emite evento `LEVEL_UP`.
*   **Tarea 4.1.3: UI de Progreso**
    *   [ ] Widget `LevelBar`: Barra de progreso con animación suave.
    *   [ ] Pantalla `LevelUpOverlay`: Confeti (`confetti` package), sonido, nuevo badge desbloqueado.

### 🎭 FASE 4.2: Interfaz Mutante (Skin Engine)
*   **Tarea 4.2.1: Feature Flags por Nivel**
    *   [ ] Crear servicio `FeatureGuard`.
    *   [ ] Map de permisos:
        *   [ ] `INVESTMENTS`: Min Level 4.
        *   [ ] `CRYPTO_WALLET`: Min Level 5.
        *   [ ] `P2P_LENDING`: Min Level 6.
        *   [ ] `DAO_VOTING`: Min Level 8.
*   **Tarea 4.2.2: Temas Dinámicos**
    *   [ ] Definir `AppTheme.survival` (Rojo/Gris).
    *   [ ] Definir `AppTheme.builder` (Azul/Verde).
    *   [ ] Definir `AppTheme.master` (Negro/Oro).
    *   [ ] Lógica de inyección de tema basada en `UserLevel`.

---

## 👥 MÓDULO 5: RED SOCIAL & P2P (THE GRAPH)
**Objetivo:** Digitalizar las relaciones financieras.

### 🕸️ FASE 5.1: Estructura del Grafo Social
*   **Tarea 5.1.1: Entidad Contacto Enriquecida**
    *   [ ] Tabla `contacts`:
        *   [ ] `id`, `name`, `phone_hash` (Privacidad).
        *   [ ] `relationship_type` (Family, Friend, Work).
        *   [ ] `trust_level` (1-5).
        *   [ ] `linked_user_id` (UUID si el contacto usa la app).
*   **Tarea 5.1.2: Círculos de Confianza**
    *   [ ] UI para agrupar contactos: "Círculo Íntimo" (Padres/Pareja), "Círculo Extendido".
    *   [ ] Visualización de Grafo (d3.js o custom painter): Nodo central (Yo) y satélites (Contactos).

### 🤝 FASE 5.2: Protocolos P2P (Contratos de Palabra)
*   **Tarea 5.2.1: Gestor de Préstamos Personales**
    *   [ ] Formulario "Prestar Dinero":
        *   [ ] Seleccionar Contacto.
        *   [ ] Monto.
        *   [ ] Fecha de Devolución.
        *   [ ] Interés (Opcional, default 0% en familia).
    *   [ ] Generación de "Recibo Digital" (PDF simple compartible por WhatsApp).
*   **Tarea 5.2.2: Tracking de Deuda Social**
    *   [ ] Dashboard "Me Deben / Debo".
    *   [ ] Recordatorios amables: Notificación push local "Recuérdale a Juan sobre los $50".

---

## 🏢 MÓDULO 6: B2B & NÓMINA (THE REVENUE)
**Objetivo:** Integración corporativa para monetización.

### 🔗 FASE 6.1: Conexión Empleado-Empresa
*   **Tarea 6.1.1: Protocolo de Handshake**
    *   [ ] Deep Link `lifeos://connect?company_id=XYZ`.
    *   [ ] Pantalla de Consentimiento: "Empresa XYZ quiere ver tu Índice de Salud Financiera (Anonimizado)".
    *   [ ] Generación de Token de Acceso (Scope limitado).
*   **Tarea 6.1.2: Privacy Shield (Hashing)**
    *   [ ] Algoritmo de agregación: Antes de enviar data, se agrupa.
    *   [ ] Nunca enviar `user_id` real. Enviar `hash(user_id + salt_diario)`.

### 💸 FASE 6.2: Motor de Adelantos (Wage Access)
*   **Tarea 6.2.1: Calculadora de Salario Devengado**
    *   [ ] Input: Salario Mensual, Días trabajados del mes.
    *   [ ] Output: `AvailableToWithdraw`.
*   **Tarea 6.2.2: Solicitud de Adelanto**
    *   [ ] UI Slider: Seleccionar monto a adelantar.
    *   [ ] Fee Calculation: Mostrar costo del servicio (ej. 1% o $0 si paga la empresa).
    *   [ ] Integración Mock de Pago (Simular transferencia entrante a Wallet).

---

## 🔮 MÓDULO 7: FUTURO, WEB3 & DAO (THE HORIZON)
**Objetivo:** Features avanzados post-MVP.

### 🔗 FASE 7.1: Smart Contracts Integration
*   **Tarea 7.1.1: Generador de SBT (Soulbound Token)**
    *   [ ] Definir interfaz `ISmartContractService`.
    *   [ ] Implementar llamada a contrato `mintIdentity(address, level)`.
*   **Tarea 7.1.2: Wallet Connect**
    *   [ ] Integrar `walletconnect_dart` para conectar wallets externas (MetaMask) como backup.

### 🌍 FASE 7.2: Data DAO
*   **Tarea 7.2.1: Consentimiento Granular**
    *   [ ] UI Toggle: "Monetizar mis datos".
    *   [ ] Panel de Ganancias: "Has ganado 0.5 LIFE tokens por tus datos de gasto en comida".

---

## 🔑 MÓDULO 8: LIFE OS GLOBAL IDENTITY (THE PASSPORT)
**Objetivo:** Permitir que el usuario sea el mismo en todas las apps del ecosistema, con una sola cuenta y seguridad descentralizada.

### 🛂 FASE 8.1: Arquitectura SSO (Single Sign-On)
*   **Tarea 8.1.1: Servicio de Identidad Centralizado (IAM)**
    *   [ ] Diseñar el microservicio `Life OS Pass` para gestión de usuarios global.
    *   [ ] Implementar flujos de OAuth 2.0 / OpenID Connect.
*   **Tarea 8.1.2: Cross-App Authentication Flow**
    *   [ ] Implementar sistema de "Magic Links" o "Passkeys" que funcionen en todas las apps Life OS.
    *   [ ] Crear SDK interno `life_os_auth_client` para facilitar la integración en futuras apps.

### 🌐 FASE 8.2: Integración con mestocker.com & Web Portal
*   **Tarea 8.2.1: El Hub Central (mestocker.com)**
    *   [ ] Desarrollar portal web para gestión de perfil global, dispositivos vinculados y licencias.
    *   [ ] Sincronización de IC Score (Índice de Confianza) entre dispositivos y web.
*   **Tarea 8.2.2: Privacy Gate (Master Identity)**
    *   [ ] Implementar separación lógica entre "Identidad de Sesión" y "Bóveda de Datos" (La cuenta abre la app, pero el PIN local descifra los datos).
    *   [ ] Sistema de recuperación de cuenta basado en contactos de confianza (Social Recovery).

---

## 📝 LISTADO DE CATEGORÍAS Y SUBCATEGORÍAS (TAXONOMÍA BASE)
**Detalle para Tarea 2.1:** Estas deben insertarse en la DB al primer inicio.

1.  **🏠 Vivienda**
    *   Alquiler / Hipoteca
    *   Impuestos Prediales
    *   Administración / Condominio
    *   Energía Eléctrica
    *   Agua / Acueducto
    *   Gas
    *   Internet / TV / Teléfono Fijo
    *   Mantenimiento / Reparaciones
    *   Muebles / Decoración
    *   Seguro de Hogar
2.  **🍔 Alimentación**
    *   Mercado / Supermercado
    *   Restaurantes (Salidas)
    *   Domicilios (Apps)
    *   Café / Snacks / Antojos
    *   Almuerzo Laboral
    *   Bebidas / Licores
3.  **🚗 Transporte**
    *   Gasolina / Combustible
    *   Transporte Público (Bus/Metro)
    *   Taxi / Uber / Apps
    *   Mantenimiento Mecánico
    *   Lavado / Embellecimiento
    *   SOAT / Seguros Vehículo
    *   Impuestos Vehiculares
    *   Peajes / Parqueaderos
4.  **💊 Salud y Bienestar**
    *   EPS / Seguro Médico
    *   Medicina Prepagada
    *   Consultas Médicas / Copagos
    *   Farmacia / Medicamentos
    *   Odontología
    *   Gimnasio / Deportes
    *   Terapia / Psicología
    *   Barbería / Peluquería / Spa
5.  **🎓 Educación y Desarrollo**
    *   Matrícula Universidad / Colegio
    *   Cursos Online / Talleres
    *   Libros / Materiales
    *   Software / Herramientas
    *   Idiomas
6.  **🎉 Entretenimiento y Ocio**
    *   Suscripciones (Netflix, Spotify, etc.)
    *   Cine / Teatro / Conciertos
    *   Videojuegos
    *   Salidas Nocturnas / Bares
    *   Vacaciones / Viajes
    *   Hobbies
7.  **👗 Ropa y Accesorios**
    *   Ropa Casual
    *   Ropa Trabajo
    *   Zapatos
    *   Accesorios / Joyería
8.  **💳 Financiero**
    *   Pago Tarjeta de Crédito (Capital)
    *   Intereses Tarjeta de Crédito
    *   Cuota Préstamo Personal
    *   Comisiones Bancarias
    *   Asesoría Financiera / Contable
9.  **👶 Dependientes (Hijos/Mascotas)**
    *   Colegio / Jardín
    *   Ropa Hijos
    *   Juguetes
    *   Mesada
    *   Comida Mascotas
    *   Veterinaria
10. **💼 Ingresos (Categorías de Entrada)**
    *   Salario / Nómina
    *   Bonificaciones / Primas
    *   Honorarios / Freelance
    *   Ventas de Productos
    *   Rendimientos Inversiones
    *   Dividendos
    *   Arriendos Recibidos
    *   Regalos / Donaciones
    *   Reembolsos
    *   Otros Ingresos

---

## ✅ CRITERIOS DE ACEPTACIÓN GLOBALES
Para marcar CUALQUIER tarea como "Done":
1.  **Código Compila:** Sin errores.
2.  **Linter Limpio:** 0 Warnings.
3.  **Tests Verdes:** Unit tests cubriendo la lógica core.
4.  **UI Responsive:** Probado en simulador móvil.
5.  **Persistencia:** Los datos sobreviven al reinicio de la app.

      'Novato',       // 0
      'Aprendiz',     // 1
      'Básico',       // 2
      'Intermedio',   // 3
      'Competente',   // 4
      'Avanzado',     // 5
      'Experto',      // 6
      'Maestro',      // 7
      'Gran Maestro', // 8
      'Leyenda',      // 9
      'Élite',        // 10

---
**Fin del Documento de Ejecución.**