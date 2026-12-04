-- H9 a H11: decisiones del 3 de diciembre de 2026, preliminares hasta E1.

-- H11: para actuar como facilitador hay que figurar en el grupo y tener el rol instructor.
create function app.es_instructor() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.asignacion_rol r
                 where r.usuario_id = app.yo() and r.rol = 'instructor')
$$;

create or replace function app.facilita_grupo(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.grupo g
                 where g.id = p_grupo and g.facilitador_id = app.yo())
     and app.es_instructor()
$$;

create or replace function app.facilita_accion(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.grupo g
                 where g.accion_id = p_accion and g.facilitador_id = app.yo())
     and app.es_instructor()
$$;

create or replace function app.puede_ver_usuario(p_usuario uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.yo() is not null and (
    p_usuario = app.yo()
    or app.es_cgai()
    or exists (select 1 from public.inscripcion i
               join public.grupo g on g.id = i.grupo_id
               where i.docente_id = p_usuario and app.facilita_grupo(g.id))
    or exists (select 1 from public.asignacion_rol r
               where r.usuario_id = p_usuario and app.es_responsable(r.centro_id))
    or exists (select 1 from public.grupo g
               join public.accion_formativa a on a.id = g.accion_id
               where app.es_responsable(a.centro_id)
                 and (g.facilitador_id = p_usuario
                      or exists (select 1 from public.inscripcion i
                                 where i.grupo_id = g.id and i.docente_id = p_usuario))))
$$;

alter policy ver on public.grupo
  using (app.es_cgai() or app.responsable_de_accion(accion_id)
         or (facilitador_id = app.yo() and app.es_instructor()) or app.inscrito_en_grupo(id));

create or replace function public.dictaminar(
  p_accion uuid, p_resultado public.resultado_dictamen,
  p_pertinencia boolean, p_calidad boolean, p_alineacion_area boolean,
  p_evidencia boolean, p_acompanamiento boolean, p_transferencia boolean,
  p_comentarios text default null) returns void
language plpgsql security definer set search_path = '' as $$
declare a public.accion_formativa;
begin
  if not app.es_cgai() then
    raise exception 'solo la CGAI dictamina' using errcode = '42501';
  end if;
  select * into a from public.accion_formativa where id = p_accion for update;
  if a.estado is distinct from 'en_validacion' then
    raise exception 'la acción no está en validación' using errcode = '23514';
  end if;
  -- La segregación de funciones depende de figurar en el grupo, tenga o no el rol.
  if a.creada_por = app.yo()
     or exists (select 1 from public.grupo g where g.accion_id = p_accion and g.facilitador_id = app.yo()) then
    raise exception 'no se dictamina una acción propia' using errcode = '42501';
  end if;
  insert into public.dictamen
    (accion_id, dictaminado_por, resultado, pertinencia, calidad, alineacion_area,
     evidencia, acompanamiento, transferencia, comentarios)
  values (p_accion, app.yo(), p_resultado, p_pertinencia, p_calidad, p_alineacion_area,
          p_evidencia, p_acompanamiento, p_transferencia, p_comentarios);
  update public.accion_formativa set estado = p_resultado::text::public.estado_accion
   where id = p_accion;
end $$;

-- H9: una acción cancelada no avanza. Lo ya emitido se conserva y puede anularse.
create function app.accion_cancelada(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.accion_formativa a
                 where a.id = p_accion and a.estado = 'cancelada')
$$;

create function app.grupo_cancelado(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.accion_cancelada(app.accion_de_grupo(p_grupo))
$$;

alter policy crear on public.calificacion
  with check (app.facilita_inscripcion(inscripcion_id)
              and app.reporte_editable(app.grupo_de_inscripcion(inscripcion_id))
              and not app.grupo_cancelado(app.grupo_de_inscripcion(inscripcion_id)));
alter policy cambiar on public.calificacion
  using (app.facilita_inscripcion(inscripcion_id)
         and app.reporte_editable(app.grupo_de_inscripcion(inscripcion_id))
         and not app.grupo_cancelado(app.grupo_de_inscripcion(inscripcion_id)));

alter policy crear on public.solicitud_constancias
  with check (app.responsable_de_accion(accion_id) and app.reportes_validados(accion_id)
              and not app.accion_cancelada(accion_id));
alter policy cambiar on public.solicitud_constancias
  using (app.responsable_de_accion(accion_id) and estado = 'integrando'
         and not app.accion_cancelada(accion_id));

create or replace function public.validar_reporte(p_grupo uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.puede_resolver_reporte(p_grupo) then
    raise exception 'sin permiso para validar este reporte' using errcode = '42501';
  end if;
  perform 1 from public.grupo where id = p_grupo for update;
  if app.grupo_cancelado(p_grupo) then
    raise exception 'la acción está cancelada' using errcode = '23514';
  end if;
  if exists (select 1 from public.inscripcion i
             left join public.calificacion c on c.inscripcion_id = i.id
             where i.grupo_id = p_grupo and c.inscripcion_id is null) then
    raise exception 'hay calificaciones pendientes' using errcode = '23514';
  end if;
  update public.reporte_final
     set estado = 'validado', validado_por = app.yo(), validado_en = now()
   where grupo_id = p_grupo and estado = 'enviado';
  if not found then
    raise exception 'el reporte no está enviado' using errcode = '23514';
  end if;
end $$;

create or replace function public.devolver_reporte(p_grupo uuid, p_observaciones text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.puede_resolver_reporte(p_grupo) then
    raise exception 'sin permiso para devolver este reporte' using errcode = '42501';
  end if;
  if app.grupo_cancelado(p_grupo) then
    raise exception 'la acción está cancelada' using errcode = '23514';
  end if;
  if coalesce(btrim(p_observaciones), '') = '' then
    raise exception 'la devolución exige observaciones' using errcode = '23514';
  end if;
  update public.reporte_final set estado = 'devuelto', observaciones = p_observaciones
   where grupo_id = p_grupo and estado = 'enviado';
  if not found then
    raise exception 'el reporte no está enviado' using errcode = '23514';
  end if;
end $$;

create or replace function public.emitir_constancia(p_inscripcion uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare nuevo uuid;
begin
  if app.responsable_de_inscripcion(p_inscripcion) is not true
     or app.mi_inscripcion(p_inscripcion) then
    raise exception 'sin permiso para emitir esta constancia' using errcode = '42501';
  end if;
  if app.grupo_cancelado(app.grupo_de_inscripcion(p_inscripcion)) then
    raise exception 'la acción está cancelada' using errcode = '23514';
  end if;
  if not exists (select 1 from public.calificacion c
                 join public.reporte_final r on r.grupo_id = app.grupo_de_inscripcion(p_inscripcion)
                 where c.inscripcion_id = p_inscripcion and c.acreditado and r.estado = 'validado') then
    raise exception 'se requiere acreditación y reporte validado' using errcode = '23514';
  end if;
  insert into public.constancia_soporte (inscripcion_id, emitida_por)
  values (p_inscripcion, app.yo()) returning codigo into nuevo;
  return nuevo;
end $$;

-- H10: una sola constancia vigente por inscripción; las anuladas se conservan.
alter table public.constancia_soporte
  drop constraint constancia_soporte_pkey,
  add column id bigint generated always as identity primary key;
create unique index constancia_vigente on public.constancia_soporte (inscripcion_id)
  where anulada_en is null;
create index on public.constancia_soporte (inscripcion_id);
