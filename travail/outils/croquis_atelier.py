"""croquis_atelier.py — plans de l'atelier de la Combe : plan masse, rez-de-chaussée, étage, et plans d'investigation dont
chaque repère vient du classeur des relevés (releves.py). Mêmes conventions que croquis.py.

    python travail/outils/croquis_atelier.py
"""
from __future__ import annotations

import csv
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ezdxf.enums import TextEntityAlignment as TA  # noqa: E402
import atelier as AT  # noqa: E402
from croquis import BLEU, GRIS, ROUGE, nb  # noqa: E402
from croquis_investigations import ORANGE, VERT, Plan  # noqa: E402

A, B, C, EQ, PA = AT.A, AT.B, AT.C, AT.EQUIP, AT.PARCELLE
t = A["t"]
CSV = AT.RACINE / "guide_calcul_plancher" / "donnees" / "releves" / "implantation.csv"
# étiquettes déplacées (mm papier) quand la position par défaut, à droite du repère, tombe sur un trait
DECAL = {"A-J1": (2.6, 2.4), "A-J2": (2.6, -2.2), "A-J3": (-3.5, 3.4), "B-D2": (2.4, -1.4), "B-D3": (2.2, -2.0), "B-D4": (2.4, -1.6), "B-N2": (2.4, 0), "C-C3": (-7.5, 0), "B-S5": (1.4, 1.0), "B-R2": (1.4, -14), "C-D3": (1.4, 2.6),
         "C-D2": (2.0, 2.2), "C-N1": (2.0, 2.2), "C-N2": (2.0, 2.2), "C-N3": (2.0, 2.2)}


class PlanAtelier(Plan):
    def __init__(self, nom, echelle):
        super().__init__(nom, echelle)
        self.doc.layers.add("MUR", color=7, lineweight=50)
        for n, coul in (("ZONE_R", VERT), ("ZONE_S", BLEU)):
            self.doc.layers.add(n, color=coul, lineweight=18, linetype="DASHED")

    def mur(self, x0, y0, x1, y1, trous=()):
        """Mur plein (gris foncé) de (x0, y0) à (x1, y1) ; trous : intervalles le long de sa grande dimension."""
        horiz = x1 - x0 > y1 - y0
        a, fin = (x0, x1) if horiz else (y0, y1)
        for d, f in [*sorted(trous), (fin, fin)]:
            if d > a:
                pts = [(a, y0), (d, y0), (d, y1), (a, y1)] if horiz else [(x0, a), (x1, a), (x1, d), (x0, d)]
                self.hachure(pts, solide=GRIS)
                self.polyligne(pts, "FIN", ferme=True)
            a = f

    def baie(self, x0, y0, x1, y1):
        self.rect(x0, y0, x1 - x0, y1 - y0, "FIN")
        if x1 - x0 > y1 - y0:
            self.ligne((x0, (y0 + y1) / 2), (x1, (y0 + y1) / 2), "FIN")
        else:
            self.ligne(((x0 + x1) / 2, y0), ((x0 + x1) / 2, y1), "FIN")

    def porte(self, x, y, l, a0):
        """Vantail de largeur l pivotant en (x, y), ouvert à 90° ; a0 : angle de départ de l'arc."""
        import math
        self.arc((x, y), l, a0, a0 + 90, "FIN")
        for a in (a0, a0 + 90):
            self.ligne((x, y), (x + l * math.cos(math.radians(a)), y + l * math.sin(math.radians(a))), "FIN")

    def marches(self, x, y, l, n, giron, fleche):
        """n girons vers l'est depuis x ; fleche : +1 si l'on monte vers l'est, −1 vers l'ouest."""
        for k in range(n + 1):
            self.ligne((x + k * giron, y), (x + k * giron, y + l), "FIN")
        self.rect(x, y, n * giron, l, "FIN")
        a, b = (x + 0.1, x + n * giron - 0.1)[::fleche], y + l / 2
        self.ligne((a[0], b), (a[1], b), "FIN")
        for s in (-1, 1):
            self.ligne((a[1], b), (a[1] - fleche * self.mm(1.8), b + s * self.mm(0.8)), "FIN")

    def nord(self, x, y):
        r = self.mm(5)
        self.cercle((x, y), r, "FIN")
        self.hachure([(x - r * .35, y - r * .7), (x, y + r), (x, y - r * .4)], solide=7)
        self.polyligne([(x + r * .35, y - r * .7), (x, y + r), (x, y - r * .4)], "FIN", ferme=True)
        self.texte("N", (x, y + r), align=TA.BOTTOM_CENTER, decal=(0, 1))

    def titre(self, texte, x, y, sous=None):
        self.texte(texte, (x, y), align=TA.MIDDLE_CENTER)
        if sous:
            self.texte(sous, (x, y), align=TA.MIDDLE_CENTER, couleur=GRIS, decal=(0, -4))

    # --- repères venant du classeur
    def zone(self, code, x, y, lx, ly, radar, joue=False):
        """Zone de scanner ou de radar : emprise tiretée, une flèche dans chaque sens de balayage, sur toute l'emprise."""
        calque, coul = ("RADAR", VERT) if radar else ("SCANNER", BLEU)
        self.rect(x - lx / 2, y - ly / 2, lx, ly, "ZONE_R" if radar else "ZONE_S")
        # les flèches passent au tiers de la zone, pour laisser voir son centre ; une joue de poutre se balaie dans sa longueur
        if not joue:
            self._fleche((x - lx / 2, y - ly / 6), (x + lx / 2, y - ly / 6), calque)
        xx = x - lx / 6 if lx >= self.mm(6) else x
        self._fleche((xx, y - ly / 2), (xx, y + ly / 2), calque)
        dx, dy = DECAL.get(code, (1.4, -1.6))
        self.texte(code[2:], (x + lx / 2, y + ly / 2), align=TA.MIDDLE_LEFT, couleur=coul, decal=(dx, dy))

    def legende(self, x, y, lignes, col=2, largeur=78.0):
        """Légende de Plan, avec le symbole des zones balayées : emprise tiretée et ses deux flèches."""
        n = -(-len(lignes) // col)
        for i, (s, _) in enumerate(lignes):
            xi, yi = x + self.mm(largeur * (i // n)), y - self.mm(5.0 * (i % n))
            if s in ("zone_s", "zone_r"):
                calque, a, b = ("RADAR" if s == "zone_r" else "SCANNER"), self.mm(6), self.mm(3.8)
                self.rect(xi, yi - b / 2, a, b, "FIN")
                self._fleche((xi, yi - b / 5), (xi + a, yi - b / 5), calque)
                self._fleche((xi + a / 3, yi - b / 2), (xi + a / 3, yi + b / 2), calque)
            elif s == "gris":
                self.losange(xi + self.mm(3), yi, couleur=GRIS)
        super().legende(x, y, [(None if s in ("zone_s", "zone_r", "gris") else s, tx) for s, tx in lignes], col, largeur)

    def _fleche(self, a, b, calque):
        import math
        self.ligne(a, b, calque)
        an, L = math.atan2(b[1] - a[1], b[0] - a[0]), self.mm(1.8)
        for s in (0.4, -0.4):
            self.ligne(b, (b[0] - L * math.cos(an + s), b[1] - L * math.sin(an + s)), calque)

    def reperes(self, zone):
        L = [l for l in csv.DictReader(CSV.open(encoding="utf-8")) if l["zone"] == zone]
        for l in sorted(L, key=lambda l: l["type"] not in "RS"):
            code, ty, x, y = l["code"], l["type"], float(l["x"]), float(l["y"])
            court = code[2:]
            if ty in "RS":
                self.zone(code, x, y, float(l["lx"]), float(l["ly"]), ty == "R", l["face"] == "joue")
                continue
            dx, dy = DECAL.get(code, (3.0 if ty == "F" else 2.2, 0))
            if ty == "F":
                self.panda(x, y, court, dx, dy)
            elif ty == "C":
                self.carotte(x, y, court, dx, dy)
            elif ty in "DP":
                self.decouverte(x, y, court, dx, dy)
            else:
                self.losange(x, y, court, dx, dy, couleur=GRIS if ty == "N" else ORANGE)


LEG = {"F": ("panda", "F : carotte Ø 80, puis pénétromètre"), "C": ("carotte", "C : carotte Ø 80 (résistance)"), "J": ("losange", "J : carotte à cheval sur un joint"),
       "S": ("zone_s", "S : zone de scanner, balayée en X et en Y"), "R": ("zone_r", "R : zone de radar, balayée en X et en Y"), "D": ("decouverte", "D : découverte"),
       "P": ("decouverte", "P : pressiomètre, dehors"), "E": ("losange", "E : perçage de la table"), "N": ("gris", "N : flèche en place")}


def masse():
    c = PlanAtelier("p_masse", 300)
    X0, X1, Y0, Y1, r = PA["x0"], PA["x1"], PA["y0"], PA["y1"], PA["route"]
    c.rect(X0, Y0, X1 - X0, Y1 - Y0, "AXES")
    c.ligne((X0 - 2, Y0 - .6), (PA["portail"][0], Y0 - .6), "FIN")
    c.ligne((PA["portail"][1], Y0 - .6), (X1 + 2, Y0 - .6), "FIN")
    c.ligne((X0 - 2, Y0 - r), (X1 + 2, Y0 - r), "FIN")
    c.titre("voie publique", (X0 + X1) / 2 + 12, Y0 - r / 2 - .3)
    xa, yb = A["X"] + t, A["Y"] + t
    # emprises : toitures vues de dessus
    hall = [(-t, -t), (xa, -t), (xa, yb), (-t, yb)]
    b = [(B["x0"] - t, yb), (B["x1"] + t, yb), (B["x1"] + t, B["yn"] + t), (B["x0"] - t, B["yn"] + t)]
    bur = [(xa, -t), (C["x1"] + t / 2, -t), (C["x1"] + t / 2, yb), (xa, yb)]
    for pts, ang in ((hall, 0), (b, 45), (bur, 90)):
        c.hachure(pts, "ANSI31", 1.6, angle=ang)
        c.polyligne(pts, "CONTOUR", ferme=True)
    c.ligne((-t, A["Y"] / 2), (xa, A["Y"] / 2), "FIN")
    fond = lambda x, y, l, h: c.hachure([(x - l, y - h), (x + l, y - h), (x + l, y + h), (x - l, y + h)], solide=255)
    for x, y, l, n, s in ((10, 2.4, 5.0, "A : hall sur dallage", None), (8, 13.8, 5.4, "B : mezzanine", None), (22.7, 5, 1.6, "C", None)):
        fond(x, y, l, .8)
        c.titre(n, x, y, s)
    c.repere("C : bureaux", (24.4, 9.0), (4, 12))
    c.repere("faîtage", (18, A["Y"] / 2), (4, 24))
    c.titre("cour", 3, -7.5)
    p = A["portail"]
    c._fleche(((PA["portail"][0] + PA["portail"][1]) / 2, Y0 - 1.5), (p["x"] + p["l"] / 2, -.8), "DECOUVERTE")
    c.texte("livraisons", (8.6, -5.5), couleur=ROUGE, decal=(2, 0))
    for k in range(6):                              # stationnement
        c.rect(17 + k * 2.5, Y0 + .3, 2.5, 5.0, "FIN")
    c.titre("stationnement", 24.5, Y0 + 6.3)
    c.nord(X1 - 3.5, Y1 - 4.5)
    c.cote((-t, B["yn"] + t), (xa, B["yn"] + t), 7)
    c.cote((xa, B["yn"] + t), (C["x1"] + t / 2, B["yn"] + t), 7)
    c.cote((-t, -t), (-t, yb), -8, angle=90)
    c.cote((-t, yb), (-t, B["yn"] + t), -8, angle=90)
    c.cote((X0, Y0), (-t, Y0), 12)
    c.cote((X1, Y0), (X1, -t), -8, angle=90)
    c.coin_echelle = (X0, Y0 - r - 1.5)
    c.enregistrer()


def _murs(c, etage):
    X, Y, xz = A["X"], A["Y"], C["x1"] + t / 2
    p, q, ps, z = A["portail"], A["porte"], A["passage"], ("z", 0.9 if not etage else 3.9)[1]
    if not etage:
        c.mur(-t, -t, X + t, 0, [(p["x"], p["x"] + p["l"]), (q["x"], q["x"] + q["l"])])
        c.porte(q["x"], 0, q["l"], 0)
        for x in (p["x"], p["x"] + p["l"]):
            c.ligne((x, -t), (x, 0), "FIN")
        c.ligne((p["x"], -t / 2), (p["x"] + p["l"], -t / 2), "JOINT_SCIE")
    else:
        c.mur(-t, -t, X + t, 0, [(b["x"], b["x"] + b["l"]) for b in A["baies"]])
        for b in A["baies"]:
            c.baie(b["x"], -t, b["x"] + b["l"], 0)
    c.mur(-t, 0, 0, Y)
    c.mur(-t, Y, B["x0"], Y + t)
    c.mur(B["x1"], Y, X + t, Y + t)
    c.mur(X, 0, X + t, Y, [] if etage else [(ps["y"], ps["y"] + ps["l"])])
    if not etage:
        c.porte(X + t, ps["y"], ps["l"], 0)
    c.mur(B["x0"] - t, Y + t, B["x0"], B["yn"] + t)
    c.mur(B["x1"], Y + t, B["x1"] + t, B["yn"] + t)
    f = [(x + .8, x + 2.2) for x in B["axes"][:-1]] if etage else []
    c.mur(B["x0"], B["yn"], B["x1"], B["yn"] + t, f)
    for a, b in f:
        c.baie(a, B["yn"], b, B["yn"] + t)
    ff = [(b["y"], b["y"] + b["l"]) for b in C["baies"] if b["z"] == z]
    po = C["porte"]
    c.mur(xz - t, -t, xz, Y + t, ff + ([] if etage else [(po["y"], po["y"] + po["l"])]))
    for a, b in ff:
        c.baie(xz - t, a, xz, b)
    if not etage:
        c.porte(xz - t, po["y"], po["l"], 90)
    c.mur(X + t, -t, xz - t, 0, [(X + t + 1.6, X + t + 3.2)])
    c.baie(X + t + 1.6, -t, X + t + 3.2, 0)
    c.mur(X + t, Y, xz - t, Y + t)


def _joints(c):
    for a, b in A["scies"]:
        c.ligne(a, b, "JOINT_SCIE")
    for a, b in A["arrets"]:
        c.ligne(a, b, "ARRET_COULAGE")


def _poteaux(c):
    d = B["pot"] / 2
    for x in B["axes"]:
        for y in (B["y0"], B["y1"]):
            c.hachure([(x - d, y - d), (x + d, y - d), (x + d, y + d), (x - d, y + d)], solide=7)


def _escalier_b(c):
    e = B["escalier"]
    c.marches(e["x_haut"], e["y"], e["l"], e["n"] - 1, e["giron"], -1)
    c.rect(e["x_palier"], e["y"], e["x_haut"] - e["x_palier"], B["y0"] - .15 - e["y"], "FIN")


def sol():
    c = PlanAtelier("p_sol", 150)
    _murs(c, False)
    _joints(c)
    _poteaux(c)
    _escalier_b(c)
    e = C["escalier"]
    c.marches(e["x_bas"] - (e["n"] - 1) * e["giron"], e["y"], e["l"], e["n"] - 1, e["giron"], -1)
    c.presse(EQ["presse"]["x"], EQ["presse"]["y"], "x", "presse", dy=0)
    q = EQ["ilot"]
    c.rect(q["x"], q["y"], q["lx"], q["ly"], "DECOUVERTE")
    c.texte("îlot", (q["x"] + q["lx"] / 2, q["y"] + q["ly"] / 2), align=TA.MIDDLE_CENTER, couleur=ROUGE)
    c.titre("A : hall", 7.5, 7.6, "± 0,00")
    c.titre("sous la mezzanine", 8, 14, "± 0,00")
    c.titre("C : bureaux", 22.6, 4.6, "± 0,00")
    c.repere("arrêt de coulage", (10, 3.9), (8, -5))
    c.repere("joint scié", (5, 4.6), (6, -3))
    c.cote((0, 0), (A["X"], 0), -11)
    c.cote((C["x0"], 0), (C["x1"], 0), -11)
    c.cote((0, 0), (0, A["Y"]), -9, angle=90)
    for a, b in zip(B["axes"], B["axes"][1:]):
        c.cote((a, B["yn"] + t), (b, B["yn"] + t), 7)
    c.cote((B["x0"] - t, B["y0"]), (B["x0"] - t, B["y1"]), -8, angle=90)
    c.nord(19.5, 15.5)
    c.coin_echelle = (0, -3.0)
    c.enregistrer()


def etage():
    c = PlanAtelier("p_etage", 150)
    _murs(c, True)
    x0, x1, y0, yn, bw = B["x0"], B["x1"], B["y0"], B["yn"], B["bw"]
    c.ligne((x0, y0 - .15), (x1, y0 - .15))
    c.ligne((x0, y0 - .02), (B["escalier"]["x_palier"], y0 - .02), "FIN")
    for x in B["axes"]:
        for s in (-1, 1):
            if x0 < x + s * bw / 2 < x1:
                c.ligne((x + s * bw / 2, y0), (x + s * bw / 2, B["y1"]), "JOINT_SCIE")
    _poteaux(c)
    _escalier_b(c)
    for y in C["nerv"]:
        for s in (-.06, .06):
            c.ligne((A["X"] + t, y + s), (C["x1"] - t / 2, y + s), "JOINT_SCIE")
    c.ligne((A["X"] + t, C["y_dalle"]), (C["x1"] - t / 2, C["y_dalle"]))
    e = C["escalier"]
    c.marches(e["x_bas"] - (e["n"] - 1) * e["giron"], e["y"], e["l"], e["n"] - 1, e["giron"], -1)
    c.titre("vide sur hall", 7, 5)
    fond = lambda x, y, l, h: c.hachure([(x - l, y - h), (x + l, y - h), (x + l, y + h), (x - l, y + h)], solide=255)
    fond(6.5, 13.7, 1.3, .9)
    c.titre("B", 6.5, 14.0, f"+ {nb(B['z'])}")
    fond(22.6, 4.2, 1.2, .9)
    c.titre("C", 22.6, 4.5, f"+ {nb(C['z'])}")
    c.repere("poutre 25 × 55, sous la dalle", (11, 14.6), (28, 8))
    c.repere("garde-corps", (3.4, y0 - .02), (4, -10))
    c.repere("poutrelles tous les 59,5 cm", (22, C["nerv"][11]), (-14, -6))
    for a, b in zip(B["axes"], B["axes"][1:]):
        c.cote((a, yn + t), (b, yn + t), 7)
    c.cote((x0 - t, y0), (x0 - t, B["y1"]), -8, angle=90)
    c.cote((C["x0"], -t), (C["x1"], -t), -8)
    c.nord(23.5, 13.2)
    c.coin_echelle = (0, -2.2)
    c.enregistrer()


def inv_a():
    c = PlanAtelier("v_dallage", 125)
    p, q = A["portail"], A["porte"]
    X, Y = A["X"], A["Y"]
    c.mur(-t, -t, X + t, 0, [(p["x"], p["x"] + p["l"]), (q["x"], q["x"] + q["l"])])
    c.mur(-t, 0, 0, Y + t)
    c.mur(X, 0, X + t, Y + t)
    c.mur(0, Y, B["x0"], Y + t)
    c.mur(B["x1"], Y, X, Y + t)
    _joints(c)
    c.reperes("A")
    c.cote((0, 0), (X, 0), -9)
    c.cote((0, 0), (0, Y), -9, angle=90)
    c.legende(0, -2.7, [LEG[k] for k in "FCJPRS"] + [("joint", "joint scié"), ("arret", "arrêt de coulage")], largeur=78)
    c.nord(X + 1.3, Y - 0.9)
    c.coin_echelle = (0, -5.6)
    c.enregistrer()


def inv_b():
    c = PlanAtelier("v_mezzanine", 80)
    x0, x1, y0, yn, bw = B["x0"], B["x1"], B["y0"], B["yn"], B["bw"]
    c.mur(x0 - t, y0, x0, yn + t)
    c.mur(x1, y0, x1 + t, yn + t)
    c.mur(x0, yn, x1, yn + t)
    c.ligne((x0, y0 - .15), (x1, y0 - .15))
    for x in B["axes"]:
        for s in (-1, 1):
            if x0 < x + s * bw / 2 < x1:
                c.ligne((x + s * bw / 2, y0), (x + s * bw / 2, B["y1"]), "JOINT_SCIE")
    _poteaux(c)
    c.reperes("B")
    for a, b in zip(B["axes"], B["axes"][1:]):
        c.cote((a, y0 - .15), (b, y0 - .15), -8)
    c.cote((x0 - t, y0), (x0 - t, B["y1"]), -8, angle=90)
    c.legende(x0, y0 - 1.6, [LEG[k] for k in "SRDCN"], largeur=78)
    c.nord(x1 + 1.0, yn - 0.6)
    c.coin_echelle = (x0, y0 - 3.1)
    c.enregistrer()


def inv_c():
    c = PlanAtelier("v_bureaux", 75)
    xa, xz, Yd = A["X"] + t, C["x1"] - t / 2, C["y_dalle"]
    c.rect(xa - t, 0, t, Yd, "CONTOUR")
    c.rect(xz, 0, t, Yd, "CONTOUR")
    c.ligne((xa, 0), (xz, 0))
    c.ligne((xa, Yd), (xz, Yd))
    for y in C["nerv"]:
        for s in (-.06, .06):
            c.ligne((xa, y + s), (xz, y + s), "JOINT_SCIE")
    c.reperes("C")
    c.cote((C["x0"], 0), (C["x1"], 0), -8)
    c.cote((xa - t, C["nerv"][11]), (xa - t, C["nerv"][12]), -8, unite="CM", angle=90)
    c.legende(xz + 1.4, 7.6, [LEG[k] for k in "DSRECN"], col=1)
    c.nord(xz + 1.8, 1.0)
    c.coin_echelle = (xa - t, -1.1)
    c.enregistrer()


if __name__ == "__main__":
    for f in (masse, sol, etage, inv_a, inv_b, inv_c):
        f()
