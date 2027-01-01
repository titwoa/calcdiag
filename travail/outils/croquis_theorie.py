#! python3
"""croquis_theorie.py — ouvrages des notes théoriques, modélisés aux cotes réelles. À lancer PAR Rhino (recette « just croquis-theorie »), qui s'ouvre une minute puis se ferme.
Écrit travail/croquis_theorie/<nom>.png et ancres.json : la place, dans chaque image, des points à coter. cotes_theorie.py y pose ensuite les cotes, les charges et les diagrammes, avec les valeurs calculées.
Vues en projection parallèle : une cote se mesure sur l'image. Seules les déformations sont amplifiées, et chaque légende dit de combien.
Variables d'environnement : PROJET, dossier du projet ; VUES, croquis voulus séparés par des espaces (tous si vide)."""
import json
import math
import os
import traceback

import Rhino
import System.Drawing as SD
from Rhino.Geometry import Box, Brep, Circle, Cylinder, Interval, Plane, Point3d, PolylineCurve, Surface, Transform, Vector3d

PROJET = os.environ["PROJET"]
SORTIE = PROJET + "/travail/croquis_theorie"
TOL = 1e-4
BRIQUE, PIERRE, BETON, BOIS, PLANCHE, ACIER, ROUILLE, SOL, MORTIER, FONTE = (.80, .50, .38), (.87, .81, .71), (.80, .81, .80), (.88, .74, .52), (.78, .62, .42), (.52, .64, .76), (.66, .33, .16), (.88, .88, .86), (.90, .87, .81), (.42, .45, .48)
OBJETS, ANCRES = [], {}
R = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/resultats_calcules.json", encoding="utf-8"))
M = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/site_calcules.json", encoding="utf-8"))["mur"]


def bo(x0, y0, z0, x1, y1, z1):
    return Box(Plane.WorldXY, Interval(min(x0, x1), max(x0, x1)), Interval(min(y0, y1), max(y0, y1)), Interval(min(z0, z1), max(z0, z1))).ToBrep()


def prisme(pts, vec):
    b = Brep.CreateFromSurface(Surface.CreateExtrusion(PolylineCurve([Point3d(*q) for q in [*pts, pts[0]]]), Vector3d(*vec))).CapPlanarHoles(TOL)
    b.Faces.SplitKinkyFaces()
    return b


def tube(p, q, r):
    v = Point3d(*q) - Point3d(*p)
    return Cylinder(Circle(Plane(Point3d(*p), v), r), v.Length).ToBrep(True, True)


class Scene:
    def __init__(self, doc):
        self.doc, self.mat = doc, {}

    def add(self, forme, couleur):
        for f in forme if isinstance(forme, list) else [forme]:
            if couleur not in self.mat:
                m = Rhino.DocObjects.Material()
                m.DiffuseColor = SD.Color.FromArgb(*[int(255 * min(1, c)) for c in couleur])
                self.mat[couleur] = self.doc.Materials.Add(m)
            a = Rhino.DocObjects.ObjectAttributes()
            a.MaterialIndex, a.MaterialSource = self.mat[couleur], Rhino.DocObjects.ObjectMaterialSource.MaterialFromObject
            a.ObjectColor, a.ColorSource = SD.Color.FromArgb(*[int(255 * min(1, c)) for c in couleur]), Rhino.DocObjects.ObjectColorSource.ColorFromObject
            if f is None or not f.IsValid:
                raise ValueError(f"solide invalide, couleur {couleur}")
            OBJETS.append(self.doc.Objects.AddBrep(f, a))

    def mur(self, x0, x1, y0, y1, z0, z1, ha=.07, lo=.24, c=BRIQUE, bouge=None, garde=None, j=.01):
        """Assises à joints croisés, mortier en retrait de 4 mm. x0 x1 : épaisseur ; y0 y1 : longueur. bouge(y, z) : déplacement (dx, dy, dz) d'un bloc ; garde(y, z) : bloc conservé"""
        n = round((z1 - z0) / ha)
        dz = (z1 - z0) / n
        for i in range(n):
            y, k = y0, 0
            while y < y1 - 1e-6:
                f = min(y1, y + (lo / 2 if k == 0 and i % 2 else lo))
                if y1 - f < lo * .2:
                    f = y1
                ym, zm = (y + f) / 2, z0 + (i + .5) * dz
                if garde is None or garde(ym, zm):
                    d = bouge(ym, zm) if bouge else (0, 0, 0)
                    m = max(1, round((x1 - x0) / .125))         # demi-briques dans l'épaisseur, croisées d'une assise à l'autre
                    coupes = sorted({0, m, *range(i % 2, m, 2)}) if x1 - x0 > .24 else [0, m]
                    for q, (a, e) in enumerate(zip(coupes, coupes[1:])):
                        u = .95 + .03 * ((i * 3 + k * 7 + q * 5) % 4)
                        b = bo(x0 + (x1 - x0) * a / m + (j / 2 if a else 0), y + j / 2, z0 + i * dz + j / 2, x0 + (x1 - x0) * e / m - (j / 2 if e < m else 0), f - j / 2, z0 + (i + 1) * dz - j / 2)
                        b.Transform(Transform.Translation(*d))
                        self.add(b, tuple(v * u for v in c))
                    b = bo(x0 + .004, y + (.009 if y == y0 else 0), z0 + i * dz, x1 - .004, f - (.009 if f == y1 else 0), z0 + (i + 1) * dz)
                    b.Transform(Transform.Translation(*d))
                    self.add(b, MORTIER)
                y, k = f, k + 1


def A(**k):
    ANCRES.update(k)


# ---- Une fonction par croquis : (azimut, hauteur) de l'œil en degrés
def chutes(s):
    """Deux piles de 50 cm, hautes de 2,5 m : l'une bascule autour de son arête, l'autre s'écrase"""
    a, H, t = math.radians(9), 2.5, .5
    s.add(bo(-.5, -.25, -.12, 1.2, .75, 0), SOL)
    pile = []
    for i in range(10):
        b = [bo(.005, .005, i * .25 + .005, t - .005, .495, (i + 1) * .25 - .005), bo(.012, .012, i * .25, t - .012, .488, (i + 1) * .25)]
        for q, c in zip(b, (tuple(v * (.95 + .03 * (i * 3 % 4)) for v in PIERRE), MORTIER)):
            q.Transform(Transform.Rotation(a, Vector3d.YAxis, Point3d(t, 0, 0)))
            s.add(q, c)
    o = lambda x, z: (t + (x - t) * math.cos(a) + z * math.sin(a), 0, -(x - t) * math.sin(a) + z * math.cos(a))
    A(pivot=(t, 0, 0), g1=o(t / 2, H / 2), h1=o(t / 2, H), sol1=(o(t / 2, H / 2)[0], 0, 0), joint=o(0, 0))
    d = 2.6
    s.add(bo(d - .6, -.25, -.12, d + 1.1, .75, 0), SOL)
    for i in range(10):
        z, c = i * .25, tuple(v * (.95 + .03 * (i * 3 % 4)) for v in PIERRE)
        g = {2: .012, 3: .03, 4: .018}.get(i, 0)                  # blocs fendus debout, qui s'écartent
        if g:
            for x0, x1, e in ((0, .16, -g), (.17, .33, 0), (.34, .5, g)):
                s.add(bo(d + x0 + e + .004, .005, z + .005, d + x1 + e - .004, .495, z + .245), c)
        else:
            s.add(bo(d + .005, .005, z + .005, d + t - .005, .495, z + .245), c)
            s.add(bo(d + .012, .012, z, d + t - .012, .488, z + .25), MORTIER)
    A(h2=(d + t / 2, 0, H), eclat=(d + t + .07, 0, .87), p0=(d, 0, 0), p1=(d + t, 0, 0), b2=(d, 0, H))
    return -90, 8


def appui(s):
    """Mur d'exemple du site : 50 cm, plancher en bois posé sur 20 cm"""
    t, a = .5, .2
    s.mur(0, t, 0, 1.3, -1.0, 0, c=BRIQUE)
    s.mur(0, t - a, 0, 1.3, 0, .22)
    s.mur(0, t, 0, 1.3, .22, .85)
    for y in (.1, .6, 1.1):
        s.add(bo(t - a, y, .02, 1.75, y + .075, .22), BOIS)
    s.add(bo(t - .002, 0, .22, 1.75, 1.3, .245), PLANCHE)
    s.add(bo(t - a, 0, 0, t, 1.3, .02), MORTIER)
    A(g=(0, 0, -1.0), d=(t, 0, -1.0), axe0=(t / 2, 0, -1.0), axe1=(t / 2, 0, .85), fond=(t - a, 0, 0), arete=(t, 0, 0), tiers=(t - a / 3, 0, 0), haut=(t / 2, 0, .85), plancher=(1.2, 0, .245), gz=(0, 0, 0))
    return -90 + 22, 14


def arete(s):
    """Dalle de 16 cm fléchie à L/300, posée sur 20 cm. Rotation dessinée 12 fois trop forte ; x_c à l'échelle"""
    t, a, e = .5, .2, .16
    th = 3.2 / 300 * 12
    s.mur(0, t, 0, .9, -.56, 0)
    s.mur(0, t - a - .02, 0, .9, 0, .21)
    s.mur(0, t, 0, .9, .28, .63)
    xc = R["arete"]["dalle"]["plein"]
    p = lambda x, z: (t - xc + (x - (t - xc)) * math.cos(th) + z * math.sin(th), 0, -(x - (t - xc)) * math.sin(th) + z * math.cos(th) + 0)
    s.add(prisme([p(x, z) for x, z in ((t - a, 0), (1.35, 0), (1.35, e), (t - a, e))], (0, .9, 0)), BETON)
    A(arete=(t, 0, 0), xc=(t - xc, 0, 0), axe=(t / 2, 0, 0), axe0=(t / 2, 0, -.56), axe1=(t / 2, 0, .63), g=(0, 0, -.56), d=(t, 0, -.56), arriere=p(t - a, 0), fond=(t - a, 0, 0), bout=p(1.35, e), face=(0, 0, .245), dessus=(t / 2, 0, .63), dalle=p(1.0, e))
    return -90, 7


def flambe(s):
    """Mur de 22 cm, 2,80 m, chargé au bord, entre deux planchers : joints ouverts côté bombé. Flèche dessinée : 9 cm"""
    t, H, f, n = .22, 2.8, .09, 40
    s.add(bo(-.35, -.05, -.16, .9, 1.0, 0), BETON)
    s.add(bo(t - .11, -.05, H, .9, 1.0, H + .16), BETON)
    w = lambda z: -f * math.sin(math.pi * z / H)
    for i in range(n):
        z0, z1 = H * i / n, H * (i + 1) / n
        k = abs(w((z0 + z1) / 2)) / f
        i0, i1 = w(z0), w(z1)
        c = tuple(v * (.95 + .03 * (i * 3 % 4)) for v in BRIQUE)
        ouvre = .018 * k ** 2                                    # jour du joint, côté gauche
        s.add(prisme([(i0, 0, z0 + ouvre / 2 + .004), (i0 + t, 0, z0 + .004), (i1 + t, 0, z1 - .004), (i1, 0, z1 - ouvre / 2 - .004)], (0, .9, 0)), c)
        s.add(prisme([(i0 + .07 * k + .004, .01, z0), (i0 + t - .006, .01, z0), (i1 + t - .006, .01, z1), (i1 + .07 * k + .004, .01, z1)], (0, .88, 0)), MORTIER)
    A(pied=(t / 2, 0, 0), tete=(t / 2, 0, H), milieu=(t / 2 + w(H / 2), 0, H / 2), droit=(t / 2, 0, H / 2), charge=(t - .035, 0, H), g=(0, 0, 0), d=(t, 0, 0), ventre=(w(H / 2), 0, H / 2), bord=(t + w(H / 2), 0, H / 2), chargeb=(t - .035, 0, 0))
    for i in range(0, 29):
        z = H * i / 28
        A(**{f"w{i}": (t / 2 + w(z), 0, z)})
    return -90, 6


def contrevent(s):
    """Mur de l'exemple 5.5 du livre : 3 m de long, 2,75 m de haut, 20 cm. Escalier de fissures, ouvert de 2 cm"""
    L, H, t = 3.0, 2.75, .2
    s.add(bo(-.4, -.3, -.2, .6, L + .6, 0), SOL)
    coin = lambda y, z: z > max(.2, 2.45 - .95 * y)             # la fissure suit la diagonale comprimée, du haut poussé au pied opposé
    s.mur(0, t, 0, L, 0, H, ha=.2, lo=.4, c=PIERRE, bouge=lambda y, z: (0, .025, .006) if coin(y, z) else (0, 0, 0))
    s.add(bo(-.1, -.04, H + .006, t + .1, L + .08, H + .18), BETON)
    ea = R["ex55"]["ea"]
    A(pied0=(t, 0, 0), pied1=(t, L, 0), h0=(t, 0, H), h1=(t, L, H), V=(t, L + .06, H + .1), N=(t, L / 2, H + .18), R=(t, ea, 0), lc=(t, L - 2 * (L - ea), 0), Vb=(t, -.06, H + .1))
    return 0, 9


def voute(s):
    """Mur de 22 cm calé entre deux poteaux à 2,80 m, poussé de l'extérieur : trois rotules. Flèche dessinée : 6 cm"""
    l, t, H, f = 2.8, .22, .9, .06
    for x in (-.3, l):
        s.add(bo(x, -.06, 0, x + .3, t + .1, H + .12), BETON)
    n = 7
    for i in range(round(H / .075)):
        z0, z1 = i * .075, (i + 1) * .075
        for k in range(2 * n):                                   # deux moitiés rigides
            g = k < n
            r = 1 - 2 * t * f / (l / 2) / l                      # chaque moitié raccourcie de ce que l'arête comprimée avale
            x0, x1 = (l / 2 * r * k / n, l / 2 * r * (k + 1) / n) if g else (l - l / 2 * r * (2 * n - k) / n, l - l / 2 * r * (2 * n - k - 1) / n)
            an = math.atan(f / (l / 2)) * (1 if g else -1)
            b = bo(x0 + .006, 0, z0 + .004, x1 - .006, t, z1 - .004)
            b.Transform(Transform.Rotation(an, Vector3d.ZAxis, Point3d(0 if g else l, t, 0)))
            c = tuple(v * (.95 + .03 * ((i * 3 + k * 7) % 4)) for v in BRIQUE)
            s.add(b, c)
    an = math.atan(f / (l / 2))
    A(g=(0, 0, H), d=(l, 0, H), cle=(l / 2, f, H), clef=(l / 2 - t * math.sin(an), f + t, H), g2=(0, t, H), d2=(l, t, H), m0=(l * .2, 0, H), pg=(-.15, 0, H + .12), pd=(l + .15, 0, H + .12))
    return -90, 62


def arc(s):
    """Plein cintre, rayon moyen 2 m, épaisseur 0,15 R. Appuis écartés de 10 cm chacun : rotule à la clé et une à chaque rein. Les bas suivent leur appui, les hauts pivotent : la position est entièrement fixée"""
    Rm, ep, n, dx, b = 2.0, R["anneau"]["ep"], 18, .10, .8
    ri, re, th = Rm * (1 - ep / 2), Rm * (1 + ep / 2), math.radians(R["anneau"]["mini"]["rotule"])
    P = lambda r, a: (r * math.sin(a), r * math.cos(a))
    K, B = P(re, 0), P(ri, th)
    zk = B[1] + math.sqrt(math.dist(K, B) ** 2 - (B[0] + dx) ** 2)
    v = math.atan2(B[0] + dx, B[1] - zk) - math.atan2(B[0] - K[0], B[1] - K[1])

    def place(r, a, bas):
        x, z = P(r, a)
        if bas:
            return x + dx, z
        x, z = x - K[0], z - K[1]
        return x * math.cos(v) + z * math.sin(v), zk - x * math.sin(v) + z * math.cos(v)
    js = [math.pi / 2 * i / n for i in range(n + 1)]
    k = min(range(n + 1), key=lambda i: abs(js[i] - th))
    js[k] = th
    for sg in (-1, 1):
        for i in range(n):
            q = [place(r, a, i >= k) for r, a in ((ri, js[i]), (ri, js[i + 1]), (re, js[i + 1]), (re, js[i]))]
            s.add(prisme([(sg * x, 0, z) for x, z in q], (0, b, 0)), tuple(c * (.95 + .03 * (i % 3)) for c in PIERRE))
        s.add(bo(sg * (ri + dx - .08), -.05, -.7, sg * (re + dx + .5), b + .05, -.005), BETON)
    B2 = place(ri, th, True)
    A(cle=(0, 0, zk), cle0=(0, 0, K[1]), reinD=(B2[0], 0, B2[1]), reinG=(-B2[0], 0, B2[1]), d0=(Rm, 0, 0), g0=(-Rm, 0, 0), d1=(Rm + dx, 0, 0), g1=(-Rm - dx, 0, 0), centre=(0, 0, 0), bd=(re + dx + .5, 0, -.3), bg=(-re - dx - .5, 0, -.3), _dcle=K[1] - zk)
    return -90, 7


def double(s):
    """Mur à deux parements de 20 cm et remplissage de 10 cm : la face gauche se détache"""
    H, f = 2.4, .10
    s.add(bo(-.5, -.2, -.14, 1.0, 1.2, 0), SOL)
    w = lambda z: -f * math.sin(math.pi * min(z, H) / H)
    n = 12
    for i in range(n):
        z0, z1 = H * i / n, H * (i + 1) / n
        y, k = 0, 0
        while y < 1.0 - 1e-6:
            e = min(1.0, y + (.19 if k == 0 and i % 2 else .36 + .05 * ((i + k) % 2)))
            if 1.0 - e < .1:
                e = 1.0
            c = tuple(v * (.93 + .03 * ((i * 3 + k * 7) % 4)) for v in PIERRE)
            s.add(prisme([(w(z0), y + .005, z0 + .005), (w(z0) + .2, y + .005, z0 + .005), (w(z1) + .2, y + .005, z1 - .005), (w(z1), y + .005, z1 - .005)], (0, e - y - .01, 0)), c)
            s.add(bo(.3, y + .005, z0 + .005, .5, e - .005, z1 - .005), c)
            y, k = e, k + 1
    g = 0
    for i in range(70):                                          # remplissage : cailloux tassés vers le bas
        x, y, z = .205 + .018 * (i * 7 % 5), .02 + .93 * ((i * 37) % 70) / 70, .02 + 1.75 * ((i * 53) % 70) / 70
        s.add(bo(x, y, z, x + .06, y + .07, z + .05), (.66, .58, .48))
    A(g=(0, 0, 0), a=(.2, 0, 0), b=(.3, 0, 0), d=(.5, 0, 0), hg=(0, 0, H), ha=(.2, 0, H), hb=(.3, 0, H), hd=(.5, 0, H), ventre=(w(H / 2), 0, H / 2), vide=(w(H / 2) + .25, 0, H * .62))
    return -90, 10


def poutre(s):
    """Poutre en bois de 20 x 22 cm, 4,50 m entre axes d'appui"""
    L, b, h, a = 4.5, .2, .22, .1
    for x0, x1 in ((-.35, a), (L - a, L + .35)):
        s.mur_x(x0, x1, -.35, .75, -.84, 0)
    s.add(bo(-a, 0, 0, L + a, b, h), BOIS)
    A(g=(0, 0, 0), d=(L, 0, 0), hg=(0, 0, h), hd=(L, 0, h), m=(L / 2, 0, h), mb=(L / 2, 0, 0), bg=(-a, 0, 0), bh=(-a, 0, h), bas=(0, -.35, -.84))
    return -90, 12


def renfort(s):
    """Poutre en bois de 20 x 22 cm, 5,50 m, sur un HE 140 A de même longueur"""
    L, b, h, a, H, B, tw, tf = 5.5, .2, .22, .1, .133, .14, .0055, .0085
    for x0, x1 in ((-.35, a), (L - a, L + .35)):
        s.mur_x(x0, x1, -.35, .75, -.84 - H, -H)
    s.add(bo(-a, 0, 0, L + a, b, h), BOIS)
    for y0, y1, z0, z1 in ((b / 2 - B / 2, b / 2 + B / 2, -H, tf - H), (b / 2 - B / 2, b / 2 + B / 2, -tf, 0), (b / 2 - tw / 2, b / 2 + tw / 2, tf - H, -tf)):
        s.add(bo(-a, y0, z0, L + a, y1, z1), ACIER)
    A(g=(0, 0, 0), d=(L, 0, 0), hg=(0, 0, h), hd=(L, 0, h), bg=(0, 0, -H), bd=(L, 0, -H))
    return -90, 12


def continue_(s):
    """Poutre en béton sur quatre appuis : 4, 5 et 4 m"""
    xs, b, h = (0, 4, 9, 13), .25, .4
    s.add(bo(-.25, 0, 0, 13.25, b, h), BETON)
    for i, x in enumerate(xs):
        s.add(bo(x - .15, -.02, -1.5, x + .15, b + .02, 0), PIERRE)
        A(**{f"a{i}": (x, 0, 0), f"h{i}": (x, 0, h), f"p{i}": (x, 0, -1.5)})
    return -90, 10


def ferraille(s):
    """Poutre de 30 x 50 cm coupée : trois HA20 tendus, deux HA12 de montage, cadres HA8"""
    b, h, L = .3, .5, 1.5
    c = 1.05
    s.add(bo(0, c, 0, b, L, h), BETON)
    for y in (.15, .35, .55, .75, .95):
        k = [(.03, .03), (b - .03, .03), (b - .03, h - .03), (.03, h - .03)]
        for (x0, z0), (x1, z1) in zip(k, k[1:] + k[:1]):
            s.add(tube((x0, y, z0), (x1, y, z1), .004), FONTE)
    for x in (.05, b / 2, b - .05):
        s.add(tube((x, 0, .05), (x, c + .01, .05), .01), ACIER)
    for x in (.045, b - .045):
        s.add(tube((x, 0, h - .045), (x, c + .01, h - .045), .006), FONTE)
    A(c00=(0, c, 0), c10=(b, c, 0), c11=(b, c, h), c01=(0, c, h), acier=(b / 2, 0, .05), fond=(b, L, 0), cadre=(b - .03, .15, h - .03), montage=(.045, 0, h - .045), a3=(b - .05, 0, .05))
    return -90 + 32, 18


def poteau(s):
    """Poteau en tube d'acier de 3 m, articulé aux deux bouts, rouillé sur 30 cm au milieu. À gauche droit, à droite flambé (flèche dessinée : 20 cm)"""
    H, r = 3.0, .075
    for d, f in ((0, 0), (1.5, .2)):
        s.add(bo(d - .3, -.2, -.3, d + .3, .2, -.14), SOL)
        s.add(bo(d - .3, -.2, H + .14, d + .3, .2, H + .3), BETON)
        for z0, z1 in ((-.14, -.03), (H + .03, H + .14)):
            s.add(bo(d - .1, -.1, z0, d + .1, .1, z1), FONTE)
        for z in (0, H):
            s.add(tube((d, -.12, z), (d, .12, z), .035), FONTE)
        n = 20
        for i in range(n):
            z0, z1 = H * i / n, H * (i + 1) / n
            w = lambda z: d + f * math.sin(math.pi * z / H)
            s.add(tube((w(z0), 0, z0), (w(z1), 0, z1), r * (.86 if i in (9, 10) else 1)), ROUILLE if i in (9, 10) else ACIER)
        A(**{f"p{d and 1}": (d, 0, 0), f"t{d and 1}": (d, 0, H), f"h{d and 1}": (d, 0, H + .3), f"m{d and 1}": (d + f, 0, H / 2), f"b{d and 1}": (d, 0, -.3)})
    A(r0=(r, 0, 1.35), r1=(r, 0, 1.65))
    return -90, 7


def troncon(s):
    """Un tronçon de poutre, déformé par des déplacements connus à ses deux bouts (amplifiés)"""
    L, h, b, n = 2.0, .18, .18, 40
    v1, t1, v2, t2 = .10, .22, .30, -.18
    N = lambda u: (1 - 3 * u ** 2 + 2 * u ** 3, L * (u - 2 * u ** 2 + u ** 3), 3 * u ** 2 - 2 * u ** 3, L * (u ** 3 - u ** 2))
    def axe(x):
        q = N(x / L)
        e = 1e-5
        p = N((x + e) / L)
        y = lambda c: c[0] * v1 + c[1] * t1 + c[2] * v2 + c[3] * t2
        return y(q), (y(p) - y(q)) / e
    haut, bas = [], []
    for i in range(n + 1):
        x = L * i / n
        z, p = axe(x)
        u = 1 / math.hypot(1, p)
        haut.append((x - h / 2 * p * u, 0, z + h / 2 * u))
        bas.append((x + h / 2 * p * u, 0, z - h / 2 * u))
    for i in range(n):
        s.add(prisme([bas[i], bas[i + 1], haut[i + 1], haut[i]], (0, b, 0)), ACIER)
    A(a=(0, 0, 0), b=(L, 0, 0), a1=(0, 0, v1), b1=(L, 0, v2), ta=(.55, 0, v1 + .55 * t1), tb=(L - .55, 0, v2 - .55 * t2), bt=(L + .45, 0, v2 + .45 * t2))
    return -90, 7


def tassement(s):
    """Mur de 8 x 4 m, 40 cm. Le coin droit s'enfonce : le morceau sous la fissure tourne de 1,7 degré autour du bas de la fissure"""
    L, H, t, h, l, x0, th = 8.0, 4.0, .4, .25, .5, 3.5, .03
    def tourne(b):
        b.Transform(Transform.Rotation(th, Vector3d.YAxis, Point3d(x0, 0, 0)))
        return b
    for i in range(16):
        lim, x, k = x0 + i * l / 2, 0, 0
        while x < L - 1e-6:
            f = min(L, x + (l / 2 if k == 0 and i % 2 else l))
            c, m = tuple(v * (.95 + .03 * ((i * 3 + k * 7) % 4)) for v in PIERRE), bo(x, .004, i * h, f, t - .004, (i + 1) * h)
            b = bo(x + .006, 0, i * h + .006, f - .006, t, (i + 1) * h - .006)
            g = (x + f) / 2 > lim
            s.add(tourne(m) if g else m, MORTIER)
            s.add(tourne(b) if g else b, c)
            x, k = f, k + 1
    s.add(bo(-.6, -.3, -.5, x0, t + .3, 0), BETON)
    s.add(tourne(bo(x0 + .01, -.3, -.5, L + .6, t + .3, 0)), BETON)
    q = lambda x, z: (x0 + (x - x0) * math.cos(th) + z * math.sin(th), 0, -(x - x0) * math.sin(th) + z * math.cos(th))
    A(pivot=(x0, 0, 0), coin0=(L, 0, 0), coin=q(L, 0), h0=(x0 + 15 * l / 2, 0, H), h1=q(x0 + 15 * l / 2, H), c1=(x0 + 7 * l / 2, 0, 8 * h), g=(0, 0, 0), hg=(0, 0, H), bas=(L + .6, 0, 0), sem=q(L, -.5))
    return -90, 6


def facade(s):
    """Façade de 40 cm, haute de 4 m, détachée d'un refend de 30 cm. Inclinaison dessinée : 9 cm par mètre"""
    H, t, a = 4.0, .4, .09
    s.add(bo(-.3, -.5, -.15, 4.9, 3.6, 0), SOL)
    for i in range(20):
        z0, z1, x, k = i * .2, (i + 1) * .2, 0, 0
        while x < 3 - 1e-6:
            f = min(3.0, x + (.2 if k == 0 and i % 2 else .4))
            s.add(bo(x + .005, 1.5, z0 + .005, f - .005, 1.8, z1 - .005), tuple(v * (.95 + .03 * ((i * 3 + k * 7) % 4)) for v in BRIQUE))
            x, k = f, k + 1
        y, k = 0, 0
        while y < 3.2 - 1e-6:
            f = min(3.2, y + (.2 if k == 0 and i % 2 else .4))
            b = bo(3.0, y + .005, z0 + .005, 3.0 + t, f - .005, z1 - .005)
            b.Transform(Transform.Rotation(a, Vector3d.YAxis, Point3d(3.0 + t, 0, 0)))
            s.add(b, tuple(v * (.95 + .03 * ((i * 3 + k * 7) % 4)) for v in PIERRE))
            y, k = f, k + 1
    q = lambda x, z: (3.4 + (x - 3.4) * math.cos(a) + z * math.sin(a), 0, -(x - 3.4) * math.sin(a) + z * math.cos(a))
    for y in (.3, 1.25, 2.2, 2.95):                              # chevrons : ils glissent vers le dehors et poussent
        p0, p1 = q(3.2, H + .06), (0, 0, H + 2.0)
        d = math.hypot(p1[0] - p0[0], p1[2] - p0[2])
        u, w = ((p1[0] - p0[0]) / d, (p1[2] - p0[2]) / d), .07
        s.add(prisme([(p0[0] - u[0] * .5 - u[1] * w * sg, y, p0[2] - u[1] * .5 + u[0] * w * sg) for sg in (-1, 1)] + [(p1[0] - u[1] * w * sg, y, p1[2] + u[0] * w * sg) for sg in (1, -1)], (0, .09, 0)), BOIS)
    A(pivot=(3.4, 0, 0), tete=q(3.4, H), tetei=q(3.0, H), refend=(3.0, 1.5, H), g=(0, 1.5, 0), milieu=q(3.2, H / 2), sol=(q(3.2, H / 2)[0], 0, 0), fente=(3.0 + .12, 1.5, 2.6), chevron=(1.4, .3, H + 1.2))
    return -90 + 20, 14


def poids(s):
    """Mur de soutènement de l'exemple du site, à l'échelle : 2,20 m, 60 cm en tête, 1,50 m au pied, arrière vertical"""
    i = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/site_calcules.json", encoding="utf-8"))["soutenement"]["I"]
    H, et, B, D, e, n = i["H"], i["et"], i["B"], i["D"], .9, 11
    av = lambda z: (B - et) * z / H                               # parement avant ; x compté depuis l'avant de la base
    for k in range(n):
        z0, z1 = H * k / n, H * (k + 1) / n
        x, j = B, 0
        while x > av(z0) + 1e-6:
            f = x - (.22 if j == 0 and k % 2 else .36 + .04 * ((k + j) % 2))
            fin = f < av(z0) + .14
            p = [(av(z0) if fin else f, 0, z0), (x, 0, z0), (x, 0, z1), (av(z1) if fin else f, 0, z1)]
            g = .006
            s.add(prisme([(p[0][0] + g, 0, z0 + g), (x - g, 0, z0 + g), (x - g, 0, z1 - g), (p[3][0] + g, 0, z1 - g)], (0, e, 0)), tuple(v * (.93 + .03 * ((k * 3 + j * 7) % 4)) for v in PIERRE))
            s.add(prisme([(p[0][0] + .02, .02, z0), (x - .02, .02, z0), (x - .02, .02, z1), (p[3][0] + .02, .02, z1)], (0, e - .04, 0)), MORTIER)
            x, j = (av(z0) if fin else f), j + 1
    c = H / math.tan(math.radians(60))
    s.add(prisme([(B + .003, 0, 0), (B + c, 0, H), (B + .003, 0, H)], (0, e, 0)), (.80, .68, .50))
    s.add(prisme([(B, 0, 0), (B + 2.3, 0, 0), (B + 2.3, 0, H), (B + c + .01, 0, H)], (0, e, 0)), (.90, .86, .77))
    s.add(bo(-1.1, 0, -.35, B + 2.3, e, -.004), (.90, .86, .77))
    s.add(prisme([(-1.1, 0, 0), (-.004, 0, 0), (av(D) - .004, 0, D), (-1.1, 0, D)], (0, e, 0)), (.90, .86, .77))
    A(av=(0, 0, 0), ar=(B, 0, 0), tg=(B - et, 0, H), td=(B, 0, H), coin=(B + c, 0, H), fond=(B + 2.3, 0, 0), haut=(B + 2.3, 0, H), dev=(-1.1, 0, D))
    return -90, 5


def tour(pts, a0, a1):
    """Solide de révolution autour de z, d'un profil (r, z) fermé"""
    c = PolylineCurve([Point3d(r * math.cos(a0), r * math.sin(a0), z) for r, z in [*pts, pts[0]]])
    b = Rhino.Geometry.RevSurface.Create(c, Rhino.Geometry.Line(Point3d(0, 0, 0), Point3d(0, 0, 1)), 0, a1 - a0).ToBrep().CapPlanarHoles(TOL)
    b.Faces.SplitKinkyFaces()
    return b


def cheminee(s):
    """Cheminée de 37 m de l'exemple, à l'échelle. Le quart avant droit est retiré : on voit la paroi et ses ressauts"""
    C = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/cheminee.json", encoding="utf-8"))
    H, P, F = C["h"], C["parois"], C["semelle"]
    De = lambda z: C["bouche"] + 2 * P[-1][1] + C["fruit"] * (H - z)
    for k, (z0, e) in enumerate(P):
        z1 = P[k + 1][0] if k + 1 < len(P) else H
        m = round((z1 - z0) / .5)
        for j in range(m):
            a, b = z0 + (z1 - z0) * j / m, z0 + (z1 - z0) * (j + 1) / m
            s.add(tour([(De(a) / 2 - e, a), (De(a) / 2, a), (De(b) / 2, b), (De(b) / 2 - e, b)], 0, 1.5 * math.pi), tuple(v * (.94 + .04 * ((j + k) % 3)) for v in BRIQUE))
    for z in range(3, 37, 3):
        s.add(tour([(De(z) / 2, z), (De(z) / 2 + .03, z), (De(z) / 2 + .03, z + .12), (De(z) / 2, z + .12)], 0, 1.5 * math.pi), FONTE)
    b = F["B"] / 2
    s.add(bo(-b, -b, -F["h"] - .6, b, b, -.6), BETON)
    s.add(tour([(De(0) / 2 - P[0][1], -.6), (De(0) / 2, -.6), (De(0) / 2, 0), (De(0) / 2 - P[0][1], 0)], 0, 1.5 * math.pi), BRIQUE)
    s.add(bo(-5, .0, -.15, -De(0) / 2, 5, 0), SOL)
    s.add(tube((-3.6, 0, 0), (-3.6, 0, .85), .14), FONTE)        # un homme de 1,75 m, pour l'échelle
    s.add(tube((-3.6, 0, .85), (-3.6, 0, 1.5), .2), FONTE)
    s.add(tube((-3.6, 0, 1.52), (-3.6, 0, 1.75), .1), FONTE)
    A(pied=(0, 0, 0), tete=(0, 0, H), g=(-De(0) / 2, 0, 0), d=(De(0) / 2, 0, 0), tg=(-De(H) / 2, 0, H), td=(De(H) / 2, 0, H), sem=(0, 0, -F["h"] - .6), sg=(-b, -b, -F["h"] - .6), sd=(b, -b, -F["h"] - .6), cercle=(-De(21) / 2, 0, 21.06))
    for k, (z, e) in enumerate(P):
        z1 = P[k + 1][0] if k + 1 < len(P) else H
        A(**{f"e{k}": (De((z + z1) / 2) / 2, 0, (z + z1) / 2)})
    return -90, 1


def anneau(s):
    """Un mètre de la cheminée, à 20 m de haut. Quatre fissures verticales, ouvertes dehors. Ouvertures dessinées : 8 cm"""
    C = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/cheminee.json", encoding="utf-8"))
    R0, e, h, n, m = (C["bouche"] + 2 * C["parois"][-1][1] + C["fruit"] * (C["h"] - 20)) / 2, .48, .75, 12, 10
    for q in range(4):
        a0 = math.pi / 2 * q + .35
        for i in range(m):
            for k in range(n):
                for c, (r0, r1) in enumerate(((R0 - e, R0 - e / 2), (R0 - e / 2, R0))):
                    d = (k + (.5 if (i + c) % 2 else 0), k + 1 + (.5 if (i + c) % 2 else 0))
                    for u, v in ([(d[0], min(n, d[1]))] + ([(0, .5)] if (i + c) % 2 and k == 0 else [])):
                        if v - u < .01:
                            continue
                        f = lambda r, t: a0 + math.pi / 2 * t / n + (.04 / R0 * (r - R0 + e) / e) * (1 - 2 * t / n)
                        p = [(r * math.cos(f(r, t)), r * math.sin(f(r, t)), i * h / m + .003) for r, t in ((r0 + .004, u + .03), (r1 - .004, u + .03), (r1 - .004, v - .03), (r0 + .004, v - .03))]
                        s.add(prisme(p, (0, 0, h / m - .006)), tuple(x * (.94 + .03 * ((i * 3 + k * 7 + c * 5) % 4)) for x in BRIQUE))
    for z in (.16, .52):
        s.add(tour([(R0, z), (R0 + .02, z), (R0 + .02, z + .08), (R0, z + .08)], 0, 2 * math.pi - 1e-6), ACIER)
    w = .35 - math.pi / 2
    A(centre=(0, 0, h), ext=(R0 * math.cos(-2.2), R0 * math.sin(-2.2), h), int_=((R0 - e) * math.cos(-2.2), (R0 - e) * math.sin(-2.2), h), fente=(R0 * math.cos(w), R0 * math.sin(w), h), cercle=(R0 * math.cos(-2.4), R0 * math.sin(-2.4), .56), gauche=(-R0, 0, h), droite=(R0, 0, h), dedans=(0, .2, h))
    return -90, 42


def mur_x(self, x0, x1, y0, y1, z0, z1, ha=.07, lo=.24, c=BRIQUE, j=.01):
    """Comme mur(), vu de face : longueur le long de x"""
    n = round((z1 - z0) / ha)
    dz = (z1 - z0) / n
    for i in range(n):
        x, k = x0, 0
        while x < x1 - 1e-6:
            f = min(x1, x + (lo / 2 if k == 0 and i % 2 else lo))
            if x1 - f < lo * .2:
                f = x1
            s, z = .95 + .03 * ((i * 3 + k * 7) % 4), z0 + i * dz
            self.add(bo(x, y0 + .004, z, f, y1 - .004, z + dz), MORTIER)
            self.add(bo(x + j / 2, y0, z + j / 2, f - j / 2, y1, z + dz - j / 2), tuple(v * s for v in c))
            x, k = f, k + 1


Scene.mur_x = mur_x
BOUTISSE = (.58, .24, .17)


def appareils(s):
    """Quatre murs de 22 cm en briques de 22 x 10,5 x 6,5 cm, joints de 1 cm. Boutisses en foncé"""
    Lm, n, pas = 1.035, 8, 1.27
    for q, sorte in enumerate(("P", "US", "F", "A")):
        X, Y = q * pas * math.cos(math.radians(24)), q * pas * math.sin(math.radians(24))      # alignés en travers du regard
        s.add(bo(X + .004, Y + .004, 0, X + Lm - .004, Y + .216, n * .075 - .016), MORTIER)
        for i in range(n):
            z = i * .075
            boutisses = sorte == "A" and i % 2 or sorte == "US" and i % 6 == 1
            pieces = []
            if sorte == "F":
                d = -.345 + (.1725 if i % 2 else 0)
                while d < Lm:
                    pieces += [(d, d + .22, 0), (d + .23, d + .335, 1)]
                    d += .345
            else:
                p, d = (.115, -.0575) if boutisses else (.23, -.115 if i % 2 == 0 and sorte != "A" else 0)
                while d < Lm:
                    pieces.append((d, d + p - .01, 1 if boutisses else 0))
                    d += p
            for k, (u, v, b) in enumerate(pieces):
                u, v = max(0, u), min(Lm, v)
                if v - u < .03:
                    continue
                c = tuple(x * (.95 + .03 * ((i * 3 + k * 7) % 4)) for x in (BOUTISSE if b else BRIQUE))
                for y0, y1 in ([(0, .22)] if b else [(0, .105), (.115, .22)]):
                    s.add(bo(X + u, Y + y0, z, X + v, Y + y1, z + .065), c)
        A(**{f"g{q}": (X, Y, 0), f"d{q}": (X + Lm, Y, 0), f"h{q}": (X + Lm / 2, Y + .11, n * .075), f"e{q}": (X + Lm, Y + .22, 0)})
    return -90 + 24, 30


def boutisses(s):
    """Mur de moellons de 50 cm, deux faces de 20 cm et un remplissage de 10. À gauche sans boutisse, à droite avec"""
    t, f, h, n, e = .5, .2, .2, 8, .9
    X = 1.5 * math.cos(math.radians(14))
    Y = 1.5 * math.sin(math.radians(14))
    for q, (X, Y) in enumerate(((0, 0), (X, Y))):
        s.add(bo(X - .25, Y - .15, -.12, X + t + .25, Y + e + .15, 0), SOL)
        for i in range(n):
            z, sens = i * h, {1: "g", 2: "d", 5: "p"}.get(i) if q else None
            longues = {"g": (0, .325), "d": (t - .325, t), "p": (0, t)}.get(sens)
            for k in range(4):
                y0, y1 = (k * .3 - (.15 if i % 2 else 0)), (k * .3 + .3 - (.15 if i % 2 else 0))
                y0, y1 = max(0, y0), min(e, y1)
                if y1 - y0 < .05:
                    continue
                for c0, c1 in ((0, f), (t - f, t)):
                    if longues and k % 3 == 0 and longues[0] <= c0 + .001 and longues[1] >= c1 - .001:
                        continue
                    u = .95 + .03 * ((i * 3 + k * 7 + (c0 > 0) * 5) % 4)
                    if longues and k % 3 == 0:                # la face opposée commence où la boutisse finit
                        c0, c1 = (.331, t) if sens == "g" else (0, t - .331)
                    s.add(bo(X + c0, Y + y0 + .006, z + .006, X + c1, Y + y1 - .006, z + h - .006), tuple(v * u for v in PIERRE))
                if longues and k % 3 == 0:
                    s.add(bo(X + longues[0], Y + y0 + .006, z + .006, X + longues[1], Y + y1 - .006, z + h - .006), (.80, .56, .33))
            libre = [] if longues else [(f, t - f)]
            s.add(bo(X + .01, Y + (.31 if longues else .012), z, X + t - .01, Y + e - .012, z + h - .004), (.72, .68, .61))
            for a, b in libre:                                # remplissage : petites pierres en désordre
                for m in range(12):
                    r = (.61 * m + .37 * i + .2 * q) % 1
                    x = X + a + .004 + (b - a - .05) * r
                    zz = z + .005 + m // 2 * h / 6.3
                    s.add(bo(x, Y - .002 + .01 * r, zz, x + .03 + .015 * r, Y + .05, zz + .02 + .007 * r), (.62, .57, .50))
        A(**{f"g{q}": (X, Y, 0), f"d{q}": (X + t, Y, 0), f"m{q}": (X + t / 2, Y + e / 2, n * h)})
    A(f0=(0, 0, 0), f1=(f, 0, 0), f2=(t - f, 0, 0), bg0=(X, Y, h), bg1=(X + .325, Y, h), bd=(X + t, Y, 2.5 * h), bg=(X + .1, Y, 1.5 * h), par=(X + .25, Y, 5.5 * h), rem=(.25, 0, 1.1), c0=(X + t - .325, Y, 2 * h), c1=(X + .325, Y, 2 * h))
    return -90 + 14, 12


def harpage(s):
    """Angle de deux murs de 50 cm, assises de 25 cm. À gauche, joint droit : la façade se décolle (inclinaison dessinée : 7 cm par mètre). À droite, angle harpé"""
    t, h, n, L, a = .5, .25, 10, 2.0, .07
    for q, d in enumerate((0, 2.5)):
        s.add(bo(d - .35, -d - .45, -.12, d + L + .1, -d + L + .1, 0), SOL)
        for i in range(n):
            z = i * h
            for mur_ in (0, 1):                               # 0 : façade, le long de x ; 1 : refend, le long de y
                passe = (i % 2 == mur_) if q else mur_ == 0
                u, k = (0 if passe else t), 0
                while u < L - 1e-6:
                    lg = (.9 if passe and q and k == 0 else .5 if k or i % 2 else .25)
                    v = min(L, u + lg)
                    c = tuple(x * (.95 + .03 * ((i * 3 + k * 7) % 4)) for x in ((BRIQUE if mur_ else PIERRE)))
                    b = bo(u + .006, .0, z + .006, v - .006, t, z + h - .006) if mur_ == 0 else bo(0, u + .006, z + .006, t, v - .006, z + h - .006)
                    if q == 0 and mur_ == 0:
                        b.Transform(Transform.Rotation(a, Vector3d.XAxis, Point3d(0, 0, 0)))
                    b.Transform(Transform.Translation(d, -d, 0))
                    s.add(b, c)
                    u, k = v, k + 1
        A(**{f"haut{q}": (d, -d, n * h), f"pied{q}": (d, -d, 0)})
    D = 2.5
    A(fente=(0, t - 2.0 * math.sin(a) * .5, 2.0), fac=(1.2, 0, 1.3), ref=(0, 1.3, 1.3), q0=(D, -D, 1.5), q1=(D + .9, -D, 1.5), r1=(D, -D + .9, 1.75), r0=(D, -D, 1.75), tete=(1.0, -n * h * math.sin(a), n * h), tetec=(D + 1.0, -D, n * h), h0=(D + L, -D, 0))
    return -135, 20


def croix(s):
    """Deux socles carrés de 4 m, hauts de 3,6 m, briques regroupées par blocs de 50 x 20 cm. Ouvertures dessinées : 6 cm. À gauche, un X ; à droite, un réseau de losanges"""
    W, H, h, lo = 4.0, 3.6, .2, .5
    for q, X in enumerate((0, 5.6)):
        s.add(bo(X + .05, .3, 0, X + W - .05, W, H - .02), (.30, .22, .19))
        s.add(bo(X - .3, -.3, -.2, X + W + .3, W + .3, 0), SOL)
        s.add(bo(X - .1, -.1, H + .06, X + W + .1, W + .1, H + .26), PIERRE)
        s.add(tube((X + W / 2, W / 2, H + .26), (X + W / 2, W / 2, H + 2.2), 1.6), BRIQUE)
        for i in range(round(H / h)):
            x, k = 0, 0
            while x < W - 1e-6:
                f = min(W, x + (lo / 2 if k == 0 and i % 2 else lo))
                u, v = (x + f) / 2 - W / 2, (i + .5) * h - H / 2
                if q:
                    c = 1.7                                   # côté des losanges, mesuré en largeur
                    a, b = math.floor((u + v) / c + .5), math.floor((u - v) / c + .5)
                    dx, dz = .045 * (a + b) / 2, .045 * (a - b) / 2 + .03
                else:
                    dx, dz = ((.06 if u > 0 else -.06), .03) if abs(u) > abs(v) else (0, .06 if v > 0 else 0)
                c = tuple(w * (.95 + .03 * ((i * 3 + k * 7) % 4)) for w in BRIQUE)
                s.add(bo(X + x + .006 + dx, 0, i * h + .006 + dz, X + f - .006 + dx, .3, (i + 1) * h - .006 + dz), c)
                x, k = f, k + 1
        A(**{f"hg{q}": (X + .2, 0, H - .2), f"hd{q}": (X + W - .2, 0, H - .2), f"bg{q}": (X + .2, 0, .2), f"bd{q}": (X + W - .2, 0, .2), f"c{q}": (X + W / 2, 0, H / 2), f"t{q}": (X + W / 2, W / 2, H + 2.2), f"g{q}": (X, 0, H / 2), f"d{q}": (X + W, 0, H / 2), f"f{q}": (X + W / 2, .4, H + 1.2)})
    return -90, 7



def peau(s):
    """Six assises de la cheminée, à 10 m de haut. Coeur de 48 cm, peau de 22 cm en boutisses, que le vent de gauche aplatit : elle s'écarte sur les flancs et s'y fend. Écart dessiné : 9 cm ; fissure : 5 cm"""
    C = json.load(open(PROJET + "/travail/note_theorie_maconnerie/donnees/cheminee.json", encoding="utf-8"))
    R0, h, m = (C["bouche"] + 2 * C["parois"][-1][1] + C["fruit"] * (C["h"] - 10)) / 2, .075, 8
    bloc = lambda r0, r1, a0, a1, i, dx, dy, c: s.add(prisme([(r * math.cos(a) + dx, r * math.sin(a) + dy, i * h + .003) for r, a in ((r0, a0), (r1, a0), (r1, a1), (r0, a1))], (0, 0, h - .006)), c)
    for i in range(m):
        for c, (r0, r1, nb) in enumerate(((R0 - .72, R0 - .485, 30), (R0 - .475, R0 - .24, 38), (R0 - .22, R0, 92))):
            p = 2 * math.pi / nb
            for k in range(nb):
                a = -math.pi / 2 + (k + (.5 if (i + c) % 2 else 0)) * p
                am, dx, dy = a + p / 2, 0, 0
                if c == 2:
                    ecart = .09 * math.sin(am) ** 2
                    u = (am + math.pi / 2 - (i - m / 2) * p / 2 + math.pi) % (2 * math.pi) - math.pi
                    g = .025 * math.copysign(1, u) * max(0, 1 - abs(u) / .9)
                    dx, dy = ecart * math.cos(am) - g * math.sin(am), ecart * math.sin(am) + g * math.cos(am)
                j = .06 * p
                bloc(r0, r1, a + j, a + p - j, i, dx, dy, tuple(x * (.94 + .03 * ((i * 3 + k * 7 + c * 5) % 4)) for x in (BRIQUE if c == 2 else PIERRE)))
    H = m * h
    A(centre=(0, 0, H), vent=(-R0, 0, H), droite=(R0, 0, H), fente=(0, -R0 - .09, H * .55), vide=(R0 * math.cos(-1.1) * .9, R0 * math.sin(-1.1) * .9, H), coeur=(-(R0 - .48) * math.cos(1), (R0 - .48) * math.sin(1), H), peau=((R0 - .05) * math.cos(.75), (R0 + .0) * math.sin(.75), H))
    return -90, 48


VUES = dict(peau=peau, chutes=chutes, appui=appui, arete=arete, flambe=flambe, contrevent=contrevent, voute=voute, arc=arc, double=double, poutre=poutre, renfort=renfort, ferraille=ferraille, poteau=poteau, troncon=troncon, tassement=tassement, facade=facade, poids=poids, cheminee=cheminee, anneau=anneau, appareils=appareils, boutisses=boutisses, harpage=harpage, croix=croix, **{"continue": continue_})


def vue(doc, v, nom, az, ht, larg=1800):
    Rhino.RhinoApp.RunScript("_-SetDisplayMode _Viewport=_Active _Mode=_Concept", False)
    Rhino.RhinoApp.Wait()
    p = v.ActiveViewport
    if p.DisplayMode.EnglishName != "Concept":
        raise ValueError("mode d'affichage « Concept » introuvable")
    a, h = math.radians(az), math.radians(ht)
    oeil = Vector3d(math.cos(h) * math.cos(a), math.cos(h) * math.sin(a), math.sin(h))
    droite = Vector3d(-math.sin(a), math.cos(a), 0)
    haut = Vector3d.CrossProduct(oeil, droite)
    uv = lambda q: (q[0] * droite.X + q[1] * droite.Y + q[2] * droite.Z, q[0] * haut.X + q[1] * haut.Y + q[2] * haut.Z)
    bb = Rhino.Geometry.BoundingBox.Empty
    pts = []
    for i in OBJETS:
        g = doc.Objects.FindId(i).Geometry
        bb.Union(g.GetBoundingBox(True))
        t = g.GetBoundingBox(Plane(Point3d.Origin, droite, haut))      # contour vu, arrondis compris
        pts += [(t.Min.X, t.Min.Y), (t.Max.X, t.Max.Y)]
    u0, u1, v0, v1 = min(q[0] for q in pts), max(q[0] for q in pts), min(q[1] for q in pts), max(q[1] for q in pts)
    m = .02 * max(u1 - u0, v1 - v0)
    u0, u1, v0, v1 = u0 - m, u1 + m, v0 - m, v1 + m
    l, k = u1 - u0, v1 - v0
    w = larg if l >= k else int(larg * l / k)
    px = (w, int(round(w * k / l)))
    c = bb.Center
    prof = c.X * oeil.X + c.Y * oeil.Y + c.Z * oeil.Z
    um, vm = (u0 + u1) / 2, (v0 + v1) / 2
    cible = Point3d(*(um * droite[i] + vm * haut[i] + prof * oeil[i] for i in range(3)))
    d = bb.Diagonal.Length * 3
    p.ChangeToParallelProjection(True)
    p.SetCameraLocations(cible, cible + oeil * d)
    p.CameraUp = haut
    # Cadre exact : la fenêtre Rhino prend les proportions de l'image, puis le tronc de vue est imposé
    vp = Rhino.DocObjects.ViewportInfo(p)
    vp.SetFrustum(-l / 2, l / 2, -k / 2, k / 2, d * .05, d * 3)
    p.SetViewProjection(vp, False)
    k2 = Rhino.Display.ViewCapture()
    k2.Width, k2.Height, k2.ScaleScreenItems, k2.DrawAxes, k2.DrawGrid, k2.DrawGridAxes, k2.TransparentBackground = px[0], px[1], False, False, False, False, True
    v.Redraw()
    bmp = k2.CaptureToBitmap(v)
    bmp.Save(f"{SORTIE}/{nom}.png", SD.Imaging.ImageFormat.Png)
    # Ancres : fraction de la largeur et de la hauteur, depuis le coin haut gauche
    pos = {}
    for n, q in ANCRES.items():
        if n[0] == "_":
            pos[n] = q
            continue
        x, y = uv(q)
        pos[n] = [(x - u0) / l, (v1 - y) / k]
    return dict(px=[bmp.Width, bmp.Height], metres=[l, k], bornes=[(min(q[0] for q in pts) - u0) / l, (v1 - max(q[1] for q in pts)) / k, (max(q[0] for q in pts) - u0) / l, (v1 - min(q[1] for q in pts)) / k], hauteur=ht, ancres=pos)


def go():
    os.makedirs(SORTIE, exist_ok=True)
    doc, dit = Rhino.RhinoDoc.ActiveDoc, []
    f = SORTIE + "/ancres.json"
    tout = json.load(open(f, encoding="utf-8")) if os.path.exists(f) else {}
    try:
        doc.AdjustModelUnitSystem(Rhino.UnitSystem.Meters, False)
        doc.ModelAbsoluteTolerance = TOL
        v = doc.Views.Find("Perspective", False)
        doc.Views.ActiveView = v
        v.Maximized = True
        noms = os.environ.get("VUES", "").split() or list(VUES)
        for nom in (noms * 3)[:3] + noms:                       # trois vues à blanc : le mode « Concept » ne s'établit qu'après deux captures
            s = Scene(doc)
            try:
                tout[nom] = vue(doc, v, nom, *VUES[nom](s))
            except Exception:
                dit.append(f"{nom} : " + " | ".join(traceback.format_exc().strip().splitlines()[-3:]))
            for i in OBJETS:
                doc.Objects.Delete(i, True)
            OBJETS.clear()
            ANCRES.clear()
        json.dump(tout, open(f, "w", encoding="utf-8", newline="\n"), indent=1, sort_keys=True)
        msg = "ERREUR\n" + "\n".join(dit) if dit else f"OK Rhino {Rhino.RhinoApp.Version}"
    except Exception:
        msg = "ERREUR\n" + traceback.format_exc()
    open(SORTIE + "/journal.txt", "w", encoding="utf-8").write(msg + "\n")
    doc.Modified = False
    Rhino.RhinoApp.Exit(False)


go()
