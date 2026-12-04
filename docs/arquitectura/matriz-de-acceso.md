# Matriz de acceso rol × operación × Centro (F3-03)

**Estado: aprobada el 3 de diciembre de 2026**, con las recomendaciones de D1 a D12. Sigue siendo preliminar hasta la validación E1. Se implementa en las migraciones `000400` a `000700` y se prueba en [`04_acceso_por_rol`](../../supabase/tests/04_acceso_por_rol.test.sql).

Fuentes: criterios de [RF01 a RF22](../../wiki/Requisitos.md), [Roles y permisos](../../wiki/Roles-y-permisos.md) y el [modelo de datos](modelo-de-datos.md). Lo marcado con **D1 a D12** son decisiones tomadas que E1 puede cambiar.

## Principios

1. Se deniega todo lo que la matriz no permite.
2. Quien no tiene sesión (`anon`) no accede a ninguna tabla. Solo puede verificar una constancia por su código.
3. Un usuario con `activo = false` o sin rol asignado no accede a nada, aunque tenga cuenta.
4. Una persona puede tener varios roles; sus permisos se suman, salvo la segregación de funciones.
5. Nadie decide sobre sí mismo: no se califica, revisa, valida, emite constancia ni asigna rol a su propia persona.
6. Quién y cuándo (`creada_por`, `capturada_por`, `emitida_por`, fechas) los escribe la base de datos, no el cliente.

## Notación

Operaciones: **V** ver · **C** crear · **M** modificar · **B** borrar · **—** sin acceso.

Alcance: **propio** (datos de la persona) · **grupo** (grupos que facilita) · **Centro** (donde es responsable) · **Red** (todos los Centros).

## Matriz por tabla

### Catálogos y personas

| Tabla | Docente | Instructor | Responsable PADES | CGAI | Condiciones |
|---|---|---|---|---|---|
| `centro`, `area`, `saber`, `tipo_accion` | V | V | V | V C M | Sin borrado: se desactiva (RF20) |
| `usuario` | V propio | V propio y participantes de su grupo | V propio y personas ligadas a su Centro (D1) | V C M Red | Sin borrado; el alta de cuenta la hace el servidor (D2) |
| `asignacion_rol` | V propio | V propio | V propio y Centro | V C B Red | Nunca sobre sí mismo (RF21) (D3) |

### Registro de la oferta

| Tabla | Docente | Instructor | Responsable PADES | CGAI | Condiciones |
|---|---|---|---|---|---|
| `accion_formativa` | V donde está inscrito | V grupo; M solo la planeación | V C M B Centro | V Red; M estado al dictaminar | Responsable edita en `borrador` u `observada`; borra solo en `borrador` (D4) |
| `accion_saber` | V igual que su acción | V grupo | V C B Centro | V Red | Mismas condiciones de estado que la acción |
| `grupo` | V donde está inscrito | V grupo | V C M B Centro | V Red | Se borra solo si no tiene inscripciones |
| `dictamen` | — | V grupo | V Centro | V C Red | Solo con la acción `en_validacion`; no se modifica ni se borra (RF04) |

### Seguimiento y portafolio

| Tabla | Docente | Instructor | Responsable PADES | CGAI | Condiciones |
|---|---|---|---|---|---|
| `inscripcion` | V propio | V grupo | V C B Centro | V Red | Solo en acciones `aprobada` (D5); se borra si no tiene evidencias ni calificación |
| `evidencia` | V C B propio | V grupo | V Centro | V Red | El docente borra solo si no tiene revisión (D6) (RF10) |
| `revision` | V propio | V C grupo | V Centro | V Red | Solo se agrega; no se modifica ni se borra (RF11) |
| `calificacion` | V propio (D7) | V C M grupo | V Centro | V Red | Instructor solo con el reporte en `borrador` o `devuelto` (RF07, RF09) |
| `reporte_final` | — | V C M grupo | V Centro; M al validar o devolver | V Red; M solo en el caso de D12 | Instructor envía; responsable valida o devuelve; `validado` queda bloqueado (D8) |

### Constancias

| Tabla | Docente | Instructor | Responsable PADES | CGAI | Condiciones |
|---|---|---|---|---|---|
| `solicitud_constancias` | — | — | V C M Centro | V Red | Requiere reportes validados; `enviada` no se modifica (RF12) |
| `constancia_soporte` | V propio | — | V C Centro | V Red; M solo para anular | Solo acreditados; código generado por la base; sin borrado (RF13) (D9) |

## Operaciones que requieren función

RLS decide qué filas se tocan, pero no basta para limitar columnas ni transiciones. Estas operaciones se harán con funciones de la base, sin permiso directo de escritura sobre las columnas implicadas:

| Operación | Quién | Valida |
|---|---|---|
| Adjuntar planeación | instructor de la acción | solo cambia ruta y fecha |
| Enviar a validación | responsable del Centro | estado de origen; la fecha de inicio no ha pasado (CP-RF04-04) |
| Dictaminar | CGAI | crea el dictamen y cambia el estado en una sola transacción |
| Inscribir | responsable del Centro | acción aprobada, cupo (CP-RF05-03), reporte sin enviar ni validar |
| Enviar, validar o devolver el reporte | instructor / responsable | acción no cancelada; sin calificaciones pendientes al enviar ni al validar; no valida quien lo envió |
| Emitir constancia | responsable del Centro | acción no cancelada, participante acreditado y reporte validado; una sola vigente por inscripción |
| Verificar constancia | `anon` | devuelve solo datos mínimos o «no encontrada» (D10) |
| Buscar docente para inscribir | responsable | coincidencia exacta por correo; devuelve nombre e identificador |

## Archivos (Storage)

| Contenido | Sube | Lee |
|---|---|---|
| Planeación didáctica | instructor de la acción | instructor, responsable del Centro, CGAI |
| Evidencia | docente dueño | docente, instructor del grupo, responsable del Centro, CGAI |

Contenedores privados, con acceso mediante enlaces temporales. Tipos y tamaño máximo se fijan en un ADR (F3-04).

## Reglas de implementación

- Retirar a `anon` todos los permisos sobre las tablas y conceder a `authenticated` solo las operaciones de la matriz.
- Las funciones auxiliares de rol y alcance van con `security definer` y `search_path` fijo, para evitar recursión sobre `asignacion_rol`.
- Las vistas de reportes (RF15 a RF19) se crean con `security_invoker`; sin eso ignorarían las políticas.
- La clave `service_role` omite RLS: se usa solo en el servidor.
- Desactivar el registro público de cuentas (D2). La configuración local lo tiene activado; la del proyecto alojado no se ha comprobado.
- La bitácora (RF22) no tiene tabla todavía: solo la CGAI la leerá y nadie la escribirá desde la API.

## Casos de prueba A2

El umbral es 100 % de los casos y ningún acceso indebido. Datos simulados: dos Centros (X, Y) y al menos una persona por rol en cada uno.

| ID | Actor | Acción | Resultado |
|---|---|---|---|
| CA-01 | sin sesión | leer cualquier tabla | denegado |
| CA-02 | sin sesión | verificar un código existente | permitido, datos mínimos |
| CA-03 | sin sesión | verificar un código inexistente | «no encontrada» |
| CA-04 | usuario inactivo | leer sus propios datos | denegado |
| CA-05 | responsable X | crear una acción en X | permitido |
| CA-06 | responsable X | crear una acción en Y | denegado |
| CA-07 | responsable Y | ver una acción de X | denegado |
| CA-08 | CGAI | ver acciones de X y de Y | permitido |
| CA-09 | responsable X | dictaminar | denegado |
| CA-10 | CGAI | dictaminar una acción en validación | permitido |
| CA-11 | instructor | calificar en su grupo | permitido |
| CA-12 | instructor | calificar en un grupo ajeno | denegado |
| CA-13 | instructor | calificarse a sí mismo | denegado |
| CA-14 | instructor | cambiar una calificación con reporte validado | denegado |
| CA-15 | docente | cargar evidencia en su inscripción | permitido |
| CA-16 | docente | ver o cargar evidencia de otro docente | denegado |
| CA-17 | docente | modificar su calificación | denegado |
| CA-18 | responsable X | validar el reporte de un grupo de X | permitido |
| CA-19 | responsable X | validar un reporte que envió esa misma persona | denegado |
| CA-20 | responsable X | emitir constancia a un acreditado | permitido |
| CA-21 | responsable X | emitir constancia a un no acreditado | denegado |
| CA-22 | responsable X | insertar una constancia con código elegido | denegado |
| CA-23 | CGAI | asignar un rol a otra persona | permitido |
| CA-24 | cualquiera, incluida CGAI | asignarse un rol | denegado |
| CA-25 | responsable X | modificar un catálogo | denegado |

## Decisiones aprobadas

| ID | Pregunta | Decisión |
|---|---|---|
| D1 | ¿Qué personas ve el responsable? El esquema no registra a qué Centro está adscrito un docente | Las que tienen un rol con su Centro o participan en sus acciones; exigir Centro al asignar el rol docente |
| D2 | ¿Cómo se crean las cuentas? | Sin registro público: alta o invitación desde el servidor. Falta definir quién inscribe a un docente sin cuenta (RF05, importación de listas) |
| D3 | ¿El responsable administra usuarios de su Centro? | No: solo la CGAI en la primera versión. Verificar en E1 |
| D4 | ¿Se puede cambiar una acción aprobada? | No; solo cancelarla. Los cambios de fecha o facilitador requieren decisión en E1 |
| D5 | ¿Se inscribe antes de la aprobación? | No |
| D6 | ¿El docente puede reemplazar una evidencia ya revisada? | No se borra; sube una nueva |
| D7 | ¿El docente ve su calificación antes de validarse el reporte? | Sí, marcada como preliminar |
| D8 | ¿Quién «firma» el reporte? El esquema no guarda quién lo envió | Añadir `enviado_por`; el envío autenticado cuenta como firma. Sin firma electrónica |
| D9 | ¿Se puede anular una constancia emitida por error? | Sí, solo la CGAI, con estado «anulada» y motivo; requiere cambio de esquema |
| D10 | ¿Qué muestra la verificación pública? | Nombre, acción, horas, Centro, fecha de emisión y la aclaración de que no es la constancia oficial |
| D11 | ¿El responsable ve el trayecto completo de un docente con acciones en varios Centros? | No: solo lo cursado en su Centro; la CGAI ve todo (RF15) |
| D12 | ¿Quien es responsable y también instructor puede actuar en ambos papeles sobre el mismo grupo? | Sí, pero no validar su propio reporte; otro responsable del Centro o la CGAI lo hace, lo que añadiría ese permiso a la CGAI |

## Cambios de esquema que implica

Además de las políticas: `reporte_final.enviado_por` (D8), anulación de constancias (D9), impedir la autoinscripción del facilitador (H6) y la tabla de bitácora (RF22, junto con H4).

## Estado de implementación

| Elemento | Estado |
|---|---|
| Permisos por tabla, políticas RLS y funciones | implementados |
| D1, D8, D9 y H6 (cambios de esquema) | implementados |
| D2, sin registro público | en la configuración local; en el proyecto alojado se desactiva desde el panel |
| Alta o invitación de cuentas desde el servidor, e importación de listas | pendiente (S1 y S2) |
| Políticas de Storage | pendientes: requieren el ADR de almacenamiento (F3-04) |
| Bitácora (RF22) e historial de calificaciones (H4) | pendientes |
| Excepción justificada para superar el cupo al inscribir | pendiente; hoy el cupo no se supera |
| D13 a D15 | implementadas |

## Decisiones posteriores a la revisión

Tomadas el 3 de diciembre de 2026; preliminares hasta E1.

| ID | Pregunta | Decisión |
|---|---|---|
| D13 | ¿Qué admite una acción cancelada? (H9) | No se califica, no se envía, valida ni devuelve el reporte, y no se solicita ni emite constancia. Lo ya emitido se conserva y la CGAI puede anularlo |
| D14 | ¿Se reemite una constancia anulada? (H10) | Sí: una sola vigente por inscripción; la anulada se conserva y la nueva tiene otro código |
| D15 | ¿Basta figurar como facilitador? (H11) | No: también se exige el rol `instructor`. La prohibición de decidir sobre una acción propia aplica con o sin el rol |
