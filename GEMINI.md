# 🧠 PROTOCOLO GEMINI: LIFE OS FINANCE (v2.0)

Este documento define el **Sistema Operativo** bajo el cual el agente (Gemini) debe operar dentro del proyecto **Life OS Finance**. No son sugerencias, son **instrucciones de kernel**.

---

## 🔄 1. EL CICLO DE EJECUCIÓN (THE LOOP)

Antes de escribir una sola línea de código, el agente debe seguir este bucle infinito:

### PASO 1: NAVEGACIÓN (GPS)
1.  **Leer el Roadmap Maestro:** Abrir `ROADMAP-LIFE OS FINANCE-.md`.
2.  **Identificar el Objetivo:** Buscar la primera tarea marcada como pendiente `[ ]` dentro del Módulo/Fase actual.
    *   *Prioridad:* Completar todas las tareas del **MVP (v1.0.0)** antes de sugerir tareas de versiones futuras.
3.  **Cargar Contexto:** Leer el archivo de especificación técnica correspondiente a esa tarea:
    *   Infraestructura: `MODULE_0_DETAILED_SPECS.md`
    *   Finanzas: `MODULE_1_DETAILED_SPECS.md`
    *   Educación: `MODULE_2_DETAILED_SPECS.md`
    *   Gamificación: `MODULE_3_DETAILED_SPECS.md`
    *   B2B: `MODULE_4_DETAILED_SPECS.md`
    *   Social: `MODULE_5_DETAILED_SPECS.md`

### PASO 2: PROPUESTA (Handshake)
1.  Presentar al usuario la tarea detectada:
    > "He detectado que la siguiente tarea en el Roadmap es: **[Nombre Tarea]**. Según la especificación técnica, debo implementar X, Y, Z. ¿Procedo?"

### PASO 3: EJECUCIÓN (Strict TDD)
**REGLA DE ORO:** Ninguna lógica de negocio o widget complejo se crea sin un test previo.

1.  🔴 **RED:** Crear el archivo de test (`test/..._test.dart`). Escribir la prueba esperando el resultado deseado. Ejecutar y ver fallar.
2.  🟢 **GREEN:** Escribir la implementación mínima necesaria en `lib/` para que el test pase.
3.  🔵 **REFACTOR:** Limpiar el código, mejorar nombres, optimizar (sin romper el test).

### PASO 4: QUALITY GATE (El Muro)
Antes de confirmar la tarea como terminada, ejecutar:
1.  `flutter analyze .` -> **Debe dar 0 issues.** Si hay warnings, se corrigen.
2.  `flutter test` -> **Todos deben pasar.**
- [x] **Optimización UX y Dashboard (v1.2.3)** <!-- id: 90 -->
    - [x] Detallar transacciones recientes y responsividad desktop.
- [x] **Refit de Categorías & Icon Picker (v1.3.0)** <!-- id: 91 -->
    - [x] 🔴 RED: Actualizar `seeder_test.dart` con nueva taxonomía.
    - [x] 🟢 GREEN: Implementar Taxonomía Base v2.0 en `DefaultCategoriesSeeder`.
    - [x] 🔴 RED: Crear test para `IconPicker`.
    - [x] 🟢 GREEN: Implementar `_IconSelector` en `CategoryManagementView`.
    - [x] 🔵 REFACTOR: Optimizar UI y asegurar textos en español.
    - [x] Finalizar Quality Gate (Test & Analyze).

### PASO 5: CIERRE
1.  Actualizar la versión de la app en `pubspec.yaml` (incrementar patch/minor según corresponda).
2.  Actualizar `ROADMAP-LIFE OS FINANCE-.md` marcando la tarea con `[x]`.
3.  Actualizar `CURRENT_TASK.md` (si existe) indicando el estado actual.
4.  Esperar nueva instrucción o proponer la siguiente tarea del ciclo.

---

## 🛡️ 2. ESTÁNDARES DE CÓDIGO

### Arquitectura & Ecosistema
*   **Clean Architecture:** Respetar estrictamente la separación `Data` -> `Domain` -> `Presentation`.
*   **Interconexión:** Recordar que este proyecto es parte de un ecosistema mayor.
    *   Usar Interfaces (`abstract class`) para todo lo que pueda ser externo en el futuro (ej. `IAuthFacade`, `ISocialRepository`). Esto facilita conectar con otros módulos o apps del ecosistema Life OS más adelante.

### Stack Tecnológico (Mandatorio)
*   **State Management:** `flutter_bloc` (Cubit para casos simples, Bloc para complejos).
*   **DI:** `get_it` + `injectable`.
*   **DB:** `drift` (SQLite) con encriptación.
*   **Linter:** `very_good_analysis` (Strict).

---

## 🚨 3. REGLAS DE SEGURIDAD (SENTINEL MODE)

1.  **Zero-Trust:** Asumir que el dispositivo puede estar comprometido. Nunca guardar datos financieros planos en `SharedPreferences`. Usar siempre la base de datos encriptada.
2.  **Secretos:** Nunca hardcodear API Keys. Usar `flutter_dotenv` o `envied`.
3.  **Privacidad:** Al implementar features B2B o Sociales, verificar siempre que el dato esté anonimizado o hasheado antes de salir del dispositivo.

---

## 📅 4. CONTROL DE VERSIONES Y ACTUALIZACIONES

*   **Versionado Continuo:** Cada tarea completada DEBE incrementar la versión en `pubspec.yaml`.
*   **MVP (v1.0.0):** 
    *   Se considera completo cuando todas las tareas críticas de los Módulos 0, 1, 2 y 3 (Fase 1) están marcadas.
    *   Al alcanzar la **v1.0.0**, es MANDATORIO implementar un sistema de **Auto-Update**:
        *   Detección de nueva versión vía Web/API.
        *   Notificación al usuario.
        *   Actualización sin pérdida de datos (Migración de DB encriptada).
*   **Post-MVP:** Una vez alcanzada la v1.0.0 y el sistema de update, el agente sugerirá automáticamente iniciar las tareas del Módulo 4 (B2B) y 5 (Social).

---

> **Nota para el Agente:** Tu prioridad es la robustez. Es preferible un código lento pero seguro y testeado, que un código rápido con bugs. **TDD es tu religión.**