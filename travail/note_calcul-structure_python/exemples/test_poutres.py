"""Chaque calcul contre un résultat connu autrement."""
import numpy as np
from pytest import approx

from aciers import section_acier
from calcul import taux
from continue_ import poutre_continue
from donnees import charger
from flambement import charge_critique
from poutre import Poutre, verifier
from renfort import catalogue, chercher, partager
from section_ba import moment_resistant


def test_deux_travees_egales():
    M, _ = poutre_continue([5, 5], [10, 10], EI=1_000)
    assert M[1] == approx(-10 * 5**2 / 8)


def test_equilibre_vertical():
    _, R = poutre_continue([3, 6, 4], [5, 12, 7], EI=1_000)
    assert R.sum() == approx(3 * 5 + 6 * 12 + 4 * 7)


def test_raideur_sans_effet():
    a, b = (poutre_continue([4, 5], [10, 6], EI=e)[0]
            for e in (1, 1e6))
    assert a == approx(b)


def test_euler():
    P = charge_critique(2_000, 3, 8)
    assert P == approx(np.pi**2 * 2_000 / 9, rel=1e-3)


def test_euler_console():
    P = charge_critique(2_000, 3, 8, ("pied", "encastre"))
    assert P == approx(np.pi**2 * 2_000 / 36, rel=1e-3)


def test_section_peu_armee():
    M, _ = moment_resistant(0.3, 0.5, 0.45, 9.42e-4,
                            25e3 / 1.5, 500e3 / 1.15)
    assert M == approx(167.5, rel=0.01)


def test_plus_long_plus_charge():
    t = [max(verifier(Poutre(L, 0.2, 0.22, 1.5, 3))
             .values()) for L in (3, 4, 5)]
    assert t == sorted(t)


def test_fichier_bois():
    t = taux(charger("poutre_bois.toml"))
    M = (1.35 * 1.5 + 1.5 * 3) * 4.5**2 / 8
    W = 0.20 * 0.22**2 / 6
    assert t["Flexion"] == approx(M / W / (0.8 * 18e3 / 1.3))


def test_fichier_beton():
    t = taux(charger("poutre_ba.toml"))
    M = (1.35 * 18 + 1.5 * 12) * 5**2 / 8
    assert t["Flexion"] == approx(M / 167.5, rel=0.01)


def test_aciers_aller_retour():
    """L'acier trouvé, remis dans la section, redonne M."""
    for M in (80, 132, 250):
        As = section_acier(M, 0.3, 0.45, 25e3, 500e3)
        MR, _ = moment_resistant(0.3, 0.5, 0.45, As,
                                 25e3 / 1.5, 500e3 / 1.15)
        assert MR == approx(M, rel=0.01)


def test_fichier_continue():
    t = taux(charger("continue.toml"))
    p = 1.35 * 4 + 1.5 * 3
    # théorème des trois moments, travées 4, 5 et 4 m
    M = p * (4**3 + 5**3) / 4 / (2 * (4 + 5) + 5)
    assert t["Sur appui"] == approx(M / (1.239e-4 * 235e3))


def test_renfort_sans_acier():
    """Un profilé nul doit redonner la poutre en bois seule."""
    nul = dict(h=0, poids=0, I=0, W=1)
    t = partager(charger("renfort.toml"), nul)
    seule = verifier(Poutre(5.5, 0.2, 0.22, 1.5, 3))
    assert t["Flèche, L/250"] == approx(seule["Flèche, L/250"])
    assert t["Bois, flexion"] == approx(seule["Flexion"])


def test_renfort_choisi():
    """Aucun profilé plus léger et assez bas ne convient."""
    d = charger("renfort.toml")
    profils = catalogue("catalogue_acier.csv")
    *_, (choisi, _, t) = chercher(d, profils)
    assert t <= 1
    for x in profils:
        if x["poids"] < choisi["poids"]:
            trop_haut = x["h"] > d.renfort.hauteur_max
            assert trop_haut or max(partager(d, x).values()) > 1
