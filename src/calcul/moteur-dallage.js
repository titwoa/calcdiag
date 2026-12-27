// moteur-dallage.js — dallage non armé posé sur le sol : DTU 13.3 (édition de 2005), annexe C, comme calculs.py. Charges de service, non majorées.
import { fluage, cherche, pire } from "./moteur.js";
import { resume, ROUE } from "./moteur-usage.js";

const NU = 0.35;
// Tableau C.1 (x = 0) : tassement sous le centre d'un disque chargé, selon la profondeur en Deq
const Z = [0, .1, .2, .3, .4, .5, .6, .7, .8, .9, 1, 1.2, 1.4, 1.6, 1.8, 2, 4, 6, 8, 10, 25, 50, 100, 200, 400, 800, 1600];
const I0 = [1, .9435, .8705, .7903, .7116, .6395, .576, .5211, .4739, .4334, .3985, .342, .2987, .2647, .2373, .215, .1098, .0735, .0552, .0442, .0177, .0088, .0044, .0022, .0011, .0006, .0003];
// C.4.1.4 : moments autour d'une charge, en Q/8, selon la distance en Deq
const X = [0, .1, .2, .3, .4, .5, .6, .7, .8, .9, 1, 1.1, 1.2, 1.3], MT = [1, .71, .21, -.07, -.16, -.19, -.19, -.17, -.14, -.1, -.06, -.03, -.01, 0], MR = [1, .88, .63, .43, .3, .21, .14, .1, .07, .05, .03, .02, .01, 0];
const interp = (x, xs, ys) => { if (x <= xs[0]) return ys[0]; const i = xs.findIndex(v => v >= x); return i < 0 ? ys.at(-1) : ys[i - 1] + (ys[i] - ys[i - 1]) * (x - xs[i - 1]) / (xs[i] - xs[i - 1]); };
export const OMEGA = [0, .15, .3, .5];                          // part transmise à 0, 1, 2 ou 3 panneaux voisins (C.3.2.2.3)
const PIC = 2.16;                                               // pointe sous une platine de 20 cm, éléments finis du guide (complements.json) : seulement pour l'alerte
export const pic = PIC;

// Diamètre équivalent et module de réaction d'un sol en couches (C.3.1.1.2) ; couches : [{ ep (m) ou null, Es (MPa) }]
export function support(Eb, H, couches) {
  let D = 15 * H, K = 0, detail = [];
  for (let n = 0; n < 200; n++) {
    let z = 0, som = 0; detail = couches.map(c => { const h = z / D, b = c.ep == null ? Infinity : (z + c.ep) / D, terme = (interp(h, Z, I0) - (b === Infinity ? 0 : interp(b, Z, I0))) * (1 - NU * NU) * D / (c.Es * 1000); som += terme; z += c.ep ?? 0; return { ...c, terme }; });
    K = 1 / som; const D2 = 1.72 * (Eb * 1000 * H ** 3 / K) ** .25, fin = Math.abs(D2 - D) < 1e-6; D = D2; if (fin) break;
  }
  return { D, K, detail: detail.map(d => ({ ...d, part: d.terme * K })) };
}
// Soulèvement des bords par le retrait et la température (C.3.2) : gradient de 20 °C/m, sous abri ; retrait 4e-4
export function soulevement(H, Eb, D) {
  const E = Eb * 1000, eps = 4e-4 - 1.1 * 20 * H * 1e-5, Ls = Math.sqrt(.0375 * eps * E * H / 25), Esq = 7.645 * E * (H / D) ** 3, Ql = .017 * eps * eps * E * Esq / 25;
  return { eps, Ls, Ql, Qbord: Ql * (2 * Ls + 6 * H), Qangle: Ql * 2 * Ls };
}
// charges : [[Q, d]], d depuis le sommet de l'angle
export function angle(charges, H, D, s, om) {
  const dans = charges.filter(c => c[1] < s.Ls), Qe = (1 - om) * dans.reduce((a, [Q, d]) => a + Q * (1 - d / s.Ls), 0), Qs = s.Qangle;
  const M = Qe <= Qs ? Qe / 2 : Qs / 2 + dans.reduce((a, [Q, d]) => a + Q * (1 - om) * (1 - Qs / Qe) / 2 * Math.min(1, Math.max(0, 1 - 1.64 * Math.sqrt(d / D))), 0);
  return { Qe, Qs, om, M, sigma: 6 * M / H ** 2 / 1000 };
}
// charges : [[Q, d, x]], d au joint et x le long du joint ; tous les groupes de charges voisines, on garde le plus grand Qe (C.3.2.3.2)
export function bord(charges, H, s, om) {
  const c = charges.filter(q => q[1] < s.Ls).sort((a, b) => a[2] - b[2]), f = s.Ls / (3 * H + s.Ls), Qs = s.Qbord; let r = null;
  for (let i = 0; i < c.length; i++) for (let j = i; j < c.length; j++) {
    const L = c[j][2] - c[i][2], Qe = (1 - om) * 6 * H / (L + 6 * H) * c.slice(i, j + 1).reduce((a, [Q, d]) => a + Q * (1 - d / s.Ls), 0);
    if (!r || Qe > r.Qe) { const Mp = Qe <= Qs ? Qe / 2 * f : Qs / 2 * f + .2 * (Qe - Qs), Mo = .32 * Qe; r = { Qe, Qs, om, L, n: j - i + 1, f, Mp, Mo, M: Math.max(Mp, Mo), sigma: 6 * Math.max(Mp, Mo) / H ** 2 / 1000 }; }
  }
  return r;
}
// Contrainte sous un pied, avec l'effet des autres (C.4.1.4 et C.4.1.5) ; pieds : [[x, y]]
export function centre(Q, pieds, P, H, D) {
  const c = pieds.map(([x, y]) => { const dx = P[0] - x, dy = P[1] - y, l = Math.hypot(dx, dy) / D; return { t: interp(l, X, MT) * Q / 8, r: interp(l, X, MR) * Q / 8, a: l ? Math.atan2(dy, dx) : 0 }; });
  let s = 0, u = 0, v = 0; for (const k of c) { s += (k.t + k.r) / 2; u += (k.t - k.r) / 2 * Math.cos(2 * k.a); v += (k.t - k.r) / 2 * Math.sin(2 * k.a); }
  const M = s + Math.hypot(u, v);                                // direction la plus défavorable
  return { M, sigma: 6 * M / H ** 2 / 1000 };
}
export function pieds(I) {
  if (I.pieds) return I.pieds;
  if (I.mode === "pied") return [[I.x, I.y]];
  return I.mode === "machine" ? [[-1, -1], [1, -1], [-1, 1], [1, 1]].map(([i, j]) => [I.x + i * I.a / 2, I.y + j * I.c / 2]) : [];
}
// I : H, Lx, Ly, x, y, a, c (m) ; fck, couches[].Es (MPa) ; q (kPa), Q (kN) ; j : { g, d, b, h } vrai si le joint transmet les charges au panneau voisin
export function dallage(I) {
  const phi = fluage(I.fck, 2000 * I.H), Ecm = 22000 * ((I.fck + 8) / 10) ** .3, Eb = Ecm / (1 + phi), S = support(Eb, I.H, I.couches);
  return { phi, Ecm, Eb, ...S, s: soulevement(I.H, Eb, S.D), sl: .21 * I.fck ** (2 / 3) };
}
export function verifier(I, k = 1, R = dallage(I)) {
  const { D, K, s, sl } = R, H = I.H, V = [], pose = (id, r) => { if (r) V.push({ id, taux: r.sigma / sl, a: r.sigma, b: sl, u: "MPa", r: 1 }); return r; };
  if (I.mode === "repartie") { const M = .035 * I.q * k * D * D, q = pose("R", { M, sigma: 6 * M / H ** 2 / 1000 }); return { ...R, V, q }; }
  const Q = I.Q * k, P = pieds(I), fort = l => l.filter(Boolean).reduce((a, b) => !a || b.sigma > a.sigma ? b : a, null);
  const C = pose("C", fort(P.map(p => centre(Q, P, p, H, D))));
  const cotes = { g: p => [p[0], p[1]], d: p => [I.Lx - p[0], p[1]], b: p => [p[1], p[0]], h: p => [I.Ly - p[1], p[0]] };
  const B = pose("B", fort(Object.entries(cotes).map(([c, f]) => { const r = bord(P.map(p => [Q, ...f(p)]), H, s, I.j[c] ? .5 : 0); return r && { ...r, cote: c }; })));
  const A = pose("A", fort(["gb", "db", "gh", "dh"].map(n => { const [v, h] = n, l = P.map(([x, y]) => [Q, Math.hypot(v === "g" ? x : I.Lx - x, h === "b" ? y : I.Ly - y)]); return l.some(c => c[1] < s.Ls) ? { ...angle(l, H, D, s, transmis(I.j[v], I.j[h])), coin: n, charges: l.filter(c => c[1] < s.Ls) } : null; })));
  return { ...R, V, P, Q, C, B, A, w: 4 * Q / (Math.PI * D * D * K) * 1000 };
}
export const transmis = (v, h) => OMEGA[v && h ? 3 : v || h ? 1 : 0];
export const admissible = I => { const R = dallage(I); return cherche(k => verifier({ ...I, q: 1, Q: 1 }, k, R).V); };
// Le dallage entier : X × Y, joints sciés tous les sx, sy, joints de fractionnement tous les nx, ny panneaux ; pourtour libre.
// Renvoie les lignes de joints [{ pos, genre }], genre : "bord", "scie" ou "coupe"
export function lignes(L, s, n) {
  const l = [{ pos: 0, genre: "bord" }];
  for (let k = 1; k * s < L - .3; k++) l.push({ pos: k * s, genre: k % n ? "scie" : "coupe" });
  return [...l, { pos: L, genre: "bord" }];
}
// Vérifie chaque panneau qui porte un pied, avec ses propres pieds. relie : { scie, coupe }. Un joint relié ne soulage pas un panneau si le voisin est chargé près de ce joint.
export function ensemble(I, k = 1, R = dallage(I)) {
  if (I.mode === "repartie") return verifier(I, k, R);
  const P = pieds(I), G = I.lx, B = I.ly, ls = R.s.Ls, rang = (l, v) => { let i = 0; while (i < l.length - 2 && v >= l[i + 1].pos) i++; return i; };
  const cases = new Map(); for (const [x, y] of P) { const i = rang(G, x), j = rang(B, y), c = i + "," + j; if (!cases.has(c)) cases.set(c, { i, j, P: [] }); cases.get(c).P.push([x, y]); }
  const tous = [...cases.values()].map(c => {
    const x0 = G[c.i].pos, x1 = G[c.i + 1].pos, y0 = B[c.j].pos, y1 = B[c.j + 1].pos, dans = ([x, y]) => x >= x0 - 1e-9 && x <= x1 && y >= y0 - 1e-9 && y <= y1, hors = P.filter(p => !dans(p));
    const lie = (l, pres) => !!I.relie[l.genre] && !hors.some(pres);
    const J = { g: lie(G[c.i], ([x]) => x < x0 && x0 - x < ls), d: lie(G[c.i + 1], ([x]) => x > x1 && x - x1 < ls), b: lie(B[c.j], ([, y]) => y < y0 && y0 - y < ls), h: lie(B[c.j + 1], ([, y]) => y > y1 && y - y1 < ls) };
    return { ...verifier({ ...I, Lx: x1 - x0, Ly: y1 - y0, pieds: c.P.map(([x, y]) => [x - x0, y - y0]), j: J }, k, R), panneau: [x0, y0, x1, y1], J };
  });
  if (tous.length > 1) for (const p of P) { const c = centre(I.Q * k, P, p, I.H, R.D); if (c.sigma > tous[0].C.sigma) { tous[0].C = c; const v = tous[0].V.find(v => v.id === "C"); v.a = c.sigma; v.taux = c.sigma / R.sl; } }   // à cheval : comme si le joint n'existait pas, si c'est plus défavorable
  const V = ["C", "B", "A"].flatMap(id => { const l = tous.flatMap(r => r.V.filter(v => v.id === id)); return l.length ? [l.reduce((a, b) => b.taux > a.taux ? b : a)] : []; }), pris = c => tous.reduce((a, r) => r[c] && (!a || r[c].sigma > a[c].sigma) ? r : a, null);
  const C = pris("C"), Bo = pris("B"), A = pris("A");
  return { ...R, V, P, Q: I.Q * k, C: C.C, pC: C, B: Bo?.B || null, A: A?.A || null, w: C.w, tous };
}
// Essieu de chariot, seul sur le dallage : au centre, au ras d'un joint ou d'un bord et dans l'angle de chaque sorte de panneau, en travers et en long. Majorations du DTU 13.3 (2005) : trafic et effet dynamique.
export function chariot(I, R = dallage(I)) {
  if (!I.chariot) return []; const Q = I.chariot.axe / 2 * I.chariot.sol, d = ROUE / 2, vus = new Set(), lots = [], type = l => l.genre === "bord" ? "bord" : I.relie[l.genre] ? "relie" : "libre";
  for (let i = 0; i < I.lx.length - 1; i++) for (let j = 0; j < I.ly.length - 1; j++) {
    const g = I.lx[i], D = I.lx[i + 1], b = I.ly[j], h = I.ly[j + 1], w = D.pos - g.pos, l = h.pos - b.pos, c = [w.toFixed(3), l.toFixed(3), type(g), type(D), type(b), type(h)].join(); if (vus.has(c)) continue; vus.add(c);
    const v = Math.min(I.chariot.voie, Math.min(w, l) - ROUE), pose = (x, y, sens) => lots.push(ensemble({ ...I, mode: "machine", Q, pieds: [0, 1].map(k => [g.pos + x + (sens ? 0 : k * v), b.pos + y + (sens ? k * v : 0)]) }, 1, R).V);
    for (const sens of [0, 1]) for (const x of [d, (w - (sens ? 0 : v)) / 2, w - d - (sens ? 0 : v)]) for (const y of [d, (l - (sens ? v : 0)) / 2, l - d - (sens ? v : 0)]) pose(x, y, sens);
  }
  return resume("h", lots);
}
export const admissibleIci = (I, R = dallage(I)) => cherche(k => ensemble({ ...I, q: 1, Q: 1 }, k, R).V, 14);
// Charge admissible à chaque emplacement (centre de la machine, ou pied seul), sur une grille de pas p ; null : un pied sortirait. Les panneaux identiques ne sont calculés qu'une fois.
export function carte(I, p) {
  const R = dallage(I), nx = Math.round(I.X / p), ny = Math.round(I.Y / p), [dx, dy] = I.mode === "machine" ? [I.a / 2, I.c / 2] : [0, 0], vus = new Map(), ls = R.s.Ls + .01;
  const autour = (l, v, d) => l.filter(j => j.pos > v - d - ls && j.pos < v + d + ls).map(j => (j.genre === "bord" ? 0 : I.relie[j.genre] ? 2 : 1) + ":" + (j.pos - v).toFixed(3)).join("|");
  const cle = (v, L, d, l) => autour(l, v, d) + (v - d < 0 || v + d > L ? "x" : ""), kx = Array.from({ length: nx }, (_, i) => cle((i + .5) * I.X / nx, I.X, dx, I.lx)), ky = Array.from({ length: ny }, (_, j) => cle((j + .5) * I.Y / ny, I.Y, dy, I.ly)), val = [];
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) {
    const c = kx[i] + "/" + ky[j]; if (!vus.has(c)) vus.set(c, c.includes("x") ? null : admissibleIci({ ...I, x: (i + .5) * I.X / nx, y: (j + .5) * I.Y / ny }, R).val);
    val.push(vus.get(c));
  }
  return { nx, ny, val };
}
// Taux le plus élevé si le module de la couche i est multiplié par f
export const avecSol = (I, f, i) => pire(ensemble({ ...I, couches: I.couches.map((c, n) => n === i ? { ...c, Es: c.Es * f } : c) }).V).taux;
