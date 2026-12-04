#!/usr/bin/env python3
"""Crea en GitHub las etiquetas, hitos, issues y el Project a partir de backlog.py.

Sin argumentos solo simula. Con --apply ejecuta. Se puede repetir: lo que ya
existe (por nombre o por el identificador [ID] del título) no se duplica.

    python tools/github/bootstrap.py
    python tools/github/bootstrap.py --apply
    python tools/github/bootstrap.py --apply --only labels milestones
"""
import argparse
import json
import re
import subprocess
import sys
import time

import backlog as B

sys.stdout.reconfigure(encoding="utf-8")
STEPS = ["repo", "labels", "milestones", "issues", "project"]

STATUS = [("Backlog", "GRAY"), ("Listo", "BLUE"), ("En progreso", "YELLOW"),
          ("En revisión", "PURPLE"), ("Bloqueado", "RED"), ("Hecho", "GREEN")]
PHASES = ["P0", "F1", "F2", "F3", "F4", "F5", "F6", "F7"]
MS_PHASE = {"P0": "P0", "F1": "F1", "F2": "F2", "F3": "F3", "S0": "F4", "S1": "F4",
            "S2": "F4", "S3": "F4", "S4": "F4", "S5": "F4", "SE": "F4", "F5": "F5",
            "E4": "F6", "PP": "F6", "E5": "F6", "AN": "F6", "F7": "F7"}


def gh(*args, data=None, check=True):
    cmd = ["gh", *args]
    if data is not None:
        cmd += ["--input", "-"]
    r = subprocess.run(cmd, input=json.dumps(data) if data is not None else None,
                       capture_output=True, text=True, encoding="utf-8")
    if check and r.returncode:
        sys.exit(f"Falló: {' '.join(cmd)}\n{r.stderr}")
    return r.stdout


def gh_json(*args, **kw):
    out = gh(*args, **kw)
    return json.loads(out) if out.strip() else None


def paged(path):
    pages = gh_json("api", "--paginate", "--slurp", path) or []
    return [x for page in pages for x in page]


# ------------------------------------------------------------ cuerpos
def key_of(title):
    m = re.match(r"\[([A-Z0-9\-]+)\]", title)
    return m.group(1) if m else None


def epic_issue(eid, spec):
    title, type_, module, ms = spec
    children = [i for i in B.ITEMS if i["epic"] == eid]
    body = ("## Objetivo\n" + title + "\n\n## Alcance\n"
            + "\n".join(f"- {c['id']} · {c['title']}" for c in children)
            + "\n\nLas historias y tareas se vinculan como sub-issues.")
    labels = ["tipo:épica"] + ([f"módulo:{module}"] if module else [])
    return dict(id=eid, title=f"[{eid}] {title}", body=body, labels=labels,
                ms=ms, prio=None, points=None, module=module, oe=None)


def item_issue(i):
    module = i.get("module") or B.EPICS[i["epic"]][2]
    parts = []
    if i.get("story"):
        parts.append("## Historia\n" + i["story"])
    parts.append("## Criterios de aceptación\n"
                 + "\n".join(f"- [ ] {c}" for c in i["criteria"]))
    trace = [f"- Requisito o tarea: `{i['id']}`", f"- Épica: `{i['epic']}`"]
    if i.get("source"):
        trace.append(f"- Fuente: {i['source']}")
    if i.get("oe") and i["oe"] != "—":
        trace.append(f"- Objetivo específico: {i['oe']}")
    parts.append("## Trazabilidad\n" + "\n".join(trace))
    if i["type"] in ("historia", "rnf"):
        parts.append("> Requisito **preliminar** hasta la validación E1.\n\n"
                     "## Definición de Terminado\n- [ ] Criterios de aceptación cumplidos\n"
                     "- [ ] Pruebas automatizadas aprobadas en CI\n- [ ] Revisión registrada")
    labels = [f"tipo:{i['type']}", f"prioridad:{i['prio']}", *i.get("extra", [])]
    if module:
        labels.append(f"módulo:{module}")
    return dict(id=i["id"], title=f"[{i['id']}] {i['title']}", body="\n\n".join(parts),
                labels=labels, ms=i["ms"], prio=i["prio"], points=i.get("points"),
                module=module, oe=i.get("oe"), epic=i["epic"],
                blocked="bloqueado" in i.get("extra", []))


def all_issues():
    return ([epic_issue(k, v) for k, v in B.EPICS.items()]
            + [item_issue(i) for i in B.ITEMS])


def validate():
    labels = {l[0] for l in B.LABELS}
    ids = [i["id"] for i in all_issues()]
    assert len(ids) == len(set(ids)), "identificadores repetidos"
    for i in all_issues():
        assert i["ms"] in B.MILESTONES, f"{i['id']}: hito desconocido {i['ms']}"
        missing = set(i["labels"]) - labels
        assert not missing, f"{i['id']}: etiquetas sin definir {missing}"
        assert i.get("epic") is None or i["epic"] in B.EPICS, i["id"]


# ------------------------------------------------------------ pasos
def do_repo(apply):
    print("== Repositorio: descripción y temas")
    if not apply:
        return
    gh("repo", "edit", B.REPO, "--enable-issues", "--enable-wiki", "--enable-projects",
       "--delete-branch-on-merge",
       "--description", "Sistema web para la gestión del PADES (Universidad de Guadalajara). Prototipo académico de tesis.",
       "--add-topic", "nextjs,supabase,postgresql,design-science-research,thesis,higher-education")


def do_labels(apply):
    print(f"== Etiquetas: {len(B.LABELS)}")
    if not apply:
        return
    for name, color, desc in B.LABELS:
        gh("label", "create", name, "-R", B.REPO, "--color", color,
           "--description", desc, "--force")


def do_milestones(apply):
    print(f"== Hitos: {len(B.MILESTONES)}")
    for k, (title, start, end, _) in B.MILESTONES.items():
        print(f"   {k:3} {start} → {end}  {title}")
    if not apply:
        return
    have = {m["title"] for m in paged(f"repos/{B.REPO}/milestones?state=all&per_page=100")}
    for title, start, end, desc in B.MILESTONES.values():
        if title not in have:
            gh("api", f"repos/{B.REPO}/milestones", "-X", "POST",
               data={"title": title, "due_on": f"{end}T23:59:00Z",
                     "description": f"{desc} Periodo: {start} a {end}."})


def existing_issues():
    found = {}
    for i in paged(f"repos/{B.REPO}/issues?state=all&per_page=100"):
        if "pull_request" not in i and key_of(i["title"]):
            found[key_of(i["title"])] = i
    return found


def do_issues(apply):
    issues = all_issues()
    print(f"== Issues: {len(issues)} ({len(B.EPICS)} épicas)")
    if not apply:
        return
    ms = {m["title"]: m["number"] for m in paged(f"repos/{B.REPO}/milestones?state=all&per_page=100")}
    have = existing_issues()
    for i in issues:
        if i["id"] in have:
            continue
        title = B.MILESTONES[i["ms"]][0]
        if title not in ms:
            sys.exit("Faltan hitos: ejecuta primero --only milestones")
        have[i["id"]] = gh_json("api", f"repos/{B.REPO}/issues", "-X", "POST",
                                data={"title": i["title"], "body": i["body"],
                                      "labels": i["labels"], "milestone": ms[title]})
        print("   creado", i["title"])
        time.sleep(1.5)  # evita el límite secundario de GitHub
    print("== Sub-issues")
    for eid in B.EPICS:
        path = f"repos/{B.REPO}/issues/{have[eid]['number']}/sub_issues"
        linked = {s["id"] for s in paged(path + "?per_page=100")}
        for i in B.ITEMS:
            if i["epic"] == eid and have[i["id"]]["id"] not in linked:
                gh("api", path, "-X", "POST", data={"sub_issue_id": have[i["id"]]["id"]})
                time.sleep(0.5)


def graphql(query, **variables):
    return gh_json("api", "graphql", data={"query": query, "variables": variables})


def do_project(apply):
    modules = sorted({i["module"] for i in all_issues() if i["module"]})
    selects = {
        "Fase": PHASES,
        "Sprint": ["S0", "S1", "S2", "S3", "S4", "S5", "SE"],
        "MoSCoW": ["Must", "Should", "Could"],
        "Módulo": modules,
        "Objetivo": ["OE1", "OE2", "OE3", "OE4", "OE5"],
    }
    others = {"Puntos": "NUMBER", "Inicio": "DATE", "Fin": "DATE"}
    print(f"== Project «{B.PROJECT_TITLE}»: campos {', '.join([*selects, *others])}")
    if not apply:
        return
    projects = gh_json("project", "list", "--owner", B.OWNER, "--format", "json", "--limit", "100")["projects"]
    p = next((x for x in projects if x["title"] == B.PROJECT_TITLE), None)
    if p is None:
        p = gh_json("project", "create", "--owner", B.OWNER, "--title", B.PROJECT_TITLE, "--format", "json")
    num, pid = str(p["number"]), p["id"]
    gh("project", "link", num, "--owner", B.OWNER, "--repo", B.REPO, check=False)

    def fields():
        res = gh_json("project", "field-list", num, "--owner", B.OWNER, "--format", "json", "--limit", "50")
        return {f["name"]: f for f in res["fields"]}

    f = fields()
    if [o["name"] for o in f["Status"]["options"]] != [s for s, _ in STATUS]:
        # Reemplazar las opciones borra los valores ya asignados; solo ocurre la primera vez.
        graphql("mutation($f:ID!,$o:[ProjectV2SingleSelectFieldOptionInput!]){"
                "updateProjectV2Field(input:{fieldId:$f,singleSelectOptions:$o}){clientMutationId}}",
                f=f["Status"]["id"],
                o=[{"name": n, "color": c, "description": ""} for n, c in STATUS])
    for name, options in selects.items():
        if name not in f:
            gh("project", "field-create", num, "--owner", B.OWNER, "--name", name,
               "--data-type", "SINGLE_SELECT", "--single-select-options", ",".join(options))
    for name, dtype in others.items():
        if name not in f:
            gh("project", "field-create", num, "--owner", B.OWNER, "--name", name, "--data-type", dtype)
    f = fields()

    def option(field, value):
        return next(o["id"] for o in f[field]["options"] if o["name"] == value)

    have = existing_issues()
    listed = gh_json("project", "item-list", num, "--owner", B.OWNER, "--format", "json", "--limit", "500")
    # «Fin» es el último campo que se asigna: si existe, el elemento ya quedó cargado
    # y no se toca, para no pisar el avance registrado a mano en el tablero.
    loaded = {x["content"].get("url") for x in listed["items"] if x.get("fin")}
    for i in all_issues():
        if i["id"] in have and have[i["id"]]["html_url"] in loaded:
            continue
        if i["id"] not in have:
            sys.exit("Faltan issues: ejecuta primero --only issues")
        item = gh_json("project", "item-add", num, "--owner", B.OWNER,
                       "--url", have[i["id"]]["html_url"], "--format", "json")["id"]

        def setv(field, flag, value):
            gh("project", "item-edit", "--id", item, "--project-id", pid,
               "--field-id", f[field]["id"], flag, str(value))

        def sel(field, value):
            setv(field, "--single-select-option-id", option(field, value))

        status = "Bloqueado" if i.get("blocked") else ("Listo" if i["ms"] in ("P0", "F1") else "Backlog")
        sel("Status", status)
        sel("Fase", MS_PHASE[i["ms"]])
        if i["ms"] in selects["Sprint"]:
            sel("Sprint", i["ms"])
        if i["prio"]:
            sel("MoSCoW", i["prio"].capitalize())
        if i["module"]:
            sel("Módulo", i["module"])
        if i.get("oe") in selects["Objetivo"]:
            sel("Objetivo", i["oe"])
        if i["points"]:
            setv("Puntos", "--number", i["points"])
        _, start, end, _ = B.MILESTONES[i["ms"]]
        setv("Inicio", "--date", start)
        setv("Fin", "--date", end)
        print("   en tablero", i["id"])


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--apply", action="store_true", help="ejecutar de verdad")
    ap.add_argument("--only", nargs="+", choices=STEPS, default=STEPS)
    a = ap.parse_args()
    validate()
    print(f"Destino: {B.REPO}  ·  modo: {'APLICAR' if a.apply else 'simulación'}\n")
    for step in STEPS:
        if step in a.only:
            globals()[f"do_{step}"](a.apply)
    if not a.apply:
        print("\nNada se modificó. Repite con --apply para crear.")


if __name__ == "__main__":
    main()
