// moteur-continue.js — poutre en profilé laminé, continue sur deux à quatre travées de même section : efforts élastiques, travées chargées ou non.
// Sources : théorème des trois moments ; EN 1993-1-1:2005 (5.4, 5.5, 6.2.5, 6.2.6, 6.2.8, 6.3.2.2) ; EN 1993-1-5:2006 (6 et 7.2). Unités : kN, m ; contraintes en MPa.
import { GG, GQ, cherche, qualifier } from "./moteur.js";
import { E, ame, classer, flexion, mcr, proprietes, reduction } from "./moteur-acier.js";

export const PAS = 40;
// Moments sur appuis (kN·m, négatifs) pour des charges réparties u (kN/m), une par travée ; bouts articulés
export function appuis(L, u) {
  const n = L.length, m = new Array(n + 1).fill(0), a = [], c = [], d = []; for (let i = 1; i < n; i++) { a.push(L[i - 1]); c.push(2 * (L[i - 1] + L[i])); d.push(-(u[i - 1] * L[i - 1] ** 3 + u[i] * L[i] ** 3) / 4); }
  for (let i = 1; i < n - 1; i++) { const k = a[i] / c[i - 1]; c[i] -= k * L[i]; d[i] -= k * d[i - 1]; } for (let i = n - 2; i >= 0; i--) m[i + 1] = (d[i] - (i < n - 2 ? L[i + 1] * m[i + 2] : 0)) / c[i]; return m;
}
const M1 = (u, L, a, b, x) => a + (b - a) * x / L + u * x * (L - x) / 2, V1 = (u, L, a, b, x) => u * (L / 2 - x) + (b - a) / L;
const fl = (u, L, a, b, x, EI) => (u * x * (L ** 3 - 2 * L * x * x + x ** 3) / 24 + a * x * (L - x) * (2 * L - x) / (6 * L) + b * x * (L * L - x * x) / (6 * L)) / EI * 1000;      // flèche (mm) d'une travée, moments de bout compris
// I : L (liste des portées), P (cotes), pe, fy, haute (semelle haute tenue), Lb (écart des maintiens de la semelle basse, 0 : aucun), la et li (appuis de rive et intermédiaires), g (hors poids propre), q, lT, lA
export function verifier(I, k = 1, o = {}) {
  const S = proprietes(I.P, I.pe || 0), fy = I.fy, C = classer(S, fy), { L } = I, n = L.length, g = S.g + I.g, q = I.q * k, EI = E * 1000 * S.Iy, Vpl = S.Av * fy * 1000 / Math.sqrt(3), Mc = flexion(S, fy, C.classe, 0, Vpl), cas = [];
  for (const gG of [GG, 1]) for (let j = 0; j < 2 ** n; j++) { const c = L.map((_, i) => j >> i & 1), u = c.map(x => gG * g + x * GQ * q); cas.push({ gG, c, u, m: appuis(L, u) }); }
  const env = L.map(l => Array.from({ length: PAS + 1 }, (_, i) => ({ x: l * i / PAS, M: -Infinity, m: Infinity, V: 0 }))), pos = { M: 0 }, neg = { M: 0 }, R = Array.from({ length: n + 1 }, () => ({ max: 0, min: Infinity })); let tM = null, VEd = 0;
  const voir = (M, V, c, i, x) => { const r = flexion(S, fy, C.classe, Math.abs(V), Vpl), t = Math.abs(M) / r; if (!tM || t > tM.t) tM = { t, M, V, r, c, i, x }; };
  for (const c of cas) {
    for (let i = 0; i < n; i++) {
      const [u, l, a, b] = [c.u[i], L[i], c.m[i], c.m[i + 1]], x0 = Math.min(l, Math.max(0, l / 2 + (b - a) / l / u)), mm = M1(u, l, a, b, x0); if (mm > pos.M) Object.assign(pos, { M: mm, c, i, x: x0 }); voir(mm, 0, c, i, x0);
      for (const e of env[i]) { const M = M1(u, l, a, b, e.x), V = V1(u, l, a, b, e.x); e.M = Math.max(e.M, M); e.m = Math.min(e.m, M); if (Math.abs(V) > Math.abs(e.V)) e.V = V; voir(M, V, c, i, e.x); VEd = Math.max(VEd, Math.abs(V)); }
    }
    for (let i = 0; i <= n; i++) { const r = (i ? -V1(c.u[i - 1], L[i - 1], c.m[i - 1], c.m[i], L[i - 1]) : 0) + (i < n ? V1(c.u[i], L[i], c.m[i], c.m[i + 1], 0) : 0); if (r > R[i].max) R[i] = { ...R[i], max: r, c }; R[i].min = Math.min(R[i].min, r); if (-c.m[i] > neg.M) Object.assign(neg, { M: -c.m[i], c, i }); }
  }
  // Déversement : moment supposé uniforme (C1 = 1), prudent. En travée, charge posée sur la semelle haute (C2 = 0,454) ; près des appuis, semelle basse comprimée
  const devers = (l, C2, z) => { const Mcr = mcr(l, S, 1, C2, z), lambda = Math.sqrt(Mc / Mcr), x = reduction(lambda, S); return { l, Mcr, lambda, ...x, MbRd: x.chi * Mc }; }, lmax = Math.max(...L);
  const H = I.haute ? { chi: 1, MbRd: Mc } : devers(lmax, .454, S.h / 2), B = devers(I.Lb > 0 ? Math.min(I.Lb, lmax) : lmax, 0, 0);
  const rive = Math.max(R[0].max, R[n].max), inter = Math.max(...R.slice(1, n).map(r => r.max)), Ar = ame(S, fy, I.la, Math.min(...L), true), Ai = ame(S, fy, I.li, Math.min(...L), false), n1 = neg.M / (S.Wpl * fy * 1000), souleve = Math.min(...R.map(r => r.min));
  const v = (id, a, b, u, r = 1) => ({ id, taux: a / b, a, b, u, r }), V = [v("M", Math.abs(tM.M), tM.r, "kN·m"), v("V", VEd, Vpl, "kN"), v("D", pos.M, H.MbRd, "kN·m"), v("B", neg.M, B.MbRd, "kN·m"), v("R", rive, Ar.FRd, "kN"), v("W", inter, Ai.FRd, "kN"), v("I", inter / Ai.FRd + .8 * n1, 1.4, "")];
  const r = { S, C, g, q, cas, env, pos, neg, R, tM, VEd, Vpl, Mc, H, B, rive, inter, Ar, Ai, n1, souleve, EI, V };
  if (!o.sansFleche) {
    let T = null, A = null; for (const c of cas.slice(0, 2 ** n)) for (const total of [1, 0]) { const u = c.c.map(x => total * g + x * q), m = appuis(L, u); for (let i = 0; i < n; i++) for (const e of env[i]) { const w = fl(u[i], L[i], m[i], m[i + 1], e.x, EI), t = w / L[i], X = total ? T : A; if (!X || t > X.t) { const z = { t, w, i, x: e.x, c }; total ? T = z : A = z; } } }
    Object.assign(r, { T, A }); V.push(v("F", T.w, L[T.i] * 1000 / I.lT, "mm", 0), v("A", A.w, L[A.i] * 1000 / I.lA, "mm", 0));
  }
  qualifier(V, [[C.classe > 3, null, "hors"], [souleve < -1e-9, ["R"], "nonv", "soulevement"]]); return r;
}
export function admissible(I) { const J = { ...I, q: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans }).V, 18); return { resistance: max(true), tout: max(false) }; }
