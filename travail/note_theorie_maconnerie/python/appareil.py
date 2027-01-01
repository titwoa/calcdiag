"""appareil.py — ce que relient les boutisses et les harpages. Écrit donnees/appareil_calcules.json. Unités : kN, m, kPa.
Le frottement suit l'Eurocode 6 (0,4) ; l'adhérence du mortier est négligée. Les valeurs de harpage sont des bornes hautes : tous les joints glissent à la fois, aucune pierre ne casse."""
import json
from math import pi
from pathlib import Path

import numpy as np

ICI = Path(__file__).resolve().parents[1]; MU = .4

# --- Brique de 22 × 10,5 × 6,5 cm, joints de 1 cm, mur de 22 cm. Motif : (longueur vue, boutisses vues) par suite d'assises
LB, l, a = .23, .115, .075
MOTIFS = {"Panneresses": ([(LB, 0)], LB / 2), "Américain, 1 sur 6": ([(LB, 0)] * 5 + [(l, 1)], l / 2), "Flamand": ([(LB + l, 1)], l / 2), "Anglais": ([(LB, 0), (l, 1)], l / 2)}
appareils = [dict(nom=k, nb=sum(b / L for L, b in m) / len(m) / a, part=sum(b * l / L for L, b in m) / len(m), u=u, long=MU * u / a) for k, (m, u) in MOTIFS.items()]

# --- Mur de moellons de 50 cm : deux faces de 20 cm, remplissage de 10 cm
g, w, b, face, mu_r = 20., .10, .20, .20, .6
p_rempl = 18 * w / 2 / mu_r                                   # silo : au-delà d'une certaine profondeur, le frottement porte tout
tient = lambda z: 2 * MU * g * z * b * face                   # une pierre prise dans une face, serrée dessus et dessous
H, t = 3.5, .5; V = 1. * H / 2; tau = 1.5 * V / t

# --- Angle harpé : façade de 6 m de haut, 50 cm, 6 m entre deux refends de 50 cm, assises de 25 cm
Hf, tf, L, h, gf = 6., .5, 6., .25, 18.; z = np.arange(1, round(Hf / h) + 1) * h; f = MU * gf * z * tf * tf
seule = gf * Hf * tf * tf / 2 / Hf * L; angle = float((f * (Hf - z)).sum() / Hf)
R = dict(
    mu=MU, appareils=appareils, moellon=MU * .08 / .20,
    deux=dict(raideur=2 * .5 ** 3, bascule=.5), essai=dict(sans=48.8, avec=101.5),
    boutisse=dict(p=p_rempl, z=p_rempl / tient(1), tient={str(k): tient(k) for k in (1, 2, 4)}, tau=tau, sig=tau / (b * b) / 1000, croise=2 * .65 * t - t),
    angle=dict(H=Hf, L=L, total=float(f.sum()), seule=seule, un=angle, fois=(seule + 2 * angle) / seule, haut=float(f[z <= 1].sum() / f.sum())),
    tirant=pi / 4 * 16 ** 2 * 235 / 1000)
(ICI / "donnees/appareil_calcules.json").write_text(json.dumps(R, indent=1) + "\n", encoding="utf-8", newline="\n"); print(json.dumps(R, indent=None, ensure_ascii=False))
