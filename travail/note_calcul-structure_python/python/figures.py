"""figures.py — courbes de la note, tirées des programmes d'exemples/. Écrit images/*.svg et donnees/resultats_calcules.json."""
import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib import font_manager as fm
from matplotlib.patches import Polygon, Rectangle
from scipy.linalg import eigh

ICI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ICI / "exemples")); sys.dont_write_bytecode = True
import doutes
from aciers import section_acier
from calcul import taux
from donnees import charger
from renfort import catalogue, chercher, partager
from continue_ import element, poutre_continue
from flambement import charge_critique, geometrique
from poutre import Poutre, verifier
from section_ba import beton, moment_resistant

for f in (ICI.parent / "assets/fonts").glob("SourceSans3-*.ttf"): fm.fontManager.addfont(f)
plt.rcParams.update({"font.family": "Source Sans 3", "font.size": 8, "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": "#8a8a86", "axes.linewidth": .6, "xtick.color": "#52514e", "ytick.color": "#52514e", "xtick.major.width": .5, "ytick.major.width": .5, "grid.color": "#e4e3df", "grid.linewidth": .5, "svg.hashsalt": "calcdiag", "axes.axisbelow": True})
BRIQUE, BLEU, ENCRE, GRIS, PALE, COL = "#b5502e", "#1478b4", "#22211f", "#6d6c67", "#dcebf3", 3.25
def finir(fig, nom): fig.savefig(ICI / f"images/{nom}.svg", bbox_inches="tight", pad_inches=.04, metadata={"Date": None}); plt.close(fig)
def fr(a, dx=1, dy=1): a.xaxis.set_major_formatter(lambda v, _: f"{v:.{dx}f}".replace(".", ",").replace("-", "−")); a.yaxis.set_major_formatter(lambda v, _: f"{v:.{dy}f}".replace(".", ",").replace("-", "−"))


def moments():
    L, q = [4, 5, 4], 10; M, _ = poutre_continue(L, [q] * 3, 8_000); fig, a = plt.subplots(figsize=(COL, 1.9)); x0 = 0
    for i, l in enumerate(L):
        x = np.linspace(0, l, 100); m = M[i] + (M[i + 1] - M[i]) * x / l + q * x * (l - x) / 2; iso = q * x * (l - x) / 2
        a.fill_between(x0 + x, m, color=BLEU, alpha=.18, lw=0); a.plot(x0 + x, m, color=BLEU, lw=2); a.plot(x0 + x, iso, color=GRIS, lw=.9, ls=(0, (4, 2))); x0 += l
    a.axhline(0, color=ENCRE, lw=1); a.plot([0, 4, 9, 13], [0] * 4, "^", color=ENCRE, ms=6, mfc="white"); a.invert_yaxis(); a.text(6.5, 32.5, "si chaque travée était seule", ha="center", color=GRIS, va="top"); a.text(4.25, -18.5, f"{M[1]:.1f}".replace(".", ",").replace("-", "−")); a.set_ylim(40, -24)
    a.set_xlabel("Distance, m"); a.set_ylabel("Moment, kN·m"); a.set_yticks([-20, 0, 20]); a.grid(True, axis="y"); a.set_xticks([0, 4, 9, 13]); fr(a, 0, 0); finir(fig, "moments")


def section():
    b, h, d, As, fcd, fyd = .3, .5, .45, 9.42e-4, 25e3 / 1.5, 500e3 / 1.15; M, x = moment_resistant(b, h, d, As, fcd, fyd); n = 25; y = (np.arange(n) + .5) * h / n; s = beton(.0035 * (1 - y / x), fcd) / 1000
    fig, (a, c) = plt.subplots(1, 2, figsize=(COL, 1.9), sharey=True, gridspec_kw=dict(width_ratios=[1, 1.5], wspace=.12)); a.add_patch(Rectangle((0, 0), b, h, fc="#f0efec", ec=ENCRE, lw=.8))
    for k in range(1, n): a.plot([0, b], [k * h / n] * 2, color="#c9c8c3", lw=.3)
    a.plot([.06, .15, .24], [d] * 3, "o", color=ENCRE, ms=5); a.set_xlim(-.02, b + .02); a.set_ylim(h + .01, -.01); a.axis("off"); a.set_aspect("equal")
    c.barh(y, s, height=h / n * .82, color=BLEU); c.axhline(x, color=GRIS, lw=.7, ls="--"); c.text(17, x + .012, f"x = {100 * x:.1f} cm".replace(".", ","), ha="right", va="top", color=GRIS); c.axhline(d, color=ENCRE, lw=.5); c.text(17, d - .012, "aciers : 435 MPa, tirés", ha="right", va="bottom"); c.set_xlabel("Béton comprimé, MPa"); c.tick_params(left=False, labelleft=False); c.spines["left"].set_visible(False); c.set_xlim(0, 17.5); finir(fig, "section")


def mode(EI, n, H=3):
    K, G = np.zeros((2, 2 * n + 2, 2 * n + 2))
    for i in range(n): s = slice(2 * i, 2 * i + 4); K[s, s] += element(EI[i], H / n); G[s, s] += geometrique(H / n)
    l = np.setdiff1d(np.arange(2 * n + 2), [0, 2 * n]); _, v = eigh(K[np.ix_(l, l)], G[np.ix_(l, l)]); u = np.zeros(2 * n + 2); u[l] = v[:, 0]; w = u[::2]; return w / w[np.argmax(abs(w))]


def modes():
    n = 20; sain = np.full(n, 2_000.); use = sain.copy(); use[9:11] = 500; z = np.linspace(0, 3, n + 1); fig, a = plt.subplots(figsize=(COL, 1.95))
    a.axhspan(1.35, 1.65, color="#f1dfd6", lw=0); a.axvline(0, color=ENCRE, lw=.8); a.plot(mode(sain, n), z, color=BLEU, lw=2); a.plot(mode(use, n), z, color=BRIQUE, lw=2)
    P = [charge_critique(e, 3, n) for e in (sain, use)]; mille = lambda v: f"{v:,.0f}".replace(",", "\u202f")
    a.text(1.06, 2.35, f"sain : {mille(P[0])} kN", va="center"); a.plot([.98, 1.04], [2.35] * 2, color=BLEU, lw=2); a.text(1.06, 2.05, f"rouillé : {mille(P[1])} kN", va="center"); a.plot([.98, 1.04], [2.05] * 2, color=BRIQUE, lw=2); a.text(1.9, 1.5, "zone rouillée", ha="right", va="center", color=GRIS)
    a.set_xlim(-.05, 1.95); a.set_ylim(0, 3); a.set_yticks([0, 1, 2, 3]); a.set_xticks([]); a.spines["bottom"].set_visible(False); a.set_ylabel("Hauteur, m"); a.set_xlabel("Déformée, à la même échelle"); finir(fig, "modes"); return P


def histogramme():
    t = np.array([doutes.pire(**dict(zip(doutes.tirages, v))) for v in zip(*doutes.tirages.values())]); fig, a = plt.subplots(figsize=(COL, 1.85)); bords = np.arange(.6, 1.5001, .025); n, _ = np.histogram(t, bords); p = 100 * n / len(t)
    a.bar(bords[:-1] + .0125, p, width=.021, color=[BLEU if x < 1 - 1e-9 else BRIQUE for x in bords[:-1]]); a.axvline(1, color=ENCRE, lw=.9); a.text(1.03, max(p) * .9, f"{100 * (t > 1).mean():.0f} % au-dessus de 1", va="center"); a.set_xlabel("Taux de travail"); a.set_ylabel("Part des tirages, %"); a.grid(True, axis="y"); a.set_xlim(.65, 1.4); a.set_yticks([0, 5, 10]); fr(a, 1, 0); finir(fig, "histogramme")
    return dict(moyen=doutes.pire(), q05=float(np.quantile(t, .05)), q95=float(np.quantile(t, .95)), trop=float((t > 1).mean()), flexion=verifier(Poutre(**doutes.base))["Flexion"], r2={k: float(np.corrcoef(x, t)[0, 1] ** 2) for k, x in doutes.tirages.items()}, n=len(t))


def renfort_():
    d = charger(ICI / "exemples/renfort.toml"); P = catalogue(ICI / "exemples/catalogue_acier.csv"); l = list(chercher(d, P)); p = l[-1][0]; b = d.materiau.E * d.element.b * d.element.h ** 3 / 12; a = d.renfort.E * p["I"]
    seule = verifier(Poutre(d.element.portee, d.element.b, d.element.h, d.charges.g, d.charges.q)); ipe = next(x for x in P if x["nom"] == "IPE 160")
    return dict(choisi=p, essayes=len(l), taux=partager(d, p), part_acier=a / (a + b), part_acier_fluage=a / (a + b / 1.6), seule=seule, ipe160=partager(d, ipe), charge=1.35 * (d.charges.g + p["poids"]) + 1.5 * d.charges.q)


def schema():
    """Données, programme, résultat ; et la boucle qui change une valeur"""
    fig, a = plt.subplots(figsize=(6.8, 1.75)); a.set_xlim(0, 13.6); a.set_ylim(0, 3.5); a.axis("off")
    for x, t, l, c in ((.2, "Les données", "un fichier texte :\nportée, section, charges", BLEU), (5.1, "Le programme", "un autre fichier texte :\nles formules", ENCRE), (10, "Le résultat", "à l'écran ou dans un fichier :\nle taux de travail", BRIQUE)):
        a.add_patch(plt.Rectangle((x, 1.5), 3.4, 1.7, fc=c, alpha=.1, ec="none")); a.add_patch(plt.Rectangle((x, 1.5), 3.4, 1.7, fc="none", ec=c, lw=1.1)); a.text(x + 1.7, 2.8, t, ha="center", va="center", fontweight="bold", color=c, fontsize=9); a.text(x + 1.7, 2.08, l, ha="center", va="center", fontsize=7.5)
    for x in (3.65, 8.55): a.annotate("", (x + 1.4, 2.35), (x, 2.35), arrowprops=dict(arrowstyle="-|>", color=ENCRE, lw=1.3, shrinkA=0, shrinkB=0))
    a.plot([11.7, 11.7, 1.9], [1.4, .55, .55], color=BRIQUE, lw=1.3, ls="--"); a.annotate("", (1.9, 1.45), (1.9, .53), arrowprops=dict(arrowstyle="-|>", color=BRIQUE, lw=1.3, shrinkA=0, shrinkB=0))
    a.text(6.8, .2, "pour chercher : changer une valeur et recommencer, jusqu'à ce que cela passe", ha="center", va="center", color=BRIQUE, fontsize=8); fig.subplots_adjust(0, 0, 1, 1); fig.savefig(ICI / "images/schema.svg", metadata={"Date": None}); plt.close(fig)


if __name__ == "__main__":
    (ICI / "donnees").mkdir(exist_ok=True); moments(); section(); P = modes(); H = histogramme()
    p = {str(L): verifier(Poutre(L, .2, .22, 1.5, 3)) for L in (4.5, 4)}; d = charger(ICI / "exemples/poutre_bois.toml"); ba = charger(ICI / "exemples/poutre_ba.toml"); e, c, m = ba.element, ba.charges, ba.materiau; As = section_acier((1.35 * c.g + 1.5 * c.q) * e.portee ** 2 / 8, e.b, e.d, m.fck, m.fyk); M, x = moment_resistant(.3, .5, .45, 9.42e-4, 25e3 / 1.5, 500e3 / 1.15)
    essais = [dict(L=L, t=verifier(Poutre(L, .2, .22, 1.5, 3))["Flèche, L/250"]) for L in (4.5, 4.45, 4.4, 4.35)]; schema()
    (ICI / "donnees/resultats_calcules.json").write_text(json.dumps(dict(portees=essais, renfort=renfort_(), aciers=dict(As=As, phi=(4 * As / 3 / np.pi) ** .5), bois=dict(M=(1.35 * d.charges.g + 1.5 * d.charges.q) * d.element.portee ** 2 / 8, taux=taux(d)), poutre=p, flambement=P, doutes=H, section=dict(M=M, x=x), continu=poutre_continue([4, 5, 4], [10] * 3, 8_000)[0].tolist()), indent=1, ensure_ascii=False, default=float) + "\n", encoding="utf-8", newline="\n"); print("Figures : OK")
