-- Sin sesión o sin persona registrada, la API no lee ni escribe. Los casos por rol están en 04.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

set local role anon;
select throws_ok($$ select * from public.area $$, '42501', null, 'anon no lee las áreas');
select throws_ok(
  $$ insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado') $$,
  '42501', null, 'anon no escribe');

reset role;
set local role authenticated;
select is_empty($$ select * from public.area $$, 'una sesión sin persona registrada no lee las áreas');
select throws_ok(
  $$ insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado') $$,
  '42501', null, 'una sesión sin persona registrada no escribe');

reset role;
select * from finish();
rollback;
