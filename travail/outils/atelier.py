"""atelier.py — géométrie de l'atelier de la Combe (bâtiment fictif), partagée par la maquette Rhino (atelier_3d.py) et
par les plans (croquis_atelier.py). Longueurs en m. Repère : origine à l'angle intérieur sud-ouest du hall, x vers l'est,
y vers le nord, z = 0 sur le dallage fini. Portées, entraxes, sections, panneaux, presse et îlot viennent du fil rouge ;
le reste (murs, hauteurs, baies, toitures, parcelle) est une hypothèse de dessin, sans effet sur les calculs.

    python travail/outils/atelier.py        → travail/guide_calcul_plancher/donnees/atelier.json
"""
from __future__ import annotations

import json
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
D = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))
SORTIE = RACINE / "guide_calcul_plancher" / "donnees" / "atelier.json"

P = D["A"]["panneau"]
b, Cz, M = D["B"]["donnees"], D["C"], D["machine"]
T = 0.20                                               # épaisseur des murs
A = dict(X=4 * P, Y=2 * P, p=P, t=T, egout=6.0, faitage=7.6, H=D["A"]["H"],
         scies=[[[P, 0], [P, 2 * P]], [[3 * P, 0], [3 * P, 2 * P]], [[0, P], [2 * P, P]]],
         arrets=[[[2 * P, 0], [2 * P, 2 * P]], [[2 * P, P], [4 * P, P]]],
         portail=dict(x=3.0, l=4.0, h=4.5), porte=dict(x=8.0, l=1.0, h=2.1), passage=dict(y=1.0, l=1.0, h=2.1),
         baies=[dict(x=x, l=3.0, z=3.6, h=1.2) for x in (11.0, 16.0)])
NT = 4
xB = 2.0
B = dict(axes=[xB + i * b["entraxe"] for i in range(NT + 1)], y0=A["Y"] + T / 2, y1=A["Y"] + T / 2 + b["Lp"], z=3.30, h=b["h"],
         hp=b["hp"], bw=b["bw"], pot=0.30, h_mur=5.6, garde=1.0)
B.update(x0=B["axes"][0] - 0.15, x1=B["axes"][-1] + 0.15, yn=B["y1"] + 0.15)
B["escalier"] = dict(x_haut=14.0, x_palier=13.0, y=A["Y"] - 1.05, l=1.0, n=19, giron=0.28)
xC = A["X"] + T / 2                                    # axe du mur mitoyen, appui des poutrelles
C = dict(x0=xC, x1=xC + Cz["L"], z=3.00, Ht=Cz["catalogue"]["Ht"], chi=Cz["chi"], nerv=[0.35 + k * Cz["chi"] for k in range(14)], y_dalle=8.60,
         h_mur=6.2, escalier=dict(x_bas=24.8, y=8.75, l=1.2, n=17, giron=0.25), porte=dict(y=6.6, l=1.0, h=2.1),
         baies=[dict(y=y, l=1.4, z=z, h=1.2) for z in (0.9, 3.9) for y in (0.8, 3.0, 5.0)])
lx, ly = D["stockage"]["ilot"]
EQUIP = dict(presse=dict(x=P / 2, y=P / 2, a=M["entraxe_long"], b=M["entraxe_court"], platine=M["platine"]),
             ilot=dict(x=3 * P + 1.0, y=0.8, lx=lx, ly=ly, niveaux=D["stockage"]["niveaux"], palette=D["stockage"]["palette"]))
PARCELLE = dict(x0=-9.0, x1=36.0, y0=-13.0, y1=23.0, route=6.0, portail=[8.0, 14.0])

if __name__ == "__main__":
    SORTIE.write_text(json.dumps(dict(A=A, B=B, C=C, equipements=EQUIP, parcelle=PARCELLE), ensure_ascii=False, indent=1), encoding="utf-8")
    print("OK", SORTIE.relative_to(RACINE.parent))
