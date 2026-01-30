# 🏛️ ESPECIFICACIÓN TÉCNICA: MÓDULO 2 (MOTOR DE EDUCACIÓN & SALUD)

> **Responsable:** Lead Architect & Data Analyst
> **Estado:** Draft v1.0
> **Objetivo:** Definir la lógica de diagnóstico, el sistema de contenido educativo (CMS Local) y los triggers de intervención conductual.

---

## 🏗️ 1. ARQUITECTURA DE DATOS (ERD & SCHEMA)

El Módulo 2 necesita almacenar métricas calculadas, contenido educativo estático/dinámico y el historial de progreso del usuario.

### 1.1. Tabla `financial_health_snapshots` (Historial Clínico)
Registro periódico de la salud financiera del usuario.
*   `id` (UUID, PK).
*   `date` (DateTime): Fecha del diagnóstico (generalmente diario o semanal).
*   `overall_score` (Int): Puntaje 0-100 (FHS).
*   `savings_ratio` (Double): % de ahorro.
*   `debt_to_income_ratio` (Double): % de deuda.
*   `liquidity_coverage` (Double): Meses de vida (Runway).
*   `solvency_ratio` (Double): Activos / Pasivos.
*   `user_archetype` (Enum): `SURVIVOR`, `SAVER`, `BUILDER`, `MASTER`.

### 1.2. Tabla `educational_content` (CMS Local)
Biblioteca de micro-lecciones. Puede venir pre-cargada y actualizarse vía JSON remoto.
*   `id` (Text, PK): Identificador único (ej. `lesson_debt_snowball_1`).
*   `title` (Text).
*   `summary` (Text): Descripción corta para cards.
*   `body_markdown` (Text): Contenido completo en formato Markdown rico.
*   `category` (Enum): `BASICS`, `DEBT`, `INVESTING`, `CRYPTO`, `TAXES`.
*   `difficulty_level` (Int): 1 (Básico) a 5 (Experto).
*   `min_fhs_required` (Int, Nullable): Solo mostrar si el score es > X.
*   `max_fhs_allowed` (Int, Nullable): Solo mostrar si el score es < X (ej. contenido de crisis).
*   `trigger_event` (Text, Nullable): ID del evento que activa esta lección (ej. `HIGH_DEBT_DETECTED`).
*   `estimated_read_time` (Int): Minutos.

### 1.3. Tabla `user_education_progress` (Kardex Educativo)
Qué ha aprendido el usuario.
*   `user_id` (UUID, PK).
*   `content_id` (FK -> educational_content).
*   `status` (Enum): `LOCKED`, `AVAILABLE`, `STARTED`, `COMPLETED`.
*   `completed_at` (DateTime, Nullable).
*   `rating` (Int, Nullable): Valoración del usuario (1-5 estrellas).

### 1.4. Tabla `nudges_log` (Historial de Intervenciones)
Registro de "empujones" conductuales enviados para evitar fatiga de alertas.
*   `id` (UUID, PK).
*   `nudge_type` (Enum): `SPENDING_ALERT`, `SAVING_OPPORTUNITY`, `DEBT_WARNING`.
*   `message` (Text).
*   `triggered_at` (DateTime).
*   `was_acted_upon` (Bool): Si el usuario hizo clic/caso a la alerta.

---

## 🛠️ DESGLOSE DE TAREAS (WBS) - MÓDULO 2

### 🟢 FASE 1: Motor de Diagnóstico (The Doctor)
*Objetivo: Calcular los "Signos Vitales" financieros en tiempo real.*

*   **Tarea 1.1: Servicio de Cálculo de Ratios**
    *   [ ] Clase `FinancialHealthCalculator` que consume repositorios del Módulo 1.
    *   [ ] **Ratio Ahorro:** `(Ingresos Totales - Gastos Totales) / Ingresos Totales`.
    *   [ ] **Ratio Endeudamiento:** `(Pagos Deuda Mes / Ingresos Totales)`.
    *   [ ] **Ratio Liquidez:** `Activos Líquidos (Efectivo/Banco) / Gasto Promedio Mensual`.
*   **Tarea 1.2: Algoritmo de Scoring (FHS)**
    *   [ ] Implementar fórmula ponderada:
        *   `Score = (Savings * 0.4) + (Liquidity * 0.3) + (1 - DebtRatio * 0.3) * 100`.
        *   Normalizar resultado a escala 0-100.
    *   [ ] Persistir resultado en `financial_health_snapshots` cada vez que cambian datos críticos o al abrir la app.
*   **Tarea 1.3: Clasificador de Arquetipos**
    *   [ ] Lógica de negocio:
        *   `SURVIVOR`: DebtRatio > 0.5 OR Liquidity < 1 mes.
        *   `SAVER`: SavingsRatio > 0.1 AND Liquidity > 3 meses.
        *   `BUILDER`: NetWorth positivo creciente.
        *   `MASTER`: Ingresos Pasivos > Gastos (Libertad Financiera).

### 🔵 FASE 2: CMS y Contenido (The Library)
*Objetivo: Gestionar y mostrar el conocimiento.*

*   **Tarea 2.1: Ingesta de Contenido (Seeding)**
    *   [ ] Crear archivo `assets/data/lessons.json` con el contenido base.
    *   [ ] Crear script/servicio `ContentSeeder` que puebla la tabla `educational_content` al primer inicio.
*   **Tarea 2.2: Motor de Recomendación**
    *   [ ] Servicio `RecommendationEngine`:
        *   Input: `UserProfile`, `FinancialHealthSnapshot`.
        *   Output: `List<EducationalContent>` ordenados por relevancia.
        *   Lógica: Si `Arquetipo == SURVIVOR`, filtrar contenido de "Inversiones Avanzadas". Priorizar "Control de Deudas".
*   **Tarea 2.3: Visor de Lecciones**
    *   [ ] UI: Pantalla de lectura inmersiva (estilo Medium/Notion).
    *   [ ] Renderizado de Markdown con soporte para imágenes y tablas.
    *   [ ] Botón "Completar Lección" -> Dispara evento de Gamificación (XP) y actualiza `user_education_progress`.

### 🔴 FASE 3: Intervención Conductual (The Nudge)
*Objetivo: Actuar antes de que el usuario cometa un error.*

*   **Tarea 3.1: Sistema de Triggers (Event Listeners)**
    *   [ ] Escuchar evento `TransactionCreated` del Módulo 1.
    *   [ ] **Trigger "Gasto Hormiga":** Si Categoría == "Café/Snacks" Y Frecuencia > 3 veces/semana -> Alerta: "¿Sabías que gastas $X al mes en esto?".
    *   [ ] **Trigger "Gran Compra":** Si Monto > 30% del Saldo Disponible -> Alerta: "Esto impactará tu meta de Ahorro. ¿Proceder?".
*   **Tarea 3.2: Sistema Anti-Fatiga**
    *   [ ] Regla: No enviar más de 1 Nudge por día del mismo tipo.
    *   [ ] Regla: Si el usuario ignora un tipo de Nudge 3 veces, silenciarlo por 1 mes.

### 🟡 FASE 4: Visualización y Reportes (The Mirror)
*Objetivo: Que el usuario entienda su estado de un vistazo.*

*   **Tarea 4.1: Widget "Health Battery"**
    *   [ ] Componente visual animado.
    *   [ ] Verde (>80), Amarillo (50-80), Rojo (<50).
    *   [ ] Al hacer tap, desglosa los "Por qués" (ej. "Tu deuda está muy alta").
*   **Tarea 4.2: Comparativa de Pares (Social Benchmark - Anonimizado)**
    *   [ ] (Futuro/Simulado) "Estás ahorrando más que el 60% de personas como tú".
    *   [ ] Nota: Requiere datos agregados del backend (Módulo 6).

---

## ✅ CRITERIOS DE CALIDAD (DEFINITION OF DONE)

Para que una tarea de este módulo se considere terminada:
1.  **Precisión Matemática:** Los ratios se calculan con precisión decimal correcta.
2.  **Contexto:** El contenido educativo mostrado SIEMPRE debe ser relevante para el estado financiero actual del usuario. No mostrar "Cómo invertir en Bolsa" a alguien que no puede pagar el alquiler.
3.  **Persistencia:** El progreso educativo no se pierde al reiniciar.
4.  **Performance:** El cálculo del FHS no debe congelar la UI (usar Isolates si es complejo).
