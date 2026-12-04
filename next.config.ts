import type { NextConfig } from "next";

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
