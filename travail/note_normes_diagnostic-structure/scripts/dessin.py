"""dessin.py — outils des croquis des notes : traits, cotes, flèches, vignettes côte à côte. Rouge : le désordre. Sarcelle : les travaux."""
from math import sqrt

ENCRE, GRIS, ROUGE, SARC, ORANGE = "#263746", "#5B6B79", "#C0322B", "#0F6B78", "#C77700"
BOIS, BETON, EAU, SOL, PIERRE = "#D3AC74", "#D5D9DC", "#BBDCEA", "#D8C9A8", "url(#pierre)"
fr = lambda v, d=0: f"{v:.{d}f}".replace(".", ",")
L = 940
DEFS = '''<defs><pattern id="pierre" width="34" height="22" patternUnits="userSpaceOnUse"><rect width="34" height="22" fill="#E9E1D0"/><path d="M0 .5H34M0 11.5H34M9 0V11M26 11V22" stroke="#B5A88D" stroke-width="1.1" fill="none"/></pattern>
<pattern id="terre" width="16" height="16" patternUnits="userSpaceOnUse"><rect width="16" height="16" fill="#D8C9A8"/><circle cx="4" cy="5" r="1" fill="#A8946A"/><circle cx="12" cy="12" r="1.2" fill="#A8946A"/></pattern>
<pattern id="mouille" width="16" height="16" patternUnits="userSpaceOnUse"><rect width="16" height="16" fill="#A9CCD8"/><path d="M2 6h5M9 13h5" stroke="#5E9DB4" stroke-width="1.4"/></pattern>
<pattern id="pourri" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#8A6238"/><path d="M0 0H8M0 0V8" stroke="#5C3F22" stroke-width="1.6"/></pattern></defs>'''


def t(x, y, s, c=ENCRE, a="start", g=False, n=16):
    return f'<text x="{x:.0f}" y="{y:.0f}" font-size="{n}" fill="{c}" text-anchor="{a}"{" font-weight=\"700\"" if g else ""}>{s}</text>'


def poly(pts, f="none", c=ENCRE, e=1.6, x=""):
    return f'<polygon points="{" ".join(f"{a:.1f},{b:.1f}" for a, b in pts)}" fill="{f}" stroke="{c}" stroke-width="{e}" stroke-linejoin="round" {x}/>'


def rect(x, y, w, h, f="none", c=ENCRE, e=1.6, x_=""):
    return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{f}" stroke="{c}" stroke-width="{e}" {x_}/>'


def trait(d, c=ENCRE, e=1.6, x="", f="none"):
    return f'<path d="{d}" fill="{f}" stroke="{c}" stroke-width="{e}" stroke-linecap="round" stroke-linejoin="round" {x}/>'


def fleche(x1, y1, x2, y2, c=ROUGE, e=2.6):
    d = sqrt((x2 - x1) ** 2 + (y2 - y1) ** 2); u, v = (x2 - x1) / d, (y2 - y1) / d; bx, by = x2 - 11 * u, y2 - 11 * v
    return trait(f"M{x1:.1f} {y1:.1f}L{bx:.1f} {by:.1f}", c, e) + poly([(x2, y2), (bx - 5.5 * v, by + 5.5 * u), (bx + 5.5 * v, by - 5.5 * u)], c, c, .5)


def cote(x1, x2, y, s, c=ENCRE, dy=-7):
    return trait(f"M{x1} {y}H{x2}M{x1} {y - 5}v10M{x2} {y - 5}v10", c, 1.4) + t((x1 + x2) / 2, y + dy, s, c, "middle", True, 15)


def tourne(s, a, x, y, dx=0, dy=0):
    return f'<g transform="translate({dx} {dy}) rotate({a} {x} {y})">{s}</g>'


TONS = {"avant": ENCRE, "pire": ROUGE, "apres": SARC}


def figure(images, nom, h, *vignettes):
    """Chaque vignette : (ton, titre, dessin, légende sur une ou deux lignes)."""
    n = len(vignettes); w = (L - 20 * (n - 1)) / n; s = ""
    for i, (ton, titre, dessin, bas) in enumerate(vignettes):
        c = TONS[ton]
        s += f'<svg x="{i * (w + 20):.1f}" y="0" width="{w:.1f}" height="{h + 78}">{rect(.8, 28, w - 1.6, h, "#FBFBF9", "#C3D0D6", 1.2)}{t(0, 17, titre, c, g=True, n=17)}<svg x="1" y="29" width="{w - 2:.1f}" height="{h - 2}">{dessin}</svg>{"".join(t(0, h + 48 + 20 * k, l, GRIS, n=15.5) for k, l in enumerate(bas))}</svg>'
    (images / f"croquis_{nom}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {L} {h + 78}" font-family="Atkinson Hyperlegible Next">{DEFS}{s}</svg>', encoding="utf-8", newline="\n")
