"""controle_bois.py — contrôle du moteur « bois » du site (poutre en bois, renfort moisé, éclisse). Lancé par controle_web.py.

Second programme, écrit séparément du JavaScript : EN 1995-1-1 et EN 1993-1-8 par expressions fermées et intégration numérique (numpy), inertie des UPE d'après leurs cotes.
"""
from __future__ import annotations

import json
import math
import random
from pathlib import Path

import numpy as np

from moteur_web import node

U = json.loads((Path(__file__).resolve().parents[2] / "web/src/profils-u.json").read_text(encoding="utf-8"))
BOIS = dict(C18=(18, 3.4, 2.2, 9000, 320, 380, False), C24=(24, 4.0, 2.5, 11000, 350, 420, False), D24=(24, 3.7, 4.9, 10000, 485, 580, True))
KM = dict(permanent=(.6, .6, .5), long=(.7, .7, .55), moyen=(.8, .8, .65), court=(.9, .9, .7))
FY = dict(S235=235, S275=275, S355=355)
FU = dict(S235=360, S275=430, S355=490)
AS = {14: 115, 16: 157, 18: 192, 20: 245}
CB = {'c46': (400, .6), 'c56': (500, .6), 'c68': (600, .5), 'c88': (800, .6), 'c109': (1000, .5)}


def poutre(L, u, P, x, n=4000):
    """Moments et flèches (EI = 1) d'une poutre sur deux appuis, par intégration numérique."""
    z = np.linspace(0, L, n + 1)
    M = u * z * (L - z) / 2 + np.where(z <= x, P * z * (L - x) / L, P * x * (L - z) / L)
    th = np.concatenate([[0], np.cumsum((M[1:] + M[:-1]) / 2)]) * L / n
    y = np.concatenate([[0], np.cumsum((th[1:] + th[:-1]) / 2)]) * L / n
    return z, M, y[-1] * z / L - y


def johansen(d, t2, rk, dur, n, fub, tw=None, t1=None):
    f2 = .082 * (1 - .01 * d) * rk / ((.90 if dur else 1.35) + .015 * d)
    My = .3 * fub * d ** 2.6
    if tw:
        if n == 1:
            mince = min(.4 * f2 * t2 * d, 1.15 * math.sqrt(2 * My * f2 * d))
            epais = min(f2 * t2 * d, f2 * t2 * d * (math.sqrt(2 + 4 * My / (f2 * d * t2 ** 2)) - 1), 2.3 * math.sqrt(My * f2 * d))
        else:
            mince = min(.5 * f2 * t2 * d, 1.15 * math.sqrt(2 * My * f2 * d))
            epais = min(.5 * f2 * t2 * d, 2.3 * math.sqrt(My * f2 * d))
        return np.interp(tw, [.5 * d, d], [mince, epais]) / 1000
    f1 = .082 * (1 - .01 * d) * 480 / (1.30 + .015 * d)
    be = f2 / f1
    j = 1.05 * f1 * t1 * d / (2 + be) * (math.sqrt(2 * be * (1 + be) + 4 * be * (2 + be) * My / (f1 * d * t1 ** 2)) - be)
    k = 1.15 * math.sqrt(2 * be / (1 + be)) * math.sqrt(2 * My * f1 * d)
    if n == 2:
        return min(f1 * t1 * d, .5 * f2 * t2 * d, j, k) / 1000
    r = t2 / t1
    c = f1 * t1 * d / (1 + be) * (math.sqrt(be + 2 * be ** 2 * (1 + r + r ** 2) + be ** 3 * r ** 2) - be * (1 + r))
    e = 1.05 * f1 * t2 * d / (1 + 2 * be) * (math.sqrt(2 * be ** 2 * (1 + be) + 4 * be * (1 + 2 * be) * My / (f1 * d * t2 ** 2)) - be)
    return min(f1 * t1 * d, f2 * t2 * d, c, j, e, k) / 1000


def pression(e, p, eb, pb, d, d0, t, fu, fub):
    al = [e / 3 / d0, fub / fu, 1] + ([p / 3 / d0 - .25] if p else [])
    k1 = [2.8 * eb / d0 - 1.7, 2.5] + ([1.4 * pb / d0 - 1.7] if pb else [])
    return max(0, min(k1)) * min(al) * fu * d * t / 1.25 / 1000


def bois(c):
    for p in U:                                              # l'inertie imprimée des UPE, retrouvée d'après les cotes, congés compris
        if p["nom"].startswith("UPE"):
            h, b, tw, tf, r = (p[k] for k in ("h", "b", "tw", "tf", "r"))
            hi, a = h - 2 * tf, (1 - math.pi / 4) * r ** 2
            c.egal(p["nom"] + " Iy", (b * h ** 3 - (b - tw) * hi ** 3) / 12 + 2 * a * (hi / 2 - .2234 * r) ** 2, p["Iy"] * 1e4, .012)
            c.egal(p["nom"] + " A", 2 * b * tf + hi * tw + 2 * a, p["A"] * 100, .012)
    al, cas = random.Random(13), []
    for _ in range(260):
        L, nom, n = al.uniform(2.5, 8), al.choice(list(BOIS)), al.choice([0, 1, 2, 2])
        b, h = al.uniform(.06, .3), al.uniform(.1, .35)
        I = dict(mode=al.choice(["repartie", "ponctuelle"]), L=L, b=b, h=h, pa=al.choice([0, 0, .005]), e=al.uniform(.4, 3.5), la=al.uniform(.06, .25), bois=nom, service=al.randrange(3), duree=al.choice(["long", "moyen", "court"]),
                 g=al.uniform(.5, 3), q=al.uniform(.5, 4), Q=al.uniform(1, 15), x=al.uniform(0, L), psi2=al.uniform(0, .8), lI=300, lF=250, Em=None, R=None)
        if n:
            u = al.choice([p for p in U if p["h"] <= max(100, h * 1000)])
            I["R"] = dict(n=n, genre=al.choice("UUUK"), u=u, t=al.choice([27, 45, 75]) / 1000, hk=h * al.uniform(.7, 1), nuance=al.choice(list(FY)), pose=al.choice(["soulagee", "charge"]), appui=al.choice(["mur", "poutre"]), la=I["la"], db=al.choice([14, 16, 18, 20]), clb=al.choice(list(CB)), calage=al.choice(["centre", "contact"]), sb=al.uniform(.2, .8), nbout=al.randint(1, 4),
                          eclisse=al.choice(["auto", "oui"]), pos=al.uniform(.2, .5), pmax=al.uniform(30, 100), X=dict(plats=al.choice(["bas", "bas", "deux"]), nf=al.randint(3, 6), nw=al.choice([4, 6, 8, 10, 12]), d=al.choice(list(AS)), cl=al.choice(list(CB)), nuP=al.choice(list(FY)), ta=al.uniform(5, 16), tp=al.uniform(5, 16), p1=al.uniform(50, 120), serrage="ajuste", mu=.3))
        cas.append(I)
    prog = """import * as m from './moteur-bois.js'; const calc = I => { const J = { ...I, bois: m.CLASSES[I.bois] }; if (I.R) J.R = { ...I.R, S: I.R.genre === 'U' ? m.enU(I.R.u) : m.enK(I.R.t, I.R.hk) };
      const r = m.verifier(J), t = {}; r.V.forEach(v => t[v.id] = [v.a, v.b]); const a = m.admissible(J).tout.val, k = m.mesure(J, 20, .5); return { t, a, seul: a > 0 ? Math.max(...m.verifier({ ...J, [I.mode === 'repartie' ? 'q' : 'Q']: 1 }, a).V.map(v => v.taux)) : null, z: r.X?.z, n: r.D?.n, poids: r.D?.poids, debut: k.debut, E: k.E }; };"""
    for I, k in zip(cas, node(prog, cas)):
        fm, fv, fc, E, rk, rm, dur = BOIS[I["bois"]]
        L, R, t, s = I["L"], I["R"], k["t"], I["service"]
        b, h, kd = I["b"] - 2 * I["pa"], I["h"] - 2 * I["pa"], (.6, .8, 2)[s]
        P, x = (0, L / 2) if I["mode"] == "repartie" else (I["Q"], I["x"])
        g, q, EI = I["g"] * I["e"] + rm * 9.81e-3 * I["b"] * I["h"], I["q"] * I["e"], E * 1e3 * b * h ** 3 / 12
        n = R["n"] if R else 0
        acier = bool(R) and R["genre"] == "U"
        u = R["u"] if R else None
        EIr = 0 if not R else n * 210e6 * u["Iy"] * 1e-8 if acier else n * 13800e3 * R["t"] * R["hk"] ** 3 / 12
        m = 0 if not R else u["G"] if acier else 510 * R["t"] * R["hk"]
        gr = n * m * 9.81e-3
        ri = EIr / (EI + EIr)
        rf = EIr / (EI / (1 + kd) + EIr) if acier else ri
        dir_, com = (g, gr) if R and R["pose"] == "charge" else (0, g + gr)
        km, kp = KM[I["duree"]][s], KM["permanent"][s]
        W = b * h * h / 6
        if R:                                                # files de boulons, haut et bas, et trous déduits
            db = R["db"] / 1000
            hS = u["h"] / 1000 if acier else R["hk"]
            haut_ = 0 if R["calage"] == "contact" else (I["h"] - hS) / 2
            bord = (u["tf"] + u["r"]) / 1000 + db if acier else 4 * db
            f1 = max(I["pa"] + 4 * db, haut_ + bord)
            f2 = min(I["h"] - I["pa"] - 4 * db, haut_ + hS - bord)
            r1, r2 = math.ceil(round(f1 * 200, 5)) / 200, math.floor(round(f2 * 200, 5)) / 200
            dispo = max(.001, 4 * db - (f1 - f2) / 2) if f1 > f2 else 4 * db
            if r2 - r1 > .004:
                dispo = max(dispo, min(r1 - I["pa"], I["h"] - I["pa"] - r2))
            else:
                r1 = r2 = (f1 + f2) / 2
            c.egal("distance aux bords", t["lD"][0] / t["lD"][1], 4 * db / dispo, .003)
            tr = db + .001
            iT = lambda ep, axe: ep * (tr ** 3 / 12 + tr * max((r1 - axe) ** 2, (r2 - axe) ** 2))
            W = (b * h ** 3 / 12 - iT(b, I["h"] / 2)) / (h / 2)
        kh = min(1.3, max(1, (.15 / h) ** .2))
        cas2 = [(1.35 * dir_, 1.35 * com, 0, kp), (1.35 * dir_, 1.35 * com + 1.5 * q, 1.5 * P, km)]
        V = lambda w, F: w * L / 2 + F * max(x, L - x) / L
        mur = bool(R) and R["appui"] == "mur"
        tM = max(poutre(L, a + (1 - ri) * w, (1 - ri) * F, x)[1].max() / W / 1000 / (kk * kh * fm / 1.3) for a, w, F, kk in cas2)
        part = 1 - ri if mur else 1
        tV = max(1.5 * V(a + part * w, part * F) / (.67 * b * h) / 1000 / (kk * fv / 1.3) for a, w, F, kk in cas2)
        tR = max(V(a + part * w, part * F) / (b * (I["la"] + min(.03, I["la"]))) / 1000 / (kk * fc / 1.3) for a, w, F, kk in cas2)
        for i, v in (("bM", tM), ("bV", tV), ("bR", tR)):
            c.egal("bois " + i, t[i][0] / t[i][1], v, .003)
        w1 = poutre(L, dir_, 0, x)[2] / EI
        c.egal("flèche au début", t["wI"][0], (w1 + poutre(L, com + q, P, x)[2] / (EI + EIr)).max() * 1000, .003)
        EIf = EI / (1 + kd) + (EIr if acier else EIr / (1 + kd))
        c.egal("flèche finale", t["wF"][0], (w1 * (1 + kd) + poutre(L, com + I["psi2"] * q, I["psi2"] * P, x)[2] / EIf + poutre(L, (1 - I["psi2"]) * q, (1 - I["psi2"]) * P, x)[2] / (EI + EIr)).max() * 1000, .003)
        c.egal("flèche mesurée", k["debut"], 5 * (g + .5 * I["e"]) * L ** 4 / 384 / EI * 1000, .003)
        c.egal("module mesuré", k["E"], E * k["debut"] * (1 + kd) / 20, .003)
        if k["seul"]:
            c.egal("charge admissible", k["seul"], 1, .001)
        if not R:
            continue
        _, uu, F, _ = cas2[1]
        z, M, _ = poutre(L, rf * uu / n, rf * F / n, x)
        Vr = V(rf * uu, rf * F) / n
        fy = FY[R["nuance"]]
        MR, VR = (u["Wel"] * fy / 1000, u["Avz"] * fy / math.sqrt(3) / 10) if acier else (R["t"] * R["hk"] ** 2 / 6 * km * min(1.2, (.3 / R["hk"]) ** .12) * 44 / 1.2 * 1000, R["t"] * R["hk"] / 1.5 * km * 4.2 / 1.2 * 1000)
        MR *= 1 - iT(u["tw"] / 1000 if acier else R["t"], haut_ + hS / 2) / (u["Iy"] * 1e-8 if acier else R["t"] * hS ** 3 / 12)
        c.egal("renfort M", t["rM"][0] / t["rM"][1], M.max() / MR, .003)
        c.egal("renfort V", t["rV"][0] / t["rV"][1], Vr / VR, .003)
        FR = km / 1.3 * johansen(R["db"], b * 1000, rk, dur, n, CB[R["clb"]][0], **(dict(tw=u["tw"]) if acier else dict(t1=R["t"] * 1000)))
        # Boulons du bois : écart maximal sb, aucun au droit des éclisses des deux côtés ; largeur portée par le plus chargé
        dt = R["X"]["d"] + (2 if R["X"]["d"] >= 16 else 1)
        demi = (math.ceil(2 * dt / 5) * 5 * 2 + (R["X"]["nf"] - 1) * R["X"]["p1"] + 52.5) / 1000 if k["n"] > 1 else 0
        o = min(R["pos"], 1 - R["pos"]) * L
        zz = {1: [], 2: [o] + ([L - o] if n > 1 else []), 3: [o, L - o]}[k["n"]]
        occupe = []
        for c0 in sorted(set(zz)):
            if occupe and c0 - demi < occupe[-1][1] + .1:
                occupe[-1] = (occupe[-1][0], c0 + demi)
            else:
                occupe.append((c0 - demi, c0 + demi))
        fin = 0 if mur else .06 + (R["nbout"] - 1) * 5 * R["db"] / 1000
        d0_ = min(L / 2, R["sb"] / 2 if mur else fin + R["sb"])
        libres = list(zip([d0_] + [b_ for _, b_ in occupe], [a_ for a_, _ in occupe] + [L - d0_]))
        pos = []
        for rang, (p_, q_) in enumerate(libres):
            if q_ - p_ < .1:
                bord = q_ if rang == 0 else p_
                pos += [bord] if .03 < bord < L - .03 else []
            else:
                pos += list(np.linspace(p_, q_, math.ceil((q_ - p_) / R["sb"] - 1e-6) + 1))
        if mur:                                              # les boulons de rive portent jusqu'à l'appui
            limites = [0] + [(a_ + b_) / 2 for a_, b_ in zip(pos, pos[1:])] + [L]
        else:
            tous = [fin] + pos + [L - fin]
            limites = [(a_ + b_) / 2 for a_, b_ in zip(tous, tous[1:])]
        ecart = max(b_ - a_ for a_, b_ in zip(limites, limites[1:]))
        FB = rf * uu / n * ecart + rf * F / n / 2
        c.egal("boulon bois", t["lB"][0] / t["lB"][1], FB / FR, .003)
        he = min(h / 2, r1 - I["pa"], h if mur else I["h"] - I["pa"] - r2)
        c.egal("fendage", t["lF"][0] / t["lF"][1], n * (FB if mur else max(FB, Vr)) / (km / 1.3 * 14 * b * 1000 * math.sqrt(he * 1000 / (1 - he / h)) / 1000), .003)
        if not mur:
            c.egal("boulons des bouts", t["lE"][0] / t["lE"][1], Vr / R["nbout"] / FR, .003)
        if k.get("z") is None:
            continue
        # Éclisse, à la place que le site a jugée la pire : plats traités en fibres, boulons d'âme en groupe élastique
        X = R["X"]
        d, d0, al5 = X["d"], X["d"] + (2 if X["d"] >= 16 else 1), lambda v: math.ceil(round(v / 5, 6)) * 5
        fub, av = CB[X["cl"]]
        e1, e2, hp, ta, tp, fu, fup, fyp = al5(2 * d0), al5(1.2 * d0), u["d"] // 5 * 5, X["ta"], X["tp"], FU[R["nuance"]], FU[X["nuP"]], FY[X["nuP"]]
        p1, nf, nc, H = X["p1"], X["nf"], X["nw"] // 2, u["h"]
        p2, plat, lf = hp - 2 * e2, u["b"] - u["tw"] - u["r"], (nf - 1) * p1
        if p2 < 2.4 * d0:
            continue
        pm = min(14 * min(u["tw"], ta), 200) // 5 * 5
        pw = p1 if nc == nf and p1 <= pm else min(lf / (nc - 1) // 5 * 5, pm)
        demi = 2.5 + 2 * e1 + lf
        zz = np.linspace(max(0, k["z"] - demi / 1000), min(L, k["z"] + demi / 1000), 401)
        Mx = np.interp(zz, z, M).max()
        T = lambda a: abs(rf * uu / n * (L / 2 - a)) + rf * F / n * (L - x if a <= x else x) / L
        Vx = max(T(zz[0]), T(zz[-1]))
        c.egal("éclisse, moment", t["xN"][0], Mx, .004)
        ys = np.arange(-H / 2 - tp, H / 2 + tp, .02) + .01
        larg = np.where(np.abs(ys) < hp / 2, ta * (1 - (np.abs(np.abs(ys) - p2 / 2) < d0 / 2)), 0)
        bas = np.where(ys > H / 2, u["b"] - d0, 0)
        haut = np.where(ys < -H / 2, u["b"] - d0, 0) if X["plats"] == "deux" else 0 * ys
        w = larg + bas + haut
        yc = (w * ys).sum() / w.sum()
        sig = Mx * 1e6 * (ys - yc) / ((w * (ys - yc) ** 2).sum() * .02)
        N, Nw, Mw = (sig * bas).sum() * .02, (sig * larg).sum() * .02, (sig * larg * ys).sum() * .02
        c.egal("éclisse, plats", t["xP"][0] / t["xP"][1], np.abs(sig[w > 0]).max() / fyp, .006)
        c.egal("éclisse, tranchant du plat", t["xV"][1], ta * (hp - 2 * d0) / 1.5 * fyp / math.sqrt(3) / 1000, .003)
        ef = max(al5(1.2 * d0), (plat - d) // 5 * 5)
        FvR, red = av * fub * AS[d] / 1.25 / 1000, lambda l: min(1, max(.75, 1 - (l - 15 * d) / 200 / d))
        pr = lambda e, p, eb, pb, tu, tq: min(pression(e, p, eb, pb, d, d0, tu, fu, fub), pression(e, p, eb, pb, d, d0, tq, fup, fub))
        c.egal("éclisse, boulons d'aile", t["xB"][0] / t["xB"][1], N / 1000 / nf / min(FvR * red(lf), pr(e1, p1, ef, 0, u["tf"], tp)), .006)
        pts = np.array([(i * pw, s_ * p2 / 2) for i in range(nc) for s_ in (-1, 1)])
        cg = pts[:, 0].mean()
        rel = pts - [cg, 0]
        Mg = Mw + Vx * 1000 * (2.5 + e1 + cg)
        J = (rel ** 2).sum()
        fx = (abs(Nw) / len(pts) + Mg * np.abs(rel[:, 1]) / J) / 1000
        fz = (Vx * 1000 / len(pts) + Mg * np.abs(rel[:, 0]) / J) / 1000
        taux = max((np.hypot(fx, fz) / FvR / red((nc - 1) * pw)).max(), fx.max() / pr(e1, pw, e2, p2, u["tw"], ta), fz.max() / pr(e2, p2, e1, pw, u["tw"], ta))
        c.egal("éclisse, boulons d'âme", t["xW"][0] / t["xW"][1], taux, .006)
        trous = [(d0 * u["tw"], p2 / 2), (d0 * u["tw"], -p2 / 2), (d0 * u["tf"], (H - u["tf"]) / 2)] + ([(d0 * u["tf"], -(H - u["tf"]) / 2)] if X["plats"] == "deux" else [])
        At = u["A"] * 100 - sum(a for a, _ in trous)
        g_ = -sum(a * y for a, y in trous) / At
        c.egal("éclisse, U percé", t["xN"][1], (u["Iy"] * 1e4 - sum(a * y * y for a, y in trous) - At * g_ ** 2) / (H / 2 + abs(g_)) * fy / 1e6, .004)
    return c.fin()
