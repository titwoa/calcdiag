// moteur-semelle.js — semelle isolée existante, centrée sous un poteau : sol, bielles ou béton non armé, poinçonnement (6.4.4).
import { qualifier, FCK_MIN, lisses, GC, GS, GG, GQ, kEc2, vminEc2, cherche } from "./moteur.js";
import { portance, tassement, betonSeul, GAM } from "./moteur-sol.js";

// I : A, B (semelle), a, b (poteau), h, dA, dB, ht (terre au-dessus) en m ; AsA, AsB en m²/m ; NG, NQ en kN en pied de poteau
// sol en kPa (étude), ou terrain (voir moteur-sol.js) ; nue : semelle sans aciers ; N0 : charge déjà portée sans désordre
export function verifier(I, k = 1) {
  const fcd = I.fck / GC, fyd = I.fyk / GS, NQ = I.NQ * k, S = I.A * I.B, NEd = GG * I.NG + GQ * NQ, Nser = I.NG + NQ;
  const pp = 25 * S * I.h, terre = I.gt * (S - I.a * I.b) * I.ht, p = (Nser + pp + terre) / S, pd = NEd / S, pu = (NEd + GG * (pp + terre)) / S;
  const F = (A, a, d) => NEd * (A - a) / (8 * d), sens = (A, a, d, B, As) => ({ T: F(A, a, d), R: As * B * fyd * 1000, req: F(A, a, d) / (fyd * 1000 * B), deb: (A - a) / 2, dmin: (A - a) / 4, d });
  const X = sens(I.A, I.a, I.dA, I.B, I.AsA), Y = sens(I.B, I.b, I.dB, I.A, I.AsB), rigide = I.dA >= X.dmin && I.dB >= Y.dmin;
  const ter = { D: I.h + I.ht, ...(I.terrain || { methode: "etude", qadm: I.sol }) }, petit = Math.min(I.A, I.B), grand = Math.max(I.A, I.B), G = portance(ter, petit, grand, p, pu);
  // Poinçonnement : contours à la distance x du poteau, x ≤ 2 d et dans la semelle ; la pression sous le contour vient en déduction
  const d = (I.dA + I.dB) / 2, rho = Math.min(0.02, Math.sqrt(I.AsA / I.dA * I.AsB / I.dB)), kk = kEc2(d), v0 = Math.max(0.18 / GC * kk * Math.cbrt(100 * rho * I.fck), vminEc2(kk, I.fck));
  let P = { taux: 0, x: 0, u: 0, vEd: 0, vRd: v0 }; const xm = Math.min(2 * d, X.deb, Y.deb);
  if (!I.nue) for (let i = 1; i <= 100; i++) {
    const x = xm * i / 100, u = 2 * (I.a + I.b) + 2 * Math.PI * x, aire = I.a * I.b + 2 * x * (I.a + I.b) + Math.PI * x * x, vEd = Math.max(0, NEd - pd * aire) / (u * d) / 1000, vRd = v0 * 2 * d / x;
    if (vEd / vRd > P.taux) P = { taux: vEd / vRd, x, u, aire, vEd, vRd };
  }
  const C = betonSeul(Math.max(X.deb, Y.deb), I.h, pd, I.fck);
  const V = [...G.V, ...(I.nue ? [{ id: "C", ...C }] : [{ id: "X", taux: X.T / X.R, a: X.T, b: X.R, u: "kN", r: 1 }, { id: "Y", taux: Y.T / Y.R, a: Y.T, b: Y.R, u: "kN", r: 1 }, { id: "P", taux: P.taux, a: P.vEd, b: P.vRd, u: "MPa", r: 1 }])];
  qualifier(V, [[I.fck < FCK_MIN, ["C", "X", "Y", "P"], "hors", "beton"], [lisses(I), ["X", "Y"], "nonv", I.barre]]);
  return { V, fcd, fyd, S, NEd, Nser, pp, terre, p, pd, pu, X, Y, rigide, d, rho, k: kk, v0, P, G, C, ter, ...enfoncement(I, ter, petit, grand / petit, (I.NG + (I.psi2 ?? 1) * NQ + pp + terre) / S, (I.N0 || 0) > 0 ? (I.N0 + pp + terre) / S : 0) };
}
// Tassement sous la charge de longue durée, et ce qui s'ajoute à la charge déjà portée
export function enfoncement(I, ter, B, rapport, p, p0) {
  if (!I.EM) return {}; const q0 = GAM * ter.D, f = x => { const s = tassement(x - q0, B, rapport, I.EM, I.al); return s.c + s.d; };
  return { w: f(p), w0: p0 ? f(p0) : null, pqp: p };
}
export const admissible = I => cherche(k => verifier({ ...I, NQ: 1 }, k).V);
// Section minimale par non-fragilité (9.2.1.1, par analogie), m²/m ; nappes du commerce qui donnent au moins req (m²/m), de la plus juste à la plus forte ; barres d'une nappe étalée sur la largeur w (m)
export const mini = (I, d) => Math.max(0.26 * 0.3 * I.fck ** (2 / 3) / I.fyk, 0.0013) * d;
export const NAPPES = [8, 10, 12, 14, 16, 20, 25], PAS = [.25, .2, .175, .15, .125, .1], BORD = .04;
export const nombre = (w, s) => Math.max(2, Math.ceil((w - 2 * BORD) / s - 1e-9) + 1);
export const nappes = (req, h, w) => NAPPES.flatMap(o => { const a1 = Math.PI * o * o / 4 * 1e-6, s = PAS.find(p => p <= 2 * h + 1e-9 && a1 / p >= req - 1e-12); return s ? [{ o, s, A: a1 / s, n: w ? nombre(w, s) : null }] : []; }).sort((a, b) => a.A - b.A).slice(0, 4);
// Aciers nécessaires sous la charge étudiée, dans chaque sens. null sans aciers ; mince : la méthode des bielles ne vaut plus. P : poinçonnement avec les deux nappes les plus justes
export function armatures(I, r) {
  if (I.nue) return null; if (!r.rigide) return { mince: true };
  const sens = (S, d, w) => { const min = mini(I, d), requis = Math.max(S.req, min); return { calcul: S.req, min, requis, choix: nappes(requis, I.h, w) }; }, A = sens(r.X, I.dA, I.B), B = sens(r.Y, I.dB, I.A), a = A.choix[0], b = B.choix[0];
  return { A, B, P: a && b ? verifier({ ...I, AsA: a.A, AsB: b.A }).P.taux : null };
}
// Dimensions en plan que le sol demande sous la charge étudiée, à proportions gardées (côtés A et B multipliés par k) ; l'épaisseur suit la règle d ≥ (A − a) / 4 et son poids est repris dans le calcul. Côtés et épaisseur arrondis aux 5 cm supérieurs.
const haut5 = v => Math.ceil(v * 20 - 1e-6) / 20;
export function dimensions(I) {
  const sol = J => Math.max(...verifier(J).V.filter(v => v.id === "S" || v.id === "U").map(v => v.taux)), avec = (A, B, h) => ({ ...I, A, B, h, dA: I.dA + h - I.h, dB: I.dB + h - I.h }), c = I.h - Math.min(I.dA, I.dB), dmin = (A, B) => Math.max((A - I.a) / 4, (B - I.b) / 4);
  let h = I.h, r = null;
  for (let tour = 0; tour < 12; tour++) {
    const k0 = Math.max(I.a / I.A, I.b / I.B), t = k => sol(avec(I.A * k, I.B * k, h)); let a = k0, b = 12;
    if (t(b) > 1) return null; if (t(a) <= 1) b = a; else for (let i = 0; i < 50; i++) { const m = (a + b) / 2; t(m) > 1 ? a = m : b = m; }
    let A = haut5(I.A * b), B = haut5(I.B * b); for (let i = 0; i < 40 && sol(avec(A, B, h)) > 1; i++) { A += .05; B += .05; }
    r = { A0: I.A * b, B0: I.B * b, S0: I.A * I.B * b * b, A, B, dmin: dmin(A, B), h }; if (I.nue) return { ...r, h: null, dmin: null };
    const besoin = haut5(r.dmin + c); if (besoin <= h + 1e-9) return { ...r, h: Math.max(besoin, Math.min(h, besoin)) }; h = besoin;
  }
  return r;
}
