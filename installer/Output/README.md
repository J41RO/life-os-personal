# Installer Output

Esta carpeta contiene los instaladores generados temporalmente por Inno Setup.

## ⚠️ Importante

- **NO commitear archivos .exe** - Se generan automáticamente
- **Los .exe se mueven** a `releases/archive/v{VERSION}/` después del build
- Esta carpeta se limpia en cada nuevo release

## 📦 Proceso

1. Script ejecuta Inno Setup
2. Instalador se genera aquí: `LifeOSPersonal_Setup_v{VERSION}.exe`
3. Script lo mueve a `releases/archive/v{VERSION}/`
4. Esta carpeta queda vacía (excepto este README)

---

**Última actualización:** 2026-01-28
