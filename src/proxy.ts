import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { COOKIE_DE_ACTIVIDAD, opcionesDeActividad, sesionVigente } from "@/lib/auth/inactividad";
import { haySupabase, leerEntornoSupabase } from "@/lib/supabase/entorno";

// Toda ruta privada nueva debe agregarse aquí.
export const config = { matcher: ["/panel/:path*"] };

export async function proxy(peticion: NextRequest) {
  if (!haySupabase()) return sinSesion(peticion);

  let respuesta = NextResponse.next({ request: peticion });
  const { url, clavePublica } = leerEntornoSupabase();
  const supabase = createServerClient(url, clavePublica, {
    cookies: {
      getAll: () => peticion.cookies.getAll(),
      setAll: (porGuardar, cabeceras) => {
        porGuardar.forEach(({ name, value }) => peticion.cookies.set(name, value));
        respuesta = NextResponse.next({ request: peticion });
        porGuardar.forEach(({ name, value, options }) => respuesta.cookies.set(name, value, options));
        Object.entries(cabeceras ?? {}).forEach(([clave, valor]) => respuesta.headers.set(clave, valor));
      },
    },
  });

  // getUser confirma la sesión con el servidor de autenticación y la renueva.
  const { data } = await supabase.auth.getUser();
  if (!data.user) return sinSesion(peticion);

  if (!sesionVigente(peticion.cookies.get(COOKIE_DE_ACTIVIDAD)?.value)) {
    await supabase.auth.signOut({ scope: "local" });
    return sinSesion(peticion, "inactividad");
  }

  respuesta.cookies.set(COOKIE_DE_ACTIVIDAD, String(Date.now()), opcionesDeActividad);
  return respuesta;
}

function sinSesion(peticion: NextRequest, motivo?: "inactividad") {
  // Se borran las cookies de sesión aunque el servidor de autenticación no responda.
  const deSesion = peticion.cookies
    .getAll()
    .map(({ name }) => name)
    .filter((name) => name.startsWith("sb-") || name === COOKIE_DE_ACTIVIDAD);

  let respuesta: NextResponse;
  if (peticion.method === "POST" && peticion.headers.has("next-action")) {
    // Next.js espera la respuesta de la acción de servidor: una redirección HTML rompe la
    // pantalla. La acción se ejecuta sin las cookies de sesión y redirige ella; toda acción
    // privada debe hacerlo cuando no encuentra sesión.
    deSesion.forEach((name) => peticion.cookies.delete(name));
    respuesta = NextResponse.next({ request: peticion });
  } else {
    const destino = new URL("/ingresar", peticion.url);
    if (motivo) destino.searchParams.set("motivo", motivo);
    // 303: un formulario enviado sin JavaScript no se repite en el destino.
    respuesta = NextResponse.redirect(destino, 303);
  }
  deSesion.forEach((name) => respuesta.cookies.delete(name));
  return respuesta;
}
