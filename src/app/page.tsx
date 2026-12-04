import { modulos } from "@/modules";

const consulta = [
  { href: "/prototipo", texto: "Prototipo de interfaz (datos simulados)" },
  {
    href: "https://github.com/edelpinovs/PADES/wiki/Guia-de-consulta",
    texto: "Guía de consulta para dirección de tesis y cliente",
  },
  { href: "https://github.com/users/edelpinovs/projects/3", texto: "Tablero y cronograma" },
  { href: "https://github.com/edelpinovs/PADES/wiki", texto: "Documentación" },
  { href: "https://github.com/edelpinovs/PADES", texto: "Repositorio" },
];

export default function Inicio() {
  return (
    <>
      <div className="banda">
        <h1>Sistema web de gestión del programa de formación docente</h1>
        <p>
          La aplicación está en construcción. <a href="/ingresar">Ingresar con cuenta institucional</a>
        </p>
      </div>
      <main>
        <section aria-labelledby="consulta">
          <h2 id="consulta">Consultar el avance</h2>
          <ul className="enlaces">
            {consulta.map((enlace) => (
              <li key={enlace.href}>
                <a href={enlace.href}>{enlace.texto}</a>
              </li>
            ))}
          </ul>
        </section>
        <section aria-labelledby="modulos">
          <h2 id="modulos">Módulos planeados</h2>
          <ul className="rejilla">
            {modulos.map((modulo) => (
              <li key={modulo.id} className="tarjeta">
                <h3>{modulo.nombre}</h3>
                <p>{modulo.descripcion}</p>
              </li>
            ))}
          </ul>
        </section>
      </main>
    </>
  );
}
