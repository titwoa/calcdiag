"""classeur.py — classeur Excel de contre-calcul (formules vivantes), écrit avec openpyxl.

Feuilles de calcul : dallage, dalle sur poutres, étais, poteaux, poutrelles, murs ; feuilles de détail (courbes, feu,
axes, interaction), tableaux et notice. Les données d'entrée sont celles du fil rouge (fil_rouge.py) ; chaque formule renvoie au numéro de la formule
du guide, lu dans le PDF compilé (typst eval '<numeros-formules>'), jamais saisi à la main.
Après écriture : recalcul par LibreOffice (script recalc.py de la compétence xlsx), puis contrôle des résultats
contre travail/guides_calcul/donnees/fil_rouge.json.

    python travail/outils/classeur.py
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

from openpyxl.worksheet.properties import PageSetupProperties
from openpyxl import Workbook
from openpyxl.comments import Comment
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.properties import PageSetupProperties

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import fil_rouge as FR  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]          # travail/
PROJET = RACINE.parent
SORTIE = PROJET / "livrables" / "Verification_planchers.xlsx"

POLICE = "Arial"
BLEU, NOIR, VERT, GRIS = "0000FF", "000000", "008000", "666666"
FOND_SAISIE = PatternFill("solid", fgColor="FFF2CC")
FOND_TITRE = PatternFill("solid", fgColor="E7F0EC")
FOND_RESULTAT = PatternFill("solid", fgColor="E2EFDA")
TRAIT = Side(style="thin", color="BFBFBF")


GUIDES = json.loads((RACINE / "guides_calcul/donnees/guides.json").read_text(encoding="utf-8"))["guides"]


def numeros_formules(cle: str) -> dict:
    """Numéro de chaque formule étiquetée d'un guide, lu dans le document Typst."""
    r = subprocess.run(["typst", "eval", "--root", str(RACINE), "--font-path", str(RACINE / "assets" / "fonts"),
                        "query(<numeros-formules>).first().value", "--in", str(RACINE / "guides_calcul" / f"{GUIDES[cle]['fichier']}.typ")],
                       capture_output=True, text=True, encoding="utf-8", cwd=PROJET)
    if r.returncode != 0:
        raise RuntimeError(r.stderr)
    return {k: (GUIDES[cle]["court"], v) for k, v in json.loads(r.stdout)}


NUM = {k: v for cle in ("investigations", "sol", "beton") for k, v in numeros_formules(cle).items()}


def f(lab: str) -> str:
    return f"guide {NUM[lab][0]}, formule ({NUM[lab][1]})"


MON_CAS = "'Lisez-moi'!$B$4=\"mon cas\""
SAISIES, VERDICTS = {}, {}                              # lignes à remplir et cellules de taux, par feuille
TAUX = '[<=1]0.00"  OK";[>1]0.00"  NOK"'                # taux dans un tableau : verdict dans la même cellule


class Feuille:
    """Écrit des lignes « libellé | symbole | valeur | unité ou verdict | votre cas | fil rouge | source » et retient
    l'adresse de chaque grandeur. Une donnée à saisir a deux valeurs ; la colonne C choisit selon le cas calculé."""

    def __init__(self, wb, titre, intitule):
        self.ws = wb.create_sheet(titre)
        self.ws.sheet_view.showGridLines = False
        for col, w in zip("ABCDEFG", (50, 11, 14, 11, 14, 14, 62)):
            self.ws.column_dimensions[col].width = w
        self.ref = {}
        self.ws.cell(1, 1, intitule).font = Font(name=POLICE, bold=True, size=13)
        for j, t in enumerate(("Grandeur", "Symbole", "Valeur calculée", "Unité, verdict", "Votre cas", "Fil rouge", "Source, ou explication si NOK"), start=1):
            c = self.ws.cell(3, j, t)
            c.font, c.fill = Font(name=POLICE, bold=True, size=9), FOND_TITRE
            c.alignment = Alignment(wrap_text=True, vertical="center")
        self.ws.cell(2, 1, f'=IF({MON_CAS},"Cas calculé : mon cas","Cas calculé : fil rouge (pour changer : feuille Lisez-moi)")').font = Font(name=POLICE, size=9, color=GRIS)
        self.ws.freeze_panes = "A4"
        self.l = 4

    def section(self, texte):
        self.l += 1
        for col in range(1, 8):
            self.ws.cell(self.l, col).fill = FOND_TITRE
        self.ws.cell(self.l, 1, texte).font = Font(name=POLICE, bold=True)
        self.l += 1

    def ligne(self, cle, libelle, symbole, valeur, unite="", source="", fmt="0.000", saisie=False, resultat=False,
              note=None):
        from openpyxl.formatting.rule import FormulaRule
        ws, l, nom = self.ws, self.l, self.ws.title
        ws.cell(l, 1, libelle).font = Font(name=POLICE)
        ws.cell(l, 2, symbole).font = Font(name=POLICE, italic=True)
        c = ws.cell(l, 3, f'=IF(AND({MON_CAS},E{l}<>""),E{l},F{l})' if saisie else valeur)
        c.font = Font(name=POLICE, bold=resultat)
        c.number_format, c.alignment = fmt, Alignment(horizontal="right")
        if resultat:
            c.fill = FOND_RESULTAT
        if note:
            c.comment = Comment(note, "guide planchers")
        ws.cell(l, 4, unite).font = Font(name=POLICE, color=GRIS)
        ws.cell(l, 7, source).font = Font(name=POLICE, color=GRIS, size=9)
        if saisie:
            SAISIES.setdefault(nom, []).append(l)
            for col, v, coul in ((5, None, NOIR), (6, valeur, BLEU)):
                x = ws.cell(l, col, v)
                x.font, x.number_format, x.alignment = Font(name=POLICE, color=coul), fmt, Alignment(horizontal="right")
            ws.cell(l, 5).fill = FOND_SAISIE
            ws.conditional_formatting.add(f"E{l}", FormulaRule(formula=[f'AND({MON_CAS},E{l}="")'], fill=PatternFill("solid", bgColor="F8CBAD")))
        if symbole in ("taux", "σ/σlim") or libelle.startswith("Taux, "):
            self.verdict(l, f"C{l}<=1", EXPLICATIONS[nom, cle], source)
            VERDICTS.setdefault(nom, []).append(f"$C${l}")
        for col in range(1, 8):
            ws.cell(l, col).border = Border(bottom=TRAIT)
        if cle:
            self.ref[cle] = f"$C${l}"
        self.l += 1
        return f"$C${l}"

    def verdict(self, l, condition, explication, source=""):
        """OK ou NOK à droite de la valeur ; explication en gris quand c'est NOK."""
        ws = self.ws
        assert len(explication) < 250, explication
        ws.cell(l, 4, f'=IF({condition},"OK","NOK")').font = Font(name=POLICE, bold=True, color="2E7D32")
        rouge_si(ws, f"D{l}", f'D{l}="NOK"')
        rouge_si(ws, f"C{l}", f'D{l}="NOK"')
        ws.merge_cells(f"E{l}:G{l}")
        q = lambda t: t.replace('"', '""')
        c = ws.cell(l, 5, f'=IF({condition},"{q(source)}","{q(explication)}")')
        c.font = Font(name=POLICE, color=GRIS, italic=True, size=9)
        c.alignment = Alignment(wrap_text=True, vertical="top")
        ws.row_dimensions[l].height = 13 * (1 + len(explication) // 95)

    def __getitem__(self, cle):
        return self.ref[cle]


def rouge_si(ws, plage, formule):
    from openpyxl.formatting.rule import FormulaRule
    ws.conditional_formatting.add(plage, FormulaRule(formula=[formule], font=Font(color="C00000", bold=True)))


EXPLICATIONS = {
    ("Dallage", "tc"): "Le béton se fendrait sous le pied, même au centre du panneau. Élargir la platine, répartir la charge sur plus de pieds, ou épaissir le dallage.",
    ("Dallage", "ta"): "Pied trop lourd ou trop près du sommet : dans un angle, le dallage n'est tenu que d'un côté. Éloigner le pied des deux joints, le poser au centre du panneau, ou goujonner l'arrêt de coulage.",
    ("Dallage", "tb"): "Pied trop lourd ou trop près du bord. L'éloigner du joint, ou goujonner l'arrêt pour que le panneau voisin aide.",
    ("Dallage", "ti"): "Stockage trop lourd pour ce dallage sur ce sol. Réduire le nombre de niveaux, écarter les îlots, ou refaire le dallage.",
    ("Dalle_poutres", "tp"): "La poutre est déjà surchargée. Décharger le plancher tout de suite, puis étayer ou renforcer avant tout nouvel usage.",
    ("Dalle_poutres", "twp"): "La poutre fléchit plus que L/250 : portes qui coincent, cloisons fissurées. Réduire la charge de longue durée, étayer ou rigidifier.",
    ("Dalle_poutres", "twd"): "La dalle fléchit plus que L/250 sous la machine. Écarter les pieds vers les poutres, ou poser la machine sur un châssis de poutre à poutre.",
    ("Poutrelles", "tM"): "Trop peu de poutrelles se partagent la machine : elles cassent en flexion. Augmenter le nombre de nervures chargées, ou porter la machine par des profilés de mur à mur.",
    ("Poutrelles", "tV"): "Les poutrelles cassent par cisaillement près de l'appui. Partager la charge entre plus de nervures, ou la porter de mur à mur.",
    ("Poutrelles", "tS"): "Le béton précontraint se fissure en service, ce que l'avis technique interdit ici. Alléger, ou partager entre plus de nervures.",
    ("Poutrelles", "tP"): "Sous la charge qui reste en place, la traction dépasse la limite de longue durée de l'avis technique (Mfi,qp). Partager entre plus de nervures, ou porter la machine de mur à mur.",
    ("Poutrelles", "hM"): "Le profilé plie. Choisir une section plus haute, ou rapprocher les appuis.",
    ("Poutrelles", "hV"): "L'âme du profilé se cisaille à l'appui. Choisir une section plus épaisse.",
    ("Poutrelles", "hf_"): "Le profilé descend trop et risque de toucher le plancher. Choisir une section plus haute.",
    ("Etais", "tas"): "Si un étai est arraché, la poutre ne tient pas. Protéger les étais, ajouter un étai ou alléger le stockage.",
    ("Etais", "tab"): "Si un étai est arraché d'un coup, l'effet de choc fait céder la poutre. Protéger les étais par des arceaux, ou alléger le stockage.",
    ("Etais", "tN"): "L'étai est trop mince pour sa hauteur : il flambe. Choisir un profilé plus gros dans la liste.",
    ("Etais", "tNa"): "Quand l'autre étai disparaît, celui-ci reçoit trop d'effort et flambe. Choisir un profilé plus gros.",
    ("Etais", "tch"): "Un chariot qui heurte l'étai le plie. C'est courant : poser un arceau de protection indépendant, plutôt qu'un étai plus gros.",
    ("Etais", "tf"): "L'étai chauffe trop avant la fin de la durée visée. Épaissir la protection, ou choisir un profilé plus massif.",
    ("Etais", "t_retenu"): "Même étayée, la poutre plie trop. Resserrer les étais, élargir les massifs, augmenter l'effort de vérin ou alléger l'îlot.",
    ("Etais", "v_retenu"): "Même étayée, la poutre se cisaille près d'un appui ou d'un étai. Alléger l'îlot ou déplacer les étais.",
    ("Etais", "t_mou"): "Si le sol est plus mou que mesuré, les étais s'enfoncent et soulagent moins la poutre. Élargir les massifs ou augmenter l'effort de vérin.",
    ("Etais", "v_mou"): "Avec un sol plus mou, la poutre se cisaille. Élargir les massifs ou alléger l'îlot.",
    ("Murs", "tl"): "La cale écrase les blocs du mur. L'allonger, ou couler un sommier en béton dessous.",
    ("Murs", "tso"): "Le sommier écrase encore les blocs. L'allonger.",
    ("Murs", "tt"): "Le mur est trop chargé en tête, ou la charge est trop excentrée. Centrer l'appui, renforcer le mur ou alléger.",
    ("Murs", "tpm"): "Le mur est déjà trop chargé à mi-hauteur : il risque de flamber. Ne rien ajouter ; faire vérifier le mur.",
    ("Murs", "trm"): "Avec les profilés, le mur flambe à mi-hauteur. Ajouter un poteau sous chaque appui, ou répartir sur une plus grande longueur.",
    ("Poteaux", "tp"): "Un poteau est déjà surchargé. Voir l'axe concerné dans Poteaux_axes ; décharger avant tous travaux.",
    ("Poteaux", "tr"): "Le projet surcharge un poteau. Voir l'axe concerné dans Poteaux_axes ; déplacer la charge, ou renforcer le poteau.",
}


def interp_I(x: str) -> str:
    """I(0, z) interpolé dans le tableau C.1 (feuille Tableaux, A3:B29) ; au-delà des bornes, valeur de la borne."""
    Z, I = "Tableaux!$A$3:$A$29", "Tableaux!$B$3:$B$29"
    i = f"MATCH({x},{Z},1)"
    return (f"IF({x}>=MAX({Z}),INDEX({I},ROWS({I})),INDEX({I},{i})+({x}-INDEX({Z},{i}))*(INDEX({I},{i}+1)-INDEX({I},{i}))"
            f"/(INDEX({Z},{i}+1)-INDEX({Z},{i})))")


# ==============================================================================================================
def notice(wb):
    from openpyxl.worksheet.datavalidation import DataValidation
    ws = wb.active
    ws.title = "Lisez-moi"
    ws.sheet_view.showGridLines = False
    ws.column_dimensions["A"].width, ws.column_dimensions["B"].width, ws.column_dimensions["C"].width = 100, 22, 40
    lignes = [
        ("Vérification de planchers : dallage, dalle sur poutres, poutrelles", True),
        ("Ce classeur s'emploie seul, sans le guide. Il contient deux cas côte à côte : l'exemple « fil rouge » (atelier fictif) et le vôtre.", False),
        ("Choisir le cas à calculer", True),
        ("Cas calculé, à choisir dans la liste (toutes les feuilles suivent) :", False),
        ("Pour votre cas : 1. remplir les colonnes jaunes « Votre cas », feuille par feuille ; 2. choisir « mon cas » ci-dessus ; 3. lire les OK et NOK. "
         "Une case jaune laissée vide reprend la valeur du fil rouge et devient orange.", False),
        ("Pour savoir si une charge passe (machine, stockage, autre) : feuille Charges, trois colonnes libres à côté de la presse et de l'îlot.", False),
        ("Légende", True),
        ("Fond jaune : à remplir. Fond orange : case vide en mode « mon cas », la valeur du fil rouge est employée. Texte bleu : valeur du fil rouge. Texte noir : formule, à ne pas modifier. Fond vert : résultat.", False),
        ("Taux de travail : effort appliqué divisé par la résistance. OK si le taux est au plus égal à 1 ; NOK au-delà, avec une explication en gris à droite.", False),
        ("Colonne « Source » : numéro de la formule du guide, article de norme ou document d'où vient la donnée.", False),
        ("Feuilles", True),
        ("Charges : une machine ou un stockage passe-t-il, sur chacun des trois planchers ? Deux charges du fil rouge et trois charges libres.", False),
        ("Complements : chariot qui apporte la charge, machine dont les pieds portent inégalement ou qui bouge, ancrage des barres sur le poteau. Cas du guide, et colonnes jaunes libres.", False),
        ("Carottes : de 3 à 40 résultats d'écrasement du laboratoire à la classe de béton à retenir (fck).", False),
        ("Dallage : sol, diamètre équivalent, contrainte limite, charges admissibles, soulèvements, charge au centre, en bord et dans un angle.", False),
        ("Dalle_poutres : flexion, effort tranchant et flèche de la dalle et de la poutre en té, charges admissibles.", False),
        ("Poutrelles : charges admissibles d'après les valeurs du fabricant (DTA), répartiteur rigide, profilé posé de mur à mur.", False),
        ("Etais : deux étais sous la poutre ; vérin, perte d'un étai, flambement, choc de chariot, feu. Détail dans Etais_courbes et Feu.", False),
        ("Poteaux : section et semelles ; les cinq axes sont dans Poteaux_axes, la résistance dans Interaction.", False),
        ("Murs : murs porteurs sous le plancher à poutrelles, semelle filante, exemple des panneaux solaires.", False),
        ("Portance : le sol sous les semelles, les massifs, les murs et le dallage ; conversion des coups d'un pénétromètre en qd.", False),
        ("Comparaison : mêmes grandeurs par le guide, ce classeur, Pynite et CalculiX (fil rouge seulement).", False),
        ("Tableaux : tableaux du DTU 13.3, profilés HE d'ArcelorMittal, acier chaud.", False),
        ("Les feuilles sont liées : changer le sol dans Dallage ou la poutre dans Dalle_poutres se répercute sur les étais, les poteaux et les murs.", False),
        ("Limites", True),
        ("La forme du bâtiment est fixée : poutre et dalle sur deux appuis, cinq axes de poteaux, deux étais, un limon sur un sol plus ferme sous les semelles. Une autre disposition demande un autre calcul.", False),
        ("Non calculés ici : répartiteur souple sur ressorts, poinçonnement de la dalle, carte des joints, bombement, séisme.", False),
        ("Le classeur ne remplace pas le jugement de l'ingénieur ; les points marqués « à vérifier » dans le guide valent aussi ici.", False),
        ("Classeur écrit par travail/outils/classeur.py et contrôlé contre le programme du guide à chaque génération. Une nouvelle génération efface vos saisies : enregistrez votre cas sous un autre nom.", False),
    ]
    for i, (t, gras) in enumerate(lignes, start=1):
        c = ws.cell(i, 1, t)
        c.font = Font(name=POLICE, bold=gras, size=13 if i == 1 else 10)
        c.alignment = Alignment(wrap_text=True, vertical="top")
    c = ws["B4"]
    c.value, c.fill, c.font = "fil rouge", FOND_SAISIE, Font(name=POLICE, bold=True, color=BLEU, size=12)
    dv = DataValidation(type="list", formula1='"fil rouge,mon cas"', allow_blank=False)
    ws.add_data_validation(dv)
    dv.add("B4")


def bilan(wb):
    """Lisez-moi, colonnes B et C : cases remplies et alertes, feuille par feuille."""
    ws = wb["Lisez-moi"]
    for col, t in ((2, "cases remplies"), (3, "vérifications")):
        ws.cell(11, col, t).font = Font(name=POLICE, bold=True, size=9)
    for i in range(12, 24):
        nom = str(ws.cell(i, 1).value).split(" :")[0]
        if nom in SAISIES:
            n = len(SAISIES[nom])
            ws.cell(i, 2, "=" + "+".join(f'({nom}!$E${l}<>"")' for l in SAISIES[nom])).number_format = f'0" sur {n}"'
        if nom in VERDICTS:
            z = "+".join(f'COUNTIF({nom}!{a},">1")' for a in VERDICTS[nom])
            ws.cell(i, 3, f'=IF({z}=0,"tout est OK",({z})&" NOK : voir la feuille")')
        for col in (2, 3):
            ws.cell(i, col).font = Font(name=POLICE, size=9)
            ws.cell(i, col).alignment = Alignment(horizontal="left", vertical="top")


def tableaux(wb):
    ws = wb.create_sheet("Tableaux")
    ws.sheet_view.showGridLines = False
    c = ws.cell(1, 1, "DTU 13.3, tableau C.1")
    c.font, c.comment = Font(name=POLICE, bold=True), Comment("Édition de 2005, colonne x = 0 : I(0, z), z en unités de Deq", "guide planchers")
    ws.column_dimensions["A"].width = 14
    ws.column_dimensions["B"].width = 12
    ws.cell(2, 1, "z / Deq").font = Font(name=POLICE, bold=True)
    ws.cell(2, 2, "I(0, z)").font = Font(name=POLICE, bold=True)
    for i, (z, v) in enumerate(zip(C.TABLE_C1_Z, C.TABLE_C1_I0), start=3):
        ws.cell(i, 1, z).font = Font(name=POLICE, color=BLEU)
        ws.cell(i, 2, v).font = Font(name=POLICE, color=BLEU)
        ws.cell(i, 2).number_format = "0.0000"
    assert len(C.TABLE_C1_Z) == 27, "plage Tableaux!A3:B29 à ajuster"


# ==============================================================================================================
def dallage(wb):
    A = json.loads((RACINE / "guides_calcul" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))["A"]
    f2 = next(x for x in FR.FORAGES if x["nom"] == A["pire"])
    F = Feuille(wb, "Dallage", f"Dallage sur terre-plein non armé — DTU 13.3 (2005) et Eurocode 2 — couches au point le plus défavorable")
    F.section("Données du dallage")
    F.ligne("H", "Épaisseur du dallage (carotte)", "H", f2["H"], "m", "carotte du forage le plus défavorable", saisie=True)
    F.ligne("Hm", "Épaisseur moyenne, pour le fluage", "Hm", round(sum(x["H"] for x in FR.FORAGES) / len(FR.FORAGES), 6), "m",
            "moyenne des carottes (h0 = 2 Hm)", saisie=True)
    F.ligne("fck", "Résistance caractéristique en place", "fck", FR.FCK_DALLAGE, "MPa", "NF EN 13791 sur les carottes", "0.0", saisie=True)
    F.ligne("RH", "Humidité relative ambiante", "RH", 50.0, "%", "hypothèse du guide : local sous abri", "0", saisie=True)
    F.ligne("t0", "Âge du béton au chargement", "t0", 28.0, "jours", "hypothèse du guide (côté sécurité)", "0", saisie=True)
    F.ligne("nu", "Coefficient de Poisson du sol", "νs", C.NU_SOL, "", "DTU 13.3, C.3.1.1", "0.00", saisie=True)
    F.ligne("grad", "Gradient thermique", "C", 20.0, "°C/m", "DTU 13.3, C.3.2.1.5 : 20 sous abri", "0", saisie=True)
    F.ligne("epsr", "Retrait différentiel", "εr", 4e-4, "", "DTU 13.3, C.3.2.1.5, conditions courantes", "0.0E+00", saisie=True)
    F.ligne("gam", "Poids volumique du béton", "γ", C.POIDS_BETON, "kN/m³", "NF EN 1991-1-1, annexe A", "0", saisie=True)

    F.section("Support : couches sous le dallage (de haut en bas ; épaisseur 0 = couche absente)")
    couches = [(n, e, None) for n, e, _ in f2["couches"]]
    detail = {c["nom"]: c["Es"] for c in next(x for x in A["forages"] if x["nom"] == A["pire"])["couches"]}
    noms = [c[0] for c in couches] + [""]
    for i in range(3):
        nom = noms[i] if i < len(couches) else "(couche libre)"
        ep = couches[i][1] if i < len(couches) else 0.0
        Es = detail.get(nom, 10.0)
        F.ligne(f"e{i}", f"Couche {i + 1} : {nom}, épaisseur", f"e{i + 1}", ep, "m", "pénétromètre dans le trou de carottage", saisie=True)
        F.ligne(f"E{i}", f"Couche {i + 1} : {nom}, module", f"Es{i + 1}", round(Es, 4), "MPa", f"Es = α qd ({f('eq-alpha')})", "0.00", saisie=True)
    F.ligne("Esub", f"Substratum : {FR.SUBSTRATUM['nom']}, module", "Es,sub", FR.SUBSTRATUM["Es"], "MPa", "étude de sol", "0.0", saisie=True)

    F.section("Béton : modules (Eurocode 2)")
    F.ligne("fcm", "Résistance moyenne", "fcm", f"={F['fck']}+8", "MPa", "NF EN 1992-1-1, tableau 3.1", "0.0")
    F.ligne("Ecm", "Module sécant instantané", "Ecm", f"=22000*({F['fcm']}/10)^0.3", "MPa", "NF EN 1992-1-1, tableau 3.1", "0")
    F.ligne("h0", "Rayon moyen (seule la face supérieure sèche)", "h0", f"=2*{F['Hm']}*1000", "mm", "h0 = 2 Ac / u, u = 1 m par m", "0")
    F.ligne("phi", "Coefficient de fluage final", "φ(∞,t0)",
            f"=(1+(1-{F['RH']}/100)/(0.1*{F['h0']}^(1/3)))*16.8/SQRT({F['fcm']})/(0.1+{F['t0']}^0.2)", "",
            "NF EN 1992-1-1, annexe B (fcm ≤ 35 MPa)", "0.000")
    F.ligne("Ebv", "Module effectif (différé)", "Ebv", f"=IF({F['fcm']}>35,NA(),{F['Ecm']}/(1+{F['phi']}))", "MPa", f(("eq-ebv")), "0", resultat=True)
    F.ligne("slim", "Contrainte limite de traction par flexion", "σlim", f"=0.21*{F['fck']}^(2/3)", "MPa", f("eq-sigma-lim"), "0.000", resultat=True)

    F.section(f"Diamètre équivalent : itération entre {f('eq-kdeq')} et {f('eq-deq')}, départ Deq = 15 H")
    ws = F.ws
    l0 = F.l
    entetes = ["Itération", "Deq (m)", "terme couche 1", "terme couche 2", "terme couche 3", "terme substratum", "K (kN/m³)", "Deq suivant (m)"]
    for j, t in enumerate(entetes, start=1):
        c = ws.cell(l0, j, t)
        c.font = Font(name=POLICE, bold=True, size=9)
        c.alignment = Alignment(wrap_text=True)
    ws.column_dimensions["H"].width = 14
    n_it = 15
    nu, H, E = F["nu"], F["H"], F["Ebv"]
    for k in range(n_it):
        l = l0 + 1 + k
        ws.cell(l, 1, k + 1).font = Font(name=POLICE)
        deq = f"=15*{H}" if k == 0 else f"=H{l - 1}"
        ws.cell(l, 2, deq)
        D_ = f"$B{l}"
        haut = "0"
        for i in range(3):
            bas = f"({haut}+{F[f'e{i}']})"
            ws.cell(l, 3 + i, f"=({interp_I(f'{haut}/{D_}')}-{interp_I(f'{bas}/{D_}')})*(1-{nu}^2)*{D_}/({F[f'E{i}']}*1000)")
            haut = bas
        ws.cell(l, 6, f"={interp_I(f'{haut}/{D_}')}*(1-{nu}^2)*{D_}/({F['Esub']}*1000)")
        ws.cell(l, 7, f"=1/SUM(C{l}:F{l})")
        ws.cell(l, 8, f"=1.72*({E}*1000*{H}^3/G{l})^0.25")
        for col in range(1, 9):
            c = ws.cell(l, col)
            c.font = Font(name=POLICE, size=9)
            c.number_format = {1: "0", 7: "0"}.get(col, "0.0000")
    F.l = l0 + n_it + 2
    last = l0 + n_it
    F.ligne("Deq", "Diamètre équivalent retenu (dernière itération)", "Deq", f"=H{last}", "m", f("eq-deq"), "0.000", resultat=True)
    F.ligne("K", "Module de réaction", "KDeq", f"=G{last}", "kN/m³", f("eq-kdeq"), "0")
    F.ligne("conv", "Écart des deux dernières itérations", "", f"=ABS(H{last}-H{last - 1})", "m", "doit être quasi nul", "0.0E+00")

    F.section("Charges admissibles (ELS)")
    F.ligne("qadm", "Charge répartie admissible sur une bande", "q adm", f"={F['slim']}*1000*{H}^2/(6*0.035*{F['Deq']}^2)", "kN/m²",
            f("eq-dal-qadm"), "0.00", resultat=True)
    F.ligne("Qc", "Charge isolée admissible au centre d'un panneau", "Q adm", f"={F['slim']}*1000*{H}^2*8/6", "kN",
            f("eq-dal-Qadm"), "0.00", resultat=True)

    F.section("Retrait différentiel et soulèvements (DTU 13.3, C.3.2)")
    F.ligne("dt", "Écart de température dans l'épaisseur", "Δt", f"={F['grad']}*{H}", "°C", "C.3.2.1.5", "0.00")
    F.ligne("eps2", "Retrait différentiel équivalent", "ε''r", f"={F['epsr']}-1.1*{F['dt']}*1E-5", "", "C.3.2.1.6", "0.000E+00")
    F.ligne("Lsb", "Longueur soulevée (bord, angle)", "Lsb", f"=SQRT(0.0375*{F['eps2']}*{E}*1000*{H}/{F['gam']})", "m", f("eq-lsb"), "0.000", resultat=True)
    F.ligne("Esq", "Module du support pour le soulèvement", "Esq", f"=7.645*{E}*1000*({H}/{F['Deq']})^3", "kPa", "C.3.2.3.4", "0")
    F.ligne("Qls", "Charge linéique qui annule le soulèvement", "Qls", f"=0.017*{F['eps2']}^2*{E}*1000*{F['Esq']}/{F['gam']}", "kN/m", "C.3.2.3.4", "0.00")
    F.ligne("Qsa", "Charge qui annule le soulèvement d'angle", "Qs", f"={F['Qls']}*2*{F['Lsb']}", "kN", "C.3.2.2", "0.00")

    F.section("Test d'une charge isolée (une seule charge)")
    F.ligne("Q", "Charge (pied de machine)", "Q", FR.MACHINE["Q"], "kN", "projet", "0.0", saisie=True)
    F.ligne("d", "Distance de l'axe au sommet de l'angle", "d", round(A["d_ref"] * 2 ** 0.5, 4), "m",
            "√(x² + y²), x et y distances aux deux joints", "0.000", saisie=True)
    F.ligne("om", "Coefficient de transmission de l'angle", "ω", 0.0, "", "0,5 / 0,3 / 0,15 / 0 : voir guide, C.3.2.2.3",
            "0.00", saisie=True, note="0,5 : trois angles conjugués ; 0,3 : deux ; 0,15 : un ; 0 : aucun (arrêts lisses).")
    F.ligne("sc", "Au centre : contrainte", "σ", f"=6*({F['Q']}/8)/{H}^2/1000", "MPa", f("eq-m-centre"), "0.000")
    F.ligne("tc", "Au centre : taux de travail", "σ/σlim", f"={F['sc']}/{F['slim']}", "", "≤ 1", "0.00", resultat=True)
    F.ligne("Qe", "Dans l'angle : charge équivalente", "Qe", f"=IF({F['d']}<{F['Lsb']},(1-{F['om']})*{F['Q']}*(1-{F['d']}/{F['Lsb']}),0)",
            "kN", f("eq-qe-angle"), "0.00")
    F.ligne("delta", "Dans l'angle : coefficient δ (borné à [0 ; 1])", "δ", f"=MIN(1,MAX(0,1-1.64*SQRT({F['d']}/{F['Deq']})))", "",
            "C.4.2.3 (signe illisible dans le texte : à vérifier)", "0.000")
    F.ligne("Ma", "Dans l'angle : moment", "M",
            f"=IF({F['Qe']}<={F['Qsa']},{F['Qe']}/2,{F['Qsa']}/2+{F['Q']}*(1-{F['om']})*(1-{F['Qsa']}/{F['Qe']})*{F['delta']}/2)",
            "kN·m/m", "C.4.2.3 : soulevé si Qe ≤ Qs, sinon en appui", "0.000")
    F.ligne("sa", "Dans l'angle : contrainte", "σ", f"=6*{F['Ma']}/{H}^2/1000", "MPa", "σ = 6 M / H²", "0.000")
    F.ligne("ta", "Dans l'angle : taux de travail", "σ/σlim", f"={F['sa']}/{F['slim']}", "", "≤ 1", "0.00", resultat=True)
    F.ligne("db", "Le long d'un bord : distance de l'axe au joint", "d", A["d_ref"], "m", "projet", "0.000", saisie=True)
    F.ligne("omb", "Le long d'un bord : coefficient de transmission", "ω", 0.0, "", "0,5 si le joint est conjugué, 0 s'il est lisse : C.3.2.3.2", "0.00", saisie=True)
    F.ligne("Qb", "Le long d'un bord : charge équivalente", "Qe", f"=(1-{F['omb']})*{F['Q']}*MAX(0,1-{F['db']}/{F['Lsb']})", "kN", "C.3.2.3.2", "0.00")
    F.ligne("Qsb", "Charge qui annule le soulèvement du bord", "Qs", f"={F['Qls']}*(2*{F['Lsb']}+6*{H})", "kN", "C.3.2.3.4", "0.00")
    fb = f"{F['Lsb']}/(3*{H}+{F['Lsb']})/2"
    F.ligne("sb", "Le long d'un bord : contrainte", "σ", f"=6*MAX(IF({F['Qb']}<={F['Qsb']},{F['Qb']}*{fb},{F['Qsb']}*{fb}+0.2*({F['Qb']}-{F['Qsb']})),0.32*{F['Qb']})/{H}^2/1000", "MPa", "C.4.2.4", "0.000")
    F.ligne("tb", "Le long d'un bord : taux de travail", "σ/σlim", f"={F['sb']}/{F['slim']}", "", "≤ 1", "0.00", resultat=True)
    F.section("Test d'une charge répartie, en partie courante")
    F.ligne("q", "Charge répartie sur une bande", "q", round(lire("fil_rouge.json")["stockage"]["q"], 6), "kN/m²", "projet : deux niveaux de big-bags", "0.00", saisie=True)
    F.ligne("si", "Contrainte", "σ", f"=6*0.035*{F['q']}*{F['Deq']}^2/{H}^2/1000", "MPa", "C.4.1.6", "0.000")
    F.ligne("ti", "Taux de travail", "σ/σlim", f"={F['si']}/{F['slim']}", "", "≤ 1", "0.00", resultat=True)
    return F, A


# ==============================================================================================================
def dalle_poutres(wb):
    Bd = json.loads((RACINE / "guides_calcul" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))["B"]
    B = FR.B
    F = Feuille(wb, "Dalle_poutres", "Dalle en béton armé sur poutres en té — Eurocode 2")
    F.section("Données")
    F.ligne("h", "Épaisseur de la dalle", "hf", B["h"], "m", "sondage", saisie=True)
    F.ligne("hc", "Épaisseur de la chape", "hc", B["chape"], "m", "sondage", saisie=True)
    F.ligne("grev", "Revêtements et chape (charge permanente)", "g rev", B["g_rev"], "kN/m²", "relevé", "0.00", saisie=True)
    F.ligne("e", "Entraxe des poutres", "e", B["entraxe"], "m", "relevé", saisie=True)
    F.ligne("bw", "Largeur de la retombée de poutre", "bw", B["bw"], "m", "relevé", saisie=True)
    F.ligne("hp", "Hauteur totale de la poutre", "hp", B["hp"], "m", "relevé", saisie=True)
    F.ligne("Lp", "Portée de calcul de la poutre", "Lp", B["Lp"], "m", "NF EN 1992-1-1, 5.3.2.2", saisie=True)
    F.ligne("As_d", "Aciers inférieurs de la dalle", "As", B["As_dalle"] * 1e4, "cm²/m", B["desc_dalle"], "0.00", saisie=True)
    F.ligne("d_d", "Hauteur utile de la dalle", "d", B["d_dalle"], "m", "relevé", saisie=True)
    F.ligne("As_r", "Aciers de répartition de la dalle", "As,rép", B["As_rep"] * 1e4, "cm²/m", B["desc_rep"], "0.00", saisie=True)
    F.ligne("d_r", "Hauteur utile des aciers de répartition", "d", B["d_rep"], "m", "relevé", saisie=True)
    F.ligne("As_p", "Aciers inférieurs de la poutre", "As", B["As_poutre"] * 1e4, "cm²", B["desc_poutre"], "0.00", saisie=True)
    F.ligne("d_p", "Hauteur utile de la poutre", "d", B["d_poutre"], "m", "relevé", saisie=True)
    F.ligne("Asw", "Cadres de la poutre : section", "Asw", B["Asw"] * 1e4, "cm²", B["desc_cadres"], "0.00", saisie=True)
    F.ligne("s", "Cadres de la poutre : espacement", "s", B["s"], "m", "relevé", saisie=True)
    F.ligne("fck", "Béton", "fck", B["fck"], "MPa", "carottes", "0.0", saisie=True)
    F.ligne("fyk", "Acier", "fyk", B["fyk"], "MPa", "nuance relevée", "0", saisie=True)
    F.ligne("bp", "Platine de la charge concentrée", "bp", FR.MACHINE["platine"], "m", "projet", saisie=True)
    F.section("Matériaux et coefficients (NF EN 1992-1-1 et annexe nationale)")
    F.ligne("gc", "Coefficient partiel du béton", "γc", C.GAMMA_C, "", "2.4.2.4", "0.00", saisie=True)
    F.ligne("gs", "Coefficient partiel de l'acier", "γs", C.GAMMA_S, "", "2.4.2.4", "0.00", saisie=True)
    F.ligne("acc", "Coefficient des effets à long terme", "αcc", C.ALPHA_CC, "", "3.1.6 (1)P, annexe nationale", "0.00", saisie=True)
    F.ligne("gG", "Coefficient partiel, charges permanentes", "γG", C.GAMMA_G, "", "NF EN 1990, expression 6.10", "0.00", saisie=True)
    F.ligne("gQ", "Coefficient partiel, charges variables", "γQ", C.GAMMA_Q, "", "NF EN 1990, expression 6.10", "0.00", saisie=True)
    F.ligne("fcd", "Résistance de calcul du béton", "fcd", f"={F['acc']}*{F['fck']}/{F['gc']}", "MPa", "3.1.6", "0.00")
    F.ligne("fyd", "Résistance de calcul de l'acier", "fyd", f"={F['fyk']}/{F['gs']}", "MPa", "3.2.7", "0.0")
    F.ligne("L", "Portée de calcul de la dalle", "L", f"={F['e']}-{F['bw']}+2*MIN({F['h']}/2,{F['bw']}/2)", "m",
            "5.3.2.2 : portée libre + min(h/2 ; t/2) de chaque côté", "0.000")
    F.ligne("g", "Charge permanente de la dalle", "g", f"={F['h']}*25+{F['grev']}", "kN/m²", "béton 25 kN/m³", "0.00")

    F.section("Dalle : bande de 1 m")
    F.ligne("Fd", "Effort dans les aciers", "F", f"={F['As_d']}*1E-4*{F['fyd']}*1000", "kN", "acier plastifié", "0.0")
    F.ligne("xd", "Profondeur de l'axe neutre", "x", f"={F['Fd']}/(0.8*1*{F['fcd']}*1000)", "m", "3.1.7 (3) : λ = 0,8", "0.0000")
    F.ligne("MRd_d", "Moment résistant", "MRd", f"={F['Fd']}*({F['d_d']}-0.4*{F['xd']})", "kN·m/m", f("eq-mrd"), "0.00", resultat=True)
    F.ligne("k", "Coefficient d'échelle", "k", f"=MIN(2,1+SQRT(0.2/{F['d_d']}))", "", "6.2.2 (1)", "0.000")
    F.ligne("rho", "Taux d'armatures", "ρl", f"=MIN(0.02,{F['As_d']}*1E-4/{F['d_d']})", "", "6.2.2 (1)", "0.0000")
    F.ligne("vmin", "Cisaillement minimal", "vmin", f"=0.035*{F['k']}^1.5*SQRT({F['fck']})", "MPa",
            "6.2.2 (1) ; annexe nationale 0,053/γc k^3/2 fck^1/2 (identique pour γc = 1,5)", "0.000")
    F.ligne("VRdc", "Effort tranchant résistant", "VRd,c",
            f"=MAX(0.18/{F['gc']}*{F['k']}*(100*{F['rho']}*{F['fck']})^(1/3),{F['vmin']})*1000*{F['d_d']}", "kN/m", f("eq-vrdc"), "0.00", resultat=True)
    F.ligne("qMd", "Charge admissible, flexion", "q", f"=(8*{F['MRd_d']}/{F['L']}^2-{F['gG']}*{F['g']})/{F['gQ']}", "kN/m²", f("eq-db-qadm"), "0.00")
    F.ligne("qVd", "Charge admissible, effort tranchant", "q", f"=(2*{F['VRdc']}/{F['L']}-{F['gG']}*{F['g']})/{F['gQ']}", "kN/m²", f("eq-db-qadm"), "0.00")

    F.section("Poutre en té")
    F.ligne("bi", "Débord de table de chaque côté", "b1 = b2", f"=({F['e']}-{F['bw']})/2", "m", "5.3.2.1", "0.000")
    F.ligne("bimp", "Largeur de table imposée (0 : règle de l'Eurocode 2)", "", 0.0, "m", "à réduire si la table n'est pas bien liée à l'âme ; largeur de l'âme : poutre rectangulaire", "0.00", saisie=True)
    F.ligne("beffc", "Largeur participante, règle de l'Eurocode 2", "",
            f"=MIN({F['e']},{F['bw']}+2*MIN(0.2*{F['bi']}+0.1*{F['Lp']},0.2*{F['Lp']},{F['bi']}))", "m",
            "5.3.2.1 (3), expressions 5.7 ; l0 = Lp (travée isostatique)", "0.000")
    F.ligne("Fp", "Effort dans les aciers", "F", f"={F['As_p']}*1E-4*{F['fyd']}*1000", "kN", "", "0.0")
    F.ligne("beff", "Largeur de table retenue", "beff", f"=IF({F['bimp']}>0,MAX({F['bw']},MIN({F['bimp']},{F['beffc']})),{F['beffc']})", "m", "", "0.000")
    F.ligne("xp", "Axe neutre, s'il est dans la table", "x", f"={F['Fp']}/(0.8*{F['beff']}*{F['fcd']}*1000)", "m", "3.1.7 (3)", "0.0000")
    F.ligne("zp", "Bras de levier", "z",
            f"=IF(0.8*{F['xp']}<={F['h']},{F['d_p']}-0.4*{F['xp']},"
            f"(({F['beff']}-{F['bw']})*{F['h']}*{F['fcd']}*1000*({F['d_p']}-{F['h']}/2)+({F['Fp']}-({F['beff']}-{F['bw']})*{F['h']}*{F['fcd']}*1000)"
            f"*({F['d_p']}-({F['Fp']}-({F['beff']}-{F['bw']})*{F['h']}*{F['fcd']}*1000)/({F['bw']}*{F['fcd']}*1000)/2))/{F['Fp']})", "m",
            "axe neutre dans la table ou dans l'âme", "0.000")
    F.ligne("MRd_p", "Moment résistant", "MRd", f"={F['Fp']}*{F['zp']}", "kN·m", f("eq-mrd"), "0.0", resultat=True)
    F.ligne("VRds", "Effort tranchant, cadres (cot θ = 2,5)", "VRd,s", f"={F['Asw']}*1E-4/{F['s']}*0.9*{F['d_p']}*{F['fyd']}*1000*2.5", "kN", "6.2.3, expression 6.8", "0.0")
    F.ligne("VRdmax", "Effort tranchant, bielles", "VRd,max",
            f"={F['bw']}*0.9*{F['d_p']}*0.6*(1-{F['fck']}/250)*{F['fcd']}*1000/(2.5+1/2.5)", "kN", "6.2.3, expression 6.9", "0.0")
    F.ligne("VRdp", "Effort tranchant résistant", "VRd", f"=MIN({F['VRds']},{F['VRdmax']})", "kN", "6.2.3", "0.0", resultat=True)
    F.ligne("gp", "Charge permanente de la poutre", "g", f"={F['g']}*{F['e']}+{F['bw']}*({F['hp']}-{F['h']})*25", "kN/m", "", "0.00")
    F.ligne("qMp", "Charge admissible, flexion", "q", f"=(8*{F['MRd_p']}/{F['Lp']}^2-{F['gG']}*{F['gp']})/({F['gQ']}*{F['e']})", "kN/m²", f("eq-db-qadm"), "0.00")
    F.ligne("qVp", "Charge admissible, effort tranchant", "q", f"=(2*{F['VRdp']}/{F['Lp']}-{F['gG']}*{F['gp']})/({F['gQ']}*{F['e']})", "kN/m²", f("eq-db-qadm"), "0.00")
    F.section("État présent : charge actuelle, résistance et service")
    MZ = json.loads((RACINE / "guides_calcul" / "donnees" / "mezzanine.json").read_text(encoding="utf-8"))
    F.ligne("qp", "Charge d'exploitation actuelle, sur toute la surface", "q", MZ["q_present"], "kN/m²", "pesée sur place", "0.00", saisie=True)
    F.ligne("MEp", "Moment de la poutre à l'ELU", "MEd", f"=({F['gG']}*{F['gp']}+{F['gQ']}*{F['qp']}*{F['e']})*{F['Lp']}^2/8", "kN·m", f("eq-db-present"), "0.0")
    F.ligne("tp", "Taux de travail de la poutre", "taux", f"={F['MEp']}/{F['MRd_p']}", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("ncm", "Coefficient d'équivalence acier-béton", "n", f"=200000/(22000*(({F['fck']}+8)/10)^0.3)", "", "tableau 3.1, module sécant", "0.00")
    F.ligne("x2", "Axe neutre fissuré, dans la table", "x II", f"=(-{F['ncm']}*{F['As_p']}*1E-4+SQRT(({F['ncm']}*{F['As_p']}*1E-4)^2+2*{F['beff']}*{F['ncm']}*{F['As_p']}*1E-4*{F['d_p']}))/{F['beff']}", "m", "à vérifier : x II ≤ hf", "0.0000")
    F.ligne("I2", "Inertie fissurée", "I II", f"=({F['beff']}*{F['x2']}^3/3+{F['ncm']}*{F['As_p']}*1E-4*({F['d_p']}-{F['x2']})^2)*1E8", "cm⁴", "", "0")
    F.ligne("ss", "Contrainte des aciers en service", "σs", f"=({F['gp']}+{F['qp']}*{F['e']})*{F['Lp']}^2/8/({F['As_p']}*1E-4*({F['d_p']}-{F['x2']}/3))/1000", "MPa", "7.2 (5) : ≤ 0,8 fyk", "0", resultat=True)
    F.section("Charges admissibles")
    F.ligne("qadm", "Charge répartie admissible du plancher", "q adm", f"=MIN({F['qMd']},{F['qVd']},{F['qMp']},{F['qVp']})", "kN/m²",
            "la plus petite des quatre", "0.00", resultat=True)
    F.ligne("bm", "Charge concentrée : largeur au niveau des aciers", "bm", f"={F['bp']}+2*({F['hc']}+{F['h']})", "m",
            f"{f('eq-bem')} (analogie EN 1994-1-1, 9.4.3)", "0.000")
    F.ligne("bemx", "Largeur mobilisable au plus, charge à mi-portée", "bem,max", f"={F['bm']}+2*({F['L']}/2)*(1-({F['L']}/2)/{F['L']})", "m", f("eq-bem"), "0.000")
    F.ligne("MG", "Moment des charges permanentes (pondéré)", "MG", f"={F['gG']}*{F['g']}*{F['L']}^2/8", "kN·m/m", "", "0.00")
    F.ligne("MRt", "Moment résistant des aciers de répartition", "MRd,t",
            f"={F['As_r']}*1E-4*{F['fyd']}*1000*({F['d_r']}-0.4*{F['As_r']}*1E-4*{F['fyd']}/(0.8*{F['fcd']}))", "kN·m/m", f("eq-mrd"), "0.00")
    F.ligne("bem", "Largeur retenue : flexions porteuse et transversale égalisées", "bem",
            f"=MIN({F['bemx']},({F['bm']}+SQRT({F['bm']}^2+4*8*{F['bm']}*{F['MRt']}*({F['L']}/4)/({F['MRd_d']}-{F['MG']})))/2)", "m",
            f"{f('eq-db-met')} ; platine carrée, am = bm", "0.000")
    F.ligne("Qadm", "Charge isolée admissible au milieu de la dalle (flexion)", "Q adm",
            f"=({F['MRd_d']}-{F['MG']})*{F['bem']}/({F['L']}/4)/{F['gQ']}", "kN", f("eq-db-Qadm"), "0.00", resultat=True)
    F.section("Flèche : poutre à l'état présent, dalle sous la presse (interpolation globale, 7.4.3 (7))")
    F.ligne("psi", "Part de longue durée du stockage", "ψ2", MZ["psi2"], "", "NF EN 1990, tableau A1.1", "0.00", saisie=True)
    F.ligne("RH", "Humidité relative ambiante", "RH", 50.0, "%", "hypothèse du guide : local sous abri", "0", saisie=True)
    F.ligne("t0", "Âge du béton au chargement", "t0", 28.0, "jours", "hypothèse du guide (côté sécurité)", "0", saisie=True)
    M_ = FR.MACHINE
    F.ligne("Qm", "Machine : charge d'un pied", "Q", M_["Q"], "kN", "projet ; quatre pieds, au milieu de la dalle", "0.0", saisie=True)
    F.ligne("am", "Machine : écart des pieds dans le sens de la portée de la dalle", "", M_["entraxe_court"], "m", "projet", "0.00", saisie=True)
    F.ligne("em", "Machine : écart des pieds le long des poutres", "", M_["entraxe_long"], "m", "projet", "0.00", saisie=True)
    F.ligne("af", "Machine : distance d'une file à l'appui", "a1", f"=({F['L']}-{F['am']})/2", "m", "", "0.000")
    F.ligne("bmf", "Machine : largeur d'une file au niveau des aciers", "bm", f"={F['em']}+{F['bm']}", "m", f("eq-bem"), "0.000")
    A0, B0 = f"{F['MG']}/{F['MRd_d']}", f"(2*{F['gQ']}*{F['Qm']}*{F['af']}/{F['MRd_d']})"
    C0 = f"(2*{F['gQ']}*{F['Qm']}/(8*{F['bm']}*{F['MRt']}))"
    F.ligne("bef", "Machine : largeur de dalle retenue pour une file", "bem", f"=MIN({F['bmf']}+2*{F['af']}*(1-{F['af']}/{F['L']}),"
            f"({C0}*{F['bmf']}+{A0}+SQRT(({C0}*{F['bmf']}+{A0})^2+4*{C0}*{B0}))/(2*{C0}))", "m", "flexions porteuse et transversale égalisées", "0.000")
    F.ligne("Pf", "Machine : charge d'une file, par mètre de dalle", "P", f"=2*{F['Qm']}/{F['bef']}", "kN/m", "", "0.00")
    F.ligne("fctm", "Résistance du béton en traction", "fctm", f"=0.3*{F['fck']}^(2/3)", "MPa", "tableau 3.1", "0.00")
    for s, nom, As, d, bf, hw, bw in (("p", "Poutre", "As_p", "d_p", F["beff"], F["hp"], F["bw"]), ("d", "Dalle", "As_d", "d_d", "1", F["h"], "1")):
        A_, d_ = f"{F[As]}*1E-4", F[d]
        fx = lambda n: (f"=({bf}*{F['h']}^2/2+{bw}*({hw}^2-{F['h']}^2)/2+({n}-1)*{A_}*{d_})/({bf}*{F['h']}+{bw}*({hw}-{F['h']})+({n}-1)*{A_})")
        fi = lambda n, x: (f"=({bf}*{F['h']}^3/12+{bf}*{F['h']}*({x}-{F['h']}/2)^2+{bw}*({hw}-{F['h']})^3/12+{bw}*({hw}-{F['h']})*(({hw}+{F['h']})/2-{x})^2"
                           f"+({n}-1)*{A_}*({d_}-{x})^2)*1E8")
        F.ligne("h0" + s, f"{nom} : rayon moyen", "h0", (f"=2*({F['e']}*{F['h']}+{F['bw']}*({F['hp']}-{F['h']}))/(2*{F['e']}-{F['bw']}+2*({F['hp']}-{F['h']}))*1000"
                                                        if s == "p" else f"={F['h']}*1000"), "mm", "h0 = 2 Ac / u", "0")
        F.ligne("ph" + s, f"{nom} : coefficient de fluage", "φ", f"=(1+(1-{F['RH']}/100)/(0.1*{F['h0' + s]}^(1/3)))*16.8/SQRT({F['fck']}+8)/(0.1+{F['t0']}^0.2)",
                "", "annexe B (fck ≤ 27 MPa)", "0.00")
        F.ligne("n" + s, f"{nom} : équivalence, longue durée", "n", f"={F['ncm']}*(1+{F['ph' + s]})", "", "7.4.3 (5)", "0.00")
        n_ = F["n" + s]
        h0_ = F["h0" + s]
        F.ligne("cs" + s, f"{nom} : retrait final", "εcs", f"=(IF({h0_}<=100,1,IF({h0_}<=200,1-0.15*({h0_}-100)/100,IF({h0_}<=300,0.85-0.1*({h0_}-200)/100,MAX(0.7,0.75-0.05*({h0_}-300)/200))))"
                f"*0.85*660*EXP(-0.12*({F['fck']}+8)/10)*1.55*(1-({F['RH']}/100)^3)+2.5*MAX(0,{F['fck']}-10))/1000", "‰", "3.1.4 et annexe B.2 (ciment N)", "0.000")
        F.ligne("xa" + s, f"{nom} : axe neutre, non fissurée", "x I", fx(n_), "m", "", "0.0000")
        F.ligne("Ia" + s, f"{nom} : inertie non fissurée", "I I", fi(n_, F["xa" + s]), "cm⁴", "", "0")
        F.ligne("xb" + s, f"{nom} : axe neutre, fissurée", "x II", f"=(-{n_}*{A_}+SQRT(({n_}*{A_})^2+2*{bf}*{n_}*{A_}*{d_}))/{bf}", "m", "à vérifier : x II ≤ hf", "0.0000")
        F.ligne("Ib" + s, f"{nom} : inertie fissurée", "I II", f"=({bf}*{F['xb' + s]}^3/3+{n_}*{A_}*({d_}-{F['xb' + s]})^2)*1E8", "cm⁴", "", "0")
        F.ligne("xi" + s, f"{nom} : axe neutre, non fissurée, instantané", "x I", fx(F["ncm"]), "m", "", "0.0000")
        F.ligne("Ii" + s, f"{nom} : inertie non fissurée, instantanée", "I I", fi(F["ncm"], F["xi" + s]), "cm⁴", "", "0")
        F.ligne("mc" + s, f"{nom} : moment de fissuration", "Mcr", f"={F['fctm']}*1000*{F['Ii' + s]}*1E-8/({hw}-{F['xi' + s]})", "kN·m", "7.1 (2)", "0.0")
        if s == "p":
            F.ligne("Mq" + s, "Poutre : moment quasi permanent", "M", f"=({F['gp']}+{F['psi']}*{F['qp']}*{F['e']})*{F['Lp']}^2/8", "kN·m", "", "0.0")
            coef, port = f"5/48*{F['Lp']}^2*{F['Mq' + s]}", F["Lp"]
        else:
            F.ligne("Mq" + s, "Dalle : moment quasi permanent", "M", f"={F['g']}*{F['L']}^2/8+{F['Pf']}*{F['af']}", "kN·m/m", "", "0.0")
            coef, port = f"(5/384*{F['g']}*{F['L']}^4+{F['Pf']}*{F['af']}*(3*{F['L']}^2-4*{F['af']}^2)/24)", F["L"]
        for e_, num, etat in (("a", "I", "non fissurée"), ("b", "II", "fissurée")):
            F.ligne("k" + e_ + s, f"{nom} : courbure de retrait, {etat}", f"1/r {num}", f"={F['cs' + s]}/1000*{n_}*{A_}*({d_}-{F['x' + e_ + s]})/({F['I' + e_ + s]}*1E-8)", "1/m", "7.4.3 (6)", "0.00000")
        F.ligne("ze" + s, f"{nom} : part fissurée", "ζ", f"=IF({F['Mq' + s]}>{F['mc' + s]},1-0.5*({F['mc' + s]}/{F['Mq' + s]})^2,0)", "", f("eq-db-zeta"), "0.00")
        F.ligne("wf" + s, f"{nom} : flèche totale", "w", f"={coef}*({F['ze' + s]}/{F['Ib' + s]}+(1-{F['ze' + s]})/{F['Ia' + s]})*1E8/(200000/{n_}*1000)*1000"
                f"+({F['ze' + s]}*{F['kb' + s]}+(1-{F['ze' + s]})*{F['ka' + s]})*{port}^2/8*1000", "mm", "", "0.0", resultat=True)
        F.ligne("tw" + s, f"{nom} : taux de flèche (L/250)", "taux", f"={F['wf' + s]}/({port}*4)", "", "7.4.1 (4), à garder ≤ 1", "0.00", resultat=True)
    return F, Bd


# ==============================================================================================================
def poutrelles(wb):
    Cd = json.loads((RACINE / "guides_calcul" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))["C"]
    K, P = FR.CATALOGUE, FR.P
    F = Feuille(wb, "Poutrelles", f"Plancher à poutrelles et entrevous — valeurs d'utilisation du DTA — {K['poutrelle']}, montage {K['montage']}")
    src = f"{K['fabricant']}, {K['document']}, {K['tableau']}"
    F.section("Valeurs d'utilisation du DTA (par nervure)")
    F.ligne("chi", "Entraxe des poutrelles", "χ", K["chi"], "m", src, saisie=True)
    F.ligne("Pm", "Poids mort du montage", "Pm", K["Pm"], "kN/m²", src, "0.00", saisie=True)
    F.ligne("MRdu", "Moment résistant ultime", "MRd,u", K["MRdu"], "kN·m", src, "0.00", saisie=True)
    F.ligne("Mfic", "Moment admissible en service (caractéristique)", "Mfi,c", K["Mfic"], "kN·m", src, "0.00", saisie=True)
    F.ligne("Mfiqp", "Moment admissible, longue durée (quasi permanente)", "Mfi,qp", K["Mfiqp"], "kN·m", src, "0.00", saisie=True)
    F.ligne("Vwu", "Effort tranchant, interface", "Vwu", K["Vwu"], "kN", src, "0.00", saisie=True)
    F.ligne("Vcu", "Effort tranchant, béton coulé en œuvre", "Vcu", K["Vcu"], "kN", src, "0.00", saisie=True)
    F.ligne("Vpu", "Effort tranchant, béton de poutrelle", "Vpu", K["Vpu"], "kN", src, "0.00", saisie=True)
    F.ligne("I", "Inertie du plancher fini, une nervure", "I", K["I"] * 1e8, "cm⁴", src, "0", saisie=True)
    F.section("Données du plancher")
    F.ligne("fck", "Béton de la table", "fck", P["fck"], "MPa", "carottes", "0.0", saisie=True)
    F.ligne("hf", "Épaisseur de la table de compression", "hf", P["hf"], "m", "sondage", "0.000", saisie=True)
    F.ligne("dt", "Table : hauteur utile du treillis", "d", P["d_table"], "m", "sondage", "0.000", saisie=True)
    F.ligne("At", "Table : aciers du treillis, dans chaque sens", "As", P["As_table"] * 1e4, "cm²/m", P["desc_table"], "0.00", saisie=True)
    F.ligne("grev", "Revêtements", "g rev", P["g_rev"], "kN/m²", "relevé", "0.00", saisie=True)
    F.ligne("L", "Portée entre appuis", "L", P["L"], "m", "relevé", "0.00", saisie=True)
    F.ligne("gG", "Coefficient partiel, charges permanentes", "γG", C.GAMMA_G, "", "NF EN 1990, expression 6.10", "0.00", saisie=True)
    F.ligne("gQ", "Coefficient partiel, charges variables", "γQ", C.GAMMA_Q, "", "NF EN 1990, expression 6.10", "0.00", saisie=True)
    F.ligne("psi2", "Part de la charge répartie présente en permanence", "ψ2", FR.PSI2_BUREAU, "", "NF EN 1990, tableau A1.1 : bureaux 0,3 ; stockage 0,8", "0.00", saisie=True)
    F.ligne("g", "Charge permanente", "g", f"={F['Pm']}+{F['grev']}", "kN/m²", "", "0.00")
    F.ligne("VRd", "Effort tranchant résistant", "VRd", f"=MIN({F['Vwu']},{F['Vcu']},{F['Vpu']})", "kN", "le plus petit des trois", "0.00")
    F.section("Charges admissibles")
    F.ligne("qM", "Flexion (ELU)", "q", f"=(8*{F['MRdu']}/({F['chi']}*{F['L']}^2)-{F['gG']}*{F['g']})/{F['gQ']}", "kN/m²", f("eq-pp-qadm"), "0.00")
    F.ligne("qV", "Effort tranchant (ELU)", "q", f"=(2*{F['VRd']}/({F['chi']}*{F['L']})-{F['gG']}*{F['g']})/{F['gQ']}", "kN/m²", f("eq-pp-qadm"), "0.00")
    F.ligne("qS", "Service (caractéristique)", "q", f"=8*{F['Mfic']}/({F['chi']}*{F['L']}^2)-{F['g']}", "kN/m²", f("eq-pp-qadm"), "0.00")
    F.ligne("qP", "Service, longue durée (quasi permanente)", "q", f"=(8*{F['Mfiqp']}/({F['chi']}*{F['L']}^2)-{F['g']})/{F['psi2']}", "kN/m²", f("eq-pp-qadm"), "0.00")
    F.ligne("qadm", "Charge répartie admissible", "q adm", f"=MIN({F['qM']},{F['qV']},{F['qS']},{F['qP']})", "kN/m²", "la plus petite des quatre", "0.00", resultat=True)
    F.ligne("MG", "Moment des charges permanentes (pondéré)", "MG", f"={F['gG']}*{F['g']}*{F['chi']}*{F['L']}^2/8", "kN·m", "", "0.00")
    F.ligne("Qe", "Charge isolée à mi-portée, ELU", "Q", f"=({F['MRdu']}-{F['MG']})/({F['L']}/4)/{F['gQ']}", "kN", f("eq-pp-Qadm"), "0.00")
    F.ligne("Qs", "Charge isolée à mi-portée, service", "Q", f"=({F['Mfic']}-{F['g']}*{F['chi']}*{F['L']}^2/8)/({F['L']}/4)", "kN", f("eq-pp-Qadm"), "0.00")
    F.ligne("Qq", "Charge isolée à mi-portée, longue durée", "Q", f"=({F['Mfiqp']}-{F['g']}*{F['chi']}*{F['L']}^2/8)/({F['L']}/4)", "kN", "charge qui reste en place : comptée entière", "0.00")
    F.ligne("Qadm", "Charge isolée admissible sur une poutrelle seule", "Q adm", f"=MIN({F['Qe']},{F['Qs']},{F['Qq']})", "kN", "", "0.00", resultat=True)
    F.section("Machine sur répartiteur infiniment rigide (deux rangées de pieds symétriques par rapport à la mi-portée)")
    F.ligne("Qp", "Charge d'un pied", "Q", FR.MACHINE["Q"], "kN", "projet", "0.0", saisie=True)
    F.ligne("np", "Pieds par rangée", "", 2, "", "projet", "0", saisie=True)
    F.ligne("ec", "Écart des deux rangées, le long des poutrelles", "", FR.MACHINE["entraxe_court"], "m", "projet", "0.00", saisie=True)
    F.ligne("n", "Nervures qui se partagent la machine", "n", Cd["renfort"]["n_min"], "", "à faire varier", "0", saisie=True)
    F.ligne("Pn", "Force par nervure et par rangée", "P", f"={F['np']}*{F['Qp']}/{F['n']}", "kN", "partage égal", "0.000")
    F.ligne("a1", "Abscisse de la première rangée", "a1", f"={F['L']}/2-{F['ec']}/2", "m", "", "0.000")
    F.ligne("tM", "Taux, flexion ELU", "", f"=({F['gG']}*{F['g']}*{F['chi']}*{F['L']}^2/8+{F['gQ']}*{F['Pn']}*{F['a1']})/{F['MRdu']}", "",
            "M = g χ L²/8 + P a1 entre deux charges symétriques", "0.00", resultat=True)
    F.ligne("tV", "Taux, effort tranchant ELU", "", f"=({F['gG']}*{F['g']}*{F['chi']}*{F['L']}/2+{F['gQ']}*{F['Pn']})/{F['VRd']}", "", "", "0.00", resultat=True)
    F.ligne("tS", "Taux, service", "", f"=({F['g']}*{F['chi']}*{F['L']}^2/8+{F['Pn']}*{F['a1']})/{F['Mfic']}", "", "", "0.00", resultat=True)
    F.ligne("tP", "Taux, service, longue durée", "", f"=({F['g']}*{F['chi']}*{F['L']}^2/8+{F['Pn']}*{F['a1']})/{F['Mfiqp']}", "", "machine permanente : comptée entière", "0.00", resultat=True)
    F.section("Machine sur deux profilés de mur à mur, sans toucher le plancher (un profilé par file de deux pieds)")
    H3 = Cd["renfort"]["heb"]
    F.ligne("prof", "Profilé (liste)", "", H3["profil"]["nom"], "", "feuille Tableaux", "General", saisie=True)
    liste_profils(F, "prof")
    F.ligne("fy", "Limite d'élasticité", "fy", H3["profil"]["fy"], "MPa", "NF EN 1993-1-1, 3.2", "0", saisie=True)
    F.ligne("ph", "Poids propre du profilé", "", f"={tb(F['prof'], 'H')}*0.00981", "kN/m", "ArcelorMittal", "0.000")
    F.ligne("hE", "Moment à l'ELU", "MEd", f"={F['gG']}*{F['ph']}*{F['L']}^2/8+{F['gQ']}*{F['Qp']}*{F['a1']}", "kN·m", "", "0.0")
    F.ligne("hVE", "Effort tranchant à l'ELU", "VEd", f"={F['gG']}*{F['ph']}*{F['L']}/2+{F['gQ']}*{F['Qp']}", "kN", "", "0.0")
    F.ligne("hM", "Flexion du profilé", "taux", f"={F['hE']}/({tb(F['prof'], 'G')}*1E-6*{F['fy']}*1000)", "", "NF EN 1993-1-1, 6.2.5 ; à garder ≤ 1", "0.00", resultat=True)
    F.ligne("hV", "Effort tranchant du profilé", "taux", f"={F['hVE']}/({tb(F['prof'], 'L')}*1E-4*{F['fy']}*1000/SQRT(3))", "", "NF EN 1993-1-1, 6.2.6 ; à garder ≤ 1", "0.00", resultat=True)
    F.ligne("hw", "Flèche en service", "w", f"=({F['Qp']}*{F['a1']}*(3*{F['L']}^2-4*{F['a1']}^2)/24+5*{F['ph']}*{F['L']}^4/384)/(210000*1000*{tb(F['prof'], 'K')}*1E-8)*1000", "mm", "module 210 000 MPa", "0.00")
    F.ligne("hf_", "Flèche du profilé (L/500)", "taux", f"={F['hw']}/(2*{F['L']})", "", "à garder ≤ 1 ; voir aussi le jeu sous le profilé", "0.00", resultat=True)
    return F, Cd


# ==============================================================================================================
# Étais, murs, poteaux : descente de charges (mezzanine.py, etais.py, etats_ac.py, poteaux.py)
# ==============================================================================================================
def lire(nom):
    return json.loads((RACINE / "guides_calcul" / "donnees" / nom).read_text(encoding="utf-8"))


def X(feuille, cle):
    """Adresse d'une grandeur d'une autre feuille."""
    return f"{feuille}!{REFS[feuille][cle]}"


def entete(ws, l, textes, c0=1):
    for j, t in enumerate(textes, start=c0):
        c = ws.cell(l, j, t)
        c.font, c.fill = Font(name=POLICE, bold=True, size=9), FOND_TITRE
        c.alignment = Alignment(wrap_text=True, vertical="center")


def case(ws, l, col, v, fmt="0.00", saisie=False, resultat=False):
    c = ws.cell(l, col, v)
    c.font = Font(name=POLICE, size=9, color=BLEU if saisie else NOIR, bold=resultat)
    c.number_format = fmt
    if saisie or resultat:
        c.fill = FOND_SAISIE if saisie else FOND_RESULTAT
    return f"${get_column_letter(col)}${l}"


def rouge_si_depasse(ws, plage):
    from openpyxl.formatting.rule import CellIsRule
    ws.conditional_formatting.add(plage, CellIsRule(operator="greaterThan", formula=["1"], font=Font(color="C00000", bold=True)))


def souplesse(cote, k="1"):
    """Tassement (m/kN) d'un massif carré sur limon puis marne ; couches de la feuille Dallage (2 : limon, substratum)."""
    D_ = f"({cote}*SQRT(4/PI()))"
    I_ = interp_I(f"({X('Dallage', 'e1')}/{D_})")
    return f"(1-{X('Dallage', 'nu')}^2)*{D_}/{cote}^2*((1-({I_}))/({X('Dallage', 'E1')}*1000*{k})+({I_})/({X('Dallage', 'Esub')}*1000))"


def interp_T(t, col):
    """Coefficients ky (col O) et kE (col P) de l'EN 1993-1-2, tableau 3.1, interpolés."""
    T, V = "Tableaux!$N$3:$N$14", f"Tableaux!${col}$3:${col}$14"
    i = f"MATCH({t},{T},1)"
    return f"(INDEX({V},{i})+({t}-INDEX({T},{i}))*(INDEX({V},{i}+1)-INDEX({V},{i}))/(INDEX({T},{i}+1)-INDEX({T},{i})))"


def profils(wb):
    """Tableaux : profilés HE (ArcelorMittal), coefficients de l'acier chaud, moments autour d'une charge (DTU, C.4.1.4)."""
    import etais as ET
    J = lire("profils.json")
    ws = wb["Tableaux"]
    for col, w in zip("CDEFGHIJKLMNOPQRST", (3, 12, 9, 9, 11, 9, 11, 12, 10, 9, 3, 10, 9, 9, 3, 10, 9, 9)):
        ws.column_dimensions[col].width = w
    ws.cell(1, 4, f"Profilés HE ({J['source']} ; iz recalculé)").font = Font(name=POLICE, bold=True)
    entete(ws, 2, ["profilé", "A (cm²)", "iz (cm)", "Wpl,y (cm³)", "kg/m", "Ap/V (1/m)", "caisson (1/m)", "Iy (cm⁴)", "Avz (cm²)"], 4)
    for i, p in enumerate(J["profils"], start=3):
        for j, k in enumerate(("nom", "A", "iz", "Wply", "masse", "contour", "caisson", "Iy", "Avz"), start=4):
            case(ws, i, j, p[k], "General", saisie=True)
    ws.cell(1, 14, "Acier chaud : EN 1993-1-2, tableau 3.1").font = Font(name=POLICE, bold=True)
    entete(ws, 2, ["T (°C)", "ky", "kE"], 14)
    for i, ligne in enumerate(zip(ET.T_, ET.KY, ET.KE), start=3):
        for j, v in enumerate(ligne, start=14):
            case(ws, i, j, v, "General", saisie=True)
    ws.cell(1, 18, "Moments à la distance x d'une charge : DTU 13.3, C.4.1.4").font = Font(name=POLICE, bold=True)
    entete(ws, 2, ["x / Deq", "Mt / (Q/8)", "Mr / (Q/8)"], 18)
    for i, ligne in enumerate(zip(C.TABLE_M_X, C.TABLE_MT, C.TABLE_MR), start=3):
        for j, v in enumerate(ligne, start=18):
            case(ws, i, j, v, "General", saisie=True)
    assert len(J["profils"]) == 39 and len(ET.T_) == 12 and len(C.TABLE_M_X) == 14


def liste_profils(F, cle):
    """Liste déroulante des profilés, sur la case « Votre cas »."""
    from openpyxl.worksheet.datavalidation import DataValidation
    dv = DataValidation(type="list", formula1="=Tableaux!$D$3:$D$41", allow_blank=True)
    F.ws.add_data_validation(dv)
    dv.add("E" + F[cle].split("$")[2])


def tb(nom, col):
    """Propriété d'un profilé, lue dans la feuille Tableaux."""
    return f"INDEX(Tableaux!${col}$3:${col}$41,MATCH({nom},Tableaux!$D$3:$D$41,0))"


N_X = 144          # pas du tableau des courbes


def etais(wb):
    from openpyxl.chart import Reference, ScatterChart, Series
    MZ, J = lire("mezzanine.json"), lire("fil_rouge.json")
    Et, Mq, St = MZ["etai"], J["machine"], J["stockage"]
    d = lambda k: X("Dalle_poutres", k)
    F = Feuille(wb, "Etais", "Deux étais sous la poutre de la mezzanine — îlot à cheval sur la poutre")
    F.ws.column_dimensions["A"].width = 60
    G = wb.create_sheet("Etais_courbes")
    G.sheet_view.showGridLines = False
    L, e = d("Lp"), d("e")
    F.section("Données (poutre, béton et aciers : feuille Dalle_poutres ; sol : feuille Dallage, couche 2 et substratum)")
    F.ligne("ec", "Entraxe des deux étais", "", Et["ecart"], "m", "passage d'engins : 2,00 à 2,50 m", "0.00", saisie=True)
    F.ligne("gar", "Demi-largeur de l'arceau de protection", "", Et["garde"], "m", "hypothèse du guide", "0.00", saisie=True)
    F.ligne("h", "Hauteur libre sous la poutre", "h", Et["hea"]["L"], "m", "maquette de l'atelier", "0.00", saisie=True)
    F.ligne("nom", "Profilé (liste)", "", Et["hea"]["nom"], "", "feuille Tableaux ; acier S235", "General", saisie=True)
    liste_profils(F, "nom")
    F.ligne("fy", "Limite d'élasticité du profilé", "fy", 235.0, "MPa", "NF EN 1993-1-1, 3.2", "0", saisie=True)
    F.ligne("cm", "Côté du massif carré sous chaque étai", "", Et["cote"], "m", "projet", "0.00", saisie=True)
    F.ligne("R0", "Effort de vérin sous chaque étai", "R0", Et["R0"], "kN", "projet ; à garder dans la fenêtre ci-dessous", "0", saisie=True)
    F.ligne("cv", "Dispersion de l'effort de vérin", "", Et["coef"], "", "hypothèse du guide", "0.00", saisie=True)
    F.ligne("qs", "Îlot : charge", "q", St["q"], "kN/m²", "projet", "0.00", saisie=True)
    F.ligne("lx", "Îlot : largeur en travers de la poutre", "lx", St["ilot"][0], "m", "projet", "0.00", saisie=True)
    F.ligne("ly", "Îlot : longueur le long de la poutre, centrée", "ly", St["ilot"][1], "m", "projet", "0.00", saisie=True)
    F.ligne("psi1", "Part du stockage en situation accidentelle", "ψ1", Et["feu"]["psi1"], "", "EN 1990, tableau A1.1, catégorie E", "0.0", saisie=True)
    F.section("Souplesses")
    F.ligne("x1", "Distance d'un étai à l'appui le plus proche", "x1", f"=({L}-{F['ec']})/2", "m", "", "0.000")
    F.ligne("pas", "Passage libre entre les arceaux", "", f"={F['ec']}-2*{F['gar']}", "m", "à comparer à l'engin", "0.00", resultat=True)
    F.ligne("EI", "Poutre : raideur fissurée, module instantané", "EI", f"=22000*(({d('fck')}+8)/10)^0.3*1000*{d('I2')}*1E-8", "kN·m²", "", "0")
    F.ligne("f2", "Poutre : flèche au droit d'un étai, 1 kN sous chacun", "f", f"={F['x1']}^2*(3*{L}-4*{F['x1']})/(6*{F['EI']})", "m/kN", f("eq-db-etai"), "0.00E+00")
    F.ligne("Aet", "Étai : section", "A", f"=INDEX(Tableaux!$E$3:$E$41,MATCH({F['nom']},Tableaux!$D$3:$D$41,0))*1E-4", "m²", "feuille Tableaux", "0.00000")
    F.ligne("se", "Étai : raccourcissement sous 1 kN", "", f"={F['h']}/(210000*1000*{F['Aet']})", "m/kN", "", "0.00E+00")
    nu, El, Em, zl = f"{X('Dallage', 'nu')}", f"({X('Dallage', 'E1')}*1000)", f"({X('Dallage', 'Esub')}*1000)", X("Dallage", "e1")

    def bous(E_, z):
        return f"(1+{nu})/(2*PI()*{E_})*({z}^2/SQRT({F['ec']}^2+{z}^2)^3+2*(1-{nu})/SQRT({F['ec']}^2+{z}^2))"
    for k, lab, val in (("1", "limon mesuré", "1"), ("m", "limon deux fois plus mou", "0.5")):
        F.ligne("sm" + k, f"Massif : tassement sous 1 kN, {lab}", "s", f"={souplesse(F['cm'], val)}", "m/kN", f("eq-db-massif"), "0.00E+00")
        F.ligne("sv" + k, f"Effet de l'autre massif, {lab}", "", f"={bous(f'({El}*{val})', '0')}-{bous(f'({El}*{val})', zl)}+{bous(Em, zl)}", "m/kN", "Boussinesq, par couches", "0.00E+00")
        F.ligne("s" + k, f"Appui complet, {lab}", "s", f"={F['sm' + k]}+{F['sv' + k]}+{F['se']}", "m/kN", "massif + voisin + étai", "0.00E+00")
    F.ligne("part", "Part de l'îlot portée par la poutre centrale", "", f"=1-{F['lx']}/(4*{e})", "", "le reste va aux deux poutres voisines", "0.000")
    F.ligne("a0", "Distance de l'îlot à l'appui de la poutre", "a0", f"=({L}-{F['ly']})/2", "m", "", "0.000")

    # ---- tableau des situations
    G.cell(1, 1, "Situations de la poutre et courbes (moments, tranchants, déformée)").font = Font(name=POLICE, bold=True, size=13)
    G.column_dimensions["A"].width = 44
    for j in range(2, 40):
        G.column_dimensions[get_column_letter(j)].width = 11
    entete(G, 3, ["Situation", "γG", "coefficient sur Q", "îlot (1/0)", "stockage (1/0)", "étais (1/0)", "vérin (kN)", "appui s (m/kN)", "g (kN/m)", "stockage w (kN/m)",
                  "surcharge îlot p (kN/m)", "flèche libre au droit d'un étai (m)", "effort par étai R (kN)", "appui de poutre Va (kN)", "tranchant à gauche de l'étai (kN)",
                  "tranchant à droite (kN)", "M mi-portée", "M sur étai", "M max", "M min entre appuis", "taux flexion", "taux tranchant"])
    G.row_dimensions[3].height = 52
    gG, gQ, psi2 = d("gG"), d("gQ"), d("psi")
    R0, cv, s1, smou = F["R0"], F["cv"], F["s1"], F["sm"]
    cas = [("present", "État présent, ELU", gG, gQ, 0, 1, 0, "0", s1), ("projete", "État projeté sans étai, ELU", gG, gQ, 1, 1, 0, "0", s1),
           ("retenu", "Renforcé, ELU, vérin faible", gG, gQ, 1, 1, 1, f"{R0}/{cv}", s1), ("mou", "Renforcé, ELU, limon deux fois plus mou", gG, gQ, 1, 1, 1, f"{R0}/{cv}", smou),
           ("fort", "Renforcé, ELU, vérin fort", gG, gQ, 1, 1, 1, f"{R0}*{cv}", s1), ("vide", "Plancher vide, vérin fort", "1", "0", 0, 0, 1, f"{R0}*{cv}", s1),
           ("serv", "Renforcé, service", "1", "1", 1, 1, 1, R0, s1), ("acc", "Accident : avant la perte (G + ψ1 Q)", "1", F["psi1"], 1, 1, 1, R0, s1),
           ("feu", "Feu (G + ψ1 Q), vérin fort", "1", F["psi1"], 1, 1, 1, f"{R0}*{cv}", s1),
           ("qpr", "Présent, longue durée (déformée)", "1", psi2, 0, 1, 0, "0", s1), ("qpj", "Projeté, longue durée (déformée)", "1", psi2, 1, 1, 0, "0", s1),
           ("qre", "Renforcé, longue durée (déformée)", "1", psi2, 1, 1, 1, R0, s1)]
    E_ = lambda k: "Etais!" + F[k]
    ext = lambda x: x if "!" in x or not x.startswith("$") else "Etais!" + x
    lig = {c[0]: 4 + i for i, c in enumerate(cas)}
    l_x = 4 + len(cas) + 3                              # première ligne du tableau des courbes
    fin = l_x + N_X
    colM = {c[0]: 2 + i for i, c in enumerate(cas)}
    T = {}
    for k, nom, a, b_, il, stk, et_, r0, s_ in cas:
        l = lig[k]
        G.cell(l, 1, nom).font = Font(name=POLICE, size=9)
        case(G, l, 2, f"={ext(a)}")
        case(G, l, 3, f"={ext(b_)}")
        for c_, v in ((4, il), (5, stk), (6, et_)):
            case(G, l, c_, v, "0")
        r0x = r0.replace("$C$", "Etais!$C$")
        case(G, l, 7, f"={r0x}", "0.0")
        case(G, l, 8, f"={ext(s_)}", "0.00E+00")
        case(G, l, 9, f"=B{l}*{d('gp')}")
        case(G, l, 10, f"=C{l}*E{l}*{d('qp')}*{e}")
        case(G, l, 11, f"=C{l}*D{l}*({E_('qs')}-{d('qp')})*{E_('lx')}*{E_('part')}")
        x1, a0, ly = E_("x1"), E_("a0"), E_("ly")
        case(G, l, 12, f"=(J{l}*{x1}*({L}^3-2*{L}*{x1}^2+{x1}^3)/24+K{l}*(({ly}*{L}^2/16-{ly}^3/48)*{x1}-{ly}*{x1}^3/12+MAX(0,{x1}-{a0})^4/24))/{E_('EI')}", "0.00000")
        T[k, "R"] = case(G, l, 13, f"=F{l}*(G{l}+L{l}/({E_('f2')}+H{l}))", "0.0")
        T[k, "Va"] = case(G, l, 14, f"=(I{l}+J{l})*{L}/2+K{l}*{ly}/2-M{l}", "0.0")
        case(G, l, 15, f"=N{l}-(I{l}+J{l})*{x1}-K{l}*MAX(0,{x1}-{a0})", "0.0")
        T[k, "Vd"] = case(G, l, 16, f"=F{l}*(O{l}+M{l})", "0.0")
        cM = get_column_letter(colM[k])
        mid = l_x + N_X // 2
        case(G, l, 17, f"={cM}{mid}", "0.0")
        T[k, "Ma"] = case(G, l, 18, f"=(I{l}+J{l})*{x1}*({L}-{x1})/2+K{l}*({ly}/2*{x1}-MAX(0,{x1}-{a0})^2/2)-M{l}*{x1}", "0.0")
        T[k, "Mx"] = case(G, l, 19, f"=MAX({cM}{l_x}:{cM}{fin},R{l})", "0.0")
        T[k, "Mn"] = case(G, l, 20, f"=MIN({cM}{l_x + 1}:{cM}{fin - 1},R{l})", "0.0")
        T[k, "t"] = case(G, l, 21, f"=S{l}/{d('MRd_p')}", TAUX, resultat=True)
        T[k, "tV"] = case(G, l, 22, f"=MAX(N{l},ABS(O{l}),P{l})/{d('VRdp')}", TAUX, resultat=True)
        c_ = G.cell(l, 23, f'=IF(MAX(U{l}:V{l})<=1,"","La poutre ne tient pas dans cette situation : "&IF(U{l}>1,"flexion",IF(V{l}>1,"effort tranchant",""))&IF(D{l}*(1-F{l})=1,". C\'est le cas sans étai : d\'où le renfort.",". Voir les conseils de la feuille Etais."))')
        c_.font = Font(name=POLICE, size=9, italic=True, color=GRIS)
    rouge_si_depasse(G, f"U4:V{3 + len(cas)}")
    # ---- tableau des courbes
    n = len(cas)
    c_ap, c_dy = 2 + n, 3 + n                            # accident : après, brutal
    etats = (("present", "qpr", "présent"), ("projete", "qpj", "projeté"), ("retenu", "qre", "renforcé"))
    c_V = {k: 4 + n + i for i, (k, _, _) in enumerate(etats)}
    c_K = {k: 7 + n + 4 * i for i, (k, _, _) in enumerate(etats)}      # courbure, deux sommes, flèche
    entete(G, l_x - 1, ["x (m)"] + ["M " + c[1] for c in cas] + ["M accident, après", "M accident, brutal"] + ["V " + z for _, _, z in etats]
           + [t for _, _, z in etats for t in ("courbure " + z, "somme gauche", "somme droite", "flèche " + z + " (mm)")])
    G.row_dimensions[l_x - 1].height = 64
    G.cell(l_x - 2, 1, "Moments en kN·m, tranchants en kN ; pas = portée / 144").font = Font(name=POLICE, size=9, color=GRIS)
    x1, a0, ly = E_("x1"), E_("a0"), E_("ly")
    mb = lambda x, a: f"IF({x}<={a},{x}*({L}-{a}),{a}*({L}-{x}))/{L}"
    # section de la poutre, longue durée : feuille Dalle_poutres
    Ia, Ib, Mc, nl = d("Iap"), d("Ibp"), d("mcp"), d("np")
    dx = f"({L}/{N_X})"
    for i in range(N_X + 1):
        l = l_x + i
        case(G, l, 1, f"={L}*{i}/{N_X}", "0.00")
        x = f"$A{l}"
        for k, *_ in cas:
            r = lig[k]
            case(G, l, colM[k], f"=($I${r}+$J${r})*{x}*({L}-{x})/2+$K${r}*({ly}/2*{x}-MAX(0,{x}-{a0})^2/2+MAX(0,{x}-{a0}-{ly})^2/2)-$M${r}*({mb(x, x1)}+{mb(x, f'({L}-{x1})')})", "0.0")
    F.section("Perte accidentelle d'un étai")
    r = lig["acc"]
    F.ligne("f11", "Poutre : flèche sous 1 kN, au droit de l'étai restant", "f11", f"={F['x1']}^2*({L}-{F['x1']})^2/(3*{F['EI']}*{L})", "m/kN", "", "0.00E+00")
    F.ligne("f12", "Poutre : flèche au droit de l'étai perdu", "f12", f"={F['f2']}-{F['f11']}", "m/kN", "", "0.00E+00")
    F.ligne("Rr", "Effort dans l'étai restant", "R", f"={F['R0']}+Etais_courbes!$L${r}/({F['f11']}+{F['sm1']}+{F['se']})+{F['R0']}*{F['f12']}/({F['f11']}+{F['sm1']}+{F['se']})", "kN",
            "part de vérin perdue comprise", "0.0", resultat=True)
    F.ligne("Rd", "Effort dans l'étai restant, perte brutale", "R", f"=2*{F['Rr']}-Etais_courbes!{T['acc', 'R']}", "kN", "écart compté deux fois", "0.0")
    F.ligne("Fa", "Poutre : effort des aciers, situation accidentelle", "F", f"={d('As_p')}*1E-4*{d('fyk')}*1000", "kN", "γs = 1,0 (EC2, tableau 2.1N)", "0.0")
    F.ligne("MRa", "Poutre : moment résistant accidentel", "MRd", f"={F['Fa']}*({d('d_p')}-0.4*{F['Fa']}/(0.8*{d('beff')}*{d('fck')}/1.2*1000))", "kN·m", "γc = 1,2 ; axe neutre dans la table", "0.0")
    cA, cB, cC = (get_column_letter(c) for c in (c_ap, c_dy, colM["acc"]))
    for i in range(N_X + 1):
        l = l_x + i
        x = f"$A{l}"
        case(G, l, c_ap, f"=($I${r}+$J${r})*{x}*({L}-{x})/2+$K${r}*({ly}/2*{x}-MAX(0,{x}-{a0})^2/2+MAX(0,{x}-{a0}-{ly})^2/2)-{E_('Rr')}*{mb(x, x1)}", "0.0")
        case(G, l, c_dy, f"=2*{cA}{l}-{cC}{l}", "0.0")
        for k, q_, _ in etats:
            cM, cq = get_column_letter(colM[k]), get_column_letter(colM[q_])
            if i < N_X:
                case(G, l, c_V[k], f"=({cM}{l + 1}-{cM}{l})/{dx}", "0.0")
            else:
                case(G, l, c_V[k], f"={get_column_letter(c_V[k])}{l - 1}", "0.0")
            k0 = c_K[k]
            kc, g_, dr = (get_column_letter(k0 + j) for j in range(3))
            z_ = f"IF({cq}{l}>{Mc},1-0.5*({Mc}/{cq}{l})^2,0)"
            case(G, l, k0, f"={cq}{l}*(({z_})/{Ib}+(1-({z_}))/{Ia})*1E8/(200000/{nl}*1000)+({z_})*{d('kbp')}+(1-({z_}))*{d('kap')}", "0.00000")
            case(G, l, k0 + 1, 0 if i == 0 else f"={g_}{l - 1}+{kc}{l}*$A{l}*{dx}", "0.00000")
            case(G, l, k0 + 2, 0 if i == N_X else f"={dr}{l + 1}+{kc}{l + 1}*({L}-$A{l + 1})*{dx}", "0.00000")
            case(G, l, k0 + 3, f"=(({L}-$A{l})/{L}*{g_}{l}+$A{l}/{L}*{dr}{l})*1000", "0.00")
    F.ligne("tas", "Poutre, charge reprise en douceur", "taux", f"=MAX(Etais_courbes!${cA}${l_x}:${cA}${fin})/{F['MRa']}", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("tab", "Poutre, perte brutale", "taux", f"=MAX(Etais_courbes!${cB}${l_x}:${cB}${fin})/{F['MRa']}", "", "à garder ≤ 1", "0.00", resultat=True)
    # ---- section
    F.section("Section de l'étai : flambement et choc de chariot (NF EN 1993-1-1, 6.3.1 ; EN 1991-1-7, 4.4)")
    tb = lambda c: f"INDEX(Tableaux!${c}$3:${c}$41,MATCH({F['nom']},Tableaux!$D$3:$D$41,0))"          # noqa: E731
    F.ligne("lam", "Élancement réduit, axe faible, articulé", "λ", f"={F['h']}/({tb('F')}/100)/(PI()*SQRT(210000/{F['fy']}))", "", "6.3.1.3", "0.000")
    F.ligne("Ph", "Coefficient intermédiaire, courbe c", "Φ", f"=0.5*(1+0.49*({F['lam']}-0.2)+{F['lam']}^2)", "", "6.3.1.2", "0.000")
    F.ligne("chi", "Coefficient de réduction", "χ", f"=MIN(1,1/({F['Ph']}+SQRT({F['Ph']}^2-{F['lam']}^2)))", "", "6.3.1.2", "0.000")
    F.ligne("Nb", "Résistance au flambement", "Nb,Rd", f"={F['chi']}*{F['Aet']}*{F['fy']}*1000", "kN", "γM1 = 1,0", "0")
    F.ligne("tN", "Flambement, usage normal (vérin fort)", "taux", f"=Etais_courbes!{T['fort', 'R']}/{F['Nb']}", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("tNa", "Flambement, l'autre étai arraché", "taux", f"={F['Rd']}/{F['Nb']}", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("W", "Chariot : poids chargé", "W", Et["choc"]["W"], "kN", "EN 1991-1-1, tableau 6.5, classe FL 1 ; à remplacer par le vôtre", "0", saisie=True)
    F.ligne("tch", "Choc direct : moment / moment plastique, axe fort", "taux", f"=5*{F['W']}*0.75*({F['h']}-0.75)/{F['h']}/({tb('G')}*1E-6*{F['fy']}*1000)", "",
            "5 W à 0,75 m ; au-dessus de 1 : protéger l'étai", "0.00", resultat=True)
    # ---- feu
    F.section("Feu : étai exposé à la courbe ISO (EN 1993-1-2 ; feuille Feu)")
    F.ligne("dur", "Durée visée (120 au plus)", "", Et["feu"]["duree"], "min", "hypothèse du guide : à lire dans la réglementation du bâtiment", "0", saisie=True)
    F.ligne("lp", "Protection : conductivité", "λp", Et["feu"]["lambda_p"], "W/m·K", "hypothèse : à lire dans le procès-verbal du produit", "0.00", saisie=True)
    F.ligne("dp", "Protection en caisson : épaisseur", "dp", 6.0, "mm", "à lire dans le procès-verbal du produit", "0.0", saisie=True)
    F.ligne("Nf", "Effort dans l'étai pendant le feu", "N", f"=Etais_courbes!{T['feu', 'R']}", "kN", "", "0.0")
    H = wb.create_sheet("Feu")
    H.sheet_view.showGridLines = False
    H.cell(1, 1, "Échauffement de l'étai sous la courbe ISO, pas de 5 s (EN 1993-1-2, 4.2.5.1, 4.2.5.2 et 4.2.3.2)").font = Font(name=POLICE, bold=True, size=13)
    entete(H, 3, ["temps (min)", "gaz au milieu du pas (°C)", "acier nu (°C)", "ky", "kE", "élancement", "résistance, nu (kN)", "acier protégé (°C)", "ky", "kE", "élancement", "résistance, protégé (kN)"])
    H.row_dimensions[3].height = 40
    for j in range(1, 13):
        H.column_dimensions[get_column_letter(j)].width = 14
    H.freeze_panes = "A4"
    amv, cai = tb("I").replace(F["nom"], E_("nom")), tb("J").replace(F["nom"], E_("nom"))
    H["N3"], H["N4"], H["N5"], H["N6"] = "Am/V", "caisson", "effet d'ombre", "λp/dp"
    H["O3"], H["O4"], H["O5"], H["O6"] = "=" + amv, "=" + cai, "=0.9*O4/O3", f"={E_('lp')}/({E_('dp')}/1000)"
    ca = lambda t: (f"IF({t}<600,425+0.773*{t}-0.00169*{t}^2+0.00000222*{t}^3,IF({t}<735,666+13002/(738-{t}),IF({t}<900,545+17820/({t}-731),650)))")
    n_f = 1440
    for i in range(n_f + 1):
        l = 4 + i
        case(H, l, 1, f"={i}*5/60", "0.0")
        case(H, l, 2, f"=20+345*LOG10(8*(A{l}+2.5/60)+1)", "0")
        if i == 0:
            case(H, l, 3, 20, "0")
            case(H, l, 8, 20, "0")
        else:
            p = l - 1
            case(H, l, 3, f"=C{p}+$O$5*$O$3*(25*(B{p}-C{p})+0.7*5.67E-8*((B{p}+273)^4-(C{p}+273)^4))*5/(({ca(f'C{p}')})*7850)", "0")
            case(H, l, 8, f"=H{p}+$O$4*$O$6*(B{p}-H{p})*5/(({ca(f'H{p}')})*7850)", "0")
        for t, j in (("C", 4), ("H", 9)):
            a, b_, c_ = (get_column_letter(j + q) for q in range(3))
            case(H, l, j, "=" + interp_T(f"{t}{l}", "O"), "0.000")
            case(H, l, j + 1, "=" + interp_T(f"{t}{l}", "P"), "0.000")
            case(H, l, j + 2, f"={E_('lam')}*SQRT({a}{l}/{b_}{l})", "0.000")
            q = f"(0.5*(1+0.65*SQRT(235/{E_('fy')})*{c_}{l}+{c_}{l}^2))"
            case(H, l, j + 3, f"={E_('Aet')}*{a}{l}*{E_('fy')}*1000/({q}+SQRT({q}^2-{c_}{l}^2))", "0")
    F.ligne("tnu", "Acier nu : durée avant flambement", "t", f"=COUNTIF(Feu!$G$4:$G${4 + n_f},\">\"&{F['Nf']})*5/60", "min", "résistance à chaud > effort", "0", resultat=True)
    lf = f"(ROUND({F['dur']}*12,0)+1)"
    F.ligne("Tp", "Acier protégé : température à la durée visée", "θa", f"=INDEX(Feu!$H$4:$H${4 + n_f},{lf})", "°C", "chaleur stockée par la protection négligée", "0")
    F.ligne("tf", "Acier protégé : flambement à la durée visée", "taux", f"={F['Nf']}/INDEX(Feu!$L$4:$L${4 + n_f},{lf})", "", "à garder ≤ 1", "0.00", resultat=True)
    # ---- résultats
    F.section("Résultats (détail : feuille Etais_courbes)")
    F.ligne("Rmin", "Vérin au plus : le dessus de la poutre ne se tend jamais", "R0,max", f"={d('gp')}*({L}-{F['x1']})/2/{F['cv']}", "kN", "plancher vide, vérin fort", "0.0", resultat=True)
    for k, nom in (("retenu", "Poutre renforcée"), ("mou", "Poutre renforcée, limon deux fois plus mou")):
        F.ligne("t_" + k, f"{nom} : flexion", "taux", f"=Etais_courbes!{T[k, 't']}", "", "à garder ≤ 1", "0.00", resultat=True)
        F.ligne("v_" + k, f"{nom} : effort tranchant", "taux", f"=Etais_courbes!{T[k, 'tV']}", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("Mvid", "Moment le plus faible sur un étai, plancher vide", "M", f"=Etais_courbes!{T['vide', 'Ma']}", "kN·m", "à garder ≥ 0", "0.0", resultat=True)
    F.verdict(F.l - 1, f"C{F.l - 1}>=0", "Plancher vide, les vérins soulèvent la poutre : son dessus, peu armé, se tend et peut fissurer. Baisser l'effort de vérin.", "à garder ≥ 0")
    F.ligne("Nk", "Effort dans un étai, en service", "Nk", f"=Etais_courbes!{T['serv', 'R']}", "kN", "", "0.0")
    F.ligne("ts", "Descente de la tête d'un étai, en service", "w", f"={F['Nk']}*{F['s1']}*1000", "mm", "tassement et raccourcissement de l'étai ; portance : feuille Portance", "0.0")
    wcol = {k: get_column_letter(c_K[k] + 3) for k in c_K}
    for k, _, z in etats:
        F.ligne("w_" + k, f"Flèche totale à mi-portée, état {z}", "w", f"=Etais_courbes!${wcol[k]}${l_x + N_X // 2}", "mm", "longue durée ; limite L/250", "0.0")
    for a_, b_ in ((F["tas"], F["tab"]), (F["tN"], F["tNa"]), (F["tch"], F["tch"]), (F["tf"], F["tf"]), (F["t_retenu"], F["v_mou"])):
        rouge_si_depasse(F.ws, f"{a_}:{b_}".replace("$", ""))
    for k in ("R", "Va", "Mx", "tV", "t", "Vd", "Ma"):
        for c in cas:
            REFS.setdefault("Etais_courbes", {})[f"{c[0]}_{k}"] = T[c[0], k]
    # ---- graphiques : toujours moments, tranchants et déformée
    cg = get_column_letter(24)
    for i, (titre, cols, inv) in enumerate((("Moments, ELU (kN·m)", [colM[k] for k, _, _ in etats], True), ("Tranchants, ELU (kN)", [c_V[k] for k, _, _ in etats], False),
                                            ("Déformée, charges de longue durée (mm)", [c_K[k] + 3 for k, _, _ in etats], True))):
        ch = ScatterChart()
        ch.style, ch.height, ch.width, ch.title = 13, 7.0, 17, titre
        ch.x_axis.delete = ch.y_axis.delete = False
        ch.x_axis.number_format, ch.y_axis.number_format = "0.0", "0"
        ch.x_axis.scaling.min = 0
        ch.x_axis.tickLblPos = "low" if not inv else "high"
        ch.x_axis.majorGridlines = None
        ch.legend.position = "b"
        if inv:
            ch.y_axis.scaling.orientation = "maxMin"
        for c_, (_, _, z), coul in zip(cols, etats, ("00B894", "F47230", "257DE0")):
            s_ = Series(Reference(G, min_col=c_, min_row=l_x, max_row=fin), Reference(G, min_col=1, min_row=l_x, max_row=fin), title="état " + z)
            s_.marker.symbol, s_.smooth = "none", False
            s_.graphicalProperties.line.solidFill, s_.graphicalProperties.line.width = coul, 19000
            ch.series.append(s_)
        F.ws.add_chart(ch, f"I{3 + 16 * i}")
    G.freeze_panes = "B4"
    return F, Et


def murs(wb):
    Ec = lire("etats_ac.json")["C"]
    hy, J = Ec["mur"]["hyp"], lire("fil_rouge.json")
    H3, Mq = J["C"]["renfort"]["heb"]["profil"], J["machine"]
    p = lambda k: X("Poutrelles", k)
    F = Feuille(wb, "Murs", "Murs porteurs du plancher à poutrelles — présent, puis presse sur deux profilés de mur à mur")
    F.section("Données (plancher : feuille Poutrelles ; sol : feuille Dallage, couche 2 et substratum)")
    F.ligne("t", "Épaisseur du mur", "t", hy["t"], "m", "maquette", "0.00", saisie=True)
    F.ligne("h", "Hauteur libre sous le plancher", "h", hy["h"], "m", "maquette", "0.00", saisie=True)
    F.ligne("hh", "Hauteur de mur au-dessus du plancher", "", hy["h_haut"], "m", "hypothèse fictive", "0.00", saisie=True)
    F.ligne("pm", "Poids du mur", "", hy["poids"], "kN/m²", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("toit", "Toiture, charge permanente", "", hy["toit"], "kN/m²", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("nei", "Neige", "", hy["neige"], "kN/m²", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("q", "Charge d'exploitation du plancher", "q", Ec["q"], "kN/m²", "bureaux", "0.0", saisie=True)
    F.ligne("fb", "Résistance des blocs", "fb", hy["fb"], "MPa", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("fm", "Résistance du mortier", "fm", hy["fm"], "MPa", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("K", "Coefficient de la maçonnerie", "K", hy["K"], "", "EN 1996-1-1, tableau 3.3 : béton, groupe 3", "0.00", saisie=True)
    F.ligne("gM", "Coefficient partiel", "γM", hy["gM"], "", "EN 1996-1-1, 2.4.3, valeur recommandée ; annexe nationale à consulter", "0.0", saisie=True)
    F.ligne("ap", "Longueur d'appui du plancher sur le mur", "", hy["appui"], "m", "hypothèse fictive", "0.00", saisie=True)
    F.ligne("bs", "Largeur de la semelle filante", "", hy["semelle"], "m", "hypothèse fictive", "0.00", saisie=True)
    F.ligne("ps", "Poids de la semelle", "", hy["p_sem"], "kN/m", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("Q", "Presse : charge d'un pied", "Q", Mq["Q"], "kN", "projet ; deux pieds par profilé", "0.0", saisie=True)
    F.ligne("esp", "Entraxe des deux profilés", "", Mq["entraxe_long"], "m", "projet", "0.00", saisie=True)
    F.ligne("prof", "Profilé (liste)", "", H3["nom"], "", "feuille Tableaux", "General", saisie=True)
    liste_profils(F, "prof")
    F.ligne("mas", "Masse du profilé", "", f"={tb(F['prof'], 'H')}", "kg/m", "ArcelorMittal, feuille Tableaux", "0.0")
    F.ligne("ca", "Cale : longueur le long du mur", "", Ec["mur"]["local"]["cale"][0], "m", "projet", "0.00", saisie=True)
    F.ligne("cb", "Cale : largeur", "", Ec["mur"]["local"]["cale"][1], "m", "projet", "0.00", saisie=True)
    F.ligne("so", "Longueur du sommier", "", Ec["mur"]["local"]["sommier"]["L"], "m", "projet", "0.00", saisie=True)
    gG, gQ, L, g = p("gG"), p("gQ"), p("L"), p("g")
    F.section("Résistance et excentricités")
    F.ligne("fd", "Résistance de calcul", "fd", f"={F['K']}*{F['fb']}^0.7*{F['fm']}^0.3/{F['gM']}", "MPa", f("eq-pp-mur"), "0.000", resultat=True)
    F.ligne("epl", "Excentricité de l'appui du plancher", "e", f"={F['t']}/2-{F['ap']}/3", "m", "réaction triangulaire", "0.000")
    F.ligne("ei", "Excentricité initiale", "e init", f"={F['h']}/450", "m", "5.5.1.1", "0.0000")
    F.ligne("el", "Élancement", "h/t", f"={F['h']}/{F['t']}", "", "au-delà de 15 : fluage à compter, non fait ici", "0.0")
    F.section("Réaction d'un profilé sur le mur")
    F.ligne("Rk", "En service", "Rk", f"=(2*{F['Q']}+{F['mas']}*0.00981*{L})/2", "kN", "", "0.0")
    F.ligne("Rd", "À l'ELU", "Rd", f"=({gQ}*2*{F['Q']}+{gG}*{F['mas']}*0.00981*{L})/2", "kN", "", "0.0")
    F.ligne("tl", "Écrasement sous la cale", "taux", f"={F['Rd']}/({F['ca']}*{F['cb']}*{F['fd']}*1000)", "", "6.1.3 (3) : pas de majoration, blocs creux", "0.00", resultat=True)
    F.ligne("tso", "Écrasement sous le sommier, contrainte moyenne", "taux", f"={F['Rd']}/({F['so']}*{F['t']}*{F['fd']}*1000)", "", "", "0.00", resultat=True)
    F.ligne("lg", "Largeur de mur chargée à mi-hauteur, par appui", "", f"={F['ca']}+{F['h']}/TAN(PI()/3)", "m", "6.1.3 : diffusion à 60°", "0.00")
    F.ligne("ad", "Charge ajoutée à mi-hauteur, ELU", "", f"=IF({F['lg']}<={F['esp']},{F['Rd']}/{F['lg']},2*{F['Rd']}/({F['esp']}+{F['lg']}))", "kN/m", "les deux zones se recouvrent si elles sont proches", "0.0")
    F.ligne("lp", "Longueur chargée au pied", "", f"={F['esp']}+{F['lg']}", "m", "sous la mi-hauteur, pas d'étalement compté", "0.00")
    F.ligne("apd", "Charge ajoutée au pied, service", "", f"=2*{F['Rk']}/{F['lp']}", "kN/m", "", "0.0")
    F.ligne("Gh", "Charge permanente au-dessus du plancher", "", f"={F['pm']}*{F['hh']}+{F['toit']}*{L}/2", "kN/m", "", "0.0")
    F.ligne("Nt", "Effort en tête, ELU", "N", f"={gG}*({F['Gh']}+{g}*{L}/2)+{gQ}*({F['q']}+{F['nei']})*{L}/2", "kN/m", "", "0.0")
    F.ligne("Mt", "Moment en tête, ELU", "M", f"=({gG}*{g}+{gQ}*{F['q']})*{L}/2*{F['epl']}", "kN·m/m", "", "0.00")
    F.ligne("ph", "Réduction en tête", "Φ", f"=1-2*MAX({F['Mt']}/{F['Nt']}+{F['ei']},0.05*{F['t']})/{F['t']}", "", "6.1.2.2, expression 6.4", "0.000")
    F.ligne("tt", "Mur en tête", "taux", f"={F['Nt']}/({F['ph']}*{F['t']}*{F['fd']}*1000)", "", f("eq-pp-mur"), "0.00", resultat=True)
    for k, nom, ad, apd in (("p", "Présent", "0", "0"), ("r", "Renforcé", F["ad"], F["apd"])):
        F.section(f"{nom} : mi-hauteur et sol")
        F.ligne("N" + k, "Effort à mi-hauteur, ELU", "N", f"={F['Nt']}+{gG}*{F['pm']}*{F['h']}/2+{ad}", "kN/m", "", "0.0")
        F.ligne("e" + k, "Excentricité à mi-hauteur", "emk", f"=MAX({F['Mt']}/2/{F['N' + k]}+{F['ei']},0.05*{F['t']})", "m", "6.1.2.2", "0.0000")
        F.ligne("f" + k, "Réduction par flambement", "Φ", f"=(1-2*{F['e' + k]}/{F['t']})*EXP(-1*((({F['el']}/SQRT(1000))-0.063)/(0.73-1.17*{F['e' + k]}/{F['t']}))^2/2)", "", "annexe G, E = 1000 fk", "0.000")
        F.ligne("t" + k + "m", "Mur à mi-hauteur", "taux", f"={F['N' + k]}/({F['f' + k]}*{F['t']}*{F['fd']}*1000)", "", "à garder ≤ 1", "0.00", resultat=True)
        F.ligne("P" + k, "Charge au pied, service", "", f"={F['Gh']}+({g}+{F['q']}+{F['nei']})*{L}/2+{F['pm']}*{F['h']}+{apd}", "kN/m", "", "0.0", resultat=True)
        F.ligne("p" + k, "Pression sous la semelle", "p", f"=({F['P' + k]}+{F['ps']})/{F['bs']}", "kPa", "portance : feuille Portance", "0")
    F.section("Sol")
    F.ligne("ha", "Hausse de charge au pied du mur", "", f"={F['Pr']}/{F['Pp']}-1", "", "", "0%", resultat=True)
    F.ligne("Dq", "Diamètre du disque de même surface", "D", f"=SQRT(4*{F['bs']}*{F['lp']}/PI())", "m", "", "0.00")
    I_ = interp_I(f"({X('Dallage', 'e1')}/{F['Dq']})")
    F.ligne("dw", "Tassement ajouté sous la semelle", "w", f"=(1-{X('Dallage', 'nu')}^2)*{F['apd']}/{F['bs']}*{F['Dq']}*((1-({I_}))/{X('Dallage', 'E1')}+({I_})/{X('Dallage', 'Esub')})", "mm", f("eq-db-massif"), "0.0", resultat=True)
    So = lire("poteaux.json")["solaire"]
    F.section("Autre exemple : panneaux solaires sur le hall (charges fictives, par mètre de mur gouttereau)")
    for k, nom, u in (("pv", "Panneaux et supports", "kN/m²"), ("toit", "Toiture existante", "kN/m²"), ("neige", "Neige", "kN/m²"), ("mur", "Poids du mur", "kN/m²"), ("h", "Hauteur du mur", "m"),
                      ("bande", "Largeur de toiture portée par le mur", "m"), ("semelle", "Poids de la fondation", "kN/m")):
        F.ligne("s_" + k, nom, "", So[k], u, "hypothèse fictive", "0.00", saisie=True)
    base = f"{F['s_toit']}*{F['s_bande']}"
    for i, (nom, plus) in enumerate((("Charpente", ""), ("Pied du mur", f"+{F['s_mur']}*{F['s_h']}"), ("Dessous de la fondation", f"+{F['s_mur']}*{F['s_h']}+{F['s_semelle']}"))):
        av = f"({gG}*({base}{plus})+{gQ}*{F['s_neige']}*{F['s_bande']})"
        F.ligne(f"s{i}", f"{nom} : hausse de charge, ELU", "", f"={gG}*{F['s_pv']}*{F['s_bande']}/{av}", "", "", "0.0%", resultat=True)
    for a_, b_ in (("tl", "tso"), ("tt", "tt"), ("tpm", "tpm"), ("trm", "trm")):
        rouge_si_depasse(F.ws, f"{F[a_]}:{F[b_]}".replace("$", ""))
    return F, Ec


def poteaux(wb):
    Pt, MZ, J = lire("poteaux.json"), lire("mezzanine.json"), lire("fil_rouge.json")
    hy, Mq = Pt["hyp"], J["machine"]
    P2 = MZ["criteres"]["P2"]
    d, t_ = lambda k: X("Dalle_poutres", k), lambda k: X("Etais", k)
    F = Feuille(wb, "Poteaux", "Poteaux et semelles de la mezzanine — axes 1 à 5, files sud et nord identiques")
    F.section("Données (poutres : feuille Dalle_poutres ; îlot et étais : feuille Etais ; sol : feuille Dallage)")
    F.ligne("c", "Côté du poteau carré", "", hy["cote"], "m", "maquette", "0.00", saisie=True)
    F.ligne("H", "Hauteur du poteau, de la semelle à la poutre", "l0", hy["H"], "m", "hypothèse fictive ; articulé aux deux bouts", "0.00", saisie=True)
    F.ligne("As", "Aciers du poteau, en deux nappes égales", "As", round(hy["As"] * 1e4, 6), "cm²", "4 HA16 (fictif)", "0.00", saisie=True)
    F.ligne("d2", "Distance du bord à l'axe des aciers", "", hy["d2"], "m", "enrobage 25 mm, cadres HA6", "0.000", saisie=True)
    F.ligne("cha", "Part du moment de travée transmise au poteau", "", hy["chapeau"], "", "NF EN 1992-1-1, 9.2.1.2 (1)", "0.00", saisie=True)
    F.ligne("deb", "Débord de la dalle au-delà des poutres de rive", "", 0.15, "m", "maquette", "0.00", saisie=True)
    F.ligne("bs", "Côté de la semelle carrée", "", hy["semelle"], "m", "hypothèse fictive", "0.00", saisie=True)
    F.ligne("Q", "Presse : charge d'un pied", "Q", Mq["Q"], "kN", "projet", "0.0", saisie=True)
    F.ligne("el", "Presse : écart des pieds le long de la poutre", "", Mq["entraxe_long"], "m", "projet", "0.00", saisie=True)
    F.ligne("Lm", "Presse : longueur de poutre vidée de stockage", "", round(Mq["entraxe_long"] + Mq["platine"], 6), "m", "pieds et platines", "0.00", saisie=True)
    F.ligne("prof", "Châssis sous la presse : profilé (liste)", "", P2["nom"], "", "feuille Tableaux", "General", saisie=True)
    liste_profils(F, "prof")
    F.ligne("mc", "Châssis : masse du profilé", "", f"={tb(F['prof'], 'H')}", "kg/m", "ArcelorMittal, feuille Tableaux", "0.0")
    for i in range(4):
        F.ligne(f"qa{i}", f"Travée {i + 1} : stockage actuel", "q", MZ["q_present"], "kN/m²", "entre les axes " + f"{i + 1} et {i + 2}", "0.0", saisie=True)
    for i in range(4):
        F.ligne(f"qb{i}", f"Travée {i + 1} : stockage après travaux", "q", hy["q_machine"] if i < 2 else MZ["q_present"], "kN/m²", "presse en travée 1, îlot sur l'axe 4", "0.0", saisie=True)
    F.section("Section et semelle")
    F.ligne("Ac", "Aire de béton", "Ac", f"={F['c']}^2", "m²", "", "0.000")
    F.ligne("poi", "Poids du poteau", "", f"={F['Ac']}*{F['H']}*25", "kN", "", "0.0")
    F.ligne("nr", "Compression résistante, sans moment", "NRd", f"={F['Ac']}*{d('fcd')}*1000+{F['As']}*1E-4*{d('fyd')}*1000", "kN", "", "0")
    F.ligne("la", "Élancement", "λ", f"={F['H']}*SQRT(12)/{F['c']}", "", "5.8.3.2", "0.0")
    F.ligne("om", "Taux mécanique d'aciers", "ω", f"={F['As']}*1E-4*{d('fyd')}/({F['Ac']}*{d('fcd')})", "", "5.8.3.1", "0.000")
    F.ligne("du", "Hauteur utile", "d", f"={F['c']}-{F['d2']}", "m", "", "0.000")
    kv = f"MIN(2,1+SQRT(0.2/{F['du']}))"
    F.ligne("VR", "Effort tranchant résistant sans cadres", "VRd,c", f"=MAX(0.18/{d('gc')}*{kv}*(100*{F['As']}*1E-4/2/({F['c']}*{F['du']})*{d('fck')})^(1/3),0.035*({kv})^1.5*SQRT({d('fck')}))*{F['c']}*{F['du']}*1000", "kN", "6.2.2 ; effort normal négligé", "0.0")
    F.ligne("s", "Semelle : tassement sous 1 kN", "s", f"={souplesse(F['bs'])}", "m/kN", f("eq-db-massif"), "0.00E+00")
    F.ligne("p0", "Poids au-dessus de l'assise", "", f"=25*({X('Dallage', 'H')}+{X('Dallage', 'e0')})", "kPa", "dallage et couche de forme comptés à 25 kN/m³", "0.0")
    # --- courbe d'interaction
    I = wb.create_sheet("Interaction")
    I.sheet_view.showGridLines = False
    I.cell(1, 1, "Poteau : moment résistant selon l'effort normal (béton à 3,5 ‰, diagramme rectangulaire)").font = Font(name=POLICE, bold=True, size=13)
    entete(I, 3, ["axe neutre x (m)", "nappe tendue σ1 (MPa)", "nappe comprimée σ2 (MPa)", "béton (kN)", "N (kN)", "MRd (kN·m)"])
    I.row_dimensions[3].height = 30
    for j in range(1, 7):
        I.column_dimensions[get_column_letter(j)].width = 16
    P_ = lambda k: "Poteaux!" + F[k]
    n = 400
    for i in range(1, n + 1):
        l = 3 + i
        case(I, l, 1, f"={P_('c')}*{i}/200", "0.0000")
        for col, y in ((2, P_("du")), (3, P_("d2"))):
            case(I, l, col, f"=MAX(-{d('fyd')},MIN({d('fyd')},700*(A{l}-{y})/A{l}))", "0")
        case(I, l, 4, f"=MIN(0.8*A{l},{P_('c')})*{P_('c')}*{d('fcd')}*1000", "0")
        case(I, l, 5, f"=D{l}+{P_('As')}*1E-4/2*(B{l}+C{l})*1000", "0.0")
        case(I, l, 6, f"=D{l}*({P_('c')}-MIN(0.8*A{l},{P_('c')}))/2+{P_('As')}*1E-4/2*1000*(B{l}*({P_('c')}/2-{P_('du')})+C{l}*({P_('c')}/2-{P_('d2')}))", "0.00")
    N_, M_ = f"Interaction!$E$4:$E${3 + n}", f"Interaction!$F$4:$F${3 + n}"
    # --- axes
    W = wb.create_sheet("Poteaux_axes")
    W.sheet_view.showGridLines = False
    W.cell(1, 1, "Charge de chaque poteau, du plancher au sol").font = Font(name=POLICE, bold=True, size=13)
    W.column_dimensions["A"].width = 20
    for j in range(2, 25):
        W.column_dimensions[get_column_letter(j)].width = 11
    tit = ["Poteau", "g (kN/m)", "stockage w (kN/m)", "correction au droit de l'objet (kN/m)", "sur (m)", "charge concentrée (kN), deux fois", "à (m) de l'appui", "réaction, service (kN)", "réaction, ELU (kN)",
           "moment de poutre, ELU (kN·m)", "Nk en pied (kN)", "NEd en pied (kN)", "λ limite", "M poutre transmis", "MEd (kN·m)", "MRd (kN·m)", "taux flexion composée", "taux compression", "taux tranchant",
           "pression au sol (kPa)", "hausse de charge", "tassement ajouté (mm)", "élancement admis ?"]
    L, e, gG, gQ, mi = d("Lp"), d("e"), d("gG"), d("gQ"), f"{d('Lp')}/2"
    REFS["Poteaux_axes"] = {}
    vois = f"({t_('lx')}/2*{t_('lx')}/4/{e})"
    for bloc, (etat_, nom, q) in enumerate((("present", "État présent", "qa"), ("projete", "État renforcé : presse sur châssis entre les axes 1 et 2, îlot et deux étais sur l'axe 4", "qb"))):
        l0 = 3 + bloc * 9
        W.cell(l0, 1, nom).font = Font(name=POLICE, bold=True)
        entete(W, l0 + 1, tit)
        W.row_dimensions[l0 + 1].height = 66
        for i in range(5):
            l = l0 + 2 + i
            W.cell(l, 1, f"axe {i + 1}, sud et nord").font = Font(name=POLICE, size=9)
            rive = i in (0, 4)
            larg = f"({e}/2+{P_('deb')})" if rive else f"{e}/2"
            case(W, l, 2, f"={d('gp')}" + (f"-{d('g')}*{e}+{d('g')}*{larg}" if rive else ""))
            case(W, l, 3, "=" + "+".join(f"{P_(q + str(j))}*{larg}" for j in (i - 1, i) if 0 <= j < 4))
            pc, lc, Pc, ac_ = "0", "0", "0", "0"
            if etat_ == "projete" and i < 2:
                pc, lc = f"-{P_('qb0')}*{e}/2", P_("Lm")
                Pc, ac_ = f"{P_('Q')}+{P_('mc')}*0.00981*{e}/2", f"{mi}-{P_('el')}/2"
            if etat_ == "projete" and i in (2, 4):
                pc, lc = f"({t_('qs')}-{d('qp')})*{vois}", t_("ly")
            for c_, v in ((4, pc), (5, lc), (6, Pc), (7, ac_)):
                case(W, l, c_, "=" + v)
            if etat_ == "projete" and i == 3:
                case(W, l, 8, "=Etais_courbes!" + REFS["Etais_courbes"]["serv_Va"], "0.0")
                case(W, l, 9, "=Etais_courbes!" + REFS["Etais_courbes"]["retenu_Va"], "0.0")
                case(W, l, 10, "=Etais_courbes!" + REFS["Etais_courbes"]["retenu_Mx"], "0.0")
            else:
                case(W, l, 8, f"=(B{l}+C{l})*{L}/2+D{l}*E{l}/2+F{l}", "0.0")
                case(W, l, 9, f"=({gG}*B{l}+{gQ}*C{l})*{L}/2+{gQ}*(D{l}*E{l}/2+F{l})", "0.0")
                case(W, l, 10, f"=({gG}*B{l}+{gQ}*C{l})*{L}^2/8+{gQ}*(D{l}*E{l}/8*(2*{L}-E{l})+F{l}*G{l})", "0.0")
            case(W, l, 11, f"=H{l}+{P_('poi')}", "0.0")
            case(W, l, 12, f"=I{l}+{gG}*{P_('poi')}", "0.0")
            case(W, l, 13, f"=20*0.7*SQRT(1+2*{P_('om')})*1.7/SQRT(L{l}/({P_('Ac')}*{d('fcd')}*1000))", "0")
            case(W, l, 14, f"={P_('cha')}*J{l}", "0.0")
            case(W, l, 15, f"=MAX(N{l},L{l}*MAX(0.02,{P_('c')}/30))+L{l}*{P_('H')}/400", "0.0")
            k = f"MATCH(L{l},{N_},1)"
            case(W, l, 16, f"=INDEX({M_},{k})+(L{l}-INDEX({N_},{k}))*(INDEX({M_},{k}+1)-INDEX({M_},{k}))/(INDEX({N_},{k}+1)-INDEX({N_},{k}))", "0.0")
            case(W, l, 17, f"=O{l}/P{l}", TAUX, resultat=True)
            case(W, l, 18, f"=L{l}/{P_('nr')}", TAUX)
            case(W, l, 19, f"=N{l}/{P_('H')}/{P_('VR')}", TAUX)
            c_ = W.cell(l, 24, f'=IF(MAX(Q{l}:S{l})<=1,"",IF(Q{l}>1,"Flexion et compression ensemble dépassent la section : agrandir ou renforcer le poteau. ","")&IF(R{l}>1,"Trop de charge verticale. ","")&IF(S{l}>1,"Effort tranchant excessif en tête. ",""))')
            c_.font = Font(name=POLICE, size=9, italic=True, color=GRIS)
            case(W, l, 20, f"=K{l}/{P_('bs')}^2+{P_('p0')}", "0")
            case(W, l, 21, f"=K{l}/K{5 + i}-1", "0%", resultat=True)
            case(W, l, 22, f"=(K{l}-K{5 + i})*{P_('s')}*1000", "0.0")
            case(W, l, 23, f"=IF({P_('la')}<=M{l},\"oui\",\"non : second ordre\")", "General")
            for c_, k_ in ((8, "R"), (11, "Nk"), (12, "NEd"), (15, "MEd"), (16, "MRd"), (17, "taux"), (18, "taux_N"), (19, "taux_V"), (20, "p"), (22, "dw")):
                REFS["Poteaux_axes"][f"{etat_}{i + 1}_{k_}"] = f"${get_column_letter(c_)}${l}"
        rouge_si_depasse(W, f"Q{l0 + 2}:S{l0 + 6}")
    F.section("Résultats (détail : feuille Poteaux_axes)")
    for k, nom, l in (("p", "présent", 5), ("r", "renforcé", 14)):
        F.ligne("t" + k, f"Poteau le plus sollicité, état {nom}", "taux", f"=MAX(Poteaux_axes!$Q${l}:$S${l + 4})", "", "à garder ≤ 1", "0.00", resultat=True)
    F.ligne("hm", "Plus forte hausse de charge au sol", "", "=MAX(Poteaux_axes!$U$14:$U$18)", "", "portance : feuille Portance", "0%", resultat=True)
    F.ligne("wm", "Plus grand tassement ajouté", "w", "=MAX(Poteaux_axes!$V$14:$V$18)", "mm", "", "0.0", resultat=True)
    rouge_si_depasse(F.ws, f"{F['tp']}:{F['tr']}".replace("$", ""))
    W.freeze_panes = "B3"
    return F, Pt


def attendus_descente():
    """(feuille, clé, valeur du programme) ; quatrième terme : tolérance propre quand les pas de calcul diffèrent."""
    import etais as ET
    E, Pt, Ec, D3 = lire("mezzanine.json"), lire("poteaux.json"), lire("etats_ac.json")["C"], lire("mezzanine.json")["diag"]["trois"]
    Et, Mu, He = E["etai"], Ec["mur"], E["etai"]["hea"]
    out = [("Etais", "f2", Et["f2"]), ("Etais", "s1", Et["s2"]), ("Etais", "sv1", Et["s_vois"]), ("Etais", "Rr", Et["accident"]["R"]), ("Etais", "Rd", Et["accident"]["R_dyn"]), ("Etais", "MRa", Et["MRacc"]),
           ("Etais", "tas", Et["accident"]["stat"]), ("Etais", "tab", Et["accident"]["dyn"]), ("Etais", "Nb", He["NbRd"]), ("Etais", "tN", He["taux"]), ("Etais", "tNa", He["taux_acc"]),
           ("Etais", "tch", He["choc"]), ("Etais", "Nf", Et["feu"]["N"]), ("Etais", "tnu", He["t_nu"], 5e-3), ("Etais", "Rmin", Et["R0_max"]), ("Etais", "Mvid", Et["vide"]["Mappui"]), ("Etais", "Nk", Et["Nk"]),
           ("Etais", "ts", Et["tassement"], 5e-3), ("Etais", "t_retenu", Et["retenu"]["taux"]), ("Etais", "t_mou", Et["ret_mou"]["taux"]), ("Etais", "v_retenu", Et["retenu"]["taux_V"]), ("Etais", "v_mou", Et["ret_mou"]["taux_V"])]
    prof = next(p for p in ET.PROFILS if p["nom"] == He["nom"])
    out.append(("Etais", "Tp", ET.T_protege(prof, Et["feu"]["lambda_p"] / 0.006, Et["feu"]["duree"]), 5e-3))
    for k, c in (("present", "present"), ("projete", "projete"), ("retenu", "renforce")):
        out.append(("Etais", "w_" + k, D3[c]["w"][len(D3[c]["w"]) // 2], 5e-3))
    out.append(("Etais_courbes", "retenu_Vd", Et["retenu"]["V_etai"], 5e-3))
    for k, c in (("p", "present"), ("r", "renforce")):
        m = Mu["etats"][c]
        out += [("Murs", "N" + k, m["N_mil"]), ("Murs", f"t{k}m", m["taux_mil"]), ("Murs", "P" + k, m["pied"]), ("Murs", "p" + k, m["p"])]
    out += [("Murs", "fd", Mu["hyp"]["fd"]), ("Murs", "tl", Mu["local"]["taux"]), ("Murs", "tso", Mu["local"]["sommier"]["taux_moyen"]), ("Murs", "tt", Mu["etats"]["present"]["taux_tete"]), ("Murs", "dw", Mu["dw"])]
    out += [("Murs", f"s{i}", n["hausse"]) for i, n in enumerate(Pt["solaire"]["niveaux"])]
    for c in ("present", "projete"):
        for p in Pt["etats"][c]:
            for k in ("R", "Nk", "NEd", "MEd", "MRd", "taux", "taux_N", "taux_V", "p") + (("dw",) if c == "projete" else ()):
                out.append(("Poteaux_axes", f"{c}{p['axe']}_{k}", p[k]))
    return out


def portance(wb):
    P = lire("portance.json")
    h, pe = P["hyp"], P["pen"]
    F = Feuille(wb, "Portance", "Portance du sol sous les semelles, les massifs, les murs et le dallage — NF P94-261, méthode pressiométrique")
    d = lambda k: X("Dallage", k)
    F.section("1. Du pénétromètre à qd (à employer si le Panda manque)")
    F.ligne("N10", "DPL : nombre de coups pour 10 cm", "N10", 10, "", "mesure ; pointe de 10 cm², mouton de 10 kg, chute de 0,50 m", "0", saisie=True)
    F.ligne("nt", "DPL : nombre de tiges de 1 m", "", 2, "", "mesure", "0", saisie=True)
    F.ligne("me", "DPL : masse de l'enclume et de la tige guide", "", pe["enclume"], "kg", "maximum du projet de norme ; à peser", "0.0", saisie=True)
    F.ligne("mt", "DPL : masse d'une tige", "", pe["tige"], "kg", "maximum du projet de norme ; à peser", "0.0", saisie=True)
    F.ligne("kd", "DPL : qd pour un coup par 10 cm", "", f"=10/(10+{F['me']}+{F['nt']}*{F['mt']})*10*9.81*0.5/(0.001*0.1)/1E6", "MPa", f("eq-dpl"), "0.000")
    F.ligne("qdl", "DPL : résistance de pointe", "qd", f"={F['N10']}*{F['kd']}", "MPa", "à reporter plus bas et dans les relevés", "0.0", resultat=True)
    F.ligne("mmc", "DCP : enfoncement par coup", "", 45, "mm", "mesure ; mouton de 8 kg, chute de 0,575 m", "0", saisie=True)
    F.ligne("qdc", "DCP : résistance de pointe, approchée", "qd", f"=100/{F['mmc']}", "MPa", "relation du TRL, établie sur une grave", "0.0", resultat=True)
    F.section("2. De qd à la pression limite du limon")
    F.ligne("plr", "Point de calage : pression limite nette", "pl*", h["pl_ref"], "MPa", "pressiomètre, dehors ; hypothèse fictive", "0.00", saisie=True)
    F.ligne("qdr", "Point de calage : pénétromètre au même endroit", "qd", h["qd_ref"], "MPa", "même appareil que sous les semelles", "0.0", saisie=True)
    F.ligne("qd", "Sous les semelles : pénétromètre", "qd", h["qd"], "MPa", "forage le plus mou ; à remplacer par la valeur de chaque semelle", "0.0", saisie=True)
    F.ligne("gam", "Poids volumique des terres", "γ", h["gam"], "kN/m³", "hypothèse fictive", "0.0", saisie=True)
    F.ligne("be", "Coefficient du site", "β", f"={F['qdr']}/{F['plr']}", "", f("eq-beta"), "0.0")
    F.ligne("pl", "Pression limite sous les semelles", "pl*", f"={F['qd']}/{F['be']}", "MPa", "sous 0,2 MPa : étude particulière", "0.000", resultat=True)
    F.ligne("qn", "Résistance nette, encastrement négligé", "qnet", f"=0.8*{F['pl']}*1000", "kPa", f("eq-qnet") + " ; kp = 0,8", "0")
    F.ligne("D", "Profondeur de l'assise", "D", f"={d('H')}+{d('e0')}", "m", "sous la couche de forme", "0.000")
    F.ligne("q0", "Pression des terres à l'assise", "q0", f"={F['gam']}*{F['D']}", "kPa", "", "0.0")
    for k, n, g in (("ELS", "en service", 2.3), ("ELU", "à l'ELU", 1.4), ("ACC", "en accident", 1.2)):
        F.ligne("a" + k, f"Pression ajoutée admise, {n}", "", f"={F['qn']}/1.2/{g}", "kPa", f"γR;v = {str(g).replace('.', ',')} ; γR;d;v = 1,2", "0.0")
    ws = F.ws
    l = F.l + 2
    c_ = ws.cell(l - 1, 1, "3. Vérifications : pression ajoutée = charge / surface − q0")
    c_.font = Font(name=POLICE, bold=True)
    entete(ws, l, ["Fondation", "largeur (m)", "ELS (kPa)", "ELU (kPa)", "accident (kPa)", "taux ELS", "taux ELU", "taux accident", "taux, retenu", "avec encastrement", "qd minimal (MPa)"])
    ws.row_dimensions[l].height = 40
    for j in range(8, 12):
        ws.column_dimensions[get_column_letter(j)].width = 13
    q0, po, B = F["q0"], X("Poteaux", "p0"), X("Poteaux", "bs")
    m, gG, gQ = lambda k: X("Murs", k), X("Dalle_poutres", "gG"), X("Dalle_poutres", "gQ")
    pa = lambda e_, i, k: "Poteaux_axes!" + REFS["Poteaux_axes"][f"{e_}{i}_{k}"]
    lignes = [(f"Poteau, {n}, axe {i}", "carree", B, f"{pa(e_, i, 'Nk')}/{B}^2+{po}-{q0}", f"{pa(e_, i, 'NEd')}/{B}^2+{gG}*{po}-{q0}", None, P["semelles"][e_][i - 1])
              for e_, n in (("present", "présent"), ("projete", "renforcé")) for i in range(1, 6)]
    lignes.append(("Massif d'un étai", "carree", X("Etais", "cm"), f"{X('Etais', 'Nk')}/{X('Etais', 'cm')}^2+{po}-{q0}", f"Etais_courbes!{REFS['Etais_courbes']['fort_R']}/{X('Etais', 'cm')}^2+{gG}*{po}-{q0}",
                   f"{X('Etais', 'Rd')}/{X('Etais', 'cm')}^2+{po}-{q0}", P["semelles"]["etai"]))
    te = f"{F['gam']}*({m('bs')}-{m('t')})*MAX(0,{F['D']}-{m('ps')}/25/{m('bs')})"
    for n, k, aj, r in (("Mur porteur, présent", "Pp", "0", "present"), ("Mur porteur, renforcé", "Pr", f"2*{m('Rd')}/{m('lp')}", "renforce")):
        lignes.append((n, "filante", m("bs"), f"({m(k)}+{m('ps')}+{te})/{m('bs')}-{q0}", f"({m('Nt')}+{gG}*({m('pm')}*{m('h')}+{m('ps')}+{te})+{aj})/{m('bs')}-{q0}", None, P["murs"][r]))
    qh = lire("etats_ac.json")["A"]["q"]
    F2 = lambda c: f"{X('Poteaux', 'Q')}/({c})^2+{qh}"
    pl_, cc, ca = lire("fil_rouge.json")["machine"]["platine"], None, None
    cc, ca = f"{pl_}+2*{d('H')}+{d('e0')}", f"{pl_}+{d('H')}+{d('e0')}/2"
    for n, c, p, r in (("Dallage, îlot à deux niveaux", X("Etais", "lx"), X("Etais", "qs"), "ilot"), ("Dallage, pied de presse au centre, stockage autour", cc, F2(cc), "centre"),
                       ("Dallage, pied dans un angle lisse, stockage autour", ca, F2(ca), "angle")):
        lignes.append((n, "carree", c, p, f"{gQ}*({p})", None, P["dallage"][r]))
    REFS["Portance"], att = F.ref, []
    l0 = l + 1
    for i, (n, forme, B_, els, elu, acc, r) in enumerate(lignes):
        k = l0 + i
        ws.cell(k, 1, n).font = Font(name=POLICE, size=9)
        case(ws, k, 2, f"={B_}")
        case(ws, k, 3, f"={els}", "0.0"), case(ws, k, 4, f"={elu}", "0.0")
        case(ws, k, 6, f"=C{k}/{F['aELS']}", TAUX), case(ws, k, 7, f"=D{k}/{F['aELU']}", TAUX)
        if acc:
            case(ws, k, 5, f"={acc}", "0.0"), case(ws, k, 8, f"=E{k}/{F['aACC']}", TAUX)
        F.ref[f"r{i}"] = case(ws, k, 9, f"=MAX(F{k}:H{k})", TAUX, resultat=True)
        a, b, c = (0.2, 0.02, 1.3) if forme == "filante" else (0.3, 0.02, 1.5)
        x = f"MIN(2,{F['D']}/B{k})"
        F.ref[f"e{i}"] = case(ws, k, 10, f"=I{k}*0.8/(0.8+({a}+{b}*{x})*(1-EXP(-1*{c}*{x})))", TAUX)
        F.ref[f"q{i}"] = case(ws, k, 11, f"={F['qd']}*I{k}", "0.00", resultat=True)
        c_ = ws.cell(k, 12, f'=IF(I{k}<=1,"","Le sol peut céder ici"&IF(J{k}<=1," si l\'on néglige l\'encastrement ; admis avec lui : faire confirmer par le géotechnicien.",": agrandir la fondation, alléger, ou mesurer un meilleur qd (colonne K)."))')
        c_.font = Font(name=POLICE, size=9, italic=True, color=GRIS)
        VERDICTS.setdefault("Portance", []).append(f"$I${k}")
        att += [("Portance", f"r{i}", r["retenu"]["taux"]), ("Portance", f"e{i}", r["encastre"]["taux"]), ("Portance", f"q{i}", r["qd_min"])]
    rouge_si_depasse(ws, f"F{l0}:J{l0 + len(lignes) - 1}")
    att += [("Portance", "pl", h["pl"]), ("Portance", "kd", pe["k"][1])]
    ATT_PORTANCE[:] = att
    return F, P


ATT_PORTANCE = []


# ==============================================================================================================
# Charges : une machine ou un stockage passe-t-il, sur chacun des trois planchers ?
# ==============================================================================================================
def interp_M(x, col):
    """Moments autour d'une charge, DTU 13.3, C.4.1.4 (feuille Tableaux, colonnes R à T) ; nuls au-delà de 1,3 Deq."""
    X_, V = "Tableaux!$R$3:$R$16", f"Tableaux!${col}$3:${col}$16"
    i = f"MATCH({x},{X_},1)"
    return f"IF({x}>=1.3,0,INDEX({V},{i})+({x}-INDEX({X_},{i}))*(INDEX({V},{i}+1)-INDEX({V},{i}))/(INDEX({X_},{i}+1)-INDEX({X_},{i})))"


ATT_CHARGES = []


def charges(wb):
    J = lire("fil_rouge.json")
    Mq, St, A, B, Cc = J["machine"], J["stockage"], J["A"], J["B"], J["C"]
    ws = wb.create_sheet("Charges")
    ws.sheet_view.showGridLines = False
    for col, w in zip("ABCDEFGHI", (58, 10, 17, 17, 17, 17, 17, 90, 4)):
        ws.column_dimensions[col].width = w
    ws.cell(1, 1, "Une charge passe-t-elle ? Fil rouge et charges libres, sur les trois planchers").font = Font(name=POLICE, bold=True, size=13)
    ws.cell(2, 1, f'=IF({MON_CAS},"Planchers calculés : mon cas","Planchers calculés : fil rouge (pour changer : feuille Lisez-moi)")').font = Font(name=POLICE, size=9, color=GRIS)
    dD, dP, dN = (lambda k: X("Dallage", k)), (lambda k: X("Dalle_poutres", k)), (lambda k: X("Poutrelles", k))
    L_, l = {}, [3]
    cols = "CDEFG"
    F = Feuille.__new__(Feuille)                           # même écriture des grandeurs, sans la mise en page des autres feuilles
    F.ws, F.ref = ws, {}

    def titre(t, premier=False):
        l[0] += 1
        noms = ("Presse", "Îlot de big-bags", "Charge 1", "Charge 2", "Charge 3") if premier else ("",) * 5
        entete(ws, l[0], [t, "unité", *noms, "Aide, ou explication si NOK"])
        if premier:
            for c in "EFG":
                ws[f"{c}{l[0]}"].fill = FOND_SAISIE
            ws.row_dimensions[l[0]].height = 22
        l[0] += 1

    def rang(cle, libelle, unite, aide, formule=None, valeurs=None, fmt="0.00", taux=None, garde="1=1"):
        k = L_[cle] = l[0]
        ws.cell(k, 1, libelle).font = Font(name=POLICE, bold=bool(taux))
        ws.cell(k, 2, unite).font = Font(name=POLICE, color=GRIS, size=9)
        for i, c in enumerate(cols):
            x = ws[f"{c}{k}"]
            if formule:
                g = lambda q, c=c: f"{c}${L_[q]}"                                                                 # noqa: E731
                corps, cond = formule(g), garde(g) if callable(garde) else garde
                x.value = f'=IF(AND({g("Q")}+{g("q")}>0,{cond}),{corps},"")'
            else:
                x.value = valeurs[i] if i < 2 else None
                x.fill = FOND_SAISIE if i > 1 else PatternFill()
            x.font = Font(name=POLICE, bold=bool(taux), color=NOIR if formule or i > 1 else BLEU)
            x.number_format, x.alignment = TAUX if taux else fmt, Alignment(horizontal="right")
            if taux:
                x.fill = FOND_RESULTAT
                F.ref[f"{cle}_{c}"] = f"${c}${k}"
                VERDICTS.setdefault("Charges", []).append(f"${c}${k}")
                rouge_si(ws, f"{c}{k}", f'AND(ISNUMBER({c}{k}),{c}{k}>1)')
            elif formule:
                F.ref[f"{cle}_{c}"] = f"${c}${k}"
            x.border = Border(bottom=TRAIT)
        q = lambda t: t.replace('"', '""')                                                                       # noqa: E731
        h = ws.cell(k, 8, f'=IF(COUNTIF(C{k}:G{k},">1")>0,"{q(taux)}","{q(aide)}")' if taux else aide)
        h.font = Font(name=POLICE, size=9, italic=bool(taux), color=GRIS)
        h.alignment = Alignment(wrap_text=True, vertical="top")
        if taux:
            assert len(taux) < 250
            ws.row_dimensions[k].height = 26
        l[0] += 1

    a_, b_ = Mq["entraxe_court"], Mq["entraxe_long"]
    titre("1. Décrire la charge (remplir les colonnes jaunes ; laisser vide ce qui ne sert pas)", True)
    rang("Q", "Machine : charge d'un pied, non pondérée", "kN", "1 tonne pèse environ 10 kN. Quatre pieds égaux, ou un seul si les deux écarts sont vides", valeurs=(Mq["Q"], None), fmt="0.0")
    rang("bp", "Machine : côté de la platine", "m", "platine carrée ; 0,20 pour 20 × 20 cm", valeurs=(Mq["platine"], None))
    rang("a", "Machine : écart des pieds dans le sens de la portée (dalle, poutrelles)", "m", "vide ou 0 : une seule file de pieds", valeurs=(a_, None))
    rang("b", "Machine : écart des pieds dans l'autre sens", "m", "vide ou 0 : un seul pied par file", valeurs=(b_, None))
    rang("q", "Stockage : charge par mètre carré, non pondérée", "kN/m²", "poids d'une pile divisé par sa surface au sol", valeurs=(None, round(St["q"], 6)))
    rang("lx", "Stockage : longueur dans le sens de la portée (dalle, poutrelles)", "m", "îlot centré entre les appuis", valeurs=(None, St["ilot"][0]))
    rang("ly", "Stockage : longueur dans l'autre sens, le long des poutres", "m", "", valeurs=(None, St["ilot"][1]))

    H, Deq, sl, Lsb = dD("H"), dD("Deq"), dD("slim"), dD("Lsb")
    pied, plein = (lambda g: f"{g('Q')}>0"), (lambda g: f"{g('q')}>0")
    # calculs intermédiaires : écrits en bas de la feuille, lignes connues d'avance
    INTER = ("xa", "xb", "xd", "kx", "ky", "kxy", "Qea", "Mang", "Qeb", "ml", "bf", "tf", "bs", "ts", "VRt")
    debut = 47
    for i, k in enumerate(INTER):
        L_[k] = debut + 2 + i

    titre("2. Dallage sur terre-plein")
    rang("sc", "Au centre d'un panneau : contrainte", "MPa", "pieds : DTU 13.3, C.4.1.4 et C.4.1.5, effet des quatre pieds ; stockage : C.4.1.6",
         lambda g: f"6*({g('Q')}/8*(({g('kx')}+{g('ky')})/2+SQRT((({g('kx')}-{g('ky')})/2)^2+{g('kxy')}^2))+0.035*{g('q')}*{Deq}^2)/{H}^2/1000", fmt="0.000")
    rang("tc", "Au centre d'un panneau", "taux", "La charge passe au centre. Petite platine : le calcul par éléments finis est plus sévère que le DTU (feuille Comparaison).",
         lambda g: f"{g('sc')}/{sl}", taux="Trop lourd, même au centre du panneau. Machine : élargir les platines. Stockage : retirer un niveau. Sinon, refaire le dallage plus épais.")
    rang("tb", "Un pied le long d'un arrêt de coulage lisse ou d'un mur", "taux", "Admis par le DTU, mais les éléments finis donnent plus : garder l'axe des pieds à plus de 25 cm du bord. Distance : feuille Dallage.",
         lambda g: f"6*MAX(IF({g('Qeb')}<={dD('Qsb')},{g('Qeb')}*{Lsb}/(3*{H}+{Lsb})/2,{dD('Qsb')}*{Lsb}/(3*{H}+{Lsb})/2+0.2*({g('Qeb')}-{dD('Qsb')})),0.32*{g('Qeb')})/{H}^2/1000/{sl}",
         taux="Trop près du bord : le dallage n'y est tenu que d'un côté. Reculer la machine d'au moins 25 cm, ou goujonner l'arrêt de coulage.", garde=pied)
    rang("ta", "Un pied dans un angle de joints", "taux", "Distance au sommet et transmission des joints : feuille Dallage.",
         lambda g: f"6*{g('Mang')}/{H}^2/1000/{sl}", taux="Trop près de l'angle, là où le dallage est le plus faible. Mettre la machine au centre d'un panneau : le même pied y travaille beaucoup moins.", garde=pied)

    L, gG, gQ, MR, MRt = dP("L"), dP("gG"), dP("gQ"), dP("MRd_d"), dP("MRt")
    titre("3. Dalle en béton armé sur poutres (objet au milieu de la portée)")
    rang("Md", "Dalle : moment à l'ELU", "kN·m/m", "largeur mobilisée limitée par les aciers transversaux (guide, partie mezzanine)",
         lambda g: f"{dP('MG')}+IF({g('Q')}>0,MAX({gQ}*{g('Q')}*IF({g('b')}>0,2,1)*{g('ml')}/{g('bf')},{gQ}*{g('Q')}*{g('ml')}/{g('bs')}),0)+{gQ}*{g('q')}*MIN({g('lx')},{L})/2*({L}/2-MIN({g('lx')},{L})/4)", fmt="0.0")
    rang("td", "Dalle : flexion", "taux", "La dalle porte la charge en flexion. Vérifier aussi le poinçonnement sous un pied (guide).",
         lambda g: f"MAX({g('Md')}/{MR},IF({g('Q')}>0,MAX({g('tf')},{g('ts')}),0))", taux="La dalle plie trop. Machine : la porter par un châssis de poutre à poutre. Stockage : un niveau de moins, ou placer l'îlot à cheval sur une poutre étayée.")
    Lp = dP("Lp")
    rang("Mp", "Poutre : moment à l'ELU", "kN·m", "chaque poutre reçoit la moitié de l'objet",
         lambda g: f"{gG}*{dP('gp')}*{Lp}^2/8+{gQ}*{g('Q')}*IF({g('a')}>0,1,0.5)*IF({g('b')}>0,({Lp}-{g('b')})/2,{Lp}/4)+{gQ}*{g('q')}*{g('lx')}/2*MIN({g('ly')},{Lp})/2*({Lp}/2-MIN({g('ly')},{Lp})/4)", fmt="0.0")
    rang("tp", "Poutre : flexion", "taux", "La poutre porte la charge, sans autre stockage autour.",
         lambda g: f"{g('Mp')}/{dP('MRd_p')}", taux="La poutre plie trop. Alléger, écarter la charge du milieu de la poutre, ou poser deux étais (feuille Etais).")
    rang("tv", "Poutre : effort tranchant", "taux", "Les cadres de la poutre suffisent.",
         lambda g: f"({gG}*{dP('gp')}*{Lp}/2+{gQ}*{g('Q')}*IF({g('a')}>0,1,0.5)*IF({g('b')}>0,1,0.5)+{gQ}*{g('q')}*{g('lx')}/2*MIN({g('ly')},{Lp})/2)/{dP('VRdp')}",
         taux="La poutre se cisaille près des appuis : rupture brutale. Alléger ou étayer.")
    rang("tj", "Poutre : liaison entre la table et l'âme", "taux", "Le béton suffit à lier la table à l'âme (NF EN 1992-1-1, 6.2.4), si dalle et poutre ont été coulées ensemble.",
         lambda g: f"{g('tv')}*{dP('VRdp')}/{dP('zp')}*({dP('beff')}-{dP('bw')})/2/{dP('beff')}/{dP('h')}/(0.7*{dP('fctm')}/1.5*1000)",
         taux="Le béton seul ne lie plus la table à l'âme. Vérifier les aciers de la dalle qui traversent la poutre (6.2.4), ou réduire la largeur de table dans Dalle_poutres.")

    N, chi, nG, nQ = dN("L"), dN("chi"), dN("gG"), dN("gQ")
    lev = lambda g: f"{g('Q')}*IF({g('a')}>0,({N}-{g('a')})/2,{N}/4)+{g('q')}*{chi}*MIN({g('lx')},{N})/2*({N}/2-MIN({g('lx')},{N})/4)"        # noqa: E731
    titre("4. Plancher à poutrelles (la file de pieds la plus chargée sur une seule poutrelle)")
    rang("Mn", "Une poutrelle : moment à l'ELU", "kN·m", "aucun partage avec les poutrelles voisines : prudent",
         lambda g: f"{nG}*{dN('g')}*{chi}*{N}^2/8+{nQ}*({lev(g)})", fmt="0.0")
    rang("tn", "Une poutrelle : flexion", "taux", "La poutrelle porte la charge à elle seule.", lambda g: f"{g('Mn')}/{dN('MRdu')}",
         taux="La poutrelle casse. Les voisines aident un peu, rarement assez. Porter la machine par deux profilés de mur à mur (feuille Poutrelles) ; stockage : l'interdire ou étayer.")
    rang("tw", "Une poutrelle : effort tranchant", "taux", "Le cisaillement passe.",
         lambda g: f"({nG}*{dN('g')}*{chi}*{N}/2+{nQ}*({g('Q')}*IF({g('a')}>0,1,0.5)+{g('q')}*{chi}*MIN({g('lx')},{N})/2))/{dN('VRd')}",
         taux="La poutrelle se cisaille près du mur. Même remède : porter la charge de mur à mur.")
    rang("ts_", "Une poutrelle : service, sans fissure", "taux", "La poutrelle reste non fissurée.", lambda g: f"({dN('g')}*{chi}*{N}^2/8+{lev(g)})/{dN('Mfic')}",
         taux="La poutrelle précontrainte se fissure en service, ce que l'avis technique interdit ici.")
    levq = lambda g: lev(g).replace(f"+{g('q')}*", f"+0.8*{g('q')}*")                                                                          # noqa: E731
    rang("tq", "Une poutrelle : traction de longue durée", "taux", "La poutrelle reste non fissurée sous la charge qui demeure.", lambda g: f"({dN('g')}*{chi}*{N}^2/8+{levq(g)})/{dN('Mfiqp')}",
         taux="Sous la charge qui reste en place (machine entière, stockage à 80 %), la traction dépasse la limite de longue durée de l'avis technique (Mfi,qp).")
    rang("tt", "Table de compression : poinçonnement par un pied", "taux", "Le pied ne traverse pas la table.", lambda g: f"{nQ}*{g('Q')}/{g('VRt')}",
         taux="Le pied traverse la table mince entre deux poutrelles. Poser une platine large ou un profilé, jamais le pied directement.", garde=pied)
    rang("wn", "Une poutrelle : flèche ajoutée, longue durée", "mm", "inertie non fissurée ; machine permanente, stockage compté à 80 % ; sans le retrait à venir, faible sur un plancher ancien",
         lambda g: f"({g('Q')}*IF({g('a')}>0,({N}-{g('a')})/2*(3*{N}^2-({N}-{g('a')})^2)/24,{N}^3/48)+0.8*{g('q')}*{chi}*MIN({g('lx')},{N})*(8*{N}^3-4*{N}*MIN({g('lx')},{N})^2+MIN({g('lx')},{N})^3)/384)"
                   f"/(22000*(({dN('fck')}+8)/10)^0.3*1000*{dN('I')}*1E-8)*(1+(1+(1-0.5)/(0.1*MAX(100,2000*{dN('hf')})^(1/3)))*16.8/SQRT({dN('fck')}+8)/(0.1+(25*365)^0.2))*1000", fmt="0.0")
    assert l[0] <= debut, l[0]
    l[0] = debut
    titre("Calculs intermédiaires (ne pas modifier)")
    rang("xa", "Dallage : écart a, en Deq", "", "", lambda g: f"{g('a')}/{Deq}", fmt="0.000")
    rang("xb", "Dallage : écart b, en Deq", "", "", lambda g: f"{g('b')}/{Deq}", fmt="0.000")
    rang("xd", "Dallage : diagonale, en Deq", "", "", lambda g: f"SQRT({g('xa')}^2+{g('xb')}^2)", fmt="0.000")
    t, m = (lambda x: interp_M(x, "S")), (lambda x: interp_M(x, "T"))
    si = lambda c, v: f"IF({c},{v},0)"                                                                                                    # noqa: E731
    rang("kx", "Dallage : moment cumulé, sens a", "Q/8", "", lambda g: "1+" + si(f"{g('a')}>0", t(g('xa'))) + "+" + si(f"{g('b')}>0", m(g('xb'))) + "+"
         + si(f"{g('a')}*{g('b')}>0", f"({t(g('xd'))})*({g('xa')}/{g('xd')})^2+({m(g('xd'))})*({g('xb')}/{g('xd')})^2"), fmt="0.000")
    rang("ky", "Dallage : moment cumulé, sens b", "Q/8", "", lambda g: "1+" + si(f"{g('a')}>0", m(g('xa'))) + "+" + si(f"{g('b')}>0", t(g('xb'))) + "+"
         + si(f"{g('a')}*{g('b')}>0", f"({t(g('xd'))})*({g('xb')}/{g('xd')})^2+({m(g('xd'))})*({g('xa')}/{g('xd')})^2"), fmt="0.000")
    rang("kxy", "Dallage : moment cumulé, torsion", "Q/8", "", lambda g: si(f"{g('a')}*{g('b')}>0", f"(({t(g('xd'))})-({m(g('xd'))}))*{g('xa')}*{g('xb')}/{g('xd')}^2"), fmt="0.000")
    x0 = f"({dD('d')}/SQRT(2))"
    ds = lambda g: [("1=1", dD("d")), (f"{g('a')}>0", f"SQRT(({x0}+{g('a')})^2+{x0}^2)"), (f"{g('b')}>0", f"SQRT({x0}^2+({x0}+{g('b')})^2)"),            # noqa: E731
                    (f"{g('a')}*{g('b')}>0", f"SQRT(({x0}+{g('a')})^2+({x0}+{g('b')})^2)")]
    rang("Qea", "Angle : charge équivalente", "kN", "", lambda g: f"(1-{dD('om')})*{g('Q')}*(" + "+".join(si(c, f"MAX(0,1-{d}/{Lsb})") for c, d in ds(g)) + ")")
    rang("Mang", "Angle : moment", "kN·m/m", "", lambda g: f"IF({g('Qea')}<={dD('Qsa')},{g('Qea')}/2,{dD('Qsa')}/2+(1-{dD('om')})*{g('Q')}*(1-{dD('Qsa')}/{g('Qea')})/2*("
         + "+".join(si(f"AND({c},{d}<{Lsb})", f"MIN(1,MAX(0,1-1.64*SQRT({d}/{Deq})))") for c, d in ds(g)) + "))", garde=pied)
    rang("Qeb", "Bord : charge équivalente, un pied ou deux", "kN", "", lambda g: f"(1-{dD('omb')})*{g('Q')}*MAX(0,1-{dD('db')}/{Lsb})*MAX(1,IF(MAX({g('a')},{g('b')})>0,"
         f"12*{H}/(6*{H}+IF({g('a')}*{g('b')}>0,MIN({g('a')},{g('b')}),MAX({g('a')},{g('b')}))),0))")
    rang("ml", "Dalle : bras de levier d'une file", "m", "", lambda g: f"IF({g('a')}>0,({L}-{g('a')})/2,{L}/4)", fmt="0.000")
    am = lambda g: f"({g('bp')}+2*({dP('h')}+{dP('hc')}))"                                                                                # noqa: E731
    xf = lambda g: f"IF({g('a')}>0,({L}-{g('a')})/2,{L}/2)"                                                                               # noqa: E731
    for kb, kt, nom, n, dec in (("bf", "tf", "file entière", lambda g: f"IF({g('b')}>0,2,1)", lambda g: g("b")), ("bs", "ts", "un pied seul", lambda g: "1", lambda g: "0")):
        C0 = lambda g: f"({gQ}*{g('Q')}*{n(g)}/(8*{am(g)}*{MRt}))"                                                                        # noqa: E731, B023
        K0 = lambda g: f"({C0(g)}*({dec(g)}+{am(g)})+{dP('MG')}/{MR})"                                                                    # noqa: E731, B023
        rang(kb, f"Dalle : largeur retenue, {nom}", "m", "", lambda g: f"MIN({dec(g)}+{am(g)}+2*{xf(g)}*(1-{xf(g)}/{L}),"
             f"({K0(g)}+SQRT({K0(g)}^2+4*{C0(g)}*{gQ}*{g('Q')}*{n(g)}*{g('ml')}/{MR}))/(2*{C0(g)}))", fmt="0.000", garde=pied)
        rang(kt, f"Dalle : flexion transversale, {nom}", "", "", lambda g: f"{C0(g)}*({g(kb)}-{dec(g)}-{am(g)})", fmt="0.000", garde=pied)
    dt, At = dN("dt"), f"({dN('At')}*1E-4)"
    kt_ = f"MIN(2,1+SQRT(0.2/{dt}))"
    rang("VRt", "Table des poutrelles : résistance au poinçonnement", "kN", "", lambda g: f"MAX(0.12*{kt_}*(100*MIN(0.02,{At}/{dt})*{dN('fck')})^(1/3),0.035*{kt_}^1.5*SQRT({dN('fck')}))*1000*(4*{g('bp')}+4*PI()*{dt})*{dt}", garde=pied)
    for k in INTER:
        assert L_[k] == debut + 2 + INTER.index(k)
    ws.freeze_panes = "C5"
    Ec, TB = lire("etats_ac.json")["C"]["nervure"], lire("comparaison_planchers.json")["table"]
    ATT_CHARGES[:] = [("Charges", *t) for t in (
        ("tc_C", A["m1"]["taux"], 2e-3), ("tc_D", A["stock"]["taux"]), ("tb_C", A["m3_un"]["non conjugué"]["taux"]), ("ta_C", A["m2"]["aucun"]["taux"]),
        ("td_C", B["machine_dalle"]["taux"]), ("td_D", B["stock_dalle"]["taux"]), ("tp_C", B["machine_poutre"]["taux"]), ("tp_D", B["stock_poutre"]["taux"]),
        ("tv_C", B["machine_poutre"]["taux_V"]), ("tv_D", B["stock_poutre"]["taux_V"]), ("tn_C", Cc["machine"]["taux"]), ("tn_D", Cc["stock"]["taux"]),
        ("tw_C", Cc["machine"]["taux_V"]), ("tw_D", Cc["stock"]["taux_V"]), ("ts__C", Cc["machine"]["taux_els"]), ("ts__D", Cc["stock"]["taux_els"]), ("tq_C", Cc["machine"]["taux_qp"]), ("tq_D", Cc["stock"]["taux_qp"]),
        ("tj_C", TB["couture"]["presse"]["v"] / TB["fctd"]), ("tj_D", TB["couture"]["ilot"]["v"] / TB["fctd"]), ("tt_C", Cc["machine_table"]["taux"]), ("wn_C", Ec["presse"]["w"]), ("wn_D", Ec["ilot"]["w"]))]
    return F, J


# ==============================================================================================================
# Comparaison : guide, ce classeur, Pynite, CalculiX (fil rouge)
# ==============================================================================================================
def lignes_comparaison():
    """(groupe, grandeur, unité, guide, cellule du classeur, Pynite, CalculiX, clé de l'explication)."""
    J, K, Pl = lire("fil_rouge.json"), lire("comparaison_logiciels.json"), lire("comparaison_planchers.json")
    A, H3 = J["A"], J["C"]["renfort"]["heb"]["sur_murs"]
    py, cx = K["pynite"], K["calculix"]
    r = [("Dallage", "Pied au centre du panneau, contrainte", "MPa", A["m1"]["contributions"][0]["sr"], ("Dallage", "sc"), py["centre"]["sigma"], cx["centre"]["sigma"], "pointe"),
         ("Dallage", "Pied à 15 cm d'un bord libre, contrainte", "MPa", A["m3_un"]["non conjugué"]["sigma_max"], ("Dallage", "sb"), py["bord"]["sigma"], cx["bord"]["sigma"], "bord"),
         ("Dallage", "Pied dans un angle libre, contrainte", "MPa", A["m2"]["aucun"]["sigma"], ("Dallage", "sa"), py["angle"]["sigma"], cx["angle"]["sigma"], "angle"),
         ("Dallage", "Îlot au centre, contrainte", "MPa", A["stock"]["sigma"], ("Dallage", "si"), py["ilot"]["sigma"], cx["ilot"]["sigma"], "bande")]
    g = "Dalle sur poutres"
    for k, n, c in (("presse", "presse", "C"), ("ilot", "îlot", "D")):
        d, p = Pl["dalle_" + k], Pl["poutre_" + k]
        r += [(g, f"Dalle sous {n}, moment", "kN·m/m", d["guide"]["M"], ("Charges", "Md_" + c), d["pynite"]["M"], d["calculix"]["M"], "plaque"),
              (g, f"Poutre sous {n}, moment", "kN·m", p["guide"]["M"], ("Charges", "Mp_" + c), p["pynite"]["M"], p["calculix"]["M"], "exact"),
              (g, f"Poutre sous {n}, flèche immédiate", "mm", p["guide"]["w"], None, p["pynite"]["w"], p["calculix"]["w"], "te")]
    e = Pl["etais"]
    r += [(g, "Étayée : effort dans un étai", "kN", e["guide"]["R"], ("Etais_courbes", "retenu_R"), e["pynite"]["R"], e["calculix"]["R"], "te"),
          (g, "Étayée : moment de la poutre", "kN·m", e["guide"]["M"], ("Etais_courbes", "retenu_Mx"), e["pynite"]["M"], e["calculix"]["M"], "exact")]
    g = "Poutrelles"
    for k, n, c in (("presse", "presse", "C"), ("ilot", "îlot", "D")):
        v = Pl["nervure_" + k]
        r += [(g, f"Une poutrelle seule sous {n}, moment", "kN·m", v["guide"]["M"], ("Charges", "Mn_" + c), v["pynite"]["M"], v["calculix"]["M"], "exact"),
              (g, f"Une poutrelle seule sous {n}, flèche", "mm", v["guide"]["w"], ("Charges", "wn_" + c), v["pynite"]["w"], v["calculix"]["w"], "exact")]
    v, h, q = Pl["plancher"], Pl["heb_mur"], Pl["repartiteur"]
    r += [(g, "Plancher entier sous presse, poutrelle la plus chargée", "kN·m", v["guide"]["M"], ("Charges", "Mn_C"), v["pynite"]["M"], v["calculix"]["M"], "partage"),
          (g, "HE 300 B en répartiteur, plus forte réaction", "kN", q["guide"]["R"], None, q["pynite"]["R"], None, "exact"),
          (g, "HE 300 B de mur à mur, moment", "kN·m", h["guide"]["M"], ("Poutrelles", "hE"), h["pynite"]["M"], h["calculix"]["M"], "exact"),
          (g, "HE 300 B de mur à mur, flèche", "mm", h["guide"]["w"], ("Poutrelles", "hw"), h["pynite"]["w"], h["calculix"]["w"], "conges")]
    assert abs(H3["MEd"] - h["guide"]["M"]) < 1e-3, "relancer just comparer"
    return r


CAUSES = {
    "pointe": "Le DTU ignore la pointe de contrainte sous une petite platine : les éléments finis la voient.",
    "bord": "Le bord se plie plus que ne le dit le DTU. Pynite arrête le sol au bord ; CalculiX le prolonge, ce qui aide.",
    "angle": "Le DTU suppose l'angle soulevé, sans appui : le plus sévère. Les deux logiciels le supposent posé.",
    "bande": "Le DTU retient la largeur de charge la plus défavorable : un peu plus sévère.",
    "plaque": "Le guide calcule une bande de dalle isolée ; en vrai, la dalle voisine aide. Le guide est prudent.",
    "exact": "Poutre simple : la solution est connue, tous la retrouvent.",
    "te": "Même moment. CalculiX compte aussi l'effort tranchant et l'écrasement local aux appuis, que le calcul de poutre néglige.",
    "partage": "Le guide laisse une seule poutrelle porter la file de pieds. La table partage avec les voisines, tant qu'elle n'est pas fissurée.",
    "conges": "Le volume de CalculiX n'a pas les congés du profilé (4 % d'inertie) et compte l'effort tranchant.",
}


def comparaison(wb):
    ws = wb.create_sheet("Comparaison")
    ws.sheet_view.showGridLines = False
    for col, w in zip("ABCDEFGHIJ", (56, 10, 12, 14, 12, 12, 12, 12, 12, 95)):
        ws.column_dimensions[col].width = w
    ws.cell(1, 1, "Mêmes grandeurs, quatre calculs : guide, ce classeur, Pynite, CalculiX").font = Font(name=POLICE, bold=True, size=13)
    ws.cell(2, 1, f'=IF({MON_CAS},"ATTENTION : la colonne « Ce classeur » suit votre cas ; les trois autres restent au fil rouge. Revenir au fil rouge pour comparer.",'
                  f'"Fil rouge. Écarts mesurés par rapport au guide.")').font = Font(name=POLICE, size=9, color=GRIS)
    entete(ws, 3, ["Grandeur", "unité", "Guide", "Ce classeur", "Pynite", "CalculiX", "écart classeur", "écart Pynite", "écart CalculiX", "Pourquoi ?"])
    ws.row_dimensions[3].height = 28
    l, groupe = 4, None
    for g, nom, u, v, cel, p, c, cause in lignes_comparaison():
        if g != groupe:
            groupe = g
            for j in range(1, 11):
                ws.cell(l, j).fill = FOND_TITRE
            ws.cell(l, 1, g).font = Font(name=POLICE, bold=True)
            l += 1
        ws.cell(l, 1, nom).font = ws.cell(l, 2, u).font = Font(name=POLICE, size=9)
        case(ws, l, 3, v)
        if cel:
            case(ws, l, 4, f"={X(*cel)}", resultat=True)
        for j, w in ((5, p), (6, c)):
            case(ws, l, j, w if w is not None else "—")
        for j, k in ((7, "D"), (8, "E"), (9, "F")):
            case(ws, l, j, f'=IF(ISNUMBER({k}{l}),{k}{l}/C{l}-1,"")', "+0%;-0%;0%")
        ws.cell(l, 10, CAUSES[cause]).font = Font(name=POLICE, size=9, italic=True, color=GRIS)
        l += 1
    ws.freeze_panes = "C4"
    F = Feuille.__new__(Feuille)
    F.ws, F.ref = ws, {}
    return F, None


def exporter_comparaison(copie):
    """Valeurs du classeur recalculé, relues pour le guide (comparaison.json)."""
    from openpyxl import load_workbook
    wb = load_workbook(copie, data_only=True)
    out = []
    for g, nom, u, v, cel, p, c, cause in lignes_comparaison():
        x = None
        if cel:
            x = wb[cel[0]][REFS[cel[0]][cel[1]].replace("$", "")].value
        out.append(dict(groupe=g, nom=nom, unite=u, guide=v, classeur=x, pynite=p, calculix=c, cause=cause))
    (RACINE / "guides_calcul" / "donnees" / "comparaison.json").write_text(json.dumps(dict(lignes=out, causes=CAUSES), ensure_ascii=False, indent=1), encoding="utf-8")


# ==============================================================================================================
def controle(chemin):
    """Valeurs recalculées par LibreOffice comparées à celles du programme du guide (écart relatif ≤ 0,1 %)."""
    from openpyxl import load_workbook
    wb = load_workbook(chemin, data_only=True)
    J = json.loads((RACINE / "guides_calcul" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
    A, B, Cc = J["A"], J["B"], J["C"]
    attendus = [
        ("Dallage", "Ebv", A["beton"]["Ebv"]), ("Dallage", "Deq", A["Deq"]), ("Dallage", "K", A["KDeq"]),
        ("Dallage", "qadm", A["adm"]["q_adm"]), ("Dallage", "Qc", A["adm"]["Q_centre"]), ("Dallage", "Lsb", A["s"]["Lsb"]),
        ("Dallage", "Qsa", A["s"]["Qs_angle"]), ("Dallage", "slim", A["beton"]["sigma_lim"]),
        ("Dalle_poutres", "MRd_d", B["dalle"]["flex"]["MRd"]), ("Dalle_poutres", "VRdc", B["dalle"]["vt"]["VRdc"]),
        ("Dalle_poutres", "beff", B["poutre"]["beff"]["beff"]), ("Dalle_poutres", "MRd_p", B["poutre"]["flex"]["MRd"]),
        ("Dalle_poutres", "VRdp", B["poutre"]["vt"]["VRd"]), ("Dalle_poutres", "qadm", B["q_adm"]), ("Dalle_poutres", "L", B["L"]),
        ("Dalle_poutres", "Qadm", B["conc"]["Q_adm_flex"]),
        ("Poutrelles", "qadm", Cc["q_adm"]), ("Poutrelles", "Qadm", Cc["Q_adm"]),
    ]
    Zp = json.loads((RACINE / "guides_calcul" / "donnees" / "mezzanine.json").read_text(encoding="utf-8"))["poutre"]
    attendus += [("Dalle_poutres", "tp", Zp["present"]["taux"]), ("Dalle_poutres", "I2", Zp["inst"]["I2"] * 1e8),
                 ("Dalle_poutres", "ss", Zp["present"]["els"]["sigma_s"])]
    Zq = json.loads((RACINE / "guides_calcul" / "donnees" / "mezzanine.json").read_text(encoding="utf-8"))["dalle"]
    attendus += [("Dalle_poutres", "wfp", Zp["present"]["els"]["w_interp"]), ("Dalle_poutres", "wfd", Zq["presse"]["els"]["w_interp"])]
    rep = Cc["renfort"]["repartiteur"][Cc["renfort"]["n_min"] - 1]
    attendus += [("Poutrelles", "tM", rep["taux"]), ("Poutrelles", "tV", rep["taux_V"]), ("Poutrelles", "tS", rep["taux_els"]), ("Poutrelles", "tP", rep["taux_qp"])]
    # test d'une charge : pied de la presse dans un angle d'arrêts lisses (ω = 0), à d_ref de chaque joint
    ang = C.angle([(FR.MACHINE["Q"], A["d_ref"] * 2 ** 0.5)], A["H"], A["Deq"], A["s"], 0.0, A["beton"]["sigma_lim"])
    attendus += [("Dallage", "ta", ang["taux"]), ("Dallage", "tc", FR.MACHINE["Q"] / 8 * 6 / A["H"] ** 2 / 1000 / A["beton"]["sigma_lim"])]
    ecarts = []
    for feuille, cle, val, *tol in attendus + attendus_descente() + ATT_PORTANCE + ATT_CHARGES + ATT_COMPLEMENTS + ATT_CAROTTES:
        cell = REFS[feuille][cle].replace("$", "")
        v = wb[feuille][cell].value
        e = abs(v - val) / abs(val) if val else abs(v)
        ecarts.append((feuille, cle, v, val, e, tol[0] if tol else 1e-3))
    return ecarts


# ==============================================================================================================
# Carottes : de n essais de laboratoire à la classe de béton (NF EN 13791 et guide du Cerema ; mêmes règles que les relevés)
# ==============================================================================================================
def carottes(wb):
    from openpyxl.worksheet.datavalidation import DataValidation
    INV = lire("investigations.json")["carottes"]
    ws = wb.create_sheet("Carottes")
    ws.sheet_view.showGridLines = False
    for col, w in zip("ABCDEFGHIJKL", (50, 13, 14, 16, 14, 13, 14, 13, 12, 9, 9, 16)):
        ws.column_dimensions[col].width = w
    ws.cell(1, 1, "Résistance du béton à partir de n carottes écrasées au laboratoire").font = Font(name=POLICE, bold=True, size=13)
    ws.cell(2, 1, f'=IF({MON_CAS},"Série calculée : la vôtre (colonnes jaunes)","Série calculée : fil rouge, 8 carottes de la mezzanine (pour changer : feuille Lisez-moi)")').font = Font(name=POLICE, size=9, color=GRIS)
    F = Feuille.__new__(Feuille)
    F.ws, F.ref = ws, {}
    l0, n_max = 27, 40
    l1 = l0 + n_max - 1
    v = f"$L${l0}:$L${l1}"
    pos = f"({v}>0)"
    c = lambda k: F.ref[k]                                                                                                # noqa: E731

    def ligne(l, cle, libelle, formule, unite, aide, fmt="0.0", fort=False):
        ws.cell(l, 1, libelle).font = Font(name=POLICE, bold=fort)
        x = ws.cell(l, 2, formule)
        x.font, x.number_format, x.alignment = Font(name=POLICE, bold=fort), fmt, Alignment(horizontal="right")
        if fort:
            x.fill = FOND_RESULTAT
        ws.cell(l, 3, unite).font = Font(name=POLICE, color=GRIS)
        ws.cell(l, 4, aide).font = Font(name=POLICE, color=GRIS, size=9)
        for col in range(1, 13):
            ws.cell(l, col).border = Border(bottom=TRAIT)
        F.ref[cle] = f"$B${l}"

    entete(ws, 4, ["1. Deux questions avant de saisir", "réponse"])
    ligne(5, "corr", "Le laboratoire a-t-il déjà corrigé le diamètre et l'élancement ?", "non", "", "Lire le procès-verbal. « oui » : les valeurs saisies sont prises telles quelles (K1 = K2 = 1). Vaut pour votre série seulement.", "General")
    ligne(6, "pz", "Moins de 8 carottes : l'ouvrage est-il une petite zone ?", "non", "", "« oui » : de 1 à 3 éléments, 10 m² environ au plus ; la règle, plus favorable, garde la plus faible valeur. En cas de doute : non.", "General")
    ws["B5"].fill = ws["B6"].fill = FOND_SAISIE
    dv = DataValidation(type="list", formula1='"oui,non"', allow_blank=False)
    ws.add_data_validation(dv)
    dv.add("B5")
    dv.add("B6")
    entete(ws, 7, ["2. Résultat", "valeur", "unité", "d'où vient ce nombre"])
    ligne(8, "n", "Carottes retenues", f"=SUMPRODUCT(--{pos})", "", "écartées : acier dans la carotte, ou élancement hors de 1 à 2", "0")
    ligne(9, "ec", "Carottes écartées", f'=COUNTIF($M${l0}:$M${l1},"écartée*")', "", "la raison est écrite à droite de chaque carotte", "0")
    ligne(10, "fm", "Moyenne", f"=IF({c('n')}=0,0,SUM({v})/{c('n')})", "MPa", "résistances en place fc,is, colonne L")
    ligne(11, "s1", "Écart type mesuré", f"=IF({c('n')}<2,0,SQRT(SUMPRODUCT({pos}*({v}-{c('fm')})^2)/({c('n')}-1)))", "MPa", "sur n − 1", "0.00")
    ligne(12, "s", "Écart type retenu", f"=MAX({c('s1')},0.08*{c('fm')})", "MPa", "au moins 8 % de la moyenne", "0.00")
    ligne(13, "mini", "Plus faible valeur", f"=IF({c('n')}=0,0,_xlfn.AGGREGATE(15,6,{v}/{pos},1))", "MPa", "")
    ligne(14, "disp", "Dispersion (max − min) / moyenne", f"=IF({c('n')}=0,0,(MAX({v})-{c('mini')})/{c('fm')})", "", "sous 8 carottes, au-delà de 15 % la série est douteuse", "0.0%")
    ligne(15, "kn", "Coefficient kn", f"=IF({c('n')}<2,0,IF({c('n')}>=30,1.73,IF({c('n')}>=20,1.76,IF({c('n')}>=16,1.81,IF({c('n')}>=12,1.87,IF({c('n')}>=10,1.92,IF({c('n')}>=8,2,_xlfn.T.INV(0.95,{c('n')}-1)*SQRT(1+1/{c('n')}))))))))", "",
          f"NF EN 13791 dès 8 carottes ; en dessous, {f('eq-kn')}, hors norme", "0.00")
    ligne(16, "M", "Marge M sur la plus faible valeur", f"=IF({c('mini')}>=20,4,IF({c('mini')}>=16,3,IF({c('mini')}>=12,2,1)))", "MPa", "4 dès 20 MPa ; 3 de 16 à 20 ; 2 de 12 à 16 ; 1 en dessous", "0")
    ligne(17, "fis", "Résistance caractéristique en place, fck,is", f"=IF({c('n')}<3,0,IF({c('n')}>=8,MIN({c('fm')}-{c('kn')}*{c('s')},{c('mini')}+{c('M')}),IF(AND({c('pz')}=\"oui\",{c('disp')}<=0.15),{c('mini')},{c('fm')}-{c('kn')}*{c('s')})))", "MPa",
          f"dès 8 carottes : {f('eq-fckis')} ; de 3 à 7 : fm − kn s, hors norme ; petite zone : plus faible valeur, si dispersion ≤ 15 %", fort=True)
    ligne(18, "fck", "Résistance caractéristique, fck", f"={c('fis')}/0.85", "MPa", "fck = fck,is / 0,85", fort=True)
    ligne(19, "cl", "Valeur à retenir : classe au-dessous", f"=IF({c('fck')}<12,0,LOOKUP({c('fck')},{{12,16,20,25,30,35,40,45,50}}))", "MPa", "NF EN 1992-1-1, tableau 3.1. À recopier dans Dallage, Dalle_poutres ou Poutrelles, ligne fck. 0 : béton trop faible ou série trop courte", "0", fort=True)
    ligne(20, "avis", "Avis sur la série", f'=IF({c("n")}<3,"NOK",IF({c("n")}>=8,"OK",IF(AND({c("pz")}="oui",{c("disp")}<=0.15),"petite zone","NOK")))', "", "", "General", fort=True)
    ws["D20"] = (f'=IF({c("n")}<3,"Moins de 3 carottes : aucun calcul possible. Retourner carotter.",IF({c("n")}>=8,"Effectif suffisant pour la norme (8 au moins).",IF(AND({c("pz")}="oui",{c("disp")}<=0.15),'
                 '"De 3 à 7 carottes, peu dispersées : admis pour une petite zone. Prélever 8 carottes dès que possible.","Moins de 8 carottes : résultat hors norme, bon pour décider mais pas pour un rapport. Prélever d\'autres carottes.")))')
    rouge_si(ws, "B20", 'B20="NOK"')
    ws.cell(22, 1, "Lire aussi : une seule sorte de béton par série (même coulage, même ouvrage). Granulat de plus du tiers du diamètre : carotte à écarter.").font = Font(name=POLICE, size=9, color=GRIS)
    entete(ws, 24, ["3. Carottes", "votre série", "", "", "", "fil rouge", "", "", "calcul"])
    entete(ws, 25, ["Repère (libre)", "diamètre", "longueur", "résistance fc", "acier dedans ?", "diamètre", "longueur", "résistance fc", "élancement", "K1", "K2", "fc,is en place", "Remarque"])
    for j, t in enumerate(["", "mm", "mm, à l'essai", "MPa, du labo", "oui ou non", "mm", "mm", "MPa", "L / Ø", f("eq-carotte"), "", "MPa ; 0 : écartée"], 1):
        ws.cell(26, j, t).font = Font(name=POLICE, size=8, color=GRIS)
        ws.cell(26, j).alignment = Alignment(wrap_text=True, vertical="top")
    ws.row_dimensions[26].height = 24
    ws.column_dimensions["M"].width = 44
    dv2 = DataValidation(type="list", formula1='"oui,non"', allow_blank=True)
    ws.add_data_validation(dv2)
    dv2.add(f"E{l0}:E{l1}")
    for i in range(n_max):
        l = l0 + i
        for col in (1, 2, 3, 4, 5):
            ws.cell(l, col).fill = FOND_SAISIE
        if i < len(INV["serie"]):
            for col, val in ((6, INV["diam"]), (7, INV["serie"][i]["l"]), (8, INV["serie"][i]["brute"])):
                ws.cell(l, col, val).font = Font(name=POLICE, color=BLEU)
        d_, L_, r_ = (f"IF({MON_CAS},{a}{l},{b}{l})" for a, b in (("B", "F"), ("C", "G"), ("D", "H")))
        ok = f"AND({MON_CAS},$B$5=\"oui\")"
        ws.cell(l, 9, f'=IF(OR({d_}=0,{L_}=0),"",{L_}/({d_}))')
        ws.cell(l, 10, f'=IF({r_}=0,"",IF({ok},1,IF({d_}=0,"",IF({r_}<=40,108.748/(-0.0003*({d_})^2+0.244*({d_})+78.898),106.358/(-0.0004*({d_})^2+0.2266*({d_})+81.368)))))')
        ws.cell(l, 11, f'=IF({r_}=0,"",IF({ok},1,IF(I{l}="","",0.18*I{l}+0.64)))')
        ws.cell(l, 13, f'=IF({r_}=0,"",IF(AND({MON_CAS},E{l}="oui"),"écartée : acier dans la carotte",IF({ok},"",IF(I{l}="","écartée : diamètre ou longueur manquant",IF(OR(I{l}<1,I{l}>2),"écartée : élancement hors de 1 à 2","")))))')
        ws.cell(l, 12, f'=IF(OR({r_}=0,LEFT(M{l},7)="écartée"),0,{r_}*J{l}*K{l})')
        for col, fmt in ((2, "0"), (3, "0"), (4, "0.0"), (6, "0"), (7, "0"), (8, "0.0"), (9, "0.00"), (10, "0.000"), (11, "0.000"), (12, "0.0;;0")):
            ws.cell(l, col).number_format = fmt
        for col in range(1, 14):
            x = ws.cell(l, col)
            x.border = Border(bottom=TRAIT)
            if col not in (6, 7, 8):
                x.font = Font(name=POLICE, size=9 if col == 13 else 10, color=GRIS if col == 13 else NOIR)
    ws.freeze_panes = "B4"
    B = INV["B"]
    ATT_CAROTTES[:] = [("Carottes", k, B[j]) for k, j in (("fm", "moyenne"), ("s", "s"), ("mini", "mini"), ("fis", "fck_is"), ("fck", "fck"))] + [("Carottes", "cl", FR.B["fck"])]
    return F, INV


ATT_CAROTTES = []


REFS = {}


# ==============================================================================================================
# Feuille Complements : chariots, pieds inégaux, ancrage des barres
# ==============================================================================================================
ATT_COMPLEMENTS = []


def complements(wb):
    """Trois tableaux à colonnes : cas du guide à gauche, colonnes jaunes à remplir à droite. Mêmes règles que complements.py."""
    J, K, Mq = lire("fil_rouge.json"), lire("complements.json"), FR.MACHINE
    ws = wb.create_sheet("Complements")
    ws.sheet_view.showGridLines = False
    for col, w in zip("ABCDEFGH", (62, 10, 17, 17, 17, 17, 17, 90)):
        ws.column_dimensions[col].width = w
    ws.cell(1, 1, "Chariots, pieds inégaux, ancrage des barres : ce que l'on oublie souvent").font = Font(name=POLICE, bold=True, size=13)
    ws.cell(2, 1, f'=IF({MON_CAS},"Planchers calculés : mon cas","Planchers calculés : fil rouge (pour changer : feuille Lisez-moi)")').font = Font(name=POLICE, size=9, color=GRIS)
    dD, dP, dN = (lambda k: X("Dallage", k)), (lambda k: X("Dalle_poutres", k)), (lambda k: X("Poutrelles", k))
    F = Feuille.__new__(Feuille)
    F.ws, F.ref = ws, {}
    L_, etat = {}, dict(l=4, libres="", garde="")
    q_ = lambda t: t.replace('"', '""')                                                                          # noqa: E731

    def titre(t, noms=None, libres="", garde=""):
        l = etat["l"]
        if noms:
            etat.update(libres=libres, garde=garde)
        entete(ws, l, [t, "unité", *(noms or [""] * 5), "Aide, ou explication si NOK"])
        for c in libres:
            ws[f"{c}{l}"].fill = FOND_SAISIE
        ws.row_dimensions[l].height = 28
        etat["l"] += 1

    def rang(cle, libelle, unite, aide, formule=None, valeurs=None, fmt="0.00", nok=None):
        """nok : explication ; la ligne est alors un taux, avec son verdict."""
        k = L_[cle] = etat["l"]
        ws.cell(k, 1, libelle).font = Font(name=POLICE, bold=bool(nok))
        ws.cell(k, 2, "taux" if nok else unite).font = Font(name=POLICE, color=GRIS, size=9)
        for i, c in enumerate("CDEFG"):
            x, libre = ws[f"{c}{k}"], c in etat["libres"]
            if formule:
                x.value = f'=IF({c}${L_[etat["garde"]]}>0,{formule(lambda n, c=c: f"{c}${L_[n]}")},"")'
                F.ref[f"{cle}_{c}"] = f"${c}${k}"
            else:
                x.value = valeurs[i]
                x.fill = FOND_SAISIE if libre else PatternFill()
            x.font = Font(name=POLICE, bold=bool(nok), color=NOIR if formule or libre else BLEU)
            x.number_format, x.alignment, x.border = TAUX if nok else fmt, Alignment(horizontal="right"), Border(bottom=TRAIT)
            if nok:
                x.fill = FOND_RESULTAT
                VERDICTS.setdefault("Complements", []).append(f"${c}${k}")
                rouge_si(ws, f"{c}{k}", f"AND(ISNUMBER({c}{k}),{c}{k}>1)")
        assert len(aide) < 250 and len(nok or "") < 250, cle
        h = ws.cell(k, 8, f'=IF(COUNTIF(C{k}:G{k},">1")>0,"{q_(nok)}","{q_(aide)}")' if nok else aide)
        h.font, h.alignment = Font(name=POLICE, size=9, italic=bool(nok), color=GRIS), Alignment(wrap_text=True, vertical="top")
        if max(len(aide), len(nok or "")) > 105:
            ws.row_dimensions[k].height = 26
        etat["l"] += 1

    H, Deq, sl, Lsb = dD("H"), dD("Deq"), dD("slim"), dD("Lsb")
    L, Lp, gG, gQ, MR, MRt = (dP(k) for k in ("L", "Lp", "gG", "gQ", "MRd_d", "MRt"))
    mt, mr = (lambda x: interp_M(x, "S")), (lambda x: interp_M(x, "T"))
    MGp, MGq = f"{gG}*{dP('gp')}*{Lp}^2/8", f"{gQ}*{dP('qp')}*{dP('e')}*{Lp}^2/8"
    Vg, Vq = f"{gG}*{dP('gp')}*{Lp}/2", f"{gQ}*{dP('qp')}*{dP('e')}*{Lp}/2"

    def bord(Qe):
        return (f"6*MAX(IF({Qe}<={dD('Qsb')},{Qe}*{Lsb}/(3*{H}+{Lsb})/2,{dD('Qsb')}*{Lsb}/(3*{H}+{Lsb})/2+0.2*({Qe}-{dD('Qsb')})),0.32*{Qe})/{H}^2/1000/{sl}")

    def largeur(Q, dec, am, ml, xf):
        """Largeur de dalle pour une file : flexions porteuse et transversale égalisées, comme à la feuille Charges."""
        C0 = f"({Q}/(8*{am}*{MRt}))"
        K0 = f"({C0}*({dec}+{am})+{dP('MG')}/{MR})"
        return f"MIN({dec}+{am}+2*{xf}*(1-{xf}/{L}),({K0}+SQRT({K0}^2+4*{C0}*{Q}*{ml}/{MR}))/(2*{C0}))"

    def flexion(Q, dec, am, ml, b):
        return f"MAX(({dP('MG')}+{Q}*{ml}/{b})/{MR},{Q}/(8*{am}*{MRt})*({b}-{dec}-{am}))"

    # ---- 1. Chariots -------------------------------------------------------------------------------------------------
    fl = K["chariots"]
    v = lambda k: [c[k] for c in fl] + [None, None]                                                              # noqa: E731
    p = lambda x: [x] * 5                                                                                        # noqa: E731
    titre("1. Chariot élévateur : le décrire (remplir l'essieu et la voie dans une colonne jaune)",
          [f"{c['nom']}, levée {c['levee']} kN" for c in fl] + ["Chariot 1", "Chariot 2"], "FG", "Qk")
    rang("Qk", "Charge de l'essieu le plus chargé, chariot en charge", "kN", "plaque ou notice du constructeur ; à défaut, classes FL 1 à FL 6 de l'EN 1991-1-1, tableau 6.6 : 26, 40, 63, 90, 140, 170 kN", valeurs=v("essieu"), fmt="0.0")
    rang("voie", "Voie : écart des deux roues de l'essieu", "m", "tableau 6.5 : 0,85 ; 0,95 ; 1,00 ; 1,20 ; 1,50 ; 1,80 m", valeurs=v("voie"))
    rang("phi", "Majoration sur un plancher (mezzanine, poutrelles)", "", "EN 1991-1-1, 6.3.2.3 : 1,4 pour des pneumatiques, 2 pour des bandages pleins", valeurs=p(K["phi"]))
    rang("Ct", "Majoration sur un dallage : trafic", "", "DTU 13.3 (2005), 6.2.1 : 1 occasionnel, 1,2 stockage courant, 1,4 intense", valeurs=p(K["Ct"]))
    rang("dy", "Majoration sur un dallage : effet dynamique", "", "DTU 13.3 (2005), 6.2.2", valeurs=p(K["dyn_dtu"]))
    rang("dj", "Distance de l'axe d'une roue au joint", "m", "0,10 : roue de 20 cm au ras du joint", valeurs=p(0.10))
    rang("pic1", "Pointe sous la roue : éléments finis rapportés à la formule du DTU", "", "mesurée sur le dallage du guide, surface de 20 × 20 cm : un ordre de grandeur ; 1 pour s'en tenir au DTU", valeurs=p(round(K["pic"], 4)))
    titre("Chariot : résultats")
    rang("R", "Une roue sur le dallage, majorations comprises", "kN", "", lambda g: f"{g('Qk')}/2*{g('Ct')}*{g('dy')}", fmt="0.0")
    rang("xv", "Voie, en Deq", "", "", lambda g: f"{g('voie')}/{Deq}", fmt="0.000")
    rang("cc", "Dallage : roue au centre d'un panneau", "", "Le chariot passe au centre des panneaux.",
         lambda g: f"6*{g('R')}/8*(MAX(1+{mt(g('xv'))},1+{mr(g('xv'))})+{g('pic1')}-1)/{H}^2/1000/{sl}",
         nok="Une roue suffit à dépasser la limite, même loin des joints. Prendre un chariot plus léger, imposer un trajet, ou refaire le dallage plus épais.")
    Qeb = lambda g, om: f"((1-{om})*{g('R')}*MAX(0,1-{g('dj')}/{Lsb})*MAX(1,12*{H}/(6*{H}+{g('voie')})))"          # noqa: E731
    rang("cbs", "Dallage : roue au bord d'un joint scié (conjugué)", "", "Le joint scié partage la roue avec le panneau voisin.", lambda g: bord(Qeb(g, 0.5)),
         nok="Le joint s'usera et s'épaufrera sous les passages. Goujonner, ou changer de chariot.")
    rang("cbl", "Dallage : roue au bord d'un arrêt de coulage lisse", "", "Le bord porte la roue seul.", lambda g: bord(Qeb(g, 0)),
         nok="Le bord porte la roue seul et se fissurera. Goujonner l'arrêt là où le chariot le franchit, ou interdire le passage.")

    def ang(g, om):
        d1, d2 = f"({g('dj')}*SQRT(2))", f"SQRT({g('dj')}^2+({g('dj')}+{g('voie')})^2)"
        Qe = f"((1-{om})*{g('R')}*(MAX(0,1-{d1}/{Lsb})+MAX(0,1-{d2}/{Lsb})))"
        de = lambda d: f"IF({d}<{Lsb},MIN(1,MAX(0,1-1.64*SQRT({d}/{Deq}))),0)"                                    # noqa: E731
        return f"6*IF({Qe}<={dD('Qsa')},{Qe}/2,{dD('Qsa')}/2+(1-{om})*{g('R')}*(1-{dD('Qsa')}/{Qe})/2*({de(d1)}+{de(d2)}))/{H}^2/1000/{sl}"
    rang("cas", "Dallage : roue dans un angle de joints sciés", "", "L'angle conjugué tient.", lambda g: ang(g, 0.5),
         nok="Même conjugué, l'angle casse sous cette roue. Chariot plus léger, ou trajet loin des croisements.")
    rang("cal", "Dallage : roue dans un angle d'arrêts lisses", "", "L'angle tient, sans grande marge : c'est le point faible.", lambda g: ang(g, 0),
         nok="L'angle n'est tenu que d'un côté : il cassera sous les passages. Goujonner les arrêts, ou écarter le chariot de ces croisements.")
    ame = f"(0.2+2*({dP('h')}+{dP('hc')}))"
    P = lambda g: f"({gQ}*{g('phi')}*{g('Qk')})"                                                                  # noqa: E731
    rang("cb", "Mezzanine : largeur de dalle retenue sous l'essieu", "m", "essieu parallèle aux poutres, au milieu de la dalle", lambda g: largeur(P(g), g("voie"), ame, f"({L}/4)", f"({L}/2)"), fmt="0.000")
    rang("cd", "Mezzanine : dalle, flexion", "", "La dalle porte l'essieu, sans stockage à côté.", lambda g: flexion(P(g), g("voie"), ame, f"({L}/4)", g("cb")),
         nok="La dalle plie trop sous l'essieu : pas de chariot sur la mezzanine.")
    rang("cp", "Mezzanine : poutre, flexion, plancher vide", "", "La poutre porte l'essieu si le plancher est vide autour.", lambda g: f"({MGp}+{P(g)}*{Lp}/4)/{dP('MRd_p')}",
         nok="La poutre plie trop, même plancher vide : pas de chariot sur la mezzanine.")
    rang("cq", "Mezzanine : poutre, flexion, avec le stockage actuel", "", "Stockage actuel : feuille Dalle_poutres.", lambda g: f"({MGp}+{MGq}+{P(g)}*{Lp}/4)/{dP('MRd_p')}",
         nok="Le chariot s'ajoute au stockage en place et la poutre dépasse sa limite. Un chariot n'entre pas sur ce plancher tant qu'il est chargé.")
    rang("cv", "Mezzanine : poutre, tranchant, essieu à 0,50 m du poteau", "", "Avec le stockage actuel. Les cadres suffisent.", lambda g: f"({Vg}+{Vq}+{P(g)}*({Lp}-0.5)/{Lp})/{dP('VRdp')}",
         nok="Cisaillement près du poteau : rupture brutale. Pas de chariot.")
    rang("cn", "Poutrelles : flexion, une roue par poutrelle", "", "La poutrelle porte la roue à elle seule.", lambda g: f"({dN('MG')}+{P(g)}/2*{dN('L')}/4)/{dN('MRdu')}",
         nok="La poutrelle casse sous une seule roue. Aucun chariot sur ce plancher.")
    rang("cw", "Poutrelles : effort tranchant", "", "Le cisaillement passe.", lambda g: f"({dN('gG')}*{dN('g')}*{dN('chi')}*{dN('L')}/2+{P(g)}/2)/{dN('VRd')}",
         nok="La poutrelle se cisaille près du mur, sans prévenir. Aucun chariot sur ce plancher.")

    # ---- 2. Pieds inégaux ----------------------------------------------------------------------------------------------
    etat["l"] += 1
    ps = [K["pieds"][k]["pieds"] for k in ("egaux", "demi", "diagonale")]
    titre("2. Machine dont les pieds ne portent pas pareil : la décrire", ["Quatre pieds égaux", "Une diagonale trois fois plus chargée", "Deux pieds en diagonale", "Machine 1", "Machine 2"], "FG", "q1")
    aides = ("premier pied, celui à remplir d'abord ; pesé au vérin ou au peson, non pondéré", "de l'autre côté dans le sens des poutres ; vide s'il n'existe pas", "de l'autre côté dans le sens de la dalle ; vide s'il n'existe pas", "en diagonale du premier")
    for i in range(4):
        rang(f"q{i + 1}", f"Pied {i + 1}", "kN", aides[i], valeurs=[t[i] for t in ps] + [None, None], fmt="0.0")
    rang("a", "Écart des pieds dans le sens de la portée de la dalle", "m", "entre les pieds 1 et 3", valeurs=[Mq["entraxe_court"]] * 3 + [None, None])
    rang("b", "Écart des pieds le long des poutres", "m", "entre les pieds 1 et 2", valeurs=[Mq["entraxe_long"]] * 3 + [None, None])
    rang("bp", "Côté de la platine", "m", "platine carrée", valeurs=p(Mq["platine"]))
    rang("kd", "Majoration si la machine bouge", "", "1 : immobile. Sinon, valeur du constructeur ; essayer 1,2 ou 1,4 montre la marge", valeurs=p(1.0))
    rang("pic2", "Pointe sous la platine : éléments finis rapportés à la formule du DTU", "", "vaut pour une platine de 20 × 20 cm ; plus large, la pointe baisse", valeurs=p(round(K["pic"], 4)))
    titre("Pieds inégaux : résultats")
    rang("xa", "Écarts, en Deq : sens de la dalle", "", "", lambda g: f"{g('a')}/{Deq}", fmt="0.000")
    rang("xb", "Écarts, en Deq : sens des poutres", "", "", lambda g: f"{g('b')}/{Deq}", fmt="0.000")
    rang("xd", "Écarts, en Deq : diagonale", "", "", lambda g: f"SQRT({g('xa')}^2+{g('xb')}^2)", fmt="0.000")
    for i, (na, nb_, nd) in enumerate(((3, 2, 4), (4, 1, 3), (1, 4, 2), (2, 3, 1)), start=1):
        def moment(g, i=i, na=na, nb_=nb_, nd=nd):
            xa, xb, xd = g("xa"), g("xb"), g("xd")
            A_, B_, D_ = f"IF({xa}>0,{g(f'q{na}')},0)", f"IF({xb}>0,{g(f'q{nb_}')},0)", f"IF({xa}*{xb}>0,{g(f'q{nd}')},0)"
            d2 = f"MAX({xd},1E-9)^2"
            kx = f"({g(f'q{i}')}+{A_}*({mt(xa)})+{B_}*({mr(xb)})+{D_}*(({mt(xd)})*{xa}^2+({mr(xd)})*{xb}^2)/{d2})"
            ky = f"({g(f'q{i}')}+{A_}*({mr(xa)})+{B_}*({mt(xb)})+{D_}*(({mr(xd)})*{xa}^2+({mt(xd)})*{xb}^2)/{d2})"
            kxy = f"({D_}*(({mt(xd)})-({mr(xd)}))*{xa}*{xb}/{d2})"
            return f"(({kx}+{ky})/2+SQRT((({kx}-{ky})/2)^2+{kxy}^2)+({g('pic2')}-1)*{g(f'q{i}')})/8"
        rang(f"m{i}", f"Dallage : moment sous le pied {i}, pointe comprise", "kN·m/m", "", moment)
    rang("pc", "Dallage : le pied le plus sévère, au centre d'un panneau", "", "Le dallage porte la machine, loin des joints.",
         lambda g: f"6*{g('kd')}*MAX({g('m1')},{g('m2')},{g('m3')},{g('m4')})/{H}^2/1000/{sl}",
         nok="Un pied trop chargé fend le dallage. Régler et peser chaque pied, élargir les platines, ou poser la machine sur un massif.")
    amp = lambda g: f"({g('bp')}+2*({dP('h')}+{dP('hc')}))"                                                       # noqa: E731
    ml = lambda g: f"IF({g('a')}>0,({L}-{g('a')})/2,{L}/4)"                                                       # noqa: E731
    xf = lambda g: f"IF({g('a')}>0,({L}-{g('a')})/2,{L}/2)"                                                       # noqa: E731
    Qf = lambda g: f"({gQ}*{g('kd')}*{g('Fm')})"                                                                  # noqa: E731
    Qs = lambda g: f"({gQ}*{g('kd')}*MAX({g('q1')},{g('q2')},{g('q3')},{g('q4')}))"                               # noqa: E731
    rang("Fm", "Mezzanine : la file de pieds la plus chargée", "kN", "comptée des deux côtés : prudent", lambda g: f"MAX({g('q1')}+{g('q2')},{g('q3')}+{g('q4')})", fmt="0.0")
    rang("de", "Mezzanine : longueur de cette file", "m", "nulle si un seul pied porte", lambda g: f"IF(OR({g('q1')}*{g('q2')}>0,{g('q3')}*{g('q4')}>0),{g('b')},0)")
    rang("bf", "Mezzanine : largeur de dalle, file entière", "m", "", lambda g: largeur(Qf(g), g("de"), amp(g), ml(g), xf(g)), fmt="0.000")
    rang("bs", "Mezzanine : largeur de dalle, un pied seul", "m", "", lambda g: largeur(Qs(g), "0", amp(g), ml(g), xf(g)), fmt="0.000")
    egal = lambda g: f"AND({g('q1')}={g('q2')},{g('q1')}={g('q3')},{g('q1')}={g('q4')})"                         # noqa: E731
    rang("pd", "Mezzanine : dalle, flexion", "", "La dalle porte la machine en flexion ; vérifier aussi la flèche (feuille Dalle_poutres).",
         lambda g: f"MAX({flexion(Qf(g), g('de'), amp(g), ml(g), g('bf'))},IF({egal(g)},0,{flexion(Qs(g), '0', amp(g), ml(g), g('bs'))}))",
         nok="La dalle voit chaque pied. Caler et peser les pieds, ou porter la machine par un châssis de poutre à poutre.")
    x1, x2 = (lambda g: f"(({L}-{g('a')})/2)"), (lambda g: f"(({L}+{g('a')})/2)")
    y1 = lambda g: f"(({Lp}-{g('b')})/2)"                                                                         # noqa: E731
    for c, u1, u2, nom in (("g", lambda g: f"({L}-{x1(g)})", lambda g: f"({L}-{x2(g)})", "côté pieds 1 et 2"), ("d", x1, x2, "côté pieds 3 et 4")):
        for j, (i1, i2) in enumerate(((1, 3), (2, 4)), start=1):
            rang(f"P{c}{j}", f"Poutre {nom} : charge {j}, à l'ELU", "kN", "",
                 lambda g, u1=u1, u2=u2, i1=i1, i2=i2: f"{gQ}*{g('kd')}*({g(f'q{i1}')}*{u1(g)}+{g(f'q{i2}')}*{u2(g)})/{L}", fmt="0.0")

    def mpoutre(g, c):
        P1, P2, w = g(f"P{c}1"), g(f"P{c}2"), f"({gG}*{dP('gp')})"
        Ra = f"({w}*{Lp}/2+({P1}*({Lp}-{y1(g)})+{P2}*{y1(g)})/{Lp})"
        x = f"MIN({Lp}-{y1(g)},MAX({y1(g)},({Ra}-{P1})/{w}))"
        return f"({Ra}*{x}-{w}*({x})^2/2-{P1}*({x}-{y1(g)}))"
    rang("pp", "Mezzanine : poutre la plus chargée, flexion, plancher vide", "", "La poutre voit surtout la somme des pieds.", lambda g: f"MAX({mpoutre(g, 'g')},{mpoutre(g, 'd')})/{dP('MRd_p')}",
         nok="La poutre plie trop. Alléger, écarter la machine du milieu de la poutre, ou poser deux étais (feuille Etais).")

    # ---- 3. Ancrage ----------------------------------------------------------------------------------------------------
    etat["l"] += 1
    A_ = K["ancrage"]
    qpres = lire("mezzanine.json")["q_present"]
    titre("3. Barres du bas de la poutre, sur le poteau : les décrire", ["4 barres, presse, plancher vide", "4 barres, presse et stockage", "2 barres, presse, plancher vide", "2 barres, presse et stockage", "Ma poutre"], "G", "nb")
    rang("nb", "Barres du bas qui arrivent jusqu'au poteau", "", "comptées au scanner en sous-face, à 50 cm du poteau, et non à mi-portée", valeurs=[4, 4, 2, 2, None], fmt="0")
    rang("fi", "Diamètre de ces barres", "mm", "barres à haute adhérence ; ces formules ne valent pas pour des barres lisses", valeurs=[20, 20, 20, 20, None], fmt="0")
    rang("cr", "Bout des barres : 0 droit, 1 crosse", "", "crosse vue à la découverte ou au plan ; dans le doute, 0", valeurs=p(0), fmt="0")
    rang("ap", "Largeur du poteau, dans le sens de la poutre", "m", "", valeurs=[A_["poteau"]] * 4 + [None])
    rang("en", "Béton laissé au bout des barres", "m", "3 cm supposés", valeurs=p(A_["enrob"]))
    rang("qa", "Stockage autour, sur tout le plancher", "kN/m²", "non pondéré", valeurs=[0, qpres, 0, qpres, None])
    rang("Ra", "Machine : part de sa charge qui descend sur ce poteau", "kN", "non pondérée ; presse centrée sur la travée : un pied", valeurs=[Mq["Q"]] * 4 + [None], fmt="0.0")
    titre("Ancrage : résultats")
    fyd = dP("fyd")
    rang("V", "Effort tranchant à l'appui, ELU", "kN", "pris à l'axe du poteau : prudent", lambda g: f"{Vg}+{gQ}*{g('qa')}*{dP('e')}*{Lp}/2+{gQ}*{g('Ra')}", fmt="0.0")
    rang("fb", "Adhérence de calcul", "MPa", f"barres du bas ; {f('eq-db-lbd')}", lambda g: f"2.25*0.7*0.3*{dP('fck')}^(2/3)/{dP('gc')}")
    lbd = lambda g, s: f"MAX(IF({g('cr')}=1,0.7,1)*{g('fi')}/4000*{s}/{g('fb')},0.3*{g('fi')}/4000*{fyd}/{g('fb')},{g('fi')}/100,0.1)"        # noqa: E731
    sig = lambda g, cot: f"({g('V')}*{cot}/2/({g('nb')}*PI()*{g('fi')}^2/4)*1000)"                                # noqa: E731
    rang("l25", "Longueur nécessaire, cot θ = 2,5", "m", "bielles les plus couchées : les barres tirent le plus", lambda g: lbd(g, sig(g, "2.5")), fmt="0.000")
    rang("cot", "Bielles les plus droites que les cadres permettent : cot θ", "", "entre 1 et 2,5 ; suppose les cadres relevés justes", lambda g: f"MIN(2.5,MAX(1,2.5*{g('V')}/{dP('VRds')}))")
    rang("s", "Contrainte des barres sur l'appui", "MPa", f"effort à ancrer : {f('eq-db-fe')}", lambda g: sig(g, g("cot")), fmt="0")
    rang("lb", "Longueur nécessaire, avec ces bielles", "m", "au moins 0,3 fois la longueur de référence, 10 diamètres et 10 cm", lambda g: lbd(g, g("s")), fmt="0.000")
    rang("ld", "Longueur disponible", "m", "", lambda g: f"{g('ap')}-{g('en')}", fmt="0.000")
    rang("tl", "Longueur d'ancrage", "", "Le béton tient les barres sur le poteau.", lambda g: f"IF({g('ld')}>0,{g('lb')}/{g('ld')},99)",
         nok="Les barres peuvent glisser hors du poteau. Vérifier leur nombre et leur crosse par une découverte ; sinon alléger, ou étayer près de l'appui.")
    rang("tq", "Un quart des aciers de travée au moins sur l'appui", "", "NF EN 1992-1-1, 9.2.1.4 (1), valeur recommandée ; aciers de travée : feuille Dalle_poutres.", lambda g: f"0.25*{dP('As_p')}*100/({g('nb')}*PI()*{g('fi')}^2/4)",
         nok="Trop peu d'acier arrive au poteau. Chercher les barres manquantes au scanner avant tout calcul.")
    ws.freeze_panes = "C4"

    att = []
    for c, r in zip("CDE", fl):
        att += [(f"{k}_{c}", r[n]) for k, n in (("R", "roue_dallage"), ("cc", "centre_ef"), ("cbs", "bord_scie"), ("cbl", "bord_lisse"), ("cas", "angle_scie"), ("cal", "angle_lisse"),
                                               ("cd", "dalle"), ("cp", "poutre"), ("cq", "poutre_charge"), ("cv", "poutre_V"), ("cn", "poutrelle"), ("cw", "poutrelle_V"))]
    for c, k in zip("CDE", ("egaux", "demi", "diagonale")):
        r = K["pieds"][k]
        att += [(f"pc_{c}", r["centre_ef"]), (f"pd_{c}", r["dalle"]), (f"pp_{c}", r["poutre"])]
    for c, k, n in (("C", "presse", "4"), ("D", "presse_autour", "4"), ("E", "presse", "2"), ("F", "presse_autour", "2")):
        r = A_["cas"][k]
        att += [(f"V_{c}", r["V"]), (f"l25_{c}", r[n]["raide"]["lbd"]), (f"lb_{c}", r[n]["doux"]["lbd"]), (f"cot_{c}", r[n]["doux"]["cot"]), (f"tl_{c}", r[n]["doux"]["taux"])]
    ATT_COMPLEMENTS[:] = [("Complements", k, val, 2e-3) for k, val in att]
    return F, J


def construire(saisies=None):
    """Le classeur en mémoire. saisies : {(feuille, clé): (valeur, origine)} écrites dans la colonne « Votre cas » (dossier.py)."""
    wb = Workbook()
    notice(wb)
    tableaux(wb)
    profils(wb)
    for fonction in (dallage, dalle_poutres, poutrelles, etais, murs, poteaux, portance, charges, complements, carottes, comparaison):
        F, _ = fonction(wb)
        REFS[F.ws.title] = F.ref
    ordre = ["Lisez-moi", "Charges", "Complements", "Carottes", "Dallage", "Dalle_poutres", "Etais", "Etais_courbes", "Feu", "Poteaux", "Poteaux_axes", "Interaction", "Poutrelles", "Murs", "Portance", "Comparaison", "Tableaux"]
    assert sorted(ordre) == sorted(wb.sheetnames)
    wb._sheets = [wb[n] for n in ordre]
    bilan(wb)
    for ws in wb:                                          # impression : une page de large, paysage
        ws.page_setup.orientation, ws.page_setup.paperSize = "landscape", 9
        ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = 1, 0
        ws.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)
    for ws in wb:                                        # impression : A4 paysage, une page de large
        ws.page_setup.orientation, ws.page_setup.paperSize = "landscape", 9
        ws.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)
        ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = 1, 0
    from openpyxl.workbook.properties import CalcProperties
    wb.calculation = CalcProperties(fullCalcOnLoad=True)
    for (feuille, cle), (valeur, origine) in (saisies or {}).items():
        c = wb[feuille][REFS[feuille][cle].replace("$C$", "E") if feuille != "Charges" else cle]
        c.value = valeur
        if origine:
            c.comment = Comment(f"Relevé : {origine}", "relevé")
    if saisies:
        wb["Lisez-moi"]["B4"] = "mon cas"
    return wb


def main():
    wb = construire()
    SORTIE.parent.mkdir(exist_ok=True)
    wb.save(SORTIE)
    print("écrit", SORTIE.relative_to(PROJET))
    # Recalcul de contrôle : LibreOffice (sans interface) recalcule une copie convertie ; le fichier livré, lui, demande à
    # Excel de tout recalculer à l'ouverture (fullCalcOnLoad).
    import shutil
    import tempfile
    soffice = shutil.which("soffice") or r"C:\Program Files\LibreOffice\program\soffice.exe"
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / "source.xlsx"
        shutil.copy(SORTIE, src)
        out = Path(tmp) / "recalc"
        r = subprocess.run([soffice, "--headless", "--norestore", f"-env:UserInstallation=file:///{tmp.replace(chr(92), '/')}/profil",
                            "--convert-to", "xlsx:Calc MS Excel 2007 XML", "--outdir", str(out), str(src)],
                           capture_output=True, text=True, timeout=300)
        copie = out / "source.xlsx"
        if not copie.exists():
            raise SystemExit("LibreOffice n'a pas produit de copie recalculée : " + r.stderr)
        erreurs = erreurs_formules(copie)
        if erreurs:
            raise SystemExit(f"erreurs de formule : {erreurs[:20]}")
        print("recalcul LibreOffice : aucune erreur de formule")
        pire = 0
        trop, n_ctrl = [], 0
        exporter_comparaison(copie)
        for feuille, cle, v, val, e, tol in controle(copie):
            pire, n_ctrl = max(pire, e), n_ctrl + 1
            if e > tol:
                trop.append((feuille, cle, v, val))
            print(f"  {feuille:14s} {cle:16s} Excel {v:12.5f}  programme {val:12.5f}  écart {e:.2e}")
    print(f"{n_ctrl} contrôles ; écart relatif maximal : {pire:.2e}")
    if trop:
        raise SystemExit(f"écart supérieur à la tolérance : {trop}")


def erreurs_formules(chemin):
    from openpyxl import load_workbook
    wb = load_workbook(chemin, data_only=True)
    return [(ws.title, c.coordinate, c.value) for ws in wb for row in ws.iter_rows() for c in row
            if isinstance(c.value, str) and c.value.startswith("#")]

if __name__ == "__main__":
    main()
