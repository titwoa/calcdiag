"""correspondance.py — le site et les guides disent-ils la même chose ? Contrôle de travail/guide_calcul_plancher/donnees/correspondance.yml.

    python travail/outils/correspondance.py                       contrôle, à la fin de « just web » ; code 1 au premier désaccord
    python travail/outils/correspondance.py --revue [nom …]       fige l'état relu : tout, ou les règles et pages nommées

Une empreinte par règle et par côté (textes et formules) : quand un seul côté change, le contrôle s'arrête et nomme l'autre côté à relire.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from functools import cache
from pathlib import Path

import yaml

PROJET = Path(__file__).resolve().parents[2]
GUIDE, TEXTES, CALCUL, OUTILS = PROJET / "travail/guide_calcul_plancher", PROJET / "web/textes", PROJET / "web/src/calcul", PROJET / "travail/outils"
FIGE = GUIDE / "donnees/correspondance_relue.json"
lire = cache(lambda p: p.read_text(encoding="utf-8").replace("\r\n", "\n"))
empreinte = lambda *t: hashlib.sha256("\n".join(re.sub(r"\s+", " ", x).strip() for x in t).encode()).hexdigest()[:12]
T = yaml.safe_load(lire(GUIDE / "donnees/correspondance.yml"))
fautes: list[str] = []


def entete(f):
    return yaml.safe_load(lire(f).split("\n---")[0].removeprefix("---"))


PAGES = {re.sub(r"^\d+-", "", f.stem): f for f in TEXTES.glob("[1-9]*.md")}
REGLES = {r["id"]: r for r in entete(TEXTES / "0-regles.md")["regles"]}
RENVOIS = json.loads(lire(GUIDE / "donnees/renvois.json"))
CONTENU = {f: lire(f) for f in sorted((GUIDE / "content").glob("*.typ"))}


def section(cle):
    """Texte de la section, de la fiche ou de la formule qui porte cette étiquette, dans les fichiers du guide."""
    for f, s in CONTENU.items():
        if cle.startswith("eq-"):
            for ligne in s.split("\n"):
                if f'lab: "{cle}"' in ligne:
                    return ligne
            continue
        m = re.search(rf"(?m)^(=+ |#fiche\[).*<{re.escape(cle)}>\s*$", s)
        if m:
            suite = s[m.end():]
            fin = re.search(r"(?m)^(={1,2} |#fiche\[)" if m[1].startswith("#") else rf"(?m)^={{1,{len(m[1]) - 1}}} ", suite)
            return m[0] + (suite[:fin.start()] if fin else suite)
    return None


def formules_guide(cles):
    return [ligne for c in cles for ligne in (section(c) or "").split("\n") if ligne.startswith("#formule(")]


def formules_site(regle):
    """Formules [formule] des pages, pour les lignes de calcul rattachées à la règle."""
    trouve = []
    for page, cles in regle["lignes"].items():
        if page not in PAGES:
            continue
        noms = entete(PAGES[page]).get("calcul", {})
        cherche = {noms[c] for c in cles.split() if isinstance(noms.get(c), str)}
        trouve += [f"{page} : {ligne}" for ligne in lire(PAGES[page]).split("\n") if ligne.startswith("[formule]") and ligne[9:].split("|")[0].strip() in cherche]
    return trouve


def limites(page):
    m = re.search(r"(?ms)^## Ce que cette page ne vérifie pas\n(.*?)(?=^## |^Hypothèses|^Sources|\Z)", lire(PAGES[page]))
    return re.findall(r"(?m)^- (.+)$", m[1]) if m else []


def ou(nom):
    return next((d / nom for d in (CALCUL, OUTILS, GUIDE / "content", TEXTES) if (d / nom).exists()), None)


def existe(ref):
    fichier, _, nom = ref.partition(":")
    p = ou(fichier)
    if p is None:
        return False
    motif = rf"\b(function|const|def) +{nom}\b" + (rf"|(^|[\s,]){nom}(, *\w+)* *= *[^=]" if nom.isupper() else "")      # une constante peut suivre d'autres sur sa ligne
    return re.search(motif, lire(p)) is not None


# ---- 1. Règles : la table est complète, et chaque renvoi mène quelque part ------------------------------------------------------
etat = {"regles": {}, "limites": {}, "ecarts": {}}
for cle in sorted(set(REGLES) - set(T["regles"])):
    fautes.append(f"règle « {cle} » : présente sur le site, absente de correspondance.yml")
for cle in sorted(set(T["regles"]) - set(REGLES)):
    fautes.append(f"règle « {cle} » : dans correspondance.yml, mais plus sur le site")
CLASSEURS = {f.stem.removeprefix("calcdiag_classeur-") for f in (PROJET / "web/public/classeurs").glob("*.xlsx")} | {"planchers"}
for cle, r in T["regles"].items():
    if cle not in REGLES:
        continue
    if not r["guide"] and not r.get("sans"):
        fautes.append(f"règle « {cle} » : aucune section du guide, et pas de raison (« sans »)")
    for g in r["guide"]:
        if g not in RENVOIS or section(g) is None:
            fautes.append(f"règle « {cle} » : étiquette « {g} » introuvable dans les guides")
    for ref in r["site"] + r["python"]:
        if not existe(ref):
            fautes.append(f"règle « {cle} » : « {ref} » introuvable")
    for c in set(r["classeurs"]) - CLASSEURS:
        fautes.append(f"règle « {cle} » : classeur « {c} » introuvable")
    renvoi = REGLES[cle].get("renvoi")
    if renvoi and not r["guide"]:
        fautes.append(f"règle « {cle} » : le site renvoie au guide ({renvoi}), la table dit que le guide n'en parle pas")
    fiche = json.dumps({k: v for k, v in REGLES[cle].items() if k != "lignes"}, ensure_ascii=False, sort_keys=True)
    etat["regles"][cle] = {"site": empreinte(fiche, *formules_site(REGLES[cle])), "guide": empreinte(*formules_guide(r["guide"]))}

# ---- 2. Valeurs communes ------------------------------------------------------------------------------------------------------------------
def valeur(nom, fichier, motif):
    p = ou(fichier)
    m = re.findall(motif, lire(p)) if p else []
    if len(set(m)) != 1:
        fautes.append(f"valeur « {nom} » : {'introuvable' if not m else 'plusieurs valeurs'} dans {fichier}")
        return None
    return float(m[0].replace(",", "."))


for nom, v in T["valeurs"].items():
    a, b = valeur(nom, *v["site"]), valeur(nom, *v["guide"])
    if None in (a, b):
        continue
    if "ecart" in v:
        etat["ecarts"][nom] = [a, b]
    elif a != b:
        fautes.append(f"valeur « {nom} » : {a} sur le site ({v['site'][0]}), {b} pour les guides ({v['guide'][0]})")

# ---- 3. Exemples affichés -----------------------------------------------------------------------------------------------------------------
sortie = subprocess.run(["node", "controles/exemples.mjs"], cwd=PROJET / "web", capture_output=True, text=True, encoding="utf-8")
if sortie.returncode:
    raise SystemExit(sortie.stderr[-2000:])
SITE, n_exemples = json.loads(sortie.stdout), 0


def suivre(o, chemin):
    for k in chemin.split("."):
        o = o[int(k)] if isinstance(o, list) else o[k]
    return o


for nom, e in T["exemples"].items():
    base = suivre(json.loads(lire(GUIDE / f"donnees/{e['fichier']}.json")), e["base"])
    for cle, c in e["egal"].items():
        c = c if isinstance(c, dict) else {"chemin": c}
        try:
            attendu, affiche = suivre(base, c["chemin"]) * c.get("x", 1), str(SITE[cle])
        except (KeyError, IndexError) as x:
            fautes.append(f"exemple « {nom} », {cle} : {x} introuvable")
            continue
        n_exemples += 1
        decimales = len(affiche.partition(",")[2])
        lu = float(re.sub(r"\s", "", affiche).replace(",", ".").replace("−", "-"))
        if abs(lu - attendu) > .5 * 10 ** -decimales * 1.001:
            fautes.append(f"exemple « {nom} », {cle} : {affiche} sur le site, {attendu:.{decimales + 2}f} dans le guide ({e['fichier']}.json, {e['base']}.{c['chemin']})")

# ---- 4. Limites déclarées -----------------------------------------------------------------------------------------------------------------
for page in PAGES:
    puces = limites(page)
    if not puces:
        continue
    if page not in T["limites"]:
        fautes.append(f"page « {page} » : {len(puces)} limites déclarées, absentes de correspondance.yml")
        continue
    d, cote_guide = T["limites"][page], []
    if "guide" not in d and not d.get("site_seul"):
        fautes.append(f"page « {page} » : ni section du guide, ni raison (« site_seul »)")
    for cle, mots in d.get("guide", {}).items():
        s = section(cle)
        if s is None:
            fautes.append(f"page « {page} » : étiquette « {cle} » introuvable dans les guides")
            continue
        for mot in mots:
            if mot not in s:
                fautes.append(f"page « {page} » : la réserve « {mot} » a disparu de la section {cle} du guide")
        cote_guide += [ligne for ligne in s.split("\n") if any(m in ligne for m in mots)]
    etat["limites"][page] = {"site": empreinte(*puces), "guide": empreinte(*cote_guide)}
for page in set(T["limites"]) - {p for p in PAGES if limites(p)}:
    fautes.append(f"page « {page} » : dans correspondance.yml, mais sans limite déclarée sur le site")

# ---- 5. Rien n'a changé d'un seul côté depuis la dernière relecture ------------------------------------------------------------------------
fige = json.loads(lire(FIGE)) if FIGE.exists() else {"regles": {}, "limites": {}, "ecarts": {}}
if "--revue" in sys.argv:
    noms = sys.argv[sys.argv.index("--revue") + 1:]
    connus = {n for g in etat.values() for n in g}
    if set(noms) - connus:
        raise SystemExit(f"inconnu : {', '.join(sorted(set(noms) - connus))}")
    if fautes:
        raise SystemExit("à corriger avant de figer :\n" + "\n".join(fautes))
    for genre, g in etat.items():
        fige[genre] = {n: (v if not noms or n in noms else fige[genre].get(n)) for n, v in g.items() if not noms or n in noms or n in fige[genre]}
    FIGE.write_text(json.dumps(fige, ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
    print("correspondance figée : " + (", ".join(noms) or "tout"))
    raise SystemExit
NOMS = {"regles": "règle", "limites": "limites de la page", "ecarts": "écart admis"}
for genre, g in etat.items():
    for nom, v in g.items():
        ancien = fige[genre].get(nom)
        if v == ancien:
            continue
        if ancien is None:
            quoi = "jamais relue"
        elif genre == "ecarts":
            quoi = f"{ancien} est devenu {v}"
        else:
            quoi = " et ".join({"site": "le site", "guide": "le guide"}[c] for c in ("site", "guide") if v[c] != ancien[c]) + " : changement ; relire l'autre côté"
        fautes.append(f"{NOMS[genre]} « {nom} » : {quoi}, puis « just correspondance-revue {nom if ' ' not in nom else chr(39) + nom + chr(39)} »")
if fautes:
    raise SystemExit("Site et guides en désaccord :\n  " + "\n  ".join(fautes))
sans = sum(not r["guide"] for r in T["regles"].values())
print(f"correspondance site et guides : {len(T['regles'])} règles ({len(T['regles']) - sans} dans le guide), {len(T['valeurs'])} constantes, {n_exemples} valeurs d'exemple, {len(etat['limites'])} pages de limites")
