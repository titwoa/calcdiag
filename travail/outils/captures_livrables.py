"""captures_livrables.py — images de la page Livrables du site : une couverture et une page de chaque PDF, la synthèse et une feuille de saisie de chaque classeur.

    python travail/outils/captures_livrables.py     → web/public/captures/<fichier>_1.webp (carte) et _2.webp (description)
                                                    → web/src/versions.json : la version écrite dans chaque document

La page intérieure d'un PDF se choisit par un texte qu'elle contient : si ce texte disparaît du guide, le programme s'arrête.
Un document plus ancien que ses images n'est pas refait.
"""
import io
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import openpyxl
import pymupdf
from PIL import Image, ImageChops

RACINE = Path(__file__).resolve().parents[2]
PUBLIC, SORTIE = RACINE / "web/public", RACINE / "web/public/captures"
SOFFICE = Path(shutil.which("soffice") or "C:/Program Files/LibreOffice/program/soffice.com")
LARGEUR = 560
PAGES = {
    "guide_investigations_ouvrages-existants": "Sondage pressiométrique : préparer et déclarer",
    "guide_calcul_sol-fondations": "Où poser la presse : l’idéal",
    "guide_calcul_beton-arme": "Plan d’inves",
    "guide_calcul_maconnerie": "Ce que porte le linteau",
    "guide_calcul_bois": "Couper le U en plusieurs pièces",
    "guide_calcul_metal": "Application numérique",
    "note_normes_diagnostic-structure": "Semelle filante",
    "note_diagnostic_bati-ancien": "aspect que prend un matériau",
    "note_pronostic_ouvrages-existants": "En haut, on croit voir la fissure",
    "note_diagnostic_ponts": "aspect que prend un désordre",
    "note_methodes_irp-iqoa-plus": "Fiche IQOA+",
    "note_theorie_maconnerie": "Arc de 4 m de diamètre moyen",
    "note_calcul-structure_python": "Quelle section pour une solive ?",
}

VUES = {"calcdiag_classeur-contre-calcul": ("Poutre bois", "Charges plancher")}      # classeur sans feuille de synthèse : les deux feuilles à montrer


def image(page, rogner=False):
    im = Image.open(io.BytesIO(page.get_pixmap(dpi=200).tobytes("png"))).convert("RGB")
    if rogner:
        x0, y0, x1, y1 = ImageChops.difference(im, Image.new("RGB", im.size, "white")).getbbox()
        im = im.crop((max(0, x0 - 20), max(0, y0 - 20), x1 + 20, y1 + 20))
    return im.resize((LARGEUR, round(im.height * LARGEUR / im.width)), Image.LANCZOS)


def ecrire(nom, *images):
    for i, im in enumerate(images, 1):
        im.save(SORTIE / f"{nom}_{i}.webp", quality=78, method=6)


def a_refaire(f):
    images = [SORTIE / f"{f.stem}_{i}.webp" for i in (1, 2)]
    return not all(i.exists() and i.stat().st_mtime > f.stat().st_mtime for i in images)


def guides():
    for nom, texte in PAGES.items():
        if not a_refaire(PUBLIC / f"guides/{nom}.pdf"):
            continue
        d = pymupdf.open(PUBLIC / f"guides/{nom}.pdf")
        p = next((p for i, p in enumerate(d) if i > 2 and texte in " ".join(p.get_text().split())), None)
        if p is None:
            sys.exit(f"{nom}.pdf : aucune page ne contient « {texte} »")
        ecrire(nom, image(d[0]), image(p))


def classeurs():
    liste = [f for f in (PUBLIC / "classeurs").glob("*.xlsx") if a_refaire(f)]
    if not liste:
        return
    if not SOFFICE.exists():
        print("captures des classeurs : sautées, LibreOffice est absent ; les images versionnées restent.")
        return
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        tmp = Path(tmp)
        for f in liste:                     # seules la saisie et la synthèse s'impriment, chacune sur la largeur d'une page
            b = openpyxl.load_workbook(f)
            vues = VUES.get(f.stem)
            synthese = b[vues[0]] if vues else next(s for s in b if "Synthèse" in s.title)
            saisie = b[vues[1]] if vues else next(s for s in b if s.title in ("Données", "8 carottes ou plus"))
            for s in b:
                s.sheet_state = "visible" if s in (synthese, saisie) else "hidden"
                if f.stem in VUES and s.sheet_state == "hidden": s.print_area = None       # LibreOffice imprime une feuille masquée qui a une zone d'impression
                s.sheet_properties.pageSetUpPr = openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
                s.page_setup.fitToWidth, s.page_setup.fitToHeight = 1, 0
                s.oddHeader.left.text = s.oddHeader.center.text = s.oddHeader.right.text = s.oddFooter.left.text = s.oddFooter.center.text = s.oddFooter.right.text = None
            b.active = b.index(synthese)
            b.save(tmp / f.name)
        subprocess.run([str(SOFFICE), f"-env:UserInstallation={(tmp / 'profil').as_uri()}", "--headless", "--convert-to", "pdf", "--outdir", str(tmp), *map(str, tmp.glob("*.xlsx"))], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=100)
        for f in tmp.glob("*.pdf"):
            with pymupdf.open(f) as d:
                s = 0 if f.stem in VUES else next(i for i, p in enumerate(d) if "Synthèse" in p.get_text()[:400])
                ecrire(f.stem, image(d[s], True), image(d[0 if s else 1], True))


def versions():
    """La version se lit dans le document : couverture du PDF, ligne « Version du site CalcDiag » du classeur."""
    v = {}
    for nom in PAGES:
        with pymupdf.open(PUBLIC / f"guides/{nom}.pdf") as d:
            m = re.search(r"version\s+([A-Z]?\d+(?:\.\d+)*)", d[0].get_text(), re.I)
            r = re.search(r"rév\.\s+([A-Z])\b", d[0].get_text())          # notes théoriques : une lettre
        v[f"{nom}.pdf"] = f"version {m[1]}" if m else r and f"révision {r[1]}"
    for f in sorted((PUBLIC / "classeurs").glob("*.xlsx")):
        b = openpyxl.load_workbook(f, read_only=True)
        m = next((m for s in b for l in s.iter_rows(values_only=True) for c in l if isinstance(c, str) and (m := re.match(r"Version du site CalcDiag, (\d\d/\d\d/\d{4})", c))), None)
        v[f.name] = m and f"version du {m[1]}"
    if manque := [n for n, x in v.items() if not x]:
        sys.exit(f"aucun numéro de version trouvé dans : {', '.join(manque)}")
    (RACINE / "web/src/versions.json").write_text(json.dumps(v, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")


SORTIE.mkdir(parents=True, exist_ok=True)
versions()
guides()
classeurs()
print(f"captures : {len(list(SORTIE.glob('*.webp')))} images, {sum(f.stat().st_size for f in SORTIE.glob('*.webp')) / 1000:.0f} ko")
