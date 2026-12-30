"""releves.py — classeur des relevés de l'atelier de la Combe, et son export en CSV pour les plans et pour le guide.

Le classeur releves/Releves_Combe.xlsx est l'unique endroit de saisie : chaque investigation y porte un code (zone, type,
numéro : B-S3), sa position dans l'onglet Implantation et ses résultats dans l'onglet de son type.

    python travail/outils/releves.py creer       crée le classeur s'il n'existe pas (ne remplace jamais un classeur existant)
    python travail/outils/releves.py exporter    recalcule une copie (LibreOffice), contrôle les codes, écrit
                                                 travail/guide_calcul_plancher/donnees/releves/<onglet>.csv
"""
from __future__ import annotations

import csv
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

sys.path.insert(0, str(Path(__file__).resolve().parent))
import investigations as I  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
PROJET = RACINE.parent
CLASSEUR = PROJET / "releves" / "Releves_Combe.xlsx"
DOSSIER = RACINE / "guide_calcul_plancher" / "donnees" / "releves"
D = I.D
TYPES = {"F": "carotte Ø 80 puis pénétromètre", "C": "carotte de résistance Ø 80", "J": "carotte à cheval sur un joint", "S": "scanner d'armatures (zone)",
         "R": "radar (zone)", "D": "découverte", "P": "pressiomètre, dehors", "E": "perçage", "N": "nivellement, flèche"}
ZONES = {"A": "hall, dallage", "B": "mezzanine, dalle sur poutres", "C": "bureaux, plancher à poutrelles"}
CODE = re.compile(r"^[ABC]-[FCJSRDPEN]\d{1,2}$")
RESERVE = 15                                            # lignes vides préparées sous les données
L0 = 5                                                  # première ligne de données (3 : intitulés, 4 : clés)

SAISIE, CALCUL = PatternFill("solid", fgColor="FFF2CC"), PatternFill("solid", fgColor="E2EFDA")
TETE = PatternFill("solid", fgColor="0D756A")
TRAIT = Border(bottom=Side(style="thin", color="D0D0D0"))

# ---- Données initiales, fictives, cohérentes avec le fil rouge et avec la partie « Les investigations » ---------------
xs = [2.0, 5.0, 8.0, 11.0, 14.0]
IMPL = [  # code, x, y, lx, ly, face, objet
    ("A-F1", 1.4, 8.2, None, None, "dessus", "épaisseur, béton, couches du sol"), ("A-F2", 13.4, 1.6, None, None, "dessus", "épaisseur, béton, couches du sol"),
    ("A-F3", 18.6, 7.4, None, None, "dessus", "épaisseur, béton, couches du sol"),
    ("A-C1", 1.3, 1.3, None, None, "dessus", "résistance"), ("A-C2", 6.3, 8.7, None, None, "dessus", "résistance"), ("A-C3", 8.7, 1.2, None, None, "dessus", "résistance"),
    ("A-C4", 8.6, 6.2, None, None, "dessus", "résistance"), ("A-C5", 11.4, 6.3, None, None, "dessus", "résistance"), ("A-C6", 16.4, 6.2, None, None, "dessus", "résistance"),
    ("A-C7", 19.0, 1.4, None, None, "dessus", "résistance"),
    ("A-J1", 10.0, 8.6, None, None, "dessus", "nature de l'arrêt de coulage"), ("A-J2", 5.0, 1.2, None, None, "dessus", "joint scié, treillis"),
    ("A-J3", 18.2, 5.0, None, None, "dessus", "nature de l'arrêt de coulage"),
    ("A-S1", 10.0, 3.6, 1.2, 1.2, "dessus", "goujons, treillis à l'arrêt"), ("A-S2", 5.0, 3.4, 1.2, 1.2, "dessus", "continuité du treillis au joint scié"),
    ("A-S3", 13.0, 5.0, 1.2, 1.2, "dessus", "goujons, treillis à l'arrêt"),
    ("A-R1", 7.5, 2.8, 2.6, 1.8, "dessus", "épaisseur, vides"), ("A-R2", 3.4, 7.4, 2.4, 2.6, "dessus", "épaisseur, vides"), ("A-R3", 14.6, 8.0, 2.8, 2.4, "dessus", "épaisseur, vides"),
    ("A-P1", -1.2, 11.6, None, None, "dehors", "module du limon, près de F1 (étude de sol)"),
    ("B-S1", 6.5, 13.7, 1.2, 1.2, "dessous", "dalle, mi-portée"), ("B-S2", 12.5, 13.7, 1.2, 1.2, "dessous", "dalle, mi-portée"),
    ("B-S3", 5.0, 12.0, 1.2, 0.9, "dessus", "chapeaux sur poutre"), ("B-S4", 11.0, 15.4, 1.2, 0.9, "dessus", "chapeaux sur poutre"),
    ("B-S5", 8.0, 13.7, 0.25, 1.4, "dessous", "poutre, mi-portée"), ("B-S6", 8.0, 11.1, 0.25, 1.2, "joue", "cadres près de l'appui"),
    ("B-R1", 3.5, 14.1, 1.6, 3.2, "dessous", "régularité des aciers, épaisseur"), ("B-R2", 9.5, 13.7, 1.6, 3.2, "dessous", "régularité des aciers, épaisseur"),
    ("B-D1", 6.1, 14.1, None, None, "dessous", "dalle"), ("B-D2", 8.0, 14.1, None, None, "dessous", "poutre, lit inférieur"),
    ("B-D3", 5.0, 11.7, None, None, "dessus", "chapeaux"), ("B-D4", 8.0, 10.75, None, None, "joue", "cadre de poutre"),
    ("B-C1", 2.8, 11.2, None, None, "dessus", "résistance"), ("B-C2", 2.8, 16.6, None, None, "dessus", "résistance"), ("B-C3", 6.1, 11.2, None, None, "dessus", "résistance"),
    ("B-C4", 6.1, 16.3, None, None, "dessus", "résistance"), ("B-C5", 9.3, 11.2, None, None, "dessus", "résistance"), ("B-C6", 9.3, 16.3, None, None, "dessus", "résistance"),
    ("B-C7", 12.4, 11.2, None, None, "dessus", "résistance"), ("B-C8", 12.4, 16.3, None, None, "dessus", "résistance"),
    ("B-N1", 7.3, 15.2, None, None, "dessus", "flèche de dalle"), ("B-N2", 8.0, 12.55, None, None, "dessous", "flèche de poutre"),
    ("C-D1", 21.5, 1.84, None, None, "dessous", "entrevous ouvert, endoscope"), ("C-D2", 22.6, 3.92, None, None, "dessous", "talon de poutrelle"),
    ("C-D3", 20.6, 5.705, None, None, "dessous", "about sur l'appui"),
    ("C-S1", 22.0, 5.1, 1.2, 1.2, "dessous", "poutrelles, fils"), ("C-S2", 24.1, 2.7, 1.2, 1.2, "dessus", "treillis de la table"),
    ("C-R1", 22.6, 7.2, 3.2, 1.8, "dessus", "entraxe, chaînages"),
    ("C-E1", 21.2, 0.65, None, None, "dessus", "épaisseur de la table"), ("C-E2", 24.2, 0.65, None, None, "dessus", "épaisseur de la table"),
    ("C-E3", 21.4, 3.03, None, None, "dessus", "épaisseur de la table"), ("C-E4", 24.2, 5.41, None, None, "dessus", "épaisseur de la table"),
    ("C-C1", 25.1, 2.5, None, None, "dessus", "résistance, chaînage"), ("C-C2", 25.1, 6.4, None, None, "dessus", "résistance, chaînage"), ("C-C3", 20.1, 4.2, None, None, "dessus", "résistance, chaînage"),
    ("C-N1", 22.6, 1.54, None, None, "dessous", "flèche de poutrelle"), ("C-N2", 23.6, 4.515, None, None, "dessous", "flèche de poutrelle"), ("C-N3", 24.4, 6.9, None, None, "dessous", "flèche de poutrelle"),
]
F = {f["nom"]: f for f in D["A"]["forages"]}
CAR = [("A-F1", 80, 162, 150, 25.0, "non", ""), ("A-F2", 80, 158, 150, 22.7, "non", ""), ("A-F3", 80, 165, 150, 23.6, "non", "")]
CAR += [(f"A-C{k + 1}", 80, e, l, fc, "non", "") for k, (e, l, fc) in enumerate([(161, 124, 27.2), (160, 122, 25.6), (159, 126, 28.1), (163, 125, 26.3), (158, 120, 24.9), (164, 124, 27.7), (162, 123, 26.0)])]
CAR += [(f"B-C{k + 1}", 80, 160 + d, l, fc, "non", "") for k, (d, l, fc) in enumerate(zip((1, 0, -2, 2, 0, 1, -1, 3), I.SERIE_B["longueurs"], I.SERIE_B["brutes"]))]
CAR += [("C-C1", 80, None, 120, 26.8, "non", "chaînage"), ("C-C2", 80, None, 118, 28.3, "non", "chaînage"), ("C-C3", 80, None, 122, 27.1, "non", "chaînage")]
E = I.etalonnage()
DEC = [  # code, élément, phi, c mesuré, c lu scanner, c lu radar, eps réglée, surface, état
    ("B-D1", "dalle, acier porteur", 10, E["c"], E["lu_scan"], E["lu_radar"], E["eps0"], "verrous", "sain"), ("B-D2", "poutre, lit inférieur", 20, 38, 40, None, None, "verrous", "sain"),
    ("B-D3", "chapeau", 8, 30, 32, None, None, "verrous", "sain"), ("B-D4", "cadre", 8, 30, 32, None, None, "verrous", "sain"),
    ("C-D2", "fil du talon de poutrelle", None, None, None, None, None, "", "fils non découverts, talon intact"), ("C-D3", "about de poutrelle", None, None, None, None, None, "", "appui sain"),
    ("C-D1", "entrevous béton de 16 cm", None, None, None, None, None, "", "marquage X114 lu à l'endoscope")]
DET = [  # code, sens des barres, élément, h (mm), phi, espacement (cm), c lu, découverte de calage
    ("B-S1", "X", "dalle, porteurs", 160, 10, 15, 27, "B-D1"), ("B-S1", "Y", "dalle, répartition", 160, 8, 25, 37, "B-D1"),
    ("B-S2", "X", "dalle, porteurs", 160, 10, 15, 28, "B-D1"), ("B-S2", "Y", "dalle, répartition", 160, 8, 25, 38, "B-D1"),
    ("B-S3", "X", "chapeaux", 160, 8, 20, 32, "B-D3"), ("B-S4", "X", "chapeaux", 160, 8, 20, 35, "B-D3"),
    ("B-S5", "Y", "poutre, 4 barres", 550, 20, None, 40, "B-D2"), ("B-S6", "Z", "cadres de poutre", None, 8, 20, 32, "B-D4"),
    ("B-R1", "X", "dalle, porteurs", 160, 10, 15, 30, "B-D1"), ("B-R1", "Y", "dalle, répartition", 160, 8, 25, 41, "B-D1"),
    ("B-R2", "X", "dalle, porteurs", 160, 10, 15, 29, "B-D1"), ("B-R2", "Y", "dalle, répartition", 160, 8, 25, 40, "B-D1"),
    ("A-S1", "X", "arrêt : aucune armature traversante", None, None, None, None, ""), ("A-S2", "X", "treillis continu au joint", None, 5.5, 20, 104, ""),
    ("A-S2", "Y", "treillis", None, 5.5, 20, 110, ""), ("A-S3", "Y", "arrêt : aucune armature traversante", None, None, None, None, ""),
    ("C-S1", "X", "poutrelles : fils fins, précontrainte", None, None, 59.5, None, ""), ("C-S2", "X", "treillis de la table", None, 5, 20, 20, ""), ("C-S2", "Y", "treillis de la table", None, 5, 20, 25, ""),
    ("C-R1", "X", "poutrelles", None, None, 59.5, None, "")]
PEN = [(f"A-{n}", c["nom"], c["ep"] * 100, q[2]) for n in ("F1", "F2", "F3") for c, q in
       zip([c for c in F[n]["couches"] if c.get("ep")], next(x["couches"] for x in I.FR.FORAGES if x["nom"] == n))]
AUT = [("A-J1", "face de l'arrêt", None, "", "lisse, ni goujon ni clavetage"), ("A-J2", "profondeur du trait de scie", 52, "mm", "fissure engrenée, treillis Ø 5,5 continu"),
       ("A-J3", "face de l'arrêt", None, "", "lisse, ni goujon ni clavetage"), ("A-P1", "module pressiométrique EM du limon", 4, "MPa", "étude de sol d'origine ; sert au calage de F1"),
       ("A-P1", "pression limite nette pl* du limon", 0.40, "MPa", "hypothèse fictive ; sert à la portance"),
       ("A-R1", "épaisseur minimale", 157, "mm", "aucun vide"), ("A-R2", "épaisseur minimale", 159, "mm", "aucun vide"), ("A-R3", "épaisseur minimale", 158, "mm", "aucun vide"),
       ("B-R1", "épaisseur moyenne", 161, "mm", ""), ("B-R2", "épaisseur moyenne", 160, "mm", ""),
       ("B-N1", "flèche en place", 4, "mm", "dalle, portée 3,00 m"), ("B-N2", "flèche en place", 9, "mm", "poutre, portée 7,20 m"),
       ("C-E1", "épaisseur de la table", 41, "mm", ""), ("C-E2", "épaisseur de la table", 39, "mm", ""), ("C-E3", "épaisseur de la table", 40, "mm", ""), ("C-E4", "épaisseur de la table", 42, "mm", ""),
       ("C-N1", "flèche en place", 6, "mm", "portée 5,00 m"), ("C-N2", "flèche en place", 8, "mm", "portée 5,00 m"), ("C-N3", "flèche en place", 5, "mm", "portée 5,00 m")]

# ---- Onglets : (clé, intitulé, largeur, format, formule ou None) ; {l} : ligne courante ---------------------------------
R1, R2 = L0, L0 + 90
ONGLETS = {
    "Implantation": (IMPL, [("code", "Code", 9, "@", None), ("zone", "Zone", 7, "@", '=IF(A{l}="","",LEFT(A{l},1))'), ("type", "Type", 7, "@", '=IF(A{l}="","",MID(A{l},3,1))'),
        ("x", "x (m)", 8, "0.00", None), ("y", "y (m)", 8, "0.00", None), ("lx", "Zone, largeur X (m)", 11, "0.00", None), ("ly", "Zone, largeur Y (m)", 11, "0.00", None),
        ("face", "Face", 10, "@", None), ("objet", "Objet", 40, "@", None)]),
    "Carottes": (CAR, [("code", "Code", 9, "@", None), ("phi", "Ø (mm)", 8, "0", None), ("epaisseur", "Épaisseur de l'ouvrage (mm)", 14, "0", None), ("l", "Longueur d'essai (mm)", 12, "0", None),
        ("fc", "fc brute (MPa)", 10, "0.0", None), ("acier", "Armature dans la carotte ?", 13, "@", None), ("obs", "Observation", 26, "@", None),
        ("e", "Élancement", 11, "0.00", '=IF(OR(B{l}="",D{l}=""),"",D{l}/B{l})'),
        ("K1", "K1", 8, "0.000", '=IF(OR(B{l}="",E{l}=""),"",IF(E{l}<=40,108.748/(-0.0003*B{l}^2+0.244*B{l}+78.898),106.358/(-0.0004*B{l}^2+0.2266*B{l}+81.368)))'),
        ("K2", "K2", 8, "0.000", '=IF(H{l}="","",0.18*H{l}+0.64)'),
        ("fcis", "fc,is retenue (MPa) ; 0 : écartée", 14, "0.0", '=IF(OR(E{l}="",H{l}="",F{l}="oui"),0,IF(OR(H{l}<1,H{l}>2),0,E{l}*I{l}*J{l}))')]),
    "Detection": (DET, [("code", "Code", 9, "@", None), ("sens", "Sens des barres", 9, "@", None), ("element", "Élément", 34, "@", None), ("h", "h (mm)", 8, "0", None), ("phi", "Ø (mm)", 8, "0.0", None),
        ("esp", "Espacement (cm)", 12, "0.0", None), ("clu", "c lu (mm)", 9, "0", None), ("calage", "Découverte de calage", 12, "@", None),
        ("c", "c corrigé (mm)", 10, "0.0", '=IF(G{l}="","",IF(H{l}="",G{l},IF(MID(A{l},3,1)="R",G{l}*INDEX(Decouvertes!$K$%d:$K$%d,MATCH(H{l},Decouvertes!$A$%d:$A$%d,0)),G{l}+INDEX(Decouvertes!$J$%d:$J$%d,MATCH(H{l},Decouvertes!$A$%d:$A$%d,0)))))' % ((R1, R2) * 4)),
        ("As", "As (cm²/m)", 10, "0.00", '=IF(OR(E{l}="",F{l}=""),"",PI()*E{l}^2/4/F{l})'), ("d", "d (mm)", 9, "0", '=IF(OR(D{l}="",E{l}="",I{l}=""),"",D{l}-I{l}-E{l}/2)')]),
    "Decouvertes": (DEC, [("code", "Code", 9, "@", None), ("element", "Élément", 28, "@", None), ("phi", "Ø au pied à coulisse (mm)", 13, "0.0", None), ("c", "c mesuré (mm)", 10, "0", None),
        ("lu_scan", "c lu, scanner (mm)", 11, "0", None), ("lu_radar", "c lu, radar (mm)", 11, "0", None), ("eps0", "Permittivité réglée", 12, "0.00", None), ("surface", "Surface", 12, "@", None), ("etat", "État", 34, "@", None),
        ("ecart", "Écart scanner (mm)", 11, "0.0", '=IF(OR(D{l}="",E{l}=""),"",D{l}-E{l})'), ("facteur", "Facteur radar", 10, "0.000", '=IF(OR(D{l}="",F{l}=""),"",D{l}/F{l})'),
        ("eps", "Permittivité calée", 12, "0.00", '=IF(OR(F{l}="",G{l}=""),"",G{l}*(F{l}/D{l})^2)')]),
    "Penetrometre": (PEN, [("code", "Code", 9, "@", None), ("couche", "Couche", 22, "@", None), ("ep", "Épaisseur (cm)", 12, "0", None), ("qd", "qd (MPa)", 10, "0.0", None)]),
    "Autres": (AUT, [("code", "Code", 9, "@", None), ("grandeur", "Grandeur", 34, "@", None), ("valeur", "Valeur", 10, "0.0", None), ("unite", "Unité", 8, "@", None), ("obs", "Observation", 46, "@", None)]),
}


def _tete(ws, titre, cols):
    ws.sheet_view.showGridLines = False
    ws["A1"] = titre
    ws["A1"].font = Font(name="Arial", bold=True, size=13)
    ws["A2"] = "Fond jaune : saisie. Fond vert : calcul, ne pas modifier. La ligne 4 (clés) sert à l'export : ne pas la modifier."
    ws["A2"].font = Font(name="Arial", size=9, color="666666")
    for j, (cle, nom, larg, _, _) in enumerate(cols, 1):
        c = ws.cell(3, j, nom)
        c.font, c.fill = Font(name="Arial", bold=True, color="FFFFFF", size=10), TETE
        c.alignment = Alignment(wrap_text=True, vertical="center")
        k = ws.cell(4, j, cle)
        k.font = Font(name="Arial", size=8, italic=True, color="888888")
        ws.column_dimensions[get_column_letter(j)].width = larg + 2
    ws.row_dimensions[3].height = 44
    ws.freeze_panes = "B5"


# Feuille Projet : ce qui ne se mesure pas à l'appareil (projet, dimensions au mètre, document du fabricant) et le doute sur chaque
# grandeur. (clé, grandeur, valeur, unité, origine, au plus bas, au plus haut, pourquoi ce doute, mesure qui le réduit)
# Une valeur vide : calculée depuis les autres feuilles (entrees.py). Bas et haut vides : grandeur prise pour sûre.
PROJET_LIGNES = [
    ("batiment", "Bâtiment", "Atelier de la Combe (fictif)", "", "", "", "", "", ""),
    ("machine", "Machine à installer", "presse de conditionnement", "", "", "", "", "", ""),
    ("Q", "Machine : charge d'un pied", 20, "kN", "fiche du constructeur", 18, 22, "pieds supposés également chargés ; ± 10 %, hypothèse", "peser la machine pied par pied, ou obtenir du constructeur la charge de chaque pied"),
    ("platine", "Machine : côté de la platine", 0.20, "m", "relevé sur une machine identique", "", "", "", ""),
    ("ecart_a", "Machine : écart des pieds dans le sens de la portée", 1.00, "m", "plan d'implantation", "", "", "", ""),
    ("ecart_b", "Machine : écart des pieds dans l'autre sens", 1.60, "m", "plan d'implantation", "", "", "", ""),
    ("stockage", "Stockage à installer", "îlot de big-bags", "", "", "", "", "", ""),
    ("sac", "Stockage : poids d'un sac", 10, "kN", "fiche produit", 9, 11, "remplissage ; ± 10 %, hypothèse", "peser trois sacs pleins"),
    ("niveaux", "Stockage : niveaux gerbés", 2, "", "consigne d'exploitation", "", "", "", ""),
    ("palette_a", "Stockage : palette, longueur", 1.20, "m", "relevé", "", "", "", ""),
    ("palette_b", "Stockage : palette, largeur", 1.00, "m", "relevé", "", "", "", ""),
    ("ilot_x", "Stockage : îlot, dans le sens de la portée", 2.40, "m", "plan d'implantation", "", "", "", ""),
    ("ilot_y", "Stockage : îlot, dans l'autre sens", 3.00, "m", "plan d'implantation", "", "", "", ""),
    ("A.H", "Dallage : épaisseur", "", "m", "", "", "", "étendue des carottes et du radar", "une carotte à l'endroit exact des pieds"),
    ("A.fck", "Dallage : béton", "", "MPa", "", 20, 27, "une classe de moins ; au plus, la valeur calculée des carottes", "d'autres carottes du dallage"),
    ("A.calage", "Dallage : forage de calage du pénétromètre", "F1", "", "le plus proche de l'essai de référence", "", "", "", ""),
    ("A.Es_ref_1", "Dallage : module de la première couche au calage", 50, "MPa", "EV2 du procès-verbal de réception de la forme (1998)", "", "", "", ""),
    ("A.Es_ref_2", "Dallage : module de la deuxième couche au calage", 8, "MPa", "A-P1 : EM = 4 MPa, α = 1/2", "", "", "", ""),
    ("A.k_sol", "Dallage : facteur sur le module du sol naturel", 1, "", "", 0.5, 2, "calage du pénétromètre : un facteur 2, hypothèse", "un essai pressiométrique de plus, au droit du forage le plus mou"),
    ("A.Es_sub", "Dallage : module du substratum", 80, "MPa", "étude de sol", "", "", "", ""),
    ("A.d_joint", "Dallage : distance d'un pied au joint", 0.15, "m", "projet, pire position", "", "", "", ""),
    ("A.om_angle", "Dallage : transmission dans l'angle étudié", 0, "", "A-J1, A-J3 : arrêts lisses", "", "", "", ""),
    ("A.om_bord", "Dallage : transmission au bord étudié", 0, "", "A-J1 : arrêt lisse", "", "", "", ""),
    ("B.h", "Mezzanine : épaisseur de la dalle", 0.16, "m", "B-R1, B-R2", "", "", "", ""),
    ("B.chape", "Mezzanine : épaisseur de la chape", 0.05, "m", "sondage", "", "", "", ""),
    ("B.g_rev", "Mezzanine : chape et revêtements", 1.0, "kN/m²", "sondage", 0.4, 1.6, "± 10 % du poids total du plancher, hypothèse", "peser un morceau de chape et mesurer son épaisseur en trois points"),
    ("B.entraxe", "Mezzanine : entraxe des poutres", 3.00, "m", "mètre laser", "", "", "", ""),
    ("B.bw", "Mezzanine : largeur de la poutre", 0.25, "m", "mètre", "", "", "", ""),
    ("B.hp", "Mezzanine : hauteur totale de la poutre", 0.55, "m", "mètre", "", "", "", ""),
    ("B.Lp", "Mezzanine : portée de la poutre", 7.20, "m", "mètre laser", 7.10, 7.30, "position de l'appui ; ± 10 cm, hypothèse", "dégager un appui et mesurer sa profondeur"),
    ("B.n_barres", "Mezzanine : barres au bas de la poutre", 4, "", "B-S5, B-D2", "", "", "", ""),
    ("B.n_brins", "Mezzanine : brins par cadre", 2, "", "B-S6, B-D4", "", "", "", ""),
    ("B.d", "Mezzanine : hauteur utile des aciers", "", "m", "", -0.01, 0.01, "écart à ajouter ; ± 1 cm, hypothèse", "une découverte de plus à mi-portée"),
    ("B.fck", "Mezzanine : béton", "", "MPa", "", 20, 27, "une classe de moins ; au plus, la valeur calculée des carottes", "d'autres carottes de la dalle"),
    ("B.fyk", "Mezzanine : nuance de l'acier", 500, "MPa", "verrous vus en découverte ; date de construction", 400, 500, "barres à verrous : 400 ou 500 selon l'époque", "prélever une barre et la rompre au laboratoire (NF EN ISO 15630-1)"),
    ("B.q", "Mezzanine : stockage actuel", 2.5, "kN/m²", "pesée sur place", "", "", "", ""),
    ("C.montage", "Bureaux : montage", "KP1, X114, 16+4 béton", "", "C-D1 ; DTA n° 3.1/18-957_V4, tableau 3", "", "", "", ""),
    ("C.chi", "Bureaux : entraxe des poutrelles", 0.595, "m", "C-S1, C-R1", "", "", "", ""),
    ("C.Pm", "Bureaux : poids du montage", 2.94, "kN/m²", "DTA", "", "", "", ""),
    ("C.MRdu", "Bureaux : moment résistant ultime", 16.77, "kN·m", "DTA", "", "", "", ""),
    ("C.Mfic", "Bureaux : moment admissible en service", 12.53, "kN·m", "DTA", "", "", "", ""),
    ("C.Mfiqp", "Bureaux : moment admissible, longue durée", 10.96, "kN·m", "DTA", "", "", "", ""),
    ("C.Vwu", "Bureaux : effort tranchant, interface", 18.75, "kN", "DTA", "", "", "", ""),
    ("C.Vcu", "Bureaux : effort tranchant, béton coulé", 19.44, "kN", "DTA", "", "", "", ""),
    ("C.Vpu", "Bureaux : effort tranchant, poutrelle", 14.41, "kN", "DTA", "", "", "", ""),
    ("C.I", "Bureaux : inertie d'une nervure", 10549, "cm⁴", "DTA", "", "", "", ""),
    ("C.fck", "Bureaux : béton de la table", 25, "MPa", "minimum du DTA ; C-C1 à C-C3 donnent davantage", "", "", "", ""),
    ("C.hf", "Bureaux : épaisseur de la table", 0.04, "m", "C-E1 à C-E4", "", "", "", ""),
    ("C.d_table", "Bureaux : hauteur utile du treillis", 0.020, "m", "C-S2", 0.015, 0.025, "treillis mal calé ; ± 5 mm, hypothèse", "un perçage de plus, avec lecture du treillis"),
    ("C.g_rev", "Bureaux : revêtements", 1.0, "kN/m²", "sondage", 0.8, 1.3, "cloisons et sol souple ; hypothèse", "sonder le revêtement en trois points"),
    ("C.L", "Bureaux : portée des poutrelles", 5.00, "m", "mètre laser", 4.95, 5.05, "longueur d'appui ; ± 5 cm, hypothèse", "dégager un about (comme C-D3)"),
    ("C.q", "Bureaux : charge actuelle", 2.5, "kN/m²", "usage de bureaux", "", "", "", ""),
    ("C.profil", "Bureaux : profilé de mur à mur", "HE 300 B", "", "projet de renfort", "", "", "", ""),
]
COLS_PROJET = [("cle", "Clé (ne pas modifier)", 13), ("grandeur", "Grandeur", 46), ("valeur", "Valeur ; vide : calculée depuis les mesures", 24), ("unite", "Unité", 8), ("origine", "Origine : code de la mesure ou document", 40),
               ("bas", "Au plus bas", 9), ("haut", "Au plus haut", 9), ("doute", "Pourquoi ce doute", 46), ("mesure", "Mesure qui le réduit", 60)]


def feuille_projet(wb):
    ws = wb.create_sheet("Projet", 1)
    _tete(ws, "Projet : charges, dimensions, documents, et doute sur chaque grandeur", [(c, n, l, "@", None) for c, n, l in COLS_PROJET])
    ws["A2"] = "Une seule saisie : ces valeurs vont au guide, au classeur de vérification et à la note. Bas et haut vides : valeur prise pour sûre."
    for i, ligne in enumerate(PROJET_LIGNES):
        for j, v in enumerate(ligne, 1):
            c = ws.cell(L0 + i, j, None if v == "" else v)
            c.font, c.border = Font(name="Arial", size=8 if j == 1 else 10, color="888888" if j == 1 else "000000"), TRAIT
            c.alignment = Alignment(wrap_text=j in (5, 8, 9), vertical="top")
            if j > 2:
                c.fill = SAISIE
    ws.freeze_panes = "C5"


def ajouter_projet():
    """Ajoute la feuille Projet à un classeur existant, après copie dans releves/anciens/ ; les autres feuilles ne changent pas."""
    wb = load_workbook(CLASSEUR)
    if "Projet" in wb.sheetnames:
        raise SystemExit("la feuille Projet existe déjà : rien n'est changé.")
    copie = CLASSEUR.parent / "anciens" / f"{CLASSEUR.stem}_sans_Projet.xlsx"
    copie.parent.mkdir(exist_ok=True)
    shutil.copy2(CLASSEUR, copie)
    feuille_projet(wb)
    wb.save(CLASSEUR)
    print("feuille Projet ajoutée ; copie d'avant :", copie.relative_to(PROJET))


def completer():
    """Ajoute à la feuille Projet d'un classeur existant les lignes apparues depuis, après copie dans releves/anciens/."""
    wb = load_workbook(CLASSEUR)
    ws = wb["Projet"]
    avant = [[c.value for c in r] for r in ws.iter_rows()]
    presentes = [r[0] for r in avant]
    manque = [(i, l) for i, l in enumerate(PROJET_LIGNES) if l[0] not in presentes]
    if not manque:
        raise SystemExit("la feuille Projet est complète : rien n'est changé.")
    copie = CLASSEUR.parent / "anciens" / f"{CLASSEUR.stem}_sans_{'_'.join(l[0] for _, l in manque)}.xlsx"
    copie.parent.mkdir(exist_ok=True)
    shutil.copy2(CLASSEUR, copie)
    for i, ligne in manque:
        r = [c.value for c in ws["A"]].index(PROJET_LIGNES[i - 1][0]) + 2          # sous la ligne qui la précède dans la liste
        ws.insert_rows(r)
        for j, v in enumerate(ligne, 1):
            c, modele = ws.cell(r, j, None if v == "" else v), ws.cell(r - 1, j)
            c._style = modele._style
    ajoutees = {l[0] for _, l in manque}
    assert [[c.value for c in r] for r in ws.iter_rows() if r[0].value not in ajoutees] == avant, "la feuille Projet aurait changé : rien n'est écrit"
    wb.save(CLASSEUR)
    print("lignes ajoutées :", ", ".join(sorted(ajoutees)), "; copie d'avant :", copie.relative_to(PROJET))


def creer():
    if CLASSEUR.exists():
        print(f"{CLASSEUR.relative_to(PROJET)} existe déjà : il contient vos saisies, il n'est pas remplacé.")
        return
    wb = Workbook()
    ws = wb.active
    ws.title = "Lisez-moi"
    ws.column_dimensions["A"].width, ws.column_dimensions["B"].width = 14, 100
    lignes = [("Relevés de l'atelier de la Combe", ""), ("", "Bâtiment et mesures fictifs."), ("", ""),
              ("Code", "zone - type numéro : B-S3 est la 3e zone de scanner de la mezzanine. Un code est unique et ne se réutilise pas."), ("", "")]
    lignes += [(f"Zone {k}", v) for k, v in ZONES.items()] + [("", "")] + [(f"Type {k}", v) for k, v in TYPES.items()]
    lignes += [("", ""), ("Repère", "Origine à l'angle intérieur sud-ouest du hall ; x vers l'est, y vers le nord, en mètres. Pour S et R, x et y sont le centre de la zone."),
               ("Saisir", "1. une ligne dans Implantation ; 2. les résultats dans l'onglet du type, avec le même code ; 3. enregistrer ; 4. lancer « just releves », puis « just publier »."),
               ("Onglets", "Carottes : F et C. Detection : S et R, une ligne par sens de barres. Decouvertes : D. Penetrometre : F, une ligne par couche. Autres : J, P, E, N et épaisseurs au radar. Statistiques : calculé.")]
    for i, (a, t) in enumerate(lignes, 1):
        ws.cell(i, 1, a).font = Font(name="Arial", bold=True, size=13 if i == 1 else 10)
        ws.cell(i, 2, t).font = Font(name="Arial", size=10)
        ws.cell(i, 2).alignment = Alignment(wrap_text=True, vertical="top")
    for nom, (donnees, cols) in ONGLETS.items():
        ws = wb.create_sheet(nom)
        _tete(ws, nom, cols)
        saisies = [j for j, c in enumerate(cols, 1) if c[4] is None]
        for i in range(len(donnees) + RESERVE):
            l = L0 + i
            for j, (_, _, _, fmt, formule) in enumerate(cols, 1):
                c = ws.cell(l, j)
                c.font, c.border, c.number_format = Font(name="Arial", size=10), TRAIT, "General" if fmt == "@" else fmt
                c.fill = CALCUL if formule else SAISIE
                if formule:
                    c.value = formule.format(l=l)
            if i < len(donnees):
                for j, v in zip(saisies, donnees[i]):
                    ws.cell(l, j).value = v if v != "" else None
        if nom == "Carottes":
            dv = DataValidation(type="list", formula1='"oui,non"')
            ws.add_data_validation(dv)
            dv.add(f"F{L0}:F{R2}")
    feuille_projet(wb)
    cols = [("zone", "Zone", 8, "@", None), ("n", "Carottes retenues", 10, "0", None), ("fm", "Moyenne (MPa)", 10, "0.0", None), ("s_calc", "Écart type (MPa)", 10, "0.00", None),
            ("s", "s retenu (≥ 0,08 fm)", 11, "0.00", None), ("mini", "Plus faible (MPa)", 10, "0.0", None), ("disp", "Dispersion (max − min) / moyenne", 14, "0.0%", None), ("kn", "kn", 8, "0.00", None),
            ("M", "Marge M (MPa)", 9, "0", None), ("fckis", "fck,is (MPa)", 10, "0.0", None), ("fck", "fck (MPa)", 10, "0.0", None), ("statut", "Statut", 46, "@", None)]
    ws = wb.create_sheet("Statistiques")
    _tete(ws, "Statistiques (calculées depuis l'onglet Carottes)", cols)
    v, z = f"Carottes!$K${R1}:$K${R2}", f"LEFT(Carottes!$A${R1}:$A${R2},1)"
    kn = "IF(B{l}>=30,1.73,IF(B{l}>=20,1.76,IF(B{l}>=16,1.81,IF(B{l}>=12,1.87,IF(B{l}>=10,1.92,IF(B{l}>=8,2,_xlfn.T.INV(0.95,B{l}-1)*SQRT(1+1/B{l})))))))"
    for i, k in enumerate(ZONES):
        l = L0 + i
        # plus faible et plus forte valeur par AGGREGATE (ignore les divisions par zéro)
        mini = f"_xlfn.AGGREGATE(15,6,{v}/(({z}=A{l})*({v}>0)),1)"
        maxi = f"_xlfn.AGGREGATE(14,6,{v}/(({z}=A{l})*({v}>0)),1)"
        f = [k, f"=SUMPRODUCT(({z}=A{l})*({v}>0))", f"=SUMPRODUCT(({z}=A{l})*{v})/B{l}", f"=SQRT(SUMPRODUCT(({z}=A{l})*({v}>0)*({v}-C{l})^2)/(B{l}-1))", f"=MAX(D{l},0.08*C{l})",
             "=" + mini, f"=({maxi}-F{l})/C{l}", "=" + kn.format(l=l), f"=IF(F{l}>=20,4,IF(F{l}>=16,3,IF(F{l}>=12,2,1)))",
             f'=IF(B{l}>=8,MIN(C{l}-H{l}*E{l},F{l}+I{l}),IF(G{l}<=0.15,F{l},C{l}-H{l}*E{l}))', f"=J{l}/0.85",
             f'=IF(B{l}>=8,"norme, {"{"}zone courante{"}"}",IF(G{l}<=0.15,"petite zone : plus faible valeur","hors norme : effectif insuffisant"))'.replace("{", "").replace("}", "")]
        for j, (val, col) in enumerate(zip(f, cols), 1):
            c = ws.cell(l, j, val)
            c.font, c.fill, c.border, c.number_format = Font(name="Arial", size=10), CALCUL, TRAIT, "General" if col[3] == "@" else col[3]
    CLASSEUR.parent.mkdir(exist_ok=True)
    wb.save(CLASSEUR)
    print("créé", CLASSEUR.relative_to(PROJET))


def recalculer(tmp: str, classeur: Path = CLASSEUR) -> Path:
    soffice = shutil.which("soffice") or r"C:\Program Files\LibreOffice\program\soffice.exe"
    src = Path(tmp) / "source.xlsx"
    shutil.copy(classeur, src)
    # sans valeurs en cache, LibreOffice recalcule tout : une copie réécrite par openpyxl n'en contient plus
    load_workbook(src).save(src)
    out = Path(tmp) / "recalc"
    r = subprocess.run([soffice, "--headless", "--norestore", f"-env:UserInstallation=file:///{tmp.replace(chr(92), '/')}/profil", "--convert-to",
                        "xlsx:Calc MS Excel 2007 XML", "--outdir", str(out), str(src)], capture_output=True, text=True, timeout=120)
    if not (out / "source.xlsx").exists():
        raise SystemExit("LibreOffice n'a pas recalculé la copie : " + r.stderr)
    return out / "source.xlsx"


def lecture(classeur: Path = CLASSEUR) -> dict:
    """Tables d'un classeur de relevés, recalculées et contrôlées : {onglet: [lignes]}."""
    if not classeur.exists():
        raise SystemExit(f"classeur absent : {classeur}")
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        wb = load_workbook(recalculer(tmp, classeur), data_only=True)
        tables, fautes = {}, []
        for nom in ["Projet", *ONGLETS, "Statistiques"]:
            ws = wb[nom]
            cles = [c.value for c in ws[4] if c.value]
            lignes = []
            for r in ws.iter_rows(min_row=L0, max_col=len(cles)):
                if r[0].value in (None, ""):
                    if any(c.value not in (None, "", 0) for c in r):
                        fautes.append(f"{nom}, ligne {r[0].row} : des valeurs mais pas de code")
                    continue
                for c in r:
                    if isinstance(c.value, str) and c.value.startswith("#"):
                        fautes.append(f"{nom}!{c.coordinate} : {c.value}")
                lignes.append({k: c.value for k, c in zip(cles, r)})
            tables[nom] = lignes
    impl = [l["code"] for l in tables["Implantation"]]
    fautes += [f"Implantation : code mal formé « {c} »" for c in impl if not CODE.match(str(c))]
    fautes += [f"Implantation : code en double {c}" for c in sorted({c for c in impl if impl.count(c) > 1})]
    fautes += [f"Implantation : {l['code']} sans position" for l in tables["Implantation"] if l["x"] is None or l["y"] is None]
    fautes += [f"Implantation : {l['code']}, zone sans dimensions" for l in tables["Implantation"] if l["type"] in ("S", "R") and not (l["lx"] and l["ly"])]
    vus = set()
    for nom in ONGLETS:
        if nom != "Implantation":
            for l in tables[nom]:
                vus.add(l["code"])
                if l["code"] not in impl:
                    fautes.append(f"{nom} : {l['code']} absent de l'onglet Implantation")
    if fautes:
        raise SystemExit("export refusé :\n  " + "\n  ".join(fautes))
    for c in impl:
        if c not in vus:
            print(f"  attention : {c} implanté, sans résultat")
    return tables


def exporter():
    tables = lecture()
    # contrôle : le dallage calculé dans le guide repose sur les mêmes forages
    for l in tables["Carottes"]:
        f = F.get(l["code"][2:]) if l["code"].startswith("A-F") else None
        if f and (abs(l["epaisseur"] / 1000 - f["H"]) > 5e-4 or abs(l["fcis"] - f["fc"]) > 0.15):
            print(f"  attention : {l['code']} diffère du fil rouge (H {l['epaisseur']} mm, fc,is {l['fcis']:.1f} MPa) : mettre à jour fil_rouge.py")
    DOSSIER.mkdir(exist_ok=True)
    for nom, lignes in tables.items():
        with (DOSSIER / f"{nom.lower()}.csv").open("w", encoding="utf-8", newline="") as fic:
            w = csv.DictWriter(fic, fieldnames=list(lignes[0]), lineterminator="\n")
            w.writeheader()
            for l in lignes:
                w.writerow({k: "" if v is None else (round(v, 4) if isinstance(v, float) else v) for k, v in l.items()})
        print(f"  {nom.lower()}.csv : {len(lignes)} lignes")


if __name__ == "__main__":
    {"creer": creer, "projet": ajouter_projet, "completer": completer, "exporter": exporter}[sys.argv[1] if len(sys.argv) > 1 else "exporter"]()
