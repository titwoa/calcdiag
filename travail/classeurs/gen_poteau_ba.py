"""Génère le classeur Excel de vérification d'un poteau en béton armé existant et de sa semelle isolée.

Usage : python gen_poteau_ba.py <sortie.xlsx>
Questions types : ce poteau ancien, avec ses aciers rouillés, porte-t-il la réaction de la poutre sous le nouvel usage ?
Sa semelle, souvent petite et non armée, la transmet-elle au sol sans poinçonner ni tasser ?
NF EN 1992-1-1 (méthode simplifiée des Recommandations professionnelles pour les poteaux, §9.5, §12.9.3),
NF P94-261 (portance pressiométrique des fondations superficielles).
"""
import sys
from openpyxl import Workbook
from openpyxl.worksheet.datavalidation import DataValidation

from commun_xlsx import put, Sheet, VERIF, F_NUM, reset, synthese, lisez_moi, finir, references, ba_donnees, ba_references, ba_calculs


def build(path):
    reset()
    wb = Workbook()
    oui_non = DataValidation(type="list", formula1='"Oui,Non"', allow_blank=False)

    D = Sheet(wb, "Données", "Données d'entrée – poteau en béton armé existant et sa semelle",
              "Saisir les cellules jaunes à police bleue. Les efforts en tête viennent du classeur de la poutre portée "
              "(réactions G et Q du poteau le plus chargé).", first=True)
    ws = D.ws
    put(ws, "A1", '="Dossier n° "&{num}&"  –  "&{ouvrage}', F_NUM)
    ws.add_data_validation(oui_non)

    D.section("1. IDENTIFICATION")
    D.line("num", "Numéro unique du dossier de calcul (repris en tête de tous les onglets)", "N°", "—", "EXEMPLE-0005_CAL-05",
           refer="Registre des affaires (REG- / CAN-)", kind="in", fmt="@")
    D.line("ouvrage", "Ouvrage", "", "—", "Cartonnerie (cas fictif) – bâtiment C, mezzanine (DONNÉES D'EXEMPLE)", kind="in",
           fmt="@")
    D.line("lieu", "Élément vérifié", "", "—", "Poteau BA central sous l'IPN 300 (le plus chargé) et sa semelle", kind="in",
           fmt="@")
    D.line("investig", "Investigations de référence", "", "—", "Sondage en pied (aciers découverts), carbonatation, fouille "
           "de la semelle", kind="in", fmt="@")
    D.line("auteur", "Auteur / indice / date", "", "—", "OLT – A0 – novembre 2026", kind="in", fmt="@")

    D.section("2. POTEAU : GÉOMÉTRIE")
    D.line("a", "Grand côté de la section", "a", "mm", 250, kind="in", fmt="0")
    D.line("b", "Petit côté de la section", "b", "mm", 250, comment="Le flambement se vérifie autour du petit côté.",
           kind="in", fmt="0")
    D.line("L", "Hauteur du poteau (dessus de semelle – appui de la poutre)", "L", "m", 3.20, kind="in")
    D.line("k_fl", "Coefficient de longueur de flambement", "k", "–", 1.0, refer="NF EN 1992-1-1 §5.8.3.2",
           comment="1 : articulé aux deux extrémités (poutre simplement posée, semelle isolée) ; 0,7 si encastré en pied.",
           kind="in")

    D.section("3. POTEAU : MATÉRIAUX ET ÉTAT")
    D.line("n_b", "Nombre de barres longitudinales", "n", "u", 4, kind="in", fmt="0")
    D.line("phi0", "Diamètre d'origine des barres", "φ0", "mm", 14, kind="in", fmt="0")
    D.line("phir", "Diamètre résiduel mesuré (zone la plus attaquée)", "φr", "mm", 12, refer="Sondage, pied à coulisse après "
           "brossage", kind="in", fmt="0.0")
    D.line("phit", "Diamètre des cadres", "φt", "mm", 6, kind="in", fmt="0")
    D.line("s_t", "Espacement des cadres", "st", "mm", 250, refer="Ferroscan", kind="in", fmt="0")
    D.line("c", "Enrobage mesuré des cadres", "c", "mm", 25, refer="Ferroscan, sondage", kind="in", fmt="0")
    D.line("dc", "Profondeur de carbonatation mesurée (phénolphtaléine)", "dc", "mm", 40, refer="NF EN 14630", kind="in",
           fmt="0")
    dvs = ba_donnees(D, classe="C20/25", expo="XC1", nuance_l="Rond lisse FeE215", nuance_t="Rond lisse FeE215")

    D.section("4. EFFORTS EN TÊTE (caractéristiques)")
    D.line("NG", "Effort permanent apporté par la poutre", "NG", "kN", 14.7, refer="Classeur de la poutre portée (réaction G)",
           kind="in", fmt="0.0")
    D.line("NQ", "Effort d'exploitation apporté par la poutre", "NQ", "kN", 83.3, refer="Classeur de la poutre portée "
           "(réaction Q)", kind="in", fmt="0.0")

    D.section("5. SEMELLE ET SOL")
    D.line("B", "Côté de la semelle carrée (fouille)", "B", "m", 0.60, kind="in")
    D.line("hF", "Épaisseur de la semelle", "hF", "m", 0.30, kind="in")
    D.line("Df", "Profondeur de la base de la semelle sous le dallage", "D", "m", 0.40, kind="in")
    D.line("armee", "Semelle armée", "", "—", "Non", comment="Fouille : une semelle ancienne est souvent en gros béton non "
           "armé.", kind="in", fmt="@", dv=oui_non)
    D.line("As_sem", "Section d'aciers de la semelle dans chaque sens (si armée)", "As", "mm²", 0, kind="in", fmt="0")
    D.line("ple", "Pression limite nette équivalente sous la semelle", "ple*", "MPa", 0.60, refer="Essai pressiométrique "
           "NF P94-110-1", comment="Limon argileux : 0,4 à 0,8 MPa.", kind="in")
    D.line("kp", "Facteur de portance pressiométrique", "kp", "–", 1.0, refer="NF P94-261 Annexe D " + VERIF,
           comment="Semelle carrée peu encastrée : voisin de 1.", kind="in")
    D.line("gsol", "Poids volumique du remblai sur la semelle", "γ", "kN/m³", 18, kind="in", fmt="0")

    # =========================================================================================
    P = references(wb, [
        "NF EN 1992-1-1 + AN – §3.1 (béton), §5.8 (effets du second ordre, élancement), §9.5 (poteaux), §12.9.3 (semelles en "
        "béton non armé).",
        "Recommandations professionnelles pour l'application de la NF EN 1992-1-1 (FFB, EGF, 2007) : méthode simplifiée des "
        "poteaux rectangulaires, N_Rd = kh·ks·α·(Ac·fcd + As·fyd) " + VERIF + ".",
        "NF P94-261 – Fondations superficielles : portance à partir du pressiomètre (Annexe D), coefficients partiels "
        "(γR;v = 1,4, γR;d;v = 1,2 à l'ELU ; 2,3 à l'ELS) " + VERIF + ".",
        "NF EN 14630 – Profondeur de carbonatation par la phénolphtaléine.",
        "H. Thonier, programmes EGF 111 (poteaux) et 142 (semelles, force portante) : recoupement.",
    ], [
        "COEFFICIENTS",
        ("gG", "Actions permanentes", "γG", "–", 1.35, "NF EN 1990 Tab. A1.2(B)"),
        ("gQ", "Actions variables", "γQ", "–", 1.5, "NF EN 1990 Tab. A1.2(B)"),
        ("gc", "Béton", "γc", "–", 1.5, "NF EN 1992-1-1 §2.4.2.4"),
        ("gs", "Acier", "γs", "–", 1.15, "NF EN 1992-1-1 §2.4.2.4"),
        ("acc", "Coefficient des effets à long terme", "αcc", "–", 1.0, "NF EN 1992-1-1 §3.1.6 + AN"),
        ("act_pl", "Coefficient du béton non armé en traction", "αct,pl", "–", 0.8, "NF EN 1992-1-1 §12.3.1"),
        ("gb", "Poids volumique du béton armé", "γb", "kN/m³", 25, "NF EN 1991-1-1 Annexe A"),
        ("gRv", "Portance : coefficient partiel de résistance", "γR;v", "–", 1.4, "NF P94-261 " + VERIF),
        ("gRd", "Portance : coefficient de modèle", "γR;d;v", "–", 1.2, "NF P94-261 " + VERIF),
        ("gELS", "Portance à l'ELS : coefficient global", "γELS", "–", 2.3, "NF P94-261 " + VERIF),
        ("lim_l", "Élancement maximal de la méthode simplifiée", "λmax", "–", 120, "Recommandations professionnelles " + VERIF),
    ])
    ba_references(P, dvs)

    # =========================================================================================
    M = Sheet(wb, "1_Matériaux", "1. Matériaux et état des aciers",
              "Feuille entièrement calculée. La section résiduelle des barres vient du diamètre mesuré ; la "
              "carbonatation dit si les aciers sont encore protégés par le béton.")
    ba_calculs(M, "c", "phit")
    M.section("1.1 BÉTON")
    M.line("fcd", "Résistance de calcul en compression", "fcd", "MPa", "={acc}*{fck}/{gc}", "αcc·fck/γc", "EC2 §3.1.6",
           fmt="0.00")
    M.line("fctk", "Résistance caractéristique en traction", "fctk,0.05", "MPa", "=0.7*0.3*{fck}^(2/3)", "0,7·0,3·fck^(2/3)",
           "EC2 Tab. 3.1", fmt="0.00")
    M.line("fctd", "Résistance de calcul en traction du béton non armé", "fctd,pl", "MPa", "={act_pl}*{fctk}/{gc}", "", "EC2 §12.3.1",
           fmt="0.00")
    M.section("1.2 ACIERS")
    M.line("fyd", "Limite d'élasticité de calcul", "fyd", "MPa", "={fyk}/{gs}", "fyk/γs", "EC2 §3.2.7", fmt="0.0")
    M.line("As0", "Section d'origine", "As0", "mm²", "={n_b}*PI()*{phi0}^2/4", "n·π·φ0²/4", "", fmt="0")
    M.line("As", "Section résiduelle", "As", "mm²", "={n_b}*PI()*{phir}^2/4", "n·π·φr²/4", "", fmt="0")
    M.line("perte", "Perte de section", "", "%", "=1-({phir}/{phi0})^2", "1 − (φr/φ0)²", "", fmt="0%")
    M.line("Ac", "Aire de béton", "Ac", "mm²", "={a}*{b}", "a·b", "", fmt="0")
    M.line("rho", "Pourcentage d'aciers", "ρ", "–", "={As}/{Ac}", "As/Ac", "", fmt="0.00%")
    M.section("1.3 CARBONATATION")
    M.line("t_carb", "Taux : dc / c (≥ 100 % : aciers dépassivés, corrosion possible)", "", "%", "={dc}/{c}", "",
           "NF EN 14630", "Au-delà de 100 %, le front de carbonatation a atteint les cadres.", fmt="0%")
    M.section("1.4 CADRES")
    M.line("st_max", "Espacement maximal des cadres", "scl,max", "mm", "=MIN(20*{phi0},{b},400)", "min(20·φl ; b ; 400)",
           "EC2 §9.5.3(3) + AN " + VERIF, fmt="0")
    M.line("t_st", "Taux : espacement des cadres / maximum", "", "%", "={s_t}/{st_max}", "", "",
           "Des cadres trop espacés laissent flamber les barres comprimées.", fmt="0%")

    # =========================================================================================
    P = Sheet(wb, "2_Poteau", "2. Poteau : compression centrée et flambement",
              "Méthode simplifiée des Recommandations professionnelles pour les poteaux rectangulaires bi-articulés sous "
              "compression centrée. Elle intègre les imperfections et le second ordre par le coefficient α.")
    P.section("2.1 EFFORTS")
    P.line("pp", "Poids propre du poteau", "Gp", "kN", "={gb}*{a}*{b}/1E6*{L}", "γb·a·b·L", "", fmt="0.0")
    P.line("NEd", "Effort normal de calcul en pied", "NEd", "kN", "={gG}*({NG}+{pp})+{gQ}*{NQ}", "γG·(NG + Gp) + γQ·NQ",
           "NF EN 1990 éq. 6.10", fmt="0.0")
    P.line("Nser", "Effort de service en pied", "Nser", "kN", "={NG}+{pp}+{NQ}", "", "", fmt="0.0")
    P.section("2.2 ÉLANCEMENT")
    P.line("l0", "Longueur de flambement", "l0", "m", "={k_fl}*{L}", "k·L", "EC2 §5.8.3.2", fmt="0.00")
    P.line("lam", "Élancement autour du petit côté", "λ", "–", "={l0}*1000*SQRT(12)/{b}", "l0·√12 / b", "EC2 §5.8.3.2",
           fmt="0.0")
    P.line("alpha", "Coefficient de flambement", "α", "–", "=IF({lam}<=60,0.86/(1+({lam}/62)^2),(32/{lam})^1.3)",
           "λ ≤ 60 : 0,86/(1+(λ/62)²) ; sinon (32/λ)^1,3", "Recommandations professionnelles " + VERIF, fmt="0.000")
    P.line("dp", "Distance de l'axe des barres à la paroi", "d'", "mm", "={c}+{phit}+{phir}/2", "c + φt + φ/2", "", fmt="0")
    P.line("kh", "Coefficient de petite section", "kh", "–", "=IF({b}<500,(0.75+0.5*{b}/1000)*(1-6*{rho}*{dp}/{b}),1)",
           "(0,75 + 0,5·b)·(1 − 6·ρ·d'/b) si b < 0,50 m", "Recommandations professionnelles " + VERIF, fmt="0.000")
    P.line("ks", "Coefficient des aciers à haute limite élastique", "ks", "–", "=IF({fyk}>500,1.6-0.6*{fyk}/500,1)", "", "",
           fmt="0.000")
    P.section("2.3 RÉSISTANCE")
    P.line("NRd", "Effort normal résistant", "NRd", "kN", "={kh}*{ks}*{alpha}*({Ac}*{fcd}+{As}*{fyd})/1000",
           "kh·ks·α·(Ac·fcd + As·fyd)", "Recommandations professionnelles " + VERIF, fmt="0.0")
    P.line("t_N", "Taux : NEd / NRd", "", "%", "={NEd}/{NRd}", "", "", fmt="0%")
    P.line("t_lam", "Taux : λ / λmax (domaine de la méthode)", "", "%", "={lam}/{lim_l}", "", "", fmt="0%")
    P.line("Asmin", "Section minimale d'aciers", "As,min", "mm²", "=MAX(0.1*{NEd}*1000/{fyd},0.002*{Ac})",
           "max(0,10·NEd/fyd ; 0,002·Ac)", "EC2 §9.5.2(2)", fmt="0")
    P.line("t_Asmin", "Taux : As,min / As", "", "%", "={Asmin}/{As}", "", "",
           "Au-delà de 100 %, le poteau est un poteau faiblement armé : la méthode reste prudente si α est respecté.",
           fmt="0%")
    P.line("Q_adm", "Effort d'exploitation admissible en tête", "NQ,adm", "kN", "=MAX(0,({NRd}-{gG}*({NG}+{pp}))/{gQ})",
           "(NRd − γG·G)/γQ", "", fmt="0.0")

    # =========================================================================================
    F = Sheet(wb, "3_Semelle", "3. Semelle isolée : sol et béton",
              "Portance du sol par la méthode pressiométrique ; résistance de la semelle par le §12.9.3 de l'EC2 si elle "
              "n'est pas armée, par la méthode des bielles sinon.")
    F.section("3.1 CHARGES SUR LE SOL")
    F.line("Ws", "Poids de la semelle et du remblai", "Ws", "kN",
           "={B}^2*({hF}*{gb}+MAX(0,{Df}-{hF})*{gsol})", "B²·(hF·γb + (D − hF)·γ)", "", fmt="0.0")
    F.line("sELU", "Contrainte de calcul sous la semelle (ELU)", "σELU", "kPa", "=({NEd}+{gG}*{Ws})/{B}^2", "", "", fmt="0")
    F.line("sELS", "Contrainte sous la semelle (ELS caractéristique)", "σELS", "kPa", "=({Nser}+{Ws})/{B}^2", "", "", fmt="0")
    F.section("3.2 PORTANCE (NF P94-261)")
    F.line("qnet", "Pression nette de rupture", "qnet", "kPa", "={kp}*{ple}*1000", "kp·ple*", "NF P94-261 Annexe D", fmt="0")
    F.line("q0", "Contrainte verticale des terres au niveau de la base", "q0", "kPa", "={gsol}*{Df}", "γ·D", "", fmt="0")
    F.line("qRd", "Contrainte de calcul admissible (ELU)", "qRd", "kPa", "={qnet}/({gRv}*{gRd})+{q0}", "qnet/(γR;v·γR;d;v) + q0",
           "NF P94-261 §9", fmt="0")
    F.line("qELS", "Contrainte admissible (ELS)", "qELS", "kPa", "={qnet}/{gELS}+{q0}", "qnet/γELS + q0", "NF P94-261 §14",
           fmt="0")
    F.line("t_sU", "Taux : σELU / qRd", "", "%", "={sELU}/{qRd}", "", "", fmt="0%")
    F.line("t_sS", "Taux : σELS / qELS", "", "%", "={sELS}/{qELS}", "", "", fmt="0%")
    F.line("B_req", "Côté de semelle nécessaire (ELU)", "Breq", "m", "=SQRT(({NEd}+{gG}*{Ws})/({qRd}))", "", "",
           "Itération simple : le poids de la semelle est celui de la semelle actuelle.", fmt="0.00")
    F.section("3.3 RÉSISTANCE DE LA SEMELLE")
    F.line("debord", "Débord de la semelle au-delà du poteau", "a", "mm", "=({B}*1000-{a})/2", "(B − a)/2", "", fmt="0")
    F.line("sgd", "Pression de calcul du sol sur la semelle (sans son poids)", "σgd", "MPa", "={NEd}/{B}^2/1000", "", "",
           fmt="0.000")
    F.line("ratio_req", "Non armée : rapport hF/a nécessaire", "", "–", "=SQRT(3*{sgd}/{fctd})/0.85", "√(3·σgd/fctd,pl)/0,85",
           "EC2 §12.9.3 éq. 12.13", fmt="0.00")
    F.line("ratio", "Non armée : rapport hF/a de la semelle", "", "–", "=IF({debord}>0,{hF}*1000/{debord},99)", "", "",
           fmt="0.00")
    F.line("d_s", "Armée : hauteur utile", "d", "mm", "={hF}*1000-50", "hF − 50", "", fmt="0")
    F.line("As_req", "Armée : section d'aciers nécessaire (bielles)", "As,req", "mm²",
           "={NEd}*1000*({B}*1000-{a})/(8*{d_s}*{fyd})", "NEd·(B − a)/(8·d·fyd)", "Méthode des bielles " + VERIF, fmt="0")
    F.line("t_sem", "Taux de la semelle", "", "%",
           '=IF({armee}="Oui",{As_req}/MAX({As_sem},1),{ratio_req}/{ratio})', "non armée : rapport nécessaire / rapport "
           "réel ; armée : As,req / As", "", fmt="0%")

    # =========================================================================================
    synthese(wb, "4_Synthèse", "Synthèse : poteau en béton armé et semelle isolée",
             '="Élément : "&{lieu}&"  –  "&{investig}&"  –  "&{auteur}',
             [dict(lab="Compression et flambement du poteau (kN)", ex="={NEd}", val="={NRd}", t="{t_N}",
                   ref="Recommandations professionnelles EC2", onglet="2_Poteau", fmt="0.0",
                   expl="Requise : effort de calcul en pied ; admissible : effort résistant, flambement compris."),
              dict(lab="Élancement (–)", ex="={lam}", val="={lim_l}", t="{t_lam}", ref="domaine de la méthode",
                   onglet="2_Poteau", fmt="0.0"),
              dict(lab="Espacement des cadres (mm)", ex="={s_t}", val="={st_max}", t="{t_st}", ref="EC2 §9.5.3",
                   onglet="1_Matériaux", fmt="0"),
              dict(lab='="Enrobage requis en "&{expo}&" / mesuré (mm)"', ex="={cnom_req}", val="={c}", t="{t_cnom}",
                   ref="EC2 §4.4.1", onglet="1_Matériaux", fmt="0"),
              dict(lab="Front de carbonatation / enrobage (mm)", ex="={dc}", val="={c}", t="{t_carb}", ref="NF EN 14630",
                   onglet="1_Matériaux", fmt="0", expl="Plus de 100 % : les aciers ne sont plus protégés par le béton."),
              dict(lab="Sol sous la semelle, ELU (kPa)", ex="={sELU}", val="={qRd}", t="{t_sU}", ref="NF P94-261",
                   onglet="3_Semelle", fmt="0"),
              dict(lab="Sol sous la semelle, ELS (kPa)", ex="={sELS}", val="={qELS}", t="{t_sS}", ref="NF P94-261",
                   onglet="3_Semelle", fmt="0"),
              dict(lab='=IF({armee}="Oui","Semelle armée : aciers (mm²)","Semelle non armée : rapport hF / a (–)")',
                   ex='=IF({armee}="Oui",{As_req},{ratio_req})', val='=IF({armee}="Oui",{As_sem},{ratio})', t="{t_sem}",
                   ref="EC2 §12.9.3", onglet="3_Semelle", fmt="0.00")],
             "poteau et semelle aptes aux efforts déclarés",
             "vérification(s) NOK : poteau ou semelle à reprendre",
             [("Béton ; exposition ; nuances barres / cadres",
               '=IF({fck_mes}<>"","fck mesuré "&{fck_mes}&" MPa",{classe_b})&" ; "&{expo}&" ; "&{nuance_l}&" / "&{nuance_t}',
               "@"),
              ("Section, aciers résiduels (perte)", '={a}&" × "&{b}&" mm, "&{n_b}&" Ø"&{phir}&" ("&TEXT({perte},"0%")&")"', "@"),
              ("Effort résistant NRd ; effort Q admissible en tête (kN)", '=TEXT({NRd},"0")&" ; "&TEXT({Q_adm},"0")', "@"),
              ("Côté de semelle nécessaire (m)", "={B_req}", "0.00"),
              ("Contrainte admissible du sol, ELU / ELS (kPa)", '=TEXT({qRd},"0")&" / "&TEXT({qELS},"0")', "@")],
             ["Compression centrée : la poutre est supposée posée au centre du poteau. Un appui excentré, une console ou "
              "un choc se traitent à part. Le tassement de la semelle n'est pas calculé : un tassement différentiel entre "
              "poteaux se lit sur les fissures et se mesure.",
              "Valeurs « " + VERIF + " » à confirmer."])
    lisez_moi(wb, "Vérification d'un poteau en béton armé existant et de sa semelle isolée",
              "NF EN 1992-1-1 et Recommandations professionnelles, NF P94-261",
              [("OBJET", None),
               ("", "Dire si un poteau ancien en béton armé, avec ses aciers corrodés, porte la réaction de la poutre sous le "
                    "nouvel usage, et si sa semelle la transmet au sol."),
               ("MODE D'EMPLOI", None),
               ("Données", "Seul onglet à remplir. Diamètre résiduel et enrobage mesurés au sondage."),
               ("1_Matériaux", "Résistances, section résiduelle, carbonatation."),
               ("2_Poteau", "Effort en pied, élancement, effort résistant, effort admissible."),
               ("3_Semelle", "Portance du sol, rapport hauteur / débord d'une semelle non armée."),
               ("4_Synthèse", "Seul onglet à copier dans le rapport.")])
    return finir(wb, path, ["Données", "1_Matériaux", "2_Poteau", "3_Semelle", "4_Synthèse", "Références", "Lisez-moi"])


if __name__ == "__main__":
    build(sys.argv[1])
