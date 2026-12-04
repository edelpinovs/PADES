-- RF05: no se crea dos veces la misma persona.
-- El correo es único sin distinguir mayúsculas ni espacios en los extremos.

alter table public.usuario drop constraint usuario_correo_key;

create unique index usuario_correo_unico on public.usuario (lower(btrim(correo)));
