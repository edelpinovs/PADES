-- Límites y restricciones del esquema (RF02, RF04, RF05, RF13, RF21).
begin;
create extension if not exists pgtap with schema extensions;
select plan(33);

-- Datos simulados
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'facilitador@example.test'),
  ('00000000-0000-0000-0000-000000000002', 'docente@example.test'),
  ('00000000-0000-0000-0000-000000000003', 'otra@example.test');
insert into public.usuario (id, nombre, correo) values
  ('00000000-0000-0000-0000-000000000001', 'Facilitador simulado', 'facilitador@example.test'),
  ('00000000-0000-0000-0000-000000000002', 'Docente simulado', 'docente@example.test');
insert into public.centro (clave, nombre) values ('SIM', 'Centro simulado');
insert into public.accion_formativa
  (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin, creada_por)
select '10000000-0000-0000-0000-000000000001', id, 1, 1, 'Acción simulada', 20, 'virtual',
       '2027-03-01', '2027-03-31', '00000000-0000-0000-0000-000000000001'
from public.centro where clave = 'SIM';

-- RF05 · persona única (CP-RF05-02)
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', 'docente@example.test') $$,
  '23505', null, 'no se repite el correo');
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', 'Docente@Example.TEST') $$,
  '23505', null, 'no se repite el correo con otras mayúsculas');
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', '  docente@example.test ') $$,
  '23514', null, 'se rechaza un correo con espacios en los extremos');
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', E'docente@example.test	') $$,
  '23514', null, 'se rechaza un correo con tabulador');
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', E'docente@example.test
') $$,
  '23514', null, 'se rechaza un correo con salto de línea');
select throws_ok(
  $$ insert into public.usuario (id, nombre, correo)
     values ('00000000-0000-0000-0000-000000000003', 'Repetida', E'docente@example.test ') $$,
  '23514', null, 'se rechaza un correo con espacio de no separación');

insert into public.usuario (id, nombre, correo) values
  ('00000000-0000-0000-0000-000000000003', 'Otra persona simulada', 'otra@example.test');

-- RF02 · cupo y facilitador (CP-RF02-01 a 03)
select lives_ok(
  $$ insert into public.grupo (id, accion_id, nombre, facilitador_id, cupo)
     values ('20000000-0000-0000-0000-000000000030', '10000000-0000-0000-0000-000000000001', 'A',
             '00000000-0000-0000-0000-000000000001', 30) $$,
  'cupo 30 se acepta');
select throws_ok(
  $$ insert into public.grupo (accion_id, nombre, facilitador_id, cupo)
     values ('10000000-0000-0000-0000-000000000001', 'B', '00000000-0000-0000-0000-000000000001', 31) $$,
  '23514', null, 'cupo 31 sin justificación se rechaza');
insert into public.grupo (accion_id, nombre, facilitador_id, cupo, justificacion_cupo) values
  ('10000000-0000-0000-0000-000000000001', 'C', '00000000-0000-0000-0000-000000000001', 19, 'Excepción simulada'),
  ('10000000-0000-0000-0000-000000000001', 'D', '00000000-0000-0000-0000-000000000001', 31, 'Excepción simulada');
select results_eq(
  $$ select cupo::int, justificacion_cupo from public.grupo where nombre in ('C', 'D') order by cupo $$,
  $$ values (19, 'Excepción simulada'), (31, 'Excepción simulada') $$,
  'cupos 19 y 31 con justificación se aceptan y la conservan');
select throws_ok(
  $$ insert into public.grupo (accion_id, nombre, cupo)
     values ('10000000-0000-0000-0000-000000000001', 'E', 25) $$,
  '23502', null, 'un grupo sin facilitador se rechaza');

-- RF04 · dictamen (CP-RF04-01 y 03)
prepare dictamen(public.resultado_dictamen, boolean, text) as
  insert into public.dictamen
    (accion_id, dictaminado_por, resultado, pertinencia, calidad, alineacion_area,
     evidencia, acompanamiento, transferencia, comentarios)
  values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
          $1, true, true, true, true, true, $2, $3);
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, calidad, alineacion_area, evidencia, acompanamiento, transferencia)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio pertinencia');
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, pertinencia, alineacion_area, evidencia, acompanamiento, transferencia)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio calidad');
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, pertinencia, calidad, evidencia, acompanamiento, transferencia)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio alineacion_area');
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, pertinencia, calidad, alineacion_area, acompanamiento, transferencia)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio evidencia');
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, pertinencia, calidad, alineacion_area, evidencia, transferencia)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio acompanamiento');
select throws_ok(
  $$ insert into public.dictamen
       (accion_id, dictaminado_por, resultado, pertinencia, calidad, alineacion_area, evidencia, acompanamiento)
     values ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001',
             'aprobada', true, true, true, true, true) $$,
  '23502', null, 'el dictamen exige el criterio transferencia');
select throws_ok($$ execute dictamen('observada', false, '  ') $$, '23514', null, 'observada sin comentarios se rechaza');
select lives_ok($$ execute dictamen('observada', false, 'Comentario simulado') $$, 'observada con comentarios se acepta');

-- RF21 · roles y Centro (CP-RF21-01)
select enum_has_labels('public', 'rol', array['docente', 'instructor', 'responsable_pades', 'cgai'], 'existen los cuatro roles');
select throws_ok(
  $$ insert into public.asignacion_rol (usuario_id, rol)
     values ('00000000-0000-0000-0000-000000000002', 'responsable_pades') $$,
  '23514', null, 'responsable PADES sin Centro se rechaza');
select throws_ok(
  $$ insert into public.asignacion_rol (usuario_id, rol, centro_id)
     select '00000000-0000-0000-0000-000000000002', 'cgai', id from public.centro where clave = 'SIM' $$,
  '23514', null, 'rol CGAI con Centro se rechaza');
insert into public.asignacion_rol (usuario_id, rol) values ('00000000-0000-0000-0000-000000000002', 'cgai');
select throws_ok(
  $$ insert into public.asignacion_rol (usuario_id, rol) values ('00000000-0000-0000-0000-000000000002', 'cgai') $$,
  '23505', null, 'no se repite una asignación sin Centro');

-- Coherencia de fechas, planeación, reporte y solicitud
select throws_ok(
  $$ update public.accion_formativa set fecha_fin = fecha_inicio - 1 $$,
  '23514', null, 'la fecha final no precede a la inicial');
select throws_ok(
  $$ update public.accion_formativa set planeacion_ruta = 'simulada/planeacion.pdf' $$,
  '23514', null, 'la planeación exige ruta y fecha de carga');
select throws_ok(
  $$ insert into public.reporte_final (grupo_id, estado)
     values ('20000000-0000-0000-0000-000000000030', 'validado') $$,
  '23514', null, 'un reporte validado exige quién y cuándo');
select throws_ok(
  $$ insert into public.solicitud_constancias (accion_id, estado, integrada_por)
     values ('10000000-0000-0000-0000-000000000001', 'enviada', '00000000-0000-0000-0000-000000000001') $$,
  '23514', null, 'una solicitud enviada exige fecha de envío');

-- Evidencias y constancias (CP-RF13-04)
insert into public.inscripcion (id, grupo_id, docente_id) values
  ('30000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000030',
   '00000000-0000-0000-0000-000000000002'),
  ('30000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000030',
   '00000000-0000-0000-0000-000000000003');
select throws_ok(
  $$ insert into public.inscripcion (grupo_id, docente_id)
     values ('20000000-0000-0000-0000-000000000030', '00000000-0000-0000-0000-000000000001') $$,
  '23514', null, 'H6 quien facilita no se inscribe en su grupo');
select throws_ok(
  $$ insert into public.asignacion_rol (usuario_id, rol)
     values ('00000000-0000-0000-0000-000000000003', 'docente') $$,
  '23514', null, 'D1 el rol docente exige Centro');
insert into public.evidencia (inscripcion_id, nombre, ruta_archivo)
  values ('30000000-0000-0000-0000-000000000001', 'Evidencia', 'simulada/evidencia.pdf');
select throws_ok(
  $$ insert into public.evidencia (inscripcion_id, nombre, ruta_archivo)
     values ('30000000-0000-0000-0000-000000000002', 'Evidencia', 'simulada/evidencia.pdf') $$,
  '23505', null, 'dos evidencias no comparten archivo');
insert into public.constancia_soporte (inscripcion_id, emitida_por)
  values ('30000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001');
select col_type_is('public', 'constancia_soporte', 'codigo', 'uuid', 'el código de constancia es un uuid');
select throws_ok(
  $$ insert into public.constancia_soporte (inscripcion_id, codigo, emitida_por)
     select '30000000-0000-0000-0000-000000000002', codigo, emitida_por from public.constancia_soporte $$,
  '23505', null, 'no se repite el código de constancia');
select col_default_is('public', 'constancia_soporte', 'codigo', 'gen_random_uuid()',
  'el código de constancia se genera al azar');
insert into public.constancia_soporte (inscripcion_id, emitida_por)
  values ('30000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001');
select results_eq(
  $$ select count(distinct codigo)::int, count(*) filter (where substr(codigo::text, 15, 1) = '4')::int
     from public.constancia_soporte $$,
  $$ values (2, 2) $$,
  'los códigos generados son distintos y de tipo aleatorio (UUID versión 4)');

select * from finish();
rollback;
