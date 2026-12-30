"""controle_web.py — contrôle les moteurs du site « Calcul de béton armé » et les clés de textes, puis écrit web/src/donnees.json.

Références : programmes du guide (calculs.py, mezzanine, poteaux, zone_c), DTA KP1, exemples publiés par CalculPro (DE/sites-web/calculpro).
Au premier écart, il s'arrête et le site n'est pas construit.

    python travail/outils/controle_web.py   (recette « just web »)
"""
from __future__ import annotations

import json
import math
import random
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import controle_acier as AI  # noqa: E402
import controle_bois as BO  # noqa: E402
import controle_dallage as DA  # noqa: E402
import controle_linteau as LI  # noqa: E402
import controle_mur as MU  # noqa: E402
import controle_nouveaux as NO  # noqa: E402
import controle_plancher as D  # noqa: E402
import controle_poutrelles as PO  # noqa: E402
from moteur_web import node  # noqa: E402

PROJET = Path(__file__).resolve().parents[2]
B, MZ = D.B, D.MZ
b = B["donnees"]
PT, RV = D.lire("poteaux.json"), D.lire("renvois.json")
AC = D.lire("investigations.json")["aciers"]                 # panneaux de l'ADETS : fiche n° 23 (2021) et livre de 2007


class Controle:
    def __init__(self, nom):
        self.nom, self.n, self.pire, self.faux = nom, 0, 0.0, []

    def egal(self, quoi, x, ref, tol=0.002):
        ec = abs(x - ref) / max(abs(ref), 1e-9)
        self.n, self.pire = self.n + 1, max(self.pire, ec)
        if ec > tol:
            self.faux.append(f"{self.nom}, {quoi} : site {x:.5g}, référence {ref:.5g} ({ec:.2%})")

    def fin(self):
        if self.faux:
            print(*self.faux[:40], sep="\n")
            raise SystemExit(f"{len(self.faux)} écart(s) sur {self.n} contrôles ({self.nom}) : site non construit")
        return self.n, self.pire


def poutre():
    c = Controle("poutre")
    calc = "import * as m from './moteur-poutre.js'; const calc = I => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = v.taux); return { t, MEd: r.MEd, VEd: r.VEd, MRd: r.R.MRd, VRd: r.T.VRd, adm: m.admissible(I) }; };"
    gn = B["g_poutre"] - 25 * b["bw"] * (b["hp"] - b["h"])
    base = dict(mode="repartie", L=b["Lp"], b=b["bw"], h=b["hp"], hf=b["h"], beff=B["poutre"]["beff"]["beff"], As=b["As_poutre"], d=b["d_poutre"], Asw=b["Asw"], s=b["s"], fck=b["fck"], fyk=b["fyk"],
                g=gn, q=2.5 * b["entraxe"], Q=0, x=b["Lp"] / 2, psi2=0.8)
    al, cas = random.Random(3), [base]
    for _ in range(60):
        h, te = al.uniform(.3, .9), al.random() < .5
        L, bw = al.uniform(3, 10), al.uniform(.18, .4)
        cas.append(dict(base, mode=al.choice(["repartie", "ponctuelle"]), L=L, b=bw, h=h, hf=al.uniform(.1, .2) if te else 0, beff=bw + al.uniform(.3, 2) if te else 0, As=al.uniform(4, 30) * 1e-4, d=h - .05,
                        s=al.uniform(.1, .3), fck=al.uniform(16, 27), fyk=al.choice([235., 400., 500.]), g=al.uniform(2, 20), q=al.uniform(1, 15), Q=al.uniform(5, 80), x=al.uniform(0, L)))
    r = node(calc, cas)
    present = MZ["criteres"]["poutre"]["present"]
    c.egal("fil rouge, MRd", r[0]["MRd"], B["poutre"]["flex"]["MRd"])
    c.egal("fil rouge, flèche totale", r[0]["t"]["F"], present["taux"], 0.01)       # périmètre de séchage : dalle associée seule, au lieu de l'entraxe
    c.egal("fil rouge, flèche ajoutée", r[0]["t"]["A"], present["taux500"], 0.01)
    c.egal("fil rouge, charge admissible", r[0]["adm"]["resistance"]["val"], B["q_adm"] * b["entraxe"])
    for I, k in zip(cas, r):
        be, ac = C.beton_ec2(I["fck"]), C.acier_ec2(I["fyk"])
        beff = max(I["beff"], I["b"])
        hf = I["hf"] if I["beff"] > I["b"] else 0
        g = I["g"] + 25 * I["b"] * (I["h"] - hf)
        e = C.moment_max_poutre_isostatique(I["L"], 1.35 * g + 1.5 * I["q"], [(1.5 * I["Q"], I["x"])] if I["mode"] == "ponctuelle" else [], [])
        c.egal("MEd", k["MEd"], e["Mmax"])
        c.egal("VEd", k["VEd"], e["Vmax"])
        c.egal("MRd", k["MRd"], C.flexion_te(I["As"], I["d"], I["b"], beff, hf or I["h"], be, ac)["MRd"])
        c.egal("VRd", k["VRd"], C.effort_tranchant_cadres(I["Asw"], I["s"], I["b"], I["d"], be, ac)["VRd"])
    # Sections très armées, jusqu'à trois fois la limite : équilibre refait par tranches de béton, autre méthode que celle du moteur
    cas = [dict(b=al.uniform(.15, .5), h=al.uniform(.2, .9), fck=al.uniform(10, 40), fyk=al.choice([235., 400., 500.]), p=al.uniform(.002, .06)) for _ in range(60)]
    prog = "import { flexionTe } from './moteur.js'; const calc = I => { const d = I.h - .05; return flexionTe(I.p * I.b * d, d, I.b, I.b, I.h, I.fck / 1.5, I.fyk / 1.15); };"
    res = node(prog, cas)
    for I, k in zip(cas, res):
        d = I["h"] - .05
        c.egal("très armée, MRd", k["MRd"], mrd(0, I["b"], I["h"], I["fck"] / 1.5, I["fyk"] / 1.15, [(d, I["p"] * I["b"] * d)], 12000), .002)
    if sum(not k["plast"] for k in res) < 15:
        raise SystemExit("poutre : trop peu de sections très armées essayées")
    # Ancrage des barres sur l'appui (8.4.4, 9.2.1.4) : programme complements.py, 4 et 2 barres, sans et avec crosse
    A = D.lire("complements.json")["ancrage"]
    for etat, e in A["cas"].items():
        for nb, crosse, ref in ((4, 0, e["4"]["doux"]), (2, 0, e["2"]["doux"]), (2, 1, e["crosse2"]["doux"])):
            k, = node("import { ancrage, tranchantCadres } from './moteur.js'; const calc = I => ancrage(I.V, tranchantCadres(I.Asw, I.s, I.b, I.d, I.fck, I.fck / 1.5, I.fyk / 1.15), I.na, .02, I.la, I.fck, I.fyk / 1.15, I.crosse);", [dict(base, V=e["V"], na=nb, la=A["dispo"], crosse=crosse)])
            for x, y in (("cot", "cot"), ("F", "F"), ("sig", "sigma"), ("lbd", "lbd")):
                c.egal(f"ancrage {etat} {nb}, {y}", k[x], ref[y])
    # Chapeaux, aciers rouillés, aciers ajoutés : équilibre refait ici
    calc2 = "import * as m from './moteur-poutre.js'; const calc = I => { const r = m.verifier(I); return { MEd: r.MEd, VEd: r.VEd, Ma: r.Ma, xd: r.H && r.H.xd, MRd: r.R.MRd, As: r.As, dm: r.dm }; };"
    cas = [dict(base, cg=al.choice([0, 1]), cd=al.choice([0, 1]), Ash=al.uniform(1, 12) * 1e-4, dh=base["h"] - .05, Asp=al.choice([0, 4e-4]), dp=base["h"] + .02, q=al.uniform(2, 15)) for _ in range(30)]
    for I, k in zip(cas, node(calc2, cas)):
        be, ac, L = C.beton_ec2(I["fck"]), C.acier_ec2(I["fyk"]), I["L"]
        p = 1.35 * (I["g"] + 25 * I["b"] * (I["h"] - I["hf"] + (.06 if I["Asp"] else 0))) + 1.5 * I["q"]
        xd = I["Ash"] * ac["fyd"] / (.8 * I["b"] * be["fcd"]) / I["dh"]
        MRa = I["Ash"] * ac["fyd"] * I["dh"] * (1 - .4 * xd) * 1000
        m = min(MRa, p * L * L / 16) if (I["cg"] or I["cd"]) and xd <= .25 else 0
        xs = [L * i / 4000 for i in range(4001)]
        c.egal("continuité, MEd", k["MEd"], max(p * x * (L - x) / 2 - m * (I["cg"] * (1 - x / L) + I["cd"] * x / L) for x in xs))
        c.egal("continuité, VEd", k["VEd"], p * L / 2 + abs(I["cg"] - I["cd"]) * m / L)
        A_ = I["As"] + I["Asp"]
        c.egal("aciers ajoutés, MRd", k["MRd"], C.flexion_te(A_, (I["As"] * I["d"] + I["Asp"] * I["dp"]) / A_, I["b"], I["beff"], I["hf"], be, ac)["MRd"])
    # Armatures nécessaires et barres du commerce : résistance refaite par calculs.py, barre par barre
    calc3 = "import * as m from './moteur-poutre.js'; const calc = I => { const r = m.verifier(I, 1, { sansFleche: true }), Z = m.armatures(I, r); return { MEd: r.MEd, VEd: r.VEd, VRc: r.VRc, Z }; };"
    cas = []
    for _ in range(40):
        h, te, o = al.uniform(.35, .9), al.random() < .4, al.choice([12, 16, 20])
        bw = al.uniform(.2, .45)
        cas.append(dict(base, L=al.uniform(4, 8), b=bw, h=h, d=h - .03 - .008 - o / 2000, hf=.15 if te else 0, beff=bw + 1 if te else 0, q=al.uniform(2, 25), o=o, phi=o / 1000, oc=8, br=2, n=4))
    vus = 0
    for I, k in zip(cas, node(calc3, cas)):
        be, ac, Z = C.beton_ec2(I["fck"]), C.acier_ec2(I["fyk"]), k["Z"]
        hf, beff = I["hf"] or I["h"], max(I["beff"], I["b"])
        MR = lambda A, d: C.flexion_te(A, d, I["b"], beff, hf, be, ac)["MRd"]
        if not Z["possible"]:
            continue
        c.egal("acier nécessaire", MR(Z["As"], I["d"]), k["MEd"])
        for x in Z["choix"]:
            A, vus = x["n"] * math.pi * (x["o"] / 1000) ** 2 / 4, vus + 1
            place = x["n"] / x["lits"] * (x["o"] / 1000) + (x["n"] / x["lits"] - 1) * max(.025, x["o"] / 1000)
            if MR(A, x["d"]) < k["MEd"] * .9999 or A < Z["min"] * .9999 or place > I["b"] - 2 * (.03 + .008) + 1e-6:
                raise SystemExit(f"poutre : {x['n']} HA {x['o']} proposé à tort")
            c.egal("barres du commerce, MRd", x["MRd"], MR(A, x["d"]))
        for x in Z["cadres"]:
            T = C.effort_tranchant_cadres(2 * math.pi * (x["o"] / 1000) ** 2 / 4, x["s"], I["b"], I["d"], be, ac)["VRd"]
            if T < k["VEd"] * .9999 or x["s"] > .75 * I["d"] + 1e-9:
                raise SystemExit(f"poutre : cadres HA {x['o']} tous les {x['s']} m proposés à tort")
    if vus < 40:
        raise SystemExit("poutre : trop peu de barres du commerce essayées")
    k, = node("import { reste } from './moteur.js'; const calc = ([o, r]) => reste(o, r);", [[16, 14]])
    c.egal("rouille, Ø restant", k, 14)
    return c.fin()


def poteau():
    c = Controle("poteau")
    calc = "import * as m from './moteur-poteau.js'; const calc = I => { const r = m.verifier(I); return { X: r.X, X1: r.X1, Y: r.Y, NEd: r.NEd, NRd: r.NRd, V: r.V, adm: m.admissible(I) }; };"
    h = PT["hyp"]
    base = dict(b=h["cote"], h=h["cote"], H=h["H"], beta=1, nx=2, ny=2, phi=h["phi"], c=h["d2"], fck=b["fck"], fyk=b["fyk"], phief=(1 / 0.7 - 1) / 0.2, C=1.7, NQ=0)       # A = 0,7 et C = 1,7 : hypothèses du guide
    pot = [p for e in PT["etats"].values() for p in e]
    r = node(calc, [dict(base, NG=p["NEd"] / 1.35 - h["poids"], M=p["M1"]) for p in pot])
    for p, k in zip(pot, r):
        for cle, x in (("NEd", k["NEd"]), ("lam_lim", k["X1"]["lim"]), ("MEd", k["X1"]["MEd"]), ("MRd", k["X1"]["MRd"])):
            c.egal(f"guide, {cle}", x, p[cle])
    c.egal("guide, élancement", r[0]["X"]["lam"], h["lam"])
    # Exemple publié par CalculPro : 25 × 25, 4 HA12, l0 = 3 m, C25/30, NEd = 800 kN ; valeurs arrondies, diagramme parabole-rectangle
    I = dict(b=.25, h=.25, H=3, beta=1, nx=2, ny=2, phi=.012, c=.037, fck=25, fyk=500, phief=2, NG=800 / 1.35 - 25 * .0625 * 3, NQ=0, M=0)
    k, = node(calc, [I])
    for quoi, x, ref, tol in (("λ", k["X"]["lam"], 41.6, .002), ("Kr", k["X"]["Kr"], .53, .01), ("Kφ", k["X"]["Kphi"], 1.40, .005), ("e2", k["X"]["e2"], .0152, .01), ("d", k["X"]["d"], .213, .002), ("MRd", k["X"]["MRd"], 35.77, .05)):
        c.egal(f"CalculPro, {quoi}", x, ref, tol)
    c.egal("CalculPro, MEd", k["X"]["MEd"], 34.16, .001)      # excentricité minimale et imperfection additionnées
    c.egal("CalculPro, écart total", k["X"]["etot"], .0427, .002)
    # Armatures nécessaires : la section trouvée ramène le taux à 1 ; chaque barre proposée est recalculée, MRd par tranches de béton
    al2, vus, justes = random.Random(8), 0, 0
    essais = [I] + [dict(I, b=al2.uniform(.2, .4), h=al2.uniform(.2, .5), H=al2.uniform(2.5, 5), beta=al2.choice([.7, 1, 2]), NG=al2.uniform(200, 1400), M=al2.uniform(0, 40)) for _ in range(40)]
    prog = "import * as m from './moteur-poteau.js'; const taux = I => Math.max(...m.verifier(I).V.map(v => v.taux)); const calc = I => { const Z = m.armatures(I), n = 2 * (I.nx + I.ny) - 4; return { Z, juste: Z.As ? taux({ ...I, phi: Math.sqrt(4 * Z.As / n / Math.PI) }) : null, NEd: m.verifier(I).NEd, choix: Z.choix.map(x => m.verifier({ ...I, nx: x.nx, ny: x.ny, phi: x.o / 1000, c: I.c + (x.o / 1000 - I.phi) / 2 })) }; };"
    for J, k in zip(essais, node(prog, essais)):
        if k["juste"] is not None:
            justes += 1
            c.egal("armatures, taux à la section nécessaire", k["juste"], 1, 1e-4)
        for x, v in zip(k["Z"]["choix"], k["choix"]):
            vus += 1
            c.egal("armatures, section", v["As"], x["n"] * math.pi * (x["o"] / 1000) ** 2 / 4, 1e-9)
            for D in (v["X"], v["Y"]):
                if D["N"] < .98 * v["NRd"] and mrd(D["N"], D["b"], D["h"], J["fck"] / 1.5, J["fyk"] / 1.15, D["L"]) < D["MEd"] * .99:
                    raise SystemExit(f"poteau : {x['n']} HA {x['o']} proposé à tort")
            if v["As"] < v["AsMin"] * .999 or v["As"] > v["AsMax"] * 1.001 or k["NEd"] > v["NRd"] * 1.0001:
                raise SystemExit(f"poteau : {x['n']} HA {x['o']} hors limites")
    k, = node("import { armatures, recoupe } from './moteur-poteau.js'; const calc = I => armatures(I).choix.map(x => ({ avis: x.avis, vrai: recoupe({ ...I, nx: x.nx, ny: x.ny, phi: x.o / 1000, c: I.c + (x.o / 1000 - I.phi) / 2 })?.taux ?? null }));", [I])
    if not any(x["avis"] is not None and x["avis"] <= 1 for x in k) or any(x["avis"] is not None and abs(x["avis"] - x["vrai"]) > 1e-9 for x in k):
        raise SystemExit("poteau : aucune solution admise par le second avis, ou second avis faux")
    if vus < 40 or justes < 8:
        raise SystemExit(f"poteau : trop peu d'armatures essayées ({vus}, {justes})")
    # Autres poteaux : équilibre de la section refait par tranches de béton, hors du moteur ; charge admissible : taux de 1
    al, cas = random.Random(5), []
    for _ in range(40):
        cas.append(dict(b=al.uniform(.2, .5), h=al.uniform(.2, .6), H=al.uniform(2, 5), beta=1, nx=al.randint(2, 4), ny=al.randint(2, 4), phi=al.choice([.012, .016, .02]), c=.045, fck=al.uniform(16, 35), fyk=al.choice([400., 500.]), phief=2, NG=al.uniform(50, 700), NQ=0, M=al.uniform(0, 30)))
    for I, k in zip(cas, node(calc, cas)):
        if k["NEd"] < .98 * k["NRd"]:
            t = {}
            for nom, N in (("majoré", k["NEd"]), ("poids seul à 1,0", I["NG"] + 25 * I["b"] * I["h"] * I["H"])):         # EN 1990, tableau A1.2 (B) : G favorable ; moment du second ordre refait ici
                l0, omega, n = I["H"], k["X"]["As"] * I["fyk"] / 1.15 / (I["b"] * I["h"] * I["fck"] / 1.5), N / (I["b"] * I["h"] * I["fck"] / 1.5 * 1000)
                lam, e2 = l0 * math.sqrt(12) / I["h"], 0
                if lam > 20 / 1.4 * math.sqrt(1 + 2 * omega) * .7 / math.sqrt(n):
                    e2 = max(0, min(1, (1 + omega - n) / (.6 + omega))) * max(1, 1 + (.35 + I["fck"] / 200 - lam / 150) * 2) * I["fyk"] / 1.15 / 2e5 / (.45 * k["X"]["d"]) * l0 ** 2 / 10
                t[nom] = (max(I["M"], N * max(.02, I["h"] / 30)) + N * (l0 / 400 + e2)) / mrd(N, I["b"], I["h"], I["fck"] / 1.5, I["fyk"] / 1.15, k["X"]["L"])
            c.egal("hasard, MRd", k["X"]["MRd"], mrd(k["X"]["N"], I["b"], I["h"], I["fck"] / 1.5, I["fyk"] / 1.15, k["X"]["L"]), 0.01)
            c.egal("hasard, taux du cas le plus sévère", k["X"]["taux"], max(t.values()), .01)
    # Décalage de la charge : même résultat que le moment équivalent, N × e
    dec = [(dict(I, ex=al.uniform(0, .15)), k["NEd"]) for I, k in zip(cas, node(calc, cas))]
    for x, y in zip(node(calc, [I for I, _ in dec]), node(calc, [dict(I, ex=0, M=I["M"] + N * I["ex"]) for I, N in dec])):
        c.egal("décalage, MEd", x["X1"]["MEd"], y["X1"]["MEd"])
    # Second avis : feuille 111 de H. Thonier (DE/), 40 × 60, 14 HA20, l0 = 9 m, dans le sens de 60 ; largeur portée à 60 à aciers et béton égaux
    I = dict(b=.6, h=.6, H=9, beta=1, nx=7, ny=2, phi=.02, c=.05, fck=60, fyk=500, phief=.82071, NG=400, NQ=0, M=0, ex=0)
    k, = node("import { recoupe } from './moteur-poteau.js'; const calc = I => recoupe(I);", [I])
    c.egal("second avis, α", k["al"], .50517, .0001)
    c.egal("second avis, NRd", k["NRd"], .50517 * (.36 * 40 + 43.982e-4 * 500 / 1.15) * 1000, .0005)
    I = dict(I, b=.25, h=.25, H=3, nx=2, phi=.012, c=.037, fck=25)
    k, = node("import { recoupe } from './moteur-poteau.js'; const calc = I => recoupe(I);", [I])
    a, lam = 4 * math.pi * .012 ** 2 / 4, 3 * math.sqrt(12) / .25
    c.egal("second avis, petit poteau", k["NRd"], .86 / (1 + (lam / 62) ** 2) * (.75 + .125) * (1 - 6 * a / .0625 * .037 / .25) * (.0625 * 25 / 1.5 + a * 500 / 1.15) * 1000, 1e-6)
    # Bi-encastré déplaçable (figure 5.7 e) : l0 = H ; écarts publiés par CalculPro, 25 x 25, 800 kN ; le second avis ne s'applique pas
    I = dict(I, H=3, phief=2, NG=800 / 1.35 - 25 * .0625 * 3)
    k, = node("import { verifier, recoupe } from './moteur-poteau.js'; const calc = I => { const D = verifier(I).D; return { lam: D.lam, ei: D.ei, e2: D.e2, Kphi: D.Kphi, Kr: D.Kr, non: recoupe(I) === null }; };", [dict(I, depl=True)])
    for x, v, tol in (("lam", 41.6, .002), ("ei", .0075, 1e-6), ("e2", .015, .02), ("Kphi", 1.40, .005), ("Kr", .53, .01)):
        c.egal(f"déplaçable, {x}", k[x], v, tol)
    if not k["non"]:
        raise SystemExit("poteau : second avis donné pour une tête déplaçable")
    I = dict(I, NG=400)
    k, = node("import { recoupe } from './moteur-poteau.js'; const calc = I => recoupe(I);", [I])
    print("   exemple CalculPro, second avis :", round(800 / k["NRd"], 2))
    # Pli en service : équation différentielle de la barre élastique, résolue par différences finies
    for I in [dict(I, M=0, ex=0) for I in cas[:15]]:
        k, = node("import { verifier, pliReel } from './moteur-poteau.js'; const calc = I => { const D = verifier(I).X; return { w: pliReel(I, D), ei: D.ei }; };", [I])
        if k["w"] is None:
            continue
        N, m = I["NG"] + 25 * I["b"] * I["h"] * I["H"], 400
        EI = 22e6 * ((I["fck"] + 8) / 10) ** .3 / 3 * I["b"] * I["h"] ** 3 / 12
        a = N / EI * (I["H"] / m) ** 2                         # y'' = −(N/EI)(y + e), y = 0 aux deux bouts : élimination de Gauss
        cp, dp = [0.0], [0.0]
        for _ in range(m - 1):
            q = (a - 2) - cp[-1]
            cp, dp = cp + [1 / q], dp + [(-a * k["ei"] - dp[-1]) / q]
        y = 0.0
        ys = []
        for i in range(m - 1, 0, -1):
            y = dp[i] - cp[i] * y
            ys.append(y)
        c.egal("pli en service", k["w"], max(ys), 0.005)
    # Éclats et chemisage : même équilibre, sur la section refaite ici
    for I in cas[:12]:
        for ep, ej in ((.02, 0), (0, .08), (.01, .07)):
            J = dict(I, ep=ep, ej=ej, jx=3, jy=3, pj=.012, cj=.04)
            k, = node(calc, [J])
            e, A, An = ej - ep, math.pi * I["phi"] ** 2 / 4, math.pi * .012 ** 2 / 4
            h, larg = I["h"] + 2 * e, I["b"] + 2 * e
            cc = max(I["phi"] / 2, I["c"] + e)
            L = [(cc + (h - 2 * cc) * i / (I["ny"] - 1), (I["nx"] if i in (0, I["ny"] - 1) else 2) * A) for i in range(I["ny"])]
            if ej:
                L += [(.04 + (h - .08) * i / 2, (3 if i != 1 else 2) * An) for i in range(3)]
            if k["NEd"] < .98 * k["NRd"]:
                c.egal("chemisage, MRd", k["X"]["MRd"], mrd(k["X"]["N"], larg, h, I["fck"] / 1.5, I["fyk"] / 1.15, L), 0.01)
    ok = [(I, k["adm"]["val"]) for I, k in zip(cas, node(calc, cas)) if k["adm"]["val"] > 0]
    for k in node(calc, [dict(I, NQ=v) for I, v in ok]):
        c.egal("charge admissible", max(v["taux"] or 0 for v in k["V"]), 1.0, 0.002)
    return c.fin()


def mrd(N, b_, h, fcd, fyd, lits, n=2000):
    def eff(x):
        def eps(y):
            return .0035 * (x - y) / x if x <= h else .002 * (x - y) / (x - 3 * h / 7)
        dy, F, M = h / n, 0.0, 0.0
        for i in range(n):
            y = (i + .5) * dy
            if y < .8 * x:
                F += fcd * b_ * dy * 1000
                M += fcd * b_ * dy * 1000 * (h / 2 - y)
        for y, A in lits:
            s = max(-fyd, min(fyd, eps(y) * 200000)) * A * 1000
            F, M = F + s, M + s * (h / 2 - y)
        return F, M
    lo, hi = 1e-4, 200 * h
    for _ in range(45):
        x = (lo + hi) / 2
        lo, hi = (x, hi) if eff(x)[0] < N else (lo, x)
    return eff(hi)[1]


def semelle():
    c = Controle("semelle")
    calc = "import * as m from './moteur-semelle.js'; const calc = I => { const r = m.verifier(I); return { ...r, adm: m.admissible(I) }; };"
    # Exemple publié par CalculPro : 1,70 × 1,70 × 0,45 m, poteau 25 × 25, 700 kN ELU, 520 kN ELS (deux couples G, Q donnent ces sommes)
    Q = (700 - 1.35 * 520) / .15
    I = dict(A=1.7, B=1.7, h=.45, a=.25, b=.25, ht=0, gt=18, AsA=6.28e-4, AsB=6.28e-4, dA=.404, dB=.404, fck=25, fyk=500, sol=200, NG=520 - Q, NQ=Q)
    k, = node(calc, [I])
    I0 = I
    c.egal("CalculPro, poids", k["pp"], 32.5, .002)
    c.egal("CalculPro, pression", k["p"], 191, .003)
    c.egal("CalculPro, aciers", k["X"]["req"] * 1e4, 4.25, .002)
    c.egal("CalculPro, d mini", k["X"]["dmin"], .363, .002)
    al, cas = random.Random(9), []
    for _ in range(50):
        h = al.uniform(.3, .8)
        cas.append(dict(A=al.uniform(1, 3), B=al.uniform(1, 3), h=h, a=al.uniform(.2, .5), b=al.uniform(.2, .5), ht=al.uniform(0, 1), gt=18, AsA=al.uniform(3, 15) * 1e-4, AsB=al.uniform(3, 15) * 1e-4, dA=h - .05, dB=h - .06,
                        fck=al.uniform(16, 30), fyk=al.choice([400., 500.]), sol=al.uniform(80, 400), NG=al.uniform(50, 600), NQ=al.uniform(0, 300)))
    for I, k in zip(cas, node(calc, cas)):
        S, NE = I["A"] * I["B"], 1.35 * I["NG"] + 1.5 * I["NQ"]
        c.egal("pression", k["p"], (I["NG"] + I["NQ"]) / S + 25 * I["h"] + 18 * I["ht"] * (1 - I["a"] * I["b"] / S))
        c.egal("aciers B", k["V"][2]["taux"], NE * (I["B"] - I["b"]) / (8 * I["dB"]) / (I["AsB"] * I["A"] * I["fyk"] / 1.15 * 1000))
        d, best = (I["dA"] + I["dB"]) / 2, 0
        v0 = C.poinconnement(1.0, I["a"], I["b"], d, I["AsA"] / I["dA"], I["AsB"] / I["dB"], I["fck"])["vRdc"]
        for i in range(1, 401):                       # contours tous les 1/400 : pas différent de celui du moteur
            x = min(2 * d, (I["A"] - I["a"]) / 2, (I["B"] - I["b"]) / 2) * i / 400
            u, a = 2 * (I["a"] + I["b"]) + 2 * math.pi * x, I["a"] * I["b"] + 2 * x * (I["a"] + I["b"]) + math.pi * x * x
            best = max(best, max(0, NE * (1 - a / S)) / (u * d) / 1000 / (v0 * 2 * d / x))
        c.egal("poinçonnement", k["V"][3]["taux"], best)
    # Nappes et dimensions proposées : exemple de CalculPro, puis chaque nappe et chaque semelle recalculées
    prog = "import * as m from './moteur-semelle.js'; const calc = I => { const r = m.verifier(I); return { Z: m.armatures(I, r), G: m.dimensions(I), rigide: r.rigide }; };"
    k, = node(prog, [I0])
    c.egal("CalculPro, minimum", k["Z"]["A"]["min"] * 1e4, 5.39, .001)
    if not any(x["o"] == 10 and abs(x["s"] - .125) < 1e-9 and x["n"] == 14 for x in k["Z"]["A"]["choix"]):
        raise SystemExit("semelle : la nappe de CalculPro, 14 HA 10 tous les 12,5 cm, manque")
    c.egal("CalculPro, côté", k["G"]["A"], 1.70, 1e-9)
    c.egal("CalculPro, épaisseur", k["G"]["h"], .45, 1e-9)
    c.egal("CalculPro, surface", k["G"]["S0"], 2.76, .003)
    vus = plans = 0
    refaits = []
    for J, k in zip(cas, node(prog, cas)):
        Z, G = k["Z"], k["G"]
        if k["rigide"] == bool(Z.get("mince")):
            raise SystemExit("semelle : cas des semelles minces mal trié")
        for cle, w, d, cote in (("A", J["B"], J["dA"], J["A"] - J["a"]), ("B", J["A"], J["dB"], J["B"] - J["b"])):
            if Z.get("mince"):
                continue
            NE = 1.35 * J["NG"] + 1.5 * J["NQ"]
            req = max(NE * cote / (8 * d) / (w * J["fyk"] / 1.15 * 1000), .26 * .3 * J["fck"] ** (2 / 3) / J["fyk"] * d, .0013 * d)
            c.egal("nappes, section nécessaire", Z[cle]["requis"], req)
            for x in Z[cle]["choix"]:
                vus += 1
                c.egal("nappes, section", x["A"], math.pi * (x["o"] / 2000) ** 2 / x["s"], 1e-9)
                if x["A"] < req * .999999 or x["s"] > min(.25, 2 * J["h"]) + 1e-9 or (w - .08) / (x["n"] - 1) > x["s"] + 1e-9:
                    raise SystemExit(f"semelle : nappe HA {x['o']} proposée à tort")
        if G:
            plans += 1
            if min(G["A"] - G["A0"], G["B"] - G["B0"]) < -1e-9:
                raise SystemExit("semelle : arrondi vers le bas")
            refaits.append(dict(J, A=G["A"], B=G["B"], h=G["h"], dA=J["dA"] + G["h"] - J["h"], dB=J["dB"] + G["h"] - J["h"]))
    for J, k in zip(refaits, node(calc, refaits)):
        if k["V"][0]["taux"] > 1.000001 or not k["rigide"]:
            raise SystemExit(f"semelle : dimensions proposées insuffisantes ({k['V'][0]['taux']:.4f}, rigide {k['rigide']})")
    if vus < 100 or plans < 25:
        raise SystemExit(f"semelle : trop peu d'essais ({vus} nappes, {plans} dimensions)")
    return c.fin()


def sol(c):
    """Portance et tassement : programme portance.py du guide (semelles et murs du fil rouge), exemple du guide Cerema (2015)."""
    P = D.lire("portance.json")
    h, cas, refs = P["hyp"], [], []
    lignes = [(e, 1) for l in P["semelles"].values() for e in (l if isinstance(l, list) else [l]) if "nets" in e] + [(e, 0) for e in P["murs"].values() if isinstance(e, dict) and "nets" in e]
    for e, carre in lignes:
        for cle, enc, pl in (("retenu", False, h["pl"]), ("encastre", True, h["pl"]), ("ref", False, h["pl_ref"])):
            cas.append(dict(S=dict(methode="pressio", nature="argile", pl=pl, D=h["D"], encastre=enc), B=e["B"], L=e["B"] if carre else 1e9, p=e["nets"]["ELS"] + h["q0"], pu=e["nets"]["ELU"] + h["q0"], c=carre))
            refs.append(e[cle])
    r = node("import { portance } from './moteur-sol.js'; const calc = I => portance(I.S, I.B, I.L, I.p, I.pu);", cas)
    for k, ref in zip(r, refs):
        c.egal("portance, kp", k["kp"], ref["kp"])
        c.egal("portance, ELS", k["V"][0]["taux"], ref["detail"]["ELS"])
        c.egal("portance, ELU", k["V"][1]["taux"], ref["detail"]["ELU"])


def portance():
    """Onglet Portance : programme portance.py du guide, et onglet Semelle isolée pour le tassement et la pression admissible."""
    c, P = Controle("portance"), D.lire("portance.json")
    h, cas, refs = P["hyp"], [], []
    for l in P["semelles"].values():
        for e in (l if isinstance(l, list) else [l]):
            if "nets" not in e:
                continue
            for cle, enc, pl in (("retenu", False, h["pl"]), ("encastre", True, h["pl"]), ("ref", False, h["pl_ref"])):
                S, p, pu = e["B"] ** 2, e["nets"]["ELS"] + h["q0"], e["nets"]["ELU"] + h["q0"]
                NQ = (pu - 1.35 * p) * S / .15
                cas.append(dict(B=e["B"], L=e["B"], D=h["D"], NG=p * S - NQ, NQ=NQ, psi2=.8, EM=3, al=.5, terrain=dict(methode="pressio", nature="argile", pl=pl, encastre=enc)))
                refs.append(e[cle])
    for k, r in zip(node("import * as m from './moteur-portance.js'; const calc = I => m.verifier(I).V.map(v => v.taux);", cas), refs):
        c.egal("ELS", k[0], r["detail"]["ELS"])
        c.egal("ELU", k[1], r["detail"]["ELU"])
    al, cas = random.Random(5), []
    for _ in range(60):
        B = al.uniform(.6, 3)
        cas.append(dict(A=B * al.uniform(1, 2.5), B=B, h=al.uniform(.25, .7), a=.3, b=.3, ht=al.uniform(0, 1), gt=18, AsA=8e-4, AsB=8e-4, dA=.2, dB=.19, fck=25, fyk=500, nue=False, N0=0, psi2=.8, EM=al.uniform(2, 20), al=al.choice([.33, .5, .67]), NG=al.uniform(20, 300), NQ=al.uniform(5, 200),
                        terrain=dict(methode="pressio", nature=al.choice(["argile", "sable", "craie", "marne"]), pl=al.uniform(.3, 2), qadm=100, qd=2, rb=7, encastre=al.random() < .5)))
    prog = ("import * as s from './moteur-semelle.js'; import * as m from './moteur-portance.js'; const calc = I => { const a = s.verifier(I), W = a.pp + a.terre, J = { B: I.B, L: I.A, D: a.ter.D, NG: I.NG + W, NQ: I.NQ, psi2: I.psi2, EM: I.EM, al: I.al, terrain: I.terrain }, b = m.verifier(J), L = m.largeur(J);"
            "return [[a.p, b.p], [a.G.adm, b.G.adm], [a.w, b.w], [a.V.find(v => v.id === 'S').taux, b.V[0].taux], [1, L ? Math.max(...m.verifier({ ...J, B: L, L: J.L / J.B * L }).V.map(v => v.taux)) : 1]]; };")
    for k in node(prog, cas):
        for nom, (ref, x) in zip(("pression", "admissible", "tassement", "taux ELS", "largeur minimale"), k):
            c.egal(nom, x, ref)
    return c.fin()


def beton_seul(a, h, sig, fck):
    return 3 * sig / 1000 * (a / (.85 * h)) ** 2 / (.8 * .7 * .3 * fck ** (2 / 3) / 1.5)


def filante():
    c = Controle("filante")
    sol(c)
    calc = "import * as m from './moteur-filante.js'; const calc = I => { const r = m.verifier(I); return { t: Object.fromEntries(r.V.map(v => [v.id, v.taux])), w: r.w, adm: m.admissible(I).val }; };"
    al, cas = random.Random(11), []
    for _ in range(60):
        h, B_ = al.uniform(.2, .6), al.uniform(.4, 1.6)
        t = al.uniform(.15, min(.4, B_))
        cas.append(dict(B=B_, t=t, h=h, d=h - .05, ht=al.uniform(0, 1), gt=18, L=100, ex=al.choice([0, al.uniform(0, (B_ - t) / 2)]), As=al.uniform(1, 8) * 1e-4, fck=al.uniform(16, 30), fyk=al.choice([235., 400., 500.]), nue=al.random() < .4, psi2=.8, EM=al.uniform(2, 10), al=al.choice([1 / 3, .5, 2 / 3]),
                        terrain=dict(methode="penetro", nature=al.choice(["argile", "sable"]), qd=al.uniform(2, 9), rb=al.uniform(4, 9), encastre=False), NG=al.uniform(10, 150), NQ=al.uniform(1, 60)))
    for i, I in enumerate(cas):                                                         # une charge concentrée sur deux murs sur trois, parfois près d'un bout
        I["P"] = None if i % 3 == 0 else dict(G=al.uniform(5, 200), Q=al.uniform(0, 100), a=al.uniform(.1, .5), H=al.uniform(.5, 4), c=al.choice([al.uniform(.3, 1.5), 50]), L=100, mur=al.choice(["arme", "seul", "maconnerie"]))
    for I, k in zip(cas, node(calc, cas)):
        if I["P"]:
            P, demi = I["P"], I["P"]["a"] / 2 + I["P"]["H"] * dict(arme=1 / math.sqrt(3), seul=1 / 3, maconnerie=.5 / math.sqrt(3))[I["P"]["mur"]]
            Ld = 2 * min(demi, P["c"])
            I = dict(I, NG=I["NG"] + P["G"] / Ld, NQ=I["NQ"] + P["Q"] / Ld)
        N, Nu, W = I["NG"] + I["NQ"], 1.35 * I["NG"] + 1.5 * I["NQ"], 25 * I["B"] * I["h"] + 18 * (I["B"] - I["t"]) * I["ht"]
        e = I["ex"] * N / (N + W)
        q0, T = 18 * (I["h"] + I["ht"]), I["terrain"]
        ru = {"argile": .8, "sable": 1.0}[T["nature"]] * T["qd"] / T["rb"] * 1000 / 1.2
        c.egal("sol, ELS", k["t"]["S"], ((N + W) / I["B"] - q0) / ((1 - 2 * e / I["B"]) * ru / 2.3) if (N + W) / I["B"] > q0 else 0)
        c.egal("sol, ELU", k["t"]["U"], max(((Nu + g * W) / I["B"] - q0) / ((1 - 2 * I["ex"] * Nu / (Nu + g * W) / I["B"]) * ru / 1.4) for g in ((1.35, 1) if I["ex"] else (1.35,))))      # poids de la semelle majoré, ou favorable à 1,0
        deb, pd = (I["B"] - I["t"]) / 2, Nu / (I["B"] - 2 * I["ex"])
        fyd = I["fyk"] / 1.15
        if I["nue"]:
            c.egal("béton seul", k["t"]["C"], beton_seul(deb, I["h"], pd, I["fck"]))
        elif I["d"] >= deb / 2:
            c.egal("bielles", k["t"]["X"], pd * I["B"] * (I["B"] - I["t"]) / (8 * I["d"]) / (I["As"] * fyd * 1000))
        else:
            l_, x = deb + .15 * I["t"], I["As"] * fyd / (.8 * I["fck"] / 1.5)
            c.egal("console, flexion", k["t"]["M"], pd * l_ ** 2 / 2 / (I["As"] * fyd * (I["d"] - .4 * x) * 1000), .003)
        if I["ex"]:
            c.egal("décalage", k["t"]["E"], .5 / (1 - 2 * e / I["B"]))
        q = max(0, (I["NG"] + .8 * I["NQ"] + W) / I["B"] - q0) / 1000                   # Ménard, semelle très longue : λc = 1,5, λd = 2,65
        c.egal("tassement", k["w"], I["al"] / (9 * I["EM"]) * q * 1.5 * I["B"] + 2 / (9 * I["EM"]) * q * .6 * (2.65 * I["B"] / .6) ** I["al"])
    for I, k in zip(cas, node(calc, cas)):
        if k["adm"] > 1:
            k2, = node(calc, [dict(I, NQ=k["adm"])]) if cas.index(I) < 12 else [None]
            if k2:
                c.egal("charge admissible", max(k2["t"].values()), 1.0)
    # Aciers et largeur nécessaires : la section calculée ramène le taux à 1, chaque nappe et la largeur arrondie passent
    prog = "import * as m from './moteur-filante.js'; const tx = (I, ids) => Math.max(...m.verifier(I).V.filter(v => ids.includes(v.id)).map(v => v.taux)); const calc = I => { const Z = m.armatures(I, m.verifier(I)), G = m.largeur(I); return { Z, G, juste: Z?.calcul ? tx({ ...I, As: Z.calcul }, 'XMV') : null, choix: (Z?.choix || []).map(x => tx({ ...I, As: x.A }, 'XMV')), large: G ? tx({ ...I, B: G.B }, 'SUE') : null, avant: G ? tx({ ...I, B: G.B0 }, 'SUE') : null }; };"
    vus = larges = 0
    for I, k in zip(cas, node(prog, cas)):
        if k["juste"] is not None and k["Z"]["calcul"] > 1e-7:
            c.egal("aciers, taux à la section nécessaire", k["juste"], 1, 1e-4)
        for x, t in zip((k["Z"] or {}).get("choix", []), k["choix"]):
            vus += 1
            if t > 1.000001 or x["A"] < max(.078 * I["fck"] ** (2 / 3) / I["fyk"], .0013) * I["d"] * .999999:
                raise SystemExit(f"filante : nappe HA {x['o']} proposée à tort ({t:.3f})")
        if k["G"]:
            larges += 1
            if k["large"] > 1.000001 or k["avant"] > 1.0001 or k["G"]["B"] < k["G"]["B0"] - 1e-9:
                raise SystemExit("filante : largeur proposée insuffisante")
    if vus < 60 or larges < 30:
        raise SystemExit(f"filante : trop peu d'essais ({vus} nappes, {larges} largeurs)")
    return c.fin()


def ouvrage():
    """Carottes, doutes, descente de charges, fichier de relevé."""
    c = Controle("ouvrage")
    I = D.lire("investigations.json")["carottes"]
    kn = [[l["n"], l["k"]] for l in I["kn"]]
    calc = "import { carottes } from './moteur-ouvrage.js'; const calc = ([l, k]) => carottes(l, k);"
    k, = node(calc, [[[dict(f=x["brute"], D=I["diam"], l=x["l"]) for x in I["serie"]], kn]])
    for quoi, x, ref in (("moyenne", k["m"], I["B"]["moyenne"]), ("écart type", k["sig"], I["B"]["s"]), ("coefficient", k["kn"], I["B"]["k"]), ("dans l'ouvrage", k["fis"], I["B"]["fck_is"]), ("fck", k["fck"], I["B"]["fck"])):
        c.egal(f"carottes B, {quoi}", x, ref)
    for x, y in zip(k["s"], I["serie"]):
        c.egal("carotte corrigée", x["fis"], y["fc"])
    # Série A : trois résultats déjà corrigés ; carottes de 80 mm, E = 2 (K2 = 1), brutes déduites
    m, s_ = I["A"]["moyenne"], I["A"]["s_calc"]
    dev = [x for x in ([25.0, 26.0, 27.5],) if abs(sum(x) / 3 - m) < 1e-4]
    k, = node(calc, [[[dict(f=v / I["K1"]["80"], D=80, l=160) for v in dev[0]], kn]])
    c.egal("carottes A, écart type", k["ec"], s_)
    c.egal("carottes A, fck", k["fck"], I["A"]["fck"])
    # Doutes : écarts en carré, bornés par « tout défavorable » et « tout favorable », refaits ici sur une formule simple
    ev = lambda e: dict(M=e["q"] * e["L"] ** 2 / 8 / (e["d"] * e["f"]), V=e["q"] * e["L"] / 2 / 40)
    al, cas = random.Random(17), []
    for _ in range(40):
        E = dict(q=al.uniform(5, 14), L=al.uniform(3, 6), d=al.uniform(10, 20), f=al.uniform(2, 5))
        cas.append([E, {k_: [v * al.uniform(.7, 1), v * al.uniform(1, 1.3)] for k_, v in E.items() if al.random() < .8}])
    for (E, W), k in zip(cas, node("import { fourchette } from './doutes.js'; const ev = e => [{ id: 'M', taux: e.q * e.L ** 2 / 8 / (e.d * e.f) }, { id: 'V', taux: e.q * e.L / 2 / 40 }]; const calc = ([E, D]) => fourchette(ev, E, D);", cas)):
        if not W:
            continue
        t, verd = ev(E), {}
        for v in t:
            ef = [sorted(ev({**E, a: x})[v] for x in b_) for a, b_ in W.items()]
            sens = lambda hi: ev({**E, **{a: (max if hi else min)(b_, key=lambda x: ev({**E, a: x})[v]) for a, b_ in W.items()}})[v]
            haut = min(sens(1), t[v] + math.sqrt(sum((h - t[v]) ** 2 for _, h in ef)))
            bas = max(sens(0), t[v] - math.sqrt(sum((t[v] - b_) ** 2 for b_, _ in ef)))
            c.egal("doutes, haut", k["detail"][v]["haut"], haut)
            c.egal("doutes, bas", k["detail"][v]["bas"], bas)
            verd[v] = "passe" if sens(1) <= 1 else "probable" if haut <= 1 else "refus" if sens(0) > 1 else "improbable" if bas > 1 else "doute"
        ordre = ("passe", "probable", "doute", "improbable", "refus")
        if k["verdict"] != max(verd.values(), key=ordre.index):
            c.faux.append(f"doutes, verdict : {k['verdict']} au lieu de {verd}")
    # Descente de charges : la somme des quatre poteaux d'un panneau redonne toute la charge ; mur : statique d'une travée
    cas = []
    for _ in range(20):
        e, Lp = al.uniform(2, 6), al.uniform(3, 8)
        cas.append(dict(P=dict(g=al.uniform(2, 6), poutre=al.uniform(1, 4), q=al.uniform(1, 6), e=e, Lp=Lp, pose=[[al.uniform(5, 40), al.uniform(0, e), al.uniform(0, Lp)] for _ in range(4)]), D=dict(n=al.randint(1, 3), fe=al.choice([.5, 1]), fl=al.choice([.5, 1]), cont=al.choice([1, 1.25]), gt=al.choice([0, 1.5]), qt=.5, plus=al.uniform(0, 10), poteau=7)))
    for I_, k in zip(cas, node("import { surPoteau } from './moteur-ouvrage.js'; const calc = I => surPoteau(I.P, I.D);", cas)):
        P, Z = I_["P"], I_["D"]
        S = Z["fe"] * P["e"] * Z["fl"] * P["Lp"]
        coins = [sum(Q * abs(1 - i - x / P["e"]) * abs(1 - j - y / P["Lp"]) for Q, x, y in P["pose"]) for i in (0, 1) for j in (0, 1)]
        c.egal("descente, partage des pieds", sum(coins), sum(p[0] for p in P["pose"]))
        c.egal("descente, NG", k["NG"], Z["cont"] * (Z["n"] * (P["g"] * S + P["poutre"] * P["Lp"] * Z["fl"]) + Z["gt"] * S) + (Z["n"] - 1 + (Z["gt"] > 0)) * 7 + Z["plus"])
        c.egal("descente, NQ", k["NQ"], Z["cont"] * S * (Z["n"] * P["q"] + .5) + max(coins))
    k, = node("import { surMur } from './moteur-ouvrage.js'; const calc = I => surMur(I.P, I.D);", [dict(P=dict(g=3, q=2, L=5, pose=[[20, 1], [20, 2]], large=1.2), D=dict(n=2, cotes=2, gt=1, qt=.5, plus=4, hm=3, gm=3.5, type="arme", c=50))])
    c.egal("mur, NG", k["NG"], 2 * 3 * 5 + 2 * 3 * 3.5 + 5 + 4)
    c.egal("mur, NQ", k["NQ"], 2 * 2 * 5 + 2.5 + 28 / (1.2 + 6 / math.sqrt(3)))
    for type_, c_, pied in (("maconnerie", 50, 1.2 + 3 / math.sqrt(3)), ("seul", 50, 1.2 + 2), ("arme", 1, 2)):       # nature du mur, et charge près d'un bout
        k, = node("import { surMur } from './moteur-ouvrage.js'; const calc = I => surMur(I.P, I.D);", [dict(P=dict(g=3, q=2, L=5, pose=[[20, 1], [20, 2]], large=1.2), D=dict(n=1, cotes=1, gt=0, qt=0, plus=0, hm=3, gm=3.5, type=type_, c=c_))])
        c.egal("mur, longueur chargée", k["pied"], pied)
    # Charges du mur d'étage : deux planchers de 5 m des deux côtés, g = 3, q = 2 ; toiture 1 et 0,5 ; mur 3 m à 3,5 kN/m² ; 4 kN/m de plus
    k, = node("import { surMur, versMur } from './moteur-ouvrage.js'; const calc = I => versMur(surMur(I.P, I.D), I.D);", [dict(P=dict(g=3, q=2, L=5, pose=[], large=1), D=dict(n=2, cotes=2, gt=1, qt=.5, plus=4, hm=3, gm=3.5, type="maconnerie", c=50))])
    for cle, ref in (("NGf", 3 * 2.5), ("NQf", 2 * 2.5), ("NGs", 3 * 2.5 + 3 * 5 + 3 * 3.5 + 5 + 4), ("NQs", 2 * 2.5 + 2 * 5 + 2.5)):
        c.egal(f"mur d'étage, {cle}", k[cle], ref)
    # Cumul par niveau : la dernière ligne redonne la descente
    for I_, k in zip(cas, node("import { surPoteau, niveaux } from './moteur-ouvrage.js'; const calc = I => { const R = surPoteau(I.P, I.D); return { R, N: niveaux(R, I.D) }; };", cas)):
        f = k["N"][-1]
        c.egal("niveaux, G cumulé", f["cG"], k["R"]["NG"])
        c.egal("niveaux, Q cumulé", f["cQ"], k["R"]["NQ"])
        c.egal("niveaux, ELU", f["ELU"], 1.35 * sum(x["G"] for x in k["N"]) + 1.5 * sum(x["Q"] for x in k["N"]))
        if len(k["N"]) != I_["D"]["n"] + 1:
            c.faux.append("niveaux : nombre de lignes")
    # Fichier de relevé : ce qui est mal formé est écarté, le reste revient identique
    bon = dict(format="calculs-BA", version=1, ouvrage=dict(nom="Essai", date="2026-12-24", auteur=""), communs=dict(fck=25, methode="pressio"), doutes=dict(fck=[20, 27]), origines=dict(fck="mesure"), carottes=[dict(f=30, D=80, l=120)], onglets=dict(poutre=dict(E=dict(L=5), mode="repartie", choix={}, doutes={}, origines={}, libres=["fck"])))
    sale = json.loads(json.dumps(bon))
    sale["communs"].update(q="x" * 99, z=None); sale["doutes"].update(q=[3, 1], fyk="a"); sale["onglets"].update({"__proto__": 1, "a b": {}}); sale["carottes"].append(5)
    r = node("import { nettoyer } from './releve.js'; const calc = nettoyer;", [bon, sale, dict(format="autre"), [], 3, dict(bon, version=2)])
    if r[0] != bon or r[1]["doutes"] != bon["doutes"] or r[1]["carottes"] != bon["carottes"] or list(r[1]["onglets"]) != ["poutre"] or any(r[2:]):
        c.faux.append("fichier de relevé : aller-retour ou tri incorrect")
    return c.fin()


def textes():
    """Chaque t("cle") des onglets, chaque champ et chaque vérification doit exister dans le fichier de textes."""
    import yaml
    lis = lambda n: yaml.safe_load((PROJET / "web/textes" / f"{n}.md").read_text(encoding="utf-8").split("\n---\n")[0].lstrip("-\n"))
    commun, n, manque = lis("0-site")["commun"], 0, []
    for nom in sorted(f.stem for f in (PROJET / "web/textes").glob("[1-9]*.md")):
        js = (PROJET / "web/src/calcul" / f"{nom.split('-', 1)[1]}.js").read_text(encoding="utf-8")
        m = {**commun, **lis(nom)}
        for k in ("listes", "chercher", "champs", "groupes", "aides"):                       # comme textesDe() dans web/src/elements.ts
            m[k] = {**commun.get(k, {}), **lis(nom).get(k, {})}
        cles = set(re.findall(r'\bt\("([\w.]+)"', js)) | {f"champs.{k}" for k in re.findall(r'\["(\w+)", "[^"]*", [\w.]+, ', js)}
        cles |= {f"calcul.{k}" for k in re.findall(r'\bc\("(\w+)"[,)]', js)} | {f"alertes.{k}" for k in re.findall(r'\bsi\([^\n]*?, "(\w+)"', js) + re.findall(r'\bl\.push\("(\w+)"', js)}
        for k, l in re.findall(r"\b(\w+): (\[\"[^\]]*\])", (re.search(r"choix: \{(.*?)\}", js) or [""])[0]):
            cles |= {f"listes.{k}.titre"} | {f"listes.{k}.v_{v}" for v in json.loads(l)} if k != "montage" else set()
        for cle in cles:
            x = m
            for k in cle.split("."):
                x = x.get(k) if isinstance(x, dict) else None
            n += 1
            if x is None and not cle.endswith((".", "_")):
                manque.append(f"textes/{nom}.md : {cle}")
    if manque:
        raise SystemExit("Textes absents :\n" + "\n".join(sorted(manque)))
    return n


def main():
    dta = PO.tableau_dta()
    taches = dict(plancher=(D.controler,), poutrelles=(PO.controler, dta), poutre=(poutre,), poteau=(poteau,), semelle=(semelle,), filante=(filante,), ouvrage=(ouvrage,), portance=(portance,),
                  dallage=(DA.controler, Controle("dallage")), acier=(AI.acier, Controle("acier")), longrine=(AI.longrine, Controle("longrine")), bois=(BO.bois, Controle("bois")), mur=(MU.mur, Controle("mur")), linteau=(LI.linteau, Controle("linteau")),
                  plancherbois=(NO.plancherbois, Controle("plancherbois")), feu=(NO.feu, Controle("feu")), assemblage=(NO.assemblage, Controle("assemblage")), arc=(NO.arc, Controle("arc")), soutenement=(NO.soutenement, Controle("soutenement")), **{"continue": (NO.continue_, Controle("continue"))})
    with ProcessPoolExecutor(4) as pool:                       # éléments indépendants : quatre à la fois ; un écart arrête tout, comme avant
        attendus = {k: pool.submit(*v) for k, v in taches.items()}
        res = {k: f.result() for k, f in attendus.items()}
    for k, (n, pire) in res.items():
        print(f"{k:<11}{n:>5} contrôles, écart maximal {pire:.2%}".replace(".", ","))
    print(f"textes     {textes():>5} clés présentes")
    cites = {k for f in (PROJET / "web/textes").glob("*.md") for k in re.findall(r"\brenvoi:(?: \")?([\w-]+)[\"}]", f.read_text(encoding="utf-8"))}
    (PROJET / "web/src/donnees.json").write_text(json.dumps(dict(renvois={k: RV[k] for k in sorted(cites)}, controles={k: [n, f"{p * 100:.2f}".replace(".", ",")] for k, (n, p) in res.items()}, treillis=[{k: p[k] for k in ("nom", "D", "E", "d", "e")} | a for l, a in (("panneaux", {}), ("anciens", dict(annee=2007))) for p in AC[l]], dta=dta, kn=[[l["n"], l["k"]] for l in D.lire("investigations.json")["carottes"]["kn"]]), ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
