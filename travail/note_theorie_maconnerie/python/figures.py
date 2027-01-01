"""figures.py — croquis et courbes de la note, d'après donnees/resultats_calcules.json. Écrit images/*.svg."""
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib import font_manager as fm
from matplotlib.patches import Polygon, Rectangle

import calculs as c

ICI = Path(__file__).resolve().parents[1]
for f in (ICI.parent / "assets/fonts").glob("SourceSans3-*.ttf"): fm.fontManager.addfont(f)
plt.rcParams.update({"font.family": "Source Sans 3", "font.size": 8, "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": "#8a8a86", "axes.linewidth": .6, "xtick.color": "#52514e", "ytick.color": "#52514e", "xtick.major.width": .5, "ytick.major.width": .5, "grid.color": "#e4e3df", "grid.linewidth": .5, "svg.hashsalt": "calcdiag", "mathtext.fontset": "custom", "mathtext.it": "Source Sans 3:italic", "mathtext.rm": "Source Sans 3"})
BRIQUE, BLEU, OCRE, ENCRE, GRIS, PALE = "#b5502e", "#1478b4", "#a87410", "#22211f", "#6d6c67", "#f1dfd6"
R = json.loads((ICI / "donnees/resultats_calcules.json").read_text(encoding="utf-8"))
COL, LARGE = 3.25, 6.8


def finir(fig, nom): fig.savefig(ICI / f"images/{nom}.svg", bbox_inches="tight", pad_inches=.04, metadata={"Date": None}); plt.close(fig)
def toile(l, h, x, y):
    fig, a = plt.subplots(figsize=(l, h)); a.set_xlim(*x); a.set_ylim(*y); a.set_aspect("equal"); a.axis("off"); return fig, a
def fl(a, x1, y1, x2, y2, col=ENCRE, e=1.3): a.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="-|>", color=col, lw=e, shrinkA=0, shrinkB=0, mutation_scale=8))
def cote(a, x1, y1, x2, y2, s, dx=0, dy=0, **k): a.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="<|-|>", color=GRIS, lw=.6, shrinkA=0, shrinkB=0, mutation_scale=5)); a.text((x1 + x2) / 2 + dx, (y1 + y2) / 2 + dy, s, ha="center", va="center", color=GRIS, **k)


def confinement():
    fig, a = toile(COL, 1.75, (-1.2, 7.6), (-.3, 4.5))
    for y, h, f in ((0, 1.4, PALE), (1.4, .4, "#d9d6cd"), (1.8, 1.4, PALE)): a.add_patch(Rectangle((0, y), 3, h, fc=f, ec=ENCRE, lw=.8))
    for x in (.5, 1.5, 2.5): fl(a, x, 4.0, x, 3.25)
    a.text(1.5, 4.25, "σ vertical", ha="center")
    for y in (.7, 2.5): fl(a, 3.05, y, 3.75, y, BRIQUE); fl(a, -.05, y, -.75, y, BRIQUE)
    fl(a, 3.75, 1.6, 3.05, 1.6, BLEU); fl(a, -.75, 1.6, -.05, 1.6, BLEU)
    a.text(3.95, 2.5, "Bloc : tiré en travers", va="center"); a.text(3.95, 1.6, "Joint : serré en travers", va="center"); a.text(3.95, .7, "Il se fend debout", va="center", color=GRIS)
    finir(fig, "confinement")


def sections():
    fig, axes = plt.subplots(1, 4, figsize=(LARGE, 1.75)); titres = ["Centrée", "e = t/6", "e = t/3, élastique", "e = t/3, écrasement"]; e = [0, 1 / 6, 1 / 3, 1 / 3]
    for i, a in enumerate(axes):
        a.set_xlim(-.12, 1.12); a.set_ylim(-1.35, 1.0); a.axis("off"); a.add_patch(Rectangle((0, 0), 1, .42, fc=PALE, ec=ENCRE, lw=.8))
        x = .5 + e[i]; fl(a, x, .95, x, .44, ENCRE, 1.5); a.plot([.5, .5], [-.06, .5], color=GRIS, lw=.6, ls=(0, (6, 2, 1, 2)))
        pts = [[(0, 0), (0, -.45), (1, -.45), (1, 0)], [(0, 0), (1, -.9), (1, 0)], [(.5, 0), (1, -1.1), (1, 0)], [(2 / 3, 0), (2 / 3, -1.1), (1, -1.1), (1, 0)]][i]
        a.add_patch(Polygon([(p, q - .04) for p, q in pts], fc=BRIQUE, alpha=.35, ec=BRIQUE, lw=1)); a.text(.5, 1.06, titres[i], ha="center", weight="bold")
        if i == 2: a.text(.24, -.3, "joint\nouvert", ha="center", va="center", color=GRIS)
        if i == 3: a.text(.33, -.3, "ne porte\npas", ha="center", va="center", color=GRIS); a.text(.33, -.95, "t − 2e\ncomprimé", ha="center", va="center", color=ENCRE)
        if i == 2: a.text(.3, -.95, "3 (t/2 − e)\ncomprimé", ha="center", va="center", color=ENCRE)
    finir(fig, "sections")


def interaction():
    fig, a = plt.subplots(figsize=(COL, 2.35)); n = np.linspace(0, 1, 200)
    a.plot(n * (1 - n) / 2, n, color=BRIQUE, lw=2); el = np.where(n <= .5, n / 2 * (1 - 4 * n / 3), (1 - n) / 6); a.plot(el, n, color=BLEU, lw=2)
    a.plot(n / 6, n, color=GRIS, lw=.8, ls="--"); a.text(.137, .74, "e = t/6", color=GRIS, rotation=0, ha="left")
    a.text(.075, .9, "Écrasement", ha="left"); a.text(.012, .49, "Élastique,\nsans traction", ha="left", va="center")
    a.set_xlim(0, .15); a.set_ylim(0, 1); a.set_xticks([0, .05, .1, .15]); a.set_xlabel("Moment,  M / (f t²)"); a.set_ylabel("Effort,  N / (f t)"); a.grid(True); fmt(a); finir(fig, "interaction")


def fmt(a, dx=2, dy=1):
    a.xaxis.set_major_formatter(lambda v, _: f"{v:.{dx}f}".replace(".", ",")); a.yaxis.set_major_formatter(lambda v, _: f"{v:.{dy}f}".replace(".", ","))


def phi():
    fig, a = plt.subplots(figsize=(COL, 2.6)); l = np.linspace(0, 30, 200)
    for e, col in ((.05, BRIQUE), (.15, BLEU), (.25, OCRE)):
        a.plot(l, [c.annexe_g(e, x) for x in l], color=col, lw=2); d = R["phi"][str(e)]; h, n = np.array(d["h"]), np.array(d["n"]); o = np.argsort(h); k = (h[o] < 30) & (h[o] > 1); a.plot(h[o][k], n[o][k], color=col, lw=1, ls=(0, (4, 2)))
        a.text(.5, 1 - 2 * e + .025, f"e = {e:.2f} t".replace(".", ","))
    a.axvline(27, color=GRIS, lw=.7); a.text(26.7, .98, "limite : 27", ha="right", color=GRIS)
    a.plot([13, 16], [.93, .93], color=GRIS, lw=2); a.text(16.5, .93, "annexe G", va="center"); a.plot([13, 16], [.86, .86], color=GRIS, lw=1, ls=(0, (4, 2))); a.text(16.5, .86, "calcul direct", va="center")
    a.set_xlim(0, 30); a.set_ylim(0, 1.05); a.set_xlabel("Élancement,  h$_{ef}$ / t"); a.set_ylabel("Φ$_m$"); a.grid(True); fmt(a, 0); finir(fig, "phi")


def arc():
    fig, axes = plt.subplots(1, 2, figsize=(LARGE, 2.0)); ep = R["anneau"]["ep"]; ri, re = 1 - ep / 2, 1 + ep / 2; th = np.linspace(-np.pi / 2, np.pi / 2, 721)
    for a, k, titre in zip(axes, ("mini", "maxi"), ("Poussée la plus faible : les appuis se sont écartés", "Poussée la plus forte : les appuis se sont rapprochés")):
        d = R["anneau"][k]; r = c.rayon(ep, d["H"], d["y0"]); a.add_patch(Polygon([(re * np.sin(t), re * np.cos(t)) for t in th] + [(ri * np.sin(t), ri * np.cos(t)) for t in th[::-1]], fc=PALE, ec=ENCRE, lw=.8))
        for t in np.linspace(-np.pi / 2, np.pi / 2, 25): a.plot([ri * np.sin(t), re * np.sin(t)], [ri * np.cos(t), re * np.cos(t)], color=ENCRE, lw=.35)
        for s in (1, -1): a.plot(s * r * np.sin(c.TH), r * np.cos(c.TH), color=BRIQUE if k == "mini" else BLEU, lw=1.8)
        for rot, ray in ([(0, re), (d["rotule"], ri), (-d["rotule"], ri)] if k == "mini" else []): a.plot(ray * np.sin(np.radians(rot)), ray * np.cos(np.radians(rot)), "o", ms=5, mfc="white", mec=ENCRE, mew=1)
        H = f"{d['H_sur_poids'] * 100:.0f} % du poids"; s = 1 if k == "mini" else 1
        for x in (1, -1): fl(a, x * 1.52, 0, x * 1.14, 0)
        a.text(0, .32, f"H = {H}", ha="center"); a.set_title(titre, fontsize=8, weight="bold", pad=2); a.set_aspect("equal"); a.axis("off"); a.set_xlim(-1.56, 1.56); a.set_ylim(-.05, 1.13)
    finir(fig, "arc")


def charge():
    fig, a = toile(COL, 2.0, (-.6, 6.6), (-.45, 3.6)); a.add_patch(Rectangle((0, 0), 6, 2.9, fc=PALE, ec=ENCRE, lw=.8)); d = 1.45 * np.tan(np.radians(30))
    a.add_patch(Polygon([(2.6, 2.9), (3.1, 2.9), (3.1 + d, 1.45), (2.6 - d, 1.45)], fc=BRIQUE, alpha=.3, lw=0)); a.plot([2.6, 2.6 - d], [2.9, 1.45], color=BRIQUE, lw=1.2); a.plot([3.1, 3.1 + d], [2.9, 1.45], color=BRIQUE, lw=1.2)
    a.plot([2.6, 3.1], [2.9, 2.9], color=ENCRE, lw=3); fl(a, 2.85, 3.55, 2.85, 2.97, ENCRE, 1.6); cote(a, 2.6 - d, 1.25, 3.1 + d, 1.25, "l$_{efm}$, à mi-hauteur", 0, -.24); cote(a, 0, 3.1, 2.6, 3.1, "a$_1$", 0, .2); cote(a, 6.25, 0, 6.25, 2.9, "h$_c$", .28); a.text(3.65, 2.35, "60°", color=GRIS); finir(fig, "charge")


def arete():
    fig, axes = plt.subplots(1, 3, figsize=(COL, 1.75)); f = 1.0
    for a, titre, pts, xr, ang in zip(axes, ("Posé à plat", "Il tourne", "L'arête s'écrase"), ([(0, 0), (0, -.42), (1, 0)], [(0, 0), (0, -.95), (.12, -.9), (.28, -.6), (.45, 0)], [(0, 0), (0, -1), (.26, -1), (.26, 0)]), (1 / 3, .17, .13), (0, .10, .16)):
        a.set_xlim(-.75, 1.5); a.set_ylim(-1.75, 1.15); a.axis("off"); a.add_patch(Polygon([(0, 0), (1.45, 0), (1.45, -1.7), (0, -1.7)], fc=PALE, ec="none")); a.plot([0, 0, 1.45], [-1.7, 0, 0], color=ENCRE, lw=.8)
        a.add_patch(Polygon([(1, ang), (-.72, -.72 * ang), (-.72, .3 - .72 * ang), (1, .3 + ang)], fc="#dcdad4", ec=ENCRE, lw=.8)); a.add_patch(Polygon(pts, fc=BRIQUE, alpha=.55, lw=0)); fl(a, xr, .98, xr, .36 + xr * ang, BRIQUE, 1.5); a.set_title(titre, fontsize=8, pad=3)
    axes[0].text(.72, -1.35, "mur", ha="center", color=GRIS); axes[0].text(-.4, .42, "plancher", ha="center", color=GRIS, fontsize=7); fig.subplots_adjust(wspace=.08); finir(fig, "arete")


def rotation():
    A = R["arete"]; fig, a = plt.subplots(figsize=(COL, 2.25)); t = np.array(A["theta"])
    for k, col, nom, y in (("solives", BLEU, "solives en bois", 5.35), ("dalle", BRIQUE, "dalle", 1.95)): a.plot(t, 100 * np.array(A[k]["d"]), color=col, lw=2); a.text(11.5, y, nom, ha="left")
    a.axhline(20 / 3, color=GRIS, lw=.9, ls=(0, (4, 2))); a.text(15.9, 6.85, "règle du tiers", ha="right", va="bottom", color=GRIS)
    for fl_, x in ((500, 6.4), (300, 3200 / 300)): a.axvline(x, color="#c9c8c3", lw=.7); a.text(x + .2, 9.7, f"L/{fl_}", color=GRIS, va="top")
    a.set_xlim(0, 16); a.set_xticks([0, 5, 10, 15]); a.set_ylim(0, 10); a.set_xlabel("Rotation du plancher sur l'appui, mm/m"); a.set_ylabel("Réaction : distance à l'arête, cm"); a.grid(True, axis="y"); finir(fig, "rotation")


def tractions():
    """Six murs élastiques : en chaque point, un trait dans le sens où la fissure s'ouvrirait, d'autant plus fort que la traction est grande"""
    import fissures as f
    fig, axes = plt.subplots(2, 3, figsize=(LARGE, 2.95)); lettres = "abcdef"
    for a, l, (k, q) in zip(axes.flat, lettres, f.CAS.items()):
        s, _ = f.mur(nx=48, ny=24, **q["k"]); a.set_xlim(-.6, 12.6); a.set_ylim(-1.1, 8.0); a.set_aspect("equal"); a.axis("off"); a.add_patch(Rectangle((0, 0), 12, 6, fc=PALE, ec=ENCRE, lw=.8)); ref = np.quantile(s[:, 2], .97)
        for x0, y0, x1, y1 in q["k"].get("creux", ()): a.add_patch(Rectangle((x0, y0), x1 - x0, y1 - y0, fc="white", ec=ENCRE, lw=.8, zorder=3))
        for x, y, s1, _, t in s:
            if s1 > .18 * ref and round(x * 4 - .5) % 2 == 0 and round(y * 4 - .5) % 2 == 0:
                v = min(1, s1 / ref); d = .30 * (np.array([-np.sin(t), np.cos(t)])); a.plot([x - d[0], x + d[0]], [y - d[1], y + d[1]], color=BRIQUE, lw=.3 + 1.5 * v, alpha=.25 + .75 * v, solid_capstyle="round")
        a.text(6, 7.45, f"{l}. {q['titre']}", ha="center", fontsize=7.6, weight="bold"); g = q["k"].get("tasse"); x = np.linspace(-.5, 12.5, 60); a.plot(x, [-.18 - (110 * g(min(12, max(0, u))) if g else 0) for u in x], color=GRIS, lw=1.6)
        if k == "plan": fl(a, 3.5, 6.45, 8.5, 6.45, BLEU, 1.6)
        if k == "charge": fl(a, 6, 7.1, 6, 6.08, BLEU, 1.8)
        if k == "froid": fl(a, .2, 6.45, 2.2, 6.45, BLEU); fl(a, 11.8, 6.45, 9.8, 6.45, BLEU)
    fig.subplots_adjust(wspace=.04, hspace=.02); finir(fig, "tractions")


def coulomb():
    fig, a = plt.subplots(figsize=(COL, 1.9)); c_ = R["soutenement"]["coin"]; a.plot([x["a"] for x in c_], [x["K"] for x in c_], color=BRIQUE, lw=2); a.plot([60, 60], [0, 1 / 3], color=GRIS, lw=.8, ls="--"); a.plot(60, 1 / 3, "o", color=BRIQUE, ms=5); a.text(61, .365, "60° : le coin qui pousse le plus", ha="center"); a.set_xlim(30, 90); a.set_ylim(0, .42); a.set_xlabel("Pente du plan de glissement, degrés"); a.set_ylabel("Poussée, en part de γ h² / 2"); a.grid(True); fmt(a, 0); finir(fig, "coulomb")


if __name__ == "__main__":
    (ICI / "images").mkdir(exist_ok=True)
    for f in (confinement, sections, interaction, phi, arc, charge, arete, rotation, tractions, coulomb): f()
