"""Ce que valent les doutes : tirer au hasard, compter."""
import numpy as np

from poutre import Poutre, verifier

rng = np.random.default_rng(2027)    # toujours les mêmes
n = 20_000
tirages = {
    "h": rng.normal(0.22, 0.005, n),          # mesurée
    "g": rng.normal(1.5, 0.15, n),            # sondée
    "fm": rng.lognormal(np.log(18_000), 0.15, n),
}
base = dict(L=4.2, b=0.20, h=0.22, g=1.5, q=3)


def pire(**k):
    return max(verifier(Poutre(**{**base, **k})).values())


if __name__ == "__main__":
    lignes = zip(*tirages.values())
    taux = np.array([pire(**dict(zip(tirages, v)))
                     for v in lignes])
    a, b = np.quantile(taux, [0.05, 0.95])
    print(f"Valeurs moyennes     taux {pire():.2f}")
    print(f"Neuf cas sur dix     {a:.2f} à {b:.2f}")
    print(f"Au-dessus de 1       {100 * (taux > 1).mean():.0f} %")
    for nom, x in tirages.items():
        r2 = np.corrcoef(x, taux)[0, 1] ** 2
        print(f"Part de {nom:<12} {100 * r2:.0f} %")
