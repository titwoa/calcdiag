"""bois.py — poutre en bois sur deux appuis, partie « Planchers en bois » du guide 2. Écrit travail/guide_calcul_plancher/donnees/bois.json.
L'exemple est celui de la page Bois du site : correspondance.py compare les deux.

    python travail/outils/bois.py
"""
from __future__ import annotations

import json
from pathlib import Path

from controle_bois import BOIS, KM, poutre

SORTIE = Path(__file__).resolve().parents[1] / "guide_calcul_plancher" / "donnees" / "bois.json"
GG, GQ, GM, KCR = 1.35, 1.5, 1.3, 0.67          # EN 1990, tableau A1.2(B) ; EN 1995-1-1, tableau 2.3 et 6.1.7
KDEF, PSI2 = (0.6, 0.8, 2.0), 0.3               # EN 1995-1-1, tableau 3.2 ; EN 1990, tableau A1.1, logement
EXEMPLE = dict(classe="C24", L=5.0, e=2.5, b=0.20, h=0.22, la=0.12, g=1.5, q=1.5, service=0, duree="moyen", lF=250)


def calcul(classe, L, e, b, h, la, g, q, service, duree, lF):
    fm, fv, fc90, E, _, rho, _ = BOIS[classe]
    km, kd = KM[duree][service], KDEF[service]
    kh = min(1.3, max(1.0, (0.15 / h) ** 0.2))                             # 3.2 (3)
    pp = rho * 9.81e-3 * b * h
    G, Q = g * e + pp, q * e
    pEd = GG * G + GQ * Q
    MEd, VEd, W = pEd * L ** 2 / 8, pEd * L / 2, b * h ** 2 / 6
    sig, fmd = MEd / W / 1000, km * kh * fm / GM
    tau, fvd = 1.5 * VEd / (KCR * b * h) / 1000, km * fv / GM
    aire = b * (la + min(0.03, la))                                        # 6.1.5 (1) : 30 mm de plus, côté travée
    sc, fcd = VEd / aire / 1000, km * fc90 / GM
    EI = E * 1000 * b * h ** 3 / 12
    fl = lambda u: float(poutre(L, u, 0, L / 2)[2].max()) / EI * 1000
    wg, wq = fl(G), fl(Q)
    w = wg * (1 + kd) + wq * (1 + PSI2 * kd)                               # 2.2.3 (5)
    t = dict(flexion=sig / fmd, tranchant=tau / fvd, appui=sc / fcd, fleche=w / (L * 1000 / lF))
    return dict(fm=fm, fv=fv, fc90=fc90, E=E, rho=rho, km=km, kd=kd, kh=kh, pp=pp, G=G, Q=Q, pEd=pEd, MEd=MEd, VEd=VEd, W=W, sig=sig, fmd=fmd,
                seul=GG * G * L ** 2 / 8 / W / 1000 / (KM["permanent"][service] * kh * fm / GM), tau=tau, fvd=fvd, sc=sc, fcd=fcd, I=b * h ** 3 / 12, wg=wg, wq=wq, w=w, wlim=L * 1000 / lF, taux=t, pire=max(t.values()))


def q_admissible(c, cle=None):
    lo, hi = 0.0, 50.0
    for _ in range(60):
        m = (lo + hi) / 2
        r = calcul(**{**c, "q": m})
        lo, hi = (m, hi) if (r["taux"][cle] if cle else r["pire"]) <= 1 else (lo, m)
    return lo


def h_utile(c):
    h = c["h"]
    while calcul(**{**c, "h": h})["pire"] > 1:
        h += 0.01
    return h


variantes = {
    "releve": {},
    "c18": dict(classe="C18"),
    "abime": dict(b=0.18, h=0.20),
    "portee": dict(L=4.0),
    "entraxe": dict(e=1.25),
}
J = dict(
    donnees=EXEMPLE, psi2=PSI2, gm=GM, kcr=KCR, exemple=calcul(**EXEMPLE), q_adm=q_admissible(EXEMPLE), q_flexion=q_admissible(EXEMPLE, "flexion"),
    h_utile=h_utile(EXEMPLE), variantes={k: calcul(**{**EXEMPLE, **v}) for k, v in variantes.items()},
    classes={k: dict(fm=v[0], fv=v[1], fc90=v[2], E=v[3], rho=v[5]) for k, v in BOIS.items()},
)


def propre(o):
    return {k: propre(v) for k, v in o.items()} if isinstance(o, dict) else round(o, 6) if isinstance(o, float) else o


if __name__ == "__main__":
    SORTIE.write_text(json.dumps(propre(J), ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    x = J["exemple"]
    print(f"bois : M = {x['MEd']:.1f} kN·m, taux {x['taux']['flexion']:.2f} ; flèche {x['w']:.1f} mm, taux {x['taux']['fleche']:.2f} ; q admissible {J['q_adm']:.2f} kN/m² ; hauteur utile {J['h_utile']:.2f} m")
