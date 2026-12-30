"""Cartes du dallage du hall : où poser une charge ? (SVG dans travail/guide_calcul_plancher/images/courbes). Lancement : just valider

Tout le dallage est modélisé en plaques à plat sur le sol, avec ses joints (plan : atelier.json) :
  joint scié conjugué : les deux bords descendent ensemble (effort tranchant transmis), mais tournent librement ;
  arrêt de coulage lisse et murs : rien n'est transmis.
La raideur d'une maille vient de Pynite. Le calcul étant linéaire (sol toujours en contact), on factorise une seule
fois et on déplace la charge partout ; l'hypothèse est contrôlée avec le modèle complet de validation_pynite.py.
"""
import json
import math

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.lines import Line2D
from matplotlib.patches import Rectangle
from Pynite import FEModel3D
from scipy.sparse import coo_matrix
from scipy.sparse.linalg import splu

import calculs as C
import courbes as G
import validation_pynite as V

A, SL, H, Q0 = V.A, V.A["beton"]["sigma_lim"], V.H, V.Q
PLAN = json.loads((V.DONNEES / "atelier.json").read_text(encoding="utf-8"))
HALL, EQ = PLAN["A"], PLAN["equipements"]
LX, LY, P = HALL["X"], HALL["Y"], HALL["p"]
ILOT = (2.40, 3.00)
q_stock = G.D["stockage"]["q"]
BLEUS = LinearSegmentedColormap.from_list("bleus", ["#eef5fd", "#9cc6f3", "#257de0", "#0d3f7a"])
ORANGE = "#c2410c"


def joint(sens, ligne, milieu):
    """Type du joint « x = ligne » (sens 0) ou « y = ligne » (sens 1), à l'abscisse `milieu` le long du joint."""
    for nom in ("scies", "arrets"):
        for a, b in HALL[nom]:
            if a[sens] == b[sens] == ligne and a[1 - sens] < milieu < b[1 - sens]:
                return nom
    return "mur"


def raideur(pas):
    """Raideur d'une maille carrée et opérateur « moments aux quatre coins », pris dans Pynite."""
    m = FEModel3D()
    m.add_material("b", V.E, V.E / 2 / (1 + V.NU), V.NU, 0)
    for nom, x, y in (("a", 0, 0), ("b", pas, 0), ("c", pas, pas), ("d", 0, pas)):
        m.add_node(nom, x, y, 0)
        m.def_support(nom, True, True, False, False, False, True)
        m.def_support_spring(nom, "DZ", 1.0)
    m.add_quad("q", "a", "b", "c", "d", H, "b")
    m.analyze(check_stability=False)
    q = m.quads["q"]
    ddl = [6 * k + c for k in range(4) for c in (2, 3, 4)]
    ke = np.asarray(q.Ke())[np.ix_(ddl, ddl)]
    g, pts = 3 ** -0.5, [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    ordre, signes = [0, 2, 1, 3, 5, 4, 6, 8, 7, 9, 11, 10], np.array([1, 1, -1] * 4)   # flèche, RY, −RX
    gauss = [np.asarray(q.Hb()) @ np.asarray(q.B_b(a * g, b * g)) * signes for a, b in pts]
    op = np.zeros((4, 3, 12))
    for c, (a, b) in enumerate(pts):
        for k, (u, v) in enumerate(pts):
            op[c][:, ordre] += (1 + a * u / g) * (1 + b * v / g) / 4 * gauss[k]
    return ke, op


class Dallage:
    """nx × ny panneaux de côté P ; chaque panneau a ses propres nœuds, reliés en flèche le long des joints sciés."""

    def __init__(self, pas, nx, ny, joints=True):
        self.h, self.nx, self.ny = pas, nx, ny
        k = self.k = round(P / pas)
        n = self.n = k + 1
        ke, self.op = raideur(pas)
        i, j = (a.ravel() for a in np.meshgrid(range(k), range(k), indexing="ij"))
        coins = np.stack([i * n + j, (i + 1) * n + j, (i + 1) * n + j + 1, i * n + j + 1], -1)
        npan = nx * ny
        self.coins = np.concatenate([coins + p * n * n for p in range(npan)])
        self.xe = np.concatenate([(i + 0.5) * pas + (p // ny) * P for p in range(npan)])
        self.ye = np.concatenate([(j + 0.5) * pas + (p % ny) * P for p in range(npan)])
        N = self.N = npan * n * n
        # nœuds de part et d'autre d'un joint scié : même flèche
        chef = np.arange(N)

        def racine(a):
            while chef[a] != a:
                a = chef[a]
            return a
        for px in range(nx if joints else 0):
            for py in range(ny):
                b = (px * ny + py) * n * n
                if px + 1 < nx and joint(0, (px + 1) * P, (py + 0.5) * P) == "scies":
                    for v in range(n):
                        chef[racine(b + ny * n * n + v)] = racine(b + k * n + v)
                if py + 1 < ny and joint(1, (py + 1) * P, (px + 0.5) * P) == "scies":
                    for v in range(n):
                        chef[racine(b + n * n + v * n)] = racine(b + v * n + k)
        chef = np.array([racine(a) for a in range(N)])
        ddl = np.arange(3 * N).reshape(N, 3)
        ddl[:, 0] = 3 * chef
        self.ddl_w = ddl[:, 0]
        self.ddl = ddl[self.coins].reshape(-1, 12)
        t = np.full(n, pas)
        t[[0, -1]] = pas / 2
        diag = np.bincount(self.ddl_w, np.tile(V.K * np.outer(t, t).ravel(), npan), 3 * N)
        diag[3 * np.flatnonzero(chef != np.arange(N))] = 1.0                 # flèches esclaves, sans rôle
        lig, col = np.repeat(self.ddl, 12, 1).ravel(), np.tile(self.ddl, (1, 12)).ravel()
        K = coo_matrix((np.tile(ke.ravel(), len(self.coins)), (lig, col)), (3 * N, 3 * N)).tocsc()
        K.setdiag(K.diagonal() + diag)
        self.lu = splu(K, permc_spec="MMD_AT_PLUS_A", options=dict(SymmetricMode=True), diag_pivot_thresh=0.0)
        self.poids = np.bincount(self.coins.ravel(), minlength=N)

    def force(self, rects):
        """rects : [(charge kN, x, y, a, b)], centre et côtés ; chaque maille reçoit la part qui la recouvre."""
        F = np.zeros(3 * self.N)
        r = self.h / 2
        for Q, x, y, a, b in rects:
            u = np.minimum(self.xe + r, x + a / 2) - np.maximum(self.xe - r, x - a / 2)
            v = np.minimum(self.ye + r, y + b / 2) - np.maximum(self.ye - r, y - b / 2)
            s = np.clip(u, 0, None) * np.clip(v, 0, None)
            assert abs(s.sum() - a * b) < 1e-6, "charge hors du dallage"
            e = np.flatnonzero(s)
            np.add.at(F, self.ddl[e][:, ::3], np.repeat(-Q * s[e, None] / s.sum() / 4, 4, 1))
        return F

    def tractions(self, u):
        """Plus fortes tractions (MPa) en chaque nœud, dessus et dessous."""
        m = np.einsum("cij,ej->eci", self.op, u[self.ddl])
        M = [np.bincount(self.coins.ravel(), m[..., k].ravel(), self.N) / self.poids for k in range(3)]
        moy, ray, f = (M[0] + M[1]) / 2, np.hypot((M[0] - M[1]) / 2, M[2]), 6 / H ** 2 / 1000
        return (moy + ray) * f, (ray - moy) * f

    def sigma(self, rects):
        u = self.lu.solve(self.force(rects))
        return (*self.tractions(u), u[self.ddl_w])

    def admissible(self, xs, ys, a, b):
        """Charge totale (kN) qui met la plus forte traction, dessus ou dessous, à la limite, pour chaque position."""
        pos = [(x, y) for x in xs for y in ys]
        Z = []
        for k in range(0, len(pos), 40):
            F = np.stack([self.force([(1.0, x, y, a, b)]) for x, y in pos[k:k + 40]], 1)
            U = self.lu.solve(F)
            Z += [SL / max(z.max() for z in self.tractions(U[:, c])) for c in range(U.shape[1])]
        return np.array(Z).reshape(len(xs), len(ys))

    def panneau(self, champ, p):
        n = self.n
        return champ[p * n * n:(p + 1) * n * n].reshape(n, n)


def dtu(px, py, x, y):
    """Même question avec les formules du guide (DTU 13.3, bords et angles soulevés) ; x, y dans le panneau (px, py)."""
    s = A["s"]
    conj = lambda sens, lig, mil: joint(sens, lig, mil) == "scies"          # noqa: E731
    cx, cy = (px + 0.5) * P, (py + 0.5) * P
    gx = [(x, conj(0, px * P, cy)), (P - x, conj(0, (px + 1) * P, cy))]
    gy = [(y, conj(1, py * P, cx)), (P - y, conj(1, (py + 1) * P, cx))]
    t = [C.centre_multiple([(1.0, 0, 0)], (0, 0), H, A["Deq"], SL, 45)["taux"]]
    bas, haut = 0.0, 1 / t[0]
    bords = [(d, 0.5 if c else 0.0) for d, c in gx + gy if d < s["Lsb"]]
    angles = [(math.hypot(d1, d2), C.OMEGA_ANGLE[C.angle_conjugue(c1, c2)]) for d1, c1 in gx for d2, c2 in gy]
    angles = [(d, o) for d, o in angles if d < s["Lsa"]]

    def taux(Q):
        return max([C.bord([(Q, d)], H, s, o, SL)["taux"] for d, o in bords]
                   + [C.angle([(Q, d)], H, A["Deq"], s, o, SL)["taux"] for d, o in angles] + [0])
    if taux(haut) <= 1:
        return haut
    for _ in range(22):
        mil = (bas + haut) / 2
        bas, haut = (mil, haut) if taux(mil) < 1 else (bas, mil)
    return bas


def fond(ax):
    """Murs, joints sciés (tiretés) et arrêts de coulage (traits forts), par-dessus la carte."""
    for (x0, y0), (x1, y1) in HALL["scies"]:
        ax.plot([x0, x1], [y0, y1], color=G.TEXTE, lw=1.0, ls="--", zorder=5)
    for (x0, y0), (x1, y1) in HALL["arrets"]:
        ax.plot([x0, x1], [y0, y1], color=G.TEXTE, lw=2.4, zorder=5, solid_capstyle="butt")
    ax.add_patch(Rectangle((0, 0), LX, LY, fill=False, ec="#666666", lw=1.2, zorder=6, clip_on=False))
    ax.set(xlim=(0, LX), ylim=(0, LY), xticks=range(0, 21, 5), yticks=range(0, 11, 5))
    ax.grid(False)
    for c in ax.spines.values():
        c.set_visible(False)


def coupe(plages, sens, a):
    """Valeurs le long de y = a (sens 0) ou x = a (sens 1) : morceaux (abscisses, valeurs), un par plage traversée."""
    r = []
    for xs, ys, Z in plages:
        u, v, z = (xs, ys, Z.T) if sens == 0 else (ys, xs, Z)
        if v[0] - 1e-9 <= a <= v[-1] + 1e-9 and not any(abs(u[0] - m[0][0]) < 1e-9 for m in r):
            r.append((u, z[np.abs(v - a).argmin()]))
    return r


def planche(nom, plan, courbes, coupes, niveaux, unite, seuil, texte_seuil, cote, dessin=None, maxi=None):
    """Plan du hall en carte de niveaux ; coupe A-A (y constant) dessous, coupe B-B (x constant) à droite.
    plan : plages (xs, ys, Z) ; courbes : [(nom, plages, couleur)] tracées dans les coupes ; coupes : (yA, xB)."""
    L0, H0 = 16.0, 12.6                                                  # figure, en cm
    fig = plt.figure(figsize=(L0 / 2.54, H0 / 2.54))
    cadre = lambda x, y, l, h: fig.add_axes((x / L0, y / H0, l / L0, h / H0))          # noqa: E731
    ax, bas, droite, barre = cadre(0.9, 5.2, 10.6, 5.3), cadre(0.9, 1.0, 10.6, 3.3), cadre(12.1, 5.2, 3.7, 5.3), cadre(0.9, 11.6, 10.6, 0.25)
    for xs, ys, Z in plan:
        cf = ax.contourf(xs, ys, Z.T, niveaux, cmap=BLEUS, extend="both")
        ax.contour(xs, ys, Z.T, niveaux, colors="white", linewidths=0.5)
        if Z.min() < seuil < Z.max():
            ax.contourf(xs, ys, Z.T, (Z.min() - 1, seuil) if cote == "bas" else (seuil, Z.max() + 1), colors=[ORANGE], alpha=0.55)
            ax.contour(xs, ys, Z.T, [seuil], colors=ORANGE, linewidths=1.2)
    fond(ax)
    if dessin:
        dessin(ax)
    yA, xB = coupes
    trait = dict(color=G.TEXTE, lw=0.8, ls="-.", zorder=8, clip_on=False)
    ax.plot([-0.35, LX + 0.35], [yA, yA], **trait)
    ax.plot([xB, xB], [-0.35, LY + 0.35], **trait)
    bulle = dict(fontsize=8, fontweight="bold", ha="center", va="center", zorder=9, clip_on=False,
                 bbox=dict(boxstyle="circle,pad=0.15", fc="white", ec=G.TEXTE, lw=0.7))
    for x in (-0.35, LX + 0.35):
        ax.text(x, yA, "A", **bulle)
    for y in (-0.4, LY + 0.4):
        ax.text(xB, y, "B", **bulle)
    fmt = lambda v, _: f"{v:g}".replace(".", ",")                         # noqa: E731
    b = fig.colorbar(cf, cax=barre, orientation="horizontal", ticks=niveaux)
    b.ax.xaxis.set_major_formatter(fmt)
    b.outline.set_visible(False)
    barre.set_title(unite, fontsize=8.5, loc="left", color=G.TEXTE, pad=4)
    maxi = maxi or max(v.max() for _, pl, _ in courbes for sens, a in enumerate(coupes) for _, v in coupe(pl, sens, a)) * 1.08
    for sens, a, axe in ((0, yA, bas), (1, xB, droite)):
        for _, pl, couleur in courbes:
            for u, v in coupe(pl, sens, a):
                axe.plot(*((u, v) if sens == 0 else (v, u)), color=couleur, lw=1.5)
        for genre, lw, ls in (("scies", 1.0, "--"), ("arrets", 2.4, "-")):
            for p0, p1 in HALL[genre]:                                   # joints traversés par la coupe
                if p0[sens] == p1[sens] and p0[1 - sens] <= a <= p1[1 - sens]:
                    (axe.axvline if sens == 0 else axe.axhline)(p0[sens], color=G.TEXTE, lw=lw, ls=ls)
        (axe.axhline if sens == 0 else axe.axvline)(seuil, color=ORANGE, lw=1.4)
        axe.grid(True, axis="y" if sens == 0 else "x")
        axe.grid(False, axis="x" if sens == 0 else "y")
        (axe.set_ylim if sens == 0 else axe.set_xlim)(0, maxi)
        (axe.yaxis if sens == 0 else axe.xaxis).set_major_formatter(fmt)
        titre = f"Coupe {'A-A' if sens == 0 else 'B-B'} ({'y' if sens == 0 else 'x'} = {G.nb(a, 2)} m)"
        axe.set_title(titre, fontsize=8.5, loc="left", color=G.TEXTE, pad=9 if sens else 4)
    bas.set(xlim=(0, LX), xticks=range(0, 21, 5))
    droite.set(ylim=(0, LY), yticks=range(0, 11, 5), yticklabels=[])       # mêmes ordonnées que le plan
    for a in (ax, bas, droite, barre):
        a.tick_params(labelsize=8)
    fig.legend(handles=[Line2D([], [], color=c, lw=1.5, label=n) for n, _, c in courbes]
               + [Line2D([], [], color=ORANGE, lw=1.4, label=texte_seuil),
                  Line2D([], [], color=G.TEXTE, lw=1, ls="--", label="joint scié (conjugué)"),
                  Line2D([], [], color=G.TEXTE, lw=2.4, label="arrêt de coulage lisse")],
               loc="lower left", bbox_to_anchor=(11.7 / L0, 0.8 / H0), fontsize=7.5, handlelength=1.8, labelspacing=0.7)
    G.enregistrer(fig, nom)


def controles(res):
    """Un panneau isolé : maillage deux fois plus fin, et modèle complet où le sol peut se décoller."""
    p, fin = Dallage(0.1, 1, 1, False), Dallage(0.05, 1, 1, False)
    xs = [i * 0.1 for i in range(51)]
    vide = np.array(V.plaque(xs, [], 0.0)["w"])
    for nom, x, y in (("angle", 0.1, 0.1), ("bord", 2.5, 0.1), ("centre", 2.5, 2.5)):
        s1, s2 = (max(z.max() for z in q.sigma([(Q0, x, y, 0.2, 0.2)])[:2]) for q in (p, fin))
        Qa = Q0 * SL / s1
        w = np.array(V.plaque(xs, [(Qa, x, y)], 0.0)["w"])
        lin = p.panneau(p.sigma([(Qa, x, y, 0.2, 0.2)])[2], 0)
        res[nom] = dict(sigma=s1, sigma_fin=s2, Q_adm=Qa, ecart_contact=np.abs(w - vide - lin).max() / -lin.min(),
                        souleves=int((w > 0).sum()))
        print(f"  {nom:7s} {s1:.3f} MPa (maillage de 5 cm : {s2:.3f}) ; Q admissible {Qa:.1f} kN ; écart de flèche avec "
              f"le modèle complet {res[nom]['ecart_contact']*100:.2f} % ; nœuds soulevés {res[nom]['souleves']}")


def main():
    res = {}
    controles(res)
    d = Dallage(0.1, round(LX / P), round(LY / P))
    BLEU, AQUA = G.SERIES[0], G.SERIES[2]
    # le plan est symétrique par rapport à y = 5 m : on calcule la moitié basse
    g = np.array([0.1, 0.2, 0.3, 0.5, 0.7, 0.9, 1.2, 1.6, 2.0, 2.5])
    g = np.concatenate([g, P - g[-2::-1]])
    b = np.concatenate([[0], g[1:-1], [P]])       # l'axe d'une platine ne va pas à moins de 10 cm du joint : on prolonge
    pied, regle, plan = [], [], []
    for px in range(d.nx):
        Z = d.admissible(px * P + g, g, 0.2, 0.2)
        T = np.array([[dtu(px, 0, x, y) for y in g] for x in g])
        for liste, z in ((pied, Z), (regle, T), (plan, np.minimum(Z, T))):
            liste += [(px * P + b, b, z), (px * P + b, LY - b[::-1], z[:, ::-1])]
        res[f"panneau {px}"] = dict(min=Z.min(), max=Z.max(), centre=Z[9, 9], dtu_min=T.min(), dtu_max=T.max())
        print(f"  panneau {px} : éléments finis {Z.min():.1f} à {Z.max():.1f} kN ; DTU {T.min():.1f} à {T.max():.1f} kN")

    def presse(ax):
        e = EQ["presse"]
        for sx in (-1, 1):
            for sy in (-1, 1):
                ax.add_patch(Rectangle((e["x"] + sx * e["a"] / 2 - 0.1, e["y"] + sy * e["b"] / 2 - 0.1), 0.2, 0.2,
                                       fc="white", ec=G.TEXTE, lw=0.8, zorder=7))
    planche("carte_pied", plan, [("éléments finis, dallage à plat", pied, BLEU), ("DTU 13.3, bords soulevés", regle, AQUA)],
            (2.5, 12.5), [16, 18, 20, 22, 24, 26, 28, 30], "Charge admissible sur une platine de 20 × 20 cm (kN), valeur la plus faible des deux méthodes",
            Q0, "20 kN : un pied de presse", "bas", presse)

    # largeur de la bande où un pied de 20 kN dépasse la limite, au milieu du mur de gauche (éléments finis)
    u, v = coupe(pied, 0, 2.5)[0]
    res["bande"] = float(np.interp(Q0, v[:10], u[:10]))

    a, b = ILOT
    xs = np.unique(np.round(np.concatenate([np.arange(a / 2, LX - a / 2, 0.25), [5, 10, 15, LX - a / 2]]), 3))
    ys = np.unique(np.round(np.append(np.arange(b / 2, LY / 2, 0.25), LY / 2), 3))
    z = d.admissible(xs, ys, a, b) / a / b
    k = np.unravel_index(z.argmin(), z.shape)
    q_dtu = SL * 1000 * H ** 2 / 6 / 0.035 / A["Deq"] ** 2
    res["ilot"] = dict(q_min=z.min(), q_max=z.max(), x=xs[k[0]], y=ys[k[1]], q_dtu=q_dtu)
    print(f"  îlot : {z.min():.1f} (centre en {xs[k[0]]:.1f} ; {ys[k[1]]:.1f}) à {z.max():.1f} kN/m² ; DTU {q_dtu:.1f} ; prévu {q_stock:.1f}")
    ilot = [(xs, np.concatenate([ys, LY - ys[-2::-1]]), np.hstack([z, z[:, -2::-1]]))]
    constant = [(x, y, np.full_like(v, q_dtu)) for x, y, v in ilot]
    planche("carte_ilot", ilot, [("éléments finis, dallage à plat", ilot, BLEU), ("DTU 13.3 (0,035 q Deq²)", constant, AQUA)],
            (ys[k[1]], xs[k[0]]), [28, 32, 36, 40, 44, 48, 52], "Charge admissible d'un îlot de 2,40 × 3,00 m (kN/m²), selon la position de son centre",
            q_stock, f"{G.nb(q_stock)} kN/m² : deux niveaux", "bas")

    a, b, e = V.MACHINE["entraxe_long"], V.MACHINE["entraxe_court"], A["d_ref"]
    x0, y0 = 10 + e, 5 - e                                       # croisement des deux arrêts de coulage
    pieds = [(Q0, x, y, 0.2, 0.2) for x in (x0, x0 + a) for y in (y0, y0 - b)]
    s = d.sigma(pieds)
    n = np.arange(d.n) * d.h
    faces = [[((p // d.ny) * P + n, (p % d.ny) * P + n, np.maximum(d.panneau(s[f], p), 0)) for p in range(d.nx * d.ny)] for f in (0, 1)]
    pire = max(faces[0], key=lambda t: t[2].max())
    k = np.unravel_index(pire[2].argmax(), pire[2].shape)

    def quatre(ax):
        for _, x, y, _, _ in pieds:
            ax.add_patch(Rectangle((x - 0.1, y - 0.1), 0.2, 0.2, fc="white", ec=G.TEXTE, lw=0.8, zorder=7))
    planche("carte_presse", faces[0], [("dessus du dallage", faces[0], BLEU), ("dessous du dallage", faces[1], AQUA)],
            (pire[1][k[1]], pire[0][k[0]]), [0.2, 0.4, 0.6, 0.8, 1.0, 1.2, 1.4], "Traction sur le dessus du dallage (MPa), presse dans l'angle de deux arrêts de coulage",
            SL, f"{G.nb(SL, 2)} MPa : limite", "haut", quatre, 2.0)
    res["presse"] = dict(dessus=s[0].max(), dessous=s[1].max(), x=pire[0][k[0]], y=pire[1][k[1]])
    print(f"  presse dans l'angle : dessus {s[0].max():.2f}, dessous {s[1].max():.2f} MPa ; limite {SL:.2f}")
    # charge au centre d'un panneau : contrôle par la formule de Westergaard (rayon équivalent b de la platine)
    l, r = (V.D / V.K) ** 0.25, 0.2 / math.sqrt(math.pi)
    rb = math.sqrt(1.6 * r * r + H * H) - 0.675 * H if r < 1.724 * H else r
    res["westergaard"] = 3 * Q0 * (1 + V.NU) / (2 * math.pi * H * H) * (math.log(2 * l / rb) + 0.5 - 0.5772) / 1000
    res["dtu_centre"] = 0.75 * Q0 / H ** 2 / 1000
    print(f"  pied au centre : Westergaard {res['westergaard']:.2f} MPa, DTU {res['dtu_centre']:.2f} MPa")
    (V.DONNEES / "cartes_dallage.json").write_text(json.dumps(res, ensure_ascii=False, indent=1, default=float), encoding="utf-8")


if __name__ == "__main__":
    main()
