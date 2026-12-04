# ADR-0004 · Autenticación con correo institucional y expiración por inactividad

- Estado: propuesta (pendiente de que el tesista la acepte; preliminar hasta E1)
- Fecha: 2026-12-04

## Contexto

RNF02 pide inicio de sesión con correo institucional y sesiones que expiren por inactividad. Las cuentas se crean sin registro público (D2). La [matriz de acceso](../arquitectura/matriz-de-acceso.md) decide qué ve cada persona mediante RLS.

## Alternativas

- Correo y contraseña con Supabase Auth.
- Enlace de acceso por correo o proveedor institucional: requieren configurar envío de correo o un convenio, que hoy no existen.
- Expiración con `inactivity_timeout` de Supabase: depende del plan del proyecto alojado; no se comprobó.

## Decisión

- Correo y contraseña. Solo se admiten direcciones de `udg.mx` y sus subdominios.
- La sesión expira tras **30 minutos** sin solicitudes a rutas privadas. [`src/proxy.ts`](../../src/proxy.ts) lo comprueba, cierra la sesión y borra sus cookies.
- Cada página privada comprueba además la sesión por su cuenta, y los datos siguen protegidos por RLS.

## Consecuencias

- La expiración la aplica la aplicación. Quien llame directamente a la API de Supabase con sus propias credenciales no queda sujeto a ella, y la marca de actividad es una cookie sin firma que su dueño puede alterar. Si se exige una garantía del servidor, habrá que configurar la expiración en Supabase.
- La restricción de dominio se aplica en la pantalla de ingreso, no en la base de datos.
- Una pantalla abierta sigue visible hasta la siguiente solicitud.
- Quedan fuera la recuperación y el cambio de contraseña y el alta de cuentas.
- Cada ruta privada nueva debe agregarse al `matcher` de `proxy.ts`.
- Una acción de servidor enviada sin sesión vigente no se redirige en `proxy.ts`: se ejecuta sin las cookies de sesión. Toda acción privada debe comprobar la sesión y redirigir a `/ingresar`; sin sesión, RLS no entrega datos. En ese caso no se muestra el aviso de cierre por inactividad.
