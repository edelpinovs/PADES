"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { haySupabase } from "@/lib/supabase/entorno";
import { crearClienteServidor } from "@/lib/supabase/servidor";
import { esCorreoInstitucional, normalizarCorreo } from "./correo";
import { COOKIE_DE_ACTIVIDAD, opcionesDeActividad } from "./inactividad";

export type EstadoDeIngreso = { error?: string; correo?: string };

export async function iniciarSesion(
  _anterior: EstadoDeIngreso,
  datos: FormData,
): Promise<EstadoDeIngreso> {
  const correo = normalizarCorreo(String(datos.get("correo") ?? ""));
  const contrasena = String(datos.get("contrasena") ?? "");

  if (!esCorreoInstitucional(correo)) {
    return { correo, error: "Usa tu correo institucional (terminado en udg.mx)." };
  }
  if (!contrasena) return { correo, error: "Escribe tu contraseña." };
  if (!haySupabase()) {
    return { correo, error: "El inicio de sesión todavía no está configurado en este ambiente." };
  }

  const supabase = await crearClienteServidor();
  const { error } = await supabase.auth.signInWithPassword({ email: correo, password: contrasena });
  if (error) {
    // El mensaje no revela si la cuenta existe.
    if (error.status === 429) return { correo, error: "Demasiados intentos. Espera unos minutos." };
    if (error.status === 400) return { correo, error: "Correo o contraseña incorrectos." };
    return { correo, error: "No se pudo iniciar sesión. Inténtalo de nuevo más tarde." };
  }

  (await cookies()).set(COOKIE_DE_ACTIVIDAD, String(Date.now()), opcionesDeActividad);
  redirect("/panel");
}

export async function cerrarSesion(): Promise<void> {
  if (haySupabase()) {
    const supabase = await crearClienteServidor();
    await supabase.auth.signOut({ scope: "local" });
  }
  (await cookies()).delete(COOKIE_DE_ACTIVIDAD);
  redirect("/ingresar");
}
