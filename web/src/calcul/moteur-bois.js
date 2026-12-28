// moteur-bois.js — poutre ou solive en bois sur deux appuis simples, seule ou renforcée par des pièces moisées (U en acier UPE ou UPN, lamibois Kerto-S), avec éclisse des U trop lourds.
// Sources : EN 1995-1-1:2004+A1:2008 (tableaux 2.3, 3.1, 3.2 et 7.2 ; 2.2.3, 2.3.2.2, 3.2, 3.4, 6.1.5 à 6.1.7, 8.1.4, 8.2, 8.5.1) ; EN 1993-1-1:2005 (6.2) ; EN 1993-1-8:2005 (tableaux 3.1, 3.3, 3.4 et 3.7 ; 3.9) ; profils-u.json ; déclaration de performances Kerto LVL S-beam du 10 juillet 2023.
// Unités : kN, m ; contraintes en MPa ; masses volumiques en kg/m³. γM bois et assemblages bois 1,3 ; lamibois 1,2 ; γM0 = 1,0 ; γM2 = 1,25.
import { GG, GQ, maxi, cherche, deformee, N } from "./moteur.js";
import { resume, CARRE } from "./moteur-usage.js";
import { E as EA, limite } from "./moteur-acier.js";
export const CLASSES = { C18: { fm: 18, fv: 3.4, fc: 2.2, E: 9000, rk: 320, rm: 380 }, C24: { fm: 24, fv: 4, fc: 2.5, E: 11000, rk: 350, rm: 420 }, D24: { fm: 24, fv: 3.7, fc: 4.9, E: 10000, rk: 485, rm: 580, dur: true } };      // C18 et C24 : NF EN 338, d'après le guide du Codifab ; D24 : EN 338:2016, d'après un cours de l'université technique de Poznań
export const KERTO = { fm: 44, s: .12, fv: 4.2, E: 13800, rk: 480, rm: 510 };
export const KMOD = { permanent: [.6, .6, .5], long: [.7, .7, .55], moyen: [.8, .8, .65], court: [.9, .9, .7] }, KDEF = [.6, .8, 2];
// Classes de boulons (EN 1993-1-8, tableaux 3.1 et 3.4) : fub, αv filetage dans le plan de cisaillement, précontrainte permise (3.1.2)
export const BOULONS = { c46: [400, .6], c56: [500, .6], c68: [600, .5], c88: [800, .6, 1], c109: [1000, .5, 1] };
export const FU = { S235: 360, S275: 430, S355: 490 }, AS = { 14: 115, 16: 157, 18: 192, 20: 245 }, GM = 1.3, GL = 1.2, G2 = 1.25, KCR = .67;
const PES = 9.81 / 1000, haut5 = v => Math.ceil(v / 5 - 1e-9) * 5;
export const trou = d => d + (d >= 16 ? 2 : 1);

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

// Éclisse d'un U : un plat sur l'âme et un plat sous l'aile basse, de même longueur, plus un plat sur l'aile haute si plats = "deux". Les plats se partagent l'effort selon leur section nette (élasticité) ; sans plat du haut, l'effort du plat bas revient par les boulons d'âme.
// X : { plats, nf (boulons en ligne par aile et par côté), nw (boulons d'âme par côté, sur deux files), d, cl, ta (âme), tp (ailes), p1, serrage, mu, nuP } en mm ; efforts en kN et kN·m
export function eclisse(S, fy, fu, X, M, V, Ms, Vs) {
  const { d, nf, ta, tp, p1 } = X, [fub, av] = BOULONS[X.cl], nc = X.nw / 2, deux = X.plats === "deux", d0 = trou(d), e1 = haut5(2 * d0), jeu = 5, mm = k => S[k] * 1000, h = mm("h"), b = mm("b"), tw = mm("tw"), tf = mm("tf"), hp = Math.floor(mm("d") / 5 + 1e-9) * 5, e2 = haut5(1.2 * d0), p2 = hp - 2 * e2;
  const plat = b - tw - mm("r"), ef = Math.max(haut5(1.2 * d0), Math.floor((plat - d) / 5 + 1e-9) * 5), fya = limite(X.nuP, ta / 1000), fyp = limite(X.nuP, tp / 1000), fp = Math.min(fya, fyp), fup = FU[X.nuP], lf = (nf - 1) * p1, pm = pasAme(S, ta), pw = nc === nf && p1 <= pm ? p1 : Math.min(Math.floor(lf / (nc - 1) / 5 + 1e-9) * 5, pm), lw = (nc - 1) * pw, a = jeu / 2 + e1 + lw / 2;
  const long1 = L => Math.min(1, Math.max(.75, 1 - (L - 15 * d) / (200 * d))), Fv = av * fub * AS[d] / G2 / 1000, Fs = X.serrage === "precontraint" ? X.mu * .7 * fub * AS[d] / 1.1 / 1000 : Infinity;
  const pince = (e, p, eb, pb, t, f) => Math.min(1, fub / f, e / (3 * d0), p ? p / (3 * d0) - .25 : 9) * Math.max(0, Math.min(2.5, 2.8 * eb / d0 - 1.7, pb ? 1.4 * pb / d0 - 1.7 : 9)) * f * d * t / G2 / 1000, moindre = (e, p, eb, pb, t1, t2) => Math.min(pince(e, p, eb, pb, t1, fu), pince(e, p, eb, pb, t2, fup));      // pression diamétrale, tableau 3.4 : U et plat
  // Section nette des plats, au droit de l'aboutage ; y vers le bas, depuis le milieu du U
  const Aa = ta * (hp - 2 * d0), Ia = ta * hp ** 3 / 12 - 2 * ta * d0 * ((p2 / 2) ** 2 + d0 * d0 / 12), Af = tp * (b - d0), yf = (h + tp) / 2, yc = deux ? 0 : Af * yf / (Aa + Af), I = Ia + Aa * yc * yc + Af * (yf - yc) ** 2 + (deux ? Af * yf * yf : 0) + (deux ? 2 : 1) * Af * tp * tp / 12, ym = Math.max(h / 2 + tp - yc, (deux ? h / 2 + tp : hp / 2) + yc);
  const xs = Array.from({ length: nc }, (_, i) => i * pw - lw / 2), J = 2 * xs.reduce((s, x) => s + x * x, 0) + X.nw * (p2 / 2) ** 2;
  const boulons = (m, v) => { const N = m * 1000 * (yf - yc) * Af / I, Ma = m * 1000 * Ia / I, Mg = Ma + v * a, Fx = (deux ? 0 : N / X.nw) + Mg * (p2 / 2) / J, Fz = v / X.nw + Mg * (lw / 2) / J; return { N, Ma, Mg, Fx, Fz, Fa: Math.hypot(Fx, Fz) }; };
  const o = boulons(M, V), s = boulons(Ms, Vs), Fb = moindre(e1, p1, ef, 0, tf, tp), Fvf = Fv * long1(lf), Fva = Fv * long1(lw), Fbx = moindre(e1, pw, e2, p2, tw, ta), Fbz = moindre(e2, p2, e1, pw, tw, ta), k = Math.max(o.Fa / Fva, o.Fx / Fbx, o.Fz / Fbz);
  const [need, avail] = [[1.2 * d0 + d, plat], [2.4 * d0, Math.max(1, p2)], [2.2 * d0, p1], [2.2 * d0, Math.max(1, pw)]].reduce((m, c) => c[0] / c[1] > m[0] / m[1] ? c : m);
  // U percé : trous déduits, axe neutre déplacé
  const T = [[d0 * tw, p2 / 2], [d0 * tw, -p2 / 2], [d0 * tf, (h - tf) / 2], ...(deux ? [[d0 * tf, (tf - h) / 2]] : [])], At = S.A * 100 - T.reduce((q, t) => q + t[0], 0), yt = -T.reduce((q, t) => q + t[0] * t[1], 0) / At, It = S.I * 1e12 - T.reduce((q, t) => q + t[0] * t[1] ** 2, 0) - At * yt * yt, Wn = It / (h / 2 + Math.abs(yt)) * 1e-9, long = 2 * (2 * e1 + lf) + jeu;
  return { ...o, d0, e1, e2, ef, p1, p2, pw, hp, nf, nc, nw: X.nw, deux, a, J, yc, I, Fv, Fvf, Fva, Fs, Fb, Fbx, Fbz, F: o.N / nf, FRd: Math.min(Fvf, Fb), FaRd: k ? o.Fa / k : Fva, sig: M * 1e6 * ym / I, fp, VaRd: Aa / 1.5 * fya / Math.sqrt(3) / 1000, need, avail, glisse: Math.max(s.N / nf, s.Fa), long, bord: long / 2 - jeu / 2 - e1 - lw, Wn, MnRd: Wn * fy * 1000, masse: 7.85e-6 * long * (ta * hp + tp * b * (deux ? 2 : 1)), jeu: X.serrage === "jeu", theta: X.serrage === "jeu" ? 4 * (d0 - d) / (deux ? h : (h + p2) / 2) : 0 };      // theta : rotation permise par le jeu des trous, boulons centrés au montage
}
// Écartement maximal des boulons d'âme en long (tableau 3.3, pièces comprimées)
const pasAme = (S, ta) => Math.max(5, Math.floor(Math.min(14 * Math.min(S.tw * 1000, ta), 200) / 5 + 1e-9) * 5);
// Boulons à travers le bois (m, depuis l'appui gauche) : écart égal ou inférieur à sb, aucun au droit des éclisses, qu'elles soient sur un côté ou sur l'autre, puisque chaque boulon traverse les deux renforts ; vide : longueur sans boulon à chaque éclisse. bouts : boulons des bouts, si le renfort s'arrête au bord des murs. large : plus grande longueur de poutre portée par un boulon courant
export function implanter(I, R, D, vide) {
  const { L } = I, T = [], bouts = R.appui === "mur" ? [] : Array.from({ length: R.nbout }, (_, i) => .06 + i * 5 * R.db / 1000), a = bouts.length ? bouts.at(-1) + R.sb : R.sb / 2, z = [...new Set(D.x.flatMap(x => R.n > 1 ? [x, L - x] : [x]))].sort((p, q) => p - q);
  for (const x of z) { const t = T.at(-1); if (t && x - vide / 2 < t[1] + .1) t[1] = x + vide / 2; else T.push([x - vide / 2, x + vide / 2]); }
  const bords = [Math.min(a, L / 2), ...T.flat(), Math.max(L - a, L / 2)], P = [];
  for (let i = 0; i < bords.length; i += 2) { const p = bords[i], q = bords[i + 1], l = q - p, bout = i === 0 ? q : p; if (l < .1) { if (bout > .03 && bout < L - .03) P.push(bout); continue; } const n = Math.ceil(l / R.sb - 1e-6); for (let j = 0; j <= n; j++) P.push(p + l * j / n); }
  const g = bouts.at(-1) ?? 0, B = [g, ...P, L - g]; let large = 0; for (let i = 1; i < B.length - 1; i++) large = Math.max(large, (B[i + 1] - B[i]) / (i === B.length - 2 && !bouts.length ? 1 : 2) + (B[i] - B[i - 1]) / (i === 1 && !bouts.length ? 1 : 2));
  // tous : [x, en haut ou non], en alternance depuis chaque bout, pour que les deux renforts se percent de la même façon
  const xs = [...bouts, ...P, ...bouts.map(b => L - b).reverse()]; return { P, xs, tous: xs.map((x, i) => [x, Math.min(i, xs.length - 1 - i) % 2 === 0]), large };
}
// Deux files de boulons à travers le bois, l'une en haut, l'autre en bas, pour ne pas percer à l'axe neutre, où le cisaillement est le plus fort. Hauteurs depuis le dessus du bois (m). Distances aux bords du bois et du Kerto : 4 d (tableau 8.4, bord chargé) ; dans un U : hors du congé, plus 1 d pour la rondelle. Si les deux files ne tiennent pas, une seule, au milieu
export function files(I, R) {
  const { S } = R, d = R.db / 1000, y0 = R.calage === "contact" ? 0 : (I.h - S.h) / 2, m = S.genre === "U" ? S.tf + S.r + d : 4 * d, a = Math.max(I.pa + 4 * d, y0 + m), b = Math.min(I.h - I.pa - 4 * d, y0 + S.h - m), pas = (v, f) => f(v * 200 + (f === Math.ceil ? -1e-6 : 1e-6)) / 200, h = pas(a, Math.ceil), l = pas(b, Math.floor), deux = l - h > .004, c = (a + b) / 2;
  return { y0, d, deux, haut: deux ? h : c, bas: deux ? l : c, min: 4 * d, reel: a <= b ? Math.max(4 * d, deux ? Math.min(h - I.pa, I.h - I.pa - l) : 0) : Math.max(1e-3, 4 * d - (a - b) / 2) };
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
  const { L, bois: B, R } = I, b = I.b - 2 * I.pa, h = I.h - 2 * I.pa, F = R ? files(I, R) : null, dt = R ? (R.db + 1) / 1000 : 0, vide2 = y => dt * (y * y + dt * dt / 12), yF = F ? Math.max(Math.abs(F.haut - I.h / 2), Math.abs(F.bas - I.h / 2)) : 0, W = b * h * h / 6 - (F ? b * vide2(yF) / (h / 2) : 0), Iw = b * h ** 3 / 12, E = I.Em || B.E, kd = KDEF[I.service], seul = I.mode === "repartie", n = R ? R.n : 0, S = R?.S, D = R ? decoupe(R, L, S.m) : null;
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
  const r = { F, b, h, W, Iw, E, kd, kh, km, kp, pp, g, gr, q, Q, x, Ew, Er, Ewf, Erf, ri, rf, C, A, bM, bV, bR, lef, n, S, D, V, MEd: Mde(C.du + C.u, C.P), Mw: Mde(C.du + (1 - ri) * C.u, (1 - ri) * C.P), VEd: Vde(C.du + C.u, C.P), Vw: bV.v, MwRd: lim(km * kh * B.fm) * W * 1000, VwRd: lim(km * B.fv) * KCR * b * h / 1.5 * 1000 };
  let wj = 0;
  if (R) {
    const Mr = Mde(rf * C.u, rf * C.P) / n, Vr = Vde(rf * C.u, rf * C.P) / n, acier = S.genre === "U", fy = acier ? limite(R.nuance, S.tf) : 0, kk = acier ? 1 : Math.min(1.2, (.3 / S.h) ** KERTO.s);
    const yS = Math.max(Math.abs(F.haut - F.y0 - S.h / 2), Math.abs(F.bas - F.y0 - S.h / 2)), WS = S.W * (1 - (acier ? S.tw : S.t) * vide2(yS) / S.I), MrRd = acier ? WS * fy * 1000 : WS * km * kk * KERTO.fm / GL * 1000, VrRd = acier ? S.Av * fy * 1000 / Math.sqrt(3) : S.Av * km * KERTO.fv / GL * 1000;
    V.push({ id: "rM", ou: "renfort", taux: Mr / MrRd, a: Mr, b: MrRd, u: "kN·m", r: 1 }, { id: "rV", ou: "renfort", taux: Vr / VrRd, a: Vr, b: VrRd, u: "kN", r: 1 });
    const FRk = boulonBois(R.db, b, B, S, n, BOULONS[R.clb][0]), FRd = km * FRk / GM, pr = rf * C.u / n, vide = D.x.length ? 2 * (2 * haut5(2 * trou(R.X.d)) + (R.X.nf - 1) * R.X.p1) / 1000 + .105 : 0, trous_bois = implanter(I, R, D, vide), sbe = trous_bois.large, FB = pr * sbe + rf * C.P / n / 2, Fe = Vr / R.nbout, he = Math.min(.5, (F.haut - I.pa) / h, R.appui === "mur" ? 1 : (I.h - I.pa - F.bas) / h), F90 = km * 14 * b * 1000 * Math.sqrt(he * h * 1000 / (1 - he)) / GM / 1000, F9 = n * (R.appui === "mur" ? FB : Math.max(FB, Vr));
    V.push({ id: "lB", ou: "liaison", taux: FB / FRd, a: FB, b: FRd, u: "kN", r: 1 }); if (R.appui !== "mur") V.push({ id: "lE", ou: "liaison", taux: Fe / FRd, a: Fe, b: FRd, u: "kN", r: 1 });
    V.push({ id: "lF", ou: "liaison", taux: F9 / F90, a: F9, b: F90, u: "kN", r: 1 }, { id: "lD", ou: "liaison", taux: F.min / F.reel, a: F.min * 1000, b: F.reel * 1000, u: "mm", r: 1 }); Object.assign(r, { WS, he, vide, sbe, trous_bois, Mr, Vr, MrRd, VrRd, fy, kk, FRk, FRd, pr, FB, Fe, F90, F9 });
    if (D.x.length) {
      // Les éclisses de deux U sont placées en miroir : chacun est vérifié aux deux places
      const zs = [...new Set([...D.x, ...(n > 1 ? D.x.map(z => L - z) : [])])], f = rf / n, fu = FU[R.nuance]; let P = null;
      for (const z of zs) { const p = eclisse(S, fy, fu, R.X, 0, 0, 0, 0).long / 2000, M = Math.max(...[...Array.from({ length: 21 }, (_, i) => z + p * (i / 10 - 1)), x != null && Math.abs(x - z) < p ? x : z].map(y => M1(C, Math.min(L, Math.max(0, y))))) * f, T = Math.max(V1(C, Math.max(0, z - p)), V1(C, Math.min(L, z + p))) * f, J = eclisse(S, fy, fu, R.X, M, T, M1(Sv, z) * f, V1(Sv, z) * f); Object.assign(J, { z, M, V: T, taux: Math.max(J.F / J.FRd, J.sig / J.fp, M / J.MnRd, J.Fa / J.FaRd, T / J.VaRd, J.need / J.avail, J.glisse / J.Fs) }); if (!P || J.taux > P.taux + 1e-9) P = J; }
      const v = (id, a, c, u) => V.push({ id, ou: "eclisse", taux: a / c, a, b: c, u, r: 1 }); v("xB", P.F, P.FRd, "kN"); v("xW", P.Fa, P.FaRd, "kN"); v("xP", P.sig, P.fp, "MPa"); v("xV", P.V, P.VaRd, "kN"); v("xN", P.M, P.MnRd, "kN·m"); if (P.Fs < Infinity) v("xS", P.glisse, P.Fs, "kN"); v("xG", P.need, P.avail, "mm");
      r.X = P; if (P.jeu) wj = D.x.reduce((s, z) => s + P.theta * z * (L - z) / L, 0) * 1000;
    }
  }
  if (seul && I.Qk > 0 && !o.mobile && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(x => verifier({ ...I, mode: "ponctuelle", Q: I.Qk, q: 0, x }, 1, { sansFleche: true, mobile: true }).V), ["bM", "bV", "bR", "rM", "rV", "lB", "lE", "lF", "xB", "xW", "xP", "xV", "xN", "xS"]));      // Qk seule, entière sur la solive (prudent)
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
const pireDe = r => maxi(r.V.map(v => v.taux)), pireEcl = r => maxi(r.V.filter(v => v.ou === "eclisse").map(v => v.taux));
// Nombres de boulons laissés au choix du site (0) : les moins nombreux qui conviennent ; au moins 3 en ligne par aile et 4 dans l'âme, colonnes d'âme réparties sur la longueur du plat
export function regler(I) {
  const R = I.R; if (!R || R.S.genre !== "U" || (R.X.nf && R.X.nw)) return I;
  const avec = (nf, nw) => ({ ...I, R: { ...R, X: { ...R.X, nf, nw } } }), pm = pasAme(R.S, R.X.ta), L = []; if (!decoupe(R, I.L, R.S.m).x.length) return avec(R.X.nf || 3, R.X.nw || 4);
  for (const nf of R.X.nf ? [R.X.nf] : [3, 4, 5, 6]) { const lf = (nf - 1) * R.X.p1; for (const nw of R.X.nw ? [R.X.nw] : [4, 6, 8, 10, 12]) if (R.X.nw || nw === 12 || lf / (nw / 2 - 1) <= pm) L.push([nf, nw]); }
  L.sort((a, b) => (R.X.plats === "deux" ? 2 : 1) * (a[0] - b[0]) + a[1] - b[1]); let m = null;
  for (const c of L) { const J = avec(...c), t = pireEcl(verifier(J, 1, { sansFleche: 1 })); if (t <= 1) return J; if (!m || t < m.t - 1e-9) m = { t, J }; } return m.J;
}
export function admissible(I) { const J = { ...I, [I.mode === "repartie" ? "q" : "Q"]: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, sansQk: true }).V, 18); return { resistance: max(true), tout: max(false) }; }
// Un renfort à l'essai, boulons d'éclisse choisis par regler() : V, ses vérifications. R0 : réglages communs du renfort
export function essayer(I, R0, S, n) {
  const J = { ...I, R: { ...R0, S, n, X: { ...R0.X, nf: R0.X.nf || 3, nw: R0.X.nw || 4 } } }, r0 = verifier(J); if (r0.V.some(v => v.ou !== "eclisse" && v.taux > 1)) return { V: r0.V, taux: pireDe(r0) };
  const K = regler({ ...J, R: { ...J.R, X: R0.X } }), r = verifier(K); return { S, n, V: r.V, nf: r.D.x.length ? K.R.X.nf : 0, nw: K.R.X.nw, pieces: r.D.n * n, poids: r.D.poids, m: S.m * n, taux: pireDe(r) };
}
export const renfortsU = (I, liste, serie) => liste.filter(p => p.nom.startsWith(serie) && p.h / 1000 <= I.h).sort((a, b) => a.G - b.G).map(enU), renfortsK = (I, epaisseurs, hk) => epaisseurs.map(e => enK(e / 1000, Math.min(hk, I.h)));
// Renforts qui conviennent : le plus léger de chaque série, pour une pièce puis deux
export function proposer(I, R0, liste, epaisseurs, hk) {
  const L = [], premier = (l, n) => { for (const S of l) { const x = essayer(I, R0, S, n); if (x.taux <= 1) return x; } return null; };
  for (const serie of ["UPE", "UPN"]) for (const n of [1, 2]) L.push({ serie, n, ...premier(renfortsU(I, liste, serie), n) });
  for (const n of [1, 2]) L.push({ serie: "Kerto-S", n, ...premier(renfortsK(I, epaisseurs, hk), n) }); return L;
}
// Même U, éclisse à d'autres places et avec d'autres nombres de boulons par aile : taux de l'éclisse seule
export const placer = (I, places, nombres) => places.map(p => { const f = nf => { const J = regler({ ...I, R: { ...I.R, eclisse: "oui", pmax: 1e9, pos: p, X: { ...I.R.X, nf, nw: 0 } } }), r = verifier(J, 1, { sansFleche: 1 }); return { nw: J.R.X.nw, taux: maxi(r.V.filter(v => v.ou === "eclisse" && (v.id !== "xG" || v.taux > 1)).map(v => v.taux)), part: r.X.M / r.Mr }; }, l = nombres.map(f); return { p, part: l[0].part, l }; });
