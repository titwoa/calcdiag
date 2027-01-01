// moteur-mur.js — mur en pierre ou en brique, non armé : compression en tête, à mi-hauteur et au pied, élancement, appui d'une poutre (EN 1996-1-1). Unités : kN, m ; contraintes en MPa.
import { GG, GQ, cherche, pire, qualifier } from "./moteur.js";

export const K = { brique: .55, pierre: .45 }, ELANCEMENT = 27, FLUAGE = 1.5, TAN = Math.tan(Math.PI / 6);      // tableau 3.3, groupe 1 et mortier courant ; 5.5.1.4 ; fluage : le plus fort donné pour la terre cuite (3.7.4), compté si hef/t dépasse 15
// Résistance de la maçonnerie : d'après les blocs et le mortier (3.6.1.2), ou connue par un essai. joint : un joint de mortier court dans l'épaisseur du mur (0,8 K). Petite section : 6.1.2.1 (3)
export function resistance(I) {
  const fb = Math.min(I.fb, 75), fm = Math.min(I.fm, 20, 2 * fb), k = (K[I.matiere] || 0) * (I.joint ? .8 : 1), fk = I.matiere === "connue" ? I.fk : k * fb ** .7 * fm ** .3, A = I.t * I.Lw, petit = A < .1 ? .7 + 3 * A : 1;
  return { fb, fm, k, fk, A, petit, fd: fk / I.gM * petit };
}
export const phiTete = (e, t) => Math.max(.01, 1 - 2 * e / t);                                                                        // (6.4)
export function phiMilieu(e, t, el) { const lam = el * Math.sqrt(1 / 1000), u = Math.max(0, (lam - .063) / (.73 - 1.17 * Math.min(.5, e / t))); return { lam, u, phi: Math.max(.01, phiTete(e, t) * Math.exp(-u * u / 2)) }; }      // annexe G, E = 1 000 fk
// Appui d'une poutre : lb le long du mur, pb dans l'épaisseur, a1 jusqu'au bout du mur, s entre deux poutres
export function appui(I, f) {
  const Ab = I.lb * I.pb, demi = I.h / 2 * TAN, reste = Math.max(0, I.Lw - I.a1 - I.lb), le = Math.min(I.lb + Math.min(demi, I.a1) + Math.min(demi, reste), Math.max(I.s, I.lb)), ra = Math.min(.45, Ab / (le * I.t)), a1 = Math.min(I.a1, reste);
  const brut = (1 + .3 * a1 / I.h) * (1.5 - 1.1 * ra), plafond = Math.min(1.25 + a1 / (2 * I.h), 1.5), beta = I.matiere === "connue" ? 1 : Math.max(1, Math.min(brut, plafond));      // moellons ou maçonnerie inconnue : pas de majoration, la règle vaut pour des blocs pleins et réguliers
  return { Ab, le, ra, a1, brut, plafond, beta, e: Math.max(0, (I.t - I.pb) / 2), NRd: beta * Ab * f.fd * 1000 };
}
// Plancher posé à plat : réaction au tiers de l'appui. Plancher fléchi : l'arête s'écrase à fd sur la profondeur x = Nf / fd, comptée jusqu'à 0,1 t (annexe C, (5) et figure C.2) ; au-delà, garder 0,1 t laisse la charge plus près du bord, donc du côté sûr. Nf en kN/m
export const ARETE = .1;
export function posePlancher(I, fd, Nf) { const arete = I.pose === "arete", x = Nf / (fd * 1000), xc = Math.min(x, ARETE * I.t, I.a); return { x, xc, ef: Math.max(0, I.t / 2 - (arete ? xc / 2 : I.a / 3)) }; }
// I : t, h, Lw (m), w (faux aplomb mesuré, m), matiere, joint, fb, fm, fk, gM, gm (kN/m³), plancher (« bois » ou « beton »), sain ; par mètre de mur : NGs, NQs (venant d'au-dessus), NGf, NQf (plancher, posé sur la profondeur a) ; pose : « arete » si le plancher a fléchi, sinon réaction au tiers de l'appui ; P : { G, Q } en kN, avec lb, pb, a1, s ; ou null
// Une charge permanente ou variable peut aider autant que nuire, car elle recentre l'effort : 1,35 ou 1,0 sur G, 1,5 ou 0 sur chaque charge variable, et le pire est gardé.
export function verifier(I, k = 1) {
  const f = resistance(I), P = I.P, C = P ? appui(I, f) : null, poids = I.gm * I.t * I.h, NQf = I.NQf * (P ? 1 : k), PQ = P ? P.Q * k : 0, cas = [];
  for (const gG of [GG, 1]) for (const qs of [GQ, 0]) for (const qf of [GQ, 0]) for (const qp of P ? [GQ, 0] : [0]) {
    const Nf = gG * I.NGf + qf * NQf, N = gG * I.NGs + qs * I.NQs + Nf, p = P ? (gG * P.G + qp * PQ) / C.le : 0; if (N + p > 0) cas.push({ gG, qs, qf, qp, Nf, N, p, M: Nf * posePlancher(I, f.fd, Nf).ef, Mp: P ? p * C.e : 0 });
  }
  if (!cas.length) cas.push({ gG: GG, qs: GQ, qf: GQ, qp: 0, Nf: 0, N: 0, p: 0, M: 0, Mp: 0 });
  // Hauteur de flambement : 0,75 h entre planchers en béton posés sur les deux tiers du mur, si la charge reste dans le tiers central élargi (t/4) ; sinon h
  const eMax = Math.max(...cas.map(c => (c.M + c.Mp) / Math.max(1e-9, c.N + c.p))), rho = I.plancher === "beton" && I.a >= I.t * 2 / 3 - 1e-9 && eMax <= I.t / 4 ? .75 : 1, hef = rho * I.h, el = hef / I.t, einit = Math.max(hef / 450, I.w || 0), mini = .05 * I.t;
  const tete = c => { const e = Math.max(mini, (c.N ? c.M / c.N : 0) + einit), phi = phiTete(e, I.t); return { ...c, e, phi, NEd: c.N, NRd: phi * I.t * f.fd * 1000 }; };
  const milieu = c => { const N = c.N + c.p + c.gG * poids / 2, M = (c.M + c.Mp) / 2, em = M / N + einit, ek = el > 15 ? .002 * FLUAGE * el * Math.sqrt(I.t * em) : 0, e = Math.max(mini, em + ek), r = phiMilieu(e, I.t, el); return { ...c, ...r, M, em, ek, e, NEd: N, NRd: r.phi * I.t * f.fd * 1000 }; };
  const pied = c => { const e = Math.max(mini, einit), phi = phiTete(e, I.t); return { ...c, e, phi, NEd: c.N + c.p + c.gG * poids, NRd: phi * I.t * f.fd * 1000 }; };
  const dur = g => cas.map(g).reduce((a, b) => b.NEd / b.NRd > a.NEd / a.NRd ? b : a), T = dur(tete), M = dur(milieu), B = dur(pied), v = (id, x) => ({ id, taux: x.NEd / x.NRd, a: x.NEd, b: x.NRd, u: "kN/m", r: 1 });
  const V = [v("T", T), v("M", M), v("B", B), { id: "E", taux: el / ELANCEMENT, a: el, b: ELANCEMENT, u: "", r: 1 }];
  const Nf = GG * I.NGf + GQ * NQf, pose = posePlancher(I, f.fd, Nf), ef = pose.ef; if (I.pose === "arete" && Nf > 0) V.push({ id: "F", taux: pose.x / I.a, a: Nf, b: I.a * f.fd * 1000, u: "kN/m", r: 1 });
  if (P) { C.NEd = GG * P.G + GQ * PQ; V.push({ id: "C", taux: C.NEd / C.NRd, a: C.NEd, b: C.NRd, u: "kN", r: 1 }); }
  qualifier(V, [[!I.sain, null, "nonv", "mur_abime"], [P && C.e > I.t / 4 + 1e-9, ["C"], "hors", "mur_axe"], [I.gM < 1.5, null, "hors"]]);
  return { V, f, C, T, M, B, ef, pose, poids, rho, hef, el, einit, mini, eMax };
}
// Charge admissible : exploitation du plancher (kN/m), ou de la poutre si elle est étudiée (kN)
export const admissible = I => cherche(k => verifier(I.P ? { ...I, P: { ...I.P, Q: 1 } } : { ...I, NQf: 1 }, k).V);
// Longueur d'appui nécessaire le long du mur (m), pour une profondeur pb : null si 2 m ne suffisent pas, ou si la charge resterait trop loin de l'axe
export function longueurAppui(I, pb) {
  const J = { ...I, pb }, f = resistance(J), N = GG * I.P.G + GQ * I.P.Q, t = lb => N / appui({ ...J, lb }, f).NRd; if ((I.t - pb) / 2 > I.t / 4 + 1e-9 || t(2) > 1) return null;
  let a = .01, b = 2; if (t(a) <= 1) return a; for (let i = 0; i < 50; i++) { const m = (a + b) / 2; t(m) > 1 ? a = m : b = m; } return b;
}
export const taux = r => pire(r.V).taux;
