"""controle_linteau.py — contrôle du moteur « linteau » du site (linteau en béton armé sous un mur en maçonnerie). Lancé par controle_web.py.

Second programme, écrit séparément du JavaScript : efforts par formules fermées et intégration de la charge du mur, EN 1992-1-1:2004 (6.1, 6.2.2, 6.2.3, 8.4, 9.2), BAEL 91 (A.6.1,221) pour les barres lisses, EN 1996-1-1:2005 (6.1.3). Le premier cas est celui du classeur Verification_linteau_BA_EC2.xlsx.
"""
from __future__ import annotations

import math
import random

from moteur_web import node

CLASSEUR = dict(mode="repartie", L0=5.5, a=.35, b=.5, h=.6, d=.5495, n=6, phi=.024, phic=.006, br=2, s=.3, la=.32, crosse=0, fck=20, fyk=215, barre="lisse", tm=.5, hm=6.5, gm=18, decharge="triangle", g=0, q=0, PG=0, PQ=0, x=2.75, psi2=.3, matiere="connue", joint=False, fb=10, fm=1, fk=3.5, gM=2.5, Lt=2, Hp=3.5)


def moment(z, L, W, voute, p, P, xp):
    """Moment à l'abscisse z : mur (triangle symétrique ou charge uniforme, de poids W), charge uniforme p, charge P en xp."""
    m = p * z * (L - z) / 2 + P * (z * (L - xp) / L if z <= xp else xp * (L - z) / L)
    y = min(z, L - z)
    return m + (W * y / 2 - 2 * W * y ** 3 / (3 * L ** 2) if voute else W * z * (L - z) / (2 * L))


def linteau(c):
    al, cas = random.Random(15), [CLASSEUR]
    for i in range(400):
        h, L0, Lt = al.uniform(.15, .6), al.uniform(.6, 5), al.uniform(.6, 3)
        cas.append(dict(mode=al.choice(["repartie", "ponctuelle"]), L0=L0, a=al.uniform(.1, .5), b=al.uniform(.15, .5), h=h, d=h - al.uniform(.03, .06), n=al.randint(1, 8), phi=al.uniform(.008, .025), phi0=.026, phic=al.choice([0, .006, .008, .01]), br=2, s=al.uniform(.08, .4), la=al.uniform(.08, .5), crosse=al.randint(0, 1), fck=al.uniform(12, 45),
                        fyk=al.uniform(215, 500), barre=al.choice(["relief", "lisse", "inconnue"]), tm=al.uniform(.2, .6), hm=al.uniform(0, 8), gm=al.uniform(15, 25), decharge=al.choice(["triangle", "hauteur"]), g=al.uniform(0, 30), q=al.uniform(0, 30), PG=al.uniform(0, 30), PQ=al.uniform(0, 60), x=al.uniform(0, L0), psi2=.3,
                        matiere=al.choice(["brique", "pierre", "connue"]), joint=al.random() < .5, fb=al.uniform(5, 40), fm=al.uniform(.5, 10), fk=al.uniform(.5, 5), gM=al.uniform(1.5, 3), Lt=Lt, Hp=al.uniform(1.5, 3)))
    for i, (I, r) in enumerate(zip(cas, node("import * as m from './moteur-linteau.js'; const calc = I => { const r = m.verifier(I); return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), W: r.C.W, M: r.MEd, V: r.VEd }; };", cas))):
        L = I["L0"] + min(I["h"], I["a"])
        ht = L * math.sqrt(3) / 2
        voute = I["decharge"] == "triangle" and I["hm"] >= ht
        W = I["gm"] * I["tm"] * (L ** 2 * math.sqrt(3) / 4 if voute else L * I["hm"])
        p = 1.35 * (25 * I["b"] * I["h"] + I["g"]) + 1.5 * I["q"]
        P = 1.35 * I["PG"] + 1.5 * I["PQ"] if I["mode"] == "ponctuelle" else 0
        xp = I["x"] + (L - I["L0"]) / 2
        M = max(moment(L * j / 4000, L, 1.35 * W, voute, p, P, xp) for j in range(4001))
        V = (1.35 * W + p * L) / 2 + P * max(xp, L - xp) / L
        c.egal("maçonnerie portée", r["W"], W)
        c.egal("moment", r["M"], M, 2e-3)
        c.egal("tranchant", r["V"], V)
        # Flexion : équilibre cherché par dichotomie sur x
        As, d, b, fcd, fyd = I["n"] * math.pi * I["phi"] ** 2 / 4, I["d"], I["b"], I["fck"] / 1.5, I["fyk"] / 1.15
        lo, hi = 1e-6, d
        for _ in range(80):
            x = (lo + hi) / 2
            sig = min(fyd, 700 * (d - x) / x)
            lo, hi = (x, hi) if .8 * x * b * fcd < As * sig else (lo, x)
        c.egal("flexion", r["t"]["M"], M / (As * sig * (d - .4 * x) * 1000), 3e-3)
        # Tranchant : béton seul, ou cadres s'ils respectent le minimum
        k = min(2, 1 + math.sqrt(.2 / d))
        rho = min(.02, As / b / d)
        VRc = max(.12 * k * (100 * rho * I["fck"]) ** (1 / 3), .035 * k ** 1.5 * math.sqrt(I["fck"])) * b * d * 1000
        aw = I["br"] * math.pi * I["phic"] ** 2 / 4 / I["s"]
        comptes = aw / b >= .08 * math.sqrt(I["fck"]) / I["fyk"] and I["s"] <= .75 * d
        VRs = aw * .9 * d * fyd * 1000
        VRmax = b * .9 * d * .6 * (1 - I["fck"] / 250) * fcd * 1000 / 2.9
        c.egal("effort tranchant", r["t"]["V"], V / max(VRc, min(2.5 * VRs, VRmax) if comptes else 0))
        # Ancrage
        F = V / .9 if not comptes else V * min(2.5, max(1, V / VRs)) / 2
        s = F / As / 1000
        fbd = 2.25 * .7 * .3 * I["fck"] ** (2 / 3) / 1.5
        relief, lisse = I["phi"] * s / fbd / 4, 50 * I["phi"] * s * 1.15 / min(235, I["fyk"])
        droit = dict(relief=relief, lisse=lisse, inconnue=max(relief, lisse))[I["barre"]]
        lb = max(droit * (.7 if I["crosse"] else 1), .3 * I.get("phi0", I["phi"]) * fyd / fbd / 4, 10 * I.get("phi0", I["phi"]), .1)
        c.egal("ancrage", r["t"]["K"], max(lb / I["la"], s / fyd))
        # Mur sous l'appui
        fk = I["fk"] if I["matiere"] == "connue" else (.55 if I["matiere"] == "brique" else .45) * (.8 if I["joint"] else 1) * I["fb"] ** .7 * min(I["fm"], 2 * I["fb"]) ** .3
        fd = 1000 * fk / I["gM"] * min(1, .7 + 3 * I["tm"] * I["Lt"])
        pb = min(b, I["tm"])
        Ab = I["a"] * pb
        le = I["a"] + min(I["Hp"] / 2 / math.sqrt(3), I["Lt"] - I["a"])
        beta = 1 if I["matiere"] == "connue" else max(1, min(1.25, 1.5 - 1.1 * min(.45, Ab / le / I["tm"])))
        c.egal("mur sous l'appui", r["t"]["C"], V / (beta * Ab * fd))
        if i == 0:                                              # valeurs du classeur, calculées par LibreOffice le 27 décembre 2026
            for quoi, x, ref in (("W", r["W"], 133.4), ("MEd", r["M"], 218.9), ("VEd", r["V"], 119.6), ("flexion", r["t"]["M"], .8433), ("effort tranchant", r["t"]["V"], .8372)):
                c.egal("classeur, " + quoi, x, ref, 1e-3)
    return c.fin()
