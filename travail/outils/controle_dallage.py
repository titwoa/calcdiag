"""controle_dallage.py — contrôle du moteur « dallage » du site (web/src/calcul/moteur-dallage.js) contre les programmes du guide. Lancé par controle_web.py."""
from __future__ import annotations

import math
import random

import calculs as C
from controle_plancher import F
from moteur_web import node

A, M, S = F["A"], F["machine"], F["stockage"]
CALC = ("import * as m from './moteur-dallage.js'; const calc = I => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = v.taux);"
        "return { t, D: r.D, K: r.K, Ls: r.s.Ls, Qb: r.s.Qbord, Qa: r.s.Qangle, sl: r.sl, w: r.w, adm: m.admissible(I) }; };")
TOUT = ("import * as m from './moteur-dallage.js'; const calc = I => { const J = { ...I, lx: m.lignes(I.X, I.sx, I.nx), ly: m.lignes(I.Y, I.sy, I.ny) }, r = m.ensemble(J), c = I.carte && m.carte(J, .5), a = i => m.admissibleIci({ ...J, x: (i % c.nx + .5) * I.X / c.nx, y: (Math.floor(i / c.nx) + .5) * I.Y / c.ny }).val;"
        "return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), G: J.lx, B: J.ly, Ls: r.s.Ls, c: c && I.carte.map(i => i % c.val.length).filter(i => c.val[i] != null).map(i => [c.val[i], a(i)]) }; };")


def reference(I: dict) -> dict:
    """Mêmes données, calculées par calculs.py : modules, zone soulevée, taux de chaque vérification."""
    H, b = I["H"], C.beton_dallage(I["fck"], I["H"])
    m = C.deq_multicouche(b["Ebv"], H, I["couches"])
    D, s, sl = m["Deq"], C.retrait_et_soulevement(H, b["Ebv"], m["Deq"]), b["sigma_lim"]
    r = dict(D=D, K=m["KDeq"], Ls=s["Lsb"], Qb=s["Qs_bord"], Qa=s["Qs_angle"], sl=sl, t={})
    if I["mode"] == "repartie":
        r["t"]["R"] = I["q"] / C.dallage_charges_admissibles(H, D, s, sl, .15)["q_adm"]
        return r
    da, dc = (I["a"] / 2, I["c"] / 2) if I["mode"] == "machine" else (0, 0)
    P = I.get("pieds") or sorted({(I["x"] + i * da, I["y"] + j * dc) for i in (-1, 1) for j in (-1, 1)})
    Q, J, Lx, Ly = I["Q"], I["j"], I["Lx"], I["Ly"]
    r["t"]["C"] = max(C.centre_multiple([(Q, x, y) for x, y in P], p, H, D, sl)["taux"] for p in P)
    r["w"] = C.tassement_centre(Q, D, m["KDeq"]) * 1000
    cotes = dict(g=[(Q, x, y) for x, y in P], d=[(Q, Lx - x, y) for x, y in P], b=[(Q, y, x) for x, y in P], h=[(Q, Ly - y, x) for x, y in P])
    bords = [C.bord_enveloppe([k for k in l if k[1] < s["Lsb"]], H, s, .5 if J[c] else 0, sl)["taux"] for c, l in cotes.items() if any(k[1] < s["Lsb"] for k in l)]
    angles = []
    for v, x0 in (("g", 0), ("d", Lx)):
        for h, y0 in (("b", 0), ("h", Ly)):
            l = [(Q, math.hypot(x - x0, y - y0)) for x, y in P]
            if min(d for _, d in l) < s["Lsa"]:
                angles.append(C.angle(l, H, D, s, C.OMEGA_ANGLE[C.angle_conjugue(bool(J[v]), bool(J[h]))], sl)["taux"])
    if bords:
        r["t"]["B"] = max(bords)
    if angles:
        r["t"]["A"] = max(angles)
    return r


def controler(c) -> tuple[int, float]:
    # 1. Fil rouge : le module du béton du guide est calculé pour l'épaisseur moyenne des carottes, d'où un petit écart
    pire = next(f for f in A["forages"] if f["nom"] == A["pire"])
    base = dict(mode="machine", H=A["H"], fck=A["beton"]["fck"], Lx=5, Ly=5, x=2.5, y=2.5, a=M["entraxe_long"], c=M["entraxe_court"], Q=M["Q"], q=S["q"],
                j=dict(g=1, d=1, b=1, h=1), couches=[dict(ep=k["ep"], Es=k["Es"]) for k in pire["couches"]])
    un, libre = dict(base, mode="pied", x=.15), dict(g=0, d=0, b=0, h=0)
    r = node(CALC, [base, dict(base, mode="repartie"), un, dict(un, j=libre), dict(un, y=.15), dict(un, y=.15, j=libre)])
    for nom, x, ref in (("Deq", r[0]["D"], A["Deq"]), ("K", r[0]["K"], A["KDeq"]), ("bande soulevée", r[0]["Ls"], A["s"]["Lsb"]), ("presse au centre", r[0]["t"]["C"], A["m1"]["taux"]), ("enfoncement", r[0]["w"], A["m1"]["w"] * 1000),
                        ("îlot", r[1]["t"]["R"], A["stock"]["taux"]), ("charge étalée admissible", r[1]["adm"]["val"], A["adm"]["q_adm"]), ("bord relié", r[2]["t"]["B"], A["m3_un"]["conjugué"]["taux"]), ("bord libre", r[3]["t"]["B"], A["m3_un"]["non conjugué"]["taux"]),
                        ("angle relié", r[4]["t"]["A"], A["m2"]["3 angles"]["taux"]), ("angle libre", r[5]["t"]["A"], A["m2"]["aucun"]["taux"]), ("angle libre, charge admissible", r[5]["adm"]["val"], A["adm"]["angles"]["aucun"])):
        c.egal(f"fil rouge, {nom}", x, ref, 0.006)
    # 2. Dallages tirés au hasard : une, deux ou trois couches, joints et positions quelconques, charges qui plaquent ou non le bord
    al, cas = random.Random(11), []
    for i in range(120):
        L, mode = [al.uniform(3, 6), al.uniform(3, 6)], ("repartie", "machine", "pied", "machine")[i % 4]
        a, b = al.uniform(.6, 2.4), al.uniform(.6, 2.4)
        pres = lambda l, e: al.choice([e + al.uniform(.05, .6), l - e - al.uniform(.05, .6), l / 2])                                      # noqa: E731
        dx, dy = (a / 2, b / 2) if mode == "machine" else (0, 0)
        cas.append(dict(mode=mode, H=al.uniform(.1, .3), fck=al.uniform(16, 27), Lx=L[0], Ly=L[1], a=a, c=b, x=pres(L[0], dx), y=pres(L[1], dy), Q=al.uniform(5, 150), q=al.uniform(5, 60), j={k: al.randint(0, 1) for k in "gdbh"},
                        couches=[*([dict(ep=al.uniform(.1, .6), Es=al.uniform(20, 80))] if al.random() < .7 else []), dict(ep=al.uniform(.5, 6), Es=al.uniform(2, 30)), dict(ep=None, Es=al.uniform(20, 150))]))
    res = node(CALC, cas)
    for I, k in zip(cas, res):
        ref = reference(I)
        for cle in ("D", "K", "Ls", "Qb", "Qa", "sl", "w"):
            if cle in ref:
                c.egal(f"hasard, {cle}", k[cle], ref[cle])
        if set(k["t"]) != set(ref["t"]):
            c.faux.append(f"dallage : vérifications {sorted(k['t'])} au lieu de {sorted(ref['t'])}")
        for cle, x in ref["t"].items():
            c.egal(f"hasard, taux {cle}", k["t"].get(cle, 0), x)
    # 3. Charge admissible : le taux doit alors valoir 1
    for k in node(CALC, [dict(I, **{"q" if I["mode"] == "repartie" else "Q": k["adm"]["val"]}) for I, k in zip(cas, res)]):
        c.egal("charge admissible", max(k["t"].values()), 1.0, 0.002)
    # 4. Dallages entiers : machine n'importe où, à cheval ou non sur des joints ; chaque panneau chargé est recalculé ici, puis la carte est comparée au calcul direct
    cas = []
    for i in range(60):
        sx, sy = al.uniform(3, 6), al.uniform(3, 6)
        I = dict(mode="machine", H=al.uniform(.1, .25), fck=25, a=al.uniform(.6, 2.4), c=al.uniform(.6, 2.4), Q=al.uniform(5, 60), q=0, sx=sx, sy=sy, X=sx * al.uniform(2.2, 4), Y=sy * al.uniform(2.2, 4), nx=al.randint(1, 3), ny=al.randint(1, 3),
                 relie=dict(scie=al.randint(0, 1), coupe=al.randint(0, 1)), couches=[dict(ep=al.uniform(1, 4), Es=al.uniform(4, 30)), dict(ep=None, Es=60)], carte=[al.randrange(10 ** 6) for _ in range(12)] if i < 8 else None)
        I.update(x=al.uniform(I["a"] / 2, I["X"] - I["a"] / 2), y=al.uniform(I["c"] / 2, I["Y"] - I["c"] / 2))
        cas.append(I)
    for I, k in zip(cas, node(TOUT, cas)):
        ref, ls = {}, k["Ls"]
        P = [(I["x"] + i * I["a"] / 2, I["y"] + j * I["c"] / 2) for i in (-1, 1) for j in (-1, 1)]
        lie = lambda j, pres: j["genre"] != "bord" and I["relie"][j["genre"]] and not any(pres(p) for p in P)                            # noqa: E731
        for g0, g1 in zip(k["G"], k["G"][1:]):
            for b0, b1 in zip(k["B"], k["B"][1:]):
                x0, x1, y0, y1 = g0["pos"], g1["pos"], b0["pos"], b1["pos"]
                ici = [(x - x0, y - y0) for x, y in P if x0 <= x < x1 and y0 <= y < y1]
                if ici:
                    J = dict(g=lie(g0, lambda p: 0 < x0 - p[0] < ls), d=lie(g1, lambda p: 0 < p[0] - x1 < ls), b=lie(b0, lambda p: 0 < y0 - p[1] < ls), h=lie(b1, lambda p: 0 < p[1] - y1 < ls))
                    for cle, x in reference(dict(I, Lx=x1 - x0, Ly=y1 - y0, j=J, pieds=ici))["t"].items():
                        ref[cle] = max(ref.get(cle, 0), x)
        loin = dict(I, Lx=1e3, Ly=1e3, j=dict(g=1, d=1, b=1, h=1), pieds=[(x + 400, y + 400) for x, y in P])                      # les quatre pieds ensemble, sans joint
        ref["C"] = max(ref["C"], reference(loin)["t"]["C"])
        for cle in {*ref, *k["t"]}:
            c.egal(f"dallage entier, taux {cle}", k["t"].get(cle, 0), ref.get(cle, 0))
        for a, b in k["c"] or []:
            c.egal("carte", a, b, 0.002)
    return c.fin()
