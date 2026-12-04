-- Ninguna tabla del esquema público puede quedar sin seguridad a nivel de fila.
begin;
create extension if not exists pgtap with schema extensions;
select plan(1);

select is_empty(
  $$ select tablename::text from pg_tables where schemaname = 'public' and not rowsecurity $$,
  'todas las tablas de public tienen RLS activada'
);

select * from finish();
rollback;
