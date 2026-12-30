// moteur-plancherbois.js — plancher en bois : solives, poutre qui les porte, appuis, mur sous la poutre, vibrations.
// Sources : EN 1995-1-1:2004+A1:2008 (6.1.5, 6.5.2, 7.3.3 et figure 7.2) ; flexion, cisaillement et flèches : moteur-bois.js. Unités : kN, m ; contraintes en MPa.
import { GG, GQ, cherche } from "./moteur.js";
import { GM, KCR, KMOD, verifier as barre } from "./moteur-bois.js";

export const FILANTE = 1.25, AMORTI = .01, FMIN = 8, FRIGIDE = [[.5, 150], [1, 120], [2, 80], [4, 50]];      // FILANTE : solive continue sur deux travées égales, tranchant 0,625 q L et réaction 1,25 q L ; FRIGIDE : figure 7.2, a (mm/kN) et b
export function bVibration(a) { const l = FRIGIDE, i = Math.max(1, l.findIndex(p => a <= p[0])), j = a >= 4 ? 3 : i, [x, y] = l[j - 1], [X, Y] = l[j]; return Math.max(50, Math.min(150, y + (Y - y) * (a - x) / (X - x))); }
// Réduction du cisaillement dans une entaille à angle droit, du côté de l'appui (6.62), bois massif : h et x en mm
export function kEntaille(h, he, x) { const al = he / h; return al >= 1 ? 1 : Math.min(1, 5 / (Math.sqrt(h) * (Math.sqrt(al * (1 - al)) + .8 * x / h * Math.sqrt(1 / al - al * al)))); }
// Flèche sous 1 kN au milieu (mm) : plaque raide dans deux directions, sans torsion, appuyée sur deux bords ; jamais plus que la solive seule. Raideurs en kN·m²/m
export function souplesse(L, EIl, EIb, e) {
  let w = 0; for (let m = 1; m < 40; m += 2) { const k = EIl * (m * Math.PI / L) ** 4; w += (k / (4 * EIb)) ** .25 / (k * L); } const seule = L ** 3 / (48 * EIl * e); return { w: Math.min(w, seule) * 1000, seule: seule * 1000 };
}
// I : complet (avec la poutre), Ls, es, bs, hs, las, pa, hent (hauteur gardée à l'appui, 0 : sans entaille), xent, pose, cotes (1 ou 2), Lp, bp, hp, lap, boisS, boisP, service, duree, g (hors solives) et q en kN/m², psi2, ep, Ep, B, vib, aw (mm/kN), lI, lF, mur, fk, gM
export function verifier(I, k = 1, o = {}) {
  const file = I.complet && I.pose === "filantes", coef = file ? FILANTE : 1, commun = { mode: "repartie", pa: I.pa, service: I.service, duree: I.duree, q: I.q * k, psi2: I.psi2, lI: I.lI, lF: I.lF, Em: null, R: null, Q: 0, x: 0, Qk: 0 };
  const s = barre({ ...commun, L: I.Ls, b: I.bs, h: I.hs, e: I.es, la: I.las, bois: I.boisS, g: I.g }), V = [], prendre = (r, ou, p, ids) => { for (const v of r.V) if (ids[v.id]) V.push({ ...v, id: p + ids[v.id], ou }); };
  const km = [KMOD.permanent[I.service], KMOD[I.duree][I.service]], us = [GG * s.g, GG * s.g + GQ * s.q], pireDe = f => [0, 1].map(f).reduce((a, b) => b.taux > a.taux ? b : a), pousser = (id, ou, x, u) => V.push({ ...x, id, ou, u, r: 1 });
  const bV = s.V.find(v => v.id === "bV"); bV.a *= coef; bV.taux *= coef; prendre(s, "solive", "s", { bM: "M", bV: "V", bR: "R", wI: "I", wF: "F" });
  let N = null; if (I.hent > 0 && I.hent < I.hs) { const h = s.h, he = Math.min(h, I.hent - I.pa), kv = kEntaille(h * 1000, he * 1000, I.xent * 1000); N = { he, kv, ...pireDe(i => { const v = us[i] * I.Ls / 2, a = 1.5 * v / (KCR * s.b * he) / 1000, b = kv * km[i] * I.boisS.fv / GM; return { v, a, b, taux: a / b }; }) }; pousser("sN", "solive", N, "MPa"); }
  let p = null, C = null, D = null, mur = null, bande = 0;
  if (I.complet) {
    bande = I.Ls / 2 * I.cotes * coef; const gs = s.g / I.es; p = barre({ ...commun, L: I.Lp, b: I.bp, h: I.hp, e: bande, la: I.lap, bois: I.boisP, g: gs });
    // Bout d'une solive sur la poutre : longueur d'appui, bout à bout au milieu de la poutre s'il y en a des deux côtés
    const lc = file || I.cotes === 1 ? I.bp : I.bp / 2, plus = Math.min(.03, lc), lef = lc + (file ? 2 : 1) * plus, large = s.b + 2 * Math.min(.03, s.b), R = i => us[i] * I.Ls / 2 * (file ? 2 * FILANTE : 1);
    C = { lc, lef, ...pireDe(i => { const v = R(i), a = v / (s.b * lef) / 1000, b = km[i] * I.boisS.fc / GM; return { v, a, b, taux: a / b }; }) }; D = { large, ...pireDe(i => { const v = R(i), a = v / (lc * large) / 1000, b = km[i] * I.boisP.fc / GM; return { v, a, b, taux: a / b }; }) };
    pousser("sP", "solive", C, "MPa"); prendre(p, "poutre", "p", { bM: "M", bV: "V", bR: "R", wI: "I", wF: "F" }); pousser("pC", "poutre", D, "MPa");
    if (I.mur) { const v = p.VEd, a = v / (I.bp * I.lap) / 1000, b = I.fk / I.gM; mur = { v, a, b, taux: a / b }; pousser("mA", "mur", mur, "MPa"); }
  }
  const r = { s, p, N, C, D, mur, bande, coef, file, us, km };
  if (I.vib) {                                                          // plancher vide : poids propre et charges permanentes seulement (7.3.3 (3))
    const m = s.g / I.es / 9.81 * 1000, EIl = s.Ew / I.es, EIb = I.Ep * 1000 * I.ep ** 3 / 12, f1 = Math.PI / (2 * I.Ls ** 2) * Math.sqrt(EIl * 1000 / m), w = souplesse(I.Ls, EIl, EIb, I.es), n40 = f1 < 40 && EIb < EIl ? (((40 / f1) ** 2 - 1) * (I.B / I.Ls) ** 4 * EIl / EIb) ** .25 : 0, v = 4 * (.4 + .6 * n40) / (m * I.B * I.Ls + 200), b = bVibration(I.aw), lim = b ** (f1 * AMORTI - 1);
    r.X = { m, EIl, EIb, f1, ...w, n40, v, b, lim }; if (!o.charge) { V.push({ id: "vF", ou: "vibrations", taux: FMIN / f1, a: FMIN, b: f1, u: "Hz", r: 0 }, { id: "vW", ou: "vibrations", taux: w.w / I.aw, a: w.w, b: I.aw, u: "mm/kN", r: 0 }, { id: "vV", ou: "vibrations", taux: v / lim, a: v * 1000, b: lim * 1000, u: "mm/(N·s²)", r: 0, vide: true }); }
  }
  r.V = V; return r;
}
// Les vibrations se jugent plancher vide : elles ne limitent pas la charge
export function admissible(I) { const J = { ...I, q: 1 }, max = seul => cherche(k => verifier(J, k, { charge: true }).V.filter(v => !seul || v.r), 20); return { resistance: max(true), tout: max(false) }; }
