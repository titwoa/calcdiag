"""controle_poutrelles.py — lecture du DTA KP1 archivé (tableau 3, p. 24) et contrôle du moteur « poutrelles » du site contre le guide. Lancé par controle_web.py."""
from __future__ import annotations

import json
import random
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
from moteur_web import node  # noqa: E402

ICI = Path(__file__).resolve().parent
RACINE = ICI.parent
PROJET = RACINE.parent
lire = lambda nom: json.loads((RACINE / "guide_calcul_plancher" / "donnees" / nom).read_text(encoding="utf-8"))
F, EA = lire("fil_rouge.json"), lire("etats_ac.json")["C"]
Z, M, S = F["C"], F["machine"], F["stockage"]
K, P = Z["catalogue"], Z["donnees"]
TOL = 0.002


def tableau_dta() -> list[dict]:
    """Montages à entrevous béton de la page 24 : un dictionnaire par poutrelle, daN convertis en kN."""
    source = PROJET / "DE/catalogues/kp1/ATEC_KP1_UQOC-4.txt"
    if not source.exists():                       # document du fabricant, absent du dépôt public : les valeurs déjà lues, versionnées avec le site
        print("Poutrelles : avis technique KP1 absent (DE/), la page 24 n'est pas relue ; valeurs reprises de web/src/donnees.json.")
        return json.loads((PROJET / "web/src/donnees.json").read_text(encoding="utf-8"))["dta"]
    page = source.read_text(encoding="utf-8").split("=== page 24")[1].split("=== page 25")[0]
    mots = [m for x in page.splitlines() if (m := x.strip())]
    lignes, cle, montage, avant, i = [], re.compile(r"(S|X|GP)\d+$"), None, [], 0
    nb = lambda x: float(x.replace(",", "."))
    base = {}
    while i < len(mots):
        m = mots[i]
        if re.fullmatch(r"\d+\+\d+", m):
            montage, avant = m, []
        elif cle.match(m):
            v, j = [], i + 1
            while j < len(mots) and len(v) < 16 and not cle.match(mots[j]) and "+" not in mots[j]:
                if re.fullmatch(r"[\d,]+", mots[j]):
                    v.append(nb(mots[j]))
                j += 1
            if len(v) == 16:                     # première poutrelle du montage : ligne complète
                ht, chi, pm = avant[-3:]
                base = dict(montage=montage, ht=ht, chi=chi, Pm=pm / 100, hf=float(montage.split("+")[1]), I=v[0], Vwu=v[6] / 100, Vcu=v[7] / 100)
                v = v[8:9] + v[11:]
            assert len(v) == 6, (m, v)            # suivantes : Vpu, Mfa0, Mfi0, Mfiqp, Mfic, MRdu
            lignes.append(dict(base, nom=m, Vpu=v[0] / 100, Mfiqp=v[3] / 100, Mfic=v[4] / 100, MRdu=v[5] / 100))
            i = j - 1
        elif re.fullmatch(r"[\d,]+", m):
            avant.append(nb(m))
        i += 1
    return [x for x in lignes if x["montage"] != "18+5"]          # 18+5 : entrevous isolants


def base(**k) -> dict:
    return {**dict(mode="repartie", L=P["L"], chi=K["chi"], ht=K["Ht"], hf=P["hf"], Pm=K["Pm"], grev=P["g_rev"], fck=P["fck"], age=25, MRdu=K["MRdu"], Mfic=K["Mfic"],
                   Mfiqp=K["Mfiqp"], I=K["I"], Vwu=K["Vwu"], Vcu=K["Vcu"], Vpu=K["Vpu"], As=P["As_table"], dt=P["d_table"], q=0.0, Q=M["Q"], plat=M["platine"],
                   a=M["entraxe_court"], c=M["entraxe_long"], qs=S["q"], lx=S["ilot"][0], ly=S["ilot"][1], y=P["L"] / 2, psi2=0.8), **k}


def moteur(cas: list) -> list:
    return node("import * as m from './moteur-poutrelles.js'; const calc = ([I, n]) => { const r = m.verifier(I), t = {}; r.V.forEach(v => t[v.id] = v.taux);"
                "return { t, w: r.wmax, wr: r.ret.w, phi: r.phi, adm: m.admissible(I), part: n ? m.partage(I, n) : 0 }; };", cas)


def controler(dta: list) -> tuple[int, float]:
    n, pire, faux = 0, 0.0, []

    def egal(nom, x, ref, tol=TOL):
        nonlocal n, pire
        ec = abs(x - ref) / max(abs(ref), 1e-9)
        n, pire = n + 1, max(pire, ec)
        if ec > tol:
            faux.append(f"{nom} : page {x:.5g}, référence {ref:.5g} ({ec:.2%})")

    # 1. Tableau du DTA : la poutrelle du guide, lue séparément
    x = next(d for d in dta if d["nom"] == K["poutrelle"] and d["montage"] == "16+4")
    for cle, ref in dict(MRdu=K["MRdu"], Mfic=K["Mfic"], Mfiqp=K["Mfiqp"], Vwu=K["Vwu"], Vcu=K["Vcu"], Vpu=K["Vpu"], Pm=K["Pm"], chi=K["chi"] * 100, I=K["I"] * 1e8, ht=K["Ht"] * 100).items():
        egal(f"DTA {cle}", x[cle], ref)
    # 2. Fil rouge
    rep = Z["renfort"]["repartiteur"]
    cas = [[base(q=2.5, psi2=0.3), 0], [base(mode="machine"), 0], [base(mode="ilot"), 0], [base(q=2.4, psi2=0.3), 0]] + [[base(mode="machine"), r["n"]] for r in rep]
    r = moteur(cas)
    for k, nom in enumerate(("present", "presse", "ilot", "limite")):
        g = EA["nervure"][nom]
        for a, b in (("M", "taux"), ("V", "taux_V"), ("S", "taux_els"), ("P", "taux_qp"), ("F", "taux_f")):
            egal(f"{nom} {a}", r[k]["t"][a], g[b])
    egal("fluage", r[0]["phi"], EA["phi"])
    egal("retrait à venir", r[0]["wr"], EA["retrait"]["w"])
    egal("poinçonnement de la table", r[1]["t"]["T"], Z["machine_table"]["taux"])
    for x, k in zip(rep, r[4:]):
        egal(f"répartiteur, {x['n']} nervures", k["part"], x["maxi"])
    # 3. Charges admissibles, critère par critère : formules du guide
    libre = dict(Mfic=199.0, Mfiqp=199.0, Vwu=199.0, Vcu=199.0, Vpu=199.0)
    L, chi, g = P["L"], K["chi"], Z["g"]
    r = moteur([[base(q=1, **libre), 0], [base(q=1, **{**libre, "MRdu": 199.0, "Vpu": K["Vpu"]}), 0], [base(q=1, **{**libre, "MRdu": 199.0, "Mfic": K["Mfic"]}), 0],
                [base(q=1, **{**libre, "MRdu": 199.0, "Mfiqp": K["Mfiqp"]}), 0], [base(mode="pied", dt=0.03, As=5e-4, **libre), 0], [base(mode="pied", dt=0.03, As=5e-4, **{**libre, "MRdu": 199.0, "Mfiqp": K["Mfiqp"]}), 0]])
    for k, ref in zip(r, (Z["q_adm_M"], Z["q_adm_V"], Z["q_adm_els"], Z["q_adm_qp_stock"], Z["Q_adm_poutrelle"], Z["Q_adm_poutrelle_qp"])):
        egal("charge admissible", k["adm"]["resistance"]["val"], ref)
    # 4. Autres poutrelles, portées et positions au hasard : calculs.py
    al, cas = random.Random(7), []
    for _ in range(60):
        d, L = al.choice(dta), al.uniform(3, 6.5)
        mode = al.choice(["repartie", "machine", "pied", "ilot"])
        cas.append([base(mode=mode, L=L, y=al.uniform(1.3, L - 1.3), q=al.uniform(0, 3), chi=d["chi"] / 100, I=d["I"] * 1e-8, psi2=al.uniform(.2, .9), age=al.choice([.1, .5, 2, 25]), ht=d["ht"] / 100, hf=d["hf"] / 100, c=al.choice([.4, 1.6]),
                         **{k: d[k] for k in ("Pm", "MRdu", "Mfic", "Mfiqp", "Vwu", "Vcu", "Vpu")}), 0])
    for (I, _), k in zip(cas, moteur(cas)):
        L, chi, y, mode, g = I["L"], I["chi"], I["y"], I["mode"], I["Pm"] + I["grev"]
        m = 2 if mode == "machine" and I["c"] < chi else 1
        pieds = {"machine": [y - I["a"] / 2, y + I["a"] / 2], "pied": [y]}.get(mode, [])
        u, v = y - I["lx"] / 2, y + I["lx"] / 2

        def eff(gg, cq, cQ):
            if mode == "ilot":
                return C.moment_max_poutre_isostatique(L, gg * g * chi, [], [(cQ * I["qs"] * chi, u, v), (cq * I["q"] * chi, 0, u), (cq * I["q"] * chi, v, L)])
            return C.moment_max_poutre_isostatique(L, (gg * g + cq * I["q"]) * chi, [(cQ * I["Q"] * m, x) for x in pieds], [])
        e1, e2, e3, t = eff(1.35, 1.5, 1.5), eff(1, 1, 1), eff(1, I["psi2"], 1 if pieds else I["psi2"]), k["t"]
        egal(f"hasard {mode} M", t["M"], e1["Mmax"] / I["MRdu"])
        egal(f"hasard {mode} V", t["V"], e1["Vmax"] / min(I["Vwu"], I["Vcu"], I["Vpu"]))
        egal(f"hasard {mode} S", t["S"], e2["Mmax"] / I["Mfic"])
        egal(f"hasard {mode} P", t["P"], e3["Mmax"] / I["Mfiqp"])
        eps = C.retrait_a_venir(I["fck"], max(2000 * I["hf"], 100.0), 50.0, I["age"] * 365)
        egal(f"hasard {mode} retrait", k["wr"], C.fleche_retrait_dalle(L, chi, I["ht"], I["hf"], I["I"], eps))
    if faux:
        print(*faux[:40], sep="\n")
        raise SystemExit(f"{len(faux)} écart(s) sur {n} contrôles (poutrelles)")
    return n, pire
