import type { SupabaseClient } from "@supabase/supabase-js";
import { describe, expect, it } from "vitest";
import { obtenerPerfil } from "./perfil";

type Respuesta = { data: unknown; error: { message: string } | null };

function cliente(persona: Respuesta, roles: Respuesta) {
  const filtros: string[] = [];
  const from = (tabla: string) => ({
    select: () => ({
      eq: (columna: string, valor: string) => {
        filtros.push(`${tabla}.${columna}=${valor}`);
        return tabla === "usuario" ? { maybeSingle: async () => persona } : Promise.resolve(roles);
      },
    }),
  });
  return { supabase: { from } as unknown as SupabaseClient, filtros };
}

const bien = (data: unknown): Respuesta => ({ data, error: null });

describe("perfil", () => {
  it("lee solo a la persona de la sesión, aunque su rol permita ver a otras", async () => {
    const { supabase, filtros } = cliente(
      bien({ nombre: "Persona Simulada" }),
      bien([{ rol: "cgai", centro: null }, { rol: "responsable_pades", centro: { nombre: "Centro simulado" } }]),
    );
    expect(await obtenerPerfil(supabase, "u1")).toEqual({
      nombre: "Persona Simulada",
      roles: ["CGAI", "Responsable PADES · Centro simulado"],
    });
    expect(filtros).toEqual(["usuario.id=u1", "asignacion_rol.usuario_id=u1"]);
  });

  it.each([
    [bien(null), bien([])],
    [bien({ nombre: "Sin rol" }), bien([])],
  ])("no hay perfil si la persona no está registrada o no tiene rol", async (persona, roles) => {
    expect(await obtenerPerfil(cliente(persona, roles).supabase, "u1")).toBeNull();
  });

  it("no confunde un error de lectura con falta de acceso", async () => {
    const { supabase } = cliente({ data: null, error: { message: "fallo" } }, bien([]));
    await expect(obtenerPerfil(supabase, "u1")).rejects.toThrow(/fallo/);
  });
});
