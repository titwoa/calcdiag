"""croquis_investigations.py — croquis de la partie « Les investigations », plans d'investigation par type de plancher,
emplacements idéaux des machines et renfort par HE 300 B de mur à mur. Mêmes conventions que croquis.py (ISOCPEUR 2,5 mm,
cotes à barres obliques, lignes de rappel décalées de 5 mm). Données : fil_rouge.json et investigations.json.

    python travail/outils/croquis_investigations.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ezdxf.enums import TextEntityAlignment as TA  # noqa: E402
import croquis as K  # noqa: E402
from croquis import BLEU, DONNEES, GRIS, ROUGE, Croquis, entrevous, nb, poutrelle  # noqa: E402

INV = json.loads((K.RACINE / "guide_calcul_plancher" / "donnees" / "investigations.json").read_text(encoding="utf-8"))
M = DONNEES["machine"]
ORANGE = 30
VERT = 94        # vert foncé, lisible sur papier


class Plan(Croquis):
    """Croquis avec les symboles d'investigation (tailles en mm papier pour les repères, en m pour les emprises)."""

    def __init__(self, nom, echelle):
        super().__init__(nom, echelle)
        self.doc.header["$LTSCALE"] = 5.0
        self.doc.layers.add("RADAR", color=VERT, lineweight=35)
        self.doc.layers.add("SCANNER", color=BLEU, lineweight=35)
        self.doc.layers.add("DECOUVERTE", color=ROUGE, lineweight=35)
        self.doc.layers.add("CAROTTE", color=7, lineweight=40)

    def mm(self, v):
        return v * self.e / 1000

    def etq(self, t, x, y, couleur, dx=2.2, dy=0.0, al=TA.MIDDLE_LEFT):
        self.texte(t, (x, y), align=al, couleur=couleur, decal=(dx, dy))

    def scanner(self, x, y, nom=None, c=0.6, dx=None, dy=0.0):
        self.rect(x - c / 2, y - c / 2, c, c, "SCANNER")
        self.ligne((x - c / 2, y - c / 2), (x + c / 2, y + c / 2), "SCANNER")
        if nom:
            self.etq(nom, x + c / 2, y, BLEU, 1.0 if dx is None else dx, dy)

    def radar(self, a, b, nom=None, dx=1.0, dy=1.8):
        self.ligne(a, b, "RADAR")
        t = math.atan2(b[1] - a[1], b[0] - a[0])
        L = self.mm(2.2)
        for s in (0.4, -0.4):
            self.ligne(b, (b[0] - L * math.cos(t + s), b[1] - L * math.sin(t + s)), "RADAR")
        if nom:
            self.etq(nom, a[0], a[1], VERT, dx, dy)

    def decouverte(self, x, y, nom=None, dx=2.2, dy=0.0):
        r = self.mm(1.2)
        pts = [(x - r, y - r), (x + r, y - r), (x + r, y + r), (x - r, y + r)]
        self.hachure(pts, solide=ROUGE)
        if nom:
            self.etq(nom, x, y, ROUGE, dx, dy)

    def carotte(self, x, y, nom=None, dx=2.0, dy=0.0, couleur=None):
        r = self.mm(1.3)
        self.cercle((x, y), r, "CAROTTE")
        self.ligne((x - 1.5 * r, y), (x + 1.5 * r, y), "FIN")
        self.ligne((x, y - 1.5 * r), (x, y + 1.5 * r), "FIN")
        if nom:
            self.etq(nom, x, y, couleur, dx, dy)

    def losange(self, x, y, nom=None, dx=2.2, dy=0.0, couleur=ORANGE):
        r = self.mm(1.7)
        self.hachure([(x - r, y), (x, y - r), (x + r, y), (x, y + r)], solide=couleur)
        if nom:
            self.etq(nom, x, y, couleur, dx, dy)

    def panda(self, x, y, nom, dx=3.0, dy=0.0):
        r = self.mm(2.4)
        self.polyligne([(x - r, y + r * 0.6), (x + r, y + r * 0.6), (x, y - r)], "CAROTTE", ferme=True)
        self.carotte(x, y)
        self.etq(nom, x, y, None, dx, dy)

    def legende(self, x, y, lignes, col=2, largeur=70.0):
        """lignes : [(symbole, texte)] ; x, y : coin haut gauche (m) ; colonnes de `largeur` mm."""
        n = math.ceil(len(lignes) / col)
        for i, (s, t) in enumerate(lignes):
            xi, yi = x + self.mm(largeur * (i // n)), y - self.mm(5.0 * (i % n))
            xc = xi + self.mm(3)
            if s == "scanner":
                self.scanner(xc, yi, c=self.mm(3.4))
            elif s == "radar":
                self.radar((xi, yi), (xi + self.mm(6), yi))
            elif s == "zone":
                r = self.mm(1.6)
                K._remplir(self, [[(xc - r, yi - r), (xc + r, yi - r), (xc + r, yi + r), (xc - r, yi + r)]])
            elif s == "joint":
                self.ligne((xi, yi), (xi + self.mm(6), yi), "JOINT_SCIE")
            elif s == "arret":
                self.ligne((xi, yi), (xi + self.mm(6), yi), "ARRET_COULAGE")
            elif s == "panda":
                self.panda(xc, yi, "")
            elif s:
                getattr(self, s)(xc, yi)
            self.texte(t, (xi, yi), align=TA.MIDDLE_LEFT, decal=(8, 0))

    def presse(self, x, y, sens="x", nom=None, couleur=ROUGE, dy=0.0):
        """Presse centrée en (x, y), grand côté (1,60 m) selon sens."""
        a, b = (M["entraxe_long"], M["entraxe_court"]) if sens == "x" else (M["entraxe_court"], M["entraxe_long"])
        calque = {ROUGE: "DECOUVERTE", VERT: "RADAR", ORANGE: "HACHURES"}[couleur]
        for k, (sx, sy) in enumerate([(-1, -1), (1, -1), (1, 1), (-1, 1)]):
            px, py, p = x + sx * a / 2, y + sy * b / 2, M["platine"] / 2
            pts = [(px - p, py - p), (px + p, py - p), (px + p, py + p), (px - p, py + p)]
            self.hachure(pts, solide=couleur)
        m = 0.25
        self.rect(x - a / 2 - m, y - b / 2 - m, a + 2 * m, b + 2 * m, calque)
        if nom:
            self.texte(nom, (x, y), align=TA.MIDDLE_CENTER, couleur=couleur, decal=(0, dy))


# ==============================================================================================================
# Principes
# ==============================================================================================================
def i_detection():
    """Coupe d'une dalle vue par la sous-face : scanner d'armatures à gauche, radar à droite."""
    b, E = DONNEES["B"]["donnees"], INV["etalonnage"]
    c = Plan("i_detection", 5)
    h, cc, phi = b["h"], E["c"] / 1000, E["phi"] / 1000
    l = 0.75
    y = cc + phi / 2
    c.hachure([(0, 0), (l, 0), (l, h), (0, h)], "AR-CONC", 0.04)
    c.rect(0, 0, l, h)
    xs = [0.075 + 0.15 * k for k in range(5)]
    for x in xs:
        c.hachure([(x + phi / 2 * math.cos(t * math.pi / 8), y + phi / 2 * math.sin(t * math.pi / 8)) for t in range(16)], solide=BLEU)
    c.ligne((0, y + phi / 2 + 0.004), (l, y + phi / 2 + 0.004), "RENFORT")
    # scanner : boîtier et champ
    c.rect(0.02, -0.055, 0.26, 0.05, "SCANNER")
    c.texte("scanner", (0.15, -0.030), align=TA.MIDDLE_CENTER, couleur=BLEU)
    for r in (0.030, 0.045, 0.060):
        c.arc((xs[0], 0), r, 20, 160, "SCANNER")
        c.arc((xs[1], 0), r, 20, 160, "SCANNER")
    # radar : boîtier et hyperbole
    c.rect(0.46, -0.055, 0.16, 0.05, "RADAR")
    c.texte("radar", (0.54, -0.030), align=TA.MIDDLE_CENTER, couleur=VERT)
    for x in xs[2:]:
        hyp = [(x + u, math.sqrt((y - phi / 2) ** 2 + u * u)) for u in [i * 0.005 for i in range(-13, 14)]]
        c.polyligne(hyp, "RADAR")
    c.repere("écho en hyperbole : son sommet est la barre", (xs[3], y - phi / 2 + 0.03), (6, 28), VERT)
    c.repere(f"{b['desc_dalle']}", (xs[1], y), (-4, 32), BLEU)
    c.cote((l, 0), (l, y - phi / 2), 8, unite="CM", angle=90, texte="\u00a0")
    c.texte(f"c = {nb(cc * 100, 1)}", (l, cc / 2), align=TA.MIDDLE_LEFT, decal=(10, 0))
    c.cote((l, y), (l, h), 27, unite="CM", angle=90, texte=f"d = {nb((h - y) * 100, 1)}")
    c.cote((0, 0), (0, h), -8, unite="CM", angle=90, texte=f"h = {nb(h * 100, 0)}")
    c.cote((xs[1], 0), (xs[2], 0), -20, unite="CM")
    c.coin_echelle = (0, -0.155)
    c.enregistrer()


def i_etalonnage():
    """Fenêtre de découverte en sous-face : enrobage et diamètre mesurés, comparés aux valeurs lues."""
    E = INV["etalonnage"]
    c = Plan("i_etalonnage", 2)
    cc, phi = E["c"] / 1000, E["phi"] / 1000
    l, h, x0, x1 = 0.24, 0.075, 0.07, 0.17
    xb, y = 0.12, cc + phi / 2
    ouv = [(x0, 0), (x0 + 0.012, 0.047), (x1 - 0.012, 0.047), (x1, 0)]
    contour = [(0, 0)] + ouv + [(l, 0), (l, h), (0, h)]
    c.hachure(contour, "AR-CONC", 0.04)
    c.polyligne([(0, h), (0, 0)] + ouv + [(l, 0), (l, h)])
    c.cercle((xb, y), phi / 2, "RENFORT")
    c.hachure([(xb + phi / 2 * math.cos(t * math.pi / 12), y + phi / 2 * math.sin(t * math.pi / 12)) for t in range(24)], solide=BLEU)
    c.ligne((0, y + phi / 2 + 0.004), (l, y + phi / 2 + 0.004), "RENFORT")
    c.ligne((x0 - 0.02, 0), (x1 + 0.02, 0), "AXES")
    c.repere("règle posée sur la sous-face", (x1 - 0.01, 0), (8, -10))
    c.cote((xb, 0), (xb, y - phi / 2), -12, angle=90, texte=f"{nb(E['c'], 0)} mm")
    c.texte(f"HA{int(E['phi'])}", (xb + phi / 2, y), align=TA.MIDDLE_LEFT, couleur=BLEU, decal=(2, 0))
    c.cote((x0, 0), (x1, 0), -14, unite="CM", texte="10")
    for k, (t, coul) in enumerate([(f"enrobage lu au radar : {nb(E['lu_radar'], 0)} mm (permittivité réglée {nb(E['eps0'])})", VERT),
                                   (f"enrobage lu au scanner : {nb(E['lu_scan'], 0)} mm", BLEU),
                                   (f"enrobage mesuré dans la découverte : {nb(E['c'], 0)} mm", ROUGE)]):
        c.texte(t, (0, h), align=TA.BOTTOM_LEFT, couleur=coul, decal=(0, 13 - 4.5 * k))
    c.coin_echelle = (0, -0.045)
    c.enregistrer()


def i_maille():
    """Implantation d'une carotte dans la maille tracée au scanner."""
    c = Plan("i_maille", 5)
    n, l = 5, 0.75
    lh = 0.50
    for k in range(n):
        c.ligne((0.075 + 0.15 * k, 0), (0.075 + 0.15 * k, lh), "RENFORT")
    for k in range(2):
        c.ligne((0, 0.125 + 0.25 * k), (l, 0.125 + 0.25 * k), "SCANNER")
    r = 0.04
    bon, mauvais = (0.30, 0.25), (0.60, 0.375)
    c.hachure([(bon[0] + r * math.cos(t * math.pi / 24), bon[1] + r * math.sin(t * math.pi / 24)) for t in range(48)], solide=VERT)
    c.cercle(bon, r, "CAROTTE")
    c.cercle(mauvais, r, "DECOUVERTE")
    d = r / math.sqrt(2)
    c.ligne((mauvais[0] - d, mauvais[1] - d), (mauvais[0] + d, mauvais[1] + d), "DECOUVERTE")
    c.ligne((mauvais[0] - d, mauvais[1] + d), (mauvais[0] + d, mauvais[1] - d), "DECOUVERTE")
    # deuxième mauvaise position : sur une barre porteuse
    m2 = (0.525, 0.20)
    c.cercle(m2, r, "DECOUVERTE")
    c.ligne((m2[0] - d, m2[1] - d), (m2[0] + d, m2[1] + d), "DECOUVERTE")
    c.ligne((m2[0] - d, m2[1] + d), (m2[0] + d, m2[1] - d), "DECOUVERTE")
    c.repere("bon : centre de la maille", (bon[0] - 0.02, bon[1] + 0.034), (-8, 47), VERT)
    c.repere("mauvais : barre de répartition coupée", (mauvais[0] + 0.03, mauvais[1] + 0.028), (16, 6), ROUGE)
    c.repere("mauvais : barre porteuse coupée", (m2[0] + 0.03, m2[1] - 0.028), (30, -6), ROUGE)
    c.cote((0.225, 0), (0.375, 0), -8, unite="CM")
    c.cote((0, 0.125), (0, 0.375), -8, unite="CM", angle=90)
    c.texte(f"jeu de chaque côté de la carotte Ø 80 : {nb(INV['etalonnage']['jeu'], 0)} mm", (0, 0), decal=(0, -19), align=TA.LEFT)
    c.coin_echelle = (0.60, -0.095)
    c.enregistrer()


def i_carottes():
    """Élancement des carottes Ø 80, carotte armée, carotte trop courte."""
    c = Plan("i_carottes", 4)
    K2 = INV["carottes"]["K2"]
    x = 0.0
    for haut, t1, t2, ok in [(0.16, "élancement 2", f"K2 = {nb(K2['2.0'])}", True), (0.12, "élancement 1,5", f"K2 = {nb(K2['1.5'])}", True),
                             (0.08, "élancement 1", f"K2 = {nb(K2['1.0'])}", True), (0.12, "armature", "non exploitable", False),
                             (0.04, "table de 4 cm", "élancement 0,5", False)]:
        c.rect(x, 0, 0.08, haut, "CAROTTE" if ok else "DECOUVERTE")
        c.hachure([(x, 0), (x + 0.08, 0), (x + 0.08, haut), (x, haut)], "AR-CONC", 0.03)
        if t1 == "armature":
            c.hachure([(x, 0.045), (x + 0.08, 0.045), (x + 0.08, 0.055), (x, 0.055)], solide=BLEU)
        coul = None if ok else ROUGE
        c.texte(t1, (x + 0.04, 0), align=TA.TOP_CENTER, couleur=coul, decal=(0, -3))
        c.texte(t2, (x + 0.04, 0), align=TA.TOP_CENTER, couleur=coul, decal=(0, -7))
        c.cote((x, 0), (x, haut), -5.5, unite="CM", angle=90)
        x += 0.142
    c.cote((0, 0.16), (0.08, 0.16), 6, unite="CM", texte="Ø 8")
    c.coin_echelle = (0, -0.055)
    c.enregistrer()


# ==============================================================================================================
# Plans d'investigation
# ==============================================================================================================
def i_plan_dallage():
    carte = DONNEES["A"]["carte"]
    cal = carte["calepinage"]
    c = Plan("i_plan_dallage", 250)
    X, Y, px, py = cal["X"], cal["Y"], cal["px"], cal["py"]
    K._joints(c, carte, (0, 0, X, Y))
    c.rect(0, 0, X, Y)
    # radar : deux profils longs, trois profils en travers
    c.radar((0.4, 6.4), (X - 0.4, 6.4), "R1", dx=0.5, dy=2.0)
    c.radar((0.4, 13.4), (X - 0.4, 13.4), "R2", dx=0.5, dy=2.0)
    for k, x in enumerate((4.6, 16.0, 30.4)):
        c.radar((x, 0.4), (x, Y - 0.4), f"R{k + 3}", dx=1.0, dy=1.0)
    # forages Ø 80 + Panda, puis carottes Ø 80
    for nom, x, y in [("F1", 2.4, 3.0), ("F2", 20.6, 8.2), ("F3", 32.4, 11.4)]:
        c.panda(x, y, nom)
    for k, (x, y) in enumerate([(8.8, 11.8), (8.8, 2.4), (14.0, 8.2), (20.6, 2.4), (26.6, 11.8), (26.6, 3.0), (32.4, 3.0)]):
        c.carotte(x, y, f"C{k + 1}")
    # carottes à cheval sur un joint, scanner aux arrêts
    c.losange(2 * px, 11.4, "J1", dx=-2.4 - 4)
    c.losange(4 * px, 2.4, "J2")
    c.losange(3 * px, 11.4, "J3")
    for nom, x, y in [("S1", 2 * px, 3.4), ("S2", 4 * px, 8.2), ("S3", 11.0 + 9.4, 10.0)]:
        c.scanner(x, y, nom, c=1.0, dy=2.2 if nom == "S3" else 0.0)
    # essai de référence du sol naturel, hors du bâtiment, au plus près de F3 : pressiomètre et Panda côte à côte
    c.rect(X + 1.3, 10.9, 1.0, 1.0, "DECOUVERTE")
    c.etq("P1", X + 2.3, 11.4, ROUGE, 1.0)
    c.rect(X + 1.3, 7.9, 1.0, 1.0, "DECOUVERTE")
    c.etq("P2", X + 2.3, 8.4, ROUGE, 1.0)
    c.cote((0, 0), (X, 0), -6)
    c.cote((0, 0), (0, Y), -6, angle=90)
    c.legende(0, -4.4, [("panda", "F : carotte Ø 80, puis pénétromètre"), ("carotte", "C : carotte Ø 80 (résistance)"),
                         ("losange", "J : carotte à cheval sur un joint"), ("scanner", "S : scanner (goujons, treillis)"),
                         ("radar", "R : profil radar (épaisseur, vides)"), ("decouverte", "P : dehors ; P1 pressiomètre, P2 carotté"),
                         ("joint", "joint de retrait scié"), ("arret", "arrêt de coulage")])
    c.coin_echelle = (0, -10.2)
    c.enregistrer()


def _grille_mezzanine(c, nt, e, Lp, bw):
    """Poutres en tireté sous la dalle, poteaux, contour ; x : portée de la dalle, y : le long des poutres."""
    c.rect(-bw / 2, 0, nt * e + bw, Lp)
    for i in range(nt + 1):
        for s in (-1, 1):
            if (i, s) not in ((0, -1), (nt, 1)):
                c.ligne((i * e + s * bw / 2, 0), (i * e + s * bw / 2, Lp), "JOINT_SCIE")
        for y in (0, Lp):
            pts = [(i * e - 0.15, y - 0.15), (i * e + 0.15, y - 0.15), (i * e + 0.15, y + 0.15), (i * e - 0.15, y + 0.15)]
            c.hachure(pts, solide=GRIS)


def i_plan_dalle():
    b = DONNEES["B"]["donnees"]
    nt, e, Lp, bw = INV["B"]["nt"], b["entraxe"], b["Lp"], b["bw"]
    c = Plan("i_plan_dalle", 100)
    _grille_mezzanine(c, nt, e, Lp, bw)
    # scanner en sous-face de dalle, à mi-portée ; en surface au droit des poutres (chapeaux)
    c.scanner(1.5 * e, Lp / 2, "S1")
    c.scanner(3.5 * e, Lp / 2, "S2")
    c.scanner(1 * e, 2.0, "S3", dx=1.0)
    c.scanner(3 * e, 5.4, "S4", dx=1.0)
    # poutre : sous-face à mi-portée, joue près de l'appui
    c.scanner(2 * e, Lp / 2, "S5", dx=1.0)
    c.scanner(2 * e, 0.75, "S6", dx=1.0)
    c.radar((0.4, 4.7), (nt * e - 0.4, 4.7), "R1", dx=6.0, dy=2.0)
    c.radar((2 * e - 0.35, 0.5), (2 * e - 0.35, Lp - 0.5), "R2", dx=-6.0, dy=1.0)
    c.radar((0.6, 0.5), (0.6, Lp - 0.5), "R3", dx=1.0, dy=1.0)
    c.decouverte(1.5 * e - 0.2, Lp / 2 - 0.2)
    c.etq("D1", 1.5 * e, Lp / 2 - 0.3, ROUGE, 0, -2.4, TA.MIDDLE_CENTER)
    c.decouverte(2 * e + 0.05, Lp / 2 - 0.2)
    c.etq("D2", 2 * e + 0.05, Lp / 2 - 0.3, ROUGE, 0, -2.4, TA.MIDDLE_CENTER)
    c.decouverte(e, 1.85)
    c.etq("D3", e, 1.7, ROUGE, 0, -2.4, TA.MIDDLE_CENTER)
    c.decouverte(2 * e + 0.05, 0.6)
    c.etq("D4", 2 * e + 0.3, 0.45, ROUGE, 1.0, -1.2)
    for k, (i, y) in enumerate([(0, 1.3), (0, 6.1), (1, 1.3), (1, 6.1), (2, 1.3), (2, 6.1), (3, 1.3), (3, 6.1)]):
        c.carotte(i * e + 0.72 + (0.35 if i == 0 else 0.25), y, f"C{k + 1}")
    c.losange(2.5 * e, Lp / 2, "N1")
    c.losange(0.5 * e, Lp / 2, "N2")
    for i in range(nt):
        c.cote((i * e, 0), ((i + 1) * e, 0), -7)
    c.cote((0, 0), (0, Lp), -8, angle=90)
    c.legende(0, -1.7, [("scanner", "S1, S2, S5 : scanner en sous-face"), ("scanner", "S3, S4 : par le dessus ; S6 : sur la joue"),
                         ("radar", "R : profil radar"), ("decouverte", "D : découverte d'armature"),
                         ("carotte", "C : carotte Ø 80 (résistance)"), ("losange", "N : niveau (flèche en place)")], largeur=74)
    c.coin_echelle = (0, -3.4)
    c.enregistrer()


def _poutrelles(c, n, chi, L):
    for k in range(n):
        y = k * chi
        c.ligne((0, y - 0.06), (L, y - 0.06), "JOINT_SCIE")
        c.ligne((0, y + 0.06), (L, y + 0.06), "JOINT_SCIE")
    y0, y1 = -0.35, (n - 1) * chi + 0.35
    for x in (-0.10, L - 0.10):
        c.rect(x, y0, 0.20, y1 - y0)
        c.hachure([(x, y0), (x + 0.2, y0), (x + 0.2, y1), (x, y1)], "ANSI31", 0.8)
    return y0, y1


def i_plan_poutrelles():
    Cz = DONNEES["C"]
    chi, L, n = Cz["chi"], Cz["L"], 10
    c = Plan("i_plan_poutrelles", 50)
    y0, y1 = _poutrelles(c, n, chi, L)
    c.radar((1.1, y0 + 0.1), (1.1, y1 - 0.1), "R1", dx=1.0, dy=0.5)
    c.radar((3.6, y0 + 0.1), (3.6, y1 - 0.1), "R2", dx=1.0, dy=0.5)
    c.scanner(L / 2, 4 * chi, "S1", c=0.5, dy=2.6)
    c.scanner(0.45, 6 * chi, "S2", c=0.5, dx=1.0, dy=2.6)
    c.decouverte(2.0, 2.5 * chi, "D1")
    c.decouverte(L / 2, 6 * chi, "D2", dy=2.4)
    c.decouverte(0.35, 3 * chi, "D3", dy=2.4)
    for k, (x, i) in enumerate([(1.6, 0.5), (4.3, 1.5), (1.6, 7.5), (4.3, 6.5)]):
        c.losange(x, i * chi, f"E{k + 1}")
    for k, i in enumerate((1, 5, 8)):
        c.losange(L / 2 + 0.05, i * chi, f"N{k + 1}", couleur=GRIS, dy=2.6)
    c.carotte(L, 5 * chi, "C1", dx=6.5)
    c.carotte(L, 2 * chi, "C2", dx=6.5)
    c.carotte(0, 7.5 * chi, "C3", dx=-10.5)
    c.cote((0, y0), (L, y0), -7)
    c.cote((-0.1, 3 * chi), (-0.1, 4 * chi), -8, unite="CM", angle=90)
    c.legende(-0.1, y0 - 1.0, [("radar", "R : radar, en travers des poutrelles"), ("scanner", "S : scanner en sous-face"),
                         ("decouverte", "D : découverte, endoscope"), ("losange", "E : perçage, épaisseur de la table"),
                         ("carotte", "C : carotte dans le chaînage"), (None, "N (gris) : niveau, flèche en place")], largeur=66)
    c.coin_echelle = (-0.1, y0 - 1.95)
    c.enregistrer()


# ==============================================================================================================
# Emplacements des machines
# ==============================================================================================================
def m_dallage():
    A = DONNEES["A"]
    carte = A["carte"]
    cal = carte["calepinage"]
    px, py = cal["px"], cal["py"]
    c = Plan("m_dallage", 125)
    fen = (0.0, 0.0, 3 * px, 2 * py)
    K._remplir(c, K._zones(carte, "arrets_lisses", M["Q"], fen))
    K._joints(c, carte, fen)
    c.hachure([(0, 0), (3 * px, 0), (3 * px, -0.25), (0, -0.25)], "ANSI31", 1.5)
    c.hachure([(0, -0.25), (0, 2 * py), (-0.25, 2 * py), (-0.25, -0.25)], "ANSI31", 1.5)
    c.presse(1.5 * px, 1.5 * py, "x", "idéal", VERT)
    c.presse(0.5 * px, 0.5 * py, "x", "idéal", VERT)
    d = A["d_ref"]
    c.presse(2 * px + d + 0.8, py + d + 0.5, "x", "à éviter", ROUGE)
    lx, ly = DONNEES["stockage"]["ilot"]
    x0, y0 = 1.5 * px - ly / 2, 0.5 * py - lx / 2
    c.rect(x0, y0, ly, lx, "RADAR")
    c.texte("îlot", (1.5 * px, 0.5 * py), align=TA.MIDDLE_CENTER, couleur=VERT, decal=(0, 2))
    c.texte("au centre", (1.5 * px, 0.5 * py), align=TA.MIDDLE_CENTER, couleur=VERT, decal=(0, -2))
    c.presse(2.5 * px, 0.8 + M["entraxe_court"] / 2, "x", "admis", ORANGE)
    c.repere("pied interdit", (2 * px, py), (8, -9), ROUGE)
    c.repere("joint scié", (px, 1.7 * py), (-8, 8))
    c.repere("arrêt de coulage", (2 * px, 1.8 * py), (8, 12))
    for i in range(3):
        c.cote((i * px, -0.25), ((i + 1) * px, -0.25), -7)
    c.cote((-0.25, 0), (-0.25, py), -7, angle=90)
    c.cote((-0.25, py), (-0.25, 2 * py), -7, angle=90)
    c.legende(0, -2.4, [("zone", f"interdit à l'axe d'un pied de {nb(M['Q'], 0)} kN (arrêts lisses)")], col=1)
    c.coin_echelle = (3 * px - 2.4, -2.5)
    c.enregistrer()


def m_mezzanine():
    b = DONNEES["B"]["donnees"]
    I = INV["B"]
    nt, e, Lp, bw = I["nt"], b["entraxe"], b["Lp"], b["bw"]
    t = I["cartes"]["long"]
    c = Plan("m_mezzanine", 100)
    # zones interdites au centre de la presse (grand côté parallèle aux poutres), répétées sur les travées
    pas, xs, ys = t["pas"], t["xs"], t["ys"]
    dy = ys[1] - ys[0]
    for j, l in enumerate(t["taux"]):
        i = 0
        while i < len(xs):
            if l[i] <= 1:
                i += 1
                continue
            k = i
            while k + 1 < len(xs) and l[k + 1] > 1:
                k += 1
            for tr in range(nt):
                xa, xb = max(0, xs[i] - e - pas / 2) + tr * e, min(e, xs[k] - e + pas / 2) + tr * e
                K._remplir(c, [[(xa, ys[j] - dy / 2), (xb, ys[j] - dy / 2), (xb, ys[j] + dy / 2), (xa, ys[j] + dy / 2)]])
            i = k + 1
    _grille_mezzanine(c, nt, e, Lp, bw)
    bon, mil, mal = I["meilleurs"]["long"], I["milieu"]["long"], I["sur_poutre"]["long"]
    c.presse(bon["x"], bon["y"], "y", "idéal", VERT)
    c.texte(nb(bon["maxi"]), (bon["x"], bon["y"]), align=TA.MIDDLE_CENTER, couleur=VERT, decal=(0, -4))
    c.presse(1.5 * e, Lp / 2, "y", "admis", ORANGE)
    c.texte(nb(mil["maxi"]), (1.5 * e, Lp / 2), align=TA.MIDDLE_CENTER, couleur=ORANGE, decal=(0, -4))
    c.presse(3 * e, Lp / 2, "y", None, ROUGE)
    c.repere(f"à éviter : taux {nb(mal['maxi'])}", (3 * e + 0.75, Lp / 2 + 0.6), (18, 42), ROUGE)
    for i in range(nt):
        c.cote((i * e, 0), ((i + 1) * e, 0), -7)
    c.cote((0, 0), (0, Lp), -8, angle=90)
    c.repere("poteau", (4 * e, Lp), (8, 4))
    c.repere("poutre (sous la dalle)", (e, Lp - 0.3), (6, 14))
    c.legende(0, -1.7, [("zone", "centre de la presse interdit (taux supérieur à 1)")], col=1)
    c.coin_echelle = (nt * e - 2, -1.8)
    c.enregistrer()


def m_poutrelles():
    Cz = DONNEES["C"]
    chi, L, n = Cz["chi"], Cz["L"], 10
    c = Plan("m_poutrelles", 50)
    y0, y1 = -0.35, (n - 1) * chi + 0.35
    K._remplir(c, [[(0.1, y0), (L - 0.1, y0), (L - 0.1, y1), (0.1, y1)]])
    _poutrelles(c, n, chi, L)
    yc = 4.5 * chi
    a, bb = M["entraxe_long"], M["entraxe_court"]
    for y in (yc - a / 2, yc + a / 2):
        c.rect(-0.10, y - 0.15, L + 0.20, 0.30, "RENFORT")
        c.ligne((-0.10, y), (L + 0.10, y), "AXES")
    c.presse(L / 2, yc, "y", "presse", VERT)
    c.repere("HE 300 B de mur à mur", (L - 0.6, yc + a / 2 + 0.15), (24, 14), BLEU)
    c.repere("poutrelles (sous la dalle)", (L - 0.4, chi), (20, -4))
    c.cote((0, y0), (L, y0), -7)
    c.cote((-0.1, yc - a / 2), (-0.1, yc + a / 2), -8, angle=90)
    c.cote((L / 2 - bb / 2, y1), (L / 2 + bb / 2, y1), 5)
    c.legende(-0.1, y0 - 0.95, [("zone", f"aucun pied direct sur le plancher : taux {nb(INV['C']['taux'], 1)} au mieux")], col=1)
    c.coin_echelle = (-0.1, y0 - 1.25)
    c.enregistrer()


# ==============================================================================================================
# Renfort : HE 300 B de mur à mur
# ==============================================================================================================
def _he(c, x, y, H, calque="RENFORT"):
    """Section d'un HE, axe x, semelle inférieure à la cote y."""
    h, b, tw, tf = H["h"], H["b"], H["tw"], H["tf"]
    pts = [(-b / 2, 0), (b / 2, 0), (b / 2, tf), (tw / 2, tf), (tw / 2, h - tf), (b / 2, h - tf), (b / 2, h), (-b / 2, h),
           (-b / 2, h - tf), (-tw / 2, h - tf), (-tw / 2, tf), (-b / 2, tf)]
    pts = [(x + u, y + v) for u, v in pts]
    c.hachure(pts, solide=BLEU)
    c.polyligne(pts, calque, ferme=True)


def c_heb_elevation():
    Cz = DONNEES["C"]
    H, L, Ht = Cz["renfort"]["heb"]["profil"], Cz["L"], Cz["catalogue"]["Ht"]
    c = Plan("c_heb_elevation", 40)
    jeu, t = 0.03, 0.10
    # plancher
    c.rect(t, -Ht, L - 2 * t, Ht)
    c.hachure([(t, -Ht), (L - t, -Ht), (L - t, 0), (t, 0)], "ANSI31", 0.8)
    # murs : à gauche arasé au niveau du plancher, à droite continu avec une engravure
    g = [(-t, -0.55), (t, -0.55), (t, 0), (-t, 0)]
    c.polyligne(g, ferme=True)
    c.hachure(g, "ANSI37", 1.0)
    dr = [(L - t, -0.55), (L + t, -0.55), (L + t, 0), (L - t, 0)]
    c.polyligne(dr, ferme=True)
    c.hachure(dr, "ANSI37", 1.0)
    ht = jeu + H["h"] + 0.06
    dr2 = [(L - t, ht), (L + t, ht), (L + t, 0.85), (L - t, 0.85)]
    c.polyligne(dr2, ferme=True)
    c.hachure(dr2, "ANSI37", 1.0)
    # profilé et cales
    c.rect(-t, jeu, L + 2 * t, H["h"], "RENFORT")
    for y in (jeu + H["tf"], jeu + H["h"] - H["tf"]):
        c.ligne((-t, y), (L + t, y), "SCANNER")
    for x in (0, L):
        c.hachure([(x - 0.075, 0), (x + 0.075, 0), (x + 0.075, jeu), (x - 0.075, jeu)], solide=GRIS)
        for s in (-1, 1):
            c.ligne((x + s * 0.05, jeu + H["tf"]), (x + s * 0.05, jeu + H["h"] - H["tf"]), "RENFORT")
    c.ligne((0, -0.65), (0, 0.55), "AXES")
    c.ligne((L, -0.65), (L, 0.95), "AXES")
    # presse
    yh = jeu + H["h"]
    a1, a2 = L / 2 - M["entraxe_court"] / 2, L / 2 + M["entraxe_court"] / 2
    for a in (a1, a2):
        c.rect(a - 0.1, yh, 0.2, 0.02, "CHARGES")
        c.rect(a - 0.04, yh + 0.02, 0.08, 0.18, "CHARGES")
        c.fleche_charge(a, yh + 0.55, 6, f"{nb(M['Q'], 0)} kN")
        for s in (-1, 1):
            c.ligne((a + s * 0.02, jeu + H["tf"]), (a + s * 0.02, jeu + H["h"] - H["tf"]), "FIN")
    c.rect(a1 - 0.2, yh + 0.2, a2 - a1 + 0.4, 0.35, "CHARGES")
    c.texte("presse", (L / 2, yh + 0.375), align=TA.MIDDLE_CENTER, couleur=ROUGE)
    c.repere("HE 300 B, S235", (0.42, jeu + H["h"] / 2), (3, 14), BLEU)
    c.repere("cale et mortier", (-0.075, jeu / 2), (-8, -8))
    c.repere("raidisseurs à l'appui", (-0.05, jeu + H["h"] * 0.6), (-8, 8), BLEU)
    c.repere("mur continu : engravure", (L + t, 0.7), (6, 4))
    c.texte(f"plancher à poutrelles : jeu de {nb(jeu * 100, 0)} cm, aucun contact", (L / 2, -Ht), align=TA.TOP_CENTER, decal=(0, -2))
    c.cote((0, -0.65), (a1, -0.65), -3)
    c.cote((a1, -0.65), (a2, -0.65), -3)
    c.cote((a2, -0.65), (L, -0.65), -3)
    c.cote((0, -0.65), (L, -0.65), -10)
    c.coin_echelle = (L - 0.45, -1.20)
    c.enregistrer()


def c_heb_coupe():
    Cz = DONNEES["C"]
    H, chi, Ht = Cz["renfort"]["heb"]["profil"], Cz["chi"], Cz["catalogue"]["Ht"]
    hf = Cz["donnees"]["hf"]
    c = Plan("c_heb_coupe", 20)
    jeu, a = 0.03, M["entraxe_long"]
    xs = [k * chi for k in range(-2, 3)]
    xg, xd = -2 * chi - 0.15, 2 * chi + 0.15
    c.rect(xg, -hf, xd - xg, hf)
    c.hachure([(xg, -hf), (xd, -hf), (xd, 0), (xg, 0)], "ANSI31", 0.5)
    for x in xs:
        poutrelle(c, x, -Ht, fils=False)
    for x in xs[:-1]:
        entrevous(c, x, x + chi, hf, Ht)
    yh = jeu + H["h"]
    for s in (-1, 1):
        _he(c, s * a / 2, jeu, H)
        c.rect(s * a / 2 - 0.1, yh, 0.2, 0.02, "CHARGES")
        c.rect(s * a / 2 - 0.04, yh + 0.02, 0.08, 0.13, "CHARGES")
    c.rect(-a / 2 - 0.2, yh + 0.15, a + 0.4, 0.25, "CHARGES")
    c.texte("presse", (0, yh + 0.275), align=TA.MIDDLE_CENTER, couleur=ROUGE)
    # entretoise contre le déversement
    c.rect(-a / 2 + H["tw"] / 2, jeu + 0.10, a - H["tw"], 0.10, "SCANNER")
    c.texte("entretoise boulonnée (tient les deux profilés)", (0, jeu + 0.15), align=TA.MIDDLE_CENTER, couleur=BLEU)
    c.repere("platine 20 × 20 cm, boulonnée", (a / 2 + 0.1, yh + 0.01), (8, 8), ROUGE)
    c.repere("poutrelle", (xs[-1] + 0.022, -0.12), (12, -2))
    c.cote((-a / 2, yh + 0.40), (a / 2, yh + 0.40), 8)
    c.cote((-a / 2 - H["b"] / 2, 0), (-a / 2 - H["b"] / 2, yh), -10, unite="CM", angle=90)
    c.cote((xs[0], -Ht), (xs[1], -Ht), -8, unite="CM")
    c.coin_echelle = (xg, -Ht - 0.30)
    c.enregistrer()


def main():
    print("Croquis (investigations, emplacements, renfort HE 300 B) :")
    for f in (i_detection, i_etalonnage, i_maille, i_carottes, i_plan_dallage, i_plan_dalle, i_plan_poutrelles,
              m_dallage, m_mezzanine, m_poutrelles, c_heb_elevation, c_heb_coupe):
        f()


if __name__ == "__main__":
    main()
