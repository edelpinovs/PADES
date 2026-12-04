import { describe, expect, it } from "vitest";
import { modulos } from "./index";

describe("módulos", () => {
  it("cubren RF01 a RF22 una sola vez", () => {
    const esperados = Array.from({ length: 22 }, (_, i) => `RF${String(i + 1).padStart(2, "0")}`);
    expect(modulos.flatMap((m) => m.requisitos).sort()).toEqual(esperados);
  });

  it("tienen identificadores distintos", () => {
    expect(new Set(modulos.map((m) => m.id)).size).toBe(modulos.length);
  });
});
