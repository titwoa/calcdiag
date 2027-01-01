"""Lire un fichier de données, prêt pour les calculs."""
import sys
import tomllib
from types import SimpleNamespace


def charger(fichier):
    """d.element.portee, d.charges.g, d.materiau.E..."""
    with open(fichier, "rb") as f:
        lu = tomllib.load(f)
    return SimpleNamespace(**{partie: SimpleNamespace(**valeurs)
                              for partie, valeurs in lu.items()})


if __name__ == "__main__":
    d = charger(sys.argv[1])
    for partie, valeurs in vars(d).items():
        print(f"d.{partie:<9}", *vars(valeurs))
