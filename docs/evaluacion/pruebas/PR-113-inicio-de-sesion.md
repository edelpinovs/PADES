# Registro de pruebas · PR #113 · Inicio de sesión y expiración por inactividad (RNF02)

| Dato | Valor |
|---|---|
| Pull request | [#113](https://github.com/edelpinovs/PADES/pull/113), issue [#38](https://github.com/edelpinovs/PADES/issues/38) |
| Fecha | 4 de diciembre de 2026 |
| Episodio | E2: formativa, artificial |
| Commit probado | `050235f` |
| Entorno en CI | GitHub Actions, Node.js 24.22.3 |
| Entorno local | Windows 10, Node.js 24.15.0, Google Chrome sin ventana con perfil temporal |
| CI | [**PASS**](https://github.com/edelpinovs/PADES/actions/runs/47404076687): 61 pruebas unitarias en 10 archivos, sin vulnerabilidades reportadas; base de datos, backlog y Vercel pasan |
| En local | `npm ci`, `lint`, `typecheck`, `test` (61 de 61) y `build` pasan |

## Recorrido en el navegador

Build de producción local contra un servidor de autenticación y datos **simulado**, escrito para esta revisión, con una persona ficticia. La expiración se provocó atrasando 31 minutos la cookie de actividad.

| # | Caso | Resultado |
|---|---|---|
| 1 | `/panel` sin sesión | lleva a `/ingresar` |
| 2 | Contraseña incorrecta | «Correo o contraseña incorrectos», conserva el correo, sin cookies |
| 3, 4 | Ingreso y recarga | panel con nombre, rol y Centro |
| 5 | Cerrar sesión | vuelve a `/ingresar`, sin cookies |
| 6 | Sesión vencida y recarga | `/ingresar?motivo=inactividad` con el aviso, sin cookies |
| 7 | Sesión vencida y pulsar «Cerrar sesión» | **falla**: «This page couldn’t load» (H21) |
| 8 | Cerrar sesión con el servidor de autenticación respondiendo 500 | borra las cookies y vuelve a `/ingresar` |
| 9 | Falla pasajera (500) al comprobar la sesión | borra las cookies; al recuperarse el servidor hay que volver a ingresar (H22) |
| 10 | Falla al leer el perfil | página de error predeterminada, en inglés (H23) |

## Qué detectan las comprobaciones

Un defecto a la vez, con `lint`, `typecheck`, `test` y `build`.

| Defecto introducido | Resultado |
|---|---|
| La sesión vencida no se cierra en el servidor | detectado |
| No se borran las cookies al expulsar | detectado |
| Redirección 307 en lugar de 303 | detectado |
| Cierre global en lugar de solo esta sesión | detectado |
| Cookie de actividad legible desde el navegador | detectado |
| Panel sin comprobar la sesión | detectado solo por el verificador de tipos; ninguna prueba cubre la página |
| La sesión renovada no llega al navegador | **no detectado** |
| Cookie de actividad sin `secure` | **no detectado** |
| Panel sin botón para cerrar sesión | **no detectado** |
| Formulario de ingreso sin acción | **no detectado** |
| Sin aviso de cierre por inactividad | **no detectado** |

## Observaciones

| ID | Severidad | Observación | Cómo se obtuvo | Propuesta |
|---|---|---|---|---|
| H21 | Media | Con la sesión vencida, enviar un formulario de una ruta privada («Cerrar sesión») muestra un error en inglés. `proxy.ts` responde con una redirección 303 a una página HTML y Next.js espera la respuesta de una acción de servidor. El comentario del código y la prueba del código 303 no cubren este caso | **Reproducida** (caso 7; el caso 5, sin vencer, funciona) | distinguir las acciones de servidor en `proxy.ts` y dejar que la propia acción redirija; probarlo en navegador. Afectará a todo formulario privado futuro |
| H22 | Baja | Cualquier error al comprobar la sesión se trata como «sin sesión» y borra las cookies | **Reproducida** (caso 9) | borrar solo cuando el servidor rechaza la sesión; ante un error pasajero, avisar y conservarla |
| H23 | Baja | No hay página de error propia | **Reproducida** (casos 7 y 10) | agregar `src/app/error.tsx` en español |
| H24 | Media | El ingreso se hace desde el servidor, así que Supabase vería la misma dirección IP para todas las personas. Si limita los intentos por IP, unos pocos usuarios, o un atacante, podrían bloquear el ingreso de los demás. La configuración local fija 30 cada 5 minutos | Deducida por lectura; **no reproducida**. No se comprobó el límite ni cómo cuenta las IP el proyecto alojado | comprobarlo en el proyecto alojado antes de usarlo con grupos; según el resultado, reenviar la IP de origen o agregar un control propio |
| H25 | Baja | Sin pruebas de las páginas `/panel` y `/ingresar`, del formulario ni de que la sesión renovada llegue al navegador | Tabla anterior | probar al menos las cookies renovadas y el recorrido de ingreso |
| H26 | Baja | Las cookies de sesión usan los valores predeterminados de `@supabase/ssr`: legibles desde el navegador (`httpOnly: false`) y con 400 días de duración. El ADR-0004 no lo menciona | Por lectura del paquete; las páginas no usan el cliente de navegador | decidirlo en el ADR; si no se necesita en el navegador, marcarlas `httpOnly` y `secure` |

## Criterio de RNF02

Inicio de sesión con correo institucional y expiración por inactividad: **se cumple contra el servidor simulado**, con los límites que declara el [ADR-0004](../../adr/0004-autenticacion.md) (la expiración la aplica la aplicación y la restricción de dominio está en la pantalla). H21 afecta la forma en que se vive la expiración.

## Sin probar

- El ingreso contra el proyecto de Supabase alojado y contra PostgREST real: la lectura del perfil se probó solo con datos simulados.
- La vista previa de Vercel; no constan las variables de Supabase en Vercel.
- La renovación real de un token vencido.
- Otros navegadores, móvil y accesibilidad.

## Revisión de las pruebas

La hizo el mismo modelo que escribe en este proyecto como asistente: no es una revisión independiente.

## Dictamen

**Conviene corregir H21 antes de fusionar**: ocurre en el flujo que este PR añade. H24 debe comprobarse antes de usar la aplicación con personas reales. H22, H23, H25 y H26 pueden planearse. Siguen pendientes de la lista del PR: aceptar el ADR-0004, definir las variables en Vercel y probar con una cuenta real.

## Corrección de H21

4 de diciembre de 2026. Primero las pruebas, en [`proxy.test.ts`](../../../src/proxy.test.ts), y después la corrección.

| Commit | Contenido | CI: Aplicación |
|---|---|---|
| `a498beb` | pruebas sin la corrección | [**FAIL**: 2 de 65](https://github.com/edelpinovs/PADES/actions/runs/47409550543/job/145309068694), las dos de acción de servidor sin sesión vigente |
| `b395d1f` | corrección | [**PASS**: 65 de 65](https://github.com/edelpinovs/PADES/actions/runs/47410249883/job/145311526347); también pasan base de datos y backlog |

Ante una acción de servidor sin sesión vigente, `proxy.ts` cierra la sesión, la deja ejecutarse sin las cookies de sesión y las borra en el navegador. Un formulario sin JavaScript o una visita siguen recibiendo la redirección 303.

Se repitió el recorrido en Chrome contra el servidor simulado: el caso 7 ahora lleva a `/ingresar` sin cookies. Los demás casos dan el mismo resultado, incluidos H22 (caso 9) y H23 (caso 10).

**Límites:**

- Tras pulsar «Cerrar sesión» con la sesión vencida no aparece el aviso de inactividad.
- Toda acción privada futura tiene que comprobar la sesión y redirigir; si no lo hace, se ejecuta sin sesión y RLS no le entrega datos, pero la persona no recibe una explicación. Queda escrito en el ADR-0004 y en `src/README.md`.
- El recorrido en navegador es manual y no forma parte de la CI.

**Dictamen actualizado:** H21 ya no impide fusionar. Siguen abiertas H22 a H26; H24 debe comprobarse antes de usar la aplicación con personas reales. La corrección y esta revisión son del mismo asistente.

## Tras la fusión (`938b6d4`)

El #113 se fusionó el 4 de diciembre de 2026 a las 19:49 UTC. El contenido de `main` es el mismo que el de la cabeza de la rama (`git diff 5672213 938b6d4` no muestra cambios).

| Comprobación | Resultado |
|---|---|
| [CI de `main`](https://github.com/edelpinovs/PADES/actions/runs/47412352078) | **PASS**: Node.js 24.22.3, sin vulnerabilidades reportadas, 65 pruebas unitarias y 144 de base de datos |
| En local (Windows 10): `npm ci`, `lint`, `typecheck`, `test` (65 de 65) y `build` | pasan |
| Producción: `/`, `/prototipo`, `/ingresar` | 200 |
| Producción: `/panel` y `/panel/otra` sin sesión | 303 hacia `/ingresar` |
| Producción: `/panel` con cookies inventadas | 303 y borra esas cookies |
| Producción: `/prototipo/` y `/no-existe` | 308 y 404 |
| Producción: cabeceras de `/ingresar` | `noindex`, `nosniff`, `Referrer-Policy` y sin almacenamiento en caché |

### El ingreso no está disponible en producción

El proyecto de Vercel **no tiene ninguna variable de entorno** (revisado en su configuración). Por eso las redirecciones de la tabla no demuestran que se consulte a Supabase: sin configuración, `proxy.ts` responde igual.

| ID | Severidad | Observación | Cómo se obtuvo | Propuesta |
|---|---|---|---|---|
| H27 | Baja | La portada enlaza a `/ingresar` y el formulario pide la contraseña aunque el ambiente no pueda iniciar sesión; el aviso aparece solo después de enviarla | Configuración de Vercel y lectura de `acciones.ts`; no se envió el formulario en producción | definir las variables (PLT-06) o avisar antes y desactivar el formulario |

### Sigue sin probar

- El ingreso contra el proyecto de Supabase alojado: a la hora de esta revisión, la única cuenta registrada no tenía ningún inicio de sesión.
- La lectura del perfil con las políticas del proyecto alojado: la consulta de solo lectura no permite cambiar al rol `authenticated`, y no se hizo con permisos de escritura.
- H24, el límite de intentos del proyecto alojado.

**Dictamen:** el código fusionado se comporta como en la rama probada. **#38 debe seguir abierto** hasta probar un ingreso real. Siguen abiertas H22 a H27, y H24 debe comprobarse antes de usar la aplicación con otras personas. Esta revisión la hizo el mismo modelo que asiste en el proyecto: no es independiente.
