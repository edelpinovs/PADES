# ADR-0003 · Despliegue en Vercel conectado a GitHub

- Estado: aceptado
- Fecha: 2026-12-03

## Contexto

El proyecto necesita una URL estable para las demostraciones y vistas previas de cada cambio.

## Decisión

Alojar en Vercel, conectado al repositorio de GitHub:

- `main` se despliega en producción: <https://pades-azure.vercel.app>
- cada rama o pull request genera una vista previa.

Hasta el Sprint 0 se publica solo la página estática de `sitio/`, configurada en `vercel.json`.

## Consecuencias

- El despliegue de Vercel y la CI de GitHub Actions son comprobaciones independientes: Vercel no espera a la CI. Con la protección de `main` (tras el Sprint 0) solo llegará a producción lo que la haya aprobado.
- Al crear la aplicación Next.js (Sprint 0) se elimina `vercel.json` o se actualiza, y se retira `sitio/`.
- Las claves de Supabase se configuran como variables de entorno en Vercel; nunca en el repositorio. Las vistas previas usan solo datos simulados.

## Actualización (PLT-01)

Con la aplicación inicializada, Vercel construye Next.js (`vercel.json` solo declara el framework). Se retiró `sitio/`: la portada pasó a `src/app/` y el prototipo a `public/prototipo/`, que conserva la URL `/prototipo`.

