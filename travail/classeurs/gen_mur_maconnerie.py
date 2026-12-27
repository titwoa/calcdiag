"""Génère le classeur Excel de vérification d'un mur porteur en maçonnerie ancienne (briques pleines, mortier de chaux) :
appui concentré d'une poutre et compression du mur sous les charges d'un plancher.

Usage : python gen_mur_maconnerie.py <sortie.xlsx>
Questions types : la poutre maîtresse peut-elle s'appuyer directement sur la brique, ou faut-il un sommier ? Le mur
porte-t-il le plancher remis en charge, avec l'excentricité de l'appui des solives dans leurs empochements ?
NF EN 1996-1-1 (§3.6.1.2 résistance caractéristique, §6.1.2 et Annexe G réduction Φ, §6.1.3 charges concentrées).
"""
import sys
from openpyxl import Workbook

from commun_xlsx import put, Sheet, VERIF, F_NUM, reset, synthese, lisez_moi, finir, references


def build(path):
    reset()
    wb = Workbook()
    D = Sheet(wb, "Données", "Données d'entrée – mur porteur en maçonnerie ancienne",
              "Saisir les cellules jaunes à police bleue. Charges par mètre de mur pour la section courante ; charge de la "
              "poutre pour l'appui concentré.", first=True)
    ws = D.ws
    put(ws, "A1", '="Dossier n° "&{num}&"  –  "&{ouvrage}', F_NUM)

    D.section("1. IDENTIFICATION")
    D.line("num", "Numéro unique du dossier de calcul (repris en tête de tous les onglets)", "N°", "—", "EXEMPLE-0008_CAL-08",
           refer="Registre des affaires (REG- / CAN-)", kind="in", fmt="@")
    D.line("ouvrage", "Ouvrage", "", "—", "Cartonnerie (cas fictif) – bâtiment C (DONNÉES D'EXEMPLE)", kind="in", fmt="@")
    D.line("lieu", "Élément vérifié", "", "—", "Pignon est (appui de l'IPN) et gouttereau sud (appui des solives)", kind="in",
           fmt="@")
    D.line("investig", "Investigations de référence", "", "—", "Briques prélevées (compression), mortier gratté (chaux), "
           "relevé des empochements", kind="in", fmt="@")
    D.line("auteur", "Auteur / indice / date", "", "—", "OLT – A0 – novembre 2026", kind="in", fmt="@")

    D.section("2. MAÇONNERIE")
    D.line("fb", "Résistance normalisée des briques", "fb", "MPa", 12, refer="Essai de compression sur briques prélevées, "
           "NF EN 772-1", kind="in", fmt="0.0")
    D.line("fm", "Résistance du mortier", "fm", "MPa", 1.0, refer="Mortier de chaux ancien : 0,5 à 2 MPa " + VERIF,
           kind="in", fmt="0.0")
    D.line("t", "Épaisseur du mur", "t", "m", 0.50, kind="in")
    D.line("gm", "Poids volumique de la maçonnerie", "γm", "kN/m³", 18, kind="in", fmt="0")

    D.section("3. APPUI CONCENTRÉ D'UNE POUTRE")
    D.line("NG_p", "Réaction permanente de la poutre", "RG", "kN", 4.4, refer="Classeur de la poutre (appui de rive)",
           kind="in", fmt="0.0")
    D.line("NQ_p", "Réaction d'exploitation de la poutre", "RQ", "kN", 29.1, refer="Classeur de la poutre (appui de rive)",
           kind="in", fmt="0.0")
    D.line("lb", "Largeur de l'appui (largeur de l'aile ou de la platine)", "lb", "m", 0.125, kind="in", fmt="0.000")
    D.line("pb", "Profondeur d'appui dans le mur", "pb", "m", 0.20, kind="in")
    D.line("a1", "Distance de l'appui au bord du mur le plus proche", "a1", "m", 5.0, kind="in")
    D.line("hc", "Hauteur du mur sous l'appui", "hc", "m", 3.30, kind="in")

    D.section("4. MUR SOUS UN PLANCHER (par mètre)")
    D.line("h_et", "Hauteur du mur entre le sol et le plancher", "h", "m", 3.50, kind="in")
    D.line("rho2", "Coefficient de maintien du mur", "ρ2", "–", 1.0, refer="NF EN 1996-1-1 §5.5.1.2(11)",
           comment="1 : planchers en bois. 0,75 : planchers en béton appuyés sur 2/3 de l'épaisseur au moins, sauf excentricité "
                   "en tête > 0,25·t. Mur libre en tête : hors de ce classeur.", kind="in")
    D.line("NG_s", "Charge permanente venant d'au-dessus du plancher (toiture, mur)", "NG,s", "kN/m", 33.7, comment="Toiture 5,3 kN/m + mur de 3,15 m au-dessus du plancher (0,50 × 18 kN/m³).", kind="in",
           fmt="0.0")
    D.line("NQ_s", "Charge variable venant d'au-dessus (neige du site : 0,60 kN/m² sur 5,3 m de demi-portée)", "NQ,s", "kN/m", 3.2, kind="in", fmt="0.0")
    D.line("NG_f", "Charge permanente du plancher (réaction des solives)", "NG,f", "kN/m", 1.5, kind="in", fmt="0.0")
    D.line("NQ_f", "Charge d'exploitation du plancher (réaction des solives)", "NQ,f", "kN/m", 9.7, kind="in", fmt="0.0")
    D.line("a_emp", "Profondeur d'appui des solives (empochement)", "aemp", "m", 0.15, kind="in")

    references(wb, [
        "NF EN 1996-1-1 + AN – §3.6.1.2 (fk = K·fb^0,7·fm^0,3), §5.5.1 (hauteur et épaisseur effectives), §6.1.2 et Annexe G "
        "(coefficient de réduction Φ), §6.1.3 (charges concentrées).",
        "Mortiers de chaux anciens et briques pleines : résistances indicatives à confirmer par essai " + VERIF + ".",
    ], [
        "COEFFICIENTS",
        ("gG", "Actions permanentes", "γG", "–", 1.35, "NF EN 1990 Tab. A1.2(B)"),
        ("gQ", "Actions variables", "γQ", "–", 1.5, "NF EN 1990 Tab. A1.2(B)"),
        ("K", "Constante de la maçonnerie (briques du groupe 1, mortier courant)", "K", "–", 0.55,
         "NF EN 1996-1-1 Tab. 3.3 + AN " + VERIF),
        ("gM", "Coefficient partiel de la maçonnerie", "γM", "–", 2.5, "NF EN 1996-1-1 AN, classe d'exécution " + VERIF),
        ("KE", "Rapport E / fk", "KE", "–", 1000, "NF EN 1996-1-1 §3.7.2"),
    ])

    M = Sheet(wb, "1_Appui", "1. Résistance de la maçonnerie et appui concentré", "Feuille entièrement calculée.")
    M.line("fk", "Résistance caractéristique en compression", "fk", "MPa", "={K}*{fb}^0.7*{fm}^0.3", "K·fb^0,7·fm^0,3",
           "EC6 §3.6.1.2", fmt="0.00")
    M.line("fd", "Résistance de calcul", "fd", "MPa", "={fk}/{gM}", "fk/γM", "", fmt="0.00")
    M.line("NEdc", "Charge concentrée de calcul", "NEdc", "kN", "={gG}*{NG_p}+{gQ}*{NQ_p}", "", "", fmt="0.0")
    M.line("Ab", "Aire d'appui", "Ab", "m²", "={lb}*{pb}", "lb·pb", "", fmt="0.0000")
    M.line("lefm", "Longueur de diffusion à mi-hauteur", "lefm", "m", "={lb}+{hc}/SQRT(3)", "lb + hc/√3 (diffusion à 60°)",
           "EC6 Fig. 6.2", fmt="0.00")
    M.line("rA", "Rapport Ab / Aef", "", "–", "=MIN(0.45,{Ab}/({lefm}*{t}))", "≤ 0,45", "", fmt="0.000")
    M.line("beta", "Coefficient de majoration", "β", "–",
           "=MAX(1,MIN((1+0.3*{a1}/{hc})*(1.5-1.1*{rA}),1.25+{a1}/(2*{hc}),1.5))", "", "EC6 §6.1.3 éq. 6.10", fmt="0.00")
    M.line("NRdc", "Résistance sous la charge concentrée", "NRdc", "kN", "={beta}*{Ab}*{fd}*1000", "β·Ab·fd", "EC6 éq. 6.9",
           fmt="0.0")
    M.line("t_app", "Taux d'appui", "", "%", "={NEdc}/{NRdc}", "", "", fmt="0%")
    M.line("e_c", "Excentricité de la charge concentrée", "e", "m", "={t}/2-{pb}/2", "t/2 − pb/2", "", fmt="0.000")
    M.line("t_ec", "Taux : excentricité / (t/4)", "", "%", "={e_c}/({t}/4)", "≤ t/4", "EC6 §6.1.3",
           "Au-delà, la formule de l'appui concentré ne s'applique pas : allonger l'appui ou poser un sommier.", fmt="0%")
    M.line("Ab_req", "Aire d'appui nécessaire (sommier, platine)", "Ab,req", "m²", "={NEdc}/({beta}*{fd}*1000)", "", "",
           "Aire à donner au sommier en béton ou à la platine de répartition.", fmt="0.0000")

    W = Sheet(wb, "2_Mur", "2. Mur sous un plancher : compression en tête et à mi-hauteur",
              "Par mètre de mur. Les solives s'appuient au bord de leur empochement : la charge du plancher est excentrée.")
    W.line("hef", "Hauteur effective", "hef", "m", "={rho2}*{h_et}", "ρ2·h", "EC6 §5.5.1.2", fmt="0.00")
    W.line("elan", "Élancement", "hef/tef", "–", "={hef}/{t}", "", "EC6 §5.5.1.4 (≤ 27)", fmt="0.0")
    W.line("t_elan", "Taux : élancement / 27", "", "%", "={elan}/27", "", "", fmt="0%")
    W.line("Nid", "Effort de calcul en tête (sous le plancher)", "Nid", "kN/m",
           "={gG}*({NG_s}+{NG_f})+{gQ}*({NQ_s}+{NQ_f})", "", "", fmt="0.0")
    W.line("ef", "Excentricité de la charge du plancher", "ef", "m", "={t}/2-{a_emp}/3", "t/2 − aemp/3", "", fmt="0.000")
    W.line("einit", "Excentricité initiale", "einit", "m", "={hef}/450", "hef/450", "EC6 §5.5.1.1", fmt="0.000")
    W.line("ei", "Excentricité en tête", "ei", "m", "=MAX(0.05*{t},({gG}*{NG_f}+{gQ}*{NQ_f})*{ef}/{Nid}+{einit})",
           "Mid/Nid + einit ≥ 0,05·t", "EC6 éq. 6.5", fmt="0.000")
    W.line("Phi_i", "Coefficient de réduction en tête", "Φi", "–", "=1-2*{ei}/{t}", "1 − 2·ei/t", "EC6 éq. 6.4", fmt="0.000")
    W.line("NRd_i", "Résistance en tête", "NRd", "kN/m", "={Phi_i}*{t}*{fd}*1000", "Φi·t·fd", "EC6 éq. 6.2", fmt="0.0")
    W.line("t_i", "Taux en tête", "", "%", "={Nid}/{NRd_i}", "", "", fmt="0%")
    W.line("Nmd", "Effort de calcul à mi-hauteur", "Nmd", "kN/m", "={Nid}+{gG}*{gm}*{t}*{h_et}/2", "", "", fmt="0.0")
    W.line("emk", "Excentricité à mi-hauteur", "emk", "m",
           "=MAX(0.05*{t},0.5*({gG}*{NG_f}+{gQ}*{NQ_f})*{ef}/{Nmd}+{einit})", "Mmd/Nmd + einit ≥ 0,05·t (fluage négligé, "
           "hef/tef ≤ 15)", "EC6 §6.1.2.2", fmt="0.000")
    W.line("lamb", "Élancement réduit", "λ", "–", "={elan}*SQRT(1/{KE})", "hef/tef·√(fk/E)", "EC6 Annexe G", fmt="0.000")
    W.line("Phi_m", "Coefficient de réduction à mi-hauteur", "Φm", "–",
           "=(1-2*{emk}/{t})*EXP(-((({lamb}-0.063)/(0.73-1.17*{emk}/{t}))^2)/2)", "A1·e^(−u²/2)", "EC6 Annexe G", fmt="0.000")
    W.line("NRd_m", "Résistance à mi-hauteur", "NRd", "kN/m", "={Phi_m}*{t}*{fd}*1000", "Φm·t·fd", "", fmt="0.0")
    W.line("t_m", "Taux à mi-hauteur", "", "%", "={Nmd}/{NRd_m}", "", "", fmt="0%")

    synthese(wb, "3_Synthèse", "Synthèse : mur porteur en maçonnerie ancienne",
             '="Élément : "&{lieu}&"  –  "&{investig}&"  –  "&{auteur}',
             [dict(lab="Appui concentré de la poutre (kN)", ex="={NEdc}", val="={NRdc}", t="{t_app}", ref="EC6 §6.1.3",
                   onglet="1_Appui", fmt="0.0", expl="Charge directement posée sur la brique, sans sommier."),
              dict(lab="Position de la charge concentrée (m)", ex="={e_c}", val="={t}/4", t="{t_ec}", ref="EC6 §6.1.3",
                   onglet="1_Appui", fmt="0.000"),
              dict(lab="Mur en tête, sous le plancher (kN/m)", ex="={Nid}", val="={NRd_i}", t="{t_i}", ref="EC6 §6.1.2",
                   onglet="2_Mur", fmt="0.0"),
              dict(lab="Mur à mi-hauteur (kN/m)", ex="={Nmd}", val="={NRd_m}", t="{t_m}", ref="EC6 Annexe G", onglet="2_Mur",
                   fmt="0.0"),
              dict(lab="Élancement du mur (–)", ex="={elan}", val=27, t="{t_elan}", ref="EC6 §5.5.1.4", onglet="2_Mur",
                   fmt="0.0")],
             "maçonnerie apte aux charges déclarées",
             "vérification(s) NOK : sommier, platine ou renfort à prévoir",
             [("Résistance caractéristique / de calcul (MPa)", '=TEXT({fk},"0.00")&" / "&TEXT({fd},"0.00")', "@"),
              ("Aire d'appui nécessaire sous la poutre (cm²)", "={Ab_req}*10000", "0"),
              ("Coefficients de réduction Φ en tête / à mi-hauteur", '=TEXT({Phi_i},"0.00")&" / "&TEXT({Phi_m},"0.00")', "@")],
             ["Maçonnerie supposée saine et liaisonnée : une fissure verticale, un vide, un joint dégarni ou une brique "
              "délitée se traitent avant tout calcul. Charges horizontales (vent, poussée de la charpente) non vérifiées.",
              "Valeurs « " + VERIF + " » à confirmer, résistances par essai de préférence."])
    lisez_moi(wb, "Vérification d'un mur porteur en maçonnerie ancienne",
              "NF EN 1996-1-1 et annexe nationale",
              [("OBJET", None),
               ("", "Dire si une poutre peut s'appuyer directement sur la brique et si le mur porte le plancher remis en "
                    "charge."),
               ("MODE D'EMPLOI", None),
               ("Données", "Seul onglet à remplir. Résistances des briques et du mortier mesurées de préférence."),
               ("1_Appui", "Résistance de la maçonnerie, appui concentré, aire de sommier nécessaire."),
               ("2_Mur", "Compression du mur en tête et à mi-hauteur, excentricité des solives."),
               ("3_Synthèse", "Seul onglet à copier dans le rapport.")])
    return finir(wb, path, ["Données", "1_Appui", "2_Mur", "3_Synthèse", "Références", "Lisez-moi"])


if __name__ == "__main__":
    build(sys.argv[1])
