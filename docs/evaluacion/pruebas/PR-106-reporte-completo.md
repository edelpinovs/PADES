# Registro de pruebas · PR #106 · Inscripción y validación con el reporte completo (H8)

| Dato | Valor |
|---|---|
| Pull request | [#106](https://github.com/edelpinovs/PADES/pull/106) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 05:08 a 05:11 UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, base local de Supabase, `pg_prove` |
| Antes de la corrección (`953842f`) | [**FAIL**: 3 de 112 fallan](https://github.com/edelpinovs/PADES/actions/runs/47271646630/job/144835418389) |
| Con la corrección (`9a85b8d`) | [**PASS**: 112 de 112](https://github.com/edelpinovs/PADES/actions/runs/47271861683/job/144836116727) |

Continúa el [registro del #105](PR-105-acceso-por-rol.md). La [ejecución previa](https://github.com/edelpinovs/PADES/actions/runs/47271443110/job/144834750921) (`6159413`) no cuenta: la preparación de datos de la prueba nueva no restauraba el rol y el archivo se detuvo.

## Pruebas nuevas (4), en `04_acceso_por_rol`

| Prueba | Sin la corrección | Con la corrección |
|---|---|---|
| No se valida un reporte con calificaciones pendientes | **se aceptaba** | rechazado (`23514`) |
| No se inscribe con el reporte enviado | **se aceptaba** | rechazado (`23514`) |
| No se inscribe con el reporte validado | **se aceptaba** | rechazado (`23514`) |
| Con el reporte devuelto sí se inscribe | permitido | permitido |

Cada caso usa su propio grupo. Los reportes se preparan directamente en la tabla para aislar cada regla.

## Corrección

La migración [`000600`](../../../supabase/migrations/20261204000600_reporte_completo.sql) redefine `inscribir`, que ahora exige un reporte sin enviar ni validar, y `validar_reporte`, que bloquea el grupo y repite la comprobación de calificaciones pendientes.

## Sigue pendiente

- H9 (acción cancelada), H10 (reemisión tras anular) y H11 (rol `instructor`) requieren decisión; no tienen prueba.
- La concurrencia entre inscribir, enviar y validar no está probada.
- Los demás huecos del [registro del #105](PR-105-acceso-por-rol.md).
- La migración no se ha aplicado al proyecto alojado. Si allí hubiera un reporte validado con calificaciones pendientes, esta corrección no lo cambia.

## Dictamen

H8 se reprodujo y queda corregida en la base. Las 112 pruebas pasan.
