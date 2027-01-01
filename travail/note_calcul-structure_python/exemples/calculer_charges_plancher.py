"""Les charges d'un plancher, couche par couche."""
import csv
import sys

from donnees import charger
from fiche_calcul import enregistrer


def poids(fichier):
    """Poids volumique de chaque matériau, en kN/m³."""
    with open(fichier, encoding="utf-8") as f:
        return {x["nom"]: float(x["kN_par_m3"])
                for x in csv.DictReader(f)}


def charges(d, gamma):
    """Poids de chaque couche, puis des solives, en kN/m²."""
    lignes = {nom: gamma[nom] * epaisseur
              for nom, epaisseur in vars(d.couches).items()}
    s = d.solives
    lignes["solives"] = gamma[s.bois] * s.b * s.h / s.entraxe
    return lignes


if __name__ == "__main__":
    d = charger(sys.argv[1])
    lignes = charges(d, poids("catalogues/poids_volumiques.csv"))
    for nom, p in lignes.items():
        print(f"{nom:<24}{p:5.2f}")
    g, q = sum(lignes.values()), d.usage.q + d.usage.cloisons
    print(f"{'g, permanente':<24}{g:5.2f} kN/m²")
    print(f"{'q, exploitation':<24}{q:5.2f} kN/m²")
    lignes |= {"g, permanente": g, "q, exploitation": q}
    enregistrer(
        sys.argv[1],
        f"g = {g:.2f} kN/m², q = {q:.2f} kN/m²",
        ("Charge", "kN/m²"),
        [(nom, f"{p:.2f}") for nom, p in lignes.items()],
        "poids du catalogue, à comparer au sondage",
        "charge concentrée, cloisons lourdes")
