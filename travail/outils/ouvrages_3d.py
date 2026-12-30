#! python3
"""ouvrages_3d.py — une perspective par page du site : l'ouvrage étudié dans son contexte, la pièce calculée en orange. À lancer PAR Rhino (recette « just ouvrages »), qui s'ouvre une minute puis se ferme.
Cotes en mètres, proches des exemples affichés à l'ouverture des pages. Écrit travail/ouvrages_3d/brut/<page>.png et journal.txt ; la recette les rogne, les allège pour le site et les guides, puis efface brut/.
Variables d'environnement : PROJET, dossier du projet ; VUES, pages voulues séparées par des espaces (toutes si vide)."""
import math
import os
import traceback

import Rhino
import System.Drawing as SD
from Rhino.Geometry import Box, Brep, Circle, Cylinder, Interval, Line, Plane, Point3d, PolylineCurve, Sphere, Surface, Vector3d

PROJET = os.environ["PROJET"]
SORTIE = PROJET + "/travail/ouvrages_3d/brut"
TOL = 1e-4
ETUDE, BETON, MUR, PIERRE, BOIS, POUTRE, ACIER, TERRE, GRAVE, GRIS, ROUGE, SOLFINI, BRIQUE, EAU = (.96, .52, .13), (.80, .81, .80), (.93, .90, .84), (.86, .80, .70), (.90, .78, .58), (.76, .58, .36), (.52, .64, .76), (.70, .58, .44), (.80, .76, .68), (.60, .64, .68), (.76, .22, .16), (.88, .88, .86), (.80, .52, .42), (.45, .68, .84)
OBJETS = []


def bo(x0, y0, z0, x1, y1, z1):
    return Box(Plane.WorldXY, Interval(min(x0, x1), max(x0, x1)), Interval(min(y0, y1), max(y0, y1)), Interval(min(z0, z1), max(z0, z1))).ToBrep()


def prisme(pts, vec):
    c = PolylineCurve([Point3d(*q) for q in [*pts, pts[0]]])
    b = Brep.CreateFromSurface(Surface.CreateExtrusion(c, Vector3d(*vec))).CapPlanarHoles(TOL)
    b.Faces.SplitKinkyFaces()
    return b


def tube(p, q, r):
    v = Point3d(*q) - Point3d(*p)
    return Cylinder(Circle(Plane(Point3d(*p), v), r), v.Length).ToBrep(True, True)


def moins(b, outil):
    r = Brep.CreateBooleanDifference(b, outil, TOL)
    if r is None or len(r) == 0:
        raise ValueError("découpe impossible")
    return r[0]


def profil(x0, x1, y, z, h, b, tw, tf, axe="x"):
    """Profilé en I posé à la hauteur z (dessous), le long de x ou de y"""
    c = [(-b / 2, 0), (b / 2, 0), (b / 2, tf), (tw / 2, tf), (tw / 2, h - tf), (b / 2, h - tf), (b / 2, h), (-b / 2, h), (-b / 2, h - tf), (-tw / 2, h - tf), (-tw / 2, tf), (-b / 2, tf)]
    return prisme([(x0, y + u, z + w) for u, w in c], (x1 - x0, 0, 0)) if axe == "x" else prisme([(y + u, x0, z + w) for u, w in c], (0, x1 - x0, 0))


class Scene:
    def __init__(self, doc):
        self.doc, self.mat = doc, {}

    def add(self, forme, couleur, transp=0):
        for f in forme if isinstance(forme, list) else [forme]:
            cle = (couleur, transp)
            if cle not in self.mat:
                m = Rhino.DocObjects.Material()
                m.DiffuseColor = SD.Color.FromArgb(*[int(255 * c) for c in couleur])
                m.Transparency = transp
                self.mat[cle] = self.doc.Materials.Add(m)
            a = Rhino.DocObjects.ObjectAttributes()
            a.MaterialIndex, a.MaterialSource = self.mat[cle], Rhino.DocObjects.ObjectMaterialSource.MaterialFromObject
            a.ObjectColor, a.ColorSource = SD.Color.FromArgb(*[int(255 * c) for c in couleur]), Rhino.DocObjects.ObjectColorSource.ColorFromObject
            if f is None or not f.IsValid:
                raise ValueError(f"solide invalide, couleur {couleur}")
            OBJETS.append(self.doc.Objects.AddBrep(f, a))

    def homme(self, x, y, z=0):
        s = [tube((x + d * .09, y, z), (x + d * .09, y, z + .82), .07) for d in (-1, 1)] + [tube((x + d * .235, y, z + .8), (x + d * .20, y, z + 1.42), .045) for d in (-1, 1)] + [Sphere(Point3d(x, y, z + 1.62), .105).ToBrep(), tube((x, y, z + 1.45), (x, y, z + 1.55), .05)]
        c = [(-.15, .8), (.15, .8), (.2, 1.46), (-.2, 1.46)]
        self.add(s + [prisme([(x + a, y - .09, z + b) for a, b in c], (0, .18, 0))], GRIS)

    def fleche(self, x, y, z, h=.45, r=.03):
        p = Plane(Point3d(x, y, z), Vector3d.ZAxis)
        self.add([Rhino.Geometry.Cone(p, 3.4 * r, 2.6 * r).ToBrep(True), tube((x, y, z + 3.2 * r), (x, y, z + h), r)], (.17, .42, .69))

    def terrain(self, x0, y0, x1, y1, z=0, e=.35, c=TERRE):
        self.add(bo(x0, y0, z - e, x1, y1, z), c)

    def pierres(self, contour, y0, y1, h=.28, c=PIERRE):
        """Mur en pierres : contour(z) -> (x avant, x arrière) ; assises à joints décalés, avec un petit retrait entre elles"""
        z, i = contour.z0, 0
        n = max(1, round((contour.z1 - contour.z0) / h))
        dz = (contour.z1 - contour.z0) / n
        for i in range(n):
            a0, b0 = contour(z)
            a1, b1 = contour(z + dz)
            y, j = y0, 0
            while y < y1 - 1e-6:
                l = .42 + .13 * ((i * 5 + j * 3) % 4)
                if j == 0 and i % 2:
                    l *= .55
                f = min(y1, y + l)
                if y1 - f < .18:
                    f = y1
                self.add(prisme([(a0, y, z), (b0, y, z), (b1, y, z + dz), (a1, y, z + dz)], (0, f - y, 0)), tuple(v * (.95 + .03 * ((i * 3 + j * 7) % 4)) for v in c))
                y, j = f, j + 1
            z += dz


class Droit:
    def __init__(self, z0, z1, f):
        self.z0, self.z1, self.f = z0, z1, f

    def __call__(self, z):
        return self.f(z)


# ---- Une fonction par page. Chacune rend (azimut, hauteur) de l'œil en degrés, et la partie visée si ce n'est pas tout
def dallage(s):
    s.terrain(0, 0, 7, 5, -.38, .5)
    s.add(bo(0, 0, -.38, 7, 5, -.18), GRAVE)
    for i, (a, b) in enumerate(((0, 3.5), (3.5, 7))):
        for j, (c, d) in enumerate(((0, 2.5), (2.5, 5))):
            s.add(bo(a + .008, c + .008, -.18, b - .008, d - .008, 0), ETUDE if (i, j) == (0, 0) else SOLFINI)
    for x in (1.1, 2.4):
        for y in (.75, 1.65):
            s.add(bo(x - .1, y - .1, 0, x + .1, y + .1, .03), GRIS)
            s.add(tube((x, y, .03), (x, y, .45), .05), GRIS)
    s.add(bo(.9, .55, .45, 2.6, 1.85, 1.15), ACIER)
    s.add(bo(1.1, .7, 1.15, 2.1, 1.7, 1.75), ACIER)
    s.homme(4.6, 2.2)
    return -62, 28


def ossature(s, dalle, poutres, nx=2, L=5.0, lp=5.5, h=.16, hp=.45, bp=.25, H=2.7, ouvert=True):
    s.add(bo(-.6, -.6, -.12, nx * L + .6, lp + .6, 0), SOLFINI)
    for i in range(nx + 1):
        for y in (0, lp):
            s.add(bo(i * L - .15, y - .15, 0, i * L + .15, y + .15, H), BETON)
        s.add(bo(i * L - bp / 2, -.15, H, i * L + bp / 2, lp + .15, H + hp - h), poutres(i))
    d = bo(-.2, -.2, H + hp - h, nx * L + .2, lp + .2, H + hp)
    s.add(moins(d, bo(L * 1.45, -1, 0, nx * L + 1, lp * .55, 9)) if ouvert else d, dalle)


def plancher(s):
    ossature(s, ETUDE, lambda i: ETUDE if i == 1 else BETON)
    s.homme(2.6, 1.2)
    s.homme(3.4, 2.4, 3.15)
    s.add(bo(1.2, 2.2, 3.15, 2.2, 3.2, 4.0), ACIER)
    return -58, 14


def poutre(s):
    H, L, lp, h, hp = 2.7, 4.2, 6.0, .16, .5
    s.add(bo(-.6, -.6, -.12, 2 * L + .6, lp + .6, 0), SOLFINI)
    for i in range(3):
        for y in (0, lp):
            s.add(bo(i * L - .15, y - .15, 0, i * L + .15, y + .15, H), BETON)
        s.add(bo(i * L - .14, -.15, H, i * L + .14, lp + .15, H + hp), ETUDE if i == 1 else BETON)
    s.add(bo(-.14 - .1, -.15, H + hp, L + .14, lp + .15, H + hp + h), BETON)
    s.homme(L + 2.0, 1.4)
    s.homme(1.8, 2.6, H + hp + h)
    return -34, 15


def poteau(s):
    H, L, lp = 2.8, 4.5, 4.5
    s.add(bo(-L * .55, -lp * .55, -.12, L * 1.1, lp * 1.1, 0), SOLFINI)
    for x in (0, L):
        for y in (0, lp):
            s.add(bo(x - .15, y - .15, 0, x + .15, y + .15, H), ETUDE if x == 0 and y == 0 else BETON)
    for y in (0, lp):
        s.add(bo(-L * .5, y - .125, H, L * 1.08, y + .125, H + .3), BETON)
    s.add(bo(-L * .5, -lp * .5, H + .3, L * 1.08, lp * 1.08, H + .46), BETON)
    s.add(bo(-.15, -.15, H + .46, .15, .15, H + 1.4), BETON)
    s.homme(1.3, -.7)
    return -60, 10


def poutrelles(s):
    H, L, n = 2.5, 4.2, 5
    s.add(bo(-.3, -.4, -.12, L + .3, n * .6 + .3, 0), SOLFINI)
    s.add(bo(-.2, 0, 0, 0, n * .6, H), MUR)
    s.add(bo(L, 0, 0, L + .2, n * .6, H), MUR)
    for i in range(n + 1):
        y = i * .6
        s.add([bo(-.1, y - .06, H, L + .1, y + .06, H + .05), bo(-.1, y - .03, H + .05, L + .1, y + .03, H + .15)], ETUDE)
    for i in range(n):
        y = i * .6
        lon = L if i >= 3 else L * (.35 + .2 * i)
        x = 0
        while x < lon - .01:
            f = min(lon, x + .25)
            c = [(.065, .05), (.535, .05), (.535, .09), (.46, .17), (.14, .17), (.065, .09)]
            s.add(prisme([(x + .004, y + u, H + w) for u, w in c], (f - x - .008, 0, 0)), (.86, .72, .60))
            x = f
    s.add(bo(-.2, 3 * .6 + .1, H + .17, L + .2, n * .6 + .06, H + .22), BETON)
    s.homme(3.2, .4)
    return -58, 26


def semelle(s):
    for a in (bo(-1.6, .15, -1.05, 1.7, 2.0, -.12), bo(-1.6, -.9, -1.05, -.62, .15, -.12)):
        s.add(a, TERRE)
    s.add(bo(-1.6, -.9, -1.3, 1.7, 2.0, -1.05), TERRE)
    s.add(bo(-1.6, .15, -.12, 1.7, 2.0, 0), SOLFINI)
    s.add(bo(-.6, -.6, -1.05, .6, .6, -.70), ETUDE)
    s.add(bo(-.15, -.15, -.70, .15, .15, 1.9), BETON)
    s.homme(1.15, 1.0)
    s.fleche(0, 0, 1.92, .5, .035)
    return -55, 22


def filante(s):
    s.add([bo(-1.7, -1.4, -.8, -.3, 3.2, 0), bo(.3, .8, -.8, 1.9, 3.2, -.12)], TERRE)
    s.add(bo(.13, .8, -.12, 1.9, 3.2, 0), SOLFINI)
    s.add(bo(-1.7, -1.4, -1.1, 1.9, 3.2, -.8), TERRE)
    s.add(bo(-.3, -1.4, -.8, .3, 3.2, -.5), ETUDE)
    s.pierres(Droit(-.5, 1.5, lambda z: (-.1, .1)), -1.4, 3.2, .2, (.84, .84, .82))
    s.homme(1.0, 1.7)
    return -48, 24


def portance(s):
    for z0, z1, c in ((-3.2, -2.1, (.62, .52, .42)), (-2.1, -1.0, (.74, .62, .46)), (-1.0, 0, (.66, .54, .38))):
        s.add(prisme([(-2.4, .3, z0), (3.2, .3, z0), (3.2, .3, z1), (-2.4, .3, z1)], (0, 2.4, 0)), c)
    s.add(bo(-.75, -.45, -1.35, .75, .295, -1.0), ETUDE)
    s.add(bo(-.15, -.15, -1.0, .15, .15, .5), BETON)
    for z in (-1.6, -1.95, -2.3):
        r = .75 + (-1.35 - z) * .45
        s.add(bo(-r, .24, z - .02, r, .295, z + .02), (.17, .42, .69))
    s.add(tube((2.2, .15, -2.7), (2.2, .15, 1.5), .035), ACIER)
    s.add(tube((2.2, .15, -2.35), (2.2, .15, -1.75), .07), ROUGE)
    s.add([tube((2.2, .15, 1.45), (2.2 + dx, .9 * dy + .9, 0), .03) for dx, dy in ((-.6, .3), (.6, .3), (0, 1.0))], ACIER)
    s.homme(1.2, 1.1)
    return -72, 14


def travee(s, L, H, larg, plan, mur=.3, coupe=True):
    """Pièce entre deux murs, vue de devant : sol, deux murs porteurs, mur du fond"""
    s.add(bo(-mur, -.3, -.12, L + mur, larg + .2, 0), SOLFINI)
    s.add([bo(-mur, 0, 0, 0, larg, H), bo(L, 0, 0, L + mur, larg, H)], MUR)
    s.add(bo(-mur, larg, 0, L + mur, larg + .2, H + plan), (.96, .94, .90))


def profile(s):
    L, H = 5.0, 2.6
    travee(s, L, H, 3.6, .75)
    s.add(profil(-.15, L + .15, 1.1, H, .30, .30, .011, .019), ETUDE)
    for x in (-.3, L):
        s.add(moins(bo(x, 0, H, x + .3, 3.6, H + .3), bo(-1, .94, 0, L + 1, 1.26, 9)), MUR)
    n = 9
    for i in range(n):
        x = .25 + i * (L - .5) / (n - 1)
        s.add(bo(x - .04, .1 if i > 3 else .85, H + .30, x + .04, 3.6, H + .48), BOIS)
    s.add(bo(L * .52, .1, H + .48, L, 3.6, H + .51), POUTRE)
    s.homme(3.7, .5)
    return -64, 12


def solive(s):
    L, H = 5.0, 2.5
    travee(s, L, H, 4.2, .6)
    for y, c in ((.6, ETUDE), (3.1, POUTRE)):
        s.add(bo(-.12, y - .1, H, L + .12, y + .1, H + .22), c)
    s.add([bo(.03, .5 - .055, H + .03, L - .03, .5, H + .19), bo(.03, .7, H + .03, L - .03, .7 + .055, H + .19)], ACIER)
    n = 10
    for i in range(n):
        x = .2 + i * (L - .4) / (n - 1)
        s.add(bo(x - .035, .25, H + .22, x + .035, 4.2, H + .36), BOIS)
    s.add(bo(L * .5, .25, H + .36, L, 4.2, H + .39), (.84, .70, .48))
    s.homme(3.8, .2)
    return -62, 10


def plancherbois(s):
    Ls, Lp, H = 3.2, 4.5, 2.4
    s.add(bo(-Ls - .3, -.3, -.12, Ls + .3, Lp + .3, 0), SOLFINI)
    s.add([bo(-Ls - .3, 0, 0, -Ls, Lp, H + .32), bo(Ls, .9, 0, Ls + .3, Lp, H + .32)], MUR)
    s.add(bo(-Ls - .3, Lp, 0, Ls + .3, Lp + .3, H + .9), (.96, .94, .90))
    s.add(bo(-.35, -.3, 0, .35, 0, H), MUR)
    s.add(bo(-.11, -.2, H, .11, Lp + .1, H + .32), ETUDE)
    n = 10
    for i in range(n):
        y = .2 + i * .45
        s.add(bo(-Ls - .1, y - .0375, H + .32, 0, y + .0375, H + .52), ETUDE)
        s.add(bo(0, y - .0375, H + .32, Ls + .1, y + .0375, H + .52), ETUDE)
    s.add(bo(-Ls, 1.9, H + .52, Ls, Lp, H + .55), BOIS)
    s.homme(1.5, .9)
    s.homme(-1.3, 3.0, H + .55)
    return -66, 16


def longrine(s):
    H, L, n = 2.5, 4.4, 6
    s.add(bo(-.3, -.3, -.12, L + .3, n * .6 + .3, 0), SOLFINI)
    s.add([bo(-.2, 0, 0, 0, n * .6, H), bo(L, 0, 0, L + .2, n * .6, H)], MUR)
    for i in range(n + 1):
        y = i * .6
        s.add([bo(-.1, y - .06, H, L + .1, y + .06, H + .05), bo(-.1, y - .03, H + .05, L + .1, y + .03, H + .15)], (.72, .73, .73))
    s.add(bo(-.2, -.08, H + .15, L + .2, n * .6 + .08, H + .21), BETON)
    for x in (1.5, 2.6):
        s.add(profil(-.05, 3.65, x, H + .21, .16, .16, .008, .013, "y"), ETUDE)
    s.add([bo(x - .08, y - .08, H + .37, x + .08, y + .08, H + .62) for x in (1.5, 2.6) for y in (1.7, 2.7)], GRIS)
    s.add(bo(1.4, 1.55, H + .62, 2.7, 2.85, H + 1.4), ACIER)
    s.homme(3.7, 1.2, H + .21)
    return -56, 24


def descente(s):
    H, L, lp = 2.6, 4.2, 4.2
    s.add([bo(-.9, -.9, -1.0, 2 * L + .9, lp + .9, -.8)], TERRE)
    for i in range(3):
        for y in (0, lp):
            etu = i == 1 and y == 0
            s.add(bo(i * L - .5, y - .5, -.8, i * L + .5, y + .5, -.5), ETUDE if etu else BETON)
            s.add(bo(i * L - .14, y - .14, -.5, i * L + .14, y + .14, 3 * H + .3), ETUDE if etu else BETON)
    s.add(bo(-.3, -.3, -.12, 2 * L + .3, lp + .3, 0), SOLFINI)
    for k in (1, 2, 3):
        z = k * H
        s.add([bo(i * L - .12, -.14, z - .25, i * L + .12, lp + .14, z) for i in range(3)], BETON)
        s.add(bo(-.2, -.2, z, 2 * L + .2, lp + .2, z + .16), BETON)
        s.add(bo(L * .5, -.2, z + .16, L * 1.5, lp / 2, z + .175), (.98, .78, .55))
    for x in (3.0, 4.2, 5.4):
        s.fleche(x, .5, 3 * H + .2, .8, .05)
    s.homme(1.5, .6)
    s.homme(6.4, 1.0, H + .16)
    return -62, 14


def mur(s):
    H, lg = 2.7, 4.6
    s.add(bo(-.6, -.3, -.15, 3.4, lg + .3, 0), SOLFINI)
    s.pierres(Droit(0, 2 * H * .82, lambda z: (0, .34)), 0, lg, .24, ETUDE)
    s.add(bo(3.0, 1.2, 0, 3.3, lg, H), MUR)
    for i in range(10):
        y = .25 + i * .45
        s.add(bo(.2, y - .04, H, 3.1, y + .04, H + .2), BOIS)
    s.add(bo(.34, 1.6, H + .2, 3.3, lg, H + .23), POUTRE)
    s.homme(1.6, .6)
    return -40, 14


def linteau(s):
    a, b, h, e = 1.5, 5.0, 2.0, .22
    s.add(bo(-.6, -.9, -.15, b + .6, 1.4, 0), SOLFINI)
    s.add(bo(b / 2 - a / 2 - .2, 0, h, b / 2 + a / 2 + .2, e, h + .2), ETUDE)
    dz, z, i = .2, 0, 0
    while z < 3.4:
        trou = (b / 2 - a / 2, b / 2 + a / 2) if z < h - .01 else (b / 2 - a / 2 - .2, b / 2 + a / 2 + .2) if z < h + .19 else None
        x, j = 0, 0
        while x < b - 1e-6:
            f = min(b, x + (.25 if j == 0 and i % 2 else .5))
            for u, v in ([(x, f)] if not trou else [(x, min(f, trou[0])), (max(x, trou[1]), f)]):
                if v - u > .02:
                    s.add(bo(u, 0, z, v, e, z + dz), tuple(c * (.94 + .02 * ((i * 3 + j * 5) % 4)) for c in BRIQUE))
            x, j = f, j + 1
        z, i = z + dz, i + 1
    s.homme(b / 2 + .1, .75)
    return -66, 12


def feu(s):
    H, L, lg = 2.6, 4.6, 3.8
    travee(s, L, H, lg, .3)
    s.add(bo(-.3, 0, H, L + .3, lg, H + .16), ETUDE)
    s.add(bo(-.1, .9, H - .32, L + .1, 1.12, H), ETUDE)
    for k in range(11):                                        # langues de feu, plus hautes au milieu
        a, d = k * 2.4, .13 * (k % 5)
        x, y, h = 2.05 + d * math.cos(a), 1.95 + d * math.sin(a), 1.5 - 1.6 * d + .12 * (k % 3)
        pts, r0 = [], .15
        for q, l in ((0, .7), (.18, 1), (.4, .85), (.65, .45), (.85, .16)):
            pts.append(Circle(Point3d(x + .16 * q * math.sin(5 * q + a), y + .12 * q * math.cos(4 * q + a), h * q), r0 * l).ToNurbsCurve())
        b = Brep.CreateFromLoft(pts, Point3d.Unset, Point3d(x + .16 * math.sin(5 + a), y + .12 * math.cos(4 + a), h), Rhino.Geometry.LoftType.Normal, False)[0]
        s.add(b, ((.86, .20, .12), (.93, .36, .12), (.97, .72, .20))[k % 3])
    s.add([tube((1.5, 1.7, .06), (2.6, 2.2, .1), .06), tube((1.6, 2.2, .06), (2.5, 1.6, .16), .06)], POUTRE)
    return -64, 6


def continu(s):
    L, H = 3.6, 2.6
    s.add(bo(-.4, -.4, -.12, 3 * L + .4, 3.0, 0), SOLFINI)
    s.add([bo(-.3, 0, 0, 0, 2.8, H), bo(3 * L, 0, 0, 3 * L + .3, 2.8, H)], MUR)
    s.add(profil(-.15, 3 * L + .15, .7, H, .30, .30, .011, .019), ETUDE)
    for i in (1, 2):
        s.add([bo(i * L - .1, .6, 0, i * L + .1, .612, H - .02), bo(i * L - .1, .788, 0, i * L + .1, .8, H - .02), bo(i * L - .005, .612, 0, i * L + .005, .788, H - .02), bo(i * L - .16, .54, H - .02, i * L + .16, .86, H), bo(i * L - .16, .54, 0, i * L + .16, .86, .02)], ACIER)
    n = 18
    for i in range(n):
        x = .2 + i * (3 * L - .4) / (n - 1)
        s.add(bo(x - .04, .2, H + .30, x + .04, 2.8, H + .48), BOIS)
    s.add(bo(L * 1.5, .2, H + .48, 3 * L, 2.8, H + .51), POUTRE)
    s.homme(5.6, .2)
    return -66, 12


def assemblage(s):
    # Les deux attaches que la page calcule : bout de poutre sur un plat soudé au poteau, tirant boulonné sur un gousset
    VIS, SOUD = (.35, .38, .42), (.80, .25, .10)
    s.add([bo(-.15, -.15, 0, -.1355, .15, 1.6), bo(.1355, -.15, 0, .15, .15, 1.6), bo(-.1355, -.0045, 0, .1355, .0045, 1.6)], ACIER)
    s.add(profil(.16, 1.25, 0, .95, .30, .15, .0071, .0107), ACIER)
    s.add([bo(.15, -.0136, .985, .25, -.0036, 1.215)], ETUDE)
    for z in (1.03, 1.10, 1.17):
        s.add(tube((.21, -.024, z), (.21, .022, z), .008), VIS)
        s.add(tube((.21, -.024, z), (.21, -.0136, z), .013), VIS)
    cordon = lambda x, y, z0, z1, sy: prisme([(x, y, z0), (x + .010, y, z0), (x, y + sy * .010, z0)], (0, 0, z1 - z0))
    s.add([cordon(.15, -.0136, .985, 1.215, -1), cordon(.15, -.0036, .985, 1.215, 1)], SOUD)
    s.add([prisme([(x, -.005, z) for x, z in ((.15, .95), (.55, .95), (.514, .714), (.386, .586), (.15, .60))], (0, .01, 0))], ACIER)
    s.add([cordon(.15, -.005, .60, .95, -1)], SOUD)
    s.add([prisme([(.15, -.005, .95), (.55, -.005, .95), (.55, -.005, .94), (.15, -.005, .94)], (0, -.006, 0))], SOUD)
    c = math.sqrt(.5)
    P = lambda u, w: (.287 + c * (u + w), .813 - c * (u - w))
    s.add([prisme([(x, -.015, z) for x, z in (P(0, -.05), P(1.0, -.05), P(1.0, .05), P(0, .05))], (0, .01, 0))], ETUDE)
    for u in (.045, .115, .185):
        x, z = P(u, 0)
        s.add(tube((x, -.025, z), (x, .018, z), .008), VIS)
        s.add(tube((x, -.025, z), (x, -.015, z), .013), VIS)
    return -58, 14


def arc(s):
    L, f, e, b, Hc, B = 3.0, .9, .33, 1.6, 1.9, .9
    R = (L * L / 4 + f * f) / 2 / f
    zc, ph = Hc + f - R, math.asin(L / 2 / R)
    n = 17
    P = lambda r, t: (r * math.sin(t), zc + r * math.cos(t))
    for i in range(n):
        t0, t1 = -ph + 2 * ph * i / n, -ph + 2 * ph * (i + 1) / n
        q = [P(R, t0), P(R, t1), P(R + e, t1), P(R + e, t0)]
        s.add(prisme([(x, 0, z) for x, z in q], (0, b, 0)), tuple(c * (.94 + .03 * (i % 3)) for c in ETUDE))
    top = Hc + f + e + .25
    s.pierres(Droit(0, Hc, lambda z: (-L / 2 - B, -L / 2)), 0, b, .27)
    s.pierres(Droit(0, Hc, lambda z: (L / 2, L / 2 + B)), 0, b, .27)
    for sg in (-1, 1):
        t = [P(R + e, sg * ph * k / 10) for k in range(0, 11)]
        x1, z1 = P(R, sg * ph)
        c = t + [(x1, z1), (sg * (L / 2 + B), Hc), (sg * (L / 2 + B), top), (0, top)]
        s.add(prisme([(x, .02, z) for x, z in c], (0, b - .02, 0)), GRAVE)
    s.add(bo(-L / 2 - B, 0, top, L / 2 + B, b, top + .08), SOLFINI)
    s.add(bo(-L / 2 - B - .4, -.8, -.15, L / 2 + B + .4, b + .4, 0), SOLFINI)
    s.homme(.5, .7)
    return -68, 10


def soutenement(s):
    H, y0, y1 = 2.4, 0, 2.6
    # mur poids en pierre, coupé devant
    s.pierres(Droit(-.4, H - .4, lambda z: (.9 * (z + .4) / H, 1.5)), y0, y1, .28, ETUDE)
    s.add(bo(1.5, y0, -.4, 3.4, y1, H - .4), TERRE)
    s.add(prisme([(-1.6, y0, -.4), (0, y0, -.4), (.15, y0, 0), (-1.6, y0, 0)], (0, y1, 0)), TERRE)
    s.add(bo(-1.6, y0, -.75, 3.4, y1, -.4), TERRE)
    s.homme(2.6, 1.6, H - .4)
    s.homme(-.9, 1.2)
    # mur en béton armé, avec patin et talon
    d = 5.6
    s.add(prisme([(d, y0, -.4), (d + 1.85, y0, -.4), (d + 1.85, y0, -.1), (d + .65, y0, -.1), (d + .65, y0, H - .4), (d + .4, y0, H - .4), (d + .4, y0, -.1), (d, y0, -.1)], (0, y1, 0)), ETUDE)
    s.add(prisme([(d + .65, y0, -.1), (d + 1.85, y0, -.1), (d + 1.85, y0, -.4), (d + 3.3, y0, -.4), (d + 3.3, y0, H - .4), (d + .65, y0, H - .4)], (0, y1, 0)), TERRE)
    s.add(bo(d - 1.6, y0, -.75, d + 3.3, y1, -.4), TERRE)
    s.add(prisme([(d - 1.6, y0, -.4), (d, y0, -.4), (d, y0, -.1), (d + .4, y0, -.1), (d + .4, y0, 0), (d - 1.6, y0, 0)], (0, y1, 0)), TERRE)
    s.homme(d + 2.3, 1.6, H - .4)
    return -68, 16


PAGES = dict(dallage=dallage, plancher=plancher, poutrelles=poutrelles, poutre=poutre, poteau=poteau, semelle=semelle, filante=filante, portance=portance, profile=profile, longrine=longrine, solive=solive, descente=descente,
             mur=mur, linteau=linteau, plancherbois=plancherbois, feu=feu, assemblage=assemblage, arc=arc, soutenement=soutenement, **{"continue": continu})


def vue(doc, v, nom, az, ht, taille=(1600, 1000)):
    Rhino.RhinoApp.RunScript("_-SetDisplayMode _Viewport=_Active _Mode=_Concept", False)
    Rhino.RhinoApp.Wait()
    p = v.ActiveViewport
    if p.DisplayMode.EnglishName != "Concept":
        raise ValueError("mode d'affichage « Concept » introuvable")
    p.ChangeToPerspectiveProjection(True, 50)
    bb = Rhino.Geometry.BoundingBox.Empty
    for i in OBJETS:
        bb.Union(doc.Objects.FindId(i).Geometry.GetBoundingBox(True))
    a, h, d = math.radians(az), math.radians(ht), bb.Diagonal.Length * 1.9
    c = bb.Center
    p.SetCameraLocations(c, Point3d(c.X + d * math.cos(h) * math.cos(a), c.Y + d * math.cos(h) * math.sin(a), c.Z + d * math.sin(h)))
    p.CameraUp = Vector3d.ZAxis
    p.CameraAngle = math.radians(17)
    k = Rhino.Display.ViewCapture()
    k.Width, k.Height, k.ScaleScreenItems, k.DrawAxes, k.DrawGrid, k.DrawGridAxes, k.TransparentBackground = *taille, False, False, False, False, True
    v.Redraw()
    k.CaptureToBitmap(v).Save(f"{SORTIE}/{nom}.png", SD.Imaging.ImageFormat.Png)


def go():
    os.makedirs(SORTIE, exist_ok=True)
    doc, dit = Rhino.RhinoDoc.ActiveDoc, []
    try:
        doc.AdjustModelUnitSystem(Rhino.UnitSystem.Meters, False)
        doc.ModelAbsoluteTolerance = TOL
        v = doc.Views.Find("Perspective", False)
        doc.Views.ActiveView = v
        v.Maximized = True
        noms = os.environ.get("VUES", "").split() or list(PAGES)
        for nom in (noms * 3)[:3] + noms:                      # trois vues à blanc : le mode « Concept » ne s'établit qu'après deux captures
            s = Scene(doc)
            try:
                vue(doc, v, nom, *PAGES[nom](s))
            except Exception:
                dit.append(f"{nom} : " + traceback.format_exc().strip().splitlines()[-1] + " " + traceback.format_exc().strip().splitlines()[-3])
            for i in OBJETS:
                doc.Objects.Delete(i, True)
            OBJETS.clear()
        msg = "ERREUR\n" + "\n".join(dit) if dit else f"OK Rhino {Rhino.RhinoApp.Version}"
    except Exception:
        msg = "ERREUR\n" + traceback.format_exc()
    open(SORTIE + "/journal.txt", "w", encoding="utf-8").write(msg + "\n")
    doc.Modified = False
    Rhino.RhinoApp.Exit(False)


go()
