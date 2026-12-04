// RNF02: la sesión expira tras un periodo sin actividad (ADR-0004).
export const MINUTOS_DE_INACTIVIDAD = 30;
export const COOKIE_DE_ACTIVIDAD = "pades-actividad";

const LIMITE = MINUTOS_DE_INACTIVIDAD * 60_000;
const TOLERANCIA_DE_RELOJ = 60_000;

export const opcionesDeActividad = {
  httpOnly: true,
  sameSite: "lax",
  secure: process.env.NODE_ENV === "production",
  path: "/",
  maxAge: 8 * 60 * 60,
} as const;

// Una marca ausente, ilegible, futura o antigua da la sesión por expirada.
export function sesionVigente(marca: string | undefined, ahora: number = Date.now()): boolean {
  if (!marca || !/^\d+$/.test(marca)) return false;
  const transcurrido = ahora - Number(marca);
  return transcurrido <= LIMITE && transcurrido >= -TOLERANCIA_DE_RELOJ;
}
