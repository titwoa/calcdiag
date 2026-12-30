"""exercices.py — exercices « Testez-vous » du guide, variantes du fil rouge, corrigés calculés par le programme.

Chaque exercice change une ou deux données du fil rouge ; le corrigé refait le calcul avec les fonctions de calculs.py
(les mêmes que le guide). Les énoncés et les résultats sont écrits dans travail/guide_calcul_plancher/donnees/exercices.json, que
le guide lit : aucun chiffre de corrigé n'est saisi à la main.

    python travail/outils/exercices.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import fil_rouge as FR  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
D = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "exercices.json"


def dallage():
    A = D["A"]
    ex = []
    # 1 ★ : charge isolée au centre, autre épaisseur et autre béton
    H, fck = 0.14, 30.0
    sl = 0.21 * fck ** (2 / 3)
    Q = 4 / 3 * sl * 1000 * H ** 2
    ex.append(dict(niveau=1, titre="Un dallage plus mince, un béton meilleur",
                   donnees=dict(H=H, fck=fck), sigma_lim=sl, Q_centre=Q))
    # 2 ★★ : un pied de 25 kN à 15 cm de chaque joint, dans un angle d'arrêts lisses (fil rouge, forage le plus défavorable)
    Qp, d = 25.0, A["d_ref"] * math.sqrt(2)
    r = C.angle([(Qp, d)], A["H"], A["Deq"], A["s"], 0.0, A["beton"]["sigma_lim"])
    rc = C.angle([(Qp, d)], A["H"], A["Deq"], A["s"], 0.5, A["beton"]["sigma_lim"])
    ex.append(dict(niveau=2, titre="Un pied de 25 kN dans un angle", donnees=dict(Q=Qp, d=d, H=A["H"], Deq=A["Deq"]),
                   taux_lisse=r["taux"], taux_scie=rc["taux"], sigma_lisse=r["sigma"], sigma_scie=rc["sigma"]))
    # 3 ★★★ : le limon est plus mou que prévu (Es divisé par deux) : charge répartie admissible
    f2 = next(f for f in A["forages"] if f["nom"] == A["pire"])
    Es = f2["couches"][1]["Es"] / 2
    couches = [dict(f2["couches"][0]), dict(f2["couches"][1], Es=Es), dict(f2["couches"][2])]
    m = C.deq_multicouche(A["beton"]["Ebv"], A["H"], couches)
    q = A["beton"]["sigma_lim"] * 1000 * A["H"] ** 2 / (0.21 * m["Deq"] ** 2)
    ex.append(dict(niveau=3, titre="Un limon deux fois plus mou", donnees=dict(Es=Es, Es_fr=f2["couches"][1]["Es"]),
                   Deq=m["Deq"], KDeq=m["KDeq"], iterations=len(m["iterations"]), q_adm=q, q_adm_fr=A["adm"]["q_adm"]))
    return ex


def dalle_poutres():
    B = FR.B
    be, ac = C.beton_ec2(B["fck"]), C.acier_ec2(B["fyk"])
    ex = []
    # 1 ★ : moment résistant d'une bande de dalle de 1 m, autres aciers (HA12 tous les 15 cm)
    As = 7.54e-4
    f = C.flexion_te(As, B["d_dalle"], 1.0, 1.0, B["h"], be, ac)
    ex.append(dict(niveau=1, titre="Des aciers de dalle plus gros", donnees=dict(As_cm2=As * 1e4, d=B["d_dalle"], desc="HA12 tous les 15 cm"),
                   MRd=f["MRd"], MRd_approche=As * ac["fyd"] * 1000 * 0.9 * B["d_dalle"], x=f["x"], z=f["z"]))
    # 2 ★★ : poutre de 6,00 m au lieu de 7,20 m : charge répartie admissible en flexion
    Lp = 6.00
    fp = C.flexion_te(B["As_poutre"], B["d_poutre"], B["bw"], D["B"]["poutre"]["beff"]["beff"], B["h"], be, ac)
    g_dalle = B["h"] * C.POIDS_BETON + B["g_rev"]
    g_poutre = g_dalle * B["entraxe"] + B["bw"] * (B["hp"] - B["h"]) * C.POIDS_BETON
    q = (8 * fp["MRd"] / Lp ** 2 - C.GAMMA_G * g_poutre) / (C.GAMMA_Q * B["entraxe"])
    ex.append(dict(niveau=2, titre="Une poutre plus courte", donnees=dict(Lp=Lp, Lp_fr=B["Lp"]),
                   MRd=fp["MRd"], g_poutre=g_poutre, q_adm=q, q_adm_fr=D["B"]["poutre"]["q_adm_M"],
                   note="largeur participante gardée égale à celle du fil rouge (simplification)"))
    # 3 ★★★ : charge isolée admissible au milieu de la dalle, chape de 8 cm au lieu de 5 cm : la charge se diffuse plus
    # largement, mais la chape pèse plus (supplément compté à 25 kN/m³, hypothèse de l'exercice)
    hc = 0.08
    L = D["B"]["L"]
    bp = D["machine"]["platine"]
    fd = C.flexion_te(B["As_dalle"], B["d_dalle"], 1.0, 1.0, B["h"], be, ac)
    res = {}
    for nom, h_c, dg in (("fil rouge", B["chape"], 0.0), ("exercice", hc, (hc - B["chape"]) * C.POIDS_BETON)):
        lc = C.largeur_charge_concentree(bp, h_c, B["h"], L / 2, L, 1e9)
        MG = C.GAMMA_G * (g_dalle + dg) * L ** 2 / 8
        MRt = C.flexion_te(B["As_rep"], B["d_rep"], 1.0, 1.0, B["h"], be, ac)["MRd"]
        ci = C.charge_isolee_dalle(fd["MRd"], MG, MRt, lc["bm"], lc["bem"], lc["bm"], L)      # platine carrée : am = bm
        res[nom] = dict(bm=lc["bm"], bem_max=lc["bem"], bem=ci["bem"], MG=MG, Q_adm=ci["Q_adm"])
    ex.append(dict(niveau=3, titre="Une chape plus épaisse", donnees=dict(hc=hc, hc_fr=B["chape"], L=L, bp=bp),
                   MRd=fd["MRd"], fil_rouge=res["fil rouge"], exercice=res["exercice"]))
    return ex


def poutrelles():
    K, P = FR.CATALOGUE, FR.P
    g = K["Pm"] + P["g_rev"]
    chi = K["chi"]
    VRd = min(K["Vwu"], K["Vcu"], K["Vpu"])
    ex = []
    # 1 ★ : charge répartie admissible pour une portée de 4,50 m
    L = 4.50
    qM = (8 * K["MRdu"] / (chi * L ** 2) - C.GAMMA_G * g) / C.GAMMA_Q
    qV = (2 * VRd / (chi * L) - C.GAMMA_G * g) / C.GAMMA_Q
    qS = 8 * K["Mfic"] / (chi * L ** 2) - g
    qP = (8 * K["Mfiqp"] / (chi * L ** 2) - g) / FR.PSI2_STOCK
    ex.append(dict(niveau=1, titre="Une portée plus courte", donnees=dict(L=L), q_M=qM, q_V=qV, q_els=qS, q_qp=qP, psi2=FR.PSI2_STOCK, q_adm=min(qM, qV, qS, qP)))
    # 2 ★★ : charge isolée admissible à mi-portée, portée de 4,50 m
    MG = C.GAMMA_G * g * chi * L ** 2 / 8
    Qe = (K["MRdu"] - MG) / (L / 4) / C.GAMMA_Q
    Qs = (K["Mfic"] - g * chi * L ** 2 / 8) / (L / 4)
    Qp = (K["Mfiqp"] - g * chi * L ** 2 / 8) / (L / 4)                       # charge permanente
    ex.append(dict(niveau=2, titre="Une charge isolée sur la portée courte", donnees=dict(L=L), MG=MG, Q_elu=Qe, Q_els=Qs, Q_qp=Qp,
                   Q_adm=min(Qe, Qs, Qp)))
    # 3 ★★★ : machine de 4 pieds de 8 kN (fil rouge : 20 kN), répartiteur infiniment rigide : nervures nécessaires
    Q = 8.0
    L = P["L"]
    a1, a2 = L / 2 - FR.MACHINE["entraxe_court"] / 2, L / 2 + FR.MACHINE["entraxe_court"] / 2
    n_min, detail = None, None
    for n in range(1, 41):
        elu = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g * chi, [(C.GAMMA_Q * 2 * Q / n, a) for a in (a1, a2)])
        els = C.moment_max_poutre_isostatique(L, g * chi, [(2 * Q / n, a) for a in (a1, a2)])
        t = max(elu["Mmax"] / K["MRdu"], elu["Vmax"] / VRd, els["Mmax"] / min(K["Mfic"], K["Mfiqp"]))          # machine permanente : même moment aux deux combinaisons
        if t <= 1:
            n_min, detail = n, dict(taux=t, MEd=elu["Mmax"], VEd=elu["Vmax"], Mser=els["Mmax"])
            break
    ex.append(dict(niveau=3, titre="Une machine plus légère", donnees=dict(Q=Q, n_pieds=4), n_min=n_min, detail=detail,
                   largeur=n_min * chi if n_min else None))
    return ex


def main():
    sortie = dict(dallage=dallage(), dalle=dalle_poutres(), poutrelles=poutrelles())
    SORTIE.write_text(json.dumps(sortie, ensure_ascii=False, indent=1), encoding="utf-8")
    print("OK", SORTIE.relative_to(RACINE.parent))


if __name__ == "__main__":
    main()
