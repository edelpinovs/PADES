import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { cerrarSesion } from "@/lib/auth/acciones";
import { obtenerPerfil } from "@/lib/auth/perfil";
import { haySupabase } from "@/lib/supabase/entorno";
import { crearClienteServidor } from "@/lib/supabase/servidor";

export const metadata: Metadata = { title: "Panel · PADES" };
export const dynamic = "force-dynamic";

export default async function Panel() {
  if (!haySupabase()) redirect("/ingresar");
  const supabase = await crearClienteServidor();
  // La página comprueba la sesión por su cuenta: no depende solo de proxy.ts.
  const { data } = await supabase.auth.getUser();
  if (!data.user) redirect("/ingresar");
  const perfil = await obtenerPerfil(supabase, data.user.id);

  return (
    <>
      <div className="banda">
        <h1>Panel</h1>
        <p>{perfil ? perfil.nombre : data.user.email}</p>
      </div>
      <main className="angosto">
        {perfil ? (
          <section aria-labelledby="roles">
            <h2 id="roles">Tus roles</h2>
            <ul className="enlaces">
              {perfil.roles.map((rol) => (
                <li key={rol}>{rol}</li>
              ))}
            </ul>
            <p>Los módulos todavía están en construcción.</p>
          </section>
        ) : (
          <p className="nota">
            Tu cuenta todavía no tiene acceso. Pide a la CGAI que la active y le asigne un rol.
          </p>
        )}
        <form action={cerrarSesion}>
          <button type="submit">Cerrar sesión</button>
        </form>
      </main>
    </>
  );
}
