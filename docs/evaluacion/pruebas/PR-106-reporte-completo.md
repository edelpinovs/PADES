# Registro de pruebas · PR #106 · Inscripción y validación con el reporte completo (H8)

| Dato | Valor |
|---|---|
| Pull request | [#106](https://github.com/edelpinovs/PADES/pull/106) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 05:08 a 05:17 UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, PostgreSQL 17.12, `pg_prove` 3.36 |
| Antes de la corrección (`953842f`) | [**FAIL**: 3 de 112 fallan](https://github.com/edelpinovs/PADES/actions/runs/47271646630/job/144835418389) |
| Con la corrección (`9a85b8d`) | [**PASS**: 112 de 112](https://github.com/edelpinovs/PADES/actions/runs/47271861683/job/144836116727) |
| Sobre `3592454` (solo añadió documentación) | [**PASS**: 5 archivos, 112 pruebas](https://github.com/edelpinovs/PADES/actions/runs/47272111431/job/144836938127) |
| Con la prueba de devolución (`c5e1f05`) | [**PASS**: 119 de 119](https://github.com/edelpinovs/PADES/actions/runs/47272640976/job/144838700314) |

Continúa el [registro del #105](PR-105-acceso-por-rol.md). La [ejecución previa](https://github.com/edelpinovs/PADES/actions/runs/47271443110/job/144834750921) (`6159413`) no cuenta: la preparación de datos de la prueba nueva no restauraba el rol y el archivo se detuvo.

## Pruebas nuevas (4), en `04_acceso_por_rol`

| Prueba | Sin la corrección | Con la corrección |
|---|---|---|
| No se valida un reporte con calificaciones pendientes | **se aceptaba** | rechazado (`23514`) |
| No se inscribe con el reporte enviado | **se aceptaba** | rechazado (`23514`) |
| No se inscribe con el reporte validado | **se aceptaba** | rechazado (`23514`) |
| Con el reporte devuelto sí se inscribe | permitido | permitido |

Cada caso usa su propio grupo. Los reportes se preparan directamente en la tabla para aislar cada regla.

## Devolución y reenvío (7 pruebas, agregadas tras la revisión)

Sobre el reporte enviado con una calificación pendiente: quien lo envió no puede devolverlo (`42501`); devolver sin observaciones se rechaza (`23514`); el responsable lo devuelve y quedan estado y observaciones; quien facilita captura la calificación pendiente y reenvía; el responsable valida.

Pasan desde su primera ejecución: comprueban un comportamiento que ya existía, sin ejecución en rojo.

## Corrección

La migración [`000600`](../../../supabase/migrations/20261204000600_reporte_completo.sql) redefine `inscribir`, que ahora exige un reporte sin enviar ni validar, y `validar_reporte`, que bloquea el grupo y repite la comprobación de calificaciones pendientes.

## Revisión de las pruebas

La hizo el mismo asistente que escribió la corrección: no es una revisión independiente.

- En la ejecución en rojo fallan solo las pruebas 59 a 61 de `04_acceso_por_rol`, las tres sin excepción.
- Respecto de `000500`, las dos funciones solo agregan las comprobaciones descritas y el bloqueo del grupo.
- Por lectura de los permisos, `inscribir` es la única vía de una sesión `authenticated` para crear inscripciones y `validar_reporte` la única para validar. `service_role` las puede omitir.
- Los rechazos exigen `23514`, no el mensaje. Cada caso se aisló en su grupo y la ejecución en rojo muestra que nada más lo rechazaba.
- La revisión señaló que faltaba probar la devolución y el reenvío; se agregó después (ver arriba).
- No se prueba la inscripción con un reporte en `borrador`.

## Sigue pendiente

- H9 (acción cancelada), H10 (reemisión tras anular) y H11 (rol `instructor`) requieren decisión; no tienen prueba.
- La concurrencia entre inscribir, enviar y validar no está probada.
- Los demás huecos del [registro del #105](PR-105-acceso-por-rol.md).
- La migración no se ha aplicado al proyecto alojado. Si allí hubiera un reporte validado con calificaciones pendientes, esta corrección no lo cambia.

## Dictamen

H8 se reprodujo y queda corregida en la base. Las 119 pruebas pasan, incluida la devolución y el reenvío, y no se encontraron defectos que bloqueen la fusión.
