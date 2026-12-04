# Registro de pruebas · PR #107 · Acción cancelada, reemisión de constancias y rol instructor

| Dato | Valor |
|---|---|
| Pull request | [#107](https://github.com/edelpinovs/PADES/pull/107) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, PostgreSQL 17.12, `pg_prove` 3.36 |
| Antes de la corrección (`937052c`) | [**FAIL**: 15 de 144 fallan](https://github.com/edelpinovs/PADES/actions/runs/47275701134/job/144848800249) |
| Con la corrección (`33b8908`) | [**PASS**: 144 de 144](https://github.com/edelpinovs/PADES/actions/runs/47275956413/job/144849639480) |
| Sobre `501847a` (solo añadió documentación) | [**PASS**: 6 archivos, 144 pruebas](https://github.com/edelpinovs/PADES/actions/runs/47276185737/job/144850382089) |

Continúa el [registro del #106](PR-106-reporte-completo.md). La [primera ejecución en rojo](https://github.com/edelpinovs/PADES/actions/runs/47274196787/job/144843866115) (`cc24eb2`) falló en 14: la prueba de devolución compartía grupo con la de validación y no demostraba el defecto por sí sola. Se le dio un grupo propio.

## Decisiones

H9, H10 y H11 se decidieron el 3 de diciembre y quedan como D13 a D15 en la [matriz de acceso](../../arquitectura/matriz-de-acceso.md), preliminares hasta E1.

## Pruebas nuevas (25), en `05_cancelacion_reemision_y_rol`

| Observación | Qué comprueba | Fallaban sin la corrección |
|---|---|---|
| H9 | en una acción cancelada no se califica, no se cambia la calificación, no se envía, valida ni devuelve el reporte, no se integra ni envía la solicitud y no se emite constancia; lo emitido se conserva y la CGAI puede anularlo | 7 de 10 |
| H10 | una sola constancia vigente; tras anular se emite otra con distinto código y se conserva la anterior | 2 de 5 |
| H11 | sin el rol `instructor` no se ve el grupo, sus inscripciones ni participantes, no se califica, envía ni adjunta planeación; con el rol sí; quien figura como facilitador no dictamina esa acción | 6 de 10 |

Las comprobaciones que no fallaban cubren comportamiento que ya existía o el caso permitido.

## Corrección

La migración [`000700`](../../../supabase/migrations/20261204000700_cancelacion_reemision_y_rol.sql) agrega el requisito de rol, bloquea las transiciones de una acción cancelada y cambia la llave de `constancia_soporte` para admitir una sola constancia vigente por inscripción.

## Revisión de las pruebas

La hizo el mismo asistente que escribió la corrección: no es una revisión independiente.

- De las 15 fallas en rojo, una no demuestra por sí sola el defecto: «sin el rol no envía el reporte» ya se rechazaba por calificaciones pendientes (`23514`) y la prueba espera la falta de permiso (`42501`).
- «No dictamina esa acción, tenga o no el rol» solo se prueba sin el rol, y ya pasaba antes del cambio.
- Sin el rol no se prueba la visibilidad de la acción y del dictamen, ni la revisión de evidencias.
- Tras reemitir no se verifica en la consulta pública que el código anterior aparezca anulado y el nuevo vigente.
- Los rechazos exigen el código de error, no el mensaje.

## Observaciones nuevas

Deducidas por lectura de las políticas; no se reprodujeron.

| ID | Observación | Consecuencia | Propuesta |
|---|---|---|---|
| H12 | Con D15, quitar el rol `instructor` (o desactivar a la persona) deja el grupo sin quien califique o envíe el reporte, y el facilitador solo se puede cambiar con la acción en `borrador` u `observada` | en una acción aprobada el grupo queda detenido hasta devolver el rol; la otra salida es cancelar la acción | permitir que la CGAI o el responsable sustituyan al facilitador de una acción aprobada, o impedir quitar el rol con grupos abiertos (relacionado con D4) |
| H13 | Con D14, el responsable puede reemitir en cuanto la CGAI anula, si la persona sigue acreditada | una anulación que buscaba retirar la constancia, y no corregirla, se puede revertir sin la CGAI | distinguir anulación definitiva de anulación para reemitir |

## Sigue pendiente

- Una acción cancelada todavía admite evidencias, revisiones y el borrado de inscripciones sin evidencias ni calificación: D13 no los menciona.
- Todavía se puede asignar como facilitador a alguien sin el rol `instructor`; no tendrá acceso hasta recibirlo.
- La concurrencia entre cancelar y las demás operaciones no está probada.
- Los demás huecos de los registros del [#105](PR-105-acceso-por-rol.md) y del #106 que no se citan como corregidos.
- Las migraciones no se han aplicado al proyecto alojado.

## Dictamen

H9, H10 y H11 se reprodujeron y quedan resueltas en la base según D13 a D15. Las 144 pruebas pasan y no se encontraron desviaciones respecto de lo decidido. H12 y H13 son consecuencias de esas decisiones y requieren resolución; H12 conviene resolverla antes de usar el sistema con grupos reales.
