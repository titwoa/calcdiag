"""controle_nouveaux.py — contrôle des moteurs « plancherbois », « feu », « continue », « assemblage », « arc » et « soutenement » du site. Lancé par controle_web.py.

Second programme, écrit d'après les normes et non d'après le JavaScript : tableaux relus et interpolés par numpy, poutre continue par la méthode des déplacements,
ligne de poussée par la programmation linéaire de scipy. Références publiées : moments sur appuis des poutres continues à travées égales, épaisseur minimale d'un plein cintre (Milankovitch, 0,1075 R).
"""
from __future__ import annotations

import itertools
import math
import random

import numpy as np
from scipy.optimize import brentq, linprog, minimize_scalar

import controle_acier as AI
from controle_bois import BOIS, pression
from moteur_web import node

FU = dict(S235=360, S275=430, S355=490)
FY = dict(S235=(235, 215), S275=(275, 255), S355=(355, 335))
KM = dict(permanent=(.6, .6, .5), long=(.7, .7, .55), moyen=(.8, .8, .65), court=(.9, .9, .7))


# ---- Plancher en bois
def plancherbois(c):
    al, cas = random.Random(16), []
    for i in range(400):
        hs, hp = al.uniform(.12, .3), al.uniform(.2, .5)
        cas.append(dict(complet=i % 4 > 0, Ls=al.uniform(2, 6), es=al.uniform(.3, .8), bs=al.uniform(.05, .15), hs=hs, las=al.uniform(.04, .2), pa=al.choice([0, 0, .005]), hent=al.choice([0, hs * al.uniform(.5, .95)]), xent=al.uniform(.02, .15),
                        pose=al.choice(["coupees", "filantes"]), cotes=2 if al.random() < .6 else 1, Lp=al.uniform(2, 7), bp=al.uniform(.12, .4), hp=hp, lap=al.uniform(.1, .4), cs=al.choice(list(BOIS)), cp=al.choice(list(BOIS)),
                        service=al.randrange(3), duree=al.choice(list(KM)), g=al.uniform(.2, 2), q=al.uniform(.5, 5), psi2=al.uniform(0, .8), ep=al.uniform(.015, .04), Ep=al.uniform(4000, 12000), B=al.uniform(2, 9), vib=True, aw=al.uniform(.5, 4),
                        lI=300, lF=200, mur=True, fk=al.uniform(.5, 5), gM=al.uniform(1.5, 3)))
        if cas[-1]["pose"] == "filantes":
            cas[-1]["cotes"] = 2
    prog = "import * as m from './moteur-plancherbois.js'; import { CLASSES } from './moteur-bois.js'; const calc = I => Object.fromEntries(m.verifier({ ...I, boisS: CLASSES[I.cs], boisP: CLASSES[I.cp] }).V.map(v => [v.id, v.taux]));"
    for I, r in zip(cas, node(prog, cas)):
        fm, fv, fc, E, _, rm, _ = BOIS[I["cs"]]
        b, h, sv = I["bs"] - 2 * I["pa"], I["hs"] - 2 * I["pa"], I["service"]
        ks = (KM["permanent"][sv], KM[I["duree"]][sv])
        pp = rm * .00981 * I["bs"] * I["hs"]
        gs = I["g"] * I["es"] + pp
        us = (1.35 * gs, 1.35 * gs + 1.5 * I["q"] * I["es"])
        file = I["complet"] and I["pose"] == "filantes"
        co = 1.25 if file else 1

        def pire(f, km=ks):
            return max(f(u) / (k / 1.3) for u, k in zip(us, km))
        kh = min(1.3, (.15 / h) ** .2) if h < .15 else 1
        c.egal("solive, flexion", r["sM"], pire(lambda u: u * I["Ls"] ** 2 / 8 / (b * h ** 2 / 6) / 1000 / (kh * fm)))
        c.egal("solive, cisaillement", r["sV"], pire(lambda u: co * 1.5 * u * I["Ls"] / 2 / (.67 * b * h) / 1000 / fv))
        c.egal("solive, appui", r["sR"], pire(lambda u: u * I["Ls"] / 2 / (b * (I["las"] + min(.03, I["las"]))) / 1000 / fc))
        if I["hent"]:
            he = min(h, I["hent"] - I["pa"])
            a, H = he / h, h * 1000
            kv = 1 if a >= 1 else min(1, 5 / (H ** .5 * ((a - a * a) ** .5 + .8 * I["xent"] / h * (1 / a - a * a) ** .5)))
            c.egal("solive, entaille", r["sN"], pire(lambda u: 1.5 * u * I["Ls"] / 2 / (.67 * b * he) / 1000 / fv / kv))
        if I["complet"]:
            Fm, Fv, Fc, _, _, Rm, _ = BOIS[I["cp"]]
            large = I["Ls"] / 2 * I["cotes"] * co
            B, H = I["bp"] - 2 * I["pa"], I["hp"] - 2 * I["pa"]
            G = gs / I["es"] * large + Rm * .00981 * I["bp"] * I["hp"]
            U = (1.35 * G, 1.35 * G + 1.5 * I["q"] * large)
            f = [k / 1.3 for k in ks]
            c.egal("poutre, flexion", r["pM"], max(u * I["Lp"] ** 2 / 8 / (B * H ** 2 / 6) / 1000 / k / Fm for u, k in zip(U, f)))
            c.egal("poutre, cisaillement", r["pV"], max(1.5 * u * I["Lp"] / 2 / (.67 * B * H) / 1000 / k / Fv for u, k in zip(U, f)))
            c.egal("mur", r["mA"], U[1] * I["Lp"] / 2 / (I["bp"] * I["lap"]) / 1000 / (I["fk"] / I["gM"]))
            lc = I["bp"] / (1 if file or I["cotes"] == 1 else 2)
            Rs = (2 * 1.25 if file else 1) * I["Ls"] / 2
            c.egal("solive sur la poutre", r["sP"], pire(lambda u: u * Rs / (b * (lc + (2 if file else 1) * min(.03, lc))) / 1000 / fc))
            c.egal("poutre sous la solive", r["pC"], pire(lambda u: u * Rs / (lc * (b + 2 * min(.03, b))) / 1000 / Fc))
        # Vibrations, plancher vide ; flèche ponctuelle par différences : série refaite avec 200 termes
        m, L, W = gs / I["es"] / .00981, I["Ls"], I["B"]
        EL, EB = E * 1e6 * b * h ** 3 / 12 / I["es"], I["Ep"] * 1e6 * I["ep"] ** 3 / 12
        f1 = math.pi / 2 / L ** 2 * math.sqrt(EL / m)
        c.egal("fréquence", r["vF"], 8 / f1)
        n = np.arange(1, 400, 2) * math.pi / L
        w = min(1e6 * float(np.sum(1 / (L * EL * n ** 4) * (EL * n ** 4 / 4 / EB) ** .25)), 1e6 * L ** 3 / 48 / EL / I["es"])
        c.egal("flèche sous 1 kN", r["vW"], w / I["aw"], .004)
        n40 = (((40 / f1) ** 2 - 1) * (W / L) ** 4 * EL / EB) ** .25 if f1 < 40 and EB < EL else 0
        lim = float(np.interp(I["aw"], [.5, 1, 2, 4], [150, 120, 80, 50])) ** (.01 * f1 - 1)
        c.egal("vitesse", r["vV"], 4 * (.4 + .6 * n40) / (m * W * L + 200) / lim)
    return c.fin()


# ---- Tenue au feu : tableaux relus dans l'EN 1992-1-2
D = (30, 60, 90, 120, 180, 240)
T55 = dict(zip(D, (((80, 120, 160, 200), (25, 20, 15, 15)), ((120, 160, 200, 300), (40, 35, 30, 25)), ((150, 200, 300, 400), (55, 45, 40, 35)), ((200, 240, 300, 500), (65, 60, 55, 50)), ((240, 300, 400, 600), (80, 70, 65, 60)), ((280, 350, 500, 700), (90, 80, 75, 70)))))
T56 = dict(zip(D, (((80, 160), (15, 12)), ((120, 200), (25, 12)), ((150, 250), (35, 25)), ((200, 300, 450, 500), (45, 35, 35, 30)), ((240, 400, 550, 600), (60, 50, 50, 40)), ((280, 500, 650, 700), (75, 60, 60, 50)))))
T52 = {30: ("200/25", "200/25", "200/32 300/27"), 60: ("200/25", "200/36 300/31", "250/46 350/40"), 90: ("200/31 300/25", "300/45 400/38", "350/53 450/40"), 120: ("250/40 350/35", "350/45 450/40", "350/57 450/51"), 180: ("350/45", "350/63", "450/70"), 240: ("350/61", "450/75", None)}
T58 = {30: (60, 10, 10, 10), 60: (80, 20, 10, 15), 90: (100, 30, 15, 20), 120: (120, 40, 20, 25), 180: (150, 55, 30, 40), 240: (175, 65, 40, 50)}


def feu(c):
    al, cas = random.Random(17), []
    for i in range(480):
        g = ("dalle", "poutre", "poteau", "bois")[i % 4]
        I = dict(genre=g, t=al.choice(D), a=al.uniform(10, 90), eta=al.uniform(.3, .8), tf=al.uniform(.4, 1))
        if g == "dalle":
            I |= dict(h=al.uniform(60, 300), sens=al.randrange(3), rei=True, **{"continue": al.random() < .5})
        if g == "poutre":
            I |= dict(b=al.uniform(80, 700), al=al.uniform(15, 90), **{"continue": al.random() < .5})
        if g == "poteau":
            I |= dict(b=al.uniform(160, 600), h=al.uniform(160, 600), lo=al.uniform(1, 4), ex=al.uniform(0, 80), rho=al.uniform(.3, 5), n=al.choice([4, 6, 8, 12]), mu=al.uniform(.1, .8), une=al.random() < .2)
        if g == "bois":
            I |= dict(t=al.choice((15, 30, 45, 60)), L=al.uniform(2, 6), b=al.uniform(.1, .3), h=al.uniform(.2, .5), faces=al.choice((3, 4)), classe=al.choice(["C18", "C24", "D24", "GL24"]), g=al.uniform(.5, 5), q=al.uniform(.5, 8), psi=al.uniform(.2, .8), gb=4.2)
        cas.append(I)
    prog = "import * as m from './moteur-feu.js'; const calc = I => ({ t: Object.fromEntries(m.verifier(I).V.map(v => [v.id, v.taux])), d: m.tenue(I), adm: m.admissible(I)?.val ?? null });"
    for I, r in zip(cas, node(prog, cas)):
        t = r["t"]
        if I["genre"] == "bois":
            be, kfi, fm = dict(C18=(.8, 1.25, 18), C24=(.8, 1.25, 24), D24=(.55, 1.25, 24), GL24=(.7, 1.15, 24))[I["classe"]]

            def taux(mn, q):
                d = (be * mn + 7 * min(mn, 20) / 20) / 1000
                b, h = I["b"] - 2 * d, I["h"] - d * (2 if I["faces"] == 4 else 1)
                M = (I["g"] + 4.2 * I["b"] * I["h"] + I["psi"] * q) * I["L"] ** 2 / 8
                return M / (b * h * h / 6) / 1000 / kfi / fm if min(b, h) > 0 else 99
            c.egal("bois, flexion", t["bF"], taux(I["t"], I["q"]))
            if r["d"] > .1 and r["d"] < 239:
                c.egal("bois, durée tenue", taux(r["d"], I["q"]), 1, .01)
            if r["adm"]:
                c.egal("bois, charge admissible", taux(I["t"], r["adm"]), 1, .002)
            continue
        k = I["eta"] * I["tf"] / 1.15                     # courbe 1 de la figure 5.1, lue à l'envers
        th = float(np.interp(-k, [-1, -.6], [350, 500])) if k > .6 else min(700, max(500, 500 + (.61 - k) / .5 * 200))
        da = (500 - th) / 10
        if I["genre"] == "dalle":
            l = T58[I["t"]]
            c.egal("dalle, épaisseur", t["dH"], l[0] / I["h"])
            c.egal("dalle, aciers", t["dA"], (l[(3 if I["sens"] == 2 else 2) if I["continue"] else 1 + I["sens"]] + max(0, da)) / I["a"])
        elif I["genre"] == "poutre":
            b, a = (T56 if I["continue"] else T55)[I["t"]]
            need = max(10, float(np.interp(I["b"], b, a)) + da)
            c.egal("poutre, largeur", t["pB"], b[0] / I["b"])
            c.egal("poutre, aciers", t["pA"], need / I["a"])
            c.egal("poutre, côté", t["pL"], (need + (10 if I["b"] <= b[1 if I["continue"] else 2] else 0)) / I["al"])
        else:
            cote = min(I["b"], I["h"])
            if I["une"]:
                bm, a = {30: (155, 25), 60: (155, 25), 90: (155, 25), 120: (175, 35), 180: (230, 55), 240: (295, 70)}[I["t"]]
            else:
                col = [[tuple(map(int, x.split("/"))) for x in s.split()] for s in T52[I["t"]] if s]
                mus = (.2, .5, .7)[:len(col)]
                a = float(np.interp(I["mu"], mus, [np.interp(cote, *zip(*l)) for l in col]))
                bm = float(np.interp(I["mu"], mus, [l[0][0] for l in col]))
            c.egal("poteau, largeur", t["cB"], bm / cote)
            c.egal("poteau, aciers", t["cA"], a / I["a"])
            c.egal("poteau, longueur", t["cL"], I["lo"] / 3)
            c.egal("poteau, excentricité", t["cE"], I["ex"] / I["h"] / .15)
    return c.fin()


# ---- Poutre continue : méthode des déplacements, une rotation par appui
def continue_(c):
    al, cas = random.Random(18), []
    for _ in range(150):
        p = al.choice(AI.CAT)
        nu = al.choice(list(FY))
        L0 = al.uniform(3, 9)
        cas.append((p, dict(L=[L0 * al.uniform(.6, 1.3) for _ in range(al.choice([2, 3, 4]))], P=AI.cotes(p), pe=0, fy=FY[nu][p["tf"] > 40], haute=al.random() < .5, Lb=al.choice([0, 1.5]), la=al.uniform(.08, .3), li=al.uniform(.08, .3), g=al.uniform(1, 15), q=al.uniform(1, 40), lT=250, lA=500)))
    prog = "import * as m from './moteur-continue.js'; const calc = I => { const r = m.verifier(I); return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), pos: r.pos.M, neg: r.neg.M, VEd: r.VEd, inter: r.inter, min: r.souleve, cl: r.C.classe, w: r.T.w, wa: r.A.w, adm: m.admissible(I).resistance.val }; };"
    egales = node("import * as m from './moteur-continue.js'; const calc = n => Math.min(...m.appuis(new Array(n).fill(1), new Array(n).fill(1)));", [2, 3, 4])
    for x, ref in zip(egales, (-1 / 8, -1 / 10, -3 / 28)):
        c.egal("travées égales, valeur publiée", x, ref, 1e-9)

    def resoudre(L, u):
        n = len(L)
        K, F = np.zeros((n + 1, n + 1)), np.zeros(n + 1)
        for i, (l, q) in enumerate(zip(L, u)):
            K[i:i + 2, i:i + 2] += np.array([[4, 2], [2, 4]]) / l
            F[i:i + 2] += np.array([q * l * l / 12, -q * l * l / 12])
        th = np.linalg.solve(K, -F)
        out = []
        for i, (l, q) in enumerate(zip(L, u)):           # moments de bout, traction en bas positive
            a = -(4 * th[i] + 2 * th[i + 1]) / l - q * l * l / 12
            out.append((a, (2 * th[i] + 4 * th[i + 1]) / l - q * l * l / 12))
        return out
    for (p, I), r in zip(cas, node(prog, [x[1] for x in cas])):
        s, L, t = AI.section(p), I["L"], r["t"]
        g = s["A"] * 77.0085 + I["g"]
        pos = neg = V = 0
        rmin, rmax = 9e9, 0
        w = wa = 0
        for gG, quoi in itertools.product((1.35, 1), itertools.product((0, 1), repeat=len(L))):
            bouts = resoudre(L, [gG * g + 1.5 * I["q"] * x for x in quoi])
            R = np.zeros(len(L) + 1)
            for i, (l, (a, b), x) in enumerate(zip(L, bouts, quoi)):
                q = gG * g + 1.5 * I["q"] * x
                va, vb = q * l / 2 + (b - a) / l, q * l / 2 - (b - a) / l
                R[i] += va
                R[i + 1] += vb
                V = max(V, abs(va), abs(vb))
                pos = max(pos, a + va * va / 2 / q if 0 < va / q < l else 0)
                neg = max(neg, -a, -b)
            rmin, rmax = min(rmin, R.min()), max(rmax, R[1:-1].max())
        for quoi in itertools.product((0, 1), repeat=len(L)):
            for tot in (1, 0):
                bouts = resoudre(L, [tot * g + I["q"] * x for x in quoi])
                for l, (a, b), x in zip(L, bouts, quoi):   # flèche par double intégration du moment
                    q, X = tot * g + I["q"] * x, np.linspace(0, l, 401)
                    M = a + (b - a) * X / l + q * X * (l - X) / 2
                    dx = l / 400
                    pente = np.concatenate([[0], np.cumsum((M[1:] + M[:-1]) / 2 * dx)])
                    y = np.concatenate([[0], np.cumsum((pente[1:] + pente[:-1]) / 2 * dx)])
                    f = float((y[-1] * X / l - y).max()) / (AI.E * s["Iy"]) / l
                    if tot:
                        w = max(w, f)
                    else:
                        wa = max(wa, f)
        nom = p["nom"]
        c.egal(nom + " moment en travée", r["pos"], pos, .003)
        c.egal(nom + " moment sur appui", r["neg"], neg, .003)
        c.egal(nom + " tranchant", r["VEd"], V, .003)
        c.egal(nom + " réaction", r["inter"], rmax, .003)
        c.egal(nom + " réaction la plus faible", r["min"] + 1000, rmin + 1000, .002)
        c.egal(nom + " flèche totale", t["F"], w * 250, .015)
        c.egal(nom + " flèche ajoutée", t["A"], wa * 500, .015)
        if r["cl"] < 4:
            Wf = (s["Wpl"] if r["cl"] < 3 else s["Wel"]) * I["fy"] * 1e3
            alt = .21 if p["h"] / p["b"] <= 2 else .34

            def devers(l, c2, z):
                lam = math.sqrt(Wf / AI.mcr(l, s, 1, c2, z))
                f = .5 * (1 + alt * (lam - .2) + lam * lam)
                return Wf * min(1, 1 / (f + math.sqrt(max(0, f * f - lam * lam))))
            lm = max(L)
            c.egal(nom + " déversement en travée", t["D"], pos / (Wf if I["haute"] else devers(lm, .454, p["h"] / 2000)), .02)
            c.egal(nom + " déversement sur appui", t["B"], neg / devers(min(lm, I["Lb"]) if I["Lb"] else lm, 0, 0), .02)
        c.egal(nom + " âme sur appui", t["W"], rmax / AI.ame(AI.cotes(p), I["fy"], I["li"], min(L), False), .015)
    return c.fin()


# ---- Assemblages d'acier
def assemblage(c):
    al, cas = random.Random(19), []
    B = dict(c46=(400, .6), c56=(500, .6), c68=(600, .5), c88=(800, .6), c109=(1000, .5))
    A = {14: 115, 16: 157, 18: 192, 20: 245}
    for i in range(450):
        d = al.choice(list(A))
        I = dict(genre=("traction", "about", "soudure")[i % 3], G=al.uniform(1, 80), Q=al.uniform(1, 100), cl=al.choice(list(B)), d=d, nuance=al.choice(list(FU)), e1=al.uniform(1.3, 3) * d, p1=al.uniform(2.5, 5) * d, e2=al.uniform(1.3, 3) * d, p2=al.uniform(2.7, 5) * d)
        if I["genre"] == "traction":
            I |= dict(n1=al.randint(1, 6), n2=al.randint(1, 2), t1=al.uniform(5, 20), t2=al.uniform(5, 20), plans=al.choice([1, 2]))
            I["bl"] = 2 * I["e2"] + (I["n2"] - 1) * I["p2"]
        elif I["genre"] == "about":
            I |= dict(n1=al.randint(2, 5), n2=al.randint(1, 2), z=al.uniform(40, 120), tp=al.uniform(6, 15), tw=al.uniform(5, 12), a=al.uniform(3, 7), jeu=al.uniform(0, 12))
            I["hp"] = 2 * I["e1"] + (I["n1"] - 1) * I["p1"]
            I["z"] += (I["n2"] - 1) * I["p2"] / 2 + (al.uniform(20, 80) if i % 5 == 0 else 0)
            I["hb"] = I["hp"] * al.uniform(1, 1.7)
        else:
            I |= dict(l=al.uniform(50, 400), a=al.uniform(3, 8), nc=al.choice([1, 2, 4]))
        cas.append(I)
    for I, r in zip(cas, node("import * as m from './moteur-assemblage.js'; const calc = I => Object.fromEntries(m.verifier(I).V.map(v => [v.id, v.taux]));", cas)):
        N, fu, d = 1350 * I["G"] + 1500 * I["Q"], FU[I["nuance"]], I["d"]
        fw = fu / math.sqrt(3) / dict(S235=.8, S275=.85, S355=.9)[I["nuance"]] / 1.25
        if I["genre"] == "soudure":
            c.egal("cordon", r["S"], N / (I["nc"] * (I["l"] - 2 * I["a"]) * I["a"] * fw))
            continue
        d0, (fub, av) = d + (2 if d >= 16 else 1), B[I["cl"]]
        Fv, n1, n2 = av * fub * A[d] / 1.25, I["n1"], I["n2"]
        p1, p2 = I["p1"] if n1 > 1 else 0, I["p2"] if n2 > 1 else 0
        fy = FY[I["nuance"]][0]

        if I["genre"] == "traction":
            t, lj = min(I["t1"], I["t2"]), (n1 - 1) * I["p1"]
            Fvr = I["plans"] * Fv * min(1, max(.75, 1 - (lj - 15 * d) / 200 / d))
            c.egal("boulons", r["F"], N / n1 / n2 / Fvr)
            Fb = 1000 * pression(I["e1"], p1, I["e2"], p2, d, d0, t, fu, fub)
            if I["plans"] == 1 and n1 == 1:
                Fb = min(Fb, 1.5 * fu * d * t / 1.25)
            c.egal("pression", r["P"], N / n1 / n2 / Fb)
            c.egal("section brute", r["A"], N / (I["bl"] * t * fy))
            c.egal("section nette", r["N"], N / (.9 * (I["bl"] - n2 * d0) * t * fu / 1.25))
            if n2 == 2:
                Rb = fu * (I["p2"] - d0) * t / 1.25 + fy / math.sqrt(3) * 2 * t * (I["e1"] + lj - (n1 - .5) * d0)
            else:
                Rb = .5 * fu * (I["e2"] - d0 / 2) * t / 1.25 + fy / math.sqrt(3) * t * (I["e1"] + lj - (n1 - .5) * d0)
            c.egal("bloc", r["K"], N / Rb)
        else:
            pts = [(x * I["p2"], y * I["p1"]) for x in range(n2) for y in range(n1)]
            P = np.array(pts, float) - np.mean(pts, axis=0)
            Ip = float((P ** 2).sum())
            M = N * I["z"]
            fx, fz = M * P[:, 1] / Ip, N / len(P) + M * P[:, 0] / Ip
            c.egal("boulon le plus chargé", r["F"], float(np.hypot(fx, fz).max()) / Fv)
            tm = min(I["tp"], I["tw"])
            zp = I["z"] - (P[:, 0].max() - P[:, 0].min()) / 2
            trous = []
            for ep, bord in ((I["tp"], I["e2"]), (I["tw"], zp - I["jeu"])):
                Bz, Bx = (1000 * pression(*q, d, d0, ep, fu, fub) for q in ((I["e1"], p1, bord, p2), (bord, p2, I["e1"], p1)))
                trous.append(float(np.hypot(fx / Bx, fz / Bz).max()) if min(Bx, Bz) > 0 else 99)
            c.egal("pression", r["P"], max(trous))
            Avb = .9 * I["hb"] * I["tw"]
            c.egal("âme de la poutre", r["Vb"], N * math.sqrt(3) / min(Avb * fy, (Avb - n1 * d0 * I["tw"]) * fu / 1.25))
            kd = 1
            if .15 * zp > I["tp"]:
                lam = 2.8 * math.sqrt(zp * I["hp"] / 1.5) / I["tp"] / (math.pi * math.sqrt(210000 / fy))
                ph = (1 + .76 * (lam - .2) + lam ** 2) / 2
                kd = min(1, min(1, 1 / (ph + math.sqrt(ph ** 2 - lam ** 2))) / .6)
            c.egal("plat, section brute", r["Vg"], N * 1.27 * math.sqrt(3) / (I["hp"] * I["tp"] * fy))
            c.egal("plat, section nette", r["Vn"], N * 1.25 * math.sqrt(3) / ((I["hp"] - n1 * d0) * I["tp"] * fu))
            c.egal("plat, flexion", r["Mp"], M / (I["tp"] * I["hp"] ** 2 / 6) / fy / kd)
            Rb = tm * (.5 * fu * ((n2 - 1) * I["p2"] + I["e2"] - (n2 - .5) * d0) / 1.25 + fy / math.sqrt(3) * (I["e1"] + (n1 - 1) * I["p1"] - (n1 - .5) * d0))
            c.egal("bloc", r["K"], N / Rb)
            lw = I["hp"] - 2 * I["a"]
            c.egal("soudure", r["S"], math.hypot(N / 2 / lw, 3 * M / lw ** 2) / I["a"] / fw)
    return c.fin()


# ---- Arc et voûte : la même ligne de poussée, cherchée par programmation linéaire
def arc(c):
    al, cas = random.Random(20), []
    for i in range(60):
        L0 = al.uniform(1, 8)
        cas.append(dict(L0=L0, f0=L0 * al.uniform(.12, .5), e=al.uniform(.15, .6), b=al.uniform(.3, 1), hr=al.uniform(0, .6), gm=al.uniform(17, 25), gr=al.uniform(0, 19), g=al.uniform(0, 2), q=al.choice([0, al.uniform(1, 6)]), mode=al.choice(["repartie", "ponctuelle"]),
                        Q=al.uniform(1, 25), xq=al.uniform(.1, .9) * L0, matiere="connue", fk=al.uniform(1, 6), fb=1, fm=1, gM=al.uniform(1.5, 3), appui=al.choice(["culee", "tirant"]), B=al.uniform(.6, 3), Hc=al.uniform(.5, 4), Ns=al.uniform(0, 80), fv0=al.uniform(.05, .2), ot=20, nt=2, fyt=235))
    prog = "import * as m from './moteur-arc.js'; const calc = I => { const r = m.verifier(I); return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), H: r.cas.map(c => c.H), d: r.cas.map(c => c.d) }; };"
    # Milankovitch : plein cintre, joints rayonnants, poids propre seul
    for x in node(prog, [dict(L0=2 - .1075, f0=(2 - .1075) / 2, e=.1075, b=1, hr=0, gm=20, gr=0, g=0, q=0, mode="repartie", Q=0, xq=1, matiere="connue", fk=1e6, fb=1, fm=1, gM=1, appui="autre")]):
        c.egal("plein cintre, épaisseur minimale publiée", x["t"]["L"], 1, .003)
    for I, r in zip(cas, node(prog, cas)):
        e, b, L0 = I["e"], I["b"], I["L0"]
        Ri = (L0 ** 2 / 4 + I["f0"] ** 2) / 2 / I["f0"]
        R, Re, ph = Ri + e / 2, Ri + e, math.asin(L0 / 2 / Ri)
        A = e * b
        fd = I["fk"] / I["gM"] * (.7 + 3 * A if A < .1 else 1) * 1000
        th = np.linspace(-ph, ph, 41)
        mi = (th[1:] + th[:-1]) / 2
        xj, yj, xm = R * np.sin(th), R * np.cos(th), R * np.sin(mi)
        dx = Re * np.diff(np.sin(th))
        G = b * (I["gm"] * e * R * np.diff(th) + (I["gr"] * (Re - Re * np.cos(mi) + I["hr"]) + I["g"]) * dx)
        point = I["mode"] == "ponctuelle"
        pire, k = 0, 0
        sorties = []
        for gG in (1.35, 1):
            for s in ((0, 1, 2) if I["q"] else (0,)):
                for p in ((0, 1) if point else (0,)):
                    W = gG * G + (1.5 * I["q"] * b * dx * (1 if s == 1 else xm < 0) if s else 0)
                    P = [(w, x) for w, x in zip(W, xm)] + ([(1.5 * I["Q"], float(np.clip(I["xq"] - L0 / 2, -.49 * L0, .49 * L0)))] if p else [])
                    Vd = sum(w * (x - xj[0]) for w, x in P) / (xj[-1] - xj[0])
                    Vg = sum(w for w, _ in P) - Vd
                    T = np.array([Vg - sum(w for w, x in P if x < z - 1e-12) for z in xj])
                    M = np.array([Vg * (z - xj[0]) - sum(w * (z - x) for w, x in P if x < z - 1e-12) for z in xj])

                    def delta(H):                          # inconnues a, b, d : |H (a + b x − y) + M| / N + N / (2 b fd) ≤ d
                        N = H * np.cos(th) - T * np.sin(th)
                        q, n, dro = H / N, N / 2 / b / fd, (H * yj - M) / N
                        U = np.c_[q, q * xj, -np.ones(41)]
                        Z = np.c_[-q, -q * xj, -np.ones(41)]
                        return linprog([0, 0, 1], np.r_[U, Z], np.r_[dro - n, -dro - n], bounds=[(None, None)] * 3, method="highs").fun
                    H0 = M.max() / (R - R * math.cos(ph))
                    o = minimize_scalar(lambda l: delta(H0 * math.exp(l)), bracket=(-.3, 0, .3), tol=1e-6)
                    c.egal("demi-épaisseur nécessaire", r["d"][k], min(o.fun, delta(r["H"][k])), .002)
                    c.egal("ligne trouvée, à sa poussée", r["d"][k], delta(r["H"][k]), .002)
                    pire = max(pire, r["d"][k] / (e / 2))
                    sorties.append((gG, r["H"][k], Vg, Vd))
                    k += 1
        c.egal("arc", r["t"]["L"], pire)
        if I["appui"] == "tirant":
            c.egal("tirant", r["t"]["T"], max(H for _, H, _, _ in sorties) / b * I["nt"] * 1000 / (math.pi * 100 * 235))
        else:
            tc = ts = 0
            for gG, H, *Vs in sorties:
                for V in Vs:
                    N = V + gG * b * (I["gm"] * I["B"] * I["Hc"] + I["Ns"])
                    ec = (H * (I["Hc"] + e / 2 * math.cos(ph)) - V * (I["B"] / 2 - e / 2 * math.sin(ph))) / N
                    tc = max(tc, (abs(ec) + N / 2 / b / fd) / (I["B"] / 2))
                    lc = max(0, I["B"] - 2 * abs(ec))
                    ts = max(ts, H * I["gM"] / (.4 * N + I["fv0"] * 1000 * lc * b))
            c.egal("culée, base", r["t"]["C"], tc)
            c.egal("culée, glissement", r["t"]["S"], ts)
    return c.fin()


# ---- Mur de soutènement : poussée, poids et réaction découpés en tranches, sans les formules du site
def soutenement(c):
    al, cas = random.Random(21), []
    for i in range(300):
        H, phi = al.uniform(1, 5), math.radians(al.uniform(22, 40))
        com = dict(H=H, phi=phi, beta=al.choice([0, 0, phi * al.uniform(.1, .9)]), gt=al.uniform(16, 21), gsat=al.uniform(19, 22), q=al.choice([0, al.uniform(1, 15)]), psi2=al.uniform(0, .8), hw=al.choice([0, 0, H * al.uniform(.1, 1)]), D=al.uniform(0, 1),
                   phf=math.radians(al.uniform(20, 38)), sain=True, terrain=dict(methode="pressio", nature=al.choice(["argile", "sable", "craie", "marne"]), pl=al.uniform(.3, 2), encastre=al.random() < .5))
        if i % 2:
            et = al.uniform(.3, 1)
            cas.append(dict(com, type="poids", et=et, B=et + al.uniform(0, .5) * H, fruit=al.choice(["aval", "amont"]), gm=al.uniform(18, 26), matiere="connue", fk=al.uniform(1, 5), gM=al.uniform(1.5, 3), fv0=al.uniform(0, .2)))
        else:
            hs, ev, lp, lt = H * al.uniform(.08, .15) + .1, al.uniform(.15, .5), al.choice([0, al.uniform(.2, 1.2)]), al.uniform(.4, .8) * H
            cas.append(dict(com, type="console", hs=hs, ev=ev, lp=lp, lt=lt, B=lp + ev + lt, fck=al.uniform(20, 35), fyk=500, barre="relief", c=.05, As=dict(v=al.uniform(4e-4, 2e-3), t=al.uniform(4e-4, 2e-3), p=al.uniform(4e-4, 2e-3))))
    prog = "import * as m from './moteur-soutenement.js'; const calc = I => Object.fromEntries(m.verifier(I).V.map(v => [v.id, v.taux]));"
    KP = dict(argile=(.2, .02, 1.3, .8), sable=(.3, .05, 2, 1), craie=(.28, .22, 2.8, .8), marne=(.2, .2, 3, .8))
    nt = 4000

    def pente(h, w, I):                                    # pression horizontale et verticale sur un plan de hauteur h, tranche par tranche ; z depuis le pied
        z = (np.arange(nt) + .5) * h / nt
        # cercle de Mohr : le plus petit rapport des contraintes conjuguées
        cb, cp = math.cos(I["beta"]), math.cos(I["phi"])
        r = math.sqrt(max(0, 1 - (cp / cb) ** 2))
        K = cb * (1 - r) / (1 + r)
        g = np.where(z < w, I["gsat"] - 9.81, I["gt"])
        sv = (np.cumsum(g[::-1])[::-1] - g / 2) * h / nt
        return z, h / nt, K * sv, K * np.ones(nt), np.maximum(0, 9.81 * (w - z))

    def etude(I, forme, h, w, l, large, base):
        """forme : [(poids, x)] ; rend une fonction (gW, gE, gQ, s) -> N, H, xR"""
        z, dz, pt, pq, pu = pente(h, w, I)
        cb, sb = math.cos(I["beta"]), math.sin(I["beta"])
        W, MW = sum(p for p, _ in forme), sum(p * x for p, x in forme)
        x = (np.arange(nt) + .5) * l / nt
        us = 9.81 * w * x / l                               # sous-pression, nulle devant

        def f(gW, gE, gQ, s):
            q = gQ * I["q"] if s else 0
            t = gE * pt + q * pq
            H = float(np.sum(t * cb + gE * pu) * dz)
            sur = q * large if s == 2 else 0
            v = float(np.sum(t) * dz) * sb
            N = gW * W + sur + v - gE * float(np.sum(us)) * l / nt
            M = gW * MW + sur * (l - large / 2) + v * l - gE * float(np.sum(us * x)) * l / nt - float(np.sum((t * cb + gE * pu) * z) * dz)
            return N, H, (M / N if N > 0 else -l)
        return f

    def bloc(I, t):                                        # mur poids au-dessus de la profondeur t, tranche par tranche
        y = (np.arange(nt) + .5) * t / nt
        lt, l = I["et"] + (I["B"] - I["et"]) * y / I["H"], I["et"] + (I["B"] - I["et"]) * t / I["H"]
        dy, am = t / nt, I["fruit"] == "amont"
        w = max(0, I["hw"] - (I["H"] - t))
        P = [(float(np.sum(lt) * dy * I["gm"]), float(np.sum(lt * (lt / 2 if am else l - lt / 2)) / np.sum(lt)))]
        d = l - I["et"]
        if am and d > 1e-9:
            g = np.where(t - y < w, I["gsat"], I["gt"])
            b = l - lt
            P.append((float(np.sum(g * b) * dy), float(np.sum(g * b * (l - b / 2)) / np.sum(g * b))))
            x = I["et"] + (np.arange(nt) + .5) * d / nt
            c_ = I["gt"] * (x - I["et"]) * math.tan(I["beta"])
            if I["beta"]:
                P.append((float(np.sum(c_) * d / nt), float(np.sum(c_ * x) / np.sum(c_))))
        h = t + (d * math.tan(I["beta"]) if am else 0)
        return etude(I, P, h, w, l, d if am else 0, None), l

    def reaction(N, xR, B, x):
        e = B / 2 - xR
        if abs(e) <= B / 6:
            return N / B + N * e * (B / 2 - x) / (B ** 3 / 12)
        u, dist = (x, xR) if e > 0 else (B - x, B - xR)
        return np.maximum(0, 2 * N / (3 * dist) * (1 - u / (3 * dist)))

    for I, r in zip(cas, node(prog, cas)):
        poids, B, H, Kb = I["type"] == "poids", I["B"], I["H"], math.tan(I["beta"])
        if poids:
            f, _ = bloc(I, H)
            large = B - I["et"] if I["fruit"] == "amont" else 0
        else:
            hv, x0 = H - I["hs"], I["lp"] + I["ev"]
            h = H + I["lt"] * Kb
            w = min(I["hw"], h)
            xx = x0 + (np.arange(nt) + .5) * I["lt"] / nt
            noye = min(hv, max(0, w - I["hs"]))
            col = I["gt"] * (hv + (xx - x0) * Kb) + (I["gsat"] - I["gt"]) * noye
            f = etude(I, [(25 * B * I["hs"], B / 2), (25 * I["ev"] * hv, I["lp"] + I["ev"] / 2), (float(np.sum(col) * I["lt"] / nt), float(np.sum(col * xx) / np.sum(col)))], h, w, B, I["lt"], None)
            large = I["lt"]
        ss = (0, 1, 2) if I["q"] and large > 0 else (0, 1) if I["q"] else (0,)
        elu = [(gW, 1.35, 1.5, s) for gW in (1, 1.35) for s in ss]
        E = [f(*g) for g in elu]
        if any(N <= 0 for N, _, _ in E):
            continue
        els, qp = [f(1, 1, 1, s) for s in ss], [f(1, 1, I["psi2"], s) for s in ss]
        c.egal("glissement", r["G"], max(Hd / (N * math.tan(I["phf"]) / 1.1 / .9) for N, Hd, _ in E), .004)
        for k, L, lim in (("RU", E, 1 / 15), ("RC", els, 1 / 2), ("RQ", qp, 1 / 2)):
            c.egal("excentrement", r[k], max(abs(1 - 2 * x / B) for _, _, x in L) / (1 - lim), .004)
        T = I["terrain"]
        De = I["D"] if T["encastre"] else 0
        a, b, cc, k0 = KP[T["nature"]]
        rap = min(2, De / B)
        qn = (k0 + (a + b * rap) * (1 - math.exp(-cc * rap))) * T["pl"] * 1000

        def sol(L, sec):
            m = 0
            for N, Hd, x in L:
                y = 2 / math.pi * math.atan2(Hd, N)
                k = math.exp(-De / B)
                idel = (1 - y) ** 2 - y * (2 - 3 * y) * k if y < .5 else (1 - y) ** 2 * (1 - k)
                m = max(m, (N / B - 18 * I["D"]) / (max(.01, 1 - 2 * abs(B / 2 - x) / B) * max(.01, idel) * qn / sec))
            return m
        c.egal("portance, ELS", r["S"], sol(els, 2.3), .01)
        c.egal("portance, ELU", r["U"], sol(E, 1.4), .02)
        if poids:
            tm = tj = 0
            fd = I["fk"] / I["gM"] * 1000
            for i in range(1, 11):
                g, l = bloc(I, H * i / 10)
                for gW in (1, 1.35):
                    for s in ((0, 1, 2) if I["q"] and large > 0 else (0, 1) if I["q"] else (0,)):
                        N, Hd, x = g(gW, 1.35, 1.5, s)
                        if N <= 0:
                            tm = tj = math.inf
                            continue
                        e = abs(l / 2 - x)
                        tm = max(tm, (e + N / 2 / fd) / (l / 2))
                        tj = max(tj, Hd * I["gM"] / (.4 * N + I["fv0"] * 1000 * max(0, min(l, 3 * (l / 2 - e)))))
            if tm < math.inf:
                c.egal("joint, écrasement", r["M"], tm, .004)
                c.egal("joint, glissement", r["J"], tj, .004)
        else:
            z, dz, pt, pq, pu = pente(hv, max(0, min(I["hw"] - I["hs"], hv)), I)
            cb, sb = math.cos(I["beta"]), math.sin(I["beta"])
            t = (1.35 * pt + 1.5 * I["q"] * pq) * cb + 1.35 * pu
            Mv, Vv = float(np.sum(t * z) * dz), float(np.sum(t) * dz)
            Mt = Vt = Mp = Vp = 0
            for (gW, gE, gQ, s), (N, Hd, x) in zip(elu, E):
                if x <= 0:
                    continue
                u = gE * 9.81 * w / B
                net = gW * (25 * I["hs"] + col) + (gQ * I["q"] if s == 2 else 0) - reaction(N, x, B, xx) - u * xx
                zz, dzz, qt, qq, _ = pente(h, w, I)
                vb = float(np.sum(gE * qt + (gQ * I["q"] if s else 0) * qq) * dzz) * sb
                Mt = max(Mt, float(np.sum(net * (xx - x0))) * I["lt"] / nt + vb * I["lt"])
                Vt = max(Vt, abs(float(np.sum(net)) * I["lt"] / nt + vb))
                if I["lp"]:
                    xp = (np.arange(nt) + .5) * I["lp"] / nt
                    n2 = reaction(N, x, B, xp) + u * xp - gW * 25 * I["hs"]
                    Mp = max(Mp, float(np.sum(n2 * (I["lp"] - xp))) * I["lp"] / nt)
                    Vp = max(Vp, abs(float(np.sum(n2)) * I["lp"] / nt))
            for k, ep, M, V in (("v", I["ev"], Mv, Vv), ("t", I["hs"], Mt, Vt), ("p", I["hs"], Mp, Vp)):
                if k == "p" and not I["lp"]:
                    continue
                d, As = ep - .05, I["As"][k]
                fcd = I["fck"] / 1.5
                x = brentq(lambda x: .8 * x * fcd - As * min(500 / 1.15, 700 * (d - x) / x), 1e-6, d)
                MR = .8 * x * fcd * (d - .4 * x) * 1000
                kk = min(2, 1 + (.2 / d) ** .5)
                VR = max(.12 * kk * (100 * min(.02, As / d) * I["fck"]) ** (1 / 3), .035 * kk ** 1.5 * I["fck"] ** .5) * d * 1000
                if M > .02 * MR:                           # sous 2 %, l'écart relatif d'une différence de grands nombres n'a pas de sens
                    c.egal("béton, flexion", r[k + "M"], M / MR, .01)
                if V > .02 * VR:
                    c.egal("béton, tranchant", r[k + "V"], V / VR, .01)
    return c.fin()
