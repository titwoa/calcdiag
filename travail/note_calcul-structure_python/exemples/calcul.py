"""Vérifier un ou plusieurs éléments décrits en TOML."""
import sys

from continue_ import poutre_continue
from donnees import charger
from poutre import Poutre, verifier
from section_ba import moment_resistant


def bois(e, c, m):
    return verifier(Poutre(e.portee, e.b, e.h, c.g, c.q,
                           fm=m.fm, fv=m.fv, E=m.E))


def beton(e, c, m):
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    MR, _ = moment_resistant(e.b, e.h, e.d, e.As,
                             m.fck / 1.5, m.fyk / 1.15)
    return {"Flexion": M / MR}


def continue_(e, c, m):
    p = 1.35 * c.g + 1.5 * c.q
    M, _ = poutre_continue(e.travees, [p] * len(e.travees),
                           m.E * e.I)
    travee = [p * L**2 / 8 + (a + b) / 2
              + (b - a) ** 2 / (2 * p * L**2)
              for L, a, b in zip(e.travees, M, M[1:])]
    MR = e.Wpl * m.fy
    return {"Sur appui": max(abs(M)) / MR,
            "En travée": max(travee) / MR}


def taux(d):
    """La bonne vérification, d'après le type de l'élément."""
    calcul = {"bois": bois, "beton": beton,
              "continue": continue_}[d.element.type]
    return calcul(d.element, d.charges, d.materiau)


def afficher(taux):
    for nom, t in taux.items():
        mot = "\033[32mOK" if t <= 1 else "\033[31mNON"
        print(f"  {nom:<15}{t:5.2f}  {mot}\033[0m")


if __name__ == "__main__":
    for fichier in sys.argv[1:]:
        print(fichier)
        afficher(taux(charger(fichier)))
