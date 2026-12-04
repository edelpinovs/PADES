-- H8 (RF07, RF09): no se inscribe con el reporte enviado o validado, y no se valida
-- un reporte con calificaciones pendientes. Los permisos de las funciones se conservan.

create or replace function public.inscribir(p_grupo uuid, p_docente uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare g public.grupo; nueva uuid;
begin
  if app.responsable_de_grupo(p_grupo) is not true then
    raise exception 'solo el responsable del Centro inscribe' using errcode = '42501';
  end if;
  select * into g from public.grupo where id = p_grupo for update;
  if (select estado from public.accion_formativa where id = g.accion_id) <> 'aprobada' then
    raise exception 'la acción no está aprobada' using errcode = '23514';
  end if;
  if not app.reporte_editable(p_grupo) then
    raise exception 'el reporte del grupo ya fue enviado o validado' using errcode = '23514';
  end if;
  if not exists (select 1 from public.usuario where id = p_docente and activo) then
    raise exception 'la persona no existe o está inactiva' using errcode = '23514';
  end if;
  if (select count(*) from public.inscripcion where grupo_id = p_grupo) >= g.cupo then
    raise exception 'el grupo no tiene cupo' using errcode = '23514';
  end if;
  insert into public.inscripcion (grupo_id, docente_id) values (p_grupo, p_docente)
  returning id into nueva;
  return nueva;
end $$;

create or replace function public.validar_reporte(p_grupo uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.puede_resolver_reporte(p_grupo) then
    raise exception 'sin permiso para validar este reporte' using errcode = '42501';
  end if;
  perform 1 from public.grupo where id = p_grupo for update;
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
