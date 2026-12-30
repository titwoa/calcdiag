// moteur-soutenement.js — mur de soutènement, par mètre : mur poids en maçonnerie, ou mur en béton armé avec semelle et talon.
// Poussée de Rankine sur le plan vertical qui passe par l'arrière de la semelle ; base : NF P94-281 et NF P94-261, lues dans les guides Cerema de mai 2017 et décembre 2015. Unités : kN, m ; contraintes en MPa, pressions en kPa.
import { FCK_MIN, GC, GG, GQ, GS, asMin, cherche, flexionTe, lisses, qualifier, tranchantSans } from "./moteur.js";
import { resistance } from "./moteur-mur.js";
import { portance } from "./moteur-sol.js";

export const EAU = 9.81, BETON = 25, GLISSE = 1.1 * .9, MODELE = 1, FROTTE = .4, JOINTS = 10;            // glissement : γR;h × γR;d;h (NF P94-281, 9.3.1) ; frottement de la maçonnerie (EN 1996-1-1, 3.6.2)
export const rad = a => a * Math.PI / 180;
// Coefficient de poussée de Rankine, terrain en pente β ≤ φ : la pression est parallèle à la pente
export function rankine(phi, beta) { const c = Math.cos(beta), r = Math.sqrt(Math.max(0, c * c - Math.cos(phi) ** 2)); return c * (c - r) / (c + r); }
// Poussée sur un plan vertical de hauteur h, dont la partie basse w est sous l'eau : terres (G), exploitation (Q, pour q = 1) et eau (U), avec leurs moments au pied du plan
export function poussee(ka, h, w, I) {
  const s = Math.max(0, h - w), g1 = I.gsat - EAU, a = ka * I.gt * s * s / 2, b = ka * I.gt * s * w, c = ka * g1 * w * w / 2, u = EAU * w * w / 2, q = ka * h;
  return { G: a + b + c, MG: a * (w + s / 3) + b * w / 2 + c * w / 3, Q: q, MQ: q * h / 2, U: u, MU: u * w / 3, haut: 0, nappe: ka * I.gt * s, pied: ka * (I.gt * s + g1 * w), eau: EAU * w };
}
// Réaction du sol, linéaire (semelle rigide), sans traction : p(x) depuis l'avant ; N effort, xR distance de la résultante à l'avant
export function reaction(N, xR, B) {
  const e = B / 2 - xR, lin = Math.abs(e) <= B / 6, av = e >= 0, l = 3 * (av ? xR : B - xR);
  if (lin) return { p: x => N / B * (1 + 6 * e / B * (1 - 2 * x / B)), bord: null, max: N / B * (1 + 6 * Math.abs(e) / B) };
  const m = 2 * N / l; return { p: x => Math.max(0, m * (1 - (av ? x : B - x) / l)), bord: av ? l : B - l, max: m };
}
// Efforts au-dessus d'un joint du mur poids, à la profondeur t sous la tête ; t = H : la base. x depuis l'avant du joint
function mur(I, ka, t) {
  const l = I.et + (I.B - I.et) * t / I.H, d = l - I.et, w = Math.max(0, I.hw - (I.H - t)), am = I.fruit === "amont", h = t + (am ? d * Math.tan(I.beta) : 0), P = [[I.gm * I.et * t, am ? I.et / 2 : l - I.et / 2], [I.gm * d * t / 2, am ? I.et + d / 3 : d * 2 / 3]];
  if (am && d > 0) P.push([I.gt * d * t / 2, l - d / 3], [I.gt * d * d * Math.tan(I.beta) / 2, I.et + d * 2 / 3], [(I.gsat - I.gt) * d * w * w / (2 * t), l - d * w / (3 * t)]);
  return { l, P, large: am ? d : 0, F: poussee(ka, h, Math.min(w, h), I), w, h };
}
// Mur en béton armé : semelle, voile, terres sur le talon
function console_(I, ka) {
  const hv = I.H - I.hs, h = I.H + I.lt * Math.tan(I.beta), w = Math.min(I.hw, h), x0 = I.lp + I.ev, T = [[I.gt * I.lt * hv, x0 + I.lt / 2], [I.gt * I.lt ** 2 * Math.tan(I.beta) / 2, x0 + I.lt * 2 / 3], [(I.gsat - I.gt) * I.lt * Math.min(hv, Math.max(0, w - I.hs)), x0 + I.lt / 2]];
  return { l: I.B, P: [[BETON * I.B * I.hs, I.B / 2], [BETON * I.ev * hv, I.lp + I.ev / 2], ...T], large: I.lt, F: poussee(ka, h, w, I), w, h };
}
// Résultante d'un cas : gW, gE, gQ coefficients des poids, de la poussée (terres et eau) et de l'exploitation ; s : 0 sans exploitation, 1 derrière le mur seulement, 2 partout
export function torseur(S, I, q, { gW, gE, gQ, s }) {
  const c = Math.cos(I.beta), si = Math.sin(I.beta), Qk = s ? gQ * q : 0, terres = gE * S.F.G + Qk * S.F.Q, H = terres * c + gE * S.F.U, sur = s === 2 ? Qk * S.large : 0, U = gE * EAU * S.w * S.l / 2;
  const N = S.P.reduce((a, [p]) => a + gW * p, 0) + sur + terres * si - U, renv = (gE * S.F.MG + Qk * S.F.MQ) * c + gE * S.F.MU, stab = S.P.reduce((a, [p, x]) => a + gW * p * x, 0) + sur * (S.l - S.large / 2) + terres * si * S.l - U * S.l * 2 / 3;
  const xR = N > 0 ? (stab - renv) / N : -S.l; return { gW, gE, gQ, s, N, H, U, renv, stab, xR, e: S.l / 2 - xR, sur, terres };
}
// Réduction de portance d'une charge inclinée, sol frottant (tableau 16, formules D.2.4.2 et D.2.4.3) : la plus sévère des trois familles de sol
export function inclinaison(H, N, De, B) { const d = Math.atan(H / Math.max(1e-9, N)), x = 2 * d / Math.PI, k = Math.exp(-De / B); return Math.max(.01, d < Math.PI / 4 ? (1 - x) ** 2 - x * (2 - 3 * x) * k : (1 - x) ** 2 * (1 - k)); }
const somme = (f, a, b) => { if (b - a < 1e-12) return 0; const n = 40, h = (b - a) / n; let s = f(a) + f(b); for (let i = 1; i < n; i++) s += (i % 2 ? 4 : 2) * f(a + i * h); return s * h / 3; };      // Simpson : exact pour les charges linéaires et leurs moments
export function parMorceaux(f, a, b, coupe) { return coupe !== null && coupe > a && coupe < b ? somme(f, a, coupe) + somme(f, coupe, b) : somme(f, a, b); }
// I : type (« poids », « console »), H (tête au dessous de la base), beta (rad), phi, gt, gsat, q (kN/m²), psi2, hw (eau au-dessus de la base), D (terre devant), phf (frottement du sol sous la base), terrain ; sain
//   poids : et, B, fruit (« aval » : arrière vertical ; « amont » : devant vertical), gm, matiere, fb, fm, fk, gM, fv0
//   console : lp (patin), ev (voile), lt (talon), hs (semelle), B = lp + ev + lt ; fck, fyk, barre, c (axe des barres), As : { v, t, p } en m²/m
export function verifier(I, k = 1) {
  const ka = rankine(I.phi, I.beta), q = I.q * k, poids = I.type === "poids", S = poids ? mur(I, ka, I.H) : console_(I, ka), B = I.B, ss = q > 0 ? [0, 1, ...(S.large > 0 ? [2] : [])] : [0], ter = { ...I.terrain, D: I.D }, De = I.terrain.encastre || I.terrain.methode === "etude" ? I.D : 0;
  const f = (l, x) => l.flatMap(g => ss.map(s => torseur(S, I, q, { ...g, s }))), elu = f([{ gW: 1, gE: GG, gQ: GQ }, { gW: GG, gE: GG, gQ: GQ }]), els = f([{ gW: 1, gE: 1, gQ: 1 }]), qp = f([{ gW: 1, gE: 1, gQ: I.psi2 }]), dur = (l, t) => l.reduce((a, b) => t(b) > t(a) ? b : a);
  const lim = (l, part) => { const c = dur(l, c => Math.abs(c.e)); return { taux: Math.abs(c.e) / (part * B), a: Math.abs(c.e) * 100, b: part * B * 100, u: "cm", r: 1, c }; }, tan = Math.tan(I.phf);
  const g = c => c.N > 0 ? c.H / (c.N * tan / GLISSE) : 99, G = dur(elu, g), sol = (l, cle) => { let m = null; for (const c of l) { const ie = Math.max(.01, 1 - 2 * Math.abs(c.e) / B), id = inclinaison(c.H, c.N, De, B), p = Math.max(0, c.N) / B, P = portance(ter, B, Infinity, p, p, ie * id, ie * id, MODELE), v = P.V.find(x => x.id === cle); if (v && (!m || v.taux > m.v.taux)) m = { v, c, ie, id, p, P }; } return m; };
  const RU = lim(elu, 7 / 15), RC = lim(els, 1 / 4), RQ = lim(qp, 1 / 4), Sels = sol(els, "S"), Selu = sol(elu, "U"), V = [{ id: "G", taux: g(G), a: G.H, b: Math.max(0, G.N) * tan / GLISSE, u: "kN", r: 1 }, { id: "RU", ...RU }, { id: "RC", ...RC }, { id: "RQ", ...RQ }, { ...Sels.v }, ...(Selu ? [{ ...Selu.v }] : [])];
  const r = { ka, S, elu, els, qp, G, RU: RU.c, RC: RC.c, RQ: RQ.c, Sels, Selu, V, tan, B };
  if (poids) {
    const R = resistance({ ...I, t: 1, Lw: 1, joint: false }); let M = null, J = null; const tous = [];
    for (let i = 1; i <= JOINTS; i++) { const t = I.H * i / JOINTS, X = mur(I, ka, t); for (const gW of [1, GG]) for (const s of ss) { const c = torseur(X, I, q, { gW, gE: GG, gQ: GQ, s }), N = Math.max(1e-9, c.N), n = N / (2 * R.fd * 1000), tm = (Math.abs(c.e) + n) / (X.l / 2), lc = Math.max(0, Math.min(X.l, 3 * (X.l / 2 - Math.abs(c.e)))), VR = (FROTTE * N + I.fv0 * 1000 * lc) / I.gM, x = { ...c, t, l: X.l, n, tm, lc, VR, tj: c.H / VR }; if (!M || x.tm > M.tm) M = x; if (!J || x.tj > J.tj) J = x; tous.push(x); } }
    r.joints = tous.filter(x => x.gW === M.gW && x.s === M.s);                                                        // la ligne dessinée : un seul cas, celui du joint le plus chargé

    Object.assign(r, { R, M, J }); V.push({ id: "M", taux: M.tm, a: (Math.abs(M.e) + M.n) * 100, b: M.l * 50, u: "cm", r: 1 }, { id: "J", taux: J.tj, a: J.H, b: J.VR, u: "kN", r: 1 });
  } else {
    const fcd = I.fck / GC, fyd = I.fyk / GS, hv = I.H - I.hs, Fv = poussee(ka, hv, Math.max(0, Math.min(I.hw - I.hs, hv)), I), co = Math.cos(I.beta), piece = (As, h) => { const d = h - I.c, F = flexionTe(As, d, 1, 1, 0, fcd, fyd); return { As, d, F, MRd: F.MRd, T: tranchantSans(As, 1, d, I.fck), min: asMin(.3 * I.fck ** (2 / 3), I.fyk, 1, d) }; };
    const v = { ...piece(I.As.v, I.ev), P: Fv, MEd: (GG * Fv.MG + GQ * q * Fv.MQ) * co + GG * Fv.MU, VEd: (GG * Fv.G + GQ * q * Fv.Q) * co + GG * Fv.U }, x0 = I.lp + I.ev, noyee = Math.min(hv, Math.max(0, S.w - I.hs)), t = { ...piece(I.As.t, I.hs), MEd: 0, VEd: 0 }, p = { ...piece(I.As.p, I.hs), MEd: 0, VEd: 0 };
    for (const c of elu) if (c.N > 0 && c.xR > 0) {
      const X = reaction(c.N, c.xR, B), u = x => c.gE * EAU * S.w * x / B, av = x => X.p(x) + u(x) - c.gW * BETON * I.hs, ar = x => c.gW * (BETON * I.hs + I.gt * (hv + (x - x0) * Math.tan(I.beta)) + (I.gsat - I.gt) * noyee) + (c.s === 2 ? c.gQ * q : 0) - X.p(x) - u(x), bout = c.terres * Math.sin(I.beta);
      const Mt = parMorceaux(x => ar(x) * (x - x0), x0, B, X.bord) + bout * I.lt, Vt = Math.abs(parMorceaux(ar, x0, B, X.bord) + bout), Mp = parMorceaux(x => av(x) * (I.lp - x), 0, I.lp, X.bord), Vp = Math.abs(parMorceaux(av, 0, I.lp, X.bord));
      if (Mt > t.MEd) Object.assign(t, { MEd: Mt, cM: c }); if (Vt > t.VEd) t.VEd = Vt; if (Mp > p.MEd) Object.assign(p, { MEd: Mp, cM: c }); if (Vp > p.VEd) p.VEd = Vp;
    }
    Object.assign(r, { v, t, p, fcd, fyd }); const flex = (id, x) => ({ id, taux: x.MEd / x.MRd, a: x.MEd, b: x.MRd, u: "kN·m", r: 1 }), tr = (id, x) => ({ id, taux: x.VEd / x.T.VRd, a: x.VEd, b: x.T.VRd, u: "kN", r: 1 });
    V.push(flex("vM", v), tr("vV", v), flex("tM", t), tr("tV", t), ...(I.lp > 0 ? [flex("pM", p), tr("pV", p)] : []));
    qualifier(V, [[I.fck < FCK_MIN, ["vM", "vV", "tM", "tV", "pM", "pV"], "hors", "beton"], [lisses(I), ["vM", "tM", "pM"], "nonv", I.barre], ...[["v", v], ["t", t], ["p", p]].map(([a, x]) => [x.As < x.min, [a + "M"], "hors", "soutenement_fragile"])]);
  }
  qualifier(V, [[I.sain === false, null, "nonv", "soutenement_abime"]]); return r;
}
export const admissible = I => cherche(k => verifier({ ...I, q: 1 }, k).V);
// Largeur de base qui suffirait, à la même hauteur : l'arrière recule (mur poids) ou le talon s'allonge ; null au-delà de deux fois la hauteur
export function largeur(I) {
  const base = ["G", "RU", "RC", "RQ", "S", "U"]; for (let B = Math.ceil(I.B * 20 - 1e-6) / 20; B <= 2 * I.H + 1e-9; B += .05) if (verifier({ ...I, B, lt: (I.lt || 0) + B - I.B }).V.filter(v => base.includes(v.id)).every(v => v.taux <= 1)) return B; return null;
}
// Armatures qu'il faudrait dans chaque pièce, en m²/m : la plus grande de la flexion et du minimum (9.2.1.1) ; null si l'épaisseur ne suffit pas
export function necessaires(r) {
  return Object.fromEntries(["v", "t", "p"].map(k => { const x = r[k], M = As => flexionTe(As, x.d, 1, 1, 0, r.fcd, r.fyd).MRd; let a = 0, b = .04 * x.d; if (M(b) < x.MEd) return [k, null]; for (let i = 0; i < 50; i++) { const m = (a + b) / 2; M(m) < x.MEd ? a = m : b = m; } return [k, Math.max(b, x.min)]; }));
}
