"""Linteau, mur, poteau et semelle filante : corrections propres au site, puis second calcul écrit d'après les textes, sans reprendre les formules des classeurs.

Ces quatre classeurs sont écrits par les programmes de travail/classeurs, dans leur version corrigée par l'audit du 27 décembre 2026.
Sources : EN 1992-1-1 (6.1, 6.2.2, 6.2.3, 8.4.2, 9.2, 9.5.3, 12.9.3, tableaux 4.3N et 4.4N), EN 1996-1-1 (3.6.1.2, 5.5.1, 6.1.2, 6.1.3, annexe G), NF P94-261 par le guide Cerema de 2015 (tableau 19).
"""
import copy, importlib.util, math, sys
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
PROGRAMMES = RACINE / "travail/classeurs"
DOUTE = " ⚠ à vérifier dans le texte"


def ecrire(programme, cible):
    """Écrit le classeur d'exemple avec le programme corrigé."""
    sys.dont_write_bytecode = True
    if str(PROGRAMMES) not in sys.path: sys.path.insert(0, str(PROGRAMMES))
    f = PROGRAMMES / programme
    s = importlib.util.spec_from_file_location(f.stem, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); m.build(str(cible))


def changer(f, a, avant, apres):
    """Remplace un morceau de la cellule, qui doit y être une fois au moins."""
    v = str(f[a].value)
    if avant not in v: sys.exit(f"{f.title}!{a} a changé dans l'original : {v!r}")
    f[a] = v.replace(avant, apres)


def valeur(f, a, avant, apres):
    if f[a].value != avant: sys.exit(f"{f.title}!{a} a changé dans l'original : {f[a].value!r}")
    f[a] = apres


def confirmer(b, *cellules):
    """Retire la marque de doute des valeurs relues dans le texte ou dans un guide officiel ; les autres la gardent."""
    for f, a, source in cellules: changer(b[f], a, DOUTE, source)


def commun(b, mention):
    d = b["Données"]; valeur(d, "D11", "OLT – A0 – novembre 2026", "Bureau d'études – indice A – date"); valeur(d, "F7", "Registre des affaires (REG- / CAN-)", "Votre numéro d'affaire")
    for v in d.data_validations.dataValidation:           # aucune donnée de ces classeurs ne peut être négative
        if v.type == "decimal": v.formula1 = "0"; v.error, v.errorTitle, v.showErrorMessage = "Saisir un nombre positif ou nul.", "Valeur refusée", True
    for l in b["Références"].iter_rows():
        for c in l:
            if "H. Thonier" in str(c.value): c.value = None
    l = b["Lisez-moi"]; r = l.max_row
    for c in "AB":
        for a in ("font", "fill", "border", "alignment"): setattr(l[f"{c}{r + 1}"], a, copy.copy(getattr(l[f"{c}{r}"], a)))
    l[f"A{r + 1}"], l[f"B{r + 1}"] = "Version", mention; l.row_dimensions[r + 1].height = 62


def durabilite(b, f): confirmer(b, (f, "F11", " (valeurs conseillées)"), ("Références", "F48", " (valeur conseillée)"))


def sol(b, gm, ge, feuille, qe, qu, larg):
    """À l'ELS aussi, la résistance se divise par le coefficient de modèle 1,2 ; la largeur nécessaire couvre l'ELS."""
    r, f = b["Références"], b[feuille]
    changer(f, qe, f"'Références'!$D${ge}", f"('Références'!$D${ge}*'Références'!$D${gm})")
    for i in (gm - 1, gm, ge): changer(r, f"F{i}", DOUTE, ", tableau 19 (guide Cerema 2015)")
    c, deja = larg; valeur(f, c, *deja)


def linteau(b, mention):
    commun(b, mention); durabilite(b, "1_Section"); s, v, r = b["1_Section"], b["3_Vérifications"], b["Références"]
    changer(s, "D22", "='1_Section'!$D$19*'1_Section'!$D$17/(0.8*'Données'!$D$15*'1_Section'!$D$16)", "=MIN('1_Section'!$D$19*'1_Section'!$D$17/(0.8*'Données'!$D$15*'1_Section'!$D$16),0.0035/(0.0035+'1_Section'!$D$17/200000)*'1_Section'!$D$21)")
    s["E22"] = "As·fyd / (0,8·b·fcd), au plus la valeur où les aciers plastifient encore"
    changer(s, "D24", "'1_Section'!$D$19*'1_Section'!$D$17*", "0.8*'Données'!$D$15*'1_Section'!$D$22*'1_Section'!$D$16*"); s["E24"] = "0,8·b·x·fcd·z"
    changer(v, "D13", "=2*PI()", "=MIN(2*PI()"); v["D13"] = v["D13"].value + ",'Données'!$D$15*0.9*'1_Section'!$D$21*0.6*(1-'1_Section'!$D$7/250)*'1_Section'!$D$16/2/1000)"
    v["E13"] = "Asw/s·z·fywd·cotθ, au plus b·z·ν1·fcd/2 (bielles)"
    valeur(r, "D14", 2.5, 3); valeur(r, "D15", 1.2, 1); confirmer(b, ("3_Vérifications", "F12", ""), ("Références", "F14", " : valeur la plus prudente des valeurs conseillées"), ("Références", "F15", " : 1,0 au bord d'une ouverture"))


def mur(b, mention):
    commun(b, mention); a, m, s, r = b["1_Appui"], b["2_Mur"], b["3_Synthèse"], b["Références"]
    changer(a, "D6", "'Données'!$D$13^0.7*'Données'!$D$14^0.3", "MIN(75,'Données'!$D$13)^0.7*MIN(20,2*'Données'!$D$13,'Données'!$D$14)^0.3")
    changer(a, "D10", "'Données'!$D$23/SQRT(3)", "MIN('Données'!$D$22,'Données'!$D$23/2/SQRT(3))+'Données'!$D$23/2/SQRT(3)"); a["E10"] = "diffusion à 60° jusqu'à mi-hauteur, arrêtée au bord du mur"
    for c in ("D13", "D19"): m[c] = f"=MAX(0.001,{m[c].value[1:]})"
    changer(m, "D8", "/27", "/15"); changer(m, "A8", "27", "15"); m["F7"] = "EC6 §6.1.2.2 : fluage négligé jusqu'à 15 (la norme admet 27)"; valeur(s, "C10", "27", 15)
    valeur(r, "D9", .55, .44); r["A9"] = "Constante de la maçonnerie (briques pleines)"; r["G9"] = "0,55 × 0,8 : un joint court dans l'épaisseur du mur. Écrire 0,55 pour un mur d'une seule brique d'épaisseur."; r["G9"].alignment = copy.copy(r["F10"].alignment); r["G9"].font = copy.copy(r["F10"].font); r.row_dimensions[9].height = 24
    valeur(r, "D10", 2.5, 3); confirmer(b, ("Références", "F9", ", §3.6.1.2(6)"), ("Références", "F10", " : valeur la plus prudente des valeurs conseillées"))


def poteau(b, mention):
    commun(b, mention); durabilite(b, "1_Matériaux"); a, p, s = b["1_Matériaux"], b["2_Poteau"], b["3_Semelle"]; petit = "MIN('Données'!$D$13,'Données'!$D$14)"
    for f, c in ((a, "D29"), (p, "D12"), (p, "D15")): changer(f, c, "'Données'!$D$14", petit)
    for c in ("D19", "D24"): changer(s, c, "'Données'!$D$13", petit)
    s["E19"] = "(B − petit côté)/2 : le plus grand débord"; s["E24"] = "NEd·(B − petit côté)/(8·d·fyd)"; confirmer(b, ("1_Matériaux", "F29", ""))
    n = "('2_Poteau'!$D$8+'Références'!$D$7*'3_Semelle'!$D$7)/('3_Semelle'!$D$13)"
    sol(b, 15, 16, "3_Semelle", "D14", "D13", ("D17", (f"=SQRT({n})", f"=SQRT(MAX({n},('2_Poteau'!$D$9+'3_Semelle'!$D$7)/'3_Semelle'!$D$14))"))); s["A17"] = "Côté de semelle nécessaire (ELU et ELS)"


def filante(b, mention):
    commun(b, mention); v = b["2_Vérifications"]; n = "'1_Charges'!$D$11/'2_Vérifications'!$D$11"
    sol(b, 10, 11, "2_Vérifications", "D12", "D11", ("D15", ("=" + n, f"=MAX({n},'1_Charges'!$D$12/'2_Vérifications'!$D$12)"))); v["A15"] = "Largeur nécessaire (ELU et ELS)"


# ---- Second calcul : unités kN et m, sauf résistances en MPa. Chaque fonction tire un cas, le saisit, et rend les taux attendus dans l'ordre de la synthèse
NUANCES = {"Rond lisse FeE215": (215, 1), "Rond lisse FeE235": (235, 1), "HA FeE400": (400, 0), "HA FeE500 / B500B": (500, 0)}
EXPO = {"X0": (0, 30), "XC1": (1, 30), "XC2": (2, 35), "XC3": (2, 35), "XC4": (3, 40), "XD1": (4, 40), "XS1": (4, 40), "XD2": (5, 40), "XS2": (5, 45), "XD3": (6, 45), "XS3": (6, 45)}


def enrobage(x, cent, dense, fck, cadre):
    col, seuil = EXPO[x]; S = min(6, max(1, 4 + 2 * cent - (fck >= seuil) - dense)); c = max(10, 5 * (S + (col - 1 if col > 1 else -1 if col else -2)))      # tableau 4.4N
    return max(cadre, c, 10) + 10


def saisir(b, x): 
    for r, v in x.items(): b["Données"][f"D{r}"] = v


def cas_linteau(h, b):
    l0, a, L, H, p = h.uniform(1, 6), h.uniform(.15, .5), h.choice([.2, .3, .5]), h.uniform(.2, .7), h.choice([0, 0, .02]); n, o0 = h.randint(2, 8), h.choice([10, 14, 20, 25, 32]); o = o0 * h.choice([1, .95, .8]); t0 = h.choice([6, 8, 10]); t = t0 * h.choice([1, .75]); s = h.choice([.08, .15, .3])
    c, dc, age = h.randint(10, 45), h.randint(5, 60), h.randint(20, 120); fck = h.choice([12, 16, 20, 25, 30, 45]); x, cent, dense = h.choice(list(EXPO)), h.random() < .3, h.random() < .3; na, nt = h.choice(list(NUANCES)), h.choice(list(NUANCES)); tri = h.random() < .6; hm, g, q, fk, gm = h.uniform(.5, 7), h.uniform(0, 15), h.uniform(0, 20), h.uniform(1.5, 6), h.uniform(16, 22)
    mes = h.random() < .5; saisir(b, {13: l0, 14: a, 15: L * 1000, 16: H * 1000, 17: p * 1000, 19: n, 20: o0, 21: o, 22: t0, 23: t, 24: s * 1000, 25: c, 26: dc, 27: age, 29: "C20/25" if mes else f"C{fck}/{ {12: 15, 16: 20, 20: 25, 25: 30, 30: 37, 45: 55}[fck]}", 30: fck if mes else None, 31: x, 32: 100 if cent else 50, 33: "Oui" if dense else "Non", 35: na, 36: nt, 38: "Triangle à 60°" if tri else "Rectangle (hauteur de mur entière)", 39: hm, 40: gm, 41: g, 42: q, 43: fk})
    (fy, lisse), (fw, _) = NUANCES[na], NUANCES[nt]; fyd, fwd, fcd = fy / 1.15, fw / 1.15, fck / 1.5; l = l0 + min(H, a); voute = tri and hm >= l / 2 * math.sqrt(3); pp = 25 * L * H + g
    # intégration directe de la charge, au lieu des formules de moment
    N = 4000; w = lambda z: 1.35 * (pp + gm * L * (min(z, l - z) * math.sqrt(3) if voute else hm)) + 1.5 * q; V = sum(w(l * (i + .5) / N) for i in range(N)) * l / N / 2; M = V * l / 2 - sum(w(l * (i + .5) / N) * (l / 2 - l * (i + .5) / N) for i in range(N // 2)) * l / N
    A = n * math.pi * o * o / 4e6; d = H - p - (c + t0 + o0 / 2) / 1000; xb = d * .0035 / (.0035 + fyd / 2e5); y = A * fyd / (.8 * L * fcd); y = min(y, xb); z = d - .4 * y; MR = .8 * L * y * fcd * z * 1000
    k = min(2, 1 + math.sqrt(.2 / d)); Vc = max(.12 * k * (100 * min(.02, A / L / d) * fck) ** (1 / 3), .035 * k ** 1.5 * math.sqrt(fck)) * L * d * 1000; rw = math.pi * t * t / 2e6 / s / L; rmin = .08 * math.sqrt(fck) / fw; Vs = min(rw * fwd, .3 * (1 - fck / 250) * fcd) * L * .9 * d * 1000
    ok = rw >= rmin and Vs > Vc; fbd = .3 * math.sqrt(fck) / 1.5 if lisse else 2.25 * .21 * fck ** (2 / 3) / 1.5
    return [M / MR, V / (Vs if ok else Vc), V * (.5 if ok else d / z) / (n * math.pi * o * (a - c / 1000) * fbd), V / (L * a) / 1000 / (fk / 3), rmin / rw, s / .75 / d, enrobage(x, cent, dense, fck, t0) / c, dc / c]


def cas_mur(h, b):
    fb, fm, t, gm = h.choice([5, 12, 20, 40]), h.choice([.5, 1, 4, 12]), h.choice([.22, .35, .5]), h.uniform(16, 22); RG, RQ, lb, pb, a1, hc = h.uniform(2, 40), h.uniform(2, 40), h.uniform(.1, .5), h.uniform(.1, .22), h.choice([0, .3, 1, 5]), h.uniform(1.5, 4)
    H, r2, Gs, Qs, Gf, Qf, ae = h.uniform(2.2, 4.5), h.choice([1, .75]), h.choice([0, h.uniform(5, 60)]), h.uniform(0, 8), h.uniform(1, 12), h.uniform(2, 15), h.uniform(.05, .2)
    saisir(b, {13: fb, 14: fm, 15: t, 16: gm, 18: RG, 19: RQ, 20: lb, 21: pb, 22: a1, 23: hc, 25: H, 26: r2, 27: Gs, 28: Qs, 29: Gf, 30: Qf, 31: ae})
    fk = .55 * .8 * fb ** .7 * min(fm, 2 * fb) ** .3; fd = fk / 3 * 1000; e60 = hc / 2 * math.tan(math.pi / 6); r = min(.45, lb * pb / ((lb + min(a1, e60) + e60) * t)); be = max(1, min((1 + .3 * a1 / hc) * (1.5 - 1.1 * r), min(1.25 + a1 / 2 / hc, 1.5)))
    he = r2 * H; Nf = 1.35 * Gf + 1.5 * Qf; N1 = Nf + 1.35 * Gs + 1.5 * Qs; N2 = N1 + 1.35 * gm * t * H / 2; M = Nf * (t / 2 - ae / 3); e0 = he / 450; e1, e2 = max(M / N1 + e0, t / 20) / t, max(M / 2 / N2 + e0, t / 20) / t
    P1 = 1 - 2 * e1; u = (he / t * math.sqrt(fk / (1000 * fk)) - .063) / (.73 - 1.17 * e2); P2 = (1 - 2 * e2) * math.exp(-u * u / 2); T = lambda N, P: N / (P * t * fd) if P > .001 else math.inf
    return [(1.35 * RG + 1.5 * RQ) / (be * lb * pb * fd), (t - pb) / 2 / (t / 4), T(N1, P1), T(N2, P2), he / t / 15]


def portance(kp, pl, gam, D): q = kp * pl * 1000; return q / 1.4 / 1.2 + gam * D, q / 2.3 / 1.2 + gam * D


def cas_poteau(h, b):
    c1, c2, L, kf = h.choice([.2, .25, .3, .4, .6]), h.choice([.2, .25, .3, .5, .6]), h.uniform(2.2, 6), h.choice([1, .7]); n, o0 = h.choice([4, 6, 8]), h.choice([10, 14, 20]); o = o0 * h.choice([1, .85]); t, s, c, dc = h.choice([6, 8]), h.choice([.1, .2, .3]), h.randint(15, 40), h.randint(5, 60); fck = h.choice([20, 25, 30, 40]); x, cent, dense, na = h.choice(list(EXPO)), h.random() < .3, h.random() < .3, h.choice(list(NUANCES))
    G, Q, B, hf, rem, arm, As, pl, kp, gam = h.uniform(10, 300), h.uniform(10, 300), h.uniform(.7, 2.2), h.uniform(.25, .8), h.choice([0, .3]), h.random() < .5, h.uniform(200, 2000), h.uniform(.3, 1.5), h.uniform(.8, 1.2), 18
    saisir(b, {13: c1 * 1000, 14: c2 * 1000, 15: L, 16: kf, 18: n, 19: o0, 20: o, 21: t, 22: s * 1000, 23: c, 24: dc, 26: "C12/15", 27: fck, 28: x, 29: 100 if cent else 50, 30: "Oui" if dense else "Non", 32: na, 33: na, 35: G, 36: Q, 38: B, 39: hf, 40: hf + rem, 41: "Oui" if arm else "Non", 42: As, 43: pl, 44: kp, 45: gam})
    fyd = NUANCES[na][0] / 1.15; m = min(c1, c2); Ac = c1 * c2; A = n * math.pi * o * o / 4e6; pp = 25 * Ac * L; N, Ns = 1.35 * (G + pp) + 1.5 * Q, G + pp + Q; la = kf * L / (m / math.sqrt(12)); al = .86 / (1 + (la / 62) ** 2) if la <= 60 else (32 / la) ** 1.3
    k = (.75 + .5 * m) * (1 - 6 * A / Ac * (c + t + o / 2) / 1000 / m) if m < .5 else 1; NR = k * al * (Ac * fck / 1.5 + A * fyd) * 1000; W = B * B * (25 * hf + gam * rem); qu, qs = portance(kp, pl, gam, hf + rem); deb = (B - m) / 2; sg = N / B / B / 1000
    ts = N * (B - m) / 8 / (hf - .05) / fyd * 1000 / As if arm else math.sqrt(3 * sg / (.8 * .21 * fck ** (2 / 3) / 1.5)) / .85 * deb / hf
    return [N / NR, la / 120, s / min(.02 * o0, m, .4), enrobage(x, cent, dense, fck, t) / c, dc / c, (N + 1.35 * W) / B / B / qu, (Ns + W) / B / B / qs, ts]


def cas_filante(h, b):
    t, H, gm, G, Q, Gf, Qf = h.uniform(.2, .6), h.uniform(2, 9), h.uniform(16, 22), h.uniform(0, 40), h.uniform(0, 15), h.uniform(0, 12), h.uniform(0, 20); B, hf, rem, gf, fck, pl, kp, gam = t + h.choice([0, .1, .3, .6]), h.uniform(.2, .8), h.choice([0, .2, .5]), h.uniform(20, 25), h.choice([8, 12, 20]), h.uniform(.2, 1.2), h.uniform(.8, 1.1), h.uniform(16, 20); beton = h.random() < .5
    saisir(b, {13: t, 14: H, 15: gm, 16: G, 17: Q, 18: Gf, 19: Qf, 21: "Béton non armé" if beton else "Maçonnerie de moellons", 22: B, 23: hf, 24: hf + rem, 25: gf, 26: fck, 28: pl, 29: kp, 30: gam})
    P = G + Gf + gm * t * H + gf * B * hf + gam * (B - t) * rem; N, Ns = 1.35 * P + 1.5 * (Q + Qf), P + Q + Qf; qu, qs = portance(kp, pl, gam, hf + rem); a = (B - t) / 2
    ts = (math.sqrt(3 * N / B / 1000 / (.8 * .21 * fck ** (2 / 3) / 1.5)) / .85 if beton else math.sqrt(3)) * a / hf
    return [N / B / qu, Ns / B / qs, ts]


def lire(b, att):
    """Compare les taux de la synthèse, les conclusions de chaque ligne et la conclusion générale. att None : une donnée a été effacée."""
    s = next(f for f in b if f.title.endswith("Synthèse")); t = next(str(c.value) for r in s.iter_rows(min_col=1, max_col=1) for c in r if "CONCLUSION" in str(c.value)); e = []
    if att is None: return [(0. if t.startswith("PAS DE") else math.inf, f"donnée effacée : {t}")]
    for r, a in enumerate(att, 6):
        v = s[f"D{r}"].value; juste = isinstance(v, (int, float)) and v >= 0
        e.append((math.inf if not juste else abs(v - a) if a < 1e-9 else 0. if a == math.inf and v > 1 else abs(v / a - 1), f"D{r} : {v} contre {a:.6f}")); e.append((0. if s[f"E{r}"].value == ("OK" if a <= 1 else "NOK") else math.inf, f"E{r} : {s[f'E{r}'].value} contre un taux de {a:.6f}"))
    n = sum(a > 1 for a in att); return e + [(0. if (f": {n} vérification" in t if n else "NOK" not in t and t.startswith("CONCLUSION")) else math.inf, f"conclusion : {t}")]


# nom : programme, fichier publié, titre, corrections, tirage d'un cas, donnée effacée dans le premier cas
OUVRAGES = {
    "linteau": ("gen_linteau_ba.py", "calcdiag_classeur-linteau-beton.xlsx", "Vérification d'un linteau en béton armé existant", linteau, cas_linteau, "D21"),
    "mur": ("gen_mur_maconnerie.py", "calcdiag_classeur-mur-maconnerie.xlsx", "Vérification d'un mur porteur en maçonnerie ancienne", mur, cas_mur, "D13"),
    "poteau": ("gen_poteau_ba.py", "calcdiag_classeur-poteau-semelle.xlsx", "Vérification d'un poteau en béton armé existant et de sa semelle", poteau, cas_poteau, "D20"),
    "filante": ("gen_semelle_filante.py", "calcdiag_classeur-semelle-filante.xlsx", "Vérification d'une semelle filante sous un mur porteur", filante, cas_filante, "D19")}
