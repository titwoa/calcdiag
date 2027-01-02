"""Le profilé le plus léger pour soulager une poutre, dessous ou en moises."""
import csv
import sys

from donnees import charger
from fiche_calcul import enregistrer


def catalogue(fichier):
    """Du plus léger au plus lourd, en m et kN."""
    with open(fichier, encoding="utf-8") as f:
        profils = [dict(nom=x["profil"],
                        h=float(x["h_mm"]) / 1000,
                        poids=float(x["kg_par_m"]) * 0.00981,
                        I=float(x["I_cm4"]) / 1e8,
                        W=float(x["W_cm3"]) / 1e6)
                   for x in csv.DictReader(f)]
    return sorted(profils, key=lambda x: x["poids"])


def partager(d, profil):
    """Bois et acier plient ensemble : à chacun sa part."""
    e, c, m, r = d.element, d.charges, d.materiau, d.renfort
    g = c.g + r.nombre * profil["poids"]
    charge = 1.35 * g + 1.5 * c.q
    M, V = charge * e.portee**2 / 8, charge * e.portee / 2
    bois = m.E * e.b * e.h**3 / 12
    vieux = bois / 1.6                 # après fluage
    acier = r.E * r.nombre * profil["I"]
    part_bois = bois / (bois + acier)
    part_acier = acier / (vieux + acier)

    durable, passager = g + 0.3 * c.q, 0.7 * c.q
    fleche = 5 * e.portee**4 / 384 * (
        durable / (vieux + acier) + passager / (bois + acier))
    return {
        "Bois, flexion": part_bois * M / (e.b * e.h**2 / 6)
        / (0.8 * m.fm / 1.3),
        "Bois, cisaillement": part_bois * 1.5 * V
        / (0.67 * e.b * e.h) / (0.8 * m.fv / 1.3),
        "Acier, flexion": part_acier * M
        / (r.nombre * profil["W"] * r.fy),
        "Flèche, L/250": fleche / (e.portee / 250),
    }


def chercher(d, profils):
    """Essayer chaque profilé, s'arrêter au premier bon."""
    familles = tuple(d.renfort.familles)
    for profil in profils:
        if not profil["nom"].startswith(familles):
            continue                   # famille écartée
        if profil["h"] > d.renfort.hauteur_max:
            continue                   # trop haut : au suivant
        taux = partager(d, profil)
        cause = max(taux, key=taux.get)
        yield profil, cause, taux[cause]
        if taux[cause] <= 1:
            return


if __name__ == "__main__":
    d = charger(sys.argv[1])
    profils = catalogue("catalogues/profiles_acier.csv")
    essais = []
    for profil, cause, t in chercher(d, profils):
        essais.append((profil["nom"], f"{t:.2f}", cause,
                       "OK" if t <= 1 else "NON"))
        mot = "\033[32mOK" if t <= 1 else "\033[31mNON"
        print(f"{profil['nom']:<8} {t:5.2f}  {cause:<19}"
              f"{mot}\033[0m")
    if t > 1:
        print("Aucun profilé de la table ne convient")
    enregistrer(
        sys.argv[1],
        f"Convient : {profil['nom']}, {t:.2f}" if t <= 1
        else "Aucun profilé du catalogue ne convient",
        ("Profilé", "Taux", "Ce qui décide", "1 au plus"),
        essais,
        "bois et acier plient ensemble, poutre étayée",
        "éclisse, boulons, appuis, déversement, feu")
