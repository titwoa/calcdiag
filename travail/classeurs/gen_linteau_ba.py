"""Génère le classeur Excel de vérification d'un linteau en béton armé existant, au-dessus d'une grande baie dans un mur
de maçonnerie (cadre BA d'une porte industrielle).

Usage : python gen_linteau_ba.py <sortie.xlsx>
Questions types : ce linteau épaufré, aux aciers rouillés, porte-t-il encore la maçonnerie qu'il soutient ? À quelle
perte d'acier ne passera-t-il plus ? Sa carbonatation annonce-t-elle d'autres épaufrures ?
NF EN 1992-1-1 (§5.3.2.2 portée, §6.1 flexion, §6.2 effort tranchant, §9.2.1.4 ancrage sur appui) ; charge de la
maçonnerie par le triangle de décharge à 60° ; NF EN 1996-1-1 (§6.1.3, compression localisée sous l'appui).
"""
import sys
from openpyxl import Workbook
from openpyxl.worksheet.datavalidation import DataValidation

from commun_xlsx import put, Sheet, VERIF, F_NUM, reset, synthese, lisez_moi, finir, references, ba_donnees, ba_references, ba_calculs


def build(path):
    reset()
    wb = Workbook()
    l_ch = DataValidation(type="list", formula1='"Triangle à 60°,Rectangle (hauteur de mur entière)"', allow_blank=False)

    D = Sheet(wb, "Données", "Données d'entrée – linteau en béton armé existant",
              "Saisir les cellules jaunes à police bleue. Les aciers et l'enrobage se relèvent au sondage, à l'endroit le plus "
              "dégradé (souvent les angles, près des appuis).", first=True)
    ws = D.ws
    put(ws, "A1", '="Dossier n° "&{num}&"  –  "&{ouvrage}', F_NUM)
    ws.add_data_validation(l_ch)

    D.section("1. IDENTIFICATION")
    D.line("num", "Numéro unique du dossier de calcul (repris en tête de tous les onglets)", "N°", "—", "EXEMPLE-0007_CAL-07",
           refer="Registre des affaires (REG- / CAN-)", kind="in", fmt="@")
    D.line("ouvrage", "Ouvrage", "", "—", "Cartonnerie (cas fictif) – bâtiment C, pignon ouest (DONNÉES D'EXEMPLE)",
           kind="in", fmt="@")
    D.line("lieu", "Élément vérifié", "", "—", "Linteau du cadre BA de la porte industrielle 5,50 × 3,50 m", kind="in", fmt="@")
    D.line("investig", "Investigations de référence", "", "—", "Sondage à l'angle nord (aciers découverts), carbonatation, "
           "ferroscan", kind="in", fmt="@")
    D.line("auteur", "Auteur / indice / date", "", "—", "OLT – A0 – novembre 2026", kind="in", fmt="@")

    D.section("2. GÉOMÉTRIE")
    D.line("L0", "Ouverture libre (entre appuis)", "l0", "m", 5.50, kind="in")
    D.line("a_app", "Longueur d'appui de chaque côté", "a", "m", 0.35, kind="in")
    D.line("b", "Largeur du linteau (épaisseur du mur)", "b", "mm", 500, kind="in", fmt="0")
    D.line("h", "Hauteur du linteau", "h", "mm", 600, kind="in", fmt="0")
    D.line("dh", "Hauteur de béton perdue en sous-face (épaufrure)", "Δh", "mm", 0, comment="Une épaufrure locale aux angles "
           "réduit surtout l'ancrage ; une épaufrure filante réduit la hauteur utile.", kind="in", fmt="0")

    D.section("3. MATÉRIAUX ET ÉTAT")
    D.line("n_b", "Nombre de barres inférieures", "n", "u", 6, kind="in", fmt="0")
    D.line("phi0", "Diamètre d'origine des barres inférieures", "φ0", "mm", 25, kind="in", fmt="0")
    D.line("phir", "Diamètre résiduel mesuré", "φr", "mm", 24, refer="Sondage, pied à coulisse après brossage", kind="in",
           fmt="0.0")
    D.line("phit0", "Diamètre d'origine des cadres", "φt0", "mm", 8, kind="in", fmt="0")
    D.line("phitr", "Diamètre résiduel des cadres", "φtr", "mm", 6, kind="in", fmt="0.0")
    D.line("s_t", "Espacement des cadres", "st", "mm", 300, refer="Ferroscan", kind="in", fmt="0")
    D.line("c", "Enrobage mesuré des cadres", "c", "mm", 30, kind="in", fmt="0")
    D.line("dc", "Profondeur de carbonatation mesurée", "dc", "mm", 45, refer="NF EN 14630", kind="in", fmt="0")
    D.line("age", "Âge du béton", "t", "ans", 90, comment="Cadre BA ajouté vers 1935.", kind="in", fmt="0")
    dvs = ba_donnees(D, classe="C20/25", expo="XC4", nuance_l="Rond lisse FeE215", nuance_t="Rond lisse FeE215")

    D.section("4. CHARGES")
    D.line("mode", "Charge de la maçonnerie", "", "—", "Triangle à 60°",
           comment="Triangle à 60° : la maçonnerie forme une voûte de décharge au-dessus du triangle, à condition d'avoir "
                   "au-dessus une hauteur de mur au moins égale à sa hauteur et des trumeaux sains de part et d'autre.",
           kind="in", fmt="@", dv=l_ch)
    D.line("hm", "Hauteur de maçonnerie au-dessus du linteau", "hm", "m", 6.50, kind="in")
    D.line("gm", "Poids volumique de la maçonnerie", "γm", "kN/m³", 18, refer="Briques pleines : 18 à 19 kN/m³", kind="in",
           fmt="0")
    D.line("g_add", "Charge permanente répartie supplémentaire (plancher, toiture portés)", "g", "kN/m", 0, kind="in")
    D.line("q_add", "Charge d'exploitation répartie supplémentaire", "q", "kN/m", 0, kind="in")
    D.line("fk_m", "Résistance caractéristique de la maçonnerie sous l'appui", "fk", "MPa", 3.5,
           refer="NF EN 1996-1-1 §3.6.1.2 ; classeur de maçonnerie", kind="in", fmt="0.0")

    P = references(wb, [
        "NF EN 1992-1-1 + AN – §5.3.2.2 (portée utile), §6.1 (flexion), §6.2.2 et §6.2.3 (effort tranchant), §9.2.1.4 "
        "(ancrage des aciers inférieurs sur appui).",
        "Charge d'un linteau sous maçonnerie : triangle de décharge à 60° (usage, Guide des linteaux) " + VERIF + ".",
        "Adhérence des ronds lisses : fib Model Code 2010 §6.1.3, τ ≈ 0,3·√fck pour de bonnes conditions " + VERIF + ".",
        "Carbonatation : dc = K·√t ; temps restant avant d'atteindre l'enrobage t = (c/K)².",
        "NF EN 1996-1-1 + AN – §6.1.3 (charges concentrées), γM de la maçonnerie.",
        "H. Thonier, programme EGF 227 (linteaux) : recoupement.",
    ], [
        "COEFFICIENTS",
        ("gG", "Actions permanentes", "γG", "–", 1.35, "NF EN 1990 Tab. A1.2(B)"),
        ("gQ", "Actions variables", "γQ", "–", 1.5, "NF EN 1990 Tab. A1.2(B)"),
        ("gc", "Béton", "γc", "–", 1.5, "NF EN 1992-1-1 §2.4.2.4"),
        ("gs", "Acier", "γs", "–", 1.15, "NF EN 1992-1-1 §2.4.2.4"),
        ("gb", "Poids volumique du béton armé", "γb", "kN/m³", 25, "NF EN 1991-1-1 Annexe A"),
        ("CRdc", "Coefficient de l'effort tranchant sans armatures", "CRd,c", "–", 0.12, "NF EN 1992-1-1 §6.2.2 + AN"),
        ("k_lisse", "Adhérence des ronds lisses : τ = k·√fck / γc", "k", "–", 0.3, "fib MC 2010 " + VERIF),
        ("gM_m", "Coefficient partiel de la maçonnerie", "γM", "–", 2.5, "NF EN 1996-1-1 AN, classe d'exécution " + VERIF),
        ("beta_m", "Majoration sous charge concentrée", "β", "–", 1.2, "NF EN 1996-1-1 §6.1.3 " + VERIF),
        ("dg", "Dimension du plus gros granulat", "dg", "mm", 20, "NF EN 206 ; EC2 §8.2"),
    ])
    ba_references(P, dvs)

    S = Sheet(wb, "1_Section", "1. Section, aciers résiduels et carbonatation", "Feuille entièrement calculée.")
    ba_calculs(S, "c", "phit0")
    S.section("SECTION RÉSIDUELLE")
    S.line("fcd", "Résistance de calcul du béton", "fcd", "MPa", "={fck}/{gc}", "fck/γc", "EC2 §3.1.6", fmt="0.00")
    S.line("fyd", "Limite d'élasticité de calcul des barres", "fyd", "MPa", "={fyk}/{gs}", "fyk/γs", "EC2 §3.2.7", fmt="0.0")
    S.line("fywd", "Limite d'élasticité de calcul des cadres", "fywd", "MPa", "={fywk}/{gs}", "fywk/γs", "EC2 §3.2.7",
           fmt="0.0")
    S.line("As", "Section résiduelle des aciers inférieurs", "As", "mm²", "={n_b}*PI()*{phir}^2/4", "n·π·φr²/4", "", fmt="0")
    S.line("perte", "Perte de section", "", "%", "=1-({phir}/{phi0})^2", "1 − (φr/φ0)²", "", fmt="0%")
    S.line("d", "Hauteur utile", "d", "mm", "={h}-{dh}-{c}-{phit0}-{phi0}/2", "h − Δh − c − φt − φ/2", "", fmt="0")
    S.line("x", "Hauteur du bloc comprimé", "x", "mm", "={As}*{fyd}/(0.8*{b}*{fcd})", "As·fyd / (0,8·b·fcd)", "EC2 §3.1.7",
           fmt="0")
    S.line("z", "Bras de levier", "z", "mm", "={d}-0.4*{x}", "d − 0,4·x", "", fmt="0")
    S.line("MRd", "Moment résistant", "MRd", "kN·m", "={As}*{fyd}*{z}/1E6", "As·fyd·z", "EC2 §6.1", fmt="0.0")
    S.line("xd", "Rapport x/d (ductilité)", "x/d", "–", "={x}/{d}", "", "", "Au-delà de 0,45, rupture du béton avant "
           "plastification des aciers : prudence.", fmt="0.00")
    S.line("Kc", "Coefficient de carbonatation", "K", "mm/√an", "={dc}/SQRT({age})", "dc/√t", "", fmt="0.00")
    S.line("t_rest", "Temps restant avant que la carbonatation atteigne les cadres", "", "ans", '=IF({Kc}>0,({c}/{Kc})^2-{age},"sans objet")',
           "(c/K)² − t", "", "Négatif : c'est déjà fait.", fmt="0")
    S.line("t_carb", "Taux : dc / c", "", "%", "={dc}/{c}", "", "", fmt="0%")

    C = Sheet(wb, "2_Efforts", "2. Charges et efforts", "Linteau isostatique sur deux appuis.")
    C.line("Leff", "Portée utile", "leff", "m", "={L0}+2*MIN({h}/2000,{a_app}/2)", "l0 + 2·min(h/2 ; a/2)", "EC2 §5.3.2.2",
           fmt="0.00")
    C.line("ht", "Hauteur du triangle de décharge", "ht", "m", "={Leff}/2*TAN(RADIANS(60))", "leff/2·tan 60°", "", fmt="0.00")
    C.line("voute", "Le mur au-dessus permet-il l'effet de voûte ?", "", "—", '=IF({hm}>={ht},"Oui","Non")', "hm ≥ ht", "",
           "Sinon, le classeur charge le linteau de toute la hauteur de mur.", fmt="@")
    C.line("Wm", "Poids de maçonnerie porté", "Wm", "kN",
           '=IF(AND({mode}="Triangle à 60°",{voute}="Oui"),0.5*{Leff}*{ht},{Leff}*{hm})*{gm}*{b}/1000', "", "", fmt="0.0")
    C.line("Mm", "Moment dû à la maçonnerie", "Mm", "kN·m",
           '=IF(AND({mode}="Triangle à 60°",{voute}="Oui"),{Wm}*{Leff}/6,{Wm}*{Leff}/8)',
           "triangle : W·l/6 ; rectangle : W·l/8", "", fmt="0.0")
    C.line("gpp", "Poids propre du linteau et charge permanente ajoutée", "g", "kN/m", "={gb}*{b}*{h}/1E6+{g_add}", "", "",
           fmt="0.00")
    C.line("MEd", "Moment de calcul", "MEd", "kN·m", "={gG}*({Mm}+{gpp}*{Leff}^2/8)+{gQ}*{q_add}*{Leff}^2/8", "", "NF EN 1990 "
           "éq. 6.10", fmt="0.0")
    C.line("VEd", "Effort tranchant de calcul à l'appui", "VEd", "kN", "={gG}*({Wm}/2+{gpp}*{Leff}/2)+{gQ}*{q_add}*{Leff}/2",
           "", "", fmt="0.0")

    U = Sheet(wb, "3_Vérifications", "3. Flexion, effort tranchant, ancrage, appui", "Feuille entièrement calculée.")
    U.section("3.1 FLEXION")
    U.line("t_M", "Taux de flexion", "", "%", "={MEd}/{MRd}", "MEd/MRd", "", fmt="0%")
    U.line("phi_lim", "Diamètre résiduel en dessous duquel la flexion ne passe plus", "φlim", "mm",
           "={phir}*SQRT({MEd}/{MRd})", "φr·√(MEd/MRd), à bras de levier constant", "", "Ordre de grandeur pour fixer un "
           "seuil de surveillance.", fmt="0.0")
    U.section("3.2 EFFORT TRANCHANT")
    U.line("kv", "Coefficient d'échelle", "k", "–", "=MIN(2,1+SQRT(200/{d}))", "1 + √(200/d) ≤ 2", "EC2 §6.2.2", fmt="0.00")
    U.line("rhol", "Pourcentage d'aciers tendus", "ρl", "–", "=MIN(0.02,{As}/({b}*{d}))", "", "", fmt="0.0000")
    U.line("VRdc", "Résistance sans armatures d'effort tranchant", "VRd,c", "kN",
           "=MAX({CRdc}*{kv}*(100*{rhol}*{fck})^(1/3),0.035*{kv}^1.5*{fck}^0.5)*{b}*{d}/1000", "", "EC2 §6.2.2 " + VERIF,
           "Établie pour des barres à haute adhérence : avec des ronds lisses, à prendre avec prudence.", fmt="0.0")
    U.line("VRds", "Résistance des cadres résiduels (θ = 45°)", "VRd,s", "kN",
           "=2*PI()*{phitr}^2/4/{s_t}*0.9*{d}*{fywd}/1000", "Asw/s·z·fywd·cotθ", "EC2 §6.2.3", fmt="0.0")
    U.line("rhow", "Pourcentage de cadres résiduels", "ρw", "–", "=2*PI()*{phitr}^2/4/({s_t}*{b})", "Asw/(s·b)", "EC2 éq. 9.4",
           fmt="0.00000")
    U.line("rhowmin", "Pourcentage minimal de cadres", "ρw,min", "–", "=0.08*SQRT({fck})/{fywk}", "0,08·√fck/fyk",
           "EC2 §9.2.2(5)", "Linteau de 2 m de portée au plus : l'EC2 §6.2.1(4) admet l'absence de ce minimum.", fmt="0.00000")
    U.line("t_rhow", "Taux : cadres minimaux / cadres résiduels", "", "%", "={rhowmin}/{rhow}", "", "", fmt="0%")
    U.line("cadres", "Les cadres comptent-ils dans la résistance ?", "", "—", '=IF(AND({rhow}>={rhowmin},{VRds}>{VRdc}),"Oui","Non")',
           "ρw ≥ ρw,min et VRd,s > VRd,c", "", fmt="@")
    U.line("VRd", "Résistance retenue", "VRd", "kN", '=IF({cadres}="Oui",{VRds},{VRdc})', "", "", fmt="0.0")
    U.line("t_V", "Taux d'effort tranchant", "", "%", "={VEd}/{VRd}", "", "", fmt="0%")
    U.section("3.3 ANCRAGE DES ACIERS INFÉRIEURS SUR APPUI")
    U.line("FE", "Effort à ancrer", "FE", "kN", '=IF({cadres}="Oui",{VEd}/2,{VEd}*{d}/{z})', "VEd·al/z ; al = z/2 avec cadres à 45°, al = d sans cadres",
           "EC2 §9.2.1.4, §9.2.1.3(2)", fmt="0.0")
    U.line("fbd", "Adhérence de calcul des barres", "fbd", "MPa",
           '=IF({ha_l}="HA",2.25*0.7*0.3*{fck}^(2/3)/{gc},{k_lisse}*SQRT({fck})/{gc})',
           "HA : 2,25·fctd (EC2 éq. 8.2) ; lisse : k·√fck/γc", "EC2 §8.4.2 ; fib MC 2010", fmt="0.00")
    U.line("Fanc", "Effort ancrable sur la longueur d'appui (crochets non comptés)", "Fanc", "kN",
           "={n_b}*PI()*{phir}*MAX(0,{a_app}*1000-{c})*{fbd}/1000", "n·π·φr·(a − c)·fbd", "", fmt="0.0")
    U.line("t_anc", "Taux d'ancrage", "", "%", "={FE}/{Fanc}", "", "", "Une épaufrure à l'angle réduit l'ancrage avant la "
           "flexion.", fmt="0%")
    U.section("3.4 DISPOSITIONS : ESPACEMENTS")
    U.line("st_max", "Espacement maximal des cadres", "st,max", "mm", "=0.75*{d}", "0,75·d", "EC2 §9.2.2(6)", fmt="0")
    U.line("t_st", "Taux : espacement des cadres / maximum", "", "%", "={s_t}/{st_max}", "", "", fmt="0%")
    U.line("e_l", "Espacement libre des barres inférieures", "el", "mm",
           "=({b}-2*{c}-2*{phit0}-{n_b}*{phi0})/MAX(1,{n_b}-1)", "(b − 2c − 2φt − n·φ)/(n − 1)", "", fmt="0")
    U.line("e_min", "Espacement libre minimal", "el,min", "mm", "=MAX({phi0},{dg}+5,20)", "max(φ ; dg + 5 ; 20)",
           "EC2 §8.2(2) + AN", fmt="0")
    U.line("t_el", "Taux : espacement minimal / espacement libre", "", "%", "={e_min}/MAX({e_l},1)", "", "",
           "Au-delà de 100 %, barres trop serrées : bétonnage et adhérence douteux.", fmt="0%")
    U.section("3.5 COMPRESSION DE LA MAÇONNERIE SOUS L'APPUI")
    U.line("s_app", "Contrainte sous l'appui", "σ", "MPa", "={VEd}*1000/({b}*{a_app}*1000)", "VEd / (b·a)", "", fmt="0.00")
    U.line("fd_app", "Résistance de calcul sous charge concentrée", "β·fd", "MPa", "={beta_m}*{fk_m}/{gM_m}", "β·fk/γM",
           "NF EN 1996-1-1 §6.1.3", fmt="0.00")
    U.line("t_app", "Taux d'appui", "", "%", "={s_app}/{fd_app}", "", "", fmt="0%")

    synthese(wb, "4_Synthèse", "Synthèse : linteau en béton armé existant",
             '="Élément : "&{lieu}&"  –  "&{investig}&"  –  "&{auteur}',
             [dict(lab="Flexion (kN·m)", ex="={MEd}", val="={MRd}", t="{t_M}", ref="EC2 §6.1", onglet="3_Vérifications",
                   fmt="0.0", expl="Requise : moment de calcul sous la maçonnerie ; admissible : moment des aciers résiduels."),
              dict(lab="Effort tranchant (kN)", ex="={VEd}", val="={VRd}", t="{t_V}", ref="EC2 §6.2", onglet="3_Vérifications",
                   fmt="0.0"),
              dict(lab="Ancrage des aciers sur appui (kN)", ex="={FE}", val="={Fanc}", t="{t_anc}", ref="EC2 §9.2.1.4",
                   onglet="3_Vérifications", fmt="0.0"),
              dict(lab="Maçonnerie sous l'appui (MPa)", ex="={s_app}", val="={fd_app}", t="{t_app}", ref="EC6 §6.1.3",
                   onglet="3_Vérifications", fmt="0.00"),
              dict(lab="Quantité minimale de cadres (–)", ex="={rhowmin}", val="={rhow}", t="{t_rhow}", ref="EC2 §9.2.2(5)",
                   onglet="3_Vérifications", fmt="0.00000"),
              dict(lab="Espacement des cadres (mm)", ex="={s_t}", val="={st_max}", t="{t_st}", ref="EC2 §9.2.2",
                   onglet="3_Vérifications", fmt="0"),
              dict(lab='="Enrobage requis en "&{expo}&" / mesuré (mm)"', ex="={cnom_req}", val="={c}", t="{t_cnom}",
                   ref="EC2 §4.4.1", onglet="1_Section", fmt="0",
                   expl="Requise : enrobage nominal pour la classe d'exposition ; admissible : enrobage mesuré."),
              dict(lab="Front de carbonatation / enrobage (mm)", ex="={dc}", val="={c}", t="{t_carb}", ref="NF EN 14630",
                   onglet="1_Section", fmt="0", expl="Plus de 100 % : la corrosion des aciers peut se poursuivre.")],
             "linteau apte à porter la maçonnerie",
             "vérification(s) NOK : linteau à réparer, soulager ou doubler",
             [("Béton ; exposition ; classe structurale",
               '=IF({fck_mes}<>"","fck mesuré "&{fck_mes}&" MPa",{classe_b})&" ; "&{expo}&" ; S"&{cl_S}', "@"),
              ("Nuances : barres ; cadres", '={nuance_l}&" ; "&{nuance_t}', "@"),
              ("Aciers inférieurs résiduels (perte)", '={n_b}&" Ø"&{phir}&" ("&TEXT({perte},"0%")&")"', "@"),
              ("Charge de la maçonnerie", '=IF(AND({mode}="Triangle à 60°",{voute}="Oui"),"triangle à 60°, ","toute la '
               'hauteur, ")&TEXT({Wm},"0")&" kN"', "@"),
              ("Diamètre résiduel limite en flexion (mm)", "={phi_lim}", "0.0"),
              ("Temps avant que la carbonatation atteigne les cadres (ans)", "={t_rest}", "0")],
             ["Le triangle de décharge suppose une maçonnerie saine au-dessus et des trumeaux capables de reprendre la "
              "poussée ; une fissure en escalier au-dessus du linteau l'interdit. Flèche non vérifiée (élément ancien).",
              "Ronds lisses : effort tranchant et adhérence à prendre avec prudence. Valeurs « " + VERIF + " » à confirmer."])
    lisez_moi(wb, "Vérification d'un linteau en béton armé existant",
              "NF EN 1992-1-1, NF EN 1996-1-1 et leurs annexes nationales",
              [("OBJET", None),
               ("", "Dire si un linteau ancien, épaufré et aux aciers corrodés, porte la maçonnerie qu'il soutient, et à "
                    "quelle perte d'acier il ne la porterait plus."),
               ("MODE D'EMPLOI", None),
               ("Données", "Seul onglet à remplir. Diamètres et enrobage relevés au sondage."),
               ("1_Section", "Aciers résiduels, moment résistant, carbonatation."),
               ("2_Efforts", "Triangle de décharge, moment et effort tranchant."),
               ("3_Vérifications", "Flexion, effort tranchant, ancrage, appui sur la maçonnerie."),
               ("4_Synthèse", "Seul onglet à copier dans le rapport.")])
    return finir(wb, path, ["Données", "1_Section", "2_Efforts", "3_Vérifications", "4_Synthèse", "Références", "Lisez-moi"])


if __name__ == "__main__":
    build(sys.argv[1])
