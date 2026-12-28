"""Mêmes cas, plusieurs calculs : guide, formules du classeur Thonier n° 107, Pynite, CalculiX. Lancement : just comparer

Thonier (EGF, 107_dtu13_3anxc_v9.xls) : ses fonctions wazta, diameq, ANG, bordu et ses formules de cellules ont été lues et
retranscrites en Python ; ses macros n'ont pas été exécutées. Option « décembre 2006 » du classeur.
CalculiX : dallage et sol en volume (mailles à 20 nœuds), vraies couches de sol, contact sans frottement.
Unités : kN, m, kPa.
"""
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

import calculs as C
import validation_pynite as V

A, H, SL = V.A, V.H, V.A["beton"]["sigma_lim"]
PIRE = next(f for f in A["forages"] if f["nom"] == A["pire"])
COUCHES = [(c["ep"], c["Es"]) for c in PIRE["couches"]]
CCX = shutil.which("ccx") or next((str(e) for d in (os.environ.get("ProgramFiles"), os.path.expandvars("%LOCALAPPDATA%/Programs")) if d
                                  for e in sorted(Path(d).glob("FreeCAD*/bin/ccx.exe"), reverse=True)), "ccx")
q = json.loads((V.DONNEES / "fil_rouge.json").read_text(encoding="utf-8"))["stockage"]["q"]


# ---- 1. Classeur Thonier n° 107 ---------------------------------------------------------------------------------------
def wazta(z1, nu, n=60):
    """Tassement relatif à la profondeur z1 (en diamètres), au centre d'un disque : intégration de Boussinesq."""
    if z1 == 0:
        return 1.0
    R, s = 0.5, 0.0
    for i in range(-n, n + 1):
        x = i * R / n
        yo = math.sqrt(R * R - x * x)
        dP, t = R / n * yo / n, 0.0
        for j in range(-n, n + 1):
            k = 1 if abs(j) == n else (2 if j % 2 == 0 else 4)
            rho = math.sqrt(z1 * z1 + x * x + (j * yo / n) ** 2)
            t += k * dP * (1 + nu) / 2 / math.pi / rho * (2 - 2 * nu + z1 * z1 / rho / rho) / 3
        s += (1 if abs(i) == n else (2 if i % 2 == 0 else 4)) * t / 3
    return s / (2 * R * (1 - nu * nu))


def diameq(Eb, nub=0.2):
    """Diamètre équivalent et module de réaction ; le classeur demande une épaisseur pour toutes les couches."""
    konst, Deq = (256 / 3 / math.pi ** 2 / (1 - nub ** 2)) ** 0.25, 15 * H
    for _ in range(12):
        z, haut, vk = 0.0, 1.0, 0.0
        for ep, Es in COUCHES:
            z += ep or 100.0
            bas = wazta(z / Deq, C.NU_SOL)
            vk += (haut - bas) * (1 - C.NU_SOL ** 2) * Deq / (Es * 1000)
            haut = bas
        Deq = konst * (Eb * H ** 3 * vk) ** 0.25
    return Deq, 1 / vk


def thonier(Ebv):
    Deq, K = diameq(Ebv * 1000)
    s = C.retrait_et_soulevement(H, Ebv, Deq)                 # mêmes formules dans le classeur (feuille Interm)
    Lsb, f = s["Lsb"], 6 / H ** 2 / 1000
    Q, d = V.Q, A["d_ref"]
    Qa = Q * (1 - d * math.sqrt(2) / Lsb)                     # ANG, angle sans joint conjugué
    Qb = Q * (1 - d / Lsb)                                    # bordu + FQ, une charge, bord non conjugué
    Mb = Qb / 2 * Lsb / (Lsb + 3 * H) if Qb < s["Qs_bord"] else s["Qs_bord"] / 2 * Lsb / (Lsb + 3 * H) + 0.2 * (Qb - s["Qs_bord"])
    assert Qa < s["Qs_angle"], "angle posé au sol : ajouter MANG"
    return dict(Ebv=Ebv, Deq=Deq, KDeq=K, centre=Q / 8 * f, angle=Qa / 2 * f, bord=max(Mb * f, 0.32 * Qb * f),
                ilot=0.035 * q * Deq ** 2 * f)


# ---- 2. CalculiX ----------------------------------------------------------------------------------------------------
def calculix(nom, xs, ys, charge, dossier):
    """charge : (total kN, x0, x1, y0, y1). xs, ys : lignes du maillage du dallage (0 à 5 m) ; le sol déborde de 5 m."""
    P = V.PANNEAU
    hors = [0.5, 1.7, 5.0]
    X = [-v for v in hors[::-1]] + xs + [P + v for v in hors]
    Y = [-v for v in hors[::-1]] + ys + [P + v for v in hors]
    z1, z2 = COUCHES[0][0], COUCHES[0][0] + COUCHES[1][0]
    Zs = [-z2 - 6.0, -z2 - 2.5, -z2 - 0.8, -z2, -z2 + 0.8, -z2 + 1.3, -z1, -z1 / 2, 0.0]
    noeuds, lignes, numero = {}, [], [0]

    def noeud(corps, x, y, z):
        cle = (corps, round(x, 5), round(y, 5), round(z, 5))
        if cle not in noeuds:
            noeuds[cle] = len(noeuds) + 1
        return noeuds[cle]
    groupes = {"DALLE": [], "FORME": [], "LIMON": [], "MARNE": []}
    pression = []

    def volume(corps, xs_, ys_, zs_, groupe):
        for x0, x1 in zip(xs_, xs_[1:]):
            for y0, y1 in zip(ys_, ys_[1:]):
                for za, zb in zip(zs_, zs_[1:]):
                    xm, ym, zm = (x0 + x1) / 2, (y0 + y1) / 2, (za + zb) / 2
                    pts = [(x0, y0, za), (x1, y0, za), (x1, y1, za), (x0, y1, za), (x0, y0, zb), (x1, y0, zb), (x1, y1, zb), (x0, y1, zb),
                           (xm, y0, za), (x1, ym, za), (xm, y1, za), (x0, ym, za), (xm, y0, zb), (x1, ym, zb), (xm, y1, zb), (x0, ym, zb),
                           (x0, y0, zm), (x1, y0, zm), (x1, y1, zm), (x0, y1, zm)]
                    numero[0] += 1
                    groupes[groupe(zm)].append((numero[0], [noeud(corps, *p) for p in pts]))
                    if corps == "d" and abs(zb - H) < 1e-9 and charge[1] < xm < charge[2] and charge[3] < ym < charge[4]:
                        pression.append(numero[0])
    volume("s", X, Y, Zs, lambda z: "FORME" if z > -z1 else "LIMON" if z > -z2 else "MARNE")
    volume("d", xs, ys, [0.0, H / 2, H], lambda z: "DALLE")
    aire = (charge[2] - charge[1]) * (charge[4] - charge[3])
    lignes.append("*NODE")
    lignes += [f"{n},{x},{y},{z}" for (_, x, y, z), n in noeuds.items()]
    for g, els in groupes.items():
        lignes.append(f"*ELEMENT,TYPE=C3D20R,ELSET={g}")
        for e, ns in els:
            lignes += [f"{e}," + ",".join(map(str, ns[:14])) + ",", ",".join(map(str, ns[14:]))]
    for g, E, nu in (("DALLE", V.E, V.NU), ("FORME", COUCHES[0][1] * 1000, 0.35), ("LIMON", COUCHES[1][1] * 1000, 0.35), ("MARNE", COUCHES[2][1] * 1000, 0.35)):
        lignes += [f"*MATERIAL,NAME={g}", "*ELASTIC", f"{E},{nu}", f"*SOLID SECTION,ELSET={g},MATERIAL={g}"]
    # contact sans frottement : même tassement du dallage et du sol, glissement libre
    for (c, x, y, z), n in noeuds.items():
        if c == "d" and z == 0:
            lignes += ["*EQUATION", "2", f"{n},3,1.0,{noeuds['s', x, y, 0.0]},3,-1.0"]
    lignes.append("*BOUNDARY")
    for (c, x, y, z), n in noeuds.items():
        if c == "s":
            if abs(z - Zs[0]) < 1e-6:
                lignes.append(f"{n},3,3")
            if x in (round(X[0], 5), round(X[-1], 5)):
                lignes.append(f"{n},1,1")
            if y in (round(Y[0], 5), round(Y[-1], 5)):
                lignes.append(f"{n},2,2")
    bloc = {k: noeuds["d", xs[i], ys[j], 0.0] for k, i, j in (("a", 0, 0), ("b", -1, 0))}
    lignes += [f"{bloc['a']},1,2", f"{bloc['b']},2,2"]        # le dallage ne glisse pas tout entier
    dessus = [n for (c, _, _, z), n in noeuds.items() if z == 0 or c == "d" and z == round(H, 5)]
    lignes += ["*NSET,NSET=FACES"] + [f"{n}," for n in dessus]
    lignes += ["*STEP", "*STATIC", "*DLOAD"] + [f"{e},P2,{charge[0] / aire}" for e in pression]
    lignes += ["*NODE PRINT,NSET=FACES", "U", "*EL FILE", "S", "*END STEP", ""]
    f = Path(dossier) / f"{nom}.inp"
    f.write_text("\n".join(lignes))
    r = subprocess.run([CCX, "-i", nom], cwd=dossier, capture_output=True, text=True, timeout=240)
    frd = f.with_suffix(".frd")
    if not frd.exists() or "Job finished" not in r.stdout:
        raise RuntimeError(r.stdout[-1500:])
    ligne, S = False, {}
    for t in frd.read_text().splitlines():
        if t.startswith(" -4  STRESS"):
            ligne = True
        elif ligne and t.startswith(" -1"):
            S[int(t[3:13])] = [float(t[13 + 12 * k:25 + 12 * k]) for k in range(6)]
        elif ligne and t.startswith(" -3"):
            break
    res = {}
    for face, z0 in (("dessous", 0.0), ("dessus", round(H, 5))):
        pire = (-1e9, 0, 0)
        for (c, x, y, z), n in noeuds.items():
            if c == "d" and z == z0 and n in S:
                sx, sy, _, sxy = S[n][:4]
                pire = max(pire, (((sx + sy) / 2 + math.hypot((sx - sy) / 2, sxy)) / 1000, x, y))
        res[face] = dict(sigma=pire[0], x=pire[1], y=pire[2])
    dat = f.with_suffix(".dat").read_text()
    U = {int(l.split()[0]): float(l.split()[3]) for l in dat.splitlines() if re.match(r"\s+\d+\s+\S+E", l)}
    xm = (charge[1] + charge[2]) / 2                       # tassement du sol le long de y, au droit de la charge
    profil = sorted((y, -U[n] * 1000) for (c, x, y, z), n in noeuds.items() if c == "s" and z == 0 and abs(x - xm) < 1e-6)
    res.update(noeuds=len(noeuds), profil=profil, w=-min(U.values()) * 1000, sigma=max(res["dessus"]["sigma"], res["dessous"]["sigma"]))
    return res


def poutre_ba(b, mz, P):
    """La poutre en té sous la presse, par tranches : 2 000 couches de béton, équilibre trouvé par dichotomie, courbures
    intégrées le long de la poutre. Aucune formule du guide n'est employée ; mêmes matériaux et mêmes charges."""
    n, d, h, hf = 2000, b["d_poutre"], b["hp"], b["h"]
    beff, bw, As = json.loads((V.DONNEES / "fil_rouge.json").read_text(encoding="utf-8"))["B"]["poutre"]["beff"]["beff"], b["bw"], b["As_poutre"]
    z = (np.arange(n) + 0.5) * h / n
    da = np.where(z < hf, beff, bw) * h / n
    p, Ecm, Es, fctm = mz["poutre"], mz["Ecm"] * 1000, mz["Es"] * 1000, mz["fctm"] * 1000

    def equilibre(loi_c, loi_s, haut, m=None):
        """Profondeur comprimée x qui annule l'effort normal, pour un raccourcissement `haut` en tête ; rend x, M, acier."""
        a, c = 1e-4, h
        for _ in range(60):
            x = (a + c) / 2
            sc, ss = loi_c(haut * (1 - z / x)), loi_s(haut * (d / x - 1))
            a, c = (x, c) if (sc * da).sum() < As * ss else (a, x)
        return x, As * ss * d - (sc * da * z).sum(), ss
    # ELU : parabole-rectangle ; acier limité à fyd (palier horizontal), béton limité à 3,5 pour mille
    fcd, fyd = b["fck"] / 1.5 * 1000, b["fyk"] / 1.15 * 1000
    para = lambda e: fcd * np.where(e <= 0, 0, np.where(e < 2e-3, 1 - (1 - np.clip(e, 0, 2e-3) / 2e-3) ** 2, 1))          # noqa: E731
    MRd = equilibre(para, lambda e: min(Es * e, fyd), 3.5e-3)[1]
    # ELS : béton tendu négligé (fissuré) ou non (non fissuré)
    r = dict(MRd=MRd)

    def lineaire(E, fissure):
        x, M, ss = equilibre(lambda e: E * (np.clip(e, 0, None) if fissure else e), lambda e: Es * e, 1e-4)
        return M / (1e-4 / x), ss / M, E * 1e-4 / M, x             # raideur EI, contraintes par unité de moment
    EI2, ss, sc, _ = lineaire(Ecm, True)
    Mk = p["presse"]["els"]["Mk"]
    r.update(sigma_s=ss * Mk / 1000, sigma_c=sc * Mk / 1000)
    Eef = p["Eceff"] * 1000
    E1, E2 = lineaire(Eef, False), lineaire(Eef, True)
    I1 = lineaire(Ecm, False)
    Mcr = fctm * I1[0] / Ecm / (h - I1[3])
    L, a = b["Lp"], (b["Lp"] - V.MACHINE["entraxe_long"]) / 2
    q = 8 * (Mk - P * a) / L ** 2
    xs = np.linspace(0, L, 1001)
    M = q * xs * (L - xs) / 2 + P * np.minimum(np.minimum(xs, L - xs), a)
    zeta = np.where(M > Mcr, 1 - 0.5 * (Mcr / np.maximum(M, Mcr)) ** 2, 0)
    integre = lambda k: np.trapezoid(k * np.minimum(xs, L - xs) / 2, xs) * 1000                                          # noqa: E731

    def libre(epaisseur):                                      # courbure du retrait seul : béton actif sur « epaisseur », acier, N = M = 0
        zc, dc = z[z < epaisseur], da[z < epaisseur]
        k = np.array([[Eef * dc.sum() + Es * As, Eef * (dc * zc).sum() + Es * As * d],
                      [Eef * (dc * zc).sum() + Es * As * d, Eef * (dc * zc ** 2).sum() + Es * As * d ** 2]])
        return abs(np.linalg.solve(k, -p["retrait"] * Eef * np.array([dc.sum(), (dc * zc).sum()]))[1])
    c1, c2 = libre(h), libre(E2[3])
    w1, w2 = integre(M / E1[0] + c1), integre(M / E2[0] + c2)
    zm = zeta.max()
    # règle du classeur Thonier n° 153 : flèches fissurée et non fissurée interpolées, au lieu des courbures
    r.update(Mcr=Mcr, w=integre(zeta * (M / E2[0] + c2) + (1 - zeta) * (M / E1[0] + c1)), w_thonier=zm * w2 + (1 - zm) * w1, Mk=M.max())
    e = p["presse"]["els"]
    r["guide"] = dict(MRd=p["MRd"], sigma_s=e["sigma_s"], sigma_c=e["sigma_c"], Mcr=e["Mcr"], w=e["w"])
    return {k: (float(v) if not isinstance(v, dict) else v) for k, v in r.items()}


def figure_bord(p, charge, r):
    """Tassement le long d'une ligne perpendiculaire au bord libre, sous un pied posé près du bord."""
    import courbes as G
    y = np.arange(p.n) * p.h
    w = -p.panneau(p.sigma([charge])[2], 0)[p.n // 2] * 1000
    fig, ax = G.figure()
    c = np.array(r["calculix"]["bord"]["profil"])
    c = c[(c[:, 0] >= -2.5) & (c[:, 0] <= V.PANNEAU)]
    ax.axvspan(0, V.PANNEAU, color="#f1f1f1", zorder=0)
    ax.text(3.4, -0.12, "dallage", fontsize=8, color=G.TEXTE2, ha="center")
    ax.text(-1.4, -0.12, "sol nu", fontsize=8, color=G.TEXTE2, ha="center")
    ax.plot(y, w, color=G.SERIES[0], lw=1.6, label="Pynite : sol en ressorts, il s'arrête au bord")
    ax.plot(c[:, 0], c[:, 1], color=G.SERIES[1], lw=1.6, label="CalculiX : sol continu, il descend aussi à côté")
    ax.annotate("pied de 20 kN", (charge[2], 0), (charge[2] + 0.45, -0.1), fontsize=8, va="center", arrowprops=dict(arrowstyle="-|>", color=G.TEXTE, lw=0.8))
    ax.set(xlim=(-2.5, 5), ylim=(2.3, -0.3), xlabel="distance au bord libre (m)", ylabel="tassement (mm)")
    ax.legend(loc="lower right", fontsize=8)
    G.virgule(ax)
    G.enregistrer(fig, "logiciels_bord")


def main():
    r = dict(thonier=thonier(A["beton"]["Ebv"]), thonier_beton=thonier(3700 * V.A["beton"]["fck"] ** (1 / 3)))
    for k, t in r.items():
        print(k, {a: round(b, 3) for a, b in t.items()})
    print("guide", dict(Deq=round(A["Deq"], 3), KDeq=round(A["KDeq"]), centre=round(0.75 * V.Q / H ** 2 / 1000, 3),
                        angle=round(A["m2"]["aucun"]["sigma"], 3), bord=round(A["m3_un"]["non conjugué"]["sigma_max"], 3), ilot=round(A["stock"]["sigma"], 3)))
    import cartes_dallage as M
    p = M.Dallage(0.1, 1, 1, False)
    d, c = A["d_ref"], V.PANNEAU / 2
    cas = {"centre": (V.Q, c, c, 0.2, 0.2), "bord": (V.Q, c, d, 0.2, 0.2), "angle": (V.Q, d, d, 0.2, 0.2), "ilot": (q * 7.2, c, c, 2.4, 3.0)}
    r["pynite"] = {}
    for nom, ch in cas.items():
        haut, bas, w = p.sigma([ch])
        r["pynite"][nom] = dict(dessus=haut.max(), dessous=bas.max(), sigma=max(haut.max(), bas.max()), w=-w.min() * 1000)
    m = [0.0, 0.6, 1.2, 1.7, 2.1, 2.3, 2.4, 2.5]
    sym = m + [V.PANNEAU - v for v in m[-2::-1]]
    pres = [0.0, 0.05, 0.15, 0.25, 0.4, 0.6, 0.85, 1.15, 1.6, 2.2, 3.0, 4.0, 5.0]
    ix = [0.0, 0.65, 1.3, 1.9, 2.5, 3.1, 3.7, 4.35, 5.0]
    iy = [0.0, 0.5, 1.0, 1.75, 2.5, 3.25, 4.0, 4.5, 5.0]
    maillages = {"centre": (sym, sym), "bord": (sym, pres), "angle": (pres, pres), "ilot": (ix, iy)}
    with tempfile.TemporaryDirectory() as t, ThreadPoolExecutor(2) as ex:
        def un(nom):
            Q, x, y, a, b = cas[nom]
            return calculix(nom, *maillages[nom], (Q, x - a / 2, x + a / 2, y - b / 2, y + b / 2), t)
        r["calculix"] = dict(zip(cas, ex.map(un, cas)))
    for nom in cas:
        print(nom, "| Pynite", {k: round(v, 3) for k, v in r["pynite"][nom].items()}, "| CalculiX", r["calculix"][nom])
    # ---- 3. poutre de la mezzanine sous la presse (ELU) : Pynite, à comparer aux valeurs du guide --------------------
    B = json.loads((V.DONNEES / "fil_rouge.json").read_text(encoding="utf-8"))["B"]
    MZ = json.loads((V.DONNEES / "mezzanine.json").read_text(encoding="utf-8"))
    L, EI, g, P, e = B["donnees"]["Lp"], MZ["etai"]["EI"], 1.35 * B["g_poutre"], B["machine_poutre"]["P"], V.MACHINE["entraxe_long"]
    m = V.FEModel3D()
    m.add_material("mat", 1.0, 0.4, 0.2, 0.0)
    m.add_section("sec", 1e6, EI, EI, 1e6)
    m.add_node("A", 0, 0, 0)
    m.add_node("B", L, 0, 0)
    m.def_support("A", True, True, True, True, False, False)
    m.def_support("B", False, True, True, False, False, False)
    m.add_member("poutre", "A", "B", "mat", "sec")
    m.add_member_dist_load("poutre", "FZ", -g, -g)
    for x in (L / 2 - e / 2, L / 2 + e / 2):
        m.add_member_pt_load("poutre", "FZ", -P, x)
    m.analyze(check_stability=False)
    b = m.members["poutre"]
    a = L / 2 - e / 2
    r["poutre"] = dict(L=L, EI=EI, g=g, P=P, a=a, guide=dict(M=B["machine_poutre"]["MEd"], V=B["machine_poutre"]["VEd"],
                       w=(5 * g * L ** 4 / 384 + P * a * (3 * L ** 2 - 4 * a ** 2) / 24) / EI * 1000),
                       pynite=dict(M=max(abs(b.max_moment(s)) for s in ("My",)) if abs(b.max_moment("My")) > 1 else abs(b.min_moment("My")),
                                   V=max(abs(b.max_shear("Fz")), abs(b.min_shear("Fz"))), w=abs(b.min_deflection("dz")) * 1000))
    print(r["poutre"])
    r["ba"] = poutre_ba(B["donnees"], MZ, V.Q)
    print(r["ba"])
    figure_bord(p, cas["bord"], r)
    (V.DONNEES / "comparaison_logiciels.json").write_text(json.dumps(r, ensure_ascii=False, indent=1, default=float), encoding="utf-8")


if __name__ == "__main__":
    main()
