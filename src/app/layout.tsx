import type { Metadata } from "next";
import { Archivo_Narrow, Source_Sans_3 } from "next/font/google";
import type { ReactNode } from "react";
import { Encabezado } from "@/ui/Encabezado";
import { Pie } from "@/ui/Pie";
import "./globals.css";

const titulos = Archivo_Narrow({ subsets: ["latin"], variable: "--fuente-titulo" });
const texto = Source_Sans_3({ subsets: ["latin"], variable: "--fuente-texto" });

export const metadata: Metadata = {
  title: "PADES · Prototipo académico",
  description: "Sistema web de gestión del programa de formación docente. Proyecto de tesis.",
  robots: { index: false, follow: false },
};

export default function Plantilla({ children }: { children: ReactNode }) {
  return (
    <html lang="es" className={`${titulos.variable} ${texto.variable}`}>
      <body>
        <Encabezado />
        {children}
        <Pie />
      </body>
    </html>
  );
}
