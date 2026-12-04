// RNF02: solo cuentas con correo de la Universidad (udg.mx y sus subdominios).
export function normalizarCorreo(correo: string): string {
  return correo.trim().toLowerCase();
}

export function esCorreoInstitucional(correo: string): boolean {
  return /^[^\s@]+@([a-z0-9-]+\.)*udg\.mx$/.test(normalizarCorreo(correo));
}
