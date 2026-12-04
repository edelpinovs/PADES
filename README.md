# PADES · Sistema web de gestión del programa de formación docente

Sistema web integrado para la gestión del **Programa para la Actualización y el Desarrollo Profesional Docente (PADES)** de la Universidad de Guadalajara. Proyecto de tesis de la Maestría en Ingeniería de Software (CUValles).

> **Prototipo académico.** No sustituye al sistema institucional SICAT ni emite constancias oficiales, que expide la CGAI. No es un producto oficial de la Universidad de Guadalajara.

## El problema

Cada Centro Universitario registra, da seguimiento e integra evidencias con herramientas propias y después vuelve a capturar en el sistema institucional. El resultado preliminar, por confirmar en el diagnóstico: doble captura, evidencias desvinculadas del expediente y reportes estadísticos hechos a mano.

## La solución

| Módulo | Qué hace |
|---|---|
| Registro | Acciones formativas, validación de la CGAI, inscripciones |
| Seguimiento | Calificaciones, acreditación y reporte final |
| Portafolio | Evidencias con revisión y retroalimentación |
| Constancias de soporte | Expediente, constancias verificables con QR, intercambio con SICAT |
| Reportes estadísticos | Trayecto docente, cobertura por área, históricos |

Roles: docente, instructor, responsable PADES (su Centro) y CGAI (toda la Red).

## Tecnología

Next.js (React, TypeScript) · Supabase (PostgreSQL, Auth, RLS) · GitHub Actions · Vercel ([sitio](https://pades-azure.vercel.app)). Ver [ADR-0001](docs/adr/0001-nextjs-sobre-supabase.md).

## Estado

| Fase | Periodo | Estado |
|---|---|---|
| P0 Protocolo y avances | nov – dic 2026 | En curso |
| F1 Diagnóstico y línea base | dic 2026 – ene 2027 | Pendiente |
| F2–F3 Requisitos y diseño | ene – mar 2027 | Pendiente |
| F4–F5 Construcción y demostración | mar – jun 2027 | Pendiente |
| F6–F7 Evaluación y tesis | jun – dic 2027 | Pendiente |

La base de datos tiene modelo, reglas y acceso por rol. La aplicación permite iniciar sesión y ver los roles propios (RNF02); todavía no tiene pantallas de negocio.

## Estructura del repositorio

```
.github/      plantillas de issues y PR, CI, Dependabot
public/       archivos estáticos, incluido el prototipo de interfaz
docs/         ADR, arquitectura, requisitos, diagnóstico, evaluación, actas, bitácora
src/          aplicación Next.js, organizada por módulo
supabase/     migraciones, pruebas RLS y datos simulados
tests/        pruebas de extremo a extremo y de desempeño
tools/github/ backlog como código y scripts de publicación
wiki/         fuente de la wiki de GitHub
```

## Ejecutar en local

Requiere Node.js 24 (fijado en `.nvmrc`; Vercel y la CI usan la misma versión).

```sh
npm ci
cp .env.example .env.local   # solo si vas a conectar con Supabase
npm run dev                  # http://localhost:3000
```

Antes de abrir un pull request: `npm run lint`, `npm run typecheck`, `npm test` y `npm run build`.

## Para dirección de tesis y cliente

Toda la documentación se puede consultar sin cuenta de GitHub. Empieza por la [guía de consulta](wiki/Guia-de-consulta.md) o ve el [tablero](https://github.com/users/edelpinovs/projects/3).

## Gestión

- Responsable único: el tesista (gestión, análisis, desarrollo y QA).
- Metodología: ciencia del diseño (DSRM), Scrum adaptado a una persona y evaluación FEDS.
- Backlog: issues y GitHub Project, definidos en [tools/github/backlog.py](tools/github/backlog.py).
- Guía de trabajo: [CONTRIBUTING.md](CONTRIBUTING.md).
- Documentación: [wiki/Home.md](wiki/Home.md).

## Datos y privacidad

Este repositorio **no contiene datos personales**. Solo se usan datos simulados. Ver [SECURITY.md](SECURITY.md).

## Autoría

Edel Pino González. Dirección de tesis: Dra. María de Lourdes Ahumada Ruíz.
Licencia aún no definida: todos los derechos reservados.
