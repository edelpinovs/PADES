# Aplicación

```
app/        rutas de Next.js
modules/    registro · seguimiento · portafolio · constancias · reportes · administracion
lib/        cliente de Supabase y utilidades
ui/         componentes compartidos
```

- Importaciones con el alias `@/`, que apunta a `src/`.
- Las pruebas unitarias van junto al código, en archivos `*.test.ts`.
- `lib/supabase` usa solo la clave pública; el acceso lo deciden las políticas RLS. La sesión se renueva y expira por inactividad en `proxy.ts` ([ADR-0004](../docs/adr/0004-autenticacion.md)).
- La compilación se detiene si `NEXT_PUBLIC_SUPABASE_ANON_KEY` contiene una clave secreta.
