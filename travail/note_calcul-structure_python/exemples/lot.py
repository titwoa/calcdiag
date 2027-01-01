"""Toutes les poutres d'un relevé, de la pire à la meilleure."""
import csv

from poutre import Poutre, verifier


def lire(fichier):
    with open(fichier, encoding="utf-8") as f:
        for ligne in csv.DictReader(f):
            nom = ligne.pop("repere")
            yield nom, Poutre(**{k: float(v)
                                 for k, v in ligne.items()})


def portee_maximale(p):
    """Réduire la portée de 1 cm jusqu'à ce que tout passe."""
    while max(verifier(p).values()) > 1:
        p.L -= 0.01
    return p.L


if __name__ == "__main__":
    bilan = []
    for nom, p in lire("poutres.csv"):
        taux = verifier(p)
        cause = max(taux, key=taux.get)
        bilan.append((taux[cause], nom, cause, p))
    for t, nom, cause, p in sorted(bilan, reverse=True,
                                   key=lambda x: x[0]):
        fin = "" if t <= 1 else \
            f"  \033[31mportée à {portee_maximale(p):.2f} m"
        print(f"{nom}  {t:4.2f}  {cause:<14}{fin}\033[0m")
