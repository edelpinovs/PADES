import { NextRequest } from "next/server";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { COOKIE_DE_ACTIVIDAD, MINUTOS_DE_INACTIVIDAD } from "@/lib/auth/inactividad";
import { config, proxy } from "./proxy";

const auth = { getUser: vi.fn(), signOut: vi.fn() };
vi.mock("@supabase/ssr", () => ({ createServerClient: () => ({ auth }) }));

function peticion(marca?: string) {
  const cookie = ["sb-ficticio-auth-token=x", marca && `${COOKIE_DE_ACTIVIDAD}=${marca}`].filter(Boolean).join("; ");
  return new NextRequest("https://pades.ejemplo/panel", { headers: { cookie } });
}

beforeEach(() => {
  vi.resetAllMocks();
  vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "https://ficticio.supabase.co");
  vi.stubEnv("NEXT_PUBLIC_SUPABASE_ANON_KEY", "sb_publishable_ficticia");
  auth.getUser.mockResolvedValue({ data: { user: { id: "u1" } } });
});
afterEach(() => vi.unstubAllEnvs());

describe("proxy de rutas privadas", () => {
  it("protege el panel", () => expect(config.matcher).toContain("/panel/:path*"));

  it("sin sesión envía a ingresar", async () => {
    auth.getUser.mockResolvedValue({ data: { user: null } });
    const respuesta = await proxy(peticion(String(Date.now())));
    expect(respuesta.status).toBe(303);
    expect(respuesta.headers.get("location")).toBe("https://pades.ejemplo/ingresar");
  });

  it("con actividad reciente deja pasar y renueva la marca", async () => {
    const respuesta = await proxy(peticion(String(Date.now() - 60_000)));
    expect(respuesta.headers.get("location")).toBeNull();
    expect(Number(respuesta.cookies.get(COOKIE_DE_ACTIVIDAD)?.value)).toBeGreaterThan(Date.now() - 5_000);
    expect(auth.signOut).not.toHaveBeenCalled();
  });

  it.each([String(Date.now() - (MINUTOS_DE_INACTIVIDAD + 1) * 60_000), undefined])(
    "con la marca vencida o ausente cierra la sesión y borra sus cookies: %j",
    async (marca) => {
      const respuesta = await proxy(peticion(marca));
      expect(auth.signOut).toHaveBeenCalledWith({ scope: "local" });
      expect(respuesta.headers.get("location")).toBe("https://pades.ejemplo/ingresar?motivo=inactividad");
      expect(respuesta.cookies.get("sb-ficticio-auth-token")?.value).toBe("");
    },
  );

  it("sin configuración no deja entrar", async () => {
    vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "");
    expect((await proxy(peticion(String(Date.now())))).status).toBe(303);
    expect(auth.getUser).not.toHaveBeenCalled();
  });
});
