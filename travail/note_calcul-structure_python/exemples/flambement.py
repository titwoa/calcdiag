"""Flambement : le plus petit P tel que (K - P G) v = 0."""
import numpy as np
from scipy.linalg import eigh

from continue_ import element


def geometrique(L):
    """Raideur que retire un effort de 1 kN."""
    return 1 / (30 * L) * np.array([
        [36,      3 * L,   -36,      3 * L],
        [3 * L, 4 * L**2, -3 * L,   -L**2],
        [-36,    -3 * L,    36,     -3 * L],
        [3 * L,   -L**2,  -3 * L, 4 * L**2]])


def charge_critique(EI, H, n, tenus=("pied", "tete")):
    """EI : une valeur, ou une par tronçon."""
    K, G = np.zeros((2, 2 * n + 2, 2 * n + 2))
    for i, ei in enumerate(np.broadcast_to(EI, n)):
        s = slice(2 * i, 2 * i + 4)
        K[s, s] += element(ei, H / n)
        G[s, s] += geometrique(H / n)
    rang = {"pied": 0, "encastre": 1, "tete": 2 * n}
    libres = np.delete(np.arange(2 * n + 2),
                       [rang[t] for t in tenus])
    ici = np.ix_(libres, libres)
    return eigh(K[ici], G[ici], eigvals_only=True)[0]


if __name__ == "__main__":
    exact = np.pi**2 * 2_000 / 3**2
    print(f"Euler, à la main {exact:7.1f} kN")
    for n in (1, 2, 4, 8):
        P = charge_critique(2_000, 3, n)
        e = 100 * (P / exact - 1)
        print(f"Tronçons : {n}     {P:7.1f} kN  {e:+6.2f} %")
    use = np.full(20, 2_000.0)
    use[9:11] = 500                  # rouille à mi-hauteur
    P = charge_critique(use, 3, 20)
    print(f"Poteau rouillé   {P:7.1f} kN")
