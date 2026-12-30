"""relecture.py — dossiers de relecture pour un ingénieur extérieur : un PDF par page du site.
Chaque dossier porte le domaine, les limites, les hypothèses, les règles suivies, trois cas à refaire, puis les résultats du site et la fiche à rendre.

    python travail/outils/relecture.py [page …]    → livrables/relecture/relecture_<page>.pdf ; sans page, tous les dossiers
"""
from __future__ import annotations

import html
import json
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import yaml

PROJET = Path(__file__).resolve().parents[2]
SORTIE, TEXTES = PROJET / "livrables/relecture", PROJET / "web/textes"
lire = lambda p: p.read_text(encoding="utf-8").replace("\r\n", "\n")
entete = lambda s: yaml.safe_load(s.split("\n---")[0].removeprefix("---"))
R, F = entete(lire(TEXTES / "0-regles.md")), entete(lire(TEXTES / "0-relectures.md"))
CORR = yaml.safe_load(lire(PROJET / "travail/guides_calcul/donnees/correspondance.yml"))["regles"]
RENVOIS = json.loads(lire(PROJET / "travail/guides_calcul/donnees/renvois.json"))
COLL = json.loads(lire(PROJET / "travail/guides_calcul/donnees/guides.json"))
VERSION, COURT = f"{COLL['version']} du {COLL['date_texte']}", {k: g["court"] for k, g in COLL["guides"].items()}
FICHIERS = {"poutre": "5-poutre.md", "plancher": "3-plancher.md", "dallage": "2-dallage.md", "plancherbois": "16-plancherbois.md", "feu": "17-feu.md", "continue": "18-continue.md", "assemblage": "19-assemblage.md", "arc": "20-arc.md", "soutenement": "21-soutenement.md"}
CLASSEUR = {"poutre": "calcdiag_classeur-poutre-beton.xlsx", "dallage": "calcdiag_classeur-carottes.xlsx"}
UNITES = {"nb": "", "": ""}


def nombre(v):
    s = f"{v:,.4g}" if abs(v) < 1000 else f"{v:,.0f}"
    return s.replace(",", "\u202f").replace(".", ",")


def typ(s):
    """HTML ou Markdown des textes du site → balisage Typst."""
    s = re.sub(r"\{renvoi:([\w-]+)\}", lambda m: f"guide {COURT[RENVOIS[m[1]]['guide']]}, {RENVOIS[m[1]]['numero']}", s)
    s = re.sub(r"\[([^\]]+)\]\((?:lien:)?[^)]*\)", r"\1", s)
    morceaux = re.split(r"(</?(?:sub|sup|b|i|em|strong)>|\*\*)", s)
    sortie, gras = "", False
    for m in morceaux:
        if m == "**":
            gras = not gras
            sortie += "#strong[" if gras else "];"
        elif re.fullmatch(r"<(sub|sup)>", m):
            sortie += {"sub": "#sub", "sup": "#super"}[m[1:-1]] + "(typographic: false)["
        elif re.fullmatch(r"<(b|strong|i|em)>", m):
            sortie += "#strong["
        elif re.fullmatch(r"</\w+>", m):
            sortie += "];"
        else:
            sortie += re.sub(r"([\\#$*_`<>@\[\]~=/])", r"\\\1", html.unescape(re.sub(r"<[^>]+>", " ", m)))
    return sortie


def partie(corps, titre):
    m = re.search(rf"(?ms)^## {re.escape(titre)}\n(.*?)(?=^## |\Z)", corps)
    return m[1].strip()


def table(colonnes, tetes, lignes):
    return f"#table(columns: {colonnes}, table.header({', '.join(f'[*{t}*]' for t in tetes)}),\n" + "\n".join("  " + ", ".join(f"[{c}]" for c in ligne) + "," for ligne in lignes) + "\n)\n"


def dossier(page, cas):
    s = lire(TEXTES / FICHIERS[page])
    t, corps = entete(s), s.split("\n---", 1)[1]
    fin = partie(corps, "Ce que cette page ne vérifie pas")
    limites = re.findall(r"(?m)^- (.+)$", fin)
    hyp = re.search(r"(?m)^Hypothèses : (.+)$", fin)[1]
    sources = re.search(r"(?m)^Sources : (.+)$", fin)
    regles = [r for r in R["regles"] if page in r["lignes"]]
    ou = lambda r: ", ".join(f"guide {COURT[RENVOIS[g]['guide']]}, {RENVOIS[g]['numero']}" for g in CORR[r["id"]]["guide"]) or "—"
    remarque = lambda r: typ(" ".join(filter(None, [r.get("note"), "Écart voulu : " + r["ecart"] if r.get("ecart") else ""]))) or "—"
    o = [f'''#set document(title: "Relecture de la page {t['onglet']}")
#set page(paper: "a4", margin: (x: 1.9cm, y: 1.8cm), numbering: "1 / 1", footer: context [#set text(8pt, fill: luma(100)); CalcDiag, dossier de relecture, page {t['onglet']} #h(1fr) #counter(page).display("1 / 1", both: true)])
#set text(lang: "fr", font: "Atkinson Hyperlegible", size: 9.5pt)
#set par(justify: false)
#set table(stroke: (x, y) => (bottom: 0.4pt + luma(200)), inset: (x: 5pt, y: 4pt), fill: (x, y) => if y == 0 {{ rgb("#dbe9e6") }})
#show table: set text(size: 8.6pt)
#show heading: set text(fill: rgb("#0d756a"))
#show heading.where(level: 1): set text(size: 14pt)
#text(size: 21pt, weight: "bold")[Relecture de la page {t['onglet']}]

CalcDiag, https:\\/\\/regrain.fr\\/calcdiag\\/ · guides en version {VERSION} · aucune page n'a encore été relue par un ingénieur structure.

*Ce qui est demandé.* Dire si la page peut servir, dans quel domaine, et ce qui pourrait tromper un lecteur. Refaire au moins un des trois cas, à la main ou avec votre logiciel, *avant* de lire les résultats du site, donnés à la fin. Tout désaccord est utile, même sans explication.

= Domaine

{typ(t['chapeau'])}

Normes annoncées : {typ(t['normes'])}.

= Hypothèses

{typ(hyp)}
''']
    if sources:
        o.append(f"Sources : {typ(sources[1])}\n")
    o.append("= Ce que la page déclare ne pas vérifier\n\n" + "\n".join(f"- {typ(x)}" for x in limites) + "\n")
    o.append("= Règles suivies\n\nLa colonne « Lecture » dit ce qui a vraiment été lu : c'est là que votre exemplaire des normes et de leurs annexes françaises sera le plus utile.\n\n" + table("(1.2fr, 1.3fr, 0.8fr, 1.7fr, 0.9fr)", ["Règle", "Texte", "Lecture", "Remarque", "Démonstration"], [[typ(r["nom"]), typ(r["texte"]), R["etats"][r["etat"]], remarque(r), ou(r)] for r in regles]))
    o.append("#pagebreak()\n= Trois cas à refaire\n\nSeules sont données les valeurs qui jouent sur le cas. Le reste vaut zéro : ni rouille, ni chapeaux, ni renfort. Colonne de droite : à remplir.\n")
    for i, c in enumerate(cas, 1):
        o.append(f"== Cas {i} : {typ(c['titre'][0].lower() + c['titre'][1:])}\n" + (f"\nMode : {typ(c['mode'].lower())}.\n" if c["mode"] else ""))
        d = [[typ(x["nom"]), f"{nombre(x['valeur'])} {typ(UNITES.get(x['unite'], x['unite']))}".strip()] for x in c["donnees"]]
        d += [["", ""]] * (-len(d) % 2)
        o.append(table("(2fr, 0.9fr, 2fr, 0.9fr)", ["Donnée", "Valeur", "Donnée", "Valeur"], [d[k] + d[k + 1] for k in range(0, len(d), 2)]))
        o.append(table("(2.4fr, 1fr, 1fr, 1fr)", ["Vérification", "Demandé", "Admis", "Taux"], [[typ(v["nom"].replace(" | ", " : ")), typ(v["u"]), typ(v["u"]), ""] for v in c["verifs"]]))
    o.append("#pagebreak()\n= Fiche à rendre\n\n" + "\n".join(f"*{typ(x)}*\n#v(1.25cm)\n" for x in F["fiche"]))
    aide = f" Le classeur {typ(CLASSEUR[page])}, sur le site, montre un calcul du même genre cellule par cellule." if page in CLASSEUR else ""
    o.append(f"#pagebreak()\n= Résultats du site : à lire après avoir refait un cas\n\nChaque résultat a déjà été recalculé par un second programme.{aide}\n")
    for i, c in enumerate(cas, 1):
        o.append(f"== Cas {i}\n\n" + table("(2.4fr, 1fr, 1fr, 0.7fr)", ["Vérification", "Demandé", "Admis", "Taux"], [[typ(v["nom"].replace(" | ", " : ")), f"{nombre(v['a'])} {typ(v['u'])}", f"{nombre(v['b'])} {typ(v['u'])}", f"{v['taux']:.2f}".replace(".", ",")] for v in c["verifs"]]))
    o.append("== Cas 1, ligne par ligne\n\n" + table("(1.3fr, 1.7fr, 1.7fr, 0.9fr)", ["Grandeur", "Formule", "Application", "Résultat"], [[typ(x[k]) for k in ("nom", "f", "num", "res")] for x in cas[0]["lignes"]]))
    f = SORTIE / f"relecture_{page}.typ"
    f.write_text("\n".join(o), encoding="utf-8", newline="\n")
    r = subprocess.run(["typst", "compile", "--root", str(PROJET), "--font-path", str(PROJET / "travail/assets/fonts"), str(f), str(f.with_suffix(".pdf"))], capture_output=True, text=True, encoding="utf-8")
    if r.returncode or "warning" in r.stderr:
        raise SystemExit(r.stderr[-2500:])
    f.unlink()
    return f.with_suffix(".pdf").relative_to(PROJET).as_posix()


if __name__ == "__main__":
    n = subprocess.run(["node", "controles/relecture.mjs", *sys.argv[1:]], cwd=PROJET / "web", capture_output=True, text=True, encoding="utf-8")
    if n.returncode:
        raise SystemExit(n.stderr[-2000:])
    D = json.loads(n.stdout)
    SORTIE.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(3) as ex:
        print("\n".join(ex.map(lambda p: dossier(p, D[p]["cas"]), D)))
