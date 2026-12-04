import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import NoEncontrada, { metadata } from "./not-found";

describe("página no encontrada", () => {
  const html = renderToStaticMarkup(createElement(NoEncontrada));

  it("explica el error en español y ofrece volver al inicio", () => {
    expect(html).toContain("Página no encontrada");
    expect(html).toContain('href="/"');
    expect(html).toContain("<main>");
  });

  it("ofrece ir al prototipo", () => {
    expect(html).toContain('href="/prototipo"');
  });

  it("tiene título propio", () => {
    expect(metadata.title).toBe("Página no encontrada · PADES");
  });
});
