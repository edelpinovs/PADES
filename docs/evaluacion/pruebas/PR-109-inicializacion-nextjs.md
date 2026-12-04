# Registro de pruebas · PR #109 · Inicialización de la aplicación (PLT-01)

| Dato | Valor |
|---|---|
| Pull request | [#109](https://github.com/edelpinovs/PADES/pull/109), issue [#70](https://github.com/edelpinovs/PADES/issues/70) |
| Fecha | 4 de diciembre de 2026 |
| Episodio | E2: formativa, artificial |
| Commit probado | `71eb9a0` |
| Entorno en CI | GitHub Actions, Node.js 22.23.5 |
| Entorno local | Windows 10, Node.js 24.15.0, npm 11.12.1 |
| CI: [Aplicación](https://github.com/edelpinovs/PADES/actions/runs/47372113163/job/145177440417) | **PASS**: instalación sin vulnerabilidades reportadas, lint, tipos, 9 pruebas y build |
| CI: [Migraciones y políticas RLS](https://github.com/edelpinovs/PADES/actions/runs/47372113163/job/145177440000) | **PASS**: 6 archivos, 144 pruebas (el PR no cambia la base) |
| CI: [Backlog como código](https://github.com/edelpinovs/PADES/actions/runs/47372113163/job/145177440690) y Vercel | **PASS** |

## Criterio de aceptación de PLT-01

| Criterio | Resultado | Evidencia |
|---|---|---|
| La aplicación compila y pasa lint y verificación de tipos | Cumplido | CI y ejecución local de `lint`, `typecheck`, `test` y `build` |

## Las comprobaciones detectan errores

Se introdujo cada error en un archivo temporal, que se eliminó después.

| Error introducido | Comando | Resultado esperado y obtenido |
|---|---|---|
| Tipo incompatible | `npm run typecheck` | falla |
| Tipo incompatible | `npm run build` | falla |
| Variable sin usar | `npm run lint` | falla |
| Prueba que no se cumple | `npm test` | falla |

## Pruebas unitarias (9)

| Archivo | Casos | Qué comprueba |
|---|---|---|
| `lib/supabase/entorno.test.ts` | 7 | lectura de la configuración, cuatro casos incompletos y dos formatos de clave secreta |
| `modules/index.test.ts` | 2 | RF01 a RF22 asignados una sola vez e identificadores distintos |

## Rutas, en el build de producción local

| Ruta | Respuesta |
|---|---|
| `/`, `/prototipo`, `/prototipo/index.html` | 200 |
| `/prototipo/` | 308 hacia `/prototipo` |
| `/prototipo/README.md`, `/no-existe` | 404 |

- `/prototipo` entrega byte por byte el mismo archivo, movido sin cambios (`rename 100 %`).
- La portada responde con `X-Robots-Tag: noindex, nofollow`, `nosniff` y `Referrer-Policy`, sin `X-Powered-By`; declara `lang="es"` y no carga recursos de otros servidores.
- En un marco de 360 px, la portada y la vista inicial del prototipo no tienen desplazamiento horizontal y tienen un `h1` y un `main`.
- La vista previa de Vercel pide sesión. Con la sesión del tesista se vieron la portada, el inicio del prototipo y su sección Acciones.

## Observaciones

| ID | Severidad | Observación | Reproducción | Propuesta |
|---|---|---|---|---|
| H14 | Alta | Si en `NEXT_PUBLIC_SUPABASE_ANON_KEY` se pone una clave secreta, el build termina bien y la clave queda en los archivos que descarga el navegador. El rechazo de `leerEntornoSupabase` ocurre al ejecutar, cuando la clave ya se publicó | **Reproducida**: página temporal de cliente que usa `crearClienteNavegador`, build con una clave ficticia `sb_secret_…`; un archivo de `.next/static` la contiene | validar la clave al compilar (en `next.config.ts`) para que el build falle, y probarlo |
| H15 | Baja | La página 404 es la predeterminada de Next.js, en inglés | **Reproducida** en `/no-existe` | agregar `src/app/not-found.tsx` |
| H16 | Baja | `engines` admite cualquier Node.js desde 22.12; la CI usa 22 y el equipo local 24. La versión que usa Vercel no se comprobó | Por lectura de `package.json` y de la CI | fijar la misma versión mayor en `engines`, CI y Vercel |

**Alcance actual de H14:** ninguna página del PR usa el cliente de navegador, y en el build sin la página temporal no aparece ninguna clave secreta. El riesgo empieza con la autenticación (RNF02). La descripción del PR («rechaza una clave secreta puesta como clave pública») dice más de lo que el código garantiza.

## Limitación conocida

En Windows, `npx vitest run` desde una ruta con `c:` en minúscula sigue fallando; solo `npm test`, que pasa por [`tools/test.mjs`](../../../tools/test.mjs), lo evita. No se probaron las extensiones de Vitest del editor.

## Sin probar

- Los clientes `crearClienteNavegador` y `crearClienteServidor` contra Supabase: ninguna página los usa y no tienen pruebas propias.
- Variables de Supabase en Vercel (PLT-06).
- Navegadores distintos de Chrome y dispositivos reales (RNF05); no se hizo una auditoría de accesibilidad (RNF04).
- No hay `Content-Security-Policy` ni protección contra incrustación en marcos; corresponde al endurecimiento.
- Producción: solo se puede verificar después de fusionar.
- La agrupación y exclusiones de Dependabot se aplican hasta que el archivo llegue a `main`.

## Revisión de las pruebas

La hizo el mismo asistente que escribió el cambio: no es una revisión independiente.

## Dictamen

El criterio de aceptación de PLT-01 se cumple y las comprobaciones fallan cuando deben. No hay defectos que afecten lo publicado hoy. **H14 conviene corregirla antes de fusionar**, porque el PR presenta esa protección como existente.

## Segunda revisión (`1ab25a1`)

4 de diciembre de 2026. `1ab25a1` solo agregó este registro sobre el commit probado. La [CI de ese commit](https://github.com/edelpinovs/PADES/actions/runs/47380630490) pasa: 9 pruebas unitarias y 144 de base de datos. La hizo el mismo modelo que figura como coautor del cambio: tampoco es independiente.

### Repetido en local (Windows 10, Node.js 24.15.0)

| Comprobación | Resultado |
|---|---|
| `lint`, `typecheck`, `test` (9 de 9) y `build` | pasan |
| Códigos de respuesta de las seis rutas de la tabla, con `next start` | coinciden |
| Cabeceras en `/` y `/prototipo`; `/prototipo` idéntico al archivo | coinciden |
| H14: build con una clave ficticia `sb_secret_…` y una página temporal de cliente | **confirmada**: el build termina bien y un archivo de `.next/static` contiene la clave; sin la página, ninguno |
| Vista previa de Vercel sin sesión | redirige (302); no se revisó con sesión |

### Qué detectan las comprobaciones de la CI

Se introdujo un defecto a la vez, se ejecutaron `lint`, `typecheck`, `test` y `build`, y se restauró el archivo.

| Defecto introducido | Resultado |
|---|---|
| Quitar el rechazo de claves `sb_secret_` | detectado |
| Quitar el rechazo del rol `service_role` | detectado |
| Quitar la conversión de base64url al leer el token | **no detectado** |
| Leer una variable de entorno con otro nombre | **no detectado** |
| Quitar la reescritura de `/prototipo` | **no detectado** |
| Quitar la cabecera `X-Robots-Tag` | **no detectado** (la portada y el prototipo conservan además su etiqueta `robots`) |

### Observaciones nuevas

| ID | Severidad | Observación | Consecuencia | Propuesta |
|---|---|---|---|---|
| H17 | Media | Ninguna prueba automática cubre la reescritura ni las cabeceras de `next.config.ts` | la URL publicada `/prototipo` puede dejar de funcionar con la CI en verde | probar `rewrites()` y `headers()`, o consultar las rutas contra `next start` en la CI |
| H18 | Baja | Las pruebas de `entorno.ts` pasan siempre las variables a mano y su token ficticio no necesita la conversión de base64url | un nombre de variable equivocado, o una clave `service_role` que requiera la conversión, no se detectarían | una prueba que lea `process.env` y un token cuya carga contenga `-` o `_` |

- Sobre H16: `engines` declara `>=22.12`, pero Vitest 5.1.1 solo admite `^22.12.0`, `^24.0.0` o `>=26.0.0`. Node.js 23 y 25 cumplen lo declarado y no esa dependencia.
- La CI avisa que `eslint@9.39.5` ya no tiene soporte. Subir de versión mayor está excluido en Dependabot porque `eslint-config-next` aún no la admite, según el comentario del archivo; no se comprobó.

### Dictamen

Se mantiene: el criterio de PLT-01 se cumple y **H14 conviene corregirla antes de fusionar**. H17 es barata de cubrir en el mismo PR. H15, H16 y H18 pueden esperar.

## Corrección de H14 y H17

4 de diciembre de 2026. Primero las pruebas, en [`next-config.test.ts`](../../../src/next-config.test.ts), y después la corrección.

| Commit | Contenido | CI: Aplicación |
|---|---|---|
| `8a704d4` | pruebas sin la corrección | [**FAIL**: 3 de 17](https://github.com/edelpinovs/PADES/actions/runs/47383127290/job/145216249180), las tres de clave secreta al compilar |
| `5abf103` | corrección de H14 | [**PASS**: 17 de 17](https://github.com/edelpinovs/PADES/actions/runs/47384158359/job/145219913311); también pasan base de datos, backlog y Vercel |

- **H14, corregida:** `next.config.ts` llama a `rechazarClaveSecreta` y la compilación se detiene. En local, `npm run build` termina con error con la clave ficticia puesta como variable de entorno o en un archivo `.env.production.local` temporal; con la página temporal de cliente, ningún archivo de `.next/static` contiene la clave.
- **H17, cubierta:** 8 pruebas nuevas sobre la configuración (seis casos de clave y dos de rutas y cabeceras). Al repetir los defectos, quitar la reescritura de `/prototipo` o la cabecera `X-Robots-Tag` ahora se detecta.

**Límites:** solo se revisa `NEXT_PUBLIC_SUPABASE_ANON_KEY`; una clave secreta puesta en otra variable no detiene la compilación. Se reconocen los formatos `sb_secret_` y JWT con rol `service_role`. Las pruebas de H17 comprueban lo que declara la configuración, no las respuestas de un servidor.

**Dictamen actualizado:** H14 ya no impide fusionar. Quedan H15, H16 y H18, de severidad baja. La corrección y esta revisión son del mismo asistente.

## Corrección de H15 y H16

4 de diciembre de 2026, en el [PR #111](https://github.com/edelpinovs/PADES/pull/111), porque el #109 ya estaba fusionado. Las 4 pruebas nuevas fallaron antes del cambio y pasan después.

- **H15, corregida:** [`not-found.tsx`](../../../src/app/not-found.tsx) muestra la página en español. En el build local, `/no-existe` responde 404 con título «Página no encontrada · PADES». No se revisó en la vista previa de Vercel.
- **H16, corregida:** [`.nvmrc`](../../../.nvmrc) fija Node.js 24; la CI lo lee (usó 24.22.3) y `engines` declara `24.x`. El registro del despliegue de `ea648ce` en Vercel muestra el paso de `26.x` a `24.x`: antes Vercel compilaba con una versión mayor distinta de la de la CI (22) y de la del equipo local (24).
- [CI de `ea648ce`](https://github.com/edelpinovs/PADES/actions/runs/47389418815): 21 pruebas unitarias; base de datos, backlog y Vercel pasan.

La configuración del proyecto en Vercel sigue en `26.x`; `engines` tiene prioridad y Vercel lo avisa en cada despliegue. Queda H18. La corrección y esta revisión son del mismo asistente.
