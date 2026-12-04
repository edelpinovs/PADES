import type { NextConfig } from "next";
import { rechazarClaveSecreta } from "./src/lib/supabase/entorno";

// Next.js copia las variables NEXT_PUBLIC_ en los archivos del navegador al compilar:
// una clave secreta debe detener la compilación antes de publicarse.
rechazarClaveSecreta(process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);

const nextConfig: NextConfig = {
  poweredByHeader: false,
  // El prototipo de interfaz es un archivo estático en public/prototipo/.
  async rewrites() {
    return [{ source: "/prototipo", destination: "/prototipo/index.html" }];
  },
  // Prototipo académico: ninguna página debe aparecer en buscadores.
  async headers() {
    return [
      {
        source: "/:ruta*",
        headers: [
          { key: "X-Robots-Tag", value: "noindex, nofollow" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
        ],
      },
    ];
  },
};

export default nextConfig;
