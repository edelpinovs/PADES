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
