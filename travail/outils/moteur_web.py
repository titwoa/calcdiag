"""moteur_web.py — fait tourner sous Node.js les moteurs de calcul du site (web/src/calcul/*.js), pour les contrôler depuis Python."""
import json
import subprocess
from pathlib import Path

CALCUL = Path(__file__).resolve().parents[2] / "web" / "src" / "calcul"


def node(prog: str, cas: list) -> list:
    """prog : imports et fonction calc(cas) ; renvoie la liste des résultats."""
    fin = "import { readFileSync } from 'node:fs'; process.stdout.write(JSON.stringify(JSON.parse(readFileSync(0, 'utf8')).map(calc)));"
    r = subprocess.run(["node", "--input-type=module", "-e", prog + fin], input=json.dumps(cas), capture_output=True, text=True, encoding="utf-8", cwd=CALCUL)
    if r.returncode:
        raise SystemExit(r.stderr)
    return json.loads(r.stdout)
