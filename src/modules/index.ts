import { administracion } from "./administracion";
import { constancias } from "./constancias";
import { portafolio } from "./portafolio";
import { registro } from "./registro";
import { reportes } from "./reportes";
import { seguimiento } from "./seguimiento";
import type { Modulo } from "./tipos";

export type { Modulo };

export const modulos: readonly Modulo[] = [
  registro,
  seguimiento,
  portafolio,
  constancias,
  reportes,
  administracion,
];
