# Roles y permisos (preliminar)

| Operación | Docente | Instructor | Responsable PADES (su Centro) | CGAI (toda la Red) |
|---|---|---|---|---|
| Catálogos | — | — | — | Administra |
| Acción formativa y planeación | — | Carga planeación | Registra | Valida |
| Inscripciones | — | — | Inscribe | Consulta |
| Cargar evidencias | Las propias | — | — | — |
| Revisar evidencias | Consulta propias | Revisa sus grupos | Consulta | Consulta |
| Calificaciones y reporte | — | Captura y firma | Revisa y valida | Consulta |
| Expediente y solicitud | — | — | Integra y solicita | Recibe |
| Constancias de soporte | Descarga propias | — | Genera | Consulta |
| Reportes | Su trayecto | Sus grupos | Su Centro | Toda la Red |

El detalle por tabla, las decisiones y los casos de prueba están en la [matriz de acceso](https://github.com/edelpinovs/PADES/blob/main/docs/arquitectura/matriz-de-acceso.md), implementada con políticas RLS. Sigue siendo preliminar hasta E1.

> La administración de usuarios (RF21) no figura en la matriz preliminar. Solo la CGAI la ejerce en la primera versión; confirmar en E1.
