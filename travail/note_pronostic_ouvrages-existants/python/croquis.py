"""croquis.py — les croquis avant / après de la note : aujourd'hui, si l'on ne fait rien, après travaux.

Les cotes écrites viennent de donnees/exemple.json et resultats.json. Les déformations sont grossies : la note le dit.
Écrit images/croquis_*.svg. Rouge : le désordre. Sarcelle : les travaux.
"""
import json
from math import sqrt
from pathlib import Path

ICI = Path(__file__).resolve().parents[1]
E = json.loads((ICI / "donnees/exemple.json").read_text(encoding="utf-8"))
R = json.loads((ICI / "donnees/resultats.json").read_text(encoding="utf-8"))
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


def figure(nom, h, *vignettes):
    """Chaque vignette : (ton, titre, dessin, légende sur une ou deux lignes)."""
    n = len(vignettes); w = (L - 20 * (n - 1)) / n; s = ""
    for i, (ton, titre, dessin, bas) in enumerate(vignettes):
        c = TONS[ton]
        s += f'<svg x="{i * (w + 20):.1f}" y="0" width="{w:.1f}" height="{h + 78}">{rect(.8, 28, w - 1.6, h, "#FBFBF9", "#C3D0D6", 1.2)}{t(0, 17, titre, c, g=True, n=17)}<svg x="1" y="29" width="{w - 2:.1f}" height="{h - 2}">{dessin}</svg>{"".join(t(0, h + 48 + 20 * k, l, GRIS, n=15.5) for k, l in enumerate(bas))}</svg>'
    (ICI / f"images/croquis_{nom}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {L} {h + 78}" font-family="Atkinson Hyperlegible Next">{DEFS}{s}</svg>', encoding="utf-8", newline="\n")


# ---- Comprendre -------------------------------------------------------------------------------------------------------------
def deux(a, b):
    return f'<g>{a}</g><g transform="translate(150 0)">{b}</g>' + fleche(132, 95, 156, 95, GRIS, 2)


barre = lambda ronge: rect(25, 15, 90, 160, BETON) + (poly([(61, 15), (79, 15), (79, 60), (74, 85), (75, 110), (79, 130), (79, 175), (61, 175), (61, 130), (66, 108), (65, 85), (61, 60)], "#7B8894") + trait("M58 62L62 88L61 112L58 128M82 62L78 88L79 112L82 128", "#B4531E", 3.5) + trait("M82 66L115 58M82 124L115 134", ROUGE, 1.8) if ronge else rect(61, 15, 18, 160, "#7B8894"))
def petit_mur(eau):
    m = poly([(58, 50), (78, 50), (98, 150), (58, 150)][::1], PIERRE); terre = poly([(80, 56), (134, 56), (134, 150), (98, 150)], "url(#mouille)" if eau else "url(#terre)", "none", 0)
    return rect(0, 150, 134, 40, "url(#terre)", "none") + terre + (tourne(m, -13, 58, 150) if eau else m) + (fleche(124, 112, 92, 112) if eau else "")
def petit_balcon(casse):
    d = rect(38, 82, 84, 13, BETON) + trait("M118 82V50M42 82V50M42 50H118", GRIS, 2.2)
    return rect(8, 10, 30, 170, BETON) + (tourne(d, 68, 38, 95) + trait("M38 78L44 86L37 92L43 99", ROUGE, 2.6) if casse else d)
figure("facons", 190, ("avant", "Il s'use", deux(barre(0), barre(1)), ("La barre rouille, un peu chaque année.", "On calcule un délai.")),
       ("avant", "Il attend", deux(petit_mur(0), petit_mur(1)), ("Le mur tient, jusqu'à la grande pluie.", "On calcule une fréquence.")),
       ("pire", "Il casse sans prévenir", deux(petit_balcon(0), petit_balcon(1)), ("Rien ne bouge, puis tout tombe.", "On ne calcule pas : on protège.")))


def bougie(x, reste, vent=False, u=10):
    h = reste * u; y = 165 - h; s = trait(f"M{x - 34} 165H{x + 34}", GRIS, 5) + rect(x - 15, 45, 30, 120, "none", "#C3D0D6", 1.2, 'stroke-dasharray="4 4"')
    if h: s += rect(x - 15, y, 30, h, "#F3E3B3") + trait(f"M{x} {y}v-8", ENCRE, 2) + f'<path d="M{x} {y - 34}q{16 if vent else 9} 17 0 27q-9 -10 0 -27z" fill="#E8902A"/>'
    return s
def haut(x, reste, s, c=ENCRE):
    y = 165 - 10 * reste; return trait(f"M{x} {y}V165M{x - 5} {y}h10M{x - 5} 165h10", c, 1.4) + t(x + 10, (y + 165) / 2 + 5, s, c, g=True)
figure("bougie", 185, ("avant", "Au départ", bougie(120, 12) + haut(155, 12, "12 cm"), ("On vient de l'allumer.",)),
       ("avant", "Trois heures après", bougie(120, 6) + haut(155, 6, "6 cm"), ("2 cm par heure : il reste trois heures.",)),
       ("pire", "Le même, en plein courant d'air", bougie(120, 0) + "".join(trait(f"M20 {y}q22 -10 44 0t30 0", "#7FA9BC", 2.4) for y in (70, 95, 120)) + t(155, 150, "plus rien", ROUGE, g=True), ("4 cm par heure : trois heures, et c'est fini.",)))

# ---- Immeuble ancien --------------------------------------------------------------------------------------------------------
P = E["ancien"]["poutre"]; F = E["ancien"]["facade"]; U = 3.4; X0, XI = 25, 25 + F["epaisseur_cm"] * 3.0
def appui(sain, etat):
    fond = XI - 20 * U; ph = 62; y = 88; x_s = XI - sain * U
    mur = poly([(X0, 0), (XI, 0), (XI, y - 6), (fond, y - 6), (fond, y + ph), (XI, y + ph), (XI, 236), (X0, 236)], PIERRE)
    if etat == "repare":
        return mur + rect(fond, y - 6, XI - fond, ph + 6, PIERRE) + rect(XI + 9, y, 300, ph, BOIS) + poly([(XI, y - 14), (XI + 8, y - 14), (XI + 8, y + ph), (XI + 78, y + ph), (XI + 78, y + ph + 9), (XI + 8, y + ph + 9), (XI + 8, y + ph + 44), (XI, y + ph + 44)], SARC, SARC, 1) + trait(f"M{X0 + 28} {y + 14}H{XI + 8}M{X0 + 28} {y + ph + 28}H{XI + 8}", SARC, 4) + trait(f"M{XI + 34} {y + 14}V{y + ph + 9}M{XI + 58} {y + 14}V{y + ph + 9}", SARC, 3) + t(XI + 14, y + ph + 34, "sabot scellé", SARC, g=True, n=15)
    b = rect(fond + 3, y, x_s - fond - 3, ph, "url(#pourri)") + rect(x_s, y, 300, ph, BOIS)
    if etat == "tombe":
        return mur + trait(f"M{XI - 6} {y + ph}l6 0l0 14z", ROUGE, 1.5, f=ROUGE) + tourne(b, -11, fond, y + ph, XI - fond + 5, 46) + fleche(XI + 40, 32, XI + 40, 84) + t(XI + 8, 22, "elle descend", ROUGE, g=True, n=15)
    return mur + b + trait(f"M{x_s} {y + ph + 8}V{y + ph + 32}M{XI} {y + ph + 8}V{y + ph + 32}", ENCRE, 1) + cote(x_s, XI, y + ph + 24, "", ENCRE) + t(XI + 8, y + ph + 29, f"{sain} cm sains", g=True, n=15) + trait("M40 14c-10 20 10 28 0 48", "#5E9DB4", 2.5) + trait("M62 8c-10 22 10 34 0 60", "#5E9DB4", 2.5) + t(XI + 8, 50, "eau de la fuite", "#2F7288", n=15) + trait(f"M{XI + 4} 45H72", "#2F7288", 1.2)
figure("poutre", 236, ("avant", "Aujourd'hui", appui(P["sain_2026_cm"], "la"), (f"Le bout est pourri. {P['sain_2022_cm']} cm de sain en 2022,", f"{P['sain_2026_cm']} en 2026.")),
       ("pire", "Si l'on ne fait rien", appui(P["minimum_cm"] - 2, "tombe"), (f"Sous {P['minimum_cm']} cm, l'appui s'écrase ou glisse.", "La poutre ne retient plus la façade.")),
       ("apres", "Après travaux", appui(0, "repare"), ("Bois pourri coupé, appui refait,", "poutre accrochée au mur.")))


def facade(mm, etat):
    d = mm * .42; y0, y1, b = 34, 222, 46; x = 118; s = rect(0, y1, 300, 40, "url(#terre)", "none")
    for y in (92, 156): s += rect(x + b - 2 - d * (y1 - y) / (y1 - y0), y, 200, 9, BOIS)
    s += poly([(x, y1), (x - d, y0), (x - d + b, y0), (x + b, y1)], PIERRE) + trait(f"M{x} {y1}V{y0 - 22}", GRIS, 1.3, 'stroke-dasharray="6 4"')
    c = [(x - d - 18, y0), (x - d - 18, y0 - 13), (x - d + 14, y0 - 13), (x - d + 14, y0)]; s += rect(x - d + 15, y0 - 13, b - 15, 13, "#E9E1D0")
    if etat == "tombe": return s + tourne(poly(c, "#E9E1D0", ROUGE, 2.2), -38, x - d, y0, -22, 128) + fleche(x - d - 28, 48, x - d - 28, 138) + trait(f"M{x + b} {y1}l-15 -5M{x + b - 1} {y1 - 14}l-13 -4", ROUGE, 2.8) + t(x + b + 12, 212, "le pied s'ouvre", ROUGE, g=True, n=15) + cote(x - d, x, y0 + 26, "") + t(x + b - d + 14, y0 + 6, f"{fr(mm)} mm", ROUGE, g=True)
    if etat == "repare": return s + poly(c, "#E9E1D0", SARC, 2.6) + "".join(trait(f"M{x - d * (y1 - y) / (y1 - y0) - 7} {y - 9}v26M{x - d * (y1 - y) / (y1 - y0) - 7} {y + 4}H{x + 118}", SARC, 3.4) for y in (92, 156)) + t(x + 62, 84, "tirants", SARC, g=True, n=15) + t(x + 34, 20, "pierres scellées", SARC, g=True, n=15)
    return s + poly(c, "#E9E1D0", ROUGE, 2.4, 'stroke-dasharray="5 3"') + t(x + 34, 20, "2 pierres bougent", ROUGE, g=True, n=15) + cote(x - d, x, y0 + 26, "") + t(x + b - d + 14, y0 + 46, f"{mm} mm de travers", g=True, n=15)
lim = (F["epaisseur_cm"] - 2 * F["joints_vides_cm"]) / 3 * 10
figure("facade", 250, ("avant", "Aujourd'hui", facade(F["aplomb_2026_mm"], "la"), ("La façade penche, lentement.", "Les pierres du haut bougent à la main.")),
       ("pire", "Si l'on ne fait rien", facade(lim, "tombe"), ("Les pierres tombent les premières.", f"Le mur, lui, a de la marge jusqu'à {fr(lim)} mm.")),
       ("apres", "Après travaux", facade(F["aplomb_2026_mm"], "repare"), ("Pierres scellées, poutres accrochées.", "Le mur reste penché : on le mesure.")))

# ---- Bâtiment récent --------------------------------------------------------------------------------------------------------
B = E["recent"]["balcon"]; K = 3.6
def balcon(axe, etat):
    y, h = 84, B["epaisseur_cm"] * K; a = y + axe * K; mur = rect(4, 0, 46, 230, BETON)
    dalle = rect(50, y, 150, h, BETON) + trait("M196 84V40M56 40H196M56 84V40", GRIS, 2.4); acier = trait(f"M12 {a:.1f}H190", ROUGE if axe > 3 else "#4A5965", 4)
    if etat == "tombe": return mur + tourne(dalle + trait(f"M50 {a:.1f}H190", "#4A5965", 4), 62, 50, y + h) + trait(f"M50 {y - 2}l7 13l-9 11l8 13l-6 15", ROUGE, 3)
    s = mur + dalle + acier + trait(f"M203 {y}h8M203 {a:.1f}h8M207 {y}V{a:.1f}", ENCRE, 1.3)
    if etat == "repare": s += trait(f"M150 {y + h + 4}V230", SARC, 6) + trait(f"M130 {y + h + 3}H172M136 229H166", SARC, 6) + trait(f"M12 {y + 7}H190", SARC, 4)
    return s
figure("balcon", 230, ("avant", "Sur le plan", balcon(B["axe_plan_cm"], "") + t(60, 160, f"acier à {fr(B['axe_plan_cm'], 1)} cm", g=True, n=15) + t(60, 180, "du dessus", g=True, n=15), ("L'acier est en haut,", "là où la dalle s'étire.")),
       ("pire", "En vrai", balcon(B["axe_mesure_cm"], "") + t(60, 160, f"acier à {fr(B['axe_mesure_cm'], 1)} cm", ROUGE, g=True, n=15), ("Il est descendu au coulage.", "De dessous, rien ne se voit.")),
       ("pire", "Un jour de fête", balcon(B["axe_mesure_cm"], "tombe"), ("Il casse d'un coup,", "au ras du mur.")),
       ("apres", "Ce qu'on fait", balcon(B["axe_mesure_cm"], "repare"), ("Un étai aujourd'hui,", "un renfort au-dessus ensuite.")))

C = E["recent"]["carbonatation"]
def carbo(front, etat):
    x, u = 40, 6.2; f = x + front * u; a = x + C["enrobage_mm"] * u
    s = rect(x, 0, 260, 180, "#F0B9CF", "none") + rect(x, 0, front * u, 180, "#DCDDD9", "none") + trait(f"M{x} 0V180") + trait(f"M{f} 0V180", ROUGE, 2, 'stroke-dasharray="6 4"')
    s += "".join(f'<circle cx="{a + 24:.0f}" cy="{y}" r="24" fill="{"#B4531E" if etat == "atteint" else "#7B8894"}" stroke="{ENCRE}" stroke-width="1.6"/>' for y in (45, 135)) + cote(x, f, 92, f"{fr(front)} mm")
    return s + (rect(x - 9, 0, 9, 180, SARC, SARC) + t(4, 20, "") if etat == "peint" else "".join(fleche(6, y, 34, y, GRIS, 2) for y in (28, 90, 152)))
age = 2026 - E["recent"]["annee"]; dans = age * (C["enrobage_mm"] / C["front_mm"]) ** 2 - age
figure("carbonatation", 180, ("avant", f"Aujourd'hui, à {age} ans", carbo(C["front_mm"], ""), ("Gris : béton que l'air a changé.", f"Rose : béton sain. Acier à {C['enrobage_mm']} mm.")),
       ("pire", f"Dans {fr(dans)} ans environ, sans rien faire", carbo(C["enrobage_mm"], "atteint"), ("L'air a atteint l'acier.", "S'il est mouillé, il rouille.")),
       ("apres", "Avec une peinture qui freine l'air", carbo(C["front_mm"], "peint"), ("Le front n'avance presque plus.", "L'acier reste protégé.")))

O = E["recent"]["poteau"]; dl = O["diametre_mm"] * sqrt(1 - O["perte_section"])
def poteau(etat):
    x, w = 88, 110; s = rect(0, 200, 300, 40, "#BFC4C8", GRIS)
    s += rect(x, 0, w, 200, BETON)
    for b in (x + 18, x + w - 18):
        s += trait(f"M{b} 0V200", "#5F6D79", 8)
        if etat != "repare": s += trait(f"M{b} 135V200", "#B4531E", 8 if etat == "la" else 5)
    s += "".join(trait(f"M{x + 10} {y}H{x + w - 10}", "#5F6D79", 2.5) for y in (30, 75, 120, 165))
    if etat == "repare": return s + rect(x - 9, 118, w + 18, 82, "#A9CDD2", SARC, 2.6, 'fill-opacity=".75"') + trait(f"M{x + 32} 60V200M{x + w - 32} 60V200", SARC, 6) + t(x + w + 14, 160, "béton neuf", SARC, g=True, n=15) + t(x + w + 14, 70, "acier neuf", SARC, g=True, n=15)
    s += rect(0, 193, 300, 7, "#E8F1F4", "#7FA9BC", 1) + t(6, 184, "eau salée", "#2F7288", n=15)
    if etat == "pire": return s + poly([(x, 128), (x + 12, 142), (x + 9, 188), (x, 193)], "#FBFBF9", ROUGE, 2) + poly([(x + w, 122), (x + w - 12, 146), (x + w - 8, 188), (x + w, 193)], "#FBFBF9", ROUGE, 2) + poly([(x - 30, 190), (x - 10, 178), (x - 8, 192)], BETON, ROUGE) + t(x + w + 10, 160, f"{fr(dl, 1)} mm", ROUGE, g=True)
    return s + trait(f"M{x + 5} 140L{x + 8} 190M{x + w - 5} 150L{x + w - 7} 188", ROUGE, 2) + t(x + w + 10, 160, f"{fr(O['mesure_mm'], 1)} mm", g=True)
figure("poteau", 236, ("avant", "Aujourd'hui", poteau("la"), (f"Barres de {O['diametre_mm']} mm, déjà rongées au pied.", "Le béton se fend.")),
       ("pire", "Si l'on ne fait rien", poteau("pire"), ("Un dixième de l'acier est parti :", "le poteau est à renforcer.")),
       ("apres", "Après travaux", poteau("repare"), ("Béton salé retiré, acier complété,", "pied protégé de l'eau.")))

# ---- Pont -------------------------------------------------------------------------------------------------------------------
def pont(etat, w=300, capteurs=None):
    """Deux arches ; la pile s'enfonce de dy. Même dessin au chapitre 5, avec les capteurs."""
    dy = 9 if etat == "pire" else 0; xp = w * .54; g, d = w * .2, w * .9; ys, yt, k = 178, 40, w / 300
    e = rect(0, 138, w, 60, EAU, "none") + rect(0, ys, w, 80, "url(#terre)", "none")
    if etat == "pire": e += trait(f"M{xp - 48 * k} {ys}Q{xp + 2} {ys + 46} {xp + 52 * k} {ys}Z", "none", 0, f=EAU)
    pile = 15 * k; a1 = (xp - pile - g) / 2; a2 = (d - xp - pile) / 2
    e += f'<path d="M-4 {yt}L{xp} {yt + dy}L{w + 4} {yt}V{ys}H{d}A{a2:.1f} {a2 * 1.35 if w < 400 else 92:.1f} 0 0 0 {xp + pile:.1f} {ys + dy}V{ys + 14 + dy}H{xp - pile:.1f}V{ys + dy}A{a1:.1f} {a1 * 1.35 if w < 400 else 92:.1f} 0 0 0 {g} {ys}H-4Z" fill="{PIERRE}" stroke="{ENCRE}" stroke-width="1.6"/>' + trait(f"M-4 {yt - 5}L{xp} {yt - 5 + dy}L{w + 4} {yt - 5}", "#77746B", 9)
    fx = g * .62; fis = f"M{fx} {yt + 4}l6 22l-7 20l8 24l-5 24l5 22"
    if etat == "repare": e += trait(fis, SARC, 3.4) + "".join(f'<circle cx="{xp + a}" cy="{ys + b}" r="9" fill="#9DB8BD" stroke="{SARC}" stroke-width="2"/>' for a, b in ((-44, 7), (-28, 3), (-30, 18), (28, 3), (45, 7), (31, 18), (-12, 24), (6, 24))) + rect(2, ys - 2, g - 6, 32, SARC, SARC, 1, 'fill-opacity=".45"')
    elif etat in ("la", "pire"): e += trait(fis, ROUGE, 5.5 if etat == "pire" else 2.4)
    return e
f = E["pont"]["fissure"]; ouv = R["capteur"]["ouverture_2ans"]
moel = lambda c, dy=0: "".join(rect(x, 100 + dy + k, 15, 10, "#E9E1D0", c, 2.2) for x, k in ((97, 0), (114, -5)))
figure("pont", 240, ("avant", "Aujourd'hui", pont("la") + moel(ROUGE, -2) + t(50, 64, f"{fr(ouv, 1)} mm", ROUGE, g=True, n=15), ("La culée s'ouvre. Deux pierres bougent.", "La pile est posée peu profond.")),
       ("pire", "Si l'on ne fait rien", pont("pire") + moel(ROUGE, 48) + fleche(162, 72, 162, 118) + t(52, 68, f"{f['seuil_mm']} mm", ROUGE, g=True, n=15), ("Le courant creuse, la pile descend.", "La fissure atteint son seuil.")),
       ("apres", "Après travaux", pont("repare") + moel(SARC, -2) + t(196, 226, "enrochements", SARC, g=True, n=15) + t(4, 226, "sol repris", SARC, g=True, n=15), ("Gros blocs autour de la pile.", "Sol repris, fissure et pierres refaites.")))

NOMS = {"I2": (30, 74), "F1": (64, 96), "F2": (166, 66), "F3": (228, 66), "I1": (249, 100), "F4": (249, 132), "T1": (249, 166), "T2": (30, 158)}
def capteurs(rouge):
    s = ""
    for k, (x, y) in NOMS.items():
        y += 9 if rouge and x == 249 else 0; c = ORANGE if k in rouge else "#4A5965"; s += f'<circle cx="{x}" cy="{y}" r="14" fill="{c}" stroke="#fff" stroke-width="2"/>' + t(x, y + 5, k, "#fff", "middle", True, 13.5)
    return s
figure("capteurs", 240, ("avant", "Avant la crue", pont("sain", 460) + capteurs(()), ("F : ouverture d'une fissure. I : inclinaison. T : tassement.", "S'y ajoutent l'air et l'eau : dix capteurs.")),
       ("pire", "Après la crue", pont("pire", 460).replace(ROUGE, "none") + capteurs(("F1", "F4", "I1", "T1")) + trait("M64 45l4 16M60 112l5 18", ROUGE, 2.6) + fleche(277, 58, 277, 98), ("Le courant a creusé sous la pile. En orange : quatre capteurs", "bougent, sans dépasser encore leur propre seuil.")))

# ---- Mur de soutènement -----------------------------------------------------------------------------------------------------
M = E["mur"]; V = 52
def mur(etat):
    x, y1 = 100, 196; y0 = y1 - M["H"] * V; b, h = M["base"] * V, M["tete"] * V; eau = R["mur"]["eau_critique"] * V
    s = rect(0, y1, 300, 50, "url(#terre)", "none"); terre = poly([(x + h, y0 + 2), (300, y0 + 2), (300, y1), (x + b, y1)], "url(#terre)", "none", 0); corps = poly([(x, y1), (x, y0), (x + h, y0), (x + b, y1)], PIERRE); trous = lambda c, e=5: "".join(trait(f"M{x} {y}L{x + h + (y - y0) / (y1 - y0) * (b - h)} {y - 5}", c, e) for y in (y1 - 22, y1 - 60))
    pluie = "".join(trait(f"M{a} 4l-5 16", "#5E9DB4", 2.2) for a in range(150, 300, 22))
    if etat == "pire":
        nappe = poly([(x + h + (1 - eau / (y1 - y0)) * (b - h), y1 - eau), (300, y1 - eau), (300, y1), (x + b, y1)], "url(#mouille)", "none", 0)
        return s + terre + nappe + trait(f"M{x + b} {y1 - eau}H300", "#2F7288", 2) + pluie + tourne(corps, -4, x, y1, -26) + fleche(272, y1 - 22, 196, y1 - 22) + fleche(66, y1 + 16, 26, y1 + 16) + t(178, y1 - eau - 9, f"{fr(R['mur']['eau_critique'], 1)} m d'eau", "#1F5D72", g=True, n=15) + t(76, y1 + 22, "il glisse", ROUGE, g=True, n=15)
    s += terre + corps
    if etat == "repare": return s + pluie + trous(SARC) + trait(f"M{x - 2} {y1 - 22}q-22 4 -24 20M{x - 2} {y1 - 60}q-34 10 -38 58", "#5E9DB4", 3) + rect(228, y1 - 92, 13, 92, "#fff", SARC, 2) + trait(f"M234 {y1 - 14}v10", "#2F7288", 5) + t(180, y1 - 100, "piézomètre", SARC, g=True, n=15) + t(4, y1 + 26, "l'eau sort", "#1F5D72", g=True, n=15)
    return s + trous("#8C7B5A", 4) + "".join(f'<circle cx="{x + 1}" cy="{y}" r="6" fill="{ROUGE}"/>' for y in (y1 - 22, y1 - 60)) + t(6, y1 - 74, "trous bouchés", ROUGE, g=True, n=14.5) + trait(f"M{x - 1} {y1 - 6}q-30 0 -44 6h44z", "none", 0, f="#7FB2C6") + t(4, y1 + 24, "pied humide", "#1F5D72", g=True, n=15)
figure("mur", 240, ("avant", "Aujourd'hui", mur("la"), (f"{fr(M['H'])} m de haut. Sec, il tient.", "Mais l'eau ne peut plus sortir.")),
       ("pire", "Après une fonte et de la pluie", mur("pire"), ("L'eau pousse le mur et le soulève :", "il glisse vers la route.")),
       ("apres", "Après une journée de travail", mur("repare"), ("Trous débouchés : l'eau s'en va.", "Un tube permet de la mesurer.")))
print("croquis :", len(list((ICI / "images").glob("croquis_*.svg"))))
