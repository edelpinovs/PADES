-- H9 (acción cancelada), H10 (reemisión tras anular) y H11 (rol instructor). Datos simulados.
begin;
create extension if not exists pgtap with schema extensions;
select * from no_plan();

-- Personas: 1 CGAI, 2 responsable, 4 instructor, 5 y 7 docentes, 6 facilita sin rol instructor.
insert into auth.users (id, email)
select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, 'q' || n || '@example.test'
from unnest(array[1, 2, 4, 5, 6, 7]) n;
insert into public.usuario (id, nombre, correo)
select id, 'Persona simulada ' || split_part(email, '@', 1), email
from auth.users where email ~ '^q[0-9]@example[.]test$';
insert into public.centro (id, clave, nombre) overriding system value values (903, 'SIMZ', 'Centro simulado Z');
insert into public.asignacion_rol (usuario_id, rol, centro_id)
select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, r::public.rol, c
from (values (1, 'cgai', null), (2, 'responsable_pades', 903), (4, 'instructor', 903),
             (5, 'docente', 903), (6, 'docente', 903), (7, 'docente', 903)) v(n, r, c);

-- Un grupo por caso: 41-45 y 50 acciones canceladas, 46 reemisión, 47-49 facilitador sin rol.
insert into public.accion_formativa
  (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin, estado, creada_por)
select ('10000000-0000-0000-0000-0000000000' || n)::uuid, 903, 1, 1, 'Acción simulada ' || n, 20, 'virtual',
       '2027-03-01', '2027-03-31', e::public.estado_accion, '00000000-0000-0000-0000-000000000002'
from (values (41, 'cancelada'), (42, 'cancelada'), (43, 'cancelada'), (44, 'cancelada'), (45, 'cancelada'),
             (46, 'aprobada'), (50, 'cancelada'), (47, 'aprobada'), (48, 'borrador'), (49, 'en_validacion')) v(n, e);
insert into public.grupo (id, accion_id, nombre, facilitador_id, cupo)
select ('20000000-0000-0000-0000-0000000000' || n)::uuid, ('10000000-0000-0000-0000-0000000000' || n)::uuid,
       'G' || n, ('00000000-0000-0000-0000-0000000000' || f)::uuid, 25
from (values (41, '04'), (42, '04'), (43, '04'), (44, '04'), (45, '04'), (46, '04'), (50, '04'),
             (47, '06'), (48, '06'), (49, '01')) v(n, f);
insert into public.inscripcion (id, grupo_id, docente_id)
select ('30000000-0000-0000-0000-0000000000' || i)::uuid, ('20000000-0000-0000-0000-0000000000' || g)::uuid,
       ('00000000-0000-0000-0000-0000000000' || d)::uuid
from (values (41, 41, '05'), (42, 42, '05'), (43, 43, '05'), (44, 44, '05'), (45, 45, '05'),
             (46, 46, '05'), (50, 50, '05'), (47, 47, '05'), (57, 47, '07')) v(i, g, d);
insert into public.calificacion (inscripcion_id, valor, capturada_por)
select ('30000000-0000-0000-0000-0000000000' || i)::uuid, 90, '00000000-0000-0000-0000-000000000004'
from unnest(array[42, 43, 44, 45, 46, 50]) i;
insert into public.reporte_final (grupo_id, estado, enviado_en, enviado_por, validado_por, validado_en)
select ('20000000-0000-0000-0000-0000000000' || n)::uuid, e::public.estado_reporte, now(),
       '00000000-0000-0000-0000-000000000004', v::uuid, case when v is not null then now() end
from (values (43, 'enviado', null), (50, 'enviado', null), (44, 'validado', '00000000-0000-0000-0000-000000000002'),
             (45, 'validado', '00000000-0000-0000-0000-000000000002'),
             (46, 'validado', '00000000-0000-0000-0000-000000000002')) t(n, e, v);
insert into public.solicitud_constancias (accion_id, integrada_por)
values ('10000000-0000-0000-0000-000000000045', '00000000-0000-0000-0000-000000000002');
insert into public.constancia_soporte (inscripcion_id, emitida_por)
values ('30000000-0000-0000-0000-000000000045', '00000000-0000-0000-0000-000000000002');

create function pg_temp.como(n int) returns void language sql as $f$
  select set_config('request.jwt.claims', json_build_object('sub',
    '00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
  select set_config('role', 'authenticated', true);
$f$;

-- H9 · una acción cancelada no avanza
select pg_temp.como(4);
select throws_ok($q$ insert into public.calificacion (inscripcion_id, valor)
  values ('30000000-0000-0000-0000-000000000041', 90) $q$, '42501', null, 'H9 no se califica');
update public.calificacion set valor = 100 where inscripcion_id = '30000000-0000-0000-0000-000000000042';
select is((select valor from public.calificacion where inscripcion_id = '30000000-0000-0000-0000-000000000042'),
  90.00, 'H9 no se cambia una calificación');
select throws_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000042') $q$,
  '23514', null, 'H9 no se envía el reporte');
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000043') $q$,
  '23514', null, 'H9 no se valida el reporte');
select throws_ok($q$ select public.devolver_reporte('20000000-0000-0000-0000-000000000050', 'Observación simulada') $q$,
  '23514', null, 'H9 no se devuelve el reporte');
select throws_ok($q$ insert into public.solicitud_constancias (accion_id)
  values ('10000000-0000-0000-0000-000000000044') $q$, '42501', null, 'H9 no se integra una solicitud');
update public.solicitud_constancias set estado = 'enviada' where accion_id = '10000000-0000-0000-0000-000000000045';
select is((select estado::text from public.solicitud_constancias where accion_id = '10000000-0000-0000-0000-000000000045'),
  'integrando', 'H9 no se envía una solicitud ya integrada');
select throws_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000044') $q$,
  '23514', null, 'H9 no se emite una constancia');
select is((select count(*)::int from public.constancia_soporte where inscripcion_id = '30000000-0000-0000-0000-000000000045'),
  1, 'H9 lo ya emitido se conserva');
reset role; select pg_temp.como(1);
select lives_ok($q$ select public.anular_constancia('30000000-0000-0000-0000-000000000045', 'Motivo simulado') $q$,
  'H9 la CGAI puede anular lo ya emitido');

-- H10 · reemisión tras anular
reset role; select pg_temp.como(2);
select lives_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000046') $q$, 'H10 primera emisión');
select throws_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000046') $q$,
  '23505', null, 'H10 solo una constancia vigente por inscripción');
reset role; select pg_temp.como(1);
select lives_ok($q$ select public.anular_constancia('30000000-0000-0000-0000-000000000046', 'Motivo simulado') $q$,
  'H10 la CGAI anula');
reset role; select pg_temp.como(2);
select lives_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000046') $q$,
  'H10 se emite la constancia corregida');
select results_eq(
  $q$ select count(*)::int, count(distinct codigo)::int, count(*) filter (where anulada_en is null)::int
      from public.constancia_soporte where inscripcion_id = '30000000-0000-0000-0000-000000000046' $q$,
  $q$ values (2, 2, 1) $q$, 'H10 se conserva la anulada y la nueva tiene otro código');

-- H11 · figurar como facilitador no basta sin el rol instructor
reset role; select pg_temp.como(6);
select is_empty($q$ select * from public.grupo where id = '20000000-0000-0000-0000-000000000047' $q$,
  'H11 sin el rol no ve el grupo');
select is_empty($q$ select * from public.inscripcion where grupo_id = '20000000-0000-0000-0000-000000000047' $q$,
  'H11 sin el rol no ve las inscripciones');
select is_empty($q$ select * from public.usuario where id = '00000000-0000-0000-0000-000000000005' $q$,
  'H11 sin el rol no ve a los participantes');
select throws_ok($q$ insert into public.calificacion (inscripcion_id, valor)
  values ('30000000-0000-0000-0000-000000000047', 90) $q$, '42501', null, 'H11 sin el rol no califica');
select throws_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000047') $q$,
  '42501', null, 'H11 sin el rol no envía el reporte');
select throws_ok($q$ select public.adjuntar_planeacion('10000000-0000-0000-0000-000000000048', 'sim/planeacion.pdf') $q$,
  '42501', null, 'H11 sin el rol no adjunta la planeación');
reset role; select pg_temp.como(1);
select throws_ok($q$ select public.dictaminar('10000000-0000-0000-0000-000000000049', 'aprobada', true, true, true, true, true, true) $q$,
  '42501', null, 'H11 quien figura como facilitador no dictamina esa acción, tenga o no el rol');
reset role;
insert into public.asignacion_rol (usuario_id, rol, centro_id)
values ('00000000-0000-0000-0000-000000000006', 'instructor', 903);
select pg_temp.como(6);
select is((select count(*)::int from public.usuario where id = '00000000-0000-0000-0000-000000000005'), 1,
  'H11 con el rol ve a los participantes');
select lives_ok($q$ insert into public.calificacion (inscripcion_id, valor)
  values ('30000000-0000-0000-0000-000000000057', 90) $q$, 'H11 con el rol califica');
select lives_ok($q$ select public.adjuntar_planeacion('10000000-0000-0000-0000-000000000048', 'sim/planeacion.pdf') $q$,
  'H11 con el rol adjunta la planeación');

reset role;
select * from finish();
rollback;
