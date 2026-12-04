-- Catálogos (RF20) y reglas que el esquema hace cumplir (RF02, RF05, RF07).
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

select is((select count(*)::int from public.area), 6, 'hay 6 áreas');
select is((select count(*)::int from public.saber), 25, 'hay 25 saberes');
select is((select count(*)::int from public.tipo_accion), 5, 'hay 5 tipos de acción');
select results_eq(
  $$ select count(*)::int from public.saber group by area_id order by area_id $$,
  $$ values (4), (3), (5), (3), (6), (4) $$,
  'los saberes se reparten por área como en las reglas'
);

-- Datos simulados
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'facilitador@example.test'),
  ('00000000-0000-0000-0000-000000000002', 'docente@example.test');
insert into public.usuario (id, nombre, correo)
  select id, 'Persona simulada', email from auth.users
  where email like '%@example.test';
insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado');

prepare accion(uuid, int) as
  insert into public.accion_formativa
    (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin, creada_por)
  select $1, id, 1, 1, 'Acción simulada', $2, 'virtual', '2027-03-01', '2027-03-31',
         '00000000-0000-0000-0000-000000000001'
  from public.centro where clave = 'SIM';

select throws_ok($$ execute accion('10000000-0000-0000-0000-000000000019', 19) $$, '23514', null, '19 horas se rechazan');
select lives_ok($$ execute accion('10000000-0000-0000-0000-000000000020', 20) $$, '20 horas se aceptan');

prepare grupo(uuid, text, int, text) as
  insert into public.grupo (id, accion_id, nombre, facilitador_id, cupo, justificacion_cupo)
  values ($1, '10000000-0000-0000-0000-000000000020', $2,
          '00000000-0000-0000-0000-000000000001', $3, $4);

select throws_ok($$ execute grupo(gen_random_uuid(), 'A', 19, null) $$, '23514', null, 'cupo 19 sin justificación se rechaza');
select throws_ok($$ execute grupo(gen_random_uuid(), 'B', 31, '  ') $$, '23514', null, 'cupo 31 con justificación vacía se rechaza');
select lives_ok($$ execute grupo('20000000-0000-0000-0000-000000000001', 'C', 20, null) $$, 'cupo 20 se acepta');

insert into public.inscripcion (id, grupo_id, docente_id) values
  ('30000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
   '00000000-0000-0000-0000-000000000002');

select throws_ok(
  $$ insert into public.inscripcion (grupo_id, docente_id)
     values ('20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000002') $$,
  '23505', null, 'no se duplica una inscripción'
);

insert into public.calificacion (inscripcion_id, valor, capturada_por) values
  ('30000000-0000-0000-0000-000000000001', 79, '00000000-0000-0000-0000-000000000001');
select is((select acreditado from public.calificacion), false, '79 no acredita');
update public.calificacion set valor = 80;
select is((select acreditado from public.calificacion), true, '80 acredita');

select * from finish();
rollback;
