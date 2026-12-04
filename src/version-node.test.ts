import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const leer = (ruta: string) => readFileSync(new URL(`../${ruta}`, import.meta.url), "utf8");

describe("versión de Node.js", () => {
  const version = leer(".nvmrc").trim();
  const paquete = JSON.parse(leer("package.json"));

  it("es la misma versión mayor en .nvmrc, engines (Vercel) y los tipos", () => {
    expect(version).toMatch(/^\d+$/);
    expect(paquete.engines.node).toBe(`${version}.x`);
    expect(paquete.devDependencies["@types/node"].split(".")[0]).toBe(version);
  });

  it("la integración continua la toma de .nvmrc", () => {
    expect(leer(".github/workflows/ci.yml")).toContain("node-version-file: .nvmrc");
  });
});
