// moteur-acier.js — profilé en I ou en H sur deux appuis simples (Eurocode 3) : flexion, tranchant, déversement, âme sous charge locale, flèches.
// Sources : EN 1993-1-1:2005 (tableaux 3.1, 5.2, 6.3 et 6.4 ; 6.2.5, 6.2.6, 6.2.8, 6.3.2.2) ; EN 1993-1-5:2006 (6 et 7.2) ; propriétés : catalogue ArcelorMittal V2026-3, p. 176 et 177.
// Unités : kN, m ; contraintes en MPa. γM0 = γM1 = 1,0. Poids volumique PV : 7 850 kg/m³, comme les masses du catalogue.
import { GG, GQ, appuis, diagM, diagV, momentEn, maxi, deformee, cherche } from "./moteur.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";
export const E = 210000, G = 81000, PV = 7.85 * 9.81, NUANCES = { S235: [235, 215], S275: [275, 255], S355: [355, 335] };        // fy pour t ≤ 40 mm, puis 40 < t ≤ 80 mm
export const limite = (nuance, tf, fy) => NUANCES[nuance] ? NUANCES[nuance][tf > .04 ? 1 : 0] : fy;

// Propriétés d'un profilé laminé d'après ses cotes (m) ; pe : épaisseur perdue par la rouille, sur chaque face
export function proprietes(P, pe = 0) {
  const h = P.h - 2 * pe, b = P.b - 2 * pe, tw = P.tw - 2 * pe, tf = P.tf - 2 * pe, r = P.r, hi = h - 2 * tf;
  const A = 2 * b * tf + hi * tw + (4 - Math.PI) * r * r;
  const Iy = (b * h ** 3 - (b - tw) * hi ** 3) / 12 + .03 * r ** 4 + .2146 * r * r * (hi - .4468 * r) ** 2, Iz = (2 * tf * b ** 3 + hi * tw ** 3) / 12 + .03 * r ** 4 + .2146 * r * r * (tw + .4468 * r) ** 2;
  const Wpl = tw * h * h / 4 + (b - tw) * (h - tf) * tf + (4 - Math.PI) / 2 * r * r * hi + (3 * Math.PI - 10) / 3 * r ** 3;
  const D = ((r + tw / 2) ** 2 + (r + tf) ** 2 - r * r) / (2 * r + tf), al = -.042 + .2204 * tw / tf + .1355 * r / tf - .0865 * r * tw / tf ** 2 - .0725 * (tw / tf) ** 2;
  const It = 2 / 3 * (b - .63 * tf) * tf ** 3 + hi * tw ** 3 / 3 + 2 * al * D ** 4, Iw = tf * b ** 3 / 24 * (h - tf) ** 2, hw = hi;
  return { h, b, tw, tf, r, A, Iy, Iz, Wel: Iy / (h / 2), Wpl, It, Iw, hw, Av: Math.max(A - 2 * b * tf + (tw + 2 * r) * tf, hw * tw), g: A * PV };
}
// Moment maximal : points de la grille et droit de chaque charge concentrée (sinon une grille large manque la pointe)
export const pointe = (L, cas, M) => { const [A] = appuis(L, cas); return Math.max(maxi(M), ...cas.P.map(p => momentEn(p[1], A, cas))); };
export function classer(S, fy) {                                        // tableau 5.2 : semelle comprimée, âme fléchie
  const e = Math.sqrt(235 / fy), cs = ((S.b - S.tw) / 2 - S.r) / S.tf, ca = (S.hw - 2 * S.r) / S.tw, rang = (x, l) => { const i = l.findIndex(v => x <= v * e); return i < 0 ? 4 : i + 1; };
  const s = rang(cs, [9, 10, 14]), a = rang(ca, [72, 83, 124]); return { e, cs, ca, semelle: s, ame: a, classe: Math.max(s, a) };
}
// Multiplicateur critique de déversement d'une barre à appuis à fourche, chargée à la hauteur zg au-dessus du centre : méthode de l'énergie, torsion en somme de sinus.
// M : moments (kN·m) à pas égal ; P : [[kN, x]] ; u : kN/m
const SIN = new Map(), TERMES = 7;
const sinus = n => { if (!SIN.has(n)) SIN.set(n, Array.from({ length: TERMES }, (_, m) => Array.from({ length: n + 1 }, (_, i) => Math.sin((m + 1) * Math.PI * i / n)))); return SIN.get(n); };
export function critique(L, S, M, P, u, zg) {
  const n = M.length - 1, s = sinus(n), dx = L / n, EIz = E * 1000 * S.Iz, EIw = E * 1000 * S.Iw, GIt = G * 1000 * S.It, A = [], B = [], K = [];
  for (let a = 0; a < TERMES; a++) { const w = (a + 1) * Math.PI / L; K.push(L / 2 * (EIw * w ** 4 + GIt * w ** 2)); A.push([]); B.push([]);
    for (let b = 0; b <= a; b++) { let t = 0; for (let i = 1; i < n; i++) t += (i % 2 ? 4 : 2) * M[i] ** 2 * s[a][i] * s[b][i]; A[a].push(t * dx / 3 / EIz); B[a].push(zg * (P.reduce((x, [p, y]) => x + p * Math.sin((a + 1) * Math.PI * y / L) * Math.sin((b + 1) * Math.PI * y / L), 0) + (a === b ? u * L / 2 : 0))); } }
  const stable = l => { const C = []; for (let a = 0; a < TERMES; a++) { C.push([]); for (let b = 0; b <= a; b++) { let v = (a === b ? K[a] : 0) - l * B[a][b] - l * l * A[a][b]; for (let k = 0; k < b; k++) v -= C[a][k] * C[b][k]; if (a === b) { if (v <= 0) return false; C[a].push(Math.sqrt(v)); } else C[a].push(v / C[b][b]); } } return true; };
  let lo = 0, hi = 1; while (stable(hi) && hi < 1e6) { lo = hi; hi *= 2; } for (let i = 0; i < 30; i++) { const m = (lo + hi) / 2; stable(m) ? lo = m : hi = m; } return lo;
}
// Formule NCCI SN003b, k = kw = 1 : tronçon de longueur L entre deux points tenus
export function mcr(L, S, C1, C2, zg) { const EIz = E * 1000 * S.Iz, p = Math.PI ** 2 * EIz / L ** 2, c = C2 * zg; return C1 * p * (Math.sqrt(S.Iw / S.Iz + G * 1000 * S.It / p + c * c) - c); }
export function reduction(lambda, S) { const al = S.h / S.b <= 2 ? .21 : .34, phi = .5 * (1 + al * (lambda - .2) + lambda ** 2); return { al, phi, chi: Math.min(1, 1 / (phi + Math.sqrt(Math.max(0, phi ** 2 - lambda ** 2)))) }; }
// Âme sans raidisseur sous une charge locale (EN 1993-1-5, 6) : ss longueur d'appui rigide ; bout : charge près d'une extrémité (type c), sinon type a, L entre raidisseurs
export function ame(S, fy, ss, L, bout) {
  const s = Math.min(ss, S.hw), kF = bout ? Math.min(6, 2 + 6 * s / S.hw) : 6 + 2 * (S.hw / L) ** 2, f = fy * 1000, Fcr = .9 * kF * E * 1000 * S.tw ** 3 / S.hw, m1 = S.b / S.tw;
  const ly = m2 => { if (!bout) return Math.min(L, s + 2 * S.tf * (1 + Math.sqrt(m1 + m2))); const le = Math.min(s, kF * E * S.tw ** 2 / (2 * fy * S.hw)); return Math.min(le + S.tf * Math.sqrt(m1 / 2 + (le / S.tf) ** 2 + m2), le + S.tf * Math.sqrt(m1 + m2)); };
  let l = ly(0), la = Math.sqrt(l * S.tw * f / Fcr); if (la > .5) { l = ly(.02 * (S.hw / S.tf) ** 2); la = Math.sqrt(l * S.tw * f / Fcr); }
  const chi = Math.min(1, .5 / la); return { kF, ly: l, lambda: la, chi, FRd: chi * l * S.tw * f };
}
// Moment résistant, réduit là où le tranchant dépasse la moitié de sa résistance (6.2.8)
export const flexion = (S, fy, cl, V, Vpl) => { const r = V > Vpl / 2 ? (2 * V / Vpl - 1) ** 2 : 0; return Math.min((cl < 3 ? S.Wpl : S.Wel), S.Wpl - r * (S.hw * S.tw) ** 2 / (4 * S.tw)) * fy * 1000; };

// I : mode, L, P (cotes), pe, fy, tenue ("libre", "points", "continue"), Lc, la, plat, g (hors poids propre), q, Q, x, c, lT, lA ; k : multiplicateur de la charge étudiée
export function verifier(I, k = 1, o = {}) {
  const S = proprietes(I.P, I.pe || 0), fy = I.fy, C = classer(S, fy), L = I.L, n = o.n || 360, seul = I.mode === "repartie", q = seul ? I.q * k : I.q, Q = seul ? 0 : I.Q * k, g = S.g + I.g;
  const pieds = seul ? [] : I.mode === "machine" ? [I.x - I.c / 2, I.x + I.c / 2] : [I.x], cas = (a, b, c) => ({ u: a * g + b * q, P: pieds.map(x => [c * Q, x]), r: [] }), elu = cas(GG, GQ, GQ), els = cas(1, 1, 1);
  const M = diagM(L, elu, n), T = diagV(L, elu, n), R = appuis(L, elu), MEd = pointe(L, elu, M), VEd = maxi(R), Vpl = S.Av * fy * 1000 / Math.sqrt(3), Mc = flexion(S, fy, C.classe, 0, Vpl);
  let tM = 0, MRd = Mc; M.forEach((m, i) => { const r = flexion(S, fy, C.classe, Math.max(Math.abs(T[i]), Math.abs(T[Math.max(0, i - 1)])), Vpl), t = m / r; if (t >= tM) { tM = t; MRd = r; } });
  for (const [p, x] of elu.P) { const m = momentEn(x, R[0], elu), g0 = R[0] - elu.u * x - elu.P.reduce((s, [q2, y]) => s + (y < x ? q2 : 0), 0), r = flexion(S, fy, C.classe, Math.max(Math.abs(g0), Math.abs(g0 - p)), Vpl); if (m / r >= tM) { tM = m / r; MRd = r; } }
  const zg = S.h / 2; let D = { chi: 1, lambda: 0, Mcr: Infinity };
  if (I.tenue !== "continue") { const Mcr = I.tenue === "points" && I.Lc < L ? mcr(I.Lc, S, 1, .454, zg) : critique(L, S, M.filter((_, i) => i % (n / 120) === 0), elu.P, elu.u, zg) * MEd, lambda = Math.sqrt(Mc / Mcr); D = { Mcr, lambda, ...reduction(lambda, S) }; }
  const MbRd = D.chi * Mc, F = GQ * Q, W = F ? ame(S, fy, I.plat, L, false) : null, B = ame(S, fy, I.la, L, true), n1 = MEd / (S.Wpl * fy * 1000);
  const V = [{ id: "M", taux: tM, a: MEd, b: MRd, u: "kN·m", r: 1 }, { id: "V", taux: VEd / Vpl, a: VEd, b: Vpl, u: "kN", r: 1 }, { id: "D", taux: MEd / MbRd, a: MEd, b: MbRd, u: "kN·m", r: 1 }];
  if (W) V.push({ id: "W", taux: F / W.FRd, a: F, b: W.FRd, u: "kN", r: 1 }, { id: "I", taux: (F / W.FRd + .8 * n1) / 1.4, a: F / W.FRd + .8 * n1, b: 1.4, u: "", r: 1 });
  V.push({ id: "R", taux: VEd / B.FRd, a: VEd, b: B.FRd, u: "kN", r: 1 });
  if (I.mode === "repartie" && !o.mobile) {                                // charges mobiles : l'essieu entier sur l'élément, en un point (prudent) ; Qk seule
    const calcul = (Q, q, x) => verifier({ ...I, mode: "pied", Q, q, x, plat: ROUE }, 1, { n: 120, sansFleche: true, mobile: true }).V;
    if (I.chariot) V.push(...resume("h", [L / 2, ROUE / 2].map(x => calcul(I.chariot.phi * I.chariot.axe, q, x)))); if (I.Qk > 0 && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(x => calcul(I.Qk, 0, x))));
  }
  const r = { S, C, fy, g, q, Q, F, pieds, elu, els, M, R, MEd, VEd, Vpl, Mc, MRd, D, MbRd, W, B, n1, V };
  if (!o.sansFleche) {
    const s = { I1: S.Iy, I2: S.Iy }, w = deformee(L, diagM(L, els), s, Infinity, E), w0 = deformee(L, diagM(L, cas(1, 0, 0)), s, Infinity, E), ajout = maxi(w.map((x, i) => x - w0[i])), max = maxi(w);
    Object.assign(r, { w, max, ajout, limT: L * 1000 / I.lT, limA: L * 1000 / I.lA }); V.push({ id: "F", taux: max / r.limT, a: max, b: r.limT, u: "mm", r: 0 }, { id: "A", taux: ajout / r.limA, a: ajout, b: r.limA, u: "mm", r: 0 });
  }
  return r;
}
export function admissible(I) {
  const J = { ...I, [I.mode === "repartie" ? "q" : "Q"]: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, n: 120, sansQk: true }).V, 20);
  return { resistance: max(true), tout: max(false) };
}
// Le profilé le plus léger de chaque série qui passe toutes les vérifications ; liste : [{ nom, h, b, tw, tf, r }] en mm ; nuance : fonction épaisseur (m) -> fy
export const cotes = p => ({ h: p.h / 1000, b: p.b / 1000, tw: p.tw / 1000, tf: p.tf / 1000, r: p.r / 1000 });
export function proposer(I, liste, nuance) {
  const series = {}; for (const p of liste) (series[p.nom.startsWith("IPE") ? "IPE" : `HE ${p.nom.split(" ")[2]}`] ??= []).push(p);
  return Object.entries(series).map(([serie, l]) => { const t = l.map(p => ({ p, m: proprietes(cotes(p)).g / 9.81 * 1000 })).sort((a, b) => a.m - b.m);
    for (const { p, m } of t) { const J = { ...I, P: cotes(p), pe: 0, fy: nuance(p.tf / 1000) }; if (classer(proprietes(J.P), J.fy).classe > 3) continue; const taux = maxi(verifier(J, 1, { n: 120 }).V.map(v => v.taux)); if (taux <= 1) return { serie, p, m, taux }; } return { serie, p: null }; });
}
