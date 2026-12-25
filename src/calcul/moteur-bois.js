// moteur-bois.js — poutre ou solive en bois sur deux appuis simples, seule ou renforcée par des pièces moisées (U en acier UPE ou UPN, lamibois Kerto-S), avec éclisse des U trop lourds.
// Sources : EN 1995-1-1:2004+A1:2008 (tableaux 2.3, 3.1, 3.2 et 7.2 ; 2.2.3, 2.3.2.2, 3.2, 3.4, 6.1.5 à 6.1.7, 8.1.4, 8.2, 8.5.1) ; EN 1993-1-1:2005 (6.2) ; EN 1993-1-8:2005 (tableaux 3.1, 3.3, 3.4 et 3.7 ; 3.9) ; profils-u.json ; déclaration de performances Kerto LVL S-beam du 10 juillet 2023.
// Unités : kN, m ; contraintes en MPa ; masses volumiques en kg/m³. γM bois et assemblages bois 1,3 ; lamibois 1,2 ; γM0 = 1,0 ; γM2 = 1,25.
import { GG, GQ, maxi, cherche, deformee, N } from "./moteur.js";
import { E as EA, limite } from "./moteur-acier.js";
export const CLASSES = { C18: { fm: 18, fv: 3.4, fc: 2.2, E: 9000, rk: 320, rm: 380 }, C24: { fm: 24, fv: 4, fc: 2.5, E: 11000, rk: 350, rm: 420 }, D24: { fm: 24, fv: 4, fc: 7.8, E: 10000, rk: 485, rm: 580, dur: true } };      // NF EN 338, d'après le guide du Codifab
export const KERTO = { fm: 44, s: .12, fv: 4.2, E: 13800, rk: 480, rm: 510 };
export const KMOD = { permanent: [.6, .6, .5], long: [.7, .7, .55], moyen: [.8, .8, .65], court: [.9, .9, .7] }, KDEF = [.6, .8, 2];
export const FU = { S235: 360, S275: 430, S355: 490 }, AS = { 12: 84.3, 14: 115, 16: 157, 20: 245 }, GM = 1.3, GL = 1.2, G2 = 1.25, KCR = .67;
const PES = 9.81 / 1000, haut5 = v => Math.ceil(v / 5 - 1e-9) * 5, trou = d => d + (d >= 16 ? 2 : 1);

// Un U du catalogue, en m et kN
export const enU = p => ({ ...p, genre: "U", h: p.h / 1000, b: p.b / 1000, tw: p.tw / 1000, tf: p.tf / 1000, r: p.r / 1000, d: p.d / 1000, I: p.Iy * 1e-8, W: p.Wel * 1e-6, Av: p.Avz * 1e-4, m: p.G });
export const enK = (t, h) => ({ genre: "K", nom: `Kerto-S ${Math.round(t * 1000)} × ${Math.round(h * 1000)}`, h, t, I: t * h ** 3 / 12, W: t * h * h / 6, Av: t * h * 2 / 3, m: KERTO.rm * t * h });

// Boulon entre le bois et la pièce moisée, effort perpendiculaire au fil : résistance caractéristique par plan de cisaillement (kN), sans effet de corde
export function boulonBois(d, b, bois, S, n, fub = 800) {
  const fh = (rk, k) => .082 * (1 - .01 * d) * rk / k, My = .3 * fub * d ** 2.6, f2 = fh(bois.rk, (bois.dur ? .9 : 1.35) + .015 * d), t2 = b * 1000;
  if (S.genre === "U") {                                                // acier-bois : (8.9) à (8.13), interpolé entre tôle mince (≤ 0,5 d) et épaisse (≥ d)
    const mince = n === 2 ? Math.min(.5 * f2 * t2 * d, 1.15 * Math.sqrt(2 * My * f2 * d)) : Math.min(.4 * f2 * t2 * d, 1.15 * Math.sqrt(2 * My * f2 * d));
    const epais = n === 2 ? Math.min(.5 * f2 * t2 * d, 2.3 * Math.sqrt(My * f2 * d)) : Math.min(f2 * t2 * d, f2 * t2 * d * (Math.sqrt(2 + 4 * My / (f2 * d * t2 * t2)) - 1), 2.3 * Math.sqrt(My * f2 * d));
    const a = Math.min(1, Math.max(0, (S.tw * 1000 / d - .5) / .5)); return (mince + a * (epais - mince)) / 1000;
  }
  const t1 = S.t * 1000, f1 = fh(KERTO.rk, 1.3 + .015 * d), B = f2 / f1, A = f1 * t1 * d, q = t2 / t1;      // bois-bois : (8.6) et (8.7)
  const m1 = 1.05 * A / (2 + B) * (Math.sqrt(2 * B * (1 + B) + 4 * B * (2 + B) * My / (f1 * d * t1 * t1)) - B), m3 = 1.15 * Math.sqrt(2 * B / (1 + B)) * Math.sqrt(2 * My * f1 * d);
  if (n === 2) return Math.min(A, .5 * f2 * t2 * d, m1, m3) / 1000;
  const c = A / (1 + B) * (Math.sqrt(B + 2 * B * B * (1 + q + q * q) + B ** 3 * q * q) - B * (1 + q)), m2 = 1.05 * f1 * t2 * d / (1 + 2 * B) * (Math.sqrt(2 * B * B * (1 + B) + 4 * B * (1 + 2 * B) * My / (f1 * d * t2 * t2)) - B);
  return Math.min(A, f2 * t2 * d, c, m1, m2, m3) / 1000;
}

// Éclisse d'un U : forme "semelles" (un plat sur chaque aile et un sur l'âme) ou "ame" (un seul plat sur l'âme). X : { forme, nb, d, tp, p1, serrage, mu } en mm ; efforts en kN et kN·m
export function eclisse(S, fy, fu, X, M, V, Ms, Vs) {
  const d = X.d, d0 = trou(d), e1 = haut5(2 * d0), jeu = 5, mm = k => S[k] * 1000, h = mm("h"), b = mm("b"), tw = mm("tw"), tf = mm("tf"), r = mm("r"), hp = Math.floor(mm("d") / 5) * 5, e2 = haut5(1.2 * d0), p2 = hp - 2 * e2;
  const Fv = .6 * 800 * AS[d] / G2 / 1000, Fs = X.serrage === "precontraint" ? X.mu * .7 * 800 * AS[d] / 1.1 / 1000 : Infinity;
  const pince = (e, p, eb, pb, t) => Math.min(1, 800 / fu, e / (3 * d0), p ? p / (3 * d0) - .25 : 9) * Math.max(0, Math.min(2.5, 2.8 * eb / d0 - 1.7, pb ? 1.4 * pb / d0 - 1.7 : 9)) * fu * d * t / G2 / 1000;      // pression diamétrale, tableau 3.4
  const o = { d0, e1, e2, p1: X.p1, p2, hp, Fv, Fs, forme: X.forme }, t2 = Math.min(tw, X.tp), I0 = S.I * 1e12, aile = 2 * d0 * tf * ((h - tf) / 2) ** 2, ame = 2 * d0 * tw * (p2 / 2) ** 2;
  if (X.forme === "semelles") {
    const nf = { 4: 1, 6: 2, 8: 3 }[X.nb], plat = b - tw - r, ef = Math.max(1.2 * d0, plat - d), N1 = M / (h / 1000), Ns = Ms / (h / 1000), t = Math.min(tf, X.tp), Fb = pince(e1, nf > 1 ? X.p1 : 0, ef, 0, t);
    const a = e1 + jeu / 2, Fz = V / 2, Fx = V * a / p2, Fa = Math.hypot(Fz, Fx), Fba = Math.min(pince(e2, 0, e1, 0, t2), pince(e1, 0, e2, p2, t2)), NRd = Math.min(b * X.tp * fy, .9 * (b - d0) * X.tp * fu / G2) / 1000;
    Object.assign(o, { nf, nw: 2, N: N1, F: N1 / nf, FRd: Math.min(Fv, Fb), Fb, Fa, FaRd: Math.min(Fv, Fba), NRd, S: N1 / NRd, Sa: N1, Sb: NRd, su: "kN", need: 1.2 * d0 + d, avail: plat, glisse: Math.max(Ns / nf, Math.hypot(Vs / 2, Vs * a / p2)), long: 2 * (e1 + (nf - 1) * X.p1 + e1) + jeu, lame: 4 * e1 + jeu });
    if (2.4 * d0 > p2) Object.assign(o, { need: 2.4 * d0, avail: Math.max(1, p2) });
    o.Wn = (I0 - aile - ame) / (h / 2) * 1e-9; o.theta = 4 * (d0 - d) / h;
  } else {
    const nc = X.nb / 2, a = e1 + jeu / 2 + (nc - 1) * X.p1 / 2, Mg = (M * 1000 + V * a), xs = Array.from({ length: nc }, (_, i) => (i - (nc - 1) / 2) * X.p1), J = 2 * xs.reduce((s, x) => s + x * x, 0) + X.nb * (p2 / 2) ** 2, xm = maxi(xs), rm = Math.hypot(xm, p2 / 2);
    const effort = (Mo, Vo) => [Mo * (p2 / 2) / J, Vo / X.nb + Mo * xm / J], [Fx, Fz] = effort(Mg, V), [sx, sz] = effort(Ms * 1000 + Vs * a, Vs), Fbx = pince(e1, X.p1, e2, p2, t2), Fbz = pince(e2, p2, e1, X.p1, t2), k = Math.max(Math.hypot(Fx, Fz) / Fv, Fx / Fbx, Fz / Fbz), F = Math.hypot(Fx, Fz);
    const Wp = X.tp * (hp ** 3 / 12 - 2 * d0 * (p2 / 2) ** 2) / (hp / 2) * 1e-9, MRd = Wp * fy * 1000;
    Object.assign(o, { nc, a, Mg: Mg / 1000, J, rm, Fx, Fz, Fbx, Fbz, F, FRd: F / k || Fv, Wp, MRd, Sa: M, Sb: MRd, su: "kN·m", need: 2.4 * d0, avail: Math.max(1, p2), glisse: Math.hypot(sx, sz), long: 2 * (2 * e1 + (nc - 1) * X.p1) + jeu });
    o.Wn = (I0 - ame) / (h / 2) * 1e-9; o.theta = 2 * (d0 - d) / rm;
  }
  o.MnRd = o.Wn * fy * 1000; o.jeu = X.serrage === "jeu"; if (!o.jeu) o.theta = 0; return o;      // theta : rotation permise par le jeu des trous, boulons centrés au montage
}
// Découpe d'un U : morceaux de pmax kg au plus, si possible ; pos : place de l'éclisse, en part de la portée
export function decoupe(R, L, masse) {
  const lr = L + (R.appui === "mur" ? 2 * R.la : 0), P = masse * lr, p = Math.min(R.pos, 1 - R.pos), bout = (lr - L) / 2, long = (1 - p) * L + bout, trois = Math.max(p * L + bout, (1 - 2 * p) * L);
  let n = R.eclisse === "non" ? 1 : P > R.pmax ? (long * masse > R.pmax && p < .5 ? 3 : 2) : R.eclisse === "oui" ? 2 : 1; if (R.S.genre !== "U") n = 1;
  return { n, P, lr, poids: n === 1 ? P : masse * (n === 2 ? long : trois), x: n === 1 ? [] : n === 2 ? [p * L] : [p * L, (1 - p) * L] };
}

const BASE = new Map();                                                 // déformées unitaires (mm, pour EI = 1 kN·m²) : 1 kN/m, et 1 kN à x
function base(L, x) {
  const cle = `${L}|${x}`; if (BASE.has(cle)) return BASE.get(cle); if (BASE.size > 60) BASE.clear();
  const X = Array.from({ length: N + 1 }, (_, i) => L * i / N), Mu = X.map(z => z * (L - z) / 2), Mp = X.map(z => x == null ? 0 : z <= x ? z * (L - x) / L : x * (L - z) / L), w = M => deformee(L, M, { I1: 1, I2: 1 }, Infinity, .001);
  const b = { X, Mu, Mp, wu: w(Mu), wp: x == null ? Mp : w(Mp) }; BASE.set(cle, b); return b;
}
// I : mode ("repartie", "ponctuelle"), L, b, h, pa (bois abîmé, par face), e, la, bois (classe), service (0, 1, 2), duree, g et q (kN/m²), Q, x, psi2, lI, lF, Em (module mesuré, sinon null)
//     R : null ou { S, n, nuance, pose ("soulagee", "charge"), appui ("mur", "poutre"), la, db (mm), sb (m), nbout, eclisse, pos, pmax, X } ; k : multiplicateur de la charge étudiée
export function verifier(I, k = 1, o = {}) {
  const { L, bois: B, R } = I, b = I.b - 2 * I.pa, h = I.h - 2 * I.pa, W = b * h * h / 6, Iw = b * h ** 3 / 12, E = I.Em || B.E, kd = KDEF[I.service], seul = I.mode === "repartie", n = R ? R.n : 0, S = R?.S, D = R ? decoupe(R, L, S.m) : null;
  const pp = B.rm * PES * I.b * I.h, g = I.g * I.e + pp, gr = R ? n * S.m * PES : 0, q = I.q * I.e * (seul ? k : 1), Q = seul ? 0 : I.Q * k, x = seul ? null : Math.min(L, Math.max(0, I.x));
  const Ew = E * 1000 * Iw, Er = R ? (S.genre === "U" ? EA : KERTO.E) * 1000 * S.I * n : 0, Ewf = Ew / (1 + kd), Erf = S?.genre === "K" ? Er / (1 + kd) : Er, ri = Er / (Ew + Er), rf = Erf / (Ewf + Erf);      // part du renfort : au début, puis après fluage du bois (2.3.2.2)
  const seulg = R?.pose === "charge", U = base(L, x), pas = R || !seul ? 4 : 720;
  // Part commune au bois et au renfort, et part portée par le bois seul (poutre renforcée sans être soulagée)
  const cas = (a, c) => ({ du: seulg ? a * g : 0, u: a * ((seulg ? 0 : g) + gr) + c * q, P: c * Q }), A = cas(GG, 0), C = cas(GG, GQ), Sv = cas(1, 1);
  const Mde = (u, P) => { let m = 0; for (let i = 0; i <= N; i += pas) { const v = u * U.Mu[i] + P * U.Mp[i]; if (v > m) m = v; } if (seul) return u * L * L / 8; return Math.max(m, u * x * (L - x) / 2 + P * x * (L - x) / L); }, Vde = (u, P) => u * L / 2 + (P ? P * Math.max(x, L - x) / L : 0);
  const M1 = (c, z) => c.u * z * (L - z) / 2 + (c.P ? c.P * (z <= x ? z * (L - x) : x * (L - z)) / L : 0), V1 = (c, z) => Math.abs(c.u * (L / 2 - z)) + (c.P ? c.P * (z <= x ? L - x : x) / L : 0);
  const km = KMOD[I.duree][I.service], kp = KMOD.permanent[I.service], kh = h < .15 ? Math.min((.15 / h) ** .2, 1.3) : 1, V = [], lim = f => f / GM;
  const bM = [[A, kp], [C, km]].map(([c, m]) => { const a = Mde(c.du + (1 - ri) * c.u, (1 - ri) * c.P) / W / 1000, r = lim(m * kh * B.fm); return { a, b: r, taux: a / r, k: m }; }).reduce((a, c) => c.taux > a.taux ? c : a);
  const part = R?.appui === "mur" ? 1 - ri : 1, bV = [[A, kp], [C, km]].map(([c, m]) => { const v = Vde(c.du + part * c.u, part * c.P), a = 1.5 * v / (KCR * b * h) / 1000, r = lim(m * B.fv); return { v, a, b: r, taux: a / r }; }).reduce((a, c) => c.taux > a.taux ? c : a);
  const lef = I.la + Math.min(.03, I.la), bR = [[A, kp], [C, km]].map(([c, m]) => { const v = Vde(c.du + part * c.u, part * c.P), a = v / (b * lef) / 1000, r = lim(m * B.fc); return { v, a, b: r, taux: a / r }; }).reduce((a, c) => c.taux > a.taux ? c : a);
  V.push({ id: "bM", ou: "bois", ...bM, u: "MPa", r: 1 }, { id: "bV", ou: "bois", ...bV, u: "MPa", r: 1 }, { id: "bR", ou: "bois", ...bR, u: "MPa", r: 1 });
  const r = { b, h, W, Iw, E, kd, kh, km, kp, pp, g, gr, q, Q, x, Ew, Er, Ewf, Erf, ri, rf, C, A, bM, bV, bR, lef, n, S, D, V, MEd: Mde(C.du + C.u, C.P), Mw: Mde(C.du + (1 - ri) * C.u, (1 - ri) * C.P), VEd: Vde(C.du + C.u, C.P), Vw: bV.v, MwRd: lim(km * kh * B.fm) * W * 1000, VwRd: lim(km * B.fv) * KCR * b * h / 1.5 * 1000 };
  let wj = 0;
  if (R) {
    const Mr = Mde(rf * C.u, rf * C.P) / n, Vr = Vde(rf * C.u, rf * C.P) / n, acier = S.genre === "U", fy = acier ? limite(R.nuance, S.tf) : 0, kk = acier ? 1 : Math.min(1.2, (.3 / S.h) ** KERTO.s);
    const MrRd = acier ? S.W * fy * 1000 : S.W * km * kk * KERTO.fm / GL * 1000, VrRd = acier ? S.Av * fy * 1000 / Math.sqrt(3) : S.Av * km * KERTO.fv / GL * 1000;
    V.push({ id: "rM", ou: "renfort", taux: Mr / MrRd, a: Mr, b: MrRd, u: "kN·m", r: 1 }, { id: "rV", ou: "renfort", taux: Vr / VrRd, a: Vr, b: VrRd, u: "kN", r: 1 });
    const FRk = boulonBois(R.db, b, B, S, n), FRd = km * FRk / GM, pr = rf * C.u / n, FB = pr * R.sb + rf * C.P / n / 2, Fe = Vr / R.nbout, he = .5, F90 = km * 14 * b * 1000 * Math.sqrt(he * h * 1000 / (1 - he)) / GM / 1000, F9 = n * (R.appui === "mur" ? FB : Math.max(FB, Vr));
    V.push({ id: "lB", ou: "liaison", taux: FB / FRd, a: FB, b: FRd, u: "kN", r: 1 }); if (R.appui !== "mur") V.push({ id: "lE", ou: "liaison", taux: Fe / FRd, a: Fe, b: FRd, u: "kN", r: 1 });
    V.push({ id: "lF", ou: "liaison", taux: F9 / F90, a: F9, b: F90, u: "kN", r: 1 }); Object.assign(r, { Mr, Vr, MrRd, VrRd, fy, kk, FRk, FRd, pr, FB, Fe, F90, F9 });
    if (D.x.length) {
      // Les éclisses de deux U sont placées en miroir : chacun est vérifié aux deux places
      const zs = [...new Set([...D.x, ...(n > 1 ? D.x.map(z => L - z) : [])])], f = rf / n, fu = FU[R.nuance]; let P = null;
      for (const z of zs) { const p = eclisse(S, fy, fu, R.X, 0, 0, 0, 0).long / 2000, M = Math.max(...[...Array.from({ length: 21 }, (_, i) => z + p * (i / 10 - 1)), x != null && Math.abs(x - z) < p ? x : z].map(y => M1(C, Math.min(L, Math.max(0, y))))) * f, T = Math.max(V1(C, Math.max(0, z - p)), V1(C, Math.min(L, z + p))) * f, J = eclisse(S, fy, fu, R.X, M, T, M1(Sv, z) * f, V1(Sv, z) * f); Object.assign(J, { z, M, V: T, taux: Math.max(J.F / J.FRd, J.Sa / J.Sb, M / J.MnRd, J.Fa ? J.Fa / J.FaRd : 0, J.need / J.avail, J.glisse / J.Fs) }); if (!P || J.taux > P.taux) P = J; }
      const v = (id, a, c, u) => V.push({ id, ou: "eclisse", taux: a / c, a, b: c, u, r: 1 }); v("xB", P.F, P.FRd, "kN"); if (P.Fa !== undefined) v("xW", P.Fa, P.FaRd, "kN"); v(P.forme === "ame" ? "xP" : "xQ", P.Sa, P.Sb, P.su); v("xN", P.M, P.MnRd, "kN·m"); if (P.Fs < Infinity) v("xS", P.glisse, P.Fs, "kN"); v("xG", P.need, P.avail, "mm");
      r.X = P; if (P.jeu) wj = D.x.reduce((s, z) => s + P.theta * z * (L - z) / L, 0) * 1000;
    }
  }
  r.wj = wj;
  if (!o.sansFleche) {
    const l = (u, P, EI) => i => (u * U.wu[i] + P * U.wp[i]) / EI, pose = seulg ? g : 0, com = (seulg ? 0 : g) + gr, s2 = I.psi2, EIi = Ew + Er, EIf = Ewf + Erf, qs = Q;
    const f1 = l(pose, 0, Ew), f2 = l(com + q, qs, EIi), f3 = l(pose, 0, Ewf), f4 = l(com + s2 * q, s2 * qs, EIf), f5 = l((1 - s2) * q, (1 - s2) * qs, EIi), wi = [], wf = []; for (let i = 0; i <= N; i++) { wi.push(f1(i) + f2(i)); wf.push(f3(i) + f4(i) + f5(i)); }
    Object.assign(r, { wi, wf, inst: maxi(wi) + wj, fin: maxi(wf) + wj, limI: L * 1000 / I.lI, limF: L * 1000 / I.lF }); V.push({ id: "wI", ou: "fleches", taux: r.inst / r.limI, a: r.inst, b: r.limI, u: "mm", r: 0 }, { id: "wF", ou: "fleches", taux: r.fin / r.limF, a: r.fin, b: r.limF, u: "mm", r: 0 });
  }
  return r;
}
// Courbes de la part du bois et de celle d'un renfort (ELU), pour les graphiques
export function courbes(I, r) {
  const U = base(I.L, r.x), V = c => U.X.map(z => c.u * (I.L / 2 - z) + (c.P ? c.P * (z < r.x ? I.L - r.x : -r.x) / I.L : 0)), M = c => U.Mu.map((m, i) => c.u * m + c.P * U.Mp[i]), c = r.C, w = { u: c.du + (1 - r.ri) * c.u, P: (1 - r.ri) * c.P }, s = { u: r.rf * c.u / (r.n || 1), P: r.rf * c.P / (r.n || 1) }, p = I.R?.appui === "poutre" ? { u: c.du + c.u, P: c.P } : w;
  return { Mw: M(w), Vw: V(p), Mr: M(s), Vr: V(s) };
}
// Flèche mesurée comparée au calcul, bois seul, sous la charge présente le jour de la mesure (kN/m²) : début, puis longue durée ; module que donnerait la mesure
export function mesure(I, fm, qm) {
  const J = { ...I, R: null, Em: null }, r = verifier(J, 0, { sansFleche: 1 }), u = r.g + qm * I.e, debut = 5 * u * I.L ** 4 / 384 / r.Ew * 1000, long = debut * (1 + r.kd);
  return { debut, long, u, etat: !fm ? "vide" : fm < .8 * debut ? "raide" : fm <= 1.1 * long ? "normal" : "anormal", E: fm ? I.bois.E * long / fm : null };
}
export function admissible(I) { const J = { ...I, [I.mode === "repartie" ? "q" : "Q"]: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans }).V, 18); return { resistance: max(true), tout: max(false) }; }
const pireDe = r => maxi(r.V.map(v => v.taux));
// Renforts qui conviennent : le plus léger de chaque série, pour une pièce puis deux ; nombre de boulons d'éclisse choisi parmi 4, 6 et 8. R0 : réglages communs du renfort
export function proposer(I, R0, liste, epaisseurs, hk) {
  const L = [], essai = (S, n) => { for (const nb of [4, 6, 8]) { const R = { ...R0, S, n, X: { ...R0.X, nb } }, r = verifier({ ...I, R }), taux = pireDe(r); if (taux <= 1) return { S, n, nb: r.D.x.length ? nb : 0, pieces: r.D.n * n, poids: r.D.poids, m: S.m * n, taux }; if (!r.D.x.length) break; } return null; };
  for (const serie of ["UPE", "UPN"]) for (const n of [1, 2]) L.push({ serie, n, ...liste.filter(p => p.nom.startsWith(serie) && p.h / 1000 <= I.h).sort((a, b) => a.G - b.G).reduce((t, p) => t || essai(enU(p), n), null) });
  for (const n of [1, 2]) L.push({ serie: "Kerto-S", n, ...epaisseurs.reduce((t, e) => t || essai(enK(e / 1000, Math.min(hk, I.h)), n), null) }); return L;
}
// Même U, éclisse à d'autres places et avec d'autres nombres de boulons : taux de l'éclisse seule
export const placer = (I, places, nombres) => places.map(p => { const f = nb => verifier({ ...I, R: { ...I.R, eclisse: "oui", pmax: 1e9, pos: p, X: { ...I.R.X, nb } } }, 1, { sansFleche: 1 }), r0 = f(6); return { p, part: r0.X.M / r0.Mr, l: nombres.map(nb => maxi(f(nb).V.filter(v => v.ou === "eclisse").map(v => v.taux))) }; });
