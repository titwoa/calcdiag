"""Chaque calcul contre un résultat connu autrement."""
from math import pi
from pathlib import Path
from shutil import copy

from pytest import approx

from calculer_charges_plancher import charges, poids
from choisir_armatures_poutre import (barres, section_acier,
                                      table)
from choisir_renfort_bois import (catalogue, chercher,
                                  partager)
from choisir_section_bois import convenables, sections
from choisir_treillis_dalle import (espacements, panneaux,
                                    treillis)
from donnees import charger
from fiche_calcul import enregistrer
from poutre import Poutre, verifier
from verifier import moment_resistant, taux


def test_section_peu_armee():
    """167,1 : calcul par tranches, béton en parabole."""
    M = moment_resistant(0.3, 0.45, 9.42e-4, 25e3, 500e3)
    assert M == approx(167.1, rel=0.01)


def test_plus_long_plus_charge():
    t = [max(verifier(Poutre(L, 0.2, 0.22, 1.5, 3))
             .values()) for L in (3, 4, 5)]
    assert t == sorted(t)


def test_fichier_bois():
    t = taux(charger("fiches/poutre_bois.toml"))
    M = (1.35 * 1.5 + 1.5 * 3) * 4.5**2 / 8
    W = 0.20 * 0.22**2 / 6
    assert t["Flexion"] == approx(M / W / (0.8 * 18e3 / 1.3))


def test_fichier_beton():
    t = taux(charger("fiches/poutre_ba.toml"))
    M = (1.35 * 18 + 1.5 * 12) * 5**2 / 8
    assert t["Flexion"] == approx(M / 167.5, rel=0.01)


def test_aciers_aller_retour():
    """L'acier trouvé, remis dans la section, redonne M."""
    for M in (80, 132, 250):
        As = section_acier(M, 0.3, 0.45, 25e3, 500e3)
        MR = moment_resistant(0.3, 0.45, As, 25e3, 500e3)
        assert MR == approx(M, rel=0.01)


def test_barres_du_catalogue():
    """Sections recalculées, puis choix de la poutre type."""
    ha = table("catalogues/barres_ha.csv")
    for nom, phi, aire in ha:
        assert aire == approx(pi * phi**2 / 4, rel=0.01)
    choix = [(n, nom) for n, nom, _ in barres(7.27e-4, 0.3, ha)]
    assert choix == [(5, "HA14"), (4, "HA16"),
                     (3, "HA20"), (2, "HA25")]


def test_dalle():
    """Le treillis et les barres choisis portent le moment."""
    d = charger("fiches/dalle_ba.toml")
    e, c = d.element, d.charges
    M = (1.35 * c.g + 1.5 * c.q) * e.portee**2 / 8
    As = section_acier(M, 1, e.d, 25e3, 500e3)
    ts = panneaux("catalogues/treillis_soudes.csv")
    ha = table("catalogues/barres_ha.csv")
    aires = [a for _, a in treillis(As, ts)]
    aires += [a for *_, a in espacements(As, e.h, ha)]
    for aire in aires:
        MR = moment_resistant(1, e.d, aire, 25e3, 500e3)
        assert MR >= 0.99 * M


def test_section_bois():
    """Aucune section avec moins de bois ne convient."""
    d = charger("fiches/solive_bois.toml")
    liste = sections("catalogues/sections_bois.csv")
    b, h, *_ = next(convenables(d, liste))
    for x, y in liste:
        if x * y < b * h:
            p = Poutre(4, x, y, 0.25, 0.75, 24e3, 4e3, 11e6)
            assert max(verifier(p).values()) > 1


def test_charges_plancher():
    """Chaque couche à la main : épaisseur × poids volumique."""
    gamma = poids("catalogues/poids_volumiques.csv")
    g = charges(charger("fiches/plancher.toml"), gamma)
    main = (0.014 * 6.4 + 0.022 * 8 + 0.10 * 0.5 + 0.013 * 10
            + 0.05 * 0.20 * 4.2 / 0.50)
    assert sum(g.values()) == approx(main)


def test_renfort_sans_acier():
    """Un profilé nul doit redonner la poutre en bois seule."""
    nul = dict(h=0, poids=0, I=0, W=1)
    t = partager(charger("fiches/renfort.toml"), nul)
    seule = verifier(Poutre(5.5, 0.2, 0.22, 1.5, 3))
    assert t["Flèche, L/250"] == approx(seule["Flèche, L/250"])
    assert t["Bois, flexion"] == approx(seule["Flexion"])


def test_renfort_choisi():
    """Aucun profilé plus léger et assez bas ne convient."""
    d = charger("fiches/renfort.toml")
    profils = catalogue("catalogues/profiles_acier.csv")
    *_, (choisi, _, t) = chercher(d, profils)
    assert t <= 1
    assert any(x["nom"].startswith("UPN") for x in profils)
    for x in profils:
        if x["nom"][0] != "U" and x["poids"] < choisi["poids"]:
            trop_haut = x["h"] > d.renfort.hauteur_max
            assert trop_haut or max(partager(d, x).values()) > 1


def test_moises():
    """Deux U : mêmes taux que CalcDiag, hors boulons."""
    d = charger("fiches/moises.toml")
    profils = catalogue("catalogues/profiles_acier.csv")
    *_, (choisi, _, _) = chercher(d, profils)
    assert choisi["nom"] == "UPE 120"
    t = partager(d, choisi)
    assert t["Flèche, L/250"] == approx(20.5 / 22, abs=0.005)
    assert t["Bois, flexion"] == approx(0.75, abs=0.015)
    assert t["Acier, flexion"] == approx(0.56, abs=0.015)


def test_fiche_de_calcul(tmp_path, monkeypatch):
    """La fiche imprimée porte l'objet, les données, le taux."""
    for f in ("projet.toml", "fiches/poutre_bois.toml"):
        copy(f, tmp_path)
    monkeypatch.chdir(tmp_path)
    monkeypatch.setattr("sys.argv", ["verifier.py"])
    enregistrer("poutre_bois.toml", "Ne convient pas",
                ("Nom", "Taux", "1 au plus"),
                [("Flèche", "1.10", "NON")], "aucune", "appuis")
    texte = next(Path("resultats").glob("*.md")).read_text(
        encoding="utf-8")
    for x in ("P1, poutre du 1er étage", "| 4,50 ", "| 18 000 ",
              "mesurée en 3 points", "| 1,10 ", "**NON**",
              "**Ne convient pas**", "**CHARGES**", "appuis"):
        assert x in texte
