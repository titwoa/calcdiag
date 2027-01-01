"""calculs.py — démonstrations chiffrées de la note : flambement sans traction, anneau de Milankovitch, effet de voûte, recalage sur le livre. Écrit donnees/resultats_calcules.json."""
import json
from math import cos, pi, sin, sqrt
from pathlib import Path

import numpy as np
from scipy.integrate import quad
from scipy.optimize import brentq, linprog, minimize_scalar

ICI = Path(__file__).resolve().parents[1]
LIVRE = json.loads((ICI / "donnees/exemples_livre.json").read_text(encoding="utf-8"))
SITE = json.loads((ICI / "donnees/site_calcules.json").read_text(encoding="utf-8"))
E1, EU = .002, .0035            # EN 1996-1-1, figure 3.2 : sommet de la parabole, puis rupture


# --- 1. Mur élastique sans traction (Yokel) : charge critique = c · (1 − 2e/t)³ · charge d'Euler
def yokel():
    # r = s + (1 − s) v² enlève la singularité en r = s
    g = lambda s: sqrt(s) * quad(lambda v: 2 * (1 - s) * v * sqrt((s + (1 - s) * v * v) / ((1 - s) * v * v)) if v else 2 * sqrt((1 - s) * s), 0, 1)[0]
    o = minimize_scalar(lambda s: -g(s), bounds=(.01, .99), method="bounded")
    return dict(s=o.x, g=-o.fun, c=9 * o.fun ** 2 / 8 * 12 / pi ** 2)


# --- 2. Φ à mi-hauteur : annexe G, et calcul direct avec la parabole-rectangle
def annexe_g(e, el, k=1000):
    u = max(0, (el / sqrt(k) - .063) / (.73 - 1.17 * e)); return max(0, 1 - 2 * e) * np.exp(-u * u / 2)


def aires(a):
    """Intégrales de σ/fk et de ε·σ/fk de 0 à a (allongement du bord comprimé)."""
    b = min(a, E1); i0 = b * b / E1 - b ** 3 / 3 / E1 ** 2; i1 = 2 * b ** 3 / 3 / E1 - b ** 4 / 4 / E1 ** 2
    return (i0 + a - E1, i1 + (a * a - E1 ** 2) / 2) if a > E1 else (i0, i1)


def section(a, k):
    """Bord comprimé a, courbure k (par épaisseur) : N et M rapportés à fk·t et fk·t²."""
    if k < 1e-9:
        return (2 * a / E1 - (a / E1) ** 2 if a < E1 else 1.), 0.
    (p0, p1), (q0, q1) = aires(a), aires(max(0, a - k)); n = (p0 - q0) / k; z = (p1 - q1) / k ** 2       # z compté depuis la fibre ε = 0
    return n, z - n * (a / k - .5)


def hauteur_max(n, e0):
    """Plus grand h/t d'un mur articulé portant n = N/(fk t) avec le même écart e0 (rapporté à t) en haut et en bas."""
    ks, ys = [0.], [0.]
    for k in np.geomspace(1e-6, .06, 220):
        f = lambda a: section(a, k)[0] - n
        if f(EU) < 0: break
        a = brentq(f, 1e-9, EU, xtol=1e-13); ks.append(k); ys.append(section(a, k)[1] / n)
    ks, ys = np.array(ks), np.array(ys); fin = int(np.argmax(ys)) + 1; ks, ys = ks[:fin], ys[:fin]
    if ys[-1] <= e0: return 0.
    prim = np.concatenate([[0], np.cumsum((ks[1:] + ks[:-1]) / 2 * np.diff(ys))])                         # y'² / 2 = ∫ κ dy
    best = 0.
    for m in np.linspace(e0 * 1.0005 + 1e-6, ys[-1], 160):
        v = np.linspace(0, 1, 160)[1:]; y = m - (m - e0) * v * v; d = np.sqrt(np.maximum(1e-16, 2 * (np.interp(m, ys, prim) - np.interp(y, ys, prim))))
        val = 2 * (m - e0) * v / d; best = max(best, 2 * np.trapezoid(np.concatenate([[val[0]], val]), np.concatenate([[0], v])))
    return best


def courbes():
    out = {}
    for e in (.05, .15, .25):
        ns = np.linspace(.04, (1 - 2 * e) * .985, 24); out[str(e)] = dict(n=ns.tolist(), h=[hauteur_max(n, e) for n in ns])
    return out


# --- 3. Anneau en plein cintre sous son poids (R = 1, poids volumique 1) : poussées mini et maxi, épaisseur mini
TH = np.linspace(0, pi / 2, 721)


def bandeau(ep):
    re, ri = 1 + ep / 2, 1 - ep / 2; return ri, re, ep * TH, (re ** 3 - ri ** 3) / 3 * (1 - np.cos(TH))


def anneau(ep, sens):
    ri, re, W, Wx = bandeau(ep); A, b = [], []                      # inconnues : H, et C = H · hauteur à la clé
    for c, s, w, m in zip(np.cos(TH), np.sin(TH), W, Wx):
        A += [[ri * c, -1], [-re * c, 1]]; b += [m - ri * w * s, re * w * s - m]
    o = linprog([sens, 0], A_ub=A, b_ub=b, bounds=[(1e-6, None), (None, None)]); return (o.x[0], o.x[1] / o.x[0]) if o.status == 0 else None


def rayon(ep, H, y0):
    _, _, W, Wx = bandeau(ep); return (H * y0 + Wx) / (H * np.cos(TH) + W * np.sin(TH))


def jeu(d, t, l):
    """Vide total d au bord : chaque demi-mur, rigide, tourne de p jusqu'à se caler. Le coin avance de t sin p - (l/2)(1 - cos p)"""
    p = brentq(lambda p: 2 * (t * np.sin(p) - l / 2 * (1 - np.cos(p))) - d, 0, 2 * t / l); w = l / 2 * np.sin(p); return dict(w=w, reste=(.9 * t - w) / (.9 * t))


def epaisseur_mini():
    a, b = .05, .2
    for _ in range(22):
        m = (a + b) / 2; a, b = (a, m) if anneau(m, 1) else (m, b)
    return b


# --- 4. Confinement du mortier : traction dans le bloc, rapportée à la contrainte verticale
def bloc(m, r, nb, nm): return r * (m * nm - nb) / (m * (1 - nm) + r * (1 - nb))


# --- 5. Exemples 5.1 et 5.5 du livre
def ex51():
    x = LIVRE["ex51"]; I, Ip = x["t"] ** 3 / 12, x["hp"] ** 3 / 12; mur = x["n"] * x["E_mur"] * I / x["h"]; p = lambda l: x["n"] * x["E_plancher"] * Ip / l
    eta = max(.5, 1 - (p(x["l3"]) + p(x["l4"])) / (2 * mur) / 4); q = x["w"] * 1000
    M = mur / (2 * mur + p(x["l3"]) + p(x["l4"])) * q * (x["l3"] ** 2 - x["l4"] ** 2) / 4 / (x["n"] - 1)
    return dict(eta=eta, sans=M, avec=eta * M, forfait=abs(q * x["l3"] - q * x["l4"]) * x["t"] / 4, forfait_demi=abs(q * x["l3"] - q * x["l4"]) / 2 * x["t"] / 4)


def ex55():
    x = LIVRE["ex55"]; Ma = x["N"] * x["l"] / 2 + x["VEd"] * x["zv"]; ea = Ma / x["N"]; lc = 2 * (x["l"] - ea); sd = x["N"] / lc / x["t"] / 1e6
    fvk = min(x["fvk0"] + .4 * sd, .065 * x["fb"]); tri = 3 * (x["l"] - ea)
    return dict(Ma=Ma, ea=ea, lc=lc, sd=sd, fvk=fvk, VRd=fvk / x["gM"] * x["t"] * lc * 1e6, lc_tri=tri)


# --- 6. Appui d'un plancher qui tourne : le bord s'écrase. Longueurs en m, contraintes en kPa
def arete(theta, r, a, f, H):
    """Réaction r (kN par m d'appui) sur la profondeur a, plancher incliné de theta. Distance de la réaction à l'arête, longueur en contact, raccourcissement au bord. H : hauteur qui se raccourcit sous l'appui."""
    n = 4000; x = (np.arange(n) + .5) * a / n; sig = lambda d: f * (1 - (1 - np.clip((d - theta * x) / H, 0, E1) / E1) ** 2)
    d = brentq(lambda d: sig(d).sum() * a / n - r, 0, theta * a + H * E1); s = sig(d); return dict(d=float((s * x).sum() / s.sum()), c=min(a, d / theta), eps=d / H)


def appui_tournant():
    """H = a pour une dalle. Solives : s'y ajoute l'écrasement du bois en travers (demi-hauteur de 10 cm, E90 = 300 MPa)."""
    m = SITE["mur"]; fd = m["fd"] * 1000; i = m["I"]; R0 = 1.35 * i["NGf"] + 1.5 * i["NQf"]; Hb = lambda a, f: a + .10 / 300e3 * 2 * f / E1
    cas = {"dalle": dict(t=.5, a=.2, r=R0, f=fd, H=.2, N=m["tete"]["NEd"], ei=m["einit"]),
           "solives": dict(t=.5, a=.2, r=R0 * .5 / .075, f=1.5 * fd, H=Hb(.2, 1.5 * fd), N=m["tete"]["NEd"], ei=m["einit"]),
           "mince": dict(t=.22, a=.1, r=R0, f=fd, H=.1, N=R0 + 10, ei=2.5 / 450)}
    th = np.geomspace(2e-5, .02, 90); out = dict(R=R0, theta=(th * 1000).tolist())
    for k, c in cas.items():
        phi = lambda d: 1 - 2 * max(.05, (R0 * (c["t"] / 2 - d) / c["N"] + c["ei"]) / c["t"]); g = lambda t: arete(t, c["r"], c["a"], c["f"], c["H"]); plein = c["r"] / c["f"]
        l = {f: {**g(3.2 / f), "phi": phi(g(3.2 / f)["d"])} for f in (500, 300, 200)}
        l300 = [arete(3.2 / 300, c["r"], c["a"], c["f"], c["H"] * q)["d"] for q in (.5, 2)]
        out[k] = dict(d=[g(t)["d"] for t in th], fleche=l, H300=l300, plein=plein, tiers=dict(d=c["a"] / 3, phi=phi(c["a"] / 3)), bord=dict(d=plein / 2, phi=phi(plein / 2)), colle=float(brentq(lambda t: g(t)["c"] - c["a"] * .999, 1e-6, .02)) * 1000)
    return out


# --- 7. Mur de soutènement : ligne de poussée, joint par joint, charges réelles. x compté depuis l'avant de la base
def soutenement():
    x = SITE["soutenement"]; i, ka = x["I"], x["ka"]; B, H, et = i["B"], i["H"], i["et"]; L = []
    for t in np.linspace(.05, 1, 20) * H:
        l = et + (B - et) * t / H; d = l - et; N = i["gm"] * (et * t + d * t / 2); Mx = i["gm"] * (et * t * et / 2 + d * t / 2 * (et + d / 3)); P = ka * (i["gt"] * t * t / 2 + i["q"] * t); m = ka * (i["gt"] * t ** 3 / 6 + i["q"] * t * t / 2); L.append(dict(t=t, l=l, N=N, P=P, x=B - (Mx + m) / N, e=(Mx + m) / N - l / 2))
    b = L[-1]; assert abs(b["e"] - x["cas"][0]["e"]) < 1e-6 and abs(b["P"] - x["cas"][0]["P"]) < 1e-6, "la ligne de poussée et le site ne concordent pas"
    f = lambda a, phi: np.tan(a - phi) / np.tan(a); return dict(ligne=L, xN=B - Mx / N, hP=m / P, coin=[dict(a=a, K=float(f(np.radians(a), np.radians(30)))) for a in range(32, 89, 2)], haut=ka * i["q"], bas=ka * (i["q"] + i["gt"] * H))


if __name__ == "__main__":
    ep, ring, arc, a = .15, {}, SITE["arc"], SITE["arc"]["I"]
    for nom, s in (("mini", 1), ("maxi", -1)):
        H, y0 = anneau(ep, s); r = rayon(ep, H, y0); W = bandeau(ep)[2][-1]; i = int(np.argmin(r) if s > 0 else np.argmax(r[60:]) + 60)
        ring[nom] = dict(H=H, y0=y0, H_sur_poids=H / (2 * W), rotule=float(np.degrees(TH[i])), r=r[::12].tolist())
    R = dict(
        yokel=yokel(), phi=courbes(),
        anneau=dict(ep=ep, tmin=epaisseur_mini(), **ring),
        confinement=dict(elastique=bloc(8, .2, .15, .2), plastique=bloc(8, .2, .15, .5)),
        voute=dict(t=.22, l=2.8, fd=1.0, r=.9 * .22, Nad=1.5 * 1e3 * .22 / 10, q=1e3 * (.22 / 2.8) ** 2, q_demo=8 * .15 * .9 * 1e3 * (.22 / 2.8) ** 2, jeu={str(d): jeu(d / 1000, .22, 2.8) for d in (5, 10, 20)}, jeu_max=2000 * .22 ** 2 / 2.8),
        parabole=dict(q=arc["poids"] / a["L0"] * 1.35 + 1.5 * a["q"], fleche=a["f0"] + a["e"] / 2, H=(arc["poids"] / a["L0"] * 1.35 + 1.5 * a["q"]) * a["L0"] ** 2 / 8 / (a["f0"] + a["e"] / 2)),
        ex51=ex51(), ex55=ex55(), arete=appui_tournant(), soutenement=soutenement())
    R["amplification"] = {str(k): float(1 / np.cos(pi / 2 * np.sqrt(k))) for k in (.1, .25, .5)}
    R["ecarts"] = []
    for e in (.05, .15, .25):
        h, n = R["phi"][str(e)]["h"], R["phi"][str(e)]["n"]; o = np.argsort(h)
        for el in (10, 20, 27):
            d = float(np.interp(el, np.array(h)[o], np.array(n)[o])); g = float(annexe_g(e, el)); R["ecarts"].append(dict(e=e, el=el, annexe=g, direct=d, ecart=g / d - 1))
    (ICI / "donnees/resultats_calcules.json").write_text(json.dumps(R, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print({k: v for k, v in R.items() if k not in ("phi", "anneau", "arete", "soutenement")}); print({k: (v if not isinstance(v, dict) else {x: y for x, y in v.items() if x != "r"}) for k, v in R["anneau"].items()})
