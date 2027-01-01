"""cotes_theorie.py — pose les cotes, les charges et les diagrammes sur les vues Rhino des notes théoriques (croquis_theorie.py). Chaque nombre vient des fichiers de calcul des notes ou est recalculé ici.
Écrit images/croquis_<nom>.svg dans le dossier de la note. Contrôle : le contour de chaque image doit tomber là où le modèle le prévoit, à 0,4 % près ; sinon une cote serait fausse et rien n'est écrit."""
import json
import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib import font_manager as fm
from matplotlib.patches import Arc, Polygon, Rectangle
from PIL import Image

PROJET = Path(__file__).resolve().parents[2]
VUES, MUR, PY = PROJET / "travail/croquis_theorie", PROJET / "travail/note_theorie_maconnerie", PROJET / "travail/note_calcul-structure_python"
sys.dont_write_bytecode = True
sys.path.insert(0, str(PY / "exemples"))
from continue_ import poutre_continue
from poutre import Poutre, verifier

for f in (PROJET / "travail/assets/fonts").glob("SourceSans3-*.ttf"): fm.fontManager.addfont(f)
plt.rcParams.update({"font.family": "Source Sans 3", "font.size": 8, "svg.hashsalt": "calcdiag", "mathtext.fontset": "custom", "mathtext.it": "Source Sans 3:italic", "mathtext.rm": "Source Sans 3"})
ROUGE, BLEU, ENCRE, GRIS = "#b5502e", "#1478b4", "#22211f", "#5d5c57"
ANCRES = json.loads((VUES / "ancres.json").read_text(encoding="utf-8"))
R = json.loads((MUR / "donnees/resultats_calcules.json").read_text(encoding="utf-8")); S = json.loads((MUR / "donnees/site_calcules.json").read_text(encoding="utf-8")); P = json.loads((PY / "donnees/resultats_calcules.json").read_text(encoding="utf-8"))
COL, LARGE = 3.25, 6.8
n = lambda x, d=1: f"{x:,.{d}f}".replace(",", "\u202f").replace(".", ",").replace("-", "−")


class Dessin:
    """Repère en mètres, origine au coin haut gauche de la vue, y vers le haut. marges : gauche, droite, haut, bas, en mètres"""
    def __init__(self, nom, larg, marges):
        d = ANCRES[nom]; im = Image.open(VUES / f"{nom}.png").convert("RGBA"); self.nom, self.L, self.K = nom, *d["metres"]
        a = np.asarray(im)[:, :, 3] > 128; x, y = np.where(a.any(0))[0], np.where(a.any(1))[0]; vu = [x[0] / a.shape[1], y[0] / a.shape[0], (x[-1] + 1) / a.shape[1], (y[-1] + 1) / a.shape[0]]
        ecart = max(abs(p - q) for p, q in zip(vu, d["bornes"]))
        if ecart > .004: raise SystemExit(f"{nom} : vue et modèle décalés de {100 * ecart:.2f} %, vu {vu}, prévu {d['bornes']}")
        g, dr, h, b = marges; self.x0, self.x1, self.y0, self.y1 = -g, self.L + dr, -self.K - b, h
        self.fig = plt.figure(figsize=(larg, larg * (self.y1 - self.y0) / (self.x1 - self.x0))); self.a = self.fig.add_axes([0, 0, 1, 1]); self.a.axis("off")
        pouce = (self.x1 - self.x0) / larg; self.pt = pouce / 72                   # un point typographique, en mètres du dessin
        px = int(self.L / pouce * 330)                                                                   # 330 points par pouce imprimé, pas plus
        if im.width > px: im = im.resize((px, round(px * im.height / im.width)), Image.LANCZOS)
        fond = Image.new("RGBA", im.size, "white"); fond.alpha_composite(im); fond = fond.convert("RGB").quantize(160, dither=Image.Dither.NONE).convert("RGB")
        self.a.imshow(np.asarray(fond), extent=(0, self.L, -self.K, 0), interpolation="none", zorder=0); self.a.set_xlim(self.x0, self.x1); self.a.set_ylim(self.y0, self.y1); self.a.set_aspect("equal")
    def p(self, k): x, y = ANCRES[self.nom]["ancres"][k]; return np.array([x * self.L, -y * self.K])
    def t(self, x, y, s, **k):
        k = {"ha": "center", "va": "center", "color": ENCRE, **k}; fond = k.pop("fond", False)
        return self.a.text(x, y, s, zorder=6, bbox=dict(fc="white", ec="none", pad=.8, alpha=.85) if fond else None, **k)
    def fl(self, x1, y1, x2, y2, c=ROUGE, e=1.6): self.a.annotate("", (x2, y2), (x1, y1), zorder=5, arrowprops=dict(arrowstyle="-|>", color=c, lw=e, shrinkA=0, shrinkB=0, mutation_scale=9))
    def li(self, xs, ys, c=ENCRE, e=.8, **k): self.a.plot(xs, ys, color=c, lw=e, zorder=k.pop("z", 4), solid_capstyle="butt", **k)
    def cote(self, a, b, d, s, pos=None, **k):
        """Cote entre deux points, décalée du vecteur d (en points typographiques)"""
        a, b, d = np.array(a), np.array(b), np.array(d) * self.pt; u = d / np.hypot(*d); A, B = a + d, b + d
        for q, Q in ((a, A), (b, B)): self.li([q[0] + 2 * self.pt * u[0], Q[0] + 2 * self.pt * u[0]], [q[1] + 2 * self.pt * u[1], Q[1] + 2 * self.pt * u[1]], ENCRE, .6)
        serre = np.hypot(*(B - A)) < 16 * self.pt; v = (B - A) / np.hypot(*(B - A)) * 9 * self.pt
        if serre: self.fl(*(A - v), *A, ENCRE, .7); self.fl(*(B + v), *B, ENCRE, .7)
        else: self.a.annotate("", B, A, zorder=5, arrowprops=dict(arrowstyle="<|-|>", color=ENCRE, lw=.8, shrinkA=0, shrinkB=0, mutation_scale=6))
        m = (A + B) / 2 + (u * 6 * self.pt if pos is None else np.array(pos) * self.pt); self.t(*m, s, **{"fontsize": 7.5, **k})
    def diagramme(self, xs, v, y0, ech, c, titre, x0t):
        """Courbe v(x) tracée depuis la ligne y0 ; ech : mètres de dessin par unité, positif vers le haut"""
        xs, v = np.array(xs), np.array(v); self.a.fill_between(xs, y0, y0 + v * ech, color=c, alpha=.18, lw=0, zorder=2); self.li(xs, y0 + v * ech, c, 1.8); self.li([xs[0], xs[-1]], [y0, y0], ENCRE, .8); self.t(x0t, y0, titre, ha="right", color=GRIS)
    def fin(self, note): self.fig.savefig(note / f"images/croquis_{self.nom}.svg", metadata={"Date": None}, dpi=330); plt.close(self.fig)


def chutes():
    d = Dessin("chutes", LARGE, (.35, 1.1, .42, .25)); pi, g, h, s0 = (d.p(k) for k in ("pivot", "g1", "h1", "sol1"))
    d.fl(g[0], g[1], g[0], g[1] - .62); d.li([g[0]] * 2, [g[1] - .6, s0[1]], ROUGE, .8, ls=(0, (4, 3))); d.t(g[0] - .05, g[1] - .3, "P", color=ROUGE, ha="right", fontweight="bold"); d.a.plot(*g, "o", color=ROUGE, ms=4, zorder=6); d.a.plot(*pi, "o", mfc="white", mec=ENCRE, ms=6, zorder=6)
    d.li([pi[0] + .08, pi[0] + .5], [pi[1] + .02, pi[1] + .35], GRIS, .6); d.t(pi[0] + .52, pi[1] + .42, "il pivote\nsur cette arête", ha="left", color=GRIS)
    d.t(h[0] + .35, h[1] + .32, "Stabilité", fontweight="bold", fontsize=9.5); d.t(h[0] + .42, h[1] - .55, f"Il tombe dès que P passe l'arête :\npente de {n(100 * .5 / 2.5, 0)} cm par mètre", ha="left", va="top")
    q0, q1, b = d.p("p0"), d.p("p1"), d.p("b2"); m = d.p("h2")
    for x in (-.17, 0, .17): d.fl(m[0] + x, m[1] + .38, m[0] + x, m[1] + .06)
    d.t(m[0] + .25, m[1] + .3, "N", color=ROUGE, ha="left", fontweight="bold"); d.t(m[0] + .95, h[1] + .32, "Résistance", fontweight="bold", fontsize=9.5)
    e = d.p("eclat"); d.li([e[0] + .03, e[0] + .25], [e[1], e[1] + .1], GRIS, .6); d.t(e[0] + .28, e[1] + .1, "les blocs se fendent\ndebout, puis s'écrasent", ha="left"); d.cote((q0[0], b[1]), q0, (-16, 0), "2,50 m", (-5, 0), rotation=90); d.cote(q0, q1, (0, -18), "50 cm", (0, -7)); d.fin(MUR)


def appui():
    I, t = S["mur"]["I"], S["mur"]["tete"]; d = Dessin("appui", LARGE, (1.0, 1.15, .3, .2)); g, dr, gz, ar, fo, ti = (d.p(k) for k in ("g", "d", "gz", "arete", "fond", "tiers")); u = (dr - g) / .5
    a0, a1 = d.p("axe0"), d.p("axe1"); d.li(*zip(a0 - (0, .12), a1 + (0, .1)), ENCRE, .8, ls=(0, (10, 3, 2, 3)))
    d.cote(g, dr, (0, -14), f"t = {n(100 * I['t'], 0)} cm", (0, -7)); d.fl(a1[0], a1[1] + .36, a1[0], a1[1] + .04, BLEU, 2); d.t(a1[0] - .06, a1[1] + .24, f"venant d'en haut, dans l'axe :\n{n(1.35 * I['NGs'] + 1.5 * I['NQs'])} kN/m", ha="right", color=BLEU)
    R0 = R["arete"]["R"]; d.fl(ti[0], ti[1] + .30, ti[0], ti[1] + .01); d.li([ti[0], ti[0] + .32], [ti[1] + .3, ti[1] + .5], ROUGE, .7); d.t(ti[0] + .34, ti[1] + .52, f"plancher : {n(R0)} kN/m", color=ROUGE, ha="left", fond=True)
    ax = d.p("axe0") + (d.p("arete") - d.p("d")); d.cote(ax, ti, (0, -24), f"$e_f$ = {n(100 * S['mur']['ef'])} cm", (-34, -9), color=ROUGE, fond=True); d.cote(fo, ar, (0, -52), f"appui a = {n(100 * I['a'], 0)} cm", (0, -8), fond=True)
    d.t(d.L + .05, -d.K * .2, "Ce que la charge fait au mur", ha="left", fontweight="bold"); d.t(d.L + .05, -d.K * .25, f"M = R $e_f$ = {n(R0 * S['mur']['ef'], 2)} kN·m/m\nN = {n(t['NEd'])} kN/m\n\ne = M / N + défaut de pose\n   = {n(100 * R0 * S['mur']['ef'] / t['NEd'])} + {n(100 * S['mur']['einit'])} = {n(100 * t['e'])} cm\n\nΦ = 1 − 2 e / t = {n(t['phi'], 2)}", ha="left", va="top", linespacing=1.35); d.fin(MUR)


def arete():
    D = R["arete"]["dalle"]; xc = D["plein"]; d = Dessin("arete", LARGE, (.42, .3, .1, .16)); ar, x, a0, a1, g, dr = (d.p(k) for k in ("arete", "xc", "axe0", "axe1", "g", "d")); S_ = ar[1] - .2
    d.li([a0[0]] * 2, [a0[1] - .05, a1[1] + .05], ENCRE, .8, ls=(0, (10, 3, 2, 3))); d.a.add_patch(Rectangle((x[0], ar[1] - .13), xc, .13, fc=ROUGE, ec="none", alpha=.9, zorder=4))
    m = (x[0] + ar[0]) / 2; d.fl(m, ar[1] + .33, m, ar[1] + .005); d.t(m - .015, ar[1] + .27, f"R = {n(R['arete']['R'])} kN/m", color=ROUGE, ha="right", fond=True); d.cote((a0[0], ar[1] - .13), (m, ar[1] - .13), (0, -12), f"$e_f$ = {n(100 * (.25 - xc / 2))} cm", (0, -8), color=ROUGE, fond=True)
    d.li([ar[0], ar[0] + .09], [ar[1] - .07, ar[1] - .12], ROUGE, .7); d.t(ar[0] + .1, ar[1] - .14, f"arête écrasée à $f_d$ = {n(S['mur']['fd'], 2)} MPa\nsur $x_c$ = R / $f_d$ = {n(100 * xc)} cm (à l'échelle)", ha="left", va="top", color=ROUGE)
    f, F0 = d.p("arriere"), d.p("face")[0]; d.li([f[0] + .004, F0 - .1], [f[1] - .018, ar[1] - .2], GRIS, .6); d.t(F0 - .11, ar[1] - .2, "l'arrière de la\ndalle se soulève", ha="right", color=GRIS)
    F = d.p("face"); d.li([F[0], F[0] - .1], [F[1], F[1]], GRIS, .6); d.t(F[0] - .11, F[1], "une fissure peut\ns'ouvrir ici", ha="right", color=GRIS); d.cote(g, dr, (0, -10), "t = 50 cm", (0, -7)); q = d.p("dalle"); d.t(q[0] - .05, q[1] - .11, "dalle fléchie à L/300", fontweight="bold", rotation=-7.3); d.fin(MUR)


def flambe():
    d = Dessin("flambe", LARGE, (1.15, 4.3, .55, .2)); H0, H1, D0, C = d.p("pied"), d.p("tete"), d.p("droit"), d.p("charge"); w = np.array([d.p(f"w{i}") for i in range(29)]); e = C[0] - H1[0]
    d.fl(C[0], C[1] + .6, C[0], C[1] + .2); d.t(C[0] + .06, C[1] + .48, "N, au bord du mur", ha="left", color=ROUGE); d.li([H0[0], H1[0]], [H0[1], H1[1]], ENCRE, .8, ls=(0, (8, 3, 2, 3))); d.cote((d.p("g")[0], H0[1]), (d.p("g")[0], H1[1]), (-62, 0), "h = 2,80 m", (-6, 0), rotation=90)
    v = d.p("bord"); d.li([v[0], v[0] + .28], [v[1], v[1]], GRIS, .6); d.t(v[0] + .3, v[1], "bord serré", ha="left", color=GRIS); v = d.p("ventre"); d.li([v[0], v[0] - .15], [v[1]] * 2, GRIS, .6); d.t(v[0] - .17, v[1], "joints\nouverts", ha="right", color=GRIS)
    X, z = d.L + .55, w[:, 1]; W = H0[0] - w[:, 0]                          # schémas alignés en hauteur sur le mur
    def poteau(x, s): d.li([x, x], [H0[1], H1[1]], GRIS, .7, ls=(0, (4, 3))); d.a.plot([x] * 2, [H0[1], H1[1]], "o", mfc="white", mec=ENCRE, ms=5, zorder=6); d.t(x, H1[1] + .46, s, fontweight="bold")
    poteau(X, "Schéma"); d.li([X, X], [H0[1], H1[1]], ENCRE, 1.8)
    for y, s in ((H1[1], 1), (H0[1], -1)): d.li([X, X + 2 * e], [y, y], ENCRE, 1.8); d.fl(X + 2 * e, y + s * .32, X + 2 * e, y + s * .01)
    d.t(X + 2 * e + .06, H1[1] + .2, "N", color=ROUGE, ha="left"); d.t(X + e, H1[1] - .1, "e", color=GRIS)
    x = X + 1.35; poteau(x, "Déformée"); d.li(x - 2.2 * W, z, BLEU, 1.8); d.cote((x - 2.2 * W[14], z[14]), (x, z[14]), (0, .01), "w", (0, 7))
    x = X + 2.55; poteau(x, "Moment"); ech = 1.9; d.a.fill_betweenx(z, x, x - ech * e, color=GRIS, alpha=.25, lw=0); d.a.fill_betweenx(z, x - ech * e, x - ech * (e + W), color=ROUGE, alpha=.3, lw=0); d.li(x - ech * (e + W), z, ROUGE, 1.8); d.li([x - ech * e] * 2, [z[0], z[-1]], GRIS, .8); d.t(x + .08, z[21], "N e, dès la pose", ha="left", color=GRIS); d.t(x + .08, z[14], "+ N w, parce qu'il plie", ha="left", color=ROUGE); d.t(x + .08, z[9], "w augmente N w,\nqui augmente w", ha="left", va="top"); d.fin(MUR)


def contrevent():
    x = R["ex55"]; d = Dessin("contrevent", LARGE, (1.0, 1.0, .5, .68)); p0, p1, h0, N, Vb, R_, lc = (d.p(k) for k in ("pied0", "pied1", "h0", "N", "Vb", "R", "lc"))
    d.fl(Vb[0] - .75, Vb[1], Vb[0] - .03, Vb[1], ROUGE, 2); d.t(Vb[0] - .45, Vb[1] + .15, "V = 16 kN", color=ROUGE); d.fl(N[0], N[1] + .42, N[0], N[1] + .02, BLEU, 2); d.t(N[0] + .08, N[1] + .3, "N = 60 kN", ha="left", color=BLEU)
    d.fl(R_[0], R_[1] - .52, R_[0], R_[1] - .06); d.a.add_patch(Rectangle((lc[0], p1[1] - .30), p1[0] - lc[0], .24, fc=ROUGE, alpha=.35, lw=0, zorder=4)); d.cote((lc[0], p1[1] - .3), (p1[0], p1[1] - .3), (0, -14), f"longueur comprimée\n{n(x['lc'], 2)} m", (98, 4), color=ROUGE); d.cote(p0, (R_[0], p0[1]), (0, -44), f"$e_a$ = {n(x['ea'], 2)} m", (0, -8))
    d.cote((p0[0], h0[1]), p0, (-20, 0), "2,75 m", (-6, 0), rotation=90); d.cote(h0, d.p("h1"), (0, -30), "3,00 m", (0, 7), fond=True); m = (h0 + p1) / 2; d.t(d.L + .02, m[1] + .35, "La fissure suit les joints,\nle long de la diagonale\ncomprimée.", ha="left", color=GRIS); d.fin(MUR)


def voute():
    x = R["voute"]; d = Dessin("voute", LARGE, (.35, .35, .1, .42)); g, c, r = d.p("g2"), d.p("cle"), d.p("d2"); k = math.sin(math.radians(62)); q = np.linspace(0, 1, 60); y = g[1] + (c[1] - g[1]) * 4 * q * (1 - q)
    d.li(g[0] + (r[0] - g[0]) * q, y, "#fff", 4.5); d.li(g[0] + (r[0] - g[0]) * q, y, ROUGE, 2.4, z=5)
    for p in (g, c, r): d.a.plot(*p, "o", mfc="white", mec=ROUGE, mew=1.4, ms=6.5, zorder=7)
    for p, s in ((g, -1), (r, 1)): d.fl(p[0] + s * .28, p[1], p[0] + s * .02, p[1], ROUGE, 2); d.t(p[0] + s * .15, p[1] + .07, f"{n(x['Nad'], 0)} kN/m", color=ROUGE, fontsize=7.5)
    bas = -d.K
    for f in np.linspace(.06, .94, 12): X = g[0] + (r[0] - g[0]) * f; d.fl(X, bas - .2, X, bas - .02, BLEU, 1.2)
    d.li([g[0], r[0]], [bas - .2] * 2, BLEU, 1.2); d.t((g[0] + r[0]) / 2, bas - .29, f"vent ou terres : jusqu'à q = {n(x['q'])} kN/m²", color=BLEU); d.cote((c[0], g[1]), c, (.01, 0), "r = 0,9 t", (24, 2), fond=True); d.li([g[0], r[0]], [g[1]] * 2, GRIS, .6, ls=(0, (4, 3))); d.cote((g[0], bas + .1), (r[0], bas + .1), (0, -2), "l = 2,80 m", (0, 7), fond=True); d.fin(MUR)


def arc():
    a = R["anneau"]; d = Dessin("arc", LARGE, (.75, .75, .55, .1)); K, B, G, C0 = (d.p(k) for k in ("cle", "reinD", "reinG", "cle0"))
    for p in (K, B, G): d.a.plot(*p, "o", mfc="white", mec=ROUGE, mew=1.5, ms=7, zorder=7)
    for s, k in ((1, "bd"), (-1, "bg")): p = d.p(k); d.fl(p[0] + s * .05, p[1], p[0] + s * .6, p[1], ROUGE, 2); d.t(p[0] + s * .33, p[1] + .16, "10 cm", color=ROUGE)
    dz = ANCRES["arc"]["ancres"]["_dcle"]; d.li([K[0] - .5, K[0] + .5], [C0[1]] * 2, GRIS, .7, ls=(0, (4, 3))); d.t(K[0], C0[1] + .32, f"la clé descend de {n(100 * dz, 0)} cm", ha="center"); d.fl(K[0] + .42, C0[1] + .2, K[0] + .42, K[1] + .02, GRIS, .9)
    d.li([K[0], K[0]], [K[1] - .38, K[1] - .62], GRIS, .6); d.t(K[0], K[1] - .72, "fissure ouverte\ndessous", va="top"); d.li([B[0] + .30, B[0] + .62], [B[1] + .2, B[1] + .42], GRIS, .6); d.t(B[0] + .65, B[1] + .5, "fissure ouverte\ndessus", ha="left")
    o = d.p("centre"); rot = a["mini"]["rotule"]; d.li([o[0], o[0]], [o[1], o[1] + .75], GRIS, .6, ls=(0, (4, 3))); u = B - o; d.li([o[0], B[0]], [o[1], B[1]], GRIS, .6, ls=(0, (4, 3))); an = math.degrees(math.atan2(u[0], u[1])); d.a.add_patch(Arc(o, 1, 1, theta1=90 - an, theta2=90, color=GRIS, lw=.8, zorder=4)); d.t(o[0] + .27, o[1] + .62, f"{n(rot, 0)}°", color=GRIS)
    d.t(o[0], o[1] - .2, f"Poussée : {n(100 * a['mini']['H_sur_poids'], 0)} % du poids, la plus faible possible", color=ROUGE); d.fin(MUR)


def double():
    d = Dessin("double", COL, (.55, .75, .5, .32)); g, a, b, r = (d.p(k) for k in "gabd"); hg, ha, hb, hd = (d.p(k) for k in ("hg", "ha", "hb", "hd"))
    for p, q in ((hg, ha), (hb, hd)): m = (p + q) / 2; d.fl(m[0], m[1] + .42, m[0], m[1] + .07)
    d.t((ha[0] + hb[0]) / 2, hg[1] + .33, "N", color=ROUGE); y = -d.K
    for p, q, s in ((g, a, "20"), (a, b, "10"), (b, r, "20")): d.cote((p[0], y), (q[0], y), (0, -9), s, (0, -7))
    v = d.p("ventre"); d.li([v[0], v[0] - .15], [v[1]] * 2, GRIS, .6); d.t(v[0] - .17, v[1], "ventre", ha="right"); v = d.p("vide"); d.li([v[0] + .0, r[0] + .2], [v[1] + .25, v[1] + .25], GRIS, .6); d.t(r[0] + .22, v[1] + .25, "vide : cela\nsonne creux", ha="left"); d.t(r[0] + .22, v[1] - .75, "le remplissage\ndescend et\npousse", ha="left"); d.fin(MUR)


def poutre():
    L, g, q = 4.5, 1.5, 3; p = 1.35 * g + 1.5 * q; V, M = p * L / 2, p * L * L / 8; f = P["poutre"]["4.5"]["Flèche, L/250"] * L / 250 * 1000; d = Dessin("poutre", LARGE, (.75, .25, .5, 2.35)); a, b, h = d.p("g"), d.p("d"), d.p("hg"); x = np.linspace(0, L, 121); X = a[0] + x
    for u in np.linspace(0, L, 19): d.fl(a[0] + u, h[1] + .33, a[0] + u, h[1] + .07, ROUGE, .9)
    d.li([a[0], b[0]], [h[1] + .33] * 2, ROUGE, .9); d.t((a[0] + b[0]) / 2, h[1] + .43, f"{n(p, 2)} kN/m  =  1,35 × {n(g)} + 1,5 × {n(q)}", color=ROUGE)
    for u in (a, b): d.li([u[0]] * 2, [u[1] - .45, d.y0 + .1], GRIS, .5, ls=(0, (3, 3)), z=1); d.fl(u[0], u[1] - .48, u[0], u[1] - .04, BLEU, 1.8); d.t(u[0] + (.07 if u is a else -.07), u[1] - .3, f"{n(V)} kN", ha="left" if u is a else "right", color=BLEU, fond=True)
    d.cote((a[0], a[1] - .25), (b[0], a[1] - .25), (0, -14), "portée 4,50 m, d'axe en axe des appuis", (0, 7)); d.t((a[0] + b[0]) / 2, (a[1] + h[1]) / 2, "bois C18, 20 × 22 cm")
    y = -d.K - .38; d.diagramme(X, V * (1 - 2 * x / L), y, .27 / V, BLEU, "Effort\ntranchant", a[0] - .1); d.t(a[0] + .12, y + .32, f"{n(V)} kN", ha="left"); d.t(b[0] - .12, y - .32, f"−{n(V)} kN", ha="right")
    y -= .62; d.diagramme(X, -p * x * (L - x) / 2, y, .5 / M, ROUGE, "Moment", a[0] - .1); d.t((a[0] + b[0]) / 2, y - .32, f"{n(M)} kN·m"); y -= .82; u = x / L; w = 16 / 5 * (u - 2 * u ** 3 + u ** 4); d.li(X, y - .34 * w, ENCRE, 1.8); d.li([a[0], b[0]], [y, y], GRIS, .7, ls=(0, (4, 3))); d.t(a[0] - .1, y, "Flèche", ha="right", color=GRIS); d.t((a[0] + b[0]) / 2, y - .15, f"{n(f, 0)} mm, fluage compris ; limite L/250 = {n(L / 250 * 1000, 0)} mm"); d.fin(PY)


def renfort():
    """Élévation de la vue Rhino ; à droite, la coupe, cinq fois plus grande"""
    K = P["renfort"]; L, z = 5.5, 4.6; d = Dessin("renfort", LARGE, (.15, 3.0, .75, .3)); a, b, h = d.p("g"), d.p("d"), d.p("hg"); u = d.p("bg")
    for x in np.linspace(0, L, 21): d.fl(a[0] + x, h[1] + .42, a[0] + x, h[1] + .07, ROUGE, .9)
    d.li([a[0], b[0]], [h[1] + .42] * 2, ROUGE, .9); d.t((a[0] + b[0]) / 2, h[1] + .55, f"{n(K['charge'], 2)} kN/m, charges majorées, poids du profilé compris", color=ROUGE)
    d.cote((a[0], u[1]), (b[0], u[1]), (0, -12), "portée 5,50 m", (0, -7)); d.t((a[0] + b[0]) / 2, (a[1] + h[1]) / 2, "la poutre en bois, 20 × 22 cm")
    d.li([a[0] + 3.9, a[0] + 3.9], [(a[1] + u[1]) / 2, u[1] - .62], GRIS, .6); d.t(a[0] + 3.9, u[1] - .72, f"le profilé ajouté dessous, {K['choisi']['nom']}", color=GRIS)
    X, Y = d.L + .75, -d.K * .5; B, H, tw, tf = .14 * z, .133 * z, .0055 * z, .0085 * z
    d.a.add_patch(Rectangle((X - .1 * z, Y), .2 * z, .22 * z, fc="#e0bd85", ec=ENCRE, lw=.7)); d.a.add_patch(Polygon([(X - B / 2, Y), (X + B / 2, Y), (X + B / 2, Y - tf), (X + tw / 2, Y - tf), (X + tw / 2, Y - H + tf), (X + B / 2, Y - H + tf), (X + B / 2, Y - H), (X - B / 2, Y - H), (X - B / 2, Y - H + tf), (X - tw / 2, Y - H + tf), (X - tw / 2, Y - tf), (X - B / 2, Y - tf)], fc="#85a3c2", ec=ENCRE, lw=.7))
    d.t(X, Y + .22 * z + .16, "Coupe", fontweight="bold"); pc = lambda v: f"{100 * v:.0f} %"; x = X + .1 * z + .1
    d.t(x, Y + .11 * z, f"le bois porte {pc(1 - K['part_acier'])},\npuis {pc(1 - K['part_acier_fluage'])} avec le temps", ha="left", fontsize=7.5); d.t(x, Y - H / 2, f"l'acier porte {pc(K['part_acier'])},\npuis {pc(K['part_acier_fluage'])}", ha="left", fontsize=7.5, color=BLEU); d.fin(PY)


def continue_():
    T, q = [4, 5, 4], 10; M, Re = poutre_continue(T, [q] * 3, 8_000); d = Dessin("continue", LARGE, (1.5, .4, 1.3, 4.9)); A = [d.p(f"a{i}") for i in range(4)]; h = d.p("h0"); xs, V, m, iso, x0 = [], [], [], [], 0
    for i, l in enumerate(T): x = np.linspace(0, l, 80); v0 = q * l / 2 + (M[i + 1] - M[i]) / l; xs += list(A[0][0] + x0 + x); V += list(v0 - q * x); m += list(M[i] + v0 * x - q * x * x / 2); x0 += l
    for u in np.linspace(0, 13, 40): d.fl(A[0][0] + u, h[1] + .75, A[0][0] + u, h[1] + .15, ROUGE, .8)
    d.li([A[0][0], A[3][0]], [h[1] + .75] * 2, ROUGE, .8); d.t((A[0][0] + A[3][0]) / 2, h[1] + 1.02, "10 kN/m", color=ROUGE)
    for i, u in enumerate(A): d.li([u[0]] * 2, [-d.K, d.y0 + .15], GRIS, .5, ls=(0, (3, 3)), z=1); d.fl(u[0], u[1] - 1.3, u[0], u[1] - .1, BLEU, 1.8); d.t(u[0] + (.22 if i < 3 else -.22), u[1] - .95, f"{n(Re[i])} kN", ha="left" if i < 3 else "right", color=BLEU, fond=True)
    for i, l in enumerate(T): d.cote((A[i][0], A[i][1]), (A[i + 1][0], A[i][1]), (0, -8), f"{l},00 m", (0, -6.5), fond=True)
    y = -d.K - 1.15; e = .85 / max(np.abs(V)); d.diagramme(xs, V, y, e, BLEU, "Effort\ntranchant, kN", A[0][0] - .2)
    for i in range(3): a, b = V[80 * i], V[80 * i + 79]; d.t(A[i][0] + .1, y + a * e + .2, n(a), ha="left"); d.t(A[i + 1][0] - .1, y + b * e - .2, n(b), ha="right")
    y -= 2.25; e = -1 / max(np.abs(m)); d.diagramme(xs, m, y, e, ROUGE, "Moment,\nkN·m", A[0][0] - .2)
    for i in (1, 2): d.t(A[i][0] + .15, y + M[i] * e + .05, n(M[i]), ha="left", fond=True)
    for i in range(3): k = 80 * i + int(np.argmax(m[80 * i:80 * i + 80])); d.t(xs[k], y + m[k] * e - .22, n(m[k]))
    d.fin(PY)


def ferraille():
    M, x, h, b = P["section"]["M"], P["section"]["x"], .5, .3; fcd, fyd, F = 25 / 1.5, 500 / 1.15, 9.42e-4 * 500e3 / 1.15; z = M / F; d = Dessin("ferraille", LARGE, (.42, 1.7, .2, .16)); c = [d.p(k) for k in ("c00", "c10", "c11", "c01")]; k = (c[3][1] - c[0][1]) / h
    d.cote(c[3], c[2], (0, 36), "30 cm", (0, 6)); p = d.p("fond"); q = p + (0, (c[2] - c[1])[1]); d.cote(p, q, (14, 0), "50 cm", (6, 0), rotation=90)
    for a, s, dx, dy in (("a3", "3 HA20, tendus", .16, -.07), ("montage", "2 HA12,\npour tenir\nles cadres", -.1, .09), ("cadre", "cadres HA8", -.02, .29)): u = d.p(a); d.li([u[0], u[0] + dx], [u[1], u[1] + dy], GRIS, .6); d.t(u[0] + dx + .01, u[1] + dy, s, ha="left" if dx > .03 else "right", va="center" if dx > .03 else "bottom")
    X, top = d.L + .36, -d.K / 2 + .42; E = .84 / h; Y = lambda v: top - v * E; U = .30
    for s, dx in (("Déformations", 0), ("Contraintes", .62)): d.t(X + dx + .08, top + .09, s, fontweight="bold")
    d.li([X, X], [Y(0), Y(h)], ENCRE, .8); et = .0035 * (.45 - x) / x; e = .2 / et; d.a.add_patch(Polygon([(X, Y(0)), (X + .0035 * e, Y(0)), (X, Y(x))], fc=BLEU, alpha=.3, lw=0)); d.a.add_patch(Polygon([(X, Y(x)), (X - et * e, Y(.45)), (X, Y(.45))], fc=ROUGE, alpha=.2, lw=0)); d.li([X + .0035 * e, X - et * e], [Y(0), Y(.45)], ENCRE, 1.2); d.t(X + .0035 * e + .02, Y(.005), "3,5 mm/m", ha="left"); d.t(X - .015, Y(.49), f"{n(et * 1000)} mm/m", ha="right"); d.t(X + .02, Y(x + .02), f"x = {n(100 * x)} cm", ha="left", color=GRIS)
    X += .62; d.li([X, X], [Y(0), Y(h)], ENCRE, .8); v = np.linspace(0, x, 60); s = fcd * (1 - (1 - np.clip(.0035 * (1 - v / x), 0, .002) / .002) ** 2); d.a.fill_betweenx(Y(v), X, X + s / fcd * .2, color=BLEU, alpha=.3, lw=0); d.li(X + s / fcd * .2, Y(v), BLEU, 1.6); yc = .45 - z
    d.t(X + .22, Y(.012), f"{n(fcd)} MPa", ha="left"); d.fl(X + .34, Y(yc + .0), X + .02, Y(yc), BLEU, 1.8); d.fl(X + .02, Y(.45), X + .34, Y(.45), ROUGE, 1.8); d.t(X + .2, Y(.485), f"{n(F, 0)} kN, acier à {n(fyd, 0)} MPa", color=ROUGE); d.t(X + .36, Y(yc + .01), f"{n(F, 0)} kN", ha="left", color=BLEU); d.cote((X + .4, Y(yc + .03)), (X + .4, Y(.45)), (2, 0), f"bras de levier {n(100 * z)} cm", (7, 0), rotation=90); d.t(X + .1, Y(.56), f"M = {n(F, 0)} × {n(z, 3)} = {n(M, 0)} kN·m", fontweight="bold"); d.fin(PY)


def poteau():
    d = Dessin("poteau", COL, (.75, .55, .55, .15)); A_, B_, r0, r1, h1, m = (d.p(k) for k in ("p0", "t0", "r0", "r1", "h1", "m1")); d.cote(A_, B_, (-24, 0), "3,00 m, d'axe en axe", (-6, 0), rotation=90); d.cote(r0, r1, (7, 0), "30 cm\nrouillés", (6, 0), ha="left"); d.fl(h1[0], h1[1] + .45, h1[0], h1[1] + .03); d.t(h1[0] + .08, h1[1] + .3, f"{n(P['flambement'][1], 0)} kN", ha="left", color=ROUGE); p, q = d.p("p1"), d.p("t1"); d.li([p[0], q[0]], [p[1], q[1]], GRIS, .7, ls=(0, (6, 3))); k = d.p("h0"); d.t(k[0], k[1] + .2, "Droit"); d.li([m[0] + .08, m[0] + .2], [m[1]] * 2, GRIS, .6); d.t(m[0] + .22, m[1], "pli", ha="left"); d.fin(PY)


def troncon():
    d = Dessin("troncon", COL, (.35, .65, .15, .62)); a, b, a1, b1 = (d.p(k) for k in ("a", "b", "a1", "b1")); d.li([a[0], b[0]], [a[1], b[1]], GRIS, .8, ls=(0, (5, 3))); d.t((a[0] + b[0]) / 2 + .1, a[1] - .08, "tronçon au repos", color=GRIS, va="top")
    for p, q, s, c, dx in ((a, a1, "$v_1$", ROUGE, -.13), (b, b1, "$v_2$", ROUGE, .15)): x = p[0] + dx; d.fl(x, p[1], x, q[1]); d.li([p[0], x], [p[1]] * 2, GRIS, .5); d.li([q[0], x], [q[1]] * 2, GRIS, .5); d.t(x + math.copysign(.09, dx), (p[1] + q[1]) / 2, s, color=ROUGE, fontsize=10)
    for p, t, s, dx in ((a1, d.p("ta"), "$θ_1$", 1), (b1, d.p("bt"), "$θ_2$", 1)):
        d.li([p[0], t[0]], [p[1], t[1]], BLEU, 1); d.li([p[0], p[0] + .45], [p[1]] * 2, GRIS, .6, ls=(0, (3, 3))); an = math.degrees(math.atan2(t[1] - p[1], t[0] - p[0])); d.a.add_patch(Arc(p, .8, .8, theta1=min(0, an), theta2=max(0, an), color=BLEU, lw=1, zorder=5)); d.t(p[0] + .50, p[1] + (.18 if an > 0 else -.16), s, color=BLEU, fontsize=10, fond=True)
    d.cote(a, b, (0, -26), "L", (0, -7)); d.fin(PY)


def tassement():
    d = Dessin("tassement", LARGE, (.55, 1.0, .5, .55)); p, c0, c, h0, h1, m = (d.p(k) for k in ("pivot", "coin0", "coin", "h0", "h1", "c1")); pt = d.pt
    d.cote(h0, (h1[0], h0[1]), (0, 9), "w", (0, 7), color=ROUGE, fontsize=10); d.li([h0[0], h1[0] + .1], [h0[1]] * 2, GRIS, .5); x = d.p("bas")[0] + .45; d.li([c0[0] - .2, x + .1], [c0[1]] * 2, GRIS, .6, ls=(0, (4, 3))); d.li([c[0], x + .1], [c[1]] * 2, GRIS, .5); d.fl(x, c0[1] + .35, x, c0[1], ENCRE, .8); d.fl(x, c[1] - .35, x, c[1], ENCRE, .8); d.t(x + .12, (c0[1] + c[1]) / 2, "s", ha="left", color=ROUGE, fontsize=10)
    d.cote(p, c0, (0, -44), "l", (0, -7), fontsize=10); g = d.p("g"); d.cote((g[0], h0[1]), g, (-14, 0), "H", (-7, 0), fontsize=10)
    for s in (-1, 1): d.fl(m[0] + s * .16, m[1] - s * .16, m[0] + s * .85, m[1] - s * .85, ROUGE, 2)
    d.t(m[0] - 1.5, m[1] + 1.15, "la traction tire ainsi,\nla fissure s'ouvre en travers", color=ROUGE, fond=True); q = d.p("sem"); d.fl(q[0] - .5, q[1] - .08, q[0] - .5, q[1] - .5, BLEU, 2); d.t(q[0] - .35, q[1] - .35, "le sol cède", color=BLEU, ha="left", fond=True); d.a.plot(*p, "o", mfc="white", mec=ENCRE, ms=6, zorder=7); d.fin(MUR)


def facade():
    F = json.loads((MUR / "donnees/fissures_calcules.json").read_text(encoding="utf-8"))["facade"]; d = Dessin("facade", LARGE, (1.9, 2.6, .2, .1)); t, m, s0, f, pi, ch = (d.p(k) for k in ("tete", "milieu", "sol", "fente", "pivot", "chevron"))
    d.fl(t[0] + .15, t[1] + .1, t[0] + 1.25, t[1] + .1); d.t(t[0] + 1.3, t[1] + .1, "poussée F\ndes chevrons", ha="left", color=ROUGE); d.fl(m[0], m[1], m[0], m[1] - 1.2, BLEU, 2); d.t(m[0] + .1, m[1] - .6, "P", color=BLEU, ha="left", fontweight="bold"); d.a.plot(*pi, "o", mfc="white", mec=ENCRE, ms=6, zorder=7); d.li([pi[0] + .08, pi[0] + 1.3], [pi[1] + .02, pi[1] + .55], GRIS, .6); d.t(pi[0] + 1.35, pi[1] + .55, "la façade tourne\nsur son arête", ha="left", color=GRIS, fond=True)
    d.li([f[0] + .05, f[0] - 3.6], [f[1] + .28, f[1] + .28], GRIS, .6); d.t(f[0] - 3.65, f[1] + .28, "fissure plus\nlarge en haut,\nnulle au pied", ha="right", color=ENCRE); d.t(ch[0] - 1.9, ch[1] + .1, "le toit glisse", color=GRIS, ha="right"); d.fin(MUR)


def poids():
    Z = S["soutenement"]; I, r = Z["I"], R["soutenement"]; d = Dessin("poids", LARGE, (.25, 1.65, .55, .62)); av, ar, coin, tg, td, fo, ha, dv = (d.p(k) for k in ("av", "ar", "coin", "tg", "td", "fond", "haut", "dev")); k = (td[1] - ar[1]) / I["H"]; X = lambda x: av[0] + x; Y = lambda y: av[1] + y * k; b = r["ligne"][-1]
    for x in np.linspace(ar[0] + .08, fo[0] - .05, 9): d.fl(x, ha[1] + .26, x, ha[1] + .07, BLEU, .9)
    d.li([ar[0] + .08, fo[0] - .05], [ha[1] + .26] * 2, BLEU, .9); d.t((ar[0] + fo[0]) / 2, ha[1] + .36, f"charge en surface : {n(I['q'])} kN/m²", color=BLEU); d.t(ar[0] + .42, ar[1] + 1.62 * k, "coin qui glisse", fontweight="bold"); d.li([coin[0] - .28, coin[0] + .0], [Y(1.25), Y(1.25)], GRIS, 0); d.a.add_patch(Arc(ar, .9, .9, theta1=0, theta2=60, color=ENCRE, lw=.8, zorder=5)); d.t(ar[0] + .62, ar[1] + .30, "60°")
    l = [x for x in r["ligne"]]; d.li([X(I["B"] - I["et"] / 2)] + [X(x["x"]) for x in l], [td[1]] + [Y(I["H"] - x["t"]) for x in l], "#fff", 4, z=5); d.li([X(I["B"] - I["et"] / 2)] + [X(x["x"]) for x in l], [td[1]] + [Y(I["H"] - x["t"]) for x in l], ROUGE, 2.2, z=5); d.li([X(.55), X(.13)], [Y(.66), Y(1.5)], ROUGE, .7); d.t(X(.1), Y(1.62), "ligne de poussée", color=ROUGE, ha="right")
    e = 1 / 55; d.fl(X(r["xN"]), Y(.55) + b["N"] * e * .75, X(r["xN"]), Y(.55), BLEU, 2); d.t(X(r["xN"]) + .05, Y(1.1), f"poids\n{n(b['N'])} kN", ha="left", color=BLEU, fond=True, fontsize=7.5); d.fl(ar[0] + b["P"] * .035, Y(r["hP"]), ar[0] + .01, Y(r["hP"]), ROUGE, 2); d.t(ar[0] + .66, Y(r["hP"]), f"{n(b['P'])} kN", ha="left", color=ROUGE, fond=True)
    x0, w = fo[0] + .35, .065; d.a.add_patch(Polygon([(x0, ha[1]), (x0 + r["haut"] * w, ha[1]), (x0 + r["bas"] * w, fo[1]), (x0, fo[1])], fc=ROUGE, alpha=.25, ec=ROUGE, lw=1.2, zorder=4)); d.t(x0 + .12, ha[1] + .1, f"{n(r['haut'])}", ha="left"); d.t(x0 + r["bas"] * w, fo[1] - .1, f"{n(r['bas'])} kPa"); d.t(x0 + .45, ha[1] - .5, "pression\ndes terres", ha="left", color=GRIS)
    d.cote(av, (X(b["x"]), av[1]), (0, -10), f"{n(100 * b['x'], 0)} cm", (0, -7), color=ROUGE); d.a.plot(X(b["x"]), av[1], "o", mfc="white", mec=ROUGE, ms=6, zorder=7); d.cote(av, ar, (0, -32), f"{n(I['B'], 2)} m", (0, -7)); d.cote(tg, td, (0, 12), f"{n(100 * I['et'], 0)} cm", (0, 7)); d.cote((dv[0] + .22, td[1]), (dv[0] + .22, av[1]), (-.01, 0), f"{n(I['H'], 2)} m", (-7, 0), rotation=90, fond=True); d.fin(MUR)


def cheminee():
    K, J = (json.loads((MUR / f"donnees/{f}.json").read_text(encoding="utf-8")) for f in ("cheminee_calcules", "cheminee")); d = Dessin("cheminee", LARGE, (5.2, 39.5, 4.0, 1.2)); o, te = d.p("pied"), d.p("tete"); H = J["h"]; Y = lambda z: o[1] + (te[1] - o[1]) * z / H; De = lambda z: J["bouche"] + 2 * J["parois"][-1][1] + J["fruit"] * (H - z); P_ = J["parois"]
    for i, (z, e) in enumerate(P_):
        z1 = P_[i + 1][0] if i + 1 < len(P_) else H; d.a.add_patch(Polygon([(o[0] + De(z) / 2 - e, Y(z)), (o[0] + De(z) / 2, Y(z)), (o[0] + De(z1) / 2, Y(z1)), (o[0] + De(z1) / 2 - e, Y(z1))], fc="#f6dccf", ec=ENCRE, lw=.5, zorder=3)); u = d.p(f"e{i}"); d.li([u[0] - e / 2, u[0] + 1.1], [u[1]] * 2, GRIS, .5); d.t(u[0] + 1.25, u[1], f"{n(100 * e, 0)} cm", ha="left", fontsize=7.5)
    d.cote((d.p("g")[0], te[1]), d.p("g"), (-26, 0), "37 m", (-6, 0), rotation=90); d.cote(d.p("tg"), d.p("td"), (0, 7), "Ø 2,23 m", (0, 7)); d.cote(d.p("g"), d.p("d"), (0, -3), "", (0, 0)); d.t(o[0], d.p("sem")[1] - 1.1, "Ø 4,08 m au sol", fontsize=7.5); c = d.p("cercle"); d.li([c[0], c[0] - .9], [c[1]] * 2, GRIS, .5); d.t(c[0] - 1.0, c[1], "cerclage", ha="right", color=GRIS, fontsize=7.5, fond=True)
    zs = [c["z"] for c in K["courbe"]]; x0 = d.L + 3.6
    def volet(x, titre, sous): d.li([x, x], [Y(0), Y(H)], ENCRE, .8); d.t(x + 3.3, te[1] + 2.6, titre, fontweight="bold"); d.t(x + 3.3, te[1] + 1.1, sous, color=GRIS, fontsize=7.5)
    def nappe(x, z, v, m, col): d.a.fill_betweenx([Y(a) for a in z], x, [x + 6.2 * b / m for b in v], color=col, alpha=.2, lw=0); d.li([x + 6.2 * b / m for b in v], [Y(a) for a in z], col, 1.7)
    w = K["vent"]; volet(x0, "Vent", "kN par mètre"); nappe(x0, [a for a, _ in w], [b for _, b in w], 5, BLEU)
    for z in (4, 12, 20, 28, 35): b = np.interp(z, *zip(*w)); d.fl(x0 - 1.9, Y(z), x0 - .25, Y(z), BLEU, 1.1); d.t(x0 + 6.2 * b / 5 + .3, Y(z), n(b), ha="left", fontsize=7.5)
    B = K["joints"]; x = x0 + 9.2; volet(x, "Poids", "N, en kN"); nappe(x, zs, [c["N"] for c in K["courbe"]], B[0]["N"], ENCRE); x2 = x + 9.2; volet(x2, "Moment", "M, en kN·m"); nappe(x2, zs, [c["M"] for c in K["courbe"]], B[0]["M"], ROUGE)
    for j in B[:5]:
        for a, c in ((x, "N"), (x2, "M")): d.t(a + 6.2 * j[c] / B[0][c] + (.3 if j["z"] else 0), Y(j["z"]) - (0 if j["z"] else 1.0), n(j[c], 0), ha="left" if j["z"] else "center", fontsize=7.5)
    x3 = x2 + 9.2; volet(x3, "Écart e = M / N", "de l'axe, en m"); k = 6.2 / 1.2; d.a.fill_betweenx([Y(a) for a in zs], x3, [x3 + k * c["noyau"] for c in K["courbe"]], color="#3f8f5f", alpha=.18, lw=0); d.li([x3 + k * c["e"] for c in K["courbe"]], [Y(a) for a in zs], ROUGE, 1.8); d.li([x3 + k * e for e in K["e15"]], [Y(a) for a in zs], ROUGE, 1.2, ls=(0, (4, 2)))
    d.t(x3 + .3, Y(5), "joint\nserré", ha="left", color="#2c6b46", fontsize=7.5); d.t(x3 + k * .25, Y(13), "vent\nréel", ha="left", color=ROUGE, fontsize=7.5); d.t(x3 + k * .96, Y(13), "vent\n× 1,5", ha="left", color=ROUGE, fontsize=7.5)
    for v in (0, .5, 1): d.li([x3 + k * v] * 2, [Y(0), Y(0) - .35], ENCRE, .6); d.t(x3 + k * v, Y(0) - 1.0, n(v), fontsize=7.5)
    d.fin(MUR)


def anneau():
    K = json.loads((MUR / "donnees/cheminee_calcules.json").read_text(encoding="utf-8"))["chaleur"]; d = Dessin("anneau", LARGE, (.5, 3.1, .1, .1)); f, ce, c, de, ex, i_ = (d.p(k) for k in ("fente", "cercle", "centre", "dedans", "ext", "int_"))
    d.t(c[0], c[1] - .05, "fumées chaudes :\nl'intérieur se dilate", color=ROUGE); d.li([f[0] + .05, d.L + .1], [f[1] - .1, f[1] - .35], GRIS, .6); d.t(d.L + .14, f[1] - .35, "fissure ouverte dehors,\nserrée dedans", ha="left"); d.li([ce[0], -.05], [ce[1], ce[1] - .35], GRIS, .6); d.t(.0, ce[1] - .45, "cerclage", color=GRIS, va="top")
    X, Y0, l, h = d.L + .75, -d.K * .42, 1.35, .62; d.t(X + l / 2, Y0 + h * 1.9, "Dans l'épaisseur de la paroi", fontweight="bold"); d.a.add_patch(Rectangle((X, Y0 - h), l, 2 * h, fc="#f6dccf", ec=ENCRE, lw=.8, zorder=2)); d.li([X, X + l], [Y0, Y0], ENCRE, .8)
    d.a.add_patch(Polygon([(X, Y0), (X, Y0 - .5), (X + l / 2, Y0)], fc=BLEU, alpha=.35, lw=0, zorder=3)); d.a.add_patch(Polygon([(X + l, Y0), (X + l, Y0 + .5), (X + l / 2, Y0)], fc=ROUGE, alpha=.35, lw=0, zorder=3)); d.li([X, X + l], [Y0 - .5, Y0 + .5], ENCRE, 1.4); d.t(X + .06, Y0 + .2, "dedans, chaud :\nserré", ha="left", color=BLEU, fontsize=7.5); d.t(X + l - .06, Y0 - .2, "dehors, froid :\ntiré", ha="right", color=ROUGE, fontsize=7.5); d.t(X + l + .06, Y0 + .5, f"+{n(K['sig'], 2)} MPa", ha="left", color=ROUGE); d.t(X + l / 2, Y0 - h - .14, "pour 60 °C d'écart, avant fissure", color=GRIS, fontsize=7.5); d.fin(MUR)


def appareils():
    K = json.loads((MUR / "donnees/appareil_calcules.json").read_text(encoding="utf-8"))["appareils"]; d = Dessin("appareils", LARGE, (.05, .05, .32, .42))
    for q, k in enumerate(K):
        g, r, h = d.p(f"g{q}"), d.p(f"d{q}"), d.p(f"h{q}"); d.t(h[0], .16, k["nom"], fontweight="bold"); m = (g[0] + r[0]) / 2
        d.t(m, r[1] - .2, "aucune boutisse :\ndeux murs collés" if not k["nb"] else f"{n(k['nb'], 0)} boutisses\npar m²", color=ROUGE if not k["nb"] else ENCRE, fontsize=7.5)
    d.fin(MUR)


def boutisses():
    d = Dessin("boutisses", LARGE, (1.15, 1.5, .3, .3)); m0, m1 = d.p("m0"), d.p("m1"); d.t(m0[0], .15, "Sans boutisse", fontweight="bold"); d.t(m1[0], .15, "Avec boutisses", fontweight="bold")
    r = d.p("rem"); d.li([r[0], -.12], [r[1], r[1] + .12], GRIS, .6); d.t(-.16, r[1] + .12, "remplissage :\nil se tasse et pousse", ha="right", color=GRIS)
    for s_, k in ((-1, "g0"), (1, "d0")): p = d.p(k); d.fl(p[0] + .02 * s_, p[1] + .75, p[0] + .30 * s_, p[1] + .75)
    g, f1, f2, e = d.p("g0"), d.p("f1"), d.p("f2"), d.p("d0")
    for a, b, s in ((g, f1, "20"), (f1, f2, "10"), (f2, e, "20")): d.cote((a[0], g[1]), (b[0], g[1]), (0, -34), s, (0, -7))
    x = d.L + .12
    for k, s in (("par", "parpaing : il traverse\ntout le mur"), ("bd", "boutisses croisées, longues\nde 0,6 à 0,7 fois l'épaisseur")): q = d.p(k); d.li([q[0], x], [q[1], q[1]], GRIS, .6); d.t(x + .04, q[1], s, ha="left", fond=True)
    a, b = d.p("bg0"), d.p("bg1"); d.cote(a, (b[0], a[1]), (0, -8), "32 cm", (0, -7), fond=True); d.fin(MUR)


def harpage():
    d = Dessin("harpage", LARGE, (.3, .3, .42, .5)); a, b = d.p("pied0"), d.p("pied1"); t, tc = d.p("tete"), d.p("tetec"); d.t(a[0], .28, "Joint droit, « coup de sabre »", fontweight="bold"); d.t(b[0], .28, "Angle harpé", fontweight="bold")
    u = np.array([.5, -.22]); d.fl(t[0] + .1, t[1] - .18, t[0] + .1 + u[0], t[1] - .18 + u[1]); d.t(t[0] + .75, t[1] - .42, "poussée", ha="left", color=ROUGE, fond=True); d.t(d.p("ref")[0], d.p("ref")[1], "refend", color="white", fontweight="bold"); d.t(d.p("fac")[0], d.p("fac")[1], "façade", fontweight="bold")
    d.cote(d.p("q0"), d.p("q1"), (3, -8), "90 cm", (2, -7), fond=True); d.t(a[0], a[1] - .55, "fente ouverte en haut,\naucune pierre cassée", color=GRIS); d.t(b[0], b[1] - .55, "une assise sur deux passe d'un mur à l'autre :\npour s'ouvrir, elle doit glisser ou casser", color=GRIS); d.fin(MUR)


def croix():
    d = Dessin("croix", LARGE, (.75, .75, .75, .75)); P_ = lambda k: d.p(k)
    for q, s in enumerate(("Poussée qui change de sens", "Peau tirée de tous les côtés")): d.t(P_(f"t{q}")[0], .4, s, fontweight="bold")
    c, f = P_("c0"), P_("f0"); d.fl(f[0] - 1.5, f[1] + .2, f[0] - .1, f[1] + .2); d.fl(f[0] + 1.5, f[1] - .25, f[0] + .1, f[1] - .25, BLEU); d.t(f[0] + .55, f[1] + .2, "1", color=ROUGE, fontweight="bold", fond=True); d.t(f[0] - .55, f[1] - .25, "2", color=BLEU, fontweight="bold", fond=True)
    for a, b, col, s in (("hg0", "bd0", ROUGE, "1"), ("hd0", "bg0", BLEU, "2")):
        a, b = P_(a), P_(b); d.li([a[0], b[0]], [a[1], b[1]], "white", 3.4); d.li([a[0], b[0]], [a[1], b[1]], col, 1.8); d.t(*(a + .16 * (b - a)), s, color=col, fontweight="bold", fond=True)
    c = P_("c1")
    for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1)): r = 1.05; d.fl(c[0] + .25 * x, c[1] + .25 * y, c[0] + r * x, c[1] + r * y)
    y = P_("bg0")[1] - .72; d.t(P_("c0")[0], y, "chaque poussée laisse une branche,\nle long de son chemin vers le sol", color=GRIS, va="top"); d.t(c[0], y, "dedans chaud, dehors froid :\nla fissure suit les joints, dans les deux sens", color=GRIS, va="top"); d.fin(MUR)



def peau():
    K = json.loads((MUR / "donnees/cheminee_calcules.json").read_text(encoding="utf-8"))["peau"]; d = Dessin("peau", LARGE, (.85, 4.3, .35, .55)); P_ = d.p; v, c, f = P_("vent"), P_("centre"), P_("fente")
    for y in (-.5, 0, .5): d.fl(v[0] - .75, v[1] + y, v[0] - .1, v[1] + y, BLEU)
    d.t(v[0] - .45, v[1] + .75, "vent", color=BLEU); d.t(c[0], c[1], "fumées\n(cœur à parois épaisses)", fontsize=7.5, color=GRIS); d.li([f[0], f[0] - .5], [f[1], -d.K - .2], GRIS, .6); d.t(f[0] - .5, -d.K - .33, "la peau s'ouvre sur le flanc, par les joints", color=ROUGE)
    b = P_("vide"); d.li([b[0], d.L + .1], [b[1], b[1] - .55], GRIS, .6); d.t(d.L + .12, b[1] - .6, "vide entre\npeau et cœur", ha="left", va="top", fontsize=7.5)
    X, Y, r = d.L + 2.55, -d.K * .47, .85; d.t(X, .1, "Ce que le vent fait à l'anneau", fontweight="bold"); d.a.add_patch(plt.Circle((X, Y), r, fc="none", ec=ENCRE, lw=1, zorder=4)); w = np.linspace(0, 2 * np.pi, 200); e = -.13 * np.cos(2 * w); d.li(X + (r + e) * np.cos(w), Y + (r + e) * np.sin(w), ROUGE, 1.2, ls="--")
    for g, p in K["cp"][::3]:
        for s in ((1,) if g in (0, 180) else (1, -1)):
            u = np.array([-np.cos(np.radians(g)), s * np.sin(np.radians(g))]); o = np.array([X, Y]); l = .42 * abs(p)
            if l > .06: d.fl(*((o + (r + .03 + l) * u) if p > 0 else (o + (r + .03) * u)), *((o + (r + .03) * u) if p > 0 else (o + (r + .03 + l) * u)), BLEU if p > 0 else GRIS, .9)
    d.t(X, Y, "aplati :\nflancs plus\ncourbés, donc\ntirés dehors", fontsize=7.5, color=ROUGE); d.t(X - r - .5, Y + .38, "pousse", color=BLEU, fontsize=7.5); d.t(X + 1.05, Y + r + .15, "aspire", color=GRIS, fontsize=7.5); d.fin(MUR)


if __name__ == "__main__":
    voulus = sys.argv[1:] or [k for k in ("chutes", "appui", "arete", "flambe", "contrevent", "voute", "arc", "double", "poutre", "renfort", "continue", "ferraille", "poteau", "troncon", "tassement", "facade", "poids", "cheminee", "anneau", "appareils", "boutisses", "harpage", "croix", "peau")]
    for k in voulus: globals()[k + "_" if k == "continue" else k]()
    print("Cotes posées :", ", ".join(voulus))
