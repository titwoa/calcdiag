"""fil_rouge.py — données et calculs du cas fil rouge du guide : l'atelier de conditionnement de la Combe.

Bâtiment imaginaire ; toutes ses données sont fictives. Elles ne sont pas écrites ici : elles viennent du classeur
releves/Releves_Combe.xlsx (feuille Projet et feuilles de mesures), par « just releves » puis entrees.py.
Écrit travail/guide_calcul_plancher/donnees/fil_rouge.json, lu par le guide (Typst) et, plus tard, par les classeurs Excel.

    python travail/outils/fil_rouge.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import calculs as C  # noqa: E402
import entrees  # noqa: E402
from profils import SOURCE, profil  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json"

# ==============================================================================================================
# Les charges d'exploitation projetées, communes aux trois planchers
# ==============================================================================================================
R = entrees.lire(entrees.depuis_csv())                   # le relevé : une clé par grandeur (colonne A de la feuille Projet)
MACHINE = dict(nom=R["machine"], poids=4 * R["Q"], pieds=4, Q=R["Q"], platine=R["platine"],
               entraxe_long=R["ecart_b"], entraxe_court=R["ecart_a"])
STOCKAGE = dict(nom=R["stockage"], sac=R["sac"], niveaux=int(R["niveaux"]), palette=(R["palette_a"], R["palette_b"]),
                ilot=(R["ilot_x"], R["ilot_y"]))
STOCKAGE["q"] = STOCKAGE["sac"] * STOCKAGE["niveaux"] / (STOCKAGE["palette"][0] * STOCKAGE["palette"][1])

# ==============================================================================================================
# Zone A — dallage sur terre-plein (DTU 13.3)
# ==============================================================================================================
FORAGES = R["forages"]       # carottes du dallage, puis Panda dans le trou de carottage (qd moyen par couche)
# Calage : modules de référence de l'étude de sol d'origine (G2), au droit du sondage voisin du forage F1
CALAGE = dict(forage=R["A.calage"], Es_ref={"couche de forme": R["A.Es_ref_1"], "limon": R["A.Es_ref_2"]},
              origine={"couche de forme": "EV2 du procès-verbal de réception de la forme (1998)",
                       "limon": "module pressiométrique EM = 4 MPa, α = 1/2, soit E = EM/α = 8 MPa"})
SUBSTRATUM = dict(nom="marne raide", Es=R["A.Es_sub"])
FCK_DALLAGE = R["A.fck"]          # résistance caractéristique en place retenue (NF EN 13791 sur les carottes)
PANNEAU = 5.0               # joints sciés tous les 5 m, conjugués par un treillis soudé en tiers inférieur
D_REF = R["A.d_joint"]                # charge de référence à 0,15 m de chaque joint (axe de la platine de 0,20 m)


def zone_a() -> dict:
    ref = next(f for f in FORAGES if f["nom"] == CALAGE["forage"])
    alpha = {nom: CALAGE["Es_ref"][nom] / qd for nom, _, qd in ref["couches"]}
    resultats = []
    for f in FORAGES:
        couches = C.couches_depuis_panda([dict(nom=n, ep=e, qd=q) for n, e, q in f["couches"]], alpha)
        couches.append(dict(nom=SUBSTRATUM["nom"], ep=None, Es=SUBSTRATUM["Es"]))
        resultats.append(dict(nom=f["nom"], H=f["H"], fc=f["fc"], couches=couches))
    # forage le plus défavorable : le plus petit Deq·KDeq n'a pas de sens direct ; on compare les contraintes
    # sous charge répartie (0,035 q Deq² / H²) et sous charge d'angle : on calcule tout et on garde le pire
    # module du béton (Eurocode 2) calculé pour l'épaisseur moyenne des carottes ; RH = 50 % (local chauffé, sous
    # abri) et chargement à 28 jours : hypothèses du guide
    beton = C.beton_dallage(FCK_DALLAGE, sum(f["H"] for f in FORAGES) / len(FORAGES), RH=50.0, t0=28.0)
    for r in resultats:
        m = C.deq_multicouche(beton["Ebv"], r["H"], r["couches"])
        r.update(Deq=m["Deq"], KDeq=m["KDeq"], iterations=m["iterations"], detail=m["detail"])
        r["indice_q"] = r["Deq"] ** 2 / r["H"] ** 2
    pire = max(resultats, key=lambda r: r["indice_q"])
    H, Deq, K = pire["H"], pire["Deq"], pire["KDeq"]
    s = C.retrait_et_soulevement(H, beton["Ebv"], Deq)
    sl = beton["sigma_lim"]

    # --- Charges admissibles du dallage ---------------------------------------------------------------------
    adm = C.dallage_charges_admissibles(H, Deq, s, sl, D_REF)

    # --- Machine en partie courante (cas M1) : contrainte sous un pied, avec l'effet des trois autres ----------
    a, b, Q = MACHINE["entraxe_long"], MACHINE["entraxe_court"], MACHINE["Q"]
    pieds = [(Q, 0, 0), (Q, a, 0), (Q, 0, b), (Q, a, b)]
    m1 = C.centre_multiple(pieds, (0, 0), H, Deq, sl)
    m1["w"] = C.tassement_centre(Q, Deq, K)

    # --- Machine dans un angle (cas M2) : pied 1 à 0,15 m de chaque joint, trois conjugaisons comparées --------
    d1 = D_REF * math.sqrt(2)
    autres = [math.hypot(D_REF + a, D_REF), math.hypot(D_REF, D_REF + b), math.hypot(D_REF + a, D_REF + b)]
    charges_angle = [(Q, d1)] + [(Q, d) for d in autres]
    m2 = {nom: C.angle(charges_angle, H, Deq, s, om, sl) for nom, om in C.OMEGA_ANGLE.items()}
    for nom, r in m2.items():
        w0 = C.tassement_centre(max(r["Qe"] - r["Qs"], 0), Deq, K)
        r["w_compl"] = 6 * w0 if r["Qe"] > r["Qs"] else 0.0
        r["w_Qs0"] = 6 * C.tassement_centre(r["Qe"], Deq, K)   # vérification avec Qs = 0 (note de C.3.2.2.5)
    # --- Machine le long de l'arrêt de coulage (cas M3) : deux pieds à 0,15 m du joint, à 1,60 m l'un de l'autre
    charges_bord = [(Q, D_REF, 0.0), (Q, D_REF, a)]
    m3 = {"conjugué": C.bord_enveloppe(charges_bord, H, s, 0.5, sl), "non conjugué": C.bord_enveloppe(charges_bord, H, s, 0.0, sl)}
    m3_un = {"conjugué": C.bord([(Q, D_REF)], H, s, 0.5, sl, L=0), "non conjugué": C.bord([(Q, D_REF)], H, s, 0.0, sl, L=0)}

    # --- Stockage en partie courante : charge répartie sur une bande (C.4.1.6) ------------------------------
    q = STOCKAGE["q"]
    M_q = 0.035 * q * Deq ** 2
    stock = dict(q=q, M=M_q, sigma=6 * M_q / H ** 2 / 1000)
    stock["taux"] = stock["sigma"] / sl
    stock["w"] = 0.0

    # --- Renforts ---------------------------------------------------------------------------------------------
    # R1 : machine déplacée en partie courante (= cas M1) ; R2 : goujonnage de l'arrêt de coulage (l'angle
    # arrêt × scié passe de « 1 angle » à « 3 angles ») ; R3 : stockage limité à un niveau
    stock1 = dict(q=q / 2, sigma=stock["sigma"] / 2, taux=stock["taux"] / 2)
    hauteur_max = adm["q_adm"] / (STOCKAGE["sac"] / (STOCKAGE["palette"][0] * STOCKAGE["palette"][1]))
    goujons = dict(diam_min=0.1 * H, nb_par_m=3, longueur=0.50)

    return dict(beton=beton, forages=resultats, alpha=alpha, calage=CALAGE, substratum=SUBSTRATUM, pire=pire["nom"],
                H=H, Deq=Deq, KDeq=K, Deq_sur_8=Deq / 8, s=s, adm=adm, m1=m1, m2=m2, m3=m3, m3_un=m3_un,
                stock=stock, stock1=stock1, niveaux_max=hauteur_max, goujons=goujons, d_ref=D_REF, panneau=PANNEAU)


# ==============================================================================================================
# Zone B — dalle BA sur poutres en té (Eurocode 2)
# ==============================================================================================================
B = dict(h=R["B.h"], chape=R["B.chape"], g_rev=R["B.g_rev"], entraxe=R["B.entraxe"], bw=R["B.bw"], hp=R["B.hp"], Lp=R["B.Lp"], enrobage_d=0.025,
         As_dalle=round(R["B.As_d"] * 1e-4, 9), desc_dalle=R["B.desc_d"], As_rep=round(R["B.As_r"] * 1e-4, 9), desc_rep=R["B.desc_r"],
         d_dalle=R["B.d_d"], d_rep=R["B.d_r"], As_poutre=round(R["B.As_p"] * 1e-4, 9), desc_poutre=R["B.desc_p"], d_poutre=R["B.d_p"],
         Asw=round(R["B.Asw"] * 1e-4, 9), s=R["B.s"], desc_cadres=R["B.desc_cadres"], fck=R["B.fck"], fyk=R["B.fyk"])


def zone_b() -> dict:
    be, ac = C.beton_ec2(B["fck"]), C.acier_ec2(B["fyk"])
    g_dalle = B["h"] * C.POIDS_BETON + B["g_rev"]
    g_retombee = B["bw"] * (B["hp"] - B["h"]) * C.POIDS_BETON
    # Dalle : bande de 1 m, portée de calcul (5.3.2.2, expression 5.8) ; continuité négligée (chapeaux non relevés)
    ln = B["entraxe"] - B["bw"]
    ai = min(B["h"] / 2, B["bw"] / 2)
    L = ln + 2 * ai
    fd = C.flexion_te(B["As_dalle"], B["d_dalle"], 1.0, 1.0, B["h"], be, ac)
    vd = C.effort_tranchant_sans_armatures(B["As_dalle"], 1.0, B["d_dalle"], B["fck"])
    q_adm_M_dalle = (8 * fd["MRd"] / L ** 2 - C.GAMMA_G * g_dalle) / C.GAMMA_Q
    q_adm_V_dalle = (2 * vd["VRdc"] / L - C.GAMMA_G * g_dalle) / C.GAMMA_Q
    # Poutre : té, largeur participante (5.3.2.1), isostatique sur 7,20 m
    lp = largeur_p = C.largeur_participante(B["bw"], ln / 2, ln / 2, B["Lp"])
    fp = C.flexion_te(B["As_poutre"], B["d_poutre"], B["bw"], lp["beff"], B["h"], be, ac)
    vp = C.effort_tranchant_cadres(B["Asw"], B["s"], B["bw"], B["d_poutre"], be, ac)
    g_poutre = g_dalle * B["entraxe"] + g_retombee
    q_adm_M_poutre = (8 * fp["MRd"] / B["Lp"] ** 2 - C.GAMMA_G * g_poutre) / (C.GAMMA_Q * B["entraxe"])
    q_adm_V_poutre = (2 * vp["VRd"] / B["Lp"] - C.GAMMA_G * g_poutre) / (C.GAMMA_Q * B["entraxe"])

    # Charge concentrée isolée admissible au milieu de la dalle (largeur mobilisée, analogie EN 1994-1-1 9.4.3)
    lc = C.largeur_charge_concentree(MACHINE["platine"], B["h"], B["chape"], L / 2, L, 1e9)
    MG = C.GAMMA_G * g_dalle * L ** 2 / 8
    # aciers de répartition : moment résistant dans le sens des poutres, qui limite la largeur mobilisable
    ft = C.flexion_te(B["As_rep"], B["d_rep"], 1.0, 1.0, B["h"], be, ac)
    am = MACHINE["platine"] + 2 * (B["h"] + B["chape"])
    ci = C.charge_isolee_dalle(fd["MRd"], MG, ft["MRd"], lc["bm"], lc["bem"], am, L)
    Q_adm_flex = ci["Q_adm"]
    d_moy = (B["d_dalle"] + B["d_rep"]) / 2          # NF EN 1992-1-1, 6.4.2 (1), expression (6.32)
    pc = C.poinconnement(1.0, MACHINE["platine"], MACHINE["platine"], d_moy,
                         B["As_dalle"] / B["d_dalle"], B["As_rep"] / B["d_rep"], B["fck"])
    Q_adm_poinc = pc["vRdc"] * 1000 * pc["u1"] * d_moy / C.GAMMA_Q

    # --- Machine : grand côté (1,60 m) parallèle aux poutres, centrée entre deux poutres, à mi-portée --------
    # Dalle : deux files de deux pieds (1,00 m dans le sens de la portée) ; chaque file = charge de largeur
    # bp = 1,60 + 0,20 = 1,80 m (pieds de même file réunis, leurs largeurs mobilisées se recouvrant)
    Qd = C.GAMMA_Q * MACHINE["Q"]
    bp_file = MACHINE["entraxe_long"] + MACHINE["platine"]
    a1, a2 = L / 2 - MACHINE["entraxe_court"] / 2, L / 2 + MACHINE["entraxe_court"] / 2
    lc1 = C.largeur_charge_concentree(bp_file, B["h"], B["chape"], a1, L, 1e9)
    # largeur retenue : entre bm et bem, celle qui égalise flexion porteuse et flexion transversale (9.4.3 (6))
    tl = lambda bs: C.moment_max_poutre_isostatique(L, C.GAMMA_G * g_dalle, [(2 * Qd / bs[0], a1), (2 * Qd / bs[1], a2)])["Mmax"] / fd["MRd"]
    eq = C.largeurs_files([(2 * Qd, lc1["bm"], lc1["bem"])] * 2, am, ft["MRd"], tl)
    b_ret = eq["bem"][0]
    P_file = 2 * Qd / b_ret          # kN par mètre de largeur de dalle
    md = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g_dalle, [(P_file, a1), (P_file, a2)])
    machine_dalle = dict(bp_file=bp_file, a1=a1, a2=a2, larg=lc1, P_file=P_file, MEd=md["Mmax"], MRd=fd["MRd"],
                         taux=md["Mmax"] / fd["MRd"], bem=b_ret, am=am, MEt=2 * Qd * (b_ret - lc1["bm"]) / (8 * am), MRt=ft["MRd"],
                         taux_t=eq["trans"], taux_t_max=2 * Qd * (lc1["bem"] - lc1["bm"]) / (8 * am) / ft["MRd"], taux_max=max(md["Mmax"] / fd["MRd"], eq["trans"]))
    pm = C.poinconnement(Qd, MACHINE["platine"], MACHINE["platine"], d_moy,
                         B["As_dalle"] / B["d_dalle"], B["As_rep"] / B["d_rep"], B["fck"])
    # Poutre : chaque poutre reçoit la moitié de la machine, deux charges à ± 0,80 m de mi-portée
    Pp = Qd   # deux pieds de 20 kN par file, partagés entre deux poutres : 2 × Qd / 2 par point
    mp = C.moment_max_poutre_isostatique(B["Lp"], C.GAMMA_G * g_poutre,
                                         [(Pp, B["Lp"] / 2 - MACHINE["entraxe_long"] / 2),
                                          (Pp, B["Lp"] / 2 + MACHINE["entraxe_long"] / 2)])
    machine_poutre = dict(P=Pp, MEd=mp["Mmax"], MRd=fp["MRd"], taux=mp["Mmax"] / fp["MRd"],
                          VEd=mp["Vmax"], VRd=vp["VRd"], taux_V=mp["Vmax"] / vp["VRd"])

    # --- Stockage : îlot 2,40 m (sens de la portée de la dalle) × 3,00 m (le long des poutres), centré -------
    qs = STOCKAGE["q"]
    lx, ly = STOCKAGE["ilot"]
    sd = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g_dalle, reparties=[(C.GAMMA_Q * qs, (L - lx) / 2, (L + lx) / 2)])
    stock_dalle = dict(MEd=sd["Mmax"], MRd=fd["MRd"], taux=sd["Mmax"] / fd["MRd"])
    p_ilot = C.GAMMA_Q * qs * lx / 2       # chaque poutre reçoit la moitié de l'îlot (kN/m sur 3,00 m)
    sp = C.moment_max_poutre_isostatique(B["Lp"], C.GAMMA_G * g_poutre,
                                         reparties=[(p_ilot, (B["Lp"] - ly) / 2, (B["Lp"] + ly) / 2)])
    stock_poutre = dict(p=p_ilot, MEd=sp["Mmax"], MRd=fp["MRd"], taux=sp["Mmax"] / fp["MRd"],
                        VEd=sp["Vmax"], taux_V=sp["Vmax"] / vp["VRd"])

    # --- Renforts -----------------------------------------------------------------------------------------
    # R1 : renfort de la poutre en flexion (lamelles collées en sous-face) : effort de traction à reprendre
    MEd_max = max(machine_poutre["MEd"], stock_poutre["MEd"])
    dM = max(0.0, MEd_max - fp["MRd"])
    F_renfort = dM / (B["hp"] - 0.4 * fp["x"])
    # R2 : lamelles collées en sous-face de la dalle (par mètre de largeur), sous l'îlot
    dM_dalle = max(0.0, stock_dalle["MEd"] - fd["MRd"])
    z_dalle = B["h"] - 0.4 * fd["x"]
    # R3 : stockage limité à un niveau de big-bags (q / 2)
    sd1 = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g_dalle, reparties=[(C.GAMMA_Q * qs / 2, (L - lx) / 2, (L + lx) / 2)])
    sp1 = C.moment_max_poutre_isostatique(B["Lp"], C.GAMMA_G * g_poutre,
                                          reparties=[(p_ilot / 2, (B["Lp"] - ly) / 2, (B["Lp"] + ly) / 2)])
    un_niveau = dict(taux_dalle=sd1["Mmax"] / fd["MRd"], taux_poutre=sp1["Mmax"] / fp["MRd"])
    return dict(beton=be, acier=ac, g_dalle=g_dalle, g_retombee=g_retombee, g_poutre=g_poutre, ln=ln, ai=ai, L=L,
                dalle=dict(flex=fd, vt=vd, q_adm_M=q_adm_M_dalle, q_adm_V=q_adm_V_dalle),
                poutre=dict(beff=lp, flex=fp, vt=vp, q_adm_M=q_adm_M_poutre, q_adm_V=q_adm_V_poutre),
                q_adm=min(q_adm_M_dalle, q_adm_V_dalle, q_adm_M_poutre, q_adm_V_poutre),
                conc=dict(larg=lc, transv=ci, xt=ft["x"], d_moy=d_moy, MG=MG, Q_adm_flex=Q_adm_flex, poinc=pc, Q_adm_poinc=Q_adm_poinc,
                          Q_adm=min(Q_adm_flex, Q_adm_poinc)),
                machine_dalle=machine_dalle, machine_poinc=pm, machine_poutre=machine_poutre,
                stock_dalle=stock_dalle, stock_poutre=stock_poutre,
                renfort=dict(MEd=MEd_max, dM=dM, F=F_renfort, z=B["hp"] - 0.4 * fp["x"],
                             dM_dalle=dM_dalle, z_dalle=z_dalle, F_dalle=dM_dalle / z_dalle, un_niveau=un_niveau),
                donnees=B)


# ==============================================================================================================
# Zone C — plancher poutrelles - hourdis - dalle de compression (16 + 4)
# ==============================================================================================================
# Montage identifié sur place (sondage, marquage des poutrelles, archives) puis lu dans le catalogue du fabricant :
# KP1, Avis Technique (DTA) n° 3.1/18-957_V4, tableau 3 « Valeurs d'utilisation », page 24, montage 16+4 béton,
# poutrelle X114 (DE/catalogues/kp1/ATEC_KP1_UQOC-4.pdf). Valeurs par nervure, à l'entraxe χ ; daN convertis en kN.
CATALOGUE = dict(fabricant="KP1", document="DTA n° 3.1/18-957_V4", tableau="tableau 3, p. 24", montage="16+4 béton",
                 poutrelle="X114", Ht=0.20, chi=R["C.chi"], Pm=R["C.Pm"], I=round(R["C.I"] * 1e-8, 13), Vwu=R["C.Vwu"], Vcu=R["C.Vcu"], Vpu=R["C.Vpu"],
                 Mbc=31.86, Mbqp=23.90, Mfa0=10.91, Mfi0=10.75, Mfiqp=R.get("C.Mfiqp"), Mfic=R["C.Mfic"], MRdu=R["C.MRdu"], fck_chantier=R["C.fck"])
# Poutre de répartition : HE 300 B, S235. Dimensions et propriétés : ArcelorMittal, programme de vente V2026-3 (profils.py) ;
# E = 210 000 MPa (NF EN 1993-1-1, 3.2.6)
HEB = dict(profil("HE 300 B"), E=210000.0, fy=235.0, source=SOURCE, longueurs=[1.8, 3.0, 4.2, 5.4, 6.6, 7.8, 9.0, 10.2, 11.4, 12.6])
P = dict(hf=R["C.hf"], L=R["C.L"], g_rev=R["C.g_rev"], d_table=R["C.d_table"], As_table=round(R["C.As_table"] * 1e-4, 9), desc_table="treillis soudé, HA5 tous les 20 cm",
         fck=R["C.fck"], fyk=500.0)

# Part de la charge présente en permanence (EN 1990, tableau A1.1) : bureaux (catégorie B) ; stockage (catégorie E).
# Une machine posée reste en place : elle compte entière.
PSI2_BUREAU, PSI2_STOCK = 0.3, 0.8


def zone_c() -> dict:
    entrees.exiger(R, "C.Mfiqp")
    cat = CATALOGUE
    be, ac = C.beton_ec2(P["fck"]), C.acier_ec2(P["fyk"])
    g = cat["Pm"] + P["g_rev"]
    L = P["L"]
    chi = cat["chi"]
    VRd = min(cat["Vwu"], cat["Vcu"], cat["Vpu"])
    f = dict(MRd=cat["MRdu"])
    v = dict(VRdc=VRd)
    # ELU (6.10) : (1,35 g + 1,5 q) χ L²/8 ≤ MRd,u ; (1,35 g + 1,5 q) χ L/2 ≤ min(Vwu, Vcu, Vpu)
    q_adm_M = (8 * cat["MRdu"] / (chi * L ** 2) - C.GAMMA_G * g) / C.GAMMA_Q
    q_adm_V = (2 * VRd / (chi * L) - C.GAMMA_G * g) / C.GAMMA_Q
    # ELS caractéristique (6.14b) : (g + q) χ L²/8 ≤ Mfi,c (traction en fibre inférieure de la poutrelle)
    q_adm_els = 8 * cat["Mfic"] / (chi * L ** 2) - g
    # ELS quasi permanent (6.16b) : (g + ψ2 q) χ L²/8 ≤ Mfi,qp (DTA, p. 13)
    q_adm_qp, q_adm_qp_stock = ((8 * cat["Mfiqp"] / (chi * L ** 2) - g) / psi for psi in (PSI2_BUREAU, PSI2_STOCK))
    # charge concentrée sur la table de compression, entre deux poutrelles : poinçonnement de la table (d ≈ 2 cm)
    rho_t = P["As_table"] / P["d_table"]
    pt = C.poinconnement(1.0, MACHINE["platine"], MACHINE["platine"], P["d_table"], rho_t, rho_t, P["fck"])
    VRd_table = pt["vRdc"] * 1000 * pt["u1"] * P["d_table"]
    Q_adm_table = VRd_table / C.GAMMA_Q
    # charge concentrée isolée à mi-portée, portée par une seule poutrelle (sans répartition transversale)
    MG = C.GAMMA_G * g * chi * L ** 2 / 8
    Q_adm_poutrelle = (cat["MRdu"] - MG) / (L / 4) / C.GAMMA_Q
    Q_adm_poutrelle_els = (cat["Mfic"] - g * chi * L ** 2 / 8) / (L / 4)
    Q_adm_poutrelle_qp = (cat["Mfiqp"] - g * chi * L ** 2 / 8) / (L / 4)          # charge laissée en place

    def verifie(ponctuelles_k=(), reparties_k=()):
        """ELU (charges × 1,5, g × 1,35), ELS caractéristique (charges et g non pondérés) et quasi permanent
        (g, pieds entiers, stockage × ψ2), sur une nervure."""
        elu = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g * chi, [(C.GAMMA_Q * P_, a) for P_, a in ponctuelles_k],
                                              [(C.GAMMA_Q * p, a1, a2) for p, a1, a2 in reparties_k])
        els = C.moment_max_poutre_isostatique(L, g * chi, list(ponctuelles_k), list(reparties_k))
        qp = C.moment_max_poutre_isostatique(L, g * chi, list(ponctuelles_k), [(PSI2_STOCK * p, a1, a2) for p, a1, a2 in reparties_k])
        return dict(MEd=elu["Mmax"], VEd=elu["Vmax"], Mser=els["Mmax"], Mqp=qp["Mmax"], MRd=cat["MRdu"], VRd=VRd, Mfic=cat["Mfic"], Mfiqp=cat["Mfiqp"],
                    taux=elu["Mmax"] / cat["MRdu"], taux_V=elu["Vmax"] / VRd, taux_els=els["Mmax"] / cat["Mfic"], taux_qp=qp["Mmax"] / cat["Mfiqp"])

    # --- Machine : une file de deux pieds (1,00 m) au droit d'une poutrelle, à mi-portée ---------------------
    Q = MACHINE["Q"]
    a1, a2 = L / 2 - MACHINE["entraxe_court"] / 2, L / 2 + MACHINE["entraxe_court"] / 2
    machine = verifie([(Q, a1), (Q, a2)])
    machine_table = dict(Qd=C.GAMMA_Q * Q, VRd=VRd_table, taux=C.GAMMA_Q * Q / VRd_table)

    # --- Stockage : îlot de 2,40 m dans le sens des poutrelles, centré ------------------------------------
    qs = STOCKAGE["q"]
    lx = STOCKAGE["ilot"][0]
    stock = verifie(reparties_k=[(qs * chi, (L - lx) / 2, (L + lx) / 2)])

    # --- Renforts ---------------------------------------------------------------------------------------------
    # R1 : répartiteur infiniment rigide : deux profilés posés en travers des poutrelles, un au droit de chaque rangée
    # de pieds (abscisses a1 et a2) ; chacun porte deux pieds (2 Q) et les partage également entre n nervures, les mêmes
    # pour les deux profilés : chaque nervure reçoit 2 Q / n en a1 et en a2. n nécessaire pour que les quatre taux ≤ 1.
    # (Correction du 21/12/2026 : la première version donnait à chaque file de pieds ses propres nervures, alors que
    # les deux files, distantes de 1,60 m, se partagent les mêmes dès que n dépasse 2.)
    rep = []
    for n in range(1, 31):
        r = verifie([(2 * Q / n, a1), (2 * Q / n, a2)])
        rep.append(dict(n=n, taux=r["taux"], taux_V=r["taux_V"], taux_els=r["taux_els"], taux_qp=r["taux_qp"],
                        maxi=max(r["taux"], r["taux_V"], r["taux_els"], r["taux_qp"])))
    n_min = next((r["n"] for r in rep if r["maxi"] <= 1), None)
    # R2 : poutre métallique sous le plancher, de mur à mur (portée 5,00 m), reprenant toute une file de pieds
    # (2 × 1,5 Q à ± 0,50 m de mi-portée), S235 : module plastique nécessaire Wpl ≥ MEd γM0 / fy (NF EN 1993-1-1, 6.2.5)
    r2 = C.moment_max_poutre_isostatique(L, 0.0, [(C.GAMMA_Q * Q, a1), (C.GAMMA_Q * Q, a2)])
    Wpl = r2["Mmax"] / (235e3 / C.GAMMA_M0)
    # R4 : poutres de répartition HE 300 B posées sur le plancher, en travers des poutrelles, une au droit de chaque
    # rangée de pieds (abscisses a1 et a2 le long des poutrelles) ; chacune porte deux pieds distants de 1,60 m.
    # Chaque poutrelle est un ressort : flèche au droit de a1 quand elle reçoit la même force en a1 et en a2 (symétrie).
    # Module instantané Ecm (NF EN 1992-1-1, tableau 3.1) et inertie non fissurée du DTA : poutrelles raides, donc
    # moins de répartition (côté sécurité). Contact simple : une poutrelle qui se soulèverait est retirée.
    Ei = C.module_ecm(P["fck"]) * 1000                              # kPa
    EIp = Ei * cat["I"]
    kp = 1 / (C.fleche_influence_isostatique(EIp, L, a1, a1) + C.fleche_influence_isostatique(EIp, L, a2, a1))
    EIh = HEB["E"] * 1000 * HEB["Iy"]
    ph = HEB["masse"] * 9.81 / 1000                                  # kN/m
    MplRd = HEB["Wply"] * HEB["fy"] * 1000 / C.GAMMA_M0
    e_pieds = MACHINE["entraxe_long"]
    heb = []
    for Lr in HEB["longueurs"]:
        pire = None
        for cas, dec in (("centrée sur une poutrelle", 0.0), ("centrée entre deux poutrelles", chi / 2)):
            c0 = Lr / 2
            ressorts = [(c0 + dec + j * chi, kp) for j in range(-20, 21) if 0 <= c0 + dec + j * chi <= Lr]
            r = C.poutre_sur_ressorts(EIh, Lr, ressorts, [(c0 - e_pieds / 2, Q), (c0 + e_pieds / 2, Q)], ph)
            Rmax = max(r["reactions"])
            v = verifie([(Rmax, a1), (Rmax, a2)])
            d = dict(longueur=Lr, cas=cas, n_poutrelles=sum(1 for x in r["reactions"] if x > 1e-6), R_max=Rmax,
                     part=Rmax / (2 * Q + ph * Lr), taux=v["taux"], taux_V=v["taux_V"], taux_els=v["taux_els"], taux_qp=v["taux_qp"],
                     maxi=max(v["taux"], v["taux_V"], v["taux_els"], v["taux_qp"]), M_heb=r["Mmax"],
                     taux_heb=C.GAMMA_Q * r["Mmax"] / MplRd, fleche_mm=r["fleche"] * 1000,
                     reactions=[round(x, 3) for x in r["reactions"]])
            if pire is None or d["maxi"] > pire["maxi"]:
                pire = d
        heb.append(pire)
    heb_ok = next((h for h in heb if h["maxi"] <= 1), None)
    # R5 : deux HE 300 B posés dans le sens des poutrelles, de mur à mur (portée L), un sous chaque file de deux pieds,
    # calés sur les murs et sans contact avec le plancher : les pieds ne chargent plus les poutrelles.
    # ELU : 1,35 × poids propre + 1,5 × pieds ; effort tranchant : aire de cisaillement Av = A − 2 b tf + (tw + 2 r) tf
    # (NF EN 1993-1-1, 6.2.6(3)), au moins η hw tw avec η = 1, Vpl,Rd = Av fy / (√3 γM0) ; flèche sous charges caractéristiques.
    r5 = C.moment_max_poutre_isostatique(L, C.GAMMA_G * ph, [(C.GAMMA_Q * Q, a1), (C.GAMMA_Q * Q, a2)])
    Av_min = (HEB["h"] - 2 * HEB["tf"]) * HEB["tw"]
    Av = max(HEB["A"] - 2 * HEB["b"] * HEB["tf"] + (HEB["tw"] + 2 * HEB["r"]) * HEB["tf"], Av_min)
    VplRd = Av * HEB["fy"] * 1000 / (3 ** 0.5 * C.GAMMA_M0)
    f5 = sum(Q * C.fleche_influence_isostatique(EIh, L, a, L / 2) for a in (a1, a2)) + 5 * ph * L ** 4 / (384 * EIh)
    sur_murs = dict(MEd=r5["Mmax"], VEd=r5["Vmax"], MplRd=MplRd, Av=Av, VplRd=VplRd, taux_M=r5["Mmax"] / MplRd,
                    taux_V=r5["Vmax"] / VplRd, fleche_mm=f5 * 1000, fleche_rapport=L / f5,
                    appui=(2 * Q + ph * L) / 2)
    # R3 : stockage limité : charge répartie admissible sur l'îlot
    return dict(catalogue=cat, beton=be, g=g, chi=chi, L=L, VRd=VRd, flex=f, vt=v,
                q_adm_M=q_adm_M, q_adm_V=q_adm_V, q_adm_els=q_adm_els, q_adm_qp=q_adm_qp, q_adm_qp_stock=q_adm_qp_stock,
                q_adm=min(q_adm_M, q_adm_V, q_adm_els, q_adm_qp), q_adm_stock=min(q_adm_M, q_adm_V, q_adm_els, q_adm_qp_stock), psi2=dict(bureau=PSI2_BUREAU, stock=PSI2_STOCK),
                table=dict(poinc=pt, VRd=VRd_table, Q_adm=Q_adm_table, rho=rho_t),
                Q_adm_poutrelle=Q_adm_poutrelle, Q_adm_poutrelle_els=Q_adm_poutrelle_els, Q_adm_poutrelle_qp=Q_adm_poutrelle_qp,
                Q_adm=min(Q_adm_poutrelle, Q_adm_poutrelle_els, Q_adm_poutrelle_qp), MG=MG,
                machine=machine, machine_table=machine_table, stock=stock,
                renfort=dict(repartiteur=rep, n_min=n_min, heb=dict(profil=HEB, k_poutrelle=kp, EI_poutrelle=EIp, EI_heb=EIh, MplRd=MplRd, poids=ph, cas=heb, retenu=heb_ok, Ei=Ei / 1000, sur_murs=sur_murs), poutre_metal=dict(MEd=r2["Mmax"], Wpl_cm3=Wpl * 1e6)),
                donnees=P)


# ==============================================================================================================
# Carte des emplacements possibles d'une charge isolée sur un dallage de 35 m × 15 m (même dallage que la zone A)
# ==============================================================================================================
# Joints selon le DTU 13.3 (2005) : joints de retrait sciés, panneaux de 6 m au plus sous abri et rapport des côtés
# entre 1 et 1,5 (5.6.6) ; arrêts de coulage tous les X/3 et Y/3, qui doivent tomber sur un joint de retrait (5.6.1) ;
# bord du dallage = joint d'isolement le long des murs (5.6.4), non conjugué. Deux cas : arrêts conjugués (goujons,
# clavetage : conforme à 5.6.5) et arrêts lisses non conjugués (défaut courant des dallages existants).
CARTE = dict(X=35.0, Y=15.0, sous_abri=True, arrets_x=3, arrets_y=3, charges=[15.0, 20.0, 25.0, 30.0, 40.0])


def carte_dallage(A: dict) -> dict:
    cal = C.calepinage_dtu(CARTE["X"], CARTE["Y"], lmax=6.0 if CARTE["sous_abri"] else 5.0)
    nx, ny = cal["nx"], cal["ny"]
    # type de chaque ligne de joint : P (bord, isolement), A (arrêt de coulage), R (joint de retrait scié)
    def types(n, n_arrets, L):
        pas_arret = n / n_arrets
        if abs(pas_arret - round(pas_arret)) > 1e-9:
            raise ValueError(f"les arrêts tous les {L}/{n_arrets} ne tombent pas sur un joint de retrait (DTU 13.3, 5.6.1)")
        return ["P" if k in (0, n) else "A" if k % round(pas_arret) == 0 else "R" for k in range(n + 1)]
    tx, ty = types(nx, CARTE["arrets_x"], "X"), types(ny, CARTE["arrets_y"], "Y")
    cas = {"conforme": dict(R=True, A=True, P=False), "arrets_lisses": dict(R=True, A=False, P=False)}
    # angles de panneaux présents dans chaque cas (couples de types de lignes), avec leur ω
    angles = {}
    for nom, conj in cas.items():
        angles[nom] = sorted({(a, b, C.angle_conjugue(conj[a], conj[b])) for a in tx for b in ty})
    distances = [C.distances_interdites(Q, A["H"], A["Deq"], A["s"], A["beton"]["sigma_lim"]) for Q in CARTE["charges"]]
    return dict(**CARTE, calepinage=cal, types_x=tx, types_y=ty, cas=cas, angles=angles, distances=distances,
                Lsa=A["s"]["Lsa"], Lsb=A["s"]["Lsb"])


def main() -> None:
    za = zone_a()
    za["carte"] = carte_dallage(za)
    donnees = dict(machine=MACHINE, stockage=STOCKAGE, A=za, B=zone_b(), C=zone_c(),
                   tables=dict(c1_z=C.TABLE_C1_Z, c1_i0=C.TABLE_C1_I0, m_x=C.TABLE_M_X, mt=C.TABLE_MT, mr=C.TABLE_MR))
    SORTIE.parent.mkdir(parents=True, exist_ok=True)

    def propre(o):
        if isinstance(o, float):
            if math.isinf(o):
                return None
            return round(o, 6) if abs(o) >= 0.1 else float(f"{o:.6g}")      # petites valeurs : 6 chiffres significatifs
        if isinstance(o, dict):
            return {k: propre(v) for k, v in o.items()}
        if isinstance(o, (list, tuple)):
            return [propre(v) for v in o]
        return o

    SORTIE.write_text(json.dumps(propre(donnees), ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"OK {SORTIE.relative_to(RACINE.parent)}")


if __name__ == "__main__":
    main()
