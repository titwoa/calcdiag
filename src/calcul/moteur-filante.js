// moteur-filante.js — semelle filante sous un mur, pour 1 m de long : sol, bielles ou console, béton non armé, charge décalée.
import { longueur, qualifier, FCK_MIN, lisses, GC, GS, GG, GQ, flexionTe, tranchantSans, cherche } from "./moteur.js";
import { portance, betonSeul } from "./moteur-sol.js";
import { enfoncement, mini, nappes } from "./moteur-semelle.js";

// Charge concentrée P sur le mur : elle descend entre deux droites partant des bords de son appui a, jusqu'à la semelle, à la hauteur H dessous. Mur armé : 30° sur la verticale (le DTU 23.1, 4.2.2.4, admet la pente 2/3, soit 33,7°) ; sans armatures : pente 1/3 (18,4°).
// Au bout du mur, la longueur chargée reste centrée sur la charge : deux fois la distance c au bout le plus proche, au plus.
// I : P = { G, Q (kN), a, H, c, L (m), mur } si une charge concentrée s'ajoute ; B, t (mur), h, d, ht, ex (décalage de la charge), L (longueur) en m ; As en m²/m ; NG, NQ en kN/m ; terrain ou sol, comme la semelle isolée ; nue : sans aciers
export function verifier(I, k = 1) {
  const fcd = I.fck / GC, fyd = I.fyk / GS, Ld = I.P ? longueur(I.P) : 1, NG = I.NG + (I.P ? I.P.G / Ld : 0), NQ = I.NQ * k + (I.P ? I.P.Q / Ld : 0), NEd = GG * NG + GQ * NQ, Nser = NG + NQ, pp = 25 * I.B * I.h, terre = I.gt * (I.B - I.t) * I.ht;
  const W = pp + terre, ec = (N, w) => I.ex * N / (N + w), e = ec(Nser, W), eu = ec(NEd, GG * W), ie = Math.max(.01, 1 - 2 * e / I.B), ieu = Math.max(.01, 1 - 2 * eu / I.B);
  const p = (Nser + W) / I.B, pu = (NEd + GG * W) / I.B, ter = { D: I.h + I.ht, ...(I.terrain || { methode: "etude", qadm: I.sol }) }, G = portance(ter, I.B, Infinity, p, pu, ie, ieu);
  // Mur décalé : le poids de la semelle et des terres recentre la charge ; à l'ELU il est aussi compté à 1,0 (EN 1990, tableau A1.2 (B)), et la plus sévère des deux vérifications est gardée
  let fav = null; if (I.ex > 0) { const eu1 = ec(NEd, W), i1 = Math.max(.01, 1 - 2 * eu1 / I.B), G1 = portance(ter, I.B, Infinity, p, (NEd + W) / I.B, ie, i1), a = G.V.findIndex(v => v.id === "U"); if (a >= 0 && G1.V[a].taux > G.V[a].taux) { G.V[a] = G1.V[a]; G.ieu = i1; fav = { eu: eu1, ieu: i1, pu: (NEd + W) / I.B }; } }
  // Débord : moitié de ce qui dépasse, plus le décalage ; pression du sol due au mur, sur la largeur utile
  const deb = (I.B - I.t) / 2, iN = Math.max(.01, 1 - 2 * I.ex / I.B), pd = NEd / (I.B * iN), rigide = I.d >= deb / 2, Td = pd * I.B * (I.B - I.t) / (8 * I.d), Rd = I.As * fyd * 1000;
  const V = [...G.V]; let C = null, M = null, T = null;
  if (I.ex > 0) V.push({ id: "E", taux: .5 / ie, a: 2 * e / I.B, b: .5, u: "", r: 1 });                                     // ELS caractéristique : 1 − 2e/B ≥ 1/2 (tableau 9)
  if (I.nue) V.push({ id: "C", ...(C = betonSeul(deb, I.h, pd, I.fck)) });
  else if (rigide) V.push({ id: "X", taux: Td / Rd, a: Td, b: Rd, u: "kN/m", r: 1 });
  else {                                                                                                                     // semelle mince : console encastrée à 0,15 t dans le mur, tranchant à d du mur
    const l = deb + .15 * I.t, R = flexionTe(I.As, I.d, 1, 1, I.h, fcd, fyd), v = tranchantSans(I.As, 1, I.d, I.fck), VEd = pd * Math.max(0, deb - I.d); M = { MEd: pd * l * l / 2, l, R }; T = { VEd, v };
    V.push({ id: "M", taux: M.MEd / R.MRd, a: M.MEd, b: R.MRd, u: "kN·m/m", r: 1 }, { id: "V", taux: VEd / v.VRd, a: VEd, b: v.VRd, u: "kN/m", r: 1 });
  }
  qualifier(V, [[I.fck < FCK_MIN, ["C", "X", "M", "V"], "hors", "beton"], [M && !M.R.plast, ["M"], "hors"], [lisses(I), ["X", "M", "V"], "nonv", I.barre]]);
  return { V, fav, fcd, fyd, Ld: I.P ? Ld : 0, NG, NQ, NEd, Nser, pp, terre, p, pu: fav?.pu ?? pu, pd, e, ie, ieu: fav?.ieu ?? ieu, deb, rigide, Td, Rd, C, M, T, G, ter, ...enfoncement(I, ter, I.B, Math.max(1, I.L / I.B), (NG + (I.psi2 ?? 1) * NQ + W) / I.B, (I.N0 || 0) > 0 ? (I.N0 + W) / I.B : 0) };
}
export const admissible = I => cherche(k => verifier({ ...I, NQ: 1 }, k).V);
// Aciers en travers nécessaires sous la charge étudiée (m²/m) : bielles si la semelle est épaisse, sinon flexion et tranchant du débord. calcul : null si le débord ne tient avec aucune quantité d'acier. repart : barres le long du mur, 20 % des aciers en travers (9.3.1.1 (2))
export function armatures(I, r) {
  if (I.nue) return null;
  const t = As => Math.max(...verifier({ ...I, As }).V.filter(v => "XMV".includes(v.id)).map(v => v.taux)), min = mini(I, I.d); let a = 1e-9, b = .04 * I.d, calcul = null;
  if (t(b) <= 1) { for (let i = 0; i < 60; i++) { const m = (a + b) / 2; t(m) > 1 ? a = m : b = m; } calcul = b; }
  const requis = calcul === null ? null : Math.max(calcul, min); return { calcul, min, requis, repart: requis === null ? null : .2 * requis, choix: requis === null ? [] : nappes(requis, I.h) };
}
// Largeur que le sol demande sous la charge étudiée, décalage du mur gardé ; arrondie aux 5 cm supérieurs
export function largeur(I) {
  const t = B => Math.max(...verifier({ ...I, B }).V.filter(v => "SUE".includes(v.id)).map(v => v.taux)); let a = I.t + 2 * I.ex, b = 20;
  if (t(b) > 1) return null; if (t(a) <= 1) b = a; else for (let i = 0; i < 50; i++) { const m = (a + b) / 2; t(m) > 1 ? a = m : b = m; }
  let B = Math.ceil(b * 20 - 1e-6) / 20; for (let i = 0; i < 40 && t(B) > 1; i++) B += .05; return { B0: b, B };
}
