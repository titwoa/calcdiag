"""Injecte les métadonnées, règle l'affichage et protège les PDF avec pikepdf.

Script commun à tous les projets de Documents\\Travail (étape d de la chaîne de publication).

Les métadonnées sont lues dans le bloc `#metadata(...) <pdfmeta>` du fichier .typ (via `typst query`), puis écrites :
  - dans le dictionnaire Info (Titre, Auteur, Sujet, Mots-clés, Éditeur, Droits, Version) ;
  - dans le flux XMP (Dublin Core, XMP, PDF).
L'affichage est réglé en mode « livre » : deux pages en vis-à-vis, couverture seule à droite (/TwoPageRight),
panneau des signets ouvert (/UseOutlines).
La protection (par défaut) chiffre le PDF en AES-256 : il s'ouvre sans mot de passe, s'imprime, reste lisible par
les outils d'accessibilité, mais la copie du texte et des images, la modification et l'assemblage sont interdits.
Le mot de passe propriétaire (celui qui lève ces restrictions) est lu dans la variable d'environnement
PDF_MOT_DE_PASSE_PROPRIETAIRE (à mettre dans le .env) ; à défaut, un mot de passe aléatoire est tiré et jamais
affiché : le PDF se régénère alors depuis la source si on doit le modifier.
Ces restrictions sont respectées par les lecteurs courants, mais ne sont pas une protection absolue.

Usage : python pdf_meta.py document.typ document.pdf [document_c.pdf ...] [--root DIR] [--font-path DIR]
                           [--sans-protection]
"""
import argparse
import json
import os
import secrets
import subprocess
from pathlib import Path

import pikepdf
from pikepdf import Dictionary, Name, String


def lire_meta(typ: Path, root: str | None, font_path: str | None) -> dict:
    cmd = ["typst", "query", str(typ), "<pdfmeta>", "--field", "value", "--one"]
    if root:
        cmd += ["--root", root]
    if font_path:
        cmd += ["--font-path", font_path]
    out = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return json.loads(out)


def protection() -> pikepdf.Encryption:
    proprietaire = os.environ.get("PDF_MOT_DE_PASSE_PROPRIETAIRE") or secrets.token_urlsafe(24)
    droits = pikepdf.Permissions(
        accessibility=True,       # lecteurs d'écran
        extract=False,            # pas de copie du texte ni des images
        modify_annotation=False,
        modify_assembly=False,
        modify_form=False,
        modify_other=False,
        print_lowres=True,
        print_highres=True,
    )
    return pikepdf.Encryption(owner=proprietaire, user="", R=6, allow=droits)


def traiter(pdf_path: Path, m: dict, proteger: bool) -> None:
    titre = m["titre"]
    auteurs = list(m.get("auteurs", []))
    sujet = m.get("sous_titre", "")
    mots = list(m.get("mots_cles", []))

    with pikepdf.open(pdf_path, allow_overwriting_input=True) as pdf:
        # XMP (met aussi à jour le dictionnaire Info correspondant)
        with pdf.open_metadata(set_pikepdf_as_editor=False) as x:
            x["dc:title"] = titre
            x["dc:creator"] = auteurs
            x["dc:description"] = sujet
            x["dc:subject"] = mots
            x["dc:language"] = [m.get("langue", "fr-FR")]
            x["dc:rights"] = m.get("droits", "")
            x["dc:publisher"] = [m.get("editeur", "")]
            x["pdf:Keywords"] = ", ".join(mots)
            x["xmp:CreateDate"] = m.get("date", "")
            x["xmp:CreatorTool"] = "Typst + Regrain"
        # Champs Info complémentaires
        pdf.docinfo[Name.Subject] = String(sujet)
        pdf.docinfo[Name("/Publisher")] = String(m.get("editeur", ""))
        pdf.docinfo[Name("/Rights")] = String(m.get("droits", ""))
        pdf.docinfo[Name("/Version")] = String(m.get("version", ""))

        # Affichage « livre » + panneau des signets
        root = pdf.Root
        root.PageLayout = Name.TwoPageRight
        root.PageMode = Name.UseOutlines
        root.Lang = String(m.get("langue", "fr-FR"))
        prefs = root.get("/ViewerPreferences", Dictionary())
        prefs.DisplayDocTitle = True  # titre dans la barre de la fenêtre
        root.ViewerPreferences = prefs

        nb_signets = 0
        with pdf.open_outline() as o:
            pile = list(o.root)
            while pile:
                it = pile.pop()
                nb_signets += 1
                pile.extend(it.children)
        if proteger:
            pdf.save(pdf_path, encryption=protection())
        else:
            pdf.save(pdf_path, encryption=False)
    etat = "protégé (AES-256, copie interdite)" if proteger else "non protégé"
    print(f"Métadonnées : {pdf_path.name} — « {titre} », mode livre, {nb_signets} signet(s), {etat}")


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("typ", type=Path)
    p.add_argument("pdfs", type=Path, nargs="+")
    p.add_argument("--root")
    p.add_argument("--font-path")
    p.add_argument("--sans-protection", action="store_true")
    a = p.parse_args()
    meta = lire_meta(a.typ, a.root, a.font_path)
    traites = 0
    for pdf in a.pdfs:
        if pdf.exists():
            traiter(pdf, meta, not a.sans_protection)
            traites += 1
    if not traites:
        raise SystemExit("Aucun des PDF indiqués n'existe.")


if __name__ == "__main__":
    main()
