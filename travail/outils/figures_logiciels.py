"""figures_logiciels.py : figures de la partie « logiciels de calcul », de la poutre en té et des états limites.
Lit les résultats de comparaison_logiciels.py, comparaison_planchers.py et classeur.py ; seules les figures marquées « schéma de
principe » n'ont pas de chiffres. Lancement : just classeur  -> travail/guide_calcul_plancher/images/courbes/log_*.svg"""
import json
from datetime import date

import numpy as np
from matplotlib.patches import FancyArrowPatch, Polygon, Rectangle

import courbes as G
from comparaison_planchers import B, EIp_poutre, GG, M, barre

plt, S, T2 = G.plt, G.SERIES, G.TEXTE2
lire = lambda n: json.loads((G.RACINE / "guide_calcul_plancher" / "donnees" / f"{n}.json").read_text(encoding="utf-8"))          # noqa: E731
PL = lire("comparaison_planchers")
CM = 1 / 2.54


def nu(ax):
    ax.set_xticks([]), ax.set_yticks([]), ax.grid(False)
    for s in ax.spines.values():
        s.set_visible(False)


def fleche(ax, x, y0, y1, c="#c0392b", lw=1.6):
    ax.add_patch(FancyArrowPatch((x, y0), (x, y1), arrowstyle="-|>", mutation_scale=9, color=c, lw=lw, shrinkA=0, shrinkB=0))


# Date de la dernière version, relevée le 22 décembre 2026 sur les sites des éditeurs (sources : fiches du guide)
VERSIONS = [("code_aster 18.2.1", date(2026, 12, 18)), ("CalculiX 2.24", date(2026, 12, 18)), ("Pynite 3.3.0", date(2026, 12, 12)), ("FreeCAD 26.3", date(2026, 12, 3)),
            ("PrePoMax 3.0.0", date(2026, 11, 2)), ("Classeurs Thonier", date(2026, 9, 30)), ("Arche 2027", date(2026, 7, 20)),
            ("Alizé2 2.2.2", date(2026, 3, 25)), ("RDM 7.04", date(2020, 3, 5))]


def versions():
    fig, ax = plt.subplots(figsize=(16 * CM, 6.2 * CM))
    for i, (n, d) in enumerate(reversed(VERSIONS)):
        x = d.year + (d.timetuple().tm_yday - 1) / 365
        vieux = d.year < 2025
        ax.plot([x, 2026.97], [i, i], color=S[1] if vieux else "#cfd8e3", lw=2, solid_capstyle="round", zorder=1)
        ax.scatter([x], [i], s=34, color=S[1] if vieux else S[0], zorder=2)
        if vieux:
            ax.text(x + 0.1, i + 0.28, f"{d.day} mars {d.year} : rien depuis", fontsize=8, color=G.TEXTE, va="bottom")
    ax.axvline(2026.97, color=G.LIMITE, lw=0.8, ls=(0, (4, 3)))
    ax.text(2026.97, len(VERSIONS) - 0.45, "relevé du 22 décembre 2026", ha="right", fontsize=7.5, color=T2)
    ax.set_yticks(range(len(VERSIONS)), [n for n, _ in reversed(VERSIONS)], color=G.TEXTE)
    ax.set_xticks(range(2020, 2027)), ax.set_xlim(2019.8, 2027.1), ax.set_ylim(-0.6, len(VERSIONS) - 0.1)
    ax.grid(axis="x", color=G.GRILLE), ax.grid(axis="y", visible=False)
    ax.spines["left"].set_visible(False)
    G.enregistrer(fig, "log_versions")


def ecarts():
    """Pour chaque cas, résultat de Pynite et de CalculiX en % du résultat du guide."""
    lignes = lire("comparaison")["lignes"]
    fig, ax = plt.subplots(figsize=(16 * CM, 11.6 * CM))
    y, noms, pos, groupe = 0, [], [], None
    ax.axvspan(90, 110, color="#eef3f8", zorder=0)
    ax.axvline(100, color=G.TEXTE, lw=1.1)
    for r in lignes:
        if r["groupe"] != groupe:
            groupe = r["groupe"]
            y -= 0.5
            ax.text(-0.01, y, groupe, transform=ax.get_yaxis_transform(), ha="right", va="center", fontsize=8.5, weight="bold")
            y -= 1
        noms.append(r["nom"].split(", contrainte")[0]), pos.append(y)
        for k, c, m, dy in (("pynite", S[0], "o", 0.14), ("calculix", S[1], "D", -0.14)):
            if r[k] is not None:
                ax.scatter([100 * r[k] / r["guide"]], [y + dy], s=26, color=c, marker=m, zorder=3, edgecolor="white", linewidth=0.6)
        y -= 1
    for m, c, n in (("o", S[0], "Pynite"), ("D", S[1], "CalculiX")):
        ax.scatter([], [], s=26, color=c, marker=m, label=n)
    ax.set_yticks(pos, noms, fontsize=7.6), ax.set_ylim(y + 0.3, 0.6)
    ax.set_xlim(30, 225), ax.set_xticks([50, 100, 150, 200], ["moitié", "comme\nle guide", "1,5 fois", "2 fois"])
    ax.grid(axis="x", color=G.GRILLE), ax.grid(axis="y", visible=False)
    ax.text(40, 0.35, "← guide plus sévère", fontsize=8, color=T2, va="center"), ax.text(215, 0.35, "guide moins sévère →", fontsize=8, color=T2, va="center", ha="right")
    ax.legend(loc="lower right", fontsize=8)
    G.enregistrer(fig, "log_ecarts")


def partage():
    """La file de pieds sur une poutrelle : ce que porte chaque poutrelle du plancher."""
    p = PL["plancher"]
    fig, ax = plt.subplots(figsize=(16 * CM, 6.6 * CM))
    x = np.arange(1, len(p["pynite"]["tous"]) + 1)
    ax.bar(x - 0.2, p["pynite"]["tous"], 0.36, color=S[0], label="Pynite"), ax.bar(x + 0.2, p["calculix"]["tous"], 0.36, color=S[1], label="CalculiX")
    ax.bar([4], [p["guide"]["M"]], 0.84, fill=False, edgecolor=G.TEXTE, lw=1.1, ls=(0, (3, 2)))
    ax.text(4.55, p["guide"]["M"] - 3, f"Guide : la poutrelle 4 porte tout, {G.nb(p['guide']['M'], 0)} kN·m", fontsize=8.5, va="center")
    ax.axhline(p["MRd"], color="#c0392b", lw=1.5, label=f"Résistance d'une poutrelle : {G.nb(p['MRd'])} kN·m")
    ax.set_xticks(x), ax.set_xlabel("Poutrelle n°"), ax.set_ylabel("Moment à l'ELU (kN·m)"), ax.set_xlim(0.4, 11.7)
    ax.legend(loc="upper right", fontsize=8, bbox_to_anchor=(1, 0.82))
    G.enregistrer(fig, "log_partage")


def table_te():
    t, b = PL["table"], B["donnees"]
    fig, (a, c) = plt.subplots(1, 2, figsize=(16 * CM, 7 * CM), gridspec_kw=dict(width_ratios=(1.25, 1), wspace=0.32))
    be = t["y"][-1]
    a.fill_between(t["y"], t["coupes"]["pied"], color=S[0], alpha=0.18, lw=0)
    a.plot(t["y"], t["coupes"]["pied"], color=S[0], lw=1.6), a.plot(t["y"], t["coupes"]["milieu"], color=S[1], lw=1.6)
    a.text(be, t["coupes"]["milieu"][-1] + 0.45, "au milieu de la poutre", color=G.TEXTE, fontsize=8, ha="right")
    a.text(be, t["coupes"]["pied"][-1] - 0.38, "sous un pied de la presse", color=G.TEXTE, fontsize=8, ha="right")
    k = 1.6 / b["hp"]                                                          # section dessinée sous l'axe, à l'échelle du dessin
    a.add_patch(Rectangle((-be, -0.35 - b["h"] * k), 2 * be, b["h"] * k, fc="#d9d9d4", ec="#777", lw=0.7))
    a.add_patch(Rectangle((-b["bw"] / 2, -0.35 - b["hp"] * k), b["bw"], (b["hp"] - b["h"]) * k, fc="#d9d9d4", ec="#777", lw=0.7))
    a.set_ylim(-2.1, 5.4), a.set_yticks(range(6)), a.set_xlim(-be * 1.04, be * 1.04)
    a.set_ylabel("Compression sur le dessus (MPa)", y=0.62), a.set_xlabel("Distance à l'axe de la poutre (m)"), G.virgule(a)
    L = t["largeurs"]
    x = np.arange(len(L))
    for k_, col, n in (("ilot", S[1], "îlot"), ("presse", S[0], "presse")):
        v = [r[k_] for r in L]
        c.plot(x, v, color=col, lw=1.6, marker="o", ms=4.5)
        for i in (0, len(L) - 1):
            sous = k_ == "presse" and i
            c.text(i, v[i] + (-0.038 if sous else 0.022), G.nb(v[i], 2), ha="center", fontsize=8)
        c.text(1.5, v[1] + 0.03, n, fontsize=8.5, ha="center")
    c.axhline(1, color="#c0392b", lw=1.2), c.text(-0.3, 0.995, "limite", color="#c0392b", fontsize=8, va="top")
    c.set_xticks(x, [G.nb(r["b"], 2) for r in L]), c.set_ylim(0.8, 1.25), c.set_xlim(-0.35, 4.35)
    c.set_xlabel("Largeur de table comptée (m)"), c.set_ylabel("Taux de travail en flexion")
    from matplotlib.ticker import FuncFormatter
    c.yaxis.set_major_formatter(FuncFormatter(lambda v, _: G.nb(v)))
    G.enregistrer(fig, "log_table")


def pynite():
    """Ce que rend Pynite pour l'exemple à recopier : charges, moments, tranchants, déformée."""
    from Pynite import FEModel3D
    m = FEModel3D()
    L, EI, g, P = B["donnees"]["Lp"], EIp_poutre, GG * B["g_poutre"], B["machine_poutre"]["P"]
    m.add_material("mat", 1.0, 0.4, 0.2, 0.0), m.add_section("sec", 1e6, EI, EI, 1e6)
    m.add_node("A", 0, 0, 0), m.add_node("B", L, 0, 0)
    m.def_support("A", True, True, True, True), m.def_support("B", False, True, True)
    m.add_member("p", "A", "B", "mat", "sec"), m.add_member_dist_load("p", "FZ", -g, -g)
    pos = [L / 2 + s * M["entraxe_long"] / 2 for s in (-1, 1)]
    for a in pos:
        m.add_member_pt_load("p", "FZ", -P, a)
    m.analyze()
    p, x = m.members["p"], np.linspace(0, L, 300)
    c = [abs(np.array([p.moment("My", v) for v in x])), np.array([p.shear("Fz", v) for v in x]), np.array([p.deflection("dz", v) for v in x]) * 1000]
    if c[1][1] < 0:
        c[1] = -c[1]
    fig, ax = plt.subplots(4, 1, figsize=(16 * CM, 9.4 * CM), sharex=True, gridspec_kw=dict(height_ratios=(0.8, 1, 1, 0.9), hspace=0.32))
    nu(ax[0]), ax[0].add_patch(Rectangle((0, -0.12), L, 0.24, fc="#d9d9d4", ec="#777", lw=0.7))
    for v in np.linspace(0.15, L - 0.15, 24):
        fleche(ax[0], v, 0.62, 0.14, "#8a8a8a", 0.7)
    for a in pos:
        fleche(ax[0], a, 1.25, 0.14)
        ax[0].text(a + 0.08, 1.0, f"{G.nb(P, 0)} kN", color="#c0392b", fontsize=8)
    for a in (0, L):
        ax[0].add_patch(Polygon([(a, -0.12), (a - 0.13, -0.6), (a + 0.13, -0.6)], fc="#777", ec="none"))
    ax[0].set_ylim(-0.7, 1.35), ax[0].set_xlim(-0.2, L + 0.2), ax[0].text(-0.18, 1.0, f"{G.nb(g)} kN/m, deux files", fontsize=8, color=T2)
    for a, v, n, u, d in zip(ax[1:], c, ("Moment M", "Tranchant V", "Déformée"), ("kN·m", "kN", "mm"), (0, 0, 1)):
        a.fill_between(x, v, color=S[0], alpha=0.16, lw=0), a.plot(x, v, color=S[0], lw=1.6), a.axhline(0, color="#777", lw=0.7)
        i = int(np.argmax(abs(v)))
        a.text(*((0.75, 0.72) if n[0] == "T" else (0.5, 0.42)), f"{n} : {G.nb(abs(v[i]), 1)} {u} au plus", transform=a.transAxes, ha="center", fontsize=8.5)
        a.set_yticks([]), a.grid(False), a.spines["left"].set_visible(False)
    ax[1].invert_yaxis(), ax[3].set_xlabel("Position le long de la poutre (m)")
    G.enregistrer(fig, "log_pynite")


def causes():
    """Schéma de principe : les quatre causes d'écart."""
    fig, ax = plt.subplots(2, 2, figsize=(16 * CM, 9.6 * CM), gridspec_kw=dict(hspace=0.42, wspace=0.1))
    bet, sol = "#d9d9d4", "#efe6d2"
    for a, t in zip(ax.flat, ("1. La pointe sous un petit pied", "2. Le sol au bord du dallage", "3. L'angle : soulevé ou posé ?", "4. Une poutrelle seule, ou aidée ?")):
        nu(a), a.set_xlim(0, 10), a.set_ylim(0, 6), a.set_title(t, fontsize=9, weight="bold", loc="left", pad=3)
    a, x = ax[0, 0], np.linspace(0, 10, 300)
    a.add_patch(Rectangle((0, 4), 10, 0.7, fc=bet, ec="#777", lw=0.6)), a.add_patch(Rectangle((4.6, 4.7), 0.8, 0.2, fc="#555")), fleche(a, 5, 6, 4.95)
    doux = 1.2 * np.exp(-((x - 5) / 2.2) ** 2)
    a.plot(x, 3.6 - doux, color=S[0], lw=1.6), a.plot(x, 3.6 - doux - 1.6 * np.exp(-abs(x - 5) / 0.45), color=S[1], lw=1.6), a.axhline(3.6, color="#999", lw=0.6)
    a.text(0.1, 1.5, "DTU : courbe lissée", fontsize=8, color=S[0]), a.text(5.9, 1.1, "éléments finis :\nune pointe", fontsize=8, color=S[1])
    a = ax[0, 1]
    for x0, n, ress in ((0.2, "Pynite : ressorts", True), (5.4, "CalculiX : sol continu", False)):
        a.add_patch(Rectangle((x0, 4), 2.7, 0.6, fc=bet, ec="#777", lw=0.6)), fleche(a, x0 + 2.4, 5.8, 4.65)
        if ress:
            for v in np.linspace(x0 + 0.2, x0 + 2.5, 6):
                z = np.linspace(4, 2.2, 9)
                a.plot(v + 0.11 * np.array([0, 1, -1, 1, -1, 1, -1, 1, 0]), z, color="#777", lw=0.8)
            a.plot([x0, x0 + 2.7], [2.2, 2.2], color="#777", lw=1.2), a.text(x0 + 2.9, 3, "rien\nici", fontsize=8, color="#c0392b")
        else:
            xs = np.linspace(x0, 10, 60)
            a.fill_between(xs, 4 - 0.5 * np.clip((xs - x0 - 2.7), 0, None) * 0 - np.where(xs > x0 + 2.7, 0.55 * np.exp(-(xs - x0 - 2.7) / 0.7), 0), 1.9, color=sol, lw=0)
            a.text(x0 + 2.85, 2.5, "ce sol\naide", fontsize=8, color="#0d756a")
        a.text(x0, 0.9, n, fontsize=8)
    a = ax[1, 0]
    for x0, n, h in ((0.2, "DTU : porte-à-faux", 1.0), (5.4, "Logiciels : posé", 0.0)):
        a.add_patch(Rectangle((x0, 1.6), 4.3, 1.3, fc=sol, ec="none"))
        u = np.linspace(0, 1, 40)
        y = 2.95 + h * np.clip((u - 0.35) / 0.65, 0, 1) ** 2
        a.fill_between(x0 + 4 * u, y, y + 0.5, color=bet, ec="#777", lw=0.6), fleche(a, x0 + 3.7, 5.7, 3.5 + 0.85 * h)
        a.text(x0, 0.8, n, fontsize=8)
        if h:
            a.text(x0 + 2.95, 3.02, "vide", fontsize=8, color="#c0392b")
    a = ax[1, 1]
    for x0, n, f in ((0.2, "Guide : seule", (0, 0, 1, 0, 0)), (5.4, "Logiciels : partagée", (0.12, 0.3, 0.45, 0.3, 0.12))):
        for i, v in enumerate(f):
            a.add_patch(Rectangle((x0 + 0.2 + 0.82 * i, 3.3 - 1.4 * v), 0.35, 0.9, fc=S[1] if v > 0.4 else bet, ec="#777", lw=0.6))
        a.plot([x0 + 0.37 + 0.82 * i for i in range(5)], [4.3 - 1.4 * v for v in f], color="#777", lw=2.2), fleche(a, x0 + 2.02, 5.8, 4.4 - 1.4 * f[2])
        a.text(x0, 0.8, n, fontsize=8)
    G.enregistrer(fig, "log_causes")


def rupture():
    """Schéma de principe : rupture ductile en flexion, rupture brutale à l'effort tranchant."""
    fig, (a, b) = plt.subplots(1, 2, figsize=(16 * CM, 6.6 * CM), sharey=True, gridspec_kw=dict(wspace=0.08))
    x = np.linspace(0, 1, 200)
    duc = np.where(x < 0.22, x / 0.22 * 0.92, 0.92 + 0.08 * (x - 0.22) / 0.78)
    a.plot(x, duc, color=S[0], lw=2), a.scatter([1], [1], color="#c0392b", s=40, marker="X", zorder=3)
    a.text(0.6, 0.72, "la poutre plie, se fissure :\non est prévenu", ha="center", fontsize=8.5), a.set_title("Flexion, avec aciers qui s'allongent", fontsize=9, weight="bold", loc="left")
    x2 = np.linspace(0, 0.24, 50)
    b.plot(x2, x2 / 0.24 * 0.95, color=S[1], lw=2), b.plot([0.24, 0.26, 0.4], [0.95, 0.12, 0.08], color=S[1], lw=2, ls=(0, (3, 2))), b.scatter([0.24], [0.95], color="#c0392b", s=40, marker="X", zorder=3)
    b.text(0.33, 0.8, "rupture d'un coup,\nsans avertir", fontsize=8.5), b.set_title("Tranchant, sans cadres", fontsize=9, weight="bold", loc="left")
    for ax in (a, b):
        ax.axhline(0.45, color="#0d756a", lw=1, ls=(0, (4, 3))), ax.set_xticks([]), ax.set_yticks([]), ax.grid(False)
        ax.set_xlabel("Flèche"), ax.set_xlim(0, 1.06), ax.set_ylim(0, 1.12)
    a.set_ylabel("Charge"), b.text(1.05, 0.47, "ELS : charge d'usage", color="#0d756a", fontsize=8, ha="right")
    G.enregistrer(fig, "log_rupture")


if __name__ == "__main__":
    for f in (versions, ecarts, partage, table_te, pynite, causes, rupture):
        f()
