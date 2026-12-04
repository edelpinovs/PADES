# Gestión en GitHub

## Jerarquía

`Épica` → sub-issues (historias y tareas). El hito marca la fase o sprint; el Project reúne todo.

## Campos del Project

Status · Fase · Sprint · MoSCoW · Módulo · Objetivo · Puntos · Inicio · Fin

## Vistas (se crean a mano en la interfaz)

| Vista | Diseño | Configuración |
|---|---|---|
| Tablero del sprint | Board | columnas por Status; filtro `sprint:S1` (el vigente) |
| Backlog priorizado | Table | agrupar por MoSCoW; mostrar Puntos y Módulo; filtro `-status:Hecho` |
| Roadmap | Roadmap | fechas Inicio y Fin; agrupar por Fase |
| Por objetivo | Table | agrupar por Objetivo |
| Bloqueos externos | Table | filtro `label:dependencia-externa -status:Hecho` |
| Defectos | Table | filtro `label:tipo:defecto`; ordenar por severidad |

## Automatizaciones (Project → Workflows)

- Elemento añadido → `Backlog`
- Issue cerrado o PR fusionado → `Hecho`
- Auto-add de issues nuevos del repositorio

## Ritmo

- Lunes de inicio de sprint: planeación, mover a `Listo`.
- Viernes de cierre: revisión, acta, etiqueta de versión, velocidad.
- Mensual: revisar [riesgos](Riesgos) y matriz regla–requisito.

## Protección de `main` (tras el Sprint 0)

PR obligatorio, CI obligatoria, historial lineal, sin *force push*. Sin aprobaciones obligatorias: con una sola persona bloquearían la fusión.
