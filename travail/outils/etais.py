"""etais.py — poutre soulagée par un ou plusieurs étais sur massifs : partage poutre / étais / sol, perte d'un étai, feu.
Module appelé par mezzanine.py ; aucune écriture de fichier.

Sources : NF EN 1993-1-1, 6.3.1 (flambement) ; EN 1993-1-2, 3.2.1, 3.4.1.2, 4.2.3.2, 4.2.5.1, 4.2.5.2 (feu) ; EN 1991-1-2,
3.1 et 3.2.1 (échanges thermiques, courbe ISO) ; EN 1991-1-7, 4.4 (choc de chariot : 5 W à 0,75 m).
"""
from __future__ import annotations

import math

from profils import profil

E_ACIER = 210000.0          # MPa
PROFILS = [profil(n) for n in ("HE 120 B", "HE 140 B", "HE 160 B")]      # ArcelorMittal : voir profils.py
FY = 235.0


def influence(L, a, x, EI) -> float:
    """Flèche en x sous 1 kN en a, poutre sur deux appuis."""
    if x > a:
        a, x = x, a
    b = L - a
    return b * x * (L * L - b * b - x * x) / (6 * EI * L)


def resoudre(M, v) -> list:
    """Système linéaire, pivot de Gauss (1 ou 2 étais, quelques-uns au plus)."""
    n = len(v)
    T = [list(l) + [y] for l, y in zip(M, v)]
    for i in range(n):
        p = max(range(i, n), key=lambda k: abs(T[k][i]))
        T[i], T[p] = T[p], T[i]
        for k in range(n):
            if k != i:
                f = T[k][i] / T[i][i]
                T[k] = [x - f * y for x, y in zip(T[k], T[i])]
    return [T[i][n] / T[i][i] for i in range(n)]


def voisinage(r, z, El, Em, nu) -> float:
    """Tassement (m/kN) à la distance r d'une charge de 1 kN (Boussinesq), limon jusqu'à z puis marne (méthode de Steinbrenner)."""
    u = lambda z_, E: (1 + nu) / (2 * math.pi * E) * (z_ ** 2 / math.hypot(r, z_) ** 3 + 2 * (1 - nu) / math.hypot(r, z_))
    return u(0, El) - u(z, El) + u(z, Em)


def chi(lam, alpha=0.49) -> float:
    p = 0.5 * (1 + alpha * (lam - 0.2) + lam ** 2)
    return min(1.0, 1 / (p + math.sqrt(p * p - lam * lam)))


def froid(P, h) -> dict:
    lam = h / P["iz"] / (math.pi * math.sqrt(E_ACIER / FY))
    return dict(lam=lam, chi=chi(lam), NbRd=chi(lam) * P["A"] * FY * 1000, k=E_ACIER * 1000 * P["A"] / h)


T_ = [20, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000, 1200]
KY = [1, 1, 1, 1, 1, .78, .47, .23, .11, .06, .04, 0]
KE = [1, 1, .9, .8, .7, .6, .31, .13, .09, .0675, .045, 0]


def interp(x, xs, ys):
    for i in range(1, len(xs)):
        if x <= xs[i]:
            return ys[i - 1] + (ys[i] - ys[i - 1]) * (x - xs[i - 1]) / (xs[i] - xs[i - 1])
    return ys[-1]


def Nfi(P, h, T) -> float:
    """Résistance au flambement à la température T (4.2.3.2), γM,fi = 1,0, articulé aux deux bouts."""
    ky, ke = interp(T, T_, KY), interp(T, T_, KE)
    lam = h / P["iz"] / (math.pi * math.sqrt(E_ACIER / FY)) * math.sqrt(ky / ke)
    p = 0.5 * (1 + 0.65 * math.sqrt(235 / FY) * lam + lam ** 2)
    return P["A"] * ky * FY * 1000 / (p + math.sqrt(p * p - lam * lam))


def T_critique(P, h, N) -> float:
    lo, hi = 20.0, 1190.0
    for _ in range(50):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if Nfi(P, h, m) > N else (lo, m)
    return lo


def ca(T) -> float:
    if T < 600:
        return 425 + 0.773 * T - 1.69e-3 * T ** 2 + 2.22e-6 * T ** 3
    if T < 735:
        return 666 + 13002 / (738 - T)
    return 545 + 17820 / (T - 731) if T < 900 else 650.0


iso = lambda t: 20 + 345 * math.log10(8 * t / 60 + 1)          # t en secondes


def temps_nu(P, Tc) -> float:
    """Minutes pour atteindre Tc sans protection ; effet d'ombre compté (4.2.5.1), αc = 25 W/m²K, εm = 0,7."""
    T, t, dt = 20.0, 0.0, 5.0
    ksh = 0.9 * P["caisson"] / P["AmV"]
    while T < Tc and t < 14400:
        g = iso(t + dt / 2)
        q = 25 * (g - T) + 0.7 * 5.67e-8 * ((g + 273) ** 4 - (T + 273) ** 4)
        T += ksh * P["AmV"] * q * dt / (ca(T) * 7850)
        t += dt
    return t / 60


def T_protege(P, k, duree) -> float:
    """Température de l'acier après « duree » minutes, protection en caisson de conductance k = λp/dp ; chaleur stockée négligée."""
    T, t, dt = 20.0, 0.0, 30.0
    while t < duree * 60:
        T += P["caisson"] * k * (iso(t + dt / 2) - T) * dt / (ca(T) * 7850)
        t += dt
    return T


def conductance_max(P, Tc, duree) -> float:
    lo, hi = 0.1, 200.0
    for _ in range(50):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if T_protege(P, m, duree) <= Tc else (lo, m)
    return lo
