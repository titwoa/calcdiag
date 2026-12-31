"""illustrations.py — croquis de la note (images/croquis_*.svg) et tableau de bord des huit ponts (tableaux/ponts.html, images/tableau_ponts*.png).

Lit donnees/exemple.json. Tout est dessiné ici : aucune page du Sétra ou du Cerema n'est recopiée. Ponts imaginaires.
"""
import json
import sys
from concurrent.futures import ThreadPoolExecutor
from functools import partial
from pathlib import Path

ICI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ICI.parent / "note_normes_diagnostic-structure/scripts"))
from dessin import BETON, EAU, ENCRE, GRIS, ORANGE, PIERRE, ROUGE, SARC, figure as _figure, fleche, fr, poly, rect, t, tourne, trait
from ecran import CRIT, OK, PROG, VEILLE, capturer as _capturer, page, tuile, tuiles

figure, capturer = partial(_figure, ICI / "images"), partial(_capturer, ICI / "images")
E = json.loads((ICI / "donnees/exemple.json").read_text(encoding="utf-8"))
TERRE, ACIER = "url(#terre)", "#6E7F8D"
point = lambda x, y, r=9: f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{ROUGE}" stroke-width="3"/>'

# ---- Les parties d'un pont --------------------------------------------------------------------------------------------------
def numero(n, x, y, xb, yb):
    return trait(f"M{x} {y}L{xb} {yb}", GRIS, 1.2) + f'<circle cx="{x}" cy="{y}" r="13" fill="{SARC}"/>' + t(x, y + 5, n, "#fff", "middle", True, 14)
s = rect(0, 176, 940, 70, TERRE, "none") + rect(200, 142, 540, 34, EAU, "none")
s += poly([(0, 86), (150, 86), (150, 196), (190, 196), (190, 210), (96, 210), (96, 100), (0, 100)], BETON) + poly([(940, 86), (790, 86), (790, 196), (750, 196), (750, 210), (844, 210), (844, 100), (940, 100)], BETON) + poly([(0, 100), (96, 100), (96, 210), (0, 210)], TERRE, "none", 0) + poly([(940, 100), (844, 100), (844, 210), (940, 210)], TERRE, "none", 0)
for x in (350, 590): s += rect(x - 15, 92, 30, 106, BETON) + rect(x - 62, 198, 124, 18, BETON) + rect(x - 10, 85, 20, 7, "#39434C")
s += rect(134, 85, 14, 5, "#39434C") + rect(792, 85, 14, 5, "#39434C") + rect(120, 60, 700, 25, BETON) + rect(0, 53, 940, 7, "#4B5158", "none") + trait("M124 32H816" + "".join(f"M{x} 32V53" for x in range(124, 820, 43)), ACIER, 2.6) + trait("M120 52v9M820 52v9", ROUGE, 4) + trait("M470 85v14", ACIER, 5)
for n, a in enumerate(((60, 26, 60, 52), (250, 16, 250, 34), (300, 118, 268, 74), (90, 118, 122, 62), (410, 118, 360, 90), (482, 130, 470, 98), (430, 160, 366, 140), (250, 218, 292, 208), (54, 170, 130, 150), (560, 230, 500, 182)), 1): s += numero(n, *a)
figure("parties", 246, ("avant", "Les mots du pont", s, ("1 chaussée et étanchéité · 2 garde-corps · 3 tablier · 4 joint de chaussée · 5 appareil d'appui · 6 gargouille",
       "7 pile · 8 semelle · 9 culée · 10 lit de la rivière")))

# ---- Le point faible de chaque famille ----------------------------------------------------------------------------------------
sol = lambda y=150: rect(0, y, 240, 60, TERRE, "none")
voute = sol() + f'<path d="M0 50H240V150H180A60 62 0 0 0 60 150H0Z" fill="{PIERRE}" stroke="{ENCRE}" stroke-width="1.6"/>' + rect(0, 42, 240, 8, "#4B5158", "none") + point(66, 132) + point(120, 82)
dalle = sol() + rect(0, 60, 240, 26, BETON) + rect(0, 53, 240, 7, "#4B5158", "none") + "".join(rect(x, 86, 14, 78, BETON) for x in (66, 160)) + trait("M20 80H46M88 80H146M188 80H226M42 66H100M136 66H196", ACIER, 3) + point(73, 68) + point(117, 84)
cadre = rect(0, 40, 240, 170, TERRE, "none") + rect(50, 62, 140, 110, BETON) + rect(66, 78, 108, 78, "#FBFBF9") + rect(0, 34, 240, 7, "#4B5158", "none") + point(62, 74) + point(178, 74)
vipp = "".join(poly([(x, 60), (x + 62, 60), (x + 62, 68), (x + 38, 74), (x + 38, 122), (x + 46, 130), (x + 46, 146), (x + 16, 146), (x + 16, 130), (x + 24, 122), (x + 24, 74), (x, 68)], BETON) + "".join(f'<circle cx="{x + a}" cy="{b}" r="4" fill="{ACIER}" stroke="{ENCRE}"/>' for a, b in ((24, 138), (38, 138), (31, 124))) for x in (16, 89, 162)) + rect(8, 46, 224, 14, BETON) + rect(8, 40, 224, 7, "#4B5158", "none") + point(120, 134, 15)
prad = sol() + rect(-5, 62, 200, 52, BETON) + rect(200, 62, 60, 52, BETON) + rect(-5, 55, 245, 7, "#4B5158", "none") + trait("M0 98H190M0 106H190M206 98H240M206 106H240", ACIER, 2.4) + rect(176, 124, 46, 40, BETON) + rect(182, 114, 12, 10, "#39434C") + trait("M197 55V120", "#2F7288", 3) + point(186, 102, 13)
mixte = rect(8, 50, 224, 18, BETON) + rect(8, 43, 224, 7, "#4B5158", "none") + "".join(rect(x - 20, 68, 40, 7, ACIER) + rect(x - 3, 75, 6, 72, ACIER) + rect(x - 26, 147, 52, 9, ACIER) for x in (60, 180)) + trait("M64 80L176 142M176 80L64 142", ACIER, 3) + point(60, 144, 13)
enrob = rect(8, 60, 224, 62, BETON) + rect(8, 53, 224, 7, "#4B5158", "none") + "".join(rect(x - 14, 72, 28, 5, ACIER) + rect(x - 2, 77, 4, 40, ACIER) + rect(x - 14, 117, 28, 6, "#B4531E") for x in (36, 78, 120, 162, 204)) + point(120, 120, 15)
buse = rect(0, 40, 240, 170, TERRE, "none") + rect(0, 34, 240, 7, "#4B5158", "none") + f'<circle cx="120" cy="116" r="54" fill="#FBFBF9" stroke="{ACIER}" stroke-width="7"/><path d="M75 140a54 54 0 0 0 90 0z" fill="{EAU}"/>' + point(75, 140) + point(165, 140)
figure("familles_1", 190, ("avant", "Voûte", voute, ("Les naissances, la clé.",)), ("avant", "Pont-dalle", dalle, ("Sous-face, et dessus sur pile.",)), ("avant", "Cadre", cadre, ("Les angles.",)), ("avant", "Poutres à câbles (VIPP)", vipp, ("Le talon et ses câbles.",)))
figure("familles_2", 190, ("avant", "Poutres à torons (PRAD)", prad, ("L'about, sous le joint.",)), ("avant", "Pont mixte", mixte, ("La membrure basse.",)), ("avant", "Poutrelles enrobées", enrob, ("L'aile du dessous.",)), ("avant", "Buse métallique", buse, ("La ligne d'eau.",)))

# ---- L'échelle IQOA -----------------------------------------------------------------------------------------------------------
def classe(n):
    s = sol(140) + rect(18, 78, 12, 70, BETON) + rect(142, 78, 12, 70, BETON) + trait("M0 34H176M6 34V52M46 34V52M86 34V52M126 34V52M166 34V52", ACIER, 2.4); d = rect(-4, 52, 184, 26, BETON)
    if n >= 1: s += trait("M60 78v8M64 78v12", "#8C7B5A", 2.4)
    if n == 2: s += trait("M100 52V96M106 52V110M112 52V90", "#2F7288", 3)
    if n >= 3: d += poly([(56, 78), (62, 70), (108, 69), (116, 78)], "#FBFBF9", ROUGE, 1.8) + trait("M58 73H114", "#B4531E", 3)
    if n == 4: d += trait("M84 52l5 9l-7 8l4 9", ROUGE, 3.2) + trait("M40 78l4 -14M128 78l-4 -14", ROUGE, 2)
    return s + (d if n < 4 else trait("M-4 52Q86 66 180 52V78Q86 92 -4 78Z", ENCRE, 1.6, f=BETON) + trait("M56 87Q86 90 116 87", "#B4531E", 3.5) + trait("M84 60l5 10l-7 8l4 9", ROUGE, 3.2) + trait("M38 84l4 -14M130 84l-4 -14", ROUGE, 2.2))
figure("iqoa", 180, ("avant", "1", classe(0), ("Bon état.", "Entretien courant.")), ("avant", "2", classe(1), ("Défaut mineur.", "Pas d'urgence.")), ("avant", "2E", classe(2), ("L'eau attaque.", "Entretien urgent.")),
       ("pire", "3", classe(3), ("Structure altérée.", "À réparer.")), ("pire", "3U", classe(4), ("Gravement altérée.", "Réparer d'urgence.")))

# ---- Les trois creusements ----------------------------------------------------------------------------------------------------
def creux(n):
    pile = lambda x, h=112: rect(x - 9, 0, 18, h, BETON) + rect(x - 34, h, 68, 13, BETON); s = rect(0, 40, 300, 170, EAU, "none") + pile(150)
    if n == 1: return s + poly([(0, 116), (110, 116), (110, 125), (190, 125), (190, 116), (300, 116), (300, 210), (0, 210)], TERRE, "none", 0) + rect(116, 112, 68, 13, BETON) + trait("M0 84H300", GRIS, 1.6, 'stroke-dasharray="6 5"') + "".join(fleche(x, 86, x, 113, ROUGE, 2.2) for x in (40, 90, 210, 260)) + t(8, 76, "ancien lit", GRIS, n=14.5)
    if n == 2: return rect(0, 0, 300, 210, EAU, "none") + "".join(poly([(118, y), (128, y - 11), (172, y - 11), (182, y), (172, y + 11), (128, y + 11)], BETON) for y in (62, 148)) + trait("M0 62C70 62 90 105 150 105S230 62 300 62M0 148C70 148 90 105 150 105S230 148 300 148M0 105H280", "#2F7288", 2) + fleche(196, 105, 246, 105) + trait("M8 6V204M292 6V204", GRIS, 0) + t(8, 20, "vue de dessus", GRIS, n=14.5)
    return s + trait("M0 84H92C104 128 118 138 128 138H176C196 134 204 100 214 84H300V210H0Z", "none", 0, f=TERRE) + rect(116, 112, 68, 13, BETON) + trait("M92 60H132q8 0 8 12v26q0 12 -12 12q-12 -2 -10 -14", ROUGE, 2.8) + fleche(20, 60, 90, 60, "#2F7288", 2.4)
figure("creux", 205, ("avant", "Général", creux(1), ("La crue remue tout le fond,", "d'une rive à l'autre.")), ("avant", "Rétrécissement", creux(2), ("Entre les piles, l'eau est serrée :", "elle accélère et creuse.")), ("pire", "Local", creux(3), ("Le courant plonge devant la pile", "et fouille sous la semelle.")))

# ---- Le pont d'exemple : avant, sans rien faire, après ----------------------------------------------------------------------
se, da = E["semelle"], E["dalle"]
def pile(etat):
    y = 96; bas = y + 46; p = rect(138, 0, 24, bas - 12, BETON) + rect(100, bas - 12, 100, 14, BETON); eau = rect(0, 46, 300, 50, EAU, "none")
    lit = {"la": f"M0 {y}H70Q96 {y + 26} 126 {y + 18}L138 {y}H300V230H0Z", "pire": f"M0 {y}H40Q80 {bas + 34} 142 {bas + 26}Q158 {bas + 16} 164 {bas + 2}H204L222 {y}H300V230H0Z", "apres": f"M0 {y}H300V230H0Z"}[etat]
    eau += trait(lit.replace("V230H0Z", f"V{y - 30}H0Z"), "none", 0, f=EAU) if etat != "apres" else ""
    fond = trait(lit, "none", 0, f=TERRE)
    if etat == "apres": return eau + fond + p + "".join(f'<circle cx="{a}" cy="{y + b}" r="11" fill="#9DB8BD" stroke="{SARC}" stroke-width="2"/>' for a, b in ((84, 4), (106, 0), (126, 6), (95, 20), (117, 22), (174, 6), (194, 0), (216, 4), (183, 22), (205, 20))) + fleche(12, 66, 62, 66, SARC) + t(6, 38, "courant redressé", SARC, g=True, n=14.5) + t(150, 200, "enrochements", SARC, "middle", True, 15)
    if etat == "pire": return eau + fond + tourne(p, -5, 200, bas) + fleche(30, 62, 84, 100) + t(150, 206, "la semelle perd son appui", ROUGE, "middle", True, 15)
    return eau + fond + p + fleche(16, 58, 70, 84, "#2F7288") + t(6, 38, "courant de biais", "#2F7288", g=True, n=14.5) + t(150, 176, f"semelle à {fr(se['profondeur'], 1)} m sous le lit", ENCRE, "middle", True, 15)
figure("pile", 220, ("avant", "Aujourd'hui", pile("la"), ("Une fosse au pied. Personne n'a", "sondé le lit depuis neuf ans.")), ("pire", f"Après la crue de {E['crue_retour']} ans", pile("pire"), ("Le trou passe sous la semelle.", "La pile penche, le tablier casse.")), ("apres", "Après travaux", pile("apres"), ("Banc de galets enlevé,", "semelle protégée.")))

def section(etat):
    s = rect(0, 44, 300, 9, "#4B5158", "none") + rect(0, 53, 300, 82, BETON); barres = (46, 106, 166, 226); r = {"la": 9.5, "pire": 7.5, "apres": 9.5}[etat]
    if etat == "apres": s += rect(0, 49, 300, 6, SARC, SARC, 1) + poly([(80, 135), (92, 112), (242, 112), (254, 135)], "#A9CDD2", SARC, 2) + t(8, 36, "étanchéité refaite", SARC, g=True, n=15) + t(168, 160, "béton refait", SARC, "middle", True, 15)
    else:
        s += "".join(trait(f"M{x} 8q-4 10 0 16", "#5E9DB4", 2.4) for x in (30, 60, 90)) + trait("M72 44q8 40 -4 66", "#5E9DB4", 3, 'stroke-dasharray="5 4"')
        s += poly([(92, 135), (98, 118), (118, 118), (124, 135)], "#FBFBF9", ROUGE, 2) if etat == "la" else poly([(28, 135), (40, 110), (240, 110), (252, 135)], "#FBFBF9", ROUGE, 2) + "".join(poly([(x, 172), (x + 20, 166), (x + 24, 180), (x + 5, 184)], BETON, ROUGE) for x in (70, 128, 190))
    return s + "".join(f'<circle cx="{x}" cy="121" r="{r}" fill="{"#B4531E" if etat != "apres" else "#7B8894"}" stroke="{ENCRE}" stroke-width="1.4"/>' for x in barres) + (t(150, 160, f"barre de {da['diametre_mm']} mm, {fr(da['mesure_mm'], 1)} mesurés", ENCRE, "middle", True, 15) if etat == "la" else "")
figure("dalle", 190, ("avant", "Aujourd'hui", section("la"), ("L'eau traverse la dalle.", "Quelques éclats en dessous.")), ("pire", "Si l'on ne fait rien", section("pire"), ("Les barres maigrissent, le béton tombe.", "Il faut limiter le tonnage.")), ("apres", "Après travaux", section("apres"), ("D'abord couper l'eau, au-dessus.", "Ensuite réparer, en dessous.")))

# ---- Tableau de bord des huit ponts -------------------------------------------------------------------------------------------
B = E["tableau_de_bord"]; P = B["ponts"]; FILES = ("Agir", "Aller voir", "Programmer", "Suivre"); COUL = dict(zip(FILES, (CRIT, PROG, "#1a5276", "#65635d"))); CL = {"1": "#2a9134", "2": "#5f8f10", "2E": "#a87a00", "3": "#c96500", "3U": "#c1272d"}; age = lambda p: B["annee"] - p["vu"]
def file(p):
    """Même règle que dans la note (chapitre 4) ; les deux s'arrêtent si une file change."""
    return "Agir" if p["s"] or p["classe"] == "3U" else "Aller voir" if age(p) > B["delai_visite"] or p["cache"] else "Programmer" if p["evolution"] in ("évolutif", "en aggravation") and p["classe"] in ("2E", "3") else "Suivre"
assert [[p["id"] for p in P if file(p) == f] for f in FILES] == [["P1", "P6"], ["P3", "P4", "P8"], ["P7"], ["P2", "P5"]], "une file a changé : relire le chapitre 4 et l'annexe"
nb = lambda f: sum(bool(f(p)) for p in P); etiq = lambda p: f'<span class="etiq" style="background:{CL[p["classe"]]}">{p["classe"]}</span>' + (f' <span class="etiq" style="background:{CRIT}">S</span>' if p["s"] else "")
QUOI = {"P1": "Barrière devant le garde-corps, aujourd'hui", "P6": "Fermer aux poids lourds, contrôler la soudure", "P3": "Ouvrir une gaine, regarder les câbles", "P4": "Visiter : la cote date de 2017", "P8": "Visiter : la cote date de 2019", "P7": "Rejointoyer, date donnée par le pronostic", "P2": "Même photo dans un an", "P5": "Rien de plus que l'entretien"}
colonnes = "".join(f'<div class="bloc" style="padding:0;overflow:hidden;margin:0"><div style="background:{COUL[f]};color:#fff;font-weight:650;padding:7px 11px;display:flex;justify-content:space-between"><span>{f}</span><span>{nb(lambda p: file(p) == f)}</span></div>' + "".join(f'<div style="padding:9px 11px;border-bottom:1px solid #eceae4"><b>{p["id"]}</b> {etiq(p)}<br>{p["nom"]}<br><span style="color:#45443f;font-size:13.5px">{p["raison"]}</span></div>' for p in P if file(p) == f) + "</div>" for f in FILES)
part = lambda p: f'<div style="display:flex;align-items:center;gap:7px"><span class="piste" style="width:90px;height:11px"><i style="width:{p["part"]}%;background:{CL[p["classe"]]}"></i></span>{p["part"]} %</div>' if p["part"] else "–"
lignes = "".join(f'<tr><td><b>{p["id"]}</b></td><td>{etiq(p)}</td><td>{part(p)}</td><td>{p["evolution"]}</td><td class="n" style="{"color:#a32320;font-weight:650" if age(p) > B["delai_visite"] else ""}">{p["vu"]}</td><td>{p["cache"] or "–"}</td><td><i class="p" style="background:{COUL[file(p)]}"></i>{QUOI[p["id"]]}</td></tr>' for f in FILES for p in P if file(p) == f)
corps = '<section><h2>1 · Aujourd\'hui</h2>' + tuiles(tuile("Ponts suivis", len(P), "un petit réseau", ""), tuile("Danger pour les usagers", nb(lambda p: p["s"]), "mention S", "crit"), tuile("Cotes trop vieilles", nb(lambda p: age(p) > B["delai_visite"]), f"plus de {B['delai_visite']} ans", "prog"), tuile("Parties jamais vues", nb(lambda p: p["cache"]), "à aller voir", "prog"), tuile("Évolution inconnue", nb(lambda p: p["evolution"] == "inconnue"), "personne ne sait", "veille")) + '</section>'
corps += f'<section><h2>2 · Quatre files</h2><p class="chapeau">Chaque pont est dans une seule file. La règle est toujours la même.</p><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:10px;align-items:start">{colonnes}</div></section>'
corps += f'<section><h2>3 · Ce qu\'on fait, pont par pont</h2><div class="bloc"><table><tr><th></th><th>Cote</th><th>Étendue</th><th>Évolution</th><th class="n">Vu en</th><th>Jamais vu</th><th>Suite</th></tr>{lignes}</table></div></section>'
tete = ("Huit ponts : qui d'abord ?", "Lu dans les fiches IQOA+ · ponts imaginaires", f"Situation au<br><b>31/12/{B['annee']}</b>")

if __name__ == "__main__":
    (ICI / "tableaux").mkdir(exist_ok=True); (ICI / "tableaux/ponts.html").write_text(page(*tete, corps, "Aucun pont montré ici n'existe."), encoding="utf-8", newline="\n")
    print(capturer("ponts", page(*tete, corps, ""))); print("croquis :", len(list((ICI / "images").glob("croquis_*.svg"))))
