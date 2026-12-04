<!-- Generado por tools/github/render.py. No editar a mano. -->

# Requisitos

Preliminares hasta la validación E1. El detalle y los criterios de aceptación están en cada issue.

## Funcionales

| ID | Requisito | Módulo | MoSCoW | Sprint | Puntos | Fuente |
|---|---|---|---|---|---|---|
| RF01 | Registrar acción formativa | registro | Must | S1 | 8 | Reglas, incisos e–h; CGAI (2026) |
| RF02 | Validar horas, cupo y facilitador | registro | Must | S1 | 3 | Reglas, incisos f–h |
| RF03 | Adjuntar planeación didáctica | registro | Must | S2 | 3 | Reglas, inciso c |
| RF04 | Validación de la acción por la CGAI | registro | Must | S2 | 5 | CGAI (2026) |
| RF05 | Inscribir docentes en un grupo | registro | Must | S2 | 5 | Problema de doble registro |
| RF06 | Proporción de oferta disciplinar | registro | Should | S2 | 3 | Reglas, inciso d |
| RF07 | Capturar calificaciones y acreditación | seguimiento | Must | S2 | 5 | Reglas, inciso k |
| RF08 | Generar reporte final del curso | seguimiento | Must | S3 | 8 | Reglas, inciso c; CGAI (2026) |
| RF09 | Revisar y validar el reporte final | seguimiento | Must | S3 | 3 | CGAI (2026) |
| RF10 | Cargar evidencias | portafolio | Must | S3 | 5 | Reglas, inciso i; CGAI (2026) |
| RF11 | Revisar y retroalimentar evidencias | portafolio | Must | S3 | 3 | CGAI (2026) |
| RF12 | Integrar expediente y solicitar constancias | constancias | Must | S4 | 8 | Reglas, inciso c; CGAI (2026) |
| RF13 | Constancias de soporte con QR | constancias | Must | S4 | 8 | Brecha B3 |
| RF14 | Archivo de intercambio con SICAT | constancias | Must | S4 | 5 | Alcance (apartado 6) |
| RF15 | Trayecto formativo del docente | reportes | Must | S5 | 5 | Reglas (perfil docente); guía de diagnóstico |
| RF16 | Cobertura por área del perfil | reportes | Must | S5 | 5 | Guía de diagnóstico; CGAI (2026) |
| RF17 | Estado de constancias y plazos | reportes | Should | S5 | 3 | Reglas, inciso c |
| RF18 | Históricos y exportación | reportes | Should | S5 | 5 | Descripción del problema |
| RF19 | Concentrado para el informe técnico anual | reportes | Could | S5 | 3 | Reglas (informe técnico y financiero) |
| RF20 | Administrar catálogos comunes | administración | Must | S1 | 5 | Reglas (perfil docente); CGAI (2026) |
| RF21 | Administrar usuarios, roles y Centro | administración | Must | S1 | 5 | Alcance (roles) |
| RF22 | Bitácora de cambios | administración | Should | S3 | 3 | Trazabilidad (A4); ver RNF10 |

## No funcionales

| ID | Requisito | Característica | Verificación |
|---|---|---|---|
| RNF01 | Confidencialidad por rol y Centro | Seguridad: confidencialidad | A2: 100 % de casos y cero accesos indebidos. |
| RNF02 | Autenticación con correo institucional | Seguridad: autenticidad | Pruebas de autenticación. |
| RNF03 | Tiempo de respuesta | Eficiencia de desempeño | A3: script de tiempos, 30 repeticiones. |
| RNF04 | Capacidad de interacción | Capacidad de interacción | A5: ≥ 80 % de tareas sin ayuda; SUS como referencia. |
| RNF05 | Compatibilidad de navegadores y móvil | Compatibilidad | Pruebas en navegadores. |
| RNF06 | Exactitud de cálculos | Adecuación funcional: exactitud | A4: 100 % de coincidencia. |
| RNF07 | Mantenibilidad | Mantenibilidad | Revisión del repositorio. |
| RNF08 | Interoperabilidad y portabilidad | Flexibilidad e interoperabilidad | Revisión técnica. |
| RNF09 | Privacidad de datos personales | Seguridad: privacidad | Revisión ética. |
| RNF10 | Registro de responsabilidad | Seguridad: responsabilidad | Pruebas de bitácora. |
