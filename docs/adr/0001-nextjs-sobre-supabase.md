# ADR-0001 · Next.js sobre Supabase

- Estado: aceptada
- Fecha: 2026-09 (decisión del segundo semestre)

## Contexto

Desarrollo unipersonal, plazo acotado, acceso por rol y por Centro Universitario, y experiencia previa en JavaScript y TypeScript.

## Alternativas

- Django REST Framework con cliente separado (propuesta inicial).
- Next.js (React, TypeScript) con Supabase.

## Decisión

Next.js sobre Supabase: PostgreSQL gestionado, autenticación y seguridad a nivel de fila (RLS).

## Consecuencias

- El control de acceso se evalúa en la base de datos y se prueba con casos permitidos y denegados (A2).
- Dependencia de un proveedor en la nube; se mitiga usando PostgreSQL estándar y migraciones versionadas.
