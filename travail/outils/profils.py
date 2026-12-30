"""profils.py — profilés HE lus dans le programme de vente ArcelorMittal V2026-3 (DE/catalogues/arcelormittal, pages 66 à 69).

Écrit travail/guide_calcul_plancher/donnees/profils.json : h, b, tw, tf, r (mm), A (cm²), G (kg/m), Iy, Iz (cm⁴), Wely, Wply (cm³), Avz (cm²),
facteurs de massiveté à 4 faces, contour et caisson (1/m). iz n'est imprimé qu'avec une décimale : il est recalculé, √(Iz / A).

    python travail/outils/profils.py      (just calculs profils, seulement si le catalogue change)
"""
from __future__ import annotations

import json
import math
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "profils.json"
SOURCE = "ArcelorMittal, programme de vente V2026-3, p. 66 à 69"
PDF = RACINE.parent / "DE" / "catalogues" / "arcelormittal" / "ArcelorMittal_Programme_de_vente_2026-3.pdf"


def lignes(page):
    """Lignes « HE 300 B … » d'une page : mots de même hauteur, de gauche à droite."""
    rang = {}
    for m in page.get_text("words"):
        rang.setdefault(round((m[1] + m[3]) / 4), []).append(m)
    for y in sorted(rang):
        t = [m[4] for m in sorted(rang[y])]
        if len(t) > 15 and t[0] == "HE" and t[1].isdigit() and t[2] in "ABM":      # AA et C : un renvoi de note décale la ligne
            yield " ".join(t[:3]), [float(v.replace(",", ".")) if v.replace(",", "").isdigit() else None for v in t[3:]]


def main():
    import pymupdf
    d, P = pymupdf.open(PDF), {}
    for i in (65, 67):                                    # page de gauche : dimensions ; page de droite : valeurs statiques
        for nom, v in lignes(d[i]):
            P[nom] = dict(nom=nom, masse=v[0], h=v[1], b=v[2], tw=v[3], tf=v[4], r=v[5], A=v[8])
        for nom, v in lignes(d[i + 1]):
            P[nom].update(Iy=v[1], Wely=v[2], Wply=v[3], Avz=v[5], Iz=v[6], contour=v[-3], caisson=v[-1])
    for p in P.values():
        assert None not in p.values() and len(p) == 15, p
        # contrôles : aire et inertie recalculées à partir des dimensions (congés compris pour l'aire), à 1 % près
        A = (2 * p["b"] * p["tf"] + (p["h"] - 2 * p["tf"]) * p["tw"] + (4 - math.pi) * p["r"] ** 2) / 100
        assert abs(A / p["A"] - 1) < 0.01 and abs(p["A"] * 0.785 / p["masse"] - 1) < 0.01, (p["nom"], A)
        assert abs(p["Iy"] / (p["h"] / 20) / p["Wely"] - 1) < 0.01, p["nom"]
        p["iz"] = round(math.sqrt(p["Iz"] / p["A"]), 3)
    liste = sorted(P.values(), key=lambda p: (int(p["nom"].split()[1]), p["masse"]))
    SORTIE.write_text(json.dumps(dict(source=SOURCE, profils=liste), ensure_ascii=False, indent=1), encoding="utf-8")
    print(len(liste), "profilés :", ", ".join(p["nom"] for p in liste))


def profil(nom: str) -> dict:
    """Profilé en unités de calcul (m, m², m⁴, m³)."""
    p = next(p for p in json.loads(SORTIE.read_text(encoding="utf-8"))["profils"] if p["nom"] == nom)
    return dict(nom=nom, masse=p["masse"], h=p["h"] / 1e3, b=p["b"] / 1e3, tw=p["tw"] / 1e3, tf=p["tf"] / 1e3, r=p["r"] / 1e3, A=p["A"] * 1e-4,
                Iy=p["Iy"] * 1e-8, Wel=p["Wely"] * 1e-6, Wply=p["Wply"] * 1e-6, Wpl=p["Wply"] * 1e-6, Avz=p["Avz"] * 1e-4, iz=p["iz"] / 100,
                AmV=p["contour"], caisson=p["caisson"])


if __name__ == "__main__":
    if not PDF.exists():
        raise SystemExit("Catalogue ArcelorMittal V2026-3 absent : le télécharger chez ArcelorMittal et le ranger sous " + str(PDF) + ". Les valeurs déjà lues sont versionnées ; cette recette ne sert qu'à les relire.")
    main()
