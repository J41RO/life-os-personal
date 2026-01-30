# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 1 (FINANZAS PERSONALES)

> **Responsable:** Lead Architect
> **Estado:** Draft v1.0
> **Objetivo:** Definir la estructura de datos, lógica de negocio y tareas de implementación para el Core Financiero.

---

## 🏗️ 1. ARQUITECTURA DE DATOS (ERD & SCHEMA)

Para soportar finanzas complejas (incluyendo Crypto y Activos Físicos), el esquema de base de datos (`Drift/SQLite`) debe ser robusto.

### 1.1. Tabla `accounts` (Contenedores de Valor)
Representa cualquier lugar donde reside el valor.
*   `id` (UUID, PK): Identificador único.
*   `name` (Text, Encrypted): "Banco X", "Billetera Física".
*   `type` (Enum): `CHECKING`, `SAVINGS`, `CASH`, `CREDIT_CARD`, `CRYPTO_WALLET`, `INVESTMENT`, `ASSET_PHYSICAL`.
*   `currency_code` (Text): "USD", "COP", "EUR".
*   `balance_current` (Int): Saldo actual (en centavos/satoshis para precisión).
*   `credit_limit` (Int, Nullable): Solo para `CREDIT_CARD`.
*   `closing_day` (Int, Nullable): Día de corte (Tarjetas).
*   `payment_day` (Int, Nullable): Día límite de pago.
*   `is_excluded_from_net_worth` (Bool): Si true, no suma al patrimonio (ej. dinero de la empresa).
*   `icon_path` (Text): Identificador visual.
*   `color_hex` (Int): Identificador visual.

### 1.2. Tabla `transactions` (El Flujo)
Registro inmutable de movimientos.
*   `id` (UUID, PK).
*   `account_id` (FK -> accounts): Cuenta origen/afectada.
*   `destination_account_id` (FK -> accounts, Nullable): Solo para TRANSFERENCIAS.
*   `category_id` (FK -> categories): Clasificación.
*   `amount` (Int): Valor absoluto.
*   `type` (Enum): `INCOME`, `EXPENSE`, `TRANSFER`.
*   `date` (DateTime): Momento de la transacción.
*   `note` (Text, Encrypted): Descripción o detalles.
*   `status` (Enum): `PENDING`, `CLEARED`, `RECONCILED`.
*   `contact_id` (FK -> contacts, Nullable): "A quién" o "De quién" (Grafo Social).
*   `evidence_path` (Text, Nullable): Ruta local a la foto/PDF (Trust Engine).
*   `geo_lat` (Double, Nullable): Coordenada (Trust Engine).
*   `geo_lng` (Double, Nullable): Coordenada (Trust Engine).

### 1.3. Tabla `debts` (Pasivos Avanzados)
Extensión lógica para manejar deudas complejas (no solo saldo negativo).
*   `id` (UUID, PK).
*   `name` (Text): "Hipoteca Casa", "Préstamo Juan".
*   `lender_contact_id` (FK -> contacts): Acreedor.
*   `total_amount` (Int): Monto original prestado.
*   `remaining_balance` (Int): Cuánto falta por pagar.
*   `interest_rate` (Double): Tasa Efectiva Anual (E.A.).
*   `minimum_payment` (Int): Cuota mínima mensual.
*   `due_date` (DateTime): Próximo vencimiento.
*   `strategy_priority` (Enum): `SNOWBALL` (1), `AVALANCHE` (2).

### 1.4. Tabla `budgets` (Presupuestos)
*   `id` (UUID, PK).
*   `category_id` (FK -> categories): Categoría a controlar.
*   `amount_limit` (Int): Techo de gasto.
*   `period` (Enum): `WEEKLY`, `MONTHLY`, `YEARLY`.
*   `is_strict` (Bool): Si true, alerta agresivamente al pasar el límite.

### 1.5. Tabla `recurring_patterns` (Automatización)
Para transacciones que se repiten (Suscripciones, Nómina).
*   `id` (UUID, PK).
*   `transaction_template_id` (FK -> transactions): Copia de la transacción base.
*   `frequency` (Enum): `DAILY`, `WEEKLY`, `BIWEEKLY`, `MONTHLY`, `YEARLY`.
*   `next_execution` (DateTime).
*   `is_active` (Bool).

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 1

### 🟢 FASE 1: Motor de Cuentas (The Ledger)
*Objetivo: Que el usuario pueda modelar dónde está su dinero.*

*   **Tarea 1.1: Entidades y Repositorios de Cuentas**
    *   [ ] Crear `AccountEntity` y `AccountModel` (Drift).
    *   [ ] Implementar `IAccountRepository` (Create, Read, Update, Soft-Delete).
    *   [ ] **Lógica Crítica:** Al crear cuenta, validar moneda soportada.
*   **Tarea 1.2: Lógica de Tarjetas de Crédito**
    *   [ ] Implementar cálculo de "Deuda Actual" vs "Saldo Disponible".
    *   [ ] Implementar lógica de fechas (Corte vs Pago) para alertas.
*   **Tarea 1.3: Cuentas de Activos Físicos**
    *   [ ] Crear UI/Lógica para "Casa/Carro".
    *   [ ] Campo de "Depreciación Manual" (Actualizar valor del activo).

### 🔵 FASE 2: Motor Transaccional (The Flow)
*Objetivo: Registrar entradas y salidas con precisión contable.*

*   **Tarea 2.1: Lógica de Ingresos/Gastos**
    *   [ ] Crear Caso de Uso `RegisterTransaction`.
    *   [ ] **Validación:** No permitir gastos si saldo < 0 (en cuentas débito).
    *   [ ] **Trigger:** Actualizar `balance_current` de la cuenta afectada atómicamente.
*   **Tarea 2.2: Lógica de Transferencias**
    *   [ ] Crear Caso de Uso `TransferFunds`.
    *   [ ] **Atomicidad:** Debe crear 2 registros (Salida de A, Entrada en B) en una transacción DB.
    *   [ ] Manejo de cambio de divisa (si A es USD y B es COP) -> Solicitar Tasa de Cambio al usuario.
*   **Tarea 2.3: Motor de Recurrencia**
    *   [ ] Servicio `RecurringTransactionService` que corre al inicio de la app.
    *   [ ] Verificar si `next_execution` <= `hoy`. Si sí, crear transacción y actualizar fecha.

### 🔴 FASE 3: Motor de Deudas (Credit Engine)
*Objetivo: Gestión proactiva de pasivos.*

*   **Tarea 3.1: Registro de Pasivos**
    *   [ ] CRUD de Deudas (Bancarias y P2P).
    *   [ ] Vincular Deuda P2P con un Contacto del Grafo Social.
*   **Tarea 3.2: Simulador de Pagos (Snowball/Avalanche)**
    *   [ ] Algoritmo: Ordenar lista de deudas según Saldo (Snowball) o Tasa (Avalanche).
    *   [ ] Proyección: "Si pagas $X extra al mes, sales de deudas en Y fecha".
*   **Tarea 3.3: Vinculación Pago-Deuda**
    *   [ ] Al registrar un Gasto con categoría "Pago de Deuda", reducir `remaining_balance` de la entidad `Debt`.

### 🟡 FASE 4: Presupuestos y Metas (The Planner)
*Objetivo: Control preventivo.*

*   **Tarea 4.1: Presupuestos por Categoría**
    *   [ ] CRUD de `Budgets`.
    *   [ ] Visualización: Barra de progreso (Gastado vs Límite).
    *   [ ] Colores dinámicos: Verde (<50%), Amarillo (50-80%), Rojo (>80%).
*   **Tarea 4.2: Fondo de Emergencia (Meta Especial)**
    *   [ ] Calcular "Gasto Mensual Promedio" (últimos 3 meses).
    *   [ ] Meta Automática: `Gasto Promedio * X Meses`.
    *   [ ] Widget de "Cobertura Actual" (ej. "Tienes para sobrevivir 2.5 meses").

### 🟣 FASE 5: Análisis y Patrimonio (The Reporter)
*Objetivo: La "Big Picture".*

*   **Tarea 5.1: Cálculo de Patrimonio Neto (Net Worth)**
    *   [ ] Fórmula: `(Σ Cuentas + Σ Activos) - (Σ Tarjetas + Σ Deudas)`.
    *   [ ] Histórico: Guardar snapshot del Patrimonio cada día 1 del mes.
*   **Tarea 5.2: Reporte de Flujo de Caja**
    *   [ ] Gráfico de Barras: Ingresos vs Gastos por mes.
    *   [ ] Cálculo de "Tasa de Ahorro" (`(Ingresos - Gastos) / Ingresos`).

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para que una tarea de este módulo se considere terminada:
1.  **Persistencia:** Los datos se guardan en SQLite encriptado.
2.  **Domain Driven:** La lógica está en Casos de Uso, no en la UI.
3.  **Tests:**
    *   Unit Test: El cálculo de Net Worth es exacto.
    *   Unit Test: Una transferencia descuenta de A y suma en B.
    *   Unit Test: El algoritmo Snowball ordena correctamente las deudas.
4.  **UI:** Los inputs numéricos manejan decimales y separadores de miles correctamente según el Locale.
