"""calculs.py — capteur de fissure, mur, parc et vieillissement simulés de la note « Calculer un pronostic ».

Lit donnees/exemple.json, écrit donnees/resultats.json et les courbes images/*.svg.
"""
import json
from pathlib import Path

import matplotlib
matplotlib.use("svg")
import matplotlib.pyplot as plt
import numpy as np

ICI = Path(__file__).resolve().parents[1]
E = json.loads((ICI / "donnees/exemple.json").read_text(encoding="utf-8"))
R = {}
BLEU, ROUGE, OCRE, ENCRE, GRIS, FILET = "#007A8C", "#C0322B", "#C98500", "#17324D", "#5B6B79", "#C3D0D6"
plt.rcParams.update({"font.family": "Atkinson Hyperlegible Next", "font.size": 8.5, "svg.fonttype": "none", "svg.hashsalt": "calcdiag",
                     "axes.spines.top": False, "axes.spines.right": False, "axes.edgecolor": FILET, "axes.labelcolor": GRIS, "text.color": ENCRE,
                     "xtick.color": GRIS, "ytick.color": GRIS, "axes.grid": True, "axes.grid.axis": "y", "grid.color": "#E6ECEF", "grid.linewidth": .6, "axes.axisbelow": True})


def virgule(ax, x=False):
    f = matplotlib.ticker.FuncFormatter(lambda v, _: f"{v:g}".replace(".", ",").replace("-", "−"))
    ax.yaxis.set_major_formatter(f)
    if x:
        ax.xaxis.set_major_formatter(f)


def ecrire(fig, nom):
    fig.savefig(ICI / f"images/{nom}.svg", metadata={"Date": None})
    plt.close(fig)


def proba(d, h):
    a, b, c = d
    if h <= a: return .1 * h / a
    if h <= b: return .1 + .4 * (h - a) / (b - a)
    if h <= c: return .5 + .4 * (h - b) / (c - b)
    return min(1, .9 + .4 * (h - c) / (c - b))


# ---- Capteur ------------------------------------------------------------------------------------------------------------
C, AN = E["capteur"], 365.25


def serie(annees, alea, evenement=False):
    """Mesures horaires : temps en jours, température, ouverture."""
    jours = int(annees * 365)
    t = np.arange(jours * 24) / 24
    T = C["temperature"]
    amplitude = np.clip(alea.normal(T["journaliere"], T["journaliere_ecart"], jours), .5, None)
    def ar(ecart, tau):
        k = np.exp(-1 / tau); e = alea.normal(0, ecart * np.sqrt(1 - k * k), jours); x = np.empty(jours); x[0] = alea.normal(0, ecart)
        for i in range(1, jours): x[i] = k * x[i - 1] + e[i]
        return np.interp(t, np.arange(jours) + .5, x)
    temp = T["moyenne"] - T["annuelle"] * np.cos(2 * np.pi * (t - 20) / AN) + ar(T["meteo"], 4) - np.repeat(amplitude, 24) * np.cos(2 * np.pi * (t - 3 / 24))
    y = C["ouverture_pose_mm"] + C["vitesse_mm_an"] * t / AN + C["thermique_mm_C"] * (temp - T["moyenne"]) + ar(C["lent_mm"], C["lent_jours"]) + alea.normal(0, C["bruit_mm"], len(t))
    if evenement:
        v = C["evenement"]; y += v["saut_mm"] * np.clip((t - 730 - v["jour"]) / v["duree_jours"], 0, 1)
    return t, temp, y


def jour(x): return x.reshape(-1, 24).mean(axis=1)


def ajuster(t, y, temp=None):
    X = np.column_stack([np.ones_like(t), t / AN] + ([temp] if temp is not None else []))
    return X, np.linalg.lstsq(X, y, rcond=None)[0]


alea = np.random.default_rng(C["graine"])
t, temp, y = serie(3, alea, evenement=True)
tj, Tj, yj = jour(t), jour(temp), jour(y)
a2 = tj < 730
X, coef = ajuster(tj[a2], yj[a2], Tj[a2])
reste = yj[a2] - X @ coef
bloc, tirages = 60, []                       # réplication par blocs de 60 jours : les écarts lents restent entiers
for _ in range(2000):
    debut = alea.integers(0, a2.sum() - bloc, a2.sum() // bloc + 1)
    r = np.concatenate([reste[d:d + bloc] for d in debut])[:a2.sum()]
    tirages.append(np.linalg.lstsq(X, X @ coef + r, rcond=None)[0][1])
lente, rapide = np.percentile(tirages, [10, 90])
corrige = yj - coef[2] * (Tj - Tj[a2].mean())
ete = (tj > 60) & (tj < 150)
R["capteur"] = {"vitesse": coef[1], "lente": lente, "rapide": rapide, "thermique": coef[2], "ouverture_2ans": coef[0] + coef[1] * 730 / AN + coef[2] * Tj[a2].mean(),
                "brut_printemps": ajuster(tj[ete], yj[ete])[1][1], "saison": float(np.ptp(np.convolve(coef[2] * Tj[a2], np.ones(30) / 30, "valid"))), "journalier": float(np.median(np.ptp(y[:730 * 24].reshape(-1, 24), axis=1)))}

# Combien de temps mesurer : 300 capteurs semblables, écart entre la vitesse trouvée et la vraie
duree = []
series = [tuple(map(jour, serie(2, alea))) for _ in range(300)]
for mois in (3, 6, 12, 24):
    n = round(mois * 730 / 24); l = {"mois": mois}
    for nom, avec in (("brut", False), ("corrige", True)):
        ecarts = [abs(ajuster(a[:n], c[:n], b[:n] if avec else None)[1][1] - C["vitesse_mm_an"]) for a, b, c in series]
        l[nom] = float(np.percentile(ecarts, 90))
    duree.append(l)
R["duree"] = duree

# Troisième année : deux règles d'alerte ; la correction et la tendance viennent des deux premières années seulement
brut24 = np.array([np.ptp(y[max(0, i - 23):i + 1]) for i in range(len(y))])
al_brut = np.unique(np.floor(t[(t >= 730) & (brut24 > C["seuil_brut_24h"])]).astype(int)) - 730
ecart = corrige - (corrige[a2].mean() + coef[1] * (tj - tj[a2].mean()) / AN)
sept = np.concatenate([np.zeros(7), ecart[7:] - ecart[:-7]])
al_cor = np.flatnonzero((tj >= 730) & (sept > C["seuil_corrige_7j"])) - 730
v = C["evenement"]; vrai = lambda d: (d >= v["jour"]) & (d <= v["jour"] + v["duree_jours"] + 6)
R["alertes"] = {"brut_faux": int((~vrai(al_brut)).sum()), "brut_vrai": int(vrai(al_brut).sum()), "corrige_faux": int((~vrai(al_cor)).sum()), "corrige_vrai": int(vrai(al_cor).sum()),
                "corrige_retard": int(al_cor[vrai(al_cor)].min() - v["jour"]) if vrai(al_cor).any() else None, "ouverture_3ans": float(corrige[-30:].mean())}

fig, axs = plt.subplots(2, 1, figsize=(6.9, 3.7), sharex=True, layout="constrained")
axs[0].plot(tj[a2] / 30.44, yj[a2], color=BLEU, lw=1); axs[0].set_title("Ouverture mesurée, moyenne de chaque jour (mm)", loc="left", fontsize=8.5, color=ENCRE)
axs[1].plot(tj[a2] / 30.44, corrige[a2], color=BLEU, lw=1); axs[1].plot(tj[a2] / 30.44, corrige[a2].mean() + coef[1] * (tj[a2] - tj[a2].mean()) / AN, color=ROUGE, lw=2)
axs[1].set_title("La même, effet de la température retiré (mm)", loc="left", fontsize=8.5, color=ENCRE); axs[1].text(12.3, axs[1].get_ylim()[0] + .25, f"tendance : {coef[1]:.2f} mm par an".replace(".", ","), color=ENCRE)
axs[1].set_xlabel("mois depuis la pose"); axs[1].set_xticks(range(0, 25, 3)); axs[1].set_xlim(0, 24)
for ax in axs: virgule(ax); ax.set_ylim(3.4, 7)
ecrire(fig, "capteur")

fig, axs = plt.subplots(2, 1, figsize=(6.9, 3.5), sharex=True, layout="constrained")
h3 = t >= 730; j3 = tj >= 730; journalier = brut24[h3].reshape(-1, 24).max(axis=1); jj = np.arange(len(journalier))
for ax, val, seuil, titre in ((axs[0], journalier, C["seuil_brut_24h"], "Mesure brute : variation sur 24 heures (mm)"), (axs[1], sept[j3], C["seuil_corrige_7j"], "Mesure corrigée : variation sur 7 jours, hors tendance (mm)")):
    ax.axvspan(v["jour"], v["jour"] + v["duree_jours"], color=OCRE, alpha=.35, lw=0); ax.plot(jj, val, color=BLEU, lw=1); ax.axhline(seuil, color=ENCRE, lw=1, ls=(0, (4, 3)))
    ax.plot(jj[val > seuil], val[val > seuil], "o", ms=3.6, color=ROUGE, mec="white", mew=.4); ax.set_title(titre, loc="left", fontsize=8.5, color=ENCRE); virgule(ax)
axs[0].text(v["jour"] - 3, axs[0].get_ylim()[1] * .93, "crue", ha="right", color=ENCRE); axs[1].set_xlabel("jours de la troisième année"); axs[1].set_xlim(0, 365)
ecrire(fig, "alertes")

# ---- Parc -----------------------------------------------------------------------------------------------------------------
P = E["parc"]; alea = np.random.default_rng(P["graine"]); N = P["ponts"]; K = P["cinetique"]
logit = lambda p: np.log(p / (1 - p)); expit = lambda x: 1 / (1 + np.exp(-x))
vraie = alea.choice(5, N, p=P["repartition"]); cin = alea.choice(3, N, p=K["part"]); aff = alea.random(N) < P["affouillement"]["part"]; enjeu = alea.choice(4, N, p=P["enjeu"]) + 1
p_vrai = np.clip(np.array(P["p_classe"])[vraie] * np.array(K["effet"])[cin] * np.where(aff, P["affouillement"]["effet"], 1), 0, .6)
cote = np.clip(vraie + np.where(alea.random(N) < P["erreur_classe"], alea.choice([-1, 1], N), 0), 0, 4)
inconnue = alea.random(N) < K["inconnue"]; retard = alea.random(N) < P["retard"]
p_vu = np.where(inconnue, np.array(P["p_classe"])[cote] * np.dot(K["part"], K["effet"]), np.array(P["p_classe"])[cote] * np.array(K["effet"])[cin]) * np.where(aff, P["affouillement"]["effet"], 1)
irp = expit(logit(np.clip(p_vu, 1e-5, .6)) + alea.normal(0, P["erreur_estimation"], N))
G = np.array([1, 2, 2, 3, 4])[cote]; Pn = np.where(inconnue, 2, np.array([1, 3, 4])[cin]); gpc = G * Pn * enjeu
bornes = [0, .02, .10, .25, 1.01]; niveau = np.digitize(irp, bornes) - 1
(ICI / "donnees/parc.csv").write_text("classe;gpc;irp;enjeu;retard;inconnue;riviere\n" + "".join(f"{P['classes'][cote[i]]};{gpc[i]};{irp[i]:.5f};{enjeu[i]};{int(retard[i])};{int(inconnue[i])};{int(aff[i])}\n" for i in range(N)), encoding="utf-8", newline="\n")
R["parc"] = {"classes": np.bincount(cote, minlength=5).tolist(), "niveaux": np.bincount(niveau, minlength=4).tolist(), "attendus": float(irp.sum()), "vrais": float(p_vrai.sum()),
             "retard": int(retard.sum()), "inconnue": int(inconnue.sum()), "caches": int(((irp >= .02) & (cote <= 2)).sum()), "caches_10": int(((irp >= .10) & (cote <= 2)).sum()), "calmes": int(((irp < .02) & (cote >= 3)).sum()), "cote3": int((cote >= 3).sum()),
             "niveau_classe": [[int(((cote == c) & (niveau == k)).sum()) for k in range(4)] for c in range(5)], "au_moins_un": float(1 - np.prod(1 - irp)), "gpc36": int((gpc >= 36).sum()), "caches_riviere": int(((irp >= .02) & (cote <= 2) & aff).sum()), "calmes_stables": int(((irp < .02) & (cote >= 3) & ~inconnue & (cin == 0)).sum())}
egal = alea.random(N) * 1e-3
ordres = {"Cote d'état": cote + egal, "G × P × C": gpc + egal, "IRP": irp, "IRP ÷ seuil": irp / np.array(P["seuil_enjeu"])[enjeu - 1]}
M = P["moyens"]; vital = enjeu >= 3
def part(note, qui): tete = np.argsort(-note)[:M]; m = np.zeros(N, bool); m[tete] = True; return float(p_vrai[m & qui].sum() / p_vrai[qui].sum())
R["priorites"] = [{"nom": n, "tous": part(o, np.ones(N, bool)), "vital": part(o, vital)} for n, o in ordres.items()]
fig, ax = plt.subplots(figsize=(5.3, 2.9), layout="constrained")
for (nom, o), coul in zip(list(ordres.items())[:3], (OCRE, ROUGE, BLEU)):
    cumul = np.concatenate([[0], np.cumsum(p_vrai[np.argsort(-o)])]) / p_vrai.sum() * 100
    ax.plot(range(N + 1), cumul, color=coul, lw=2, label=nom)
ax.plot([0, N], [0, 100], color=GRIS, lw=1, ls=(0, (2, 3))); ax.text(300, 22, "au hasard", color=ENCRE); ax.axvline(M, color=ENCRE, lw=.8); ax.text(M + 5, 4, f"{M} ponts par an", color=ENCRE)
ax.set_xlim(0, 400); ax.set_ylim(0, 100); ax.set_xlabel("ponts traités, dans l'ordre de chaque méthode"); ax.set_ylabel("désordres graves évités (%)"); ax.legend(frameon=False, loc="upper right", bbox_to_anchor=(1, .72), labelcolor=ENCRE)
ecrire(fig, "priorites")

# Vérification : ce qui est annoncé, ce qui arrive, sur plusieurs campagnes
arrive = alea.random((P["campagnes"], N)) < p_vrai
noms = ["faible", "modéré", "élevé", "critique"]
R["verification"] = [{"niveau": noms[k], "ponts": int((niveau == k).sum() * P["campagnes"]), "annonce": float(irp[niveau == k].sum() * P["campagnes"]), "double": float(np.minimum(1, 2 * irp[niveau == k]).sum() * P["campagnes"]), "observe": int(arrive[:, niveau == k].sum())} for k in range(4)]
brier = lambda p: float(((p - arrive) ** 2).mean())
R["brier"] = {"irp": brier(irp), "double": brier(np.minimum(1, 2 * irp)), "sans": brier(np.full(N, arrive.mean()))}

# ---- Vieillissement -------------------------------------------------------------------------------------------------------
V = E["vieillissement"]; S = P["classes"]; Q = np.eye(5)
for i, r in enumerate(V["rester"]): Q[i, i], Q[i, i + 1] = r, 1 - r
def vieillir(politique, cout):
    x = np.bincount(cote, minlength=5) / N; etats, dep = [x], [0.]
    for _ in range(V["periodes"]):
        x = x @ Q; d = 0
        for c, q in politique.items():
            k = S.index(c); m = q * x[k]; x[k] -= m; x[1] += m; d += m * N * cout[c]
        etats.append(x.copy()); dep.append(dep[-1] + d)
    return np.array(etats), np.array(dep)
bilan = {n: vieillir(p, V["cout"]) for n, p in V["politiques"].items()}
R["vieillissement"] = [{"nom": n, "debut": float(e[0, 3:].sum()), "fin": float(e[-1, 3:].sum()), "depense": float(d[-1])} for n, (e, d) in bilan.items()]
R["sejour"] = [V["periode"] / (1 - r) for r in V["rester"]]
def ecart_cout(f):
    c = {"2E": 1, "3": f, "3U": f * V["cout"]["3U"] / V["cout"]["3"]}
    return vieillir(V["politiques"]["Entretenir et réparer"], c)[1][-1] - vieillir(V["politiques"]["Réparer"], c)[1][-1]
bas, haut = .1, 200.
for _ in range(50):
    m = (bas + haut) / 2; bas, haut = (m, haut) if ecart_cout(m) > 0 else (bas, m)
R["cout_egal"] = bas
fig, axs = plt.subplots(1, 2, figsize=(6.9, 2.6), layout="constrained"); ans = np.arange(V["periodes"] + 1) * V["periode"]
for (n, (e, d)), coul in zip(bilan.items(), (GRIS, OCRE, BLEU)):
    axs[0].plot(ans, 100 * e[:, 3:].sum(axis=1), color=coul, lw=2, label=n); axs[1].plot(ans, d, color=coul, lw=2)
axs[0].set_title("Ponts en 3 ou 3U (%)", loc="left", fontsize=8.5, color=ENCRE); axs[1].set_title("Dépense cumulée (1 = un entretien)", loc="left", fontsize=8.5, color=ENCRE)
axs[0].set_ylim(0); axs[0].legend(frameon=False, loc="upper left", labelcolor=ENCRE)
for ax in axs: ax.set_xlabel("années"); ax.set_xlim(0, ans[-1])
ecrire(fig, "vieillissement")

# ---- Courbe de probabilité ------------------------------------------------------------------------------------------------
F = E["pont"]["fissure"]; marge = F["seuil_mm"] - R["capteur"]["ouverture_2ans"]
d = [marge / (rapide * F["facteur_avenir"]), marge / coef[1], marge / (lente / F["facteur_avenir"])]
R["delais_fissure"] = d; R["marge"] = marge
h = np.linspace(0, 12, 400); fig, ax = plt.subplots(figsize=(5.3, 2.6), layout="constrained")
ax.plot(h, [100 * proba(d, x) for x in h], color=BLEU, lw=2); ax.plot(h, 100 * (1 - (1 - 1 / E["pont"]["affouillement"]["retour"]) ** h), color=OCRE, lw=2)
for x, q, n in zip(d, (10, 50, 90), ("P10", "P50", "P90")): ax.plot(x, q, "o", color=BLEU, ms=8, mec="white", mew=1.5); ax.annotate(n, (x, q), xytext=(-7, 5), textcoords="offset points", ha="right", color=ENCRE)
ax.text(8.6, 74, "fissure : progressif", color=ENCRE, ha="left"); ax.text(8.6, 22, "crue : déclenché", color=ENCRE, ha="left"); ax.set_xlim(0, 12); ax.set_ylim(0, 100); ax.set_xlabel("années"); ax.set_ylabel("probabilité (%)"); ax.set_xticks([0, 1, 5, 10])
ecrire(fig, "probabilite")

# ---- Mur de soutènement : stabilité selon la hauteur d'eau, par mètre, sans coefficient de sécurité ---------------------------
M = E["mur"]; tan = np.tan(np.radians(M["phi"])); ka = np.tan(np.radians(45 - M["phi"] / 2)) ** 2


def stabilite(w):
    """Arrière vertical, devant en pente ; sous-pression en triangle sous la base."""
    H, B, d, s = M["H"], M["base"], M["base"] - M["tete"], M["H"] - w
    poids = [(M["gamma_mur"] * M["tete"] * H, B - M["tete"] / 2), (M["gamma_mur"] * d * H / 2, d * 2 / 3)]
    pousse = [(ka * M["q"] * H, H / 2), (ka * M["gamma_terre"] * s * s / 2, w + s / 3), (ka * M["gamma_terre"] * s * w, w / 2), (ka * (M["gamma_sature"] - 9.81) * w * w / 2, w / 3), (9.81 * w * w / 2, w / 3)]
    U = 9.81 * w * B / 2; N = sum(p for p, _ in poids) - U
    return (sum(p * x for p, x in poids) - U * B * 2 / 3) / sum(p * z for p, z in pousse), N * tan / sum(p for p, _ in pousse)


bas, haut = 0., M["H"]
for _ in range(50):
    m = (bas + haut) / 2; bas, haut = (m, haut) if min(stabilite(m)) > 1 else (bas, m)
R["mur"] = {"eau_critique": bas, "niveaux": [{"eau": w, "renversement": stabilite(w)[0], "glissement": stabilite(w)[1]} for w in (0, .5, 1, 1.5, 2)]}
w = np.linspace(0, 2.4, 100); fig, ax = plt.subplots(figsize=(5.3, 2.7), layout="constrained"); S = np.array([stabilite(x) for x in w])
ax.plot(w, S[:, 0], color=OCRE, lw=2); ax.plot(w, S[:, 1], color=BLEU, lw=2); ax.axhline(1, color=ENCRE, lw=1, ls=(0, (4, 3))); ax.plot(bas, 1, "o", color=ROUGE, ms=8, mec="white", mew=1.5)
ax.text(.05, S[0, 0] + .07, "il bascule", color=ENCRE); ax.text(.05, S[0, 1] - .2, "il glisse", color=ENCRE); ax.text(1.75, 1.03, "1 : le mur part", color=ENCRE, ha="right"); ax.annotate(f"{bas:.2f} m d'eau".replace(".", ","), (bas, 1), xytext=(-6, -14), textcoords="offset points", ha="right", color=ENCRE)
ax.set_xlim(0, 2.4); ax.set_ylim(.4, 2.2); ax.set_xlabel("hauteur d'eau derrière le mur (m)"); ax.set_ylabel("résistance ÷ poussée"); virgule(ax, x=True)
ecrire(fig, "mur")

# ---- Carbonatation : la racine du temps, et la droite qui trompe --------------------------------------------------------------
K = E["recent"]["carbonatation"]; age = 2026 - E["recent"]["annee"]; t = np.linspace(0, 110, 300); fig, ax = plt.subplots(figsize=(5.3, 2.7), layout="constrained")
ax.fill_between(t, K["front_min_mm"] * np.sqrt(t / age), K["front_max_mm"] * np.sqrt(t / age), color=BLEU, alpha=.15, lw=0); ax.plot(t, K["front_mm"] * np.sqrt(t / age), color=BLEU, lw=2); ax.plot(t, K["front_mm"] * t / age, color=OCRE, lw=1.5, ls=(0, (4, 3)))
ax.axhline(K["enrobage_mm"], color=ENCRE, lw=1); ax.text(1, K["enrobage_mm"] + .8, "les aciers", color=ENCRE); ax.plot(age, K["front_mm"], "o", color=ROUGE, ms=8, mec="white", mew=1.5); ax.text(age + 2, K["front_mm"] - 2.6, "mesure de 2026", color=ENCRE)
ax.text(76, 37, "en ligne droite : faux", color=ENCRE, ha="right"); ax.text(109, 20.5, "en racine du temps", color=ENCRE, ha="right")
ax.set_xlim(0, 110); ax.set_ylim(0, 40); ax.set_xlabel("âge du béton (ans)"); ax.set_ylabel("béton carbonaté (mm)"); ecrire(fig, "carbonatation")

# ---- Un désordre par type d'ouvrage, sur la même échelle ----------------------------------------------------------------------
P_, F_ = E["ancien"]["poutre"], E["doute"]; ans = (P_["sain_2026_cm"] - P_["minimum_cm"]) / ((P_["sain_2022_cm"] - P_["sain_2026_cm"]) / 4); da = [ans / F_["B"], ans, ans * F_["B"]]
Q = E["recent"]["poteau"]; ans = (Q["mesure_mm"] - Q["diametre_mm"] * np.sqrt(1 - Q["perte_section"])) / (2 * Q["vitesse_rayon_um"] / 1000); dr = [ans / F_["B"], ans, ans * F_["B"]]
R["delais_poutre"], R["delais_poteau"] = da, dr; h = np.linspace(0, 10, 300); S = E["seuils"]
fig, axs = plt.subplots(1, 4, figsize=(6.9, 2.1), sharey=True, layout="constrained")
for ax, titre, f, seuil in zip(axs, ("Ancien : poutre", "Récent : poteau", "Pont : fissure", "Mur : eau"), (lambda x: proba(da, x), lambda x: proba(dr, x), lambda x: proba(d, x), lambda x: 1 - (1 - 1 / M["retour"]) ** x), (S["importante"], S["importante"], S["importante"], S["majeure"])):
    y = np.array([f(x) for x in h]); ax.plot(h, 100 * y, color=BLEU, lw=2); ax.axhline(100 * seuil, color=ROUGE, lw=1, ls=(0, (4, 3))); i = np.argmax(y >= seuil); ax.plot(h[i], 100 * seuil, "o", color=ROUGE, ms=7, mec="white", mew=1.3)
    ax.set_title(titre, loc="left", fontsize=8.5, color=ENCRE); ax.set_xlim(0, 10); ax.set_ylim(0, 100); ax.set_xticks([0, 1, 5, 10]); ax.set_xlabel("années")
axs[0].set_ylabel("probabilité (%)"); ecrire(fig, "types")

arrondi = lambda x: {k: arrondi(w) for k, w in x.items()} if isinstance(x, dict) else [arrondi(w) for w in x] if isinstance(x, list) else round(float(x), 5) if isinstance(x, (float, np.floating)) else x
(ICI / "donnees/resultats.json").write_text(json.dumps(arrondi(R), ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
print(json.dumps(arrondi(R), ensure_ascii=False))
