# Arquitectura (borrador previo a F3)

## C4 · Contexto

```mermaid
flowchart LR
  D[Docente] --> S((Sistema PADES))
  I[Instructor] --> S
  R[Responsable PADES] --> S
  C[CGAI] --> S
  V[Tercero que verifica] -->|código o QR| S
  S -.->|archivo, por verificar| K[(SICAT)]
```

## C4 · Contenedores

```mermaid
flowchart TB
  B[Navegador] --> N[Aplicación Next.js]
  N --> A[Supabase Auth]
  N --> P[(PostgreSQL con RLS)]
  N --> F[Supabase Storage]
```

Ver el [modelo de datos](modelo-de-datos.md), la [matriz de acceso](matriz-de-acceso.md) y el resumen en la [wiki](../../wiki/Arquitectura-y-datos.md).
