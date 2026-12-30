"""Contre-calcul de l'angle du dallage (cas M2) par éléments finis, avec Pynite. Lancement : just valider

Le guide applique les formules du DTU 13.3 (2005, annexe C). Ici, le même panneau est calculé autrement : une plaque
posée sur un sol qui pousse mais ne tire jamais (ressorts en compression seule, module KDeq du guide), avec son poids.

Bombement : le retrait et la température donnent à une plaque libre une courbure kappa. On l'obtient en appliquant sur
les quatre bords un moment M0 = D (1 + nu) kappa, puis en retranchant M0 des moments lus (déformation gênée seulement).
Axes : x et y le long des joints depuis le sommet de l'angle, z vers le haut. Unités : kN, m, kPa.
"""
import json
import math
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from Pynite import FEModel3D

DONNEES = Path(__file__).resolve().parents[1] / "guide_calcul_plancher" / "donnees"
A = json.loads((DONNEES / "fil_rouge.json").read_text(encoding="utf-8"))["A"]
MACHINE = json.loads((DONNEES / "fil_rouge.json").read_text(encoding="utf-8"))["machine"]
H, K, PANNEAU = A["H"], A["KDeq"], A["panneau"]
E = A["beton"]["Ebv"] * 1000
NU, POIDS = 0.2, 25.0
D = E * H ** 3 / 12 / (1 - NU ** 2)
Q, PLATINE = MACHINE["Q"], MACHINE["platine"]


def grille(fine: float) -> list:
    """Lignes du maillage : serrées près de l'angle, passant par les bords des platines, puis plus larges."""
    x = [0.0, 0.05]
    while x[-1] < 2.05 - 1e-9:
        x.append(round(x[-1] + (fine / 2 if x[-1] < 0.449 else fine), 6))
    n = math.ceil((PANNEAU - x[-1]) / (2.5 * fine))
    return x + [x[-1] + (PANNEAU - x[-1]) * i / n for i in range(1, n + 1)]


def plaque(xs: list, pieds: list, kappa: float, poids: float = POIDS * H, sol: str = "-", k: float = K) -> dict:
    """pieds : [(Q, x, y)] répartis sur leur platine. Rend les flèches aux nœuds et les moments au centre des mailles."""
    n = len(xs)
    t = [((xs[min(i + 1, n - 1)] - xs[max(i - 1, 0)]) / 2) for i in range(n)]      # largeur reprise par chaque ligne
    m = FEModel3D()
    m.add_material("beton", E, E / 2 / (1 + NU), NU, POIDS)
    M0 = D * (1 + NU) * kappa
    for i, x in enumerate(xs):
        for j, y in enumerate(xs):
            nom = f"N{i}_{j}"
            m.add_node(nom, x, y, 0)
            m.def_support(nom, True, True, False, False, False, True)              # flexion seule
            m.def_support_spring(nom, "DZ", k * t[i] * t[j], sol)
            m.add_node_load(nom, "FZ", -poids * t[i] * t[j])
            if M0 and i in (0, n - 1):
                m.add_node_load(nom, "MY", M0 * t[j] * (1 if i == 0 else -1))
            if M0 and j in (0, n - 1):
                m.add_node_load(nom, "MX", M0 * t[i] * (-1 if j == 0 else 1))
    for i in range(n - 1):
        for j in range(n - 1):
            m.add_quad(f"P{i}_{j}", f"N{i}_{j}", f"N{i+1}_{j}", f"N{i+1}_{j+1}", f"N{i}_{j+1}", H, "beton")
    total = poids * xs[-1] ** 2
    for q, xp, yp in pieds:
        dans = [(i, j) for i in range(n - 1) for j in range(n - 1)
                if abs((xs[i] + xs[i + 1]) / 2 - xp) < PLATINE / 2 and abs((xs[j] + xs[j + 1]) / 2 - yp) < PLATINE / 2]
        aire = sum((xs[i + 1] - xs[i]) * (xs[j + 1] - xs[j]) for i, j in dans)
        assert abs(aire - PLATINE ** 2) < 1e-6, "le maillage ne passe pas par les bords de la platine"
        for i, j in dans:
            f = q * (xs[i + 1] - xs[i]) * (xs[j + 1] - xs[j]) / aire / 4
            for a, b in ((i, j), (i + 1, j), (i, j + 1), (i + 1, j + 1)):
                m.add_node_load(f"N{a}_{b}", "FZ", -f)
        total += q
    m.analyze(check_stability=False, max_iter=60)
    w = [[m.nodes[f"N{i}_{j}"].DZ["Combo 1"] for j in range(n)] for i in range(n)]
    reaction = sum(k * t[i] * t[j] * (max(-w[i][j], 0) if sol else -w[i][j]) for i in range(n) for j in range(n))
    mailles = []
    for i in range(n - 1):
        for j in range(n - 1):
            mx, my, mxy = (float(v) for v in m.quads[f"P{i}_{j}"].moment(0, 0).ravel())
            mailles.append(((xs[i] + xs[i + 1]) / 2, (xs[j] + xs[j + 1]) / 2, mx, my, mxy))
    return dict(xs=xs, w=w, mailles=mailles, M0=M0, equilibre=reaction / total if total else None)


def tractions(r: dict, signe: float, base: dict | None = None, rayon: float = PANNEAU * 2) -> dict:
    """Plus forte traction en face supérieure (MPa), à moins de `rayon` du sommet ; `base` : état à retrancher."""
    pire = dict(sigma=-1e9)
    for k, (x, y, mx, my, mxy) in enumerate(r["mailles"]):
        if math.hypot(x, y) > rayon:
            continue
        if base:
            _, _, bx, by, bxy = base["mailles"][k]
            mx, my, mxy = mx - bx, my - by, mxy - bxy
        else:
            mx, my = mx - signe * r["M0"], my - signe * r["M0"]
        haut = -signe * (mx + my) / 2 + math.hypot((mx - my) / 2, mxy)
        s = 6 * haut / H ** 2 / 1000
        if s > pire["sigma"]:
            pire = dict(sigma=s, M=haut, x=x, y=y, d=math.hypot(x, y))
    return pire


def calcul(args):
    return plaque(*args)


def main():
    t0 = time.time()
    a, b, d = MACHINE["entraxe_long"], MACHINE["entraxe_court"], A["d_ref"]
    pieds = [(Q, d, d), (Q, d + a, d), (Q, d, d + b), (Q, d + a, d + b)]
    fin, moyen = grille(0.1), grille(0.2)
    eps = A["s"]["eps2"]
    c = PANNEAU / 2
    grand = [12.0 * i / 60 for i in range(61)]            # 12 m, soit près de 14 fois la longueur l de Westergaard
    travaux = {
        "essai bombement": (moyen, [], 1e-3, 0.0, None, 1e-3),
        "essai centre": (grand, [(Q, 5.9, 5.9)], 0.0, 0.0, None),
        "plat": (moyen, pieds, 0.0), "plat, un pied": (moyen, pieds[:1], 0.0), "plat, vide": (moyen, [], 0.0),
    }
    for nom, kap in (("eps/H", eps / H), ("0,5 eps/H", 0.5 * eps / H), ("0,25 eps/H", 0.25 * eps / H)):
        travaux[f"bombe {nom}, vide"] = (moyen, [], kap)
        travaux[f"bombe {nom}"] = (moyen, pieds, kap)
        travaux[f"bombe {nom}, un pied"] = (moyen, pieds[:1], kap)
    travaux["maillage fin, vide"] = (fin, [], eps / H)
    travaux["maillage fin"] = (fin, pieds, eps / H)
    with ProcessPoolExecutor(4) as ex:
        R = dict(zip(travaux, ex.map(calcul, travaux.values())))

    # 1. essais à résultat connu
    r = R["essai bombement"]
    milieu = min(r["mailles"], key=lambda m: math.hypot(m[0] - c, m[1] - c))
    signe = math.copysign(1, milieu[2])
    creux = r["w"][0][0] - min(min(l) for l in r["w"])
    print(f"bombement : flèche d'angle {creux*1000:.2f} mm, théorie {1e-3*2*c*c/2*1000:.2f} ; "
          f"moments {milieu[2]:.3f} et {milieu[3]:.3f}, théorie {r['M0']:.3f}")
    w = -min(min(l) for l in R["essai centre"]["w"])
    print(f"charge au centre : {w*1000:.3f} mm ; Westergaard Q/(8 l² K) = {Q/(8*math.sqrt(D*K))*1000:.3f} mm")
    # Westergaard, angle : sigma = 3 Q / H² [1 − (d / l)^0,6], d = distance de la charge au sommet, sol en contact partout
    l = (D / K) ** 0.25
    print(f"angle plat, un pied : {tractions(R['plat, un pied'], signe)['sigma']:.2f} MPa ; Westergaard "
          f"{3 * Q / H ** 2 * (1 - (A['d_ref'] * math.sqrt(2) / l) ** 0.6) / 1000:.2f}")
    # 2. l'angle
    g = A["m2"]["aucun"]
    print(f"guide (omega = 0) : sigma = {g['sigma']:.3f} MPa ; limite {A['beton']['sigma_lim']:.3f} ; soulèvement d'angle {A['s']['wsa']*1000:.2f} mm")
    sortie = {}
    for nom, r in R.items():
        if nom.startswith("essai"):
            continue
        famille = nom.replace(", un pied", "").replace(", vide", "")
        base = R[famille + ", vide"]
        tot, pres = tractions(r, signe), tractions(r, signe, rayon=A['s']['Lsa'])
        sup = tractions(r, signe, base) if r is not base else None
        ligne = dict(w_angle=r["w"][0][0] * 1000, equilibre=r["equilibre"], total=tot, total_secteur=pres, charges=sup)
        sortie[nom] = ligne
        print(f"{nom:28s} angle {ligne['w_angle']:+6.2f} mm  équil. {r['equilibre']:.4f}  total {tot['sigma']:.2f} MPa à {tot['d']:.2f} m, {pres['sigma']:.2f} dans le secteur Lsa"
              + (f" ; dû aux charges {sup['sigma']:.2f} MPa à {sup['d']:.2f} m" if sup else ""))
    (DONNEES / "validation_pynite.json").write_text(json.dumps(sortie, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{time.time()-t0:.0f} s")


if __name__ == "__main__":
    main()
