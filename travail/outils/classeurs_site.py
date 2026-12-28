"""Classeurs Excel proposés sur le site : copies corrigées des originaux de travail/classeurs, avec leurs résultats enregistrés, dans web/public/classeurs.

Les originaux ne sont jamais modifiés. Chaque correction vérifie d'abord que la cellule contient ce qui est attendu : si l'original change, le programme s'arrête.
Contrôle : des cas tirés au hasard sont calculés par LibreOffice et par un second programme, écrit ici sans reprendre les formules du classeur.
Usage : classeurs_site.py            écrit et contrôle tous les classeurs, un programme par classeur, en même temps
        classeurs_site.py mur poteau seulement ceux-là ; graine=7 : d'autres cas tirés au hasard, sans écrire les fichiers
"""
import datetime, math, random, shutil, statistics, subprocess, sys, tempfile, zipfile
from copy import copy
from pathlib import Path
import numpy as np
import openpyxl
from lxml import etree
from openpyxl.worksheet.datavalidation import DataValidation
from scipy.stats import t as student
import classeurs_ouvrages as ouvrages

RACINE = Path(__file__).resolve().parents[2]
SOURCES = RACINE / "travail/classeurs"
CIBLE = RACINE / "web/public/classeurs"
SOFFICE = Path(shutil.which("soffice") or "C:/Program Files/LibreOffice/program/soffice.com")
JOUR = datetime.date(2026, 12, 28)                    # date de cette version des classeurs : à changer avec leur contenu
MENTION = f"Version du site CalcDiag, {JOUR:%d/%m/%Y}. Pas encore relue par un ingénieur extérieur. Licence EUPL 1.2. Les corrections faites sur l'original sont listées dans la page « Classeurs » du site."


def remplacer(f, a, avant, apres):
    if f[a].value != avant: sys.exit(f"{f.title}!{a} a changé dans l'original : {f[a].value!r}")
    f[a] = apres


def carottes(b):
    b["Informations"]["A3"] = MENTION
    a = b["Synthèse"]["A10"].value; debut = '=IF(COUNTIF(E6:E8,"NOK")=0,'
    if not a.startswith(debut): sys.exit("carottes, Synthèse!A10 a changé")
    b["Synthèse"]["A10"] = '=IF(COUNT(D6:D8)=0,"PAS DE CONCLUSION : aucune méthode n\'est applicable aux essais saisis",' + a[1:] + ")"


def poutre(b):
    b["Lisez-moi"]["A3"] = MENTION
    remplacer(b["Calculs"], "E136", '=IF(N(Données!$E$52)=0,"non mesuré",IF(Données!$E$52>=Données!$E$18,"xc ≥ c : cadres dépassivés (corrosion possible)",IF(Données!$E$52>=Données!$E$18+Données!$E$19,"xc ≥ c + φt : aciers longitudinaux dépassivés","Armatures protégées à ce jour")))',
              '=IF(N(Données!$E$52)=0,"non mesuré",IF(Données!$E$52>=Données!$E$18+Données!$E$19,"xc ≥ c + φt : cadres et aciers longitudinaux dépassivés (corrosion possible)",IF(Données!$E$52>=Données!$E$18,"xc ≥ c : cadres dépassivés (corrosion possible)","Armatures protégées à ce jour")))')
    f = b["Calculs"]                                     # barres du haut tendues au-delà de leur limite : l'axe neutre se recalcule avec leur contrainte plafonnée
    for c in "DE":
        x = f[f"{c}43"].value; D = f"Données!${c}$"
        if not x.startswith("=(-(") or f"{D}59*{D}60" not in x: sys.exit(f"poutre, Calculs!{c}43 a changé")
        x = x[1:]; f[f"{c}43"] = f"=IF({D}59*{D}60*({x}-{c}35)<-{c}24*{x},({c}30+{c}31)/10000*{c}24/(0.8*{D}13*{c}17),{x})"
    remplacer(f, "F43", "racine de 0,8·b·fcd·x² + (As'·Es·εcu − As·fyd)·x − As'·Es·εcu·d' = 0", "racine de 0,8·b·fcd·x² + (As'·Es·εcu − As·fyd)·x − As'·Es·εcu·d' = 0 ; si As' plastifie en traction : (As + As')·fyd/(0,8·b·fcd)")
    # Retrait (7.4.3 (6)) : absent de l'original ; déformation et courbures ajoutées sous les calculs, puis comptées dans les courbures de la feuille Efforts
    for r, modele, l in ((137, 130, ("12. RETRAIT DU BÉTON (humidité 50 %, ciment de classe N)",)), (138, 133, ("Retrait final", "εcs", "‰", "=(IF({h0}<=100,1,IF({h0}<=200,1-0.15*({h0}-100)/100,IF({h0}<=300,0.85-0.1*({h0}-200)/100,MAX(0.7,0.75-0.05*({h0}-300)/200))))*0.85*660*EXP(-0.12*({c}11+8)/10)*1.55*(1-0.5^3)+2.5*MAX(0,{c}11-10))/1000", "kh·εcd,0 + εca, avec h0 = b·h/(b + h) en mm", "EC2 §3.1.4 et annexe B.2")),
                         (139, 133, ("Courbure de retrait, section non fissurée", "κcs,I", "10⁻³/m", "={c}138*{c}102*({c}30*({c}34-{c}103)-{c}31*({c}103-{c}35))/10000/{c}104", "εcs·αe·S/II", "EC2 §7.4.3(6) (7.21)")),
                         (140, 133, ("Courbure de retrait, section fissurée", "κcs,II", "10⁻³/m", "={c}138*{c}102*({c}30*({c}34-{c}106)-{c}31*({c}106-{c}35))/10000/{c}107", "εcs·αe·S/III", "EC2 §7.4.3(6) (7.21)"))):
        for c in "ABCDEFG": f[f"{c}{r}"]._style = copy(f[f"{c}{modele}"]._style)
        f.row_dimensions[r].height = f.row_dimensions[modele].height
        for c, x in zip("ABCDFG", l):
            for k in ("DE" if c == "D" else c): f[f"{k}{r}"] = x.format(c=k, h0=f"(Données!${k}$13*Données!${k}$14/(Données!${k}$13+Données!${k}$14)*1000)") if c == "D" else x
        if len(l) > 1: f[f"D{r}"].number_format = f[f"E{r}"].number_format = "0.000"
    for c in "DE": remplacer(f, f"{c}134", "Retrait non pris en compte (§7.4.3(6)) : le majorer si la poutre est récente.", "Retrait compris (§7.4.3(6)) : voir la partie 12.")
    remplacer(f, "F131", "∫ κ(x)·m̄(x) dx avec κ = ζ·κII + (1 − ζ)·κI", "∫ κ(x)·m̄(x) dx avec κ = ζ·κII + (1 − ζ)·κI, retrait compris")
    g = b["Lisez-moi"]; x = g["B27"].value; g["B27"] = x.replace("retrait non pris en compte", "retrait compris") if "retrait non pris en compte" in x else sys.exit("poutre, Lisez-moi!B27 a changé")
    g = b["Efforts"]
    for r in range(5, 46):
        for col, c in (("Z", "D"), ("AA", "E")):
            x = g[f"{col}{r}"].value
            for i, k in ((107, 140), (104, 139)):
                a = f"*X{r}/(Calculs!${c}$16*1000*Calculs!${c}${i})"
                if x.count(a) != 1: sys.exit(f"poutre, Efforts!{col}{r} a changé")
                x = x.replace(a, f"*(X{r}/(Calculs!${c}$16*1000*Calculs!${c}${i})+Calculs!${c}${k}/1000)")
            g[f"{col}{r}"] = x
    d = b["Données"]; v = DataValidation(type="custom", formula1="FALSE", showErrorMessage=True, errorTitle="Valeur commune", error="Cette valeur est commune aux deux états : la modifier dans la colonne D.")
    d.add_data_validation(v)
    for r in (11, 12, 41, 67):
        remplacer(d, f"E{r}", f"=D{r}", f"=D{r}"); v.add(f"E{r}")
        d[f"G{r}"] = " ".join(x for x in (d[f"G{r}"].value, "Commune aux deux états : modifier la colonne D seulement.") if x)


CLASSEURS = {
    "carottes": ("analyse_carottes_beton_v4.xlsx", "calcdiag_classeur-carottes.xlsx", "Résistance du béton en place, analyse d'essais sur carottes", carottes),
    "poutre": ("Verification_poutre_BA_isostatique_residuelle_EC2.xlsx", "calcdiag_classeur-poutre-beton.xlsx", "Capacité résiduelle d'une poutre en béton armé existante", poutre), **{k: v[:4] for k, v in ouvrages.OUVRAGES.items()}}


def ouvrir(cle):
    if cle in ouvrages.OUVRAGES: b = openpyxl.load_workbook(BRUTS / f"{cle}.xlsx"); CLASSEURS[cle][3](b, MENTION)
    else: b = openpyxl.load_workbook(SOURCES / CLASSEURS[cle][0]); CLASSEURS[cle][3](b)
    return b


def tirer(cle, h, b, i):
    """Saisit un cas au hasard et rend ce que le second calcul attend. Le premier cas des carottes est vide ; celui des ouvrages a une donnée effacée."""
    if cle == "carottes": return cas_carottes(h, b, i == 1)
    if cle == "poutre": return cas_poutre(h, b)
    att = ouvrages.OUVRAGES[cle][4](h, b)
    if i == 1: b["Données"][ouvrages.OUVRAGES[cle][5]] = None; att = None
    return (att,)


LIRE = lambda cle: {"carottes": lire_carottes, "poutre": lire_poutre}.get(cle, ouvrages.lire)


def enregistrer_resultats(f, calcule, cible):
    """Écrit dans chaque cellule à formule le résultat trouvé par LibreOffice : le classeur se lit aussi dans un aperçu qui ne calcule pas."""
    b = openpyxl.load_workbook(calcule, data_only=True); ns = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"; n = 0
    with zipfile.ZipFile(f) as e, zipfile.ZipFile(cible, "w", zipfile.ZIP_DEFLATED) as s:
        for i in e.infolist():
            x = e.read(i)
            if i.filename.startswith("xl/worksheets/sheet"):
                w = b.worksheets[int(i.filename[19:-4]) - 1]; r = etree.fromstring(x)
                for c in r.iter(ns + "c"):
                    if c.find(ns + "f") is None: continue
                    v = w[c.get("r")].value; o = c.find(ns + "v"); o = etree.SubElement(c, ns + "v") if o is None else o; n += 1
                    if isinstance(v, str) and v.startswith("#"): sys.exit(f"{cible.name} : erreur {v} en {w.title}!{c.get('r')}")
                    if isinstance(v, bool): c.set("t", "b"); o.text = str(int(v))
                    elif isinstance(v, (int, float)): c.attrib.pop("t", None); o.text = repr(v)
                    else: c.set("t", "str"); o.text = v or ""
                x = etree.tostring(r, xml_declaration=True, encoding="UTF-8", standalone=True)
            s.writestr(i, x)
    return n


# ---- Second calcul des carottes (fiche D1-7 de l'université Gustave Eiffel, EN 1992-1-1, EN 1990 annexe D)
CLASSES = [(8, "C8/10"), (12, "C12/15"), (16, "C16/20"), (20, "C20/25"), (25, "C25/30"), (30, "C30/37"), (35, "C35/45"), (40, "C40/50"), (45, "C45/55"), (50, "C50/60"), (55, "C55/67"), (60, "C60/75"), (70, "C70/85"), (80, "C80/95"), (90, "C90/105")]
classe = lambda f: next((n for v, n in reversed(CLASSES) if f >= v), "< C8/10")


def in_situ(o, l, fc):
    k1 = 108.748 / (78.898 + .244 * o - 3e-4 * o * o) if fc <= 40 else 106.358 / (81.368 + .2266 * o - 4e-4 * o * o)
    return fc * k1 * (.64 + .18 * l / o)


def grande_serie(x):                                   # x : (diamètre, résistance in situ)
    f = [v for _, v in x]; n = len(f)
    if n < (12 if any(o < 75 for o, _ in x) else 8): return None
    kn = next(k for m, k in ((30, 1.73), (20, 1.76), (16, 1.81), (12, 1.87), (10, 1.92), (8, 2.)) if n >= m); m = statistics.fmean(f); bas = min(f)
    return min(m - kn * max(statistics.stdev(f), .08 * m), bas + (4 if bas >= 20 else 3 if bas >= 16 else 2 if bas >= 12 else 1))


def petite_serie(x, volume):
    f = [v for _, v in x]
    return min(f) if 3 <= len(f) <= 7 and all(o >= 75 for o, _ in x) and max(f) - min(f) <= .15 * statistics.fmean(f) and volume <= 10 else None


def fendage(x):
    f = [.9 * 2 * F * 1000 / (math.pi * o * l) for o, l, F in x]; n = len(f)
    if n < 3: return None
    m = statistics.fmean(f); return (min(m - student.ppf(.95, n - 1) * math.sqrt(1 + 1 / n) * statistics.stdev(f), .7 * m) / .21) ** 1.5


def cas_carottes(h, b, vide=False):
    att = []; requis = h.choice([16, 20, 25, 30, 40]); b["Informations"]["B128"] = requis
    for nom, der, nb in (("8 carottes ou plus", 47, h.randint(5, 34)), ("Moins de 8 carottes", 14, h.randint(2, 7))):
        f = b[nom]; moy, cv, x = h.uniform(12, 60), h.choice([.02, .05, .12, .22]), []; petit = h.random() < .3
        for r in range(8, der + 1):
            for c in "CDFGK": f[f"{c}{r}"] = None
            if r - 8 >= nb or vide: continue
            o = h.choice([50, 65, 80, 100] if petit else [75, 80, 100, 113, 150]); l = round(o * h.uniform(1, 2)); fc = max(5, h.gauss(moy, cv * moy)); garde = h.random() > .1; f[f"C{r}"], f[f"D{r}"], f[f"K{r}"] = o, l, "O" if garde else "N"
            if h.random() < .5: f[f"G{r}"] = fc
            else: f[f"F{r}"] = fc * math.pi * o * o / 4000
            if garde: x.append((o, in_situ(o, l, fc)))
        if nom[0] == "M": v = h.choice([4, 9, 14]); f["M5"] = v; r = petite_serie(x, v)
        else: r = grande_serie(x)
        att.append(None if r is None else r / .85)
    f = b["Fendage"]; nb = 0 if vide else h.randint(2, 20); moy, cv, x = h.uniform(1.5, 4), h.choice([.05, .12, .2]), []
    for r in range(8, 38):
        for c in "CDEFH": f[f"{c}{r}"] = None
        if r - 8 >= nb: continue
        o = h.choice([80, 100, 150]); l = round(o * h.uniform(.9, 2)); F = max(.5, h.gauss(moy, cv * moy)) * math.pi * o * l / 2000; f[f"C{r}"], f[f"D{r}"], f[f"E{r}"], f[f"H{r}"] = o, l, F, "O"; x.append((o, l, F))
    att.append(fendage(x)); return att, requis


def lire_carottes(b, att, requis):
    s, ecarts = b["Synthèse"], []; bons = [a for a in att if a is not None]
    for r, a in zip((6, 7, 8), att):
        v = s[f"C{r}"].value
        ecarts.append((abs(v / a - 1) if isinstance(v, (int, float)) and a else 0. if a is None and v == "non applicable" else math.inf, f"C{r} : {v} contre {a}"))
        if a is not None: ecarts.append((0. if s[f"E{r}"].value == ("OK" if requis / a <= 1 else "NOK") else math.inf, f"E{r}"))
    cl = " / ".join(classe(a) if a is not None else "—" for a in att); ecarts.append((0. if s["B14"].value == cl else math.inf, f"classes : {s['B14'].value} contre {cl}"))
    t = s["A10"].value; attendu = "PAS DE" if not bons else "méthode(s) NOK" if any(requis / a > 1 for a in bons) else "au niveau requis par le calcul"
    ecarts.append((0. if attendu in t else math.inf, f"conclusion : {t}")); return ecarts


# ---- Second calcul de la poutre (EN 1992-1-1, 1re génération)
ACIERS = {"Rond lisse Fe E 22": (215, 1), "Rond lisse Fe E 24": (235, 1), "HA Fe E 40 (Tor, Caron, Nersid…)": (400, 0), "HA Fe E 50": (500, 0)}
PSI = {"A": (.7, .5, .3), "C1": (.7, .7, .6), "E1": (1, .9, .8), "Neige ≤ 1000 m": (.5, .2, 0)}


def cas_poutre(h, b):
    d, q = b["Données"], b["Charges"]; aire = lambda n, o: n * math.pi * o * o / 4e6
    P = dict(L=h.uniform(3.5, 9), t=h.uniform(.2, .4), b=h.uniform(.18, .4), h=h.uniform(.35, .8), x2=h.uniform(.8, 1.4)); E = {"D": {}, "E": {}}
    for k, r in dict(L=11, t=12, b=13, h=14, x2=41).items(): d[f"D{r}"] = P[k]
    for c in "DE":                                      # E : état résiduel, des valeurs différentes dans toutes les cases qu'il admet
        X = E[c]; v = dict(b=(13, P["b"] * (1 if c == "D" else .95)), h=(14, P["h"] * (1 if c == "D" else .97)), c=(18, h.randint(15, 40)), pt=(19, h.choice([6, 8, 10])), n1=(20, h.randint(2, 6)), o1=(21, h.choice([14, 16, 20, 25, 32, 40])), n2=(22, h.randint(0, 4)), o2=(23, h.choice([12, 16, 20])),
                          e=(24, 20), rouille=(25, h.choice([0, .1, .25])), n3=(27, h.randint(0, 4)), o3=(28, h.choice([8, 12, 16])), cs=(29, 25), na=(31, 2), lb=(32, h.randint(120, 400)), a1=(33, h.choice([1, .7])), eta=(34, h.choice([1, .7])), pw=(38, h.choice([6, 8, 10])), br=(39, 2), s1=(40, h.uniform(.1, .25)), s2=(42, h.uniform(.15, .4)),
                          rw=(43, h.choice([0, .2])), fck=(45, h.choice([12, 16, 20, 25, 35])), gc=(55, h.choice([1.5, 1.35])), gs=(56, 1.15), cmin=(61, 1), cmax=(62, h.choice([2.5, 1.5])), phi=(63, h.choice([1.5, 2, 2.5])))
        for k, (r, x) in v.items(): X[k] = x; d[f"{c}{r}"] = x
        X["al"], X["aw"] = h.choice(list(ACIERS)), h.choice(list(ACIERS)); d[f"{c}16"], d[f"{c}36"] = X["al"], X["aw"]
    d["E52"] = E["E"]["xc"] = h.choice([10, 20, 30, 40, 55]); car = [h.uniform(15, 40) for _ in range(h.choice([0, 2, 3, 5, 6]))]
    for i in range(6): d[f"E{46 + i}"] = car[i] if i < len(car) else None
    if len(car) >= 3:
        E["E"]["fck"] = min(statistics.fmean(car) - (7 if len(car) < 7 else 6), min(car) + 4)
        if E["E"]["fck"] < 8:                           # hors de tout béton de structure : on retire les carottes
            for i in range(6): d[f"E{46 + i}"] = None
            E["E"]["fck"] = d["E45"].value
    w = dict(G=25 * P["b"] * P["h"], Q1=0, Q2=0); pts = []
    for r in range(6, 17):
        for c in "CDEGH": q[f"{c}{r}"] = None
    for r, (cas, ty, v) in enumerate([("G", "Surfacique", h.uniform(1, 4)), ("Q1", "Surfacique", h.uniform(1, 4)), ("Q2", "Linéique", h.uniform(0, 4)), ("G", "Ponctuelle", h.uniform(0, 15)), ("Q1", "Ponctuelle", h.uniform(0, 10)), ("Q2", "Ponctuelle", h.uniform(0, 10))], 6):
        q[f"C{r}"], q[f"D{r}"], q[f"E{r}"] = cas, ty, v
        if ty == "Surfacique": g = h.uniform(2, 5); q[f"G{r}"] = g; w[cas] += v * g
        elif ty == "Linéique": w[cas] += v
        else: a = h.uniform(.5, P["L"] - .5); q[f"H{r}"] = a; pts.append((cas, v, a))
    q["C21"], q["C22"] = h.choice(["A", "C1", "E1"]), "Neige ≤ 1000 m"; p1, p2 = PSI[q["C21"].value], PSI["Neige ≤ 1000 m"]
    co = {"ELU": [(1.35, 1.5, 1.5 * p2[0]), (1.35, 1.5 * p1[0], 1.5), (1.35, 0, 0)], "car": [(1, 1, p2[0])], "qp": [(1, p1[2], p2[2])]}; L = P["L"]; K = ("G", "Q1", "Q2")
    M = lambda x, k: w[k] * x * (L - x) / 2 + sum(F * (x * (L - a) if x <= a else a * (L - x)) / L for c, F, a in pts if c == k)
    V = lambda x, k: w[k] * (L / 2 - x) + sum(F * ((L - a) / L if x < a else -a / L) for c, F, a in pts if c == k)
    som = lambda f, x, c: sum(g * f(x, k) for g, k in zip(c, K)); grille = sorted({i * L / 600 for i in range(601)} | {a for *_, a in pts})
    mx = {k: max(som(M, x, c) for x in grille for c in l) for k, l in co.items()}; vm = lambda e: max(abs(som(V, x, c)) for x in (P["t"] / 2 + e, L - P["t"] / 2 - e) for c in co["ELU"])
    return [residuel(P, X, mx, vm, lambda x: som(M, x, co["qp"][0]), aire) for X in E.values()], E["E"]


def residuel(P, X, mx, vm, mqp, aire):
    b_, h_, fck, L = X["b"], X["h"], X["fck"], P["L"]; fyk, lisse = ACIERS[X["al"]]; fyw = ACIERS[X["aw"]][0] / X["gs"]; fyd, fcd = fyk / X["gs"], fck / X["gc"]; fctm = .3 * fck ** (2 / 3); E = 200000
    A1, A2, A3 = (aire(X[n], X[o]) * (1 - X["rouille"]) for n, o in (("n1", "o1"), ("n2", "o2"), ("n3", "o3"))); A = A1 + A2; y1 = X["c"] + X["pt"] + X["o1"] / 2; y2 = X["c"] + X["pt"] + X["o1"] + X["e"] + X["o2"] / 2; d = h_ - (A1 * y1 + A2 * y2) / A / 1000; d3 = (X["cs"] + X["pt"] + X["o3"] / 2) / 1000
    bas, haut = 1e-6, 5.                                # axe neutre par dichotomie sur l'équilibre, aciers tendus supposés plastifiés comme dans le classeur
    s3 = lambda x: max(-fyd, min(fyd, E * .0035 * (x - d3) / x))
    for _ in range(80):
        x = (bas + haut) / 2
        if .8 * b_ * x * fcd + A3 * s3(x) > A * fyd: haut = x
        else: bas = x
    MR = (.8 * b_ * x * fcd * (d - .4 * x) + A3 * s3(x) * (d - d3)) * 1000; k = min(2, 1 + math.sqrt(.2 / d)); z = .9 * d; nu = .6 * (1 - fck / 250)
    def tranchant(s, Al):
        c = max(.18 / X["gc"] * k * (100 * min(.02, Al / b_ / d) * fck) ** (1 / 3), .053 / X["gc"] * k ** 1.5 * math.sqrt(fck)) * b_ * d * 1000; a = aire(X["br"], X["pw"]) * (1 - X["rw"]) / s
        vr = lambda t: (a * z * fyw * t * 1000, b_ * z * nu * fcd * 1000 / (t + 1 / t)); t = max((X["cmin"] + i * (X["cmax"] - X["cmin"]) / 4000 for i in range(4001)), key=lambda t: min(vr(t))); return max(c, min(vr(t))), vr(t)[1], t
    Aa = aire(X["na"], X["o1"]) * (1 - X["rouille"]); V1, Vb, cot = tranchant(X["s1"], Aa); V2, *_ = tranchant(X["s2"], A); vn = vm(0)
    fbd = .6 * (.6 + .06 * fck) if lisse else 2.25 * X["eta"] * (1 if X["o1"] <= 32 else (132 - X["o1"]) / 100) * .7 * fctm / X["gc"]; FE = vn * cot / 2; FR = Aa * 1000 * min(fyd, 4 * fbd * X["lb"] / X["a1"] / X["o1"])
    Ecm = 22000 * ((fck + 8) / 10) ** .3; n = E * (1 + X["phi"]) / Ecm; S = b_ * h_ + n * (A + A3); xi = (b_ * h_ * h_ / 2 + n * (A * d + A3 * d3)) / S; Ii = b_ * (xi ** 3 + (h_ - xi) ** 3) / 3 + n * (A * (d - xi) ** 2 + A3 * (xi - d3) ** 2)
    B = n * (A + A3) / b_; xf = -B + math.sqrt(B * B + 2 * n * (A * d + A3 * d3) / b_); If = b_ * xf ** 3 / 3 + n * (A * (d - xf) ** 2 + A3 * (xf - d3) ** 2); Mc = fctm * 1000 * Ii / (h_ - xi); q = mx["qp"]
    sc = q * xf / If / 1000; ss = n * mx["car"] * (d - xf) / If / 1000; sq = n * q * (d - xf) / If / 1000; r = A / b_ / min(2.5 * (h_ - d), (h_ - xf) / 3, h_ / 2); eps = max(sq - .4 * fctm / r * (1 + E / Ecm * r), .6 * sq) / E; oe = (X["n1"] * X["o1"] ** 2 + X["n2"] * X["o2"] ** 2) / (X["n1"] * X["o1"] + X["n2"] * X["o2"])
    wk = (3.4 * (X["c"] + X["pt"]) + (1.6 if lisse else .8) * .5 * .425 * oe / r) * eps; Ee = Ecm / (1 + X["phi"]) * 1000
    h0 = 1000 * b_ * h_ / (b_ + h_); ecs = (np.interp(h0, [100, 200, 300, 500], [1, .85, .75, .7]) * 561 * math.exp(-.012 * (fck + 8)) * 1.35625 + 2.5 * max(0, fck - 10)) * 1e-6
    ri, rf = (n * ecs * (A * (d - x_) - A3 * (x_ - d3)) / J_ for x_, J_ in ((xi, Ii), (xf, If)))
    def courbure(m): u = 0 if m <= Mc else 1 - .5 * (Mc / m) ** 2; return u * (m / Ee / If + rf) + (1 - u) * (m / Ee / Ii + ri)
    N = 400; f = sum(courbure(mqp(x)) * min(x, L - x) / 2 * (L / N) for x in (L * (i + .5) / N for i in range(N))) * 1000
    return [mx["ELU"] / MR, vm(d) / V1, vn / Vb, vm(P["x2"]) / V2, FE / FR, sc / .45 / fck, ss / .8 / fyk, wk / .4, f / (L * 4)]


def lire_poutre(b, att, X):
    s = b["Synthèse"]; e = [(abs(s[f"{c}{r}"].value / a - 1), f"{c}{r} : {s[f'{c}{r}'].value:.4f} contre {a:.4f}") for c, l in zip("DG", att) for r, a in enumerate(l, 6)]
    t = b["Calculs"]["E136"].value; attendu = "longitudinaux" if X["xc"] >= X["c"] + X["pt"] else "xc ≥ c :" if X["xc"] >= X["c"] else "protégées"
    return e + [(0. if attendu in t else math.inf, f"carbonatation : {t}")]


SEUILS = {"poutre": .015}             # poutre : la flèche et les moments sont intégrés avec un autre découpage
if __name__ == "__main__":
    CIBLE.mkdir(parents=True, exist_ok=True); NB = 40; graine = next((a[7:] for a in sys.argv if a.startswith("graine=")), "27122026"); voulus = [a for a in sys.argv[1:] if a in CLASSEURS]
    if not voulus:
        ps = [subprocess.Popen([sys.executable, "-W", "ignore", __file__, cle, f"graine={graine}"], stdout=subprocess.PIPE, text=True, encoding="utf-8") for cle in CLASSEURS]; sorties = [q.communicate()[0] for q in ps]
        print("".join(sorties), end=""); sys.exit(any(q.returncode for q in ps))
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        lots = {}; BRUTS = Path(tmp) / "bruts"; BRUTS.mkdir()
        for cle, v in ((c, v) for c, v in ouvrages.OUVRAGES.items() if c in voulus): ouvrages.ecrire(v[0], BRUTS / f"{cle}.xlsx")
        for cle in voulus:                               # un lot par classeur, calculés en même temps, chacun avec son profil LibreOffice
            h = random.Random(f"{graine}-{cle}"); D = Path(tmp) / cle; D.mkdir(); b = ouvrir(cle); p = b.properties; p.title, p.creator, p.lastModifiedBy, p.language, p.description = CLASSEURS[cle][2], "Regrain", "Regrain", "fr-FR", MENTION; p.created = p.modified = datetime.datetime.combine(JOUR, datetime.time(12)); b.calculation.fullCalcOnLoad = True; b.save(D / "0.xlsx"); lots[cle] = []
            for i in range(1, NB + 1):
                b = ouvrir(cle); lots[cle].append(tirer(cle, h, b, i)); b.save(D / f"{i}.xlsx")
        ps = {cle: subprocess.Popen([str(SOFFICE), f"-env:UserInstallation={(Path(tmp) / ('profil-' + cle)).as_uri()}", "--headless", "--convert-to", "xlsx", "--outdir", str(Path(tmp) / cle / "s"), *(str(Path(tmp) / cle / f"{i}.xlsx") for i in range(NB + 1))], stdout=subprocess.DEVNULL) for cle in lots}
        for q in ps.values():
            if q.wait(170): sys.exit("LibreOffice a échoué")
        faux = 0
        for cle, l in lots.items():
            _, nom, *_ = CLASSEURS[cle]; e = []
            for i, a in enumerate(l, 1): e += [(x, f"cas {i}, {m}") for x, m in LIRE(cle)(openpyxl.load_workbook(Path(tmp) / cle / "s" / f"{i}.xlsx", data_only=True), *a)]
            ko = [x for x in e if x[0] > SEUILS.get(cle, 1e-6)]; faux += len(ko); fini = [x for x, _ in e if x < math.inf]
            print(f"{cle} : {len(l)} cas, {len(e)} comparaisons, {len(ko)} fautes, écart maximal {max(fini) * 100:.2g} %"); [print("  ", *x) for x in sorted(ko, reverse=True)[:12]]
            if not ko and graine == "27122026":
                f = Path(tmp) / "fini.xlsx"; n = enregistrer_resultats(Path(tmp) / cle / "0.xlsx", Path(tmp) / cle / "s/0.xlsx", f); shutil.copyfile(f, CIBLE / nom); print(f"   {nom} : {n} résultats enregistrés, {(CIBLE / nom).stat().st_size / 1000:.0f} ko")
    sys.exit(bool(faux))
