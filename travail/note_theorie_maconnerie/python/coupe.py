"""coupe.py — coupe de principe d'une cheminée et trois façons de lier sa peau ; pression au pied d'une cheminée qui penche. Lit donnees/coupe.json et photo_calcules.json, écrit images/coupe.svg et images/penche.svg. Mètres."""
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.transforms
from matplotlib import font_manager as fm
from matplotlib.patches import Polygon, Rectangle

ICI = Path(__file__).resolve().parents[1]; C = json.loads((ICI / "donnees/coupe.json").read_text(encoding="utf-8"))
for f in (ICI / "../assets/fonts").glob("SourceSans3-*.ttf"): fm.fontManager.addfont(f)
plt.rcParams.update({"font.family": "Source Sans 3", "font.size": 8, "svg.hashsalt": "calcdiag"})
ROUGE, BLEU, ENCRE, GRIS, PEAU, COEUR = "#b5502e", "#1478b4", "#22211f", "#5d5c57", "#dd8a66", "#ecdcc0"
z1 = C["couronne"][1]; De = lambda z: C["D_socle"] if z < z1 else C["D_bas"] + (C["D_haut"] - C["D_bas"]) * (z - z1) / (C["tete"] - z1)
cm = lambda x: f"{100 * x:.0f} cm"; nb = lambda x, d=2: f"{x:.{d}f}".replace(".", ",")
fig = plt.figure(figsize=(6.8, 7.3))

# --- Coupe entière, à l'échelle
a = fig.add_axes([0, 0, .5, 1]); a.set_xlim(-7.6, 9.6); a.set_ylim(-2.2, 36.6); a.axis("off"); a.set_aspect("equal", anchor="W")
P = C["parois"]; bornes = [*[z for z, _ in P], C["tete"]]
for (z, e), h in zip(P, bornes[1:]):
    b, t = De(z) / 2, De(h - 1e-6) / 2
    for s in (-1, 1):
        a.add_patch(Polygon([(s * b, z), (s * (b - e), z), (s * (t - e), h), (s * t, h)], fc=COEUR, ec=ENCRE, lw=.5)); p = min(.22, e)
        a.add_patch(Polygon([(s * b, z), (s * (b - p), z), (s * (t - p), h), (s * t, h)], fc=PEAU, ec="none"))
    m = (z + h) / 2; a.plot([De(m) / 2 - e / 2, 3.2], [m, m], color=GRIS, lw=.5); a.text(3.35, m, f"paroi {cm(e)}" + " (supposé)", va="center", color=ENCRE)
c0, c1 = C["couronne"]
for s in (-1, 1): a.add_patch(Polygon([(s * C["D_socle"] / 2, c0), (s * C["D_couronne"] / 2, c0 + .5), (s * C["D_couronne"] / 2, c1), (s * C["D_socle"] / 2, c1)], fc=PEAU, ec=ENCRE, lw=.5))
z0, z2 = C["arche"]; d = De((z0 + z2) / 2) / 2; a.add_patch(Rectangle((d - .58, z0), .6, z2 - z0, fc="white", ec=ROUGE, lw=.9, hatch="////")); a.plot([d, 3.2], [z0 + .4, 5.1], color=ROUGE, lw=.5); a.text(3.35, 5.1, "ancienne entrée des fumées, murée", color=ROUGE, va="center", fontsize=7.5)
t = C["D_haut"] / 2; a.add_patch(Polygon([(-t, C["tete"]), (t, C["tete"]), (t * .72, C["chapeau"]), (-t * .72, C["chapeau"])], fc="#d9dde0", ec=ENCRE, lw=.5)); a.text(3.35, 34.8, "chapeau métallique", va="center", color=GRIS, fontsize=7.5)
a.plot([-7.4, 6], [0, 0], color=ENCRE, lw=1.2); a.add_patch(Polygon([(-2.6, 0), (2.6, 0), (3.1, -1.7), (-3.1, -1.7)], fc="#e6e6e3", ec=GRIS, lw=.6, ls="--")); a.text(0, -.85, "fondation inconnue", ha="center", va="center", color=GRIS, fontsize=7.5)
def cote(x, y0, y1, s): a.annotate("", (x, y1), (x, y0), arrowprops=dict(arrowstyle="<|-|>", lw=.7, color=ENCRE, shrinkA=0, shrinkB=0, mutation_scale=6)); a.text(x - .25, (y0 + y1) / 2, s, rotation=90, ha="right", va="center")
cote(-6.4, 0, C["chapeau"], f"{C['chapeau']} m"); cote(-4.2, 0, z1, f"{nb(z1, 1)} m")
for z, D in ((C["tete"], C["D_haut"]), (z1 + 3.2, De(z1 + 3.2)), (1.3, C["D_socle"])):
    a.annotate("", (-D / 2, z), (D / 2, z), arrowprops=dict(arrowstyle="<|-|>", lw=.7, color=BLEU, shrinkA=0, shrinkB=0, mutation_scale=5)); a.text(-D / 2 - .2, z, f"Ø {nb(D, 1)}", ha="right", va="center", color=BLEU, fontsize=7.5)
for z in C["reprises"]: a.plot([-De(z) / 2 - .5, -De(z) / 2], [z, z], color=GRIS, lw=.6); a.text(-De(z) / 2 - .6, z, "brique plus\nrouge au-dessus", ha="right", va="center", color=GRIS, fontsize=7)

# --- Trois parois de 45 cm, brique par brique
def paroi(y, titre, texte, rangs, trait):
    b = fig.add_axes([.53, y, .46, .285]); b.set_xlim(-.05, 1.12); b.set_ylim(-.07, .76); b.axis("off"); b.set_aspect("equal", anchor="NW")
    for i in range(8):
        x = .45
        for l, peau in rangs[i % 2]: b.add_patch(Rectangle((x - l + .004, i * .075 + .004), l - .008, .067, fc=PEAU if peau else COEUR, ec=ENCRE, lw=.5)); x -= l
    if trait: b.plot([trait, trait], [-.02, .62], color=ROUGE, lw=2)
    b.text(0, .69, titre, fontweight="bold"); b.text(.53, .3, texte, va="center", fontsize=7.5, linespacing=1.35); b.text(-.01, -.05, "dedans", fontsize=7, color=GRIS); b.text(.45, -.05, "dehors", fontsize=7, color=GRIS, ha="right")
q, h = .225, .1125
paroi(.68, "1. Peau de 22 cm, sans lien", "Chaque boutisse s'arrête\nau même endroit. Le joint\nvertical est continu (rouge) :\ndeux anneaux côte à côte.", [[(q, 1), (q, 0)], [(q, 1), (h, 0), (h, 0)]], .225)
paroi(.36, "2. Peau de 11 cm, en demi-briques", "Même aspect vu de dehors.\nLa peau est deux fois plus\nmince : à efforts égaux, elle\nest quatre fois plus tirée.", [[(h, 1), (q, 0), (h, 0)], [(h, 1), (h, 0), (q, 0)]], .3375)
paroi(.04, "3. Peau liée", "Une assise sur deux commence\npar une demi-brique. Le joint\nse décale : la brique suivante\ncoud les couches.", [[(q, 1), (q, 0)], [(h, 1), (q, 0), (h, 0)]], None)
fig.savefig(ICI / "images/coupe.svg", metadata={"Date": None}); plt.close(fig)

# --- Le sol cède d'un côté : ce que porte le pied, sans vent puis sous la tempête
T = {x["p"]: x for x in json.loads((ICI / "donnees/photo_calcules.json").read_text(encoding="utf-8"))["tassement"]}; x0, x2 = T[0], T[.02]; ech = 1.9
fig, axes = plt.subplots(1, 3, figsize=(6.8, 2.35)); fig.subplots_adjust(0, 0, 1, 1, .02)
for a, (titre, sous, incl, g, d, c, vent) in zip(axes, (("Droite, sans vent", "même pression partout", 0, x0["serre"], x0["serre"], 1, 0), ("Le sol a cédé à droite", "tous les jours, sans vent", 5, x2["desserre"], x2["serre"], 1, 0), ("Puis vient le grand vent", "la gauche décolle, la droite se serre", 5, 0, x2["tempete"], x2["part"], 1))):
    a.set_xlim(-2.1, 2.1); a.set_ylim(-1.3, 1.8); a.set_aspect("equal"); a.axis("off"); a.text(0, 1.62, titre, ha="center", fontweight="bold"); a.text(0, 1.43, sous, ha="center", color=GRIS, fontsize=7.5)
    tr = matplotlib.transforms.Affine2D().rotate_deg_around(0, 0, -incl) + a.transData
    a.add_patch(Polygon([(-.5, 0), (.5, 0), (.24, 1.3), (-.24, 1.3)], fc=PEAU, ec=ENCRE, lw=.6, transform=tr)); a.add_patch(Rectangle((-.8, -.16), 1.6, .16, fc="#cfcfca", ec=ENCRE, lw=.6, transform=tr))
    u = .08 if incl else 0; a.plot([-2, -.85], [u - .1, u - .1], color=GRIS, lw=.8); a.plot([.85, 2], [u - .1, u - .1], color=GRIS, lw=.8)
    X = -.5 + 1 - c; a.add_patch(Polygon([(X, -.4), (.5, -.4), (.5, -.4 - ech * d * .8), (X, -.4 - ech * g * .8)], fc=BLEU, alpha=.35, ec="none")); a.plot([-.5, .5], [-.4, -.4], color=ENCRE, lw=.8)
    if c < 1: a.plot([-.5, X], [-.4, -.4], color=ROUGE, lw=2.4); a.text(-.58, -.5, "joint\nouvert", ha="right", va="center", color=ROUGE, fontsize=7.5)
    else: a.text(-.58, -.55, f"{nb(g)} MPa", ha="right", va="center", fontsize=7.5)
    a.text(.58, -.55, f"{nb(d)} MPa", ha="left", va="center", fontsize=7.5)
    if vent:
        for y in (.45, .8, 1.15): a.annotate("", (-.5, y), (-1.3, y), arrowprops=dict(arrowstyle="-|>", color=BLEU, lw=1.3, shrinkA=0, shrinkB=0))
fig.savefig(ICI / "images/penche.svg", metadata={"Date": None}); print("OK images/coupe.svg, images/penche.svg")
