"""etat_pdf.py — état de chaque PDF du projet : présent, à jour, nombre de pages.

Un PDF est à jour si ses sources n'ont pas changé depuis sa fabrication : leur empreinte est notée dans livrables/etat-pdf.json.
Les dates des fichiers ne servent pas : elles changent quand on copie le dépôt sur un autre ordinateur.

    python travail/outils/etat_pdf.py                   affiche l'état
    python travail/outils/etat_pdf.py --fait guides     note que ces PDF viennent d'être refaits
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import pymupdf

PROJET = Path(__file__).resolve().parents[2]
ETAT = PROJET / "livrables/etat-pdf.json"
# Sans note_technique_mdl.typ, que seules les notes théoriques emploient
MODELES = ["travail/assets/templates/[!n]*.typ"]
# Croquis suivis par leurs programmes : le départ des hachures change un peu à chaque dessin
GUIDES = ["travail/guides_calcul/*.typ", "travail/guides_calcul/content/**/*", "travail/guides_calcul/textes/**/*", "travail/guides_calcul/donnees/*.json", "travail/guides_calcul/images/**/*_c.*", "travail/guides_calcul/images/courbes/*.svg", "travail/ouvrages_3d/*.png", "travail/outils/croquis.py", "travail/outils/croquis_[!t]*.py", *MODELES]
NOTE = "travail/note_normes_diagnostic-structure/"
ANCIEN = "travail/note_diagnostic_bati-ancien/"
PRONOSTIC = "travail/note_pronostic_ouvrages-existants/"
PONTS = "travail/note_diagnostic_ponts/"
METHODES = "travail/note_methodes_irp-iqoa-plus/"
THEORIE = "travail/note_theorie_maconnerie/"
PYTHON = "travail/note_calcul-structure_python/"
# clé : (nom, PDF, sources, recette) ; un motif de PDF en désigne plusieurs
PDF = {
    "guides": ("Guides", "livrables/guide_*.pdf", GUIDES, "publier"),
    "note_diagnostic": ("Note, normes du diagnostic", "livrables/note_normes_diagnostic-structure.pdf", [NOTE + "note_normes*.typ", NOTE + "annexe*.typ", NOTE + "report-theme.typ", NOTE + "references.yml", NOTE + "donnees/*", NOTE + "images/**/*.svg", NOTE + "images/**/*.png", *MODELES], "note-diagnostic"),
    "howto_diagnostic": ("Mode d'emploi de la note du diagnostic", "livrables/HOWTO_note-diagnostic.pdf", [NOTE + "HOWTO.typ", *MODELES], "note-diagnostic"),
    "note_ancien": ("Note, bâtiments anciens", "livrables/note_diagnostic_bati-ancien.pdf", [ANCIEN + "note_*.typ", ANCIEN + "references.yml", ANCIEN + "donnees/*", ANCIEN + "images/*.svg", ANCIEN + "images/photos/*", NOTE + "report-theme.typ"], "note-ancien"),
    "howto_ancien": ("Mode d'emploi, bâtiments anciens", "livrables/HOWTO_note-ancien.pdf", [ANCIEN + "HOWTO.typ", *MODELES], "note-ancien"),
    "note_pronostic": ("Note, calculer un pronostic", "livrables/note_pronostic_ouvrages-existants.pdf", [PRONOSTIC + "note_*.typ", PRONOSTIC + "references.yml", PRONOSTIC + "donnees/*", PRONOSTIC + "images/*.svg", PRONOSTIC + "images/*.png", NOTE + "report-theme.typ"], "note-pronostic"),
    "howto_pronostic": ("Mode d'emploi, pronostic", "livrables/HOWTO_note-pronostic.pdf", [PRONOSTIC + "HOWTO.typ", *MODELES], "note-pronostic"),
    "note_ponts": ("Note, ponts", "livrables/note_diagnostic_ponts.pdf", [PONTS + "note_*.typ", PONTS + "references.yml", PONTS + "donnees/*", PONTS + "images/*.svg", PONTS + "images/*.png", PONTS + "images/photos/*", NOTE + "report-theme.typ"], "note-ponts"),
    "howto_ponts": ("Mode d'emploi, ponts", "livrables/HOWTO_note-ponts.pdf", [PONTS + "HOWTO.typ", *MODELES], "note-ponts"),
    "note_methodes": ("Note, IRP et IQOA+", "livrables/note_methodes_irp-iqoa-plus.pdf", [METHODES + "note_*.typ", METHODES + "references.yml", METHODES + "donnees/*", METHODES + "images/*.svg", NOTE + "report-theme.typ"], "note-methodes"),
    "howto_methodes": ("Mode d'emploi, IRP et IQOA+", "livrables/HOWTO_note-methodes.pdf", [METHODES + "HOWTO.typ", *MODELES], "note-methodes"),
    "note_maconnerie": ("Note, théorie de la maçonnerie", "livrables/note_theorie_maconnerie.pdf", [THEORIE + "note_*.typ", THEORIE + "references.yml", THEORIE + "donnees/*", THEORIE + "images/*.svg", "travail/croquis_theorie/ancres.json", "travail/assets/templates/note_technique_mdl.typ"], "note-maconnerie"),
    "howto_maconnerie": ("Mode d'emploi, théorie de la maçonnerie", "livrables/HOWTO_note-maconnerie.pdf", [THEORIE + "HOWTO.typ", *MODELES], "note-maconnerie"),
    "note_python": ("Note, Python", "livrables/note_calcul-structure_python.pdf", [PYTHON + "note_*.typ", PYTHON + "references.yml", PYTHON + "donnees/*", PYTHON + "exemples/*.py", PYTHON + "exemples/*/*.csv", PYTHON + "exemples/*/*.toml", PYTHON + "exemples/*/*.inp", PYTHON + "images/*.svg", PYTHON + "images/captures/*.png", "travail/assets/templates/note_technique_mdl.typ"], "note-python"),
    "howto_python": ("Mode d'emploi, Python", "livrables/HOWTO_note-python.pdf", [PYTHON + "HOWTO.typ", *MODELES], "note-python"),
    "howto": ("Mode d'emploi du projet", "livrables/HOWTO.pdf", ["travail/HOWTO.typ", *MODELES], "howto"),
    "architecture": ("Présentation des deux dépôts", "livrables/ARCHITECTURE.pdf", ["travail/ARCHITECTURE.typ", *MODELES], "howto"),
    "note": ("Note du bâtiment d'exemple", "livrables/dossiers/Combe/Note_Combe.pdf", ["travail/note/*.typ", "releves/Releves_Combe.xlsx", "travail/outils/dossier.py", *MODELES], "dossier"),
    "relecture": ("Dossiers de relecture", "livrables/relecture/relecture_*.pdf", ["travail/outils/relecture.py", "web/textes/*.md", "web/src/calcul/*.js"], "relecture"),
    "notes": ("Notes d'exemple du site", "livrables/exemples-notes/*.pdf", ["web/textes/*.md", "web/src/calcul/*.js", "web/src/note/**/*"], "web-notes"),
}


def empreinte(motifs):
    h = hashlib.sha256()
    for f in sorted({f for m in motifs for f in PROJET.glob(m) if f.is_file() and "correspondance" not in f.name}):
        h.update(f.relative_to(PROJET).as_posix().encode() + f.read_bytes().replace(b"\r\n", b"\n"))
    return h.hexdigest()[:16]


etat = json.loads(ETAT.read_text(encoding="utf-8")) if ETAT.exists() else {}
if "--fait" in sys.argv:
    etat |= {k: empreinte(PDF[k][2]) for k in sys.argv[sys.argv.index("--fait") + 1:]}
    ETAT.write_text(json.dumps(etat, indent=1, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
    raise SystemExit
print(f"{'':<34}{'État':<14}{'Pages':>6}  Recette, et dossier")
for cle, (nom, motif, sources, recette) in PDF.items():
    l = sorted(PROJET.glob(motif))
    juge = "ABSENT" if not l else "à jour" if etat.get(cle) == empreinte(sources) else "À REFAIRE"
    pages = sum(len(pymupdf.open(f)) for f in l)
    print(f"{nom + (f' ({len(l)})' if len(l) > 1 else ''):<34}{juge:<14}{pages or '':>6}  just {recette}, {Path(motif).parent.as_posix()}")
