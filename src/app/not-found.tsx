import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = { title: "Página no encontrada · PADES" };

export default function NoEncontrada() {
  return (
    <>
      <div className="banda">
        <h1>Página no encontrada</h1>
        <p>La dirección no existe o la página cambió de lugar.</p>
      </div>
      <main>
        <ul className="enlaces">
          <li>
            <Link href="/">Volver al inicio</Link>
          </li>
          <li>
            <a href="/prototipo">Prototipo de interfaz (datos simulados)</a>
          </li>
        </ul>
      </main>
    </>
  );
}
