"""Les sections de bois du commerce qui conviennent."""
import csv
import sys

from donnees import charger
from fiche_calcul import enregistrer
from poutre import Poutre, verifier


def sections(fichier):
    """Largeur et hauteur en m, du moins au plus de bois."""
    with open(fichier, encoding="utf-8") as f:
        lues = [(float(x["b_mm"]) / 1000, float(x["h_mm"]) / 1000)
                for x in csv.DictReader(f)]
    return sorted(lues, key=lambda s: s[0] * s[1])


def convenables(d, liste):
    """Essayer chaque section, garder celles qui passent."""
    e, c, m = d.element, d.charges, d.materiau
    g, q = c.g * e.entraxe, c.q * e.entraxe   # kN/m² → kN/m
    for b, h in liste:
        taux = verifier(Poutre(e.portee, b, h, g, q,
                               fm=m.fm, fv=m.fv, E=m.E))
        cause = max(taux, key=taux.get)
        if taux[cause] <= 1:
            yield b, h, cause, taux[cause]


if __name__ == "__main__":
    d = charger(sys.argv[1])
    liste = sections("catalogues/sections_bois.csv")
    choix = list(convenables(d, liste))[:3]
    if not choix:
        print("Aucune section de la table ne convient")
    for b, h, cause, t in choix:
        print(f"{b * 1000:3.0f} × {h * 1000:3.0f} mm"
              f"  {t:4.2f}  {cause}")
    b, h = choix[0][:2] if choix else (0, 0)
    enregistrer(
        sys.argv[1],
        f"Convient : {b * 1000:.0f} × {h * 1000:.0f} mm"
        if choix else "Aucune section du catalogue ne convient",
        ("Section", "Taux", "Ce qui décide"),
        [(f"{b * 1000:.0f} × {h * 1000:.0f} mm", f"{t:.2f}",
          cause) for b, h, cause, t in choix]
        or [("aucune ne convient", "", "")],
        "bois abrité, charge de moyen terme (kmod 0,8), "
        "fluage 0,6",
        "appuis, maintien latéral, vibrations, feu")
