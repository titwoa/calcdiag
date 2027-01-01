"""controle_mur.py — contrôle du moteur « mur » du site (mur en maçonnerie non armée, appui d'une poutre). Lancé par controle_web.py.

Second programme, écrit séparément du JavaScript d'après l'EN 1996-1-1:2005 : 3.6.1.2, 5.5.1, 6.1.2, 6.1.3, annexes C (5) et G. Le pire cas de charge est cherché sur toutes les combinaisons.
"""
from __future__ import annotations

import itertools
import math
import random

from moteur_web import node


def mur(c):
    al, cas = random.Random(14), []
    for i in range(400):
        t, Lw, lb = al.uniform(.1, 1), al.uniform(.5, 10), al.uniform(.05, .4)
        cas.append(dict(t=t, h=al.uniform(1, 6), Lw=Lw, w=al.choice([0, 0, .02]), matiere=al.choice(["brique", "pierre", "connue"]), joint=al.random() < .5, fb=al.uniform(2, 90), fm=al.uniform(.3, 25), fk=al.uniform(.5, 8), gM=al.uniform(1.5, 3),
                        gm=al.uniform(16, 26), plancher=al.choice(["bois", "beton"]), pose=al.choice(["tiers", "arete"]), sain=True, NGs=al.uniform(1, 200), NQs=al.uniform(0, 60), NGf=al.uniform(0, 30), NQf=al.uniform(0, 60), a=al.uniform(.2, 1) * t,
                        lb=lb, pb=al.uniform(.3, 1) * t, a1=al.uniform(0, Lw - lb), s=al.uniform(.5, 6), P=dict(G=al.uniform(0, 80), Q=al.uniform(1, 120)) if i % 3 else None))
    for I, r in zip(cas, node("import * as m from './moteur-mur.js'; const calc = I => { const r = m.verifier(I); return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), fk: r.f.fk, adm: m.admissible(I).val }; };", cas)):
        t, h, P = I["t"], I["h"], I["P"]
        if I["matiere"] == "connue":
            fk = I["fk"]
        else:
            blocs = min(75, I["fb"])
            fk = (.55 if I["matiere"] == "brique" else .45) * (.8 if I["joint"] else 1) * math.exp(.7 * math.log(blocs) + .3 * math.log(min(20, 2 * blocs, I["fm"])))
        fd = 1000 * fk / I["gM"]
        if t * I["Lw"] < .1:
            fd *= .7 + 3 * t * I["Lw"]
        c.egal("fk", r["fk"], fk)
        # Diffusion à 60° jusqu'à mi-hauteur, bornée par les bouts du mur et la poutre voisine
        droite = max(0, I["Lw"] - I["a1"] - I["lb"])
        d = h / 2 / math.sqrt(3)
        le = min(I["lb"] + min(d, I["a1"]) + min(d, droite), max(I["s"], I["lb"]))
        ep = (t - I["pb"]) / 2
        charges = []
        for g, qs, qf, qp in itertools.product((1.35, 1), (1.5, 0), (1.5, 0), (1.5, 0)):
            p = (g * P["G"] + qp * P["Q"]) / le if P else 0
            f = g * I["NGf"] + qf * I["NQf"]
            bord = min(f / fd, t / 10, I["a"]) / 2 if I["pose"] == "arete" else I["a"] / 3
            charges.append((g, g * I["NGs"] + qs * I["NQs"] + f, f * (t / 2 - bord), p))
        emax = max((m + p * ep) / (N + p) for g, N, m, p in charges)
        hef = h * (.75 if I["plancher"] == "beton" and I["a"] >= 2 * t / 3 and emax <= t / 4 else 1)
        e0, el = max(hef / 450, I["w"]), hef / t
        T = M = B = 0
        for g, N, m, p in charges:
            T = max(T, N / (max(.01, 1 - 2 * max(.05 * t, m / N + e0) / t) * t * fd))
            Nm = N + p + g * I["gm"] * t * h / 2
            em = (m + p * ep) / 2 / Nm + e0
            e = max(.05 * t, em + (.002 * 1.5 * el * math.sqrt(t * em) if el > 15 else 0))
            u = max(0, (el / math.sqrt(1000) - .063) / (.73 - 1.17 * min(.5, e / t)))
            M = max(M, Nm / (max(.01, max(.01, 1 - 2 * e / t) * math.exp(-u ** 2 / 2)) * t * fd))
            B = max(B, (N + p + g * I["gm"] * t * h) / (max(.01, 1 - 2 * max(.05 * t, e0) / t) * t * fd))
        c.egal("tête", r["t"]["T"], T)
        c.egal("mi-hauteur", r["t"]["M"], M)
        c.egal("pied", r["t"]["B"], B)
        c.egal("élancement", r["t"]["E"], el / 27)
        if I["pose"] == "arete":
            c.egal("sous le plancher", r["t"]["F"], (1.35 * I["NGf"] + 1.5 * I["NQf"]) / (I["a"] * fd))
        if P:
            A = I["lb"] * I["pb"]
            bout = min(I["a1"], droite)
            b = 1 if I["matiere"] == "connue" else max(1, min((1 + .3 * bout / h) * (1.5 - 1.1 * min(.45, A / le / t)), 1.25 + bout / 2 / h, 1.5))
            c.egal("appui de poutre", r["t"]["C"], (1.35 * P["G"] + 1.5 * P["Q"]) / (b * A * fd))
    return c.fin()
