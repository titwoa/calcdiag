"""Dernières étapes d'un PDF, après Typst : Ghostscript au-delà du seuil, métadonnées, affichage en livre, signets.

    python publier.py <document.typ> <document.pdf> --typst … --gs … [--root DIR] [--seuil 2.5]

Les métadonnées viennent du bloc `#metadata(...) <pdfmeta>` du .typ. Au-delà du seuil, une copie compressée <document>_c.pdf
est écrite à côté ; en deçà, il n'y en a pas. Pas de protection contre la copie : le guide est sous licence libre.
"""
import argparse
import json
import subprocess
from pathlib import Path

import pikepdf
from pikepdf import Dictionary, Name, String


def destinations_fixes(pdf):
    """Typst écrit ses destinations en /XYZ gauche haut 0 : le zoom 0 garde l'état courant de la visionneuse, et en
    doubles pages Sumatra et Foxit arrivent alors ailleurs selon le zoom et la position du moment (un même lien ne
    mène pas deux fois au même endroit). /FitH (18/10/2026) changeait encore le zoom à chaque clic : en « book view,
    fit page », Sumatra 3.7 cessait de suivre les liens des tuiles après cinq ou six allers-retours. /Fit montre la
    page entière, sans zoom ni position à reprendre. Les liens des pages renvoient en plus à une destination
    explicite (la page) plutôt qu'à un nom à chercher dans l'arbre /Dests."""
    def fixe(d):
        if isinstance(d, pikepdf.Dictionary):
            d = d.get("/D")
        if isinstance(d, pikepdf.Array) and len(d) >= 2 and d[1] in (pikepdf.Name("/XYZ"), pikepdf.Name("/FitH")):
            d[1] = pikepdf.Name("/Fit")
            while len(d) > 2:
                del d[len(d) - 1]
            return 1
        return 0

    noms = {}
    if "/Names" in pdf.Root and "/Dests" in pdf.Root.Names:
        for nom, d in pikepdf.NameTree(pdf.Root.Names.Dests).items():
            noms[str(nom)] = d.get("/D") if isinstance(d, pikepdf.Dictionary) else d

    def explicite(d):
        if isinstance(d, (pikepdf.String, pikepdf.Name)):
            cible = noms.get(str(d).lstrip("/"))
            if cible is not None:
                return pikepdf.Array([cible[0], pikepdf.Name("/Fit")])
        return None

    n = 0
    for page in pdf.pages:
        for annot in page.get("/Annots", []):
            if annot.get("/Subtype") != pikepdf.Name("/Link"):
                continue
            if "/Dest" in annot:
                e = explicite(annot.Dest)
                if e is not None:
                    annot.Dest = e
                    n += 1
                else:
                    n += fixe(annot.Dest)
            elif "/A" in annot and annot.A.get("/S") == pikepdf.Name("/GoTo"):
                e = explicite(annot.A.D)
                if e is not None:
                    annot.A.D = e
                    n += 1
                else:
                    n += fixe(annot.A.D)
    a_voir = [pdf.Root.Outlines.get("/First")] if "/Outlines" in pdf.Root else []
    while a_voir:
        item = a_voir.pop()
        if item is None:
            continue
        if "/Dest" in item:
            n += fixe(item.Dest)
        elif "/A" in item and item.A.get("/S") == pikepdf.Name("/GoTo"):
            n += fixe(item.A.D)
        a_voir += [item.get("/First"), item.get("/Next")]
    if "/Names" in pdf.Root and "/Dests" in pdf.Root.Names:
        for _, d in pikepdf.NameTree(pdf.Root.Names.Dests).items():
            n += fixe(d)
    return n


def finir(chemin, m):
    with pikepdf.open(chemin, allow_overwriting_input=True) as pdf:
        with pdf.open_metadata(set_pikepdf_as_editor=False) as x:
            x["dc:title"], x["dc:creator"], x["dc:description"] = m["titre"], [m["auteur"]], m["sujet"]
            x["dc:subject"], x["dc:language"], x["dc:rights"], x["dc:publisher"] = m["mots_cles"], ["fr-FR"], m["droits"], [m["editeur"]]
            x["pdf:Keywords"] = ", ".join(m["mots_cles"])
        pdf.docinfo[Name.Subject] = String(m["sujet"])
        pdf.docinfo[Name("/Version")] = String(m["version"])
        r = pdf.Root
        r.PageLayout, r.PageMode, r.Lang = Name.TwoPageRight, Name.UseOutlines, String("fr-FR")
        prefs = r.get("/ViewerPreferences", Dictionary())
        prefs.DisplayDocTitle = True
        r.ViewerPreferences = prefs
        destinations_fixes(pdf)
        with pdf.open_outline() as o:
            pile, n = list(o.root), 0
            while pile:
                it = pile.pop()
                n, pile = n + 1, pile + list(it.children)
        pdf.save(chemin, object_stream_mode=pikepdf.ObjectStreamMode.generate)
    print(f"OK {chemin.name} : {chemin.stat().st_size / 2**20:.2f} Mo, {n} signets, affichage en livre, métadonnées")


p = argparse.ArgumentParser()
p.add_argument("typ")
p.add_argument("pdf", type=Path)
p.add_argument("--typst", required=True)
p.add_argument("--gs", required=True)
p.add_argument("--root", default=".")
p.add_argument("--seuil", type=float, default=2.5)
a = p.parse_args()
meta = json.loads(subprocess.run([a.typst, "query", "--root", a.root, a.typ, "<pdfmeta>", "--field", "value", "--one"], capture_output=True, encoding="utf-8", check=True).stdout)
leger, sorties = a.pdf.with_name(a.pdf.stem + "_c.pdf"), [a.pdf]
leger.unlink(missing_ok=True)
if a.pdf.stat().st_size / 2**20 > a.seuil:
    subprocess.run([a.gs, "-sDEVICE=pdfwrite", "-dCompatibilityLevel=1.7", "-dPDFSETTINGS=/ebook", "-dNOPAUSE", "-dBATCH", "-dQUIET", "-o", str(leger), str(a.pdf)], check=True)
    sorties.append(leger)
for f in sorties:
    finir(f, meta)
