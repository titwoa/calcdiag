// moteur-portance.js — le sol seul, sous une semelle rectangulaire ou filante : portance (NF P94-261) et tassement (Ménard), avec les formules de moteur-sol.js.
// I : B ≤ L (m ; L = Infinity : filante, efforts en kN par mètre), NG et NQ (kN, poids de la semelle et des terres compris dans NG), psi2 : part de longue durée de NQ, pour le tassement, sol : voir terrain() de sol.js, D profondeur (m)
import { cherche } from "./moteur.js";
import { portance, tassement, GAM } from "./moteur-sol.js";
export function verifier(I, k = 1) {
  const S = I.B * (isFinite(I.L) ? I.L : 1), NQ = I.NQ * k, p = (I.NG + NQ) / S, pu = (1.35 * I.NG + 1.5 * NQ) / S, pqp = (I.NG + I.psi2 * NQ) / S, ter = { ...I.terrain, D: I.D }, G = portance(ter, I.B, I.L, p, pu);
  const s = I.EM ? tassement(pqp - GAM * I.D, I.B, I.L / I.B, I.EM, I.al) : null;
  return { S, p, pu, pqp, NQ, ter, G, V: G.V, w: s && s.c + s.d };
}
export const admissible = I => cherche(k => verifier({ ...I, NQ: 1 }, k).V);
// La plus petite largeur qui passe, à charge égale et à mêmes proportions ; null au-delà de 20 m
export function largeur(I) {
  const f = B => verifier({ ...I, B, L: I.L / I.B * B }).V.every(v => v.taux <= 1); if (!f(20)) return null;
  let lo = .05, hi = 20; for (let i = 0; i < 40; i++) { const m = (lo + hi) / 2; f(m) ? hi = m : lo = m; } return hi;
}
