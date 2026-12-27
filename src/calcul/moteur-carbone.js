// moteur-carbone.js — poutre renforcée par des plats de carbone collés dessous (flexion) et des bandes de tissu en U (effort tranchant).
// D'après les avis techniques 3.3/20-1021_V3 (plats) et 3.3/19-1005_V3 (tissus), méthode « TR55, Eurocode 2 ». Unités : m, kN, MPa ; contraintes et modules multipliés par 1000 dans les forces.
import { GC, GS, GG, GQ, ES, section, fluage, diagM, reprise, maxi, appuis } from "./moteur.js";
const GE = 1.1, GM = 1.05, GEPS = 1.25, GMT = 1.2;                          // coefficients partiels : module, procédé des plats, déformation, procédé des tissus
export const PLATS = { non: null, p50: { bf: .05, t: .0012 }, p80: { bf: .08, t: .0012 }, p100: { bf: .1, t: .0012 }, p120: { bf: .12, t: .0014 }, p150: { bf: .15, t: .0012 } };
export const BANDES = { non: null, w230: { t: .13e-3 }, w300: { t: .167e-3 } };
const PLAT = { Ed: 165000 / (GE * GM), eps: .0176 / (GEPS * GM), fd: 2900 / (GE * GEPS * GM * GM) }, TISSU = { Ed: 220000 / (GE * GMT), eps: .0156 / (GEPS * GMT) };
export const LIBRE = .005, COUVRE = .5, EPS_MAX = .008, FTK_MIN = 1.5;        // LIBRE : vide entre deux plats (2.4.2.3) ; COUVRE : prolongement minimal (2.3.7.3.7)
export const fctk = fck => .7 * .3 * fck ** (2 / 3);
export const largeurs = I => I.carb.n * I.carb.bf + (I.carb.n - 1) * LIBRE + 2 * (I.enr || .02) <= I.b + 1e-9;                  // au bord de la poutre, au moins l'enrobage des aciers

// Béton : F1 = ∫σ dε, F2 = ∫σ ε dε, de 0 à e. Parabole-rectangle (3.1.7 (1)) à l'ELU, droite de module E en service
const EC2 = .002, ECU = .0035;
const ultime = f => ({ F1: e => e < EC2 ? f * (e * e / EC2 - e ** 3 / (3 * EC2 ** 2)) : f * (e - EC2 / 3), F2: e => e < EC2 ? f * (2 * e ** 3 / (3 * EC2) - e ** 4 / (4 * EC2 ** 2)) : f * (e * e / 2 - EC2 ** 2 / 12) });
const elastique = E => ({ F1: e => E * e * e / 2, F2: e => E * e ** 3 / 3 });
const zero = (f, a, b) => { for (let i = 0; i < 60; i++) { const m = (a + b) / 2; f(m) < 0 ? a = m : b = m; } return (a + b) / 2; };
// Section plane, courbure k(x), axe neutre x : g = { b, beff, hf, h, d, As, Af, ei }
function solveur(g, beton, fyd) {
  const etat = (x, k) => {
    const e = k * x, eh = g.beff > g.b ? Math.max(0, k * (x - g.hf)) : 0, es = k * (g.d - x), ef = Math.max(0, k * (g.h - x) - g.ei);
    const Fc = 1000 * (g.beff * beton.F1(e) - (g.beff - g.b) * beton.F1(eh)) / k, Mc = 1000 * (g.beff * beton.F2(e) - (g.beff - g.b) * beton.F2(eh)) / k ** 2;
    const ss = Math.max(-fyd, Math.min(fyd, ES * es)), sf = PLAT.Ed * ef, Fs = 1000 * g.As * ss, Ff = 1000 * g.Af * sf;
    return { x, k, ec: e, es, ef, ss, sf, Fc, Fs, Ff, N: Fc - Fs - Ff, M: Mc + Fs * (g.d - x) + Ff * (g.h - x) };
  };
  const equilibre = loi => { const x = zero(x => etat(x, loi(x)).N, g.h * 1e-4, g.h * .9999); return etat(x, loi(x)); };
  const pour = (M, kmax) => { const k = zero(k => equilibre(() => k).M - M, kmax * 1e-6, kmax); return equilibre(() => k); };
  return { equilibre, pour };
}
// I : données de la poutre ; I.carb { bf, t, n, x0 }. r : résultat de la poutre seule
export function flexion(I, r) {
  const c = I.carb, Af = c.n * c.bf * c.t, te = r.te, hs = te ? r.hf : 0, L = I.L, ft = fctk(I.fck), N1 = r.M.length - 1;
  const perim = r.beff + (te ? r.beff - I.b : 0) + 2 * (I.h - r.hf) + (te ? 0 : I.b), phi = fluage(I.fck, 2 * (r.beff * r.hf + I.b * (I.h - r.hf)) / perim * 1000), Elong = r.Ecm / (1 + phi);
  const moment = (g, q, P) => maxi(reprise(diagM(L, { u: g * r.g + q * r.q, P: P * r.Q ? [[P * r.Q, I.x]] : [], r: [] }, N1), r.souple ? r.H.MRd : 0, I.cg, I.cd).M);
  const M0 = Math.max(0, moment(1, 0, 0)), initial = E => { const s = section(I.As, I.d, r.beff, I.b, hs, I.h, ES / E); return M0 * (I.h - s.x2) / (E * 1000 * s.I2); };   // charges permanentes seules au moment du collage, section fissurée
  const g = ei => ({ b: I.b, beff: r.beff, hf: hs, h: I.h, d: I.d, As: I.As, Af, ei }), ei = initial(Elong), S = solveur(g(ei), ultime(r.fcd), r.fyd), lim = Math.min(PLAT.eps, EPS_MAX), ey = r.fyd / ES;
  const u = S.equilibre(x => Math.min(ECU / x, (lim + ei) / (I.h - x))), plast = u.es >= ey, y = plast ? S.equilibre(x => ey / Math.max(1e-6, I.d - x)) : null, MEd = r.MEd, atteint = MEd < u.M, e = atteint ? S.pour(MEd, u.k) : u;
  // Décollement, entre la section la plus chargée et celle où l'acier atteint sa limite (2.3.7.3.5 et 2.3.7.3.6)
  const croise = m => { const i0 = r.M.reduce((a, v, i) => v > r.M[a] ? i : a, 0), pas = L / N1, bord = s => { for (let i = i0; i + s >= 0 && i + s <= N1; i += s) if (r.M[i + s] < m) return (i + s * (r.M[i] - m) / (r.M[i] - r.M[i + s])) * pas; return s < 0 ? 0 : L; }; return { g: bord(-1), d: bord(1), x: i0 * pas }; };
  const taulim = Math.min(4.5 * ft / GC, 2); let dec = null;
  if (y && MEd > y.M) { const p = croise(y.M), dx = Math.max(1e-6, Math.min(p.x - p.g, p.d - p.x)), tm = c.t * (e.sf - y.sf) / dx, tsc = 7.8 * Math.max(0, 1.1 - y.M / MEd) * ft, emt = e.ef + .114 * tsc / Math.sqrt(PLAT.Ed * c.t * 1000); dec = { dx, tm, tsc, tau: tm + tsc, emt }; }
  // Ancrage au bout du plat, au-delà de la section où la poutre seule suffit, courbe des moments décalée de z cot θ / 2 (9.2.1.3)
  const MRa = r.R.MRd, p = croise(Math.min(MEd, MRa)), al = .9 * I.d * r.T.cot / 2, lt = Math.min(p.g, L - p.d) - al - c.x0, a = S.pour(Math.min(MEd, MRa, u.M), u.k), Et = PLAT.Ed * c.t * 1000;
  const lmax = .7 * Math.sqrt(Et / ft) / 1000, kb = 1.06 * Math.sqrt((2 - c.bf * c.n / I.b) / (1 + c.bf * 1000 / 400)), Tmax = .5 * kb * c.bf * Math.sqrt(Et * ft) * c.n, part = Math.max(0, Math.min(1, lt / lmax)), Tk = Tmax * part * (2 - part);
  const V = [{ id: "M", taux: MEd / u.M, a: MEd, b: u.M, u: "kN·m", r: 1 }];
  if (dec) V.push(dec.tau / taulim >= dec.emt / PLAT.eps ? { id: "D", taux: dec.tau / taulim, a: dec.tau, b: taulim, u: "MPa", r: 1 } : { id: "D", taux: dec.emt / PLAT.eps, a: dec.emt * 1000, b: PLAT.eps * 1000, u: "‰", r: 1 });
  const tl = COUVRE / Math.max(lt, 1e-3), tT = a.Ff / Math.max(Tk, 1e-6);
  V.push(tl >= tT || lt <= 0 ? { id: "N", taux: Math.min(99, tl), a: COUVRE * 100, b: Math.max(0, lt) * 100, u: "cm", r: 1 } : { id: "N", taux: Math.min(99, tT), a: a.Ff, b: Tk, u: "kN", r: 1 });
  if (u.M <= 1.15 * MEd) V.push({ id: "Z", taux: Math.min(99, (.002 + ey) / Math.max(u.es, 1e-6)), a: (.002 + ey) * 1000, b: u.es * 1000, u: "‰", r: 1 });
  const res = { Af, ei, M0, u, y, e, a, dec, taulim, lt, al, lmax, kb, Tmax, Tk, x0: c.x0, MRd: u.M, plast, xa: Math.min(p.g, L - p.d), ft, Ed: PLAT.Ed, elim: lim, epsd: PLAT.eps, V };
  {                                                                        // contraintes en service (2.3.7.3.4) : béton : charges permanentes, déjà là au collage, au module de longue durée, puis le reste au module de courte durée ; quasi permanentes, aciers et carbone : module de longue durée
    const el = (E, M) => solveur(g(initial(E)), elastique(E), 1e9).pour(M, .05 / I.h), Mc = moment(1, 1, 1), Mq = moment(1, I.psi2, I.psi2), neuf = Math.max(0, Mc - M0), c1 = neuf > 0 ? solveur(g(0), elastique(r.Ecm), 1e9).pour(neuf, .05 / I.h) : { ec: 0 }, s0 = section(I.As, I.d, r.beff, I.b, hs, I.h, ES / Elong), sc0 = M0 * s0.x2 / s0.I2 / 1000, c2 = el(Elong, Mq), c3 = el(Elong, Mc);
    res.serv = [["bc", sc0 + c1.ec * r.Ecm, .6 * I.fck], ["bq", c2.ec * Elong, .45 * I.fck], ["ac", c3.ss, .8 * I.fyk], ["cc", c3.sf, Math.min(.9 * .8 * I.fyk, .65 * PLAT.fd)]]; const w = res.serv.reduce((a, b) => b[1] / b[2] > a[1] / a[2] ? b : a);
    V.push({ id: "S", taux: w[1] / w[2], a: w[1], b: w[2], u: "MPa", r: 1 });
  }
  return res;
}
// Bandes en U : I.bande { t, b, s }. Elles s'ajoutent aux cadres, sans dépasser la limite du béton (2.6.5.2)
export function tranchant(I, r) {
  const w = I.bande, ft = fctk(I.fck), Et = TISSU.Ed * w.t * 1000, hu = r.te ? I.h - r.hf : I.h, lt = .7 * Math.sqrt(Et / ft) / 1000, z = Math.max(0, Math.min(.9 * I.d, hu - lt / 3));
  const eps = Math.min(TISSU.eps / 2, .5 * Math.sqrt(ft / Et), .004), sig = TISSU.Ed * eps, VRdf = 2 * w.t * w.b / w.s * z * sig * 1000, VRd = Math.min(r.T.VRds + VRdf, r.T.VRdmax), smax = Math.min(.8 * I.h, .5 * I.h + w.b, z);
  return { hu, lt, z, eps, sig, VRdf, VRd, smax, pas: w.s <= smax + 1e-9 && w.b <= w.s + 1e-9, suit: I.fyk / ES < eps };
}
// Avant renfort, la poutre seule doit porter G + Q sans coefficients (2.3.5) : le renfort peut brûler ou se décoller. Rend le taux le plus fort, en flexion ou au tranchant
export function sansRenfort(I, r) {
  const c = { u: r.g + r.q, P: r.Q ? [[r.Q, I.x]] : [], r: [] }, { M } = reprise(diagM(I.L, c, r.M.length - 1), r.souple ? r.H.MRd : 0, I.cg, I.cd), m = maxi(M), v = r.VEd * Math.max(...appuis(I.L, c)) / Math.max(...appuis(I.L, r.elu));
  return m / r.R.MRd >= v / r.T.VRd ? { id: "R", taux: m / r.R.MRd, a: m, b: r.R.MRd, u: "kN·m", r: 1 } : { id: "R", taux: v / r.T.VRd, a: v, b: r.T.VRd, u: "kN", r: 1 };
}
