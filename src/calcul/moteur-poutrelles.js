// moteur-poutrelles.js — plancher à poutrelles et entrevous : une nervure sur deux appuis, résistances lues dans le DTA.
// Mêmes formules que fil_rouge.zone_c et etats_ac.nervure, plus le contrôle de Mfi,qp.
import { GG, GQ, N, appuis, diagM, maxi, deformee, poinconnement, fluage, cherche } from "./moteur.js";

// I : L, chi, ht, hf, plat, a, c, lx, ly, y, dt en m ; I en m⁴ ; As, As2 (l'autre sens) en m²/m ; kN, kN·m par nervure ; k : multiplicateur de la charge étudiée
// o.n : nombre de nervures qui se partagent toute la machine (répartiteur parfaitement rigide)
export function verifier(I, k = 1, o = {}) {
  const { L, chi } = I, ponctuel = I.mode === "machine" || I.mode === "pied", ilot = I.mode === "ilot", n = o.pas || N;
  const q = I.mode === "repartie" ? I.q * k : I.q, Q = I.Q * k, qs = I.qs * k, g = I.Pm + I.grev, psi = ponctuel ? 1 : I.psi2;
  const pieds = I.mode === "machine" ? [I.y - I.a / 2, I.y + I.a / 2] : I.mode === "pied" ? [I.y] : [];
  const files = I.mode === "machine" ? 2 : 1, parNervure = o.n ? files / o.n : files === 2 && I.c < chi ? 2 : 1;   // deux files plus proches que l'entraxe : même poutrelle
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
  let w = null, wmax = 0;
  if (!o.sansFleche) {
    w = deformee(L, diagM(L, vide), { I1: I.I, I2: I.I }, Infinity, Ecm / (1 + phi)); wmax = maxi(w);
    V.push({ id: "F", taux: wmax / lim, a: wmax, b: lim, u: "mm", r: 0 });
  }
  return { V, g, q, Q, qs, pieds, parNervure, larg, elu, els, qp, vide, M, MEd, VEd, Mser, Mqp, VRd, phi, Ecm, w, wmax, lim, po, ilot, a, b };
}
export function admissible(I) {
  const cle = { repartie: "q", machine: "Q", pied: "Q", ilot: "qs" }[I.mode], J = { ...I, [cle]: 1 };
  const max = sans => cherche(k => verifier(J, k, { sansFleche: sans, pas: 240 }).V);
  return { resistance: max(true), tout: max(false) };
}
// Taux le plus élevé (résistance et service) si n nervures se partagent également la machine ; ids : critères comptés
export const partage = (I, n, ids = "MVSP") => maxi(verifier(I, 1, { n, sansFleche: true }).V.filter(v => ids.includes(v.id)).map(v => v.taux));
