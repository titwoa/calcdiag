"""cheminee.py — cheminée en brique : poids, vent, section en anneau qui ne tire pas, fréquence, température, inclinaison. Lit donnees/cheminee.json, écrit donnees/cheminee_calcules.json. « cheminee.py <nom> » calcule donnees/<nom>.json ; clé facultative : chapeau [hauteur, diamètre] en tête, qui prend le vent sans peser. Unités : kN, m, kPa.
Vent : règles recommandées de l'EN 1991-1-4:2005 (4.3 à 4.5, 7.9.2, 7.13, annexes B, E et F.2) ; annexe nationale française non lue."""
import json
import sys
from math import acos, atan, cos, exp, log, log10, pi, sqrt
from pathlib import Path

import numpy as np
from scipy.linalg import eigh
from scipy.optimize import brentq

ICI = Path(__file__).resolve().parents[1]; CAS = sys.argv[1] if len(sys.argv) > 1 else "cheminee"; C = json.loads((ICI / f"donnees/{CAS}.json").read_text(encoding="utf-8")); V, H = C["vent"], C["h"]
ep = lambda z: [e for z0, e in C["parois"] if z0 <= z + 1e-9][-1]
De = lambda z: C["bouche"] + 2 * C["parois"][-1][1] + C["fruit"] * (H - z)
aire = lambda z: pi * (De(z) - ep(z)) * ep(z); inertie = lambda z: pi / 64 * (De(z) ** 4 - (De(z) - 2 * ep(z)) ** 4)
noyau = lambda R, r: (R * R + r * r) / 4 / R                     # écart au-delà duquel l'anneau s'ouvre


# --- Anneau sans traction, contraintes en droite : x compté depuis le bord serré
def anneau(R, r, e):
    """Rend (contrainte maximale × R² / N, profondeur serrée / diamètre) pour une charge à e de l'axe"""
    if e <= noyau(R, r): A = pi * (R * R - r * r); return R * R / A * (1 + 4 * R * e / (R * R + r * r)), 1.
    x = (np.arange(6000) + .5) * 2 * R / 6000; y = R - x; l = 2 * (np.sqrt(R * R - y * y) - np.sqrt(np.maximum(0, r * r - y * y))); dx = x[1] - x[0]
    def bras(c): s = np.maximum(0, 1 - x / c) * l; return (s * y).sum() / s.sum()
    if e >= bras(.01 * R): return None, 0.
    c = brentq(lambda c: bras(c) - e, .01 * R, 2 * R); s = (np.maximum(0, 1 - x / c) * l).sum() * dx; return R * R / s, c / 2 / R


def rupture(R, r, e, sig):
    """Charge portée quand le côté serré s'écrase partout à sig : zone plastique centrée sous la charge"""
    x = (np.arange(6000) + .5) * 2 * R / 6000; y = R - x; l = 2 * (np.sqrt(R * R - y * y) - np.sqrt(np.maximum(0, r * r - y * y))); A = np.cumsum(l) * (x[1] - x[0]); g = np.cumsum(l * y) / np.cumsum(l)
    return sig * float(np.interp(-e, -g, A))


# --- Vent
def qp(z): z = max(z, V["zmin"]); vm = V["kr"] * log(z / V["z0"]) * V["vb"]; return .5 * V["rho"] * vm * vm * (1 + 7 / log(z / V["z0"])) / 1000, vm
def psi(l): return float(np.interp(log10(l), [0, 1, log10(70), 2, log10(200)], [.6, .7, .91, .95, 1]))      # figure 7.36, élément plein, lue au graphique
def cf(z):
    b = De(z); Re = b * sqrt(2 * qp(z)[0] * 1000 / V["rho"]) / 15e-6; c0 = 1.2 + .18 * log10(10 * V["k"] / b) / (1 + .4 * log10(Re / 1e6))
    bm = De(H / 2); l = float(np.interp(H, [15, 50], [min(H / bm, 70), min(.7 * H / bm, 70)])); return c0 * psi(l)


def frequence(E):
    n = 60; L = H / n; K, M = np.zeros((2, 2 * n + 2, 2 * n + 2))
    for i in range(n):
        z = (i + .5) * L; EI, m = E * 1000 * inertie(z), C["gamma"] / 9.81 * aire(z); s = slice(2 * i, 2 * i + 4)
        K[s, s] += EI / L ** 3 * np.array([[12, 6 * L, -12, 6 * L], [6 * L, 4 * L * L, -6 * L, 2 * L * L], [-12, -6 * L, 12, -6 * L], [6 * L, 2 * L * L, -6 * L, 4 * L * L]])
        M[s, s] += m * L / 420 * np.array([[156, 22 * L, 54, -13 * L], [22 * L, 4 * L * L, 13 * L, -3 * L * L], [54, 13 * L, 156, -22 * L], [-13 * L, -3 * L * L, -22 * L, 4 * L * L]])
    w, v = eigh(K[2:, 2:], M[2:, 2:]); f = v[::2, 0] / v[-2, 0]; zs = (np.arange(n) + 1) * L; me = np.trapezoid([C["gamma"] / 9.81 * aire(z) * p * p for z, p in zip(zs, f)], zs) / np.trapezoid(f * f, zs)
    return sqrt(w[0]) / 2 / pi, me * 1000


def cscd(f):
    """Annexe B : rafales qui ne frappent pas tout à la fois (B²), et résonance (R²)"""
    zs = .6 * H; b = De(zs); a = .67 + .05 * log(V["z0"]); L = 300 * (zs / 200) ** a; Iv = 1 / log(zs / V["z0"]); vm = qp(zs)[1]; B2 = 1 / (1 + .9 * ((b + H) / L) ** .63)
    fl = f * L / vm; SL = 6.8 * fl / (1 + 10.2 * fl) ** (5 / 3); R = lambda e: 1 / e - (1 - exp(-2 * e)) / 2 / e / e; R2 = pi * pi / 2 / V["delta"] * SL * R(4.6 * H / L * fl) * R(4.6 * b / L * fl)
    nu = max(.08, f * sqrt(R2 / (B2 + R2))); kp = max(3, sqrt(2 * log(600 * nu)) + .6 / sqrt(2 * log(600 * nu))); return (1 + 2 * kp * Iv * sqrt(B2 + R2)) / (1 + 7 * Iv), B2, R2


f1, me = frequence(C["E"]); cd, B2, R2 = cscd(f1); dz = .05; zi = np.arange(dz / 2, H, dz); g = np.array([C["gamma"] * aire(z) for z in zi]); w = np.array([cd * cf(z) * qp(z)[0] * De(z) for z in zi])
if "chapeau" in C: hc, dc = C["chapeau"]; w[-1] += cd * cf(H) * qp(H + hc / 2)[0] * dc * hc / dz * (H + hc / 2) / zi[-1]      # même moment au pied


def coupe(z, gw=1., gg=1., pente=0.):
    """Efforts dans le joint à la hauteur z ; pente : fût incliné d'un bloc, en m par m"""
    h = zi > z; N = gg * (g[h] * dz).sum(); return N, gw * (w[h] * dz).sum(), gw * (w[h] * (zi[h] - z) * dz).sum() + pente * gg * (g[h] * (zi[h] - z) * dz).sum()


def etat(z, **k):
    N, T, M = coupe(z, **k); R = De(z) / 2; r = R - ep(z); e = M / N; s, c = anneau(R, r, e); return dict(z=float(z), D=2 * R, t=ep(z), N=N, T=T, M=M, e=e, noyau=noyau(R, r), limite=R, sig=None if s is None else s * N / R ** 2 / 1000, serre=c, NRd=rupture(R, r, e, C["fk"] / C["gM"] * 1000) if e < R else 0)


joints = [z for z, _ in C["parois"]]; zs = np.linspace(0, H - 1, 73)
taux = lambda m, gg=1., pente=0.: max((lambda x: x["N"] / x["NRd"] if x["NRd"] > 0 else 99)(etat(z, gw=m, gg=gg, pente=pente)) for z in joints)
ruine = brentq(lambda m: min(1.5, taux(m)) - 1, .2, 8); ouvre = brentq(lambda m: max(etat(z, gw=m)["e"] / etat(z, gw=m)["noyau"] for z in joints) - 1, .05, 8)
W = g.sum() * dz; zG = (g * zi * dz).sum() / W; S = C["semelle"]; WS = S["B"] ** 2 * S["h"] * 22; Mb = coupe(0)[2] + coupe(0)[1] * S["h"]; e0 = Mb / (W + WS)
t = C["dT"]; sth = lambda d: C["E"] * C["alpha"] * d / 2 / (1 - C["nu"]); Rm = lambda z: (De(z) - ep(z)) / 2
def tourbillons():
    """Annexe E.1.5.2 : balancement en travers du vent. c_lat = 0,2, lu sur la figure E.2 pour le Reynolds obtenu"""
    b = De(H); v = b * f1 / .18; l = H / b; Lj = 6 / l; Kw = min(.6, 3 * Lj * (1 - Lj + Lj * Lj / 3)); Sc = 2 * V["delta"] * me / V["rho"] / b ** 2; y = b / .18 ** 2 / Sc * .13 * Kw * .2
    return dict(Re=b * v / 15e-6, y=y, M=float((g / 9.81 * (2 * pi * f1) ** 2 * y * (zi / H) ** 2 * zi * dz).sum()))


def croix():
    """Au pied : cisaillement du vent dans l'anneau (2 T / A), traction en biais, effort horizontal qui fendrait ; puis peau extérieure tirée par la chaleur dans les deux sens, moins le poids"""
    A = aire(0); N, T, _ = coupe(0); s, tau = N / A / 1000, 2 * T / A / 1000; ft = C["ft"]; lim = sqrt(ft * (ft + s)); th = sth(C["dT"])
    return dict(s=s, tau=tau, s1=sqrt(s * s / 4 + tau * tau) - s / 2, lim=lim, V=lim * 1000 * A / 2, part=lim * 1000 * A / 2 / N, fois=lim / tau, pente=90 - 90 / pi * atan(2 * lim / s), tour=th, debout=th - s, dT=(ft + s) / sth(1))



def peau(z=10, t=.22, rec=.0575, hb=.075, coh=.1, mu=.4):
    """Couche extérieure de t, décollée, que le vent aplatit. Pression : EN 1991-1-4, figure 7.27 et tableau 7.12 pour Re = 10^7, raccordée par des cosinus, sans effet d'extrémité.
    Moment de l'anneau par harmoniques, c_n q R² / (n² - 1), contrôlé par l'équilibre M'' + M = -p R² (aux termes 0 et 1 près). Résistance du joint : EN 1996-1-1, fvk0 = 0,1 MPa et frottement 0,4, sur le recouvrement rec d'assises de hb"""
    a = np.linspace(0, pi, 3601); d = np.degrees(a); da = a[1] - a[0]; som = lambda y: float(((y[1:] + y[:-1]) / 2).sum() * da)
    cp = np.where(d < 75, -.25 + 1.25 * np.cos(pi * d / 75), np.where(d < 105, -1.15 - .35 * np.cos(pi * (d - 75) / 30), -.8)); c = [2 / pi * som(cp * np.cos(k * a)) for k in range(60)]
    m = sum(c[k] * np.cos(k * a) / (k * k - 1) for k in range(2, 60)); reste = np.gradient(np.gradient(m, a), a) + m + cp - c[0] / 2 - c[1] * np.cos(a); assert np.abs(reste[200:-200]).max() < .01
    k, angle = float(-m.min()), float(d[m.argmin()]); q = qp(z)[0]; R0 = De(z) / 2; e = ep(z); R = R0 - t / 2; s = coupe(z)[0] / aire(z) / 1000; sig = lambda R, t: 6 * k * q * R * R / t ** 2 / 1000
    joint, sec = (coh + mu * s) * rec / hb, mu * s * rec / hb; nb = round(e / (t + .01)); w = abs(c[2]) * q * R ** 4 / 9 / (C["E"] * 1000 * t ** 3 / 12)
    return dict(z=z, D=2 * R0, e=e, q=q, k=k, angle=angle, serrage=s, plein=sig(R0 - e / 2, e), seule=sig(R, t), couches=nb, partage=sig(R, t) / nb, joint=joint, sec=sec, pann=2 * joint, w=w * 1000,
        coulis=joint * 1000 * t / R / 18, coulis_sec=sec * 1000 * t / R / 18, cp=[[float(x), float(y)] for x, y in zip(d[::100], cp[::100])])



def tassement(p):
    """Le sol cède d'un côté, le fût penche de p (m par m). Au pied, sans vent : pression des deux bords ; puis vent qui ouvre un joint et vent de ruine, soufflant vers le côté qui descend, et vent qui ouvre en sens contraire"""
    x = etat(0, gw=0, pente=p); k = x["e"] / x["noyau"]; s = x["N"] / aire(0) / 1000; pire = lambda m, q: max((lambda N, T, M: M / N)(*coupe(z, gw=m, pente=q)) / noyau(De(z) / 2, De(z) / 2 - ep(z)) for z in joints) - 1
    y = etat(0, pente=p); return dict(p=p, tempete=y["sig"], part=y["serre"], serre=s * (1 + k), desserre=s * (1 - k), ouvre=brentq(lambda m: pire(m, p), .001, 8), ruine=brentq(lambda m: min(1.5, taux(m, pente=p)) - 1, .001, 8))


out = dict(
    tassement=[tassement(p) for p in (0, .005, .01, .02, .03)],
    peau=peau(), peau_mince=peau(t=.11),
    croix=croix(),
    tourbillons=tourbillons(),
    profil=[dict(z=float(z), D=De(z), t=ep(z)) for z in joints + [H]], W=W, zG=zG, f1=f1, f_souple=frequence(1500)[0], f_raide=frequence(5000)[0], me=me, cscd=cd, B2=B2, R2=R2, qp_haut=qp(H)[0], qp_10=qp(10)[0], cf=cf(H / 2),
    vcrit=De(H) * f1 / .18, vm_haut=qp(H)[1], scruton=2 * V["delta"] * me / V["rho"] / De(H) ** 2,
    joints=[etat(z) for z in joints], majore=[etat(z, gw=1.5) for z in joints], courbe=[{k: v for k, v in etat(z).items() if k in ("z", "N", "M", "e", "noyau", "limite")} for z in zs], e15=[etat(z, gw=1.5)["e"] for z in zs], vent=[[float(z), float(x)] for z, x in zip(zi[::20], w[::20])],
    ruine=ruine, ouvre=ouvre, taux=taux(1.5), taux09=taux(1.5, .9), taux135=taux(1.5, 1.35), serre_base=etat(0, gw=1.5)["serre"],
    pente={str(p): dict(tete=p / 100 * H, taux=taux(1.5, pente=p / 100), ruine=brentq(lambda m: min(1.5, taux(m, pente=p / 100)) - 1, .001, 8)) for p in (0, 1, 2, 3)}, pente_seule=brentq(lambda p: max(etat(z, gw=0, pente=p)["e"] / etat(z, gw=0, pente=p)["noyau"] for z in joints) - 1, .001, .08),
    sol=dict(N=W + WS, e=e0, sur6=S["B"] / 6, pmoy=(W + WS) / S["B"] ** 2, pmax=(W + WS) / S["B"] ** 2 * (1 + 6 * e0 / S["B"]) if e0 < S["B"] / 6 else None),
    chaleur=dict(sig=sth(t), seuil=C["ft"] / sth(1), ouverture=[dict(z=z, total=2 * pi * Rm(z) * C["alpha"] * t * 1000) for z in (2, 20, H - 4)]))
if __name__ == "__main__":
    (ICI / f"donnees/{CAS}_calcules.json").write_text(json.dumps(out, indent=1) + "\n", encoding="utf-8", newline="\n")
    print({k: v for k, v in out.items() if k not in ("tassement", "peau", "peau_mince", "courbe", "e15", "vent", "joints", "majore")})
    for a in ("joints", "majore"):
        for x in out[a]: print(a, {k: round(v, 3) if v is not None else None for k, v in x.items()})
