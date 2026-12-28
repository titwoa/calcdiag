// moteur-longrine.js — profilés d'acier posés en travers d'un plancher à poutrelles, sous les pieds d'une machine : partage de la charge entre les poutrelles.
// Chaque poutrelle est un ressort (EI non fissuré, module instantané : poutrelles raides, donc moins de partage, côté sécurité) ; chaque longrine, une poutre posée dessus, sans attache.
// Une poutrelle qui se décollerait est retirée. Même modèle que fil_rouge.py (renfort R4), étendu à une machine qui n'est pas au milieu de la portée.
import { GG, GQ, appuis, diagM, maxi, deformee, fluage, cherche } from "./moteur.js";
import { E, proprietes, classer, critique, reduction, ame, flexion, pointe } from "./moteur-acier.js";
import { retraitDalle } from "./moteur-poutrelles.js";

const influence = (EI, L, a, x) => { if (x > a) [a, x] = [L - a, L - x]; const b = L - a; return b * x * (L * L - b * b - x * x) / (6 * EI * L); };       // flèche en x pour 1 kN en a
function resoudre(K, F) {                                               // élimination sur une matrice symétrique définie positive ; null si l'ensemble peut basculer
  const n = F.length; for (let i = 0; i < n; i++) { if (K[i][i] < 1e-6) return null; for (let j = i + 1; j < n; j++) { const c = K[j][i] / K[i][i]; if (!c) continue; for (let m = i; m < n; m++) K[j][m] -= c * K[i][m]; F[j] -= c * F[i]; } }
  for (let i = n - 1; i >= 0; i--) { for (let j = i + 1; j < n; j++) F[i] -= K[i][j] * F[j]; F[i] /= K[i][i]; } return F;
}
// files : abscisses des longrines le long des poutrelles (1 ou 2) ; pieds : [[kN, s]] sur chaque longrine ; nervures : abscisses des poutrelles le long de la longrine ; EIl, EIp en kN·m² ; p en kN/m
export function grille({ files, pieds, nervures, Lr, L, EIl, EIp, p }) {
  const mm = x => Math.round(x * 1000) / 1000; Lr = mm(Lr); nervures = nervures.map(mm); pieds = pieds.map(([Q, y]) => [Q, mm(y)]);        // au millimètre : deux nœuds presque confondus fausseraient le calcul
  const s = [...new Set([0, Lr, ...nervures, ...pieds.map(x => x[1])])].sort((a, b) => a - b), m = s.length, nf = files.length, rang = x => s.indexOf(x), dd = (f, i) => 2 * (f * m + i);
  const f = files.map(a => files.map(b => influence(EIp, L, a, b))), actif = files.map(() => nervures.map(() => true)); let u, R;
  for (let tour = 0; tour <= nervures.length * nf; tour++) {
    const K = Array.from({ length: 2 * m * nf }, () => new Float64Array(2 * m * nf)), F = new Float64Array(2 * m * nf);
    for (let a = 0; a < nf; a++) { for (let e = 0; e < m - 1; e++) { const l = s[e + 1] - s[e], k = EIl / l ** 3, d = [dd(a, e), dd(a, e) + 1, dd(a, e + 1), dd(a, e + 1) + 1], ke = [[12, 6 * l, -12, 6 * l], [6 * l, 4 * l * l, -6 * l, 2 * l * l], [-12, -6 * l, 12, -6 * l], [6 * l, 2 * l * l, -6 * l, 4 * l * l]]; for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) K[d[i]][d[j]] += k * ke[i][j]; F[d[0]] += p * l / 2; F[d[1]] += p * l * l / 12; F[d[2]] += p * l / 2; F[d[3]] -= p * l * l / 12; } for (const [Q, y] of pieds) F[dd(a, rang(y))] += Q; }
    const raideur = j => { const v = files.map((_, a) => actif[a][j]); if (nf === 2 && v[0] && v[1]) { const D = f[0][0] * f[1][1] - f[0][1] ** 2; return [[f[1][1] / D, -f[0][1] / D], [-f[0][1] / D, f[0][0] / D]]; } return files.map((_, a) => files.map((_, b) => a === b && v[a] ? 1 / f[a][a] : 0)); };
    const kj = nervures.map((_, j) => raideur(j)); nervures.forEach((y, j) => { const i = rang(y); for (let a = 0; a < nf; a++) for (let b = 0; b < nf; b++) K[dd(a, i)][dd(b, i)] += kj[j][a][b]; });
    u = resoudre(K, F); if (!u) return null;
    R = files.map((_, a) => nervures.map((y, j) => files.reduce((t, _, b) => t + kj[j][a][b] * u[dd(b, rang(y))], 0))); let leve = false;
    R.forEach((l, a) => l.forEach((r, j) => { if (actif[a][j] && r < -1e-9) { actif[a][j] = false; leve = true; } })); if (!leve) break;
  }
  const M = R.map(l => s.map(x => -p * x * x / 2 + nervures.reduce((t, y, j) => t + (y < x ? l[j] * (x - y) : 0), 0) - pieds.reduce((t, [Q, y]) => t + (y < x ? Q * (x - y) : 0), 0)));
  const V = Math.max(...R.map(l => maxi(s.map(x => { const v = plus => -p * x + nervures.reduce((t, y, j) => t + (y < x || plus && y === x ? l[j] : 0), 0) - pieds.reduce((t, [Q, y]) => t + (y < x || plus && y === x ? Q : 0), 0); return Math.max(Math.abs(v(0)), Math.abs(v(1))); }))));
  return { s, R, M, V, Mmax: Math.max(...M.flat().map(Math.abs)) };
}
// I : poutrelles (L, chi, ht, hf, Pm, grev, fck, age, MRdu, Mfic, Mfiqp, I, Vwu, Vcu, Vpu : voir moteur-poutrelles.js), profilé (P, pe, fy), Lr, mode, Q, plat, a (écart des longrines), c (écart des pieds sur une longrine), y, q, psi2
export function verifier(I, k = 1, o = {}) {
  const { L, chi, Lr } = I, Q = I.Q * k, S = proprietes(I.P, I.pe || 0), C = classer(S, I.fy), files = I.mode === "machine" ? [I.y - I.a / 2, I.y + I.a / 2] : [I.y], pieds = I.mode === "pied" ? [[Q, Lr / 2]] : [[Q, Lr / 2 - I.c / 2], [Q, Lr / 2 + I.c / 2]];
  const Ecm = 22000 * ((I.fck + 8) / 10) ** .3, g = I.Pm + I.grev, VRd = Math.min(I.Vwu, I.Vcu, I.Vpu), n = o.pas || 240; let pire = null;
  for (const dec of [0, chi / 2]) {                                     // machine centrée sur une poutrelle, ou entre deux : la plus défavorable est gardée
    const nervures = []; for (let j = -60; j <= 60; j++) { const y = Lr / 2 + dec + j * chi; if (y >= -1e-9 && y <= Lr + 1e-9) nervures.push(Math.min(Lr, Math.max(0, y))); }
    if (nervures.length < 2) return null; const G_ = grille({ files, pieds, nervures, Lr, L, EIl: E * 1000 * S.Iy, EIp: Ecm * 1000 * I.I, p: S.g }); if (!G_) return null;
    const cand = nervures.map((_, j) => j).sort((a, b) => files.reduce((t, _, f) => t + G_.R[f][b] - G_.R[f][a], 0)).slice(0, 2);
    for (const j of cand) {
      const cas = (gg, cq, cQ) => ({ u: (gg * g + cq * I.q) * chi, P: files.map((x, f) => [cQ * G_.R[f][j], x]), r: [] }), elu = cas(GG, GQ, GQ), M = diagM(L, elu, n), MEd = pointe(L, elu, M), VEd = maxi(appuis(L, elu)), [Mser, Mqp] = [cas(1, 1, 1), cas(1, I.psi2, 1)].map(k => pointe(L, k, diagM(L, k, n)));
      const V = [{ id: "M", taux: MEd / I.MRdu, a: MEd, b: I.MRdu, u: "kN·m" }, { id: "V", taux: VEd / VRd, a: VEd, b: VRd, u: "kN" }, { id: "S", taux: Mser / I.Mfic, a: Mser, b: I.Mfic, u: "kN·m" }, { id: "P", taux: Mqp / I.Mfiqp, a: Mqp, b: I.Mfiqp, u: "kN·m" }].map(v => ({ ...v, r: 1, ou: "poutrelle" })), t = maxi(V.map(v => v.taux));
      if (!pire || t > pire.t) pire = { t, V, dec, j, nervures, G: G_, elu, els: cas(1, 1, 1), vide: cas(0, I.psi2, 1), M, MEd, VEd, Mser, Mqp, R: files.map((_, f) => G_.R[f][j]) };
    }
  }
  const V = pire.V, ML = GQ * pire.G.Mmax, VL = GQ * pire.G.V, Vpl = S.Av * I.fy * 1000 / Math.sqrt(3), Mc = flexion(S, I.fy, C.classe, VL, Vpl), Mcr = critique(Lr, S, new Array(121).fill(1), [], 0, 0), red = reduction(Math.sqrt(Mc / Mcr), S), W = ame(S, I.fy, I.plat, Lr, Lr / 2 - (I.mode === "pied" ? 0 : I.c / 2) < S.hw);
  V.push(...[{ id: "H", taux: ML / (red.chi * Mc), a: ML, b: red.chi * Mc, u: "kN·m" }, { id: "C", taux: VL / Vpl, a: VL, b: Vpl, u: "kN" }, { id: "W", taux: GQ * Q / W.FRd, a: GQ * Q, b: W.FRd, u: "kN" }].map(v => ({ ...v, r: 1, ou: "longrine" })));
  const r = { ...pire, V, S, C, files, pieds, Q, g, VRd, Ecm, ML, VL, Vpl, Mc, Mcr, red, W, contact: pire.G.R.reduce((t, l) => Math.max(t, l.filter(x => x > 1e-6).length), 0) };
  if (!o.sansFleche) { const phi = fluage(I.fck, Math.max(2 * I.hf * 1000, 100), 50, I.age * 365), ret = retraitDalle(I), w = deformee(L, diagM(L, pire.vide), { I1: I.I, I2: I.I, k1: ret.c }, Infinity, Ecm / (1 + phi)), wmax = maxi(w), lim = 2 * L; Object.assign(r, { phi, ret, w, wmax, lim }); V.splice(4, 0, { id: "F", taux: wmax / lim, a: wmax, b: lim, u: "mm", r: 0, ou: "poutrelle" }); }
  return r;
}
export function admissible(I) { const J = { ...I, Q: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, pas: 120 }).V, 18); return { resistance: max(true), tout: max(false) }; }
// Taux des poutrelles selon la longueur des longrines
export const selonLongueur = (I, longueurs) => longueurs.map(Lr => { const r = verifier({ ...I, Lr }, 1, { pas: 120 }); return { Lr, taux: r && maxi(r.V.filter(v => v.ou === "poutrelle").map(v => v.taux)), n: r?.contact }; });
