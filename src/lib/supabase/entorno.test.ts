import { describe, expect, it } from "vitest";
import { leerEntornoSupabase } from "./entorno";

const url = "https://ejemplo.supabase.co";
// Tokens ficticios sin firma válida, construidos solo para la prueba.
const token = (role: string) => `x.${Buffer.from(JSON.stringify({ role })).toString("base64url")}.x`;

describe("leerEntornoSupabase", () => {
  it("devuelve la URL y la clave pública sin espacios sobrantes", () => {
    expect(leerEntornoSupabase({ url: ` ${url} `, clavePublica: token("anon") })).toEqual({
      url,
      clavePublica: token("anon"),
    });
  });

  it.each([{}, { url }, { clavePublica: "clave" }, { url: "  ", clavePublica: "clave" }])(
    "rechaza una configuración incompleta: %o",
    (variables) => {
      expect(() => leerEntornoSupabase(variables)).toThrow(/Faltan/);
    },
  );

  it.each([token("service_role"), "sb_secret_ficticia"])("rechaza una clave secreta", (clave) => {
    expect(() => leerEntornoSupabase({ url, clavePublica: clave })).toThrow(/secreta/);
  });
});
