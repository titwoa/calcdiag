"""controle_acier.py — contrôle des moteurs « acier » et « longrine » du site. Lancé par controle_web.py.

Références : valeurs imprimées du catalogue ArcelorMittal V2026-3 ; formule de Mcr du document NCCI SN003b (table 3.2) ; formules de l'Eurocode 3 réécrites ici ;
calculs.py (poutre isostatique, poutre sur ressorts) ; renfort R4 du guide (fil_rouge.json, HE 300 B en travers des poutrelles).
"""
from __future__ import annotations

import math
import random

import calculs as C
import controle_poutrelles as PO
from moteur_web import node

CAT = PO.lire("profils_catalogue.json")["profils"]
E, G = 210e6, 81e6                                       # kN/m²
cotes = lambda p: {k: p[k] / 1000 for k in ("h", "b", "tw", "tf", "r")}


def section(p):
    """Valeurs imprimées du catalogue, en m."""
    return dict(A=p["A"] * 1e-4, Iy=p["Iy"] * 1e-8, Wel=p["Wely"] * 1e-6, Wpl=p["Wply"] * 1e-6, Av=p["Avz"] * 1e-4, Iz=p["Iz"] * 1e-8, It=p["It"] * 1e-8, Iw=p["Iw"] * 1e-12)


def mcr(L, s, c1, c2, zg):
    n = math.pi ** 2 * E * s["Iz"] / L ** 2
    return c1 * n * (math.sqrt(s["Iw"] / s["Iz"] + L ** 2 * G * s["It"] / (math.pi ** 2 * E * s["Iz"]) + (c2 * zg) ** 2) - c2 * zg)


def mcr_differences_finies(L, s, zg, concentree, n=240):
    """Équation du déversement E Iw f(4) − G It f(2) − λ zg p f − λ² M² / (E Iz) f = 0, appuis à fourche, différences finies ; charge au milieu ou uniforme."""
    import numpy as np
    dx, m = L / n, n - 1
    x = np.arange(1, n) * dx
    D = (np.diag(np.ones(m - 1), 1) + np.diag(np.ones(m - 1), -1) - 2 * np.eye(m)) / dx ** 2
    M = np.minimum(x, L - x) / 2 if concentree else x * (L - x) / 2
    p = np.where(np.arange(1, n) == n // 2, 1 / dx, 0.0) if concentree else np.ones(m)
    K = np.linalg.inv(E * s["Iw"] * D @ D - G * s["It"] * D)
    v = np.linalg.eigvals(np.block([[K * (zg * p), K * (M ** 2 / (E * s["Iz"]))], [np.eye(m), np.zeros((m, m))]]))
    return M.max() / v[abs(v.imag) < 1e-9 * abs(v).max()].real.max()


def ame(p, fy, ss, a, bout):
    """EN 1993-1-5, 6.2 à 6.5, âme sans raidisseur ; p en m, fy en MPa."""
    hw, f = p["h"] - 2 * p["tf"], fy * 1e3
    ss = min(ss, hw)
    kf = min(6, 2 + 6 * ss / hw) if bout else 6 + 2 * (hw / a) ** 2
    fcr = 0.9 * kf * E * p["tw"] ** 3 / hw
    m1 = p["b"] / p["tw"]
    for m2 in (0.0, 0.02 * (hw / p["tf"]) ** 2):
        if bout:
            le = min(kf * E * p["tw"] ** 2 / (2 * f * hw), ss)
            ly = min(le + p["tf"] * math.sqrt(m1 / 2 + (le / p["tf"]) ** 2 + m2), le + p["tf"] * math.sqrt(m1 + m2))
        else:
            ly = min(a, ss + 2 * p["tf"] * (1 + math.sqrt(m1 + m2)))
        lam = math.sqrt(ly * p["tw"] * f / fcr)
        if lam <= 0.5:
            break
    return min(1, 0.5 / lam) * ly * p["tw"] * f


def acier(c):
    # 1. Propriétés et classe des 90 profilés : valeurs imprimées (3 ou 4 chiffres)
    r = node("import * as m from './moteur-acier.js'; const calc = P => { const S = m.proprietes(P); return { ...S, cl: m.classer(S, m.limite('S355', P.tf)).classe }; };", [cotes(p) for p in CAT])
    for p, s in zip(CAT, r):
        for k, v in section(p).items():
            c.egal(f"{p['nom']} {k}", s[k], v, 0.012)
        c.egal(f"{p['nom']} masse", s["g"] / 9.81 * 1000, p["masse"], 0.012)
        if p["classe355"]:
            c.egal(f"{p['nom']} classe S355", s["cl"], p["classe355"])
    # 2. Moment critique : méthode de l'énergie du site contre la formule NCCI, charge en haut de la section
    al, cas = random.Random(3), []
    for _ in range(60):
        p, L = al.choice(CAT), al.uniform(3, 14)
        cas.append((p, L))
    prog = ("import * as m from './moteur-acier.js'; import { diagM } from './moteur.js'; const calc = ([P, L]) => { const S = m.proprietes(P), f = (c, z) => { const M = diagM(L, c, 120); return m.critique(L, S, M, c.P, c.u, z) * Math.max(...M); };"
            "const u = { u: 1, P: [], r: [] }, q = { u: 0, P: [[1, L / 2]], r: [] }; return [f(u, 0), f(u, S.h / 2), f(q, 0), f(q, S.h / 2), m.critique(L, S, new Array(121).fill(1), [], 0, 0)]; };")
    for (p, L), k in zip(cas, node(prog, [[cotes(p), L] for p, L in cas])):
        s, z = section(p), p["h"] / 2000
        for x, (c1, c2, zz) in zip(k, ((1.127, .454, 0), (1.127, .454, z), (1.348, .630, 0), (1.348, .630, z), (1, 0, 0))):
            if c1 == 1.348 and zz:           # ici la formule NCCI est prudente de 3 à 7 % : référence par différences finies, ci-dessous
                c.egal(f"Mcr {p['nom']} L={L:.2f}, au moins NCCI", min(x, mcr(L, s, c1, c2, zz)), mcr(L, s, c1, c2, zz), 0.001)
            else:
                c.egal(f"Mcr {p['nom']} L={L:.2f} C1={c1} zg={zz:.2f}", x, mcr(L, s, c1, c2, zz), 0.03)
    for (p, L), k in list(zip(cas, node(prog, [[cotes(p), L] for p, L in cas])))[:8]:
        for x, zz, conc in ((k[1], p["h"] / 2000, False), (k[3], p["h"] / 2000, True)):
            c.egal(f"Mcr {p['nom']} L={L:.2f}, différences finies", x, mcr_differences_finies(L, section(p), zz, conc), 0.012)
    # 3. Poutres au hasard
    cas = []
    for _ in range(80):
        p, L = al.choice(CAT), al.uniform(2.5, 12)
        fy = al.choice([(235, 215), (275, 255), (355, 335)])[p["tf"] > 40]
        cas.append((p, dict(mode=al.choice(["repartie", "machine", "pied"]), P=cotes(p), L=L, pe=0, fy=fy, tenue=al.choice(["continue", "points"]), Lc=L / al.choice([2, 3, 4]), la=al.uniform(.05, .3), plat=al.uniform(.08, .3),
                            g=al.uniform(0, 5), q=al.uniform(1, 30), Q=al.uniform(5, 200), x=L * al.uniform(.35, .65), c=al.uniform(.2, .5) * L, lT=250, lA=500)))
    for (p, I), k in zip(cas, node("import * as m from './moteur-acier.js'; const calc = I => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = [v.a, v.b]); return { t, cl: r.C.classe, chi: r.D.chi, adm: m.admissible(I).resistance.val, seul: Math.max(...m.verifier({ ...I, [I.mode === 'repartie' ? 'q' : 'Q']: 1 }, m.admissible(I).resistance.val, { sansFleche: 1 }).V.map(v => v.taux)) }; };", [I for _, I in cas])):
        s, q, t = section(p), I["mode"] == "repartie", k["t"]
        L, fy, pieds = I["L"], I["fy"] * 1e3, [] if q else [I["x"]] if I["mode"] == "pied" else [I["x"] - I["c"] / 2, I["x"] + I["c"] / 2]
        g = s["A"] * 7850 * 9.81 / 1000 + I["g"]
        e = C.moment_max_poutre_isostatique(L, 1.35 * g + 1.5 * I["q"], [(1.5 * I["Q"], x) for x in pieds])
        W, Vpl = s["Wpl"] if k["cl"] < 3 else s["Wel"], s["Av"] * fy / math.sqrt(3)
        nom = f"{p['nom']} {I['mode']}"
        c.egal(nom + " MEd", t["M"][0], e["Mmax"], 0.004)
        c.egal(nom + " VEd", t["V"][0], e["Vmax"], 0.004)
        c.egal(nom + " Vpl", t["V"][1], Vpl, 0.012)
        if e["Vmax"] < Vpl / 2:
            c.egal(nom + " MRd", t["M"][1], W * fy, 0.012)
        chi = 1.0
        if I["tenue"] == "points":
            lam = math.sqrt(W * fy / mcr(I["Lc"], s, 1, .454, p["h"] / 2000))
            a = .21 if p["h"] / p["b"] <= 2 else .34
            f = .5 * (1 + a * (lam - .2) + lam ** 2)
            chi = min(1, 1 / (f + math.sqrt(f * f - lam * lam)))
        c.egal(nom + " déversement", t["D"][1], chi * W * fy, 0.012)
        c.egal(nom + " âme, appui", t["R"][1], ame(I["P"], I["fy"], I["la"], L, True), 0.002)
        if pieds:
            c.egal(nom + " âme, pied", t["W"][1], ame(I["P"], I["fy"], I["plat"], L, False), 0.002)
        f = lambda x: sum(I["Q"] * C.fleche_influence_isostatique(E * s["Iy"], L, a, x) for a in pieds) + I["q"] * x * (L ** 3 - 2 * L * x ** 2 + x ** 3) / 24 / E / s["Iy"]
        if q:
            c.egal(nom + " flèche totale", t["F"][0], 5 * (g + I["q"]) * L ** 4 / 384 / E / s["Iy"] * 1000, 0.012)
            c.egal(nom + " flèche ajoutée", t["A"][0], 5 * I["q"] * L ** 4 / 384 / E / s["Iy"] * 1000, 0.012)
        else:
            c.egal(nom + " flèche ajoutée", t["A"][0], max(f(L * i / 400) for i in range(401)) * 1000, 0.012)
        if k["adm"]:
            c.egal(nom + " admissible", k["seul"], 1, 0.001)
    return c.fin()


def longrine(c):
    he = next(p for p in CAT if p["nom"] == "HE 300 B")
    base = lambda **k: {**PO.base(mode="machine"), "P": cotes(he), "pe": 0, "fy": 235, "Lr": 6.6, **k}
    prog = ("import * as m from './moteur-longrine.js'; const calc = I => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = v.taux); return { t, R: r.R, ML: r.ML, w: r.wmax,"
            "som: r.G.R.flat().reduce((a, b) => a + b, 0), tout: r.G.R, n: r.nervures }; };")
    # 1. Renfort R4 du guide
    heb = PO.Z["renfort"]["heb"]["cas"]
    for h, k in zip(heb, node(prog, [base(Lr=h["longueur"]) for h in heb])):
        nom = f"R4, {h['longueur']} m"
        for a, b in (("M", "taux"), ("V", "taux_V"), ("S", "taux_els"), ("P", "taux_qp")):
            c.egal(f"{nom} {a}", k["t"][a], h[b])
        c.egal(nom + " réaction", k["R"][0], h["R_max"])
        c.egal(nom + " moment du profilé", k["ML"], 1.5 * h["M_heb"], 0.01)
    # 2. Équilibre et une seule longrine, placée n'importe où : calculs.py
    al, cas = random.Random(11), []
    for _ in range(40):
        p, L, chi = al.choice(CAT), al.uniform(3, 6.5), al.choice([.5, .595, .6])
        cas.append((p, base(mode=al.choice(["pied", "machine"]), P=cotes(p), L=L, chi=chi, y=al.uniform(1.2, L - 1.2), Lr=al.uniform(2, 9), c=al.uniform(.4, 1.6), Q=al.uniform(5, 40))))
    for (p, I), k in zip(cas, node(prog, [I for _, I in cas])):
        ph = p["masse"] * 9.81 / 1000
        nf, np_ = (1, 1) if I["mode"] == "pied" else (2, 2)
        c.egal("équilibre", k["som"], nf * (np_ * I["Q"] + ph * I["Lr"]), 0.004)
        if nf == 1:
            kr = 1 / C.fleche_influence_isostatique(C.module_ecm(I["fck"]) * 1000 * I["I"], I["L"], I["y"], I["y"])
            r = C.poutre_sur_ressorts(E * p["Iy"] * 1e-8, I["Lr"], [(y, kr) for y in k["n"]], [(I["Lr"] / 2, I["Q"])], ph, I["Lr"] / 40)      # pas : diviseur de Lr, sinon un élément minuscule au bout fausse la référence
            c.egal("un pied, réaction", k["R"][0], max(r["reactions"]), 0.004)
            c.egal("un pied, moment", k["ML"], 1.5 * r["Mmax"], 0.012)
    return c.fin()
