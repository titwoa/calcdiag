"""Treillis soudé ou barres HA d'une dalle, par bande de 1 m."""
import csv
import sys

from choisir_armatures_poutre import section_acier, table
from donnees import charger
from fiche_calcul import enregistrer


def panneaux(fichier):
    """Les treillis, du plus léger au plus lourd."""
    with open(fichier, encoding="utf-8") as f:
        lus = [(float(x["kg_par_m2"]), x["nom"],
                float(x["A_cm2_par_m"]) / 1e4)
               for x in csv.DictReader(f)]
    return sorted(lus)


def treillis(As, catalogue):
    """Les panneaux qui suffisent, le plus léger d'abord."""
    return [(nom, aire) for _, nom, aire in catalogue
            if aire >= As]


def espacements(As, h, catalogue):
    """Une barre tous les combien ? Au centimètre inférieur."""
    for nom, _, une in catalogue:
        cm = min(int(100 * une / As), int(200 * h), 25)
        if cm >= 10:
            yield nom, cm, une * 100 / cm


if __name__ == "__main__":
    d = charger(sys.argv[1])
    e, c, m = d.element, d.charges, d.materiau
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    As = section_acier(M, e.b, e.d, m.fck, m.fyk)
    print(f"Moment       {M:6.1f} kN·m par m")
    print(f"Acier, mini  {As * 1e4:6.2f} cm² par m")
    bilan = [("Moment", f"{M:.1f} kN·m"),
             ("Acier, mini", f"{As * 1e4:.2f} cm²")]
    choix = panneaux("catalogues/treillis_soudes.csv")
    for nom, aire in treillis(As, choix)[:3]:
        print(f"  {nom:<16}{aire * 1e4:5.2f}")
        bilan.append((nom, f"{aire * 1e4:.2f} cm²"))
    ha = table("catalogues/barres_ha.csv")
    for nom, cm, aire in list(espacements(As, e.h, ha))[:3]:
        print(f"  {nom + f' / {cm} cm':<16}{aire * 1e4:5.2f}")
        bilan.append((f"{nom} / {cm} cm",
                      f"{aire * 1e4:.2f} cm²"))
    enregistrer(
        sys.argv[1],
        f"Il faut {As * 1e4:.2f} cm² d'acier par mètre",
        ("Résultat, par mètre", "Valeur"), bilan,
        "flexion seule, dalle portant dans un sens",
        "effort tranchant, flèche, ancrages, fissuration, feu")
