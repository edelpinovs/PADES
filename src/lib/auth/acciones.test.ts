import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { cerrarSesion, iniciarSesion } from "./acciones";
import { COOKIE_DE_ACTIVIDAD } from "./inactividad";

const auth = { signInWithPassword: vi.fn(), signOut: vi.fn() };
const almacen = { set: vi.fn(), delete: vi.fn() };

vi.mock("@/lib/supabase/servidor", () => ({ crearClienteServidor: async () => ({ auth }) }));
vi.mock("next/headers", () => ({ cookies: async () => almacen }));
vi.mock("next/navigation", () => ({
  redirect: (destino: string) => {
    throw new Error(`redirect:${destino}`);
  },
}));

function formulario(correo: string, contrasena: string) {
  const datos = new FormData();
  datos.set("correo", correo);
  datos.set("contrasena", contrasena);
  return datos;
}

beforeEach(() => {
  vi.resetAllMocks();
  vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "https://ficticio.supabase.co");
  vi.stubEnv("NEXT_PUBLIC_SUPABASE_ANON_KEY", "sb_publishable_ficticia");
});
afterEach(() => vi.unstubAllEnvs());

describe("iniciar sesión", () => {
  it("entra con correo institucional, marca la actividad y lleva al panel", async () => {
    auth.signInWithPassword.mockResolvedValue({ error: null });
    await expect(iniciarSesion({}, formulario(" Persona@UDG.mx ", "ficticia-123"))).rejects.toThrow("redirect:/panel");
    expect(auth.signInWithPassword).toHaveBeenCalledWith({ email: "persona@udg.mx", password: "ficticia-123" });
    expect(almacen.set).toHaveBeenCalledWith(COOKIE_DE_ACTIVIDAD, expect.stringMatching(/^\d+$/), expect.objectContaining({ httpOnly: true }));
  });

  it("no consulta al servidor con un correo ajeno a la Universidad", async () => {
    const estado = await iniciarSesion({}, formulario("a@gmail.com", "ficticia-123"));
    expect(estado.error).toMatch(/institucional/);
    expect(auth.signInWithPassword).not.toHaveBeenCalled();
  });

  it("pide la contraseña", async () => {
    expect((await iniciarSesion({}, formulario("a@udg.mx", ""))).error).toMatch(/contraseña/);
    expect(auth.signInWithPassword).not.toHaveBeenCalled();
  });

  it.each([
    [400, /incorrectos/],
    [429, /Demasiados/],
    [500, /más tarde/],
  ])("ante un error %i responde sin detalles internos ni cookie", async (status, mensaje) => {
    auth.signInWithPassword.mockResolvedValue({ error: { status, message: "detalle interno" } });
    const estado = await iniciarSesion({}, formulario("a@udg.mx", "ficticia-123"));
    expect(estado.error).toMatch(mensaje);
    expect(JSON.stringify(estado)).not.toContain("detalle");
    expect(JSON.stringify(estado)).not.toContain("ficticia-123");
    expect(almacen.set).not.toHaveBeenCalled();
  });

  it("avisa si el ambiente no está configurado", async () => {
    vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "");
    expect((await iniciarSesion({}, formulario("a@udg.mx", "ficticia-123"))).error).toMatch(/configurado/);
  });
});

describe("cerrar sesión", () => {
  it("cierra solo esta sesión, borra la marca y vuelve a ingresar", async () => {
    await expect(cerrarSesion()).rejects.toThrow("redirect:/ingresar");
    expect(auth.signOut).toHaveBeenCalledWith({ scope: "local" });
    expect(almacen.delete).toHaveBeenCalledWith(COOKIE_DE_ACTIVIDAD);
  });
});
