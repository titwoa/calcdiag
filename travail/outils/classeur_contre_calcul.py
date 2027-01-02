"""Classeur de contre-calcul du site : refaire en une minute le résultat d'un logiciel ou d'un bureau d'études, et dire d'où vient l'écart.

Écrit web/public/classeurs/calcdiag_classeur-contre-calcul.xlsx, avec ses résultats enregistrés par LibreOffice.
Contrôle : des cas tirés au hasard, avec des erreurs connues dans les valeurs annoncées, sont comparés à un second calcul : les programmes de la note Python pour le bois et le béton, une intégration de la charge pour l'acier.
Usage : classeur_contre_calcul.py            écrit et contrôle
        classeur_contre_calcul.py graine=7   d'autres cas, sans écrire le classeur
"""
import csv, datetime, math, random, subprocess, sys, tempfile
from pathlib import Path
import openpyxl
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.datavalidation import DataValidation

RACINE = Path(__file__).resolve().parents[2]
EXEMPLES = RACINE / "travail/note_calcul-structure_python/exemples"
CIBLE = RACINE / "web/public/classeurs/calcdiag_classeur-contre-calcul.xlsx"
sys.path.insert(0, str(EXEMPLES))
JOUR = datetime.date(2027, 1, 2)                      # date de cette version : à changer avec son contenu
NB = 24
BLEU, JAUNE, GRIS, VERT, ORANGE, ZEBRE = (PatternFill("solid", fgColor=c) for c in ("1F4E79", "FFF2CC", "F2F2F2", "E2F0D9", "FCE4D6", "F7FAFC"))
TRAIT = Border(*[Side("thin", color="BFBFBF")] * 4)
BOIS = {"C18": (18, 3.4, 9000, 3.8), "C24": (24, 4, 11000, 4.2), "D24": (24, 3.7, 10000, 5.8)}      # fm, fv, E en MPa, comme le site ; poids moyen en kN/m³

# Rapport annoncé / recalculé : à partir de chaque seuil, la cause à chercher. X : rien de connu
X = "Écart à expliquer : comparer portée, charges, combinaison"
OUI = "Accord à 5 % près"
MILLE = "Unités : N et kN, ou Pa et kPa ?"
DIX = "Unités : daN (ou kg) et kN ?"
MAJ, NON_MAJ = "Charges majorées deux fois ?", "Charges non majorées ?"
COTE, DOUBLE = "Largeur portée d'un seul côté ?", "Largeur portée comptée deux fois ?"
ECARTS = {
    "Moment": [(0, X), (.0008, MILLE), (.0012, X), (.008, "Unités : daN (ou kg) et kN ?"), (.0115, X), (.095, "Unités : facteur 10 ?"), (.105, X), (.24, "Portée divisée par deux ?"), (.26, X), (.48, COTE), (.52, X), (.64, "Charges non majorées, ou bouts encastrés (pL²/12) ?"), (.77, X), (.95, OUI), (1.0500001, X), (1.3, MAJ), (1.55, X), (1.92, DOUBLE), (2.08, X), (3.84, "Console (pL²/2) au lieu de deux appuis ?"), (4.16, X), (9.5, "Unités : facteur 10 ?"), (10.5, X), (95, DIX), (105, X), (950, MILLE), (1050, X)],
    "Effort tranchant": [(0, X), (.0008, MILLE), (.0012, X), (.008, DIX), (.0115, X), (.095, "Unités : facteur 10 ?"), (.105, X), (.48, "Largeur portée d'un seul côté, ou portée divisée par deux ?"), (.52, X), (.64, NON_MAJ), (.77, X), (.95, OUI), (1.0500001, X), (1.3, MAJ), (1.55, X), (1.92, "Console, ou largeur portée comptée deux fois ?"), (2.08, X), (9.5, "Unités : facteur 10 ?"), (10.5, X), (95, DIX), (105, X), (950, MILLE), (1050, X)],
    "Flèche": [(0, X), (.0008, "Unités : m et mm ?"), (.0012, X), (.06, "Portée divisée par deux ?"), (.065, X), (.095, "Unités : cm et mm ?"), (.105, X), (.19, "Bouts encastrés (5 fois moins de flèche) ?"), (.21, X), (.48, COTE), (.52, X), (.62, "Fluage oublié (bois) ?"), (.85, X), (.95, OUI), (1.0500001, X), (1.3, "Charges majorées ? La flèche se calcule sans."), (1.55, X), (1.92, DOUBLE), (2.08, X), (9.2, "Console au lieu de deux appuis ?"), (9.9, X), (950, "Unités : m et mm ?"), (1050, X)],
    "Taux": [(0, "Comparer d'abord le moment, puis la résistance retenue"), (.84, "Module plastique (acier), ou résistance un peu plus haute ?"), (.94, "Comparer d'abord le moment, puis la résistance retenue"), (.95, OUI), (1.0500001, "Comparer d'abord le moment, puis la résistance retenue"), (95, "Taux écrit en % : le diviser par 100"), (105, "Comparer d'abord le moment, puis la résistance retenue")],
    "Charge": [(0, "Écart à expliquer : comparer couche par couche"), (.0008, MILLE), (.0012, "Écart à expliquer : comparer couche par couche"), (.64, "Solives ou cloisons oubliées ?"), (.95, OUI), (1.0500001, "Écart à expliquer : comparer couche par couche"), (1.3, "Charge déjà majorée ?"), (1.55, "Écart à expliquer : comparer couche par couche"), (95, "Unités : daN/m² (ou kg/m²) et kN/m² ?"), (105, "Écart à expliquer : comparer couche par couche"), (950, MILLE), (1050, "Écart à expliquer : comparer couche par couche")],
}


def style(c, gras=False, fond=None, blanc=False, cadre=True, droite=False, taille=10, nb=None):
    c.font = Font(name="Calibri", size=taille, bold=gras, color="FFFFFF" if blanc else "000000"); c.alignment = Alignment(wrap_text=True, vertical="center", horizontal="right" if droite else "left")
    if fond: c.fill = fond
    if cadre: c.border = TRAIT
    if nb: c.number_format = nb


class Feuille:
    """Cinq colonnes, une page A4 : saisie en jaune, calcul, comparaison."""
    def __init__(self, b, nom, titre, phrase):
        self.f = f = b.create_sheet(nom); self.r, self.cle = 1, {}; self.saisies = []; self.comparees = []
        for c, l in zip("ABCDE", (33, 14, 14, 11, 44)): f.column_dimensions[c].width = l
        f.sheet_view.showGridLines = False; f.page_setup.paperSize = 9; f.page_setup.orientation = "portrait"; f.page_setup.fitToWidth, f.page_setup.fitToHeight = 1, 1; f.sheet_properties.pageSetUpPr = openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
        f.print_options.horizontalCentered = True; f.page_margins.left = f.page_margins.right = .5
        self.large(titre, gras=True, taille=15, h=26); self.large(phrase, h=32); self.r += 1
        for l, v in (("Projet", "Maison d'exemple"), ("Élément", ""), ("Calcul contrôlé (logiciel, auteur)", ""), ("Date", "")):
            style(f.cell(self.r, 1, l)); f.merge_cells(start_row=self.r, end_row=self.r, start_column=2, end_column=5)
            for c in range(2, 6): style(f.cell(self.r, c), fond=JAUNE)
            f.cell(self.r, 2).value = v or None; self.r += 1
        self.r += 1

    def large(self, t, gras=False, fond=None, blanc=False, taille=10, h=None):
        self.f.merge_cells(start_row=self.r, end_row=self.r, start_column=1, end_column=5)
        for c in range(1, 6): style(self.f.cell(self.r, c), gras, fond, blanc, False, taille=taille)
        self.f.cell(self.r, 1).value = t
        if h: self.f.row_dimensions[self.r].height = h
        self.r += 1; return self.r - 1

    def titre(self, *t):
        for c in range(1, 6): style(self.f.cell(self.r, c, t[c - 1] if c <= len(t) else None), True, BLEU, True)
        self.r += 1

    def ligne(self, cle, nom, v, unite="", note="", saisie=False, nb="0.00", liste=None):
        f, r = self.f, self.r; style(f.cell(r, 1, nom)); style(f.cell(r, 2, v), fond=JAUNE if saisie else GRIS, droite=True, nb=nb); style(f.cell(r, 3, unite)); f.merge_cells(start_row=r, end_row=r, start_column=4, end_column=5)
        for c in (4, 5): style(f.cell(r, c))
        f.cell(r, 4).value = note or None
        if len(note) > 58: f.row_dimensions[r].height = 27
        if saisie:
            self.saisies.append(f"B{r}")
            d = DataValidation(type="list", formula1=liste, allow_blank=False) if liste else DataValidation(type="decimal", operator="greaterThanOrEqual", formula1="0", allow_blank=False)
            d.error, d.errorTitle, d.showErrorMessage = ("Choisir dans la liste." if liste else "Saisir un nombre positif ou nul."), "Valeur refusée", True; f.add_data_validation(d); d.add(f"B{r}")
        self.cle[cle] = f"$B${r}"; self.r += 1

    def calc(self, cle, nom, formule, unite="", note="", nb="0.00"):
        manque = " + ".join(f'({c}="")' for c in self.saisies).replace(" ", "")
        self.ligne(cle, nom, f'=IF({manque}>0,"",{formule.format(**self.cle)})', unite, note, nb=nb)

    def comparer(self, lignes):
        """lignes : clé du résultat, nom, unité, table des écarts, valeur annoncée de l'exemple"""
        f = self.f; self.r += 1; self.titre("Comparaison", "Recalculé", "Annoncé", "Rapport", "À chercher d'abord"); a = self.r
        for cle, nom, table, ex in lignes:
            r, n = self.r, LIGNES[table]; style(f.cell(r, 1, nom)); style(f.cell(r, 2, f"={self.cle[cle]}"), fond=GRIS, droite=True, nb="0.00"); style(f.cell(r, 3, ex), fond=JAUNE, droite=True, nb="0.00")
            style(f.cell(r, 4, f'=IF(OR(B{r}="",C{r}="",N(B{r})=0),"",C{r}/B{r})'), droite=True, nb="0.00"); style(f.cell(r, 5, f'=IF(D{r}="","",VLOOKUP(D{r},Écarts!{n},2,TRUE))'), True); f.row_dimensions[r].height = 27
            d = DataValidation(type="decimal", operator="greaterThanOrEqual", formula1="0", allow_blank=True); d.error, d.errorTitle, d.showErrorMessage = "Saisir un nombre positif, dans l'unité de la ligne.", "Valeur refusée", True; f.add_data_validation(d); d.add(f"C{r}"); self.r += 1
        z = self.r - 1; p = f"D{a}:E{z}"
        f.conditional_formatting.add(p, FormulaRule(formula=[f'$E{a}="{OUI}"'], fill=VERT)); f.conditional_formatting.add(p, FormulaRule(formula=[f'AND($D{a}<>"",$E{a}<>"{OUI}")'], fill=ORANGE))
        manque = "+".join(f'({c}="")' for c in self.saisies); self.r += 1
        r = self.large(f'=IF({manque}>0,"PAS DE CONCLUSION : une donnée manque",IF(COUNT(D{a}:D{z})=0,"CONCLUSION : saisir au moins une valeur annoncée",IF(COUNTIF(E{a}:E{z},"{OUI}")=COUNT(D{a}:D{z}),"CONCLUSION : accord sur "&COUNT(D{a}:D{z})&" valeur(s). Vérifier aussi les données : une portée fausse donne deux fois le même résultat.","CONCLUSION : "&COUNT(D{a}:D{z})-COUNTIF(E{a}:E{z},"{OUI}")&" écart(s) sur "&COUNT(D{a}:D{z})&" valeur(s). Commencer par la première case orange.")))', True, ORANGE, taille=11, h=34)
        f.conditional_formatting.add(f"A{r}:E{r}", FormulaRule(formula=[f'LEFT($A${r},19)="CONCLUSION : accord"'], fill=VERT)); self.lignes, self.conclusion = (a, z), r

    def fin(self, limites): self.r += 1; self.large("Non vérifié ici : " + limites, h=44); self.f.print_area = f"A1:E{self.r - 1}"


LIGNES = {}


def tables(b):
    """Feuilles des valeurs : catalogue, puis causes d'écart. Modifiables."""
    c, e = b.create_sheet("Catalogue"), b.create_sheet("Écarts"); lire = lambda n: list(csv.DictReader(open(EXEMPLES / f"catalogues/{n}.csv", encoding="utf-8")))
    c["A1"] = "Catalogue : ajouter une ligne en remplaçant une ligne existante. Profilés : ArcelorMittal. Poids : EN 1991-1-1, annexe A, sauf mention. Bois : valeurs du site."
    def table(f, col, titres, lignes, larg):
        for j, t in enumerate(titres): style(f.cell(3, col + j, t), True, BLEU, True); f.column_dimensions[f.cell(3, col + j).column_letter].width = larg[j]
        for i, l in enumerate(lignes):
            for j, v in enumerate(l): style(f.cell(4 + i, col + j, v), droite=not isinstance(v, str))
        return 3 + len(lignes)
    p = lire("profiles_acier"); m = lire("poids_volumiques")
    R = {"profils": table(c, 1, ("Profilé", "kg/m", "I, cm⁴", "W élastique, cm³"), [(x["profil"], float(x["kg_par_m"]), float(x["I_cm4"]), float(x["W_cm3"])) for x in p], (13, 9, 11, 17)),
         "bois": table(c, 6, ("Bois", "fm, MPa", "fv, MPa", "E, MPa", "kN/m³"), [(k, *v) for k, v in BOIS.items()], (9, 10, 10, 10, 9)),
         "poids": table(c, 12, ("Matériau", "kN/m³", "Source"), [(x["nom"], float(x["kN_par_m3"]), x["source"]) for x in m], (24, 9, 34))}
    c.column_dimensions["E"].width = c.column_dimensions["K"].width = 3; c.freeze_panes = "A4"
    e["A1"] = "Rapport annoncé / recalculé : à partir de chaque seuil, la cause à chercher d'abord. Ce sont des pistes, pas des preuves."; col = 1
    for nom, l in ECARTS.items():
        style(e.cell(2, col, nom), True, cadre=False); z = table(e, col, ("À partir de", "À chercher d'abord"), l, (11, 48)); a, q = e.cell(4, col).column_letter, e.cell(4, col + 1).column_letter; LIGNES[nom] = f"${a}$4:${q}${z}"; e.column_dimensions[e.cell(4, col + 2).column_letter].width = 3; col += 3
    return R


def ecrire(cible):
    b = openpyxl.Workbook(); b.remove(b.active); l = b.create_sheet("Lisez-moi"); R = tables(b); P = f"Catalogue!$A$4:$D${R['profils']}"; W = f"Catalogue!$F$4:$J${R['bois']}"; K = f"Catalogue!$L$4:$M${R['poids']}"; F = {}
    lst = lambda c, k: f"Catalogue!${c}$4:${c}${R[k]}"

    f = F["bois"] = Feuille(b, "Poutre bois", "Contre-calcul : poutre ou solive en bois", "Poutre sur deux appuis, charge répartie. Remplir les cases jaunes, puis recopier les valeurs du logiciel dans « Annoncé ».")
    f.titre("Données", "Valeur", "Unité", "Remarque"); s = dict(saisie=True)
    f.ligne("L", "Portée, entre appuis", 4.5, "m", **s); f.ligne("e", "Largeur de plancher portée", 2, "m", "Entraxe des solives, ou moitié de chaque côté de la poutre", **s); f.ligne("b", "Largeur b", 20, "cm", nb="0.0", **s); f.ligne("h", "Hauteur h", 22, "cm", nb="0.0", **s)
    f.ligne("cl", "Classe du bois", "C18", "", "Liste ; autre bois : feuille Catalogue", liste=lst("F", "bois"), **s); f.ligne("g", "Permanente g, sans la poutre", .67, "kN/m²", "Le poids de la poutre s'ajoute seul", **s); f.ligne("q", "Exploitation q", 1.5, "kN/m²", **s)
    f.ligne("km", "kmod", .8, "", "0,8 : local chauffé ou abrité, moyen terme ; 0,7 : stockage", **s); f.ligne("kd", "Fluage kdef", .6, "", "0,6 : local chauffé ; 0,8 : abri", **s); f.ligne("p2", "Part durable de q, ψ2", .3, "", "0,3 : logement, bureau ; 0,8 : stockage", **s); f.ligne("lim", "Flèche limite : L divisé par", 250, "", nb="0", **s)
    f.r += 1; f.titre("Recalcul", "Valeur", "Unité", "Formule")
    f.calc("G", "Permanente, poutre comprise", "{g}*{e}+VLOOKUP({cl}," + W + ",5,FALSE)*{b}*{h}/10000", "kN/m", "g × largeur + poids du bois"); f.calc("p", "Charge majorée", "1.35*{G}+1.5*{q}*{e}", "kN/m", "1,35 G + 1,5 Q"); f.calc("M", "Moment", "{p}*{L}^2/8", "kN·m", "p L² / 8"); f.calc("V", "Effort tranchant", "{p}*{L}/2", "kN", "p L / 2")
    f.calc("fi", "Flèche au début", "5*({G}+{q}*{e})*{L}^4/384/(VLOOKUP({cl}," + W + ",4,FALSE)*1000*{b}*{h}^3/12/10^8)*1000", "mm", "5 p L⁴ / (384 E I), charges non majorées"); f.calc("ff", "Flèche finale", "{fi}*({G}*(1+{kd})+{q}*{e}*(1+{p2}*{kd}))/({G}+{q}*{e})", "mm", "Avec le fluage du bois")
    f.calc("tm", "Taux, flexion", "{M}/({b}*{h}^2/6/10^6)/({km}*VLOOKUP({cl}," + W + ",2,FALSE)*1000/1.3)", "", "M / W, divisé par kmod fm / 1,3"); f.calc("tv", "Taux, cisaillement", "1.5*{V}/(0.67*{b}*{h}/10^4)/({km}*VLOOKUP({cl}," + W + ",3,FALSE)*1000/1.3)", "", "1,5 V / (0,67 b h), divisé par kmod fv / 1,3"); f.calc("tf", "Taux, flèche finale", "{ff}/({L}*1000/{lim})")
    f.comparer((("M", "Moment, kN·m", "Moment", 24.8), ("V", "Effort tranchant, kN", "Effort tranchant", 14.7), ("ff", "Flèche finale, mm", "Flèche", 19.9), ("tm", "Taux, flexion", "Taux", None), ("tf", "Taux, flèche", "Taux", None)))
    f.fin("appuis, assemblages, déversement, vibrations, feu, charge permanente seule (kmod 0,6). Ce contrôle ne remplace pas la note d'un ingénieur structure.")

    f = F["acier"] = Feuille(b, "Poutre acier", "Contre-calcul : poutre en profilé d'acier", "Poutre sur deux appuis, charge répartie. Remplir les cases jaunes, puis recopier les valeurs du logiciel dans « Annoncé ».")
    f.titre("Données", "Valeur", "Unité", "Remarque")
    f.ligne("L", "Portée, entre appuis", 5, "m", **s); f.ligne("e", "Largeur de plancher portée", 3, "m", **s); f.ligne("pr", "Profilé", "IPE 220", "", "Liste ; un U seul se vrille : le poser par deux", liste=lst("A", "profils"), **s); f.ligne("fy", "Limite d'élasticité fy", 235, "MPa", "235, 275 ou 355 ; acier ancien : à mesurer", nb="0", **s)
    f.ligne("g", "Permanente g, sans la poutre", 2, "kN/m²", "Le poids du profilé s'ajoute seul", **s); f.ligne("q", "Exploitation q", 1.5, "kN/m²", **s); f.ligne("lim", "Flèche limite : L divisé par", 250, "", nb="0", **s); f.r += 1; f.titre("Recalcul", "Valeur", "Unité", "Formule")
    f.calc("G", "Permanente, profilé compris", "{g}*{e}+VLOOKUP({pr}," + P + ",2,FALSE)*0.00981", "kN/m", "g × largeur + poids du profilé"); f.calc("p", "Charge majorée", "1.35*{G}+1.5*{q}*{e}", "kN/m", "1,35 G + 1,5 Q"); f.calc("M", "Moment", "{p}*{L}^2/8", "kN·m", "p L² / 8"); f.calc("V", "Effort tranchant", "{p}*{L}/2", "kN", "p L / 2")
    f.calc("ff", "Flèche, charge totale", "5*({G}+{q}*{e})*{L}^4/384/(210000000*VLOOKUP({pr}," + P + ",3,FALSE)/10^8)*1000", "mm", "5 p L⁴ / (384 E I), charges non majorées"); f.calc("tm", "Taux, flexion", "{M}/(VLOOKUP({pr}," + P + ",4,FALSE)/10^6*{fy}*1000)", "", "M / (W élastique × fy), prudent"); f.calc("tf", "Taux, flèche", "{ff}/({L}*1000/{lim})")
    f.comparer((("M", "Moment, kN·m", "Moment", 47), ("V", "Effort tranchant, kN", "Effort tranchant", 37.5), ("ff", "Flèche, mm", "Flèche", 14.5), ("tm", "Taux, flexion", "Taux", .7), ("tf", "Taux, flèche", "Taux", None)))
    f.fin("déversement (une poutre non tenue sur sa longueur porte moins), torsion d'un U posé seul, effort tranchant, âme sur l'appui, assemblages, feu. Ce contrôle ne remplace pas la note d'un ingénieur structure.")

    f = F["beton"] = Feuille(b, "Poutre béton", "Contre-calcul : poutre ou dalle en béton armé", "Section rectangulaire, deux appuis, charge répartie. Pour une dalle qui porte dans un sens : b = 100 cm et largeur portée = 1 m.")
    f.titre("Données", "Valeur", "Unité", "Remarque")
    f.ligne("L", "Portée, entre appuis", 5, "m", **s); f.ligne("e", "Largeur de plancher portée", 3, "m", **s); f.ligne("b", "Largeur b", 30, "cm", nb="0.0", **s); f.ligne("h", "Hauteur h", 50, "cm", nb="0.0", **s); f.ligne("d", "Hauteur utile d", 45, "cm", "Du haut de la poutre au milieu des aciers tendus", nb="0.0", **s)
    f.ligne("g", "Permanente g, sans la poutre", 4.75, "kN/m²", "Le poids de la poutre s'ajoute seul : 25 kN/m³", **s); f.ligne("q", "Exploitation q", 4, "kN/m²", **s); f.ligne("fck", "Béton fck", 25, "MPa", "50 au plus", nb="0", **s); f.ligne("fyk", "Acier fyk", 500, "MPa", nb="0", **s); f.ligne("n", "Barres tendues, nombre", 3, "", "Dalle : nombre par mètre", nb="0.0", **s); f.ligne("o", "Diamètre", 20, "mm", nb="0", **s)
    f.r += 1; f.titre("Recalcul", "Valeur", "Unité", "Formule")
    f.calc("G", "Permanente, poutre comprise", "{g}*{e}+25*{b}*{h}/10000", "kN/m", "g × largeur + 25 b h"); f.calc("p", "Charge majorée", "1.35*{G}+1.5*{q}*{e}", "kN/m", "1,35 G + 1,5 Q"); f.calc("M", "Moment", "{p}*{L}^2/8", "kN·m", "p L² / 8"); f.calc("V", "Effort tranchant", "{p}*{L}/2", "kN", "p L / 2")
    f.calc("mu", "Moment réduit μ", "{M}/({b}*{d}^2/10^6*{fck}*1000/1.5)", "", "M / (b d² fcd) ; au-delà de 0,37, béton trop petit", nb="0.000")
    f.calc("As", "Acier nécessaire", 'IF({mu}>0.37,"",MAX({M}/({d}/200*(1+SQRT(1-2*{mu}))*{fyk}*1000/1.15),MAX(0.26*0.3*{fck}^(2/3)/{fyk},0.0013)*{b}*{d}/10^4)*10^4)', "cm²", "M / (z fyd), au moins le minimum de l'Eurocode 2")
    f.calc("A", "Acier en place", "{n}*PI()*{o}^2/400", "cm²"); f.calc("x", "Béton serré, hauteur", "{A}/10^4*{fyk}/1.15/({b}/100*{fck}/1.5)*100", "cm", "As fyd / (b fcd) ; 0,45 d au plus")
    f.calc("tm", "Taux, flexion", 'IF({x}>0.45*{d},"",{M}/({A}/10^4*{fyk}*1000/1.15*({d}-{x}/2)/100))', "", "M / (As fyd z) ; vide s'il y a trop d'acier"); f.calc("ld", "Portée / d", "{L}*100/{d}", "", "Au-delà de 14 (poutre très chargée) ou 20 (dalle peu armée), calculer la flèche", nb="0.0")
    f.comparer((("M", "Moment, kN·m", "Moment", 132.2), ("V", "Effort tranchant, kN", "Effort tranchant", 105.7), ("As", "Acier nécessaire, cm²", "Moment", 7.3), ("tm", "Taux, flexion", "Taux", None)))
    f.fin("effort tranchant, flèche, ancrages, fissuration, aciers comprimés, feu. Ce contrôle ne remplace pas la note d'un ingénieur structure.")

    f = F["plancher"] = Feuille(b, "Charges plancher", "Contre-calcul : charges d'un plancher", "Une ligne par couche, du haut vers le bas. Le poids de chaque matériau vient de la feuille Catalogue.")
    f.titre("Couche", "Épaisseur, cm", "kN/m³", "kN/m²", "Remarque"); g, a = f.f, f.r; dv = DataValidation(type="list", formula1=lst("L", "poids"), allow_blank=True); de = DataValidation(type="decimal", operator="greaterThanOrEqual", formula1="0", allow_blank=True); g.add_data_validation(dv); g.add_data_validation(de)
    for m, t, n in (("chene D30", 1.4, "parquet"), ("panneau de particules", 2.2, ""), ("laine minerale", 10, "entre les solives"), ("plaque de platre", 1.3, "plafond"), (None, None, ""), (None, None, ""), (None, None, "")):
        r = f.r; style(g.cell(r, 1, m), fond=JAUNE); style(g.cell(r, 2, t), fond=JAUNE, droite=True, nb="0.0"); style(g.cell(r, 3, f'=IF(A{r}="","",VLOOKUP(A{r},{K},2,FALSE))'), fond=GRIS, droite=True, nb="0.0"); style(g.cell(r, 4, f'=IF(OR(A{r}="",B{r}=""),"",B{r}/100*C{r})'), fond=GRIS, droite=True, nb="0.00"); style(g.cell(r, 5, n or None), fond=JAUNE); dv.add(f"A{r}"); de.add(f"B{r}"); f.r += 1
    z = f.r - 1; f.r += 1; f.titre("Solives et usage", "Valeur", "Unité", "Remarque")
    f.ligne("m", "Solives : matériau", "bois C24", liste=lst("L", "poids"), **s); f.ligne("b", "Solives : largeur", 5, "cm", nb="0.0", **s); f.ligne("h", "Solives : hauteur", 20, "cm", nb="0.0", **s); f.ligne("e", "Solives : entraxe", .5, "m", **s); f.ligne("q0", "Exploitation", 1.5, "kN/m²", "1,5 : logement (valeur française courante) ; 2,5 : bureau", **s); f.ligne("qc", "Cloisons légères", .5, "kN/m²", "0,5 à 1,2 ; 0 s'il n'y en a pas", **s)
    f.r += 1; f.titre("Recalcul", "Valeur", "Unité", "Formule"); f.calc("gs", "Solives", f"VLOOKUP({{m}},{K},2,FALSE)*{{b}}*{{h}}/10^4/{{e}}", "kN/m²", "poids × b × h / entraxe")
    c = f'(COUNTA(A{a}:A{z})<>COUNT(B{a}:B{z}))'; f.calc("g", "Permanente g", f'IF({c},"",SUM(D{a}:D{z})+{{gs}})', "kN/m²", "Vide si une couche n'a pas d'épaisseur"); f.calc("q", "Exploitation q, cloisons comprises", "{q0}+{qc}", "kN/m²"); f.couches = (a, z)
    f.comparer((("g", "Permanente g, kN/m²", "Charge", 53), ("q", "Exploitation q, kN/m²", "Charge", 2))); f.fin("charge concentrée, cloisons lourdes, neige, et le poids réel : une épaisseur se mesure par un sondage. Ce contrôle ne remplace pas la note d'un ingénieur structure.")

    l.column_dimensions["A"].width, l.column_dimensions["B"].width = 26, 92; l.sheet_view.showGridLines = False; l["A1"] = "Contre-calcul : vérifier en une minute le résultat d'un logiciel"; l["A1"].font = Font(name="Calibri", size=15, bold=True)
    for i, (t, x) in enumerate((("À quoi il sert", "Un logiciel rend des dizaines de pages. On y prend un moment ou une flèche, et on le refait ici. Le classeur donne le rapport entre les deux, et la cause la plus courante d'un tel rapport."),
        ("Comment faire", "1. Choisir la feuille : bois, acier, béton ou charges d'un plancher.  2. Remplacer toutes les cases jaunes de l'exemple.  3. Recopier les valeurs du logiciel dans la colonne « Annoncé », dans l'unité de la ligne ; laisser vide ce que l'on n'a pas.  4. Lire la colonne « À chercher d'abord », puis la conclusion."),
        ("Les exemples", "Ils contiennent trois erreurs voulues : dans « Poutre bois », un moment majoré deux fois ; dans « Poutre acier », un taux calculé avec le module plastique ; dans « Charges plancher », une charge en daN/m²."),
        ("Ce que vaut un accord", "Il écarte une faute de saisie, d'unité ou de coefficient. Il ne prouve pas que les hypothèses sont bonnes : une portée mal mesurée donne deux fois le même résultat faux."),
        ("Ce que vaut un écart", "La cause affichée est une piste, pas une preuve. Un logiciel peut avoir raison : continuité, encastrement, combinaison différente."), ("Limites", "Poutres sur deux appuis, charge répartie. Chaque feuille dit ce qu'elle ne vérifie pas."),
        ("Sources", "EN 1990 (1,35 et 1,5), EN 1991-1-1 annexe A (poids), EN 1992-1-1 (6.1, 9.2.1.1), EN 1993-1-1 (6.2.5), EN 1995-1-1 (2.2.3, 6.1.6, 6.1.7, 7.2)."), ("Version", f"Version du site CalcDiag, {JOUR:%d/%m/%Y}. Pas encore relue par un ingénieur extérieur. Licence EUPL 1.2.")), 3):
        style(l.cell(i, 1, t), True, ZEBRE); style(l.cell(i, 2, x)); l.row_dimensions[i].height = 18 * (1 + len(x) // 95)
    b._sheets = [b[n] for n in ("Lisez-moi", "Poutre bois", "Poutre acier", "Poutre béton", "Charges plancher", "Catalogue", "Écarts")]
    for n, c in (("Lisez-moi", "5B6B79"), ("Poutre bois", "A9744F"), ("Poutre acier", "1478B4"), ("Poutre béton", "7F7F7F"), ("Charges plancher", "2E7D32")): b[n].sheet_properties.tabColor = c
    for n in ("Lisez-moi", "Catalogue", "Écarts"):
        f = b[n]; f.page_setup.paperSize, f.page_setup.orientation, f.page_setup.fitToWidth, f.page_setup.fitToHeight = 9, "landscape", 1, 0; f.sheet_properties.pageSetUpPr = openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
    b.calculation.fullCalcOnLoad = True; b.save(cible); return F


# ---- Second calcul, et cas tirés au hasard
def cause(table, r): return [t for s, t in ECARTS[table] if s <= r][-1]


def cas(h, F, b):
    """Saisit un cas dans chaque feuille ; rend les valeurs attendues et, pour chaque annonce, la cause attendue."""
    from choisir_armatures_poutre import section_acier
    from poutre import Poutre, verifier
    from verifier import moment_resistant
    att = {}
    def saisir(nom, v):
        for k, x in v.items(): b[F[nom].f.title][F[nom].cle[k].replace("$", "")] = x
    def annoncer(nom, res, t):
        f = F[nom]; l = []
        for r in range(f.lignes[0], f.lignes[1] + 1):
            k = next(k for k, c in f.cle.items() if f"={c}" == f.f[f"B{r}"].value); tb = next(n for n, z in LIGNES.items() if z in f.f[f"E{r}"].value); x = h.choice(t); b[f.f.title][f"C{r}"] = None if x is None or res[k] is None else res[k] * x; l.append((r, res[k], None if x is None or res[k] is None else x, tb))
        att[nom] = l
    L, e, g, q = h.uniform(2.5, 6), h.uniform(.4, 3), h.uniform(.3, 5), h.uniform(.5, 5); cl = h.choice(list(BOIS)); fm, fv, E, pv = BOIS[cl]; B, H = h.uniform(5, 25), h.uniform(15, 35); km, kd, p2, lim = h.choice([.6, .7, .8]), h.choice([.6, .8]), h.choice([.3, .6, .8]), h.choice([250, 300])
    saisir("bois", dict(L=L, e=e, b=B, h=H, cl=cl, g=g, q=q, km=km, kd=kd, p2=p2, lim=lim)); G = g * e + pv * B * H / 1e4; t = verifier(Poutre(L, B / 100, H / 100, G, q * e, fm * 1000, fv * 1000, E * 1000, km, kd, p2)); p = 1.35 * G + 1.5 * q * e
    T = [1, 1, .98, 1.02, None, 1.42, .7, 2, .5, 100, 1000, .25, 4, 1.15, .1, 10]; annoncer("bois", dict(M=simuler(p, L)[0], V=simuler(p, L)[1], ff=t["Flèche, L/250"] * L * 4, tm=t["Flexion"], tf=t["Flèche, L/250"] * lim / 250, tv=t["Cisaillement"]), T)
    L = h.uniform(3, 9); pr = h.choice(list(csv.DictReader(open(EXEMPLES / "catalogues/profiles_acier.csv", encoding="utf-8")))); fy = h.choice([235, 275, 355]); saisir("acier", dict(L=L, e=e, pr=pr["profil"], fy=fy, g=g, q=q, lim=lim)); G = g * e + float(pr["kg_par_m"]) * .00981; M, V, _ = simuler(1.35 * G + 1.5 * q * e, L); ff = simuler(G + q * e, L)[2] / (210e6 * float(pr["I_cm4"]) / 1e8) * 1000
    annoncer("acier", dict(M=M, V=V, ff=ff, tm=M / (float(pr["W_cm3"]) * fy / 1000), tf=ff / (L * 1000 / lim)), T)
    B, H = h.uniform(18, 40), h.uniform(30, 70); d = H - h.uniform(3, 6); fck, fyk, n, o = h.choice([16, 20, 25, 30, 40]), h.choice([400, 500]), h.randint(2, 6), h.choice([12, 14, 16, 20, 25]); saisir("beton", dict(L=L, e=e, b=B, h=H, d=d, g=g, q=q, fck=fck, fyk=fyk, n=n, o=o)); M, V, _ = simuler(1.35 * (g * e + 25 * B * H / 1e4) + 1.5 * q * e, L)
    try: As = section_acier(M, B / 100, d / 100, fck * 1000, fyk * 1000) * 1e4
    except ValueError: As = None
    try: tm = M / moment_resistant(B / 100, d / 100, n * math.pi * o * o / 4e6, fck * 1000, fyk * 1000)
    except ValueError: tm = None
    annoncer("beton", dict(M=M, V=V, As=As, tm=tm), T)
    f = F["plancher"]; w = b[f.f.title]; cat = {x["nom"]: float(x["kN_par_m3"]) for x in csv.DictReader(open(EXEMPLES / "catalogues/poids_volumiques.csv", encoding="utf-8"))}; s = 0; nb = h.randint(1, 7)
    for i, r in enumerate(range(f.couches[0], f.couches[1] + 1)):
        m, ep = (h.choice(list(cat)), h.uniform(.5, 15)) if i < nb else (None, None); w[f"A{r}"], w[f"B{r}"] = m, ep; s += cat[m] * ep / 100 if m else 0
    m, bb, hh, ee, q0, qc = h.choice(["bois C18", "bois C24", "chene D30"]), h.uniform(4, 12), h.uniform(12, 30), h.uniform(.3, 1), h.choice([1.5, 2.5]), h.choice([0, .5, .8]); saisir("plancher", dict(m=m, b=bb, h=hh, e=ee, q0=q0, qc=qc)); annoncer("plancher", dict(g=s + cat[m] * bb * hh / 1e4 / ee, q=q0 + qc), T)
    return att


def simuler(p, L, n=2000):
    """Moment, effort tranchant et flèche × EI au milieu, par addition de petites charges : aucune formule de poutre répartie."""
    dx = L / n; xs = [(i + .5) * dx for i in range(n)]; R = sum(p * dx * (L - x) for x in xs) / L; M = R * L / 2 - sum(p * dx * (L / 2 - x) for x in xs if x < L / 2)
    return M, R, sum(p * dx * min(x, L - x) * (3 * L * L - 4 * min(x, L - x) ** 2) / 48 for x in xs)


def calculer(dossier, fichiers):
    subprocess.run([str(SOFFICE), f"-env:UserInstallation={(dossier / 'profil').as_uri()}", "--headless", "--convert-to", "xlsx", "--outdir", str(dossier / "s"), *map(str, fichiers)], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=110)


if __name__ == "__main__":
    from classeurs_site import SOFFICE, enregistrer_resultats
    graine = next((int(a[7:]) for a in sys.argv[1:] if a.startswith("graine=")), None); h = random.Random(graine or 1); fautes, pire, vus = [], 0, 0
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as t:
        t = Path(t); F = ecrire(t / "0.xlsx"); attendus = []
        for i in range(1, NB + 1):
            b = openpyxl.load_workbook(t / "0.xlsx"); attendus.append(cas(h, F, b))
            if i == 1:                                # une donnée effacée dans chaque feuille : pas de conclusion
                for f in F.values(): b[f.f.title][f.saisies[0]] = None
            b.save(t / f"{i}.xlsx")
        calculer(t, [t / f"{i}.xlsx" for i in range(NB + 1)])
        for i, att in enumerate(attendus, 1):
            b = openpyxl.load_workbook(t / f"s/{i}.xlsx", data_only=True)
            for nom, l in att.items():
                w = b[F[nom].f.title]; fin = str(w[f"A{F[nom].conclusion}"].value)
                if i == 1:
                    if not fin.startswith("PAS DE"): fautes.append(f"cas 1, {nom} : {fin}")
                    continue
                bons = 0
                for r, v, x, tb in l:
                    u, mot = w[f"B{r}"].value, w[f"E{r}"].value or ""; vus += 1
                    if v is None: fautes += [f"cas {i}, {nom} B{r} : {u} au lieu de vide"] if u not in (None, "") else []; continue
                    if not isinstance(u, (int, float)) or abs(u / v - 1) > 1e-3: fautes.append(f"cas {i}, {nom} B{r} : {u} contre {v}"); continue
                    pire = max(pire, abs(u / v - 1)); voulu = "" if x is None else cause(tb, x); bons += voulu == OUI
                    if mot != voulu: fautes.append(f"cas {i}, {nom} E{r} : « {mot} » contre « {voulu} », rapport {x}")
                n = sum(x is not None for *_, x, _ in l); voulu = "CONCLUSION : saisir" if n == 0 else "CONCLUSION : accord" if bons == n else f"CONCLUSION : {n - bons} écart"
                if not fin.startswith(voulu): fautes.append(f"cas {i}, {nom} : {fin} contre {voulu}")
        if fautes: sys.exit("\n".join(fautes[:20]))
        if graine is None: print(enregistrer_resultats(t / "0.xlsx", t / "s/0.xlsx", CIBLE), "résultats enregistrés,", CIBLE.name)
    print(f"Contre-calcul : {NB} cas, {vus} valeurs, plus grand écart {pire:.1e}, causes et conclusions justes.")
