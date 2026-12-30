"""profils_web.py — profilés IPE et HE (A, B, M) du site, lus dans le programme de vente ArcelorMittal V2026-3 (DE/catalogues/arcelormittal, p. 56 à 69).

Écrit web/src/profils.json : les cotes seulement (h, b, tw, tf, r en mm). Le site en déduit aire, inerties et modules par les formules
des pages 176 et 177 du catalogue ; controle_acier.py compare ces résultats aux valeurs imprimées, rangées dans travail/guide_calcul_plancher/donnees/profils_catalogue.json.

    python travail/outils/profils_web.py      (just profils-site, seulement si le catalogue change)
"""
from __future__ import annotations

import json
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
PDF = RACINE.parent / "DE" / "catalogues" / "arcelormittal" / "ArcelorMittal_Programme_de_vente_2026-3.pdf"
CATALOGUE = RACINE / "guide_calcul_plancher" / "donnees" / "profils_catalogue.json"
SITE = RACINE.parent / "web" / "src" / "profils.json"


def lignes(page):
    rang = {}
    for m in page.get_text("words"):
        rang.setdefault(round((m[1] + m[3]) / 4), []).append(m)
    for y in sorted(rang):
        t = [m[4] for m in sorted(rang[y])]
        n = 3 if t[0] == "HE" and len(t) > 2 and t[1].isdigit() and t[2] in ("A", "B", "M") else 2 if t[0] == "IPE" and len(t) > 2 and t[1].isdigit() else 0
        if n and len(t) > 15:
            yield " ".join(t[:n]), [float(v.replace(",", ".")) if v.replace(",", "").isdigit() else None for v in t[n:]]


def main():
    import pymupdf
    d, P = pymupdf.open(PDF), {}
    for i in range(55, 69):
        for nom, v in lignes(d[i]):
            if (nom.startswith("IPE") and int(nom.split()[1]) > 600) or v[0] is None:
                continue
            if None in v[1:9]:
                raise SystemExit(f"page {i + 1}, ligne illisible : {nom} {v}")
            p = P.setdefault(nom, dict(nom=nom))
            if v[1] < 1200 and v[2] <= 320 and v[3] < 60 and "h" not in p and i % 2 == 1:        # page de gauche : cotes
                p.update(masse=v[0], h=v[1], b=v[2], tw=v[3], tf=v[4], r=v[5], A=v[8])
            elif i % 2 == 0:                                                                      # page de droite : valeurs statiques
                p.update(Iy=v[1], Wely=v[2], Wply=v[3], Avz=v[5], Iz=v[6], Welz=v[7], It=v[11], Iw=v[12] * 1000, classe355=v[13])
    faux = [n for n, p in P.items() if len(p) != 17]
    if faux:
        raise SystemExit(f"profilés incomplets : {faux}")
    ordre = {"IPE": 0, "A": 1, "B": 2, "M": 3}
    L = sorted(P.values(), key=lambda p: (ordre[p["nom"].split()[-1] if p["nom"].startswith("HE") else "IPE"], int(p["nom"].split()[1])))
    CATALOGUE.write_text(json.dumps(dict(source="ArcelorMittal, programme de vente V2026-3, p. 56 à 69", profils=L), ensure_ascii=False, indent=1), encoding="utf-8")
    SITE.write_text("[\n" + ",\n".join(json.dumps({k: p[k] for k in ("nom", "h", "b", "tw", "tf", "r")}, ensure_ascii=False) for p in L) + "\n]\n", encoding="utf-8", newline="\n")
    print(len(L), "profilés :", ", ".join(p["nom"] for p in L))


if __name__ == "__main__":
    if not PDF.exists():
        raise SystemExit("Catalogue ArcelorMittal V2026-3 absent : le télécharger chez ArcelorMittal et le ranger sous " + str(PDF) + ". Les valeurs déjà lues sont versionnées ; cette recette ne sert qu'à les relire.")
    main()
