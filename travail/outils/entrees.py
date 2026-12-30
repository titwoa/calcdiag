"""entrees.py — du relevé aux données de calcul : la seule porte d'entrée des chiffres d'un bâtiment.

Les tables viennent du classeur releves/Releves_<nom>.xlsx (feuille Projet et feuilles de mesures). Les mêmes règles servent
au guide (fil_rouge.py, par les CSV exportés) et à un dossier quelconque (dossier.py, par le classeur lui-même).

Règles, une par ligne :
  béton        classe normalisée au plus égale au fck calculé par la feuille Statistiques
  aciers       section calculée depuis le diamètre et l'espacement lus, arrondie à 0,01 cm²
  hauteur utile  moyenne des lectures ; arrondie à 5 mm près pour une dalle, à 1 mm pour une poutre (découverte au pied à coulisse)
  module du sol  Es = α qd ; α calé au forage de calage, couche par couche
"""
from __future__ import annotations

import csv
import math
from pathlib import Path

CSV = Path(__file__).resolve().parents[1] / "guide_calcul_plancher" / "donnees" / "releves"
CLASSES = (12, 16, 20, 25, 30, 35, 40, 45, 50)           # NF EN 1992-1-1, tableau 3.1
NOMS = ("Projet", "Carottes", "Detection", "Penetrometre", "Autres", "Statistiques")


def nombre(v):
    try:
        return float(v)
    except (TypeError, ValueError):
        return None if v in (None, "") else v


def depuis_csv() -> dict:
    t = {}
    for nom in NOMS:
        with (CSV / f"{nom.lower()}.csv").open(encoding="utf-8", newline="") as f:
            t[nom] = [{k: nombre(v) for k, v in l.items()} for l in csv.DictReader(f)]
    return t


def classe(fck: float) -> float:
    return float(max((c for c in CLASSES if c <= fck + 1e-9), default=0) or round(fck, 1))


def exiger(E: dict, *cles: str) -> None:
    """Grandeurs ajoutées au guide après la création d'un classeur : refuser de calculer sans elles."""
    vides = [c for c in cles if E.get(c) is None]
    if vides:
        raise SystemExit(f"feuille Projet : {', '.join(vides)} absent ou vide (C.Mfiqp : moment admissible de longue durée, lu dans le DTA) ; compléter la feuille, puis relancer")


def lire(t: dict) -> dict:
    """Données d'un bâtiment. Clé « x » : valeur ; clé « origine » : {clé: codes des mesures}."""
    P = {l["cle"]: l["valeur"] for l in t["Projet"]}
    o = {l["cle"]: l["origine"] or "" for l in t["Projet"]}
    E = dict(P)
    stat = {l["zone"]: l for l in t["Statistiques"]}
    for z, cle in (("A", "A.fck"), ("B", "B.fck")):
        if P.get(cle) is None:
            E[cle] = classe(stat[z]["fck"])
            o[cle] = f"carottes de la zone {z} : fck = {stat[z]['fck']:.1f} MPa".replace(".", ",") + ", classe au-dessous"
    # dallage : forages
    couches = {}
    for l in t["Penetrometre"]:
        couches.setdefault(l["code"], []).append((l["couche"], round(l["ep"] / 100, 4), l["qd"]))
    E["forages"] = [dict(nom=l["code"][2:], H=round(l["epaisseur"] / 1000, 4), fc=round(l["fcis"], 1), couches=couches[l["code"]])
                    for l in t["Carottes"] if str(l["code"]).startswith("A-F")]
    ep = [f["H"] for f in E["forages"]] + [l["valeur"] / 1000 for l in t["Autres"] if l["grandeur"] == "épaisseur minimale"]
    E["H_mesures"] = (min(ep), max(ep))
    # mezzanine : aciers lus
    def lectures(debut):
        r = [l for l in t["Detection"] if str(l["code"]).startswith("B-") and str(l["element"]).startswith(debut)]
        assert r, f"aucune lecture « {debut} » dans la feuille Detection"
        return r, ", ".join(dict.fromkeys(l["code"] for l in r))
    moy = lambda r, k: sum(l[k] for l in r) / len(r)                                                                      # noqa: E731
    for cle, debut in (("d", "dalle, porteurs"), ("r", "dalle, répartition")):
        r, codes = lectures(debut)
        E[f"B.As_{cle}"], E[f"B.d_{cle}"] = round(moy(r, "As"), 2), round(moy(r, "d") / 5) * 5 / 1000
        E[f"B.desc_{cle}"] = f"HA{r[0]['phi']:.0f} tous les {r[0]['esp']:.0f} cm"
        o[f"B.As_{cle}"] = o[f"B.d_{cle}"] = codes
    r, codes = lectures("poutre")
    E["B.As_p"], E["B.d_p"] = round(P["B.n_barres"] * math.pi * r[0]["phi"] ** 2 / 400, 2), round(moy(r, "d")) / 1000
    E["B.desc_p"] = f"{P['B.n_barres']:.0f} HA{r[0]['phi']:.0f}"
    o["B.As_p"] = o["B.d_p"] = codes
    r, codes = lectures("cadres")
    E["B.Asw"], E["B.s"] = round(P["B.n_brins"] * math.pi * r[0]["phi"] ** 2 / 400, 2), r[0]["esp"] / 100
    E["B.desc_cadres"] = f"cadres HA{r[0]['phi']:.0f} ({P['B.n_brins']:.0f} brins) tous les {r[0]['esp']:.0f} cm"
    o["B.Asw"] = o["B.s"] = codes
    # table des poutrelles
    r = [l for l in t["Detection"] if str(l["code"]).startswith("C-") and str(l["element"]).startswith("treillis")]
    E["C.As_table"] = round(moy(r, "As"), 2)
    o["C.As_table"] = ", ".join(dict.fromkeys(l["code"] for l in r))
    t_ = [l["valeur"] / 1000 for l in t["Autres"] if l["grandeur"] == "épaisseur de la table"]
    E["C.hf_mesures"] = (min(t_), max(t_))
    E["q_stock"] = P["sac"] * P["niveaux"] / (P["palette_a"] * P["palette_b"])
    E["origine"] = o
    return E
