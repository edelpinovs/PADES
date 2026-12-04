# Base de datos (Sprint 0)

```
supabase/
  migrations/   esquema versionado
  tests/        pruebas pgTAP de políticas RLS
  seed/         generador de datos simulados
```

## Conectar con el proyecto alojado

Proyecto: `https://gxceoshetyhsdydbbtwa.supabase.co`

```
npx supabase login
npx supabase link --project-ref gxceoshetyhsdydbbtwa
```

Copiar `.env.example` a `.env.local` y completar las claves desde *Project Settings → API Keys*. La clave `service_role` es solo para el servidor y nunca se sube al repositorio.
