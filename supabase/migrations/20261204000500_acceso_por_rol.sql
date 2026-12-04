-- F3-03 · Políticas RLS y operaciones según docs/arquitectura/matriz-de-acceso.md.

create schema app;
grant usage on schema app to authenticated;

-- ---------------------------------------------------------------- identidad
-- Persona de la sesión, solo si está activa y tiene algún rol (principio 3).
create function app.yo() returns uuid
language sql stable security definer set search_path = '' as $$
  select u.id from public.usuario u
  where u.id = auth.uid() and u.activo
    and exists (select 1 from public.asignacion_rol r where r.usuario_id = u.id)
$$;

create function app.es_cgai() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.asignacion_rol r
                 where r.usuario_id = app.yo() and r.rol = 'cgai')
$$;

create function app.es_responsable(p_centro smallint) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.asignacion_rol r
                 where r.usuario_id = app.yo() and r.rol = 'responsable_pades'
                   and r.centro_id = p_centro)
$$;

-- ---------------------------------------------------------------- alcance
create function app.centro_de_accion(p_accion uuid) returns smallint
language sql stable security definer set search_path = '' as $$
  select centro_id from public.accion_formativa where id = p_accion
$$;

create function app.accion_de_grupo(p_grupo uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select accion_id from public.grupo where id = p_grupo
$$;

create function app.grupo_de_inscripcion(p_inscripcion uuid) returns uuid
language sql stable security definer set search_path = '' as $$
  select grupo_id from public.inscripcion where id = p_inscripcion
$$;

create function app.responsable_de_accion(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.es_responsable(app.centro_de_accion(p_accion))
$$;

create function app.responsable_de_grupo(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.responsable_de_accion(app.accion_de_grupo(p_grupo))
$$;

create function app.facilita_grupo(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.grupo g
                 where g.id = p_grupo and g.facilitador_id = app.yo())
$$;

create function app.facilita_accion(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.grupo g
                 where g.accion_id = p_accion and g.facilitador_id = app.yo())
$$;

create function app.inscrito_en_grupo(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.inscripcion i
                 where i.grupo_id = p_grupo and i.docente_id = app.yo())
$$;

create function app.inscrito_en_accion(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.inscripcion i
                 join public.grupo g on g.id = i.grupo_id
                 where g.accion_id = p_accion and i.docente_id = app.yo())
$$;

create function app.mi_inscripcion(p_inscripcion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.inscripcion i
                 where i.id = p_inscripcion and i.docente_id = app.yo())
$$;

create function app.facilita_inscripcion(p_inscripcion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.facilita_grupo(app.grupo_de_inscripcion(p_inscripcion))
$$;

create function app.responsable_de_inscripcion(p_inscripcion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.responsable_de_grupo(app.grupo_de_inscripcion(p_inscripcion))
$$;

-- D1: el responsable ve a las personas ligadas a su Centro.
create function app.puede_ver_usuario(p_usuario uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select app.yo() is not null and (
    p_usuario = app.yo()
    or app.es_cgai()
    or exists (select 1 from public.inscripcion i
               join public.grupo g on g.id = i.grupo_id
               where i.docente_id = p_usuario and g.facilitador_id = app.yo())
    or exists (select 1 from public.asignacion_rol r
               where r.usuario_id = p_usuario and app.es_responsable(r.centro_id))
    or exists (select 1 from public.grupo g
               join public.accion_formativa a on a.id = g.accion_id
               where app.es_responsable(a.centro_id)
                 and (g.facilitador_id = p_usuario
                      or exists (select 1 from public.inscripcion i
                                 where i.grupo_id = g.id and i.docente_id = p_usuario))))
$$;

-- ---------------------------------------------------------------- estados
create function app.accion_editable(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.accion_formativa a
                 where a.id = p_accion and a.estado in ('borrador', 'observada')
                   and app.es_responsable(a.centro_id))
$$;

create function app.reporte_editable(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select not exists (select 1 from public.reporte_final r
                     where r.grupo_id = p_grupo and r.estado in ('enviado', 'validado'))
$$;

create function app.reportes_validados(p_accion uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.grupo g where g.accion_id = p_accion)
     and not exists (select 1 from public.grupo g
                     left join public.reporte_final r on r.grupo_id = g.id
                     where g.accion_id = p_accion and r.estado is distinct from 'validado')
$$;

-- D12: resuelve el responsable del Centro, nunca sobre sí mismo. Si quien envió es
-- responsable de ese Centro, también puede la CGAI.
create function app.puede_resolver_reporte(p_grupo uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.reporte_final r
    join public.grupo g on g.id = r.grupo_id
    join public.accion_formativa a on a.id = g.accion_id
    where r.grupo_id = p_grupo
      and app.yo() is not null
      and r.enviado_por is distinct from app.yo()
      and g.facilitador_id <> app.yo()
      and not app.inscrito_en_grupo(p_grupo)
      and (app.es_responsable(a.centro_id)
           or (app.es_cgai() and exists (
                 select 1 from public.asignacion_rol x
                 where x.usuario_id = r.enviado_por and x.rol = 'responsable_pades'
                   and x.centro_id = a.centro_id))))
$$;

-- ---------------------------------------------------------------- disparadores
-- H6: quien facilita un grupo no se inscribe en él.
create function app.impedir_autoinscripcion() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.grupo g
             where g.id = new.grupo_id and g.facilitador_id = new.docente_id) then
    raise exception 'quien facilita el grupo no puede inscribirse en él' using errcode = '23514';
  end if;
  return new;
end $$;

create trigger inscripcion_sin_facilitador before insert or update on public.inscripcion
  for each row execute function app.impedir_autoinscripcion();

create function app.impedir_facilitador_inscrito() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.inscripcion i
             where i.grupo_id = new.id and i.docente_id = new.facilitador_id) then
    raise exception 'una persona inscrita no puede facilitar el grupo' using errcode = '23514';
  end if;
  return new;
end $$;

create trigger grupo_sin_inscrito_facilitador before update of facilitador_id on public.grupo
  for each row execute function app.impedir_facilitador_inscrito();

create function app.sellar_calificacion() returns trigger
language plpgsql set search_path = '' as $$
begin
  if auth.uid() is not null then
    new.capturada_por := auth.uid();
    new.capturada_en := now();
  end if;
  return new;
end $$;

create trigger calificacion_sello before insert or update on public.calificacion
  for each row execute function app.sellar_calificacion();

create function app.sellar_solicitud() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.estado = 'enviada' and old.estado <> 'enviada' then
    new.enviada_en := now();
  end if;
  return new;
end $$;

create trigger solicitud_sello before update on public.solicitud_constancias
  for each row execute function app.sellar_solicitud();

-- ---------------------------------------------------------------- permisos base
-- Se parte de cero y se concede solo lo que la matriz permite. service_role no cambia.
revoke all on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;

grant select on all tables in schema public to authenticated;

grant insert, update on public.centro, public.area, public.saber, public.tipo_accion,
  public.usuario to authenticated;
grant insert, delete on public.asignacion_rol, public.accion_saber to authenticated;

grant insert (id, centro_id, tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin),
      update (tipo_accion_id, area_id, titulo, horas, modalidad, fecha_inicio, fecha_fin),
      delete on public.accion_formativa to authenticated;
grant insert (id, accion_id, nombre, facilitador_id, cupo, justificacion_cupo),
      update (nombre, facilitador_id, cupo, justificacion_cupo),
      delete on public.grupo to authenticated;
grant delete on public.inscripcion to authenticated;
grant insert (id, inscripcion_id, nombre, ruta_archivo), delete on public.evidencia to authenticated;
grant insert (evidencia_id, resultado, retroalimentacion) on public.revision to authenticated;
grant insert (inscripcion_id, valor), update (valor) on public.calificacion to authenticated;
grant insert (grupo_id) on public.reporte_final to authenticated;
grant insert (accion_id), update (estado) on public.solicitud_constancias to authenticated;

-- ---------------------------------------------------------------- políticas
-- Catálogos (RF20)
create policy ver on public.centro      for select to authenticated using (app.yo() is not null);
create policy ver on public.area        for select to authenticated using (app.yo() is not null);
create policy ver on public.saber       for select to authenticated using (app.yo() is not null);
create policy ver on public.tipo_accion for select to authenticated using (app.yo() is not null);

create policy crear on public.centro      for insert to authenticated with check (app.es_cgai());
create policy crear on public.area        for insert to authenticated with check (app.es_cgai());
create policy crear on public.saber       for insert to authenticated with check (app.es_cgai());
create policy crear on public.tipo_accion for insert to authenticated with check (app.es_cgai());

create policy cambiar on public.centro      for update to authenticated using (app.es_cgai()) with check (app.es_cgai());
create policy cambiar on public.area        for update to authenticated using (app.es_cgai()) with check (app.es_cgai());
create policy cambiar on public.saber       for update to authenticated using (app.es_cgai()) with check (app.es_cgai());
create policy cambiar on public.tipo_accion for update to authenticated using (app.es_cgai()) with check (app.es_cgai());

-- Personas (RF21)
create policy ver on public.usuario for select to authenticated using (app.puede_ver_usuario(id));
create policy crear on public.usuario for insert to authenticated with check (app.es_cgai());
create policy cambiar on public.usuario for update to authenticated using (app.es_cgai()) with check (app.es_cgai());

create policy ver on public.asignacion_rol for select to authenticated
  using (usuario_id = app.yo() or app.es_cgai() or app.es_responsable(centro_id));
create policy crear on public.asignacion_rol for insert to authenticated
  with check (app.es_cgai() and usuario_id <> app.yo());
create policy borrar on public.asignacion_rol for delete to authenticated
  using (app.es_cgai() and usuario_id <> app.yo());

-- Registro de la oferta
create policy ver on public.accion_formativa for select to authenticated
  using (app.es_cgai() or app.es_responsable(centro_id)
         or app.facilita_accion(id) or app.inscrito_en_accion(id));
create policy crear on public.accion_formativa for insert to authenticated
  with check (app.es_responsable(centro_id) and estado = 'borrador' and creada_por = app.yo());
create policy cambiar on public.accion_formativa for update to authenticated
  using (app.es_responsable(centro_id) and estado in ('borrador', 'observada'))
  with check (app.es_responsable(centro_id) and estado in ('borrador', 'observada'));
create policy borrar on public.accion_formativa for delete to authenticated
  using (app.es_responsable(centro_id) and estado = 'borrador');

create policy ver on public.accion_saber for select to authenticated
  using (exists (select 1 from public.accion_formativa a where a.id = accion_id));
create policy crear on public.accion_saber for insert to authenticated
  with check (app.accion_editable(accion_id));
create policy borrar on public.accion_saber for delete to authenticated
  using (app.accion_editable(accion_id));

create policy ver on public.grupo for select to authenticated
  using (app.es_cgai() or app.responsable_de_accion(accion_id)
         or facilitador_id = app.yo() or app.inscrito_en_grupo(id));
create policy crear on public.grupo for insert to authenticated
  with check (app.accion_editable(accion_id));
create policy cambiar on public.grupo for update to authenticated
  using (app.accion_editable(accion_id)) with check (app.accion_editable(accion_id));
create policy borrar on public.grupo for delete to authenticated
  using (app.accion_editable(accion_id));

create policy ver on public.dictamen for select to authenticated
  using (app.es_cgai() or app.responsable_de_accion(accion_id) or app.facilita_accion(accion_id));

-- Seguimiento y portafolio
create policy ver on public.inscripcion for select to authenticated
  using (docente_id = app.yo() or app.facilita_grupo(grupo_id)
         or app.responsable_de_grupo(grupo_id) or app.es_cgai());
create policy borrar on public.inscripcion for delete to authenticated
  using (app.responsable_de_grupo(grupo_id));

create policy ver on public.evidencia for select to authenticated
  using (app.mi_inscripcion(inscripcion_id) or app.facilita_inscripcion(inscripcion_id)
         or app.responsable_de_inscripcion(inscripcion_id) or app.es_cgai());
create policy crear on public.evidencia for insert to authenticated
  with check (app.mi_inscripcion(inscripcion_id));
create policy borrar on public.evidencia for delete to authenticated
  using (app.mi_inscripcion(inscripcion_id)
         and not exists (select 1 from public.revision r where r.evidencia_id = evidencia.id));

create policy ver on public.revision for select to authenticated
  using (exists (select 1 from public.evidencia e where e.id = evidencia_id));
create policy crear on public.revision for insert to authenticated
  with check (revisor_id = app.yo()
              and exists (select 1 from public.evidencia e
                          where e.id = evidencia_id and app.facilita_inscripcion(e.inscripcion_id)));

create policy ver on public.calificacion for select to authenticated
  using (app.mi_inscripcion(inscripcion_id) or app.facilita_inscripcion(inscripcion_id)
         or app.responsable_de_inscripcion(inscripcion_id) or app.es_cgai());
create policy crear on public.calificacion for insert to authenticated
  with check (app.facilita_inscripcion(inscripcion_id)
              and app.reporte_editable(app.grupo_de_inscripcion(inscripcion_id)));
create policy cambiar on public.calificacion for update to authenticated
  using (app.facilita_inscripcion(inscripcion_id)
         and app.reporte_editable(app.grupo_de_inscripcion(inscripcion_id)))
  with check (app.facilita_inscripcion(inscripcion_id));

create policy ver on public.reporte_final for select to authenticated
  using (app.facilita_grupo(grupo_id) or app.responsable_de_grupo(grupo_id) or app.es_cgai());
create policy crear on public.reporte_final for insert to authenticated
  with check (app.facilita_grupo(grupo_id));

-- Constancias
create policy ver on public.solicitud_constancias for select to authenticated
  using (app.es_cgai() or app.responsable_de_accion(accion_id));
create policy crear on public.solicitud_constancias for insert to authenticated
  with check (app.responsable_de_accion(accion_id) and app.reportes_validados(accion_id));
create policy cambiar on public.solicitud_constancias for update to authenticated
  using (app.responsable_de_accion(accion_id) and estado = 'integrando')
  with check (app.responsable_de_accion(accion_id));

create policy ver on public.constancia_soporte for select to authenticated
  using (app.mi_inscripcion(inscripcion_id)
         or app.responsable_de_inscripcion(inscripcion_id) or app.es_cgai());

-- ---------------------------------------------------------------- operaciones
create function public.adjuntar_planeacion(p_accion uuid, p_ruta text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.facilita_accion(p_accion) then
    raise exception 'solo quien facilita la acción adjunta la planeación' using errcode = '42501';
  end if;
  update public.accion_formativa
     set planeacion_ruta = p_ruta, planeacion_cargada_en = now()
   where id = p_accion and estado in ('borrador', 'observada');
  if not found then
    raise exception 'la acción no admite cambios' using errcode = '23514';
  end if;
end $$;

create function public.enviar_a_validacion(p_accion uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare a public.accion_formativa;
begin
  if app.responsable_de_accion(p_accion) is not true then
    raise exception 'solo el responsable del Centro envía a validación' using errcode = '42501';
  end if;
  select * into a from public.accion_formativa where id = p_accion for update;
  if a.estado not in ('borrador', 'observada') then
    raise exception 'la acción no está en borrador ni observada' using errcode = '23514';
  end if;
  if a.fecha_inicio < (now() at time zone 'America/Mexico_City')::date then
    raise exception 'la fecha de inicio ya pasó' using errcode = '23514';
  end if;
  update public.accion_formativa set estado = 'en_validacion' where id = p_accion;
end $$;

create function public.cancelar_accion(p_accion uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if app.responsable_de_accion(p_accion) is not true then
    raise exception 'solo el responsable del Centro cancela' using errcode = '42501';
  end if;
  update public.accion_formativa set estado = 'cancelada'
   where id = p_accion and estado <> 'cancelada';
  if not found then
    raise exception 'la acción ya está cancelada' using errcode = '23514';
  end if;
end $$;

create function public.dictaminar(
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
  if a.creada_por = app.yo() or app.facilita_accion(p_accion) then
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

create function public.inscribir(p_grupo uuid, p_docente uuid) returns uuid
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

create function public.enviar_reporte(p_grupo uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.facilita_grupo(p_grupo) then
    raise exception 'solo quien facilita el grupo envía el reporte' using errcode = '42501';
  end if;
  perform 1 from public.grupo where id = p_grupo for update;
  if (select a.estado from public.accion_formativa a
      where a.id = app.accion_de_grupo(p_grupo)) <> 'aprobada' then
    raise exception 'la acción no está aprobada' using errcode = '23514';
  end if;
  if not app.reporte_editable(p_grupo) then
    raise exception 'el reporte ya fue enviado o validado' using errcode = '23514';
  end if;
  if exists (select 1 from public.inscripcion i
             left join public.calificacion c on c.inscripcion_id = i.id
             where i.grupo_id = p_grupo and c.inscripcion_id is null) then
    raise exception 'hay calificaciones pendientes' using errcode = '23514';
  end if;
  insert into public.reporte_final (grupo_id, estado, enviado_en, enviado_por)
  values (p_grupo, 'enviado', now(), app.yo())
  on conflict (grupo_id) do update
    set estado = 'enviado', enviado_en = now(), enviado_por = app.yo();
end $$;

create function public.validar_reporte(p_grupo uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.puede_resolver_reporte(p_grupo) then
    raise exception 'sin permiso para validar este reporte' using errcode = '42501';
  end if;
  update public.reporte_final
     set estado = 'validado', validado_por = app.yo(), validado_en = now()
   where grupo_id = p_grupo and estado = 'enviado';
  if not found then
    raise exception 'el reporte no está enviado' using errcode = '23514';
  end if;
end $$;

create function public.devolver_reporte(p_grupo uuid, p_observaciones text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.puede_resolver_reporte(p_grupo) then
    raise exception 'sin permiso para devolver este reporte' using errcode = '42501';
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

create function public.emitir_constancia(p_inscripcion uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare nuevo uuid;
begin
  if app.responsable_de_inscripcion(p_inscripcion) is not true
     or app.mi_inscripcion(p_inscripcion) then
    raise exception 'sin permiso para emitir esta constancia' using errcode = '42501';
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

create function public.anular_constancia(p_inscripcion uuid, p_motivo text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not app.es_cgai() or app.mi_inscripcion(p_inscripcion) then
    raise exception 'solo la CGAI anula constancias ajenas' using errcode = '42501';
  end if;
  if coalesce(btrim(p_motivo), '') = '' then
    raise exception 'la anulación exige motivo' using errcode = '23514';
  end if;
  update public.constancia_soporte
     set anulada_en = now(), anulada_por = app.yo(), motivo_anulacion = p_motivo
   where inscripcion_id = p_inscripcion and anulada_en is null;
  if not found then
    raise exception 'no hay constancia vigente' using errcode = '23514';
  end if;
end $$;

-- D10: verificación pública con los datos mínimos. Sin filas = «no encontrada».
create function public.verificar_constancia(p_codigo uuid)
returns table (nombre text, accion text, horas smallint, centro text,
               emitida_en timestamptz, anulada boolean, aviso text)
language sql stable security definer set search_path = '' as $$
  select u.nombre, a.titulo, a.horas, c.nombre, k.emitida_en, k.anulada_en is not null,
         'Constancia de soporte: no sustituye a la constancia oficial de la CGAI.'::text
  from public.constancia_soporte k
  join public.inscripcion i on i.id = k.inscripcion_id
  join public.usuario u on u.id = i.docente_id
  join public.grupo g on g.id = i.grupo_id
  join public.accion_formativa a on a.id = g.accion_id
  join public.centro c on c.id = a.centro_id
  where k.codigo = p_codigo
$$;

create function public.buscar_usuario_por_correo(p_correo text)
returns table (id uuid, nombre text)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not (app.es_cgai() or exists (
            select 1 from public.asignacion_rol r
            where r.usuario_id = app.yo() and r.rol = 'responsable_pades')) then
    raise exception 'sin permiso para buscar personas' using errcode = '42501';
  end if;
  return query select u.id, u.nombre from public.usuario u
    where u.activo and lower(btrim(u.correo)) = lower(btrim(p_correo));
end $$;

-- ---------------------------------------------------------------- ejecución
do $$
declare f regprocedure;
begin
  for f in select p.oid::regprocedure from pg_proc p
           where p.pronamespace = 'public'::regnamespace
             and p.proname in ('adjuntar_planeacion', 'enviar_a_validacion', 'cancelar_accion',
               'dictaminar', 'inscribir', 'enviar_reporte', 'validar_reporte', 'devolver_reporte',
               'emitir_constancia', 'anular_constancia', 'verificar_constancia',
               'buscar_usuario_por_correo')
  loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end $$;

grant execute on function public.verificar_constancia(uuid) to anon;
