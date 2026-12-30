"""poteaux.py — descente de charges de la mezzanine : les dix poteaux, leurs semelles, le sol ; et l'exemple des panneaux
solaires (toiture, murs, fondations). Écrit travail/guide_calcul_plancher/donnees/poteaux.json. Lancement : just calculs, après mezzanine.

    python travail/outils/poteaux.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import mezzanine as Z  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "poteaux.json"
e, Lp, mi, gd, gp, GG, GQ, C, M = Z.e, Z.Lp, Z.mi, Z.gd, Z.gp, Z.GG, Z.GQ, Z.C, Z.M

# ---- Hypothèses (fictives) -----------------------------------------------------------------------------------------
COTE = 0.30                                    # poteau carré (maquette de l'atelier)
BARRES, PHI, CADRE, ENROB = 4, 0.016, 0.006, 0.025   # 4 HA16, un par angle ; cadres HA6
As = BARRES * math.pi * PHI ** 2 / 4
H = 3.30 - Z.b["hp"] + 0.54 - 0.35             # du dessus de la semelle (0,35 m d'épaisseur, assise à 0,54 m) au dessous de poutre
SEMELLE, EP_SEM = 1.20, 0.35                   # semelle carrée, sur le limon comme le massif de l'étai
DEBORD = 0.15                                  # la dalle dépasse l'axe des poutres de rive
N_AXES = 5
CHAPEAU = 0.15                                 # NF EN 1992-1-1, 9.2.1.2 (1) : moment d'appui au moins 15 % du moment en travée
Q_MACHINE = 1.0                                # stockage admis dans les deux travées voisines de la presse

fcd, fyd = C.ALPHA_CC * Z.fck / C.GAMMA_C * 1000, Z.b["fyk"] / C.GAMMA_S * 1000
Ac = COTE ** 2
d2 = ENROB + CADRE + PHI / 2
d1 = COTE - d2
poids = Ac * H * 25


# ---- Poteau : moment résistant sous N, élancement ------------------------------------------------------------------
def MRd(N) -> float:
    """Section carrée, deux nappes As/2 ; diagramme rectangulaire (λ = 0,8), béton à 3,5 ‰. N en kN, moment en kN·m."""
    def efforts(x):
        sig = lambda y: max(-fyd, min(fyd, 0.0035 * (x - y) / x * Z.ES * 1000))
        Fc, F1, F2 = min(0.8 * x, COTE) * COTE * fcd, As / 2 * sig(d1), As / 2 * sig(d2)
        return Fc + F1 + F2, Fc * (COTE - min(0.8 * x, COTE)) / 2 + F1 * (COTE / 2 - d1) + F2 * (COTE / 2 - d2)
    lo, hi = 1e-4, 10 * COTE
    for _ in range(80):
        x = (lo + hi) / 2
        lo, hi = (x, hi) if efforts(x)[0] < N else (lo, x)
    return efforts(lo)[1]


lam = H * math.sqrt(12) / COTE                 # l0 = H : articulé aux deux bouts, bâtiment contreventé par ses murs
om = As * fyd / (Ac * fcd)
NRd0 = Ac * fcd + As * fyd
roh = As / 2 / (COTE * d1)
kv = min(2.0, 1 + math.sqrt(0.2 / d1))
VRd = max(0.18 / C.GAMMA_C * kv * (100 * roh * Z.fck) ** (1 / 3), 0.035 * kv ** 1.5 * math.sqrt(Z.fck)) * COTE * d1 * 1000


def poteau(NEd, Mt) -> dict:
    """NEd en pied ; Mt : moment en travée de la poutre à l'ELU, dont 15 % passent dans le poteau (nœud monolithique)."""
    n = NEd / (Ac * fcd)
    lim = 20 * 0.7 * math.sqrt(1 + 2 * om) * 1.7 / math.sqrt(n)         # (5.13N), A = 0,7 ; C = 1,7 (moment nul en pied)
    M1 = CHAPEAU * Mt
    ME = max(M1, NEd * max(0.02, COTE / 30)) + NEd * H / 400              # 6.1 (4) ; 5.2 (9), ajoutés
    if lam > lim:
        raise ValueError("second ordre à calculer")
    R = MRd(NEd)
    return dict(NEd=NEd, n=n, lam_lim=lim, M1=M1, MEd=ME, MRd=R, taux=ME / R, taux_N=NEd / NRd0, taux_V=M1 / H / VRd)


# ---- Charges sur les poutres : axes 1 à 5 --------------------------------------------------------------------------
ret = gp - gd * e
def g_axe(i):
    return gd * (e / 2 + DEBORD) + ret if i in (0, N_AXES - 1) else gp


def reactions(g, ponct, rep) -> tuple:
    """(appui sud, appui nord, moment maximal) ; rep : (kN/m, y1, y2)."""
    n_ = g * Lp / 2 + sum(P * y / Lp for P, y in ponct) + sum(p * (b_ - a_) * (a_ + b_) / 2 / Lp for p, a_, b_ in rep)
    tot = g * Lp + sum(P for P, _ in ponct) + sum(p * (b_ - a_) for p, a_, b_ in rep)
    return tot - n_, n_, max(Z.diagramme(Lp, dict(unif=g, ponct=ponct, rep=rep)))


def etat(q, presse=None, ilot=False) -> list:
    """q : stockage de chaque travée de dalle (4) ; presse : None, « chassis » (travée 1) ou « poteaux » (à cheval sur l'axe 2) ;
    ilot : à cheval sur l'axe 4, deux étais vérinés."""
    out = []
    for i in range(N_AXES):
        larg = [(q[j], e / 2 + (DEBORD if i in (0, N_AXES - 1) else 0)) for j in (i - 1, i) if 0 <= j < N_AXES - 1]
        w = sum(a * l for a, l in larg)
        ponct, rep, etai = [], [(w, 0.0, Lp)], 0.0
        if presse == "chassis" and i in (0, 1):
            g_ch = Z.HEB["masse"] * 9.81e-3 * e / 2
            ponct = [(M["Q"] + g_ch, mi - 0.8), (M["Q"] + g_ch, mi + 0.8)]
            a1, a2 = mi - Z.Lm / 2, mi + Z.Lm / 2                         # travée 1 vidée au droit de la machine
            rep = [(w, 0, a1), (w - q[0] * e / 2, a1, a2), (w, a2, Lp)]
        if presse == "poteaux" and abs(i - 1) <= 1:
            part = Z.part if i == 1 else (1 - Z.part) / 2
            ponct = [(2 * M["Q"] * part, Z.y1 - 0.8), (2 * M["Q"] * part, Z.y1 + 0.8)]
        if ilot and i in (2, 3, 4):
            a1, a2 = mi - Z.ly / 2, mi + Z.ly / 2
            if i == 3:
                vide, p = Z.lx * (1 - Z.lx / 4 / e), Z.qs * Z.lx * (1 - Z.lx / 4 / e)
            else:
                vide, p = Z.lx / 2 * Z.lx / 4 / e, Z.pv
            rep = [(w, 0, a1), (w - 2.5 * vide + p, a1, a2), (w, a2, Lp)]
        k = reactions(g_axe(i), ponct, rep)
        u = reactions(GG * g_axe(i), [(GQ * P, y) for P, y in ponct], [(GQ * p, a_, b_) for p, a_, b_ in rep])
        k, u = list(k), list(u)
        if ilot and i == 3:                                                  # les étais reprennent leur part (mezzanine.py) ; sécurité : vérin faible
            k[0] = k[1] = Z.ek["Va"]
            u[0] = u[1] = Z.ret["Va"]
            u[2] = Z.ret["Mmax"]
        for s, nom in enumerate(("sud", "nord")):
            Nk = k[s] + poids
            out.append(dict(axe=i + 1, file=nom, R=k[s], Nk=Nk, **poteau(u[s] + GG * poids, u[2])))
    return out


Q0 = Z.Q_PRESENT
P0, Q1 = etat([Q0] * 4), [Q_MACHINE, Q_MACHINE, Q0, Q0]
ETATS = dict(present=P0, projete=etat(Q1, "chassis", True), presse_poteaux=etat(Q1, "poteaux", False), presse_poteaux_ilot=etat(Q1, "poteaux", True))

# ---- Semelles et sol --------------------------------------------------------------------------------------------------
s = Z.souplesse_massif(SEMELLE)["s"]                                       # m/kN
p0 = 25 * (Z.F2["H"] + Z.forme["ep"])                                       # terres et béton au-dessus de l'assise (majorant)
for L_ in ETATS.values():
    for c, c0 in zip(L_, P0):
        c.update(p=c["Nk"] / SEMELLE ** 2 + p0, w=c["Nk"] * s * 1000, dN=c["Nk"] - c0["Nk"], dw=(c["Nk"] - c0["Nk"]) * s * 1000,
                 rapport=c["Nk"] / c0["Nk"])


def differentiel(L_) -> dict:
    """Plus grande différence de tassement ajouté entre deux poteaux voisins d'une même file (3 m) ou d'une même poutre."""
    best = dict(pente=0.0)
    for a in L_:
        for c in L_:
            dist = e if (a["file"] == c["file"] and c["axe"] == a["axe"] + 1) else Lp if (a["axe"] == c["axe"] and a["file"] < c["file"]) else 0
            if dist:
                dw = abs(a["dw"] - c["dw"])
                if dw / dist / 1000 > best["pente"]:
                    best = dict(pente=dw / dist / 1000, dw=dw, dist=dist, a=[a["axe"], a["file"]], b=[c["axe"], c["file"]], inverse=dist * 1000 / dw)
    return best


BILAN = {k: dict(pire_taux=max(L_, key=lambda c: c["taux"]), pire_N=max(L_, key=lambda c: c["Nk"]), pire_dN=max(L_, key=lambda c: c["dN"]),
                 diff=differentiel(L_) if k != "present" else None) for k, L_ in ETATS.items()}

# ---- Contrôles ----------------------------------------------------------------------------------------------------------
assert abs(P0[2]["R"] - Z.POUTRE["present"]["Rk"]) < 1e-6
assert abs(ETATS["presse_poteaux"][2]["R"] - Z.P1["poutre"]["Rk"]) < 0.02 * Z.P1["poutre"]["Rk"]
tot = sum(c["R"] for c in ETATS["presse_poteaux"]) - (sum(g_axe(i) for i in range(5)) * Lp + sum(q * e for q in Q1) * Lp + (Q1[0] + Q1[3]) * DEBORD * Lp)
assert abs(tot - M["poids"]) < 1e-6, tot                                   # toute la presse arrive aux poteaux
# moment résistant sans effort normal : deux nappes, comparé au calcul à la main As/2·fyd·(d − d')
assert 0.9 < MRd(0.0) / (As / 2 * fyd * (d1 - d2)) < 1.25

# ---- Panneaux solaires : exemple fictif sur la toiture du hall ------------------------------------------------------------
SOL = dict(pv=0.20, toit=0.35, neige=0.50, mur=3.0, h=6.0, B=2 * Z.A["panneau"], semelle=4.0)
SOL["bande"] = SOL["B"] / 2
def _niv(nom, G):
    av, ap = GG * G + GQ * SOL["neige"] * SOL["bande"], GG * (G + SOL["pv"] * SOL["bande"]) + GQ * SOL["neige"] * SOL["bande"]
    return dict(nom=nom, avant=av, apres=ap, hausse=ap / av - 1)
g_t = SOL["toit"] * SOL["bande"]
SOL["niveaux"] = [_niv("Charpente (pannes, fermes), par m de mur", g_t), _niv("Pied du mur gouttereau", g_t + SOL["mur"] * SOL["h"]),
                  _niv("Dessous de la fondation", g_t + SOL["mur"] * SOL["h"] + SOL["semelle"])]


def main():
    res = dict(hyp=dict(cote=COTE, barres=BARRES, phi=PHI, As=As, H=H, d=d1, d2=d2, semelle=SEMELLE, ep=EP_SEM, poids=poids, chapeau=CHAPEAU, q_machine=Q_MACHINE,
                        lam=lam, omega=om, NRd0=NRd0, VRd=VRd, As_min=max(0.002 * Ac, 0.0), s=s, p0=p0, qd=Z.limon["qd"]),
               etats=ETATS, bilan=BILAN, solaire=SOL,
               interaction=[dict(N=N, MRd=MRd(N)) for N in range(0, int(NRd0), 50)])
    f = lambda o: {k: f(v) for k, v in o.items()} if isinstance(o, dict) else [f(v) for v in o] if isinstance(o, (list, tuple)) else round(o, 9) if isinstance(o, float) else o
    SORTIE.write_text(json.dumps(f(res), ensure_ascii=False, indent=1), encoding="utf-8")
    print("Poteaux : écrit", SORTIE.name)


if __name__ == "__main__":
    main()
