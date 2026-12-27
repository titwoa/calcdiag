"""Génère le classeur Excel de vérification d'une semelle filante existante sous un mur porteur (béton non armé ou
maçonnerie de moellons).

Usage : python gen_semelle_filante.py <sortie.xlsx>
Questions types : la fondation d'un mur ancien porte-t-elle le mur et les charges nouvelles (plancher remis en charge,
toiture alourdie) ? Quelle largeur faudrait-il ? La semelle diffuse-t-elle la charge jusqu'à son bord ?
NF P94-261 (portance pressiométrique), NF EN 1992-1-1 §12.9.3 (semelle en béton non armé), règle de diffusion pour la
maçonnerie. Un mur ancien sans fissure de tassement a fait la preuve de sa fondation pour les charges qu'il a portées
(ISO 13822) : le calcul justifie surtout ce qui change.
"""
import sys
from openpyxl import Workbook
from openpyxl.worksheet.datavalidation import DataValidation

from commun_xlsx import put, Sheet, VERIF, F_NUM, reset, synthese, lisez_moi, finir, references


def build(path):
    reset()
    wb = Workbook()
    l_mat = DataValidation(type="list", formula1='"Béton non armé,Maçonnerie de moellons"', allow_blank=False)
    D = Sheet(wb, "Données", "Données d'entrée – semelle filante sous un mur porteur",
              "Saisir les cellules jaunes à police bleue. Charges par mètre de mur ; dimensions relevées en fouille.", first=True)
    ws = D.ws
    put(ws, "A1", '="Dossier n° "&{num}&"  –  "&{ouvrage}', F_NUM)
    ws.add_data_validation(l_mat)

    D.section("1. IDENTIFICATION")
    D.line("num", "Numéro unique du dossier de calcul (repris en tête de tous les onglets)", "N°", "—", "EXEMPLE-0009_CAL-09",
           refer="Registre des affaires (REG- / CAN-)", kind="in", fmt="@")
    D.line("ouvrage", "Ouvrage", "", "—", "Cartonnerie (cas fictif) – bâtiment C (DONNÉES D'EXEMPLE)", kind="in", fmt="@")
    D.line("lieu", "Élément vérifié", "", "—", "Semelle filante du mur gouttereau sud", kind="in", fmt="@")
    D.line("investig", "Investigations de référence", "", "—", "Fouille au pied du mur, pressiomètre au droit du poteau "
           "central", kind="in", fmt="@")
    D.line("auteur", "Auteur / indice / date", "", "—", "OLT – A0 – novembre 2026", kind="in", fmt="@")

    D.section("2. MUR ET CHARGES (par mètre)")
    D.line("t", "Épaisseur du mur", "t", "m", 0.50, kind="in")
    D.line("Hm", "Hauteur du mur au-dessus de la semelle", "Hm", "m", 6.65, kind="in")
    D.line("gm", "Poids volumique de la maçonnerie", "γm", "kN/m³", 18, kind="in", fmt="0")
    D.line("NG_t", "Charges permanentes en tête (toiture, panneaux, plafond)", "NG", "kN/m", 6.8, kind="in", fmt="0.0")
    D.line("NQ_t", "Charges variables en tête (neige)", "NQ", "kN/m", 3.2, kind="in", fmt="0.0")
    D.line("NG_f", "Plancher porté, charges permanentes", "NG,f", "kN/m", 1.5, kind="in", fmt="0.0")
    D.line("NQ_f", "Plancher porté, exploitation", "NQ,f", "kN/m", 9.7, kind="in", fmt="0.0")

    D.section("3. SEMELLE (fouille)")
    D.line("mat", "Constitution de la semelle", "", "—", "Maçonnerie de moellons", kind="in", fmt="@", dv=l_mat)
    D.line("B", "Largeur de la semelle", "B", "m", 0.70, kind="in")
    D.line("hF", "Hauteur de la semelle", "hF", "m", 0.60, kind="in")
    D.line("Df", "Profondeur de la base sous le sol fini", "D", "m", 0.80, kind="in")
    D.line("gs_f", "Poids volumique de la semelle", "γF", "kN/m³", 22, kind="in", fmt="0")
    D.line("fck", "Béton non armé : résistance caractéristique", "fck", "MPa", 12, refer="Carottes ; gros béton ancien",
           kind="in", fmt="0.0")

    D.section("4. SOL")
    D.line("ple", "Pression limite nette équivalente sous la semelle", "ple*", "MPa", 0.60, refer="Pressiomètre NF P94-110-1",
           kind="in")
    D.line("kp", "Facteur de portance (semelle filante)", "kp", "–", 0.8, refer="NF P94-261 Annexe D " + VERIF,
           comment="Semelle filante peu encastrée dans un sol fin : 0,8 environ.", kind="in")
    D.line("gsol", "Poids volumique du remblai", "γ", "kN/m³", 18, kind="in", fmt="0")

    references(wb, [
        "NF P94-261 – Fondations superficielles : portance pressiométrique (Annexe D), γR;v = 1,4, γR;d;v = 1,2 à l'ELU, "
        "2,3 à l'ELS " + VERIF + ".",
        "NF EN 1992-1-1 §12.9.3 : semelle en béton non armé, 0,85·hF/a ≥ √(3·σgd/fctd,pl).",
        "Maçonnerie de fondation : diffusion de la charge dans un angle de 30° sur la verticale (règle de l'art) " + VERIF + ".",
        "ISO 13822 : évaluation des constructions existantes, preuve par l'usage.",
    ], [
        "COEFFICIENTS",
        ("gG", "Actions permanentes", "γG", "–", 1.35, "NF EN 1990 Tab. A1.2(B)"),
        ("gQ", "Actions variables", "γQ", "–", 1.5, "NF EN 1990 Tab. A1.2(B)"),
        ("gRv", "Portance : coefficient partiel", "γR;v", "–", 1.4, "NF P94-261 " + VERIF),
        ("gRd", "Portance : coefficient de modèle", "γR;d;v", "–", 1.2, "NF P94-261 " + VERIF),
        ("gELS", "Portance à l'ELS", "γELS", "–", 2.3, "NF P94-261 " + VERIF),
        ("gc", "Béton", "γc", "–", 1.5, "NF EN 1992-1-1 §2.4.2.4"),
        ("act_pl", "Béton non armé en traction", "αct,pl", "–", 0.8, "NF EN 1992-1-1 §12.3.1"),
        ("ang", "Angle de diffusion dans la maçonnerie, sur la verticale", "θ", "°", 30, "Règle de l'art " + VERIF),
    ])

    C = Sheet(wb, "1_Charges", "1. Charges au niveau de la base", "Par mètre de mur. Feuille entièrement calculée.")
    C.line("Wm", "Poids du mur", "Wm", "kN/m", "={gm}*{t}*{Hm}", "γm·t·Hm", "", fmt="0.0")
    C.line("Wf", "Poids de la semelle", "Wf", "kN/m", "={gs_f}*{B}*{hF}", "γF·B·hF", "", fmt="0.0")
    C.line("Wt", "Poids des terres sur les débords", "Wt", "kN/m", "={gsol}*MAX(0,{B}-{t})*MAX(0,{Df}-{hF})", "", "", fmt="0.0")
    C.line("NG", "Charges permanentes totales", "G", "kN/m", "={NG_t}+{NG_f}+{Wm}+{Wf}+{Wt}", "", "", fmt="0.0")
    C.line("NQ", "Charges variables totales", "Q", "kN/m", "={NQ_t}+{NQ_f}", "", "", fmt="0.0")
    C.line("NEd", "Charge de calcul (ELU)", "NEd", "kN/m", "={gG}*{NG}+{gQ}*{NQ}", "1,35 G + 1,5 Q", "NF EN 1990 éq. 6.10",
           fmt="0.0")
    C.line("Nser", "Charge de service (ELS caractéristique)", "Nser", "kN/m", "={NG}+{NQ}", "", "", fmt="0.0")

    V = Sheet(wb, "2_Vérifications", "2. Sol et semelle", "Feuille entièrement calculée.")
    V.section("2.1 PORTANCE (NF P94-261)")
    V.line("sELU", "Contrainte de calcul sous la semelle", "σELU", "kPa", "={NEd}/{B}", "NEd/B", "", fmt="0")
    V.line("sELS", "Contrainte de service", "σELS", "kPa", "={Nser}/{B}", "", "", fmt="0")
    V.line("qnet", "Pression nette de rupture", "qnet", "kPa", "={kp}*{ple}*1000", "kp·ple*", "", fmt="0")
    V.line("q0", "Contrainte des terres au niveau de la base", "q0", "kPa", "={gsol}*{Df}", "", "", fmt="0")
    V.line("qRd", "Contrainte admissible ELU", "qRd", "kPa", "={qnet}/({gRv}*{gRd})+{q0}", "", "", fmt="0")
    V.line("qELS", "Contrainte admissible ELS", "qELS", "kPa", "={qnet}/{gELS}+{q0}", "", "", fmt="0")
    V.line("t_sU", "Taux sol ELU", "", "%", "={sELU}/{qRd}", "", "", fmt="0%")
    V.line("t_sS", "Taux sol ELS", "", "%", "={sELS}/{qELS}", "", "", fmt="0%")
    V.line("B_req", "Largeur nécessaire (ELU)", "Breq", "m", "={NEd}/{qRd}", "", "", "Poids de la semelle actuelle conservé.",
           fmt="0.00")
    V.section("2.2 SEMELLE")
    V.line("a", "Débord de chaque côté du mur", "a", "m", "=MAX(0,({B}-{t})/2)", "(B − t)/2", "", fmt="0.00")
    V.line("fctd", "Béton : résistance en traction de calcul", "fctd,pl", "MPa", "={act_pl}*0.7*0.3*{fck}^(2/3)/{gc}", "", "EC2",
           fmt="0.00")
    V.line("t_sem", "Taux de la semelle", "", "%",
           '=IF({a}<=0,0,IF({mat}="Béton non armé",SQRT(3*{NEd}/{B}/1000/{fctd})/0.85/({hF}/{a}),{a}/({hF}*TAN(RADIANS({ang})))))',
           "béton : rapport nécessaire / rapport réel ; maçonnerie : débord / (hF·tan θ)", "EC2 §12.9.3 ; diffusion", fmt="0%")

    synthese(wb, "3_Synthèse", "Synthèse : semelle filante sous un mur porteur",
             '="Élément : "&{lieu}&"  –  "&{investig}&"  –  "&{auteur}',
             [dict(lab="Sol sous la semelle, ELU (kPa)", ex="={sELU}", val="={qRd}", t="{t_sU}", ref="NF P94-261",
                   onglet="2_Vérifications", fmt="0"),
              dict(lab="Sol sous la semelle, ELS (kPa)", ex="={sELS}", val="={qELS}", t="{t_sS}", ref="NF P94-261",
                   onglet="2_Vérifications", fmt="0"),
              dict(lab='="Semelle en "&LOWER({mat})&" : diffusion jusqu\'au bord"', ex="={a}", val="={a}/MAX({t_sem},0.0001)",
                   t="{t_sem}", ref="EC2 §12.9.3 ; règle de l'art", onglet="2_Vérifications", fmt="0.00")],
             "fondation apte aux charges déclarées", "vérification(s) NOK : fondation à élargir ou à reprendre",
             [("Charges par mètre : G ; Q (kN/m)", '=TEXT({NG},"0.0")&" ; "&TEXT({NQ},"0.0")', "@"),
              ("Largeur actuelle / nécessaire (m)", '=TEXT({B},"0.00")&" / "&TEXT({B_req},"0.00")', "@")],
             ["Charge centrée sur la semelle ; tassement non calculé. Un mur ancien sans fissure de tassement a prouvé sa "
              "fondation pour les charges qu'il a portées (ISO 13822) : le calcul justifie surtout les charges nouvelles.",
              "Valeurs « " + VERIF + " » à confirmer."])
    lisez_moi(wb, "Vérification d'une semelle filante sous un mur porteur", "NF P94-261, NF EN 1992-1-1",
              [("OBJET", None),
               ("", "Dire si la fondation d'un mur ancien porte le mur et les charges qu'on lui ajoute, et quelle largeur il "
                    "lui faudrait sinon."),
               ("MODE D'EMPLOI", None),
               ("Données", "Seul onglet à remplir ; dimensions relevées en fouille."),
               ("1_Charges", "Charges par mètre au niveau de la base."),
               ("2_Vérifications", "Portance du sol, diffusion dans la semelle."),
               ("3_Synthèse", "Seul onglet à copier dans le rapport.")])
    return finir(wb, path, ["Données", "1_Charges", "2_Vérifications", "3_Synthèse", "Références", "Lisez-moi"])


if __name__ == "__main__":
    build(sys.argv[1])
