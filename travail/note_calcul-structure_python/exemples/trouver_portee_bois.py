"""Toutes les poutres d'un relevé, de la pire à la meilleure."""
import csv

from fiche_calcul import completer, enregistrer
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
    liste, bilan, ajouts = "fiches/poutres.csv", [], {}
    for nom, p in lire(liste):
        taux = verifier(p)
        cause = max(taux, key=taux.get)
        bilan.append((taux[cause], nom, cause, p))
    for t, nom, cause, p in sorted(bilan, reverse=True,
                                   key=lambda x: x[0]):
        fin, viser = "", ""
        if t > 1:
            viser = f"{portee_maximale(p):.2f}"
            fin = f"  \033[31mportée à {viser} m"
        print(f"{nom}  {t:4.2f}  {cause:<14}{fin}\033[0m")
        ajouts[nom] = {"taux": f"{t:.2f}", "cause": cause,
                       "portee_a_viser": viser}
    completer(liste, ajouts)
    trop = ", ".join(nom for nom, x in ajouts.items()
                     if x["portee_a_viser"])
    enregistrer(
        liste, f"Portée à réduire : {trop or 'aucune'}",
        ("Repère", "Taux", "Ce qui décide",
                "Portée à viser, m"),
        [(nom, *x.values()) for nom, x in ajouts.items()],
        "bois C18 abrité, charge de moyen terme (kmod 0,8)",
        "appuis, assemblages, vibrations, feu")
