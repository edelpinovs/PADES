# Registro de pruebas · PR #111 · Página 404 y versión de Node.js (H15, H16)

| Dato | Valor |
|---|---|
| Pull request | [#111](https://github.com/edelpinovs/PADES/pull/111) |
| Fecha | 4 de diciembre de 2026 |
| Episodio | E2: formativa, artificial |
| Commit probado | `62e4690` |
| Entorno en CI | GitHub Actions, Node.js 24.22.3 |
| Entorno local | Windows 10, Node.js 24.15.0 |
| CI | [**PASS**](https://github.com/edelpinovs/PADES/actions/runs/47392254851): 21 pruebas unitarias, sin vulnerabilidades reportadas; base de datos, backlog y Vercel pasan |

La corrección también está resumida en el [registro del #109](PR-109-inicializacion-nextjs.md).

## Pruebas en local

| Comprobación | Resultado |
|---|---|
| `npm ci`, `lint`, `typecheck`, `build` | pasan |
| `npm test` | 21 de 21 |
| Las dos pruebas nuevas sobre `main` | los dos archivos fallan al cargar (no existen `.nvmrc` ni `not-found.tsx`) |
| `/no-existe` con `next start` | 404, `lang="es"`, título propio, un `h1`, un `main`, enlaces a `/` y `/prototipo`, `noindex`, sin texto en inglés |

La descripción dice que las 4 pruebas nuevas fallaban antes del cambio. Sobre `main` ninguna llega a ejecutarse: fallan los archivos completos, lo que muestra que falta lo nuevo pero no que cada prueba detecte su defecto. La rama no tiene ejecución en rojo en la CI. La tabla siguiente cubre esa parte.

## Defectos introducidos

Uno a la vez, con `lint`, `typecheck`, `test` y `build`.

| Defecto | Resultado |
|---|---|
| La página 404 sin enlace al inicio | detectado |
| El enlace al prototipo mal escrito | **no detectado** |
| La página 404 sin título propio | detectado |
| `.nvmrc` en 22 | detectado |
| `engines` admite otras versiones | detectado |
| La CI con la versión escrita a mano | detectado |

## Observaciones

| ID | Severidad | Observación | Consecuencia | Propuesta |
|---|---|---|---|---|
| H20 | Baja | La prueba de la página 404 no comprueba el enlace al prototipo | el enlace puede romperse con la CI en verde | añadir la comprobación de `href="/prototipo"` |

- Por lectura: `engines` en `24.x` solo produce un aviso en `npm` con otra versión, porque el repositorio no activa `engine-strict`.
- La CI sigue avisando que `eslint@9.39.5` ya no tiene soporte.

## Producción tras fusionar el #109

Quedaba pendiente en su registro. En `pades-azure.vercel.app`: `/` y `/prototipo` responden 200, `/prototipo/` 308 y `/no-existe` 404; `/prototipo` envía `X-Robots-Tag` y `nosniff`, sin `X-Powered-By`.

## Sin probar

- La vista previa de Vercel de este PR.
- El cambio de `26.x` a `24.x` en el registro de despliegue de Vercel, que afirma el registro del #109: no se tuvo acceso para repetirlo.
- La apariencia de la página 404 en navegador y en pantallas pequeñas.

## Revisión de las pruebas

La hizo el mismo modelo que figura como coautor del cambio: no es una revisión independiente.

## Dictamen

H15 y H16 quedan corregidas según lo comprobado en local y en la CI. **Se puede fusionar**; H20 es menor. Conviene fusionarlo antes que el [#110](PR-110-actualizacion-dependencias.md), con el que tiene conflicto. De la aplicación siguen abiertas H18 y H20.

## Seguimiento

El #111 se fusionó el 4 de diciembre de 2026 a las 18:41 UTC, antes de que este registro entrara al repositorio. Llega con el [PR #112](https://github.com/edelpinovs/PADES/pull/112).

**H20, cubierta:** `not-found.test.ts` comprueba `href="/prototipo"`.

| Comprobación | Resultado |
|---|---|
| En local: `lint`, `typecheck`, `build` y pruebas | pasan, 22 de 22 |
| En local, con el enlace mal escrito a propósito | falla la prueba nueva (1 de 22) |
| [CI de `6f61b8b`](https://github.com/edelpinovs/PADES/actions/runs/47401678808) | **PASS**: 22 pruebas unitarias; base de datos y backlog pasan |

De la aplicación sigue abierta H18; de las dependencias, H19.
