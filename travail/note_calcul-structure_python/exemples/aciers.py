"""Aciers d'une poutre en flexion, sans rien installer."""
import sys
from math import ceil, pi, sqrt

from donnees import charger


def section_acier(M, b, d, fck, fyk):
    """Acier tendu, m² : Eurocode 2, béton jusqu'à C50."""
    mu = M / (b * d**2 * fck / 1.5)
    if mu > 0.37:
        raise ValueError("béton trop petit : agrandir la poutre")
    z = d / 2 * (1 + sqrt(1 - 2 * mu))      # bras de levier
    fctm = 300 * (fck / 1000) ** (2 / 3)
    mini = max(0.26 * fctm / fyk, 0.0013) * b * d
    return max(M / (z * fyk / 1.15), mini)


def barres(As, b):
    """Les choix qui tiennent sur un seul lit."""
    for phi in (0.012, 0.014, 0.016, 0.020, 0.025):
        une = pi * phi**2 / 4
        n = max(2, ceil(As / une))
        largeur = n * phi + (n - 1) * max(phi, 0.025)
        if largeur <= b - 0.08:             # enrobage, cadre
            yield n, phi, n * une


if __name__ == "__main__":
    d = charger(sys.argv[1])
    e, c, m = d.element, d.charges, d.materiau
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    As = section_acier(M, e.b, e.d, m.fck, m.fyk)
    print(f"Moment         {M:6.1f} kN·m")
    print(f"Acier, mini    {As * 1e4:6.2f} cm²")
    for n, phi, aire in barres(As, e.b):
        print(f"  {n} HA{phi * 1000:.0f}       {aire * 1e4:6.2f} cm²")
    print(f"Portée / d     {e.portee / e.d:6.1f}  (14 au plus)")
