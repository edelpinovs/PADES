import { createBrowserClient } from "@supabase/ssr";
import { leerEntornoSupabase } from "./entorno";

export function crearClienteNavegador() {
  const { url, clavePublica } = leerEntornoSupabase();
  return createBrowserClient(url, clavePublica);
}
