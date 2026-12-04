# Registro de pruebas · PR #103 · Correo único y pruebas del modelo

| Dato | Valor |
|---|---|
| Pull request | [#103](https://github.com/edelpinovs/PADES/pull/103) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 04:02 UTC) |
| Episodio | E2: formativa, artificial |
| Ejecución | [Migraciones y políticas RLS](https://github.com/edelpinovs/PADES/actions/runs/47263465321/job/144808315485) |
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

## Cambios de cobertura

| Caso | Antes | Ahora (solo base de datos) |
|---|---|---|
| CP-RF02-01, 02 | parcial / sin prueba | cubiertos |
| CP-RF02-03 | parcial | justificación exigida y conservada; falta mostrarla en la interfaz |
| CP-RF05-02 | parcial | cubierto |
| CP-RF04-01 | sin prueba | cubierto |
| CP-RF04-03 | sin prueba | comentarios exigidos; falta el regreso de la acción al responsable |
| CP-RF21-01 | sin prueba | cubierto |
| CP-RF13-04 | sin prueba | cubierto |

## Sigue pendiente

- Casos sin implementar: CP-RF04-04, CP-RF05-03, CP-RF07-03 y CP-RF13-01.
- Control de acceso: la denegación se prueba en dos tablas como muestra; los casos permitidos y la matriz completa llegan con F3-03.
- H1 corregida. H2 (misma acción en dos grupos) y H3 (redondeo de calificación) esperan E1; H4 (historial de calificaciones) conviene resolverla antes de S2.
