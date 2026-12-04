# Registro de pruebas · PR #104 · Correo sin espacios en blanco y pruebas completadas

| Dato | Valor |
|---|---|
| Pull request | [#104](https://github.com/edelpinovs/PADES/pull/104) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 04:29 a 04:31 UTC) |
| Episodio | E2: formativa, artificial |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, PostgreSQL 17.12, `pg_prove` 3.36 |
| Antes de la corrección (`309b9ad`) | [**FAIL**: 4 de 48 fallan](https://github.com/edelpinovs/PADES/actions/runs/47266856075/job/144819494913) |
| Con la corrección (`411a4cf`) | [**PASS**: 48 de 48](https://github.com/edelpinovs/PADES/actions/runs/47267040566/job/144820119064) |
| Sobre `9bf5b7b` (solo añadió documentación) | [**PASS**: 4 archivos, 48 pruebas](https://github.com/edelpinovs/PADES/actions/runs/47267278648/job/144820890026) |

Continúa el [registro del #103](PR-103-correo-unico.md). La base se crea desde cero con las migraciones del repositorio.

## Ejecución en rojo

| Prueba de correo | Resultado sin la corrección |
|---|---|
| Espacios en los extremos | se rechazaba como duplicado (`23505`), no por formato |
| Tabulador al final | **se aceptaba**: H5 reproducida |
| Salto de línea | falló por la fila que dejó la prueba del tabulador; no demuestra por sí sola el defecto |
| Espacio de no separación | igual que la anterior |

## Cambios en las pruebas (de 38 a 48)

| Cambio | Pruebas | Caso |
|---|---|---|
| Correo con tabulador, salto de línea y espacio de no separación | +3 | CP-RF05-02 |
| Correo con espacios en los extremos: ahora se rechaza por formato | modificada | CP-RF05-02 |
| Cada uno de los seis criterios del dictamen es obligatorio | +5 | CP-RF04-01 |
| El código de constancia se genera con `gen_random_uuid()`; dos códigos distintos y de versión 4 | +2 | CP-RF13-04 |

## Cobertura (solo base de datos)

| Caso | Antes | Ahora |
|---|---|---|
| CP-RF05-02 | cubierto si la persona se identifica por su correo, con H5 abierta | H5 corregida para espacio, tabulador, salto de línea y espacio de no separación; ver H7 |
| CP-RF04-01 | parcial | cubierto |
| CP-RF13-04 | parcial | cubierto el valor generado; el esquema aún permite insertar un código elegido a mano, que F3-03 debe impedir |

## Revisión de las pruebas

- Las cuatro fallas de la ejecución en rojo son las pruebas 3 a 6 de `02_restricciones`; los otros tres archivos pasan.
- Cada prueba de los criterios del dictamen omite una sola columna y exige `23502`.
- Las pruebas de correo exigen `23514`, pero no el nombre de la restricción.
- La prueba de salto de línea y la de espacio de no separación reutilizan el `id` de la del tabulador. En verde son válidas; en rojo, la falla de la primera arrastra a las otras (`usuario_pkey`). Con un `id` distinto por prueba, cada una demostraría el defecto por separado.
- La prueba del valor por defecto (`col_default_is`) es la que sostiene CP-RF13-04; la de dos códigos distintos de versión 4 es una comprobación de muestra.
- La migración agrega un `check` que valida las filas existentes: fallaría si la base alojada ya tuviera un correo con espacios. No se ha aplicado ahí.

## Observaciones nuevas

Deducida por lectura; no se reprodujo.

| ID | Observación | Consecuencia | Propuesta |
|---|---|---|---|
| H7 | La restricción enumera `[[:space:]]`, U+00A0, U+200B y U+FEFF. Otros caracteres invisibles, como U+2007, U+202F o U+2060, podrían quedar fuera (`[[:space:]]` depende de la configuración regional) | el mismo correo podría admitirse como persona distinta | probarlos; o admitir solo los caracteres válidos de un correo, tras decidir si habrá direcciones con acentos o `ñ` |

## Sigue pendiente

- Casos sin implementar: CP-RF04-04, CP-RF05-03, CP-RF07-03 y CP-RF13-01.
- Control de acceso: políticas y casos permitidos con F3-03.
- H2, H3 y H6 esperan E1; H4 (historial de calificaciones) conviene resolverla antes de S2.
- El carácter de ancho cero y la marca de orden de bytes están en la restricción, pero no tienen prueba propia.
- La importación de listas (RF05) deberá limpiar los espacios antes de insertar.
- La CI sigue usando la versión `latest` de Supabase CLI.

## Dictamen

La corrección de H5 y las 48 pruebas pasan. No se encontraron defectos que bloqueen la fusión. H7 queda por comprobar.
