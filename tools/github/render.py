#!/usr/bin/env python3
"""Genera desde backlog.py las tablas de la wiki y la matriz de trazabilidad.

    python tools/github/render.py
"""
import csv
from pathlib import Path

import backlog as B

ROOT = Path(__file__).resolve().parents[2]
NOTE = "<!-- Generado por tools/github/render.py. No editar a mano. -->\n\n"


def cell(text):
    return str(text).replace("|", "\\|")


def table(head, rows):
    out = ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    out += ["| " + " | ".join(cell(c) for c in r) + " |" for r in rows]
    return "\n".join(out) + "\n"


def write(path, text):
    p = ROOT / path
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf-8", newline="\n")
    print("escrito", path)


def sprint_points():
    rows = []
    for k in ["S0", "S1", "S2", "S3", "S4", "S5", "SE"]:
        title, start, end, _ = B.MILESTONES[k]
        items = [i for i in B.ITEMS if i["ms"] == k]
        pts = {p: sum(i.get("points") or 0 for i in items if i["prio"] == p)
               for p in ("must", "should", "could")}
        rows.append([title.replace("F4 · ", ""), f"{start} → {end}",
                     ", ".join(i["id"] for i in items),
                     pts["must"], pts["should"] + pts["could"], sum(pts.values())])
    return rows


def main():
    rf = [[i["id"], i["title"], B.EPICS[i["epic"]][2], i["prio"].capitalize(),
           i["ms"], i["points"], i["source"]] for i in B.FUNCTIONAL]
    rnf = [[i["id"], i["title"], i["source"].split("· ")[1], i["criteria"][1].removeprefix("Verificación: ")]
           for i in B.NONFUNCTIONAL]
    write("wiki/Requisitos.md", NOTE
          + "# Requisitos\n\nPreliminares hasta la validación E1. El detalle y los criterios de aceptación están en cada issue.\n\n"
          + "## Funcionales\n\n" + table(["ID", "Requisito", "Módulo", "MoSCoW", "Sprint", "Puntos", "Fuente"], rf)
          + "\n## No funcionales\n\n" + table(["ID", "Requisito", "Característica", "Verificación"], rnf))

    ms = [[k, v[0], v[1], v[2], v[3]] for k, v in B.MILESTONES.items()]
    write("wiki/Cronograma-y-sprints.md", NOTE
          + "# Cronograma y sprints\n\n## Hitos\n\n" + table(["Clave", "Hito", "Inicio", "Fin", "Nota"], ms)
          + "\n## Plan de sprints\n\n"
          + table(["Sprint", "Periodo", "Contenido", "Puntos Must", "Puntos Should/Could", "Total"], sprint_points())
          + "\nLos puntos son una estimación inicial; se recalibran con la velocidad observada. "
            "Si al cerrar S2 la velocidad es menor al 80 % de lo planeado, se aplica el "
            "[criterio de recorte](Proceso-Scrum#criterio-de-recorte).\n\n"
            "> Confirmar la semana de receso de primavera de 2027 con el calendario escolar oficial.\n")

    path = ROOT / "docs/requisitos/matriz-regla-requisito-prueba.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["fuente", "requisito", "titulo", "prioridad", "sprint", "criterio", "caso_de_prueba", "resultado"])
        for i in B.FUNCTIONAL:
            for n, c in enumerate(i["criteria"], 1):
                w.writerow([i["source"], i["id"], i["title"], i["prio"], i["ms"], c, f"CP-{i['id']}-{n:02d}", ""])
    print("escrito", path.relative_to(ROOT))


if __name__ == "__main__":
    main()
