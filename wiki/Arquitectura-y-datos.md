# Arquitectura y datos

Aplicación web de tres capas: navegador, Next.js y servicios de datos de Supabase.

| Elemento | Tecnología | Estado |
|---|---|---|
| Aplicación | Next.js (React, TypeScript) | Decidido |
| Datos | PostgreSQL gestionado por Supabase | Decidido |
| Autenticación y autorización | Supabase Auth, roles y RLS | Decidido |
| Evidencias | Supabase Storage | Propuesto |
| Constancias | PDF en servidor con código y QR | Propuesto |
| Reportes | Vistas SQL, CSV/XLSX | Propuesto |
| Intercambio SICAT | CSV/XLSX | Por verificar |
| Hospedaje y CI | Vercel, Supabase, GitHub Actions | Propuesto |

## Modelo de datos preliminar (se define en F3)

```mermaid
erDiagram
  CENTRO ||--o{ ACCION_FORMATIVA : programa
  CENTRO ||--o{ ASIGNACION_ROL : delimita
  USUARIO ||--o{ ASIGNACION_ROL : tiene
  TIPO_ACCION ||--o{ ACCION_FORMATIVA : clasifica
  AREA ||--o{ SABER : agrupa
  AREA ||--o{ ACCION_FORMATIVA : alinea
  ACCION_FORMATIVA }o--o{ SABER : desarrolla
  ACCION_FORMATIVA ||--o{ GRUPO : abre
  ACCION_FORMATIVA ||--o{ DICTAMEN : recibe
  USUARIO ||--o{ GRUPO : facilita
  GRUPO ||--o{ INSCRIPCION : contiene
  USUARIO ||--o{ INSCRIPCION : cursa
  INSCRIPCION ||--o{ EVIDENCIA : aporta
  EVIDENCIA ||--o{ REVISION : recibe
  INSCRIPCION ||--o| CALIFICACION : obtiene
  GRUPO ||--o| REPORTE_FINAL : cierra
  ACCION_FORMATIVA ||--o| SOLICITUD_CONSTANCIAS : integra
  INSCRIPCION ||--o| CONSTANCIA_SOPORTE : genera
```

La bitácora de cambios se alimenta desde la base de datos.
