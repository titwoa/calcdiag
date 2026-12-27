"""Cadre commun des générateurs de classeurs de contre-calcul (styles, feuilles à lignes « grandeur », tableaux,
résolution des clés {cle} en références absolues). Importé par gen_dallage.py et gen_plancher_bois.py."""
import re
import sys
from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.formatting.rule import FormulaRule
from openpyxl.worksheet.datavalidation import DataValidation

NAVY, SECT, INFILL, GREY = "1F3864", "D9E1F2", "FFF2CC", "F2F2F2"
F_BASE = Font(name="Arial", size=10)
F_IN = Font(name="Arial", size=10, color="0000FF")
F_LINK = Font(name="Arial", size=10, color="008000")
F_REF = Font(name="Arial", size=9, color="555555")
F_HEAD = Font(name="Arial", size=10, bold=True, color="FFFFFF")
F_SECT = Font(name="Arial", size=10, bold=True)
F_TITLE = Font(name="Arial", size=14, bold=True, color=NAVY)
F_NUM = Font(name="Arial", size=11, bold=True, color="C00000")
FILL_H = PatternFill("solid", fgColor=NAVY)
FILL_S = PatternFill("solid", fgColor=SECT)
FILL_IN = PatternFill("solid", fgColor=INFILL)
FILL_G = PatternFill("solid", fgColor=GREY)
THIN = Side(style="thin", color="BFBFBF")
BOX = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
WRAP = Alignment(wrap_text=True, vertical="top")

R = {}          # clé -> référence absolue 'Feuille'!$C$n
PENDING = []    # (cellule, formule à résoudre)
REQUIS = []     # nombres à saisir de l'onglet Données : vides ou mal tapés, la synthèse ne conclut pas
VERIF = "⚠ à vérifier dans le texte"


def ref(ws, col, row):
    return f"'{ws.title}'!${col}${row}"


def put(ws, coord, value, font=F_BASE, fill=None, fmt=None, wrap=False, border=False):
    c = ws[coord]
    if isinstance(value, str) and value.startswith("="):
        PENDING.append((c, value))
    else:
        c.value = value
    c.font = font
    if fill:
        c.fill = fill
    if fmt:
        c.number_format = fmt
    if wrap:
        c.alignment = WRAP
    if border:
        c.border = BOX
    return c


def resolve():
    pat = re.compile(r"\{([A-Za-z0-9_]+)\}")
    for c, f in PENDING:
        def rep(m):
            k = m.group(1)
            if k not in R:
                raise KeyError(f"clé inconnue {k} dans {c.parent.title}!{c.coordinate}")
            return R[k]
        c.value = pat.sub(rep, f)


class Sheet:
    """Feuille à lignes « grandeur » : A désignation, B symbole, C unité, D valeur, E formule, F référence, G commentaire."""

    def __init__(self, wb, name, title, intro, first=False):
        self.ws = wb.active if first else wb.create_sheet(name)
        self.ws.title = name
        ws = self.ws
        for col, w in zip("ABCDEFG", (54, 12, 9, 18, 40, 40, 55)):
            ws.column_dimensions[col].width = w
        if not first:
            put(ws, "A1", '="Dossier n° "&{num}&"  –  "&{ouvrage}', F_NUM)
        put(ws, "A2", title, F_TITLE)
        put(ws, "A3", intro, Font(name="Arial", size=9, color="555555"))
        self.row = 5
        self.header(["Désignation", "Symbole", "Unité", "Valeur", "Formule", "Référence", "Commentaire / source"])
        ws.freeze_panes = "A6"
        ws.print_title_rows = "1:5"
        ws.page_setup.orientation = "landscape"
        ws.page_setup.fitToWidth = 1
        ws.page_setup.fitToHeight = 0
        ws.sheet_properties.pageSetUpPr.fitToPage = True

    def header(self, labels, row=None):
        r = row or self.row
        for i, lab in enumerate(labels):
            c = self.ws.cell(row=r, column=i + 1, value=lab)
            c.font, c.fill, c.alignment = F_HEAD, FILL_H, Alignment(wrap_text=True, vertical="center")
        if row is None:
            self.row += 1

    def section(self, text):
        for col in "ABCDEFG":
            self.ws[f"{col}{self.row}"].fill = FILL_S
        put(self.ws, f"A{self.row}", text, F_SECT)
        self.row += 1

    def line(self, key, label, sym, unit, val, formula="", refer="", comment="", kind="calc", fmt="0.00", dv=None):
        ws, r = self.ws, self.row
        put(ws, f"A{r}", label)
        put(ws, f"B{r}", sym)
        put(ws, f"C{r}", unit)
        if kind == "in":
            put(ws, f"D{r}", val, F_IN, FILL_IN, fmt, border=True)
        elif kind == "link":
            put(ws, f"D{r}", val, F_LINK, None, fmt)
        else:
            put(ws, f"D{r}", val, F_BASE, None, fmt)
        put(ws, f"E{r}", formula, F_REF, wrap=True)
        put(ws, f"F{r}", refer, F_REF, wrap=True)
        put(ws, f"G{r}", comment, F_REF, wrap=True)
        if dv is not None:
            dv.add(f"D{r}")
        elif kind == "in" and isinstance(val, (int, float)):
            if not hasattr(self, "dv_nombre"):
                self.dv_nombre = DataValidation(type="decimal", operator="between", formula1="-1000000000", formula2="1000000000",
                                                allow_blank=True, showErrorMessage=True, errorTitle="Nombre attendu",
                                                error="Saisir un nombre, sans unité ni texte.")
                ws.add_data_validation(self.dv_nombre)
            self.dv_nombre.add(f"D{r}")
        if ws.title == "Données" and kind == "in" and isinstance(val, (int, float)):
            REQUIS.append(ref(ws, "D", r))
        if key:
            R[key] = ref(ws, "D", r)
        self.row += 1
        return r

    def note(self, text, height=None):
        ws = self.ws
        ws.merge_cells(start_row=self.row, start_column=1, end_row=self.row, end_column=7)
        put(ws, f"A{self.row}", text, F_REF, wrap=True)
        ws.row_dimensions[self.row].height = height or 15 * (1 + len(text) // 190)
        self.row += 1

    def blank(self, n=1):
        self.row += n


def table(sh, prefix, cols, nrows, kinds, examples=None, widths=None, title_row=True):
    """Tableau horizontal ; enregistre {prefix}_{col}_{i} et {prefix}_{col}_rng.
    cols : liste (clé, entête). kinds[clé] : 'in' ou formule modèle avec # pour le rang et [clé] pour la même ligne."""
    ws = sh.ws
    if title_row:
        sh.header([h for _, h in cols])
    ws.row_dimensions[sh.row - 1].height = 42
    first = sh.row
    colletters = {k: chr(ord("A") + j) for j, (k, _) in enumerate(cols)}
    for i in range(1, nrows + 1):
        r = sh.row
        for j, (k, _) in enumerate(cols):
            L = colletters[k]
            spec = kinds[k]
            R[f"{prefix}_{k}_{i}"] = ref(ws, L, r)
            if isinstance(spec, tuple) and spec[0] == "in":
                v = examples[i - 1].get(k) if examples and i <= len(examples) else None
                put(ws, f"{L}{r}", v, F_IN, FILL_IN, spec[1], border=True)
                if len(spec) > 2 and spec[2] is not None:
                    spec[2].add(f"{L}{r}")
            else:
                f, fmt = spec
                f = f.replace("#", str(i))
                f = re.sub(r"\[([A-Za-z0-9_]+)\]", lambda m: f"{colletters[m.group(1)]}{r}", f)
                put(ws, f"{L}{r}", f, F_BASE, None, fmt, border=True)
        sh.row += 1
    last = sh.row - 1
    for k, L in colletters.items():
        R[f"{prefix}_{k}_rng"] = f"'{ws.title}'!${L}${first}:${L}${last}"
    return first, last


def _formule(v):
    if v in ("", None):
        return "—"
    v = str(v)
    return "=" + v if v.startswith("{") else v


def synthese(wb, name, titre, ident, verifs, avis_ok, avis_ko, capacites, limites, seule=None):
    """Onglet de synthèse au gabarit d'une page Word A4 portrait (modèle : fiches d'H. Thonier).

    Colonnes A à E, environ 17 cm : seule zone à copier dans le rapport (nom défini Zone_a_copier, zone d'impression).
    Colonnes G à I, grisées : référence, onglet de calcul, explication ; informations de travail, à ne pas copier.
    verifs : dicts lab, ex (sollicitation requise), val (sollicitation admissible), t (taux de travail), ref, onglet, expl, fmt (format de B et C).
    capacites : (libellé, formule, format). limites : phrases courtes, imprimées en petit sous la synthèse.
    seule : condition (formule à clés) vraie quand aucune charge n'est demandée ; le bandeau renvoie alors à la capacité
    en l'état, en bleu, au lieu de conclure sur les seuls constats."""
    ws = wb.create_sheet(name)
    f9, f9b, f8 = Font(name="Arial", size=9), Font(name="Arial", size=9, bold=True), Font(name="Arial", size=8, italic=True)
    gris_f, gris_fill = Font(name="Arial", size=8, color="808080"), PatternFill("solid", fgColor="EDEDED")
    entete = PatternFill("solid", fgColor="D9D9D9")
    for col, w in zip("ABCDEFGHI", (44, 11, 11, 7, 15, 2, 30, 18, 60)):
        ws.column_dimensions[col].width = w
    centre = Alignment(horizontal="center", vertical="center", wrap_text=True)

    def ligne_fusionnee(r, valeur, font, height=None, fill=None):
        ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=5)
        c = put(ws, f"A{r}", valeur, font, fill)
        c.alignment = Alignment(wrap_text=True, vertical="center")
        if height:
            ws.row_dimensions[r].height = height

    ligne_fusionnee(1, '="Dossier n° "&{num}&"  –  "&{ouvrage}', f9b)
    ligne_fusionnee(2, titre, Font(name="Arial", size=11, bold=True), 18)
    ligne_fusionnee(3, ident, f9, 24)
    r = 5
    for i, h in enumerate(["Vérification (unité)", "Sollicitation requise", "Sollicitation admissible", "Taux de travail",
                           "Conclusion"]):
        c = ws.cell(row=r, column=i + 1, value=h)
        c.font, c.fill, c.border, c.alignment = f9b, entete, BOX, centre
    ws.row_dimensions[r].height = 26
    for i, h in enumerate(["Référence", "Onglet de calcul", "Explication"]):
        c = ws.cell(row=r, column=7 + i, value=h)
        c.font, c.fill = Font(name="Arial", size=8, bold=True, color="808080"), gris_fill
    put(ws, "G4", "Ne pas copier : informations de travail (références, renvois, explications)",
        Font(name="Arial", size=8, bold=True, italic=True, color="808080"))
    r += 1
    first = r
    for v in verifs:
        put(ws, f"A{r}", v["lab"], f9, border=True).alignment = Alignment(wrap_text=True, vertical="center")
        for col, k in (("B", "ex"), ("C", "val")):
            put(ws, f"{col}{r}", _formule(v.get(k)), f9, fmt=v.get("fmt", "0.00"), border=True).alignment = centre
        put(ws, f"D{r}", _formule(v["t"]), f9b, fmt="0%", border=True).alignment = centre
        put(ws, f"E{r}", f'=IF(ISERROR(D{r}),"ERREUR",IF(ISNUMBER(D{r}),IF(D{r}<=1,"OK","NOK"),""))', Font(name="Arial", size=10, bold=True),
            border=True).alignment = centre
        for col, k in (("G", "ref"), ("H", "onglet"), ("I", "expl")):
            put(ws, f"{col}{r}", v.get(k, ""), gris_f, gris_fill)
        r += 1
    last = r - 1
    R["syn_rng"] = f"'{name}'!$E${first}:$E${last}"
    r += 1
    nko = f'COUNTIF(E{first}:E{last},"NOK")'
    avis = f'IF({nko}=0,"CONCLUSION : {avis_ok}","CONCLUSION : "&{nko}&" {avis_ko}")'
    if seule:
        put(ws, f"G{r}", "=" + seule, gris_f, gris_fill)
        put(ws, f"H{r}", "← capacité seule (aucune charge demandée)", gris_f, gris_fill)
        avis = (f'IF($G${r},"CAPACITÉ EN L\'ÉTAT SEULE (aucune charge demandée) : charges admissibles ci-dessous ; "'
                f'&IF({nko}=0,"constats sur le dallage OK",{nko}&" constat(s) NOK au-dessus"),{avis})')
    # Pas de conclusion si une donnée manque, si un résultat est en erreur ou si rien n'a été vérifié
    nerr = f"SUMPRODUCT(ISERROR(B{first}:D{last})*1)"
    if not seule:
        avis = f'IF(COUNT(D{first}:D{last})=0,"PAS DE CONCLUSION : aucune vérification n\'a pu être faite",{avis})'
    avis = f'IF({nerr}>0,"PAS DE CONCLUSION : "&{nerr}&" résultat(s) en erreur, revoir les données saisies",{avis})'
    if REQUIS:
        nb = f"COUNT({','.join(REQUIS)})"
        avis = (f'IF({nb}<{len(REQUIS)},"PAS DE CONCLUSION : "&({len(REQUIS)}-{nb})&" donnée(s) vide(s) ou mal saisie(s) dans '
                f'l\'onglet Données (écrire 0 si sans objet)",{avis})')
    ligne_fusionnee(r, "=" + avis, Font(name="Arial", size=11, bold=True), 32)
    ws[f"A{r}"].alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    for col in "ABCDE":
        ws[f"{col}{r}"].border = Border(top=Side(style="medium"), bottom=Side(style="medium"),
                                        left=Side(style="medium") if col == "A" else None,
                                        right=Side(style="medium") if col == "E" else None)
    concl = r
    R["syn_avis"] = f"'{name}'!$A${r}"
    r += 2
    ligne_fusionnee(r, "Capacité en l'état", f9b, fill=entete)
    r += 1
    for lab, v, fmt in capacites:
        put(ws, f"A{r}", lab, f9, border=True).alignment = Alignment(wrap_text=True, vertical="center")
        ws.merge_cells(start_row=r, start_column=2, end_row=r, end_column=5)
        put(ws, f"B{r}", v, f9b, fmt=fmt, border=True).alignment = Alignment(horizontal="left", vertical="center")
        r += 1
    r += 1
    for t in limites:
        ligne_fusionnee(r, t, f8, 12 * (1 + len(t) // 105))
        r += 1
    ws.print_area = f"A1:E{r - 1}"
    ws.page_setup.orientation = "portrait"
    ws.page_setup.paperSize = ws.PAPERSIZE_A4
    ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = 1, 1
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    from openpyxl.workbook.defined_name import DefinedName
    ws.defined_names["Zone_a_copier"] = DefinedName("Zone_a_copier", attr_text=f"'{name}'!$A$1:$E${r - 1}")
    red, green, orange = (PatternFill("solid", fgColor=c) for c in ("F8CBAD", "C6EFCE", "FFE699"))
    ws.conditional_formatting.add(f"A{concl}:E{concl}", FormulaRule(formula=[f'IF(ISERROR($A${concl}),TRUE,LEFT($A${concl},6)="PAS DE")'],
                                  fill=orange, stopIfTrue=True))
    ws.conditional_formatting.add(f"E{first}:E{last}", FormulaRule(formula=[f'OR(E{first}="NOK",E{first}="ERREUR")'], fill=red))
    hors = f"NOT($G${concl})" if seule else "TRUE"
    if seule:
        ws.conditional_formatting.add(f"A{concl}:E{concl}", FormulaRule(formula=[f"$G${concl}"],
                                      fill=PatternFill("solid", fgColor="DDEBF7")))
    ws.conditional_formatting.add(f"A{concl}:E{concl}", FormulaRule(formula=[f'AND({nko}>0,{hors})'], fill=red))
    ws.conditional_formatting.add(f"A{concl}:E{concl}", FormulaRule(formula=[f'AND({nko}=0,{hors})'], fill=green))
    ws.conditional_formatting.add(f"E{first}:E{last}", FormulaRule(formula=[f'E{first}="OK"'], fill=green))
    ws.conditional_formatting.add(f"D{first}:D{last}", FormulaRule(formula=[f'AND(ISNUMBER(D{first}),D{first}>1)'], fill=red))
    ws.conditional_formatting.add(f"D{first}:D{last}",
                                  FormulaRule(formula=[f'AND(ISNUMBER(D{first}),D{first}>0.9,D{first}<=1)'], fill=orange))
    ws.sheet_properties.tabColor = "70AD47"
    ws.sheet_view.showGridLines = False
    return ws


def feuille_exigences(wb, name, titre, intro, lignes, cles=None):
    """Onglet « Pour tout vérifier » : pour chaque critère, la valeur existante, la valeur nécessaire pour un taux de
    100 %, le minimum constructif, la valeur retenue (la plus exigeante) et la conclusion.

    lignes : chaînes (titre de section) ou dicts lab, unite, ex (existant), nec (nécessaire), mini (minimum constructif,
    facultatif), sens (">=" : l'existant doit atteindre le retenu ; "<=" : il ne doit pas le dépasser), fmt, quoi (ce
    qu'il faut faire), ref. Les formules portent des clés {cle}, résolues tout de suite avec cles (défaut : R) : appeler
    cette fonction quand toutes les clés du classeur existent."""
    cles = R if cles is None else cles
    pat = re.compile(r"\{([A-Za-z0-9_]+)\}")

    def f(v):
        if v in (None, ""):
            return None
        if isinstance(v, (int, float)):
            return v
        v = pat.sub(lambda m: cles[m.group(1)], v)
        return v if v.startswith("=") else "=" + v

    ws = wb.create_sheet(name)
    for col, w in zip("ABCDEFGHI", (46, 9, 13, 13, 13, 13, 30, 44, 34)):
        ws.column_dimensions[col].width = w
    c = ws["A1"]
    c.value = f('="Dossier n° "&{num}&"  –  "&{ouvrage}') if "num" in cles else None
    c.font = F_NUM
    ws["A2"].value, ws["A2"].font = titre, F_TITLE
    ws["A3"].value, ws["A3"].font = intro, Font(name="Arial", size=9, color="555555")
    ws["A3"].alignment = WRAP
    ws.merge_cells("A3:I3")
    ws.row_dimensions[3].height = 40
    r = 5
    for i, h in enumerate(["Critère", "Unité", "Existant", "Nécessaire (taux 100 %)", "Minimum constructif", "Retenu",
                           "Conclusion", "Ce qu'il faut faire", "Référence"]):
        cc = ws.cell(row=r, column=i + 1, value=h)
        cc.font, cc.fill, cc.alignment = F_HEAD, FILL_H, Alignment(wrap_text=True, vertical="center")
    ws.row_dimensions[r].height = 30
    ws.freeze_panes = "A6"
    r += 1
    first = r
    for ln in lignes:
        if isinstance(ln, str):
            for col in "ABCDEFGHI":
                ws[f"{col}{r}"].fill = FILL_S
            ws[f"A{r}"].value, ws[f"A{r}"].font = ln, F_SECT
            r += 1
            continue
        fmt = ln.get("fmt", "0.00")
        sens = ln.get("sens", ">=")
        lab = f(ln["lab"]) if str(ln["lab"]).startswith("=") else ln["lab"]
        ws[f"A{r}"].value, ws[f"A{r}"].font, ws[f"A{r}"].alignment = lab, F_BASE, WRAP
        ws[f"B{r}"].value, ws[f"B{r}"].font = ln.get("unite", ""), F_BASE
        for col, k in (("C", "ex"), ("D", "nec"), ("E", "mini")):
            cell = ws[f"{col}{r}"]
            cell.value, cell.font, cell.number_format, cell.border = f(ln.get(k)), F_BASE, fmt, BOX
        if sens == ">=":
            ret = f'=IF(AND(D{r}="",E{r}=""),"",MAX(N(D{r}),N(E{r})))'
            ok = f'C{r}>=F{r}*(1-1E-9)'
            res = f'OR(NOT(ISNUMBER(D{r})),C{r}>=D{r}*(1-1E-9))'
        else:
            ret = f'=IF(AND(D{r}="",E{r}=""),"",IF(E{r}="",D{r},IF(D{r}="",E{r},MIN(D{r},E{r}))))'
            ok = f'C{r}<=F{r}*(1+1E-9)'
            res = f'OR(NOT(ISNUMBER(D{r})),C{r}<=D{r}*(1+1E-9))'
        ws[f"F{r}"].value, ws[f"F{r}"].font, ws[f"F{r}"].number_format, ws[f"F{r}"].border = ret, F_SECT, fmt, BOX
        ws[f"G{r}"].value = (f'=IF(OR(F{r}="",NOT(ISNUMBER(C{r}))),"",IF({ok},"suffisant",'
                             f'IF({res},"sous le minimum constructif","à reprendre")))')
        ws[f"G{r}"].font, ws[f"G{r}"].border = F_SECT, BOX
        ws[f"H{r}"].value, ws[f"H{r}"].font, ws[f"H{r}"].alignment = f(ln["quoi"]) if str(ln.get("quoi", "")).startswith("=") \
            else ln.get("quoi", ""), F_BASE, WRAP
        ws[f"I{r}"].value, ws[f"I{r}"].font, ws[f"I{r}"].alignment = ln.get("ref", ""), F_REF, WRAP
        ws.row_dimensions[r].height = 30
        r += 1
    red, green, orange = (PatternFill("solid", fgColor=c) for c in ("F8CBAD", "C6EFCE", "FFE699"))
    ws.conditional_formatting.add(f"G{first}:G{r}", FormulaRule(formula=[f'G{first}="suffisant"'], fill=green))
    ws.conditional_formatting.add(f"G{first}:G{r}", FormulaRule(formula=[f'G{first}="à reprendre"'], fill=red))
    ws.conditional_formatting.add(f"G{first}:G{r}", FormulaRule(formula=[f'G{first}="sous le minimum constructif"'],
                                                                 fill=orange))
    R_ex = f"'{name}'!$G${first}:$G${r}"
    if cles is R:
        R["ex_rng"] = R_ex
    ws.sheet_properties.tabColor = "4472C4"
    ws.page_setup.orientation = "landscape"
    ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = 1, 0
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    return ws, R_ex


AIDE_SYNTHESE = ("Seule la zone A–E de l'onglet de synthèse se copie dans le rapport : zone nommée Zone_a_copier (la choisir "
                 "dans la zone Nom, Ctrl+C, puis dans Word « Collage spécial › Image » ou « Conserver la mise en forme »). "
                 "Elle tient dans la largeur d'une page A4 portrait. Les colonnes grisées G–I sont des informations de "
                 "travail (références, renvois) : ne pas les copier.")


def lisez_moi(wb, titre, textes, lignes):
    """Onglet Lisez-moi : lignes = (titre de rubrique, None) ou (libellé, texte)."""
    L = wb.create_sheet("Lisez-moi")
    L.column_dimensions["A"].width = 30
    L.column_dimensions["B"].width = 120
    put(L, "A1", '="Dossier n° "&{num}', F_NUM)
    put(L, "A2", titre, F_TITLE)
    put(L, "A3", textes, F_SECT)
    communes = [("CODE COULEUR", None), ("Bleu sur fond jaune", "Donnée à saisir."), ("Noir", "Formule : ne pas modifier."),
                ("Vert", "Lien vers une autre feuille."), ("Rouge / orange / vert", "Taux > 1 / taux de 0,9 à 1 / vérifié."),
                ("RAPPORT", None), ("Synthèse", AIDE_SYNTHESE),
                ("Avertissement", "Les mentions « " + VERIF + " » signalent les valeurs non relues dans le texte officiel : "
                                  "à confirmer avant tout usage contractuel.")]
    r = 5
    for a, b in list(lignes) + communes:
        if b is None:
            put(L, f"A{r}", a, F_SECT, FILL_S)
            L[f"B{r}"].fill = FILL_S
        else:
            put(L, f"A{r}", a, F_SECT)
            put(L, f"B{r}", b, F_BASE, wrap=True)
            L.row_dimensions[r].height = 14 * (1 + len(b) // 125)
        r += 1
    return L


def finir(wb, path, order):
    """Ordre des onglets, couleurs, résolution des clés, recalcul à l'ouverture, enregistrement."""
    from openpyxl.workbook.properties import CalcProperties
    wb._sheets = [wb[n] for n in order]
    for w in wb.worksheets:
        w.sheet_view.zoomScale = 90
    wb["Données"].sheet_properties.tabColor = "FFC000"
    resolve()
    wb.calculation = CalcProperties(fullCalcOnLoad=True)
    wb.save(path)
    return dict(R)


def references(wb, textes, lignes):
    """Onglet Références : lignes = (clé, libellé, symbole, unité, valeur, référence, commentaire) modifiables ;
    textes : bibliographie (une phrase par texte)."""
    P = Sheet(wb, "Références", "Références – coefficients et bibliographie",
              "Les valeurs en bleu peuvent être adaptées. « " + VERIF + " » : valeur non relue dans le texte officiel.")
    for ligne in lignes:
        if isinstance(ligne, str):
            P.section(ligne)
            continue
        k, lab, sym, unit, val, refer, *com = ligne
        P.line(k, lab, sym, unit, val, refer=refer, comment=com[0] if com else "", kind="in",
               fmt="0" if isinstance(val, int) and val > 20 else "0.00###")
    P.blank()
    P.section("TEXTES DE RÉFÉRENCE")
    for b in textes:
        P.note(b, 28)
    return P


def reset():
    R.clear()
    PENDING.clear()
    REQUIS.clear()


# ---- Béton armé : classes de béton, nuances d'acier, durabilité (EC2 §4.4.1) -------------------------------------
# Entrées communes aux classeurs d'éléments en béton armé (linteau, poteau…) : classe de résistance ou fck mesuré,
# classe d'exposition, durée d'utilisation, compacité de l'enrobage, nuances des barres et des cadres. Le classeur
# appelle ba_donnees() dans l'onglet Données, ba_references() dans l'onglet Références, puis ba_calculs() dans un
# onglet de calcul, avec les clés de son enrobage mesuré et de son diamètre de cadres.
CLASSES_BETON = [("C12/15", 12), ("C16/20", 16), ("C20/25", 20), ("C25/30", 25), ("C30/37", 30), ("C35/45", 35),
                 ("C40/50", 40), ("C45/55", 45), ("C50/60", 50)]
NUANCES = [("Rond lisse FeE215", 215, "lisse"), ("Rond lisse FeE235", 235, "lisse"), ("HA FeE400", 400, "HA"),
           ("HA FeE500 / B500B", 500, "HA")]
# EC2 Tab. 4.4N : cmin,dur (mm) par classe structurale S1 à S6 (lignes) et groupe d'exposition (colonnes)
GROUPES_EXPO = ["X0", "XC1", "XC2/XC3", "XC4", "XD1/XS1", "XD2/XS2", "XD3/XS3"]
CMIN_DUR = [[10, 10, 10, 15, 20, 25, 30], [10, 10, 15, 20, 25, 30, 35], [10, 10, 20, 25, 30, 35, 40],
            [10, 15, 25, 30, 35, 40, 45], [15, 20, 30, 35, 40, 45, 50], [20, 25, 35, 40, 45, 50, 55]]
# classe d'exposition → (rang du groupe, fck à partir duquel la classe structurale baisse d'un cran, Tab. 4.3N)
EXPOS = [("X0", 1, 30), ("XC1", 2, 30), ("XC2", 3, 35), ("XC3", 3, 35), ("XC4", 4, 40), ("XD1", 5, 40), ("XD2", 6, 40),
         ("XD3", 7, 45), ("XS1", 5, 40), ("XS2", 6, 45), ("XS3", 7, 45)]


def ba_donnees(D, classe="C20/25", expo="XC1", nuance_l="Rond lisse FeE215", nuance_t="Rond lisse FeE215"):
    """Lignes d'entrée béton et armatures dans l'onglet Données ; renvoie les listes déroulantes que ba_references()
    renseigne."""
    l_cl, l_ex, l_nu = (DataValidation(type="list", allow_blank=False) for _ in range(3))
    l_on = DataValidation(type="list", formula1='"Oui,Non"', allow_blank=False)
    l_du = DataValidation(type="list", formula1='"50,100"', allow_blank=False)
    for dv in (l_cl, l_ex, l_nu, l_on, l_du):
        D.ws.add_data_validation(dv)
    D.section("BÉTON ET DURABILITÉ")
    D.line("classe_b", "Classe de résistance du béton (projet, estimation)", "", "—", classe, refer="NF EN 206 ; EC2 Tab. 3.1",
           comment="Liste : feuille Références.", kind="in", fmt="@", dv=l_cl)
    D.line("fck_mes", "fck mesuré en place (laisser vide pour prendre la classe)", "fck", "MPa", None,
           refer="NF EN 13791 ; classeur analyse_carottes", comment="Prime sur la classe s'il est saisi.", kind="in",
           fmt="0.0")
    D.line("expo", "Classe d'exposition (environnement)", "", "—", expo, refer="NF EN 206 Tab. 1 ; EC2 Tab. 4.1",
           comment="XC1 sec ou toujours humide ; XC3 humidité modérée, abrité ; XC4 alternativement humide et sec, "
                   "exposé à la pluie ; XD chlorures hors marins ; XS marins.", kind="in", fmt="@", dv=l_ex)
    D.line("duree", "Durée d'utilisation de projet", "", "ans", 50, refer="EC2 Tab. 4.3N", kind="in", fmt="0", dv=l_du)
    D.line("compac", "Compacité particulière de l'enrobage assurée", "", "—", "Non", refer="EC2 Tab. 4.3N",
           comment="Oui : maîtrise particulière de la qualité du béton d'enrobage (rare sur un ouvrage ancien).",
           kind="in", fmt="@", dv=l_on)
    D.section("NUANCES D'ACIER")
    D.line("nuance_l", "Nuance des barres longitudinales", "", "—", nuance_l, refer="Sondage : lisse ou à verrous ; essai",
           kind="in", fmt="@", dv=l_nu)
    D.line("nuance_t", "Nuance des cadres et étriers", "", "—", nuance_t, kind="in", fmt="@", dv=l_nu)
    return l_cl, l_ex, l_nu


def ba_references(P, dvs):
    """Tables des classes, nuances et enrobages minimaux dans l'onglet Références (Sheet P)."""
    l_cl, l_ex, l_nu = dvs
    ws = P.ws
    P.blank()
    P.section("BÉTON ARMÉ : CLASSES DE RÉSISTANCE (fck), NUANCES (fyk), EXPOSITIONS")
    P.header(["Classe", "fck (MPa)", "", "Nuance", "fyk (MPa)", "Adhérence", ""])
    r0 = P.row
    for col, h in (("H", "Exposition"), ("I", "Groupe"), ("J", "fck pour −1 classe")):
        c = ws[f"{col}{r0 - 1}"]
        c.value, c.font, c.fill = h, F_HEAD, FILL_H
    for i in range(max(len(CLASSES_BETON), len(NUANCES), len(EXPOS))):
        if i < len(CLASSES_BETON):
            put(ws, f"A{P.row}", CLASSES_BETON[i][0])
            put(ws, f"B{P.row}", CLASSES_BETON[i][1], F_IN)
        if i < len(NUANCES):
            put(ws, f"D{P.row}", NUANCES[i][0])
            put(ws, f"E{P.row}", NUANCES[i][1], F_IN)
            put(ws, f"F{P.row}", NUANCES[i][2])
        if i < len(EXPOS):
            put(ws, f"H{P.row}", EXPOS[i][0])
            put(ws, f"I{P.row}", EXPOS[i][1])
            put(ws, f"J{P.row}", EXPOS[i][2], F_IN)
        P.row += 1
    R["L_classe"] = f"'Références'!$A${r0}:$A${r0 + len(CLASSES_BETON) - 1}"
    R["T_fck_cl"] = f"'Références'!$B${r0}:$B${r0 + len(CLASSES_BETON) - 1}"
    R["L_nuance"] = f"'Références'!$D${r0}:$D${r0 + len(NUANCES) - 1}"
    R["T_fyk_nu"] = f"'Références'!$E${r0}:$E${r0 + len(NUANCES) - 1}"
    R["T_adh_nu"] = f"'Références'!$F${r0}:$F${r0 + len(NUANCES) - 1}"
    R["L_expo"] = f"'Références'!$H${r0}:$H${r0 + len(EXPOS) - 1}"
    R["T_grp_ex"] = f"'Références'!$I${r0}:$I${r0 + len(EXPOS) - 1}"
    R["T_fred_ex"] = f"'Références'!$J${r0}:$J${r0 + len(EXPOS) - 1}"
    P.blank()
    P.section("ENROBAGE MINIMAL DE DURABILITÉ cmin,dur (mm), EC2 Tab. 4.4N, selon la classe structurale")
    P.header(["Classe structurale"] + GROUPES_EXPO[:6])
    c = ws[f"H{P.row - 1}"]
    c.value, c.font, c.fill = GROUPES_EXPO[6], F_HEAD, FILL_H
    c0 = P.row
    for i, ligne in enumerate(CMIN_DUR):
        put(ws, f"A{P.row}", f"S{i + 1}")
        for j, v in enumerate(ligne):
            put(ws, f"{chr(ord('B') + j)}{P.row}", v, F_IN)
        P.row += 1
    R["T_cmin"] = f"'Références'!$B${c0}:$H${P.row - 1}"
    P.line("dcdev", "Tolérance d'exécution de l'enrobage", "Δcdev", "mm", 10, refer="EC2 §4.4.1.3 + AN " + VERIF,
           kind="in", fmt="0")
    l_cl.formula1 = "=" + R["L_classe"]
    l_ex.formula1 = "=" + R["L_expo"]
    l_nu.formula1 = "=" + R["L_nuance"]


def ba_calculs(S, c_mes, phi_t):
    """Lignes de calcul : fck, fyk des barres et des cadres, classe structurale, enrobage requis et taux.
    c_mes : clé de l'enrobage mesuré des cadres ; phi_t : clé du diamètre des cadres."""
    S.section("BÉTON, ACIERS, DURABILITÉ")
    S.line("fck", "Résistance caractéristique retenue", "fck", "MPa",
           '=IF({fck_mes}<>"",{fck_mes},INDEX({T_fck_cl},MATCH({classe_b},{L_classe},0)))', "fck mesuré, sinon classe",
           "EC2 Tab. 3.1", fmt="0.0")
    S.line("fyk", "Limite d'élasticité des barres longitudinales", "fyk", "MPa",
           "=INDEX({T_fyk_nu},MATCH({nuance_l},{L_nuance},0))", "", "EC2 §3.2 ; nuance choisie", fmt="0")
    S.line("fywk", "Limite d'élasticité des cadres", "fywk", "MPa", "=INDEX({T_fyk_nu},MATCH({nuance_t},{L_nuance},0))",
           "", "", fmt="0")
    S.line("ha_l", "Adhérence des barres longitudinales", "", "—", "=INDEX({T_adh_nu},MATCH({nuance_l},{L_nuance},0))",
           "", "", fmt="@")
    S.line("cl_S", "Classe structurale retenue", "S", "–",
           '=MAX(1,MIN(6,4+IF({duree}=100,2,0)-IF({fck}>=INDEX({T_fred_ex},MATCH({expo},{L_expo},0)),1,0)'
           '-IF({compac}="Oui",1,0)))', "S4 + 2 (100 ans) − 1 (résistance) − 1 (compacité)", "EC2 Tab. 4.3N " + VERIF,
           fmt="0")
    S.line("cmin_dur", "Enrobage minimal de durabilité", "cmin,dur", "mm",
           "=INDEX({T_cmin},{cl_S},INDEX({T_grp_ex},MATCH({expo},{L_expo},0)))", "", "EC2 Tab. 4.4N", fmt="0")
    S.line("cnom_req", "Enrobage nominal requis des cadres", "cnom", "mm",
           "=MAX({" + phi_t + "},{cmin_dur},10)+{dcdev}", "max(cmin,b ; cmin,dur ; 10) + Δcdev", "EC2 §4.4.1", fmt="0")
    S.line("t_cnom", "Taux : enrobage requis / enrobage mesuré", "", "%", "={cnom_req}/{" + c_mes + "}", "", "",
           "Au-delà de 100 %, l'enrobage ne protège pas les aciers pour l'exposition déclarée.", fmt="0%")
