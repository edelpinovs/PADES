import { describe, expect, it } from "vitest";
import { MINUTOS_DE_INACTIVIDAD, sesionVigente } from "./inactividad";

const ahora = 1_800_000_000_000;
const hace = (ms: number) => String(ahora - ms);
const limite = MINUTOS_DE_INACTIVIDAD * 60_000;

describe("expiración por inactividad", () => {
  it("mantiene la sesión hasta el límite", () => {
    expect(sesionVigente(hace(0), ahora)).toBe(true);
    expect(sesionVigente(hace(limite), ahora)).toBe(true);
  });

  it("la da por expirada un milisegundo después", () => {
    expect(sesionVigente(hace(limite + 1), ahora)).toBe(false);
  });

  it.each([undefined, "", "abc", "-5", "1e99", hace(-3_600_000)])(
    "no confía en una marca ausente, ilegible o futura: %j",
    (marca) => expect(sesionVigente(marca, ahora)).toBe(false),
  );
});
