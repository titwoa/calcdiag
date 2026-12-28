"""calculs.py — moteur de contre-calcul des planchers du guide (une seule source des chiffres).

Trois familles de planchers :
  1. dallage sur terre-plein, NF P 11-213-1 (DTU 13.3, mars 2005 + A1 mai 2007), annexe C ;
  2. dalle en béton armé portée par des poutres en té, NF EN 1992-1-1 (Eurocode 2) et NF EN 1990 ;
  3. plancher poutrelles - hourdis - dalle de compression, mêmes règles (poutrelle en té).

Unités internes : kN, m, kPa (= kN/m²) ; les modules et contraintes sont donnés en MPa et convertis (× 1000).
Chaque fonction rend un dictionnaire : les grandeurs intermédiaires y sont toutes, pour que le guide montre le
calcul pas à pas et que les classeurs Excel (deuxième temps) puissent être contrôlés valeur par valeur.
"""
from __future__ import annotations

import math
from bisect import bisect_left

import numpy as np

# --------------------------------------------------------------------------------------------------------------
# Matériaux
# --------------------------------------------------------------------------------------------------------------
GAMMA_C = 1.5      # NF EN 1992-1-1, 2.4.2.4, tableau 2.1N (situation durable)
GAMMA_S = 1.15     # idem
ALPHA_CC = 1.0     # NF EN 1992-1-1, 3.1.6 (1)P : valeur de l'annexe nationale française
GAMMA_G = 1.35     # NF EN 1990, annexe A1, tableau A1.2(B), expression (6.10)
GAMMA_Q = 1.5      # idem
GAMMA_M0 = 1.0     # NF EN 1993-1-1, 6.1 (valeur recommandée, reprise par l'annexe nationale)
POIDS_BETON = 25.0  # kN/m³, NF EN 1991-1-1, annexe A, tableau A.1 (béton armé)


def beton_ec2(fck: float) -> dict:
    """Caractéristiques du béton, NF EN 1992-1-1, tableau 3.1 et 3.1.6 (fck en MPa)."""
    fcd = ALPHA_CC * fck / GAMMA_C
    fctm = 0.30 * fck ** (2 / 3)
    return dict(fck=fck, fcd=fcd, fctm=fctm, fcm=fck + 8, nu1=0.6 * (1 - fck / 250))


def acier_ec2(fyk: float) -> dict:
    return dict(fyk=fyk, fyd=fyk / GAMMA_S)


# --------------------------------------------------------------------------------------------------------------
# 1. Dallage sur terre-plein — DTU 13.3 (2005), annexe C
# --------------------------------------------------------------------------------------------------------------
# Tableau C.1, première colonne (x = 0) : coefficient d'influence I(0, z) du tassement à la verticale du centre
# d'une aire circulaire uniformément chargée de diamètre Deq, z exprimé en Deq (Boussinesq, νs = 0,35).
TABLE_C1_Z = [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0,
              4.0, 6.0, 8.0, 10.0, 25.0, 50.0, 100.0, 200.0, 400.0, 800.0, 1600.0]
TABLE_C1_I0 = [1.0, .9435, .8705, .7903, .7116, .6395, .5760, .5211, .4739, .4334, .3985, .3420, .2987,
               .2647, .2373, .2150, .1098, .0735, .0552, .0442, .0177, .0088, .0044, .0022, .0011, .0006, .0003]
NU_SOL = 0.35

# Tableau de C.4.1.4 : moments tangentiel et radial à la distance x (en Deq) d'une charge Q, rapportés à Q/8
TABLE_M_X = [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0, 1.1, 1.2, 1.3]
TABLE_MT = [1.0, 0.71, 0.21, -0.07, -0.16, -0.19, -0.19, -0.17, -0.14, -0.10, -0.06, -0.03, -0.01, 0.0]
TABLE_MR = [1.0, 0.88, 0.63, 0.43, 0.30, 0.21, 0.14, 0.10, 0.07, 0.05, 0.03, 0.02, 0.01, 0.0]

# Coefficient ω de transmission d'une charge d'angle aux angles adjacents (C.3.2.2.3, figure) ; 0 si non conjugué
OMEGA_ANGLE = {"3 angles": 0.5, "2 angles": 0.3, "1 angle": 0.15, "aucun": 0.0}


def interp(x: float, xs: list, ys: list) -> float:
    """Interpolation linéaire dans un tableau ; au-delà des bornes, valeur de la borne."""
    if x <= xs[0]:
        return ys[0]
    if x >= xs[-1]:
        return ys[-1]
    i = bisect_left(xs, x)
    x0, x1, y0, y1 = xs[i - 1], xs[i], ys[i - 1], ys[i]
    return y0 + (y1 - y0) * (x - x0) / (x1 - x0)


def I0(z_sur_D: float) -> float:
    return interp(z_sur_D, TABLE_C1_Z, TABLE_C1_I0)


def module_ecm(fck: float) -> float:
    """Module sécant instantané, NF EN 1992-1-1, tableau 3.1 : Ecm = 22 (fcm/10)^0,3 GPa, fcm = fck + 8 (MPa).
    Rend des MPa. (Contrôle : C35/45 donne 34 077 MPa, valeur du guide Sétra 2008.)"""
    return 22000 * ((fck + 8) / 10) ** 0.3


def fluage_final(fck: float, h0_mm: float, RH: float, t0: float) -> float:
    """Coefficient de fluage final φ(∞, t0), NF EN 1992-1-1, annexe B, forme de base pour fcm ≤ 35 MPa
    (reprise par le guide Sétra 2008, annexe VI) :
        φ = [1 + (1 − RH/100) / (0,1 h0^1/3)] × 16,8 / √fcm × 1 / (0,1 + t0^0,20)
    h0 = 2 Ac / u en mm, RH en %, t0 âge du béton au chargement en jours."""
    fcm = fck + 8
    if fcm > 35:
        raise ValueError("fcm > 35 MPa : l'annexe B ajoute les coefficients α1, α2, non programmés ici")
    phi_rh = 1 + (1 - RH / 100) / (0.1 * h0_mm ** (1 / 3))
    return phi_rh * 16.8 / fcm ** 0.5 / (0.1 + t0 ** 0.20)


def retrait_final(fck: float, h0_mm: float, RH: float) -> float:
    """Retrait final du béton ε_cs = kh ε_cd,0 + ε_ca, NF EN 1992-1-1, 3.1.4 (tableau 3.3, expressions 3.12) et annexe B.2,
    ciment de classe N (α_ds1 = 4, α_ds2 = 0,12)"""
    kh = float(np.interp(h0_mm, [100, 200, 300, 500], [1.0, 0.85, 0.75, 0.70]))
    cd0 = 0.85 * (220 + 110 * 4) * math.exp(-0.12 * (fck + 8) / 10) * 1.55 * (1 - (RH / 100) ** 3)
    return (kh * cd0 + 2.5 * max(0.0, fck - 10)) * 1e-6


def retrait_a_venir(fck: float, h0_mm: float, RH: float, age_j: float) -> float:
    """Part de ε_cs qui reste à prendre à l'âge donné : NF EN 1992-1-1, 3.1.4 (6), β_ds (3.10) et β_as (3.13)"""
    beta_ds = age_j / (age_j + 0.04 * math.sqrt(h0_mm ** 3))
    beta_as = 1 - math.exp(-0.2 * math.sqrt(age_j))
    endogene = 2.5 * max(0.0, fck - 10) * 1e-6
    sechage = retrait_final(fck, h0_mm, RH) - endogene
    return sechage * (1 - beta_ds) + endogene * (1 - beta_as)


def fleche_retrait_dalle(L: float, chi: float, H: float, hf: float, I: float, eps: float) -> float:
    """Flèche (mm) d'une nervure quand sa dalle de compression se raccourcit de eps et que la poutrelle ne le fait pas.
    Équilibre écrit sur deux couches, dalle et âme, solidaires et de même module : e0 + c z partout, N = 0 et M = 0.
    Largeur de l'âme : celle qui rend à la section en T l'inertie I du fabricant."""
    def aires(b):
        return (chi * hf, hf / 2, chi * hf ** 3 / 12), (b * (H - hf), (H + hf) / 2, b * (H - hf) ** 3 / 12)

    def inertie(b):
        couches = aires(b)
        S = sum(a for a, _, _ in couches)
        zg = sum(a * z for a, z, _ in couches) / S
        return sum(i + a * (z - zg) ** 2 for a, z, i in couches)
    essais = np.linspace(0.0, chi, 20001)
    b = float(np.interp(I, [inertie(x) for x in essais], essais))
    couches = aires(b)
    A = sum(a for a, _, _ in couches)
    S1 = sum(a * z for a, z, _ in couches)
    S2 = sum(i + a * z * z for a, z, i in couches)
    a1, z1, _ = couches[0]
    _, c = np.linalg.solve([[A, S1], [S1, S2]], [-a1 * eps, -a1 * z1 * eps])
    return c * L ** 2 / 8 * 1000


def beton_dallage(fck: float, H: float, RH: float = 50.0, t0: float = 28.0) -> dict:
    """Modules du béton du dallage selon l'Eurocode 2 (le DTU 13.3 de 2005 renvoie aux « Règles en vigueur ») :
    Ecm (tableau 3.1) et module effectif Ec,eff = Ecm / (1 + φ(∞, t0)) (7.4.3(5), expression 7.20), noté Ebv comme
    dans le DTU. Dallage sur terre-plein : seule la face supérieure sèche, u = 1 m par mètre de largeur, h0 = 2 H.
    Contrainte limite de traction par flexion du dallage non armé, DTU 13.3, 6.1.5 : σ_ELS ≤ 0,21 fc28^2/3."""
    h0 = 2 * H * 1000
    phi = fluage_final(fck, h0, RH, t0)
    Ecm = module_ecm(fck)
    return dict(fc28=fck, fck=fck, fcm=fck + 8, Ebi=Ecm, Ecm=Ecm, phi=phi, h0=h0, RH=RH, t0=t0,
                Ebv=Ecm / (1 + phi), sigma_lim=0.21 * fck ** (2 / 3))


def couches_depuis_panda(couches: list, alpha: dict) -> list:
    """Module de chaque couche : Es = α · qd, α calé sur l'essai de référence de la couche (voir le guide).
    couches : [{nom, ep (m) ou None pour la dernière, qd (MPa) ou Es (MPa)}]."""
    sortie = []
    for c in couches:
        c = dict(c)
        if "Es" not in c:
            c["alpha"] = alpha[c["nom"]]
            c["Es"] = c["alpha"] * c["qd"]
        sortie.append(c)
    return sortie


def deq_multicouche(Eb: float, H: float, couches: list, Deq0: float | None = None, tol: float = 1e-6) -> dict:
    """C.3.1.1.2 : couple (Deq, KDeq) d'un support multicouche, par itération entre
        1/KDeq = Σ [I(0,hi) − I(0,bi)] (1 − νs²) Deq / Esi      [2]
        Deq = 1,72 (Eb H³ / KDeq)^1/4                            [3]
    Eb en MPa, H en m, couches = [{ep (m) ou None, Es (MPa)}] de haut en bas sous le dallage.
    Rend aussi l'historique des itérations (affiché dans le guide)."""
    Eb_k = Eb * 1000
    Deq = Deq0 if Deq0 else 15 * H     # valeur de départ suggérée par le DTU
    iterations = []
    for _ in range(200):
        somme = 0.0
        z = 0.0
        detail = []
        for c in couches:
            haut = z / Deq
            bas = math.inf if c["ep"] is None else (z + c["ep"]) / Deq
            Ih, Ib = I0(haut), (0.0 if bas == math.inf else I0(bas))
            terme = (Ih - Ib) * (1 - NU_SOL ** 2) * Deq / (c["Es"] * 1000)
            detail.append(dict(nom=c.get("nom", ""), h=haut, b=bas, Ih=Ih, Ib=Ib, terme=terme))
            somme += terme
            if c["ep"] is not None:
                z += c["ep"]
        K = 1 / somme                   # kN/m³
        Deq_n = 1.72 * (Eb_k * H ** 3 / K) ** 0.25
        iterations.append(dict(Deq=Deq, K=K, Deq_suivant=Deq_n, detail=detail))
        if abs(Deq_n - Deq) < tol:
            Deq = Deq_n
            break
        Deq = Deq_n
    return dict(Deq=Deq, KDeq=K, iterations=iterations, detail=iterations[-1]["detail"])


def deq_homogene(Eb: float, H: float, Es: float) -> dict:
    """C.3.1.1.1 : support homogène (νs = 0,35)."""
    return dict(Deq=1.97 * H * (Eb / Es) ** (1 / 3), KDeq=0.58 * (Es * 1000 / H) * (Es / Eb) ** (1 / 3))


def tassement_centre(Q: float, Deq: float, K: float) -> float:
    """C.3.1.1 [1] : w = 4 Q / (π Deq² KDeq) (m)."""
    return 4 * Q / (math.pi * Deq ** 2 * K)


def retrait_et_soulevement(H: float, Ebv: float, Deqv: float, gradient: float = 20.0, eps_r: float = 4e-4,
                           source_chaude_dessous: bool = False) -> dict:
    """C.3.2.1.5, C.3.2.1.6, C.3.2.2.1, C.3.2.3.1 et C.3.2.3.4 : soulèvements de bord et d'angle dus au retrait
    différentiel et au gradient thermique, et charges Qs qui les annulent.
    Ebv en MPa ; γ béton 25 kN/m³ ; gradient C en °C/m (20 sous abri)."""
    g = POIDS_BETON
    E = Ebv * 1000
    dt = gradient * H
    signe = 1 if source_chaude_dessous else -1
    eps2 = eps_r + signe * 1.1 * dt * 1e-5        # ε''r = ε'r ± 1,1 Δt 10⁻⁵ (pas de chape : ε'r = εr)
    Lsb = math.sqrt(0.0375 * eps2 * E * H / g)
    Esq = 7.645 * E * (H / Deqv) ** 3             # kPa
    U = 2.26 * Lsb / Deqv
    wsb = 0.0675 * eps2 ** 2 * E / g - (1.975 * g * H * Lsb / Esq) * (2 + 3 * U + 2 * U ** 2)
    Qls = 0.017 * eps2 ** 2 * E * Esq / g          # kN/m
    return dict(dt=dt, eps_r=eps_r, eps2=eps2, Lsb=Lsb, Lsa=Lsb, Esq=Esq / 1000, U=U, wsb=wsb, wsa=2 * wsb,
                Qls=Qls, Qs_bord=Qls * (2 * Lsb + 6 * H), Qs_angle=Qls * 2 * Lsb)


def delta_i(d: float, Deq: float) -> float:
    """C.4.2.3 : δi = 1 − 1,64 (di/Deq)^1/2 ; borné à [0 ; 1] (texte source ambigu, voir le guide)."""
    return min(1.0, max(0.0, 1 - 1.64 * math.sqrt(d / Deq)))


def angle(charges: list, H: float, Deq: float, s: dict, omega: float, sigma_lim: float) -> dict:
    """C.3.2.2.2/3 et C.4.2.3 : charges dans le secteur d'angle de rayon Lsa.
    charges : [(Q kN, d m)] ; d mesuré depuis le sommet de l'angle (di = √(xi² + yi²))."""
    Lsa, Qs = s["Lsa"], s["Qs_angle"]
    dans = [(Q, d) for Q, d in charges if d < Lsa]
    Qe = (1 - omega) * sum(Q * (1 - d / Lsa) for Q, d in dans)
    r = dict(Lsa=Lsa, Qs=Qs, omega=omega, Qe=Qe, charges=[dict(Q=Q, d=d) for Q, d in dans])
    if Qe <= Qs:
        M = Qe / 2
        r.update(cas="soulevé", M=M, sigma=6 * M / H ** 2 / 1000)
    else:
        Ms = Qs / 2
        termes = []
        for Q, d in dans:
            Qc = Q * (1 - omega) * (1 - Qs / Qe)
            di = delta_i(d, Deq)
            termes.append(dict(Q=Q, d=d, Qc=Qc, delta=di, M=Qc / 2 * di))
        Mc = sum(t["M"] for t in termes)
        r.update(cas="appui", Ms=Ms, Mc=Mc, M=Ms + Mc, termes=termes, sigma=6 * (Ms + Mc) / H ** 2 / 1000)
    r["taux"] = r["sigma"] / sigma_lim
    return r


def bord(charges: list, H: float, s: dict, omega: float, sigma_lim: float, L: float = 0.0) -> dict:
    """C.3.2.3.2/3 et C.4.2.4 : charges dans la bande de bord de largeur Lsb.
    charges : [(Q kN, d m)], d = distance au joint ; L = distance entre charges extrêmes prises en compte."""
    Lsb, Qs = s["Lsb"], s["Qs_bord"]
    dans = [(Q, d) for Q, d in charges if d < Lsb]
    Qe = (1 - omega) * 6 * H / (L + 6 * H) * sum(Q * (1 - d / Lsb) for Q, d in dans)
    f = Lsb / (3 * H + Lsb)
    r = dict(Lsb=Lsb, Qs=Qs, omega=omega, Qe=Qe, L=L, f=f)
    if Qe <= Qs:
        M = Qe / 2 * f
        r.update(cas="soulevé", M=M)
    else:
        Ms = Qs / 2 * f
        Mp = 0.20 * (Qe - Qs)
        r.update(cas="appui", Ms=Ms, Mp=Mp, M=Ms + Mp)
    r["sigma"] = 6 * r["M"] / H ** 2 / 1000
    r["M_orth"] = 0.32 * Qe
    r["sigma_orth"] = 1.92 * Qe / H ** 2 / 1000
    r["sigma_max"] = max(r["sigma"], r["sigma_orth"])
    r["taux"] = r["sigma_max"] / sigma_lim
    return r


def bord_enveloppe(charges: list, H: float, s: dict, omega: float, sigma_lim: float) -> dict:
    """C.3.2.3.2 : « Le maximum de Qe est obtenu par essais successifs correspondant à diverses valeurs de L, notamment L = 0 au
    droit d'une charge. » charges : [(Q kN, d m, x m le long du joint)]. On essaie tous les groupes de charges voisines et on garde
    le plus sévère ; prendre d'office toutes les charges peut donner moins que l'une d'elles seule."""
    c = sorted(charges, key=lambda t: t[2])
    essais = []
    for i in range(len(c)):
        for j in range(i, len(c)):
            r = bord([(Q, d) for Q, d, _ in c[i:j + 1]], H, s, omega, sigma_lim, L=c[j][2] - c[i][2])
            essais.append(dict(r, n=j - i + 1))
    r = max(essais, key=lambda e: e["Qe"])
    return dict(r, essais=[dict(n=e["n"], L=e["L"], Qe=e["Qe"], taux=e["taux"]) for e in essais])


def centre_multiple(points: list, P: tuple, H: float, Deq: float, sigma_lim: float, pas_deg: float = 1.0) -> dict:
    """C.4.1.4 et C.4.1.5 : contraintes au point P sous plusieurs charges concentrées en partie courante.
    points : [(Q kN, x m, y m)]. Pour chaque charge, Mt et Mr (tableau, en Q/8) donnent σr = 6 Mt/H² et
    σt = 6 Mr/H² ; on compose selon une droite Dp d'inclinaison variable et on garde le maximum."""
    contributions = []
    for Q, x, y in points:
        dx, dy = P[0] - x, P[1] - y
        dist = math.hypot(dx, dy)
        xr = dist / Deq
        Mt = interp(xr, TABLE_M_X, TABLE_MT) * Q / 8
        Mr = interp(xr, TABLE_M_X, TABLE_MR) * Q / 8
        direction = math.atan2(dy, dx) if dist > 0 else 0.0
        contributions.append(dict(Q=Q, dist=dist, x_sur_Deq=xr, Mt=Mt, Mr=Mr, sr=6 * Mt / H ** 2 / 1000,
                                  st=6 * Mr / H ** 2 / 1000, direction=direction))
    meilleur = (-1e9, 0.0)
    for k in range(int(180 / pas_deg)):
        a = math.radians(k * pas_deg)
        for c in contributions:
            psi = a - c["direction"]
            c["_srp"] = c["sr"] * math.cos(psi) ** 2 + c["st"] * math.sin(psi) ** 2
        s = sum(c["_srp"] for c in contributions)
        if s > meilleur[0]:
            meilleur = (s, math.degrees(a))
    for c in contributions:
        c.pop("_srp", None)
    sigma = meilleur[0]
    return dict(contributions=contributions, sigma=sigma, angle=meilleur[1], taux=sigma / sigma_lim)


def distances_interdites(Q: float, H: float, Deq: float, s: dict, sigma_lim: float) -> dict:
    """Pour une charge isolée Q (kN), distance en deçà de laquelle le taux de travail dépasse 1 :
       - au sommet d'un angle, pour chaque ω (rayon du quart de disque interdit, au plus Lsa) ;
       - à un bord, conjugué (ω = 0,5) ou non (ω = 0) (largeur de la bande interdite, au plus Lsb).
    Le taux décroît avec la distance (C.3.2.2.2 et C.3.2.3.2) : recherche par dichotomie.
    taux_centre : taux en partie courante (Q/8) ; s'il dépasse 1, tout le dallage est interdit."""
    def limite(f, dmax):
        if f(0.0) <= 1:
            return 0.0
        if f(dmax * (1 - 1e-9)) > 1:
            return dmax
        lo, hi = 0.0, dmax
        for _ in range(60):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if f(m) > 1 else (lo, m)
        return lo

    taux_centre = Q / 8 * 6 / H ** 2 / 1000 / sigma_lim
    angles = {nom: limite(lambda d: angle([(Q, d)], H, Deq, s, om, sigma_lim)["taux"], s["Lsa"])
              for nom, om in OMEGA_ANGLE.items()}
    bords = {nom: limite(lambda d: bord([(Q, d)], H, s, om, sigma_lim)["taux"], s["Lsb"])
             for nom, om in {"conjugué": 0.5, "non conjugué": 0.0}.items()}
    return dict(Q=Q, taux_centre=taux_centre, angles=angles, bords=bords)


def angle_conjugue(conj_v: bool, conj_h: bool) -> str:
    """Clé de OMEGA_ANGLE pour un angle de panneau au croisement d'un joint vertical et d'un joint horizontal.
    conj_x : le joint transmet les charges au panneau voisin (joint conjugué ; False pour un joint non conjugué
    ou pour le bord du dallage, joint d'isolement). Angles adjacents conjugués : le panneau au-delà de chaque
    joint conjugué, plus le panneau en diagonale si les deux le sont (croisement courant : 3 angles)."""
    n = int(conj_v) + int(conj_h) + int(conj_v and conj_h)
    return {3: "3 angles", 2: "2 angles", 1: "1 angle", 0: "aucun"}[n]


def calepinage_dtu(X: float, Y: float, lmax: float = 6.0, rapport_max: float = 1.5) -> dict:
    """DTU 13.3, 5.6.6 : nombre de panneaux en X et en Y pour que le plus grand côté soit au plus lmax
    (6 m sous abri, 5 m aux intempéries) et que le rapport des côtés reste entre 1 et 1,5 (panneaux égaux)."""
    meilleur = None
    for nx in range(math.ceil(X / lmax), math.ceil(X / lmax) + 6):
        for ny in range(math.ceil(Y / lmax), math.ceil(Y / lmax) + 6):
            a, b = X / nx, Y / ny
            r = max(a, b) / min(a, b)
            if r <= rapport_max and (meilleur is None or nx * ny < meilleur[0] * meilleur[1]):
                meilleur = (nx, ny)
    nx, ny = meilleur
    a, b = X / nx, Y / ny
    return dict(X=X, Y=Y, lmax=lmax, nx=nx, ny=ny, px=a, py=b, rapport=max(a, b) / min(a, b))


def dallage_charges_admissibles(H: float, Deq: float, s: dict, sigma_lim: float, d_ref: float) -> dict:
    """Charges admissibles d'un dallage non armé (ELS, σ ≤ σlim) :
       - uniforme sur une bande (C.4.1.6) : M = 0,035 q Deq² ;
       - charge isolée en partie courante (C.4.1.4) : M = Q/8 ;
       - charge isolée à d_ref d'un bord ou du sommet d'un angle, selon la conjugaison (ω).
    Les charges de bord et d'angle sont cherchées par dichotomie (deux régimes : soulevé / en appui)."""
    q_adm = sigma_lim * 1000 * H ** 2 / (6 * 0.035 * Deq ** 2)
    Q_centre = sigma_lim * 1000 * H ** 2 * 8 / 6

    def cherche(f):
        lo, hi = 0.0, 1000.0
        for _ in range(80):
            mid = (lo + hi) / 2
            if f(mid) > 1:
                hi = mid
            else:
                lo = mid
        return lo

    d_angle = d_ref * math.sqrt(2)
    res = dict(q_adm=q_adm, Q_centre=Q_centre, d_ref=d_ref, d_angle=d_angle, angles={}, bords={})
    for nom, om in OMEGA_ANGLE.items():
        res["angles"][nom] = cherche(lambda Q: angle([(Q, d_angle)], H, Deq, s, om, sigma_lim)["taux"])
    for nom, om in {"conjugué": 0.5, "non conjugué": 0.0}.items():
        res["bords"][nom] = cherche(lambda Q: bord([(Q, d_ref)], H, s, om, sigma_lim)["taux"])
    return res


# --------------------------------------------------------------------------------------------------------------
# 2 et 3. Éléments en béton armé — NF EN 1992-1-1
# --------------------------------------------------------------------------------------------------------------
def flexion_te(As: float, d: float, b: float, beff: float, hf: float, beton: dict, acier: dict) -> dict:
    """Moment résistant d'une section en té (ou rectangulaire si beff = b), diagramme rectangulaire simplifié
    (3.1.7 (3), λ = 0,8, η = 1), armatures tendues seules ; contrainte de l'acier compatible avec les déformations (6.1), au plus fyd (3.2.7).
    As en m², longueurs en m ; MRd en kN·m."""
    fcd, fyd, Es = beton["fcd"] * 1000, acier["fyd"] * 1000, 200e6

    def beton_comprime(x: float) -> tuple[float, float]:           # effort (kN) et moment autour des aciers (kN·m)
        y = 0.8 * x
        table = min(y, hf) if beff != b else y
        ame = max(0.0, y - hf) if beff != b else 0.0
        return (beff * table + b * ame) * fcd, (beff * table * (d - table / 2) + b * ame * (d - hf - ame / 2)) * fcd

    def acier_tendu(x: float) -> float:
        return As * min(fyd, 0.0035 * (d - x) / x * Es)

    bas, haut = 1e-9, d                                            # équilibre cherché par dichotomie : vaut aussi si l'acier ne plastifie pas
    for _ in range(100):
        x = (bas + haut) / 2
        bas, haut = (x, haut) if beton_comprime(x)[0] < acier_tendu(x) else (bas, x)
    F, MRd = beton_comprime(x)
    cas = "section rectangulaire" if beff == b else "axe neutre dans la table" if 0.8 * x <= hf else "axe neutre dans l'âme"
    return dict(As=As, F=F, x=x, z=MRd / F, MRd=MRd, cas=cas, x_sur_d=x / d, plastifie=0.0035 * (d - x) / x >= fyd / Es)


def k_ec2(d: float) -> float:
    return min(2.0, 1 + math.sqrt(0.2 / d))


def vmin_ec2(k: float, fck: float) -> float:
    """6.2.2 (1), expression (6.3N) : valeur recommandée vmin = 0,035 k^3/2 fck^1/2 (MPa).
    L'annexe nationale française en donne d'autres (dalles, poutres) : à vérifier sur le texte en vigueur."""
    return 0.035 * k ** 1.5 * fck ** 0.5


def effort_tranchant_sans_armatures(As: float, bw: float, d: float, fck: float) -> dict:
    """6.2.2 (1), expression (6.2a/b) : VRd,c (kN) ; CRd,c = 0,18/γc ; ρl ≤ 0,02."""
    k = k_ec2(d)
    rho = min(0.02, As / (bw * d))
    v = 0.18 / GAMMA_C * k * (100 * rho * fck) ** (1 / 3)
    vmin = vmin_ec2(k, fck)
    return dict(k=k, rho=rho, vRdc=v, vmin=vmin, VRdc=max(v, vmin) * 1000 * bw * d)


def effort_tranchant_cadres(Asw: float, s: float, bw: float, d: float, beton: dict, acier: dict,
                            cot: float = 2.5) -> dict:
    """6.2.3 : VRd,s = Asw/s · z · fywd · cotθ (6.8) ; VRd,max = αcw bw z ν1 fcd / (cotθ + tanθ) (6.9),
    z = 0,9 d, αcw = 1 (pas de précontrainte), 1 ≤ cotθ ≤ 2,5 (6.7N)."""
    z = 0.9 * d
    VRds = Asw / s * z * acier["fyd"] * 1000 * cot
    VRdmax = bw * z * beton["nu1"] * beton["fcd"] * 1000 / (cot + 1 / cot)
    return dict(z=z, cot=cot, VRds=VRds, VRdmax=VRdmax, VRd=min(VRds, VRdmax))


def largeur_participante(bw: float, b1: float, b2: float, l0: float) -> dict:
    """5.3.2.1 (3), expressions (5.7), (5.7a), (5.7b) : beff = Σ beff,i + bw ≤ b."""
    parts = []
    for bi in (b1, b2):
        brut = 0.2 * bi + 0.1 * l0
        parts.append(dict(bi=bi, brut=brut, beff_i=min(brut, 0.2 * l0, bi)))
    return dict(parts=parts, beff=bw + sum(p["beff_i"] for p in parts), l0=l0)


def poinconnement(Q_d: float, c1: float, c2: float, d: float, rho_x: float, rho_y: float, fck: float,
                  beta: float = 1.0) -> dict:
    """6.4 : contour de contrôle de référence u1 à 2d (6.4.2), vEd = β VEd / (u1 d) (6.38),
    vRd,c = CRd,c k (100 ρl fck)^1/3 ≥ vmin (6.47), ρl = √(ρlx ρly) ≤ 0,02."""
    u1 = 2 * (c1 + c2) + 2 * math.pi * 2 * d
    vEd = beta * Q_d / (u1 * d) / 1000
    k = k_ec2(d)
    rho = min(0.02, math.sqrt(rho_x * rho_y))
    v = 0.18 / GAMMA_C * k * (100 * rho * fck) ** (1 / 3)
    vmin = vmin_ec2(k, fck)
    vRd = max(v, vmin)
    return dict(u1=u1, vEd=vEd, k=k, rho=rho, vRdc_calc=v, vmin=vmin, vRdc=vRd, taux=vEd / vRd)


def largeur_charge_concentree(bp: float, hc: float, hf: float, Lp: float, L: float, b_max: float) -> dict:
    """Largeur de dalle mobilisée par une charge concentrée, par analogie avec NF EN 1994-1-1, 9.4.3 (dalles
    mixtes, expressions 9.1, 9.2 et 9.4) : bm = bp + 2 (hc + hf), hc béton, hf revêtement ; flexion, travée isostatique : bem = bm + 2 Lp (1 − Lp/L) ≤ b ;
    effort tranchant : bev = bm + Lp (1 − Lp/L) ≤ b."""
    bm = bp + 2 * (hc + hf)
    bem = min(b_max, bm + 2 * Lp * (1 - Lp / L))
    bev = min(b_max, bm + Lp * (1 - Lp / L))
    return dict(bm=bm, bem=bem, bev=bev)


def reduction_pres_appui(Lp: float, ai: float, platine: float, d: float) -> float:
    """Charge posée sur la dalle près de l'appui : part comptée à l'effort tranchant, β = av / 2d, entre 0,25 et 1 (6.2.2 (6)).
    av : du nu de l'appui au bord de la platine, au moins 0,5 d ; Lp : de l'appui de calcul au centre du pied, le nu étant à ai."""
    return min(1.0, max(Lp - ai - platine / 2, 0.5 * d) / (2 * d))


def file_deux_pieds(Q: float, c: float, platine: float, hc: float, hf: float, Lp: float, L: float, quoi: str) -> dict:
    """File de deux pieds Q, distants de c en travers de la portée ; quoi = « bem » (flexion) ou « bev » (effort tranchant).
    Si la largeur mobilisée w d'un pied seul atteint c, les deux zones se rejoignent : une seule charge 2 Q de largeur c + platine.
    Sinon chaque pied est vérifié seul : Q / w dépasse alors 2 Q / (w + c). Les deux expressions sont égales quand w = c."""
    seul = largeur_charge_concentree(platine, hc, hf, Lp, L, 1e9)
    if seul[quoi] < c:
        return dict(Q=Q, bm=seul["bm"], b=seul[quoi], reunis=False)
    deux = largeur_charge_concentree(c + platine, hc, hf, Lp, L, 1e9)
    return dict(Q=2 * Q, bm=deux["bm"], b=deux[quoi], reunis=True)


def charge_isolee_dalle(MRd: float, MG: float, MRt: float, bm: float, bem_max: float, am: float, L: float) -> dict:
    """Charge concentrée admissible (non pondérée) à mi-portée d'une dalle. NF EN 1994-1-1, 9.4.3 (6) : au-delà de 7,5 kN,
    les aciers transversaux doivent porter la charge jusqu'aux bords de la largeur mobilisée. Moment transversal par mètre :
    MEd,t = QEd (bem − bm) / (8 am) (SCI AD 450). bem se choisit entre bm et bem,max (SCI AD 477) : on retient la valeur
    qui égalise les deux résistances, k1 bem = k2 / (bem − bm), k1 = (MRd − MG) / (L/4), k2 = 8 am MRt."""
    k1, k2 = (MRd - MG) / (L / 4), 8 * am * MRt
    bem = min(bem_max, (bm + math.sqrt(bm ** 2 + 4 * k2 / k1)) / 2)
    return dict(bem=bem, am=am, MRt=MRt, Q_adm=k1 * bem / GAMMA_Q, Q_adm_max=k1 * bem_max / GAMMA_Q)


def largeurs_files(files: list, am: float, MRt: float, taux_long) -> dict:
    """Files de charges perpendiculaires à la portée : [(QEd, bm, bem_max)]. Chaque largeur vaut bm + t (bem_max − bm) ;
    t (0 à 1) égalise au mieux le taux longitudinal taux_long([bem]) et le taux transversal QEd (bem − bm) / (8 am MRt)."""
    larg = lambda t: [bm + t * (bx - bm) for _, bm, bx in files]
    trans = lambda t: max(q * t * (bx - bm) / (8 * am * MRt) for q, bm, bx in files)
    lo, hi = 0.0, 1.0
    if trans(1.0) > taux_long(larg(1.0)):
        for _ in range(24):
            mi = (lo + hi) / 2
            lo, hi = (mi, hi) if trans(mi) < taux_long(larg(mi)) else (lo, mi)
    return dict(t=hi, bem=larg(hi), long=taux_long(larg(hi)), trans=trans(hi))


def moment_max_poutre_isostatique(L: float, uniforme: float, ponctuelles: list = (), reparties: list = (),
                                  n: int = 2000) -> dict:
    """Moment maximal et efforts d'appui d'une poutre sur deux appuis.
    uniforme (kN/m) ; ponctuelles : [(P kN, a m)] ; reparties : [(p kN/m, a1, a2)]."""
    Ra = uniforme * L / 2
    for P, a in ponctuelles:
        Ra += P * (L - a) / L
    for p, a1, a2 in reparties:
        Ra += p * (a2 - a1) * (L - (a1 + a2) / 2) / L
    total = uniforme * L + sum(P for P, _ in ponctuelles) + sum(p * (a2 - a1) for p, a1, a2 in reparties)
    Rb = total - Ra
    Mmax, xmax = 0.0, 0.0
    for i in range(n + 1):
        x = L * i / n
        M = Ra * x - uniforme * x ** 2 / 2
        M -= sum(P * (x - a) for P, a in ponctuelles if x > a)
        for p, a1, a2 in reparties:
            if x > a1:
                l = min(x, a2) - a1
                M -= p * l * (x - (a1 + min(x, a2)) / 2)
        if M > Mmax:
            Mmax, xmax = M, x
    return dict(Mmax=Mmax, x=xmax, Ra=Ra, Rb=Rb, Vmax=max(Ra, Rb))


# ==============================================================================================================
# Poutre de répartition posée sur des appuis élastiques (profilé en travers des poutrelles)
# ==============================================================================================================
def fleche_influence_isostatique(EI: float, L: float, a: float, x: float) -> float:
    """Flèche au point x d'une poutre isostatique de portée L sous une force unité au point a (m/kN)."""
    if x > a:
        a, x = L - a, L - x
    b = L - a
    return b * x * (L ** 2 - b ** 2 - x ** 2) / (6 * EI * L)


def poutre_sur_ressorts(EI: float, longueur: float, ressorts: list, charges: list, p: float = 0.0, pas: float = 0.05) -> dict:
    """Poutre libre de longueur `longueur` (abscisse 0 à longueur), posée sur des ressorts verticaux qui ne travaillent
    qu'en compression (contact simple : un appui qui se soulèverait est retiré et le calcul refait).
    EI en kN·m², ressorts = [(y, k en kN/m)], charges = [(y, P en kN)], p = charge répartie propre (kN/m).
    Méthode des déplacements, éléments de poutre d'Euler-Bernoulli. Rend les réactions, le moment maximal en valeur
    absolue et la flèche maximale."""
    import numpy as np
    xs = sorted({round(v, 6) for v in [0.0, longueur] + [y for y, _ in ressorts] + [y for y, _ in charges]
                 + [i * pas for i in range(int(longueur / pas) + 1)] if 0 <= v <= longueur})
    n = len(xs)
    idx = {round(x, 6): i for i, x in enumerate(xs)}
    actifs = [True] * len(ressorts)
    for _ in range(len(ressorts) + 1):
        K = np.zeros((2 * n, 2 * n))
        F = np.zeros(2 * n)
        for e in range(n - 1):
            l = xs[e + 1] - xs[e]
            k = EI / l ** 3 * np.array([[12, 6 * l, -12, 6 * l], [6 * l, 4 * l * l, -6 * l, 2 * l * l],
                                        [-12, -6 * l, 12, -6 * l], [6 * l, 2 * l * l, -6 * l, 4 * l * l]])
            d = [2 * e, 2 * e + 1, 2 * e + 2, 2 * e + 3]
            K[np.ix_(d, d)] += k
            F[d] += -p * np.array([l / 2, l * l / 12, l / 2, -l * l / 12])     # charge vers le bas = négative
        for (y, kr), a in zip(ressorts, actifs):
            if a:
                K[2 * idx[round(y, 6)], 2 * idx[round(y, 6)]] += kr
        for y, P_ in charges:
            F[2 * idx[round(y, 6)]] -= P_
        u = np.linalg.solve(K, F)
        R = [(-kr * u[2 * idx[round(y, 6)]] if a else 0.0) for (y, kr), a in zip(ressorts, actifs)]
        neg = [i for i, r in enumerate(R) if r < -1e-9]
        if not neg:
            break
        for i in neg:
            actifs[i] = False
    # moments : par la statique, de gauche à droite
    M = []
    for x in xs:
        m = -p * x * x / 2
        m += sum(r * (x - y) for (y, _), r in zip(ressorts, R) if y <= x)
        m -= sum(P_ * (x - y) for y, P_ in charges if y <= x)
        M.append(m)
    w = [-u[2 * i] for i in range(n)]
    return dict(reactions=R, actifs=actifs, Mmax=max(abs(m) for m in M), fleche=max(w), M=M, xs=xs)
