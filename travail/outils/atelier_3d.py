#! python3
"""atelier_3d.py — maquette Rhino de l'atelier de la Combe et vues en perspective. À lancer PAR Rhino (recette « just maquette »),
qui s'ouvre une minute au plus puis se ferme : les vues ont besoin de sa fenêtre 3D.
Lit donnees/atelier.json ; écrit livrables/Atelier_Combe.3dm et .step, et images/vues3d/*.png (mode d'affichage « Concept »).
Variable d'environnement PROJET : dossier du projet. Le compte rendu (ou l'erreur) est écrit dans images/vues3d/journal.txt."""
import json
import os
import traceback

import Rhino
import System.Drawing as SD
from Rhino.Geometry import BlendType, Box, Brep, Circle, Cylinder, Interval, Plane, Point3d, PolylineCurve, RailType, Surface, Vector3d

PROJET = os.environ["PROJET"]
G = json.load(open(PROJET + "/travail/guide_calcul_plancher/donnees/atelier.json", encoding="utf-8"))
VUES = PROJET + "/travail/guide_calcul_plancher/images/vues3d"
A, B, C, EQ, PA = G["A"], G["B"], G["C"], G["equipements"], G["parcelle"]
TOL = 1e-4                                          # modèle en mètres
BETON, ENDUIT, ACIER, TOIT = (.80, .80, .78), (.93, .90, .83), (.35, .42, .50), (.55, .60, .63)


def bo(x0, y0, z0, x1, y1, z1):
    return Box(Plane.WorldXY, Interval(x0, x1), Interval(y0, y1), Interval(z0, z1)).ToBrep()


def prisme(pts, vec):
    c = PolylineCurve([Point3d(*q) for q in [*pts, pts[0]]])
    b = Brep.CreateFromSurface(Surface.CreateExtrusion(c, Vector3d(*vec))).CapPlanarHoles(TOL)
    b.Faces.SplitKinkyFaces()
    if b.SolidOrientation == Rhino.Geometry.BrepSolidOrientation.Inward:
        b.Flip()
    return b


def tube(p, q, r):
    v = Point3d(*q) - Point3d(*p)
    return Cylinder(Circle(Plane(Point3d(*p), v), r), v.Length).ToBrep(True, True)


def moins(b, outil):
    r = Brep.CreateBooleanDifference(b, outil, TOL)
    if r is None or len(r) != 1:
        raise ValueError("découpe impossible")
    return r[0]


def plus(a, b):
    r = Brep.CreateBooleanUnion([a, b], TOL)
    if r is None or len(r) != 1:
        raise ValueError("réunion impossible")
    r[0].MergeCoplanarFaces(TOL)
    return r[0]


def arrondi(b, r):
    n = b.Edges.Count
    return Brep.CreateFilletEdges(b, range(n), [r] * n, [r] * n, BlendType.Fillet, RailType.RollingBall, TOL)[0]


class Maquette:
    def __init__(self, doc):
        self.doc, self.groupes, self.calques = doc, {}, {}

    def add(self, groupe, nom, forme, couleur, transp=0):
        if groupe not in self.groupes:
            self.groupes[groupe] = []
            self.calques[groupe] = self.doc.Layers.Add(groupe, SD.Color.Black)
        m = Rhino.DocObjects.Material()
        c = SD.Color.FromArgb(*[round(255 * x) for x in couleur])
        m.DiffuseColor, m.Transparency, m.Name = c, transp / 100, nom
        a = Rhino.DocObjects.ObjectAttributes()
        a.LayerIndex, a.Name, a.ObjectColor, a.ColorSource = self.calques[groupe], nom, c, Rhino.DocObjects.ObjectColorSource.ColorFromObject
        a.WireDensity = -1                                # arêtes seules, sans le quadrillage des congés
        a.MaterialIndex, a.MaterialSource = self.doc.Materials.Add(m), Rhino.DocObjects.ObjectMaterialSource.MaterialFromObject
        for f in forme if isinstance(forme, list) else [forme]:
            self.groupes[groupe].append(self.doc.Objects.AddBrep(f, a))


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
        sud = moins(sud, bo(q["x"], -1, 0, q["x"] + q["l"], 1, q["h"]))
    for q in A["baies"]:
        sud = moins(sud, bo(q["x"], -1, q["z"], q["x"] + q["l"], 1, q["z"] + q["h"]))
        m.add("A_hall", "vitrage", bo(q["x"], -.12, q["z"], q["x"] + q["l"], -.08, q["z"] + q["h"]), (.55, .75, .88), 40)
    m.add("A_hall", "mur_sud", sud, ENDUIT)
    m.add("A_hall", "portail", bo(P["x"], -.12, P["h"] - .5, P["x"] + P["l"], -.08, P["h"]), ACIER)
    m.add("A_hall", "porte", bo(Pp["x"], -.12, 0, Pp["x"] + Pp["l"], -.08, Pp["h"]), ACIER)
    nord = moins(bo(-t, Y, -.2, X + t, Y + t, eg), bo(B["x0"], Y - 1, 0, B["x1"], Y + 1, B["h_mur"]))
    m.add("A_hall", "mur_nord", nord, ENDUIT)
    pignon = lambda x: prisme([(x, -t, -.2), (x, Y + t, -.2), (x, Y + t, eg), (x, Y / 2, fa), (x, -t, eg)], (t, 0, 0))
    m.add("A_hall", "pignon_ouest", pignon(-t), ENDUIT)
    m.add("A_hall", "pignon_est", moins(pignon(X), bo(X - 1, Ps["y"], 0, X + 1, Ps["y"] + Ps["l"], Ps["h"])), ENDUIT)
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
        nb = moins(nb, bo(x + .8, yn - 1, z + 1, x + 2.2, yn + 1, z + 2))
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
            gc.append(tube((x, y, zz), (x, y, zz + B["garde"]), .020))
        for dz in (.5, B["garde"]):
            gc.append(tube((*a, z0 + dz), (*b_, z1 + dz), .022))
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
    m.add("B_mezzanine", "escalier", marches, ACIER)
    garde((xb, es["y"]), (es["x_haut"], es["y"]), .1, z)
    garde((es["x_haut"], es["y"]), (es["x_palier"], es["y"]), z, z)
    garde((es["x_palier"], es["y"]), (es["x_palier"], yb), z, z)
    m.add("B_mezzanine", "garde_corps", gc, (.85, .65, .10))
    # --- zone C
    xa, xz, h = X + t, C["x1"] + t / 2, C["h_mur"]
    m.add("C_bureaux", "sol_rdc_c", bo(xa, 0, -.15, xz - t, Y, 0), BETON)
    est = bo(xz - t, -t, -.2, xz, Y + t, h)
    trous = [(q["y"], q["y"] + q["l"], q["z"], q["z"] + q["h"]) for q in C["baies"]]
    for a, b_, za, zb in trous:
        est = moins(est, bo(xz - 1, a, za, xz + 1, b_, zb))
        m.add("C_bureaux", "vitrage", bo(xz - .12, a, za, xz - .08, b_, zb), (.55, .75, .88), 40)
    q = C["porte"]
    est = moins(est, bo(xz - 1, q["y"], 0, xz + 1, q["y"] + q["l"], q["h"]))
    m.add("C_bureaux", "porte_c", bo(xz - .12, q["y"], 0, xz - .08, q["y"] + q["l"], q["h"]), ACIER)
    m.add("C_bureaux", "mur_est", est, (.90, .84, .76))
    sud = bo(xa, -t, -.2, xz - t, 0, h)
    for z0 in (.9, 3.9):
        sud = moins(sud, bo(xa + 1.6, -1, z0, xa + 3.2, 1, z0 + 1.2))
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
    m.add("C_bureaux", "escalier_c", ms, BETON)
    m.add("Toitures", "toit_c", bo(xa, -t - .2, h, xz + .2, Y + t + .2, h + .2), TOIT)
    # --- équipements projetés
    q = EQ["presse"]
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y, d = q["x"] + sx * q["a"] / 2, q["y"] + sy * q["b"] / 2, q["platine"] / 2
            m.add("Equipements", "pied", plus(bo(x - d, y - d, 0, x + d, y + d, .02), bo(x - .06, y - .06, .02, x + .06, y + .06, .5)), (.75, .15, .12))
    m.add("Equipements", "presse", plus(bo(q["x"] - .95, q["y"] - .65, .5, q["x"] + .95, q["y"] + .65, 1.1), bo(q["x"] - .7, q["y"] - .5, 1.1, q["x"] + .5, q["y"] + .5, 2.4)), (.80, .22, .17))
    q = EQ["ilot"]
    lx, ly = q["palette"]
    for n in range(q["niveaux"]):
        for i in range(round(q["lx"] / lx)):
            for j in range(round(q["ly"] / ly)):
                x, y, zz = q["x"] + i * lx, q["y"] + j * ly, n * 1.25
                m.add("Equipements", "palette", bo(x + .03, y + .03, zz, x + lx - .03, y + ly - .03, zz + .14), (.72, .55, .33))
                s = bo(x + .10, y + .06, zz + .14, x + lx - .10, y + ly - .06, zz + 1.22)
                m.add("Equipements", "big_bag", arrondi(s, .12), (.95, .95, .92))
    return m


def vue(v, nom, oeil, cible, angle, taille=(1800, 1010)):
    from math import radians
    p = v.ActiveViewport
    p.ChangeToPerspectiveProjection(True, 50)
    p.SetCameraLocations(Point3d(*cible), Point3d(*oeil))
    p.CameraUp = Vector3d.ZAxis
    p.CameraAngle = radians(angle) / 2                # demi-angle du plus petit côté
    c = Rhino.Display.ViewCapture()
    c.Width, c.Height, c.ScaleScreenItems, c.DrawAxes, c.DrawGrid, c.DrawGridAxes, c.TransparentBackground = *taille, False, False, False, False, True
    v.Redraw()
    c.CaptureToBitmap(v).Save(f"{VUES}/{nom}.png", SD.Imaging.ImageFormat.Png)


def go():
    os.makedirs(VUES, exist_ok=True)
    doc = Rhino.RhinoDoc.ActiveDoc
    try:
        doc.AdjustModelUnitSystem(Rhino.UnitSystem.Meters, False)
        doc.ModelAbsoluteTolerance = TOL
        m = construire(doc)
        v = doc.Views.Find("Perspective", False)
        doc.Views.ActiveView = v
        v.Maximized = True
        # commande puis pause : sans elles, la capture part avant le changement de mode et reste en « Ombré »
        Rhino.RhinoApp.RunScript("_-SetDisplayMode _Viewport=_Active _Mode=_Concept", False)
        Rhino.RhinoApp.Wait()
        if v.ActiveViewport.DisplayMode.EnglishName != "Concept":
            raise ValueError("mode d'affichage « Concept » introuvable")
        vue(v, "exterieur", (-9, -27, 11), (11.8, 3.5, 3.0), 31)
        vue(v, "interieur", (19.7, 5.3, 2.7), (7.0, 6.6, 1.7), 60)
        # écorché : toitures et façade sud masquées
        nom = lambda i: doc.Objects.FindId(i).Name
        ote = m.groupes["Toitures"] + [i for gr in ("A_hall", "C_bureaux") for i in m.groupes[gr]
                                       if doc.Objects.FindId(i).Geometry.GetBoundingBox(True).Max.Y <= 1 and not nom(i).startswith(("panneau", "sol"))]
        for i in ote:
            doc.Objects.Hide(i, True)
        vue(v, "ecorche", (7, -21, 21), (12.4, 7.6, 0.4), 34)
        for i in ote:
            doc.Objects.Show(i, True)
        objets = [i for gr in m.groupes.values() for i in gr]
        faux = [nom(i) for i in objets if not (doc.Objects.FindId(i).Geometry.IsValid and doc.Objects.FindId(i).Geometry.IsSolid)]
        for ext in ("step", "3dm"):
            f = f"{PROJET}/livrables/Atelier_Combe.{ext}"
            if os.path.exists(f):
                os.remove(f)
            doc.Export(f) if ext == "step" else doc.SaveAs(f)
            if not os.path.exists(f):
                raise OSError(f"{f} n'a pas été écrit")
        msg = f"OK Rhino {Rhino.RhinoApp.Version} : {len(objets)} objets, solides invalides ou ouverts : {faux or 'aucun'}"
    except Exception:
        msg = "ERREUR\n" + traceback.format_exc()
    open(VUES + "/journal.txt", "w", encoding="utf-8").write(msg + "\n")
    doc.Modified = False
    Rhino.RhinoApp.Exit(False)


go()
