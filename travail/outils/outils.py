"""outils.py — dit ce qui manque sur cet ordinateur, et à quoi cela sert.

    python travail/outils/outils.py        (just outils ; n'emploie que la bibliothèque standard)
"""
from __future__ import annotations

import importlib.util
import os
import shutil
import subprocess
import sys
from pathlib import Path

PROJET = Path(__file__).resolve().parents[2]
PF, LOCAL = Path("C:/Program Files"), Path(os.environ.get("LOCALAPPDATA", "."))


def version(prog, *args):
    r = subprocess.run([prog, *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    return next((x.strip() for x in (r.stdout + r.stderr).splitlines() if x.strip()), "")


def programme(nom, *motifs):
    trouve = shutil.which(nom)
    return trouve or next((str(p) for d, m in motifs for p in sorted(d.glob(m), reverse=True)), None)


def polices(nom):
    dossiers = [PROJET / "travail/assets/fonts", LOCAL / "Microsoft/Windows/Fonts", Path("C:/Windows/Fonts")]
    return next((str(p) for d in dossiers for p in d.glob(f"{nom}*")), None)


lignes = [
    ("Python 3.13", sys.version_info[:2] == (3, 13) and sys.executable, sys.version.split()[0], "tous les calculs et contrôles"),
    ("Bibliothèques Python", all(importlib.util.find_spec(m) for m in ("ezdxf", "matplotlib", "openpyxl", "pymupdf", "pikepdf", "Pynite", "yaml", "scipy", "lxml", "PIL")), "", "lancer « just installer »"),
]
for nom, exe, args, sert in (
    ("Typst", programme("typst"), ("--version",), "tous les PDF (0.15.1)"),
    ("Node.js", programme("node"), ("--version",), "le site (26)"),
    ("ImageMagick", programme("magick", (PF, "ImageMagick*/magick.exe")), ("--version",), "photos des guides, logo"),
    ("Ghostscript", programme("gswin64c", (PF, "gs/gs*/bin/gswin64c.exe")), ("--version",), "compression des guides"),
    ("LibreOffice", programme("soffice", (PF, "LibreOffice/program/soffice.exe")), None, "classeurs Excel, relevés, note d'un bâtiment"),
    ("Edge", programme("msedge", (Path("C:/Program Files (x86)"), "Microsoft/Edge/Application/msedge.exe")), None, "just web-essai et notes d'exemple"),
    ("CalculiX (FreeCAD)", programme("ccx", (PF, "FreeCAD*/bin/ccx.exe"), (LOCAL / "Programs", "FreeCAD*/bin/ccx.exe")), None, "just comparer"),
    ("Rhino 9", programme("Rhino", (PF, "Rhino 9/System/Rhino.exe")), None, "just maquette, dessins de la note du diagnostic"),
):
    lignes.append((nom, exe, version(exe, *args) if exe and args else "", sert))
lignes += [
    ("Police Satoshi", polices("Satoshi-Regular"), "", "mise en page des guides : fontshare.com/fonts/satoshi, à installer dans Windows"),
    ("Police Black Han Sans", polices("BlackHanSans"), "", "just logo : fonts.google.com"),
    ("Bibliothèques du site", (PROJET / "web/node_modules").exists(), "", "lancer « just installer »"),
    ("Documents (DE/)", (PROJET / "DE/catalogues").exists(), "", "dépôt privé, normes et catalogues relus par certains contrôles : just documents"),
]
for nom, present, detail, sert in lignes:
    print(f"{'présent' if present else 'ABSENT ':<8} {nom:<24} {detail[:48] if present else 'sert à : ' + sert}")
manque = [x[0] for x in lignes if not x[1]]
print("\nRien ne manque." if not manque else f"\nManque : {', '.join(manque)}.")
