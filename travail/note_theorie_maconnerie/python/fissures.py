"""fissures.py — d'où vient une fissure : tractions dans un mur, par éléments finis et à la main. Écrit donnees/fissures_calcules.json. Unités : kN, m, kPa.
Mur d'exemple : 12 m × 6 m, 40 cm, élastique et non fissuré. Le calcul dit où et dans quel sens la première fissure s'ouvre, pas ce qui suit."""
import json
from math import atan, degrees, pi, sqrt
from pathlib import Path

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.linalg import spsolve

ICI = Path(__file__).resolve().parents[1]; L, H, T, E, NU, GAMMA, ALPHA, FT = 12., 6., .4, 3e6, .2, 18., 6e-6, 100.


def mur(nx=96, ny=48, creux=(), tasse=None, dT=0., tete=None, pousse=0., poids=True, libre=False):
    """Carrés à quatre nœuds, 2 × 2 points de Gauss. tasse(x) : descente imposée au pied, en m ; libre : le pied glisse en x. Rend centres, contraintes principales et sens de la traction"""
    a, b = L / nx, H / ny; D = E / (1 - NU ** 2) * np.array([[1, NU, 0], [NU, 1, 0], [0, 0, (1 - NU) / 2]]); g = 1 / sqrt(3)
    def B(s, t):
        dx = np.array([-(1 - t), 1 - t, 1 + t, -(1 + t)]) / 2 / a; dy = np.array([-(1 - s), -(1 + s), 1 + s, 1 - s]) / 2 / b; m = np.zeros((3, 8)); m[0, ::2] = dx; m[1, 1::2] = dy; m[2, ::2] = dy; m[2, 1::2] = dx; return m
    Bs = [B(s, t) for s in (-g, g) for t in (-g, g)]; Ke = sum(T * a * b / 4 * m.T @ D @ m for m in Bs); e0 = np.array([ALPHA * dT, ALPHA * dT, 0]); ft = sum(T * a * b / 4 * m.T @ D @ e0 for m in Bs)
    num = lambda i, j: j * (nx + 1) + i; plein = lambda x, y: not any(x0 < x < x1 and y0 < y < y1 for x0, y0, x1, y1 in creux); els = [(i, j) for j in range(ny) for i in range(nx) if plein((i + .5) * a, (j + .5) * b)]
    F = np.zeros(2 * (nx + 1) * (ny + 1)); I, J, X, dof = [], [], [], []
    for i, j in els:
        n = [num(i, j), num(i + 1, j), num(i + 1, j + 1), num(i, j + 1)]; d = np.array([[2 * k, 2 * k + 1] for k in n]).ravel(); dof.append(d); I += list(np.repeat(d, 8)); J += list(np.tile(d, 8)); X += list(Ke.ravel()); F[d] += ft
        if poids: F[d[1::2]] -= GAMMA * T * a * b / 4
    N = len(F); K = coo_matrix((X, (I, J)), shape=(N, N)).tocsr(); u = np.zeros(N); fixe = set(range(N)) - set(np.concatenate(dof))
    for i in range(nx + 1):
        k = num(i, 0); u[2 * k + 1] = -(tasse(i * a) if tasse else 0); fixe.add(2 * k + 1)
        if not libre or i == 0: fixe.add(2 * k)
        c = num(i, ny); p = a * (.5 if i in (0, nx) else 1); F[2 * c] += pousse / L * p
        if tete: F[2 * c + 1] -= tete(i * a) * p
    pied, pose = [num(i, 0) for i in range(nx + 1)], set(range(nx + 1))
    for _ in range(60):                                                  # le pied pousse sur le sol ou s'en décolle, il ne tire jamais
        v = u.copy(); f = np.array(sorted(fixe - ({d for i in set(range(nx + 1)) - pose for d in (2 * pied[i], 2 * pied[i] + 1)} if tasse or pousse else set()))); li = np.setdiff1d(np.arange(N), f); v[li] = spsolve(K[li][:, li].tocsc(), F[li] - K[li][:, f] @ v[f])
        if not (tasse or pousse): break
        q = K @ v - F; neuf = {i for i in range(nx + 1) if (i in pose and q[2 * pied[i] + 1] > -1e-6) or (i not in pose and v[2 * pied[i] + 1] < u[2 * pied[i] + 1] - 1e-9)}
        if neuf == pose: break
        pose = neuf
    else: raise SystemExit("contact non stabilisé")
    u = v; B0 = B(0, 0); out = []
    for (i, j), d in zip(els, dof):
        s = D @ (B0 @ u[d] - e0); m, r = (s[0] + s[1]) / 2, sqrt(((s[0] - s[1]) / 2) ** 2 + s[2] ** 2); out.append([(i + .5) * a, (j + .5) * b, m + r, m - r, .5 * np.arctan2(2 * s[2], s[0] - s[1])])
    return np.array(out), [x * a for x in sorted(set(range(nx + 1)) - pose)]


fen = [(2.5, 2, 4, 4), (8, 2, 9.5, 4)]; bout = lambda x: .005 * max(0, (x - 7) / 5) ** 2; milieu = lambda x: .005 * np.sin(pi * x / L) ** 2
CAS = {
    "bout": dict(titre="Le bout droit s'enfonce de 5 mm", k=dict(tasse=bout)), "milieu": dict(titre="Le milieu s'enfonce de 5 mm", k=dict(tasse=milieu)), "fenetres": dict(titre="Le même tassement, avec deux fenêtres", k=dict(tasse=bout, creux=fen)),
    "froid": dict(titre="Le mur refroidit de 20 °C, pied tenu", k=dict(dT=-20.)), "plan": dict(titre="La tête est poussée vers la droite", k=dict(pousse=200.)), "charge": dict(titre="Charge de 400 kN posée en tête", k=dict(tete=lambda x: 800. if abs(x - 6) < .25 else 0., libre=True))}


# --- À la main
def burland(l, h, forme):
    """Poutre équivalente (Burland et Wroth) : flèche relative Δ/L par unité d'allongement, en flexion et en biais. forme : creux, ou bosse (axe neutre au pied)"""
    I, t = (h ** 3 / 12, h / 2) if forme == "creux" else (h ** 3 / 3, h); EG = 2 * (1 + NU); return l / 12 / t + 3 * I * EG / (2 * t * l * h), 1 + h * l * l / 18 / I / EG


def tassement(l, h, forme, eps): a, b = burland(l, h, forme); return min(a, b) * eps * l


if __name__ == "__main__":
    champs = {}
    for k, c in CAS.items():
        s, vide = mur(**c["k"]); i = int(np.argmax(np.where(s[:, 1] > .3, s[:, 2], -1e9))); champs[k] = dict(titre=c["titre"], max=s[i, 2] / 1000, x=s[i, 0], y=s[i, 1], pente=(degrees(s[i, 4]) + 90 + 90) % 180 - 90, decolle=vide[0] if vide else None, decolle_l=(vide[-1] - vide[0]) if vide else 0); print(k, champs[k])
    gros, _ = mur(nx=48, ny=24, tasse=bout); i = np.argmax(np.where(gros[:, 1] > .3, gros[:, 2], -1e9)); print("maillage deux fois plus gros, bout :", gros[i])
    mu = .7; tau = lambda s, t: dict(s1=-s / 2 + sqrt(s * s / 4 + t * t), pente=90 - degrees(.5 * np.arctan2(2 * t, s)))
    R = dict(
        L=L, H=H, t=T, E=E / 1e6, alpha=ALPHA, ft=FT / 1000, gamma=GAMMA, mu=mu, champs=champs,
        mohr=[dict(s=s, t=t, **tau(s, t)) for s, t in ((0, 100), (100, 100), (300, 100), (300, 200))],
        burland={f"{f}_{int(l)}": dict(forme=f, l=l, d5=tassement(l, H, f, 5e-4) * 1000, d15=tassement(l, H, f, 1.5e-3) * 1000) for f in ("creux", "bosse") for l in (6., 12., 24.)},
        froid=dict(dT=20, sig=E * ALPHA * 20 / 1000, seuil=FT / E / ALPHA, libre=ALPHA * 20 * L * 1000, pas=2 * FT / mu / GAMMA, ouverture=ALPHA * 20 * 2 * FT / mu / GAMMA * 1000),
        bascule=dict(w=8, H=6, l=5, angle=8 / 6000, tasse=8 / 6000 * 5000),
        fendage=dict(F=58.5, a=.25, b=1.5, T=58.5 * .25 * (1 - .25 / 1.5), sig=58.5 * .25 * (1 - .25 / 1.5) / .5 / (.8 * 1.5)),
        facade=dict(h=6, t=.5, gamma=18, P=18 * 6 * .5, F=18 * 6 * .5 * .25 / 6, tete_mm=500))
    (ICI / "donnees/fissures_calcules.json").write_text(json.dumps(R, indent=1) + "\n", encoding="utf-8", newline="\n"); print({k: v for k, v in R.items() if k != "champs"})
