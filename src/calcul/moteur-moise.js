// moteur-moise.js — poutre en béton serrée entre deux U d'acier, boulonnés à travers l'âme. Même flèche pour les trois pièces : la charge ajoutée après la pose se partage selon les rigidités.
// Les U ne s'appuient pas sur les murs : l'effort tranchant de la poutre n'est pas soulagé, et les boulons des bouts lui rendent ce que les U ont pris.
import { GG, GQ, ES, section, diagM, diagV, deformee, maxi } from "./moteur.js";
export const EA = 210000, JEU_U = .02;                                     // EA : EN 1993-1-1, 3.2.6 ; JEU_U : vide laissé au-dessus et au-dessous du U (choix du site)
export const gU = I => I.U ? 2 * I.U.G * 9.81 / 1000 : 0;                  // poids des deux U (kN/m)
export const loge = I => I.U.h <= I.h - (I.beff > I.b ? I.hf : 0) - JEU_U + 1e-9;
// r : résultat de la poutre seule, poids des U compris
export function moise(I, r) {
  const U = I.U, n = r.M.length - 1, hs = r.te ? r.hf : 0, EIu = 2 * EA * U.I, raide = E => E * section(I.As, I.d, r.beff, I.b, hs, I.h, ES / E).I2;
  const EIb = raide(r.Ecm), pu = E => EIu / (EIu + E), aj = { u: GQ * r.q, P: r.Q ? [[GQ * r.Q, I.x]] : [], r: [] }, Ma = diagM(I.L, aj, n), Va = Math.max(...diagV(I.L, aj, n).map(Math.abs));
  // Part des U la plus faible pour vérifier la poutre (béton jeune, raide), la plus forte pour vérifier les U (béton flué, souple)
  return { EIu, EIb, p: pu(EIb), Ma: maxi(Ma), Va, M: r.M.map((m, i) => m - pu(EIb) * Ma[i]), pu, raide };
}
export function profils(I, m, EIl) {
  const U = I.U, p = m.pu(EIl), M = p * m.Ma, V = p * m.Va, MRd = 2 * U.W * U.fy * 1000, VRd = 2 * U.Av * U.fy / Math.sqrt(3) * 1000;
  return { p, EIl, M, V, MRd, VRd, bout: V, V: [{ id: "U", taux: M / MRd, a: M, b: MRd, u: "kN·m", r: 1 }, { id: "W", taux: V / VRd, a: V, b: VRd, u: "kN", r: 1 }] };
}
// Flèche ajoutée partagée : rigidité de la poutre tirée de sa propre flèche ajoutée, fissuration et fluage compris
export function fleche(I, r, m) {
  const f = r.f, un = deformee(I.L, diagM(I.L, { u: r.qp.u - r.g, P: r.qp.P, r: [] }), { I1: 1, I2: 1 }, Infinity, 1), haut = maxi(un), EIs = f.ajout > 1e-6 ? haut / f.ajout : Infinity, part = f.ajout > 1e-6 ? EIs / (EIs + m.EIu) : 1;
  const w = f.w.map((x, i) => f.w0[i] + (x - f.w0[i]) * part); return { ...f, w, max: maxi(w), ajout: f.ajout * part, sans: f.max, EIs, part };
}
