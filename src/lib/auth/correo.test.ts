import { describe, expect, it } from "vitest";
import { esCorreoInstitucional } from "./correo";

describe("correo institucional", () => {
  it.each(["a@udg.mx", "nombre.apellido@alumnos.udg.mx", " Persona@Academicos.UDG.MX ", "a@x.y.udg.mx"])(
    "admite %s",
    (correo) => expect(esCorreoInstitucional(correo)).toBe(true),
  );

  it.each(["", "a@gmail.com", "a@udg.mx.ejemplo.com", "a@falsaudg.mx", "a@udg.mxx", "udg.mx", "a b@udg.mx", "a@b@udg.mx", "a@.udg.mx"])(
    "rechaza %j",
    (correo) => expect(esCorreoInstitucional(correo)).toBe(false),
  );
});
