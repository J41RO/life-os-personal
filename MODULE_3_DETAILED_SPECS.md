# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 3 (GAMIFICACIÓN Y UX EVOLUTIVA)

> **Responsable:** Lead Architect & Game Designer
> **Estado:** Draft v1.0
> **Objetivo:** Implementar un motor de recompensas (XP, Niveles, Badges) y un sistema de UI Adaptativa que evoluciona con el usuario.

---

## 🏗️ 1. ARQUITECTURA DE DATOS (ERD & SCHEMA)

La gamificación requiere persistencia del progreso del usuario, historial de logros y configuración de niveles.

### 1.1. Tabla `user_progress` (El Estado del Jugador)
Almacena el estado actual del usuario en el RPG financiero.
*   `user_id` (UUID, PK).
*   `current_level` (Int): Nivel actual (0-10).
*   `current_xp` (Int): Experiencia acumulada total.
*   `xp_to_next_level` (Int): Meta dinámica para subir.
*   `current_streak` (Int): Días consecutivos usando la app.
*   `max_streak` (Int): Récord histórico de racha.
*   `last_active_date` (DateTime): Para calcular rachas.
*   `gems_balance` (Int): Moneda premium interna (simulada) para comprar skins/features.

### 1.2. Tabla `quests` (Misiones)
Catálogo de tareas disponibles.
*   `id` (Text, PK): Identificador (ej. `quest_daily_login`).
*   `title` (Text).
*   `description` (Text).
*   `type` (Enum): `DAILY`, `WEEKLY`, `ONETIME`, `EPIC`.
*   `xp_reward` (Int): Puntos otorgados.
*   `gems_reward` (Int): Gemas otorgadas (opcional).
*   `required_action` (Enum): `ADD_TRANSACTION`, `VERIFY_DOC`, `READ_LESSON`, `SAVE_MONEY`.
*   `target_value` (Int): Cantidad requerida (ej. "3" gastos).
*   `expiry_date` (DateTime, Nullable): Para misiones temporales.

### 1.3. Tabla `user_quests` (Misiones Activas/Completadas)
Tracking de misiones por usuario.
*   `id` (UUID, PK).
*   `quest_id` (FK -> quests).
*   `status` (Enum): `ACTIVE`, `COMPLETED`, `CLAIMED`, `FAILED`.
*   `current_progress` (Int): Progreso actual (ej. 1/3).
*   `completed_at` (DateTime, Nullable).

### 1.4. Tabla `achievements` (Logros/Badges)
Medallas permanentes.
*   `id` (Text, PK): ej. `badge_early_adopter`.
*   `name` (Text).
*   `icon_path` (Text).
*   `condition_code` (Text): Lógica de desbloqueo (ej. `STREAK_30`).
*   `is_unlocked` (Bool).
*   `unlocked_at` (DateTime, Nullable).

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 3

### 🟢 FASE 1: Motor de Experiencia (The Engine)
*Objetivo: Calcular, sumar y persistir XP.*

*   **Tarea 1.1: Servicio de XP**
    *   [ ] Clase `GamificationService`.
    *   [ ] Método `addXp(amount, source)`: Suma XP, verifica si sube de nivel.
    *   [ ] **Algoritmo de Nivel:** `Level = Floor(Sqrt(XP / 100))`. Curva cuadrática simple.
    *   [ ] **Event Bus:** Emitir evento `LevelUpEvent` cuando cambia el nivel.
*   **Tarea 1.2: Sistema de Rachas (Streaks)**
    *   [ ] Middleware/Interceptor que corre al iniciar la app (`AppOpened`).
    *   [ ] Lógica:
        *   Si `last_active` == Ayer -> `streak++`.
        *   Si `last_active` < Ayer -> `streak = 1`.
        *   Si `last_active` == Hoy -> No hacer nada.
    *   [ ] Notificación local: "¡Mantuviste tu racha de 5 días!".

### 🔵 FASE 2: Sistema de Misiones (Quest System)
*Objetivo: Darle propósito diario al usuario.*

*   **Tarea 2.1: Generador de Misiones Diarias**
    *   [ ] Cron Job local (al abrir app): Si es un nuevo día, generar 3 misiones aleatorias de un pool.
    *   [ ] Ejemplo: "Registra 1 gasto", "Lee 1 lección", "Revisa tu presupuesto".
*   **Tarea 2.2: Tracking de Progreso en Tiempo Real**
    *   [ ] Listeners en Módulo 1 y 2.
    *   [ ] Cuando se crea transacción -> Notificar a `QuestService` -> Incrementar progreso de misión `ADD_TRANSACTION`.
    *   [ ] Si `progress >= target` -> Marcar como `COMPLETED` y notificar UI.

### 🔴 FASE 3: UX Evolutiva (Skin Engine)
*Objetivo: Que la app cambie visualmente según el nivel.*

*   **Tarea 3.1: Feature Guard (Control de Acceso)**
    *   [ ] Clase `FeatureGate`.
    *   [ ] Método `isFeatureEnabled(Feature feature)`: Retorna true si `userLevel >= feature.minLevel`.
    *   [ ] Aplicar en UI: Ocultar botones o mostrar candados en features bloqueados (ej. Inversiones en Nivel 0).
*   **Tarea 3.2: Theme Manager Dinámico**
    *   [ ] Definir 3 Temas en `ThemeData`:
        *   `SurvivalTheme` (Niveles 0-3): UI Simple, Colores planos, Alertas grandes.
        *   `BuilderTheme` (Niveles 4-7): UI Estándar, Gradientes suaves.
        *   `MasterTheme` (Niveles 8-10): UI Dark/Gold, Glassmorphism, Fuentes Serif.
    *   [ ] Inyectar tema en `MaterialApp` basado en el estado del `GamificationBloc`.

### 🟡 FASE 4: Feedback Visual (Juice)
*Objetivo: Dopamina visual.*

*   **Tarea 4.1: Animaciones de Level Up**
    *   [ ] Overlay Full Screen.
    *   [ ] Animación Lottie de celebración.
    *   [ ] Resumen de recompensas desbloqueadas ("Ahora puedes acceder a Préstamos P2P").
*   **Tarea 4.2: Notificaciones In-App (Toasts)**
    *   [ ] Snackbars personalizados al completar misión: "+50 XP".
    *   [ ] Animación de contador de XP en el Dashboard (número subiendo).

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para que una tarea de este módulo se considere terminada:
1.  **Integridad:** La XP nunca se pierde, incluso si la app crashea justo después de ganar puntos.
2.  **Anti-Hack (Básico):** Validar tiempos mínimos entre acciones repetitivas para evitar farming de XP (ej. no dar XP por registrar y borrar el mismo gasto 100 veces).
3.  **Reactividad:** La barra de nivel y los candados de features se actualizan instantáneamente al subir de nivel.
4.  **Performance:** El sistema de partículas (confeti) no debe bajar los FPS a menos de 50.
