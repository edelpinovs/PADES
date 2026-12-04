-- RF05: un correo no admite espacios en blanco de ningún tipo (espacio, tabulador,
-- salto de línea, espacio de no separación o de ancho cero). La importación de
-- listas debe limpiarlos antes de insertar.

alter table public.usuario
  add constraint usuario_correo_sin_espacios
  check (correo !~ '[[:space:] ​﻿]');
