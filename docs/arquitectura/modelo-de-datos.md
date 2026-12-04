# Modelo de datos (F3-01)

Preliminar hasta la validación E1. La fuente de verdad son las migraciones de [`supabase/migrations`](../../supabase/migrations).

```mermaid
erDiagram
  centro ||--o{ accion_formativa : programa
  centro |o--o{ asignacion_rol : delimita
  usuario ||--o{ asignacion_rol : tiene
  tipo_accion ||--o{ accion_formativa : clasifica
  area ||--o{ saber : agrupa
  area ||--o{ accion_formativa : alinea
  accion_formativa ||--o{ accion_saber : desarrolla
  saber ||--o{ accion_saber : "se desarrolla en"
  accion_formativa ||--o{ grupo : abre
  accion_formativa ||--o{ dictamen : recibe
  usuario ||--o{ grupo : facilita
  grupo ||--o{ inscripcion : contiene
  usuario ||--o{ inscripcion : cursa
  inscripcion ||--o{ evidencia : aporta
  evidencia ||--o{ revision : recibe
  inscripcion ||--o| calificacion : obtiene
  grupo ||--o| reporte_final : cierra
  accion_formativa ||--o| solicitud_constancias : integra
  inscripcion ||--o| constancia_soporte : genera
```

## Catálogos

| Catálogo | Filas | Fuente |
|---|---|---|
| `area` | 6 | [Reglas de operación, La Gaceta, 11-02-2026](https://cgai.udg.mx/sites/default/files/adjuntos/pades-gaceta.pdf) |
| `saber` | 25 (4, 3, 5, 3, 6 y 4 por área) | La misma; transcritos de un PDF escaneado, por cotejar |
| `tipo_accion` | 5 | [Modelo Institucional para el Desarrollo Profesional Docente, CGAI](https://cgai.udg.mx/sites/default/files/2026-07/modelo_desarrollo_profesional_docente_udg-cgai.pdf) |
| `centro` | 0 | Se carga con RF20 |

## Reglas que cumple el esquema

| Regla | Mecanismo |
|---|---|
| Mínimo 20 horas (RF02) | `check` en `accion_formativa.horas` |
| Cupo de 20 a 30, o justificación (RF02) | `check` en `grupo` |
| Un facilitador por grupo (RF02) | `grupo.facilitador_id` obligatorio |
| Una persona por correo, sin distinguir mayúsculas ni espacios en los extremos (RF05) | índice único sobre `lower(btrim(correo))` |
| Correo sin espacios en blanco (RF05) | `check` en `usuario.correo` |
| Sin inscripciones duplicadas (RF05) | `unique (grupo_id, docente_id)` |
| Acredita con 80 o más (RF07) | columna generada `calificacion.acreditado` |
| Dictamen observado con comentarios (RF04) | `check` en `dictamen` |
| Código de constancia no adivinable (RF13) | `uuid` aleatorio |

## Pendiente

- Políticas RLS por rol y Centro (F3-03). Hoy todas las tablas tienen RLS activada y ninguna política.
- Reglas que requieren funciones o disparadores: cupo máximo al inscribir (RF05), constancia solo para acreditados (RF13), bloqueo del reporte validado (RF09) y bitácora (RF22).
- Por confirmar en E1: las reglas permiten, con justificación, más de un facilitador; RF02 exige exactamente uno y el esquema sigue a RF02.
- Por confirmar en E1: el mínimo de 20 horas corresponde a la Modalidad A. El modelo de la CGAI admite acciones breves acumulables, que el esquema no representa.
