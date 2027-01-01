"""Vérifier un ou plusieurs éléments décrits en TOML."""
import sys

from donnees import charger
from fiche_calcul import enregistrer
from poutre import Poutre, verifier


def bois(e, c, m):
    return verifier(Poutre(e.portee, e.b, e.h, c.g, c.q,
                           fm=m.fm, fv=m.fv, E=m.E))


def moment_resistant(b, d, As, fck, fyk):
    """Poutre ou dalle rectangulaire, en kN·m (Eurocode 2)."""
    F = As * fyk / 1.15                # traction de l'acier
    serre = F / (b * fck / 1.5)        # hauteur de béton serrée
    if serre > 0.45 * d:
        raise ValueError("trop d'acier : calcul à compléter")
    return F * (d - serre / 2)


def beton(e, c, m):
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    return {"Flexion": M / moment_resistant(e.b, e.d, e.As,
                                            m.fck, m.fyk)}


def taux(d):
    """La bonne vérification, d'après le type de l'élément."""
    calcul = {"bois": bois, "beton": beton}[d.element.type]
    return calcul(d.element, d.charges, d.materiau)


LIMITES = {        # hypothèses, puis ce qui n'est pas vérifié
    "bois": ("bois abrité, charge de moyen terme (kmod 0,8), "
             "fluage 0,6",
             "appuis, assemblages, vibrations, feu"),
    "beton": ("flexion seule, aciers sur un lit",
              "effort tranchant, flèche, ancrages, "
              "fissuration, feu"),
}


def afficher(taux):
    for nom, t in taux.items():
        mot = "\033[32mOK" if t <= 1 else "\033[31mNON"
        print(f"  {nom:<15}{t:5.2f}  {mot}\033[0m")


if __name__ == "__main__":
    for fichier in sys.argv[1:]:
        print(fichier)
        d = charger(fichier)
        resultats = taux(d)
        afficher(resultats)
        pire = max(resultats, key=resultats.get)
        mot = "Convient" if resultats[pire] <= 1 \
            else "Ne convient pas"
        enregistrer(
            fichier, f"{mot} : {pire}, {resultats[pire]:.2f}",
            ("Vérification", "Taux", "1 au plus"),
            [(nom, f"{t:.2f}", "OK" if t <= 1 else "NON")
             for nom, t in resultats.items()],
            *LIMITES[d.element.type])
