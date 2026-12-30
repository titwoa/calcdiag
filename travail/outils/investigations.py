"""investigations.py — chiffres de la partie « Les investigations » et emplacements idéaux des machines.

  - carottes : corrections K1 (diamètre) et K2 (élancement), coefficient kn selon le nombre de carottes, résistance
    caractéristique fck,is puis fck = fck,is / 0,85 (NF EN 13791/CN, d'après la fiche D1-7 Université Gustave Eiffel /
    Cerema, DE/sources/auscultation) ;
  - étalonnage du radar et du scanner d'armatures sur une découverte ;
  - sensibilité de MRd aux erreurs de relevé ;
  - emplacements admissibles de la presse sur la mezzanine et sur le plancher à poutrelles.
Écrit travail/guide_calcul_plancher/donnees/investigations.json, lu par le guide et par croquis.py. Lancer après fil_rouge.py.

    python travail/outils/investigations.py
"""
from __future__ import annotations

import json
import math
from functools import lru_cache
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import fil_rouge as FR  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
D = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "investigations.json"

# --- Carottes ---------------------------------------------------------------------------------------------------
KN_NORME = {8: 2.00, 10: 1.92, 12: 1.87, 16: 1.81, 20: 1.76, 30: 1.73}      # fiche D1-7, p. 3
MARGES = [(20, 4), (16, 3), (12, 2), (0, 1)]                                  # M selon la plus faible valeur (MPa)
# Séries fictives. Mezzanine : 8 carottes Ø 80 ; dallage : les trois forages, valeurs déjà corrigées
SERIE_B = dict(diam=80.0, brutes=[26.1, 28.4, 24.9, 29.6, 27.2, 25.4, 30.3, 27.8],
               longueurs=[120, 124, 118, 126, 120, 122, 119, 125])


def K1(phi: float, fc: float = 30.0) -> float:
    if fc <= 40:
        return 108.748 / (-0.0003 * phi ** 2 + 0.244 * phi + 78.898)
    return 106.358 / (-0.0004 * phi ** 2 + 0.2266 * phi + 81.368)


def K2(e: float) -> float:
    return 0.18 * e + 0.64


def student95(ddl: int) -> float:
    """Quantile à 95 % (unilatéral) de la loi de Student, par intégration (Simpson) et dichotomie."""
    c = math.gamma((ddl + 1) / 2) / (math.sqrt(ddl * math.pi) * math.gamma(ddl / 2))

    def repartition(t, m=2000):
        h = t / m
        f = lambda x: c * (1 + x * x / ddl) ** (-(ddl + 1) / 2)
        return 0.5 + h / 3 * (f(0) + f(t) + 4 * sum(f((2 * i + 1) * h) for i in range(m // 2))
                              + 2 * sum(f(2 * i * h) for i in range(1, m // 2)))
    a, b = 0.0, 20.0
    for _ in range(60):
        m = (a + b) / 2
        a, b = (m, b) if repartition(m) < 0.95 else (a, m)
    return (a + b) / 2


def kn(n: int) -> float:
    """Fractile à 5 % estimé sur n essais, écart type inconnu : kn = t(0,95 ; n − 1) √(1 + 1/n)."""
    return student95(n - 1) * math.sqrt(1 + 1 / n)


def caracteristique(vals: list, k: float) -> dict:
    n = len(vals)
    m = sum(vals) / n
    s_calc = math.sqrt(sum((v - m) ** 2 for v in vals) / (n - 1))
    s = max(s_calc, 0.08 * m)
    mini = min(vals)
    marge = next(M for seuil, M in MARGES if mini >= seuil)
    a, b = m - k * s, mini + marge
    fis = min(a, b)
    return dict(n=n, moyenne=m, s_calc=s_calc, s=s, k=k, mini=mini, marge=marge, v1=a, v2=b, fck_is=fis, fck=fis / 0.85)


def carottes() -> dict:
    ecart = max(abs(kn(n) - v) for n, v in KN_NORME.items())
    assert ecart < 0.03, ecart          # la formule redonne le tableau de la norme
    lignes = []
    for n in (3, 4, 5, 6, 7, 8, 10, 12, 16, 20, 30):
        k = KN_NORME.get(n) or kn(n)
        lignes.append(dict(n=n, k=k, norme=n in KN_NORME, ratio={str(V): 1 - k * V / 100 for V in (8, 12, 15)},
                           baisse={str(V): 1 - (1 - k * V / 100) / (1 - KN_NORME[8] * V / 100) for V in (8, 12, 15)}))
    k1 = K1(SERIE_B["diam"])
    serie = []
    for f, l in zip(SERIE_B["brutes"], SERIE_B["longueurs"]):
        e = l / SERIE_B["diam"]
        serie.append(dict(brute=f, l=l, e=e, K1=k1, K2=K2(e), fc=f * k1 * K2(e)))
    B = caracteristique([x["fc"] for x in serie], KN_NORME[8])
    # mezzanine recalculée avec le fck des carottes au lieu de la valeur retenue : ce que coûte l'arrondi à la classe inférieure
    retenu = FR.B["fck"]
    assert retenu <= B["fck"], (retenu, B["fck"])
    try:
        FR.B["fck"] = B["fck"]
        z = FR.zone_b()
    finally:
        FR.B["fck"] = retenu
    z0 = D["B"]
    gain = lambda f: f(z) / f(z0) - 1
    B["arrondi"] = dict(dalle=gain(lambda r: r["dalle"]["flex"]["MRd"]), poutre=gain(lambda r: r["poutre"]["flex"]["MRd"]),
                        tranchant=gain(lambda r: r["dalle"]["vt"]["VRdc"]), q_adm=z["q_adm"], q_adm0=z0["q_adm"],
                        stock_dalle=z["stock_dalle"]["taux"], stock_dalle0=z0["stock_dalle"]["taux"],
                        stock_poutre=z["stock_poutre"]["taux"], stock_poutre0=z0["stock_poutre"]["taux"])
    # dallage : trois carottes seulement pour le hall ; fck retenu 25 MPa contre valeur pénalisée
    fA = [f["fc"] for f in D["A"]["forages"]]
    A = caracteristique(fA, kn(3))
    H, Deq = D["A"]["H"], D["A"]["Deq"]
    sl = 0.21 * A["fck"] ** (2 / 3)
    sl0 = D["A"]["beton"]["sigma_lim"]
    A.update(sigma_lim=sl, sigma_lim0=sl0, baisse=1 - sl / sl0, taux_m2=D["A"]["m2"]["aucun"]["taux"] * sl0 / sl,
             dispersion=(max(fA) - min(fA)) / (sum(fA) / 3))
    A8 = caracteristique(fA, KN_NORME[8])     # même moyenne et même dispersion sur 8 carottes
    A["fck_8"] = (A8["v1"]) / 0.85
    return dict(kn=lignes, ecart_kn=ecart, K1={str(p): K1(p) for p in (50, 80, 100, 150)},
                K2={str(e): K2(e) for e in (1.0, 1.25, 1.5, 1.75, 2.0)}, serie=serie, B=B, A=A, diam=SERIE_B["diam"],
                dmax3=SERIE_B["diam"] / 3, dmax5=SERIE_B["diam"] / 5)


# --- Aciers : barres HA, nuances, panneaux de treillis soudé ------------------------------------------------------
KGF = 9.80665                                   # 1 kgf/mm² en MPa
# (diamètre, barres, couronnes, masse kg/m) : Cimbéton T46, tableau n° 2 (NF EN 10080) ; diamètres pratiqués en France
BARRES = [(5, 0, 1, .154), (6, 1, 1, .222), (7, 0, 1, .302), (8, 1, 1, .395), (10, 1, 1, .617), (12, 1, 1, .888),
          (14, 1, 1, 1.21), (16, 1, 1, 1.58), (20, 1, 0, 2.47), (25, 1, 0, 3.85), (32, 1, 0, 6.31), (40, 1, 0, 9.86)]
# ADETS, fiche technique n° 23 (février 2021) : nom, S, s (cm²/m), E, e, D, d (mm), L, l (m), kg/m²
ADETS_2021 = [
    ("PAF R", .80, .53, 200, 300, 4.5, 4.5, 3.60, 2.40, 1.042), ("PAF C", .80, .80, 200, 200, 4.5, 4.5, 3.60, 2.40, 1.250),
    ("PAF V", .80, .99, 200, 160, 4.5, 4.5, 3.20, 2.40, 1.250), ("PAF 10", 1.19, 1.19, 200, 200, 5.5, 5.5, 4.20, 2.40, 1.870),
    ("ST 15 C", 1.42, 1.42, 200, 200, 6, 6, 4.00, 2.40, 2.220), ("ST 20", 1.89, 1.28, 150, 300, 6, 7, 6.00, 2.40, 2.487),
    ("ST 25", 2.57, 1.28, 150, 300, 7, 7, 6.00, 2.40, 3.020), ("ST 25 C", 2.57, 2.57, 150, 150, 7, 7, 6.00, 2.40, 4.026),
    ("ST 25 CS", 2.57, 2.57, 150, 150, 7, 7, 3.00, 2.40, 4.026), ("ST 35", 3.85, 1.28, 100, 300, 7, 7, 6.00, 2.40, 4.026),
    ("ST 40 C", 3.85, 3.85, 100, 100, 7, 7, 6.00, 2.40, 6.040), ("ST 50", 5.03, 1.68, 100, 300, 8, 8, 6.00, 2.40, 5.267),
    ("ST 50 C", 5.03, 5.03, 100, 100, 8, 8, 6.00, 2.40, 7.900), ("ST 60", 6.36, 2.54, 100, 250, 9, 9, 6.00, 2.40, 6.986),
    ("ST 65 C", 6.36, 6.36, 100, 100, 9, 9, 6.00, 2.40, 9.980)]
# ADETS, « Le treillis soudé » (BAEL), édition 2005 mise à jour en 2007, p. 21 : panneaux différents de ceux de 2021
ADETS_2007 = [("ST 10", 1.19, 1.19, 200, 200, 5.5, 5.5, 4.80, 2.40, 1.870), ("ST 30", 2.83, 1.28, 100, 300, 6, 7, 6.00, 2.40, 3.226),
              ("ST 60", 6.36, 2.52, 100, 200, 9, 8, 6.00, 2.40, 6.965)]


def aciers() -> dict:
    aire = lambda d: math.pi * d * d / 4                                       # mm²
    barres = []
    for d, b, c, m in BARRES:
        assert abs(aire(d) * 7.85e-3 / m - 1) < 0.006, d
        barres.append(dict(d=d, barre=bool(b), couronne=bool(c), S=aire(d) / 100, m=m))
    b = D["B"]["donnees"]
    MRd = lambda As, fyk: C.flexion_te(As * 1e-4, b["d_dalle"], 1.0, 1.0, b["h"], C.beton_ec2(b["fck"]), C.acier_ec2(fyk))["MRd"]

    def panneau(l):
        nom, S, s, E, e, Dd, d, L, la, m = l
        for sec, pas, dia in ((S, E, Dd), (s, e, d)):                             # contrôle : section = aire / espacement
            assert abs(aire(dia) * 10 / pas - sec) <= 0.011, (nom, aire(dia) * 10 / pas, sec)
        mc = (S + s) * 0.785
        if nom == "PAF V":                                                        # 0,80 m sans fil transversal : compte des fils
            mc = (12 * L + 16 * la) * aire(4.5) * 7.85e-3 / (L * la)
        assert abs(mc / m - 1) < 0.02, (nom, mc, m)
        return dict(nom=nom, S=S, s=s, E=E, e=e, D=Dd, d=d, L=L, l=la, m=m, MRd=MRd(S, 500.0))
    pan = [panneau(l) for l in ADETS_2021]
    As = b["As_dalle"] * 1e4
    H = D["A"]["H"]
    amin = 0.0006 * H * 1e4                                                      # DTU 13.3, 5.6.5 : 0,06 %
    MEd = D["B"]["machine_dalle"]["taux"] * D["B"]["dalle"]["flex"]["MRd"]
    st = [q for q in pan if q["nom"].startswith("ST")]
    return dict(barres=barres, panneaux=pan, anciens=[panneau(l) for l in ADETS_2007], As_dalle=As, MRd500=MRd(As, 500.0), MRd400=MRd(As, 400.0),
                MRd235=MRd(As, 235.0), baisse400=1 - MRd(As, 400.0) / MRd(As, 500.0), MEd_presse=MEd,
                presse=[q["nom"] for q in st if q["MRd"] >= MEd], ecart_20_25=1 - 1.89 / 2.57, ecart_35_50=1 - 3.85 / 5.03,
                amin=amin, mini_dallage=next(q["nom"] for q in pan if min(q["S"], q["s"]) >= amin),
                mpa={str(k): k * KGF for k in (22, 24, 36, 40, 42, 45, 50)})


# --- Étalonnage --------------------------------------------------------------------------------------------------
def etalonnage() -> dict:
    b = D["B"]["donnees"]
    phi = 10.0
    c = (b["h"] - b["d_dalle"]) * 1000 - phi / 2            # enrobage réel cohérent avec le fil rouge
    lu_radar, eps0, lu_scan = 29.0, 6.25, 27.0
    eps = eps0 * (lu_radar / c) ** 2
    mes = [27.0, 30.0, 29.0, 33.0, 28.0]                      # autres lectures radar (fictives)
    corr = [m * c / lu_radar for m in mes]
    # maille au droit d'une carotte : HA10 tous les 15 cm × HA8 tous les 25 cm
    jeu = (150.0 - 10.0 - 80.0) / 2
    return dict(phi=phi, c=c, lu_radar=lu_radar, eps0=eps0, eps=eps, ecart=lu_radar / c - 1, lu_scan=lu_scan,
                facteur=c / lu_radar, decal=c - lu_scan, lectures=mes, corrigees=corr, d=b["h"] * 1000 - c - phi / 2, jeu=jeu,
                rapport=(150.0 / c))


# --- Sensibilité de MRd et des résistances ------------------------------------------------------------------
def sensibilite_sol() -> dict:
    """Effet, sur les charges du dallage, d'un module de sol faux : seule la valeur de calage d'une couche change."""
    base = dict(FR.CALAGE["Es_ref"])
    def calcul(forme=1.0, limon=1.0):
        FR.CALAGE["Es_ref"] = {"couche de forme": base["couche de forme"] * forme, "limon": base["limon"] * limon}
        try:
            r = FR.zone_a()
        finally:
            FR.CALAGE["Es_ref"] = dict(base)
        return dict(q_adm=r["adm"]["q_adm"], stock=r["stock"]["taux"], presse=r["m1"]["taux"])
    r0 = calcul()
    cas = dict(forme_moitie=calcul(forme=0.5), limon_moitie=calcul(limon=0.5))
    assert abs(r0["q_adm"] - D["A"]["adm"]["q_adm"]) < 1e-3, "fil_rouge.json n'est pas à jour"
    return dict(ref=r0, **{k: dict(v, dq=v["q_adm"] / r0["q_adm"] - 1) for k, v in cas.items()})


def sensibilite() -> dict:
    b = D["B"]["donnees"]
    be, ac = C.beton_ec2(b["fck"]), C.acier_ec2(b["fyk"])
    beff = D["B"]["poutre"]["beff"]["beff"]

    def dalle(As=b["As_dalle"], d=b["d_dalle"], fck=b["fck"]):
        return C.flexion_te(As, d, 1.0, 1.0, b["h"], C.beton_ec2(fck), ac)["MRd"]

    def poutre(As=b["As_poutre"], d=b["d_poutre"], fck=b["fck"]):
        return C.flexion_te(As, d, b["bw"], beff, b["h"], C.beton_ec2(fck), ac)["MRd"]
    d0, p0 = dalle(), poutre()
    v = lambda fck, d, As: C.effort_tranchant_sans_armatures(As, 1.0, d, fck)["VRdc"]
    v0 = v(b["fck"], b["d_dalle"], b["As_dalle"])
    return dict(
        enrobage=[dict(dc=x, dalle=dalle(d=b["d_dalle"] - x / 1000) / d0 - 1, poutre=poutre(d=b["d_poutre"] - x / 1000) / p0 - 1) for x in (5, 10, 20)],
        diametre=dict(dalle=dalle(As=b["As_dalle"] * 0.64) / d0 - 1, poutre=poutre(As=b["As_poutre"] * 0.64) / p0 - 1),   # HA8 au lieu de HA10 ; HA16 au lieu de HA20
        beton=dict(dalle=dalle(fck=20) / d0 - 1, poutre=poutre(fck=20) / p0 - 1, tranchant=v(20, b["d_dalle"], b["As_dalle"]) / v0 - 1,
                   dallage=(20 / 25) ** (2 / 3) - 1),
        epaisseur_dallage=(1 - 0.01 / D["A"]["H"]) ** 2 - 1)


# --- Emplacements de la presse sur la mezzanine -------------------------------------------------------------
NT = 4                     # travées de dalle représentées (plan fictif : 4 × 3,00 m)


@lru_cache(maxsize=None)
def _flexion_dalle(files: tuple) -> float:
    """Taux de flexion de la dalle sous des files de deux pieds [(abscisse, écart des deux pieds)], largeur mobilisée limitée
    par les aciers de répartition (calculs.largeurs_files) : le plus grand des taux porteur et transversal."""
    b, M, B = D["B"]["donnees"], D["machine"], D["B"]
    L, g, MRd = B["L"], C.GAMMA_G * B["g_dalle"], B["dalle"]["flex"]["MRd"]
    lgs = [C.file_deux_pieds(C.GAMMA_Q * M["Q"], c, M["platine"], b["h"], b["chape"], p, L, "bem") for p, c in files]
    long = lambda bs, n=60: C.moment_max_poutre_isostatique(L, g, [(l["Q"] / bb, p) for bb, l, (p, _) in zip(bs, lgs, files)], n=n)["Mmax"] / MRd
    r = C.largeurs_files([(l["Q"], l["bm"], l["b"]) for l in lgs], B["conc"]["transv"]["am"], B["conc"]["transv"]["MRt"], long)
    return max(long(r["bem"], 200), r["trans"])


def mezzanine(x: float, y: float, sens: str) -> dict:
    """Presse centrée en (x, y) ; x : portée de la dalle (poutres en 0, 3, 6…), y : le long des poutres (0 à 7,20 m).
    sens « long » : grand côté parallèle aux poutres. Dalle : travées isostatiques, une file de deux pieds par abscisse x,
    réunis en une charge si leurs largeurs mobilisées se rejoignent, sinon pied par pied (calculs.file_deux_pieds). Poutres : isostatiques ; mêmes hypothèses que le fil rouge."""
    b, B, M = D["B"]["donnees"], D["B"], D["machine"]
    e, L, Lp = b["entraxe"], B["L"], b["Lp"]
    a, c = (M["entraxe_court"], M["entraxe_long"]) if sens == "long" else (M["entraxe_long"], M["entraxe_court"])
    files = [x - a / 2, x + a / 2]
    ys = [y - c / 2, y + c / 2]
    Q = C.GAMMA_Q * M["Q"]
    g, gp = C.GAMMA_G * B["g_dalle"], C.GAMMA_G * B["g_poutre"]
    MRd, VRd = B["dalle"]["flex"]["MRd"], B["dalle"]["vt"]["VRdc"]
    t_dalle = t_dalle_v = 0.0
    reac = [0.0] * (NT + 1)                         # charge (kN) apportée à chaque poutre par chaque rangée y
    for i in range(NT):
        dedans = [f - i * e for f in files if i * e <= f < (i + 1) * e or (i == NT - 1 and f == NT * e)]
        P = []
        for f in dedans:
            reac[i] += Q * (1 - f / e)
            reac[i + 1] += Q * f / e
            p = min(max(f - (e - L) / 2, 0.0), L)
            r = C.file_deux_pieds(Q, c, M["platine"], b["h"], b["chape"], p, L, "bev")
            r["Q"] *= C.reduction_pres_appui(min(p, L - p), B["ai"], M["platine"], b["d_dalle"])
            P.append((r, p))
        if not P:
            continue
        t_dalle = max(t_dalle, _flexion_dalle(tuple((round(p, 6), c) for _, p in P)))
        v = C.moment_max_poutre_isostatique(L, g, [(f["Q"] / f["b"], p) for f, p in P], n=20)
        t_dalle_v = max(t_dalle_v, v["Vmax"] / VRd)
    t_m = t_v = 0.0
    for R in reac:
        if R > 0:
            r = C.moment_max_poutre_isostatique(Lp, gp, [(R, q) for q in ys], n=200)
            t_m, t_v = max(t_m, r["Mmax"] / B["poutre"]["flex"]["MRd"]), max(t_v, r["Vmax"] / B["poutre"]["vt"]["VRd"])
    r = dict(x=x, y=y, sens=sens, dalle=t_dalle, dalle_v=t_dalle_v, poutre=t_m, poutre_v=t_v)
    r["maxi"] = max(t_dalle, t_dalle_v, t_m, t_v)
    return r


def emplacements_b() -> dict:
    b, M = D["B"]["donnees"], D["machine"]
    e, Lp = b["entraxe"], b["Lp"]
    ref = mezzanine(1.5 * e, Lp / 2, "long")
    assert abs(ref["dalle"] - D["B"]["machine_dalle"]["taux_max"]) < 0.01 and abs(ref["poutre"] - D["B"]["machine_poutre"]["taux"]) < 0.01
    cartes, meilleurs = {}, {}
    pas = 0.10
    for sens in ("long", "travers"):
        c = M["entraxe_long"] if sens == "long" else M["entraxe_court"]
        marge = c / 2 + M["platine"] / 2 + 0.10
        # une travée intérieure suffit (périodicité) : x de l'axe de la poutre 1 à celui de la poutre 2
        nx = round(e / pas)
        ny = int(round((Lp - 2 * marge) / pas))
        grille = [[mezzanine(e + i * pas, marge + j * (Lp - 2 * marge) / ny, sens) for i in range(nx + 1)] for j in range(ny + 1)]
        plat = [q for l in grille for q in l]
        cartes[sens] = dict(pas=pas, marge=marge, xs=[e + i * pas for i in range(nx + 1)], ys=[l[0]["y"] for l in grille],
                            taux=[[q["maxi"] for q in l] for l in grille], part_ok=sum(q["maxi"] <= 1 for q in plat) / len(plat),
                            pire=max(plat, key=lambda q: q["maxi"]))
        meilleurs[sens] = min(plat, key=lambda q: (round(q["maxi"], 3), abs(q["y"] - Lp / 2)))
    sur_poutre = {s: mezzanine(e, Lp / 2, s) for s in cartes}
    milieu = {s: mezzanine(1.5 * e, Lp / 2, s) for s in cartes}
    return dict(nt=NT, cartes=cartes, meilleurs=meilleurs, sur_poutre=sur_poutre, milieu=milieu)


def emplacements_c() -> dict:
    """Presse posée directement sur les poutrelles, une file de deux pieds par poutrelle : le meilleur taux possible
    en la déplaçant le long de la portée."""
    K, M, L, g, chi = D["C"]["catalogue"], D["machine"], D["C"]["L"], D["C"]["g"], D["C"]["chi"]
    res = []
    for i in range(11, 39):
        x = i / 10
        for ecart in (M["entraxe_court"], M["entraxe_long"]):
            a1, a2 = x - ecart / 2, x + ecart / 2
            if a1 < 0.1 or a2 > L - 0.1:
                continue
            u = C.moment_max_poutre_isostatique(L, C.GAMMA_G * g * chi, [(C.GAMMA_Q * M["Q"], a1), (C.GAMMA_Q * M["Q"], a2)], n=400)
            s = C.moment_max_poutre_isostatique(L, g * chi, [(M["Q"], a1), (M["Q"], a2)], n=400)
            res.append(dict(x=x, ecart=ecart, taux=max(u["Mmax"] / K["MRdu"], u["Vmax"] / D["C"]["VRd"], s["Mmax"] / min(K["Mfic"], K["Mfiqp"]))))
    return min(res, key=lambda r: r["taux"])


def main() -> None:
    d = dict(carottes=carottes(), etalonnage=etalonnage(), sensibilite=sensibilite(), sol=sensibilite_sol(), B=emplacements_b(), C=emplacements_c(), aciers=aciers())

    def propre(o):
        if isinstance(o, float):
            return round(o, 6)
        if isinstance(o, dict):
            return {k: propre(v) for k, v in o.items()}
        if isinstance(o, (list, tuple)):
            return [propre(v) for v in o]
        return o
    SORTIE.write_text(json.dumps(propre(d), ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"OK {SORTIE.relative_to(RACINE.parent)}")


if __name__ == "__main__":
    main()
