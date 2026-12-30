// moteur-sol.js — portance du sol sous une semelle (NF P94-261, lue dans le guide Cerema de décembre 2015) et tassement de Ménard.
// Trois façons de connaître le sol : étude (pression admissible donnée), pressiomètre (pl*), pénétromètre calé sur un pressiomètre (pl* = qd / β).
export const GRDV = 1.2, GRV = { ELS: 2.3, ELU: 1.4 }, GAM = 18;                                                          // tableau 19 ; terres, kN/m³
// Facteur de portance (tableau 11) : [a, b, c, kp0], semelle filante puis carrée
export const KP = { argile: [[.2, .02, 1.3, .8], [.3, .02, 1.5, .8]], sable: [[.3, .05, 2, 1], [.22, .18, 5, 1]], craie: [[.28, .22, 2.8, .8], [.35, .31, 3, .8]], marne: [[.2, .2, 3, .8], [.2, .3, 3, .8]] };
export function facteur(nature, DB, BL) {
  const x = Math.min(2, Math.max(0, DB)), k = ([a, b, c, k0]) => k0 + (a + b * x) * (1 - Math.exp(-c * x)), [f, c] = KP[nature];
  return k(f) * (1 - BL) + k(c) * BL;                                                                                     // formules D.2.3.1 et D.2.3.2
}
// Coefficients de forme du tassement (tableau 25), interpolés sur L/B
const FORME = [[1, 1.1, 1.12], [2, 1.2, 1.53], [3, 1.3, 1.78], [5, 1.4, 2.14], [20, 1.5, 2.65]];
export function forme(r) {
  if (r >= 20) return [1.5, 2.65]; const i = Math.max(0, FORME.findIndex(f => f[0] > r) - 1), a = FORME[i], b = FORME[i + 1], k = (Math.max(1, r) - a[0]) / (b[0] - a[0]);
  return [a[1] + k * (b[1] - a[1]), a[2] + k * (b[2] - a[2])];
}
// Tassement final (m) d'une semelle sur un sol homogène : pression ajoutée q en kPa, EM en MPa (H.2.1.1)
export function tassement(q, B, rapport, EM, al, Ed = EM) {
  const [lc, ld] = forme(rapport), B0 = .6, p = Math.max(0, q) / 1000;
  return { c: al / (9 * EM) * p * lc * B, d: 2 / (9 * Ed) * p * B0 * (ld * B / B0) ** al, lc, ld };
}
// S : { methode, nature, pl, qd, rb, qadm, D, encastre } ; B ≤ L en m (L = Infinity : filante) ; pressions p (kPa) = charge verticale sur la semelle, poids compris ; ie, ieu : réduction pour charge excentrée (tableau 15), à l'ELS et à l'ELU
// modele : γR;d;v, 1,2 sous un bâtiment, 1,0 sous un mur de soutènement (NF P94-281)
export function portance(S, B, L, pELS, pELU, ie = 1, ieu = ie, modele = GRDV) {
  if (S.methode === "etude") return { V: [{ id: "S", taux: pELS / ie / S.qadm, a: pELS / ie, b: S.qadm, u: "kPa", r: 1 }], pELS, pELU, ie, adm: S.qadm };
  const pl = S.methode === "penetro" ? S.qd / S.rb : S.pl, q0 = GAM * S.D, DB = S.encastre ? S.D / B : 0, kp = facteur(S.nature, DB, B / L), qnet = kp * pl * 1000;
  const r = s => qnet / modele / GRV[s], un = (id, s, p, i) => ({ id, taux: Math.max(0, p - q0) / (i * r(s)), a: Math.max(0, p - q0) / i, b: r(s), u: "kPa", r: 1 }), V = [un("S", "ELS", pELS, ie), un("U", "ELU", pELU, ieu)];
  const t = Math.max(V[0].taux, V[1].taux);
  return { V, pELS, pELU, ie, ieu, pl, q0, DB, kp, qnet, rELS: r("ELS"), rELU: r("ELU"), adm: q0 + ie * r("ELS"), plMin: pl * t, qdMin: S.methode === "penetro" ? S.qd * t : null, faible: pl < (S.nature === "sable" ? .3 : .2) };
}
// Semelle en béton non armé (EN 1992-1-1, 12.9.3, expression 12.13 mise au carré) : a débord, h épaisseur (m), s pression de calcul du sol (kPa), αct,pl = 0,8
export function betonSeul(a, h, s, fck) {
  const fctd = .8 * .7 * .3 * fck ** (2 / 3) / 1.5, x = 3 * s / 1000 * (a / (.85 * h)) ** 2;
  return { taux: x / fctd, a: x, b: fctd, u: "MPa", r: 1 };
}
