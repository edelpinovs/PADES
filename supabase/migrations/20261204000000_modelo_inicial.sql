-- F3-01 · Modelo de datos inicial.
-- Toda tabla nace con RLS activada y sin políticas: se deniega todo acceso desde
-- la API hasta que F3-03 defina la matriz rol × operación × Centro.

create type public.rol as enum ('docente', 'instructor', 'responsable_pades', 'cgai');
create type public.modalidad as enum ('presencial', 'virtual', 'mixta');
create type public.estado_accion as enum ('borrador', 'en_validacion', 'observada', 'aprobada', 'cancelada');
create type public.resultado_dictamen as enum ('aprobada', 'observada');
create type public.resultado_revision as enum ('aceptada', 'con_observaciones');
create type public.estado_reporte as enum ('borrador', 'enviado', 'devuelto', 'validado');
create type public.estado_solicitud as enum ('integrando', 'enviada');

-- Catálogos comunes (RF20). Un elemento en uso se desactiva, no se borra.

create table public.centro (
  id      smallint generated always as identity primary key,
  clave   text not null unique,
  nombre  text not null unique,
  activo  boolean not null default true
);

create table public.area (
  id             smallint primary key,
  nombre         text not null unique,
  es_disciplinar boolean not null default false,
  activo         boolean not null default true
);

create table public.saber (
  id          smallint generated always as identity primary key,
  area_id     smallint not null references public.area,
  inciso      text not null check (inciso ~ '^[a-z]$'),
  descripcion text not null,
  activo      boolean not null default true,
  unique (area_id, inciso)
);

create table public.tipo_accion (
  id          smallint primary key,
  nombre      text not null unique,
  descripcion text not null,
  activo      boolean not null default true
);

-- Personas y alcance (RF21)

create table public.usuario (
  id     uuid primary key references auth.users on delete restrict,
  nombre text not null check (btrim(nombre) <> ''),
  correo text not null unique,
  activo boolean not null default true
);

create table public.asignacion_rol (
  id         bigint generated always as identity primary key,
  usuario_id uuid not null references public.usuario,
  rol        public.rol not null,
  centro_id  smallint references public.centro,
  unique nulls not distinct (usuario_id, rol, centro_id),
  check (rol <> 'responsable_pades' or centro_id is not null),
  check (rol <> 'cgai' or centro_id is null)
);

-- Registro de la oferta (RF01–RF04)

create table public.accion_formativa (
  id                  uuid primary key default gen_random_uuid(),
  centro_id           smallint not null references public.centro,
  tipo_accion_id      smallint not null references public.tipo_accion,
  area_id             smallint not null references public.area,
  titulo              text not null check (btrim(titulo) <> ''),
  horas               smallint not null check (horas >= 20),
  modalidad           public.modalidad not null,
  fecha_inicio        date not null,
  fecha_fin           date not null,
  estado              public.estado_accion not null default 'borrador',
  planeacion_ruta     text,
  planeacion_cargada_en timestamptz,
  creada_por          uuid not null references public.usuario,
  creada_en           timestamptz not null default now(),
  check (fecha_fin >= fecha_inicio),
  check ((planeacion_ruta is null) = (planeacion_cargada_en is null))
);

create table public.accion_saber (
  accion_id uuid not null references public.accion_formativa on delete cascade,
  saber_id  smallint not null references public.saber,
  primary key (accion_id, saber_id)
);

create table public.grupo (
  id                 uuid primary key default gen_random_uuid(),
  accion_id          uuid not null references public.accion_formativa,
  nombre             text not null check (btrim(nombre) <> ''),
  facilitador_id     uuid not null references public.usuario,
  cupo               smallint not null check (cupo > 0),
  justificacion_cupo text,
  unique (accion_id, nombre),
  check (cupo between 20 and 30 or coalesce(btrim(justificacion_cupo), '') <> '')
);

create table public.dictamen (
  id              bigint generated always as identity primary key,
  accion_id       uuid not null references public.accion_formativa,
  dictaminado_por uuid not null references public.usuario,
  resultado       public.resultado_dictamen not null,
  pertinencia     boolean not null,
  calidad         boolean not null,
  alineacion_area boolean not null,
  evidencia       boolean not null,
  acompanamiento  boolean not null,
  transferencia   boolean not null,
  comentarios     text,
  creado_en       timestamptz not null default now(),
  check (resultado <> 'observada' or coalesce(btrim(comentarios), '') <> '')
);

-- Seguimiento y portafolio (RF05, RF07–RF11)

create table public.inscripcion (
  id         uuid primary key default gen_random_uuid(),
  grupo_id   uuid not null references public.grupo,
  docente_id uuid not null references public.usuario,
  creada_en  timestamptz not null default now(),
  unique (grupo_id, docente_id)
);

create table public.evidencia (
  id             uuid primary key default gen_random_uuid(),
  inscripcion_id uuid not null references public.inscripcion,
  nombre         text not null check (btrim(nombre) <> ''),
  ruta_archivo   text not null unique,
  cargada_en     timestamptz not null default now()
);

create table public.revision (
  id                bigint generated always as identity primary key,
  evidencia_id      uuid not null references public.evidencia,
  revisor_id        uuid not null references public.usuario,
  resultado         public.resultado_revision not null,
  retroalimentacion text,
  creada_en         timestamptz not null default now()
);

create table public.calificacion (
  inscripcion_id uuid primary key references public.inscripcion,
  valor          numeric(5, 2) not null check (valor between 0 and 100),
  acreditado     boolean generated always as (valor >= 80) stored,
  capturada_por  uuid not null references public.usuario,
  capturada_en   timestamptz not null default now()
);

create table public.reporte_final (
  grupo_id     uuid primary key references public.grupo,
  estado       public.estado_reporte not null default 'borrador',
  observaciones text,
  enviado_en   timestamptz,
  validado_por uuid references public.usuario,
  validado_en  timestamptz,
  check ((estado = 'validado') = (validado_por is not null and validado_en is not null))
);

-- Constancias (RF12, RF13)

create table public.solicitud_constancias (
  accion_id     uuid primary key references public.accion_formativa,
  estado        public.estado_solicitud not null default 'integrando',
  integrada_por uuid not null references public.usuario,
  enviada_en    timestamptz,
  check ((estado = 'enviada') = (enviada_en is not null))
);

create table public.constancia_soporte (
  inscripcion_id uuid primary key references public.inscripcion,
  codigo         uuid not null unique default gen_random_uuid(),
  emitida_por    uuid not null references public.usuario,
  emitida_en     timestamptz not null default now()
);

-- Índices de las llaves foráneas usadas para filtrar por alcance
create index on public.asignacion_rol (centro_id);
create index on public.accion_formativa (centro_id, fecha_inicio);
create index on public.accion_formativa (area_id);
create index on public.accion_saber (saber_id);
create index on public.grupo (facilitador_id);
create index on public.dictamen (accion_id);
create index on public.inscripcion (docente_id);
create index on public.evidencia (inscripcion_id);
create index on public.revision (evidencia_id);

alter table public.centro                enable row level security;
alter table public.area                  enable row level security;
alter table public.saber                 enable row level security;
alter table public.tipo_accion           enable row level security;
alter table public.usuario               enable row level security;
alter table public.asignacion_rol        enable row level security;
alter table public.accion_formativa      enable row level security;
alter table public.accion_saber          enable row level security;
alter table public.grupo                 enable row level security;
alter table public.dictamen              enable row level security;
alter table public.inscripcion           enable row level security;
alter table public.evidencia             enable row level security;
alter table public.revision              enable row level security;
alter table public.calificacion          enable row level security;
alter table public.reporte_final         enable row level security;
alter table public.solicitud_constancias enable row level security;
alter table public.constancia_soporte    enable row level security;
