# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 4 (B2B & NÓMINA INTELIGENTE)

> **Responsable:** Lead Architect & Blockchain Specialist
> **Estado:** Draft v1.0
> **Objetivo:** Establecer los protocolos de conexión segura entre Empleado-Empresa, el motor de adelantos de nómina (Wage Access) y la privacidad de datos compartidos.

---

## 🏗️ 1. ARQUITECTURA DE DATOS (ERD & SCHEMA)

Este módulo maneja relaciones laborales digitales y contratos de flujo de dinero.

### 1.1. Tabla `employers` (Empresas Vinculadas)
Registro local de las empresas con las que el usuario tiene relación.
*   `id` (Text, PK): UUID público de la empresa (provenido del backend B2B).
*   `name` (Text): "TechCorp Inc.".
*   `logo_url` (Text).
*   `verification_status` (Enum): `PENDING`, `VERIFIED`, `REVOKED`.
*   `connection_date` (DateTime).
*   `privacy_level` (Enum): `MINIMAL` (Solo Score), `STANDARD` (Score + Ratios), `FULL` (Score + Ratios + Metas).

### 1.2. Tabla `employment_contracts` (Contratos Laborales Digitales)
Reflejo local de las condiciones laborales.
*   `id` (Text, PK): ID del contrato.
*   `employer_id` (FK -> employers).
*   `role_title` (Text): "Senior Developer".
*   `start_date` (DateTime).
*   `salary_amount` (Int): Monto base mensual (centavos).
*   `currency` (Text).
*   `payment_frequency` (Enum): `WEEKLY`, `BIWEEKLY`, `MONTHLY`.
*   `pay_day` (Int): Día del mes de pago (ej. 15 y 30).
*   `smart_contract_address` (Text, Nullable): Dirección en blockchain para nómina automática.

### 1.3. Tabla `wage_access_requests` (Adelantos de Nómina)
Historial de solicitudes de liquidez.
*   `id` (UUID, PK).
*   `contract_id` (FK -> employment_contracts).
*   `amount_requested` (Int).
*   `fee_amount` (Int): Costo del servicio.
*   `status` (Enum): `REQUESTED`, `APPROVED`, `DISBURSED`, `REPAID`.
*   `request_date` (DateTime).
*   `disbursement_date` (DateTime, Nullable).
*   `repayment_due_date` (DateTime).

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 4

### 🟢 FASE 1: Protocolo de Conexión (The Handshake)
*Objetivo: Vincular la App Personal con el Dashboard de la Empresa de forma segura.*

*   **Tarea 1.1: Deep Linking & QR Scanner**
    *   [ ] Configurar `flutter_deep_linking` para scheme `lifeos://connect/employer/:id`.
    *   [ ] Implementar escáner QR en la app para leer invitaciones corporativas.
    *   [ ] UI: Pantalla "Invitación de [Empresa]". Muestra logo y solicitud de datos.
*   **Tarea 1.2: Privacy Shield (Gestor de Consentimiento)**
    *   [ ] UI: Selector de permisos granular. "¿Qué quieres compartir?".
        *   [ ] ✅ Mi Nivel de Certificación (IC Score).
        *   [ ] ❌ Mis Saldos Exactos (Nunca disponible).
        *   [ ] ✅ Mi Ratio de Estrés Financiero (Anonimizado).
    *   [ ] **Crypto-Signing:** Firmar digitalmente el "Contrato de Datos" con la llave privada del usuario.

### 🔵 FASE 2: Nómina Líquida (Wage Access Engine)
*Objetivo: Calcular y permitir el retiro de dinero ya ganado pero no pagado.*

*   **Tarea 2.1: Calculadora de Devengo (Accrual Engine)**
    *   [ ] Algoritmo local:
        *   `SalarioDiario = SalarioMensual / 30`.
        *   `DíasTrabajados = Hoy - ÚltimoPago`.
        *   `Disponible = (SalarioDiario * DíasTrabajados) * %LímiteSeguridad (ej. 50%)`.
    *   [ ] Visualización: Widget "Dinero Disponible Ya" que crece cada segundo (animación ticker).
*   **Tarea 2.2: Solicitud de Adelanto**
    *   [ ] UI: Slider "Adelantar Dinero". Muestra fee y monto a recibir.
    *   [ ] Lógica: Validar `Monto <= Disponible`.
    *   [ ] **Simulación de Desembolso (MVP):** Crear transacción de Ingreso inmediata y crear transacción de Gasto futuro (programada para día de pago).
    *   [ ] **Ejecución Real (Futuro):** Llamada a API B2B / Smart Contract para liberar fondos.

### 🔴 FASE 3: Dashboard del Empleado (Work View)
*Objetivo: Visibilidad sobre la relación laboral.*

*   **Tarea 3.1: Visor de Recibos de Nómina**
    *   [ ] Lista de pagos históricos recibidos de `employer_id`.
    *   [ ] Renderizado de PDF de nómina (si la API lo envía).
    *   [ ] Verificación de pagos: Check verde si el pago coincide con el contrato.
*   **Tarea 3.2: Beneficios Corporativos**
    *   [ ] Sección "Mis Beneficios".
    *   [ ] Cards dinámicas configuradas por la empresa (ej. "Seguro de Vida", "Bono Gym").

---

## 🔐 SEGURIDAD Y PRIVACIDAD (CRÍTICO)

### 1. Principio de Mínimo Privilegio
*   La empresa NUNCA recibe el raw data de transacciones.
*   El cálculo del "Estrés Financiero" ocurre LOCALMENTE en el dispositivo del usuario.
*   Lo único que sale del teléfono es un resultado enum: `STRESS_LEVEL: HIGH`.

### 2. Anonimización (Hashing)
*   En los reportes agregados, el `user_id` se sustituye por un hash rotativo o un ID de sesión efímero, impidiendo el rastreo individual persistente por parte del empleador.

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para que una tarea de este módulo se considere terminada:
1.  **Consentimiento Explícito:** Ningún dato se comparte sin que el usuario presione "Aceptar" y firme (biometría).
2.  **Cálculo Exacto:** El motor de devengo debe considerar días hábiles/festivos (configurable).
3.  **Revocabilidad:** El usuario debe poder revocar el acceso a la empresa en cualquier momento ("Panic Disconnect"), borrando los tokens de acceso locales.
