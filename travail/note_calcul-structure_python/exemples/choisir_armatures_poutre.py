"""Aciers d'une poutre en flexion, sans rien installer."""
import csv
import sys
from math import ceil, sqrt

from donnees import charger
from fiche_calcul import enregistrer


def section_acier(M, b, d, fck, fyk):
    """Acier tendu, m² : Eurocode 2, béton jusqu'à C50."""
    mu = M / (b * d**2 * fck / 1.5)
    if mu > 0.37:
        raise ValueError("béton trop petit : agrandir la poutre")
    z = d / 2 * (1 + sqrt(1 - 2 * mu))      # bras de levier
    fctm = 300 * (fck / 1000) ** (2 / 3)
    mini = max(0.26 * fctm / fyk, 0.0013) * b * d
    return max(M / (z * fyk / 1.15), mini)


def table(fichier):
    """Les barres du catalogue, en m et m²."""
    with open(fichier, encoding="utf-8") as f:
        return [(x["nom"], float(x["phi_mm"]) / 1000,
                 float(x["A_cm2"]) / 1e4)
                for x in csv.DictReader(f)]


def barres(As, b, catalogue):
    """Les choix qui tiennent sur un seul lit."""
    for nom, phi, une in catalogue:
        n = max(2, ceil(As / une))
        largeur = n * phi + (n - 1) * max(phi, 0.025)
        if largeur <= b - 0.08:             # enrobage, cadre
            yield n, nom, n * une


if __name__ == "__main__":
    d = charger(sys.argv[1])
    e, c, m = d.element, d.charges, d.materiau
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    As = section_acier(M, e.b, e.d, m.fck, m.fyk)
    print(f"Moment         {M:6.1f} kN·m")
    print(f"Acier, mini    {As * 1e4:6.2f} cm²")
    bilan = [("Moment", f"{M:.1f} kN·m"),
             ("Acier, mini", f"{As * 1e4:.2f} cm²")]
    ha = table("catalogues/barres_ha.csv")
    for n, nom, aire in barres(As, e.b, ha):
        bilan.append((f"{n} {nom}", f"{aire * 1e4:.2f} cm²"))
        print(f"  {n} {nom:<11}{aire * 1e4:6.2f} cm²")
    print(f"Portée / d     {e.portee / e.d:6.1f}  (14 au plus)")
    enregistrer(
        sys.argv[1], f"Il faut {As * 1e4:.2f} cm² d'acier",
        ("Résultat", "Valeur"), bilan,
        "flexion seule, barres sur un lit",
        "effort tranchant, flèche, ancrages, fissuration, feu")
