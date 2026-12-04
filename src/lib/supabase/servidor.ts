import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";
import { leerEntornoSupabase } from "./entorno";

export async function crearClienteServidor() {
  const { url, clavePublica } = leerEntornoSupabase();
  const almacen = await cookies();
  return createServerClient(url, clavePublica, {
    cookies: {
      getAll: () => almacen.getAll(),
      setAll: (porGuardar) => {
        try {
          porGuardar.forEach(({ name, value, options }) => almacen.set(name, value, options));
        } catch {
          // Un componente de servidor no puede escribir cookies. La renovación
          // de la sesión se implementa con la autenticación (RNF02).
        }
      },
    },
  });
}
