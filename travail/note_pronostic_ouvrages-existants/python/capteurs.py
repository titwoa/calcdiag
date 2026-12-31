"""capteurs.py — un pont à dix capteurs, puis soixante ponts équipés : filtrer, apprendre, régler les seuils, détecter.

Lit donnees/exemple.json (bloc « reseau »), écrit donnees/resultats_capteurs.json, donnees/ouvrage_tableau.json et les courbes images/*.svg.
Mesures ramenées à une moyenne par jour. Écarts exprimés en sigma : l'écart type des jours ordinaires, appris la première année.
"""
import json
import os
import warnings
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import matplotlib
matplotlib.use("svg")
import matplotlib.pyplot as plt
import numpy as np
from scipy.signal import lfilter
from sklearn.ensemble import IsolationForest
from sklearn.neural_network import MLPRegressor

warnings.filterwarnings("ignore")
ICI = Path(__file__).resolve().parents[1]
C = json.loads((ICI / "donnees/exemple.json").read_text(encoding="utf-8"))["reseau"]
NOMS = list(C["effets"]); K = len(NOMS)
APP, REG, EXP = C["apprentissage_jours"], C["reglage_jours"], C["exploitation_jours"]
BLEU, ROUGE, OCRE, ENCRE, GRIS, FILET = "#007A8C", "#C0322B", "#C98500", "#17324D", "#5B6B79", "#C3D0D6"
TRACES = ("#0A84C6", "#D98A00", "#7A4FB5", "#C0322B", "#1FA187")
plt.rcParams.update({"font.family": "Atkinson Hyperlegible Next", "font.size": 8.5, "svg.fonttype": "none", "svg.hashsalt": "calcdiag",
                     "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": FILET, "axes.labelcolor": GRIS, "text.color": ENCRE,
                     "xtick.color": GRIS, "ytick.color": GRIS, "axes.grid": True, "axes.grid.axis": "y", "grid.color": "#E6ECEF", "grid.linewidth": .6, "axes.axisbelow": True})


def ar(alea, n, tau, k=1):
    """Bruit qui a de la mémoire : aujourd'hui ressemble à hier. Écart type 1."""
    q = np.exp(-1 / tau); e = alea.normal(size=(n + 200, k)) * np.sqrt(1 - q * q)
    return lfilter([1], [1, -q], e, axis=0)[200:]


def pont(alea, n):
    """Température, niveau d'eau, et huit capteurs qui en dépendent."""
    j = np.arange(n)
    temp = 12 - 9 * np.cos(2 * np.pi * (j - 20) / 365.25) + 3 * ar(alea, n, 4)[:, 0]
    crues = np.zeros(n)
    for d in np.flatnonzero(alea.random(n) < 8 / 365): crues[d:] += alea.exponential(.8) * np.exp(-(j[d:] - d) / 5)
    eau = 1 + .3 * np.cos(2 * np.pi * (j - 40) / 365.25) + crues
    q = np.exp(-1 / C["inertie_jours"]); pierre = lfilter([1 - q], [1, -q], temp - 12) + 12
    p = np.array([v[2:] for v in C["effets"].values()])
    commun = ar(alea, n, C["memoire_jours"]); propre = ar(alea, n, C["memoire_jours"], K); r = C["part_commune"]
    hasard = np.sqrt(r) * commun * np.where(np.arange(K) < 4, 1, -1) + np.sqrt(1 - r) * propre
    return temp, eau, (pierre[:, None] - 12) * p[:, 0] + eau[:, None] * p[:, 1] + hasard * p[:, 2], hasard, p[:, 2]


def causes(temp, eau):
    cols = [np.ones(len(temp)), temp, eau]
    for tau in (3, 10): q = np.exp(-1 / tau); cols.append(lfilter([1 - q], [1, -q], temp - temp[0]) + temp[0])
    return np.column_stack(cols)


def corriger(temp, eau, y, app):
    """Retire température et eau, avec des coefficients appris sur app jours ; rend des écarts en sigma."""
    X = causes(temp, eau); b = np.linalg.lstsq(X[:app], y[:app], rcond=None)[0]; e = y - X @ b
    return (e - e[:app].mean(0)) / e[:app].std(0, ddof=X.shape[1])


class Ellipse:
    def fit(s, z): s.m = z.mean(0); s.i = np.linalg.inv(np.cov(z.T)); return s
    def note(s, z): d = z - s.m; return np.sqrt(np.einsum("ij,jk,ik->i", d, s.i, d))


class Foret:
    def fit(s, z): s.f = IsolationForest(n_estimators=C["arbres"], random_state=0).fit(z); return s
    def note(s, z): return -s.f.score_samples(z)


class ForetIndicateurs:
    """La même forêt, nourrie de trois indicateurs au lieu des huit capteurs : pire écart, écart d'ensemble, variation en sept jours."""
    def traits(s, z):
        m = np.vstack([np.repeat(z[:1], 7, 0), z]); return np.column_stack([np.abs(z).max(1), s.e.note(z), np.abs(z - m[:-7]).max(1)])
    def fit(s, z): s.e = Ellipse().fit(z); s.f = Foret().fit(s.traits(z)); return s
    def note(s, z): return s.f.note(s.traits(z))


class Reseau:
    def fit(s, z): s.r = MLPRegressor(hidden_layer_sizes=C["neurones"], activation="tanh", solver="lbfgs", alpha=.1, max_iter=300, random_state=0).fit(z, z); return s
    def note(s, z): return np.sqrt(((z - s.r.predict(z)) ** 2).mean(1))


class Seuils:
    def fit(s, z): return s
    def note(s, z): return np.abs(z).max(1)


class Cumul:
    """Somme cumulée : chaque petit écart du même côté s'ajoute, la tolérance (1 sigma) l'efface sinon."""
    def fit(s, z): return s
    def note(s, z):
        h = b = np.zeros(z.shape[1]); r = []
        for x in z: h = np.maximum(0, h + x - 1); b = np.maximum(0, b - x - 1); r.append(max(h.max(), b.max()))
        return np.array(r)


METHODES = {"Un seuil par capteur": Seuils, "Ellipse": Ellipse, "Forêt d'isolement": Foret, "Forêt, trois indicateurs": ForetIndicateurs, "Réseau de neurones": Reseau, "Somme cumulée": Cumul}


def alarmes(note, seuil):
    """Jours où la note dépasse le seuil depuis au moins « persistance » jours."""
    p = C["persistance_jours"]; return np.convolve(note > seuil, np.ones(p), "full")[:len(note)] >= p


def episodes(a):
    """Alarmes séparées de moins de sept jours : un seul épisode."""
    j = np.flatnonzero(a); return 0 if len(j) == 0 else 1 + int((np.diff(j) > 7).sum())


def injecter(nom, z, debut):
    z = z.copy(); v = C["evenements"][nom]; ks = [NOMS.index(c) for c in v["capteurs"]]; n = len(z) - debut
    if nom in ("saut", "ensemble"):
        for k in ks: z[debut:, k] += v["sigma"] * np.minimum(1, np.arange(1, n + 1) / 2)
    elif nom == "derive":
        z[debut:, ks[0]] += v["sigma_an"] * np.arange(n) / 365.25
    else:                                    # le capteur garde la même amplitude, mais bouge à l'inverse des autres
        z[debut:, ks[0]] *= -1
    return z


def essai(graine):
    """Un pont tiré au sort : ce que chaque méthode voit, et ses fausses alertes en période calme."""
    alea = np.random.default_rng([C["graine"], graine]); total = APP + REG + EXP; debut = APP + REG + 60; r = {}
    temp, eau, y = pont(alea, 730 + REG + EXP)[:3]; t2, e2, y2 = temp[:total], eau[:total], y[:total]
    X = causes(t2, e2); reste = y2 - X @ np.linalg.lstsq(X[:APP], y2[:APP], rcond=None)[0]; z = corriger(t2, e2, y2, APP)
    fin = lambda ev: debut + C["fenetre_derive_jours" if ev == "derive" else "fenetre_jours"]
    for m, M in METHODES.items():
        mod = M().fit(z[:APP]); note = mod.note(z)
        seuil = C["marge_cumul"] * note[:APP + REG].max() if m == "Somme cumulée" else np.quantile(note[APP:APP + REG], C["quantile"])
        calme = alarmes(note, seuil); r[m] = {"faux": episodes(calme[APP + REG:])}
        for ev in C["evenements"]:
            a = (alarmes(mod.note(injecter(ev, z, debut)), seuil) & ~calme)[debut:fin(ev)]; r[m][ev] = int(a.argmax()) + 1 if a.any() else None
    # Seuil qui se recale tout seul sur les 90 derniers jours : il s'habitue à la dérive
    def glisse(x): return np.array([abs(x[i] - x[i - 90:i].mean()) / x[i - 90:i].std() if i >= 90 else 0 for i in range(total)])
    g0, g1 = glisse(z[:, 0]), glisse(injecter("derive", z, debut)[:, 0]); s = np.quantile(g0[APP:APP + REG], C["quantile"])
    r["adapte"] = bool((alarmes(g1, s) & ~alarmes(g0, s))[debut:fin("derive")].any())
    # Mesures brutes, sans retirer la température ni l'eau
    zb = (y2 - y2[:APP].mean(0)) / y2[:APP].std(0); ecart = (injecter("ensemble", z, debut) - z) * reste[:APP].std(0) / y2[:APP].std(0); r["brut"] = {}
    for m in ("Ellipse", "Forêt d'isolement"):
        mod = METHODES[m]().fit(zb[:APP]); n0 = mod.note(zb); s = np.quantile(n0[APP:APP + REG], C["quantile"]); a0 = alarmes(n0, s)
        r["brut"][m] = {"faux": episodes(a0[APP + REG:]), "vus": bool((alarmes(mod.note(zb + ecart), s) & ~a0)[debut:fin("ensemble")].any())}
    # Combien de temps apprendre : la même année d'exploitation, après 3 à 24 mois d'apprentissage
    r["durees"] = {}
    for n in C["durees_jours"]:
        a0 = 730 - n; zz = corriger(temp[a0:], eau[a0:], y[a0:], n); note = Ellipse().fit(zz[:n]).note(zz)
        r["durees"][n] = episodes(alarmes(note, np.quantile(note[:n], C["quantile"]))[n:n + 365])
    # Fouille d'archives : un évènement bref, caché dans tout l'historique, sans période d'apprentissage
    v = C["archives"]; za = z.copy(); j = int(alea.integers(100, total - 100)); ks = [NOMS.index(c) for c in v["capteurs"]]
    za[j:j + v["jours"], ks] += v["sigma"]; r["archives"] = {}
    for m in ("Un seuil par capteur", "Ellipse", "Forêt d'isolement"):
        tete = np.argsort(-METHODES[m]().fit(za).note(za))[:v["liste"]]; r["archives"][m] = bool(((tete >= j) & (tete < j + v["jours"])).any())
    # Deux régimes normaux : un joint ouvert l'hiver, fermé l'été ; puis il se bloque à mi-course
    w = C["regimes"]; ks = [NOMS.index(c) for c in w["capteurs"]]; etat = np.where(t2 > 12, 1, -1); zr = z.copy(); zr[:, ks] = z[:, ks] * w["reste"] + etat[:, None] * w["sigma"]
    zg = zr.copy(); zg[debut:, ks] = z[debut:, ks] * w["reste"]; r["regimes"] = {}
    mod = Foret().fit(zr[:APP, ks]); n0 = mod.note(zr[:, ks]); s = np.quantile(n0[APP:APP + REG], C["quantile"]); a0 = alarmes(n0, s)
    r["regimes"]["Forêt, les deux capteurs du joint"] = {"faux": episodes(a0[APP + REG:]), "vus": bool((alarmes(mod.note(zg[:, ks]), s) & ~a0)[debut:fin("regimes")].any())}
    for m in ("Un seuil par capteur", "Ellipse", "Forêt d'isolement", "Réseau de neurones"):
        mod = METHODES[m]().fit(zr[:APP]); n0 = mod.note(zr); s = np.quantile(n0[APP:APP + REG], C["quantile"]); a0 = alarmes(n0, s)
        r["regimes"][m] = {"faux": episodes(a0[APP + REG:]), "vus": bool((alarmes(mod.note(zg), s) & ~a0)[debut:fin("regimes")].any())}
    return r


def bilan():
    n = C["ouvrages_simules"]; ans = EXP / 365.25
    with ProcessPoolExecutor(max(1, min(8, (os.cpu_count() or 2) - 2))) as p: l = list(p.map(essai, range(n), chunksize=4))
    moy = lambda f: float(np.mean([f(x) for x in l])); R = {"methodes": []}
    for m in METHODES:
        q = {"nom": m, "faux": moy(lambda x: x[m]["faux"]) / ans}
        for ev in C["evenements"]:
            d = [x[m][ev] for x in l if x[m][ev]]; q[ev] = {"vus": len(d) / n, "delai": float(np.median(d)) if d else None}
        R["methodes"].append(q)
    R["adapte"] = moy(lambda x: x["adapte"])
    R["durees"] = [{"mois": round(d / 30.44), "faux": moy(lambda x: x["durees"][d])} for d in C["durees_jours"]]
    R["archives"] = {m: moy(lambda x: x["archives"][m]) for m in l[0]["archives"]}
    for b in ("brut", "regimes"): R[b] = {m: {"faux": moy(lambda x: x[b][m]["faux"]) / ans, "vus": moy(lambda x: x[b][m]["vus"])} for m in l[0][b]}
    return R


def virgule(ax):
    ax.yaxis.set_major_formatter(matplotlib.ticker.FuncFormatter(lambda v, _: f"{v:g}".replace(".", ",").replace("-", "−")))


def ecrire(fig, nom):
    fig.savefig(ICI / f"images/{nom}.svg", metadata={"Date": None}, dpi=260); plt.close(fig)


def cas():
    """Un pont suivi heure par heure : un capteur qui se fige, puis une crue."""
    alea = np.random.default_rng(C["cas"]["graine"]); n = APP + REG + EXP; v = C["cas"]; temp, eau, y, _, sig = pont(alea, n)
    crue, fige = v["crue"], v["fige"]; ks = [NOMS.index(c) for c in C["evenements"]["ensemble"]["capteurs"]]; f = NOMS.index(fige["capteur"])
    for k in ks: y[crue["jour"]:, k] += crue["sigma"] * sig[k] * np.minimum(1, np.arange(1, n - crue["jour"] + 1) / 3)
    eau[crue["jour"] - 1:crue["jour"] + 12] += 2.2 * np.exp(-np.arange(13) / 5); p = np.array([q[2:] for q in C["effets"].values()]); y[crue["jour"] - 1:crue["jour"] + 12] += (2.2 * np.exp(-np.arange(13) / 5))[:, None] * p[:, 1]
    h = np.arange(n * 24) / 24; brut = np.column_stack([np.interp(h, np.arange(n) + .5, y[:, k]) for k in range(K)])
    brut += -4 * np.cos(2 * np.pi * (h - 5 / 24))[:, None] * p[:, 0] * .5 + alea.normal(size=brut.shape) * sig * v["bruit_horaire"]
    chocs = alea.random(brut.shape) < v["impulsions_an"] / 8766; brut += chocs * alea.choice([-1, 1], brut.shape) * alea.uniform(8, 25, brut.shape) * sig
    a, b = fige["jour"] * 24, (fige["jour"] + fige["jours"]) * 24; brut[a:b, f] = brut[a - 1, f]
    # 1. Trier : capteur figé (plus aucun bruit), puis impulsions (médiane de cinq heures)
    bruit = np.abs(np.diff(brut, axis=0, prepend=brut[:1])).reshape(n, 24, K).mean(1); muet = bruit < .2 * np.median(bruit[:APP], 0)
    voisins = np.stack([np.roll(brut, d, 0) for d in (-2, -1, 0, 1, 2)]); med = np.median(voisins, 0); ecartes = np.abs(brut - med) > 5 * sig; net = np.where(ecartes, med, brut)
    jour = net.reshape(n, 24, K).mean(1)
    # 2. Retirer température et eau. 3. Noter. Un capteur muet ne compte pas
    z = corriger(temp, eau, jour, APP); z[muet] = 0; notes, seuils, al = {}, {}, {}
    for m in ("Un seuil par capteur", "Ellipse", "Forêt, trois indicateurs", "Somme cumulée"):
        mod = METHODES[m]().fit(z[:APP]); notes[m] = mod.note(z); seuils[m] = float(C["marge_cumul"] * notes[m][:APP + REG].max() if m == "Somme cumulée" else np.quantile(notes[m][APP:APP + REG], C["quantile"])); al[m] = alarmes(notes[m], seuils[m])
    d = crue["jour"]; retard = {m: int(al[m][d:].argmax()) + 1 for m in al if al[m][d:].any()}; une = np.abs(z); s1 = np.quantile(une.max(1)[APP:APP + REG], C["quantile"])
    avant = {m: episodes(al[m][APP + REG:d]) for m in al}; t = d + v["jours_apres"]; dang = [v["danger"][q[1]] for q in C["effets"].values()]
    saut = np.array([(jour - causes(temp, eau) @ np.linalg.lstsq(causes(temp, eau)[:APP], jour[:APP], rcond=None)[0])[t - 2:t + 1, k].mean() for k in range(K)])
    lisse = np.stack([z[max(0, i - 2):i + 1].mean(0) for i in range(n)])
    r = {"mesures": int(brut.size + 2 * len(h)), "impulsions": int((ecartes & chocs).sum()), "impulsions_vraies": int(chocs.sum()), "ecartes": int(ecartes.sum()), "muet_jours": int(muet[:, f].sum()), "muet_apres": int(np.flatnonzero(muet[:, f]).min() - fige["jour"] + 1),
         "muet_autres": int(muet.sum() - muet[:, f].sum()), "retard": retard, "faux": avant, "seuil_un": float(s1), "max_un": float(lisse[t].__abs__().max()), "jour": t, "sigma": [float(x) for x in lisse[t]], "part_danger": [float(abs(x) / g) for x, g in zip(saut, dang)], "saut": [float(x) for x in saut]}
    deb = max(0, t - 120); tab = {"jour": t, "crue": d, "noms": NOMS, "effets": C["effets"], "z": np.round(lisse[deb:t + 1], 2).tolist(), "debut": deb, "cinq": {"noms": C["cas"]["traces"], "couleurs": TRACES, "z": np.round(np.stack([z[max(0, i - 6):i + 1][:, [NOMS.index(c) for c in C["cas"]["traces"]]].mean(0) for i in range(t + 1)]), 2).tolist()}, "ellipse": np.round(notes["Ellipse"][:t + 1], 2).tolist(), "seuil": seuils["Ellipse"], "app": APP, "reg": REG, "fige": fige, **{k: r[k] for k in ("sigma", "part_danger", "saut", "seuil_un", "mesures")}, "eau": round(float(eau[t]), 2), "temp": round(float(temp[t]), 1), "alarmes": np.flatnonzero(al["Ellipse"][:t + 1]).tolist()}
    (ICI / "donnees/ouvrage_tableau.json").write_text(json.dumps(tab, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")

    # Cinq capteurs ramenés à la même unité, et leur fuseau : du plus bas au plus haut, avec leur moyenne
    x = np.arange(n); cinq = [NOMS.index(c) for c in C["cas"]["traces"]]; ref = lambda m: (m - jour[:APP].mean(0)) / sig; doux = lambda m: np.stack([np.convolve(np.pad(m[:, q], 3, "edge"), np.ones(7) / 7, "valid") for q in range(K)], 1)
    fig, axs = plt.subplots(3, 1, figsize=(6.9, 5.8), sharex=True, layout="constrained", height_ratios=(1, 1, 1.25)); rb, rj, rz = ref(brut), ref(jour), doux(z)
    for q, c in zip(cinq, TRACES):
        axs[0].plot(h, rb[:, q], color=c, lw=.35, alpha=.8, rasterized=True); e = np.flatnonzero(ecartes[:, q]); axs[0].plot(h[e], rb[e, q], "o", ms=1.8, color=ENCRE, mec="none")
        axs[1].plot(x, rj[:, q], color=c, lw=.7); axs[2].plot(x, rz[:, q], color=c, lw=.8, label=f"{NOMS[q]}, {C['effets'][NOMS[q]][0]}")
    for ax, m in ((axs[1], rj), (axs[2], rz)): ax.fill_between(x, m[:, cinq].min(1), m[:, cinq].max(1), color=ENCRE, alpha=.13, lw=0, zorder=0); ax.plot(x, m[:, cinq].mean(1), color=ENCRE, lw=1.5)
    axs[0].set_ylim(-28, 28)
    for ax, titre in zip(axs, ("1. Mesures brutes, chaque heure. Points noirs : chocs et parasites, écartés", "2. Moyenne de chaque jour : la saison et les crues dominent", "3. Température et eau retirées, moyenne sur sept jours : le fuseau se resserre, puis monte")): ax.set_title(titre, loc="left", fontsize=8.5, color=ENCRE); ax.set_ylabel("écarts types, σ"); ax.axvline(d, color=OCRE, lw=1.2); virgule(ax)
    axs[2].text(d - 8, axs[2].get_ylim()[1] * .82, "crue", ha="right", color=ENCRE); axs[2].set_xlabel("jours depuis la pose"); axs[2].set_xlim(0, n)
    from matplotlib.lines import Line2D; from matplotlib.patches import Patch
    l, m = axs[2].get_legend_handles_labels(); fig.legend(l + [Line2D([], [], color=ENCRE, lw=1.5), Patch(color=ENCRE, alpha=.13)], m + ["moyenne des cinq", "fuseau"], loc="outside lower center", ncols=4, frameon=False, fontsize=8)
    ecrire(fig, "chaine")

    fig, axs = plt.subplots(2, 1, figsize=(6.9, 3.8), sharex=True, layout="constrained")
    for ax, m, titre in zip(axs, ("Ellipse", "Forêt, trois indicateurs"), ("Note de l'ellipse : distance au nuage des jours ordinaires", "Note de la forêt d'isolement, nourrie de trois indicateurs")):
        ax.axvspan(0, APP, color=BLEU, alpha=.09, lw=0); ax.axvspan(APP, APP + REG, color=OCRE, alpha=.13, lw=0); ax.plot(x, notes[m], color=BLEU, lw=.8); ax.axhline(seuils[m], color=ENCRE, lw=1, ls=(0, (4, 3)))
        j = np.flatnonzero(al[m] & (x >= APP + REG)); ax.plot(j, notes[m][j], "o", ms=2.6, color=ROUGE, mec="white", mew=.2); ax.set_title(titre, loc="left", fontsize=8.5, color=ENCRE); virgule(ax); b, c = ax.get_ylim(); ax.set_ylim(b, c + .16 * (c - b))
        for w, tx in ((APP / 2, "apprendre"), (APP + REG / 2, "régler le seuil"), (APP + REG + 105, "surveiller")): ax.text(w, c + .03 * (c - b), tx, ha="center", color=ENCRE)
    axs[1].set_xlabel("jours depuis la pose"); axs[1].set_xlim(0, n); ecrire(fig, "notes_reseau")

    # Le principe : combien de coupes au hasard pour isoler un point
    alea = np.random.default_rng(3); nu = alea.normal(size=(70, 2)); nu = np.vstack([nu, [[3.6, -3.1]], [[.05, .1]]]); fig, axs = plt.subplots(1, 2, figsize=(6.9, 2.9), layout="constrained")

    def isoler(i, g):
        g = np.random.default_rng(g); dans = np.ones(len(nu), bool); boite = np.array([[-4.2, 4.6], [-4., 4.]]); l = []
        while dans.sum() > 1:
            q = g.integers(2); lo, hi = nu[dans, q].min(), nu[dans, q].max(); c = g.uniform(lo, hi); l.append((q, c, boite.copy()))
            if nu[i, q] < c: dans &= nu[:, q] < c; boite[q, 1] = c
            else: dans &= nu[:, q] >= c; boite[q, 0] = c
        return l

    moyennes = [float(np.mean([len(isoler(i, g)) for g in range(1000)])) for i in (70, 71)]
    for ax, i, nom, m in zip(axs, (70, 71), ("Jour inhabituel", "Jour ordinaire"), moyennes):
        g = next(g for g in range(1000) if len(isoler(i, g)) == round(m)); l = isoler(i, g)
        for q, c, bo in l: ax.plot(*([[c, c], bo[1]] if q == 0 else [bo[0], [c, c]]), color=OCRE, lw=1.1)
        ax.plot(*nu.T, "o", ms=3.4, color=BLEU, alpha=.6, mec="white", mew=.3); ax.plot(*nu[i], "o", ms=8, color=ROUGE, mec="white", mew=1.2)
        ax.set_title(f"{nom} : {len(l)} coupes", loc="left", fontsize=9, color=ENCRE); ax.set_xlim(-4.2, 4.6); ax.set_ylim(-4, 4); ax.grid(False); ax.set_xticks([]); ax.set_yticks([]); ax.set_xlabel("capteur 1")
    axs[0].set_ylabel("capteur 2"); ecrire(fig, "foret_principe"); r["coupes"] = moyennes
    return r


INDICATEURS = ("vitesse de la dérive", "réponse à la température", "plus grand saut en 7 jours", "bruit du capteur")


def parc_equipe(graine):
    """Une fissure et une sonde de température par pont, deux ans. Quatre ponts ont un défaut chacun."""
    P = C["parc_equipe"]; alea = np.random.default_rng([P["graine"], graine]); n, N = 730, P["ponts"]; t = np.arange(n); X = np.zeros((N, 4)); choix = alea.permutation(N)[:4]
    meteo = 12 - 9 * np.cos(2 * np.pi * (t - 20) / 365.25) + 3 * ar(alea, n, 4)[:, 0]
    for i in range(N):
        temp = meteo - alea.uniform(0, 4) + ar(alea, n, 4)[:, 0]; b, v, s = -alea.uniform(.015, .035), max(0, alea.normal(.05, .05)), alea.uniform(.02, .04); derive = v * t / 365.25; sens = np.full(n, b); q = s * alea.uniform(.3, .6)
        k = np.flatnonzero(choix == i)
        if len(k):
            if k[0] == 0: derive = v * t / 365.25 + P["acceleration"] * .1 * np.clip(t - 365, 0, None) / 365.25
            if k[0] == 1: sens[365:] *= P["blocage"]
            if k[0] == 2: derive = derive + P["saut_mm"] * (t >= 600)
            if k[0] == 3: q *= P["bruit"]
        y = derive + np.cumsum(np.concatenate([[0], np.diff(temp) * sens[1:]])) + s * ar(alea, n, 8)[:, 0] + alea.normal(0, q, n)
        M = lambda o: np.linalg.lstsq(np.column_stack([np.ones(o.sum()), t[o] / 365.25, temp[o]]), y[o], rcond=None)[0]
        a, c = M(t < 365), M(t >= 365); e = y - c[2] * temp; m7 = np.convolve(e, np.ones(7) / 7, "valid")
        X[i] = c[1], c[2] / a[2], np.abs(m7[7:] - m7[:-7]).max(), np.std(np.diff(y))
    med = np.median(X, 0); ecart = (X - med) / (1.4826 * np.median(np.abs(X - med), 0)); note = Foret().fit(ecart).note(ecart); ordre = np.argsort(-note)
    return {"trouves": [bool(c in ordre[:P["liste"]]) for c in choix], "simple": [bool(c in np.argsort(-np.abs(ecart).max(1))[:P["liste"]]) for c in choix],
            "liste": [{"pont": int(i) + 1, "note": float(note[i]), "quoi": INDICATEURS[int(np.abs(ecart[i]).argmax())], "valeur": float(X[i, int(np.abs(ecart[i]).argmax())]), "mediane": float(med[int(np.abs(ecart[i]).argmax())]), "defaut": int(np.flatnonzero(choix == i)[0]) if i in choix else None} for i in ordre[:P["liste"]]]}


if __name__ == "__main__":
    os.environ["OMP_NUM_THREADS"] = "1"
    R = bilan(); R["cas"] = cas(); P = C["parc_equipe"]
    with ProcessPoolExecutor(max(1, min(8, (os.cpu_count() or 2) - 2))) as p: l = list(p.map(parc_equipe, range(P["essais"]), chunksize=4))
    R["parc"] = {"liste": l[0]["liste"], "trouves": np.mean([x["trouves"] for x in l], 0).tolist(), "simple": np.mean([x["simple"] for x in l], 0).tolist()}
    arrondi = lambda x: {k: arrondi(w) for k, w in x.items()} if isinstance(x, dict) else [arrondi(w) for w in x] if isinstance(x, list) else round(x, 5) if isinstance(x, float) else x
    (ICI / "donnees/resultats_capteurs.json").write_text(json.dumps(arrondi(R), ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(json.dumps(arrondi({k: R[k] for k in ("cas", "parc")}), ensure_ascii=False, indent=1))
