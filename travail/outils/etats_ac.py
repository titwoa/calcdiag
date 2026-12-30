"""etats_ac.py — zones C (poutrelles) et A (dallage) du fil rouge dans leurs trois états : présent, projeté, renforcé, avec la
descente de charges jusqu'au sol. Complète fil_rouge.py, sans le refaire. Écrit travail/guide_calcul_plancher/donnees/etats_ac.json.
À lancer après « just calculs ».

    python travail/outils/etats_ac.py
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
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "etats_ac.json"
J = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
A, Z, M, S = J["A"], J["C"], J["machine"], J["stockage"]
GG, GQ = C.GAMMA_G, C.GAMMA_Q
F2 = next(f for f in A["forages"] if f["nom"] == A["pire"])
forme, limon, marne = F2["couches"][0], F2["couches"][1], A["substratum"]


# ==================================================================================================================
# Sol : tassement élastique au centre d'une surface chargée (disque de même aire, coefficients I(0, z) du DTU)
# ==================================================================================================================
def tassement(q, aire, dessus_forme=True, k_limon=1.0) -> float:
    """mm ; q en kPa. Surface souple : la raideur du dallage est négligée (majorant)."""
    Dq = math.sqrt(4 * aire / math.pi)
    z, som = 0.0, 0.0
    for ep, Es in ([(forme["ep"], forme["Es"])] if dessus_forme else []) + [(limon["ep"], limon["Es"] * k_limon), (None, marne["Es"])]:
        haut = C.I0(z / Dq)
        bas = C.I0((z + ep) / Dq) if ep else 0.0
        som += (haut - bas) / (Es * 1000)
        z += ep or 0.0
    return (1 - C.NU_SOL ** 2) * q * Dq * som * 1000


# ==================================================================================================================
# Zone C — poutrelles
# ==================================================================================================================
cat, chi, L, g, P = Z["catalogue"], Z["chi"], Z["L"], Z["g"], Z["donnees"]
Q_BUREAU, PSI2_BUREAU = 2.5, Z["psi2"]["bureau"]               # charge d'exploitation de bureaux ; ψ2 catégorie B (EN 1990, tableau A1.1)
RH, T0, T_ANCIEN = 50.0, 28.0, 25 * 365.0
h0 = 2 * (chi * P["hf"]) / chi * 1000           # table de compression, séchage par le dessus
PHI = C.fluage_final(P["fck"], max(h0, 100.0), RH, T_ANCIEN)
EI = C.module_ecm(P["fck"]) * 1000 * cat["I"]
EPS_RESTE = C.retrait_a_venir(P["fck"], max(h0, 100.0), RH, T_ANCIEN)
retrait_dalle = lambda eps: C.fleche_retrait_dalle(L, chi, cat["Ht"], P["hf"], cat["I"], eps)
W_RETRAIT = retrait_dalle(EPS_RESTE)
a1, a2 = L / 2 - M["entraxe_court"] / 2, L / 2 + M["entraxe_court"] / 2


def nervure(ponct=(), rep=(), psi2=1.0) -> dict:
    """Une nervure : flexion, tranchant, traction en service et de longue durée (DTA), flèche ajoutée (inertie non fissurée du DTA)."""
    elu = C.moment_max_poutre_isostatique(L, GG * g * chi, [(GQ * p, a) for p, a in ponct], [(GQ * p, u, v) for p, u, v in rep])
    els = C.moment_max_poutre_isostatique(L, g * chi, list(ponct), list(rep))
    qp = C.moment_max_poutre_isostatique(L, g * chi, [(psi2 * p, a) for p, a in ponct], [(psi2 * p, u, v) for p, u, v in rep])
    n = 400
    w = sum(p * C.fleche_influence_isostatique(EI, L, a, L / 2) for p, a in ponct)
    for p, u, v in rep:
        w += sum(p * (v - u) / n * C.fleche_influence_isostatique(EI, L, u + (i + .5) * (v - u) / n, L / 2) for i in range(n))
    w *= psi2 * (1 + PHI) * 1000                                # charge ajoutée seule : comparée à Pynite et à CalculiX
    w_aj = w + W_RETRAIT
    return dict(MEd=elu["Mmax"], VEd=elu["Vmax"], Mser=els["Mmax"], taux=elu["Mmax"] / cat["MRdu"], taux_V=elu["Vmax"] / Z["VRd"],
                taux_els=els["Mmax"] / cat["Mfic"], Mqp=qp["Mmax"], taux_qp=qp["Mmax"] / cat["Mfiqp"], w=w, w_aj=w_aj, lim500=L * 2, taux_f=w_aj / (L * 2),
                fissure=els["Mmax"] > cat["Mfic"] or qp["Mmax"] > cat["Mfiqp"])


q, lx = S["q"], S["ilot"][0]
NERV = dict(present=nervure(rep=[(Q_BUREAU * chi, 0, L)], psi2=PSI2_BUREAU),
            presse=nervure(ponct=[(M["Q"], a1), (M["Q"], a2)]),
            ilot=nervure(rep=[(q * chi, (L - lx) / 2, (L + lx) / 2)], psi2=Z["psi2"]["stock"]),
            limite=nervure(rep=[(2.4 * chi, 0, L)], psi2=PSI2_BUREAU))
assert abs(NERV["presse"]["taux_qp"] - Z["machine"]["taux_qp"]) < 1e-3 and abs(NERV["ilot"]["taux_qp"] - Z["stock"]["taux_qp"]) < 1e-3
assert abs(NERV["presse"]["taux"] - Z["machine"]["taux"]) < 1e-3 and abs(NERV["ilot"]["taux"] - Z["stock"]["taux"]) < 1e-3
assert abs(NERV["present"]["w"] / (PSI2_BUREAU * (1 + PHI)) - 5 * Q_BUREAU * chi * L ** 4 / 384 / EI * 1000) < 0.01

# --- Mur porteur (hypothèses fictives) : blocs de béton creux de 20 cm
MUR = dict(t=0.20, h=2.80, h_haut=3.20, poids=3.0, toit=1.0, neige=0.5, fb=4.0, fm=5.0, K=0.40, gM=2.7, appui=0.10, semelle=0.50, p_sem=4.0)
fk = MUR["K"] * MUR["fb"] ** 0.7 * MUR["fm"] ** 0.3       # NF EN 1996-1-1, expression 3.2, blocs de béton, groupe 3
fd = fk / MUR["gM"] * 1000                                   # kPa
t, hm = MUR["t"], MUR["h"]
e_pl = t / 2 - MUR["appui"] / 3                              # réaction triangulaire du plancher sur son appui
e_init = hm / 450                                            # 5.5.1.1 (4)
H3 = Z["renfort"]["heb"]
ph = H3["poids"]
R_k = (2 * M["Q"] + ph * L) / 2                              # réaction d'un profilé, service
R_d = (GQ * 2 * M["Q"] + GG * ph * L) / 2
CALE = (0.30, 0.20)
ESP = M["entraxe_long"]


def phi_tete(N, Mt) -> float:
    e_ = max(Mt / N + e_init, 0.05 * t)
    return 1 - 2 * e_ / t


def phi_milieu(N, Mt) -> float:
    """Annexe G de l'EN 1996-1-1, module E = 1000 fk ; excentricité à mi-hauteur : moitié de celle de tête."""
    emk = max(Mt / 2 / N + e_init, 0.05 * t)
    A1 = 1 - 2 * emk / t
    lam = hm / t / math.sqrt(1000)
    u = (lam - 0.063) / (0.73 - 1.17 * emk / t)
    return A1 * math.exp(-u * u / 2)


def etat_mur(q_, profils=False) -> dict:
    """Par mètre de mur. profils : deux profilés à ESP l'un de l'autre, platines centrées sur le mur ; diffusion à 60°."""
    Gh = MUR["poids"] * MUR["h_haut"] + MUR["toit"] * L / 2
    Sn = MUR["neige"] * L / 2
    Rg, Rq = g * L / 2, q_ * L / 2
    ajout_d = ajout_k = ajout_pied = 0.0
    lg = CALE[0] + 2 * (hm / 2) / math.tan(math.radians(60))
    if profils:
        dl = min(lg, ESP)                                     # diffusions qui se recouvrent : bande de l'une à l'autre
        ajout_d = R_d / dl if lg <= ESP else 2 * R_d / (ESP + lg)
        lp = ESP + lg                                         # sous la mi-hauteur, plus de diffusion comptée : 6.1.3 ne la donne que jusque-là
        ajout_pied = 2 * R_k / lp
        ajout_k = 2 * R_k / (ESP + lg)
    Nt = GG * (Gh + Rg) + GQ * (Rq + Sn)
    Mt = (GG * Rg + GQ * Rq) * e_pl
    Nm = Nt + GG * MUR["poids"] * hm / 2 + ajout_d
    ft, fm_ = phi_tete(Nt, Mt), phi_milieu(Nm, Mt)
    pied = Gh + Rg + Rq + Sn + MUR["poids"] * hm + ajout_pied
    p = (pied + MUR["p_sem"]) / MUR["semelle"]
    return dict(N_tete=Nt, phi_t=ft, taux_tete=Nt / (ft * t * fd), N_mil=Nm, phi_m=fm_, taux_mil=Nm / (fm_ * t * fd), pied=pied, p=p,
                ajout_d=ajout_d, ajout_pied=ajout_pied, l_diff=lg)


MURS = dict(present=etat_mur(Q_BUREAU), renforce=etat_mur(Q_BUREAU, True))
for m in MURS.values():
    m["hausse"] = m["pied"] / MURS["present"]["pied"]
Ab = CALE[0] * CALE[1]
local = dict(R_k=R_k, R_d=R_d, cale=CALE, sigma=R_d / Ab / 1000, fd=fd / 1000, taux=R_d / (Ab * fd))
# sommier en béton sous la cale (6.1.3 (7) : largeur du mur, hauteur > 200 mm, longueur > 3 fois l'appui ; contrainte ≤ 1,5 fd)
local["sommier"] = dict(L=1.0, h=0.25, taux=R_d / (Ab * 1.5 * fd), taux_moyen=R_d / (1.0 * t * fd))
lp = ESP + MURS["renforce"]["l_diff"]
local["l_pied"] = lp
dw = tassement(MURS["renforce"]["ajout_pied"] / MUR["semelle"], MUR["semelle"] * lp, dessus_forme=False)
R3_mur = dict(dw=dw)
MURC = dict(hyp=dict(MUR, fk=fk, fd=fd / 1000, e_pl=e_pl, e_init=e_init, elanc=hm / t), etats=MURS, local=local, **R3_mur)
assert R_k * 2 - (2 * M["Q"] + ph * L) < 1e-9 and abs(R_k - H3["sur_murs"]["appui"]) < 0.02

# ==================================================================================================================
# Zone A — dallage
# ==================================================================================================================
H, Deq, sl = A["H"], A["Deq"], A["beton"]["sigma_lim"]
Q_HALL = 5.0                                      # kN/m², stockage courant du hall aujourd'hui (fictif)
hall = (4 * A["panneau"], 2 * A["panneau"])
sig = lambda q_, H_=H, D_=Deq: 6 * 0.035 * q_ * D_ ** 2 / H_ ** 2 / 1000
t_hall = sig(Q_HALL) / sl
lim_abs = min(min(hall) * 1000 / 2000 + 20, 30.0)            # 6.2.1 (2021)
lim_dif = lambda d: min(d * 1000 / 2000 + 10, 20.0)            # 6.2.2


def tass(q_, k=1.0) -> dict:
    """Absolu : charge sur tout le hall ; différentiel : îlot chargé, point voisin non chargé à 3 m (tassement nul, majorant)."""
    Lz, d2 = S["ilot"][0] * S["ilot"][1], 3.0
    wa, wi = tassement(q_ + 25 * H, hall[0] * hall[1], True, k), tassement(q_, Lz, True, k)
    return dict(q=q_, w_abs=wa, taux_abs=wa / lim_abs, w_dif=wi, lim_dif=lim_dif(d2), taux_dif=wi / lim_dif(d2), d2=d2)


DES = {}
for nom, r in A["m2"].items():                      # désaffleur sous le pied, coin supposé au contact (Qs = 0) : majorant
    lim = 10.0 if nom == "aucun" else 2.0
    DES[nom] = dict(w=r["w_Qs0"] * 1000, lim=lim, taux=r["w_Qs0"] * 1000 / lim)
m1, m2, st = A["m1"]["taux"], {k: v["taux"] for k, v in A["m2"].items()}, A["stock"]["taux"]
CAS = dict(present=t_hall, m1=m1, m1_hall=m1 + t_hall, ilot=st, m1_ilot=m1 + st,
           angles={k: dict(seul=v, hall=v + t_hall) for k, v in m2.items()}, bords={k: dict(seul=r["taux"], hall=r["taux"] + t_hall) for k, r in A["m3"].items()})
CAS["q_max"] = {k: max(0.0, (1 - v) * sl / sig(1.0)) for k, v in dict(m1=m1, **m2).items()}
TAS = dict(present=tass(Q_HALL), ilot=tass(q), trois=tass(1.5 * q), ilot_mou=tass(q, 0.5), trois_mou=tass(1.5 * q, 0.5), lim_abs=lim_abs, hall=hall)


def variante(H_=H, k=1.0, fck=A["beton"]["fck"]) -> dict:
    bt = C.beton_dallage(fck, H_)
    cs = [dict(nom=c["nom"], ep=c["ep"], Es=c["Es"] * (k if c["nom"] == "limon" else 1)) for c in F2["couches"]]
    D_ = C.deq_multicouche(bt["Ebv"], H_, cs)["Deq"]
    s_ = C.retrait_et_soulevement(H_, bt["Ebv"], D_)
    ch = [(c["Q"], c["d"]) for c in A["m2"]["1 angle"]["charges"]]
    return dict(ilot=sig(q, H_, D_) / bt["sigma_lim"], angle=C.angle(ch, H_, D_, s_, 0.5, bt["sigma_lim"])["taux"],
                centre=A["m1"]["taux"] * H ** 2 / H_ ** 2 * sl / bt["sigma_lim"])


INC = [dict(nom="Valeurs retenues", **variante()), dict(nom="Limon deux fois plus mou", **variante(k=0.5)),
       dict(nom="Dallage de 14 cm au lieu de 15,8", **variante(H_=0.14)), dict(nom="Béton de 20 MPa au lieu de 25", **variante(fck=20.0)),
       dict(nom="Les trois ensemble", **variante(0.14, 0.5, 20.0))]
assert abs(INC[0]["ilot"] - st) < 0.01 and abs(INC[0]["angle"] - m2["3 angles"]) < 0.01


# contrôle du tassement : intégration directe de Boussinesq sous le centre du rectangle, sol homogène
def boussinesq_centre(a, b, E, n=400) -> float:
    m = lambda u, v: u * math.asinh(v / u) + v * math.asinh(u / v)
    return (1 - C.NU_SOL ** 2) / (math.pi * E) * 4 * m(a / 2, b / 2)     # flèche au centre d'un rectangle souple, q = 1


ctrl = dict(rect=boussinesq_centre(*S["ilot"], 5867.0) * q * 1000, disque=(1 - C.NU_SOL ** 2) * q * math.sqrt(4 * S["ilot"][0] * S["ilot"][1] / math.pi) / 5867.0 * 1000)
assert abs(ctrl["rect"] / ctrl["disque"] - 1) < 0.03


def main():
    res = dict(C=dict(q=Q_BUREAU, psi2=PSI2_BUREAU, phi=PHI, EI=EI, retrait=dict(eps=EPS_RESTE, w=W_RETRAIT, w_an=retrait_dalle(C.retrait_a_venir(P["fck"], max(h0, 100.0), RH, 365.0)), w_neuf=retrait_dalle(C.retrait_final(P["fck"], max(h0, 100.0), RH))), nervure=NERV, mur=MURC, profil=dict(taux=H3["sur_murs"]["taux_M"], taux_V=H3["sur_murs"]["taux_V"],
                      w=H3["sur_murs"]["fleche_mm"], taux_f=H3["sur_murs"]["fleche_mm"] / (L * 2))),
               A=dict(q=Q_HALL, cas=CAS, tassement=TAS, desaffleur=DES, incertitudes=INC, controle=ctrl, d_ecart=1.3 * Deq))
    f = lambda o: {k: f(v) for k, v in o.items()} if isinstance(o, dict) else [f(v) for v in o] if isinstance(o, (list, tuple)) else round(o, 9) if isinstance(o, float) else o
    SORTIE.write_text(json.dumps(f(res), ensure_ascii=False, indent=1), encoding="utf-8")
    print("Poutrelles et dallage, trois états : écrit", SORTIE.name)


if __name__ == "__main__":
    main()
