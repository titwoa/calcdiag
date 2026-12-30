"""portance.py — portance du sol sous les semelles, les massifs, les murs et le dallage (méthode pressiométrique de la
NF P94-261, lue dans le guide Cerema de décembre 2015). Écrit travail/guide_calcul_plancher/donnees/portance.json.
Lancement : just calculs, qui respecte l'ordre (mezzanine, poteaux et etats_ac d'abord).

    python travail/outils/portance.py
"""
from __future__ import annotations

import json
import math
from pathlib import Path

DON = Path(__file__).resolve().parents[1] / "guide_calcul_plancher" / "donnees"
lire = lambda n: json.loads((DON / n).read_text(encoding="utf-8"))
J, MZ, PT, AC = lire("fil_rouge.json"), lire("mezzanine.json"), lire("poteaux.json"), lire("etats_ac.json")
A, MA, ST, ET, MU = J["A"], J["machine"], J["stockage"], MZ["etai"], AC["C"]["mur"]
GG, GQ = 1.35, 1.5

# ---- Hypothèses (fictives) : pression limite nette du limon ------------------------------------------------------------
PL_REF = 0.40                                   # MPa, pressiomètre de l'étude d'origine, à côté du forage F1
EM_REF = 4.0                                    # MPa (calage du fil rouge)
GAM = 18.0                                      # kN/m³, limon et couche de forme
F = {f["nom"]: f for f in A["forages"]}
couche = lambda f, n: next(c for c in F[f]["couches"] if c["nom"] == n)
qd_ref = couche(A["calage"]["forage"], "limon")["qd"]
beta = qd_ref / PL_REF                          # rapport qd / pl* du site
assert 8 < EM_REF / PL_REF < 14                 # limon normalement consolidé, α = 1/2 (guide Cerema, tableau 23) : cohérent avec le calage
PIRE = A["pire"]
qd, pl = couche(PIRE, "limon")["qd"], couche(PIRE, "limon")["qd"] / beta
H, e0 = F[PIRE]["H"], couche(PIRE, "couche de forme")["ep"]
D = H + e0                                      # assise sur le limon
q0 = GAM * D
GRM, GRV = 1.2, dict(ELS=2.3, ELU=1.4, ACC=1.2)  # tableau 19 ; coefficient de modèle


def kp(forme, De_B) -> float:
    """Argiles et limons, courbes Q1 (filante) et Q2 (carrée), formule D.2.3.1."""
    a, b, c = dict(filante=(0.2, 0.02, 1.3), carree=(0.3, 0.02, 1.5))[forme]
    return 0.8 + (a + b * De_B) * (1 - math.exp(-c * De_B))


assert abs(kp("filante", 0.27) - 0.86) < 5e-3 and abs(kp("filante", 2) - 1.022) < 1e-3 and abs(kp("carree", 2) - 1.123) < 1e-3   # valeurs du guide


def verif(nom, forme, B, nets, objet="", De=D) -> dict:
    """nets : pressions nettes (kPa) Vd/A − q0 par état limite. Retenu : encastrement négligé (kp = 0,8)."""
    out = dict(nom=nom, B=B, objet=objet, nets=nets)
    for cle, p_, k in (("retenu", pl, 0.8), ("encastre", pl, kp(forme, De / B)), ("ref", PL_REF, 0.8)):
        t = {s: v / (k * p_ * 1000 / GRM / GRV[s]) for s, v in nets.items()}
        s = max(t, key=t.get)
        out[cle] = dict(kp=k, taux=t[s], etat=s, detail=t)
    out["qd_min"] = qd * out["retenu"]["taux"]        # qd du limon qui donnerait juste 1
    return out


# ---- Semelles des poteaux et massifs des étais --------------------------------------------------------------------------
B, p0 = PT["hyp"]["semelle"], PT["hyp"]["p0"]
def semelle(nom, Nk, NEd=None, acc=None, objet=""):
    nets = dict(ELS=Nk / B ** 2 + p0 - q0)
    if NEd is not None:
        nets["ELU"] = NEd / B ** 2 + GG * p0 - q0
    if acc is not None:
        nets["ACC"] = acc / B ** 2 + p0 - q0
    return verif(nom, "carree", B, nets, objet)


pot = lambda etat, i: next(c for c in PT["etats"][etat] if c["axe"] == i and c["file"] == "sud")
pt = lambda etat, i, nom: semelle(nom, pot(etat, i)["Nk"], pot(etat, i)["NEd"])
SEM = dict(present=[pt("present", i, f"axe {i}") for i in range(1, 6)], projete=[pt("projete", i, f"axe {i}") for i in range(1, 6)], P1=pt("presse_poteaux", 2, "axe 2 sud"),
           etai=semelle("massif d'un étai", ET["Nk"], ET["fort"]["R"], ET["accident"]["R_dyn"]))

# ---- Murs du plancher à poutrelles : semelle filante, même assise ----------------------------------------------------------
h_, L, Bm = MU["hyp"], J["C"]["portee"] if "portee" in J["C"] else 5.0, MU["hyp"]["semelle"]
ep = h_["p_sem"] / 25 / Bm
terre = GAM * (Bm - h_["t"]) * max(0.0, D - ep)                  # terres sur les débords de la semelle
l_pied, R_d = MU["local"]["l_pied"], MU["local"]["R_d"]


def mur(nom, etat, renf):
    m = MU["etats"][etat]
    k = m["pied"] + h_["p_sem"] + terre
    u = m["N_tete"] + GG * (h_["poids"] * h_["h"] + h_["p_sem"] + terre) + (2 * R_d / l_pied if renf else 0)
    return verif(nom, "filante", Bm, dict(ELS=k / Bm - q0, ELU=u / Bm - q0))


MURS = dict(present=mur("mur, présent", "present", False), renforce=mur("mur, renforcé", "renforce", True))

# ---- Dallage : ce qui arrive sur le limon, sans compter la raideur de la dalle ------------------------------------------------
Q, a, q_h = MA["Q"], MA["platine"], AC["A"]["q"]
c_centre, c_angle = a + 2 * H + e0, a + H + e0 / 2               # diffusion : 45° dans le béton, 1 pour 2 dans la forme ; à l'angle, d'un seul côté
def pied(nom, c, q_):
    return verif(nom, "carree", c, dict(ELS=Q / c ** 2 + q_, ELU=GQ * (Q / c ** 2 + q_)))


ilot = lambda nom, q_: verif(nom, "carree", ST["ilot"][0], dict(ELS=q_, ELU=GQ * q_))
DAL = dict(hall=ilot("stockage du hall", q_h), ilot=ilot("îlot, deux niveaux", ST["q"]), trois=ilot("îlot, trois niveaux", 1.5 * ST["q"]),
           centre=pied("presse, pied au centre", c_centre, q_h), angle=pied("presse, pied à l'angle de deux arrêts", c_angle, q_h))
# pression réelle au centre d'une plaque sur massif élastique : p = Q/(3√3 l²), l³ = 2D(1 − ν²)/E ; béton à Ecm/3
fcm = A["beton"]["fck"] + 8
Dp = 22000 * (fcm / 10) ** 0.3 / 3 * H ** 3 / 12 / (1 - 0.04)
l_ = (2 * Dp * (1 - 0.35 ** 2) / couche(PIRE, "couche de forme")["Es"]) ** (1 / 3)
p_plaque = Q / (3 * math.sqrt(3) * l_ ** 2)

# ---- Que donnerait le Panda seul, sans calage ? qnet = (π + 2) cu avec trois relations cu(qd) publiées -------------------------------
kPa = qd * 1000
seul = [dict(nom=n, cu=c, qnet=(math.pi + 2) * c, rapport=(math.pi + 2) * c / (0.8 * pl * 1000)) for n, c in
        (("qd/15", kPa / 15), ("qd/20", kPa / 20), ("qd/170 + 20", kPa / 170 + 20))]


# ---- Pénétromètre léger DPL (prEN ISO 22476-2:2002, tableau 1 et annexe E) : qd = m/(m + m') · m g h/(A e), e = 0,1/N10 ----------------
DPL = dict(m=10.0, h=0.5, A=1e-3, enclume=6.0, tige=3.0)               # masses maximales de l'enclume (tige guide comprise) et des tiges
def k_dpl(n) -> float:
    """MPa par coup pour 10 cm, avec n tiges de 1 m."""
    mp = DPL["enclume"] + n * DPL["tige"]
    return DPL["m"] / (DPL["m"] + mp) * DPL["m"] * 9.81 * DPL["h"] / (DPL["A"] * 0.1) / 1e6
qd_f = couche(PIRE, "couche de forme")["qd"]
PEN = dict(DPL, k=[k_dpl(n) for n in (1, 2, 3)], N_limon=[qd / k_dpl(n) for n in (1, 2, 3)], N_forme=qd_f / k_dpl(1), dcp_limon=100 / qd, dcp_forme=100 / qd_f,
           prof_semelle=D + 1.5 * B, prof_mur=D + 1.5 * Bm)


def main():
    res = dict(hyp=dict(pl_ref=PL_REF, EM_ref=EM_REF, qd_ref=qd_ref, beta=beta, qd=qd, pl=pl, forage=PIRE, ref=A["calage"]["forage"], gam=GAM, D=D, q0=q0, kp0=0.8, gRdv=GRM, gRv=GRV,
                        qnet=0.8 * pl * 1000, adm={k: 0.8 * pl * 1000 / GRM / v for k, v in GRV.items()}, zhou=qd_ref / 6, terre=terre),
               semelles=SEM, murs=MURS, dallage=DAL, c_centre=c_centre, c_angle=c_angle, p_plaque=p_plaque, seul=seul, pen=PEN)
    f = lambda o: {k: f(v) for k, v in o.items()} if isinstance(o, dict) else [f(v) for v in o] if isinstance(o, (list, tuple)) else round(o, 9) if isinstance(o, float) else o
    (DON / "portance.json").write_text(json.dumps(f(res), ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"pl* {pl:.3f} MPa ; ELS {res['hyp']['adm']['ELS']:.1f} ELU {res['hyp']['adm']['ELU']:.1f} kPa ; plaque {p_plaque:.1f} kPa ; terre {terre:.2f}")
    for v in SEM["present"] + SEM["projete"] + [SEM["P1"], SEM["etai"], *MURS.values(), *DAL.values()]:
        print(f"{v['nom']:40s} B {v['B']:.2f} net {v['nets']['ELS']:6.1f}  retenu {v['retenu']['taux']:.3f} {v['retenu']['etat']}  encastré {v['encastre']['taux']:.3f}  F1 {v['ref']['taux']:.3f}  qd min {v['qd_min']:.2f}")
    print([(s["nom"], round(s["cu"]), round(s["qnet"]), round(s["rapport"], 2)) for s in seul])


if __name__ == "__main__":
    main()
