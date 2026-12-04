import type { SupabaseClient } from "@supabase/supabase-js";

const NOMBRES_DE_ROL: Record<string, string> = {
  docente: "Docente",
  instructor: "Instructor",
  responsable_pades: "Responsable PADES",
  cgai: "CGAI",
};

export type Perfil = { nombre: string; roles: string[] };

// Las políticas RLS ocultan todo a quien está inactivo o no tiene rol: en ese caso no hay perfil.
export async function obtenerPerfil(supabase: SupabaseClient, id: string): Promise<Perfil | null> {
  const [persona, asignaciones] = await Promise.all([
    supabase.from("usuario").select("nombre").eq("id", id).maybeSingle(),
    supabase.from("asignacion_rol").select("rol, centro(nombre)").eq("usuario_id", id),
  ]);
  const error = persona.error ?? asignaciones.error;
  if (error) throw new Error(`No se pudo leer el perfil: ${error.message}`);
  if (!persona.data || !asignaciones.data?.length) return null;

  const filas = asignaciones.data as unknown as { rol: string; centro: { nombre: string } | null }[];
  return {
    nombre: (persona.data as { nombre: string }).nombre,
    roles: filas.map(({ rol, centro }) => {
      const nombre = NOMBRES_DE_ROL[rol] ?? rol;
      return centro ? `${nombre} · ${centro.nombre}` : nombre;
    }),
  };
}
