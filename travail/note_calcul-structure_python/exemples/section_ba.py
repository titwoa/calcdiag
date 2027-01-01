"""Section en béton armé, découpée en tranches."""
import numpy as np
from scipy.optimize import brentq


def beton(eps, fcd):
    """Parabole puis palier, aucune traction."""
    e = np.clip(eps, 0, 0.002)
    return fcd * (1 - (1 - e / 0.002) ** 2)


def acier(eps, fyd):
    return np.clip(200e6 * eps, -fyd, fyd)


def moment_resistant(b, h, d, As, fcd, fyd, N=0, n=400):
    """Moment (kN·m) quand le bord atteint 3,5 mm/m."""
    y = (np.arange(n) + 0.5) * h / n      # depuis le haut
    dA = b * h / n

    def efforts(x):                       # x : hauteur serrée
        Fc = beton(0.0035 * (1 - y / x), fcd) * dA
        Fs = acier(0.0035 * (1 - d / x), fyd) * As
        M = (Fc * (h / 2 - y)).sum() + Fs * (h / 2 - d)
        return Fc.sum() + Fs, M

    x = brentq(lambda x: efforts(x)[0] - N, 1e-4, 5 * h)
    return efforts(x)[1], x


if __name__ == "__main__":
    As, fcd, fyd = 9.42e-4, 25e3 / 1.5, 500e3 / 1.15
    M, x = moment_resistant(0.3, 0.5, 0.45, As, fcd, fyd)
    main = As * fyd * (0.45 - As * fyd / (0.3 * fcd) / 2)
    print(f"Par tranches {M:6.1f} kN·m  (x = {100 * x:.1f} cm)")
    print(f"À la main    {main:6.1f} kN·m")
