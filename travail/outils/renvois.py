"""renvois.py — numéros et pages des étiquettes des guides, pour leurs renvois croisés (donnees/renvois.json).

Un renvoi vers un autre guide change peu la mise en page, mais il peut la changer : on relit jusqu'à ce que rien ne bouge.
"""
import json
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guides_calcul" / "donnees" / "renvois.json"
PROJET = RACINE.parent
GUIDES = {k: g["fichier"] + ".typ" for k, g in json.loads((RACINE / "guides_calcul/donnees/guides.json").read_text(encoding="utf-8"))["guides"].items()}


def etiquettes(g):
    r = subprocess.run(["typst", "eval", "--root", str(RACINE), "--font-path", str(RACINE / "assets" / "fonts"), "query(<renvois>).first().value", "--in", str(RACINE / "guides_calcul" / GUIDES[g])],
                       capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(r.stderr[-3000:])
    return {e[0]: dict(guide=g, numero=e[1], page=e[2]) for e in json.loads(r.stdout)}


# Table des règles du site, lue par l'annexe du guide d'investigations : une seule source, web/textes/0-regles.md
(RACINE / "guides_calcul/donnees/regles_site.yml").write_text((PROJET / "web/textes/0-regles.md").read_text(encoding="utf-8").split("\n---")[0].removeprefix("---").lstrip() + "\n", encoding="utf-8", newline="\n")

for tour in range(1, 6):
    with ThreadPoolExecutor(3) as ex:
        L = list(ex.map(etiquettes, GUIDES))
    double = {k for i, a in enumerate(L) for b in L[i + 1:] for k in set(a) & set(b)}
    if double:
        raise SystemExit(f"étiquettes présentes dans deux guides : {sorted(double)}")
    neuf = json.dumps({k: v for a in L for k, v in a.items()}, ensure_ascii=False, indent=0)
    if SORTIE.exists() and SORTIE.read_text(encoding="utf-8") == neuf:
        print("renvois : " + ", ".join(f"{g} {len(a)}" for g, a in zip(GUIDES, L)) + f" étiquettes ; stables au tour {tour}")
        break
    SORTIE.write_text(neuf, encoding="utf-8")
else:
    raise SystemExit("les renvois ne se stabilisent pas en cinq tours")
