// moteur-assemblage.js — assemblages d'acier : plats boulonnés tendus, bout de poutre attaché par un plat soudé et boulonné sur l'âme (« fin plate »), cordons de soudure.
// Sources : SCI-BCSA P358 (2014), chapitre 5, pour le bout de poutre ; EN 1993-1-8:2005 (tableaux 3.1, 3.3, 3.4 et 4.1 ; 3.6.1, 3.7, 3.8, 3.10.2, 3.12, 4.5) ; EN 1993-1-1:2005 (6.2.3, 6.2.5, 6.2.6). Unités : kN ; cotes en mm ; contraintes en MPa. γM0 = 1,0 ; γM2 = 1,25.
import { GG, GQ, cherche } from "./moteur.js";
import { AS, BOULONS, FU, trou } from "./moteur-bois.js";
import { limite } from "./moteur-acier.js";

export const G2 = 1.25, BETAW = { S235: .8, S275: .85, S355: .9 }, R3 = Math.sqrt(3);
export const cisaillement = (cl, d) => { const [fub, av] = BOULONS[cl]; return av * fub * AS[d] / G2 / 1000; };                       // tableau 3.4, filetage dans le plan de cisaillement
// Pression diamétrale (tableau 3.4) : e et p dans le sens de l'effort, eb et pb en travers ; p ou pb nuls : une seule file
export const pression = (cl, d, t, fu, e, p, eb, pb) => { const d0 = trou(d), ad = Math.min(1, BOULONS[cl][0] / fu, e / (3 * d0), p ? p / (3 * d0) - .25 : 9), k1 = Math.min(2.5, 2.8 * eb / d0 - 1.7, pb ? 1.4 * pb / d0 - 1.7 : 9); return Math.max(0, k1) * Math.max(0, ad) * fu * d * t / G2 / 1000; };
const v = (id, a, b, u = "kN") => ({ id, taux: b > 0 ? a / b : 99, a, b, u, r: 1 });
// Distances minimales (tableau 3.3) : la plus défavorable, [demandée, réelle]
const pinces = l => l.filter(x => x[1]).reduce((a, b) => b[0] / b[1] > a[0] / a[1] ? b : a);
// I : genre, G, Q (kN), cl, d, nuance
//   traction : bl, t1 (plat), t2 (couvre-joints, ensemble), plans (1, 2), n1 (en ligne), n2 (files), e1, p1, e2, p2
//   about : z (soudure à l'axe des boulons), n1 (par file verticale), n2 (files, 1 ou 2), e1, p1, e2, p2, hp, tp (plat), tw, hb (âme et hauteur de la poutre), jeu (du bout de la poutre à la soudure), e1b (du haut de l'âme au premier trou ; e1 par défaut), a (gorge)
//   soudure : l (longueur d'un cordon), a, nc (cordons)
// Déversement d'un plat long, première file à plus de tp / 0,15 (P358, contrôle 3 et tableau 5.2 : α = 0,76 ; 0,6 pour un moment en triangle)
export const deverse = (zp, hp, tp, fy) => { const l = 2.8 / (93.9 * Math.sqrt(235 / fy)) * Math.sqrt(zp * hp / (1.5 * tp * tp)), p = .5 * (1 + .76 * (l - .2) + l * l), chi = Math.min(1, 1 / (p + Math.sqrt(Math.max(0, p * p - l * l)))); return { long: zp > tp / .15, l, chi, k: zp > tp / .15 ? Math.min(1, chi / .6) : 1 }; };
export function verifier(I, k = 1) {
  const N = GG * I.G + GQ * I.Q * k, fu = FU[I.nuance], fy = t => limite(I.nuance, t / 1000), fw = fu / (R3 * BETAW[I.nuance] * G2), V = [], r = { N, fu, fw, V };
  if (I.genre === "soudure") {
    const lef = I.l - 2 * I.a, Rd = I.nc * Math.max(0, lef) * I.a * fw / 1000; Object.assign(r, { lef, Rd }); V.push(v("S", N, Rd), v("L", Math.max(30, 6 * I.a), lef, "mm"), v("Z", 3, I.a, "mm")); return r;
  }
  const d0 = trou(I.d), n = I.n1 * I.n2, p1 = I.n1 > 1 ? I.p1 : 0, p2 = I.n2 > 1 ? I.p2 : 0, Fv1 = cisaillement(I.cl, I.d); Object.assign(r, { d0, n, Fv1 });
  if (I.genre === "traction") {
    const t = Math.min(I.t1, I.t2), f = fy(t), Lj = (I.n1 - 1) * I.p1, bl = Math.min(1, Math.max(.75, 1 - (Lj - 15 * I.d) / (200 * I.d))), Fv = I.plans * Fv1 * bl, Fb0 = pression(I.cl, I.d, t, fu, I.e1, p1, I.e2, p2), Fb = I.plans === 1 && I.n1 === 1 ? Math.min(Fb0, 1.5 * fu * I.d * t / G2 / 1000) : Fb0;
    const A = I.bl * t, An = (I.bl - I.n2 * d0) * t, Npl = A * f / 1000, Nu = .9 * An * fu / G2 / 1000, Anv = (I.n2 > 1 ? 2 : 1) * (Lj + I.e1 - (I.n1 - .5) * d0) * t, Ant = I.n2 > 1 ? (I.n2 - 1) * (I.p2 - d0) * t : (I.e2 - d0 / 2) * t, Bl = ((I.n2 > 1 ? 1 : .5) * fu * Ant / G2 + f * Anv / R3) / 1000, G = pinces([[1.2 * d0, I.e1], [2.2 * d0, p1], [1.2 * d0, I.e2], [2.4 * d0, p2]]);
    Object.assign(r, { t, f, Lj, bl, Fv, Fb, A, An, Npl, Nu, Anv, Ant, Bl, F: N / n, ductile: Npl <= Nu }); V.push(v("F", N / n, Fv), v("P", N / n, Fb), v("A", N, Npl), v("N", N, Nu), v("K", N, Bl), v("G", G[0], G[1], "mm")); return r;
  }
  // Bout de poutre : le plat est encastré dans le porteur, les boulons reprennent V et V z ; effort de chaque boulon par l'élasticité
  const M = N * I.z, ys = Array.from({ length: I.n1 }, (_, i) => (i - (I.n1 - 1) / 2) * I.p1), xs = Array.from({ length: I.n2 }, (_, i) => (i - (I.n2 - 1) / 2) * I.p2), J = xs.length * ys.reduce((s, y) => s + y * y, 0) + ys.length * xs.reduce((s, x) => s + x * x, 0), Fx = J ? M * ys.at(-1) / J : 0, Fz = N / n + (J ? M * xs.at(-1) / J : 0), F = J ? Math.hypot(Fx, Fz) : 99 * Fv1;
  // Pression dans les trous du plat, puis de l'âme : les deux composantes se combinent (P358, contrôle 2)
  const zp = I.z - (I.n2 - 1) * I.p2 / 2, e2b = zp - I.jeu, e1b = I.e1b ?? I.e1, trous = [[I.tp, I.e1, I.e2], [I.tw, e1b, e2b]].map(([t, e, eb]) => { const z = pression(I.cl, I.d, t, fu, e, p1, eb, p2), x = pression(I.cl, I.d, t, fu, eb, p2, e, p1); return { x, z, taux: z > 0 && x > 0 ? Math.hypot(Fx / x, Fz / z) : 99 }; }), ame = trous[1].taux > trous[0].taux, Fbx = trous[+ame].x, Fbz = trous[+ame].z, tauxP = trous[+ame].taux, f = fy(I.tp), dv = deverse(zp, I.hp, I.tp, f), Avb = .9 * I.hb * I.tw, VbRd = Math.min(Avb * fy(I.tw), (Avb - I.n1 * d0 * I.tw) * fu / G2) / R3 / 1000, Av = I.hp * I.tp, VgRd = Av / 1.27 * f / R3 / 1000, Avn = I.tp * (I.hp - I.n1 * d0), VnRd = Avn * fu / R3 / G2 / 1000, bras = I.z, W = I.tp * I.hp ** 2 / 6, sig = N * bras / W * 1000;
  const tb = Math.min(I.tp, I.tw), fb = fy(tb), Anv = tb * ((I.n1 - 1) * I.p1 + I.e1 - (I.n1 - .5) * d0), Ant = tb * ((I.n2 - 1) * I.p2 + I.e2 - (I.n2 - .5) * d0), Bl = (.5 * fu * Ant / G2 + fb * Anv / R3) / 1000, lw = I.hp - 2 * I.a, wz = N / (2 * lw), wx = M / (2 * lw * lw / 6), w = Math.hypot(wz, wx) * 1000 / I.a, G = pinces([[1.2 * d0, I.e1], [2.2 * d0, p1], [1.2 * d0, Math.min(I.e2, e2b)], [2.4 * d0, p2]]), haut = 2 * I.e1 + (I.n1 - 1) * I.p1;
  Object.assign(r, { trous, ame, tauxP, zp, e2b, dv, Avb, VbRd, M, J, Fx, Fz, F, Fbx, Fbz, f, Av, VgRd, Avn, VnRd, W, sig, tb, Anv, Ant, Bl, lw, wz, wx, w, haut });
  V.push(v("F", F, Fv1), v("P", F, F / tauxP), v("Vg", N, VgRd), v("Vn", N, VnRd), v("Vb", N, VbRd), v("Mp", sig, f * dv.k, "MPa"), v("K", N, Bl), v("S", w, fw, "MPa"), v("G", G[0], G[1], "mm")); return r;
}
// Ce qui empêche le bout de poutre de tourner sans rien casser (P358, 5.3 et contrôle 8)
export const rotation = (I, r) => { const S = I.nuance === "S355"; return [Math.min(I.tp, I.tw) > (S ? .42 : .5) * I.d && "rot_epais", Math.min(I.e1, I.e2, r.e2b) < 2 * I.d && "rot_bords", I.hp < .6 * I.hb && "rot_haut", I.a < (S ? .6 : .5) * I.tp - .01 && "rot_gorge", I.cl !== "c88" && "rot_classe"].filter(Boolean); };
export const admissible = I => cherche(k => verifier({ ...I, Q: 1 }, k).V);
