"""atelier_3d.py — maquette FreeCAD de l'atelier de la Combe et vues en perspective. À lancer PAR FreeCAD (recette
« just maquette »), qui s'ouvre quelques secondes puis se ferme : les vues ont besoin de sa fenêtre 3D.
Lit donnees/atelier.json ; écrit livrables/Atelier_Combe.FCStd et .step, et images/vues3d/*.png. Variable d'environnement
PROJET : dossier guide-planchers. Le compte rendu (ou l'erreur) est écrit dans images/vues3d/journal.txt."""
import json
import os
import traceback

import FreeCAD as App
import FreeCADGui as Gui
import Part
from PySide import QtCore

PROJET = os.environ["PROJET"]
G = json.load(open(PROJET + "/travail/guide/donnees/atelier.json", encoding="utf-8"))
VUES = PROJET + "/travail/guide/images/vues3d"
A, B, C, EQ, PA = G["A"], G["B"], G["C"], G["equipements"], G["parcelle"]
V = App.Vector
BETON, ENDUIT, ACIER, TOIT = (.80, .80, .78), (.93, .90, .83), (.35, .42, .50), (.55, .60, .63)


def bo(x0, y0, z0, x1, y1, z1):
    return Part.makeBox((x1 - x0) * 1000, (y1 - y0) * 1000, (z1 - z0) * 1000, V(x0 * 1000, y0 * 1000, z0 * 1000))


def prisme(pts, vec):
    p = [V(*[c * 1000 for c in q]) for q in pts]
    return Part.Face(Part.makePolygon(p + [p[0]])).extrude(V(*[c * 1000 for c in vec]))


class Maquette:
    def __init__(self, doc):
        self.doc, self.groupes = doc, {}

    def add(self, groupe, nom, forme, couleur, transp=0):
        if groupe not in self.groupes:
            self.groupes[groupe] = self.doc.addObject("App::DocumentObjectGroup", groupe)
        o = self.doc.addObject("Part::Feature", nom)
        o.Shape = forme
        self.groupes[groupe].addObject(o)
        v = o.ViewObject
        v.ShapeColor, v.LineColor, v.LineWidth, v.Transparency, v.DisplayMode = couleur, (.15, .15, .15), 1.0, transp, "Flat Lines"
        return o


def construire(doc):
    m = Maquette(doc)
    t, X, Y, eg, fa = A["t"], A["X"], A["Y"], A["egout"], A["faitage"]
    # --- terrain
    r = PA["route"]
    m.add("Site", "terrain", bo(PA["x0"], PA["y0"], -.35, PA["x1"], PA["y1"], -.20), (.72, .80, .62))
    m.add("Site", "cour", bo(-6, PA["y0"], -.20, 32, -t, -.05), (.70, .70, .70))
    m.add("Site", "route", bo(PA["x0"], PA["y0"] - r, -.35, PA["x1"], PA["y0"], -.22), (.45, .45, .47))
    # --- zone A : panneaux de dallage séparés par leurs joints (traits)
    p = A["p"]
    for i in range(4):
        for j in range(2):
            m.add("A_hall", f"panneau_{i + 1}{j + 1}", bo(i * p, j * p, -A["H"], (i + 1) * p, (j + 1) * p, 0), BETON)
    P, Pp, Ps = A["portail"], A["porte"], A["passage"]
    sud = bo(-t, -t, -.2, X + t, 0, eg)
    for q in (P, Pp):
        sud = sud.cut(bo(q["x"], -1, 0, q["x"] + q["l"], 1, q["h"]))
    for q in A["baies"]:
        sud = sud.cut(bo(q["x"], -1, q["z"], q["x"] + q["l"], 1, q["z"] + q["h"]))
        m.add("A_hall", "vitrage", bo(q["x"], -.12, q["z"], q["x"] + q["l"], -.08, q["z"] + q["h"]), (.55, .75, .88), 40)
    m.add("A_hall", "mur_sud", sud.removeSplitter(), ENDUIT)
    m.add("A_hall", "portail", bo(P["x"], -.12, P["h"] - .5, P["x"] + P["l"], -.08, P["h"]), ACIER)
    m.add("A_hall", "porte", bo(Pp["x"], -.12, 0, Pp["x"] + Pp["l"], -.08, Pp["h"]), ACIER)
    nord = bo(-t, Y, -.2, X + t, Y + t, eg).cut(bo(B["x0"], Y - 1, 0, B["x1"], Y + 1, B["h_mur"]))
    m.add("A_hall", "mur_nord", nord, ENDUIT)
    pignon = lambda x: prisme([(x, -t, -.2), (x, Y + t, -.2), (x, Y + t, eg), (x, Y / 2, fa), (x, -t, eg)], (t, 0, 0))
    m.add("A_hall", "pignon_ouest", pignon(-t), ENDUIT)
    m.add("A_hall", "pignon_est", pignon(X).cut(bo(X - 1, Ps["y"], 0, X + 1, Ps["y"] + Ps["l"], Ps["h"])), ENDUIT)
    pente = (fa - eg) / (Y / 2 + t)
    for s, y0 in ((1, -t - .3), (-1, Y + t + .3)):
        z0 = fa - pente * (Y / 2 - y0 if s > 0 else y0 - Y / 2)
        m.add("Toitures", "toit_hall", prisme([(-t - .3, y0, z0 + .02), (-t - .3, Y / 2, fa + .02), (-t - .3, Y / 2, fa + .14), (-t - .3, y0, z0 + .14)], (X + 2 * t + .3, 0, 0)), TOIT)
    for x in (p, 2 * p, 3 * p):                      # arbalétriers
        m.add("Toitures", "ferme", prisme([(x - .1, 0, eg - .35), (x - .1, Y / 2, fa - .35), (x - .1, Y, eg - .35), (x - .1, Y, eg - .05), (x - .1, Y / 2, fa - .05), (x - .1, 0, eg - .05)], (.2, 0, 0)), ACIER)
    # --- zone B
    x0, x1, y0, y1, yn, z = B["x0"], B["x1"], B["y0"], B["y1"], B["yn"], B["z"]
    m.add("B_mezzanine", "sol_rdc", bo(x0, Y, -.15, x1, yn, 0), BETON)
    m.add("B_mezzanine", "dalle", bo(x0, y0 - .15, z - B["h"], x1, yn, z), (.86, .84, .78))
    for k, x in enumerate(B["axes"]):
        m.add("B_mezzanine", f"poutre_{k + 1}", bo(x - B["bw"] / 2, y0, z - B["hp"], x + B["bw"] / 2, y1, z - B["h"]), (.78, .76, .70))
        for y in (y0, y1):
            d = B["pot"] / 2
            m.add("B_mezzanine", f"poteau_{k + 1}", bo(x - d, y - d, 0, x + d, y + d, z - B["h"]), (.74, .72, .66))
    h = B["h_mur"]
    m.add("B_mezzanine", "mur_b_ouest", bo(x0 - t, Y + t, -.2, x0, yn + t, h), ENDUIT)
    m.add("B_mezzanine", "mur_b_est", bo(x1, Y + t, -.2, x1 + t, yn + t, h), ENDUIT)
    nb = bo(x0, yn, -.2, x1, yn + t, h)
    for x in B["axes"][:-1]:
        nb = nb.cut(bo(x + .8, yn - 1, z + 1, x + 2.2, yn + 1, z + 2))
        m.add("B_mezzanine", "vitrage", bo(x + .8, yn + .08, z + 1, x + 2.2, yn + .12, z + 2), (.55, .75, .88), 40)
    m.add("B_mezzanine", "mur_b_nord", nb, ENDUIT)
    m.add("Toitures", "toit_b", bo(x0 - t - .2, Y + t, h, x1 + t + .2, yn + t + .2, h + .2), TOIT)
    es = B["escalier"]
    gc = []
    def garde(a, b_, z0, z1):                       # garde-corps : deux lisses et des montants
        n = max(1, round(((b_[0] - a[0]) ** 2 + (b_[1] - a[1]) ** 2) ** .5 / 1.2))
        for k in range(n + 1):
            f = k / n
            x, y, zz = a[0] + f * (b_[0] - a[0]), a[1] + f * (b_[1] - a[1]), z0 + f * (z1 - z0)
            gc.append(Part.makeCylinder(20, B["garde"] * 1000, V(x * 1000, y * 1000, zz * 1000)))
        for dz in (.5, B["garde"]):
            q0, q1 = V(a[0] * 1000, a[1] * 1000, (z0 + dz) * 1000), V(b_[0] * 1000, b_[1] * 1000, (z1 + dz) * 1000)
            gc.append(Part.makeCylinder(22, (q1 - q0).Length, q0, q1 - q0))
    yb = y0 - .12
    garde((x0 + .05, yb), (es["x_palier"], yb), z, z)
    marches, dz = [], z / es["n"]
    for k in range(es["n"] - 1):
        x = es["x_haut"] + (es["n"] - 2 - k) * es["giron"]
        marches.append(bo(x, es["y"], (k + 1) * dz - .05, x + es["giron"] + .02, es["y"] + es["l"], (k + 1) * dz))
    xb = es["x_haut"] + (es["n"] - 1) * es["giron"]
    for y in (es["y"], es["y"] + es["l"] - .04):
        marches.append(prisme([(xb, y, 0), (xb - .3, y, 0), (es["x_haut"], y, z - .30), (es["x_haut"], y, z), (xb, y, .18)], (0, .04, 0)))
    m.add("B_mezzanine", "palier", bo(es["x_palier"], es["y"], z - .12, es["x_haut"], y0 - .15, z), ACIER)
    m.add("B_mezzanine", "pied_palier", bo(es["x_palier"], es["y"], 0, es["x_palier"] + .1, es["y"] + .1, z - .12), ACIER)
    m.add("B_mezzanine", "escalier", Part.makeCompound(marches), ACIER)
    garde((xb, es["y"]), (es["x_haut"], es["y"]), .1, z)
    garde((es["x_haut"], es["y"]), (es["x_palier"], es["y"]), z, z)
    garde((es["x_palier"], es["y"]), (es["x_palier"], yb), z, z)
    m.add("B_mezzanine", "garde_corps", Part.makeCompound(gc), (.85, .65, .10))
    # --- zone C
    xa, xz, h = X + t, C["x1"] + t / 2, C["h_mur"]
    m.add("C_bureaux", "sol_rdc_c", bo(xa, 0, -.15, xz - t, Y, 0), BETON)
    est = bo(xz - t, -t, -.2, xz, Y + t, h)
    trous = [(q["y"], q["y"] + q["l"], q["z"], q["z"] + q["h"]) for q in C["baies"]]
    for a, b_, za, zb in trous:
        est = est.cut(bo(xz - 1, a, za, xz + 1, b_, zb))
        m.add("C_bureaux", "vitrage", bo(xz - .12, a, za, xz - .08, b_, zb), (.55, .75, .88), 40)
    q = C["porte"]
    est = est.cut(bo(xz - 1, q["y"], 0, xz + 1, q["y"] + q["l"], q["h"]))
    m.add("C_bureaux", "porte_c", bo(xz - .12, q["y"], 0, xz - .08, q["y"] + q["l"], q["h"]), ACIER)
    m.add("C_bureaux", "mur_est", est, (.90, .84, .76))
    sud = bo(xa, -t, -.2, xz - t, 0, h)
    for z0 in (.9, 3.9):
        sud = sud.cut(bo(xa + 1.6, -1, z0, xa + 3.2, 1, z0 + 1.2))
        m.add("C_bureaux", "vitrage", bo(xa + 1.6, -.12, z0, xa + 3.2, -.08, z0 + 1.2), (.55, .75, .88), 40)
    m.add("C_bureaux", "mur_sud_c", sud, (.90, .84, .76))
    m.add("C_bureaux", "mur_nord_c", bo(xa, Y, -.2, xz - t, Y + t, h), (.90, .84, .76))
    for k, y in enumerate(C["nerv"]):
        m.add("C_bureaux", f"poutrelle_{k + 1}", bo(xa, y - .06, C["z"] - C["Ht"], xz - t, y + .06, C["z"] - .04), (.70, .62, .55))
    m.add("C_bureaux", "table", bo(xa, 0, C["z"] - .04, xz - t, C["y_dalle"], C["z"]), (.86, .80, .72))
    e, ms = C["escalier"], []
    for k in range(e["n"] - 1):
        x = e["x_bas"] - (k + 1) * e["giron"]
        ms.append(bo(x, e["y"], (k + 1) * C["z"] / e["n"] - .15, x + e["giron"], e["y"] + e["l"], (k + 1) * C["z"] / e["n"]))
    m.add("C_bureaux", "escalier_c", Part.makeCompound(ms), BETON)
    m.add("Toitures", "toit_c", bo(xa, -t - .2, h, xz + .2, Y + t + .2, h + .2), TOIT)
    # --- équipements projetés
    q = EQ["presse"]
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y, d = q["x"] + sx * q["a"] / 2, q["y"] + sy * q["b"] / 2, q["platine"] / 2
            m.add("Equipements", "pied", bo(x - d, y - d, 0, x + d, y + d, .02).fuse(bo(x - .06, y - .06, .02, x + .06, y + .06, .5)), (.75, .15, .12))
    m.add("Equipements", "presse", bo(q["x"] - .95, q["y"] - .65, .5, q["x"] + .95, q["y"] + .65, 1.1).fuse(bo(q["x"] - .7, q["y"] - .5, 1.1, q["x"] + .5, q["y"] + .5, 2.4)), (.80, .22, .17))
    q = EQ["ilot"]
    lx, ly = q["palette"]
    for n in range(q["niveaux"]):
        for i in range(round(q["lx"] / lx)):
            for j in range(round(q["ly"] / ly)):
                x, y, zz = q["x"] + i * lx, q["y"] + j * ly, n * 1.25
                m.add("Equipements", "palette", bo(x + .03, y + .03, zz, x + lx - .03, y + ly - .03, zz + .14), (.72, .55, .33))
                s = bo(x + .10, y + .06, zz + .14, x + lx - .10, y + ly - .06, zz + 1.22)
                m.add("Equipements", "big_bag", s.makeFillet(120, s.Edges), (.95, .95, .92))
    doc.recompute()
    return m


def vue(v, nom, oeil, cible, angle, taille=(1800, 1010)):
    from math import radians
    from pivy import coin
    v.setCameraType("Perspective")
    cam = v.getCameraNode()
    cam.position.setValue(*[c * 1000 for c in oeil])
    cam.pointAt(coin.SbVec3f(*[c * 1000 for c in cible]), coin.SbVec3f(0, 0, 1))
    cam.heightAngle.setValue(radians(angle))
    cam.nearDistance.setValue(200)
    cam.farDistance.setValue(120000)
    cam.focalDistance.setValue(sum((a - b) ** 2 for a, b in zip(oeil, cible)) ** .5 * 1000)
    Gui.updateGui()                                 # la vue recalcule ses plans de coupe avant la capture
    v.saveImage(f"{VUES}/{nom}.png", *taille, "White")


def go():
    os.makedirs(VUES, exist_ok=True)
    try:
        # cube de navigation masqué pour cette session seulement : os._exit quitte sans enregistrer les préférences
        App.ParamGet("User parameter:BaseApp/Preferences/View").SetBool("ShowNaviCube", False)
        App.ParamGet("User parameter:BaseApp/Preferences/NaviCube").SetBool("ShowNaviCube", False)
        doc = App.newDocument("Atelier_Combe")
        m = construire(doc)
        v = Gui.ActiveDocument.ActiveView
        v.setCameraType("Perspective")
        v.fitAll()
        Gui.updateGui()
        v.setAxisCross(False)
        vue(v, "exterieur", (-9, -27, 11), (11.8, 3.5, 2.0), 33)
        vue(v, "interieur", (19.7, 5.3, 2.7), (7.0, 6.6, 1.7), 60)
        # écorché : toitures et façade sud masquées
        ote = m.groupes["Toitures"].Group + [o for gr in ("A_hall", "C_bureaux") for o in m.groupes[gr].Group
                                             if o.Shape.BoundBox.YMax <= 1 and not o.Name.startswith(("panneau", "sol"))]
        for o in ote:
            o.ViewObject.Visibility = False
        vue(v, "ecorche", (7, -21, 21), (12.4, 7.6, 0.4), 34)
        for o in ote:
            o.ViewObject.Visibility = True
        doc.saveAs(PROJET + "/livrables/Atelier_Combe.FCStd")
        objets = [o for gr in m.groupes.values() for o in gr.Group]
        Part.export(objets, PROJET + "/livrables/Atelier_Combe.step")
        faux = [o.Name for o in objets if not o.Shape.isValid()]
        msg = f"OK FreeCAD {'.'.join(App.Version()[:3])} : {len(objets)} objets, formes invalides : {faux or 'aucune'}"
    except Exception:
        msg = "ERREUR\n" + traceback.format_exc()
    open(VUES + "/journal.txt", "w", encoding="utf-8").write(msg + "\n")
    os._exit(0)


QtCore.QTimer.singleShot(1200, go)
