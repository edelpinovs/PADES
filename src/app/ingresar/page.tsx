import type { Metadata } from "next";
import { MINUTOS_DE_INACTIVIDAD } from "@/lib/auth/inactividad";
import { Formulario } from "./Formulario";

export const metadata: Metadata = { title: "Ingresar · PADES" };

export default async function Ingresar({
  searchParams,
}: {
  searchParams: Promise<{ motivo?: string }>;
}) {
  const { motivo } = await searchParams;
  return (
    <>
      <div className="banda">
        <h1>Ingresar</h1>
        <p>Las cuentas las crea la administración del programa; no hay registro público.</p>
      </div>
      <main className="angosto">
        {motivo === "inactividad" && (
          <p className="nota" role="status">
            La sesión se cerró tras {MINUTOS_DE_INACTIVIDAD} minutos sin actividad.
          </p>
        )}
        <Formulario />
      </main>
    </>
  );
}
