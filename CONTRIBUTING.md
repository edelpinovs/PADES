# Guía de trabajo

El tesista es la única persona que opera el proyecto: gestiona, analiza, desarrolla y hace QA. Cada cambio deja evidencia para la tesis. La directora y el cliente consultan la documentación ([guía de consulta](wiki/Guia-de-consulta.md)).

## Cambio de sombrero: QA

Antes de fusionar, se revisa el pull request como QA y no como autor: recorrer cada criterio de aceptación, probar el caso denegado por rol y Centro, y registrar como defecto lo que falle.

## Flujo

1. Todo trabajo parte de un issue con criterios de aceptación.
2. Rama corta desde `main`: `feat/RF01-registro-accion`, `fix/45-cupo`, `docs/F1-09-bpmn`.
3. Commits [Conventional Commits](https://www.conventionalcommits.org/es/): `feat(registro): valida cupo de 20 a 30`.
4. Pull request con `Closes #n` y la plantilla completa, aunque la autorrevisión sea propia.
5. CI en verde y fusión con *squash*.

## Tablero

`Backlog → Listo → En progreso → En revisión → Hecho` (más `Bloqueado`). Máximo dos elementos en progreso.

## Definición de Listo

- Criterios de aceptación verificables, fuente trazada, prioridad MoSCoW y puntos.
- Sin dependencias externas pendientes.

## Definición de Terminado

- Criterios de aceptación cumplidos.
- Pruebas automatizadas aprobadas, incluidas las RLS permitidas y denegadas si toca datos.
- Revisión registrada y matriz regla–requisito–prueba actualizada.
- Decisiones relevantes en un [ADR](docs/adr/README.md).

## Base de datos

- El esquema solo cambia mediante migraciones en `supabase/migrations`.
- Toda tabla nueva nace con RLS activado y sus pruebas.

## Versiones

| Etiqueta | Momento |
|---|---|
| `v0.N.0` | Cierre del sprint N |
| `v1.0.0-rc.1` | Versión candidata (endurecimiento) |
| `v1.0.0` | Compuerta E4 aprobada |
| `v1.x.y` | Correcciones durante el piloto, registradas en CHANGELOG |

## Privacidad

Nunca se suben datos reales, notas de entrevista, consentimientos, nombres de participantes ni secretos. Las actas usan seudónimos y roles. No se ingresan datos reales en herramientas de inteligencia artificial.
