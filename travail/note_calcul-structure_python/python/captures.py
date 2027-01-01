"""captures.py — lance les programmes d'exemples/ et photographie le terminal avec pyclishot. SESSIONS : lignes tapées dans Python ouvert, rejouées une à une. Écrit images/captures/*.png."""
import os
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ICI = Path(__file__).resolve().parents[1]
EX, SORTIE = ICI / "exemples", ICI / "images/captures"
SOURCE = EX
BIN = Path(sys.executable).parent
ENV = {**os.environ, "PATH": f"{BIN}{os.pathsep}{os.environ['PATH']}", "PYTHONUTF8": "1", "PYTHONDONTWRITEBYTECODE": "1"}
CAPTURES = {
    "installation": ["python --version"],
    "poutre": ["python verifier.py fiches/poutre_bois.toml"],
    "renfort": ["python choisir_renfort_bois.py fiches/renfort.toml"],
    "lot": ["python trouver_portee_bois.py"],
    "calcul": ["python verifier.py fiches/poutre_ba.toml"],
    "aciers": ["python choisir_armatures_poutre.py fiches/poutre_ba.toml"],
    "charges": ["python calculer_charges_plancher.py fiches/plancher.toml"],
    "dalle": ["python choisir_treillis_dalle.py fiches/dalle_ba.toml"],
    "section_bois": ["python choisir_section_bois.py fiches/solive_bois.toml"],
    "rapide": ['python -c "print(24.8 / (6.53 * 4.5**2 / 8))"'],
    "tests": ["pytest -q -p no:cacheprovider"],
}
POUTRE = "python -i donnees.py fiches/poutre_bois.toml"
SESSIONS = {
    "session": (POUTRE, ["e, c, m = d.element, d.charges, d.materiau", "p = 1.35 * c.g + 1.5 * c.q", "M = p * e.portee**2 / 8", "round(M, 2)", "W = e.b * e.h**2 / 6", "round(M / W / (0.8 * m.fm / 1.3), 2)"]),
    "essais": (POUTRE, ["from verifier import taux, afficher", "d.element.portee = 4.35", "afficher(taux(d))", "d.element.portee = 4.50", "d.element.h = 0.23", "afficher(taux(d))"]),
}
ERREUR = ("vieux = bois / 1.6 ", "vieux = bois * 1.6 ")           # un signe changé : l'erreur que la note montre


def photo(nom, commandes, dossier=None):
    r = subprocess.run([BIN / "pyclishot", "-o", SORTIE / f"{nom}.png", "--theme", "powershell", "--light", "--no-background", "--scale", "3", *(["--cols", "62"] if nom.startswith("tests") else []), "-t", nom, *commandes], cwd=dossier or EX, env=ENV, capture_output=True, text=True, encoding="utf-8")
    (SORTIE / f"{nom}.svg").unlink(missing_ok=True)
    if not (SORTIE / f"{nom}.png").exists(): raise SystemExit(f"{nom} : {r.stdout}{r.stderr}")
    return nom


def session(nom, t):
    """Le vrai Python, lignes envoyées une à une. Un tuyau ne renvoie pas ce qu'on y tape : chaque ligne est remise après son signe >>>"""
    commande, lignes = SESSIONS[nom]
    r = subprocess.run([sys.executable, "-u", *commande.split()[1:]], cwd=EX, env=ENV, input="\n".join(lignes) + "\n", stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")
    debut, *reponses = r.stdout.split(">>> ")
    if r.returncode or "Error" in r.stdout or len(reponses) != len(lignes) + 1: raise SystemExit(f"{nom} : {r.stdout}")
    f = Path(t) / f"{nom}.txt"; f.write_text(debut + "".join(f">>> {l}\n{x}" for l, x in zip(lignes, reponses)), encoding="utf-8")
    return photo(nom, [commande, f"@{f}"])



def calculix():
    """CalculiX 2.21 a calculé exemples/fiches/poutre.inp sous Ubuntu ; sa réponse est gardée dans donnees/, pour refaire l'image sans l'installer"""
    for nom, options, commande, f in (("calculix", ["--head", "6", "--tail", "6"], "ccx -i poutre", "calculix_ecran.txt"), ("calculix_resultat", ["--tail", "3"], "cat poutre.dat", "calculix_resultat.txt")):
        r = subprocess.run([BIN / "pyclishot", "-o", SORTIE / f"{nom}.png", "--theme", "bash", "--light", "--no-background", "--scale", "3", *options, "-t", "CalculiX", commande, f"@{ICI / 'donnees' / f}"], cwd=EX, env=ENV, capture_output=True, text=True, encoding="utf-8"); (SORTIE / f"{nom}.svg").unlink(missing_ok=True)
        if r.returncode: raise SystemExit(f"{nom} : {r.stdout}{r.stderr}")
    return "calculix"


if __name__ == "__main__":
    SORTIE.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as t:
        EX = Path(t) / "calcul"; shutil.copytree(SOURCE, EX, ignore=shutil.ignore_patterns("__pycache__", "resultats"))
        faux = Path(t) / "exemples"; shutil.copytree(EX, faux, ignore=shutil.ignore_patterns("__pycache__"))
        f = faux / "choisir_renfort_bois.py"; s = f.read_text(encoding="utf-8"); assert ERREUR[0] in s; f.write_text(s.replace(*ERREUR), encoding="utf-8")
        with ThreadPoolExecutor(3) as p:
            l = [p.submit(photo, n, c) for n, c in CAPTURES.items()] + [p.submit(photo, "tests_erreur", ["pytest -q --tb=no -p no:cacheprovider"], faux)] + [p.submit(session, n, t) for n in SESSIONS] + [p.submit(calculix)]
            print("Captures :", ", ".join(x.result() for x in l))
        for f in (EX / "resultats").iterdir():           # les noms portent la date : la fiche du jour remplace celle d'un autre jour
            for vieux in (SOURCE / "resultats").glob("????-??-??_" + f.name[11:]): vieux.unlink()
            (SOURCE / "resultats").mkdir(exist_ok=True); shutil.copy(f, SOURCE / "resultats")
        shutil.copy(next((EX / "resultats").glob("*_poutre_bois_verifier.md")), ICI / "donnees/fiche_poutre_bois.md")
