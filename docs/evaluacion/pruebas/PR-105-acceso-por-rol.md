# Registro de pruebas · PR #105 · Acceso por rol y Centro (F3-03)

| Dato | Valor |
|---|---|
| Pull request | [#105](https://github.com/edelpinovs/PADES/pull/105) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 04:56 UTC) |
| Episodio | E2: formativa, artificial. Anticipa A2; no sustituye a la compuerta E4 |
| Entorno | GitHub Actions, base local de Supabase, `pg_prove` |
| Primera ejecución (`ee1eec8`) | [FAIL](https://github.com/edelpinovs/PADES/actions/runs/47269806159/job/144829357482): error en la consulta de la prueba CA-01, que incluía tablas de otros esquemas |
| Ejecución válida (`d87f364`) | [**PASS**: 5 archivos, 108 pruebas, 0 fallos](https://github.com/edelpinovs/PADES/actions/runs/47270009292/job/144830033380) |

Las seis migraciones se aplican desde cero.

## Casos A2 de la matriz

Los 25 casos (CA-01 a CA-25) de la [matriz de acceso](../../arquitectura/matriz-de-acceso.md) tienen al menos una prueba en [`04_acceso_por_rol`](../../../supabase/tests/04_acceso_por_rol.test.sql) y todos pasan. El mismo archivo comprueba además CP-RF04-04 (no enviar una acción ya iniciada), CP-RF05-03 (cupo), D9 (anulación) y D12 (validación por la CGAI).

Otros archivos: `02_restricciones` suma dos pruebas (H6 y D1) y `03_acceso_denegado` refleja que `anon` ya no tiene permiso de lectura.

## Lo que no está probado

Los 25 casos son una muestra, no la matriz completa.

- Funciones sin ninguna prueba: `adjuntar_planeacion`, `cancelar_accion` y `devolver_reporte`.
- Políticas de modificación y borrado de `grupo`, `accion_saber`, `inscripcion` y `asignacion_rol`.
- Qué personas ve cada responsable o instructor (D1), y la visibilidad de `dictamen`, `revision` y `solicitud_constancias`.
- Concurrencia en la inscripción y en el envío de reportes.
- El acceso a través de la API (PostgREST) y de la aplicación; solo se prueba en la base.
- Storage: aún no hay contenedores ni políticas.

## Operación

- Con las políticas activas nadie puede administrar nada hasta que exista **la primera persona CGAI**, que debe crearse con SQL o con la clave `service_role`.
- El registro público se desactivó en la configuración local; en el proyecto alojado se hace desde el panel.
- `ruta_archivo` y la ruta de la planeación las propone el cliente: las políticas de Storage deberán validarlas.

## Dictamen

Los casos de la matriz pasan sin accesos indebidos entre los ensayados. Antes de la compuerta E4 hay que completar las pruebas de la lista anterior.
