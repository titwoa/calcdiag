"""figures.py — courbes de la note, tirées des programmes d'exemples/. Écrit images/*.svg et donnees/resultats_calcules.json."""
import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib import font_manager as fm

ICI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ICI / "exemples")); sys.dont_write_bytecode = True
from choisir_armatures_poutre import section_acier
from verifier import taux
from donnees import charger
from section_ba import moment_resistant   # par tranches : second chemin, et hauteur serrée du croquis « ferraille »
from choisir_renfort_bois import catalogue, chercher, partager
from poutre import Poutre, verifier

for f in (ICI.parent / "assets/fonts").glob("SourceSans3-*.ttf"): fm.fontManager.addfont(f)
plt.rcParams.update({"font.family": "Source Sans 3", "font.size": 8, "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": "#8a8a86", "axes.linewidth": .6, "xtick.color": "#52514e", "ytick.color": "#52514e", "xtick.major.width": .5, "ytick.major.width": .5, "grid.color": "#e4e3df", "grid.linewidth": .5, "svg.hashsalt": "calcdiag", "axes.axisbelow": True})
BRIQUE, BLEU, ENCRE, GRIS, PALE, COL = "#b5502e", "#1478b4", "#22211f", "#6d6c67", "#dcebf3", 3.25
def finir(fig, nom): fig.savefig(ICI / f"images/{nom}.svg", bbox_inches="tight", pad_inches=.04, metadata={"Date": None}); plt.close(fig)
def fr(a, dx=1, dy=1): a.xaxis.set_major_formatter(lambda v, _: f"{v:.{dx}f}".replace(".", ",").replace("-", "−")); a.yaxis.set_major_formatter(lambda v, _: f"{v:.{dy}f}".replace(".", ",").replace("-", "−"))


def moises():
    d = charger(ICI / "exemples/fiches/moises.toml"); *_, (p, _, _) = chercher(d, catalogue(ICI / "exemples/catalogues/profiles_acier.csv")); return dict(choisi=p, taux=partager(d, p))


def renfort_():
    d = charger(ICI / "exemples/fiches/renfort.toml"); P = catalogue(ICI / "exemples/catalogues/profiles_acier.csv"); l = list(chercher(d, P)); p = l[-1][0]; b = d.materiau.E * d.element.b * d.element.h ** 3 / 12; a = d.renfort.E * p["I"]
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
    (ICI / "donnees").mkdir(exist_ok=True)
    p = {str(L): verifier(Poutre(L, .2, .22, 1.5, 3)) for L in (4.5, 4)}; d = charger(ICI / "exemples/fiches/poutre_bois.toml"); ba = charger(ICI / "exemples/fiches/poutre_ba.toml"); e, c, m = ba.element, ba.charges, ba.materiau; As = section_acier((1.35 * c.g + 1.5 * c.q) * e.portee ** 2 / 8, e.b, e.d, m.fck, m.fyk); M, x = moment_resistant(.3, .5, .45, 9.42e-4, 25e3 / 1.5, 500e3 / 1.15)
    essais = [dict(L=L, t=verifier(Poutre(L, .2, .22, 1.5, 3))["Flèche, L/250"]) for L in (4.5, 4.45, 4.4, 4.35)]; schema()
    (ICI / "donnees/resultats_calcules.json").write_text(json.dumps(dict(portees=essais, renfort=renfort_(), moises=moises(), aciers=dict(As=As, phi=(4 * As / 3 / np.pi) ** .5), bois=dict(M=(1.35 * d.charges.g + 1.5 * d.charges.q) * d.element.portee ** 2 / 8, taux=taux(d)), poutre=p, section=dict(M=M, x=x)), indent=1, ensure_ascii=False, default=float) + "\n", encoding="utf-8", newline="\n"); print("Figures : OK")
