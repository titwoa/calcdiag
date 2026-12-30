"""dossier.py — un bâtiment, du relevé à la note : une seule saisie.

    python travail/outils/dossier.py Combe

  1. lit releves/Releves_<nom>.xlsx et en tire les données de calcul (entrees.py) ;
  2. remplit la colonne « Votre cas » du classeur de vérification -> livrables/dossiers/<nom>/Verification_<nom>.xlsx ;
  3. recalcule ce classeur avec LibreOffice : valeurs retenues, puis chaque grandeur douteuse au plus bas et au plus haut,
     puis tout du mauvais côté et tout du bon côté. Les doutes sont supposés indépendants : leurs écarts s'ajoutent en carré ;
  4. en tire un verdict à trois issues par vérification, et la mesure qui le ferait basculer
     -> travail/guide_calcul_plancher/donnees/dossier_<nom>.json, lu par la note (travail/note/Note.typ) et par les guides.

La fourchette traduit le doute sur les mesures et sur la méthode ; les coefficients de sécurité restent dans chaque calcul.
"""
from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from openpyxl import load_workbook

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402
import classeur as K  # noqa: E402
import entrees  # noqa: E402
import releves  # noqa: E402

PROJET = Path(__file__).resolve().parents[2]
DONNEES = PROJET / "travail" / "guide_calcul_plancher" / "donnees"


# ---- 2. Du relevé aux cases du classeur ----------------------------------------------------------------------------
def pire_forage(E: dict) -> tuple:
    """Forage au plus grand Deq/H (même choix que le guide), et ses modules."""
    ref = next(f for f in E["forages"] if f["nom"] == E["A.calage"])
    alpha = {c[0]: E[f"A.Es_ref_{i}"] / c[2] for i, c in enumerate(ref["couches"], 1)}
    Hm = sum(f["H"] for f in E["forages"]) / len(E["forages"])
    beton = C.beton_dallage(E["A.fck"], Hm, RH=50.0, t0=28.0)
    res = []
    for f in E["forages"]:
        couches = [dict(nom=n, ep=e, Es=alpha[n] * q) for n, e, q in f["couches"]]
        m = C.deq_multicouche(beton["Ebv"], f["H"], couches + [dict(nom="substratum", ep=None, Es=E["A.Es_sub"])])
        res.append((m["Deq"] / f["H"], f, couches))
    return max(res, key=lambda r: r[0])[1:] + (Hm,)


def cases(E: dict) -> dict:
    entrees.exiger(E, "C.Mfiqp")
    o = E["origine"]
    f, couches, Hm = pire_forage(E)
    s = {("Dallage", "H"): (f["H"], f"A-{f['nom']}"), ("Dallage", "Hm"): (round(Hm, 6), "moyenne des carottes"), ("Dallage", "fck"): (E["A.fck"], o["A.fck"]),
         ("Dallage", "Esub"): (E["A.Es_sub"], o["A.Es_sub"]), ("Dallage", "Q"): (E["Q"], o["Q"]), ("Dallage", "d"): (round(E["A.d_joint"] * 2 ** 0.5, 4), o["A.d_joint"]),
         ("Dallage", "db"): (E["A.d_joint"], o["A.d_joint"]), ("Dallage", "om"): (E["A.om_angle"], o["A.om_angle"]), ("Dallage", "omb"): (E["A.om_bord"], o["A.om_bord"]),
         ("Dallage", "q"): (round(E["q_stock"], 6), o["sac"])}
    for i in range(3):
        c = couches[i] if i < len(couches) else dict(ep=0.0, Es=10.0)
        s["Dallage", f"e{i}"] = (c["ep"], f"A-{f['nom']}, pénétromètre")
        s["Dallage", f"E{i}"] = (round(c["Es"], 4), f"A-{f['nom']}, pénétromètre calé en {E['A.calage']}")
    for cle, k in dict(h="h", hc="chape", grev="g_rev", e="entraxe", bw="bw", hp="hp", Lp="Lp", As_d="As_d", d_d="d_d", As_r="As_r", d_r="d_r", As_p="As_p", d_p="d_p",
                       Asw="Asw", s="s", fck="fck", fyk="fyk", qp="q").items():
        s["Dalle_poutres", cle] = (E[f"B.{k}"], o.get(f"B.{k}", ""))
    for cle, k in dict(bp="platine", Qm="Q", am="ecart_a", em="ecart_b").items():
        s["Dalle_poutres", cle] = (E[k], o[k])
    for cle, k in dict(chi="chi", Pm="Pm", MRdu="MRdu", Mfic="Mfic", Mfiqp="Mfiqp", Vwu="Vwu", Vcu="Vcu", Vpu="Vpu", I="I", fck="fck", hf="hf", dt="d_table", At="As_table", grev="g_rev", L="L", prof="profil").items():
        s["Poutrelles", cle] = (E[f"C.{k}"], o.get(f"C.{k}", ""))
    s["Poutrelles", "Qp"], s["Poutrelles", "ec"] = (E["Q"], o["Q"]), (E["ecart_a"], o["ecart_a"])
    # feuille Charges, colonnes libres : E la machine, F le stockage, G la charge d'aujourd'hui sur tout le plancher
    for l, k in ((5, "Q"), (6, "platine"), (7, "ecart_a"), (8, "ecart_b")):
        s["Charges", f"E{l}"] = (E[k], o[k])
    for l, v in ((9, round(E["q_stock"], 6)), (10, E["ilot_x"]), (11, E["ilot_y"])):
        s["Charges", f"F{l}"] = (v, o["ilot_x"] if l > 9 else o["sac"])
    return s


# ---- 3. Les doutes : un réglage par grandeur ------------------------------------------------------------------------
# (clé de la feuille Projet, zone, cases concernées, comment la valeur s'applique, côté défavorable)
DOUTES = [("Q", "ABC", [("Dallage", "Q"), ("Dalle_poutres", "Qm"), ("Poutrelles", "Qp"), ("Charges", "E5")], "valeur", "haut"),
          ("sac", "ABC", [("Dallage", "q"), ("Charges", "F9")], "stock", "haut"),
          ("A.H", "A", [("Dallage", "H")], "valeur", "bas"), ("A.k_sol", "A", [("Dallage", "E1")], "facteur", "bas"), ("A.fck", "A", [("Dallage", "fck")], "valeur", "bas"),
          ("B.fyk", "B", [("Dalle_poutres", "fyk")], "valeur", "bas"), ("B.g_rev", "B", [("Dalle_poutres", "grev")], "valeur", "haut"), ("B.Lp", "B", [("Dalle_poutres", "Lp")], "valeur", "haut"),
          ("B.d", "B", [("Dalle_poutres", "d_d"), ("Dalle_poutres", "d_r"), ("Dalle_poutres", "d_p")], "ecart", "bas"), ("B.fck", "B", [("Dalle_poutres", "fck")], "valeur", "bas"),
          ("C.L", "C", [("Poutrelles", "L")], "valeur", "haut"), ("C.g_rev", "C", [("Poutrelles", "grev")], "valeur", "haut"), ("C.d_table", "C", [("Poutrelles", "dt")], "valeur", "bas")]


def bornes(E, ligne, H):
    b, h = ligne["bas"], ligne["haut"]
    if ligne["cle"] == "A.H" and b is None:
        b, h = E["H_mesures"]
    return b, h


def appliquer(s, E, doute, v):
    """Cases du classeur quand une grandeur douteuse prend la valeur v."""
    cle, _, cibles, mode, _ = doute
    f = dict(valeur=lambda x: v, facteur=lambda x: x * v, ecart=lambda x: round(x + v, 4), stock=lambda x: round(x * v / E["sac"], 6))[mode]
    return {c: (f(s[c][0]), s[c][1]) for c in cibles}


# ---- 4. Les vérifications ------------------------------------------------------------------------------------------
# (id, zone, objet, nom, critère, feuille, clé, méthode)
VERIFS = [("A1", "A", "machine", "au centre d'un panneau", "contrainte", "Charges", "tc_E", "centre"), ("A2", "A", "machine", "un pied au bord étudié", "contrainte", "Charges", "tb_E", "bord"),
          ("A3", "A", "machine", "un pied dans l'angle étudié", "contrainte", "Charges", "ta_E", "angle"), ("A4", "A", "stockage", "loin des joints", "contrainte", "Charges", "tc_F", "ilot"),
          ("B1", "B", "present", "poutre", "flexion", "Dalle_poutres", "tp", None),
          ("B2", "B", "machine", "dalle", "flexion", "Charges", "td_E", "presse_dalle"), ("B3", "B", "machine", "dalle", "flèche L/250", "Dalle_poutres", "twd", None),
          ("B4", "B", "machine", "poutre", "flexion", "Charges", "tp_E", None), ("B5", "B", "machine", "poutre", "tranchant", "Charges", "tv_E", None),
          ("B6", "B", "stockage", "dalle", "flexion", "Charges", "td_F", "ilot_dalle"), ("B7", "B", "stockage", "poutre", "flexion", "Charges", "tp_F", None), ("B8", "B", "stockage", "poutre", "tranchant", "Charges", "tv_F", None),
          ("C1", "C", "present", "poutrelle", "flexion", "present", "M", None), ("C2", "C", "present", "poutrelle", "tranchant", "present", "V", None),
          ("C3", "C", "machine", "poutrelle", "flexion", "Charges", "tn_E", "partage"), ("C4", "C", "machine", "poutrelle", "tranchant", "Charges", "tw_E", None), ("C5", "C", "machine", "table", "poinçonnement", "Charges", "tt_E", None),
          ("C10", "C", "machine", "poutrelle", "traction, longue durée", "Charges", "tq_E", "partage"),
          ("C6", "C", "stockage", "poutrelle", "flexion", "Charges", "tn_F", "partage"), ("C7", "C", "stockage", "poutrelle", "tranchant", "Charges", "tw_F", None),
          ("C11", "C", "stockage", "poutrelle", "traction, longue durée", "Charges", "tq_F", None),     # îlot : il charge plusieurs poutrelles voisines à la fois, partage non compté
          ("C8", "C", "profil", "profilé de mur à mur", "flexion", "Poutrelles", "hM", None), ("C9", "C", "profil", "profilé de mur à mur", "flèche L/500", "Poutrelles", "hf_", None)]


def methodes() -> dict:
    """Écart entre les formules et les éléments finis (Pynite, CalculiX), mesuré sur le fil rouge : (bas, haut), rapports au guide."""
    L = json.loads((DONNEES / "comparaison.json").read_text(encoding="utf-8"))["lignes"]
    def rap(debut):
        x = next(l for l in L if l["nom"].startswith(debut))
        q = [x[k] / x["guide"] for k in ("pynite", "calculix") if x[k] is not None]
        return min(1.0, *q), max(1.0, *q)
    r = {k: rap(n) for k, n in dict(centre="Pied au centre", bord="Pied à 15 cm", angle="Pied dans un angle", ilot="Îlot au centre", presse_dalle="Dalle sous presse", ilot_dalle="Dalle sous îlot",
                                    partage="Plancher entier sous presse").items()}
    return r


def valeurs(chemin: Path) -> dict:
    """Taux lus dans une copie recalculée ; formules seules, et de quoi ajouter l'écart de méthode au centre d'un panneau."""
    wb = load_workbook(chemin, data_only=True, read_only=False)
    lit = lambda f, k: wb[f][K.REFS[f][k].replace("$", "")].value                                                          # noqa: E731
    P = {k: lit("Poutrelles", k) for k in ("gG", "gQ", "g", "chi", "L", "MRdu", "VRd")}
    q = wb["Etat"]["A1"].value
    pu = (P["gG"] * P["g"] + P["gQ"] * q) * P["chi"]
    t = {}
    for id_, *_, f, k, _ in VERIFS:
        t[id_] = (dict(M=pu * P["L"] ** 2 / 8 / P["MRdu"], V=pu * P["L"] / 2 / P["VRd"])[k]) if f == "present" else lit(f, k)
        assert isinstance(t[id_], (int, float)), (id_, t[id_], chemin.name)
    return dict(t=t, pied=lit("Dallage", "tc"))


def avec_methode(v: dict, m: dict, cote: int) -> dict:
    """Taux corrigés de l'écart de méthode : cote 0, le plus favorable ; 1, le plus défavorable."""
    t = dict(v["t"])
    for id_, *_, meth in VERIFS:
        if meth == "centre":                         # le pic ne concerne que le pied étudié, pas l'effet des trois autres
            t[id_] += (m[meth][cote] - 1) * v["pied"]
        elif meth:
            t[id_] *= m[meth][cote]
    return t


NOM_METHODE = dict(centre="pic de contrainte sous une petite platine", bord="calcul du bord : formule ou éléments finis", angle="calcul de l'angle : formule ou éléments finis", ilot="calcul de l'îlot : formule ou éléments finis",
                   presse_dalle="dalle calculée par bandes ou en plaque", ilot_dalle="dalle calculée par bandes ou en plaque", partage="partage de la charge entre poutrelles")
MESURE_METHODE = dict(centre="élargir les platines, ou refaire le calcul par éléments finis avec la vraie platine", bord="reculer les pieds du bord, ou refaire le calcul par éléments finis",
                      angle="ne pas compter sur l'angle : déplacer la machine", ilot="calcul par éléments finis", presse_dalle="calcul de la dalle par éléments finis", ilot_dalle="calcul de la dalle par éléments finis",
                      partage="calcul du plancher entier par éléments finis")


def recalculer(dossier: Path, tmp: Path, n_par: int = 5) -> Path:
    """Recalcule toutes les variantes avec LibreOffice, par lots menés de front (un profil par lot)."""
    soffice = shutil.which("soffice") or r"C:\Program Files\LibreOffice\program\soffice.exe"
    out, fichiers, jobs = tmp / "sortie", sorted(dossier.glob("*.xlsx")), []
    for i in range(n_par):
        lot = fichiers[i::n_par]
        if lot:
            jobs.append(subprocess.Popen([soffice, "--headless", "--norestore", f"-env:UserInstallation={(tmp / f'profil{i}').as_uri()}", "--convert-to", "xlsx:Calc MS Excel 2007 XML",
                                          "--outdir", str(out), *map(str, lot)], stdout=subprocess.PIPE, stderr=subprocess.PIPE))
    for j in jobs:
        j.communicate(timeout=300)
    manque = [f.name for f in fichiers if not (out / f.name).exists()]
    if manque:
        raise SystemExit(f"LibreOffice n'a pas recalculé : {manque}")
    return out


def main(nom: str):
    source = PROJET / "releves" / f"Releves_{nom}.xlsx"
    T = releves.lecture(source)
    E = entrees.lire(T)
    P = {l["cle"]: l for l in T["Projet"]}
    s = cases(E)
    wb = K.construire(s)
    sortie = PROJET / "livrables" / "dossiers" / nom
    sortie.mkdir(parents=True, exist_ok=True)
    livre = sortie / f"Verification_{nom}.xlsx"
    wb.save(livre)
    # variantes : le même classeur, quelques cases changées ; une feuille de service porte la charge actuelle des poutrelles
    wb.create_sheet("Etat")["A1"] = E["C.q"]
    adresse = lambda c: (c[0], c[1] if c[0] == "Charges" else K.REFS[c[0]][c[1]].replace("$C$", "E"))                      # noqa: E731
    f, _, _ = pire_forage(E)
    dt = [(d, *bornes(E, P[d[0]], f["H"])) for d in DOUTES]
    dt = [x for x in dt if x[1] is not None and x[2] is not None]
    var = {"base": {}}
    zones = {z: [x for x in dt if x[0][1] == z] for z in ("ABC", "A", "B", "C")}
    # les trois planchers sont indépendants : une même copie du classeur porte une variante de chacun
    copies, rang = {}, 0
    for i in range(max(len(zones[z]) for z in "ABC")):
        for cote in (0, 1):
            ch, qui = {}, []
            for z in "ABC":
                if i < len(zones[z]):
                    d, b, h = zones[z][i]
                    ch.update(appliquer(s, E, d, (b, h)[cote]))
                    qui.append(d[0])
            copies[f"v{i}_{cote}"] = (ch, qui, cote)
    for cote in (0, 1):                               # machine et stockage : colonnes différentes, même copie
        ch = {}
        for d, b, h in zones["ABC"]:
            ch.update(appliquer(s, E, d, (b, h)[cote]))
        copies[f"c_{cote}"] = (ch, [d[0] for d, _, _ in zones["ABC"]], cote)
    for nom_, mauvais in (("pire", True), ("mieux", False)):
        ch = {}
        for d, b, h in dt:
            ch.update(appliquer(s, E, d, b if (d[4] == "bas") == mauvais else h))
        copies[nom_] = (ch, [], None)
    copies["base"] = ({}, [], None)
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        tmp = Path(tmp)
        (tmp / "entree").mkdir()
        for n_, (ch, _, _) in copies.items():
            for c, (v, _) in ch.items():
                fe, ad = adresse(c)
                wb[fe][ad].value = v
            wb.save(tmp / "entree" / f"{n_}.xlsx")
            for c in ch:
                fe, ad = adresse(c)
                wb[fe][ad].value = s[c][0]
        out = recalculer(tmp / "entree", tmp)
        err = K.erreurs_formules(out / "base.xlsx")
        if err:
            raise SystemExit(f"erreurs de formule : {err[:10]}")
        V = {n_: valeurs(out / f"{n_}.xlsx") for n_ in copies}
        # le classeur livré garde les valeurs calculées : lisible sans Excel, et recalculé à l'ouverture
        wb2 = load_workbook(out / "base.xlsx", data_only=True)
        donnees = {k: wb2["Dallage"][K.REFS["Dallage"][k].replace("$", "")].value for k in ("Deq", "slim", "Lsb", "qadm", "Qc")}
        donnees.update({"B_" + k: wb2["Dalle_poutres"][K.REFS["Dalle_poutres"][k].replace("$", "")].value for k in ("MRd_d", "MRd_p", "VRdp", "qadm")})
        donnees.update({"C_" + k: wb2["Poutrelles"][K.REFS["Poutrelles"][k].replace("$", "")].value for k in ("qadm", "Qadm", "hM", "hf_")})
    m = methodes()
    base, pire, mieux = V["base"]["t"], avec_methode(V["pire"], m, 1), avec_methode(V["mieux"], m, 0)
    res, alertes = [], []
    for id_, zone, objet, nom_, critere, *_, meth in VERIFS:
        effets = []
        for n_, (_, qui, cote) in copies.items():
            if cote != 0:
                continue
            for q in qui:
                z = next(d[1] for d in DOUTES if d[0] == q)
                if zone not in z or (q == "Q" and objet not in ("machine", "profil")) or (q == "sac" and objet != "stockage"):
                    continue
                a, b = V[n_]["t"][id_], V[n_[:-1] + "1"]["t"][id_]
                effets.append(dict(cle=q, nom=P[q]["grandeur"].split(" : ")[-1], bas=min(a, b), haut=max(a, b), mesure=P[q]["mesure"]))
        if meth:
            a, b = (avec_methode(V["base"], m, c)[id_] for c in (0, 1))
            effets.append(dict(cle="methode", nom=NOM_METHODE[meth], bas=a, haut=b, mesure=MESURE_METHODE[meth]))
        t, lo, hi = base[id_], mieux[id_], pire[id_]
        for e in effets:                              # la borne « tout du mauvais côté » doit couvrir chaque doute pris seul
            if e["bas"] < lo - 1e-6 or e["haut"] > hi + 1e-6:
                alertes.append((id_, e["cle"], e["bas"], e["haut"], lo, hi))
        effets.sort(key=lambda e: e["bas"] - e["haut"])
        # doutes indépendants : écarts ajoutés en carré (racine de la somme des carrés) ; lo et hi, tout du même côté à la fois
        p_lo = max(lo, t - sum((t - e["bas"]) ** 2 for e in effets) ** 0.5)
        p_hi = min(hi, t + sum((e["haut"] - t) ** 2 for e in effets) ** 0.5)
        verdict = "passe" if p_hi <= 1 else "refus" if p_lo > 1 else "doute"
        # la grandeur à mesurer : celle dont le doute, seul, franchit la limite ; à défaut, celle qui pèse le plus
        seul = [e for e in effets if (e["haut"] > 1) != (e["bas"] > 1)]
        res.append(dict(id=id_, zone=zone, objet=objet, nom=nom_, critere=critere, t=t, bas=p_lo, haut=p_hi, mieux=lo, pire=hi, verdict=verdict, effets=[e for e in effets if e["haut"] - e["bas"] > 0.005], seul=bool(seul), decisif=(seul or effets or [None])[0]))
    if alertes:
        raise SystemExit(f"fourchette qui ne couvre pas ses doutes : {alertes}")
    ordre = dict(refus=2, doute=1, passe=0)
    conclusions = {z: {ob: max((r for r in res if r["zone"] == z and r["objet"] == ob), key=lambda r: (ordre[r["verdict"]], r["haut"]))["verdict"] for ob in dict.fromkeys(r["objet"] for r in res if r["zone"] == z)} for z in "ABC"}
    entrees_ = [dict(cle=k, grandeur=l["grandeur"], unite=l["unite"] or "", valeur=E["B.fck"] if k == "B.fck" else E.get(k), origine=E["origine"].get(k, ""), bas=bornes(E, l, 0)[0], haut=bornes(E, l, 0)[1], doute=l["doute"], mesure=l["mesure"]) for k, l in P.items()]
    J = dict(nom=nom, batiment=E["batiment"], entrees={e["cle"]: e for e in entrees_}, calculees={k: v for k, v in E.items() if k.startswith(("B.As", "B.d_", "B.desc", "B.s", "C.As", "q_"))}, origine=E["origine"],
             forage=dict(nom=f["nom"], H=f["H"]), resultats=donnees, verifs=res, conclusions=conclusions, methodes=m, n_calculs=len(copies))
    (DONNEES / f"dossier_{nom}.json").write_text(json.dumps(J, ensure_ascii=False, indent=1), encoding="utf-8")
    for r in res:
        print(f"  {r['id']} {r['objet']:9s} {r['nom'][:30]:30s} {r['critere']:14s} {r['mieux']:5.2f} [{r['bas']:5.2f} | {r['t']:5.2f} | {r['haut']:5.2f}] {r['pire']:5.2f}  {r['verdict']:6s} {r['decisif']['nom'] if r['decisif'] else ''}{'  (seul, fait basculer)' if r['seul'] else ''}")
    print(f"{len(copies)} calculs ; écrit {livre.relative_to(PROJET)} et dossier_{nom}.json")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "Combe")
