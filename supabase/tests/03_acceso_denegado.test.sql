-- Sin políticas RLS, la API no lee ni escribe. Los casos permitidos llegan con F3-03.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

set local role anon;
select is_empty($$ select * from public.area $$, 'anon no lee las áreas');
select throws_ok(
  $$ insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado') $$,
  '42501', null, 'anon no escribe');

reset role;
set local role authenticated;
select is_empty($$ select * from public.area $$, 'un usuario autenticado sin políticas no lee las áreas');
select throws_ok(
  $$ insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado') $$,
  '42501', null, 'un usuario autenticado sin políticas no escribe');

reset role;
select * from finish();
rollback;
