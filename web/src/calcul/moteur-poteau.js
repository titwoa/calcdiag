// moteur-poteau.js — poteau rectangulaire relevé : flexion composée (6.1) et second ordre par la courbure nominale (5.8.8).
import { qualifier, GC, GS, GG, GQ, ES } from "./moteur.js";

// Lits d'acier dans la direction étudiée : [profondeur (m), section (m²)] ; na barres sur les deux faces extrêmes, nb d'une face à l'autre
const lits = (h, c, na, nb, A) => Array.from({ length: nb }, (_, i) => [c + (h - 2 * c) * i / (nb - 1), (i === 0 || i === nb - 1 ? na : 2) * A]);
// Effort et moment résistants pour un axe neutre x : béton rectangulaire (3.1.7 (3)), pivot B puis pivot C au-delà de h
function efforts(x, b, h, fcd, fyd, L) {
  const eps = y => x <= h ? 0.0035 * (x - y) / x : 0.002 * (x - y) / (x - 3 * h / 7), bl = Math.min(0.8 * x, h);
  let N = bl * b * fcd * 1000, M = N * (h - bl) / 2;
  for (const [y, A] of L) { const F = A * Math.max(-fyd, Math.min(fyd, eps(y) * ES)) * 1000; N += F; M += F * (h / 2 - y); }
  return [N, M];
}
export function MRd(NEd, b, h, fcd, fyd, L) {
  let lo = 1e-4, hi = 200 * h;
  if (efforts(hi, b, h, fcd, fyd, L)[0] < NEd) return 0;
  for (let i = 0; i < 80; i++) { const x = (lo + hi) / 2; efforts(x, b, h, fcd, fyd, L)[0] < NEd ? lo = x : hi = x; }
  return efforts(lo, b, h, fcd, fyd, L)[1];
}
// Une direction : h dans le plan de flexion ; M1 : moment du premier ordre (ELU)
function direction(I, NEd, M1, b, h, na, nb, m, nouv) {
  const A = Math.PI * I.phi ** 2 / 4, L = [...lits(h, I.c, na, nb, A), ...(nouv || [])], As = L.reduce((s, l) => s + l[1], 0), Ac = b * h, { fcd, fyd } = m;
  const l0 = I.beta * I.H, lam = l0 * Math.sqrt(12) / h, n = NEd / (Ac * fcd * 1000), om = As * fyd / (Ac * fcd);
  const lim = 20 / (1 + 0.2 * I.phief) * Math.sqrt(1 + 2 * om) * (I.C ?? 0.7) / Math.sqrt(n);                    // (5.13N)
  const ei = l0 / 400, e0 = Math.max(0.02, h / 30), is = Math.sqrt(L.reduce((s, [y, a]) => s + a * (y - h / 2) ** 2, 0) / As), d = h / 2 + is;
  let Kr = 0, Kphi = 0, e2 = 0;
  if (lam > lim) {
    Kr = Math.max(0, Math.min(1, (1 + om - n) / (1 + om - 0.4)));
    Kphi = Math.max(1, 1 + (0.35 + I.fck / 200 - lam / 150) * I.phief);
    e2 = Kr * Kphi * fyd / ES / (0.45 * d) * l0 * l0 / 10;
  }
  const M0 = Math.max(M1, NEd * e0) + NEd * ei, MEd = M0 + NEd * e2, R = MRd(NEd, b, h, fcd, fyd, L);                // 6.1 (4) : e0, plancher de l'excentricité du premier ordre ; 5.2 (9) : l'imperfection ei s'y ajoute
  return { b, h, L, As, l0, lam, lim, n, om, ei, e0, d, Kr, Kphi, e2, M1, M0, MEd, MRd: R, etot: MEd / NEd, taux: R > 0 ? MEd / R : Infinity };
}
// Éclats : ep, épaisseur de béton perdue sur chaque face ; chemisage : ej, épaisseur ajoutée sur chaque face, jx et jy barres neuves de diamètre pj, à cj de la nouvelle face
export function section(I) {
  const e = (I.ej || 0) - (I.ep || 0), J = { ...I, b: I.b + 2 * e, h: I.h + 2 * e, c: Math.max(I.phi / 2, I.c + e) }, A = Math.PI * (I.pj || 0) ** 2 / 4;
  return { ...J, neufX: I.ej && A ? lits(J.h, I.cj, I.jx, I.jy, A) : null, neufY: I.ej && A ? lits(J.b, I.cj, I.jy, I.jx, A) : null };
}
// I : b, h, H, c (de la face à l'axe des barres), phi en m ; barres nx sur chaque face de largeur b, ny sur chaque face de largeur h ; NG, NQ en kN ; M en kN·m (ELU, dans le plan de h) ; ex : décalage de la charge en m, dans le même sens
export function verifier(I0, k = 1) {
  const I = section(I0);
  const m = { fcd: I.fck / GC, fyd: I.fyk / GS }, pp = 25 * I.b * I.h * I.H, NEd = GG * (I.NG + pp) + GQ * I.NQ * k;
  // Deux cas : 1,35 G + 1,5 Q, puis 1,0 G sans exploitation, avec le même moment M : peu comprimé, un poteau fléchi résiste parfois moins bien (EN 1990, tableau A1.2 (B))
  const Nmin = I.NG + pp, enX = N => ({ ...direction(I, N, I.M + N * (I.ex || 0), I.b, I.h, I.nx, I.ny, m, I.neufX), N }), X1 = enX(NEd), X2 = I.M > 0 && Nmin > 0 && Nmin < NEd ? enX(Nmin) : null, X = X2 && X2.taux > X1.taux ? { ...X2, fav: true } : X1, Y = { ...direction(I, NEd, 0, I.h, I.b, I.ny, I.nx, m, I.neufY), N: NEd };
  const Ac = I.b * I.h, sc = Math.min(m.fyd, 0.002 * ES), NRd = (Ac * m.fcd + X.As * sc) * 1000, D = Y.taux > X.taux ? Y : X;
  const V = [{ id: "X", taux: X.taux, a: X.MEd, b: X.MRd, u: "kN·m", r: 1 }, { id: "Y", taux: Y.taux, a: Y.MEd, b: Y.MRd, u: "kN·m", r: 1 }, { id: "N", taux: NEd / NRd, a: NEd, b: NRd, u: "kN", r: 1 }];
  qualifier(V, [[X.As > 0.04 * Ac, null, "hors"], [I.sc && I.sc > pasCadres(I) || I.oc && I.oc < Math.max(6, I.phi * 250), null, "hors"]]);
  return { V, I, ...m, pp, NEd, NRd, Ac, As: X.As, sc, X, X1, Y, D, AsMin: Math.max(0.1 * NEd / m.fyd / 1000, 0.002 * Ac), AsMax: 0.04 * Ac };
}
export const pasCadres = I => Math.min(20 * I.phi, .4, I.b, I.h);      // 9.5.3 (3), en m
// Second avis : formule des Recommandations professionnelles françaises (5.8.5 (1)), d'après la feuille 111 de H. Thonier. null hors de son domaine : rotules, tête tenue (depl : tête qui se déplace), charge centrée, deux lits de barres, λ ≤ 120
export function recoupe(I0) {
  const r = verifier(I0), I = r.I, D = r.Y.lam > r.X.lam ? r.Y : r.X, nb = D === r.X ? I.ny : I.nx;
  if (I.beta !== 1 || I.depl || I.M > 0 || I.ex > 0 || I.ej || nb !== 2 || D.lam > 120) return null;
  const al = D.lam > 60 ? (32 / D.lam) ** 1.3 : .86 / (1 + (D.lam / 62) ** 2), kh = D.h < .5 ? Math.min(1, (.75 + .5 * D.h) * (1 - 6 * r.As / r.Ac * I.c / D.h)) : 1, ks = I.fyk > 500 ? 1.6 - .6 * I.fyk / 500 : 1, NRd = al * kh * ks * (r.Ac * r.fcd + r.As * r.fyd) * 1000;
  return { al, kh, ks, NRd, taux: r.NEd / NRd };
}
// Pli probable en service (m), direction D : charge réelle décalée de e sur une barre élastique (formule de la sécante), béton non fissuré, fluage compris ; null si la section se fissure (e + w > h/6)
export function pliReel(I0, D) {
  const I = section(I0), N = I.NG + I.NQ + 25 * I.b * I.h * I.H, e = (D.M1 > 0 ? (I.ex || 0) + I.M / N : 0) + D.ei, E = 22000 * ((I.fck + 8) / 10) ** .3 / (1 + I.phief), Ncr = Math.PI ** 2 * E * 1000 * D.b * D.h ** 3 / 12 / D.l0 ** 2;
  const w = N < Ncr ? e * (1 / Math.cos(Math.PI / 2 * Math.sqrt(N / Ncr)) - 1) : Infinity; return e + w <= D.h / 6 ? w : null;
}
// Plus grande charge d'exploitation : on part du plus grand effort et on descend, car un poteau fléchi supporte parfois mieux un effort moyen qu'un effort faible
export function admissible(I) {
  const J = { ...I, NQ: 1 }, t = k => Math.max(...verifier(J, k).V.map(v => v.taux)), max = verifier(J, 0).NRd / GQ, pas = 200;
  for (let i = pas; i >= 0; i--) if (t(max * i / pas) <= 1) {
    let lo = max * i / pas, hi = max * (i + 1) / pas;
    for (let j = 0; j < 20; j++) { const m = (lo + hi) / 2; t(m) <= 1 ? lo = m : hi = m; }
    return { val: lo, cause: verifier(J, hi).V.reduce((a, b) => b.taux > a.taux ? b : a).id };
  }
  return { val: 0, cause: verifier(J, 0).V.reduce((a, b) => b.taux > a.taux ? b : a).id };
}
// Armatures nécessaires sous la charge étudiée, puis barres du commerce : chaque solution est recalculée en entier (deux sens, flambement, compression seule).
// I0.o : diamètre relevé d'origine (mm). null si le poteau est chemisé : les barres neuves se choisissent alors dans le renfort.
export function armatures(I0) {
  if (I0.ej) return null;
  const r = verifier(I0), { AsMin: min, AsMax: max } = r, nb = 2 * (I0.nx + I0.ny) - 4, aire1 = d => Math.PI * d * d / 4, t = J => Math.max(...verifier(J).V.map(v => v.taux));
  const avec = A => t({ ...I0, phi: Math.sqrt(4 * A / nb / Math.PI) }), vide = 1e-7;                       // même disposition que le relevé, diamètre variable
  let As = avec(vide) <= 1 ? 0 : null;
  if (As === null && avec(max) <= 1) { let a = vide, b = max; for (let i = 0; i < 40; i++) { const m = (a + b) / 2; avec(m) <= 1 ? b = m : a = m; } As = b; }
  const choix = [], o0 = I0.o || I0.phi * 1000, S = r.I;
  for (const o of [8, 10, 12, 14, 16, 20, 25, 32]) {
    const D = o / 1000, c = I0.c + (o - o0) / 2000, vide1 = (l, n) => (l - 2 * (c - (I0.ep || 0))) / (n - 1) - D, poses = [];
    for (let nx = 2; nx <= 6; nx++) for (let ny = 2; ny <= 6; ny++) { const n = 2 * (nx + ny) - 4, A = n * aire1(D); if (A >= min && A <= max && Math.min(vide1(S.b, nx), vide1(S.h, ny)) >= Math.max(D, .025)) poses.push({ nx, ny, n, o, A, J: { ...I0, nx, ny, phi: D, c } }); }
    poses.sort((a, b) => a.n - b.n || Math.abs(a.nx - a.ny) - Math.abs(b.nx - b.ny));
    let vu = false; for (const { J, ...p } of poses) { const taux = t(J); if (taux > 1) continue; const avis = recoupe(J)?.taux ?? null, deux = avis !== null && avis <= 1; if (!vu || deux) { choix.push({ ...p, taux, avis, oc: [6, 8, 10, 12].find(x => x >= Math.max(6, o / 4)), s: Math.min(20 * o / 1000, .4, S.b, S.h) }); vu = true; } if (deux || avis === null && !recoupe(I0)) break; }
  }
  choix.sort((a, b) => a.A - b.A);
  const liste = choix.slice(0, 5), sur = choix.find(x => x.avis !== null && x.avis <= 1); if (sur && !liste.includes(sur)) liste[4] = sur;      // toujours une solution admise aussi par le second avis
  return { As, min, max, requis: As === null ? null : Math.max(As, min), choix: liste, domaine: recoupe(I0) !== null };
}
