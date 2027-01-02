"""La fiche de calcul, à imprimer : resultats/....md"""
import csv
import re
import sys
from datetime import date
from pathlib import Path

from donnees import charger

NOMS = {
    "portee": "Portée", "L": "Portée", "b": "Largeur b",
    "h": "Hauteur h", "d": "Hauteur utile d",
    "As": "Acier tendu As", "entraxe": "Entraxe",
    "g": "Permanente g", "q": "Exploitation q",
    "fm": "Flexion fm", "fv": "Cisaillement fv",
    "E": "Module E", "fck": "Béton fck", "fyk": "Acier fyk",
    "fy": "Limite fy", "hauteur_max": "Hauteur maxi",
    "familles": "Familles", "nombre": "Nombre",
    "bois": "Bois", "cloisons": "Cloisons", "repere": "Repère",
    "element": "ÉLÉMENT", "charges": "CHARGES",
    "materiau": "MATÉRIAU", "renfort": "RENFORT",
    "couches": "COUCHES", "solives": "SOLIVES",
    "usage": "USAGE",
}


def ecrire(x):
    """Nombres à la française : 18_000 → 18 000, 4.50 → 4,50."""
    return re.sub(r"(?<=\d)_(?=\d)", " ",
                  re.sub(r"(?<=\d)\.(?=\d)", ",", str(x)))


def tableau(titres, lignes):
    """Colonnes alignées : lisible aussi sans mise en forme."""
    lignes = [["**NON**" if x == "NON" else ecrire(x)
               for x in y] for y in (titres, *lignes)]
    larges = [max(3, *map(len, c)) for c in zip(*lignes)]
    lignes.insert(1, ["-" * n for n in larges])
    return ["| " + " | ".join(x.ljust(n)
                              for x, n in zip(y, larges)) + " |"
            for y in lignes]


def lire_fiche(fichier):
    """Les valeurs telles qu'écrites, et leurs remarques."""
    texte = Path(fichier).read_text(encoding="utf-8")
    partie, lignes = "", []
    for ligne in texte.splitlines()[1:]:
        ligne, _, note = ligne.partition("#")
        nom, egal, valeur = ligne.partition("=")
        nom = nom.strip().strip('"')
        if nom.startswith("["):
            partie = nom.strip("[]")
            if partie != "objet":
                titre = NOMS.get(partie, partie)
                lignes.append((f"**{titre}**", "",
                               note.strip()))
        elif egal and partie != "objet" and nom != "type":
            lignes.append((NOMS.get(nom, nom),
                           valeur.strip().strip('"'),
                           note.strip()))
    unites = texte.splitlines()[0].partition("Unités : ")[2]
    o = charger(fichier).objet
    return (f"{o.repere}, {o.designation}", unites,
            tableau(("Donnée", "Valeur", "Origine"), lignes))


def lire_releve(fichier):
    with open(fichier, encoding="utf-8") as f:
        titres, *lignes = csv.reader(f)
    return (f"relevé {Path(fichier).name}", "m, kN/m",
            tableau([NOMS.get(x, x) for x in titres], lignes))


def nom_sortie(entree, suffixe):
    """resultats/<date>_<fiche>_<programme>.md"""
    Path("resultats").mkdir(exist_ok=True)
    nom = (f"{date.today()}_{Path(entree).stem}"
           f"_{Path(sys.argv[0]).stem}{suffixe}")
    print("Enregistré :", f"resultats/{nom}")
    return Path("resultats") / nom


def enregistrer(entree, conclusion, titres, lignes,
                hypotheses, absents):
    """Écrire la fiche de calcul."""
    releve = Path(entree).suffix == ".csv"
    lire = lire_releve if releve else lire_fiche
    objet, unites, donnees = lire(entree)
    p = charger("projet.toml").projet
    texte = [
        "# Fiche de calcul", "",
        f"- **Projet** : {p.nom}",
        f"- **Lieu** : {p.lieu}",
        f"- **Objet** : {objet}",
        f"- **Date** : {date.today():%d/%m/%Y}",
        f"- **Auteur** : {p.auteur}", "",
        f"## Données d'entrée ({unites})", "", *donnees, "",
        "## Résultats", "",
        f"**{ecrire(conclusion)}**", "", *tableau(titres, lignes), "",
        "## Limites", "",
        f"- **Hypothèses** : {hypotheses}",
        f"- **Non vérifié** : {absents}", "",
        f"Programme : `{Path(sys.argv[0]).name}`, "
        f"données : `{Path(entree).name}`", "",
        f"Relu par : {'.' * 28}  Le : {'.' * 14}", ""]
    nom_sortie(entree, ".md").write_text(
        "\n".join(texte), encoding="utf-8", newline="\n")


def completer(releve, ajouts):
    """Le tableau du relevé, avec des colonnes de plus."""
    with open(releve, encoding="utf-8") as f:
        lignes = [x | ajouts[x["repere"]]
                  for x in csv.DictReader(f)]
    with open(nom_sortie(releve, ".csv"), "w",
              encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, lignes[0], lineterminator="\n")
        w.writeheader()
        w.writerows(lignes)
