# 🔄 Life OS: Ciclo de Vida de Misión y Pipeline de Despliegue

Este documento define el flujo obligatorio para cualquier cambio en el ecosistema Life OS, asegurando que la versión final sea estable, segura y auto-actualizable.

## 🗺️ Mapa de Flujo de Operaciones

```mermaid
graph TD
    %% Fase de Concepción
    S[Project Strategist] -->|Genera Orden de Misión| C[Mission Commander]
    
    %% Fase de Ejecución
    C -->|Implementación & Fixes| C
    C -->|Misión Cumplida| H[Mission Chronicler]

    %% Fase de Validación y Documentación
    H -->|Actualiza Roadmap & Bitácora| QA[Quality Guardian / Validator]
    QA -->|Tests Unitarios & UI Passed| SEC[Security Auditor]
    SEC -->|Auditoría DIP & Secretos OK| G[Git Master]

    %% Fase de Release y Despliegue
    G -->|Commit Semántico & Tag| RM[Release Manager]
    RM -->|Genera Binarios & Instalador| DEP[Deployment Engine]
    DEP -->|Sube a Distribución/Nube| PROD[Producción]

    %% Ciclo de Update en Cliente
    PROD -->|Detecta Versión Nueva| APP[App Local del Usuario]
    APP -->|Prompt de Update| USER[Usuario Final]
```

## 🎭 Roles y Responsabilidades en el Pipeline

### 1. 🧠 Project Strategist (El Arquitecto)
*   **Input:** Roadmap General y Necesidades del Usuario.
*   **Acción:** Decide qué se construye y por qué. Genera la **Misión** en `MISSION_CONTROL.md`.

### 2. ⚔️ Mission Commander (El Ejecutor)
*   **Input:** Orden de Misión.
*   **Acción:** Escribe el código, resuelve el problema técnico. Solo se detiene cuando la feature funciona.

### 3. 📜 Mission Chronicler (El Historiador)
*   **Acción:** Deja constancia legal y técnica. Actualiza el `ROADMAP-LIFE OS FINANCE.md` y limpia la bitácora de guerra.
*   **Output:** `walkthrough.md`.

### 4. 🛡️ Security Auditor & Quality Guardian (Los Filtros)
*   **Acción:** No dejan pasar nada que no tenga tests o que tenga vulnerabilidades.
*   **Regla:** Si un test falla, la misión vuelve al Commander.

### 5. 📦 Release Manager & Deployment (La Fábrica)
*   **Acción:** Empaqueta la App (v1.0.X).
*   **Mecánica de Update:** Actualiza el archivo de manifiesto (`version.json`) en el servidor/nube.
*   **Output:** Instalador `.exe` firmado y listo.

## 🚀 El Mecanismo de Auto-Update
Para que tu máquina detecte el despliegue de inmediato:
1.  **Release Manager** genera un hash de la versión y lo sube a un punto de control (Google Drive o API).
2.  **La App Local** al iniciar, consulta ese hash.
3.  Si es mayor al actual, el `UpdateBloc` activa el diálogo de descarga que vimos en el código.
4.  Se descarga el nuevo instalador silenciosamente y se aplica el parche.
