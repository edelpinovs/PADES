# Registro de pruebas · PR #110 · Actualización de dependencias (Dependabot)

| Dato | Valor |
|---|---|
| Pull request | [#110](https://github.com/edelpinovs/PADES/pull/110) |
| Fecha | 4 de diciembre de 2026 |
| Episodio | E2: formativa, artificial |
| Commit probado | `f65b06e` |
| Entorno en CI | GitHub Actions, Node.js 22.23.5 |
| Entorno local | Windows 10, Node.js 24.15.0, en una copia de trabajo temporal; instalación con `--ignore-scripts` |
| CI | [**PASS**](https://github.com/edelpinovs/PADES/actions/runs/47389126352): 17 pruebas unitarias, sin vulnerabilidades reportadas; base de datos, backlog y Vercel pasan |

## Qué cambia

Solo `package.json` y `package-lock.json`. Se comparó el archivo de bloqueo con el de `main`: no entran ni salen paquetes y todos se descargan del registro de npm.

| Paquete | Antes | Después |
|---|---|---|
| `@supabase/supabase-js` y sus cinco paquetes `@supabase/*-js` | 2.119.2 | 2.120.0 |
| `@types/node` | 22.20.5 | 22.20.7 |
| `vitest`, `@vitest/mocker`, `@vitest/spy` | 5.1.1 | 5.1.2 |
| `vite` (indirecta) | 8.4.1 | **8.4.0** |

## Pruebas locales

| Escenario | Instalación | `lint`, `typecheck`, `build` | Pruebas unitarias |
|---|---|---|---|
| #110 solo | sin vulnerabilidades reportadas | pasan | 17 de 17 |
| #111 más las subidas del #110, con `@types/node` 24.19.2 | sin vulnerabilidades reportadas; `vite` queda en 8.4.1 | pasan | 21 de 21 |

Con #110, `npm run build` sigue fallando si la clave pública es secreta (H14).

El segundo escenario se armó a mano con `npm pkg set` y `npm install`: anticipa la combinación, pero no es el resultado que generará Dependabot.

## Observaciones

| ID | Severidad | Observación | Consecuencia | Propuesta |
|---|---|---|---|---|
| H19 | Baja | El cambio retrocede `vite` de 8.4.1 a 8.4.0 y la descripción no lo menciona. 8.4.1 es la última versión publicada y no está marcada como obsoleta | se pierden las correcciones de 8.4.1; su nota de versión no tiene apartado de seguridad | regenerar el PR después de fusionar el #111 y comprobar que `vite` quede en 8.4.1 |

La causa del retroceso no se comprobó. 8.4.1 se publicó el 2 de diciembre, dos días antes; una espera de Dependabot ante versiones recientes lo explicaría.

## Conflicto con el #111

Los dos PR cambian `package.json` y `package-lock.json`; la fusión de prueba (`git merge-tree`) da conflicto en ambos archivos. El #110 mantiene `@types/node` en 22 y el #111 lo sube a 24.

## Sin probar

- Los clientes de Supabase contra un proyecto real: ninguna página los usa, así que las pruebas no ejercitan `supabase-js` 2.120.0.
- La vista previa de Vercel; solo consta que el despliegue terminó.

## Dictamen

No se encontraron fallos. **Conviene fusionar primero el #111** y después pedir a Dependabot que regenere este PR (`@dependabot recreate`). Modificar su rama a mano haría que Dependabot dejara de actualizarla.

## Regenerado tras fusionar el #111 (`360eb02`)

Dependabot rehízo el cambio sobre `main`. Se comparó el archivo de bloqueo y se revisó la [CI](https://github.com/edelpinovs/PADES/actions/runs/47400844545): **PASS**, 21 pruebas unitarias con Node.js 24.22.3, sin vulnerabilidades reportadas; base de datos, backlog y Vercel pasan. No se repitieron las pruebas en local.

| Paquete | Antes | Después |
|---|---|---|
| `@supabase/supabase-js` y sus cinco paquetes | 2.119.2 | 2.120.0 |
| `@types/node` | 24.19.2 | 24.19.4 |
| `vitest`, `@vitest/mocker`, `@vitest/spy` | 5.1.1 | 5.1.2 |
| `vite` (indirecta) | 8.4.1 | **8.4.0** |

El conflicto desapareció. **H19 sigue:** la regeneración mantiene el retroceso de `vite`.

**Dictamen actualizado:** se puede fusionar. H19 no rompe ninguna comprobación; si se quiere conservar `vite` 8.4.1, hay que esperar a que Dependabot lo resuelva o actualizar el archivo de bloqueo en un cambio aparte.

## Tras la fusión (`0c8cb57`)

El #110 se fusionó el 4 de diciembre de 2026 a las 18:47 UTC. El contenido de `main` es el mismo que el del commit regenerado (`git diff 360eb02 0c8cb57` no muestra cambios).

| Comprobación | Resultado |
|---|---|
| [CI de `main`](https://github.com/edelpinovs/PADES/actions/runs/47401450773) | **PASS**: Node.js 24.22.3, sin vulnerabilidades reportadas, 21 pruebas unitarias y 144 de base de datos; backlog pasa |
| Despliegue de Vercel del commit | terminado |
| Producción: `/` y `/prototipo` | 200 |
| Producción: `/prototipo/` | 308 |
| Producción: `/no-existe` | 404, con la página en español del #111 |

Las consultas a producción comprueban que el sitio responde; ninguna página usa `supabase-js`, que sigue sin probarse contra un proyecto real.

**Estado de H19:** abierta. `main` quedó con `vite` 8.4.0.
