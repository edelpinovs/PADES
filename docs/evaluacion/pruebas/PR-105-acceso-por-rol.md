# Registro de pruebas · PR #105 · Acceso por rol y Centro (F3-03)

| Dato | Valor |
|---|---|
| Pull request | [#105](https://github.com/edelpinovs/PADES/pull/105) |
| Fecha | 3 de diciembre de 2026 (4 de diciembre, 04:56 UTC) |
| Episodio | E2: formativa, artificial. Anticipa A2; no sustituye a la compuerta E4 |
| Entorno | GitHub Actions, Supabase CLI 3.5.0, base local de Supabase, `pg_prove` |
| Primera ejecución (`ee1eec8`) | [FAIL](https://github.com/edelpinovs/PADES/actions/runs/47269806159/job/144829357482): error en la consulta de la prueba CA-01, que incluía tablas de otros esquemas |
| Ejecución válida (`d87f364`) | [**PASS**: 5 archivos, 108 pruebas, 0 fallos](https://github.com/edelpinovs/PADES/actions/runs/47270009292/job/144830033380) |
| Sobre `9dc47b0` (solo añadió documentación) | [**PASS**: 108 pruebas](https://github.com/edelpinovs/PADES/actions/runs/47270236494/job/144830788030) |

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

## Revisión de las pruebas

- La prueba de CA-19 no aísla la regla «no valida quien envió»: la persona del caso también facilita el grupo, y esa condición basta para rechazarla.
- CA-02 comprueba nombre, horas y anulación; no comprueba el resto de las columnas devueltas.
- CA-13 se prueba de forma indirecta: se impide la inscripción de quien facilita.
- Los rechazos exigen el código de error, no el mensaje; varias funciones usan `23514` para causas distintas.

## Observaciones nuevas

Deducidas por lectura de [`000500`](../../../supabase/migrations/20261204000500_acceso_por_rol.sql); no se reprodujeron.

| ID | Observación | Consecuencia | Propuesta |
|---|---|---|---|
| H8 | `inscribir` no revisa el estado del reporte y `validar_reporte` no revisa calificaciones pendientes | se puede inscribir con el reporte `enviado` y validarlo sin calificar a esa persona; ya `validado` (por esa vía o inscribiendo después), no se le puede calificar y la solicitud de constancias se puede integrar igual | impedir la inscripción con reporte `enviado` o `validado`, y repetir la comprobación de pendientes al validar |
| H9 | `validar_reporte`, `emitir_constancia`, la solicitud y la captura de calificaciones no revisan el estado de la acción | una acción `cancelada` puede terminar con reporte validado y constancias | decidir en E1 qué admite una acción cancelada e impedir el resto |
| H10 | `constancia_soporte` tiene una fila por inscripción y `emitir_constancia` siempre inserta | tras anular una constancia (D9) no se puede emitir la corregida (`23505`) | permitir una sola constancia vigente por inscripción y conservar las anuladas |
| H11 | Los permisos de facilitador dependen de `grupo.facilitador_id`, no del rol `instructor` | quitar ese rol a alguien que conserva otro no le retira el acceso a sus grupos | confirmar si es lo deseado; si no, exigir el rol en `app.facilita_grupo` y `app.facilita_accion` |

## Operación

- Con las políticas activas nadie puede administrar nada hasta que exista **la primera persona CGAI**, que debe crearse con SQL o con la clave `service_role`.
- El registro público se desactivó en la configuración local; en el proyecto alojado se hace desde el panel.
- `ruta_archivo` y la ruta de la planeación las propone el cliente: las políticas de Storage deberán validarlas.

## Dictamen

Las 108 pruebas pasan y los casos de la matriz no muestran accesos indebidos entre los ensayados. Se recomienda corregir H8, con su prueba, antes de fusionar. H9 a H11 requieren decisión. Antes de la compuerta E4 hay que completar las pruebas que faltan.

**Seguimiento:** el #105 se fusionó antes de que esta revisión entrara al repositorio. H8 se reprodujo y se corrigió en el [#106](PR-106-reporte-completo.md).
