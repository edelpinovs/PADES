# Proceso Scrum adaptado

## Roles: una sola persona

El tesista cubre todos los roles del proyecto. La directora de tesis y el cliente consultan la documentación y opinan; no operan el repositorio. Ver la [guía de consulta](Guia-de-consulta).

| Rol | Cuándo se ejerce | Evidencia que deja |
|---|---|---|
| Product Owner | planeación y refinamiento | backlog priorizado, criterios de aceptación |
| Gestor del proyecto | inicio y cierre de sprint | tablero, velocidad, riesgos |
| Scrum Master | retrospectiva y bloqueos | acta del sprint, issues de problema |
| Analista y arquitecto | antes de construir | requisitos, ADR, modelo de datos |
| Desarrollador | durante el sprint | ramas, commits, pull requests |
| QA | antes de cerrar cada issue | pruebas en CI, lista de Terminado, defectos |

Como quien desarrolla también prueba, el control no depende de la revisión de otra persona: se apoya en criterios escritos antes de programar, pruebas automatizadas en CI, la compuerta E4 y las pruebas con usuarios (E3 y E5).

## Eventos

| Evento | Adaptación |
|---|---|
| Daily | Bitácora personal |
| Planeación | Inicio de cada sprint |
| Revisión | Demostración a responsables PADES, CGAI y directora (episodio E3) |
| Retrospectiva | En el acta del sprint |

Sprints de dos semanas, MoSCoW, backlog de problemas y sprint final de endurecimiento. Las definiciones de Listo y de Terminado están en `CONTRIBUTING.md`.

## Criterio de recorte

Si al cerrar el **sprint 2** la velocidad es menor al **80 %** de lo planeado, sin tocar historias Must:

1. Diferir historias Should y Could.
2. Limitar reportes a dos predefinidos: cobertura por área y estado de constancias.
3. Limitar el portafolio a carga y revisión.

Cada recorte se registra en un ADR y se reporta en la tesis.

> Dos puntos por resolver en F2: el reporte de estado de constancias (RF17) es Should pero el paso 2 lo conserva; la bitácora (RF22) es Should pero RNF10 la exige. Conviene subir ambos a Must o acotar el criterio.
