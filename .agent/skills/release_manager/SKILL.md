---
name: release_manager
description: Especialista en la gestión del ciclo de vida de lanzamientos (Release Lifecycle), versionado semántico (SemVer) y auditoría de cambios.
---

# 🚀 Skill: Release Manager

Este skill dota al agente de la capacidad de orquestar el proceso de salida a producción, asegurando que cada versión de la aplicación sea estable, esté documentada y siga los estándares de la industria.

## 🛠️ Capacidades Core

### 1. 🔍 Auditoría de Cambios (Change Auditor)
- Analiza las diferencias en el sistema de archivos o logs de Git desde la última versión.
- Clasifica los cambios en: `Features` (Nuevas funcionalidades), `Fixes` (Correcciones), `Performance` (Optimizaciones) y `Docs` (Documentación).

### 2. 📝 Generador de Changelog Automático
- Genera un resumen profesional del contenido de la nueva versión.
- Formatea el `CHANGELOG.md` siguiendo el estándar [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

### 3. 🔢 Versionado Inteligente (SemVer)
- Calcula automáticamente si el siguiente salto debe ser:
    - **MAJOR**: Cambios disruptivos o arquitecturales.
    - **MINOR**: Nuevas funcionalidades que no rompen compatibilidad.
    - **PATCH**: Corrección de errores y mejoras menores.
- Actualiza automáticamente el campo `version` en `pubspec.yaml`.

### 4. 🏁 Quality Gate de Lanzamiento
- Asegura que la app pase `flutter analyze` y `flutter test` al 100% antes de permitir el incremento de versión.
- Verifica que el número de build incremente para evitar conflictos en tiendas (Play Store/App Store).

### 5. 🗺️ Sincronización Estratégica
- Alinea el Roadmap Maestro marcando las tareas como lanzadas.
- Actualiza la versión en scripts de instalación externos (ej. Inno Setup para Windows).

### 6. 🌐 Sincronización Global (Ecosistema)
- **GitHub Automation**: Ejecuta `git add`, `commit`, `tag` y `push` automáticamente para mantener el repositorio al día.
- **Web Sync**: Actualiza automáticamente el archivo `src/data/apps-config.ts` en el proyecto `mestocker-web` para reflejar la nueva versión y los links de descarga.
- **Metadata Deploy**: Genera `assets/version_info.json` para que la app informe al usuario sobre la nueva versión en tiempo real.

### 7. 📦 Packaging & Build
- **Compilación Automática**: Ejecuta `flutter build windows --release`.
- **Compresión**: Genera un archivo `.zip` listo para distribuir en la carpeta `releases/`.
- **Release Link**: Genera un enlace directo para crear el Release en GitHub con el changelog pre-cargado.

## 🚀 Cómo usar este Skill

Cuando el usuario pida "hacer el release global" o "lanzar versión", el agente debe:
1.  **Auditoría**: Comparar cambios locales.
2.  **Ejecución**: Correr `auto_release.ps1` especificando el tipo de salto (major/minor/patch).
3.  **Cross-Project Update**: El script saltará al workspace de la web para actualizarla.
4.  **Build & Package**: El script compilará la app y generará el zip.
5.  **Entregables**: El agente debe entregar al usuario:
    - La ruta del archivo `.zip` generado.
    - El enlace para crear el Release en GitHub.

## 💡 Sugerencias de Expansión
- **Generación de Release Notes para RRSS**: Crear un post corto para LinkedIn o Twitter anunciando las novedades.
- **Hardware Binding Awareness**: Si el cambio afecta a la licencia o al hardware ID (Sentinel), alertar sobre la necesidad de re-activación.
- **Visual Evidence**: Adjuntar capturas de pantalla de las carpetas de `walkthrough` a las notas de lanzamiento.
