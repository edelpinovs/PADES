# Aplicación

```
app/        rutas de Next.js
modules/    registro · seguimiento · portafolio · constancias · reportes · administracion
lib/        cliente de Supabase y utilidades
ui/         componentes compartidos
```

- Importaciones con el alias `@/`, que apunta a `src/`.
- Las pruebas unitarias van junto al código, en archivos `*.test.ts`.
- `lib/supabase` usa solo la clave pública; el acceso lo deciden las políticas RLS. La renovación de sesión llegará con la autenticación (RNF02).
- La compilación se detiene si `NEXT_PUBLIC_SUPABASE_ANON_KEY` contiene una clave secreta.
