// moteur-arc.js — arc ou voûte en berceau, en maçonnerie : ligne de poussée, poussée sur les appuis, culée ou tirant.
// Méthode : calcul à la rupture, théorème statique. L'arc tient si une ligne d'équilibre reste dans son épaisseur, en gardant assez de matière comprimée (blocs rectangulaires, EN 1996-1-1, 6.1.1 et 6.1.2). Unités : kN, m ; contraintes en MPa.
import { GG, GQ, cherche, qualifier } from "./moteur.js";
import { resistance } from "./moteur-mur.js";

export const NV = 40, FROTTE = .4;                                      // voussoirs du calcul ; frottement de la maçonnerie (EN 1996-1-1, 3.6.2)
// Arc de cercle : L0 ouverture, f0 flèche sous clé, e épaisseur
export function geometrie(I) { const Ri = (I.L0 ** 2 / 4 + I.f0 ** 2) / (2 * I.f0), R = Ri + I.e / 2, phi = Math.asin(Math.min(1, I.L0 / 2 / Ri)), J = Array.from({ length: NV + 1 }, (_, i) => { const th = phi * (2 * i / NV - 1); return { th, x: R * Math.sin(th), y: R * Math.cos(th) }; }); return { Ri, R, Re: Ri + I.e, phi, J }; }
// Plus petit δ tel que δ ≥ g·z − h pour toutes les lignes [g, h], z libre : simplexe sur le problème dual
export function minimax(G, h) {
  const p = G[0].length, m = p + 1, A = (j, i) => i < p ? G[j][i] : 1, B = Array.from({ length: m }, (_, i) => Array.from({ length: m }, (_, j) => +(i === j))), base = Array(m).fill(-1), x = Array(m).fill(0); x[p] = 1; const GROS = 1e6, cb = Array(m).fill(-GROS); let y;
  for (let tour = 0; tour < 400; tour++) {
    y = B[0].map((_, j) => B.reduce((s, l, i) => s + cb[i] * l[j], 0)); let k = -1, gain = 1e-9; for (let j = 0; j < h.length; j++) { let c = -h[j]; for (let i = 0; i < m; i++) c -= y[i] * A(j, i); if (c > gain) { k = j; gain = tour > 200 ? Infinity : c; } } if (k < 0) break;
    const d = B.map(l => l.reduce((s, b, i) => s + b * A(k, i), 0)); let s = -1, t = Infinity; for (let i = 0; i < m; i++) if (d[i] > 1e-11 && x[i] / d[i] < t - 1e-14) { t = x[i] / d[i]; s = i; } if (s < 0) break;
    for (let i = 0; i < m; i++) if (i !== s) x[i] -= t * d[i]; x[s] = t; B[s] = B[s].map(b => b / d[s]); for (let i = 0; i < m; i++) if (i !== s) B[i] = B[i].map((b, j) => b - d[i] * B[s][j]); base[s] = k; cb[s] = -h[k];
  }
  return { d: y[p], z: y.slice(0, p).map(v => -v) };
}
// Efforts isostatiques des charges verticales aux joints : M (kN·m) et T (kN), entre les centres des deux joints de naissance
function statique(J, P) { const x0 = J[0].x, L = J.at(-1).x - x0, A = P.reduce((s, [p, x]) => s + p * (J.at(-1).x - x) / L, 0), M = [], T = []; for (const j of J) { let m = A * (j.x - x0), t = A; for (const [p, x] of P) if (x < j.x - 1e-12) { m -= p * (j.x - x); t -= p; } M.push(m); T.push(t); } return { M, T, A, S: P.reduce((s, p) => s + p[0], 0) }; }
// Pour une poussée H : demi-épaisseur nécessaire δ(H), et la ligne qui la donne. Effort normal du joint : H cos θ − T sin θ (θ vers la droite, T vers le haut à gauche)
function ligne(G, st, H, unite) { const g = [], h = []; G.J.forEach((j, i) => { const N = Math.max(1e-9, H * Math.cos(j.th) - st.T[i] * Math.sin(j.th)), w = H / N, n = N * unite, c = j.y - st.M[i] / H; g.push([w, w * j.x], [-w, -w * j.x]); h.push(w * c - n, -w * c - n); }); return minimax(g, h); }
export function poussee(G, st, b, fd, e) {
  const unite = 1 / (2 * b * fd * 1000), H0 = Math.max(...st.M) / (G.R * (1 - Math.cos(G.phi))), f = l => ligne(G, st, H0 * Math.exp(l), unite).d; let m = [0, Infinity]; for (let i = -8; i <= 8; i++) { const d = f(i / 5); if (d < m[1]) m = [i / 5, d]; }
  const or = (Math.sqrt(5) - 1) / 2; let a = m[0] - .2, c = m[0] + .2, p = c - or * (c - a), q = a + or * (c - a), fp = f(p), fq = f(q); for (let i = 0; i < 22; i++) { if (fp < fq) { c = q; q = p; fq = fp; p = c - or * (c - a); fp = f(p); } else { a = p; p = q; fp = fq; q = a + or * (c - a); fq = f(q); } }
  const l = (a + c) / 2, H = H0 * Math.exp(l), s = ligne(G, st, H, unite), borne = sens => { if (s.d > e / 2) return null; let u = l, w = l + sens * 3; for (let i = 0; i < 24; i++) { const z = (u + w) / 2; f(z) <= e / 2 ? u = z : w = z; } return H0 * Math.exp(u); };
  return { H, d: s.d, a: s.z[0], b: s.z[1], borne };
}
// I : L0, f0, e, b (largeur étudiée), hr (remblai à la clé), gm, gr (kN/m³), g (revêtement) et q (kN/m²), mode, Q (kN), xq (depuis la naissance gauche), matiere, fb, fm, fk, gM ; appui : "culee" { B, Hc, Ns (kN/m), fv0 (cohésion, MPa) }, "tirant" { ot (mm), nt (écart, m), fyt }, "autre"
export function verifier(I, k = 1, o = {}) {
  const G = geometrie(I), f = resistance({ ...I, t: I.e, Lw: I.b, joint: false }), point = I.mode === "ponctuelle", q = I.q * (point ? 1 : k), Q = point ? I.Q * k : 0, perm = [], vari = [], cas = [];
  for (let i = 0; i < NV; i++) { const a = G.phi * (2 * i / NV - 1), c = G.phi * (2 * (i + 1) / NV - 1), m = (a + c) / 2, dx = G.Re * (Math.sin(c) - Math.sin(a)); perm.push([I.gm * I.e * G.R * (c - a) * I.b + (I.gr * (G.Re * (1 - Math.cos(m)) + I.hr) + I.g) * dx * I.b, G.R * Math.sin(m)]); vari.push([dx * I.b, G.R * Math.sin(m)]); }
  const qs = q > 0 ? [0, 1, 2] : [0], qp = Q > 0 ? [0, 1] : [0];      // charge répartie : aucune, partout, sur une moitié
  for (const gG of [GG, 1]) for (const s of qs) for (const p of qp) { const P = perm.map(([w, x], i) => [gG * w + (s === 1 || s === 2 && x < 0 ? GQ * q * vari[i][0] : 0), x]); if (p) P.push([GQ * Q, Math.min(.49 * I.L0, Math.max(-.49 * I.L0, I.xq - I.L0 / 2))]); cas.push({ gG, s, p, P, st: statique(G.J, P) }); }
  for (const c of cas) { Object.assign(c, poussee(G, c.st, I.b, f.fd, I.e)); c.taux = c.d / (I.e / 2); c.Va = c.st.A; c.Vb = c.st.S - c.st.A; }
  const pire = cas.reduce((a, b) => b.taux > a.taux ? b : a), V = [{ id: "L", taux: pire.taux, a: pire.d * 100, b: I.e * 50, u: "cm", r: 1 }], r = { G, f, cas, pire, V, poids: perm.reduce((s, p) => s + p[0], 0) }; r.Hmax = Math.max(...cas.map(c => c.H));
  if (I.appui === "culee") {
    const W = I.gm * I.B * I.Hc * I.b, bras = I.Hc + I.e / 2 * Math.cos(G.phi), zv = I.B / 2 - I.e / 2 * Math.sin(G.phi); let P = null, S = null;
    for (const c of cas) for (const Vv of [c.Va, c.Vb]) { const N = Vv + c.gG * (W + I.Ns * I.b), M = c.H * bras - Vv * zv, ec = M / N, n = N / (2 * I.b * f.fd * 1000), t = (Math.abs(ec) + n) / (I.B / 2), lc = Math.max(0, I.B - 2 * Math.abs(ec)), R = (FROTTE * N + I.fv0 * 1000 * lc * I.b) / I.gM, g = c.H / R, x = { c, N, M, ec, n, Vv, lc, R }; if (!P || t > P.t) P = { t, ...x }; if (!S || g > S.t) S = { t: g, ...x }; }
    r.K = { W, bras, zv, P, S }; V.push({ id: "C", taux: P.t, a: (Math.abs(P.ec) + P.n) * 100, b: I.B * 50, u: "cm", r: 1 }, { id: "S", taux: S.t, a: S.c.H, b: S.R, u: "kN", r: 1 });
  }
  if (I.appui === "tirant") { const F = r.Hmax / I.b * I.nt, R = Math.PI * I.ot ** 2 / 4 * I.fyt / 1000; r.K = { F, R }; V.push({ id: "T", taux: F / R, a: F, b: R, u: "kN", r: 1 }); }
  qualifier(V, [[I.sain === false, null, "nonv", "arc_abime"]]); return r;
}
export const admissible = I => cherche(k => verifier({ ...I, [I.mode === "ponctuelle" ? "Q" : "q"]: 1 }, k).V, 14);
// Plus petite et plus grande poussée possibles sans sortir de l'épaisseur, pour le cas retenu
export const bornes = r => [r.pire.borne(-1), r.pire.borne(1)];
