"""complements.py — ce que le contre-calcul oublie souvent : le chariot, les pieds inégalement chargés, l'effet dynamique, l'ancrage et
l'arrêt des barres de la poutre, le remblai mou sous le dallage. Écrit donnees/complements.json et deux figures.

    python travail/outils/complements.py        (just complements ; après calculs, mezzanine et comparer)

Sources : EN 1991-1-1, 6.3.2.3, tableaux 6.5 et 6.6 (chariots) ; DTU 13.3 (2005), 6.2.1 et 6.2.2 (charges roulantes) ;
EN 1992-1-1, 8.4.2 à 8.4.4, 9.2.1.3 et 9.2.1.4 (ancrage et arrêt des barres).
"""
from __future__ import annotations

import json
import math

import calculs as C
import courbes as G
import fil_rouge as FR

DON = FR.Path(__file__).resolve().parents[1] / "guide" / "donnees"
lire = lambda n: json.loads((DON / f"{n}.json").read_text(encoding="utf-8"))
D, LOG, MZ = lire("fil_rouge"), lire("comparaison_logiciels"), lire("mezzanine")
A, B, Z, M = D["A"], D["B"], D["C"], D["machine"]
H, Deq, s, sl = A["H"], A["Deq"], A["s"], A["beton"]["sigma_lim"]
GG, GQ = C.GAMMA_G, C.GAMMA_Q
PIC = max(LOG[k]["centre"]["sigma"] for k in ("pynite", "calculix")) / A["m1"]["contributions"][0]["sr"]              # éléments finis / formule, sous une charge de 20 × 20 cm au centre d'un panneau
b, Lp, Ld, gp, gd = B["donnees"], B["donnees"]["Lp"], B["L"], B["g_poutre"], B["g_dalle"]
MRd, MRt = B["dalle"]["flex"]["MRd"], B["machine_dalle"]["MRt"]
MRp, VRp = B["poutre"]["flex"]["MRd"], B["poutre"]["vt"]["VRd"]
Q_PRES = MZ["q_present"]
am = 0.20 + 2 * (b["h"] + b["chape"])


def centre(points):
    """Taux au centre d'un panneau sous la première charge : formules du DTU, puis avec la pointe de contrainte des éléments finis."""
    r = C.centre_multiple(points, points[0][1:], H, Deq, sl)["taux"]
    seul = C.centre_multiple(points[:1], points[0][1:], H, Deq, sl)["taux"]
    return r, r + (PIC - 1) * seul


def dalle(files):
    """files : [(charge de calcul kN, largeur chargée m, abscisse m)] ; dalle isostatique, largeur mobilisée comme à la partie Dalle sur poutres."""
    lc = [C.largeur_charge_concentree(bp, b["h"], b["chape"], min(x, Ld - x), Ld, 1e9) for _, bp, x in files]
    tl = lambda bs: C.moment_max_poutre_isostatique(Ld, GG * gd, [(q / be, x) for (q, _, x), be in zip(files, bs)])["Mmax"] / MRd
    r = C.largeurs_files([(q, l["bm"], l["bem"]) for (q, _, _), l in zip(files, lc)], am, MRt, tl)
    return max(r["long"], r["trans"])


def poutre(ponct, q=0.0):
    r = C.moment_max_poutre_isostatique(Lp, GG * gp + GQ * q * b["entraxe"], ponct)
    return r["Mmax"] / MRp, r["Vmax"] / VRp


# ---- 1. Les chariots ----------------------------------------------------------------------------------------------------
CLASSES = [("FL 1", 21, 10, 0.85, 26), ("FL 2", 31, 15, 0.95, 40), ("FL 3", 44, 25, 1.00, 63)]     # à vide, levée, voie, essieu
CT, DYN = 1.20, 1.15                          # DTU 13.3 : stockages courants, majoration dynamique
PHI = 1.40                                    # EN 1991-1-1, 6.3.2.3 (4) : pneumatiques ; 2,00 pour des bandages pleins
D_R = 0.10                                    # roue de 20 × 20 cm au ras du joint
chi, Lc, Kc = Z["chi"], Z["L"], Z["catalogue"]
chariots = []
for nom, vide, levee, voie, essieu in CLASSES:
    r = essieu / 2 * CT * DYN
    d = math.hypot(D_R, D_R + voie)
    c_dtu, c_ef = centre([(r, 0, 0), (r, voie, 0)])
    ligne = dict(nom=nom, vide=vide, levee=levee, voie=voie, essieu=essieu, roue=essieu / 2, roue_dallage=r, centre=c_dtu, centre_ef=c_ef,
                 bord_lisse=C.bord_enveloppe([(r, D_R, 0), (r, D_R, voie)], H, s, 0.0, sl)["taux"],
                 bord_scie=C.bord_enveloppe([(r, D_R, 0), (r, D_R, voie)], H, s, 0.5, sl)["taux"],
                 angle_lisse=C.angle([(r, D_R * math.sqrt(2)), (r, d)], H, Deq, s, 0.0, sl)["taux"],
                 angle_scie=C.angle([(r, D_R * math.sqrt(2)), (r, d)], H, Deq, s, 0.5, sl)["taux"])
    P = GQ * PHI * essieu
    ligne["dalle"] = dalle([(P, voie + 0.2, Ld / 2)])                       # essieu parallèle aux poutres, au milieu de la travée de dalle
    ligne["poutre"], _ = poutre([(P, Lp / 2)])                              # essieu à l'aplomb de la poutre, à mi-portée
    ligne["poutre_charge"], _ = poutre([(P, Lp / 2)], Q_PRES)               # avec le stockage actuel autour
    ligne["poutre_V"] = poutre([(P, 0.5)], Q_PRES)[1]
    ligne["dalle_plein"] = dalle([(GQ * 2.0 * essieu, voie + 0.2, Ld / 2)])
    R = P / 2                                                               # la voie dépasse l'entraxe : une roue par poutrelle
    assert voie > chi
    ligne["poutrelle"] = (Z["MG"] + R * Lc / 4) / Kc["MRdu"]
    # essieu dans le sens des poutrelles : les deux roues sur la même, à la place la plus défavorable
    ligne["poutrelle_sens"] = max(C.moment_max_poutre_isostatique(Lc, GG * Z["g"] * chi, [(R, x), (R, x + voie)])["Mmax"] for x in (0.05 + i * (Lc - voie - 0.1) / 200 for i in range(201))) / Kc["MRdu"]
    ligne["poutrelle_V"] = (GG * Z["g"] * chi * Lc / 2 + R) / Z["VRd"]
    ligne["table"] = PHI * essieu / 2 / Z["table"]["Q_adm"]
    chariots.append(ligne)

# ---- 2. Les pieds inégalement chargés, l'effet dynamique ----------------------------------------------------------------
Q, a_, c_ = M["Q"], M["entraxe_long"], M["entraxe_court"]
x1, x2, y1, y2 = Ld / 2 - c_ / 2, Ld / 2 + c_ / 2, Lp / 2 - a_ / 2, Lp / 2 + a_ / 2


def presse(q1, q2, q3, q4):
    """Pieds 1 (x1, y1), 2 (x1, y2), 3 (x2, y1), 4 (x2, y2) ; charges de service. x le long de la dalle, y le long des poutres."""
    ordre = sorted([(q1, 0, 0), (q2, a_, 0), (q3, 0, c_), (q4, a_, c_)], reverse=True)
    c1, c2 = centre([p for p in ordre if p[0] > 0])
    pieds, files = [(q1, x1, y1), (q2, x1, y2), (q3, x2, y1), (q4, x2, y2)], []
    for x in (x1, x2):
        f = [(q, y) for q, xx, y in pieds if xx == x and q > 0]
        # file entière (largeur a + 0,20 m) ou pied le plus chargé seul : le plus sévère des deux, le même choix
        # des deux côtés : les mélanger, avec une proportion d'étalement commune, surestimait la dalle (1,10 au lieu de 1,08)
        files.append([(GQ * sum(q for q, _ in f), (a_ if len(f) > 1 else 0) + 0.2, x), (GQ * max(q for q, _ in f), 0.2, x)])
    # pieds égaux : files entières, comme à la partie Dalle sur poutres (un pied seul y donnerait 2 % de plus)
    d_ = max(dalle([files[0][i], files[1][i]]) for i in ((0,) if q1 == q2 == q3 == q4 else (0, 1)))
    gauche = [(GQ * q * (Ld - x) / Ld, y) for q, x, y in pieds if q > 0]
    droite = [(GQ * q * x / Ld, y) for q, x, y in pieds if q > 0]
    return dict(pieds=[q1, q2, q3, q4], centre=c1, centre_ef=c2, dalle=d_, poutre=max(poutre(gauche)[0], poutre(droite)[0]))


pieds = dict(egaux=presse(Q, Q, Q, Q), demi=presse(1.5 * Q, 0.5 * Q, 0.5 * Q, 1.5 * Q), diagonale=presse(2 * Q, 0, 0, 2 * Q))
assert abs(pieds["egaux"]["centre"] - A["m1"]["taux"]) < 1e-3
assert abs(pieds["egaux"]["dalle"] - B["machine_dalle"]["taux_max"]) < 5e-3
assert abs(pieds["egaux"]["poutre"] - B["machine_poutre"]["taux"]) < 0.02, (pieds["egaux"]["poutre"], B["machine_poutre"]["taux"])
MGp = GG * gp * Lp ** 2 / 8


def coef_max(f):
    """Plus grand coefficient appliqué à la presse, pieds égaux, qui laisse le taux à 1."""
    lo, hi = 0.0, 10.0
    for _ in range(50):
        k = (lo + hi) / 2
        lo, hi = (k, hi) if f(k) <= 1 else (lo, k)
    return lo


dyn = dict(centre=1 / pieds["egaux"]["centre"], centre_ef=1 / pieds["egaux"]["centre_ef"], poutre=coef_max(lambda k: presse(*[k * Q] * 4)["poutre"]),
           dalle=coef_max(lambda k: presse(*[k * Q] * 4)["dalle"]))

# ---- 3. Ancrage et arrêt des barres de la poutre --------------------------------------------------------------------------
PHI_B, N_B = 0.020, 4                          # 4 HA20 (relevé B-S5, B-D2)
assert abs(N_B * math.pi * PHI_B ** 2 / 4 - b["As_poutre"]) < 2e-6
fctk = 0.7 * 0.30 * b["fck"] ** (2 / 3)
fbd = 2.25 * fctk / C.GAMMA_C                  # 8.4.2 (2), barres basses : bonnes conditions, η1 = η2 = 1
fyd = b["fyk"] / C.GAMMA_S
z = 0.9 * b["d_poutre"]
POTEAU, ENROB = 0.30, 0.03                     # poteau de 30 cm ; béton laissé au bout de la barre (hypothèse)
DISPO = POTEAU - ENROB
lb_fyd = PHI_B / 4 * fyd / fbd                 # barre qui travaille à plein
lmin = max(0.3 * lb_fyd, 10 * PHI_B, 0.10)     # 8.4.4 (1), expression (8.6), pris avec σsd = fyd
qs, (lx, ly) = D["stockage"]["q"], D["stockage"]["ilot"]
CAS = dict(present=C.moment_max_poutre_isostatique(Lp, GG * gp + GQ * Q_PRES * b["entraxe"]),
           presse=C.moment_max_poutre_isostatique(Lp, GG * gp, [(GQ * Q, y1), (GQ * Q, y2)]),
           presse_autour=C.moment_max_poutre_isostatique(Lp, GG * gp + GQ * Q_PRES * b["entraxe"], [(GQ * Q, y1), (GQ * Q, y2)]))
VRd25 = b["Asw"] / b["s"] * z * fyd * 1000 * 2.5


def ancrage(V, n, crosse=False):
    """V au nu de l'appui (pris à l'axe : prudent) ; on choisit la plus petite inclinaison cot θ que les cadres permettent."""
    out = {}
    for nom, cot in (("raide", 2.5), ("doux", max(1.0, 2.5 * V / VRd25))):
        F = V * cot / 2                                                     # 9.2.1.4 (2), expression (9.3), al = z cot θ / 2
        sig = F / (n * math.pi * PHI_B ** 2 / 4) / 1000
        lbd = max((0.7 if crosse else 1.0) * PHI_B / 4 * sig / fbd, lmin)
        out[nom] = dict(cot=cot, F=F, sigma=sig, lbd=lbd, taux=lbd / DISPO)
    return out


anc = {k: {str(n): ancrage(r["Vmax"], n) for n in (4, 2)} | dict(V=r["Vmax"], crosse2=ancrage(r["Vmax"], 2, True)) for k, r in CAS.items()}


def moment(x, q, ponct):
    r = C.moment_max_poutre_isostatique(Lp, q, ponct, n=2)
    return r["Ra"] * x - q * x * x / 2 - sum(P * (x - a) for P, a in ponct if x > a)


# où deux barres suffisent : moment décalé de al (9.2.1.3 (2)), cot θ = 2,5, sous la presse avec le plancher vide autour
charge = (GG * gp, [(GQ * Q, y1), (GQ * Q, y2)])
MR2 = MRp / 2                                  # deux barres sur quatre ; le bras de levier augmente un peu : prudent
xs = [i * Lp / 2 / 2000 for i in range(2001)]
dec = lambda x, c, al_: moment(min(Lp / 2, x + al_), *c)


def arreter(cot):
    """Deux barres sur quatre peuvent s'arrêter à x_arret de l'axe du poteau : x_th, où deux suffisent, moins leur ancrage."""
    al_ = z * cot / 2
    x = next(x for x in xs if dec(x, charge, al_) >= MR2)
    return dict(cot=cot, al=al_, x_th=x, x_arret=x - lb_fyd)


arret = dict(raide=arreter(2.5), doux=arreter(anc["presse"]["4"]["doux"]["cot"]), MR2=MR2, lbd=lb_fyd, L=Lp)
al, x_th = arret["raide"]["al"], arret["raide"]["x_th"]

# ---- 4. Un remblai mou sous la couche de forme -----------------------------------------------------------------------------
F2 = next(f for f in A["forages"] if f["nom"] == A["pire"])


def sol(ep, Es):
    """Remplace le haut du limon par ep mètres de remblai de module Es (MPa)."""
    cs = []
    for c in F2["couches"]:
        if c["nom"] == "limon" and ep:
            e = min(ep, c["ep"])
            cs.append(dict(nom="remblai", ep=e, Es=Es))
            if c["ep"] - e > 1e-6:
                cs.append(dict(c, ep=c["ep"] - e))
        else:
            cs.append(dict(c))
    D_ = C.deq_multicouche(A["beton"]["Ebv"], H, [dict(nom=c["nom"], ep=c["ep"], Es=c["Es"]) for c in cs])["Deq"]
    q_ = sl * 1000 * H ** 2 / (6 * 0.035 * D_ ** 2)
    return dict(ep=ep, Es=Es, Deq=D_, q_adm=q_, taux_ilot=qs / q_)


E_l = next(c["Es"] for c in F2["couches"] if c["nom"] == "limon")
ep_l = next(c["ep"] for c in F2["couches"] if c["nom"] == "limon")
remblai = dict(sain=sol(0, 0), demi=sol(1.0, E_l / 2), quart=sol(1.0, E_l / 4), E_limon=E_l, ep_limon=ep_l)
assert abs(remblai["sain"]["q_adm"] / A["adm"]["q_adm"] - 1) < 2e-3

(DON / "complements.json").write_text(json.dumps(dict(
    chariots=chariots, Ct=CT, dyn_dtu=DYN, phi=PHI, pic=PIC, pieds=pieds, dyn=dyn, remblai=remblai,
    ancrage=dict(cas=anc, fbd=fbd, lb_fyd=lb_fyd, lmin=lmin, dispo=DISPO, poteau=POTEAU, enrob=ENROB, VRd25=VRd25, z=z), arret=arret), ensure_ascii=False, indent=1), encoding="utf-8")

# ---- Figures ------------------------------------------------------------------------------------------------------------------
plt = G.plt
ROUGE, VERT, GRIS = "#c0392b", "#2e7d5b", "#8a8a8a"
fig, ax = plt.subplots(figsize=(6.6, 2.5))
lignes = [("Pied de la presse", Q)] + [(f"Roue de {c['nom']}, levée {G.nb(c['levee'], 0)} kN", c["roue_dallage"]) for c in chariots]
lim_c, lim_l = A["adm"]["Q_centre"] / PIC, A["adm"]["angles"]["aucun"]
for i, (nom, v) in enumerate(lignes[::-1]):
    ax.barh(i, v, 0.55, color="#257de0" if nom.startswith("Roue") else "#f47230")
    ax.text(v - 0.6, i, G.nb(v, 0) + " kN", va="center", ha="right", fontsize=8, color="white", fontweight="bold")
for x, t in ((lim_l, "angle d'arrêts\nlisses"), (lim_c, "centre du panneau\n(éléments finis)")):
    ax.axvline(x, color=ROUGE, lw=1.2, ls="--")
    ax.text(x, 3.55, t, ha="center", va="bottom", fontsize=7.5, color=ROUGE)
ax.set_yticks(range(4), [l[0] for l in lignes[::-1]], fontsize=8.5)
ax.set_xlim(0, 50), ax.set_ylim(-0.5, 3.5), ax.grid(False), ax.set_xlabel("Charge sur le dallage (kN), majorations du DTU comprises pour les roues")
G.enregistrer(fig, "chariot_dallage")

fig, ax = plt.subplots(figsize=(6.6, 2.9))
ax.plot(xs, [moment(x, *charge) for x in xs], color=GRIS, lw=1, ls="--")
ax.plot(xs, [dec(x, charge, al) for x in xs], color="#257de0", lw=1.6)
ax.plot([0, Lp / 2], [MRp, MRp], color=VERT, lw=1.2), ax.plot([0, Lp / 2], [MR2, MR2], color="#f47230", lw=1.2)
ax.text(0.05, MRp + 5, "4 barres", color=VERT, fontsize=8.5), ax.text(0.05, MR2 + 5, "2 barres", color="#f47230", fontsize=8.5)
ax.text(2.55, dec(1.6, charge, al) - 22, "moment appliqué", color=GRIS, fontsize=8), ax.text(1.05, dec(0.95, charge, al) - 62, "le même, décalé\npar les fissures inclinées", color="#257de0", fontsize=8)
ax.plot([x_th, x_th], [0, MR2], color=ROUGE, lw=1, ls=":")
ax.annotate("", (max(0.0, x_th - lb_fyd), 22), (x_th, 22), arrowprops=dict(arrowstyle="<->", color=ROUGE, lw=1))
ax.text(x_th + 0.06, 14, "ancrage " + G.nb(lb_fyd, 2) + " m", color=ROUGE, fontsize=8, ha="left")
ax.set_xlim(0, Lp / 2), ax.set_ylim(0, MRp * 1.12), ax.set_xlabel("Distance à l'axe du poteau (m) ; à droite, la mi-portée"), ax.set_ylabel("Moment (kN·m)")
G.virgule(ax)
G.enregistrer(fig, "arret_barres")
if __name__ == "__main__":
    f = lambda d: " ".join(f"{k}={v:.2f}" for k, v in d.items() if isinstance(v, float))
    for c in chariots: print(c["nom"], f(c))
    for k, v in pieds.items(): print(k, f(v))
    print("dyn", f(dyn))
    for k, v in anc.items(): print(k, f"V={v['V']:.0f}", {n: {m: {q: round(w, 3) for q, w in e.items()} for m, e in v[n].items()} for n in ("4", "2", "crosse2")})
    print(arret, "fbd", round(fbd, 2), "lmin", round(lmin, 3), "lb", round(lb_fyd, 3)); print({k: (f(v) if isinstance(v, dict) else v) for k, v in remblai.items()})
