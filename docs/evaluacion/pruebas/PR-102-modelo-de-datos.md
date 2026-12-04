# Registro de pruebas · PR #102 · Modelo de datos y catálogos

| Dato | Valor |
|---|---|
| Pull request | [#102](https://github.com/edelpinovs/PADES/pull/102) · F3-01 (#65) |
| Commit probado | `120f190` |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 03:40 UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, base local de Supabase (PostgreSQL 17.12), `pg_prove` 3.36 |
| Ejecución | [Migraciones y políticas RLS](https://github.com/edelpinovs/PADES/actions/runs/47260808996/job/144799500418) |
| Resultado | **PASS**: 2 archivos, 13 pruebas, 0 fallos |

Las dos migraciones se aplicaron desde cero sin errores. No hay `supabase/seed.sql`; las pruebas crean sus datos simulados y los revierten.

## Pruebas ejecutadas

| # | Archivo | Prueba | Esperado | Caso |
|---|---|---|---|---|
| 1 | `00_rls_activada` | Todas las tablas de `public` tienen RLS activada | ninguna sin RLS | transversal |
| 2 | `01_modelo_y_catalogos` | Número de áreas | 6 | CP-RF20-01 |
| 3 | | Número de saberes | 25 | CP-RF20-01 |
| 4 | | Número de tipos de acción | 5 | CP-RF20-01 |
| 5 | | Saberes por área | 4, 3, 5, 3, 6, 4 | CP-RF20-01 |
| 6 | | Acción de 19 horas | rechazada | CP-RF02-01 |
| 7 | | Acción de 20 horas | aceptada | CP-RF02-01 |
| 8 | | Cupo 19 sin justificación | rechazado | CP-RF02-01, 03 |
| 9 | | Cupo 31 con justificación en blanco | rechazado | CP-RF02-01, 03 |
| 10 | | Cupo 20 | aceptado | CP-RF02-01 |
| 11 | | Inscripción repetida en el mismo grupo | rechazada | CP-RF05-02 |
| 12 | | Calificación 79 | no acredita | CP-RF07-01 |
| 13 | | Calificación 80 | acredita | CP-RF07-01 |

## Cobertura por caso de prueba

Cubre solo la capa de base de datos. Ningún requisito queda cerrado con este PR: falta la interfaz y el control de acceso.

| Caso | Estado | Qué falta |
|---|---|---|
| CP-RF20-01 | Cubierto | cotejar el texto de los saberes con las reglas |
| CP-RF07-01 | Cubierto | |
| CP-RF02-01 | Parcial | cupo 30 aceptado (límite superior) |
| CP-RF02-02 | Sin prueba | grupo sin facilitador; el esquema lo impide con `not null` y columna única |
| CP-RF02-03 | Parcial | cupo fuera de rango **con** justificación aceptado y conservado |
| CP-RF05-02 | Parcial | persona repetida (`usuario.correo` único) |
| CP-RF05-03 | No implementado | cupo al inscribir; requiere función o disparador |
| CP-RF07-03 | No implementado | historial de cambios de calificación |
| CP-RF13-01 | No implementado | constancia solo para acreditados |
| CP-RF13-04 | Sin prueba | código `uuid` aleatorio y único |
| CP-RF04-01, 03 | Sin prueba | seis criterios; observada exige comentarios |
| CP-RF21-01 | Sin prueba | cuatro roles |

Tampoco tienen prueba estas restricciones del esquema: Centro según el rol en `asignacion_rol`, `fecha_fin >= fecha_inicio`, planeación (ruta y fecha juntas), coherencia de reporte validado y de solicitud enviada, y ruta única de evidencia.

## Control de acceso

La prueba 1 revisa el catálogo, no el comportamiento: **no hay casos permitidos ni denegados por rol**. Con RLS activada y sin políticas se espera que la API no devuelva filas, pero ninguna prueba lo verifica con los roles `anon` o `authenticated`. Llega con F3-03.

## Observaciones de la revisión

Obtenidas leyendo el esquema; no se reprodujeron en una base de datos.

| ID | Observación | Consecuencia | Propuesta |
|---|---|---|---|
| H1 | `usuario.correo` es único distinguiendo mayúsculas | la misma persona puede existir dos veces (CP-RF05-02) | índice único sobre `lower(correo)` |
| H2 | La unicidad de inscripción es por grupo | un docente puede inscribirse en dos grupos de la misma acción y obtener dos constancias | confirmar la regla en E1; si no se permite, restringir por acción |
| H3 | `calificacion.valor` es `numeric(5,2)` | un valor de 79.995 se redondea a 80.00 y acredita | definir en E1 los decimales admitidos |
| H4 | `calificacion` guarda solo la última captura | un cambio de nota pierde el valor anterior (CP-RF07-03) | tabla de historial o bitácora (RF22) antes de S2 |

## Otras comprobaciones del PR

| Comprobación | Resultado | Alcance real |
|---|---|---|
| Backlog como código | aprobada | simulación del backlog y páginas generadas |
| Aplicación | aprobada | no ejecuta pruebas: aún no existe `package.json` |
| Vercel | aprobada | despliegue de la página estática |

## Dictamen

Los dos criterios de F3-01 (catálogos completos y primera migración) se cumplen con la evidencia anterior. Las brechas corresponden a requisitos de S1–S4 y a F3-03; H1 conviene corregirla antes de cargar usuarios.
