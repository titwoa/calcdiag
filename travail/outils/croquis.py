"""croquis.py — croquis explicatifs du guide, dessinés avec ezdxf (DXF) puis rendus en SVG pour Typst.

Conventions de dessin (demandées pour le guide) :
  - texte ISOCPEUR (style « ISOCPEUR », fichier isocpeur.ttf), 2,5 mm de haut sur le papier ;
  - cotes : extrémités en barres obliques (bloc OBLIQUE), lignes de rappel décalées de 5 mm de l'objet (DIMEXO) ;
  - chaque croquis est dessiné en millimètres papier, à l'échelle indiquée : la cote affiche la valeur réelle par
    le facteur DIMLFAC, en mètres ou en centimètres, virgule décimale.
Les cotes et l'échelle des croquis du fil rouge viennent de travail/guide_calcul_plancher/donnees/fil_rouge.json.

    python travail/outils/croquis.py        → travail/guide_calcul_plancher/images/croquis/<nom>.dxf et <nom>.svg
Si ISOCPEUR n'est pas installée, ezdxf la remplace à l'affichage (Arial) ; le DXF garde la bonne référence.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import ezdxf
from ezdxf.addons.drawing import Frontend, RenderContext, config, layout, svg
from ezdxf.enums import TextEntityAlignment
from ezdxf.fonts import fonts

RACINE = Path(__file__).resolve().parents[1]
DOSSIER = RACINE / "guide_calcul_plancher" / "images" / "croquis"
DONNEES = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))

HT = 2.5        # hauteur de texte (mm papier)
DIMEXO = 5.0    # décalage des lignes de rappel (mm papier)
ROUGE, BLEU, GRIS, VERT = 1, 5, 8, 3


def nb(x: float, dec: int = 2) -> str:
    return f"{x:.{dec}f}".replace(".", ",")


class Croquis:
    """Un croquis : un document DXF à l'échelle 1/echelle, unités = mm papier."""

    def __init__(self, nom: str, echelle: float):
        self.nom, self.e = nom, echelle
        self.doc = ezdxf.new("R2018", setup=True, units=ezdxf.units.MM)
        self.msp = self.doc.modelspace()
        self.doc.styles.add("ISOCPEUR", font="isocpeur.ttf")
        for nom_c, couleur, ep, lt in [("CONTOUR", 7, 50, "Continuous"), ("FIN", 7, 18, "Continuous"),
                                       ("COTATION", 7, 18, "Continuous"), ("TEXTE", 7, 18, "Continuous"),
                                       ("HACHURES", 8, 13, "Continuous"), ("AXES", 8, 18, "DASHDOT"),
                                       ("JOINT_SCIE", 7, 25, "DASHED"), ("ARRET_COULAGE", 7, 70, "Continuous"),
                                       ("CHARGES", ROUGE, 35, "Continuous"), ("RENFORT", BLEU, 50, "Continuous")]:
            self.doc.layers.add(nom_c, color=couleur, lineweight=ep, linetype=lt)
        for unite, facteur, dec, zin in [("M", self.e / 1000, 2, 0), ("CM", self.e / 10, 1, 8)]:
            st = self.doc.dimstyles.new(f"COTE_{unite}")
            st.dxf.dimtxsty = "ISOCPEUR"
            st.dxf.dimtxt = HT
            st.dxf.dimasz = 2.0          # longueur de la barre oblique
            st.dxf.dimexo = DIMEXO       # ligne de rappel décalée de 5 mm de l'objet
            st.dxf.dimexe = 1.5          # dépassement de la ligne de rappel au-delà de la ligne de cote
            st.dxf.dimgap = 0.8
            st.dxf.dimtad = 1            # texte au-dessus de la ligne de cote
            st.dxf.dimtih = 0
            st.dxf.dimtoh = 0
            st.dxf.dimlfac = facteur
            st.dxf.dimdec = dec
            st.dxf.dimdsep = ord(",")
            st.dxf.dimzin = zin
            st.dxf.dimclrd = 7
            st.dxf.dimclre = 7
            st.dxf.dimtix = 0
            st.dxf.dimtmove = 0
            st.set_arrows(blk=ezdxf.ARROWS.oblique)

    # --- conversion : mètres réels → mm papier ---------------------------------------------------------------
    def p(self, x: float, y: float) -> tuple:
        return (x * 1000 / self.e, y * 1000 / self.e)

    def ligne(self, a, b, calque="CONTOUR"):
        self.msp.add_line(self.p(*a), self.p(*b), dxfattribs={"layer": calque})

    def polyligne(self, pts, calque="CONTOUR", ferme=False):
        self.msp.add_lwpolyline([self.p(*q) for q in pts], close=ferme, dxfattribs={"layer": calque})

    def rect(self, x, y, l, h, calque="CONTOUR"):
        self.polyligne([(x, y), (x + l, y), (x + l, y + h), (x, y + h)], calque, ferme=True)

    def hachure(self, pts, motif="ANSI31", echelle=0.5, angle=0.0, solide=None):
        h = self.msp.add_hatch(color=7 if solide is None else solide, dxfattribs={"layer": "HACHURES"})
        if solide is None:
            h.set_pattern_fill(motif, scale=echelle, angle=angle)
        h.paths.add_polyline_path([self.p(*q) for q in pts], is_closed=True)

    def cercle(self, c, r, calque="CONTOUR"):
        self.msp.add_circle(self.p(*c), r * 1000 / self.e, dxfattribs={"layer": calque})

    def arc(self, c, r, a0, a1, calque="FIN"):
        self.msp.add_arc(self.p(*c), r * 1000 / self.e, a0, a1, dxfattribs={"layer": calque})

    def texte(self, t, pos, align=TextEntityAlignment.LEFT, calque="TEXTE", couleur=None, decal=(0, 0), rot=0):
        x, y = self.p(*pos)
        attrs = {"layer": calque, "style": "ISOCPEUR", "height": HT, "rotation": rot}
        if couleur is not None:
            attrs["color"] = couleur
        self.msp.add_text(t, dxfattribs=attrs).set_placement((x + decal[0], y + decal[1]), align=align)

    def repere(self, t, pos, vers, couleur=None):
        """Texte avec une ligne de renvoi (mm papier pour le décalage du texte)."""
        x, y = self.p(*pos)
        self.msp.add_line((x, y), (x + vers[0], y + vers[1]), dxfattribs={"layer": "FIN", "color": couleur or 7})
        al = TextEntityAlignment.MIDDLE_LEFT if vers[0] >= 0 else TextEntityAlignment.MIDDLE_RIGHT
        self.texte(t, pos, align=al, couleur=couleur, decal=(vers[0] + (1 if vers[0] >= 0 else -1), vers[1]))

    def cote(self, a, b, decalage_mm, unite="M", angle=0, texte=None):
        """Cote linéaire (angle 0 : horizontale, 90 : verticale) ; decalage_mm : position de la ligne de cote
        par rapport à a, en mm papier, perpendiculairement à la cote."""
        pa, pb = self.p(*a), self.p(*b)
        if angle == 0:
            base = (pa[0], pa[1] + decalage_mm)
        else:
            base = (pa[0] + decalage_mm, pa[1])
        dim = self.msp.add_linear_dim(base=base, p1=pa, p2=pb, angle=angle, dimstyle=f"COTE_{unite}",
                                      text=texte if texte else "<>", dxfattribs={"layer": "COTATION"})
        dim.render()

    def cote_alignee(self, a, b, decalage_mm, unite="M", texte=None):
        dim = self.msp.add_aligned_dim(p1=self.p(*a), p2=self.p(*b), distance=decalage_mm, dimstyle=f"COTE_{unite}",
                                       text=texte if texte else "<>", dxfattribs={"layer": "COTATION"})
        dim.render()

    def fleche_charge(self, x, y, longueur_mm=8.0, texte=None):
        """Charge concentrée : flèche verticale vers le bas, pointe en (x, y)."""
        px, py = self.p(x, y)
        self.msp.add_line((px, py + longueur_mm), (px, py), dxfattribs={"layer": "CHARGES"})
        self.msp.add_solid([(px, py), (px - 0.9, py + 2.5), (px + 0.9, py + 2.5)], dxfattribs={"layer": "CHARGES"})
        if texte:
            self.texte(texte, (x, y), align=TextEntityAlignment.BOTTOM_CENTER, couleur=ROUGE, decal=(0, longueur_mm + 1))

    def titre(self, t, pos):
        self.texte(t, pos, align=TextEntityAlignment.LEFT, decal=(0, 0))

    def enregistrer(self):
        DOSSIER.mkdir(parents=True, exist_ok=True)
        self.texte(f"Échelle 1/{int(self.e)}", self.coin_echelle, align=TextEntityAlignment.LEFT, couleur=GRIS) \
            if hasattr(self, "coin_echelle") else None
        self.doc.saveas(DOSSIER / f"{self.nom}.dxf")
        ctx = RenderContext(self.doc)
        backend = svg.SVGBackend()
        cfg = config.Configuration(background_policy=config.BackgroundPolicy.WHITE,
                                   color_policy=config.ColorPolicy.COLOR,
                                   lineweight_policy=config.LineweightPolicy.ABSOLUTE)
        Frontend(ctx, backend, config=cfg).draw_layout(self.msp, finalize=True)
        page = layout.Page(0, 0, layout.Units.mm, margins=layout.Margins.all(2))
        chaine = backend.get_string(page, settings=layout.Settings(fit_page=False, scale=1.0))
        (DOSSIER / f"{self.nom}.svg").write_text(chaine, encoding="utf-8")
        print(f"  {self.nom}.dxf / .svg")


# ==============================================================================================================
# Zone A — dallage
# ==============================================================================================================
def a_coupe_forage():
    A = DONNEES["A"]
    f = next(x for x in A["forages"] if x["nom"] == A["pire"])
    c = Croquis("a_coupe_forage", 20)
    H = f["H"]
    ep_cf, ep_li = f["couches"][0]["ep"], f["couches"][1]["ep"]
    l = 1.6
    y0 = 0.0
    yH, ycf, yli, ybas = -H, -H - ep_cf, -H - ep_cf - ep_li, -H - ep_cf - ep_li - 0.30
    xf, rf = 0.80, 0.04   # axe du forage, rayon de la carotte (Ø 80)
    # dallage, coupé par le carottage
    c.hachure([(0, 0), (xf - rf, 0), (xf - rf, yH), (0, yH)], "ANSI31", 0.6)
    c.hachure([(xf + rf, 0), (l, 0), (l, yH), (xf + rf, yH)], "ANSI31", 0.6)
    c.polyligne([(0, 0), (xf - rf, 0), (xf - rf, yH), (0, yH)])
    c.polyligne([(l, 0), (xf + rf, 0), (xf + rf, yH), (l, yH)])
    # couches
    c.hachure([(0, yH), (l, yH), (l, ycf), (0, ycf)], "GRAVEL", 0.25)
    c.hachure([(0, ycf), (l, ycf), (l, yli), (0, yli)], "EARTH", 0.6, angle=45)
    c.hachure([(0, yli), (l, yli), (l, ybas), (0, ybas)], "AR-SAND", 0.08)
    for y in (ycf, yli):
        c.ligne((0, y), (l, y), "FIN")
    c.ligne((0, yH), (l, yH))
    # tige du Panda dans le trou de carottage
    c.ligne((xf, 0.45), (xf, yli + 0.05), "RENFORT")
    c.polyligne([(xf - 0.02, yli + 0.05), (xf + 0.02, yli + 0.05), (xf, yli + 0.01)], "RENFORT", ferme=True)
    c.rect(xf - 0.12, 0.45, 0.24, 0.10, "RENFORT")
    c.repere("tête de battage, capteurs", (xf + 0.12, 0.50), (6, 0), BLEU)
    c.repere(f"carotte Ø 80 ({A['pire']})", (xf, -H / 2), (-28, 10))
    c.repere("pointe conique du Panda", (xf + 0.02, yli + 0.03), (8, -4), BLEU)
    # textes des couches
    for (t, y) in [(f"dallage non armé, H = {nb(H * 100, 1)} cm", yH / 2), (f"couche de forme (GNT), qd = {nb(f['couches'][0]['qd'], 0)} MPa", (yH + ycf) / 2),
                   (f"limon, qd = {nb(f['couches'][1]['qd'], 1)} MPa", (ycf + yli) / 2), ("marne raide (refus du Panda)", (yli + ybas) / 2)]:
        c.texte(t, (l + 0.12, y), align=TextEntityAlignment.MIDDLE_LEFT)
    # cotes à gauche, en cm, en chaîne
    for (a, b, k) in [(0, yH, 0), (yH, ycf, 0), (ycf, yli, 0)]:
        c.cote((0, a), (0, b), -8, unite="CM", angle=90)
    c.cote((0, 0), (0, yli), -20, unite="M", angle=90)
    c.coin_echelle = (0, ybas - 0.25)
    c.enregistrer()


def a_sondage_pressio():
    """Sondage pressiométrique P1, dehors : 10 m, un essai par mètre, 6 m libres au-dessus du sol."""
    A = DONNEES["A"]
    f = next(x for x in A["forages"] if x["nom"] == "F1")
    H, ep_cf, ep_li = f["H"], f["couches"][0]["ep"], f["couches"][1]["ep"]
    yma = -H - ep_cf - ep_li
    c = Croquis("a_sondage_pressio", 175)
    x0, x1, xs, prof, haut = -4.0, 4.6, 1.2, 10.0, 6.0   # mur en x = 0 ; P1 à 1,20 m du mur, F1 à 1,40 m
    ybas = -prof - 0.8
    # terrain
    c.hachure([(x0, -H - ep_cf), (x1, -H - ep_cf), (x1, yma), (x0, yma)], "EARTH", 0.5, angle=45)
    c.hachure([(x0, yma), (x1, yma), (x1, ybas), (x0, ybas)], "AR-SAND", 0.06)
    c.ligne((x0, yma), (x1, yma), "FIN")
    c.ligne((0.2, 0), (x1, 0))
    # bâtiment : dallage et mur
    c.hachure([(x0, 0), (0, 0), (0, -H), (x0, -H)], solide=GRIS)
    c.rect(x0, -H, -x0, H)
    c.rect(0, -0.8, 0.2, 5.3)
    c.repere("dallage", (-3.4, 0), (-4, 5))
    c.ligne((-1.4, 0.5), (-1.4, yma), "RENFORT")
    c.repere("F1 : carotte + Panda", (-1.4, 0.5), (-4, 13), BLEU)
    # sondeuse (schéma) et forage
    c.rect(xs + 0.25, 0.25, 1.9, 0.9, "FIN")
    c.cercle((xs + 0.6, 0.2), 0.2, "FIN")
    c.cercle((xs + 1.8, 0.2), 0.2, "FIN")
    c.rect(xs - 0.08, 0.1, 0.16, haut - 0.1)
    c.repere("sondeuse, mât dressé", (xs + 2.15, 0.8), (14, 4))
    c.rect(xs - 0.06, -prof, 0.12, prof, "FIN")
    for k in range(1, int(prof) + 1):
        c.rect(xs - 0.10, -k - 0.12, 0.20, 0.24, "RENFORT")
        if -k < yma:
            c.texte(str(k), (xs + 0.25, -k), align=TextEntityAlignment.MIDDLE_LEFT, couleur=BLEU)
    x2, h2 = xs + 2.0, 4.0   # P2 : sondage carotté, à quelques mètres de P1
    c.hachure([(x2 - 0.08, 0), (x2 + 0.08, 0), (x2 + 0.08, -h2), (x2 - 0.08, -h2)], solide=ROUGE)
    c.repere("P2 : carotté, si fissures", (x2 + 0.08, -h2 + 0.1), (10, -1), ROUGE)
    c.texte("P1 : un essai par mètre", (x1 + 0.2, -6.0), align=TextEntityAlignment.MIDDLE_LEFT, couleur=BLEU)
    c.texte("limon", (x1 + 0.2, (yma - H - ep_cf) / 2), align=TextEntityAlignment.MIDDLE_LEFT)
    c.texte("marne raide", (x1 + 0.2, -8.0), align=TextEntityAlignment.MIDDLE_LEFT)
    c.cote((x1 - 0.6, 0), (x1 - 0.6, haut), 0, angle=90, texte="6,00 libres")
    c.cote((x0, 0), (x0, -prof), -8, angle=90)
    c.cote((0.2, haut), (xs, haut), 5)
    c.coin_echelle = (x0, ybas - 0.7)
    c.enregistrer()


def a_plan_calepinage():
    A = DONNEES["A"]
    M = DONNEES["machine"]
    c = Croquis("a_plan_calepinage", 100)
    P = A["panneau"]
    nx, ny = 4, 2
    Lx, Ly = nx * P, ny * P
    c.rect(0, 0, Lx, Ly)
    for i in range(1, nx):
        c.ligne((i * P, 0), (i * P, Ly), "ARRET_COULAGE" if i == 2 else "JOINT_SCIE")
    for j in range(1, ny):
        c.ligne((0, j * P), (Lx, j * P), "JOINT_SCIE" if True else "ARRET_COULAGE")
    # bord de la bande 2 : arrêt de coulage horizontal sur la moitié droite (bandes coulées en deux temps)
    c.ligne((2 * P, P), (Lx, P), "ARRET_COULAGE")
    c.repere("arrêt de coulage (non conjugué)", (2 * P, 3.0), (8, 0))
    c.repere("joint scié conjugué", (P, Ly - 1.2), (-6, 8))
    d = A["d_ref"]
    a, b = M["entraxe_long"], M["entraxe_court"]

    def machine(x0, y0, etiquette, sx=1, sy=1):
        pts = [(x0, y0), (x0 + sx * a, y0), (x0, y0 + sy * b), (x0 + sx * a, y0 + sy * b)]
        c.polyligne([(x0 - sx * 0.25, y0 - sy * 0.25), (x0 + sx * (a + 0.25), y0 - sy * 0.25),
                     (x0 + sx * (a + 0.25), y0 + sy * (b + 0.25)), (x0 - sx * 0.25, y0 + sy * (b + 0.25))], "CHARGES", ferme=True)
        for (x, y) in pts:
            c.rect(x - 0.1, y - 0.1, 0.2, 0.2, "CHARGES")
        c.texte(etiquette, (x0 + sx * a / 2, y0 + sy * b / 2), align=TextEntityAlignment.MIDDLE_CENTER, couleur=ROUGE)

    machine(P / 2 - a / 2, P / 2 - b / 2, "M1")                  # partie courante, panneau 1
    machine(2 * P + d, P + d, "M2")                               # angle arrêt × arrêt (non conjugué)
    machine(2 * P - d, P + 2.0, "M3", sx=-1, sy=1)          # le long de l'arrêt de coulage vertical
    machine(P + d, P - d, "M2'", sx=1, sy=-1)                      # angle de joints sciés (3 angles adjacents)
    lx, ly = DONNEES["stockage"]["ilot"]
    c.rect(3 * P + 1.0, 0.8, lx, ly, "CHARGES")
    c.hachure([(3 * P + 1.0, 0.8), (3 * P + 1.0 + lx, 0.8), (3 * P + 1.0 + lx, 0.8 + ly), (3 * P + 1.0, 0.8 + ly)], "ANSI37", 1.0)
    c.texte("îlot de big-bags", (3 * P + 1.0 + lx / 2, 0.8 + ly + 0.3), align=TextEntityAlignment.BOTTOM_CENTER, couleur=ROUGE)
    for i in range(nx):
        c.cote((i * P, 0), ((i + 1) * P, 0), -8)
    c.cote((0, 0), (Lx, 0), -16)
    c.cote((Lx, 0), (Lx, P), 8, angle=90)
    c.cote((Lx, P), (Lx, Ly), 8, angle=90)
    c.coin_echelle = (0, -2.6)
    c.enregistrer()


def a_angle():
    A = DONNEES["A"]
    M = DONNEES["machine"]
    c = Croquis("a_angle", 20)
    Lsa, d = A["s"]["Lsa"], A["d_ref"]
    a, b = M["entraxe_long"], M["entraxe_court"]
    # l'angle étudié : sommet en (0, 0), panneau vers x > 0, y > 0 ; joints vers x < 0 et y < 0
    c.ligne((-0.4, 0), (2.2, 0), "ARRET_COULAGE")
    c.ligne((0, -0.4), (0, 1.5), "ARRET_COULAGE")
    c.arc((0, 0), Lsa, 0, 90, "CHARGES")
    c.ligne((0, 0), (Lsa * math.cos(math.radians(60)), Lsa * math.sin(math.radians(60))), "FIN")
    c.repere(f"Lsa = {nb(Lsa)} m", (Lsa * 0.6 * math.cos(math.radians(60)), Lsa * 0.6 * math.sin(math.radians(60))), (22, 4))
    for (x, y) in [(d, d), (d + a, d), (d, d + b), (d + a, d + b)]:
        c.rect(x - 0.1, y - 0.1, 0.2, 0.2, "CHARGES")
        c.fleche_charge(x, y, 6)
    c.ligne((0, 0), (d, d), "FIN")
    c.repere(f"d1 = {nb(A['d_ref'] * math.sqrt(2))} m", (d / 2, d / 2), (10, -8))
    c.texte("pied 1", (d + 0.12, d), align=TextEntityAlignment.MIDDLE_LEFT, couleur=ROUGE, decal=(2, 0))
    c.texte("secteur d'angle", (0.62, 0.12), align=TextEntityAlignment.LEFT, couleur=ROUGE)
    c.cote((0, 0), (d, 0), -8, unite="CM")
    c.cote((d, 0), (d + a, 0), -8)
    c.cote((0, 0), (0, d), -8, unite="CM", angle=90)
    c.cote((0, d), (0, d + b), -8, angle=90)
    c.repere("joints (arrêts de coulage ou joints sciés)", (1.6, 0), (6, -12))
    c.coin_echelle = (-0.4, -0.75)
    c.enregistrer()


def a_joints():
    """Trois coupes de joint, l'une sous l'autre : joint scié conjugué, arrêt de coulage, arrêt goujonné après coup."""
    A = DONNEES["A"]
    c = Croquis("a_joints", 10)
    H = A["H"]
    l = 0.60
    pas = H + 0.36          # espacement vertical des coupes
    for k, (titre, type_) in enumerate([("joint scié (retrait)", "scie"), ("arrêt de coulage (construction)", "arret"),
                                        ("arrêt goujonné après coup", "goujon")]):
        y0 = -k * pas
        def P(x, y):
            return (x, y0 + y)
        c.hachure([P(0, 0), P(2 * l, 0), P(2 * l, -H), P(0, -H)], "ANSI31", 0.5)
        c.rect(0, y0 - H, 2 * l, H)
        c.hachure([P(0, -H), P(2 * l, -H), P(2 * l, -H - 0.08), P(0, -H - 0.08)], "GRAVEL", 0.15)
        xm = l
        if type_ == "scie":
            c.rect(xm - 0.002, y0 - H / 3, 0.004, H / 3, "CONTOUR")
            c.ligne(P(xm, -H / 3), P(xm + 0.01, -H * 0.55), "FIN")
            c.ligne(P(xm + 0.01, -H * 0.55), P(xm - 0.008, -H * 0.8), "FIN")
            c.ligne(P(xm - 0.008, -H * 0.8), P(xm, -H), "FIN")
            c.ligne(P(0.02, -H * 0.72), P(2 * l - 0.02, -H * 0.72), "RENFORT")
            c.repere("trait de scie H/3", P(xm, -0.02), (8, 8))
            c.repere("fissure engrenée", P(xm + 0.01, -H * 0.55), (66, 2))
            c.repere("treillis soudé (tiers inférieur)", P(2 * l - 0.15, -H * 0.72), (24, -6), BLEU)
        else:
            c.ligne(P(xm, 0), P(xm, -H), "ARRET_COULAGE")
            if type_ == "arret":
                c.repere("face lisse : ne transmet rien", P(xm, -H * 0.3), (8, 8))
            if type_ == "goujon":
                c.rect(xm - 0.25, y0 - H / 2 - 0.0125, 0.5, 0.025, "RENFORT")
                c.rect(xm - 0.27, y0 - H / 2 - 0.03, 0.54, 0.06, "FIN")
                c.repere("goujon lisse, 3 par mètre, L = 50 cm", P(xm + 0.15, -H / 2), (54, 10), BLEU)
                c.repere("saignée, mortier de résine", P(xm + 0.26, -H / 2 - 0.03), (42, -8), BLEU)
        c.texte(titre, P(0, 0.06), align=TextEntityAlignment.BOTTOM_LEFT)
        c.cote(P(0, 0), P(0, -H), -6, unite="CM", angle=90)
    c.coin_echelle = (0, -2 * pas - H - 0.30)
    c.enregistrer()


# ==============================================================================================================
# Zone B — dalle sur poutres
# ==============================================================================================================
def b_coupe():
    B = DONNEES["B"]
    D = B["donnees"]
    c = Croquis("b_coupe", 50)
    h, bw, hp, e = D["h"], D["bw"], D["hp"], D["entraxe"]
    x = [0.0, e, 2 * e]
    xg, xd = -0.8, 2 * e + 0.8
    contour = [(xg, 0), (xd, 0), (xd, -h)]
    for xp in reversed(x):
        contour += [(xp + bw / 2, -h), (xp + bw / 2, -hp), (xp - bw / 2, -hp), (xp - bw / 2, -h)]
    contour += [(xg, -h)]
    c.polyligne(contour, ferme=True)
    c.hachure(contour, "ANSI31", 0.8)
    for xp in x:
        c.ligne((xp, 0.15), (xp, -hp - 0.15), "AXES")
    # largeur participante de la poutre centrale
    beff = B["poutre"]["beff"]["beff"]
    c.cote((e - beff / 2, 0), (e + beff / 2, 0), 18, texte=f"beff = {nb(beff)}")
    c.cote((0, 0), (e, 0), 8)
    c.cote((e, 0), (2 * e, 0), 8)
    c.cote((xd, 0), (xd, -h), 8, unite="CM", angle=90)
    c.cote((xd, 0), (xd + 0.0, -hp), 18, unite="CM", angle=90)
    # cotation continue sous les poutres : retombée, portée libre entre nus, retombée…
    for i, xp in enumerate(x):
        c.cote((xp - bw / 2, -hp), (xp + bw / 2, -hp), -12, unite="CM")
        if i < len(x) - 1:
            c.cote((xp + bw / 2, -hp), (x[i + 1] - bw / 2, -hp), -12, texte=f"{nb(e - bw, 2)} (portée libre)")
    # armatures schématiques
    for xp in x:
        for k in range(4):
            c.cercle((xp - 0.075 + k * 0.05, -hp + 0.05), 0.01, "RENFORT")
    c.ligne((xg + 0.05, -h + 0.03), (xd - 0.05, -h + 0.03), "RENFORT")
    c.repere(f"dalle : {D['desc_dalle']}", (0.35 * e, -h + 0.03), (4, -24), BLEU)
    c.repere(f"poutre : {D['desc_poutre']}, {D['desc_cadres']}", (2 * e + bw / 2 - 0.02, -hp + 0.05), (14, -6), BLEU)
    c.coin_echelle = (xg, -hp - 1.5)
    c.enregistrer()


def b_charge_concentree():
    B = DONNEES["B"]
    lc = B["conc"]["larg"]
    c = Croquis("b_charge_concentree", 50)
    L = B["L"]
    bp = DONNEES["machine"]["platine"]
    Lp = L / 2
    # plan de la bande de dalle entre deux poutres (portée L selon x)
    c.ligne((0, -1.6), (0, 1.6), "AXES")
    c.ligne((L, -1.6), (L, 1.6), "AXES")
    c.texte("appui (poutre)", (0, 1.7), align=TextEntityAlignment.BOTTOM_CENTER)
    c.texte("appui (poutre)", (L, 1.7), align=TextEntityAlignment.BOTTOM_CENTER)
    c.rect(Lp - bp / 2, -bp / 2, bp, bp, "CHARGES")
    c.rect(Lp - lc["bm"] / 2, -lc["bm"] / 2, lc["bm"], lc["bm"], "FIN")
    bem = lc["bem"]
    c.polyligne([(0, -lc["bm"] / 2), (Lp, -bem / 2), (L, -lc["bm"] / 2)], "CHARGES")
    c.polyligne([(0, lc["bm"] / 2), (Lp, bem / 2), (L, lc["bm"] / 2)], "CHARGES")
    c.cote((Lp + 0.9, -bem / 2), (Lp + 0.9, bem / 2), 0, angle=90, texte=f"bem ≤ {nb(bem)}")
    c.cote((Lp - lc["bm"] / 2, lc["bm"] / 2), (Lp + lc["bm"] / 2, lc["bm"] / 2), 24, texte=f"bm = {nb(lc['bm'])}")
    c.cote((0, -1.6), (Lp, -1.6), -6, texte=f"Lp = {nb(Lp)}")
    c.cote((0, -1.6), (L, -1.6), -14, texte=f"L = {nb(L)}")
    c.repere(f"platine {int(bp * 100)} × {int(bp * 100)} cm", (Lp - bp / 2, -bp / 2), (-14, -16), ROUGE)
    c.coin_echelle = (0, -2.6)
    c.enregistrer()


# ==============================================================================================================
# Zone C — poutrelles et hourdis
# ==============================================================================================================
# Poutrelle X114 : cotes du DTA KP1 n° 3.1/18-957_V4, page 46 (famille X110), en m depuis la sous-face
X110 = [(0.0475, 0), (0.0475, 0.034), (0.0215, 0.038), (0.0215, 0.094), (0.0265, 0.100), (0.0265, 0.114)]
X114_FILS = [(-0.025, 0.020), (0, 0.022), (0.025, 0.020), (0, 0.089)]


def poutrelle(c, x, bas, fils=True):
    """Coupe d'une poutrelle X114 : talon mince, âme, tête, et ses quatre fils."""
    pts = [(x + u, bas + v) for u, v in X110] + [(x - u, bas + v) for u, v in X110[::-1]]
    c.polyligne(pts, ferme=True)
    c.hachure(pts, "ANSI32", 0.25)
    if fils:
        for u, v in X114_FILS:
            c.cercle((x + u, bas + v), 0.003, "RENFORT")


def entrevous(c, x0, x1, hf, Ht, dz=lambda x: 0.0):
    """Entrevous entre deux poutrelles d'axes x0 et x1 : sa feuillure repose sur les talons et sa sous-face est au niveau de celle
    des poutrelles (forme schématique ; jeu de 4 mm avec l'âme, DTA p. 34). dz(x) : déplacement vertical, pour une déformée."""
    demi = [(0.0505, -Ht), (0.0505, -Ht + 0.034), (0.0255, -Ht + 0.038), (0.0255, -Ht + 0.060), (0.060, -hf)]
    pts = [(x0 + u, v) for u, v in demi] + [(x1 - u, v) for u, v in demi[::-1]]
    c.polyligne([(x, z + dz(x)) for x, z in pts], "FIN", ferme=True)


def c_coupe():
    Cz = DONNEES["C"]
    cat = Cz["catalogue"]
    c = Croquis("c_coupe", 10)
    chi, Ht, hf = cat["chi"], cat["Ht"], Cz["donnees"]["hf"]
    hh = Ht - hf
    n = 3
    xs = [k * chi for k in range(n)]
    xg, xd = -0.25, xs[-1] + 0.25
    # table de compression
    c.rect(xg, -hf, xd - xg, hf)
    c.hachure([(xg, 0), (xd, 0), (xd, -hf), (xg, -hf)], "ANSI31", 0.5)
    for xp in xs:
        poutrelle(c, xp, -Ht)
        c.ligne((xp, 0.05), (xp, -Ht - 0.05), "AXES")
    for k in range(n - 1):
        x0, x1 = xs[k], xs[k + 1]
        entrevous(c, x0, x1, hf, Ht)
        c.rect(x0 + 0.10, -hf - 0.03, x1 - x0 - 0.20, -(hh - 0.06), "FIN")
        c.texte("hourdis béton", ((x0 + x1) / 2, -hf - hh / 2), align=TextEntityAlignment.MIDDLE_CENTER)
    c.ligne((xg + 0.02, -hf / 2), (xd - 0.02, -hf / 2), "RENFORT")
    c.repere(f"table de compression {int(hf * 100)} cm, {Cz['donnees']['desc_table']}", (xs[-1] + 0.15, -hf / 2), (8, 10), BLEU)
    c.repere(f"poutrelle précontrainte {cat['fabricant']} {cat['poutrelle']}", (xs[-1] + 0.0475, -Ht + 0.02), (10, -8))
    c.cote((xs[0], -Ht), (xs[1], -Ht), -10, unite="CM")
    c.cote((xs[1], -Ht), (xs[2], -Ht), -10, unite="CM")
    c.cote((xd, 0), (xd, -hf), 6, unite="CM", angle=90)
    c.cote((xd, -hf), (xd, -Ht), 6, unite="CM", angle=90)
    c.cote((xd, 0), (xd, -Ht), 16, unite="CM", angle=90)
    # pied de machine posé entre deux poutrelles
    xm = xs[0] + chi / 2
    c.rect(xm - 0.10, 0, 0.20, 0.02, "CHARGES")
    c.fleche_charge(xm, 0.02, 8, texte="pied 20 kN")
    c.coin_echelle = (xg, -Ht - 0.20)
    c.enregistrer()


def c_renfort():
    Cz = DONNEES["C"]
    M = DONNEES["machine"]
    cat = Cz["catalogue"]
    c = Croquis("c_renfort", 50)
    L, chi = Cz["L"], cat["chi"]
    n = 10
    for k in range(n):
        y = k * chi
        c.ligne((0, y), (L, y), "FIN")
    c.ligne((0, -0.3), (0, (n - 1) * chi + 0.3))
    c.ligne((L, -0.3), (L, (n - 1) * chi + 0.3))
    c.texte("mur porteur", (0, (n - 1) * chi + 0.4), align=TextEntityAlignment.BOTTOM_CENTER)
    c.texte("mur porteur", (L, (n - 1) * chi + 0.4), align=TextEntityAlignment.BOTTOM_CENTER)
    a, b = M["entraxe_long"], M["entraxe_court"]
    x1, x2 = L / 2 - b / 2, L / 2 + b / 2
    yc = (n - 1) * chi / 2
    y1, y2 = yc - a / 2, yc + a / 2
    for (x, y) in [(x1, y1), (x2, y1), (x1, y2), (x2, y2)]:
        c.rect(x - 0.1, y - 0.1, 0.2, 0.2, "CHARGES")
    nrep = Cz["renfort"]["n_min"] or 9
    for x in (x1, x2):
        c.rect(x - 0.06, yc - (nrep - 1) * chi / 2 - 0.1, 0.12, (nrep - 1) * chi + 0.2, "RENFORT")
    c.repere(f"répartiteur : {nrep} poutrelles chargées", (x2 + 0.06, yc + (nrep - 1) * chi / 2 - 0.5), (30, 0), BLEU)
    for y in (y1, y2):
        c.ligne((0, y), (L, y), "RENFORT")
    c.repere("variante : poutre métallique sous plancher, de mur à mur", (L * 0.8, y1), (10, -10), BLEU)
    c.cote((0, -0.3), (L, -0.3), -8)
    c.cote((x1, (n - 1) * chi + 0.3), (x2, (n - 1) * chi + 0.3), 4)
    c.cote((-0.3, 0), (-0.3, chi), -6, unite="CM", angle=90)
    c.coin_echelle = (0, -1.6)
    c.enregistrer()


# ==============================================================================================================
# Carte des emplacements possibles d'une charge isolée (dallage 35 m × 15 m, joints selon le DTU 13.3)
# ==============================================================================================================
import sys as _sys
_sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as _C  # noqa: E402

ZONE_RGB = (246, 178, 178)     # remplissage des zones interdites
Q_CARTE = 30.0                 # charge par pied représentée sur les cartes (kN)


def _decoupe(poly, fen):
    """Sutherland-Hodgman : découpe le polygone poly par le rectangle fen = (x0, y0, x1, y1)."""
    x0, y0, x1, y1 = fen
    for dedans, inter in [(lambda q: q[0] >= x0, lambda a, b: (x0, a[1] + (b[1] - a[1]) * (x0 - a[0]) / (b[0] - a[0]))),
                          (lambda q: q[0] <= x1, lambda a, b: (x1, a[1] + (b[1] - a[1]) * (x1 - a[0]) / (b[0] - a[0]))),
                          (lambda q: q[1] >= y0, lambda a, b: (a[0] + (b[0] - a[0]) * (y0 - a[1]) / (b[1] - a[1]), y0)),
                          (lambda q: q[1] <= y1, lambda a, b: (a[0] + (b[0] - a[0]) * (y1 - a[1]) / (b[1] - a[1]), y1))]:
        sortie = []
        for i, b in enumerate(poly):
            a = poly[i - 1]
            if dedans(b):
                if not dedans(a):
                    sortie.append(inter(a, b))
                sortie.append(b)
            elif dedans(a):
                sortie.append(inter(a, b))
        poly = sortie
        if not poly:
            break
    return poly


def _zones(carte, cas, Q, fen):
    """Polygones des zones interdites à l'axe d'un pied de Q kN, pour le cas « conforme » ou « arrets_lisses »."""
    d = next(x for x in carte["distances"] if x["Q"] == Q)
    conj = carte["cas"][cas]
    cal = carte["calepinage"]
    xs = [i * cal["px"] for i in range(cal["nx"] + 1)]
    ys = [j * cal["py"] for j in range(cal["ny"] + 1)]
    tx, ty = carte["types_x"], carte["types_y"]
    polys = []
    for i in range(cal["nx"]):
        for j in range(cal["ny"]):
            xa, xb, ya, yb = xs[i], xs[i + 1], ys[j], ys[j + 1]
            # bandes le long des quatre bords du panneau
            for typ, rect in [(tx[i], lambda w: [(xa, ya), (xa + w, ya), (xa + w, yb), (xa, yb)]),
                              (tx[i + 1], lambda w: [(xb - w, ya), (xb, ya), (xb, yb), (xb - w, yb)]),
                              (ty[j], lambda w: [(xa, ya), (xb, ya), (xb, ya + w), (xa, ya + w)]),
                              (ty[j + 1], lambda w: [(xa, yb - w), (xb, yb - w), (xb, yb), (xa, yb)])]:
                w = d["bords"]["conjugué" if conj[typ] else "non conjugué"]
                if w > 0:
                    polys.append(rect(w))
            # quarts de disque aux quatre angles
            for (cx, cy, sx, sy, kv, kh) in [(xa, ya, 1, 1, i, j), (xb, ya, -1, 1, i + 1, j),
                                              (xa, yb, 1, -1, i, j + 1), (xb, yb, -1, -1, i + 1, j + 1)]:
                r = d["angles"][_C.angle_conjugue(conj[tx[kv]], conj[ty[kh]])]
                if r > 0:
                    polys.append([(cx, cy)] + [(cx + sx * r * math.cos(math.radians(a)), cy + sy * r * math.sin(math.radians(a)))
                                               for a in range(0, 91, 5)])
    return [q for q in (_decoupe(p, fen) for p in polys) if len(q) >= 3]


def _remplir(c, polys):
    for q in polys:
        h = c.msp.add_hatch(color=ROUGE, dxfattribs={"layer": "HACHURES"})
        h.rgb = ZONE_RGB
        h.paths.add_polyline_path([c.p(*a) for a in q], is_closed=True)


def _joints(c, carte, fen, cas=None):
    """Lignes de joints dans la fenêtre : bord (isolement), arrêts de coulage (traits forts), joints sciés (tiretés)."""
    cal = carte["calepinage"]
    x0, y0, x1, y1 = fen
    for i, typ in enumerate(carte["types_x"]):
        x = i * cal["px"]
        if x0 <= x <= x1:
            c.ligne((x, max(y0, 0)), (x, min(y1, cal["Y"])), {"P": "CONTOUR", "A": "ARRET_COULAGE", "R": "JOINT_SCIE"}[typ])
    for j, typ in enumerate(carte["types_y"]):
        y = j * cal["py"]
        if y0 <= y <= y1:
            c.ligne((max(x0, 0), y), (min(x1, cal["X"]), y), {"P": "CONTOUR", "A": "ARRET_COULAGE", "R": "JOINT_SCIE"}[typ])


FENETRE = (4.4, -0.8, 13.4, 6.3)      # détail : bord du dallage, un joint scié, un croisement d'arrêts


def a_carte_plan():
    carte = DONNEES["A"]["carte"]
    cal = carte["calepinage"]
    c = Croquis("a_carte_plan", 250)
    X, Y = cal["X"], cal["Y"]
    tout = (0, 0, X, Y)
    _remplir(c, _zones(carte, "arrets_lisses", Q_CARTE, tout))
    _joints(c, carte, tout)
    c.rect(0, 0, X, Y)
    fx0, fy0, fx1, fy1 = FENETRE
    c.polyligne([(fx0, max(fy0, -0.4)), (fx1, max(fy0, -0.4)), (fx1, fy1), (fx0, fy1)], "AXES", ferme=True)
    c.texte("détail", (fx1, fy1), align=TextEntityAlignment.BOTTOM_RIGHT, decal=(0, 1))
    c.repere("arrêt de coulage (X/3, Y/3)", (2 * cal["px"], Y - 1.2), (6, 10))
    c.repere("joint de retrait scié", (cal["px"], Y - 2.5), (-6, 12))
    c.repere("joint d'isolement (murs)", (X, Y - 3.0), (6, 6))
    for i in range(cal["nx"]):
        c.cote((i * cal["px"], 0), ((i + 1) * cal["px"], 0), -8)
    c.cote((0, 0), (X, 0), -16)
    for j in range(cal["ny"]):
        c.cote((0, j * cal["py"]), (0, (j + 1) * cal["py"]), -8, angle=90)
    c.cote((0, 0), (0, Y), -16, angle=90)
    c.coin_echelle = (0, -7.0)
    c.enregistrer()


def a_carte_detail(cas: str):
    carte = DONNEES["A"]["carte"]
    cal = carte["calepinage"]
    d = next(x for x in carte["distances"] if x["Q"] == Q_CARTE)
    conj = carte["cas"][cas]
    c = Croquis(f"a_carte_{cas}", 75)
    fen = FENETRE
    x0, y0, x1, y1 = fen
    vis = (x0, max(y0, 0), x1, y1)
    _remplir(c, _zones(carte, cas, Q_CARTE, vis))
    _joints(c, carte, fen)
    # mur (bord du dallage) figuré sous le dallage
    c.hachure([(x0, 0), (x1, 0), (x1, -0.25), (x0, -0.25)], "ANSI31", 1.5)
    c.ligne((x0, -0.25), (x1, -0.25), "FIN")
    c.texte("mur", (x1, -0.125), align=TextEntityAlignment.MIDDLE_RIGHT, decal=(-2, 0))
    # étiquette de chaque angle visible : ω et rayon interdit
    for i, tv in enumerate(carte["types_x"]):
        x = i * cal["px"]
        if not x0 < x < x1:
            continue
        for j, th in enumerate(carte["types_y"]):
            y = j * cal["py"]
            if not (y0 <= y <= y1):
                continue
            cle = _C.angle_conjugue(conj[tv], conj[th])
            om = _C.OMEGA_ANGLE[cle]
            r = d["angles"][cle]
            t = f"ω = {nb(om)} : r = {nb(r)} m" if r > 0.005 else f"ω = {nb(om)} : aucune zone"
            c.repere(t, (x + 0.05, y + 0.05), (6, 7 if y > 0 else 9), ROUGE if r > 0.005 else VERT)
    # largeur de bande d'un joint non conjugué (le long du mur, présente dans les deux cas)
    w = d["bords"]["non conjugué"]
    c.cote((x0 + 3.5, 0), (x0 + 3.5, w), 6, angle=90, unite="CM")
    c.texte(f"zone interdite à l'axe d'un pied de {nb(Q_CARTE, 0)} kN (platine 20 × 20 cm)", (x0, y1), align=TextEntityAlignment.BOTTOM_LEFT, decal=(0, 2))
    c.coin_echelle = (x0, -1.0)
    c.enregistrer()


# ==============================================================================================================
# Mécanismes : ce que fait chaque plancher sous la charge (déformées exagérées)
# ==============================================================================================================
def a_mecanisme():
    """Panneau de dallage bombé par le retrait différentiel : bords soulevés sur Lsb, charge de bord en console."""
    A = DONNEES["A"]
    s = A["s"]
    c = Croquis("a_mecanisme", 25)
    L, H, Lsb = 5.0, A["H"], s["Lsb"]
    k = 60.0                                     # exagération verticale du soulèvement
    def soul(x):
        d = min(x, L - x)
        return 0.0 if d >= Lsb else k * s["wsb"] * (1 - d / Lsb) ** 2
    xs = [L * i / 100 for i in range(101)]
    haut = [(x, soul(x)) for x in xs]
    bas = [(x, soul(x) - H) for x in xs[::-1]]
    c.hachure(haut + bas, "ANSI31", 1.0)
    c.polyligne(haut + bas, ferme=True)
    c.ligne((-0.4, -H), (L + 0.4, -H), "FIN")
    c.hachure([(-0.4, -H), (L + 0.4, -H), (L + 0.4, -H - 0.18), (-0.4, -H - 0.18)], "GRAVEL", 0.4)
    c.cote((0, -H - 0.18), (Lsb, -H - 0.18), -8, texte=f"Lsb = {nb(Lsb)}")
    c.cote((L - Lsb, -H - 0.18), (L, -H - 0.18), -8, texte=f"Lsb = {nb(Lsb)}")
    c.fleche_charge(L - 0.15, soul(L - 0.15), 12, "Q près du joint")
    c.repere("vide sous le bord soulevé (exagéré)", (0.25, soul(0.25) - H - 0.005), (40, 10))
    c.repere("partie courante : à plat sur le sol", (L / 2, 0), (-10, 14))
    c.repere("surface : sèche et se raccourcit plus", (L * 0.3, 0.0), (-6, 22))
    c.texte(f"soulèvement réel au bord : {nb(s['wsb'] * 1000, 1)} mm ; à l'angle : {nb(s['wsa'] * 1000, 1)} mm (hauteurs ×{int(k)})",
            (0, -H - 0.18), align=TextEntityAlignment.TOP_LEFT, couleur=GRIS, decal=(0, -18))
    c.coin_echelle = (0, -H - 1.0)
    c.enregistrer()


def b_mecanisme():
    """Poutre en té : table comprimée (bloc rectangulaire 0,8 x), aciers tendus, bras de levier z."""
    B = DONNEES["B"]
    b = B["donnees"]
    fp = B["poutre"]["flex"]
    beff = B["poutre"]["beff"]["beff"]
    c = Croquis("b_mecanisme", 25)
    h, bw, hp = b["h"], b["bw"], b["hp"]
    x0 = -beff / 2
    # section en té
    pts = [(x0, 0), (-x0, 0), (-x0, -h), (bw / 2, -h), (bw / 2, -hp), (-bw / 2, -hp), (-bw / 2, -h), (x0, -h)]
    c.polyligne(pts, ferme=True)
    # bloc comprimé 0,8 x (exagéré ×3 pour être lisible)
    yc = 0.8 * fp["x"] * 3
    c.hachure([(x0, 0), (-x0, 0), (-x0, -yc), (x0, -yc)], solide=ROUGE)
    c.repere(f"béton comprimé sur 0,8 x = {nb(0.8 * fp['x'] * 1000, 0)} mm (épaisseur ×3)", (x0 + 0.3, -yc / 2), (-6, 14), ROUGE)
    # aciers tendus
    ya = -b["d_poutre"]
    for i in range(4):
        c.cercle((-0.075 + 0.05 * i, ya), 0.012, "RENFORT")
    c.repere(f"{b['desc_poutre']} tendus : F = {nb(fp['F'], 0)} kN", (0.06, ya), (40, -4), BLEU)
    # bras de levier
    c.ligne((-x0 + 0.25, -yc / 2), (-x0 + 0.25, ya), "FIN")
    c.cote((-x0 + 0.1, -0.4 * fp["x"]), (-x0 + 0.1, ya), 16, angle=90, texte=f"z = {nb(fp['z'], 3)}")
    c.cote((x0, 0), (-x0, 0), 10, texte=f"beff = {nb(beff)}")
    c.texte(f"MRd = F × z = {nb(fp['F'], 0)} × {nb(fp['z'], 3)} = {nb(fp['MRd'], 0)} kN·m", (x0, -hp), align=TextEntityAlignment.TOP_LEFT, decal=(0, -10))
    c.coin_echelle = (x0, -hp - 0.45)
    c.enregistrer()


def c_mecanisme():
    """Plancher à poutrelles : un pied sur une poutrelle ; elle fléchit seule, ses voisines ne l'aident presque pas."""
    K = DONNEES["C"]["catalogue"]
    c = Croquis("c_mecanisme", 10)
    chi, ht, hf = K["chi"], K["Ht"], 0.04
    fl = [0.0, 0.045, 0.0]                       # flèche exagérée de la nervure chargée seulement
    for i in range(-1, 2):
        xc = i * chi
        dy = -fl[i + 1]
        poutrelle(c, xc, dy - ht)
    # dalle de compression continue, qui suit la flèche
    xs = [-1.5 * chi + 3 * chi * k / 60 for k in range(61)]
    def f(x):
        return -0.045 * max(0.0, 1 - abs(x) / chi) ** 1.5
    haut = [(x, f(x)) for x in xs]
    bas = [(x, f(x) - hf) for x in xs[::-1]]
    c.hachure(haut + bas, "ANSI31", 0.3)
    c.polyligne(haut + bas, ferme=True)
    for i in (-1, 0):
        xc = i * chi + chi / 2
        # l'entrevous suit les deux poutrelles qui le portent : sa sous-face reste au niveau des leurs
        entrevous(c, xc - chi / 2, xc + chi / 2, hf, ht, lambda x: -0.045 * (1 - abs(x) / chi))
        c.texte("entrevous", (xc, -0.0225 - (ht + hf) / 2), align=TextEntityAlignment.MIDDLE_CENTER, couleur=GRIS)
    c.fleche_charge(0, 0, 18, "pied de machine")
    c.repere("la poutrelle chargée fléchit seule (flèche exagérée)", (-0.0475, -0.045 - ht + 0.02), (-14, -12), ROUGE)
    c.repere("ses voisines restent presque droites", (chi + 0.0475, -ht + 0.02), (8, -18))
    c.repere(f"table de {int(hf * 100)} cm : elle ne répartit presque rien", (-chi, 0), (-6, 18))
    c.cote((0, -ht - 0.06), (chi, -ht - 0.06), -16, texte=f"{nb(chi * 100, 1)}", unite="CM")
    c.coin_echelle = (-1.5 * chi, -ht - 0.30)
    c.enregistrer()


def b_etai():
    """Renfort de la mezzanine : deux étais sous la poutre, îlot à cheval, massifs sur le limon."""
    MZ = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "mezzanine.json").read_text(encoding="utf-8"))["etai"]
    B, A = DONNEES["B"]["donnees"], DONNEES["A"]
    ly, Lp, h, hp = DONNEES["stockage"]["ilot"][1], B["Lp"], B["h"], B["hp"]
    zs = MZ["hea"]["L"]                                    # sous-face de la poutre ; dallage fini à 0
    H, hm, cm = A["H"], MZ["h"], MZ["cote"]
    c = Croquis("b_etai", 60)
    pot = 0.30
    c.rect(-pot / 2, 0, pot, zs)
    c.rect(Lp - pot / 2, 0, pot, zs)
    c.rect(-pot / 2, zs, Lp + pot, hp)
    c.ligne((-pot / 2, zs + hp - h), (Lp + pot / 2, zs + hp - h), "FIN")
    # dallage, ouvert au droit du massif
    xs = [MZ["x1"], MZ["x1"] + MZ["ecart"]]
    x0, x1 = xs[0] - cm / 2, xs[1] + cm / 2
    for a, b_ in ((-0.6, x0 - 0.02), (xs[0] + cm / 2 + 0.02, xs[1] - cm / 2 - 0.02), (x1 + 0.02, Lp + 0.6)):
        c.rect(a, -H, b_ - a, H)
        c.hachure([(a, -H), (b_, -H), (b_, 0), (a, 0)], "ANSI31", 0.6)
        c.ligne((a, -hm), (b_, -hm), "FIN")
    for x in xs:
        c.rect(x - cm / 2, -hm, cm, hm, "RENFORT")
    # étai et platines
    for x in xs:
        for s in (-0.07, 0.07):
            c.ligne((x + s, 0.02), (x + s, zs - 0.12), "RENFORT")
        c.rect(x - 0.13, 0, 0.26, 0.02, "RENFORT")
        c.rect(x - 0.13, zs - 0.12, 0.26, 0.12, "RENFORT")
    # arceaux de protection contre les chariots, un par étai ; le passage reste libre entre eux
    gd = MZ["garde"]
    for x in xs:
        c.polyligne([(x - gd, 0), (x - gd, 0.80), (x + gd, 0.80), (x + gd, 0)], "RENFORT")
        c.polyligne([(x - gd + 0.08, 0), (x - gd + 0.08, 0.72), (x + gd - 0.08, 0.72), (x + gd - 0.08, 0)], "RENFORT")
    c.cote((xs[0] + gd, 0.80), (xs[1] - gd, 0.80), 5, texte=f"passage {nb(MZ['passage'])}")
    # îlot
    c.rect(Lp / 2 - ly / 2, zs + hp, ly, 0.9, "CHARGES")
    c.ligne((Lp / 2 - ly / 2, zs + hp + 0.45), (Lp / 2 + ly / 2, zs + hp + 0.45), "CHARGES")
    c.texte("îlot : 2 niveaux de big-bags", (Lp / 2, zs + hp + 0.9), align=TextEntityAlignment.BOTTOM_CENTER, couleur=ROUGE, decal=(0, 1.5))
    c.repere(f"{MZ['hea']['nom']}, S235", (xs[1] + 0.07, 1.75), (50, 3), BLEU)
    c.repere("place du vérin, puis calage", (xs[1] + 0.13, zs - 0.06), (49, -4), BLEU)
    c.repere("arceau de protection", (xs[1] + gd, 0.60), (45, 5), BLEU)
    c.repere(f"deux massifs {nb(cm)} × {nb(cm)} m", (x1, -0.12), (43, 7), BLEU)
    c.repere("limon", (x0 - 0.6, -hm - 0.12), (-4, -3), GRIS)
    c.repere("couche de forme", (0.5, -(H + hm) / 2), (6, -13), GRIS)
    c.cote((0, zs + hp), (Lp, zs + hp), 26, texte=nb(Lp))
    c.cote((0, zs), (xs[0], zs), -8)
    c.cote((xs[0], zs), (xs[1], zs), -8)
    c.cote((-pot / 2, 0), (-pot / 2, zs), -8, angle=90)
    c.cote((x1 - cm, -hm), (x1, -hm), -8)
    c.coin_echelle = (-0.6, -hm - 1.0)
    c.enregistrer()


def c_descente():
    """Coupe du mur porteur dans son plan : deux profilés, sommiers, diffusion à 60°, semelle filante."""
    Mu = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "etats_ac.json").read_text(encoding="utf-8"))["C"]["mur"]
    h, e = Mu["hyp"]["h"], DONNEES["machine"]["entraxe_long"]
    c = Croquis("c_descente", 60)
    x0, x1 = -2.4, e + 2.4
    c.ligne((x0, 0), (x0, h)); c.ligne((x1, 0), (x1, h))
    c.ligne((x0, h), (x1, h)); c.ligne((x0, 0), (x1, 0))
    c.rect(x0, -0.30, x1 - x0, 0.30)
    c.hachure([(x0, -0.30), (x1, -0.30), (x1, 0), (x0, 0)], "ANSI31", 0.8)
    so = Mu["local"]["sommier"]
    for x in (0.0, e):
        c.rect(x - so["L"] / 2, h - so["h"], so["L"], so["h"], "RENFORT")
        c.rect(x - 0.15, h, 0.30, 0.30, "RENFORT")
        c.ligne((x, h + 1.0), (x, h + 0.38), "CHARGES")
        c.polyligne([(x - 0.06, h + 0.50), (x, h + 0.36), (x + 0.06, h + 0.50)], "CHARGES", ferme=True)
        c.texte(f"{nb(Mu['local']['R_k'], 1)} kN", (x, h + 0.75), align=TextEntityAlignment.MIDDLE_RIGHT if x == 0 else TextEntityAlignment.MIDDLE_LEFT, couleur=ROUGE, decal=(-2 if x == 0 else 2, 0))
    k = h / math.tan(math.radians(60))
    for a, s in ((-0.15, -1), (e + 0.15, 1)):                     # étalement jusqu'à mi-hauteur (EC6, 6.1.3), puis largeur constante
        c.ligne((a, h), (a + s * k / 2, h / 2), "JOINT_SCIE")
        c.ligne((a + s * k / 2, h / 2), (a + s * k / 2, 0), "JOINT_SCIE")
    for a, s in ((0.15, 1), (e - 0.15, -1)):
        c.ligne((a, h), (a + s * k / 2, h / 2), "JOINT_SCIE")
    c.texte("zones qui se recouvrent", (e / 2, 0.95), align=TextEntityAlignment.MIDDLE_CENTER, couleur=GRIS)
    c.repere("profilé sur sa cale", (e + 0.15, h + 0.2), (8, 5), BLEU)
    c.repere("sommier", (e + so["L"] / 2, h - so["h"] / 2), (10, -5), BLEU)
    c.cote((0, h), (e, h), 24)
    c.cote((-0.15 - k / 2, -0.30), (e + 0.15 + k / 2, -0.30), -8)
    c.cote((x0, 0), (x0, h), -8, angle=90)
    c.texte("limon", (x0 + 0.1, -0.30), align=TextEntityAlignment.TOP_LEFT, couleur=GRIS, decal=(0, -1.5))
    c.coin_echelle = (x1 - 1.2, -1.25)
    c.enregistrer()


def b_poteaux():
    """Plan des dix poteaux de la mezzanine : charge en pied (service) aujourd'hui et dans l'état renforcé."""
    PT = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "poteaux.json").read_text(encoding="utf-8"))
    B, M, S = DONNEES["B"]["donnees"], DONNEES["machine"], DONNEES["stockage"]
    e, Lp, bw = B["entraxe"], B["Lp"], B["bw"]
    c = Croquis("b_poteaux", 100)
    c.rect(-0.15, -0.15, 4 * e + 0.3, Lp + 0.3)
    for i in range(5):
        for s in (-bw / 2, bw / 2):
            c.ligne((i * e + s, 0.15), (i * e + s, Lp - 0.15), "JOINT_SCIE")
    avant, apres = PT["etats"]["present"], PT["etats"]["projete"]
    for a, p in zip(avant, apres):
        x, y = (a["axe"] - 1) * e, 0.0 if a["file"] == "sud" else Lp
        d = 0.15
        c.hachure([(x - d, y - d), (x + d, y - d), (x + d, y + d), (x - d, y + d)], solide=7)
        t = f"{a['Nk']:.0f} > {p['Nk']:.0f} kN"
        pc = round((p["rapport"] - 1) * 100)
        coul = ROUGE if pc > 5 else None
        sud = a["file"] == "sud"
        c.texte(t, (x, y), align=TextEntityAlignment.TOP_CENTER if sud else TextEntityAlignment.BOTTOM_CENTER, couleur=coul, decal=(0, -4 if sud else 8))
        c.texte(f"{'+' if pc > 0 else '-' if pc < 0 else ''}{abs(pc)} %", (x, y), align=TextEntityAlignment.TOP_CENTER if sud else TextEntityAlignment.BOTTOM_CENTER, couleur=coul, decal=(0, -8 if sud else 4))
    # presse sur châssis, travée 1 ; îlot à cheval sur l'axe 4, étai
    for s in (-1, 1):
        y = Lp / 2 + s * M["entraxe_long"] / 2
        c.rect(0, y - 0.08, e, 0.16, "RENFORT")
        for u in (-1, 1):
            c.rect(e / 2 + u * M["entraxe_court"] / 2 - 0.1, y - 0.1, 0.2, 0.2, "CHARGES")
    c.texte("presse", (e / 2, Lp / 2), align=TextEntityAlignment.MIDDLE_CENTER, couleur=ROUGE)
    c.texte("châssis", (e / 2, Lp / 2 + 1.05), align=TextEntityAlignment.BOTTOM_CENTER, couleur=BLEU)
    lx, ly = S["ilot"]
    c.rect(3 * e - lx / 2, Lp / 2 - ly / 2, lx, ly, "CHARGES")
    c.texte("îlot", (3 * e - 0.7, Lp / 2 + 0.9), align=TextEntityAlignment.MIDDLE_CENTER, couleur=ROUGE)
    for s in (-1.25, 1.25):
        c.rect(3 * e - 0.12, Lp / 2 + s - 0.12, 0.24, 0.24, "RENFORT")
    c.texte("2 étais", (3 * e + 0.7, Lp / 2), align=TextEntityAlignment.MIDDLE_CENTER, couleur=BLEU)
    c.texte("1,0 kN/m² au plus", (1.5 * e, 1.4), align=TextEntityAlignment.MIDDLE_CENTER, couleur=GRIS)
    c.texte("2,5 kN/m²", (2.5 * e, 1.4), align=TextEntityAlignment.MIDDLE_CENTER, couleur=GRIS)
    for i in range(5):
        c.texte(str(i + 1), (i * e, Lp), align=TextEntityAlignment.BOTTOM_CENTER, couleur=GRIS, decal=(0, 13))
    c.coin_echelle = (4 * e - 1.6, -1.75)
    c.enregistrer()


def d_bois():
    """Poutre en bois sur deux murs : portée, appuis, charge de la bande, et sa coupe (bois.json)."""
    b = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "bois.json").read_text(encoding="utf-8"))["donnees"]
    c = Croquis("d_bois", 50)
    L, h, la, bw = b["L"], b["h"], b["la"], b["b"]
    c.rect(-la, 0, L + 2 * la, h)
    for x0, sens in ((0, -1), (L, 1)):
        pts = [(x0, 0), (x0 + sens * 0.4, 0), (x0 + sens * 0.4, -0.5), (x0, -0.5)]
        c.polyligne(pts, ferme=True)
        c.hachure(pts, "ANSI31", 0.5)
    c.rect(-la, h + 0.03, L + 2 * la, 0.22, "CHARGES")
    for i in range(11):
        c.fleche_charge(L * i / 10, h + 0.03, 4)
    c.texte(f"bande de {nb(b['e'], 1)} m : g = {nb(b['g'], 1)} et q = {nb(b['q'], 1)} kN/m²", (L / 2, h + 0.25), align=TextEntityAlignment.BOTTOM_CENTER, couleur=ROUGE, decal=(0, 1))
    c.cote((0, 0), (L, 0), -8, texte=f"L = {nb(L)} m")
    c.repere(f"appui de {nb(la * 100, 0)} cm", (L + la / 2, 0), (12, -26))
    xs = L + 1.2
    c.rect(xs, 0, bw, h)
    c.hachure([(xs, 0), (xs + bw, 0), (xs + bw, h), (xs, h)], "ANSI31", 0.3, solide=None)
    c.cote((xs, 0), (xs + bw, 0), -8, unite="CM", texte=f"{nb(bw * 100, 0)}")
    c.cote((xs + bw, 0), (xs + bw, h), 8, unite="CM", angle=90, texte=f"{nb(h * 100, 0)}")
    c.coin_echelle = (-la, -1.5)
    c.enregistrer()


def main():
    if fonts.find_font_face("isocpeur.ttf").filename.lower() != "isocpeur.ttf":
        fonts.build_system_font_cache()   # police installée depuis le dernier passage ?
    print("Croquis :")
    for f in (a_coupe_forage, a_sondage_pressio, a_plan_calepinage, a_angle, a_joints, b_poteaux, c_descente, b_coupe, b_charge_concentree, c_coupe, c_renfort,
              a_carte_plan, a_mecanisme, b_mecanisme, c_mecanisme, b_etai, d_bois):
        f()
    for cas in ("conforme", "arrets_lisses"):
        a_carte_detail(cas)


if __name__ == "__main__":
    main()
