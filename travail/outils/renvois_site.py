"""renvois_site.py — contrôle des renvois du site vers les guides publiés : la page visée porte le titre annoncé, et le numéro imprimé en bas est celui annoncé.

    python travail/outils/renvois_site.py        (fin de « just guides-site »)
"""
import json
import re
from pathlib import Path

import pymupdf

PROJET = Path(__file__).resolve().parents[2]
R = json.loads((PROJET / "travail/guides_calcul/donnees/renvois.json").read_text(encoding="utf-8"))
cites = json.loads((PROJET / "web/src/donnees.json").read_text(encoding="utf-8"))["renvois"]
C = json.loads((PROJET / "travail/guides_calcul/donnees/guides.json").read_text(encoding="utf-8"))
G = {k: pymupdf.open(PROJET / f"web/public/guides/{g['fichier']}.pdf") for k, g in C["guides"].items()}
fautes = []
for k in cites:
    v = R[k]
    p = G[v["guide"]][v["page"] - 1]
    if not re.search(rf"(?m)^\s*{re.escape(v['numero'])}(?!\.?\d)", p.get_text()):
        fautes.append(f"{k} : la partie {v['numero']} n'est pas à la page {v['page']} du guide {v['guide']}")
    folio = re.search(r"(\d+)\s*/\s*\d+", p.get_text(clip=pymupdf.Rect(0, p.rect.height * .9, p.rect.width / 2, p.rect.height)))
    if folio and int(folio[1]) != v["page"]:
        fautes.append(f"{k} : page {v['page']} annoncée, {folio[1]} imprimée")
    if k not in G[v["guide"]].resolve_names():
        fautes.append(f"{k} : destination nommée absente du guide {v['guide']}")
# Les guides suivent le site : leur table des règles doit être celle du site, et la version publiée celle des sources
regles = (PROJET / "web/textes/0-regles.md").read_text(encoding="utf-8").split("\n---")[0].removeprefix("---").strip()
if (PROJET / "travail/guides_calcul/donnees/regles_site.yml").read_text(encoding="utf-8").strip() != regles:
    fautes.append("les règles du site ont changé depuis les guides : lancer « just publier », puis « just web »")
v = f"Version {C['version']} du {C['date_texte']}"
for g in G:
    if not any(v in p.get_text().replace("\xa0", " ") for p in list(G[g])[:3]):
        fautes.append(f"guide {g} : « {v} » absent du PDF publié, lancer « just publier »")
if fautes:
    raise SystemExit("\n".join(fautes))
print(f"renvois du site : {len(cites)} contrôlés (titre, numéro imprimé, destination nommée)")
