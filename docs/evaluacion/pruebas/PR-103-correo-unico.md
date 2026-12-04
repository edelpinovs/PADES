# Registro de pruebas · PR #103 · Correo único y pruebas del modelo

| Dato | Valor |
|---|---|
| Pull request | [#103](https://github.com/edelpinovs/PADES/pull/103) |
| Commit probado | `5ec6037` (mismo código y pruebas que la primera ejecución; solo añadió documentación) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 04:04 UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, PostgreSQL 17.12, `pg_prove` 3.36 |
| Ejecuciones | [primera](https://github.com/edelpinovs/PADES/actions/runs/47263465321/job/144808315485) y [sobre `5ec6037`](https://github.com/edelpinovs/PADES/actions/runs/47263670086/job/144808991361), ambas PASS |
| Resultado | **PASS**: 4 archivos, 38 pruebas, 0 fallos |

Continúa el [registro del #102](PR-102-modelo-de-datos.md). Las tres migraciones se aplican desde cero.

## Pruebas nuevas (25)

| Archivo | Qué comprueba | Pruebas | Caso |
|---|---|---|---|
| `02_restricciones` | correo repetido: igual, con otras mayúsculas y con espacios | 3 | CP-RF05-02 |
| | cupo 30; 31 sin justificación; 19 y 31 con ella; grupo sin facilitador | 4 | CP-RF02-01 a 03 |
| | seis criterios del dictamen; observada con y sin comentarios | 3 | CP-RF04-01, 03 |
| | cuatro roles; Centro según el rol; asignación repetida | 4 | CP-RF21-01 |
| | fechas, planeación, reporte validado y solicitud enviada | 4 | restricciones del esquema |
| | ruta de evidencia única; código de constancia `uuid` y único | 3 | CP-RF13-04 |
| `03_acceso_denegado` | `anon` y `authenticated` no leen `area` ni insertan en `centro` | 4 | transversal |

Las otras 13 pruebas son las del #102 y siguen pasando.

## Cambios de cobertura

| Caso | Antes | Ahora (solo base de datos) |
|---|---|---|
| CP-RF02-01 | parcial | cubierto |
| CP-RF02-02 | sin prueba | cubierto: sin facilitador se rechaza; «más de uno» no es posible porque hay una sola columna |
| CP-RF02-03 | parcial | justificación exigida y conservada; falta mostrarla en la interfaz |
| CP-RF05-02 | parcial | cubierto si la persona se identifica por su correo; ver H2 y H5 |
| CP-RF04-01 | sin prueba | parcial: solo se prueba que falte `transferencia`, uno de los seis criterios |
| CP-RF04-03 | sin prueba | comentarios exigidos; falta el regreso de la acción al responsable |
| CP-RF21-01 | sin prueba | cubierto |
| CP-RF13-04 | sin prueba | parcial: se prueba tipo `uuid` y unicidad, no que el valor por defecto sea aleatorio |

## Revisión de las pruebas

- Cada rechazo exige el código de error esperado (`23505`, `23514`, `23502`, `42501`), y los datos previos de cada caso dejan una sola restricción que lo explique. No se comprueba el nombre de la restricción.
- La lectura denegada es significativa porque `area` tiene 6 filas. La escritura denegada acepta tanto la falta de permiso como la política RLS: no distingue cuál actuó.
- No se probó `update` ni `delete` por rol.
- No hubo una ejecución en rojo: no se demostró que las pruebas de correo fallen sin la migración nueva.
- La CI usa la versión `latest` de Supabase CLI; para repetir la evidencia conviene fijarla.

## Observaciones nuevas

Deducidas por lectura; no se reprodujeron.

| ID | Observación | Consecuencia | Propuesta |
|---|---|---|---|
| H5 | `btrim` solo quita espacios | un correo con tabulador o salto de línea, posible al importar CSV, se admite como distinto | `check` que rechace cualquier espacio en blanco |
| H6 | El esquema permite inscribir al facilitador en su propio grupo (los datos de prueba lo hacen) | podría calificarse a sí mismo | decidir en E1 e impedirlo en F3-03 |

## Sigue pendiente

- Completar CP-RF04-01 (los otros cinco criterios) y CP-RF13-04 (valor por defecto).
- Casos sin implementar: CP-RF04-04, CP-RF05-03, CP-RF07-03 y CP-RF13-01.
- Control de acceso: la denegación se prueba en dos tablas como muestra; los casos permitidos y la matriz completa llegan con F3-03.
- H1 corregida para mayúsculas y espacios. H2 (misma acción en dos grupos) y H3 (redondeo de calificación) esperan E1; H4 (historial de calificaciones) conviene resolverla antes de S2.

## Dictamen

La corrección de H1 y las 38 pruebas pasan. Las brechas anteriores no bloquean la fusión; H5 es una mejora pequeña de la misma corrección.
