export type EntornoSupabase = { url: string; clavePublica: string };

type Variables = { url?: string; clavePublica?: string };

// Next.js solo sustituye en el navegador las referencias literales a process.env.
function variablesDelProceso(): Variables {
  return {
    url: process.env.NEXT_PUBLIC_SUPABASE_URL,
    clavePublica: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
  };
}

function esClaveSecreta(clave: string): boolean {
  if (clave.startsWith("sb_secret_")) return true;
  const carga = clave.split(".")[1];
  if (!carga) return false;
  try {
    const json = atob(carga.replace(/-/g, "+").replace(/_/g, "/"));
    return (JSON.parse(json) as { role?: unknown }).role === "service_role";
  } catch {
    return false;
  }
}

// La clave secreta omite las políticas RLS: nunca debe usarse como clave pública.
export function rechazarClaveSecreta(clavePublica = ""): void {
  if (esClaveSecreta(clavePublica.trim())) {
    throw new Error("NEXT_PUBLIC_SUPABASE_ANON_KEY contiene una clave secreta.");
  }
}

export function leerEntornoSupabase(variables: Variables = variablesDelProceso()): EntornoSupabase {
  const url = variables.url?.trim();
  const clavePublica = variables.clavePublica?.trim();
  if (!url || !clavePublica) {
    throw new Error(
      "Faltan NEXT_PUBLIC_SUPABASE_URL o NEXT_PUBLIC_SUPABASE_ANON_KEY (ver .env.example).",
    );
  }
  rechazarClaveSecreta(clavePublica);
  return { url, clavePublica };
}

export function haySupabase(): boolean {
  try {
    leerEntornoSupabase();
    return true;
  } catch {
    return false;
  }
}
