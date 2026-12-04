# Prototipo de interfaz (propuesta para F3-05)

Publicado en <https://pades-azure.vercel.app/prototipo/>; la fuente es [`public/prototipo/index.html`](../../public/prototipo/index.html) y también se abre directo en el navegador. Es un solo archivo, con datos simulados que viven solo mientras la página está abierta. Preliminar hasta el recorrido E1.

## Recorrido por escenario

| Escenario | Ver como | Pantallas | Tareas | Requisitos |
|---|---|---|---|---|
| S1 | Responsable, CGAI | Registrar, Validación, Inscripciones | T1–T3 | RF01, RF02, RF04–RF06 |
| S2 | Docente, Instructor | Mis evidencias, Evidencias | T4–T5 | RF10, RF11 |
| S3 | Instructor, Responsable | Calificaciones, Reporte final | T6–T8 | RF07–RF09 |
| S4 | Responsable, CGAI | Expediente, Constancias, SICAT, Reportes | T9–T12 | RF12–RF19 |

La numeración de tareas dentro de cada escenario es una propuesta; confirmarla con el protocolo.

## Color

| Uso | Color | Origen |
|---|---|---|
| Encabezado y menú | `#00427B` a `#002D4B` | sitio de CUValles |
| Banda y botones | `#0F6F86` | variante oscura del turquesa `#148BA6` del sitio |
| Enlaces | `#265986` | sitio de CUValles |
| Pie | `#3F4F59` | sitio de CUValles |
| Error y acción destructiva | `#B12028` | manual de identidad UdeG 2020 |
| Realce y foco | `#FDCF85` | manual de identidad UdeG 2020 |

Colores del sitio medidos en [cuvalles.udg.mx](https://www.cuvalles.udg.mx) el 4 de diciembre de 2026. Los del [manual de 2020](https://udg.mx/sites/default/files/adjuntos/udg.mx_2020_-_manual_imagen_institucional.pdf) se tomaron de un resultado de búsqueda; el manual de 2022 no se pudo leer. **Cotejar con el manual vigente.**

El turquesa `#148BA6` con texto blanco da un contraste de 3.98:1, menor que 4.5:1; por eso se oscurece a `#0F6F86` (5.77:1).

## Tipografía

Archivo Narrow en títulos y menú, Source Sans 3 en el texto (Google Fonts, con alternativas del sistema). La fuente Camber del sitio institucional no se usa por no contar con su licencia.

## Identidad institucional

No se incluyen el escudo ni los logotipos de la Universidad o de CUValles, y cada pantalla declara que no es un sitio oficial. Usarlos requiere autorización.

## Fuera del prototipo

Autenticación, almacenamiento de archivos, lectura real de listas, QR legible y formato definitivo de SICAT.
