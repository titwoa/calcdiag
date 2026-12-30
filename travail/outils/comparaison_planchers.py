"""Mezzanine et poutrelles : mêmes cas que le guide, recalculés avec Pynite et CalculiX. Lancement : just comparer

Pynite : barres et plaques. CalculiX : volumes à 20 nœuds (C3D20R) ; le moment y est lu en intégrant les contraintes de la
section. Béton élastique, non fissuré ; la raideur est choisie égale à celle du guide, pour ne comparer que la méthode.
Unités : kN, m, kPa. Écrit travail/guide_calcul_plancher/donnees/comparaison_planchers.json.
"""
import json
import re
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from Pynite import FEModel3D

import calculs as C
from comparaison_logiciels import CCX
from validation_pynite import DONNEES

lire = lambda n: json.loads((DONNEES / f"{n}.json").read_text(encoding="utf-8"))          # noqa: E731
J, MZ, EA = lire("fil_rouge"), lire("mezzanine"), lire("etats_ac")["C"]
B, Z, M, S = J["B"], J["C"], J["machine"], J["stockage"]
GG, GQ = C.GAMMA_G, C.GAMMA_Q
EIp_poutre = MZ["etai"]["EI"]


# ---- Pynite : une barre ----------------------------------------------------------------------------------------------
def barre(L, EI, unif=0.0, ponct=(), rep=(), ressorts=()):
    """Poutre sur deux appuis ; ressorts : [(x, k)]. Rend M, V (extrêmes), w (mm) et l'effort des ressorts."""
    m = FEModel3D()
    m.add_material("mat", 1.0, 0.4, 0.2, 0.0)
    m.add_section("sec", 1e6, EI, EI, 1e6)
    noeuds = [0.0] + sorted(x for x, _ in ressorts) + [L]
    for i, x in enumerate(noeuds):
        m.add_node(f"N{i}", x, 0, 0)
    m.def_support("N0", True, True, True, True)
    m.def_support(f"N{len(noeuds) - 1}", False, True, True)
    for i, (x, k) in enumerate(sorted(ressorts), start=1):
        m.def_support_spring(f"N{i}", "DZ", k)
    m.add_member("p", "N0", f"N{len(noeuds) - 1}", "mat", "sec")
    if unif:
        m.add_member_dist_load("p", "FZ", -unif, -unif)
    for P, a in ponct:
        m.add_member_pt_load("p", "FZ", -P, a)
    for p, a, b in rep:
        m.add_member_dist_load("p", "FZ", -p, -p, a, b)
    m.analyze(check_stability=False)
    b = m.members["p"]
    return dict(M=max(abs(b.max_moment("My")), abs(b.min_moment("My"))), V=max(abs(b.max_shear("Fz")), abs(b.min_shear("Fz"))),
                w=max(abs(b.min_deflection("dz")), abs(b.max_deflection("dz"))) * 1000,
                R=[float(m.nodes[f"N{i}"].RxnFZ["Combo 1"]) for i in range(1, len(noeuds) - 1)])


# ---- CalculiX : volumes ----------------------------------------------------------------------------------------------
def coupe(*obligatoires, pas):
    """Lignes de maillage passant par les abscisses données, au pas demandé au plus."""
    o = sorted({round(v, 5) for v in obligatoires})
    x = [o[0]]
    for a, b in zip(o, o[1:]):
        n = max(1, int(np.ceil((b - a) / pas - 1e-9)))
        x += [round(a + (b - a) * i / n, 5) for i in range(1, n + 1)]
    return x


G_ = 1 / 3 ** 0.5
SER = []                                                  # fonctions de forme d'une face à 8 nœuds aux 4 points de Gauss
for a_, b_ in ((-G_, -G_), (G_, -G_), (G_, G_), (-G_, G_)):
    SER.append([(1 + s * a_) * (1 + t * b_) * (s * a_ + t * b_ - 1) / 4 for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
               + [(1 - a_ ** 2) * (1 - b_) / 2, (1 + a_) * (1 - b_ ** 2) / 2, (1 - a_ ** 2) * (1 + b_) / 2, (1 - a_) * (1 - b_ ** 2) / 2])
SER = np.array(SER)


def volumes(nom, dossier, xs, ys, zs, plein, E, nu, charges, ressorts=()):
    """Pièce faite de blocs (plein(y, z) dit où il y a de la matière), posée sur ses arêtes basses en x = 0 et x = L.
    charges : [(total, x0, x1, y0, y1)] en pression sur la face supérieure ; ressorts : [(x, k)] sous la face inférieure."""
    N, els, haut = {}, [], []

    def noeud(*p):
        return N.setdefault(tuple(round(v, 6) for v in p), len(N) + 1)
    for x0, x1 in zip(xs, xs[1:]):
        for y0, y1 in zip(ys, ys[1:]):
            for z0, z1 in zip(zs, zs[1:]):
                xm, ym, zm = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
                if not plein(ym, zm):
                    continue
                els.append([noeud(*p) for p in (
                    (x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1),
                    (xm, y0, z0), (x1, ym, z0), (xm, y1, z0), (x0, ym, z0), (xm, y0, z1), (x1, ym, z1), (xm, y1, z1), (x0, ym, z1),
                    (x0, y0, zm), (x1, y0, zm), (x1, y1, zm), (x0, y1, zm))])
                if z1 == zs[-1]:
                    haut.append((len(els), xm, ym, (x1 - x0) * (y1 - y0)))
    t = ["*NODE,NSET=TOUS"] + [f"{n},{x},{y},{z}" for (x, y, z), n in N.items()] + ["*ELEMENT,TYPE=C3D20R,ELSET=CORPS"]
    for i, e in enumerate(els, start=1):
        t += [f"{i}," + ",".join(map(str, e[:14])) + ",", ",".join(map(str, e[14:]))]
    t += ["*MATERIAL,NAME=MAT", "*ELASTIC", f"{E},{nu}", "*SOLID SECTION,ELSET=CORPS,MATERIAL=MAT"]
    for j, (x, k) in enumerate(ressorts):
        ligne = [n for (a, _, z), n in N.items() if a == round(x, 6) and z == zs[0]]
        t.append(f"*ELEMENT,TYPE=SPRING1,ELSET=RES{j}")
        t += [f"{len(els) + 1 + 1000 * (j + 1) + i},{n}" for i, n in enumerate(ligne)]
        t += [f"*SPRING,ELSET=RES{j}", "3", f"{k / len(ligne)}"]
    pied = [(p, n) for p, n in N.items() if p[2] == zs[0] and p[0] in (xs[0], xs[-1])]
    t += ["*NSET,NSET=APPUI"] + [f"{n}," for _, n in pied] + ["*BOUNDARY"] + [f"{n},3,3" for _, n in pied]
    t += [f"{n},1,1" for p, n in pied if p[0] == xs[0]] + [f"{n},2,2" for p, n in pied if p[1] == pied[0][0][1]]
    t += ["*STEP", "*STATIC", "*DLOAD"]
    pression, total = {}, 0.0
    for Q, x0, x1, y0, y1 in charges:
        dans = [(e, a) for e, x, y, a in haut if x0 < x < x1 and y0 < y < y1]
        aire = sum(a for _, a in dans)
        assert abs(aire - (x1 - x0) * (y1 - y0)) < 1e-6, (nom, "le maillage ne passe pas par les bords de la charge")
        for e, _ in dans:
            pression[e] = pression.get(e, 0) + Q / aire
        total += Q
    t += [f"{e},P2,{p}" for e, p in pression.items()]
    t += ["*NODE PRINT,NSET=APPUI,TOTALS=ONLY", "RF", "*NODE FILE", "U", "*EL FILE", "S", "*END STEP", ""]
    f = Path(dossier) / f"{nom}.inp"
    f.write_text("\n".join(t))
    r = subprocess.run([CCX, "-i", nom], cwd=dossier, capture_output=True, text=True, timeout=240)
    if "Job finished" not in r.stdout:
        raise RuntimeError(nom + r.stdout[-1500:])
    champs, actif = {}, None
    for l in f.with_suffix(".frd").read_text().splitlines():
        if l.startswith(" -4"):
            actif = champs.setdefault(l.split()[1], {})
        elif l.startswith(" -3"):
            actif = None
        elif actif is not None and l.startswith(" -1"):
            actif[int(l[3:13])] = [float(l[13 + 12 * k:25 + 12 * k]) for k in range((len(l) - 13) // 12)]
    rf = [float(v) for v in re.findall(r"total force.*?\n\s*\n?\s*(\S+)\s+(\S+)\s+(\S+)", f.with_suffix(".dat").read_text())[0]]
    U, Sg = champs["DISP"], champs["STRESS"]
    R = [k * -float(np.mean([U[n][2] for (a, _, z), n in N.items() if a == round(x, 6) and z == zs[0]])) for x, k in ressorts]
    assert abs(rf[2] + sum(R) - total) < 2e-3 * total, (nom, rf, R, total)              # équilibre

    def moment(x, y0=-1e9, y1=1e9):
        """Moment de la section x, entre y0 et y1, par rapport à son centre de gravité, par intégration de σx."""
        F0, F1, A0, A1, Az = 0.0, 0.0, 0.0, 0.0, []
        for ya, yb in zip(ys, ys[1:]):
            for za, zb in zip(zs, zs[1:]):
                ym, zm = (ya + yb) / 2, (za + zb) / 2
                if not (y0 < ym < y1 and plein(ym, zm)):
                    continue
                ns = [N[tuple(round(v, 6) for v in (x, *p))] for p in ((ya, za), (yb, za), (yb, zb), (ya, zb), (ym, za), (yb, zm), (ym, zb), (ya, zm))]
                s = SER @ np.array([Sg[n][0] for n in ns])
                zg = np.array([zm - (zb - za) / 2 * G_] * 2 + [zm + (zb - za) / 2 * G_] * 2)
                dA = (yb - ya) * (zb - za) / 4
                F0, F1 = F0 + (s * dA).sum(), F1 + (s * zg * dA).sum()
                A0, A1 = A0 + 4 * dA, A1 + (zg * dA).sum()
        return -(F1 - F0 * A1 / A0)
    return dict(N=N, U=U, S=Sg, moment=moment, w=-min(u[2] for u in U.values()) * 1000, V=rf[2] / 2, R=R, noeuds=len(N))


def poutre_volume(nom, dossier, L, EI, section, unif=0.0, ponct=(), rep=(), ressorts=(), pas=0.3, E=None):
    """section : (ys, zs, plein, I). E est réglé pour donner la raideur EI, sauf s'il est imposé."""
    ys, zs, plein, inertie = section
    d = 0.05
    xs = coupe(0, L / 2, L, *[a + s * d for _, a in ponct for s in (-1, 1)], *[v for _, a, b in rep for v in (a, b)], *[x for x, _ in ressorts], pas=pas)
    ch = [(P, a - d, a + d, ys[0], ys[-1]) for P, a in ponct] + [(p * (b - a), a, b, ys[0], ys[-1]) for p, a, b in rep]
    if unif:
        ch.append((unif * L, 0, L, ys[0], ys[-1]))
    r = volumes(nom, dossier, xs, ys, zs, plein, E or EI / inertie, 0.2 if E is None else 0.3, ch, ressorts)
    # flèche lue sous l'âme : le bord d'une table large descend davantage, car il se plie en porte-à-faux
    bas = [(abs(y), n) for (_, y, z), n in r["N"].items() if z == zs[0]]
    axe = min(b for b, _ in bas)
    w = -min(r["U"][n][2] for b, n in bas if b == axe) * 1000
    return dict(M=r["moment"](L / 2), V=r["V"], w=w, w_bord=r["w"], R=r["R"], noeuds=r["noeuds"])


def inertie(ys, zs, plein):
    b = [((yb - ya), za, zb) for ya, yb in zip(ys, ys[1:]) for za, zb in zip(zs, zs[1:]) if plein((ya + yb) / 2, (za + zb) / 2)]
    A = sum(l * (z - y) for l, y, z in b)
    g = sum(l * (z * z - y * y) / 2 for l, y, z in b) / A
    return sum(l * ((z - g) ** 3 - (y - g) ** 3) / 3 for l, y, z in b)


def te(beff, bw, h, hf, ny=2):
    ys, zs = coupe(-beff / 2, -bw / 2, bw / 2, beff / 2, pas=(beff - bw) / 2 / ny), [0, (h - hf) / 2, h - hf, h - hf / 2, h]
    plein = lambda y, z: z > h - hf or abs(y) < bw / 2                                                             # noqa: E731
    return ys, [round(z, 6) for z in zs], plein, inertie(ys, zs, plein)


# ---- Poutrelles ------------------------------------------------------------------------------------------------------
L, chi, g = Z["L"], Z["chi"], Z["g"]
EI, PHI = EA["EI"], EA["phi"]
a1, a2 = L / 2 - M["entraxe_court"] / 2, L / 2 + M["entraxe_court"] / 2
lx, ly = S["ilot"]
# âme fictive : largeur donnant, avec la table de 4 cm, l'inertie du DTA
HT, HF = Z["catalogue"]["Ht"], Z["donnees"]["hf"]
bas, haut_ = 0.01, chi
for _ in range(50):
    bn = (bas + haut_) / 2
    bas, haut_ = (bn, haut_) if te(chi, bn, HT, HF)[3] < Z["catalogue"]["I"] else (bas, bn)
CAS_N = dict(present=([], [(EA["q"] * chi, 0, L)], EA["psi2"]), presse=([(M["Q"], a1), (M["Q"], a2)], [], 1.0),
             ilot=([], [(S["q"] * chi, (L - lx) / 2, (L + lx) / 2)], 0.8))


def nervure(nom, dossier):
    """Une nervure isolée : M et V à l'ELU ; flèche ajoutée, longue durée, comme dans le guide."""
    po, re_, psi = CAS_N[nom]
    elu = dict(unif=GG * g * chi, ponct=[(GQ * P, a) for P, a in po], rep=[(GQ * p, a, b) for p, a, b in re_])
    ser = dict(ponct=[(psi * P, a) for P, a in po], rep=[(psi * p, a, b) for p, a, b in re_])
    EIl, sec, n = EI / (1 + PHI), te(chi, bn, HT, HF), EA["nervure"][nom]
    out = dict(guide=dict(M=n["MEd"], V=n["VEd"], w=n["w"]))
    out["pynite"] = dict(barre(L, EIl, **elu), w=barre(L, EIl, **ser)["w"])
    c = poutre_volume(f"n_{nom}", dossier, L, EIl, sec, **elu)
    out["calculix"] = dict(c, w=poutre_volume(f"nw_{nom}", dossier, L, EIl, sec, **ser)["w"])
    return out


NN = 11                                                    # nervures du plancher modélisé ; une file de pieds sur la 4e
Y1, Y2 = 3 * chi, 3 * chi + M["entraxe_long"]


def plancher(dossier, table=True):
    """Plancher entier sous la presse, ELU : la table de compression, supposée non fissurée, relie les nervures."""
    E = EI / Z["catalogue"]["I"]
    m, nx = FEModel3D(), 20
    m.add_material("b", E, E / 2.4, 0.2, 0.0)
    m.add_section("nerv", 1.0, Z["catalogue"]["I"], Z["catalogue"]["I"], 1e-9)
    dx = L / nx
    m.add_section("table", 1.0, dx * HF ** 3 / 12, dx * HF ** 3 / 12, 1e-9)
    for j in range(NN):
        for i in range(nx + 1):
            m.add_node(f"N{i}_{j}", i * dx, j * chi, 0)
            m.def_support(f"N{i}_{j}", True, True, i in (0, nx), False, False, True)
        for i in range(nx):
            m.add_member(f"n{i}_{j}", f"N{i}_{j}", f"N{i+1}_{j}", "b", "nerv")
            m.add_member_dist_load(f"n{i}_{j}", "FZ", -GG * g * chi, -GG * g * chi)
            if j and i:
                m.add_member(f"t{i}_{j}", f"N{i}_{j-1}", f"N{i}_{j}", "b", "table")
    for a in (a1, a2):
        i = round(a / dx)
        assert abs(i * dx - a) < 1e-9
        for y in (Y1, Y2):
            j = min(int(y / chi + 1e-9), NN - 2)
            f = y / chi - j
            if f < 1e-9:
                m.add_node_load(f"N{i}_{j}", "FZ", -GQ * M["Q"])
            else:
                m.add_member_pt_load(f"t{i}_{j+1}", "FZ", -GQ * M["Q"], f * chi)
    m.analyze(check_stability=False)
    py = [max(max(abs(m.members[f"n{i}_{j}"].max_moment("My")), abs(m.members[f"n{i}_{j}"].min_moment("My"))) for i in range(nx)) for j in range(NN)]
    r = 0.1
    ys = coupe(*[j * chi + s * bn / 2 for j in range(NN) for s in (-1, 1)], -chi / 2, (NN - .5) * chi, *[(j + .5) * chi for j in range(NN)], Y1 - r, Y1 + r, Y2 - r, Y2 + r, pas=0.3)
    zs = [0, (HT - HF) / 2, HT - HF, HT]
    plein = lambda y, z: z > HT - HF or abs(y / chi - round(y / chi)) * chi < bn / 2                                 # noqa: E731
    xs = coupe(0, L, a1 - r, a1 + r, a1, a2, a2 - r, a2 + r, L / 2, pas=0.35)
    ch = [(GQ * M["Q"], a - r, a + r, y - r, y + r) for a in (a1, a2) for y in (Y1, Y2)] + [(GG * g * L * chi * NN, 0, L, ys[0], ys[-1])]
    c = volumes("plancher", dossier, xs, ys, zs, plein, E, 0.2, ch)
    cx = [max(c["moment"](x, (j - .5) * chi, (j + .5) * chi) for x in (a1, L / 2, a2)) for j in range(NN)]
    MG = GG * g * chi * L ** 2 / 8
    sans = EA["nervure"]["presse"]["MEd"]
    return dict(guide=dict(M=sans, part=1.0), pynite=dict(M=max(py), part=(max(py) - MG) / (sans - MG), tous=py),
                calculix=dict(M=max(cx), part=(max(cx) - MG) / (sans - MG), tous=cx, noeuds=c["noeuds"]), MRd=Z["catalogue"]["MRdu"])


def heb_mur(dossier):
    """HE 300 B de mur à mur : M et V à l'ELU, flèche en service. Volume sans congés de raccordement."""
    H = Z["renfort"]["heb"]
    p, ph, sm = H["profil"], H["poids"], H["sur_murs"]
    EIh = H["EI_heb"]
    elu = dict(unif=GG * ph, ponct=[(GQ * M["Q"], a1), (GQ * M["Q"], a2)])
    ser = dict(unif=ph, ponct=[(M["Q"], a1), (M["Q"], a2)])
    b, h, tw, tf = (p[k] for k in ("b", "h", "tw", "tf"))
    ys, zs = [-b / 2, -b / 4, -tw / 2, tw / 2, b / 4, b / 2], [0, tf, h / 2, round(h - tf, 6), h]
    plein = lambda y, z: z < tf or z > h - tf or abs(y) < tw / 2                                                    # noqa: E731
    sec = (ys, zs, plein, inertie(ys, zs, plein))
    out = dict(guide=dict(M=sm["MEd"], V=sm["VEd"], w=sm["fleche_mm"]), I=p["Iy"] * 1e8, I_sans_conges=sec[3] * 1e8)
    out["pynite"] = dict(barre(L, EIh, **elu), w=barre(L, EIh, **ser)["w"])
    c = poutre_volume("heb", dossier, L, EIh, sec, **elu, pas=0.2, E=p["E"] * 1000)
    out["calculix"] = dict(c, w=poutre_volume("hebw", dossier, L, EIh, sec, **ser, pas=0.2, E=p["E"] * 1000)["w"])
    return out


def repartiteur():
    """HE 300 B posé en travers des poutrelles : grille Pynite, appuis qui ne tirent pas, contre les ressorts du guide."""
    H = Z["renfort"]["heb"]
    cas = next(c for c in H["cas"] if c["longueur"] == 5.4)
    Lr, dec = cas["longueur"], 0.0 if "sur une" in cas["cas"] else chi / 2
    n = [j for j in range(-20, 21) if 0 <= Lr / 2 + dec + j * chi <= Lr]
    m = FEModel3D()
    m.add_material("b", 1.0, 0.4, 0.2, 0.0)
    m.add_section("nerv", 1e6, H["EI_poutrelle"], H["EI_poutrelle"], 1e6)
    m.add_section("heb", 1e6, H["EI_heb"], H["EI_heb"], 1e6)
    for j in n:
        y = Lr / 2 + dec + j * chi
        for k, x in (("a", 0), ("b", a1), ("c", a2), ("d", L)):
            m.add_node(f"{k}{j}", x, y, 0)
        m.def_support(f"a{j}", True, True, True, True, False, True)
        m.def_support(f"d{j}", False, True, True, True, False, True)
        for u, v in ("ab", "bc", "cd"):
            m.add_member(f"n{u}{j}", f"{u}{j}", f"{v}{j}", "b", "nerv")
    for k, x in (("b", a1), ("c", a2)):
        xs = sorted({0.0, Lr, Lr / 2 - M["entraxe_long"] / 2, Lr / 2 + M["entraxe_long"] / 2} | {round(Lr / 2 + dec + j * chi, 9) for j in n})
        for i, y in enumerate(xs):
            m.add_node(f"h{k}{i}", x, y, 0.2)
            m.def_support(f"h{k}{i}", True, True, False, False, True, True)
            for j in n:
                if abs(Lr / 2 + dec + j * chi - y) < 1e-6:
                    m.add_spring(f"s{k}{j}", f"{k}{j}", f"h{k}{i}", 1e6, comp_only=True)
            if min(abs(y - Lr / 2 - s * M["entraxe_long"] / 2) for s in (-1, 1)) < 1e-6:
                m.add_node_load(f"h{k}{i}", "FZ", -M["Q"])
        for i in range(len(xs) - 1):
            m.add_member(f"h{k}{i}", f"h{k}{i}", f"h{k}{i+1}", "b", "heb")
            m.add_member_dist_load(f"h{k}{i}", "FZ", -H["poids"], -H["poids"])
    m.analyze(check_stability=False)
    R = max(abs(m.springs[f"sb{j}"].axial("Combo 1")) for j in n)
    return dict(longueur=Lr, guide=dict(R=cas["R_max"]), pynite=dict(R=R))


# ---- Mezzanine ---------------------------------------------------------------------------------------------------------
def dalle(nom, dossier):
    """Dalle appuyée sur deux poutres, ELU : moment par mètre dans le sens de la portée et en travers."""
    l, W, h = B["L"], B["donnees"]["Lp"], B["donnees"]["h"]
    r = M["platine"] / 2 + B["donnees"]["chape"]
    if nom == "presse":
        ch = [(GQ * M["Q"], l / 2 + s * M["entraxe_court"] / 2, W / 2 + t * M["entraxe_long"] / 2, r, r) for s in (-1, 1) for t in (-1, 1)]
        guide = dict(M=B["machine_dalle"]["MEd"], Mt=B["machine_dalle"]["MEt"])
    else:
        ch = [(GQ * S["q"] * lx * ly, l / 2, W / 2, lx / 2, ly / 2)]
        guide = dict(M=B["stock_dalle"]["MEd"])
    gd, E = GG * B["g_dalle"], MZ["Ecm"] * 1000
    # Pynite : plaque au plan moyen ; la charge s'étale encore d'une demi-épaisseur
    et = h / 2 if nom == "presse" else 0.0
    px, py = coupe(0, l, *[c[1] + s * (c[3] + et) for c in ch for s in (-1, 1)], l / 2, pas=0.12), coupe(0, W, *[c[2] + s * (c[4] + et) for c in ch for s in (-1, 1)], W / 2, pas=0.16)
    m = FEModel3D()
    m.add_material("b", E, E / 2.4, 0.2, 0.0)
    for i, x in enumerate(px):
        for j, y in enumerate(py):
            m.add_node(f"N{i}_{j}", x, y, 0)
            m.def_support(f"N{i}_{j}", True, True, i in (0, len(px) - 1), False, False, True)
    for i, (x0, x1) in enumerate(zip(px, px[1:])):
        for j, (y0, y1) in enumerate(zip(py, py[1:])):
            m.add_quad(f"P{i}_{j}", f"N{i}_{j}", f"N{i+1}_{j}", f"N{i+1}_{j+1}", f"N{i}_{j+1}", h, "b")
            p = gd + sum(Q / 4 / (a + et) / (b + et) for Q, x, y, a, b in ch if abs((x0 + x1) / 2 - x) < a + et and abs((y0 + y1) / 2 - y) < b + et)
            for q in (f"N{i}_{j}", f"N{i+1}_{j}", f"N{i+1}_{j+1}", f"N{i}_{j+1}"):
                m.add_node_load(q, "FZ", -p * (x1 - x0) * (y1 - y0) / 4)
    m.analyze(check_stability=False)
    mo = np.array([np.asarray(q.moment(0, 0, True)).ravel()[:2] for q in m.quads.values()])
    out = dict(guide=guide, pynite=dict(M=float(abs(mo[:, 0]).max()), Mt=float(abs(mo[:, 1]).max()),
                                        w=-min(n.DZ["Combo 1"] for n in m.nodes.values()) * 1000))
    # CalculiX : volume, deux mailles dans l'épaisseur
    xs, ys = coupe(0, l, l / 2, *[c[1] + s * c[3] for c in ch for s in (-1, 1)], pas=0.2), coupe(0, W, W / 2, *[c[2] + s * c[4] for c in ch for s in (-1, 1)], pas=0.3)
    c = volumes("dalle_" + nom, dossier, xs, ys, [0, h / 2, h], lambda y, z: True, E, 0.2,
                [(Q, x - a, x + a, y - b, y + b) for Q, x, y, a, b in ch] + [(gd * l * W, 0, l, 0, W)])
    bas_ = [c["S"][n] for (x, y, z), n in c["N"].items() if z == 0 and 0.2 < x < l - 0.2]
    out["calculix"] = dict(M=max(s[0] for s in bas_) * h ** 2 / 6, Mt=max(s[1] for s in bas_) * h ** 2 / 6, w=c["w"], noeuds=c["noeuds"])
    out["MRd"], out["MRt"] = B["machine_dalle"]["MRd"], B["machine_dalle"]["MRt"]
    return out


def poutre_mezzanine(nom, dossier):
    b, EIp = B["donnees"], MZ["etai"]["EI"]
    Lp, u = b["Lp"], GG * B["g_poutre"]
    k = "machine_poutre" if nom == "presse" else "stock_poutre"
    if nom == "presse":
        ch = dict(ponct=[(B[k]["P"], Lp / 2 + s * M["entraxe_long"] / 2) for s in (-1, 1)])
    else:
        ch = dict(rep=[(B[k]["p"], (Lp - ly) / 2, (Lp + ly) / 2)])
    sec = te(B["poutre"]["beff"]["beff"], b["bw"], b["hp"], b["h"])
    xs = np.linspace(0, Lp, 2001)
    mo = u * xs * (Lp - xs) / 2
    for P, a in ch.get("ponct", ()):
        mo += np.where(xs < a, P * (Lp - a) * xs / Lp, P * a * (Lp - xs) / Lp)
    for p, a, c in ch.get("rep", ()):
        R = p * (c - a) / 2
        mo += R * xs - p * (np.clip(xs - a, 0, None) ** 2 - np.clip(xs - c, 0, None) ** 2) / 2
    w = np.trapezoid(mo * np.minimum(xs, Lp - xs) / 2, xs) / EIp * 1000
    return dict(guide=dict(M=B[k]["MEd"], V=B[k]["VEd"], w=float(w)), pynite=barre(Lp, EIp, u, **ch),
                calculix=poutre_volume("poutre_" + nom, dossier, Lp, EIp, sec, u, **ch))


def table_te(dossier):
    """La table travaille-t-elle sur toute sa largeur ? Compression en travers de la table (CalculiX, presse), effet d'une table
    plus étroite sur la résistance, et couture entre la table et l'âme (NF EN 1992-1-1, 6.2.4)."""
    b, EIp, be = B["donnees"], MZ["etai"]["EI"], B["poutre"]["beff"]["beff"]
    Lp, u, d = b["Lp"], GG * B["g_poutre"], 0.05
    ys, zs, plein, i = te(be, b["bw"], b["hp"], b["h"], ny=6)
    po = [(B["machine_poutre"]["P"], Lp / 2 + s * M["entraxe_long"] / 2) for s in (-1, 1)]
    xs = coupe(0, Lp / 2, Lp, *[a + s * d for _, a in po for s in (-1, 1)], pas=0.2)
    c = volumes("table", dossier, xs, ys, zs, plein, EIp / i, 0.2, [(P, a - d, a + d, -b["bw"] / 2, b["bw"] / 2) for P, a in po] + [(u * Lp, 0, Lp, ys[0], ys[-1])])
    coupes = {n: [-c["S"][c["N"][(round(x, 6), round(y, 6), zs[-1])]][0] / 1000 for y in ys] for n, x in (("milieu", Lp / 2), ("pied", min(xs, key=lambda v: abs(v - po[0][1]))))}
    bet, aci = C.beton_ec2(b["fck"]), C.acier_ec2(b["fyk"])
    larg = []
    for w in (be, 1.5, 1.0, 0.6, b["bw"]):
        mr = C.flexion_te(b["As_poutre"], b["d_poutre"], b["bw"], w, b["h"], bet, aci)["MRd"]
        larg.append(dict(b=w, MRd=mr, presse=B["machine_poutre"]["MEd"] / mr, ilot=B["stock_poutre"]["MEd"] / mr))
    z, b1 = B["poutre"]["flex"]["z"], (be - b["bw"]) / 2
    fctd = 0.7 * MZ["fctm"] / 1.5
    cout = {k: dict(V=v, v=v / z * b1 / be / b["h"] / 1000, A=v / z * b1 / be / (b["fyk"] / 1.15 * 1000) * 1e4)
            for k, v in (("presse", B["machine_poutre"]["VEd"]), ("ilot", B["stock_poutre"]["VEd"]))}
    return dict(y=ys, coupes=coupes, largeurs=larg, couture=cout, fctd=fctd, b1=b1, As_dalle=b["As_dalle"] * 1e4)


def etais(dossier):
    """Deux étais sous la poutre, ELU, vérin faible : effort apporté par les charges d'exploitation, puis moment."""
    Et, b = MZ["etai"], B["donnees"]
    Lp, e, EIp = b["Lp"], b["entraxe"], Et["EI"]
    x = [(Lp - Et["ecart"]) / 2, (Lp + Et["ecart"]) / 2]
    part, k = 1 - lx / 4 / e, 1 / Et["s2"]
    qp = MZ["q_present"]
    sur = dict(unif=GQ * qp * e, rep=[(GQ * (S["q"] - qp) * lx * part, (Lp - ly) / 2, (Lp + ly) / 2)])
    r = Et["retenu"]
    sec = te(B["poutre"]["beff"]["beff"], b["bw"], b["hp"], b["h"])
    out = dict(guide=dict(R=r["R"], M=r["Mmax"]))
    p = barre(Lp, EIp, **sur, ressorts=[(v, k) for v in x])
    R = r["R0"] + p["R"][0]
    tot = dict(unif=sur["unif"] + GG * B["g_poutre"], rep=sur["rep"])
    out["pynite"] = dict(R=R, M=barre(Lp, EIp, **tot, ponct=[(-R, v) for v in x])["M"])
    c = poutre_volume("etais", dossier, Lp, EIp, sec, **sur, ressorts=[(v, k) for v in x])
    p0 = poutre_volume("etais0", dossier, Lp, EIp, sec, GG * B["g_poutre"], ponct=[(-r["R0"], v) for v in x])
    out["calculix"] = dict(R=r["R0"] + c["R"][0], M=c["M"] + p0["M"])
    return out


def main():
    with tempfile.TemporaryDirectory() as t, ThreadPoolExecutor(3) as ex:
        F = dict(**{f"nervure_{k}": ex.submit(nervure, k, t) for k in CAS_N}, plancher=ex.submit(plancher, t), heb_mur=ex.submit(heb_mur, t),
                 repartiteur=ex.submit(repartiteur), **{f"dalle_{k}": ex.submit(dalle, k, t) for k in ("presse", "ilot")},
                 **{f"poutre_{k}": ex.submit(poutre_mezzanine, k, t) for k in ("presse", "ilot")}, etais=ex.submit(etais, t), table=ex.submit(table_te, t))
        r = {k: f.result() for k, f in F.items()}
    r["ame_fictive"] = bn
    (DONNEES / "comparaison_planchers.json").write_text(json.dumps(r, ensure_ascii=False, indent=1, default=float), encoding="utf-8")
    for k, v in r.items():
        print(k)
        for s in ("guide", "pynite", "calculix"):
            if isinstance(v, dict) and s in v:
                print("   ", s.ljust(9), {a: round(float(b), 3) for a, b in v[s].items() if not isinstance(b, list)})


if __name__ == "__main__":
    main()
