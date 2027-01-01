"""Poutre en bois sur deux appuis (Eurocode 5)."""
import sys
from dataclasses import dataclass


@dataclass
class Poutre:
    L: float              # portée, m
    b: float              # largeur, m
    h: float              # hauteur, m
    g: float              # charge permanente, kN/m
    q: float              # charge d'exploitation, kN/m
    fm: float = 18_000    # flexion du C18, kPa
    fv: float = 3_400     # cisaillement, kPa
    E: float = 9_000_000  # module moyen, kPa
    kmod: float = 0.8     # durée moyenne, local chauffé
    kdef: float = 0.6     # fluage
    psi2: float = 0.3     # part durable de q


def verifier(p: Poutre) -> dict[str, float]:
    """Taux de travail : 1,00 est la limite."""
    charge = 1.35 * p.g + 1.5 * p.q
    M, V = charge * p.L**2 / 8, charge * p.L / 2
    sigma = M / (p.b * p.h**2 / 6)
    tau = 1.5 * V / (0.67 * p.b * p.h)

    EI = p.E * p.b * p.h**3 / 12
    fleche = lambda w: 5 * w * p.L**4 / (384 * EI)
    finale = (fleche(p.g) * (1 + p.kdef)
              + fleche(p.q) * (1 + p.psi2 * p.kdef))
    return {
        "Flexion": sigma / (p.kmod * p.fm / 1.3),
        "Cisaillement": tau / (p.kmod * p.fv / 1.3),
        "Flèche, L/250": finale / (p.L / 250),
    }


if __name__ == "__main__":
    L = float(sys.argv[1]) if len(sys.argv) > 1 else 4.5
    taux = verifier(Poutre(L, b=0.20, h=0.22, g=1.5, q=3))
    print(f"Poutre 20 x 22 cm, portée {L:.2f} m")
    for nom, t in taux.items():
        mot = "\033[32mOK" if t <= 1 else "\033[31mNON"
        print(f"  {nom:<15}{t:5.2f}  {mot}\033[0m")
