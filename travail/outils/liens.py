"""liens.py — liens d'un guide à l'autre : ouvre l'autre PDF à la bonne page (action GoToR), au lieu d'une adresse Internet.

    python travail/outils/liens.py livrables/guide_calcul_bois.pdf
"""
import json
import re
import sys
from pathlib import Path

import pikepdf
from pikepdf import Array, Dictionary, Name, String

chemin, n = sys.argv[1], 0
DONNEES = Path(__file__).resolve().parents[1] / "guides_calcul/donnees"
FICHIERS = {g["fichier"]: k for k, g in json.loads((DONNEES / "guides.json").read_text(encoding="utf-8"))["guides"].items()}
with pikepdf.open(chemin, allow_overwriting_input=True) as pdf:
    for page in pdf.pages:
        for a in page.get("/Annots", []):
            m = re.fullmatch(rf"((?:{'|'.join(FICHIERS)})\.pdf)(?:#page=(\d+))?", str(a.get("/A", {}).get("/URI", "")))
            if m:
                a.A = Dictionary(Type=Name.Action, S=Name.GoToR, F=String(m[1]), D=Array([int(m[2] or 1) - 1, Name.Fit]), NewWindow=True)
                n += 1
    # Destinations nommées : une par étiquette du guide (donnees/renvois.json). Ghostscript les retire ; on les remet, pour des liens stables : guide.pdf#nameddest=ch-db-methode
    g = FICHIERS[Path(chemin).stem]
    noms = {k: v["page"] for k, v in json.loads((DONNEES / "renvois.json").read_text(encoding="utf-8")).items() if v["guide"] == g}
    l = Array()
    for k in sorted(noms, key=lambda k: k.encode()):
        l.append(String(k))
        l.append(Array([pdf.pages[noms[k] - 1].obj, Name.Fit]))
    pdf.Root.Names = pdf.Root.get("/Names", Dictionary())
    pdf.Root.Names.Dests = pdf.make_indirect(Dictionary(Names=l))
    pdf.save(chemin)
if not n:
    raise SystemExit(f"{chemin} : aucun lien vers les autres guides")
print(f"{chemin} : {n} liens vers les autres guides")
