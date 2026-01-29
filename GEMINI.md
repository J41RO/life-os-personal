# 🧠 Protocolo GEMINI

Este archivo contiene reglas generales y mandatorias que **Gemini (Antigravity)** debe seguir sin excepción en este proyecto.

## 🛡️ Reglas de Calidad (Quality Gate)

### 1. Verificación Previa a Nueva Tarea
**SIEMPRE**, antes de marcar una tarea como "Completada" y proceder a la siguiente (especialmente antes de cambiar de contexto o crear nueva feature):
1.  Ejecutar `flutter test`.
2.  Ejecutar `flutter analyze`.
3.  **CORREGIR INMEDIATAMENTE** cualquier error o warning (linter issues) que aparezca.
    - No se permite deuda técnica "para después".
    - El código debe quedar limpio (0 issues) y verde (Tests Passed).

## 🧩 Reglas de Desarrollo

### 2. Documentación Continua
- Mantener `doc/` actualizado.
- `CURRENT_TASK.md` debe reflejar la realidad en tiempo real.

### 3. TDD (Test Driven Development)
- Escribir el test (`Red`) antes de la implementación.
- Implementar lo mínimo para pasar (`Green`).
- Refactorizar con seguridad.
