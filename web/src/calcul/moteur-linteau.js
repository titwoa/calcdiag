// moteur-linteau.js — linteau en béton armé existant, sous un mur en maçonnerie : charge du mur, flexion, effort tranchant, ancrage, appui, flèche, perte d'acier. Unités : kN, m ; contraintes en MPa.
import { ES, FCK_MIN, GC, GG, GQ, GS, N, ancrage, appuis, asMin, cadresFaibles, cherche, courber, deformee, diagM, diagV, flexionTe, fluage, lisses, maxi, pire, qualifier, retrait, section, tranchantCadres, tranchantSans } from "./moteur.js";
import { appui, resistance } from "./moteur-mur.js";

export const PETIT = 2, SCEL = 50, LISSE = 235, HAUT = 3, ANGLE = Math.PI / 3, BANDES = 60;      // portée sous laquelle les cadres minimaux peuvent manquer (EN 1992-1-1, 6.2.1 (4)) ; ancrage d'un rond lisse, en diamètres, et sa nuance (BAEL 91, A.6.1,221) ; portée / hauteur sous laquelle la pièce est une poutre-cloison (5.3.1 (3)) ; triangle de décharge ; tranches du triangle
const aire = o => Math.PI * o * o / 4;
// Portée utile (5.3.2.2) et maçonnerie portée : triangle à 60° sur la portée, ou toute la hauteur si le mur est fissuré, percé ou trop bas
export function charge(I) {
  const L = I.L0 + 2 * Math.min(I.h, I.a) / 2, ht = L / 2 * Math.tan(ANGLE), voute = I.decharge === "triangle" && I.hm >= ht - 1e-9, p = I.gm * I.tm, W = voute ? p * L * ht / 2 : p * L * I.hm;
  const r = voute ? Array.from({ length: BANDES }, (_, i) => { const l = L / BANDES, m = (i + .5) / BANDES; return [p * ht * (1 - Math.abs(2 * m - 1)), i * l, (i + 1) * l]; }) : [];
  return { L, ht, voute, p, W, u: voute ? 0 : p * I.hm, r, pp: 25 * I.b * I.h };
}
// I : phi0 (diamètre d'origine des barres, m ; la longueur minimale d'ancrage en dépend : la rouille ne doit pas la réduire), L0, a (appui de chaque côté), b, h, d, n, phi, phic (diamètres restants, m), br, s, la (longueur ancrée), crosse ; fck, fyk, barre ; tm, hm, gm, decharge ; g, q (planchers, kN/m) ; PG, PQ (kN) à x du bord de l'ouverture ; psi2
//     mode : « repartie » ou « ponctuelle », la charge que k multiplie ; maçonnerie de l'appui : matiere, joint, fb, fm, fk, gM ; Lt (longueur du trumeau), Hp (hauteur sous le linteau) ; perte : diamètre perdu en plus, barres et cadres (m)
export function verifier(I, k = 1, o = {}) {
  const C = charge(I), L = C.L, n = o.n || N, phi = Math.max(1e-4, I.phi - (I.perte || 0)), phic = Math.max(1e-4, I.phic - (I.perte || 0)), As = I.n * aire(phi), Asw = I.br * aire(phic), fcd = I.fck / GC, fyd = I.fyk / GS, fctm = .3 * I.fck ** (2 / 3), Ecm = 22000 * ((I.fck + 8) / 10) ** .3;
  const point = I.mode === "ponctuelle", q = I.q * (point ? 1 : k), PG = point ? I.PG : 0, PQ = point ? I.PQ * k : 0, x = Math.min(L, Math.max(0, I.x + (L - I.L0) / 2)), cas = (G, Q) => ({ u: G * (C.pp + C.u + I.g) + Q * q, P: PG + PQ > 0 ? [[G * PG + Q * PQ, x]] : [], r: C.r.map(([p, a, b]) => [G * p, a, b]) }), elu = cas(GG, GQ);
  const R = flexionTe(As, I.d, I.b, I.b, I.h, fcd, fyd), M = diagM(L, elu, n), MEd = maxi(M), VEd = Math.max(...appuis(L, elu)), T = tranchantCadres(Asw, I.s, I.b, I.d, I.fck, fcd, fyd), VRc = tranchantSans(As, I.b, I.d, I.fck).VRd;
  const faible = cadresFaibles(Asw, I.s, I.b, I.d, I.fck, I.fyk), seul = VEd <= VRc && I.L0 <= PETIT + 1e-9, VRd = Math.max(VRc, faible ? 0 : T.VRd);      // seul : le béton suffit, sans cadres, pour un petit linteau
  // Ancrage : barres à reliefs selon l'Eurocode 2 ; barres lisses, 50 Ø à pleine contrainte ; barres inconnues, la plus longue des deux. Sans cadres comptés, l'effort à ancrer est V d / z (9.2.1.3 et 9.2.1.4)
  const lisse = lisses(I), sans = faible, K0 = ancrage(VEd, T, I.n, phi, I.la, I.fck, fyd, I.crosse), F = sans ? VEd / .9 : K0.F, sig = F / As / 1000, ec2 = phi / 4 * sig / K0.fbd, bael = SCEL * phi * sig / (Math.min(I.fyk, LISSE) / GS), droit = !lisse ? ec2 : I.barre === "lisse" ? bael : Math.max(ec2, bael), o0 = I.phi0 || I.phi, lmin = Math.max(.3 * o0 / 4 * fyd / K0.fbd, 10 * o0, .1), lbd = Math.max((I.crosse ? .7 : 1) * droit, lmin), K = { F, sig, fbd: K0.fbd, cot: K0.cot, sans, lisse, droit, lmin, lbd, taux: Math.max(lbd / I.la, sig / fyd) };
  const f = resistance({ ...I, t: I.tm, Lw: I.Lt }), A = appui({ matiere: I.matiere, t: I.tm, h: I.Hp, Lw: I.Lt, lb: I.a, pb: Math.min(I.b, I.tm), a1: 0, s: Infinity }, f);
  const V = [{ id: "M", taux: MEd / R.MRd, a: MEd, b: R.MRd, u: "kN·m", r: 1 }, { id: "V", taux: VEd / VRd, a: VEd, b: VRd, u: "kN", r: 1 }, { id: "K", taux: K.taux, a: lbd * 100, b: I.la * 100, u: "cm", r: 1 }, { id: "C", taux: VEd / A.NRd, a: VEd, b: A.NRd, u: "kN", r: 1 }];
  const r = { V, C, L, As, Asw, phi, phic, fcd, fyd, fctm, Ecm, R, T, VRc, VRd, faible, seul, K, f, A, elu, M, MEd, VEd, q, x };
  if (!o.sansFleche) {
    const h0 = 2 * I.b * I.h / (2 * I.h + I.b) * 1000, E = Ecm / (1 + (r.fluage = fluage(I.fck, h0))), s0 = section(As, I.d, I.b, I.b, 0, I.h, ES / Ecm), s = courber(section(As, I.d, I.b, I.b, 0, I.h, ES / E), As, I.d, (r.ret = retrait(I.fck, h0)).cs, E), long = cas(1, I.psi2), vide = cas(1, 0);
    r.E = E; r.s = s; r.Mcr = fctm * 1000 * s0.I1 / (I.h - s0.x1); const w = deformee(L, diagM(L, long), s, r.Mcr, E), w0 = deformee(L, diagM(L, vide), s, r.Mcr, E); r.w = { w, max: maxi(w), ajout: Math.max(0, maxi(w.map((y, i) => y - w0[i]))), l250: L * 4, l500: L * 2 };
    V.push({ id: "F", taux: r.w.max / r.w.l250, a: r.w.max, b: r.w.l250, u: "mm", r: 0 }, { id: "A", taux: r.w.ajout / r.w.l500, a: r.w.ajout, b: r.w.l500, u: "mm", r: 0 });
  }
  qualifier(V, [[L < HAUT * I.h - 1e-9, ["M", "V"], "nonv", "linteau_haut"], [I.fck < FCK_MIN, null, "hors", "beton"], [!R.plast || As < asMin(fctm, I.fyk, I.b, I.d), ["M"], "hors"], [faible && !seul, ["V"], "hors", "linteau_cadres"], [lisse, ["K"], "nonv", I.barre === "lisse" ? "linteau_lisse" : "linteau_inconnue"], [A.e > I.tm / 4 + 1e-9, ["C"], "hors", "mur_axe"]]);
  return r;
}
export const tranchants = r => diagV(r.L, r.elu);
// Charge d'exploitation admissible : du plancher porté (kN/m), ou de la poutre posée sur le linteau (kN)
export const admissible = I => { const J = I.mode === "ponctuelle" ? { ...I, PQ: 1 } : { ...I, q: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, n: 240 }).V, 20); return { resistance: max(true), tout: verifier(J, 0).V.some(v => v.taux > 1) ? { val: 0, cause: pire(verifier(J, 0).V).id } : cherche(k => verifier(J, k).V, 20) }; };
// Rouille à venir : taux de résistance pour un diamètre perdu en plus (barres et cadres, m), et perte qui atteint la limite. null si la limite est déjà dépassée
const resiste = (I, perte) => verifier({ ...I, perte }, 1, { sansFleche: true, n: 120 }).V.filter(v => v.id !== "C");
export const tauxPerte = (I, perte) => pire(resiste(I, perte));
export function perteLimite(I) {
  if (tauxPerte(I, 0).taux > 1) return null; let a = 0, b = Math.min(I.phi, I.phic || I.phi) - 2e-4; if (tauxPerte(I, b).taux <= 1) return { p: b, id: null };
  for (let i = 0; i < 30; i++) { const m = (a + b) / 2; tauxPerte(I, m).taux <= 1 ? a = m : b = m; } return { p: a, id: tauxPerte(I, b).id };
}
// Carbonatation : profondeur proportionnelle à la racine du temps. dc (mm) à l'âge « age » (années) ; restant : années avant l'enrobage c (mm), négatif si c'est fait
export const carbonatation = (dc, age, c) => dc > 0 && age > 0 ? { K: dc / Math.sqrt(age), restant: (c * Math.sqrt(age) / dc) ** 2 - age } : null;
