# Cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Sin publicar]

### Añadido
- Estructura del repositorio, documentación base, wiki y backlog como código.
- Configuración de Supabase, conexión documentada con el proyecto alojado y prueba de RLS en el esquema público.
- Modelo de datos inicial con RLS activada y catálogos de 6 áreas, 25 saberes y 5 tipos de acción.
- Pruebas de restricciones del esquema y de acceso denegado sin políticas.
- Matriz de acceso aprobada, políticas RLS por rol y Centro, operaciones controladas y verificación pública de constancias.
- Registro público de cuentas desactivado en la configuración local.
- Prototipo navegable de la interfaz, publicado en `/prototipo`.
- Aplicación Next.js con TypeScript, estructura por módulos, cliente de Supabase, pruebas unitarias y portada.
- Inicio de sesión con correo institucional, panel con los roles propios y cierre tras 30 minutos sin actividad.
- Página 404 en español y versión de Node.js 24 fijada para el equipo local, la CI y Vercel.

### Corregido
- El correo de usuario ya no puede repetirse con otras mayúsculas o con espacios en los extremos.
- El correo de usuario no admite espacios en blanco, tabuladores ni saltos de línea.
- No se puede inscribir con el reporte del grupo enviado o validado, ni validar un reporte con calificaciones pendientes.
- Una acción cancelada ya no admite calificaciones, cambios en el reporte, solicitudes ni constancias.
- Una constancia anulada puede reemitirse; la anulada se conserva.
- Los permisos de facilitador exigen además el rol de instructor.
