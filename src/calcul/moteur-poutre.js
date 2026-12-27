// moteur-poutre.js — poutre rectangulaire ou en té sur deux appuis simples, aciers relevés (Eurocode 2).
import { qualifier, FCK_MIN, lisses, asMin, cadresFaibles, GC, GS, GG, GQ, ES, N, flexionTe, tranchantCadres, tranchantSans, fluage, section, reprise, ancrage, appuis, diagM, maxi, fleches, cherche } from "./moteur.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";

// I : L, b, h, hf, beff, d, s, x en m ; As, Asw en m² ; g (hors poids propre), q en kN/m ; Q en kN ; k : multiplicateur de la charge étudiée
// Facultatifs : cg, cd (1 : la poutre continue à gauche, à droite), Ash, dh (chapeaux) ; na, phi, la, crosse (barres du bas à l'appui) ; Asp, dp (aciers ajoutés)
export function verifier(I, k = 1, o = {}) {
  const te = I.beff > I.b && I.hf > 0, beff = te ? I.beff : I.b, hf = te ? I.hf : 0, n = o.n || N, L = I.L;
  const fcd = I.fck / GC, fyd = I.fyk / GS, fctm = 0.3 * I.fck ** (2 / 3), Ecm = 22000 * ((I.fck + 8) / 10) ** 0.3;
  const plus = I.Asp > 0, pp = 25 * I.b * (I.h - hf + (plus ? Math.max(0, I.dp + .04 - I.h) : 0)), g = pp + I.g, ponct = I.mode === "ponctuelle", q = ponct ? I.q : I.q * k, Q = ponct ? I.Q * k : 0;
  const As = I.As + (plus ? I.Asp : 0), dm = plus ? (I.As * I.d + I.Asp * I.dp) / As : I.d;                    // aciers ajoutés : même acier, à plein, une fois le béton durci
  const R = flexionTe(As, dm, I.b, beff, te ? hf : I.h, fcd, fyd), T = tranchantCadres(I.Asw, I.s, I.b, I.d, I.fck, fcd, fyd);
  const cas = (gg, a, b) => ({ u: gg * g + a * q, P: Q ? [[b * Q, I.x]] : [], r: [] }), elu = cas(GG, GQ, GQ), qp = cas(1, I.psi2, I.psi2);
  const H = I.Ash > 0 && (I.cg || I.cd) ? flexionTe(I.Ash, I.dh, I.b, I.b, I.h, fcd, fyd) : null, souple = H && H.xd <= .25;      // 5.6.2 : rotation possible sans calcul si x/d ≤ 0,25
  const { m: Ma, M } = reprise(diagM(L, elu, n), souple ? H.MRd : 0, I.cg, I.cd), [Ag, Ad] = appuis(L, elu), dV = ((I.cg || 0) - (I.cd || 0)) * Ma / L, MEd = maxi(M), VEd = Math.max(Ag + dV, Ad - dV);
  const V = [{ id: "M", taux: MEd / R.MRd, a: MEd, b: R.MRd, u: "kN·m", r: 1 }, { id: "V", taux: VEd / T.VRd, a: VEd, b: T.VRd, u: "kN", r: 1 }];
  const Vs = Math.max(I.cg ? 0 : Ag + dV, I.cd ? 0 : Ad - dV), K = I.na && Vs > 0 ? ancrage(Vs, T, I.na, I.phi, I.la, I.fck, fyd, I.crosse) : null;
  if (K) V.push({ id: "K", taux: K.taux, a: K.lbd * 100, b: I.la * 100, u: "cm", r: 1 });
  const VRc = tranchantSans((I.na && I.n ? Math.min(1, I.na / I.n) : 1) * I.As, I.b, I.d, I.fck).VRd;          // béton seul (6.2.2), avec les barres qui arrivent sur l'appui
  if (I.mode === "repartie" && !o.mobile) {                                // charges mobiles : l'essieu entier sur l'élément, en un point (prudent) ; Qk seule
    const calcul = (Q, q, x) => verifier({ ...I, mode: "ponctuelle", Q, q, x }, 1, { n: 120, sansFleche: true, mobile: true }).V;
    if (I.chariot) V.push(...resume("h", [L / 2, ROUE / 2].map(x => calcul(I.chariot.phi * I.chariot.axe, q, x)))); if (I.Qk > 0 && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(x => calcul(I.Qk, 0, x))));
  }
  const r = { V, H, souple, VRc, Ma, K, As, dm, te, beff, hf, fcd, fyd, fctm, Ecm, pp, g, q, Q, R, T, elu, qp, M, MEd, VEd };
  if (!o.sansFleche) {
    const perim = beff + (te ? beff - I.b : 0) + 2 * (I.h - hf) + (te ? 0 : I.b), h0 = 2 * (beff * hf + I.b * (I.h - hf)) / perim * 1000;   // te : dessus et dessous de dalle, joues, sans le dessous de l'âme
    const phi = fluage(I.fck, h0), E = Ecm / (1 + phi), hs = te ? hf : 0;
    const s0 = section(As, dm, beff, I.b, hs, I.h, ES / Ecm), s = section(As, dm, beff, I.b, hs, I.h, ES / E);
    r.phi = phi; r.E = E; r.s = s; r.Mcr = fctm * 1000 * s0.I1 / (I.h - s0.x1); r.f = fleches(L, qp, g, s, r.Mcr, E);
    V.push({ id: "F", taux: r.f.max / r.f.l250, a: r.f.max, b: r.f.l250, u: "mm", r: 0 }, { id: "A", taux: r.f.ajout / r.f.l500, a: r.f.ajout, b: r.f.l500, u: "mm", r: 0 });
  }
  qualifier(V, [[I.fck < FCK_MIN, null, "hors", "beton"], [!R.plast || As < asMin(fctm, I.fyk, I.b, dm), ["M"], "hors"], [cadresFaibles(I.Asw, I.s, I.b, I.d, I.fck, I.fyk), ["V"], "hors"], [lisses(I), [K ? "K" : "V"], "nonv", I.barre]]);
  return r;
}
export function admissible(I) {
  const J = { ...I, [I.mode === "ponctuelle" ? "Q" : "q"]: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, n: 240, sansQk: true }).V, 20);
  return { resistance: max(true), tout: max(false) };
}
// Armatures nécessaires sous la charge étudiée, et barres du commerce qui conviennent, de la plus juste à la plus forte.
// I.o, I.oc : diamètres relevés (mm) ; I.br : brins des cadres. Un seul diamètre par solution, deux lits au plus.
export const BARRES = [8, 10, 12, 14, 16, 20, 25, 32, 40], CADRES = [6, 8, 10, 12], JEU = .025;                 // JEU : écart libre entre barres, 8.2 : Ø, 20 mm, granulat (20 mm) + 5
const airem = o => Math.PI * o * o / 4 * 1e-6;
export function armatures(I, r) {
  const hf = r.hf || I.h, MR = (A, d) => flexionTe(A, d, I.b, r.beff, hf, r.fcd, r.fyd), lim = 0.0035 / (0.0035 + r.fyd / ES), d = I.d;
  const racine = (f, a, b) => { for (let i = 0; i < 60; i++) { const m = (a + b) / 2; f(m) ? a = m : b = m; } return (a + b) / 2; };
  const Amax = racine(A => MR(A, d).xd <= lim, 0, r.beff * I.h), possible = MR(Amax, d).MRd >= r.MEd, As = possible ? racine(A => MR(A, d).MRd < r.MEd, 0, Amax) : null;
  const min = Math.max(0.26 * r.fctm / I.fyk, 0.0013) * I.b * d, cadre = (I.oc || 8) / 1000, o0 = (I.o || I.phi * 1000) / 1000;
  const enrob = Math.min(.05, Math.max(.02, I.h - d - o0 / 2 - cadre)), libre = I.b - 2 * (enrob + cadre), choix = [];      // enrobage déduit du relevé
  if (possible) for (const o of BARRES) {
    const D = o / 1000, lit = Math.floor((libre + Math.max(D, JEU)) / (D + Math.max(D, JEU)) + 1e-9); if (lit < 2) continue;
    for (let n = 2; n <= 2 * lit; n++) {
      const haut = Math.max(0, n - lit), dn = d + o0 / 2 - D / 2 - haut / n * (D + Math.max(D, JEU)), A = n * airem(o), R = MR(A, dn);
      if (A >= min && R.MRd >= r.MEd) { if (R.xd <= lim) choix.push({ n, o, A, d: dn, lits: haut ? 2 : 1, MRd: R.MRd }); break; }
    }
  }
  choix.sort((a, b) => a.A - b.A);
  const cot = r.T.cot, bielles = r.VEd <= r.T.VRdmax, calcul = r.VEd > r.VRc ? r.VEd / (.9 * d * r.fyd * 1000 * cot) : 0, wmin = 0.08 * Math.sqrt(I.fck) / I.fyk * I.b, aw = Math.max(calcul, wmin), smax = .75 * d;
  const cadres = bielles ? CADRES.map(o => { const a = (I.br || 2) * airem(o), s = Math.floor(Math.min(a / aw, smax) * 100 + 1e-9) / 100; return { o, s, a: a / s }; }).filter(c => c.s >= .07) : [];
  return { possible, As, min, requis: possible ? Math.max(As, min) : null, choix: choix.slice(0, 5), calcul, wmin, aw, smax, bielles, cadres };
}
