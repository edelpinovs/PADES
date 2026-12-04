-- A2 · Casos permitidos y denegados de docs/arquitectura/matriz-de-acceso.md.
-- Datos simulados.
begin;
create extension if not exists pgtap with schema extensions;
select * from no_plan();

-- Personas: 1 CGAI, 2 responsable X, 3 responsable Y, 4 instructor, 5 y 6 docentes,
-- 7 responsable X e instructor, 8 inactiva, 9 sin rol.
insert into auth.users (id, email)
select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, 'p' || n || '@example.test'
from generate_series(1, 9) n;
insert into public.usuario (id, nombre, correo, activo)
select id, 'Persona simulada ' || split_part(email, '@', 1), email, email <> 'p8@example.test'
from auth.users where email ~ '^p[0-9]@example[.]test$';

insert into public.centro (id, clave, nombre) overriding system value
values (901, 'SIMX', 'Centro simulado X'), (902, 'SIMY', 'Centro simulado Y');

insert into public.asignacion_rol (usuario_id, rol, centro_id)
select ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, r::public.rol, c
from (values (1, 'cgai', null), (2, 'responsable_pades', 901), (3, 'responsable_pades', 902),
             (4, 'instructor', 901), (5, 'docente', 901), (6, 'docente', 901),
             (7, 'responsable_pades', 901), (7, 'instructor', 901), (8, 'docente', 901)) v(n, r, c);

insert into public.accion_formativa
  (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin, estado, creada_por)
select ('10000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, c, 1, 1,
       'Acción simulada ' || n, 20, 'virtual', d::date, d::date + 30, e::public.estado_accion,
       ('00000000-0000-0000-0000-0000000000' || case when c = 902 then '03' else '02' end)::uuid
from (values (1, 901, 'aprobada', '2027-03-01'), (2, 901, 'aprobada', '2027-03-01'),
             (3, 901, 'en_validacion', '2027-03-01'), (4, 902, 'borrador', '2027-03-01'),
             (5, 901, 'borrador', '2020-03-01')) v(n, c, e, d);

insert into public.grupo (id, accion_id, nombre, facilitador_id, cupo, justificacion_cupo) values
  ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'G1',
   '00000000-0000-0000-0000-000000000004', 25, null),
  ('20000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000002', 'G2',
   '00000000-0000-0000-0000-000000000007', 25, null),
  ('20000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000001', 'G3',
   '00000000-0000-0000-0000-000000000004', 1, 'Excepción simulada');
insert into public.inscripcion (id, grupo_id, docente_id) values
  ('30000000-0000-0000-0000-000000000005', '20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000005'),
  ('30000000-0000-0000-0000-000000000006', '20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000006'),
  ('30000000-0000-0000-0000-000000000007', '20000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000005');

-- Cambia a la sesión de la persona n. Llamar siempre después de «reset role».
create function pg_temp.como(n int) returns void language sql as $f$
  select set_config('request.jwt.claims', json_build_object('sub',
    '00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
  select set_config('role', 'authenticated', true);
$f$;

-- CA-01 · sin sesión
select is_empty(
  $q$ select relname::text from pg_class
      where relnamespace = 'public'::regnamespace and relkind in ('r', 'v', 'm')
        and has_table_privilege('anon', oid, 'select, insert, update, delete') $q$,
  'CA-01 anon no tiene permisos sobre ninguna tabla');
select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($q$ select * from public.usuario $q$, '42501', null, 'CA-01 anon no lee personas');
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000006') $q$,
  '42501', null, 'CA-01 anon no ejecuta operaciones');

-- CA-04 · inactiva o sin rol
reset role; select pg_temp.como(8);
select is_empty($q$ select * from public.usuario $q$, 'CA-04 una persona inactiva no lee sus datos');
select is_empty($q$ select * from public.area $q$, 'CA-04 una persona inactiva no lee catálogos');
reset role; select pg_temp.como(9);
select is_empty($q$ select * from public.usuario $q$, 'CA-04 una persona sin rol no lee sus datos');

-- CA-05 a CA-08 · alcance por Centro
reset role; select pg_temp.como(2);
select lives_ok($q$ insert into public.accion_formativa
  (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin)
  values ('10000000-0000-0000-0000-000000000011', 901, 1, 1, 'Nueva', 20, 'virtual', '2027-04-01', '2027-04-30') $q$,
  'CA-05 responsable X crea una acción en X');
select is((select creada_por from public.accion_formativa where id = '10000000-0000-0000-0000-000000000011'),
  '00000000-0000-0000-0000-000000000002'::uuid, 'la base escribe quién creó la acción');
select throws_ok($q$ insert into public.accion_formativa
  (centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin)
  values (902, 1, 1, 'Ajena', 20, 'virtual', '2027-04-01', '2027-04-30') $q$,
  '42501', null, 'CA-06 responsable X no crea en Y');
select throws_ok($q$ update public.accion_formativa set estado = 'aprobada'
  where id = '10000000-0000-0000-0000-000000000011' $q$,
  '42501', null, 'responsable no cambia el estado directamente');
reset role; select pg_temp.como(3);
select is_empty($q$ select * from public.accion_formativa where centro_id = 901 $q$, 'CA-07 responsable Y no ve acciones de X');
select is_empty($q$ select * from public.inscripcion $q$, 'CA-07 responsable Y no ve inscripciones de X');
reset role; select pg_temp.como(1);
select is((select count(distinct centro_id)::int from public.accion_formativa where centro_id in (901, 902)), 2,
  'CA-08 la CGAI ve ambos Centros');
reset role; select pg_temp.como(5);
select is((select count(*)::int from public.accion_formativa), 2, 'un docente ve solo las acciones donde está inscrito');

-- CA-09 y CA-10 · dictamen
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.dictaminar('10000000-0000-0000-0000-000000000003', 'aprobada', true, true, true, true, true, true) $q$,
  '42501', null, 'CA-09 un responsable no dictamina');
reset role; select pg_temp.como(1);
select lives_ok($q$ select public.dictaminar('10000000-0000-0000-0000-000000000003', 'aprobada', true, true, true, true, true, true) $q$,
  'CA-10 la CGAI dictamina una acción en validación');
select is((select estado::text from public.accion_formativa where id = '10000000-0000-0000-0000-000000000003'),
  'aprobada', 'el dictamen cambia el estado');
select throws_ok($q$ select public.dictaminar('10000000-0000-0000-0000-000000000003', 'aprobada', true, true, true, true, true, true) $q$,
  '23514', null, 'no se dictamina dos veces');
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.enviar_a_validacion('10000000-0000-0000-0000-000000000005') $q$,
  '23514', null, 'CP-RF04-04 no se envía una acción ya iniciada');
select lives_ok($q$ select public.enviar_a_validacion('10000000-0000-0000-0000-000000000011') $q$,
  'una acción futura se envía a validación');

-- CA-11 a CA-13 · calificaciones e inscripción
reset role; select pg_temp.como(4);
select lives_ok($q$ insert into public.calificacion (inscripcion_id, valor) values
  ('30000000-0000-0000-0000-000000000005', 90), ('30000000-0000-0000-0000-000000000006', 60) $q$,
  'CA-11 el instructor califica en su grupo');
select throws_ok($q$ insert into public.calificacion (inscripcion_id, valor) values ('30000000-0000-0000-0000-000000000007', 90) $q$,
  '42501', null, 'CA-12 el instructor no califica en un grupo ajeno');
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000004') $q$,
  '23514', null, 'CA-13 quien facilita no se inscribe y por tanto no se califica');
select lives_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000005') $q$,
  'el responsable inscribe dentro del cupo');
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000006') $q$,
  '23514', null, 'CP-RF05-03 no se supera el cupo');
select is((select count(*)::int from public.buscar_usuario_por_correo('P6@example.test')), 1,
  'el responsable busca por correo exacto');
reset role; select pg_temp.como(3);
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000003') $q$,
  '42501', null, 'responsable Y no inscribe en X');
reset role; select pg_temp.como(5);
select throws_ok($q$ select * from public.buscar_usuario_por_correo('p6@example.test') $q$,
  '42501', null, 'un docente no busca personas');

-- CA-15 a CA-17 · portafolio
select lives_ok($q$ insert into public.evidencia (inscripcion_id, nombre, ruta_archivo)
  values ('30000000-0000-0000-0000-000000000005', 'Evidencia', 'sim/5.pdf') $q$,
  'CA-15 el docente carga una evidencia propia');
select throws_ok($q$ insert into public.evidencia (inscripcion_id, nombre, ruta_archivo)
  values ('30000000-0000-0000-0000-000000000006', 'Ajena', 'sim/6.pdf') $q$,
  '42501', null, 'CA-16 el docente no carga evidencia ajena');
reset role; select pg_temp.como(6);
select is_empty($q$ select * from public.evidencia $q$, 'CA-16 el docente no ve evidencia ajena');
reset role; select pg_temp.como(4);
select lives_ok($q$ insert into public.revision (evidencia_id, resultado)
  select id, 'aceptada' from public.evidencia where ruta_archivo = 'sim/5.pdf' $q$,
  'el instructor revisa evidencia de su grupo');
reset role; select pg_temp.como(5);
delete from public.evidencia where ruta_archivo = 'sim/5.pdf';
select is((select count(*)::int from public.evidencia where ruta_archivo = 'sim/5.pdf'), 1,
  'una evidencia revisada no se borra');
update public.calificacion set valor = 100 where inscripcion_id = '30000000-0000-0000-0000-000000000005';
select is((select valor from public.calificacion where inscripcion_id = '30000000-0000-0000-0000-000000000005'),
  90.00, 'CA-17 el docente no modifica su calificación');

-- CA-18, CA-14 y CA-19 · reporte final
reset role; select pg_temp.como(4);
select lives_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000001') $q$, 'el instructor envía el reporte');
reset role; select pg_temp.como(1);
select throws_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000001') $q$,
  '42501', null, 'la CGAI no valida un reporte ordinario');
reset role; select pg_temp.como(2);
select lives_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000001') $q$,
  'CA-18 responsable X valida un reporte de X');
reset role; select pg_temp.como(4);
update public.calificacion set valor = 95 where inscripcion_id = '30000000-0000-0000-0000-000000000005';
select is((select valor from public.calificacion where inscripcion_id = '30000000-0000-0000-0000-000000000005'),
  90.00, 'CA-14 con el reporte validado no se cambia la calificación');
select throws_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000001') $q$,
  '23514', null, 'un reporte validado no se reenvía');
reset role; select pg_temp.como(7);
select lives_ok($q$ insert into public.calificacion (inscripcion_id, valor) values ('30000000-0000-0000-0000-000000000007', 85) $q$,
  'quien es responsable e instructor califica su grupo');
select lives_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000002') $q$, 'y envía su reporte');
select throws_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000002') $q$,
  '42501', null, 'CA-19 no valida el reporte que envió');
reset role; select pg_temp.como(1);
select lives_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000002') $q$, 'D12 la CGAI valida en ese caso');

-- CA-20 a CA-22, CA-02 y CA-03 · constancias
reset role; select pg_temp.como(2);
select lives_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000005') $q$,
  'CA-20 responsable X emite a un acreditado');
select throws_ok($q$ select public.emitir_constancia('30000000-0000-0000-0000-000000000006') $q$,
  '23514', null, 'CA-21 no se emite a un no acreditado');
select throws_ok($q$ insert into public.constancia_soporte (inscripcion_id, codigo, emitida_por)
  values ('30000000-0000-0000-0000-000000000007', gen_random_uuid(), '00000000-0000-0000-0000-000000000002') $q$,
  '42501', null, 'CA-22 no se inserta una constancia con un código elegido');
select lives_ok($q$ insert into public.solicitud_constancias (accion_id) values ('10000000-0000-0000-0000-000000000002') $q$,
  'el responsable integra la solicitud con los reportes validados');
select lives_ok($q$ update public.solicitud_constancias set estado = 'enviada'
  where accion_id = '10000000-0000-0000-0000-000000000002' $q$, 'y la marca como enviada');
reset role;
select set_config('prueba.codigo', codigo::text, true) from public.constancia_soporte
  where inscripcion_id = '30000000-0000-0000-0000-000000000005';
select set_config('request.jwt.claims', '', true);
set local role anon;
select results_eq(
  $q$ select nombre, horas::int, anulada from public.verificar_constancia(current_setting('prueba.codigo')::uuid) $q$,
  $q$ values ('Persona simulada p5'::text, 20, false) $q$,
  'CA-02 sin sesión se verifica un código existente');
select is_empty($q$ select * from public.verificar_constancia(gen_random_uuid()) $q$,
  'CA-03 un código inexistente no se encuentra');
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.anular_constancia('30000000-0000-0000-0000-000000000005', 'Motivo simulado') $q$,
  '42501', null, 'D9 un responsable no anula');
reset role; select pg_temp.como(1);
select lives_ok($q$ select public.anular_constancia('30000000-0000-0000-0000-000000000005', 'Motivo simulado') $q$,
  'D9 la CGAI anula con motivo');
reset role; select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select anulada from public.verificar_constancia(current_setting('prueba.codigo')::uuid)), true,
  'la verificación informa la anulación');

-- CA-23 a CA-25 · roles y catálogos
reset role; select pg_temp.como(1);
select lives_ok($q$ insert into public.asignacion_rol (usuario_id, rol) values ('00000000-0000-0000-0000-000000000006', 'instructor') $q$,
  'CA-23 la CGAI asigna un rol a otra persona');
select throws_ok($q$ insert into public.asignacion_rol (usuario_id, rol, centro_id)
  values ('00000000-0000-0000-0000-000000000001', 'responsable_pades', 901) $q$,
  '42501', null, 'CA-24 la CGAI no se asigna un rol');
reset role; select pg_temp.como(2);
select throws_ok($q$ insert into public.asignacion_rol (usuario_id, rol) values ('00000000-0000-0000-0000-000000000002', 'cgai') $q$,
  '42501', null, 'CA-24 un responsable no se asigna un rol');
select throws_ok($q$ insert into public.area (id, nombre) values (99, 'Área simulada') $q$,
  '42501', null, 'CA-25 un responsable no crea catálogos');
update public.area set nombre = 'Cambiada' where id = 1;
select is((select nombre from public.area where id = 1), 'Pedagógica-didáctica', 'CA-25 un responsable no modifica catálogos');

-- H8 · inscripción y validación según el estado del reporte. Cada caso usa su propio grupo.
reset role;
insert into public.accion_formativa
  (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin, estado, creada_por)
select ('10000000-0000-0000-0000-0000000000' || n)::uuid, 901, 1, 1, 'Acción simulada ' || n, 20, 'virtual',
       '2027-03-01', '2027-03-31', 'aprobada', '00000000-0000-0000-0000-000000000002'
from unnest(array['21', '22', '23', '24']) n;
insert into public.grupo (id, accion_id, nombre, facilitador_id, cupo)
select ('20000000-0000-0000-0000-0000000000' || n)::uuid, ('10000000-0000-0000-0000-0000000000' || n)::uuid,
       'G' || n, '00000000-0000-0000-0000-000000000004', 25
from unnest(array['21', '22', '23', '24']) n;
insert into public.inscripcion (grupo_id, docente_id)
values ('20000000-0000-0000-0000-000000000021', '00000000-0000-0000-0000-000000000006');
insert into public.reporte_final (grupo_id, estado, enviado_en, enviado_por, validado_por, validado_en)
select ('20000000-0000-0000-0000-0000000000' || n)::uuid, e::public.estado_reporte, now(),
       '00000000-0000-0000-0000-000000000004', v::uuid, case when v is not null then now() end
from (values ('21', 'enviado', null), ('22', 'enviado', null),
             ('23', 'validado', '00000000-0000-0000-0000-000000000002'), ('24', 'devuelto', null)) t(n, e, v);

select pg_temp.como(2);
select throws_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000021') $q$,
  '23514', null, 'H8 no se valida un reporte con calificaciones pendientes');
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000022', '00000000-0000-0000-0000-000000000006') $q$,
  '23514', null, 'H8 no se inscribe con el reporte enviado');
select throws_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000023', '00000000-0000-0000-0000-000000000006') $q$,
  '23514', null, 'H8 no se inscribe con el reporte validado');
select lives_ok($q$ select public.inscribir('20000000-0000-0000-0000-000000000024', '00000000-0000-0000-0000-000000000006') $q$,
  'con el reporte devuelto sí se inscribe');

-- RF09 · salida de un reporte enviado con pendientes: devolver, calificar y reenviar (grupo G21).
reset role; select pg_temp.como(4);
select throws_ok($q$ select public.devolver_reporte('20000000-0000-0000-0000-000000000021', 'Observación simulada') $q$,
  '42501', null, 'quien envió no devuelve su reporte');
reset role; select pg_temp.como(2);
select throws_ok($q$ select public.devolver_reporte('20000000-0000-0000-0000-000000000021', '  ') $q$,
  '23514', null, 'la devolución exige observaciones');
select lives_ok($q$ select public.devolver_reporte('20000000-0000-0000-0000-000000000021', 'Observación simulada') $q$,
  'el responsable devuelve el reporte');
select results_eq(
  $q$ select estado::text, observaciones from public.reporte_final
      where grupo_id = '20000000-0000-0000-0000-000000000021' $q$,
  $q$ values ('devuelto'::text, 'Observación simulada'::text) $q$,
  'el reporte queda devuelto con sus observaciones');
reset role; select pg_temp.como(4);
select lives_ok($q$ insert into public.calificacion (inscripcion_id, valor)
  select id, 85 from public.inscripcion where grupo_id = '20000000-0000-0000-0000-000000000021' $q$,
  'tras la devolución se capturan las calificaciones pendientes');
select lives_ok($q$ select public.enviar_reporte('20000000-0000-0000-0000-000000000021') $q$,
  'el reporte devuelto se reenvía');
reset role; select pg_temp.como(2);
select lives_ok($q$ select public.validar_reporte('20000000-0000-0000-0000-000000000021') $q$,
  'el reporte reenviado y completo se valida');

reset role;
select * from finish();
rollback;
