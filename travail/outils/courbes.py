"""courbes.py — courbes de sensibilité du guide, tracées avec matplotlib (SVG) à partir du programme de calcul.

Chaque courbe refait le calcul du guide (calculs.py) en faisant varier un seul paramètre autour du cas fil rouge
(données : travail/guide_calcul_plancher/donnees/fil_rouge.json) ; aucune valeur n'est saisie à la main.
Mise en forme (méthode « dataviz ») : trois séries au plus par graphique (bleu, orange, aqua, palette validée),
traits de 1,5 pt, étiquettes directes en bout de courbe et légende, grille horizontale discrète, texte en
Atkinson Hyperlegible comme le corps du guide.

    python travail/outils/courbes.py   → travail/guide_calcul_plancher/images/courbes/<nom>.svg
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib import font_manager  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import fil_rouge as FR  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
DOSSIER = RACINE / "guide_calcul_plancher" / "images" / "courbes"
D = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))

SERIES = ["#257de0", "#f47230", "#00b894"]          # emplacements 1 à 3 de la palette validée
TEXTE, TEXTE2, GRILLE, LIMITE = "#191919", "#666666", "#e4e4e4", "#8a8a8a"

for f in (RACINE / "assets" / "fonts").glob("AtkinsonHyperlegible-*.ttf"):
    font_manager.fontManager.addfont(str(f))
plt.rcParams.update({
    "font.family": ["Atkinson Hyperlegible", "DejaVu Sans"],   # DejaVu : ω, → absents d'Atkinson "font.size": 8.5, "text.color": TEXTE,
    "axes.edgecolor": "#b0b0b0", "axes.labelcolor": TEXTE2, "axes.linewidth": 0.6,
    "xtick.color": TEXTE2, "ytick.color": TEXTE2, "xtick.major.size": 0, "ytick.major.size": 0,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "axes.grid.axis": "y", "grid.color": GRILLE, "grid.linewidth": 0.6,
    "legend.frameon": False, "svg.fonttype": "path", "svg.hashsalt": "calcdiag", "axes.formatter.use_locale": False,
})


def virgule(ax):
    """Virgule décimale sur les deux axes."""
    from matplotlib.ticker import FuncFormatter
    f = FuncFormatter(lambda v, _: f"{v:g}".replace(".", ","))
    ax.xaxis.set_major_formatter(f)
    if not getattr(ax, "_categories", False):
        ax.yaxis.set_major_formatter(f)


def nb(x, d=1):
    return f"{x:.{d}f}".replace(".", ",")


def enregistrer(fig, nom):
    DOSSIER.mkdir(parents=True, exist_ok=True)
    fig.savefig(DOSSIER / f"{nom}.svg", bbox_inches="tight", pad_inches=0.05, metadata={"Date": None})
    plt.close(fig)
    print(f"  {nom}.svg")


def figure():
    return plt.subplots(figsize=(16 / 2.54, 6.4 / 2.54))


# ---- 1. Charge répartie admissible selon le module du limon, pour trois épaisseurs ----------------------------------
def sol_epaisseur():
    A = D["A"]
    f2 = next(f for f in A["forages"] if f["nom"] == A["pire"])
    Ebv, sl = A["beton"]["Ebv"], A["beton"]["sigma_lim"]
    modules = [1.5 + 0.25 * k for k in range(75)]
    fig, ax = figure()
    for H, coul in zip((0.14, 0.16, 0.20), SERIES):
        ys = []
        for Es in modules:
            couches = [dict(f2["couches"][0]), dict(f2["couches"][1], Es=Es), dict(f2["couches"][2])]
            Deq = C.deq_multicouche(Ebv, H, couches)["Deq"]
            ys.append(sl * 1000 * H ** 2 / (0.21 * Deq ** 2))
        ax.plot(modules, ys, color=coul, lw=1.5, label=f"H = {nb(H * 100, 0)} cm")
    Es_fr = f2["couches"][1]["Es"]
    ax.plot([Es_fr], [A["adm"]["q_adm"]], "o", ms=5, color=SERIES[0], mec="white", mew=1.2, zorder=5)
    ax.annotate(f"fil rouge : limon {nb(Es_fr)} MPa,\nH = {nb(A['H'] * 100)} cm → {nb(A['adm']['q_adm'])} kN/m²",
                (Es_fr, A["adm"]["q_adm"]), xytext=(18, -30), textcoords="offset points", fontsize=7.5, color=TEXTE2,
                arrowprops=dict(arrowstyle="-", color=LIMITE, lw=0.6))
    ax.set_xlabel("module du limon Es (MPa)")
    ax.set_ylabel("q admissible (kN/m²)")
    ax.set_xlim(0, 22.5)
    ax.set_ylim(0, None)
    ax.legend(loc="upper left", fontsize=7.5)
    virgule(ax)
    enregistrer(fig, "sol_epaisseur")


# ---- 2. Charge isolée admissible selon la position --------------------------------------------------------------------
def position():
    a = D["A"]["adm"]
    lignes = [("centre d'un panneau", a["Q_centre"]),
              ("bord d'un joint conjugué", a["bords"]["conjugué"]),
              ("angle, joints sciés (ω = 0,5)", a["angles"]["3 angles"]),
              ("angle, 2 angles conjugués (ω = 0,3)", a["angles"]["2 angles"]),
              ("bord d'un arrêt de coulage lisse", a["bords"]["non conjugué"]),
              ("angle, arrêt × joint scié (ω = 0,15)", a["angles"]["1 angle"]),
              ("angle d'arrêts lisses (ω = 0)", a["angles"]["aucun"])]
    fig, ax = plt.subplots(figsize=(16 / 2.54, 6.0 / 2.54))
    ys = range(len(lignes))[::-1]
    ax.barh(list(ys), [v for _, v in lignes], height=0.55, color=SERIES[0])
    for y, (_, v) in zip(ys, lignes):
        ax.annotate(f"{nb(v)} kN", (v, y), xytext=(4, 0), textcoords="offset points", va="center", fontsize=8)
    ax.axvline(D["machine"]["Q"], color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    ax.annotate(f"pied de la presse : {nb(D['machine']['Q'], 0)} kN", (D["machine"]["Q"], len(lignes) - 0.4),
                xytext=(3, 0), textcoords="offset points", fontsize=7.5, color=TEXTE2, va="bottom")
    ax.set_yticks(list(ys), [n for n, _ in lignes])
    ax.grid(axis="y", visible=False)
    ax.grid(axis="x", visible=True)
    ax.set_xlabel(f"charge isolée admissible (kN), à {nb(D['A']['d_ref'] * 100, 0)} cm de chaque joint")
    ax.set_xlim(0, a["Q_centre"] * 1.18)
    ax._categories = True
    virgule(ax)
    enregistrer(fig, "position")


# ---- 3. Taux de travail d'un pied de 20 kN selon sa distance au sommet de l'angle ---------------------------------------
def distance_angle():
    A = D["A"]
    H, Deq, s, sl = A["H"], A["Deq"], A["s"], A["beton"]["sigma_lim"]
    Q = D["machine"]["Q"]
    centre = Q / 8 * 6 / H ** 2 / 1000 / sl
    ds = [0.005 * k for k in range(0, 261)]
    fig, ax = figure()
    for (nom, om), coul in zip([("ω = 0 : arrêts lisses", 0.0), ("ω = 0,15 : arrêt × joint scié", 0.15),
                                ("ω = 0,5 : joints sciés", 0.5)], SERIES):
        ys = [max(C.angle([(Q, d)], H, Deq, s, om, sl)["taux"] if d < s["Lsa"] else 0.0, centre) for d in ds]
        ax.plot(ds, ys, color=coul, lw=1.5, label=nom)
        ax.annotate(nom, (ds[0], ys[0]), xytext=(4, 3), textcoords="offset points", fontsize=7.5, color=TEXTE)
    ax.axhline(1.0, color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    ax.annotate("taux = 1", (ds[-1], 1.0), xytext=(0, 3), textcoords="offset points", ha="right", fontsize=7.5, color=TEXTE2)
    ax.axvline(s["Lsa"], color=LIMITE, lw=0.6, ls=":")
    ax.annotate(f"Lsa = {nb(s['Lsa'], 2)} m :\nau-delà, partie courante", (s["Lsa"], 0.12), xytext=(5, 0),
                textcoords="offset points", fontsize=7.5, color=TEXTE2)
    ax.set_xlabel(f"distance de l'axe du pied au sommet de l'angle (m), pied de {nb(Q, 0)} kN")
    ax.set_ylabel("taux de travail")
    ax.set_xlim(0, 1.3)
    ax.set_ylim(0, None)
    ax.legend(loc="lower left", bbox_to_anchor=(0.02, 0.0), fontsize=7.5)
    virgule(ax)
    enregistrer(fig, "distance_angle")


# ---- 4. Poutrelles : taux de travail selon le nombre de nervures sous le répartiteur ------------------------------------
def repartiteur():
    rep = D["C"]["renfort"]["repartiteur"]
    fig, ax = figure()
    ns = [r["n"] for r in rep]
    for (cle, nom), coul in zip([("taux", "flexion ELU"), ("taux_V", "effort tranchant"), ("taux_qp", "traction de longue durée")], SERIES):
        ys = [r[cle] for r in rep]
        ax.plot(ns, ys, color=coul, lw=1.5, marker="o", ms=3, mec="white", mew=0.6, label=nom)
    ax.axhline(1.0, color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    n_min = D["C"]["renfort"]["n_min"]
    ax.annotate(f"{n_min} nervures au moins", (n_min, 1.0), xytext=(0, 14), textcoords="offset points", ha="center",
                fontsize=7.5, color=TEXTE2, arrowprops=dict(arrowstyle="-", color=LIMITE, lw=0.6))
    ax.set_xlabel("nombre de nervures qui se partagent la presse (répartiteur infiniment rigide)")
    ax.set_ylabel("taux de travail")
    ax.set_xticks([1] + list(range(5, ns[-1] + 1, 5)))
    ax.set_xlim(0.5, ns[-1] + 0.5)
    ax.set_ylim(0, None)
    ax.legend(loc="upper right", fontsize=7.5)
    virgule(ax)
    enregistrer(fig, "repartiteur")


# ---- Mezzanine : moments de la poutre dans les trois états, fenêtre du vérin, incertitudes ------------------------
MZ = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "mezzanine.json").read_text(encoding="utf-8"))


def mezz_moments():
    """Règle du guide : un graphique de sollicitations montre toujours moments, tranchants et déformée."""
    d, e = MZ["diag"]["trois"], MZ["etai"]
    fig, axes = plt.subplots(3, 1, figsize=(16 / 2.54, 13.5 / 2.54), sharex=True, gridspec_kw=dict(hspace=0.16, height_ratios=[1.15, 1, 0.8]))
    L = 7.2
    for cle, nom, coul in (("present", "état présent", SERIES[2]), ("projete", "état projeté, sans étai", SERIES[1]), ("renforce", "état renforcé, deux étais", SERIES[0])):
        for ax, g in zip(axes, ("M", "V", "w")):
            n = len(d[cle][g])
            x = [L * i / (n - 1) for i in range(n)] if g != "V" else [L * (i + 0.125) / n for i in range(n)]
            ax.plot(x, d[cle][g], color=coul, lw=1.5, label=nom)
    M, V = MZ["diag"]["MRd"], MZ["diag"]["VRd"]
    for ax, ys in ((axes[0], (M,)), (axes[1], (V, -V))):
        for y in ys:
            ax.axhline(y, color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    axes[0].annotate(f"moment résistant : {nb(M, 0)} kN·m", (L / 2, M), xytext=(0, -3), textcoords="offset points", ha="center", va="top", fontsize=7.5, color=TEXTE2)
    axes[1].annotate(f"tranchant résistant : ± {nb(V, 0)} kN", (L - 0.1, V), xytext=(0, -4), textcoords="offset points", ha="right", va="top", fontsize=7.5, color=TEXTE2)
    for ax in axes:
        for x in (e["x1"], e["x1"] + e["ecart"]):
            ax.axvline(x, color=SERIES[0], lw=0.6, ls=(0, (1, 2)))
        virgule(ax)
    axes[0].set_ylim(max(max(v["M"]) for v in d.values()) * 1.08, 0)
    axes[1].set_ylim(-V * 1.15, V * 1.15)
    axes[1].axhline(0, color=LIMITE, lw=0.6)
    axes[2].set_ylim(max(max(v["w"]) for v in d.values()) * 1.1, 0)
    axes[2].set_xlim(0, L)
    for ax, t_ in zip(axes, ("moment, ELU\n(kN·m)", "tranchant, ELU\n(kN)", "déformée, service\n(mm)")):
        ax.set_ylabel(t_)
    fig.align_ylabels(axes)
    axes[2].set_xlabel("position le long de la poutre (m) ; pointillés verticaux : les étais")
    axes[0].legend(loc="upper center", fontsize=7.5, ncol=3, bbox_to_anchor=(0.5, 1.2))
    enregistrer(fig, "mezz_moments")


def mezz_verin():
    f = MZ["fenetre"]
    e = MZ["etai"]
    fig, ax = figure()
    xs = [r["R0"] for r in f]
    ax.axvspan(e["R0_min"], e["R0_max"], color="#dff5ee", lw=0, zorder=0)
    ax.plot(xs, [r["bas"] for r in f], color=SERIES[0], lw=1.5, label="limon mesuré")
    ax.plot(xs, [r["mou"] for r in f], color=SERIES[1], lw=1.5, label="limon deux fois plus mou")
    ax.axhline(1.0, color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    ax.axvline(e["R0_max"], color=SERIES[1], lw=0.8, ls=(0, (3, 2)))
    ax.annotate("au-delà : le dessus de la poutre\nse tend quand le plancher est vide", (e["R0_max"], 0.87), xytext=(5, 0), textcoords="offset points", fontsize=7.5, color=TEXTE2, va="center")
    ax.annotate("fenêtre admise", ((e["R0_min"] + e["R0_max"]) / 2, 0.52), ha="center", fontsize=7.5, color=TEXTE2)
    ax.set_xlim(0, 60)
    ax.set_ylim(0.45, 1.15)
    ax.set_xlabel("effort de vérin sous chaque étai (kN)")
    ax.set_ylabel("taux de la poutre, îlot en place")
    ax.legend(loc="upper right", fontsize=7.5)
    virgule(ax)
    enregistrer(fig, "mezz_verin")


def mezz_incertitudes():
    i = MZ["incertitudes"]
    ls = sorted(i["lignes"], key=lambda r: r["t1"] - r["t0"])
    fig, ax = figure()
    ax._categories = True
    for k, r in enumerate(ls):
        ax.barh(k, r["t1"] - r["t0"], left=r["t0"], height=0.5, color=SERIES[0], lw=0)
        ax.annotate(r["bas"], (r["t0"], k), xytext=(-3, 0), textcoords="offset points", ha="right", va="center", fontsize=7, color=TEXTE2)
        ax.annotate(r["haut"], (r["t1"], k), xytext=(3, 0), textcoords="offset points", ha="left", va="center", fontsize=7, color=TEXTE2)
    ax.axvline(i["central"], color=TEXTE, lw=0.8)
    ax.axvline(1.0, color=LIMITE, lw=0.8, ls=(0, (3, 2)))
    ax.set_yticks(range(len(ls)), [r["nom"] for r in ls])
    ax.grid(axis="y", visible=False)
    ax.set_xlim(0.72, 1.16)
    ax.set_xlabel("taux de la poutre sous la presse (trait plein : valeur du guide ; tiretés : limite)")
    virgule(ax)
    enregistrer(fig, "mezz_incertitudes")


def main():
    print("Courbes :")
    for f in (sol_epaisseur, position, distance_angle, repartiteur, mezz_moments, mezz_verin, mezz_incertitudes):
        f()


if __name__ == "__main__":
    main()
