"""Poutre continue, par la méthode des déplacements."""
import numpy as np


def element(EI, L):
    """Raideur : flèche et rotation à chaque bout."""
    return EI / L**3 * np.array([
        [12,      6 * L,   -12,      6 * L],
        [6 * L, 4 * L**2, -6 * L, 2 * L**2],
        [-12,    -6 * L,    12,     -6 * L],
        [6 * L, 2 * L**2, -6 * L, 4 * L**2]])


def poutre_continue(travees, charges, EI):
    """Moments sur appuis (kN·m) et réactions (kN)."""
    n = len(travees) + 1
    K, F = np.zeros((2 * n, 2 * n)), np.zeros(2 * n)
    blocs = []
    for i, (L, q) in enumerate(zip(travees, charges)):
        ddl = np.arange(2 * i, 2 * i + 4)
        k = element(EI, L)
        f = -q * L / 2 * np.array([1, L / 6, 1, -L / 6])
        K[np.ix_(ddl, ddl)] += k          # assembler
        F[ddl] += f
        blocs.append((ddl, k, f))

    u = np.zeros(2 * n)
    r = np.arange(1, 2 * n, 2)            # les rotations
    u[r] = np.linalg.solve(K[np.ix_(r, r)], F[r])

    bouts = [k @ u[ddl] - f for ddl, k, f in blocs]
    moments = [-bouts[0][1]] + [b[3] for b in bouts]
    return np.array(moments), (K @ u - F)[::2]


if __name__ == "__main__":
    M, R = poutre_continue([4, 5, 4], [10] * 3, EI=8_000)
    ligne = lambda v: " ".join(f"{x + 0.:7.2f}" for x in v)
    print("Moments   ", ligne(M.round(6)), "kN·m")
    print("Réactions ", ligne(R), "kN")
    print(f"Somme      {R.sum():.2f} kN, charge 130 kN")
