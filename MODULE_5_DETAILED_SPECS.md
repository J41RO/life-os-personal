# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 5 (RED SOCIAL DE CONFIANZA & P2P)

> **Responsable:** Lead Architect & Social Graph Specialist
> **Estado:** Draft v1.0
> **Objetivo:** Modelar el Grafo Social del usuario, gestionar préstamos P2P y habilitar la validación social de identidad (Web of Trust).

---

## 🏗️ 1. ARQUITECTURA DE DATOS (ERD & SCHEMA)

El modelo de datos debe soportar relaciones asimétricas, grados de confianza y contratos financieros informales.

### 1.1. Tabla `contacts` (El Grafo)
Extensión de la agenda telefónica con atributos de confianza financiera.
*   `id` (UUID, PK).
*   `device_contact_id` (Text, Nullable): ID nativo del teléfono (para sync).
*   `display_name` (Text).
*   `phone_hash` (Text): Hash del número (SHA-256) para privacidad en búsquedas.
*   `avatar_path` (Text, Nullable).
*   `relationship_type` (Enum): `FAMILY_NUCLEAR`, `FAMILY_EXTENDED`, `FRIEND_CLOSE`, `FRIEND`, `WORK`, `SERVICE`.
*   `trust_level` (Int): 1 (Conocido) a 5 (Confianza Total/Guardian).
*   `is_app_user` (Bool): Si el contacto también usa Life OS (detectado vía API).
*   `life_os_id` (Text, Nullable): UUID público del usuario en la red Life OS.

### 1.2. Tabla `p2p_contracts` (Préstamos Sociales)
Formalización digital de "deudas de palabra".
*   `id` (UUID, PK).
*   `lender_contact_id` (FK -> contacts): Quién presta.
*   `borrower_contact_id` (FK -> contacts): Quién recibe.
*   `role` (Enum): `I_LENT`, `I_BORROWED`.
*   `original_amount` (Int).
*   `current_balance` (Int).
*   `currency` (Text).
*   `start_date` (DateTime).
*   `due_date` (DateTime, Nullable).
*   `interest_rate` (Double): Generalmente 0% en familia, pero soportado.
*   `status` (Enum): `DRAFT`, `ACTIVE`, `PAID`, `DEFAULTED`, `DISPUTED`.
*   `evidence_path` (Text, Nullable): Foto del chat/transferencia bancaria o audio de acuerdo.

### 1.3. Tabla `social_validations` (Reputación)
Registro de quién me ha validado y a quién he validado.
*   `id` (UUID, PK).
*   `validator_contact_id` (FK -> contacts).
*   `validation_type` (Enum): `IDENTITY`, `ADDRESS`, `EMPLOYMENT`.
*   `status` (Enum): `REQUESTED`, `CONFIRMED`, `REJECTED`.
*   `timestamp` (DateTime).

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 5

### 🟢 FASE 1: Directorio Inteligente (Smart Address Book)
*Objetivo: Importar y enriquecer contactos para uso financiero.*

*   **Tarea 1.1: Sincronización de Agenda**
    *   [ ] Permisos: Solicitar acceso a Contactos (`permission_handler`).
    *   [ ] Importación: Leer agenda local (`flutter_contacts`).
    *   [ ] **Privacy Hash:** Hashear números telefónicos localmente antes de cualquier chequeo en servidor.
    *   [ ] UI: Lista de Contactos con filtro por "Usuarios de Life OS" (Mock inicial).
*   **Tarea 1.2: Enriquecimiento de Perfiles**
    *   [ ] UI Detalle de Contacto: Asignar Rol (`relationship_type`) y Nivel de Confianza (`trust_level`).
    *   [ ] "Historial Transaccional": Mostrar todas las transacciones vinculadas a este contacto (del Módulo 1).

### 🔵 FASE 2: Motor de Préstamos P2P (Social Lending)
*Objetivo: Gestionar deudas informales con herramientas profesionales.*

*   **Tarea 2.1: Creador de Contratos (Wizard)**
    *   [ ] Paso 1: Seleccionar Contacto y Rol (Prestar/Pedir).
    *   [ ] Paso 2: Definir Monto y Plazo.
    *   [ ] Paso 3: Generar "Recibo Digital" (PDF/Imagen) con resumen del acuerdo.
    *   [ ] Acción: Botón "Compartir por WhatsApp" con el link o imagen.
*   **Tarea 2.2: Tracking y Cobranza Suave**
    *   [ ] Dashboard "Mis Préstamos": Vista separada de "Me deben" y "Debo".
    *   [ ] **Recordatorios:** Sistema de notificaciones locales: "Mañana vence el pago a Juan".
    *   [ ] Registro de Pagos Parciales: Abonar al contrato y recalcular saldo.

### 🔴 FASE 3: Validación Social (Web of Trust)
*Objetivo: Usar el capital social para subir el IC Score.*

*   **Tarea 3.1: Sistema de Padrinos (Vouching)**
    *   [ ] UI: "Invitar a validar". Genera link dinámico.
    *   [ ] Lógica: Si Contacto A (Nivel 7) valida a Usuario B, Usuario B gana puntos de IC.
    *   [ ] **Restricción:** Solo contactos con `trust_level >= 4` pueden ser solicitados como validadores.
*   **Tarea 3.2: Guardianes de Recuperación (Social Recovery)**
    *   [ ] Configuración: Seleccionar 3 contactos de confianza.
    *   [ ] Protocolo (Simulado MVP): "Si pierdo mi clave, la app generará 3 fragmentos de código, uno para cada guardián. Necesito 2 de 3 para recuperar". (Implementación criptográfica real es Fase 2).

---

## 🛡️ PRIVACIDAD SOCIAL

1.  **Zero-Knowledge Discovery:** La app nunca sube tu agenda completa en texto plano. Sube hashes. El servidor responde "El hash X corresponde a un usuario activo".
2.  **Relaciones Unilaterales:** Yo puedo marcarte como "Mejor Amigo", pero tú no ves esa etiqueta a menos que yo te la muestre explícitamente.

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para que una tarea de este módulo se considere terminada:
1.  **Sincronización:** La importación de contactos no debe congelar la UI (usar Isolates).
2.  **Persistencia:** Los contratos P2P persisten aunque se borre el contacto de la agenda del teléfono.
3.  **Integridad:** Un contrato no puede quedar en estado inconsistente (ej. Saldo negativo).
