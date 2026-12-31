"""Contrôle : sous chaque titre du PDF, il reste de quoi écrire au moins N lignes, et quelque chose suit bien le titre sur la page."""
import re
import sys
from pathlib import Path

import pymupdf

theme = (Path(__file__).parents[1] / "report-theme.typ").read_text(encoding="utf-8")
N = int(re.search(r"lignes-sous-titre = (\d+)", theme)[1])
doc, fautes, titres = pymupdf.open(sys.argv[1]), [], 0
for niveau, titre, page, d in doc.get_toc(simple=False):
    p = doc[page - 1]
    bas = p.rect.height - 1.9 / 2.54 * 72
    y = d["to"].y
    mots = [w for w in p.get_text("words") if y + 14 < w[1] < bas]
    lignes = [im["bbox"] for im in p.get_image_info() if im["bbox"][3] > y + 14]
    reste = (bas - y) / 13
    titres += 1
    if reste < N or not (mots or lignes):
        fautes.append(f"p. {page} « {titre} » : {reste:.1f} lignes")
print(f"{titres} titres contrôlés, minimum {N} lignes : " + ("OK" if not fautes else "À REVOIR\n" + "\n".join(fautes)))
sys.exit(bool(fautes))
