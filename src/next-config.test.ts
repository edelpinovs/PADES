import { existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { afterEach, describe, expect, it, vi } from "vitest";

// Tokens ficticios sin firma válida, construidos solo para la prueba.
const token = (role: string) => `x.${Buffer.from(JSON.stringify({ role })).toString("base64url")}.x`;

// Next.js evalúa la configuración al compilar, con las variables ya cargadas.
async function cargarConfiguracion(clavePublica = "") {
  vi.stubEnv("NEXT_PUBLIC_SUPABASE_ANON_KEY", clavePublica);
  vi.resetModules();
  return (await import("../next.config")).default;
}

afterEach(() => vi.unstubAllEnvs());

describe("next.config: clave pública al compilar", () => {
  it.each([token("service_role"), "sb_secret_ficticia", "  sb_secret_ficticia  "])(
    "detiene la compilación con una clave secreta: %s",
    async (clave) => {
      await expect(cargarConfiguracion(clave)).rejects.toThrow(/secreta/);
    },
  );

  it.each(["", token("anon"), "sb_publishable_ficticia"])(
    "admite la variable vacía o una clave pública: %s",
    async (clave) => {
      await expect(cargarConfiguracion(clave)).resolves.toBeDefined();
    },
  );
});

describe("next.config: rutas y cabeceras", () => {
  it("publica el prototipo en /prototipo y el archivo de destino existe", async () => {
    const { rewrites } = await cargarConfiguracion();
    expect(await rewrites?.()).toContainEqual({
      source: "/prototipo",
      destination: "/prototipo/index.html",
    });
    expect(existsSync(fileURLToPath(new URL("../public/prototipo/index.html", import.meta.url)))).toBe(true);
  });

  it("aplica las cabeceras a todas las rutas y oculta el servidor", async () => {
    const { headers, poweredByHeader } = await cargarConfiguracion();
    expect(await headers?.()).toEqual([
      {
        source: "/:ruta*",
        headers: expect.arrayContaining([
          { key: "X-Robots-Tag", value: "noindex, nofollow" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
        ]),
      },
    ]);
    expect(poweredByHeader).toBe(false);
  });
});
