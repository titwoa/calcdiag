"""renvois.py — numéros et pages des étiquettes des deux guides, pour leurs renvois croisés (donnees/renvois.json).

Un renvoi vers l'autre guide change peu la mise en page, mais il peut la changer : on relit jusqu'à ce que rien ne bouge.
"""
import json
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "renvois.json"
PROJET = RACINE.parent
GUIDES = {"1": "Guide_1_terrain.typ", "2": "Guide_2_reference.typ"}


def etiquettes(g):
    r = subprocess.run(["typst", "eval", "--root", str(RACINE), "--font-path", str(RACINE / "assets" / "fonts"), "query(<renvois>).first().value", "--in", str(RACINE / "guide_calcul_plancher" / GUIDES[g])],
                       capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(r.stderr[-3000:])
    return {e[0]: dict(guide=g, numero=e[1], page=e[2]) for e in json.loads(r.stdout)}


# Table des règles du site, lue par l'annexe du guide 2 : une seule source, web/textes/0-regles.md
(RACINE / "guide_calcul_plancher/donnees/regles_site.yml").write_text((PROJET / "web/textes/0-regles.md").read_text(encoding="utf-8").split("\n---")[0].removeprefix("---").lstrip() + "\n", encoding="utf-8", newline="\n")

for tour in range(1, 6):
    with ThreadPoolExecutor(2) as ex:
        a, b = ex.map(etiquettes, GUIDES)
    double = set(a) & set(b)
    if double:
        raise SystemExit(f"étiquettes présentes dans les deux guides : {sorted(double)}")
    neuf = json.dumps({**a, **b}, ensure_ascii=False, indent=0)
    if SORTIE.exists() and SORTIE.read_text(encoding="utf-8") == neuf:
        print(f"renvois : {len(a)} étiquettes dans le guide 1, {len(b)} dans le guide 2 ; stables au tour {tour}")
        break
    SORTIE.write_text(neuf, encoding="utf-8")
else:
    raise SystemExit("les renvois ne se stabilisent pas en cinq tours")
