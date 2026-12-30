"""Logo CalcDiag : « Calc » et « Diag » en Black Han Sans, comme le logo Regrain, séparés par les diagrammes
d'une poutre sur deux appuis uniformément chargée (moment, tranchant, déformée).

Écrit dans travail/assets/logo/ logo_calcdiag.svg (fonds clairs) et logo_calcdiag_blanc.svg (fonds noirs)."""
import os
from pathlib import Path

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

SORTIE = Path(__file__).resolve().parents[1] / "assets" / "logo"
POLICE = Path(os.environ["LOCALAPPDATA"]) / "Microsoft/Windows/Fonts/BlackHanSans-Regular.ttf"
ROUGE = "#d40000"
CORPS = 100
APPROCHE = -0.264583 / 25.4 * CORPS  # interlettrage du logo Regrain
JOUR = 0.24  # blanc entre le mot et le symbole, en hauteurs de capitale, comme autour du point de Regrain

police = TTFont(POLICE)
glyphes, table = police.getGlyphSet(), police.getBestCmap()
k = CORPS / police["head"].unitsPerEm


def bornes(nom):
    b = BoundsPen(glyphes)
    glyphes[nom].draw(b)
    return b.bounds


CAP = bornes(table[ord("D")])[3] * k


def mot(texte, x_encre):
    """Tracé du mot dont l'encre commence à x_encre ; renvoie le tracé, la fin de l'encre, le haut et le bas."""
    x = x_encre - bornes(table[ord(texte[0])])[0] * k
    trace, haut, bas = SVGPathPen(glyphes, lambda v: f"{v:.2f}".rstrip("0").rstrip(".")), 0, 0
    for lettre in texte:
        nom = table[ord(lettre)]
        glyphes[nom].draw(TransformPen(trace, (k, 0, 0, -k, x, 0)))
        _, y0, x1, y1 = bornes(nom)
        fin, haut, bas = x + x1 * k, max(haut, y1 * k), min(bas, y0 * k)
        x += glyphes[nom].width * k + APPROCHE
    return trace.getCommands(), fin, haut, bas


def deformee(x, y, l, f, n=8):
    """v = 16/5 f (t - 2t³ + t⁴), en arcs de Bézier de mêmes tangentes."""
    v = lambda t: 3.2 * f * (t - 2 * t**3 + t**4)
    p = lambda t: 3.2 * f * (1 - 6 * t**2 + 4 * t**3)
    d, h = f"M{x:.2f} {y:.2f}", 1 / n
    for i in range(n):
        a, b = i * h, (i + 1) * h
        d += (f"C{x + l * (a + h / 3):.2f} {y + v(a) + p(a) * h / 3:.2f} "
              f"{x + l * (b - h / 3):.2f} {y + v(b) - p(b) * h / 3:.2f} {x + l * b:.2f} {y + v(b):.2f}")
    return d


def moment(x, y, l, f):
    return f"M{x:.2f} {y:.2f}Q{x + l / 2:.2f} {y + 2 * f:.2f} {x + l:.2f} {y:.2f}Z"


def tranchant(x, y, l, v):
    return f"M{x:.2f} {y:.2f}V{y - v:.2f}L{x + l:.2f} {y + v:.2f}V{y:.2f}Z"


def appuis(x, y, l, c):
    return "".join(f"M{a:.2f} {y:.2f}l{c / 2:.2f} {c:.2f}h{-c:.2f}Z" for a in (x, x + l))


def diagrammes(x):
    l, e, epais = 1.2 * CAP, 0.03 * CAP, 0.075 * CAP
    y_m, y_v, y_d = -CAP + e / 2, -0.5 * CAP, -0.21 * CAP
    c = 0.17 * CAP
    x_d, l_d = x + c / 2, l - c
    return (f'<path fill="{ROUGE}" d="{moment(x, y_m, l, 0.27 * CAP)}{tranchant(x, y_v, l, 0.18 * CAP)}{appuis(x_d, -c, l_d, c)}"/>'
            f'<path fill="none" stroke="{ROUGE}" stroke-width="{e:.2f}" d="M{x:.2f} {y_m:.2f}h{l:.2f}M{x:.2f} {y_v:.2f}h{l:.2f}"/>'
            f'<path fill="none" stroke="{ROUGE}" stroke-width="{epais:.2f}" stroke-linecap="round" d="{deformee(x_d, y_d, l_d, 0.17 * CAP)}"/>'), l


def logo(encre, nom):
    calc, fin, h1, b1 = mot("Calc", 0)
    dessin, largeur = diagrammes(fin + JOUR * CAP)
    diag, fin, h2, b2 = mot("Diag", fin + 2 * JOUR * CAP + largeur)
    haut, bas = max(h1, h2), min(b1, b2)
    (SORTIE / nom).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 {-haut:.2f} {fin:.2f} {haut - bas:.2f}" role="img" aria-label="CalcDiag">'
        f'<title>CalcDiag</title><path fill="{encre}" d="{calc}{diag}"/>{dessin}</svg>\n', encoding="utf-8")


SORTIE.mkdir(parents=True, exist_ok=True)
logo("#000", "logo_calcdiag.svg")
logo("#fff", "logo_calcdiag_blanc.svg")
