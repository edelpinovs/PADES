#!/usr/bin/env python3
"""Publica la carpeta wiki/ en la wiki de GitHub. Sin --apply solo lista.

Requisito previo (una sola vez): GitHub no crea el repositorio de la wiki por API.
Hay que abrir https://github.com/<repo>/wiki y guardar una primera página.
"""
import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import backlog as B

sys.stdout.reconfigure(encoding="utf-8")
SRC = Path(__file__).resolve().parents[2] / "wiki"


def git(cwd, *args, check=True):
    return subprocess.run(["git", "-C", str(cwd), *args], check=check)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true")
    apply = ap.parse_args().apply
    pages = sorted(SRC.glob("*.md"))
    print(f"{len(pages)} páginas:", ", ".join(p.stem for p in pages))
    if not apply:
        return
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        url = f"https://github.com/{B.REPO}.wiki.git"
        if subprocess.run(["git", "clone", url, tmp]).returncode:
            sys.exit("No se pudo clonar la wiki. Crea la primera página desde la web y repite.")
        for p in pages:
            shutil.copy(p, Path(tmp) / p.name)
        git(tmp, "add", "-A")
        if git(tmp, "diff", "--cached", "--quiet", check=False).returncode == 0:
            print("Sin cambios.")
            return
        git(tmp, "commit", "-m", "docs: sincronizar wiki desde el repositorio")
        git(tmp, "push")


if __name__ == "__main__":
    main()
