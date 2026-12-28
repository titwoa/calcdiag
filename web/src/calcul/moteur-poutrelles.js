// moteur-poutrelles.js — plancher à poutrelles et entrevous : une nervure sur deux appuis, résistances lues dans le DTA.
// Mêmes formules que fil_rouge.zone_c et etats_ac.nervure, plus le contrôle de Mfi,qp.
import { GG, GQ, N, appuis, diagM, maxi, deformee, poinconnement, fluage, retraitRestant, cherche } from "./moteur.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";

// Courbure due au retrait encore à venir de la dalle de compression, que la poutrelle, plus ancienne, empêche de se raccourcir. Le fabricant ne donne que l'inertie I : le centre de gravité est celui d'une section en T (dalle χ × hf, âme) de même inertie.
export function retraitDalle(I) {
  const At = I.chi * I.hf, bas = I.ht - I.hf, te = b => { const A = b * bas, x = (At * I.hf / 2 + A * (I.hf + I.ht) / 2) / (At + A); return { b, x, I: I.chi * I.hf ** 3 / 12 + At * (x - I.hf / 2) ** 2 + b * bas ** 3 / 12 + A * ((I.hf + I.ht) / 2 - x) ** 2 }; };
  let lo = 0, hi = I.chi; for (let i = 0; i < 50; i++) { const m = (lo + hi) / 2; te(m).I < I.I ? lo = m : hi = m; }
  const T = te(hi), e = T.x - I.hf / 2, eps = retraitRestant(I.fck, Math.max(2 * I.hf * 1000, 100), I.age * 365), c = eps * At * e / I.I;
  return { eps, e, b: T.b, c, w: c * I.L ** 2 / 8 * 1000 };
}

// I : L, chi, ht, hf, plat, a, c, lx, ly, y, dt en m ; I en m⁴ ; As, As2 (l'autre sens) en m²/m ; kN, kN·m par nervure ; k : multiplicateur de la charge étudiée
// o.n : nombre de nervures qui se partagent toute la machine (répartiteur parfaitement rigide)
export function verifier(I, k = 1, o = {}) {
  const { L, chi } = I, ponctuel = ["machine", "pied", "essieu"].includes(I.mode), ilot = I.mode === "ilot", n = o.pas || N;
  const q = I.mode === "repartie" ? I.q * k : I.q, Q = I.Q * k, qs = I.qs * k, g = I.Pm + I.grev, psi = ponctuel ? 1 : I.psi2;
  const pieds = I.mode === "essieu" ? I.fy : I.mode === "machine" ? [I.y - I.a / 2, I.y + I.a / 2] : I.mode === "pied" ? [I.y] : [];
  const files = I.mode === "machine" || I.deux ? 2 : 1, parNervure = o.n ? files / o.n : files === 2 && I.c < chi ? 2 : 1;   // deux files plus proches que l'entraxe : même poutrelle
  const a = Math.max(0, I.y - I.lx / 2), b = Math.min(L, I.y + I.lx / 2), larg = Math.min(I.ly, chi);
  const cas = (gg, cq, cQ) => ({ u: (gg * g + (ilot ? 0 : cq * q)) * chi, P: pieds.map(x => [cQ * Q * parNervure, x]),
    r: ilot ? [[cQ * qs * larg + cq * q * (chi - larg), a, b], [cq * q * chi, 0, a], [cq * q * chi, b, L]].filter(z => z[2] > z[1] && z[0] > 0) : [] });
  const elu = cas(GG, GQ, GQ), els = cas(1, 1, 1), qp = cas(1, I.psi2, psi), vide = cas(0, I.psi2, psi);
  const M = diagM(L, elu, n), MEd = maxi(M), VEd = maxi(appuis(L, elu)), Mser = maxi(diagM(L, els, n)), Mqp = maxi(diagM(L, qp, n)), VRd = Math.min(I.Vwu, I.Vcu, I.Vpu);
  const phi = fluage(I.fck, Math.max(2 * I.hf * 1000, 100), 50, I.age * 365), Ecm = 22000 * ((I.fck + 8) / 10) ** 0.3, lim = L * 2;
  const po = ponctuel ? poinconnement(GQ * Q, I.plat, I.dt, I.As / I.dt, (I.As2 ?? I.As) / I.dt, I.fck) : null;
  const V = [
    { id: "M", taux: MEd / I.MRdu, a: MEd, b: I.MRdu, u: "kN·m", r: 1 },
    { id: "V", taux: VEd / VRd, a: VEd, b: VRd, u: "kN", r: 1 },
    { id: "S", taux: Mser / I.Mfic, a: Mser, b: I.Mfic, u: "kN·m", r: 1 },
    { id: "P", taux: Mqp / I.Mfiqp, a: Mqp, b: I.Mfiqp, u: "kN·m", r: 1 },
    ...(po && !o.n ? [{ id: "T", taux: po.taux, a: po.vEd, b: po.vRd, u: "MPa", r: 1 }] : [])];
  if (I.mode === "repartie" && !o.mobile && !o.n) {                      // charges mobiles : essieu en travers des poutrelles ou dans leur sens, et Qk seule
    const calcul = (Q, plat, q, fy, voie) => verifier({ ...I, mode: "essieu", Q, plat, q, fy, deux: !!voie, c: voie }, 1, { sansFleche: true, pas: 120, mobile: true }).V, ids = ["M", "V", "S", "T"];
    if (I.chariot) { const Q = I.chariot.phi * I.chariot.axe / 2, v = Math.min(I.chariot.voie, L - ROUE), deux = y => [y - v / 2, y + v / 2]; V.push(...resume("h", [...[L / 2, ROUE / 2].map(y => calcul(Q, ROUE, q, [y], I.chariot.voie)), ...[L / 2, L / 2 + v / 4, (v + ROUE) / 2].map(y => calcul(Q, ROUE, q, deux(y)))], ids)); }
    if (I.Qk > 0 && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(y => calcul(I.Qk, CARRE, 0, [y])), ids));
  }
  let w = null, wmax = 0; const ret = retraitDalle(I);
  if (!o.sansFleche) {
    w = deformee(L, diagM(L, vide), { I1: I.I, I2: I.I, k1: ret.c }, Infinity, Ecm / (1 + phi)); wmax = maxi(w);
    V.push({ id: "F", taux: wmax / lim, a: wmax, b: lim, u: "mm", r: 0 });
  }
  return { V, g, q, Q, qs, pieds, parNervure, larg, elu, els, qp, vide, M, MEd, VEd, Mser, Mqp, VRd, phi, Ecm, w, wmax, ret, lim, po, ilot, a, b };
}
export function admissible(I) {
  const cle = { repartie: "q", machine: "Q", pied: "Q", ilot: "qs" }[I.mode], J = { ...I, [cle]: 1 };
  const max = sans => cherche(k => verifier(J, k, { sansFleche: sans, pas: 240, sansQk: true }).V);
  return { resistance: max(true), tout: max(false) };
}
// Taux le plus élevé (résistance et service) si n nervures se partagent également la machine ; ids : critères comptés
export const partage = (I, n, ids = "MVSP") => maxi(verifier(I, 1, { n, sansFleche: true }).V.filter(v => ids.includes(v.id)).map(v => v.taux));
