"""etat_pdf.py — état de chaque PDF du projet : présent, à jour, nombre de pages.

Un PDF est à jour si ses sources n'ont pas changé depuis sa fabrication : leur empreinte est notée dans livrables/etat-pdf.json.
Les dates des fichiers ne servent pas : elles changent quand on copie le dépôt sur un autre ordinateur.

    python travail/outils/etat_pdf.py                   affiche l'état
    python travail/outils/etat_pdf.py --fait guide1     note que ce PDF vient d'être refait
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import pymupdf

PROJET = Path(__file__).resolve().parents[2]
ETAT = PROJET / "livrables/etat-pdf.json"
MODELES = ["travail/assets/templates/*.typ"]
# Croquis suivis par leurs programmes : le départ des hachures change un peu à chaque dessin
GUIDES = ["travail/guide_calcul_plancher/*.typ", "travail/guide_calcul_plancher/content/**/*", "travail/guide_calcul_plancher/textes/**/*", "travail/guide_calcul_plancher/donnees/*.json", "travail/guide_calcul_plancher/images/**/*_c.*", "travail/guide_calcul_plancher/images/courbes/*.svg", "travail/outils/croquis*.py", *MODELES]
NOTE = "travail/note_theme_diagnostic/"
# clé : (nom, PDF, sources, recette) ; un motif de PDF en désigne plusieurs
PDF = {
    "guide1": ("Guide 1, sur le terrain", "livrables/guide-planchers-1-terrain.pdf", GUIDES, "publier"),
    "guide2": ("Guide 2, de référence", "livrables/guide-planchers-2-reference.pdf", GUIDES, "publier"),
    "note_diagnostic": ("Note, normes du diagnostic", "livrables/note-theme-diagnostic.pdf", [NOTE + "note_theme*.typ", NOTE + "annexe*.typ", NOTE + "report-theme.typ", NOTE + "references.yml", NOTE + "donnees/*", NOTE + "images/**/*.svg", NOTE + "images/**/*.png", *MODELES], "note-diagnostic"),
    "howto_diagnostic": ("Mode d'emploi de la note du diagnostic", "livrables/HOWTO_note-diagnostic.pdf", [NOTE + "HOWTO.typ", *MODELES], "note-diagnostic"),
    "howto": ("Mode d'emploi du projet", "livrables/HOWTO.pdf", ["travail/HOWTO.typ", *MODELES], "howto"),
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
