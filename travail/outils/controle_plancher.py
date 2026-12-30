"""controle_plancher.py — contrôle du moteur « plancher » du site (web/src/calcul/moteur-plancher.js) contre les programmes du guide. Lancé par controle_web.py."""
from __future__ import annotations

import math
import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import investigations as INV  # noqa: E402
from moteur_web import node  # noqa: E402

ICI = Path(__file__).resolve().parent
RACINE = ICI.parent
lire = lambda nom: json.loads((RACINE / "guide_calcul_plancher" / "donnees" / nom).read_text(encoding="utf-8"))
F, MZ = lire("fil_rouge.json"), lire("mezzanine.json")
B, M, S = F["B"], F["machine"], F["stockage"]
b = B["donnees"]
TOL = 0.004                      # écart relatif admis (pas de calcul différents), comme pour le classeur


def base(**k) -> dict:
    I = dict(e=b["entraxe"], Lp=b["Lp"], h=b["h"], chape=b["chape"], grev=b["g_rev"], bw=b["bw"], hp=b["hp"], fck=b["fck"], fyk=b["fyk"],
             As=b["As_dalle"], d=b["d_dalle"], Asr=b["As_rep"], dr=b["d_rep"], Asp=b["As_poutre"], dp=b["d_poutre"], Asw=b["Asw"], s=b["s"],
             mode="repartie", q=0.0, Q=M["Q"], plat=M["platine"], a=M["entraxe_court"], c=M["entraxe_long"], lx=S["ilot"][0], ly=S["ilot"][1],
             qs=S["q"], x=b["entraxe"] / 2, y=b["Lp"] / 2, psi2=0.8)
    return {**I, **k}


def moteur(cas: list) -> list:
    return node("import * as m from './moteur-plancher.js'; const calc = ([I, , adm]) => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = v.taux);"
                "return { t, R: r.R, w: [r.D.f.max, r.D.f.ajout, r.P.f.max, r.P.f.ajout], adm: adm ? m.admissible(I) : null }; };", cas)


def plaque_df(I: dict, k: dict, n: int = 80) -> float:
    """Taux de flexion d'une plaque simplement appuyée (ν = 0), par différences finies : deux équations de Poisson. Torsion comprise."""
    import numpy as np
    from scipy.sparse import diags, identity, kron
    from scipy.sparse.linalg import splu
    Lx, Ly, m = k["L"], I["Lp"], int(n * I["Lp"] / k["L"])
    dx, dy, dec = Lx / n, Ly / m, (I["e"] - Lx) / 2
    recouvre = lambda N, pas, a, b: np.clip(np.minimum(b, (np.arange(N + 1) + .5) * pas) - np.maximum(a, (np.arange(N + 1) - .5) * pas), 0, None) / pas          # noqa: E731
    rep = lambda x1, x2, y1, y2: np.outer(recouvre(n, dx, max(0, x1), min(Lx, x2)), recouvre(m, dy, max(0, y1), min(Ly, y2)))          # noqa: E731
    p = np.full((n + 1, m + 1), 1.35 * k["g"] + 1.5 * I["q"])
    x, y, s = I["x"] - dec, I["y"], (I["plat"] + I["h"]) / 2 + I["chape"]
    if I["mode"] == "ilot":
        p += 1.5 * (I["qs"] - I["q"]) * rep(x - I["lx"] / 2, x + I["lx"] / 2, y - I["ly"] / 2, y + I["ly"] / 2)
    elif I["mode"] != "repartie":
        da, dc = (I["a"] / 2, I["c"] / 2) if I["mode"] == "machine" else (0, 0)
        for px, py in {(x + i * da, y + j * dc) for i in (-1, 1) for j in (-1, 1)}:
            p += 1.5 * I["Q"] / (2 * s) ** 2 * rep(px - s, px + s, py - s, py + s)
    T = lambda N, h: diags([1, -2, 1], [-1, 0, 1], shape=(N - 1, N - 1), dtype=float) / h ** 2          # noqa: E731
    lu = splu((kron(T(n, dx), identity(m - 1)) + kron(identity(n - 1), T(m, dy))).tocsc())
    w = np.zeros((n + 1, m + 1))
    w[1:-1, 1:-1] = lu.solve(lu.solve(p[1:-1, 1:-1].ravel())).reshape(n - 1, m - 1)
    mx, my = np.zeros_like(w), np.zeros_like(w)
    mx[1:-1], my[:, 1:-1] = -np.diff(w, 2, axis=0) / dx ** 2, -np.diff(w, 2, axis=1) / dy ** 2
    t = np.gradient(np.gradient(w, dx, axis=0, edge_order=2), dy, axis=1, edge_order=2)
    a, b = mx / k["Rx"], my / k["Ry"]
    return float(((a + b + np.sqrt((a - b) ** 2 + 4 * t ** 2 / (k["Rx"] * k["Ry"]))) / 2).max())


def controler() -> tuple[int, float]:
    n, pire, faux = 0, 0.0, []

    def egal(nom, x, ref, tol=TOL):
        nonlocal n, pire
        ec = abs(x - ref) / max(abs(ref), 1e-9)
        n, pire = n + 1, max(pire, ec)
        if ec > tol:
            faux.append(f"{nom} : page {x:.5g}, guide {ref:.5g} ({ec:.2%})")

    # 1. Fil rouge : valeurs du guide
    cas = [[base(q=2.5), None, True], [base(mode="machine"), None, True], [base(mode="ilot"), None, True], [base(mode="pied"), None, True],
           [base(mode="ilot", x=0.0, q=2.5), None, False], [base(mode="ilot", q=2.5), None, False]]
    r = moteur(cas)
    cd, cp = MZ["criteres"]["dalle"], MZ["criteres"]["poutre"]
    R = r[0]["R"]
    for nom, x, ref in (("MRd dalle", R["d"]["MRd"], B["dalle"]["flex"]["MRd"]), ("VRd dalle", R["v"]["VRd"], B["dalle"]["vt"]["VRdc"]),
                        ("MRd poutre", R["p"]["MRd"], B["poutre"]["flex"]["MRd"]), ("VRd poutre", R["pv"]["VRd"], B["poutre"]["vt"]["VRd"]),
                        ("g dalle", R["g"], B["g_dalle"]), ("g poutre", R["gp"], B["g_poutre"]), ("beff", R["beff"], B["poutre"]["beff"]["beff"]),
                        ("Mcr dalle", R["McrD"], MZ["dalle"]["Mcr"]), ("fluage dalle", R["phiD"], MZ["dalle"]["phi"])):
        egal(nom, x, ref)
    for i, k in ((0, "present"), (1, "presse"), (2, "ilot"), (4, "ilot_axe")):
        t = r[i]["t"]
        egal(f"{k} dalle V", t["dV"], cd[k]["taux_V"])
        egal(f"{k} poutre fleche", t["pF"], cp[k if k != "ilot" else "ilot_autour"]["taux"]) if k in ("present", "presse", "ilot_axe") else None
        egal(f"{k} poutre ajout", t["pA"], cp[k]["taux500"]) if k in ("present", "presse", "ilot_axe") else None
        egal(f"{k} dalle M", max(t["dM"], t.get("dT", 0)), cd[k]["taux"])
        if k != "ilot_axe":      # le guide lit la flèche à mi-portée ; la page prend le maximum
            egal(f"{k} dalle fleche", t["dF"], cd[k]["f"]["taux"])
            egal(f"{k} dalle ajout", t["dA"], cd[k]["f"]["taux500"])
    # le guide vide toute la demi-travée (e/2) autour de l'îlot, la page son emprise seule (lx/2) : un peu plus sévère, 1,3 % au plus
    egal("ilot + stockage, poutre", r[5]["t"]["pF"], cp["ilot_autour"]["taux"], 0.013)
    egal("presse poutre M", r[1]["t"]["pM"], B["machine_poutre"]["taux"])
    egal("presse poutre V", r[1]["t"]["pV"], B["machine_poutre"]["taux_V"])
    egal("presse poinconnement", r[1]["t"]["dP"], B["machine_poinc"]["taux"])
    egal("ilot poutre M", r[2]["t"]["pM"], B["stock_poutre"]["taux"])
    egal("ilot poutre V", r[2]["t"]["pV"], B["stock_poutre"]["taux_V"])
    egal("q admissible", r[0]["adm"]["resistance"]["val"], B["q_adm"])
    egal("pied admissible", r[3]["adm"]["resistance"]["val"], B["conc"]["Q_adm"])

    # 2. Presse posée au hasard, dans les deux sens : programme des emplacements (investigations.mezzanine)
    al = random.Random(12)
    pos = [(al.uniform(0.9, 2.1), al.uniform(1.0, 6.2), al.choice(["long", "court"])) for _ in range(40)]
    cas = [[base(mode="machine", x=x, y=y, **({} if s == "long" else dict(a=M["entraxe_long"], c=M["entraxe_court"]))), None, False] for x, y, s in pos]
    for (x, y, s), k in zip(pos, moteur(cas)):
        g, t = INV.mezzanine(x + b["entraxe"], y, s), k["t"]          # travée intérieure : une voisine de chaque côté
        for nom, v in (("dalle", max(t["dM"], t["dT"])), ("dalle_v", t["dV"]), ("poutre", t["pM"]), ("poutre_v", t["pV"])):
            egal(f"presse ({x:.2f} ; {y:.2f}, {s}) {nom}", v, g[nom], 0.01)

    # 3. Autres planchers tirés au hasard, charge répartie : fonctions de calculs.py
    cas = []
    for _ in range(60):
        h, hp = al.uniform(.10, .25), al.uniform(.40, .90)
        cas.append([base(e=al.uniform(2, 5), Lp=al.uniform(4, 10), h=h, hp=hp, bw=al.uniform(.18, .4), fck=al.uniform(16, 27), fyk=al.choice([235., 400., 500.]),
                         As=al.uniform(2, 10) * 1e-4, d=h - .03, dr=h - .04, Asp=al.uniform(6, 40) * 1e-4, dp=hp - .05, s=al.uniform(.1, .3), q=al.uniform(1, 6)), None, False])
    for (I, *_), k in zip(cas, moteur(cas)):
        be, ac = C.beton_ec2(I["fck"]), C.acier_ec2(I["fyk"])
        ln = I["e"] - I["bw"]
        L = ln + 2 * min(I["h"] / 2, I["bw"] / 2)
        g = 25 * I["h"] + I["grev"]
        gp = g * I["e"] + 25 * I["bw"] * (I["hp"] - I["h"])
        bf = C.largeur_participante(I["bw"], ln / 2, ln / 2, I["Lp"])["beff"]
        p, pp = 1.35 * g + 1.5 * I["q"], 1.35 * gp + 1.5 * I["q"] * I["e"]
        t = k["t"]
        egal("hasard dalle M", t["dM"], p * L ** 2 / 8 / C.flexion_te(I["As"], I["d"], 1, 1, I["h"], be, ac)["MRd"])
        egal("hasard dalle V", t["dV"], p * L / 2 / C.effort_tranchant_sans_armatures(I["As"], 1, I["d"], I["fck"])["VRdc"])
        egal("hasard poutre M", t["pM"], pp * I["Lp"] ** 2 / 8 / C.flexion_te(I["Asp"], I["dp"], I["bw"], bf, I["h"], be, ac)["MRd"])
        egal("hasard poutre V", t["pV"], pp * I["Lp"] / 2 / C.effort_tranchant_cadres(I["Asw"], I["s"], I["bw"], I["dp"], be, ac)["VRd"])
    # 4. Dalle sur quatre côtés : séries de Navier (page) contre différences finies (ici), charges étalées, pieds et îlots au hasard
    cas = []
    for i in range(36):
        e, mode = al.uniform(2.5, 6), ("repartie", "pied", "machine", "ilot")[i % 4]
        Lp = e * al.uniform(1, 2.2)
        I = base(e=e, Lp=Lp, h=al.uniform(.12, .25), mode=mode, cotes=4, q=al.uniform(0, 5), qs=al.uniform(6, 20), lx=al.uniform(.8, .6 * e), ly=al.uniform(.8, .6 * Lp), a=al.uniform(.6, .45 * e), c=al.uniform(.6, .45 * Lp), Asr=al.uniform(2, 5) * 1e-4)
        I.update(d=I["h"] - .03, dr=I["h"] - .04, x=al.uniform(.35, .65) * e, y=al.uniform(.3, .7) * Lp)
        cas.append(I)
    prog = ("import * as m from './moteur-plancher.js'; const calc = I => { const r = m.verifier(I), T = r.travees[1], d = m.verifier({ ...I, cotes: 2 }), a = m.admissible(I), t = v => Object.fromEntries(v.map(k => [k.id, k.taux])), cle = { repartie: 'q', ilot: 'qs' }[I.mode] || 'Q';"
            "const lim = m.verifier({ ...I, [cle]: a.tout.val }).V; return { t: T.plaque.t, Rx: r.R.d.MRd, Ry: r.R.t.MRd, L: r.R.L, g: r.R.g, quatre: t(r.V), deux: t(d.V), adm: a.tout.val, lim: Math.max(...lim.map(v => v.taux)) }; };")
    for I, k in zip(cas, node(prog, cas)):
        egal(f"quatre côtés, {I['mode']}", k["t"], plaque_df(I, k), 0.02)
        if k["adm"] > 0:
            egal("quatre côtés, charge admissible", k["lim"], 1.0, 0.002)
        for c in ("dF", "dA", "pM", "pF"):
            if k["quatre"][c] > k["deux"][c] * 1.0001:
                faux.append(f"quatre côtés : {c} plus grand que sur deux côtés")
        if k["quatre"]["dM"] > max(k["deux"]["dM"], k["deux"].get("dT", 0)) * 1.0001:
            faux.append("quatre côtés : flexion plus grande que sur deux côtés")
    # Aciers nécessaires, barres et treillis du commerce : résistance refaite par calculs.py ; puis l'exemple publié par CalculPro (4,50 x 6,00 m, 20 cm, HA 10 tous les 33 cm)
    progA = ("import * as m from './moteur-plancher.js'; const T = JSON.parse(readFileSync('../donnees.json', 'utf8')).treillis; const calc = I => { const r = m.verifier(I); return { Z: m.armaturesDalle(I, r, T), V: r.DV.VEd, VR: r.R.v.VRd, u: r.D.u }; };")
    cas = []
    for i in range(30):
        e, h = al.uniform(2, 5), al.uniform(.12, .25)
        cas.append(base(e=e, Lp=e * al.uniform(1, 1.8), h=h, mode="repartie", cotes=(2, 4)[i % 2], q=al.uniform(1, 8), d=h - .03, dr=h - .04, o1=10, o2=10, e1=.15, e2=.2))
    A10 = 3 * math.pi * .01 ** 2 / 4
    cas.append(base(e=4.5, Lp=6, bw=.1, h=.2, mode="repartie", cotes=4, grev=1.5, q=1.5, d=.17, dr=.16, As=A10, Asr=A10, o1=10, o2=10, e1=.33, e2=.33, fck=25, fyk=500, anc=1))
    r, vus = node(progA, cas), 0
    for I, k in zip(cas, r):
        be, ac, Z = C.beton_ec2(I["fck"]), C.acier_ec2(I["fyk"]), k["Z"]
        MR = lambda A, d: C.flexion_te(A, d, 1, 1, I["h"], be, ac)["MRd"]
        for S, d in ((Z["X"], I["d"]), (Z["Y"], I["dr"])):
            if S["As"] is None:
                continue
            if S["M"] > 0:
                egal("dalle, acier nécessaire", MR(S["As"], d), S["M"])
            for x in S["choix"]:
                vus += 1
                A = math.pi * (x["o"] / 1000) ** 2 / 4 / x["s"]
                if (S["M"] > 0 and MR(A, x["d"]) < S["M"] * .9999) or A < S["min"] * min(1, x["d"] / d) * .999 or x["s"] > S["smax"] + 1e-9:
                    faux.append(f"HA {x['o']} tous les {x['s']} m proposé à tort")
        for p in Z["poses"]:
            vus += 1
            if MR(p["As"], I["d"] + .003) < Z["X"]["M"] * .9999:
                faux.append(f"{p['nom']} proposé à tort")
    if vus < 60:
        faux.append(f"trop peu de barres et treillis essayés ({vus})")
    k = r[-1]
    for nom, x, y, tol in (("pu", k["u"], 11.03, .001), ("Mx", k["Z"]["X"]["M"], 13.87, .01), ("My", k["Z"]["Y"]["M"], 7.17, .015), ("VEd", k["V"], 24.8, .002), ("VRd,c", k["VR"], 84.1, .002), ("As lit 1", k["Z"]["X"]["requis"] * 1e4, 2.27, .003), ("As lit 2", k["Z"]["Y"]["requis"] * 1e4, 2.13, .003)):
        egal(f"CalculPro, dalle, {nom}", x, y, tol)
    # Table du livre de l'ADETS, « Le treillis soudé » (page 96), état-limite ultime : µx et µy
    adets = {0.4: (.1101, .1101 * .0906), 0.5: (.0966, .0966 * .1803), 0.6: (.0822, .0822 * .2948), 0.7: (.0684, .0684 * .4320), 0.8: (.0561, .0561 * .5959), 0.9: (.0456, .0456 * .7834), 1.0: (.0368, .0368)}
    r = node("import { plaque } from './moteur-plaque.js'; const calc = a => { const p = plaque(1, 1 / a, [[1, 0, 1, 0, 1 / a]], [.5], [.5 / a]); return [p.x[0][0], p.y[0][0]]; };", list(adets))
    for (a, ref), p in zip(adets.items(), r):
        for nom, x, y in zip(("µx", "My"), p, ref):
            egal(f"table ADETS {nom}, α = {a}", x, y, 0.006)
    if faux:
        print(*faux[:40], sep="\n")
        raise SystemExit(f"{len(faux)} écart(s) sur {n} contrôles (plancher)")
    return n, pire
