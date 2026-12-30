#! python3
"""dessins.py — maquette Rhino du bâtiment de l'exemple, dessins cotés et perspectives du rapport. À lancer PAR Rhino (recette « just dessins »).
Lit donnees/entrees.json et donnees/exemples.json : changer l'exemple redessine tout.
Un dessin coté = une page Rhino à la taille de la figure, à l'échelle : le fond en mode « Concept » (images/rhino/<nom>.png, passé en .jpg par finition.py) et le trait, les hachures
et les cotes en vectoriel (<nom>.pdf), superposés par Typst. Styles de cote : ceux du plan DUO (ISOCPEUR 2,5 mm, barres obliques), en mm."""
import json
import math
import os
import traceback

import Rhino
import System
import System.Drawing as SD
from Rhino.Geometry import Box, Brep, Circle, Curve, Cylinder, Hatch, Interval, Leader, LinearDimension, Plane, Point2d, Point3d, Polyline, PolylineCurve, Surface, TextEntity, Vector3d

DOSSIER = os.environ["PROJET"]
SORTIE = DOSSIER + "/images/rhino"
DUO = "C:/Users/oturl/Documents/Work/Canopee/Affaires/cours-Rhino/travail/projet_DUO/plan/plan_DUO.3dm"
E = json.load(open(DOSSIER + "/donnees/entrees.json", encoding="utf-8"))
X = json.load(open(DOSSIER + "/donnees/exemples.json", encoding="utf-8"))
RD = Rhino.DocObjects
doc = Rhino.RhinoDoc.ActiveDoc
TOL = 0.01

BETON, POUTRE, SEMELLE, DALLAGE = (222, 226, 228), (200, 208, 213), (184, 194, 200), (232, 233, 228)
NEUF, ACIER, FORME, SOL, SOL2, MACHINE, BOIS = (31, 138, 152), (120, 72, 50), (214, 200, 168), (190, 168, 128), (166, 142, 104), (70, 92, 116), (205, 170, 120)
NOIR, GRIS, ROUGE = (20, 32, 46), (110, 124, 136), (192, 50, 43)

mm = lambda v: v * 1000.0
T, H0, N0 = mm(E["trame"]), mm(E["poteau"]["H"]), E["niveaux"]
HD, BW, HP = mm(E["dalle"]["h"]), mm(E["poutre"]["b"]), mm(E["poutre"]["h"])
CP, AS, HS, HT = mm(E["poteau"]["cote"]), mm(E["semelle"]["cote"]), mm(E["semelle"]["h"]), mm(E["semelle"]["terre"])
HDA = mm(E["dallage"]["H"])
RF, PN, AN = E["renfort"], E["renfort"]["poteau"], mm(X["renfort"]["neuve"]["cote"])
AXES = (0.0, T, 2 * T)
XR = T / 2


# ---- solides : boîte ou profil extrudé le long d'un axe ------------------------------------------------------------------
class Solide:
    """Profil fermé (deux autres axes, dans l'ordre x, y, z) extrudé de a0 à a1 le long de l'axe `axe` (0, 1 ou 2)."""

    def __init__(self, axe, a0, a1, profil, teinte, boite=False):
        self.axe, self.a0, self.a1, self.profil, self.teinte, self.boite = axe, a0, a1, profil, teinte, boite

    def bornes(self, i):
        if i == self.axe:
            return self.a0, self.a1
        k = [j for j in range(3) if j != self.axe].index(i)
        v = [p[k] for p in self.profil]
        return min(v), max(v)

    def point(self, a, p):
        q = list(p)
        q.insert(self.axe, a)
        return Point3d(*q)

    def brep(self):
        if self.boite:
            return Box(Plane.WorldXY, *[Interval(*self.bornes(i)) for i in range(3)]).ToBrep()
        c = PolylineCurve([self.point(self.a0, p) for p in [*self.profil, self.profil[0]]])
        v = [0.0, 0.0, 0.0]
        v[self.axe] = self.a1 - self.a0
        b = Brep.CreateFromSurface(Surface.CreateExtrusion(c, Vector3d(*v))).CapPlanarHoles(TOL)
        b.Faces.SplitKinkyFaces()
        if b.SolidOrientation == Rhino.Geometry.BrepSolidOrientation.Inward:
            b.Flip()
        return b


def bo(x0, y0, z0, x1, y1, z1, teinte):
    return Solide(2, z0, z1, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], teinte, True)


def profil_i(h, b, tw, tf):
    """Contour d'un profilé en I, centré ; (largeur, hauteur)."""
    return [(-b / 2, -h / 2), (b / 2, -h / 2), (b / 2, -h / 2 + tf), (tw / 2, -h / 2 + tf), (tw / 2, h / 2 - tf), (b / 2, h / 2 - tf),
            (b / 2, h / 2), (-b / 2, h / 2), (-b / 2, h / 2 - tf), (-tw / 2, h / 2 - tf), (-tw / 2, -h / 2 + tf), (-b / 2, -h / 2 + tf)]


def dec(pts, dx, dy):
    return [(x + dx, y + dy) for x, y in pts]


def tube(p, q, r):
    v = Point3d(*q) - Point3d(*p)
    return Cylinder(Circle(Plane(Point3d(*p), v), r), v.Length).ToBrep(True, True)


def rogner(solides, axe, lim, garde):
    """Coupe par le plan axe = lim ; garde = +1 (au-delà) ou -1. Rend les solides restants et ceux que le plan traverse."""
    reste, coupes = [], []
    for s in solides:
        a, b = s.bornes(axe)
        if (b <= lim) if garde > 0 else (a >= lim):
            continue
        if a < lim < b:
            if s.boite:
                c = [list(s.bornes(i)) for i in range(3)]
                c[axe][0 if garde > 0 else 1] = lim
                s = bo(*[c[i][0] for i in range(3)], *[c[i][1] for i in range(3)], s.teinte)
            elif s.axe == axe:
                s = Solide(axe, lim if garde > 0 else s.a0, s.a1 if garde > 0 else lim, s.profil, s.teinte)
            else:
                raise ValueError("un profilé ne se coupe qu'en travers")
            coupes.append(s)
        reste.append(s)
    return reste, coupes


# ---- le bâtiment ----------------------------------------------------------------------------------------------------------
def ipe(niveau, y0=-70.0, y1=None):
    h, z = RF["h"], (niveau + 1) * H0 - HD - RF["cale"]
    return Solide(1, y0, T + 70 if y1 is None else y1, dec(profil_i(h, RF["b"], RF["tw"], RF["tf"]), XR, z - h / 2), NEUF)


def batiment(renfort=True, dallage=True):
    s = []
    for n in range(N0):
        z = (n + 1) * H0
        s.append(bo(-CP / 2, -CP / 2, z - HD, 2 * T + CP / 2, 2 * T + CP / 2, z, BETON))
        for x in AXES:
            s.append(bo(x - BW / 2, -CP / 2, z - HP, x + BW / 2, 2 * T + CP / 2, z - HD, POUTRE))
            for y in AXES:
                s.append(bo(x - CP / 2, y - CP / 2, -HT if n == 0 else n * H0, x + CP / 2, y + CP / 2, z - HP, POUTRE))
    for x in AXES:
        for y in AXES:
            s.append(bo(x - AS / 2, y - AS / 2, -HT - HS, x + AS / 2, y + AS / 2, -HT, SEMELLE))
    if dallage:
        for i in range(2):
            for j in range(2):
                s.append(bo(i * T, j * T, -HDA, (i + 1) * T, (j + 1) * T, 0, DALLAGE))
    if renfort:
        for n in range(N0):
            s.append(ipe(n))
            haut = (n + 1) * H0 - HD
            s.append(bo(XR - RF["b"] / 2, -70, haut - RF["cale"], XR + RF["b"] / 2, T + 70, haut, SEMELLE))
            for y in (0.0, T):
                bas = -HT if n == 0 else n * H0
                s.append(Solide(2, bas + 15, haut - RF["cale"] - RF["h"], dec(profil_i(PN["h"], PN["b"], PN["tw"], PN["tf"]), XR, y), NEUF))
                s.append(bo(XR - 110, y - 110, bas, XR + 110, y + 110, bas + 15, NEUF))
        for y in (0.0, T):
            s.append(bo(XR - AN / 2, y - AN / 2, -HT - HS, XR + AN / 2, y + AN / 2, -HT, NEUF))
    return s


def machine(z=None):
    """Machine à quatre pieds ; un pied au milieu de la dalle, au-dessus du renfort."""
    z, s = H0 if z is None else z, []
    for x, y in ((XR, T / 2), (XR + 1500, T / 2), (XR, T / 2 + 1100), (XR + 1500, T / 2 + 1100)):
        s += [bo(x - 100, y - 100, z, x + 100, y + 100, z + 20, MACHINE), bo(x - 50, y - 50, z + 20, x + 50, y + 50, z + 300, MACHINE)]
    s += [bo(XR - 100, T / 2 - 100, z + 300, XR + 1600, T / 2 + 1200, z + 800, MACHINE), bo(XR + 150, T / 2 + 100, z + 800, XR + 1100, T / 2 + 1000, z + 1500, MACHINE)]
    return s


# ---- document --------------------------------------------------------------------------------------------------------------
def calque(plein):
    i = doc.Layers.FindByFullPath(plein, -1)
    if i >= 0:
        return i
    pere, _, court = plein.rpartition("::")
    c = RD.Layer()
    c.Name, c.Color = court, SD.Color.Black
    if pere:
        c.ParentLayerId = doc.Layers[calque(pere)].Id
    return doc.Layers.Add(c)


def attributs(li, teinte, epaisseur=None):
    a = RD.ObjectAttributes()
    a.LayerIndex, a.ObjectColor, a.ColorSource = li, SD.Color.FromArgb(*teinte), RD.ObjectColorSource.ColorFromObject
    a.Space = RD.ActiveSpace.ModelSpace
    a.WireDensity = -1
    if epaisseur:
        a.PlotWeight, a.PlotWeightSource = epaisseur, RD.ObjectPlotWeightSource.PlotWeightFromObject
    return a


MATIERES = {}


def poser(li, forme, teinte):
    if teinte not in MATIERES:
        m = RD.Material()
        m.DiffuseColor, m.Name = SD.Color.FromArgb(*teinte), "teinte_%d_%d_%d" % teinte
        MATIERES[teinte] = doc.Materials.Add(m)
    a = attributs(li, teinte)
    a.MaterialIndex, a.MaterialSource = MATIERES[teinte], RD.ObjectMaterialSource.MaterialFromObject
    b = forme.brep() if isinstance(forme, Solide) else forme
    if not (b.IsValid and b.IsSolid):
        raise ValueError("solide invalide sur " + doc.Layers[li].FullPath)
    doc.Objects.AddBrep(b, a)


def importer_styles():
    src = Rhino.RhinoDoc.OpenHeadless(DUO)
    for d in src.DimStyles:
        if d.Name.startswith("isocpeur_2.5mm_1-") and d.Name.endswith("e") and doc.DimStyles.FindName(d.Name) is None:
            i = doc.DimStyles.Add(d.Name)
            doc.DimStyles[i].CopyFrom(d)
            n = doc.DimStyles[i].Duplicate()
            n.CopyFrom(d)
            n.Name = d.Name
            doc.DimStyles.Modify(n, i, True)
    src.Dispose()


def motif(nom):
    defaut = getattr(RD.HatchPattern.Defaults, nom)      # son nom est traduit : « Plein » pour Solid
    for h in doc.HatchPatterns:
        if h.Name in (nom, defaut.Name):
            return h.Index
    return doc.HatchPatterns.Add(defaut)


def tirets():
    i = doc.Linetypes.Find("tirets_rapport")
    return i if i >= 0 else doc.Linetypes.Add("tirets_rapport", [2.5, -1.2])


VUES = {  # origine, droite, haut de chaque sens de vue ; la normale va vers l'observateur
    "nord": (Vector3d(1, 0, 0), Vector3d(0, 0, 1)),      # on regarde vers +y
    "ouest": (Vector3d(0, 1, 0), Vector3d(0, 0, 1)),     # on regarde vers -x
    "est": (Vector3d(0, -1, 0), Vector3d(0, 0, 1)),      # on regarde vers +x
    "plan": (Vector3d(1, 0, 0), Vector3d(0, 1, 0)),
}
COTES = []


class Dessin:
    """Figure à l'échelle 1/n, larg × haut mm sur le papier, centrée sur (u, v) du plan de vue passant par `prof`."""

    def __init__(self, nom, larg, haut, n, vue, prof, centre):
        self.nom, self.larg, self.haut, self.n, self.vue = nom, larg, haut, n, vue
        d, h = VUES[vue]
        nrm = Vector3d.CrossProduct(d, h)
        self.pl = Plane(Point3d(0, 0, 0) + nrm * (Vector3d(nrm) * Vector3d(*prof) if isinstance(prof, tuple) else prof), d, h)
        self.nrm, self.centre = nrm, centre
        self.geo, self.trait = calque(nom + "::fond"), calque(nom + "::trait")
        self.style = doc.DimStyles.FindName("isocpeur_2.5mm_1-%de" % n)
        if self.style is None:
            raise ValueError("style de cote 1/%d absent du plan DUO" % n)

    def P(self, u, v):
        return self.pl.PointAt(u, v)

    def solides(self, liste):
        for s in liste:
            poser(self.geo, s, s.teinte)

    def ligne(self, pts, teinte=NOIR, ep=0.25, pointille=False, ferme=False):
        a = attributs(self.trait, teinte, ep)
        if pointille:
            a.LinetypeIndex, a.LinetypeSource = tirets(), RD.ObjectLinetypeSource.LinetypeFromObject
        c = PolylineCurve([self.P(*p) for p in ([*pts, pts[0]] if ferme else pts)])
        doc.Objects.AddCurve(c, a)
        return c

    def cercle(self, u, v, r, teinte=ACIER, plein=True, ep=0.25, pointille=False):
        c = Circle(Plane(self.P(u, v), self.pl.XAxis, self.pl.YAxis), r).ToNurbsCurve()
        a = attributs(self.trait, teinte, ep)
        if pointille:
            a.LinetypeIndex, a.LinetypeSource = tirets(), RD.ObjectLinetypeSource.LinetypeFromObject
        doc.Objects.AddCurve(c, a)
        if plein:
            self.hachure(c, "Solid", 1, teinte)

    def hachure(self, courbe, nom, ech=1.0, teinte=NOIR, angle=0.0):
        for h in Hatch.Create(courbe, motif(nom), angle, ech, TOL):
            doc.Objects.AddHatch(h, attributs(self.trait, teinte, 0.13))

    def coupe(self, coupes, hach=True):
        """Contour fort des parties coupées, hachures à 45° sur le béton, plein sur l'acier."""
        ax = {"nord": 1, "ouest": 0, "est": 0, "plan": 2}[self.vue]
        for s in coupes:
            if s.boite:
                b = [s.bornes(i) for i in range(3) if i != ax]
                pts = [(b[0][0], b[1][0]), (b[0][1], b[1][0]), (b[0][1], b[1][1]), (b[0][0], b[1][1])]
            else:
                pts = s.profil
            if self.vue == "est":
                pts = [(-u, v) for u, v in pts]
            c = self.ligne(pts, ep=0.5, ferme=True)
            acier = not s.boite or s.teinte in (MACHINE, NEUF) and s.bornes(2)[0] > -HT
            if hach:
                self.hachure(c, "Solid" if acier else "Hatch1", 1.0 if acier else 5.0, NEUF if acier else GRIS, 0 if acier else math.pi / 4)

    def beton(self, pts):
        """Hachures de béton coupé, sans contour (dalle interrompue sur les côtés)."""
        self.hachure(PolylineCurve([self.P(*p) for p in [*pts, pts[0]]]), "Hatch1", 5.0, GRIS, math.pi / 4)

    def cote(self, u1, v1, u2, v2, pos, txt=None):
        """Cote horizontale si v1 et v2 voisins ou si pos est donné en v ; pos = ("u", valeur) ou ("v", valeur) de la ligne de cote."""
        sens, val = pos
        p = self.P(val, v1) if sens == "u" else self.P(u1, val)
        d = LinearDimension.Create(Rhino.Geometry.AnnotationType.Rotated, self.style, self.pl, self.pl.XAxis, self.P(u1, v1), self.P(u2, v2), p, math.pi / 2 if sens == "u" else 0.0)
        if txt is not None:
            d.PlainText = txt
        doc.Objects.AddLinearDimension(d, attributs(self.trait, NOIR))
        COTES.append((self.nom, round(abs(v2 - v1) if sens == "u" else abs(u2 - u1), 1)))

    def chaine(self, vals, pos, bord, txt=None):
        for i, (a, b) in enumerate(zip(vals, vals[1:])):
            t = txt[i] if txt else None
            self.cote(*((bord, a, bord, b) if pos[0] == "u" else (a, bord, b, bord)), pos, t)

    def texte(self, u, v, corps, teinte=NOIR, centre=False):
        t = TextEntity.Create(corps, Plane(self.P(u, v), self.pl.XAxis, self.pl.YAxis), self.style, False, 0, 0)
        t.Justification = Rhino.Geometry.TextJustification.MiddleCenter if centre else Rhino.Geometry.TextJustification.BottomLeft
        t.MaskEnabled = False
        doc.Objects.AddText(t, attributs(self.trait, teinte))

    def rappel(self, corps, cible, coude, teinte=NOIR):
        """Trait de repère terminé par un point sur l'objet ; le texte s'écrit au bout, du côté où va le trait."""
        n = self.n
        d = 1 if coude[0] >= cible[0] else -1
        fin = (coude[0] + d * 2 * n, coude[1])
        self.ligne([cible, coude, fin], teinte, 0.18)
        self.cercle(*cible, 0.45 * n, teinte)
        t = TextEntity.Create(corps, Plane(self.P(fin[0] + d * 0.8 * n, fin[1]), self.pl.XAxis, self.pl.YAxis), self.style, False, 0, 0)
        t.Justification = Rhino.Geometry.TextJustification.MiddleLeft if d > 0 else Rhino.Geometry.TextJustification.MiddleRight
        t.MaskEnabled = False
        doc.Objects.AddText(t, attributs(self.trait, teinte))

    def niveau(self, u, v, txt):
        n = self.n
        self.ligne([(u - 5 * n, v), (u + 1 * n, v)], ep=0.18)
        c = self.ligne([(u, v), (u - 1.3 * n, v + 1.8 * n), (u + 1.3 * n, v + 1.8 * n)], ep=0.18, ferme=True)
        self.hachure(c, "Solid")
        self.texte(u + 1.8 * n, v + 0.6 * n, txt)

    def exporter(self):
        pv = doc.Views.AddPageView(self.nom, self.larg, self.haut)
        d = pv.AddDetailView("detail", Point2d(-3, -3), Point2d(self.larg + 3, self.haut + 3), Rhino.Display.DefinedViewportProjection.Top)
        g = d.DetailGeometry
        g.IsProjectionLocked = False
        g.SetScale(self.n, doc.ModelUnitSystem, 1, doc.PageUnitSystem)
        d.CommitChanges()
        vp, c = d.Viewport, self.P(*self.centre)
        vp.ChangeToParallelProjection(True)
        vp.SetCameraLocations(c, c + self.nrm * 40000)
        vp.CameraUp = self.pl.YAxis
        vp.DisplayMode = mode("Concept")
        d.CommitViewportChanges()
        d.DetailGeometry.IsProjectionLocked = True
        d.CommitChanges()
        at = d.Attributes.Duplicate()
        at.LayerIndex, at.PlotWeightSource, at.PlotWeight = calque("fenetres"), RD.ObjectPlotWeightSource.PlotWeightFromObject, -1
        doc.Objects.ModifyAttributes(d, at, True)
        voir(self.nom + "::fond")
        pv.SetPageAsActive()
        doc.Views.ActiveView = pv
        st = Rhino.Display.ViewCaptureSettings(pv, 300)
        st.RasterMode, st.DrawGrid, st.DrawAxis, st.DrawBackground = True, False, False, False
        Rhino.RhinoApp.Wait()
        Rhino.Display.ViewCapture.CaptureToBitmap.Overloads[Rhino.Display.ViewCaptureSettings](st).Save(f"{SORTIE}/{self.nom}.png", SD.Imaging.ImageFormat.Png)
        voir(self.nom + "::trait")
        d = [o for o in pv.GetDetailViews()][0]
        d.Viewport.DisplayMode = mode("Wireframe")
        d.CommitViewportChanges()
        pdf = Rhino.FileIO.FilePdf.Create()
        st = Rhino.Display.ViewCaptureSettings(pv, 300)
        st.OutputColor, st.DrawBackground = Rhino.Display.ViewCaptureSettings.ColorMode.DisplayColor, False
        pdf.AddPage(st)
        pdf.Write(f"{SORTIE}/{self.nom}.pdf")
        r = 1 / d.DetailGeometry.PageToModelRatio
        if abs(r - self.n) > 1e-3 * self.n:
            raise ValueError(f"{self.nom} : échelle 1/{r:.2f} au lieu de 1/{self.n}")
        d.Viewport.DisplayMode = mode("Concept")
        d.CommitViewportChanges()
        return d


def mode(nom):
    return [m for m in Rhino.Display.DisplayModeDescription.GetDisplayModes() if m.EnglishName == nom][0]


def voir(*noms):
    """N'affiche que ces calques et leurs parents."""
    for i in range(doc.Layers.Count):
        c = doc.Layers[i]
        if c.IsDeleted:
            continue
        p = c.FullPath
        v = p == "fenetres" or any(p == x or p.startswith(x + "::") or x.startswith(p + "::") for x in noms)
        if c.IsVisible != v:
            c.IsVisible = v
        if v and c.ParentLayerId != System.Guid.Empty:
            c.SetPersistentVisibility(True)


REPERES = {}


def perspective(nom, solides, oeil, cible, angle, px, reperes=(), tubes=()):
    """Vue en mode Concept ; reperes : (texte, point visé, (x, y) du texte en % de l'image, côté du texte)."""
    if px[0] < px[1]:
        raise ValueError("%s : une image plus haute que large change l'angle de vue de Rhino" % nom)
    li = calque(nom + "::fond")
    for s in solides:
        poser(li, s, s.teinte)
    for t, teinte in tubes:
        poser(li, t, teinte)
    voir(nom + "::fond")
    v = doc.Views.Find("Perspective", False)
    doc.Views.ActiveView = v
    p = v.ActiveViewport
    p.ChangeToPerspectiveProjection(True, 50)
    o, c = Point3d(*oeil), Point3d(*cible)
    p.SetCameraLocations(c, o)
    p.CameraUp = Vector3d.ZAxis
    p.CameraAngle = math.radians(angle) / 2
    Rhino.RhinoApp.RunScript("_-SetDisplayMode _Viewport=_Active _Mode=_Concept", False)
    Rhino.RhinoApp.Wait()
    if p.DisplayMode.EnglishName != "Concept":
        raise ValueError("mode d'affichage « Concept » introuvable")
    k = Rhino.Display.ViewCapture()
    k.Width, k.Height, k.ScaleScreenItems, k.DrawAxes, k.DrawGrid, k.DrawGridAxes, k.TransparentBackground = *px, False, False, False, False, True
    # La première image d'une séance peut sortir sans l'ombrage Concept : une capture à blanc, puis la bonne
    for _ in range(2):
        v.Redraw()
        Rhino.RhinoApp.Wait()
        b = k.CaptureToBitmap(v)
    b.Save(f"{SORTIE}/{nom}.png", SD.Imaging.ImageFormat.Png)
    av = c - o
    av.Unitize()
    dr = Vector3d.CrossProduct(av, Vector3d.ZAxis)
    dr.Unitize()
    ht = Vector3d.CrossProduct(dr, av)
    f = min(px) / 2 / math.tan(math.radians(angle) / 2)
    liste = []
    for txt, q, (tx, ty), cote in reperes:
        w = Point3d(*q) - o
        z = w * av
        liste.append({"texte": txt, "x": round((px[0] / 2 + f * (w * dr) / z) / px[0], 4), "y": round((px[1] / 2 - f * (w * ht) / z) / px[1], 4), "tx": tx, "ty": ty, "cote": cote})
    REPERES[nom] = {"rapport": px[1] / px[0], "reperes": liste}


exec(compile(open(DOSSIER + "/scripts/figures.py", encoding="utf-8").read(), "figures.py", "exec"))


def go():
    os.makedirs(SORTIE, exist_ok=True)
    seules = [x for x in os.environ.get("SEULES", "").split(",") if x]
    try:
        doc.AdjustModelUnitSystem(Rhino.UnitSystem.Millimeters, False)
        doc.AdjustPageUnitSystem(Rhino.UnitSystem.Millimeters, False)
        doc.ModelAbsoluteTolerance = TOL
        importer_styles()
        dessins, vues = figures(lambda nom: not seules or nom in seules)
        tailles = {}
        for d in dessins:
            d.exporter()
            tailles[d.nom] = {"larg": d.larg, "haut": d.haut, "echelle": d.n}
        for d in dessins:                                   # chaque présentation garde ses seuls calques dans le .3dm
            f = [q for q in [pv for pv in doc.Views.GetPageViews() if pv.PageName == d.nom][0].GetDetailViews()][0]
            for i in range(doc.Layers.Count):
                p = doc.Layers[i].FullPath
                if "::" in p and not p.startswith(d.nom + "::"):
                    doc.Layers[i].SetPerViewportVisible(f.Id, False)
        if not seules:
            json.dump({"dessins": tailles, "vues": REPERES}, open(SORTIE + "/dessins.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
            json.dump(COTES, open(SORTIE + "/cotes.json", "w", encoding="utf-8"), ensure_ascii=False)
            voir(*[d.nom for d in dessins], *vues)
            for nom in vues[1:]:
                doc.Layers[calque(nom)].IsVisible = False
            f = DOSSIER + "/images/rhino/batiment.3dm"
            if os.path.exists(f):
                os.remove(f)
            doc.SaveAs(f)
            if not os.path.exists(f):
                raise OSError(f + " n'a pas été écrit")
        msg = f"OK Rhino {Rhino.RhinoApp.Version} : {len(dessins)} dessins cotés, {len(vues)} perspectives, {len(COTES)} cotes, {doc.Objects.Count} objets"
    except Exception:
        msg = "ERREUR\n" + traceback.format_exc()
    open(SORTIE + "/journal.txt", "w", encoding="utf-8").write(msg + "\n")
    doc.Modified = False
    if "RESTER" not in os.environ:
        Rhino.RhinoApp.Exit(False)


go()
