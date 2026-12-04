# Seguridad y privacidad

## Reportar una vulnerabilidad

No abras un issue público. Usa **Security → Report a vulnerability** en este repositorio.

## Reglas

- Sin secretos en el repositorio: variables en `.env.local` (ver `.env.example`) y en *GitHub Secrets*.
- La clave `service_role` de Supabase nunca llega al navegador.
- RLS activado en todas las tablas; un solo acceso indebido reprueba la compuerta E4.
- Ambientes de prueba solo con datos simulados.
- El tratamiento de datos personales se sujeta a la ley de protección de datos personales en posesión de sujetos obligados del Estado de Jalisco y al aviso de privacidad universitario.
- La carpeta `privado/` está excluida de Git; aun así, los datos del estudio se resguardan cifrados fuera de este directorio.
