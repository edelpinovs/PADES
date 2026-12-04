"use client";

import { useActionState } from "react";
import { iniciarSesion } from "@/lib/auth/acciones";

export function Formulario() {
  const [estado, enviar, enviando] = useActionState(iniciarSesion, {});
  return (
    <form action={enviar} className="formulario">
      <label htmlFor="correo">Correo institucional</label>
      <input
        id="correo"
        name="correo"
        type="email"
        autoComplete="username"
        defaultValue={estado.correo}
        required
      />
      <label htmlFor="contrasena">Contraseña</label>
      <input
        id="contrasena"
        name="contrasena"
        type="password"
        autoComplete="current-password"
        required
      />
      <p role="alert" className="error">
        {estado.error}
      </p>
      <button type="submit" disabled={enviando}>
        {enviando ? "Ingresando…" : "Ingresar"}
      </button>
    </form>
  );
}
