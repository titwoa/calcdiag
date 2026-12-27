"""profils_u.py — profilés en U (UPE et UPN) du site, lus dans le programme de vente ArcelorMittal V2026-3 (DE/catalogues/arcelormittal, p. 104, 105, 108 et 109).

Écrit web/src/profils-u.json : cotes et valeurs statiques imprimées (mm, cm², cm³, cm⁴, kg/m). Les UAP ne sont plus au catalogue.

    python travail/outils/profils_u.py      (just profils-site, seulement si le catalogue change)
"""
from __future__ import annotations

import json

from profils_web import PDF, SITE


def lignes(page):
    rang = {}
    for m in page.get_text("words"):
        rang.setdefault(round((m[1] + m[3]) / 4), []).append(m)
    for y in sorted(rang):
        t = [m[4] for m in sorted(rang[y])]
        if t[0] in ("UPE", "UPN") and len(t) > 12 and t[1].isdigit():
            yield " ".join(t[:2]), [float(v.replace(",", ".")) for v in t[2:] if v.replace(",", "").isdigit()]


def main():
    import pymupdf
    d, P = pymupdf.open(PDF), {}
    for i in (103, 104, 107, 108):
        for nom, v in lignes(d[i]):
            p = P.setdefault(nom, dict(nom=nom))
            if i in (103, 107):                                  # UPE : G h b tw tf r hi d A ; UPN : G h b tw tf r1 r2 d A
                p.update(zip(("G", "h", "b", "tw", "tf", "r"), v[:6]), d=v[7], A=v[8])
            else:                                                # G Iy Wel Wpl iy Avz Iz
                p.update(Iy=v[1], Wel=v[2], Wpl=v[3], Avz=v[5], Iz=v[6])
    faux = [n for n, p in P.items() if len(p) != 14 or abs(p["Iy"] / (p["h"] / 20) / p["Wel"] - 1) > .012 or abs(p["A"] * .785 / p["G"] - 1) > .012]
    if faux:
        raise SystemExit(f"profilés incomplets ou incohérents : {faux}")
    L = sorted((p for p in P.values() if p["h"] >= 80), key=lambda p: (p["nom"][:3], p["h"]))
    (SITE.parent / "profils-u.json").write_text("[\n" + ",\n".join(json.dumps(p, ensure_ascii=False) for p in L) + "\n]\n", encoding="utf-8", newline="\n")
    print(len(L), "profilés :", ", ".join(p["nom"] for p in L))


if __name__ == "__main__":
    if not PDF.exists():
        raise SystemExit("Catalogue ArcelorMittal V2026-3 absent : le télécharger chez ArcelorMittal et le ranger sous " + str(PDF) + ". Les valeurs déjà lues sont versionnées ; cette recette ne sert qu'à les relire.")
    main()
