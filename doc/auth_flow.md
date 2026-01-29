# Flujo de Autenticación & Seguridad

**Estado**: ✅ Implementado (Founder Edition)

## Diagrama de Flujo (Mermaid)

```mermaid
graph TD
    A[Inicio App / Splash] --> B{¿Hay Usuario Local?}
    B -- No --> C[Login Screen]
    B -- Sí --> D{¿Tiene birthDate?}
    
    D -- No --> E[Onboarding Screen]
    D -- Sí --> F[Lock Screen - PIN]
    
    C --> G[Google Auth + Founder Check]
    G --> D
    
    E --> H[Create PIN & Onboarding Info]
    H --> I[Welcome Screen]
    I --> F
    
    F -- PIN Correcto --> J[Home Screen]
    
    J -- Inactividad 5 min --> F
```

## Estados de Autenticación (AuthBloc)

1.  **AuthInitial**: Estado inicial.
2.  **AuthLoading**: Procesando peticiones.
3.  **AuthOnboardingRequired**: Usuario autenticado con Google pero falta completar perfil (PIN/Fecha).
4.  **AuthOnboardingSuccess**: Perfil completado con éxito, transiciona a Bienvenida.
5.  **AuthLocked**: App bloqueada, requiere PIN para acceso al Home.
6.  **Authenticated**: Acceso total habilitado (incluye reset de timer de inactividad).
7.  **Unauthenticated**: Sin sesión activa.

## Seguridad & Hardening

### Auto-Lock
- La App escucha interacciones táctiles en `main.dart`.
- Reinicia un `Timer` en el `AuthBloc` con cada interacción.
- Si expira (5 min), transiciona a `AuthLocked`.

### Persistencia del PIN
- El PIN se almacena en `FlutterSecureStorage` con la llave `user_pin_{userId}`.
- El tiempo de inactividad se guarda en `SharedPreferences`.
