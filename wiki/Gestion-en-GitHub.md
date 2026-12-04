# Gestión en GitHub

## Jerarquía

`Épica` → sub-issues (historias y tareas). El hito marca la fase o sprint; el Project reúne todo.

## Campos del Project

Status · Fase · Sprint · MoSCoW · Módulo · Objetivo · Puntos · Inicio · Fin

## Vistas

[Abrir el tablero](https://github.com/users/edelpinovs/projects/3)

| Vista | Diseño | Filtro o configuración | Estado |
|---|---|---|---|
| Pendiente inmediato | Board | Listo, En progreso, En revisión y Bloqueado | creada |
| Tablero del sprint | Board | `sprint:S0`; cambiar al sprint vigente en cada planeación | creada |
| Backlog priorizado | Table | `-status:Hecho`; falta agrupar por MoSCoW | creada |
| Roadmap | Roadmap | fechas Inicio y Fin | creada |
| Bloqueos externos | Table | `label:dependencia-externa -status:Hecho` | creada |
| Por objetivo | Table | agrupar por Objetivo | por crear |
| Defectos | Table | `label:tipo:defecto` | crear con el primer defecto |

## Automatizaciones (Project → Workflows)

- Elemento añadido → `Backlog`
- Issue cerrado o PR fusionado → `Hecho`
- Auto-add de issues nuevos del repositorio

## Ritmo

- Lunes de inicio de sprint: planeación, mover a `Listo`.
- Viernes de cierre: revisión, acta, etiqueta de versión, velocidad.
- Mensual: revisar [riesgos](Riesgos) y matriz regla–requisito.

## Protección de `main`

Activa desde el 3 de diciembre de 2026: pull request obligatorio, fusión solo con *squash*, comprobaciones de CI y Vercel en verde, conversaciones resueltas, sin *force push* ni borrado. No se exigen aprobaciones: GitHub no permite aprobar un PR propio y el proyecto lo opera una sola persona.

## Cómo apruebo un pull request

1. Abrir el PR y revisar *Files changed*.
2. Revisar como QA: criterios de aceptación, comprobaciones en verde y vista previa de Vercel.
3. Dejar la revisión como comentario (*Review changes → Comment*).
4. **Squash and merge**. Fusionar es la aprobación; queda registrada con fecha y autor.
