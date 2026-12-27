// moteur-moise.js — poutre en béton serrée entre deux U d'acier, boulonnés à travers l'âme. Même flèche pour les trois pièces : la charge ajoutée après la pose se partage selon les rigidités.
// Les U ne s'appuient pas sur les murs : l'effort tranchant de la poutre n'est pas soulagé, et les boulons des bouts lui rendent ce que les U ont pris.
// I.U : le profilé. I.R, facultatif : les attaches { db (mm), clb, sb (m), nbout, lit (dessus des barres du bas, m depuis le dessus de la poutre), eclisse, pos, pmax, nuance, X (éclisse, voir moteur-bois.js ; nf et nw à 0 : au choix du site) }. Sans I.R, seuls le partage et les U entiers sont calculés.
// Sources : EN 1992-1-1:2004, 6.2.1 (9), 6.7 et 9.2.5 ; EN 1993-1-8:2005, tableaux 3.1, 3.3 et 3.4 ; équilibre plastique d'un boulon appuyé sur le béton (modèle de Rasmussen, relu dans la thèse EPFL 10391, 5.1.1).
import { GG, GQ, GC, ES, section, diagM, diagV, deformee, maxi } from "./moteur.js";
import { AS, BOULONS, FU, G2, decoupe, eclisse, implanter, trou } from "./moteur-bois.js";
export const EA = 210000, JEU_U = .02, JEU_LIT = .02;                      // EA : EN 1993-1-1, 3.2.6 ; JEU_U : vide laissé sous la dalle ; JEU_LIT : béton laissé entre le trou et les barres du bas (choix du site)
export const FYB = { c46: 240, c56: 300, c68: 480, c88: 640, c109: 900 };  // limite d'élasticité des boulons, tableau 3.1
export const KP = Math.sqrt(3);                                            // 6.7 : la pression se diffuse sur 3 diamètres en travers du boulon, mais pas le long, car le boulon touche la joue ; √(Ac1 / Ac0) = √3, sous la limite de 3
export const gU = I => I.U ? 2 * I.U.G * 9.81 / 1000 : 0;                  // poids des deux U (kN/m)
const sousDalle = I => (I.beff > I.b ? I.hf : 0) + JEU_U, pas5 = (v, f) => f(v * 200 + (f === Math.ceil ? -1e-6 : 1e-6)) / 200;
// U posé le plus bas possible, sans que la file de trous du bas descende dans les barres. Hauteurs depuis le dessus de la poutre (m) ; files hors des congés du U, une rondelle comprise
export function poser(I) {
  const U = I.U, R = I.R; if (!R) return { y0: I.h - U.h };
  const d = R.db / 1000, d0 = trou(R.db) / 1000, m = U.tf + U.r + d, sep = 2.4 * d0, bas = R.lit - JEU_LIT - d0 / 2, y0 = Math.min(I.h - U.h, pas5(bas - m - sep - .005, Math.floor)), a = pas5(y0 + m, Math.ceil), b = pas5(Math.min(y0 + U.h - m, bas), Math.floor);
  return { y0, d, d0, m, sep, limite: bas, haut: a, bas: b, place: b - a };
}
export const loge = I => poser(I).y0 >= sousDalle(I) - 1e-9;
// Boulon traversant, par joue (kN). L'effort entre au milieu de l'âme du U ; le béton pousse à la pression q sur la profondeur V / q, jusqu'à la rotule du boulon : V² / 2q + V e = Mp
export function boulonBeton(R, U, fck, b) {
  const d = R.db, [fub, av] = BOULONS[R.clb], fu = FU[R.nuance], ds = Math.sqrt(4 * AS[d] / Math.PI), fyd = FYB[R.clb] / G2, Mp = fyd * ds ** 3 / 6, q = KP * fck / GC * d, e = U.tw * 500;
  const Fc = Math.min(-q * e + Math.sqrt((q * e) ** 2 + 2 * q * Mp), q * b * 500) / 1000, Fa = av * fub * AS[d] / G2 / 1000, Fp = 2.5 * Math.min(1, fub / fu) * fu * d * U.tw * 1000 / G2 / 1000;
  return { Fc, Fa, Fp, FRd: Math.min(Fc, Fa, Fp), Mp, q, e, fyd, ds };
}
// Rigidité de la poutre et des deux U si rien ne glissait entre eux (collage) : une seule section fissurée. y : hauteur du milieu des U
export function colle(I, r, E, y = poser(I).y0 + I.U.h / 2) {
  const hf = r.te ? r.hf : 0, A = 2 * (I.U.A || I.U.G / 7850 * 1e4) * 1e-4, n = ES / E, m = EA / E, S = x => r.beff * x * x / 2 - (x > hf && hf ? (r.beff - I.b) * (x - hf) ** 2 / 2 : 0) - n * I.As * (I.d - x) - m * A * (y - x);
  let a = 0, b = I.h; for (let i = 0; i < 60; i++) { const x = (a + b) / 2; S(x) < 0 ? a = x : b = x; }
  return E * ((r.beff * a ** 3 - (a > hf && hf ? (r.beff - I.b) * (a - hf) ** 3 : 0)) / 3 + n * I.As * (I.d - a) ** 2 + m * (2 * I.U.I + A * (y - a) ** 2));
}
// r : résultat de la poutre seule, poids des U compris
export function moise(I, r) {
  const U = I.U, n = r.M.length - 1, hs = r.te ? r.hf : 0, EIu = 2 * EA * U.I, raide = E => E * section(I.As, I.d, r.beff, I.b, hs, I.h, ES / E).I2;
  const EIb = raide(r.Ecm), pu = E => EIu / (EIu + E), aj = { u: GQ * r.q, P: r.Q ? [[GQ * r.Q, I.x]] : [], r: [] }, Ma = diagM(I.L, aj, n), Va = Math.max(...diagV(I.L, aj, n).map(Math.abs));
  // Part des U la plus faible pour vérifier la poutre (béton jeune, raide), la plus forte pour vérifier les U (béton flué, souple)
  return { EIu, EIb, p: pu(EIb), Ma: maxi(Ma), Va, M: r.M.map((m, i) => m - pu(EIb) * Ma[i]), pu, raide, F: poser(I) };
}
// r : résultat de la poutre, avec VEd, T (cadres), VRc (béton seul)
export function profils(I, r, m, EIl) {
  const { U, R, L } = I, F = m.F, p = m.pu(EIl), M = p * m.Ma, V = p * m.Va, V_ = [], v = (id, a, b, u) => V_.push({ id, taux: Math.min(99, a / b), a, b, u, r: 1 });
  const dt = R ? F.d0 : 0, yF = R ? Math.max(Math.abs(F.haut - F.y0 - U.h / 2), Math.abs(F.bas - F.y0 - U.h / 2)) : 0, W = R ? U.W * (1 - U.tw * dt * (yF ** 2 + dt * dt / 12) / U.I) : U.W, MRd = 2 * W * U.fy * 1000, VRd = 2 * U.Av * U.fy / Math.sqrt(3) * 1000;      // U percé d'un trou par section, les files étant alternées
  v("U", M, MRd, "kN·m"); v("W", V, VRd, "kN"); const S = { p, EIl, M, V, W, MRd, VRd, bout: V, V: V_, wj: 0 }; if (!R) return S;
  // Boulons, par U : courants, puis des bouts
  const D = decoupe(R, L, U.G), X = R.X, long = D.x.length ? eclisse(U, U.fy, FU[R.nuance], X, 0, 0, 0, 0).long / 1000 : 0, vide = long ? long + .1 : 0, T = implanter(I, R, D, vide), B = boulonBeton(R, U, I.fck, I.b);
  const FB = p * (GQ * r.q * T.large / 2 + (r.Q ? GQ * r.Q / 4 : 0)), Fe = V / 2 / R.nbout; v("lB", FB, B.FRd, "kN"); v("lE", Fe, B.FRd, "kN");      // charge concentrée : entre les deux boulons voisins
  v("lD", Math.max(F.sep, 0) * 1000, Math.max(F.place, .001) * 1000, "mm");
  // Suspentes : aux bouts, les U poussent sur le bas de la poutre ; les cadres proches remontent cet effort, en plus de l'effort tranchant (6.2.1 (9), 9.2.5)
  const c = Math.max(0, I.d - (F.haut + F.bas) / 2), etendue = (R.nbout - 1) * 5 * R.db / 1000, lz = Math.min(c, .06) + etendue + c, Fs = Math.max(1e-3, I.Asw / I.s * lz * r.fyd * 1000), tV = r.VEd > r.VRc ? r.VEd / r.T.VRds : 0;
  V_.push({ id: "lS", taux: Math.min(99, tV + V / Fs), a: V + tV * Fs, b: Fs, u: "kN", r: 1 });
  Object.assign(S, { D, trous_bois: T, B, FB, Fe, lz, Fs, tV, c, vide });
  if (D.x.length) {
    const add = { u: GQ * r.q, P: GQ * r.Q }, ser = { u: r.q, P: r.Q }, x0 = I.x, M1 = (k, z) => k.u * z * (L - z) / 2 + (k.P ? k.P * (z <= x0 ? z * (L - x0) : x0 * (L - z)) / L : 0), V1 = (k, z) => Math.abs(k.u * (L / 2 - z)) + (k.P ? k.P * (z <= x0 ? L - x0 : x0) / L : 0), f = p / 2, q = long / 2, fu = FU[R.nuance];
    let P = null; for (const z of new Set([...D.x, ...D.x.map(z => L - z)])) {      // éclisses en miroir : chaque U est vérifié aux deux places
      const Mx = Math.max(...[...Array.from({ length: 21 }, (_, i) => z + q * (i / 10 - 1)), Math.abs(x0 - z) < q ? x0 : z].map(y => M1(add, Math.min(L, Math.max(0, y))))) * f, Vx = Math.max(V1(add, Math.max(0, z - q)), V1(add, Math.min(L, z + q))) * f, J = eclisse(U, U.fy, fu, X, Mx, Vx, M1(ser, z) * f, V1(ser, z) * f);
      Object.assign(J, { z, M: Mx, V: Vx, taux: Math.max(J.F / J.FRd, J.sig / J.fp, Mx / J.MnRd, J.Fa / J.FaRd, Vx / J.VaRd, J.need / J.avail, J.glisse / J.Fs) }); if (!P || J.taux > P.taux + 1e-9) P = J;
    }
    v("xB", P.F, P.FRd, "kN"); v("xW", P.Fa, P.FaRd, "kN"); v("xP", P.sig, P.fp, "MPa"); v("xV", P.V, P.VaRd, "kN"); v("xN", P.M, P.MnRd, "kN·m"); if (P.Fs < Infinity) v("xS", P.glisse, P.Fs, "kN"); v("xG", P.need, P.avail, "mm");
    S.X = P; if (P.jeu) S.wj = D.x.reduce((s, z) => s + P.theta * z * (L - z) / L, 0) * 1000;
  }
  return S;
}
// Flèche ajoutée partagée : rigidité de la poutre tirée de sa propre flèche ajoutée, fissuration et fluage compris ; wj : flèche due au jeu des trous d'éclisse (mm)
export function fleche(I, r, m) {
  const f = r.f, un = deformee(I.L, diagM(I.L, { u: r.qp.u - r.g, P: r.qp.P, r: [] }), { I1: 1, I2: 1 }, Infinity, 1), haut = maxi(un), EIs = f.ajout > 1e-6 ? haut / f.ajout : Infinity, part = f.ajout > 1e-6 ? EIs / (EIs + m.EIu) : 1, wj = Math.min(m.S?.wj || 0, f.ajout * (1 - part));      // le jeu ne peut pas faire plier plus que sans U
  const h = maxi(un) || 1, w = f.w.map((x, i) => f.w0[i] + (x - f.w0[i]) * part + wj * un[i] / h); return { ...f, w, max: maxi(w), ajout: f.ajout * part + wj, sans: f.max, EIs, part, wj };
}
export const ECLISSE = new Set(["xB", "xW", "xP", "xV", "xN", "xS", "xG"]);
// Nombres de boulons d'éclisse à essayer, du plus petit au plus grand : au moins 3 en ligne par aile et 4 dans l'âme
export function combinaisons(R) {
  const L = []; for (const nf of R.X.nf ? [R.X.nf] : [3, 4, 5, 6]) for (const nw of R.X.nw ? [R.X.nw] : [4, 6, 8, 10, 12]) L.push([nf, nw]);
  return L.sort((a, b) => (R.X.plats === "deux" ? 2 : 1) * (a[0] - b[0]) + a[1] - b[1]);
}
