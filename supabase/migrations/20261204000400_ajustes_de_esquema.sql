-- F3-03 · Cambios de esquema que exige la matriz de acceso aprobada.

-- D8: el envío autenticado del reporte cuenta como firma.
alter table public.reporte_final
  add column enviado_por uuid references public.usuario,
  add constraint reporte_envio_completo check ((enviado_por is null) = (enviado_en is null));

-- D9: una constancia no se borra; la CGAI la anula con motivo.
alter table public.constancia_soporte
  add column anulada_en timestamptz,
  add column anulada_por uuid references public.usuario,
  add column motivo_anulacion text,
  add constraint constancia_anulacion_completa check (
    (anulada_en is null and anulada_por is null and motivo_anulacion is null)
    or (anulada_en is not null and anulada_por is not null
        and coalesce(btrim(motivo_anulacion), '') <> ''));

-- D1: el rol docente indica su Centro de adscripción.
alter table public.asignacion_rol
  add constraint docente_con_centro check (rol <> 'docente' or centro_id is not null);

-- Principio 6: quién escribe cada registro lo determina la base de datos.
alter table public.accion_formativa      alter column creada_por    set default auth.uid();
alter table public.revision              alter column revisor_id    set default auth.uid();
alter table public.calificacion          alter column capturada_por set default auth.uid();
alter table public.solicitud_constancias alter column integrada_por set default auth.uid();
