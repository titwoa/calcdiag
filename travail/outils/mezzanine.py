"""mezzanine.py — la mezzanine du fil rouge dans ses trois états : présent, projeté, renforcé (Eurocodes 0, 2 et 3).

Complète fil_rouge.py (résistances, ELU des charges projetées seules) par : l'état présent, la cohabitation des charges,
l'état limite de service (contraintes, fissures, flèches), la descente de charges, le renfort par deux étais (appuis élastiques
sur le sol, mise en charge au vérin), les incertitudes et des contre-vérifications.
Écrit travail/guide_calcul_plancher/donnees/mezzanine.json. À lancer après « just calculs ».

    python travail/outils/mezzanine.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
from profils import profil  # noqa: E402
import etais as ET  # noqa: E402
import fil_rouge as FR  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "mezzanine.json"
J = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
A, R, b = J["A"], J["B"], J["B"]["donnees"]
M, S = J["machine"], J["stockage"]
L, Lp, e = R["L"], b["Lp"], b["entraxe"]
GG, GQ = C.GAMMA_G, C.GAMMA_Q

# ---- Hypothèses propres à ce chapitre (fictives, comme tout l'atelier) --------------------------------------------
Q_PRESENT = 2.5            # kN/m², stockage léger actuel (cartons), pesé sur place
PSI2_STOCK = 0.8           # EN 1990, tableau A1.1, catégorie E (valeur recommandée) ; ψ0 = 1,0
PSI2_PRESSE = 1.0          # la presse est là en permanence
ES = 200000.0              # MPa, NF EN 1992-1-1, 3.2.7 (4)
PHI_POUTRE, PHI_DALLE = 0.020, 0.010
RH, T0 = 50.0, 28.0
H_ETAI = 2.75              # hauteur libre sous poutre : 3,30 − 0,55 (cotes de l'atelier)
MASSIF = 1.20              # côté du massif carré sous l'étai
Q_MAX_VERIN = 1.2          # hypothèse du guide : dispersion de 20 % sur l'effort du vérin
ETAI = "HE 140 B"          # profilé retenu (etais.py : comparaison de trois sections)
ECART = 2.50              # entraxe des deux étais : passage d'engins entre eux (demande du 22/12/2026 : 2,00 à 2,50 m)
GARDE = 0.35              # demi-largeur de l'arceau de protection autour de chaque étai


# ---- Outils ----------------------------------------------------------------------------------------------------
def section(As, d, beff, bw, hf, h, n) -> dict:
    """Inerties homogénéisées (n = Es/Ec) d'un té : non fissurée (I) et fissurée (II), axe neutre dans la table en II."""
    A1, A2, As_ = beff * hf, bw * (h - hf), (n - 1) * As
    At = A1 + A2 + As_
    x1 = (A1 * hf / 2 + A2 * (hf + h) / 2 + As_ * d) / At
    I1 = beff * hf ** 3 / 12 + A1 * (x1 - hf / 2) ** 2 + bw * (h - hf) ** 3 / 12 + A2 * ((hf + h) / 2 - x1) ** 2 + As_ * (d - x1) ** 2
    x2 = (-n * As + math.sqrt((n * As) ** 2 + 2 * beff * n * As * d)) / beff
    if x2 > hf:
        raise ValueError("axe neutre fissuré sous la table : formule non programmée")
    I2 = beff * x2 ** 3 / 3 + n * As * (d - x2) ** 2
    return dict(n=n, x1=x1, I1=I1, x2=x2, I2=I2, z=d - x2 / 3)


def avec_retrait(s, As, d, eps) -> dict:
    """Courbures de retrait de la section, non fissurée (k1) et fissurée (k2) : ε_cs α_e S / I (7.4.3 (6), expression 7.21)."""
    return dict(s, k1=eps * s["n"] * As * (d - s["x1"]) / s["I1"], k2=eps * s["n"] * As * (d - s["x2"]) / s["I2"])


def moment(x, portee, unif=0.0, ponct=(), rep=()) -> float:
    """Moment en x d'une poutre isostatique."""
    m = unif * x * (portee - x) / 2
    for P, a in ponct:
        m += P * (portee - a) / portee * x - (P * (x - a) if x > a else 0)
    for p, a1, a2 in rep:
        Ra = p * (a2 - a1) * (portee - (a1 + a2) / 2) / portee
        m += Ra * x
        if x > a1:
            l = min(x, a2) - a1
            m -= p * l * (x - a1 - l / 2)
    return m


N = 720


def diagramme(portee, cas) -> list:
    return [moment(portee * i / N, portee, **cas) for i in range(N + 1)]


def fleche_mi(portee, courbure) -> float:
    """Flèche à mi-portée par double intégration (travail virtuel : ∫ κ m̄ dx)."""
    dx = portee / N
    v = [k * min(i, N - i) * dx / 2 for i, k in enumerate(courbure)]
    return dx * (sum(v) - (v[0] + v[-1]) / 2)


def service(Mk, Mqp_diag, Mcr, portee, s_inst, s_diff, As, d, h, hf, bw, phi_b, fctm, Ecm, Ec_eff) -> dict:
    """ELS d'une section : contraintes (combinaison caractéristique, 7.2), fissure et flèche (quasi permanente, 7.3.4, 7.4.3)."""
    out = dict(Mk=Mk, Mqp=max(Mqp_diag), Mcr=Mcr)
    out["sigma_s"] = Mk / (As * s_inst["z"]) / 1000
    out["sigma_s_lt"] = Mk / (As * s_diff["z"]) / 1000
    out["sigma_c"] = Mk * s_inst["x2"] / s_inst["I2"] / 1000
    Mq = out["Mqp"]
    ss = Mq / (As * s_diff["z"]) / 1000
    c = h - d - phi_b / 2
    hef = min(2.5 * (h - d), (h - s_diff["x2"]) / 3, h / 2)
    rho = As / (bw * hef)
    sr = 3.4 * c * 1000 + 0.8 * 0.5 * 0.425 * phi_b * 1000 / rho
    eps = max((ss - 0.4 * fctm / rho * (1 + ES / Ecm * rho)) / ES, 0.6 * ss / ES)
    out.update(sigma_s_qp=ss, c=c, hef=hef, rho=rho, sr=sr, eps=eps, wk=sr * eps if Mq > Mcr else 0.0)
    E = Ec_eff * 1000
    zeta = [max(0.0, 1 - 0.5 * (Mcr / m) ** 2) if m > Mcr else 0.0 for m in Mqp_diag]
    kap1 = [m / (E * s_diff["I1"]) + s_diff["k1"] for m in Mqp_diag]
    kap2 = [m / (E * s_diff["I2"]) + s_diff["k2"] for m in Mqp_diag]
    kap = [z * k2 + (1 - z) * k1 for z, k1, k2 in zip(zeta, kap1, kap2)]
    w1, w2 = fleche_mi(portee, kap1), fleche_mi(portee, kap2)
    zm = max(0.0, 1 - 0.5 * (Mcr / Mq) ** 2) if Mq > Mcr else 0.0
    w = fleche_mi(portee, kap)
    out.update(zeta=zm, wI=w1 * 1000, wII=w2 * 1000, w=w * 1000, w_interp=(zm * w2 + (1 - zm) * w1) * 1000, rapport=portee / w)
    return out


# ---- Matériaux et sections -------------------------------------------------------------------------------------
fck, fctm = b["fck"], R["beton"]["fctm"]
Ecm = C.module_ecm(fck)
Ac = e * b["h"] + b["bw"] * (b["hp"] - b["h"])
uu = e + (e - b["bw"]) + 2 * (b["hp"] - b["h"])
h0p, h0d = 2 * Ac / uu * 1000, b["h"] * 1000
phi_p, phi_d = C.fluage_final(fck, h0p, RH, T0), C.fluage_final(fck, h0d, RH, T0)
Eef_p, Eef_d = Ecm / (1 + phi_p), Ecm / (1 + phi_d)
EPS_P, EPS_D = C.retrait_final(fck, h0p, RH), C.retrait_final(fck, h0d, RH)
beff = R["poutre"]["beff"]["beff"]
sp_i = section(b["As_poutre"], b["d_poutre"], beff, b["bw"], b["h"], b["hp"], ES / Ecm)
sp_d = avec_retrait(section(b["As_poutre"], b["d_poutre"], beff, b["bw"], b["h"], b["hp"], ES / Eef_p), b["As_poutre"], b["d_poutre"], EPS_P)
sd_i = section(b["As_dalle"], b["d_dalle"], 1.0, 1.0, b["h"], b["h"], ES / Ecm)
sd_d = avec_retrait(section(b["As_dalle"], b["d_dalle"], 1.0, 1.0, b["h"], b["h"], ES / Eef_d), b["As_dalle"], b["d_dalle"], EPS_D)
Mcr_p = fctm * 1000 * sp_i["I1"] / (b["hp"] - sp_i["x1"])
Mcr_d = fctm * 1000 * sd_i["I1"] / (b["h"] - sd_i["x1"])
MRp, VRp, MRd = R["poutre"]["flex"]["MRd"], R["poutre"]["vt"]["VRd"], R["dalle"]["flex"]["MRd"]
gp, gd = R["g_poutre"], R["g_dalle"]


# ---- Poutre : cas de charges ------------------------------------------------------------------------------------
mi = Lp / 2
Lm = M["entraxe_long"] + M["platine"]
lx, ly = S["ilot"]
qs = S["q"]


def autour(q, longueur, largeur_vide):
    """Stockage courant q autour d'un objet centré : rien sur largeur_vide (m de bande) au droit de l'objet."""
    if q == 0:
        return []
    a1, a2 = mi - longueur / 2, mi + longueur / 2
    return [(q * e, 0.0, a1), (q * (e - largeur_vide), a1, a2), (q * e, a2, Lp)]


def cas_poutre(nom, q=0.0) -> list:
    """Charges d'exploitation non pondérées sur la poutre : liste [(ponctuelles, réparties, ψ2)]."""
    if nom == "present":
        return [([], [(q * e, 0.0, Lp)], PSI2_STOCK)]
    if nom == "presse":        # une travée de dalle vidée au droit de la machine, soit e/2 pour chaque poutre
        c = [([(M["Q"], mi - M["entraxe_long"] / 2), (M["Q"], mi + M["entraxe_long"] / 2)], [], PSI2_PRESSE)]
        return c + ([([], autour(q, Lm, e / 2), PSI2_STOCK)] if q else [])
    if nom == "ilot":          # îlot centré entre deux poutres : la moitié sur chacune
        c = [([], [(qs * lx / 2, mi - ly / 2, mi + ly / 2)], PSI2_STOCK)]
        return c + ([([], autour(q, ly, e / 2), PSI2_STOCK)] if q else [])
    if nom == "ilot_axe":      # îlot à cheval sur la poutre : chaque moitié (lx/2) prend appui surtout sur elle
        part = 1 - lx / 4 / e
        c = [([], [(qs * lx * part, mi - ly / 2, mi + ly / 2)], PSI2_STOCK)]
        # seule l'emprise de l'îlot est vidée : la bande lx, vue de la poutre, pèse lx (1 − lx / 4e)
        return c + ([([], autour(q, ly, lx * part), PSI2_STOCK)] if q else [])
    raise KeyError(nom)


def combine(cas, gG, gQ, psi=False) -> dict:
    f = lambda p2: p2 if psi else gQ
    return dict(unif=gG * gp, ponct=[(f(p2) * P, a) for po, _, p2 in cas for P, a in po],
                rep=[(f(p2) * p, a1, a2) for _, re, p2 in cas for p, a1, a2 in re])


def appui(cas) -> float:
    r = cas["unif"] * Lp / 2 + sum(P * (Lp - a) / Lp for P, a in cas["ponct"])
    return r + sum(p * (a2 - a1) * (Lp - (a1 + a2) / 2) / Lp for p, a1, a2 in cas["rep"])


def poutre(nom, q=0.0) -> dict:
    cas = cas_poutre(nom, q)
    elu, k, qp = combine(cas, GG, GQ), combine(cas, 1, 1), combine(cas, 1, 1, True)
    ME, VE = max(diagramme(Lp, elu)), appui(elu)
    els = service(max(diagramme(Lp, k)), diagramme(Lp, qp), Mcr_p, Lp, sp_i, sp_d, b["As_poutre"], b["d_poutre"], b["hp"], b["h"],
                  b["bw"], PHI_POUTRE, fctm, Ecm, Eef_p)
    return dict(MEd=ME, VEd=VE, taux=ME / MRp, taux_V=VE / VRp, Rk=appui(k), els=els)


# ---- Dalle -----------------------------------------------------------------------------------------------------
def dalle(ponct, rep, psi2, taux_t=0.0) -> dict:
    """Bande de 1 m ; charges non pondérées."""
    el = dict(unif=GG * gd, ponct=[(GQ * P, a) for P, a in ponct], rep=[(GQ * p, a1, a2) for p, a1, a2 in rep])
    k = dict(unif=gd, ponct=ponct, rep=rep)
    qp = dict(unif=gd, ponct=[(psi2 * P, a) for P, a in ponct], rep=[(psi2 * p, a1, a2) for p, a1, a2 in rep])
    ME = max(diagramme(L, el))
    els = service(max(diagramme(L, k)), diagramme(L, qp), Mcr_d, L, sd_i, sd_d, b["As_dalle"], b["d_dalle"], b["h"], b["h"], 1.0,
                  PHI_DALLE, fctm, Ecm, Eef_d)
    return dict(MEd=ME, taux=max(ME / MRd, taux_t), els=els)


dec = (e - L) / 2                                        # l'appui de calcul est à dec de l'axe de la poutre
md = R["machine_dalle"]
DALLE = dict(
    present=dalle([], [(Q_PRESENT, 0.0, L)], PSI2_STOCK),
    presse=dalle([(md["P_file"] / GQ, md["a1"]), (md["P_file"] / GQ, md["a2"])], [], PSI2_PRESSE, md["taux_t"]),
    ilot=dalle([], [(qs, (L - lx) / 2, (L + lx) / 2)], PSI2_STOCK),
    ilot_axe=dalle([], [(qs, 0.0, lx / 2 - dec), (Q_PRESENT, lx / 2 - dec, L)], PSI2_STOCK))
VEd_axe = appui_d = GG * gd * L / 2 + GQ * qs * (lx / 2 - dec) * (L - (lx / 2 - dec) / 2) / L + GQ * Q_PRESENT * (L - lx / 2 + dec) ** 2 / 2 / L
DALLE["ilot_axe"].update(VEd=VEd_axe, taux_V=VEd_axe / R["dalle"]["vt"]["VRdc"])

POUTRE = dict(present=poutre("present", Q_PRESENT), presse=poutre("presse"), presse_autour=poutre("presse", Q_PRESENT),
              ilot=poutre("ilot"), ilot_autour=poutre("ilot", Q_PRESENT), ilot_axe=poutre("ilot_axe", Q_PRESENT))


def q_limite(nom) -> float:
    lo, hi = 0.0, 10.0
    for _ in range(50):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if poutre(nom, m)["taux"] <= 1 else (lo, m)
    return lo


# ---- Renfort : étai sous la poutre, îlot à cheval ----------------------------------------------------------------
EI = Ecm * 1000 * sp_i["I2"]                              # section fissurée, module instantané
flex = Lp ** 3 / (48 * EI)                                # flèche à mi-portée sous 1 kN à mi-portée
F2 = next(f for f in A["forages"] if f["nom"] == A["pire"])
forme, limon = F2["couches"][0], F2["couches"][1]


def souplesse_massif(cote, k_limon=1.0) -> dict:
    """Tassement élastique (m/kN) au centre d'un massif carré posé sur le limon : disque souple de même aire, coefficient
    I(0, z) du DTU 13.3 (tableau C.1), couches limon puis marne. Massif raide : tassement réel plus faible."""
    Dq = cote * math.sqrt(4 / math.pi)
    zl = limon["ep"] / Dq
    s = (1 - C.NU_SOL ** 2) * Dq * ((1 - C.I0(zl)) / (limon["Es"] * k_limon * 1000) + C.I0(zl) / (A["substratum"]["Es"] * 1000))
    return dict(D=Dq, z=zl, I=C.I0(zl), s=s / cote ** 2)


H_LIBRE = H_ETAI
POS2 = (mi - ECART / 2, mi + ECART / 2)                   # deux étais symétriques
POS1 = (mi,)                                             # variante comparée : un seul étai
NU = C.NU_SOL
X = [Lp * i / N for i in range(N + 1)]
sm, sm2 = souplesse_massif(MASSIF), souplesse_massif(MASSIF, 0.5)
PROFIL = next(p for p in ET.PROFILS if p["nom"] == ETAI)
s_etai = H_LIBRE / (ET.E_ACIER * 1000 * PROFIL["A"])       # raccourcissement de l'étai sous 1 kN


def appui_sol(pos, k_limon=1.0) -> list:
    """Matrice de souplesse des appuis : massif + étai sur la diagonale, influence d'un massif sur l'autre ailleurs."""
    s = (sm if k_limon == 1 else souplesse_massif(MASSIF, k_limon))["s"]
    v = lambda r: ET.voisinage(r, limon["ep"], limon["Es"] * k_limon * 1000, A["substratum"]["Es"] * 1000, NU)
    return [[s + s_etai if i == j else v(abs(a - c)) for j, c in enumerate(pos)] for i, a in enumerate(pos)]


def etai(R0=0.0, sol_=None, ilot=True, q=Q_PRESENT, gG=GG, gQ=GQ, pos=POS2) -> dict:
    """Poutre sur ses étais. R0 : effort de vérin par étai, la poutre ne portant que ses charges permanentes ; puis les étais
    sont calés et reprennent une part des charges ajoutées. sol_ : None (appuis fixes) ou coefficient sur le module du limon."""
    cas = cas_poutre("ilot_axe", q) if ilot else ([] if q == 0 else cas_poutre("present", q))
    c = combine(cas, 0.0, gQ)
    dq = diagramme(Lp, c)
    mb = lambda a: [(x * (Lp - a) if x <= a else a * (Lp - x)) / Lp for x in X]
    dx = Lp / N
    fl = [dx * sum(m * u for m, u in zip(dq, mb(a))) / EI for a in pos]
    So = appui_sol(pos, sol_) if sol_ else [[0.0] * len(pos) for _ in pos]
    F = [[ET.influence(Lp, c_, a, EI) + So[i][j] for j, c_ in enumerate(pos)] for i, a in enumerate(pos)]
    Rq = ET.resoudre(F, fl)
    Rt = [R0 + r for r in Rq]
    m = [g + x for g, x in zip(diagramme(Lp, dict(unif=gG * gp)), dq)]
    for a, r in zip(pos, Rt):
        m = [x - r * u for x, u in zip(m, mb(a))]
    V = [(m[i + 1] - m[i]) / dx for i in range(N)]
    Va = appui(combine(cas, gG, gQ)) - sum(r * (Lp - a) / Lp for a, r in zip(pos, Rt))
    pres = [max(abs(V[round(a / dx) - 1]), abs(V[min(N - 1, round(a / dx))])) for a in pos]
    return dict(R0=R0, Rq=Rq[0], R=max(Rt), Mmax=max(m), Mmi=m[N // 2], Mmin=min(m), Mappui=m[round(pos[0] / dx)], x=X[m.index(max(m))],
                taux=max(m) / MRp, Va=Va, V_etai=max(pres), taux_V=max(max(map(abs, V)), Va) / VRp, wq=fl[0] * 1000, diag=m,
                tass=sum(So[0][j] * Rt[j] for j in range(len(pos))) * 1000 if sol_ else 0.0,
                tass_apres=sum(So[0][j] * Rq[j] for j in range(len(pos))) * 1000 if sol_ else 0.0)


court = lambda d: {k: v for k, v in d.items() if k != "diag"}


def fenetre_verin(pos) -> tuple:
    """Assez pour que la poutre passe sur un limon deux fois plus mou, vérin faible (R0 / 1,2) ; pas trop pour que le dessus ne se
    tende jamais, plancher vide, vérin fort (1,2 R0). Avec n étais symétriques, le moment est nul d'abord au droit d'un étai."""
    lo, hi = 0.0, 300.0
    for _ in range(40):
        m_ = (lo + hi) / 2
        lo, hi = (lo, m_) if etai(m_ / Q_MAX_VERIN, 0.5, pos=pos)["taux"] <= 1 else (m_, hi)
    a = pos[0]
    rmax = gp * a * (Lp - a) / 2 / (a * (Lp - a) / Lp if len(pos) == 1 else a) / Q_MAX_VERIN
    return (0.0 if etai(0.0, 0.5, pos=pos)["taux"] <= 1 else hi), rmax


def bilan_etais(pos) -> dict:
    r0, r1 = fenetre_verin(pos)
    R0_ = 5.0 * round((r0 + r1) / 2 / 5.0)
    fort_ = etai(R0_ * Q_MAX_VERIN, 1.0, pos=pos)
    k_ = etai(R0_, 1.0, gG=1.0, gQ=1.0, pos=pos)
    return dict(R0_min=r0, R0_max=r1, R0=R0_, fixe=court(etai(0.0, None, pos=pos)), sol=court(etai(0.0, 1.0, pos=pos)), mou=court(etai(0.0, 0.5, pos=pos)),
                retenu=court(etai(R0_ / Q_MAX_VERIN, 1.0, pos=pos)), ret_mou=court(etai(R0_ / Q_MAX_VERIN, 0.5, pos=pos)), fort=court(fort_),
                fort_fixe=court(etai(R0_ * Q_MAX_VERIN, None, pos=pos)),
                vide=court(etai(R0_ * Q_MAX_VERIN, 1.0, ilot=False, q=0.0, gG=1.0, pos=pos)), NEd=fort_["R"], Nk=k_["R"], tass=k_["tass"], tass_apres=k_["tass_apres"])


# --- Perte accidentelle d'un étai : combinaison accidentelle G + ψ1 Q (EN 1990, 6.4.3.3), γc = 1,2 et γs = 1,0 (NF EN 1992-1-1, 2.4.2.4)
PSI1_STOCK = 0.9
fck_a, fyd_a = fck / 1.2, b["fyk"] / 1.0                    # αcc = 1,0
xa = b["As_poutre"] * fyd_a / (0.8 * beff * fck_a)
MRacc = b["As_poutre"] * fyd_a * 1000 * (b["d_poutre"] - 0.4 * xa)


def accident(pos, R0_) -> dict:
    """Un étai disparaît. Statique : la poutre et les étais restants, avec le vérin restant. Brutal : l'écart est compté deux fois
    (majorant d'une charge appliquée d'un coup sur un système élastique)."""
    av = etai(R0_, 1.0, gG=1.0, gQ=PSI1_STOCK, pos=pos)
    if len(pos) == 1:
        m2 = [x + y for x, y in zip(diagramme(Lp, dict(unif=gp)), diagramme(Lp, combine(cas_poutre("ilot_axe", Q_PRESENT), 0.0, PSI1_STOCK)))]
        Rr = 0.0
    else:
        ap = etai(R0_, 1.0, gG=1.0, gQ=PSI1_STOCK, pos=pos[:1])
        # l'étai restant reprend aussi une part de l'effort de vérin perdu : celui-ci s'ajoute aux charges à partager
        f12, f11 = ET.influence(Lp, pos[1], pos[0], EI), ET.influence(Lp, pos[0], pos[0], EI) + appui_sol(pos)[0][0]
        dR = R0_ * f12 / f11
        m2 = [x - dR * ((y * (Lp - pos[0]) if y <= pos[0] else pos[0] * (Lp - y)) / Lp) for x, y in zip(ap["diag"], X)]
        Rr = ap["R"] + dR
    dyn = [2 * y - x for x, y in zip(av["diag"], m2)]
    return dict(avant=max(av["diag"]) / MRacc, stat=max(m2) / MRacc, dyn=max(dyn) / MRacc, R=Rr, R_dyn=2 * Rr - av["R"] if Rr else 0.0,
                elu=max(m2) / MRp, N_avant=av["R"])


ECARTS = [dict(ecart=x, taux=etai(0.0, 1.0, pos=(mi - x / 2, mi + x / 2))["taux"], mou=etai(0.0, 0.5, pos=(mi - x / 2, mi + x / 2))["taux"]) for x in (1.6, 2.0, 2.5, 3.0)]
UN, DEUX = bilan_etais(POS1), bilan_etais(POS2)
for d_, p_ in ((UN, POS1), (DEUX, POS2)):
    d_["accident"] = accident(p_, d_["R0"])
R0 = DEUX["R0"]
ret, fort = etai(R0 / Q_MAX_VERIN, 1.0), etai(R0 * Q_MAX_VERIN, 1.0)
vide = etai(R0 * Q_MAX_VERIN, 1.0, ilot=False, q=0.0, gG=1.0)
ek, eq = etai(R0, 1.0, gG=1.0, gQ=1.0), etai(R0, 1.0, gG=1.0, gQ=PSI2_STOCK)
sans, sol = DEUX["fixe"], DEUX["sol"]
# --- Choix de la section : raideur, flambement, choc de chariot, feu
N_acc = max(DEUX["accident"]["R_dyn"], DEUX["NEd"])
N_feu = etai(R0 * Q_MAX_VERIN, 1.0, gG=1.0, gQ=PSI1_STOCK)["R"]
W_CHARIOT = 21.0 + 10.0                                  # EN 1991-1-1, tableau 6.5, classe FL 1 : poids propre + charge levée
F_choc = 5 * W_CHARIOT
M_choc = F_choc * 0.75 * (H_LIBRE - 0.75) / H_LIBRE
DUREE = 60                                              # durée de résistance au feu visée, minutes (hypothèse du guide)
LAMBDA_P = 0.20                                         # conductivité d'une plaque de protection (hypothèse), W/m·K
SECTIONS = []
for P_ in ET.PROFILS:
    fr = ET.froid(P_, H_LIBRE)
    Tc = ET.T_critique(P_, H_LIBRE, N_feu)
    kp_ = ET.conductance_max(P_, Tc, DUREE)
    SECTIONS.append(dict(P_, **fr, taux=DEUX["NEd"] / fr["NbRd"], taux_acc=DEUX["accident"]["R_dyn"] / fr["NbRd"], racc=1e5 / fr["k"],
                         part_etai=1 / fr["k"] / (1 / fr["k"] + sm["s"]), choc=M_choc / (P_["Wpl"] * ET.FY * 1000), Tc=Tc, t_nu=ET.temps_nu(P_, Tc),
                         kp=kp_, dp=LAMBDA_P / kp_ * 1000, T_prot=ET.T_protege(P_, kp_, DUREE)))
SEC = next(x for x in SECTIONS if x["nom"] == ETAI)
p_massif = 25 * (F2["H"] + forme["ep"])                       # poids du massif par m² (dessous du dallage + forme)
els_r = service(ek["Mmax"], eq["diag"], Mcr_p, Lp, sp_i, sp_d, b["As_poutre"], b["d_poutre"], b["hp"], b["h"], b["bw"],
                PHI_POUTRE, fctm, Ecm, Eef_p)
dal_ = lambda Q_: C.centre_multiple([(Q_, 0, 0), (Q_, ECART, 0)], (0, 0), A["H"], A["Deq"], A["beton"]["sigma_lim"])["taux"]
etai_d = dict({**sm, **DEUX}, un=UN, els=els_r, Rk_appui=ek["Va"], cote=MASSIF, h=F2["H"] + forme["ep"], ecart=ECART, x1=POS2[0], EI=EI,
              f2=ET.influence(Lp, POS2[0], POS2[0], EI) + ET.influence(Lp, POS2[0], POS2[1], EI), s2=sum(appui_sol(POS2)[0]),
              flex=flex, s_etai=s_etai, s_vois=appui_sol(POS2)[0][1], sans=sans, coef=Q_MAX_VERIN, tassement=ek["tass"], tassement_apres=ek["tass_apres"],
              pression=DEUX["Nk"] / MASSIF ** 2 + p_massif, taux_dallage=dal_(DEUX["Nk"]), taux_dallage_acc=DEUX["accident"]["R"] / A["adm"]["Q_centre"], Q_centre=A["adm"]["Q_centre"],
              hea=dict(SEC, L=H_LIBRE), sections=SECTIONS, ecarts=ECARTS, passage=ECART - 2 * GARDE, garde=GARDE, choc=dict(W=W_CHARIOT, F=F_choc, M=M_choc),
              feu=dict(N=N_feu, duree=DUREE, lambda_p=LAMBDA_P, psi1=PSI1_STOCK), MRacc=MRacc)
# poutres voisines, îlot à cheval sur la poutre centrale : elles reçoivent le reste de chaque moitié d'îlot
pv = qs * lx / 2 * (lx / 4 / e)
voisin = combine([([], [(Q_PRESENT * e, 0, mi - ly / 2), (Q_PRESENT * (e - lx / 2 * lx / 4 / e) + pv, mi - ly / 2, mi + ly / 2),
                        (Q_PRESENT * e, mi + ly / 2, Lp)], PSI2_STOCK)], GG, GQ)
voisine = dict(MEd=max(diagramme(Lp, voisin)))
voisine["taux"] = voisine["MEd"] / MRp

# ---- Incertitudes : poutre, presse seule ---------------------------------------------------------------------------
def variante(d=0.0, fck_=fck, fyk=b["fyk"], g=1.0, Lx=Lp) -> float:
    be, ac = C.beton_ec2(fck_), C.acier_ec2(fyk)
    MR = C.flexion_te(b["As_poutre"], b["d_poutre"] + d, b["bw"], beff, b["h"], be, ac)["MRd"]
    a = Lx / 2 - M["entraxe_long"] / 2
    return (GG * gp * g * Lx ** 2 / 8 + GQ * M["Q"] * a) / MR


INC = [dict(nom="Nuance de l'acier", bas="500 MPa (retenu)", haut="400 MPa", t0=variante(), t1=variante(fyk=400.0)),
       dict(nom="Charges permanentes", bas="− 10 %", haut="+ 10 %", t0=variante(g=0.9), t1=variante(g=1.1)),
       dict(nom="Portée de la poutre", bas="7,10 m", haut="7,30 m", t0=variante(Lx=7.1), t1=variante(Lx=7.3)),
       dict(nom="Position des aciers", bas="1 cm plus bas", haut="1 cm plus haut", t0=variante(d=0.01), t1=variante(d=-0.01)),
       dict(nom="Béton", bas="fck = 30 MPa", haut="fck = 20 MPa", t0=variante(fck_=30.0), t1=variante(fck_=20.0))]
INC_D = dict(central=variante(), lignes=INC, cumul=variante(d=-0.01, fck_=20.0, g=1.1, Lx=7.3), cumul_400=variante(d=-0.01, fck_=20.0, g=1.1, Lx=7.3, fyk=400.0))

# flèche de la dalle sous la presse, si le béton (25 ans) flue peu : borne basse de la flèche de longue durée
Ea = Ecm / (1 + C.fluage_final(fck, h0d, RH, 25 * 365.0))
W_ANCIEN = service(0.0, diagramme(L, dict(unif=gd, ponct=[(md["P_file"] / GQ, md["a1"]), (md["P_file"] / GQ, md["a2"])])), Mcr_d, L, sd_i,
                   dict(section(b["As_dalle"], b["d_dalle"], 1.0, 1.0, b["h"], b["h"], ES / Ea), k1=sd_d["k1"], k2=sd_d["k2"]), b["As_dalle"], b["d_dalle"], b["h"], b["h"],
                   1.0, PHI_DALLE, fctm, Ecm, Ea)["w"]

# ---- Flexion, tranchant et flèche : les trois critères, dalle et poutre ------------------------------------------
# Flèche totale : charges quasi permanentes, limite L/250 (7.4.1 (4)). Flèche ajoutée : ce que descend le plancher à partir
# de l'état vide (charges permanentes seules), limite L/500 (7.4.1 (5)). Même module effectif pour les deux termes.
PHI_VIEUX = dict(poutre=C.fluage_final(fck, h0p, RH, 25 * 365.0), dalle=C.fluage_final(fck, h0d, RH, 25 * 365.0))


def courbures(quoi, diag_, phi) -> list:
    E_ = Ecm / (1 + phi)
    if quoi == "poutre":
        s_, Mc = section(b["As_poutre"], b["d_poutre"], beff, b["bw"], b["h"], b["hp"], ES / E_), Mcr_p
    else:
        s_, Mc = section(b["As_dalle"], b["d_dalle"], 1.0, 1.0, b["h"], b["h"], ES / E_), Mcr_d
    k1, k2 = (sp_d if quoi == "poutre" else sd_d)["k1"], (sp_d if quoi == "poutre" else sd_d)["k2"]      # retrait déjà pris : le même, quel que soit φ
    out = []
    for m in diag_:
        z = 1 - 0.5 * (Mc / m) ** 2 if m > Mc else 0.0
        out.append((z * m / s_["I2"] + (1 - z) * m / s_["I1"]) / (E_ * 1000) + z * k2 + (1 - z) * k1)
    return out


def deforme(portee, kap) -> list:
    """Flèche (mm) en chaque point : w(x) = ∫ κ(s) G(x, s) ds, par deux sommes cumulées."""
    dx = portee / N
    g_, d_ = [0.0], [0.0]
    for i in range(1, N + 1):
        g_.append(g_[-1] + kap[i] * i * dx * dx)
        d_.append(d_[-1] + kap[N - i] * i * dx * dx)
    return [((portee - i * dx) / portee * g_[i] + i * dx / portee * (d_[N - i] - kap[i] * (N - i) * dx * dx)) * 1000 for i in range(N + 1)]


def fleches(quoi, qp, ref=None) -> dict:
    """qp : moments quasi permanents ; ref : moments à vide (charges permanentes seules par défaut)."""
    port, g0, ph0 = (Lp, gp, phi_p) if quoi == "poutre" else (L, gd, phi_d)
    ref = ref or diagramme(port, dict(unif=g0))
    f = lambda d, ph_: deforme(port, courbures(quoi, d, ph_))
    w, w0 = f(qp, ph0), f(ref, ph0)
    aj = {k: [x - y for x, y in zip(f(qp, ph_), f(ref, ph_))] for k, ph_ in (("jeune", ph0), ("vieux", PHI_VIEUX[quoi]), ("inst", 0.0))}
    m = lambda v: v[N // 2]
    return dict(w=m(w), vide=m(w0), lim250=port * 4, taux=m(w) / (port * 4), ajout=m(aj["jeune"]), lim500=port * 2,
                taux500=m(aj["jeune"]) / (port * 2), ajout_vieux=m(aj["vieux"]), taux500_vieux=m(aj["vieux"]) / (port * 2),
                apres_calage=m(aj["vieux"]) - m(aj["inst"]), profil=aj["jeune"])


def v_dalle(rep) -> float:
    """Taux de tranchant, à l'appui (majorant), charges réparties sur une bande de 1 m."""
    c_ = dict(rep=[(GQ * p_, a1, a2) for p_, a1, a2 in rep])
    ga = sum(p_ * (a2 - a1) * (L - (a1 + a2) / 2) / L for p_, a1, a2 in c_["rep"])
    dr = sum(p_ * (a2 - a1) * ((a1 + a2) / 2) / L for p_, a1, a2 in c_["rep"])
    return (GG * gd * L / 2 + max(ga, dr)) / R["dalle"]["vt"]["VRdc"]


import investigations as INVE  # noqa: E402
P_f = md["P_file"] / GQ
qpd = lambda ponct=(), rep=(): diagramme(L, dict(unif=gd, ponct=list(ponct), rep=list(rep)))
qpp = lambda nom, q=0.0: diagramme(Lp, combine(cas_poutre(nom, q), 1, 1, True))
q1 = 1.0                                                  # consigne autour de la presse
F_D = dict(present=fleches("dalle", qpd(rep=[(PSI2_STOCK * Q_PRESENT, 0, L)])),
           presse=fleches("dalle", qpd([(P_f, md["a1"]), (P_f, md["a2"])])),
           ilot=fleches("dalle", qpd(rep=[(PSI2_STOCK * qs, (L - lx) / 2, (L + lx) / 2)])),
           un_niveau=fleches("dalle", qpd(rep=[(PSI2_STOCK * qs / 2, (L - lx) / 2, (L + lx) / 2)])),
           ilot_axe=fleches("dalle", qpd(rep=[(PSI2_STOCK * qs, 0, lx / 2 - dec), (PSI2_STOCK * Q_PRESENT, lx / 2 - dec, L)])))
F_P = dict(present=fleches("poutre", qpp("present", Q_PRESENT)), presse=fleches("poutre", qpp("presse")),
           presse_autour=fleches("poutre", qpp("presse", Q_PRESENT)), presse_1=fleches("poutre", qpp("presse", q1)),
           ilot_autour=fleches("poutre", qpp("ilot", Q_PRESENT)), ilot_axe=fleches("poutre", qpp("ilot_axe", Q_PRESENT)),
           renforce=fleches("poutre", eq["diag"], etai(R0, 1.0, ilot=False, q=0.0, gG=1.0)["diag"]))
PM = INVE.mezzanine(1.5 * e, mi, "long")
V_D = dict(present=v_dalle([(Q_PRESENT, 0, L)]), presse=PM["dalle_v"], ilot=v_dalle([(qs, (L - lx) / 2, (L + lx) / 2)]),
           ilot_axe=DALLE["ilot_axe"]["taux_V"])

# --- Solution P1 : la presse à cheval sur une poutre, contre les poteaux (meilleure position du programme investigations)
y1 = 1.0
bon = INVE.mezzanine(e, y1, "long")
pf = M["entraxe_court"] / 2 - dec
lgp = C.file_deux_pieds(GQ * M["Q"], M["entraxe_long"], M["platine"], b["h"], b["chape"], pf, L, "bem")
tl = lambda bs: max(diagramme(L, dict(unif=GG * gd, ponct=[(lgp["Q"] / bs[0], pf)], rep=[(GQ * q1, 0, L)]))) / MRd
rp = C.largeurs_files([(lgp["Q"], lgp["bm"], lgp["b"])], R["conc"]["transv"]["am"], R["conc"]["transv"]["MRt"], tl)
# chaque pied est à entraxe_court/2 de l'axe : la poutre reçoit la part 1 − x/e, les voisines le reste
part = 1 - M["entraxe_court"] / 2 / e
pieds = [(2 * M["Q"] * part, y1 - M["entraxe_long"] / 2), (2 * M["Q"] * part, y1 + M["entraxe_long"] / 2)]
cas1 = lambda q: [(pieds, [], PSI2_PRESSE), ([], [(q * e, 0, Lp)], PSI2_STOCK)]
u1, k1 = combine(cas1(q1), GG, GQ), combine(cas1(q1), 1, 1)
u0 = combine(cas1(0.0), GG, GQ)
assert abs(max(diagramme(Lp, u0)) / MRp - bon["poutre"]) < 0.005 and abs(appui(u0) / VRp - bon["poutre_v"]) < 0.005
f1 = fleches("poutre", diagramme(Lp, combine(cas1(q1), 1, 1, True)))
ix = lambda y: round(y / Lp * N)
P1 = dict(y=y1, dalle=dict(taux=max(tl(rp["bem"]), rp["trans"]), taux_V=bon["dalle_v"] + GQ * q1 * L / 2 / R["dalle"]["vt"]["VRdc"],
                           f=fleches("dalle", qpd([(lgp["Q"] / GQ / rp["bem"][0], pf)], [(PSI2_STOCK * q1, 0, L)]))),
          poutre=dict(taux=max(diagramme(Lp, u1)) / MRp, taux_V=appui(u1) / VRp, Rk=appui(k1), f=f1),
          pente=(f1["profil"][ix(y1 + 0.8)] - f1["profil"][ix(y1 - 0.8)]) / M["entraxe_long"])

# --- Solution P2 : châssis de deux profilés posés de poutre à poutre ; la dalle ne porte plus la presse
HEB = dict(profil("HE 160 B"), fy=235.0)   # ArcelorMittal
a_c = (e - M["entraxe_court"]) / 2
wc = lambda Q_: Q_ * a_c * (3 * e ** 2 - 4 * a_c ** 2) / 24 / (210e6 * HEB["Iy"]) * 1000
mc = GQ * M["Q"] * a_c + GG * HEB["masse"] * 9.81e-3 * e ** 2 / 8
g_ch = HEB["masse"] * 9.81e-3 * e / 2                      # poids d'un demi-profilé, à chaque bout (kN)
VEc = GQ * M["Q"] + GG * g_ch
P2 = dict(HEB, L=e, taux_V=VEc / (HEB["h"] * HEB["tw"] * HEB["fy"] * 1000 / math.sqrt(3)),   # aire d'âme h·tw (prudent)
          taux_poutre=poutre("presse", q1)["taux"] + GG * g_ch * (mi - M["entraxe_long"] / 2) / MRp, MEd=mc, taux=mc / (HEB["Wel"] * HEB["fy"] * 1000), w=wc(M["Q"]), lim500=e * 2, I_min=wc(M["Q"]) / (e * 2) * HEB["Iy"],
          dalle=dict(taux=max(diagramme(L, dict(unif=GG * gd + GQ * q1))) / MRd, taux_V=v_dalle([(q1, 0, L)]),
                     f=fleches("dalle", qpd(rep=[(PSI2_STOCK * q1, 0, L)]))))
CUMUL = dict(presse=F_D["presse"]["ajout"] + F_P["presse"]["ajout"], presse_1=F_D["presse"]["ajout"] + F_P["presse_1"]["ajout"],
             chassis=P2["w"] + F_P["presse_1"]["ajout"])
CRIT = dict(dalle={k: dict(taux=DALLE[k]["taux"], taux_V=V_D[k], f=F_D[k]) for k in DALLE}, un_niveau=F_D["un_niveau"], poutre=F_P, P1=P1, P2=P2, cumul=CUMUL)
# contrôles : flèche totale retrouvée par l'autre intégration ; déformée d'une charge uniforme élastique
for k in DALLE:
    assert abs(F_D[k]["w"] - DALLE[k]["els"]["w"]) < 0.01 * DALLE[k]["els"]["w"], k
for k, v_ in (("present", POUTRE["present"]["els"]), ("presse_autour", POUTRE["presse_autour"]["els"]), ("renforce", els_r)):
    assert abs(F_P[k]["w"] - v_["w"]) < 0.01 * v_["w"], k
_t = deforme(Lp, [m_ / EI for m_ in diagramme(Lp, dict(unif=10.0))])
assert abs(_t[N // 2] / (5 * 10 * Lp ** 4 / 384 / EI * 1000) - 1) < 0.002 and abs(_t[N // 4] / (57 * 10 * Lp ** 4 / 6144 / EI * 1000) - 1) < 0.002
for _f in [*F_D.values(), *F_P.values(), P1["dalle"]["f"], P1["poutre"]["f"], P2["dalle"]["f"]]:
    _f.pop("profil")

# ---- Contre-vérifications -----------------------------------------------------------------------------------------
# 1. réaction de l'étai sur appui rigide par éléments finis de poutre (poutre_sur_ressorts : la poutre renversée sur 3 appuis très raides)
cq = combine(cas_poutre("ilot_axe", Q_PRESENT), 0.0, GQ)
pas = 0.05
ch = []
for p, a1, a2 in cq["rep"]:
    k_ = max(1, round((a2 - a1) / pas))
    ch += [(round(a1 + (i + 0.5) * (a2 - a1) / k_, 6), p * (a2 - a1) / k_) for i in range(k_)]
ef = C.poutre_sur_ressorts(EI, Lp, [(0.0, 1e9), (POS2[0], 1e9), (POS2[1], 1e9), (Lp, 1e9)], ch)
k_sym = sum(appui_sol(POS2)[0])                          # par symétrie, les deux étais descendent ensemble
ef_s = C.poutre_sur_ressorts(EI, Lp, [(0.0, 1e9), (POS2[0], 1 / k_sym), (POS2[1], 1 / k_sym), (Lp, 1e9)], ch)
CONTRE = dict(R_ef=ef["reactions"][1], R=sans["Rq"], R_ef_sol=ef_s["reactions"][1], R_sol=sol["Rq"])
# 2. les taux de fil_rouge.py, retrouvés par un autre programme
for a_, b_ in ((POUTRE["presse"]["taux"], R["machine_poutre"]["taux"]), (POUTRE["ilot"]["taux"], R["stock_poutre"]["taux"]),
               (DALLE["presse"]["taux"], md["taux"]), (DALLE["ilot"]["taux"], R["stock_dalle"]["taux"])):
    assert abs(a_ - b_) < 1e-3, (a_, b_)
assert abs(CONTRE["R_ef"] / CONTRE["R"] - 1) < 0.01 and abs(CONTRE["R_ef_sol"] / CONTRE["R_sol"] - 1) < 0.01

pas_d = 12
qp_ = lambda nom: diagramme(Lp, combine(cas_poutre(nom, Q_PRESENT), 1, 1, True))
TROIS = {}                                                # moments, tranchants (ELU) et déformée (service, quasi permanente)
for k_, u_, s_ in (("present", diagramme(Lp, combine(cas_poutre("present", Q_PRESENT), GG, GQ)), qp_("present")),
                   ("projete", diagramme(Lp, combine(cas_poutre("ilot_axe", Q_PRESENT), GG, GQ)), qp_("ilot_axe")),
                   ("renforce", ret["diag"], eq["diag"])):
    TROIS[k_] = dict(M=u_[::4], V=[(u_[i + 1] - u_[i]) * N / Lp for i in range(0, N, 4)], w=deforme(Lp, courbures("poutre", s_, phi_p))[::4])
diag = dict(x=[Lp * i / N for i in range(0, N + 1, pas_d)],
            present=diagramme(Lp, combine(cas_poutre("present", Q_PRESENT), GG, GQ))[::pas_d],
            projete=diagramme(Lp, combine(cas_poutre("ilot_axe", Q_PRESENT), GG, GQ))[::pas_d],
            naif=etai()["diag"][::pas_d], renforce=ret["diag"][::pas_d], vide=vide["diag"][::pas_d], un=etai(UN["R0"] / Q_MAX_VERIN, 1.0, pos=POS1)["diag"][::pas_d], MRd=MRp, VRd=VRp, trois=TROIS)
x1_ = POS2[0]
fen = [dict(R0=r, bas=etai(r / Q_MAX_VERIN, 1.0)["taux"], mou=etai(r / Q_MAX_VERIN, 0.5)["taux"], Mvide=gp * x1_ * (Lp - x1_) / 2 - Q_MAX_VERIN * r * x1_) for r in range(0, 91, 5)]


def main():
    res = dict(q_present=Q_PRESENT, psi2=PSI2_STOCK, Es=ES, Ecm=Ecm, fctm=fctm,
               poutre=dict(POUTRE, h0=h0p, phi=phi_p, retrait=EPS_P, Eceff=Eef_p, inst=sp_i, diff=sp_d, Mcr=Mcr_p, MRd=MRp, VRd=VRp),
               dalle=dict(DALLE, h0=h0d, phi=phi_d, retrait=EPS_D, Eceff=Eef_d, inst=sd_i, diff=sd_d, Mcr=Mcr_d, MRd=MRd),
               phi_ancien=C.fluage_final(fck, h0p, RH, 25 * 365.0),
               q_autour=q_limite("presse"), presse_1=poutre("presse", 1.0), w_ancien=W_ANCIEN, etai=etai_d, voisine=voisine, criteres=CRIT,
               R_adm=(GG * gp + GQ * R["q_adm"] * e) * Lp / 2, Rk_adm=(gp + R["q_adm"] * e) * Lp / 2,
               incertitudes=INC_D, contre=CONTRE, diag=diag, fenetre=fen, Rk_g=gp * Lp / 2)

    def propre(o):
        if isinstance(o, dict):
            return {str(k): propre(v) for k, v in o.items()}
        if isinstance(o, (list, tuple)):
            return [propre(v) for v in o]
        return round(o, 9) if isinstance(o, float) else o
    SORTIE.write_text(json.dumps(propre(res), ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"Mezzanine : présent {POUTRE['present']['taux']:.2f} ; écrit {SORTIE.name}")


if __name__ == "__main__":
    main()
