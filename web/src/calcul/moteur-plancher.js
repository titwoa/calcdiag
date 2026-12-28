// moteur-plancher.js — dalle en béton armé sur poutres en té, sous charge répartie, machine, pied ou îlot.
import { qualifier, FCK_MIN, lisses, asMin, cadresFaibles, GC, GS, GG, GQ, ES, N, flexionTe, tranchantSans, tranchantCadres, reprise, poinconnement, fluage, retrait, courber, section, appuis, diagM, maxi, deformee, fleches, cherche } from "./moteur.js";
import { plaque, deuxSens } from "./moteur-plaque.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";

// Files de charges : [{Q, bm, bx}] ; largeur entre bm et bx qui égalise flexion porteuse et flexion transversale
function largeurs(files, am, MRt, long) {
  const larg = t => files.map(f => f.bm + t * (f.bx - f.bm)), trans = t => maxi(files.map(f => f.Q * t * (f.bx - f.bm) / (8 * am * MRt)));
  let lo = 0, hi = 1;
  if (trans(1) > long(larg(1))) for (let i = 0; i < 24; i++) { const m = (lo + hi) / 2; trans(m) < long(larg(m)) ? lo = m : hi = m; }
  return { bem: larg(hi), trans: trans(hi) };
}

export function resistances(I) {
  const fcd = I.fck / GC, fyd = I.fyk / GS, fctm = 0.3 * I.fck ** (2 / 3), Ecm = 22000 * ((I.fck + 8) / 10) ** 0.3;
  const ln = I.e - I.bw, ai = Math.min(I.h / 2, I.bw / 2), L = ln + 2 * ai, dec = (I.e - L) / 2;
  const g = 25 * I.h + I.grev, gp = g * I.e + 25 * I.bw * (I.hp - I.h);
  const bi = ln / 2, bei = Math.min(0.2 * bi + 0.1 * I.Lp, 0.2 * I.Lp, bi), beff = I.bw + 2 * bei;
  const d = flexionTe(I.As, I.d, 1, 1, I.h, fcd, fyd), t = flexionTe(I.Asr, I.dr, 1, 1, I.h, fcd, fyd), v = tranchantSans(I.As * (I.anc ?? 1), 1, I.d, I.fck);   // anc : part des porteurs prolongés et ancrés sur l'appui (6.2.2, Asl)
  const vy = tranchantSans(I.Asr, 1, I.dr, I.fck), p = flexionTe(I.Asp, I.dp, I.bw, beff, I.h, fcd, fyd), pv = tranchantCadres(I.Asw, I.s, I.bw, I.dp, I.fck, fcd, fyd);
  const uu = I.e + ln + 2 * (I.hp - I.h), h0p = 2 * (I.e * I.h + I.bw * (I.hp - I.h)) / uu * 1000;
  const phiD = fluage(I.fck, I.h * 1000), phiP = fluage(I.fck, h0p), Ed = Ecm / (1 + phiD), Ep = Ecm / (1 + phiP), retD = retrait(I.fck, I.h * 1000), retP = retrait(I.fck, h0p);
  const s0 = section(I.As, I.d, 1, 1, I.h, I.h, ES / Ecm), p0 = section(I.Asp, I.dp, beff, I.bw, I.h, I.hp, ES / Ecm);
  // Chapeaux : Ah, dh sur les poutres (dalle, continue des deux côtés) ; Ahp, dhp sur les poteaux, appuis continus de la poutre : cont = 0, 1 ou 2. Comptés si x/d ≤ 0,25 (5.6.2)
  const haut = (A, dd, bb, hh) => { if (!(A > 0)) return null; const H = flexionTe(A, dd, bb, bb, hh, fcd, fyd); return { ...H, souple: H.xd <= .25 }; }, Hd = haut(I.Ah, I.dh, 1, I.h), Hp = I.cont ? haut(I.Ahp, I.dhp, I.bw, I.hp) : null;
  return { Hd, Hp, fcd, fyd, fctm, Ecm, ln, ai, L, dec, g, gp, bi, bei, beff, d, t, v, vy, p, pv, phiD, phiP, Ed, Ep, retD, retP,
    sd: courber(section(I.As, I.d, 1, 1, I.h, I.h, ES / Ed), I.As, I.d, retD.cs, Ed), sp: courber(section(I.Asp, I.dp, beff, I.bw, I.h, I.hp, ES / Ep), I.Asp, I.dp, retP.cs, Ep),
    McrD: fctm * 1000 * s0.I1 / (I.h - s0.x1), McrP: fctm * 1000 * p0.I1 / (I.hp - p0.x1) };
}

// Dalle portée sur ses quatre côtés : champs de moments d'une travée, pour 1 kN/m² partout (F0) et pour la charge étudiée valant 1 (F1). Ils ne dépendent pas de k : calculés une seule fois.
function champs4(I, L, T, rangs) {
  const demi = (I.plat + I.h) / 2 + I.chape, Ly = I.Lp, ilot = I.mode === "ilot", bor = (v, m) => Math.min(m, Math.max(0, v));
  const rects = ilot ? (T.zone && T.zone[1] > T.zone[0] ? [[1, ...T.zone, bor(I.y - I.ly / 2, Ly), bor(I.y + I.ly / 2, Ly)]] : []) : (T.pos || []).flatMap(p => rangs.map(y => [1 / (4 * demi * demi), p - demi, p + demi, y - demi, y + demi]));
  const pts = (l, plus) => [...Array.from({ length: 17 }, (_, i) => l * i / 16), ...plus.filter(v => v > 0 && v < l)], xs = pts(L, rects.map(r => (r[1] + r[2]) / 2)), ys = pts(Ly, rects.map(r => (r[3] + r[4]) / 2));
  return { xs, ys, rects, F0: plaque(L, Ly, [[1, 0, L, 0, Ly]], xs, ys), F1: rects.length ? plaque(L, Ly, rects, xs, ys) : null };
}
// Flexion d'un panneau sur quatre côtés sous u (kN/m², partout) et c (multiplicateur de la charge étudiée) : le point le plus chargé, torsion comprise
function flexion4(C, u, c, Rx, Ry) {
  let r = { t: -1 };
  C.xs.forEach((x, i) => C.ys.forEach((y, j) => { const f = n => u * C.F0[n][i][j] + (C.F1 ? c * C.F1[n][i][j] : 0), mx = f("x"), my = f("y"), xy = f("t"), t = deuxSens(mx, my, xy, Rx, Ry); if (t > r.t) r = { t, x, y, mx, my, xy }; }));
  return r;
}

// I : données (m, m², kN, MPa) ; cotes : 2 ou 4 côtés portés par des appuis ; k : multiplicateur de la charge étudiée
// Charges mobiles : essieu en travers (roues dans la portée de la dalle) ou en long, à mi-portée, près des appuis et sur une poutre. Chaque place garde ses champs de moments d'un calcul à l'autre.
function mobiles(I, k, o, R) {
  if (I.mode !== "repartie" || o.mobile) return []; const l = [], S = R.places ??= new Map();
  const calcul = (Q, plat, q, x, y) => { const c = [plat, x, y].join(); if (!S.has(c)) S.set(c, { ...R, champs4: undefined, places: undefined }); return verifier({ ...I, mode: "essieu", Q, plat, q, fx: x, fy: y }, 1, { R: S.get(c), n: 120, sansFleche: true, mobile: true }).V; };
  const lot = (id, Q, plat, q, v) => {
    const deux = v ? [-v / 2, v / 2] : [0], pres = d => Math.min(R.dec + R.ai + plat / 2 + 2 * d, I.e / 2), m = I.e / 2, my = I.Lp / 2, dalle = [m, m + (v || 0) / 4, pres(I.d), pres(I.d) + (v || 0) / 2].flatMap(x => [...(v ? [calcul(Q, plat, q, deux.map(d => x + d), [my])] : []), calcul(Q, plat, q, [x], deux.map(d => my + d))]);
    if (I.cotes === 4) for (const y of [R.ai + plat / 2 + 2 * I.dr, .15 * I.e, .3 * I.e, .45 * I.e, .6 * I.e]) {      // quatre appuis : la pire place est souvent près du petit côté, à une distance liée à la petite portée
      const y0 = Math.min(my, y); dalle.push(calcul(Q, plat, q, [m], deux.map(d => Math.min(my, y0 + (v || 0) / 2) + d))); if (v) dalle.push(...[0, .375 * v].map(z => calcul(Q, plat, q, deux.map(d => m + z + d), [y0]))); else dalle.push(calcul(Q, plat, q, [.3 * I.e], [y0]));
    }
    const poutre = [my, my + (v || 0) / 4, plat / 2 + (v || 0) / 2].map(y => calcul(Q, plat, q, [0], deux.map(d => y + d))); if (v) poutre.push(calcul(Q, plat, q, deux, [my]), calcul(Q, plat, q, deux, [plat / 2]));
    l.push(...resume(id + "D", dalle, ["dM", "dT", "dV", "dP"], "dalle"), ...resume(id + "P", poutre, ["pM", "pV"], "poutre"));
  };
  if (I.chariot) lot("h", I.chariot.phi * I.chariot.axe / 2, ROUE, I.q * k, Math.min(I.chariot.voie, I.Lp - ROUE)); if (I.Qk > 0 && !o.sansQk) lot("k", I.Qk, CARRE, 0, 0); return l;
}
export function verifier(I, k = 1, o = {}) {
  const R = o.R || resistances(I), { L, dec } = R, n = o.n || N, e = I.e;
  const ponctuel = ["machine", "pied", "essieu"].includes(I.mode), ilot = I.mode === "ilot";
  const q = I.mode === "repartie" ? I.q * k : I.q, Q = I.Q * k, qs = I.qs * k;
  const psi = ponctuel ? 1 : I.psi2;
  const files = I.mode === "essieu" ? I.fx : I.mode === "machine" ? [I.x - I.a / 2, I.x + I.a / 2] : I.mode === "pied" ? [I.x] : [];
  const rangs = I.mode === "essieu" ? I.fy : I.mode === "machine" ? [I.y - I.c / 2, I.y + I.c / 2] : [I.y], ec = rangs.length === 2 ? rangs[1] - rangs[0] : I.c;
  const am = I.plat + 2 * (I.h + I.chape), bmDe = bp => bp + 2 * (I.h + I.chape);
  const pres = p => Math.min(1, Math.max(Math.min(p, L - p) - R.ai - I.plat / 2, 0.5 * I.d) / (2 * I.d));   // 6.2.2 (6) : charge près de l'appui
  const travees = [];
  for (let i = -1; i <= 1; i++) {
    const loc = X => Math.min(L, Math.max(0, X - i * e - dec));
    const T = { i, P: [], r: [], u: R.g * GG + (ilot ? 0 : GQ * q), trans: 0 };
    const uk = R.g + (ilot ? 0 : I.psi2 * q);
    const cu = ilot ? GQ * (qs - q) : GQ * Q, cs = ilot ? psi * qs - I.psi2 * q : psi * Q; let casV, casQ;
    if (ponctuel) {
      const f = files.filter(X => X >= i * e && X < (i + 1) * e).map(loc); T.pos = f;
      const lot = (pos, coef) => {                   // réunis si leurs largeurs mobilisées se touchent, sinon pied par pied
        const seul = bmDe(I.plat) + coef * pos * (1 - pos / L), deux = rangs.length === 2 && (seul >= ec);
        const bm = bmDe(deux ? ec + I.plat : I.plat);
        return { pos, Q: (deux ? 2 : 1) * Q * GQ, bm, bx: bm + coef * pos * (1 - pos / L), deux };
      };
      const fl = f.map(p => lot(p, 2)), fv = f.map(p => lot(p, 1));
      const cas = bs => ({ u: T.u, P: fl.map((x, j) => [x.Q / bs[j], x.pos]), r: [] });
      if (f.length) {
        const w = largeurs(fl, am, R.t.MRd, bs => maxi(diagM(L, cas(bs), 120)) / R.d.MRd);
        T.P = cas(w.bem).P; T.trans = w.trans; T.files = fl.map((x, j) => ({ ...x, bem: w.bem[j], bev: fv[j].bx, deuxV: fv[j].deux, QV: fv[j].Q }));
      }
      casV = { u: T.u, P: fv.map(x => [x.Q * pres(x.pos) / x.bx, x.pos]), r: [] };
      casQ = { u: uk, P: T.P.map(([P, a]) => [P / GQ, a]), r: [] };
    } else {
      if (ilot) {
        const a = loc(I.x - I.lx / 2), b = loc(I.x + I.lx / 2); T.zone = [a, b];
        T.r = [[qs, a, b], [q, 0, a], [q, b, L]].filter(z => z[2] > z[1] && z[0] > 0);
      }
      casQ = { u: uk, P: [], r: T.r.map(([p, a, b]) => [p * psi, a, b]) };
      T.r = T.r.map(([p, a, b]) => [p * GQ, a, b]);
      casV = { u: T.u, P: [], r: T.r };
    }
    T.cas = { u: T.u, P: T.P, r: T.r }; T.casV = casV; T.casQ = casQ;
    { const c = reprise(diagM(L, T.cas, n), I.cotes !== 4 && R.Hd?.souple ? R.Hd.MRd : 0, 1, 1); T.M = c.M; T.Ma = c.m; } T.MEd = maxi(T.M); T.VEd = maxi(appuis(L, casV));
    T.tM = T.MEd / R.d.MRd; T.tV = T.VEd / R.v.VRd;
    if (I.cotes === 4) {                              // deux équilibres possibles, plaque ou bande : le plus favorable suffit (théorème statique)
      const C = (R.champs4 ??= {})[i] ??= champs4(I, L, T, rangs), uT = T.u + (ilot ? GQ * q : 0), f = flexion4(C, uT, cu, R.d.MRd, R.t.MRd);
      T.plaque = { ...f, C, c: cu, u: uT, us: ilot ? R.g + I.psi2 * q : uk, cs, retenue: f.t < Math.max(T.tM, T.trans) };
      if (T.plaque.retenue) { T.tM = f.t; T.trans = 0; T.MEd = f.t * R.d.MRd; }
      // Effort tranchant sur les petits côtés : 0,37 p L sous charge étalée (plus grande valeur d'une plaque, quelle que soit sa forme), et le pied le plus proche sur sa largeur d'appui
      let P = 0; if (ponctuel && T.pos.length) for (const y of rangs) { const p = Math.min(y, I.Lp - y), n = T.pos.length === 2 && bmDe(I.plat) + p * (1 - p / I.Lp) >= Math.abs(T.pos[1] - T.pos[0]) ? 2 : 1, b = Math.min(L, bmDe(n === 2 ? Math.abs(T.pos[1] - T.pos[0]) + I.plat : I.plat) + p * (1 - p / I.Lp)), pr = Math.min(1, Math.max(p - R.ai - I.plat / 2, .5 * I.dr) / (2 * I.dr)); P = Math.max(P, n * GQ * Q * (1 - p / I.Lp) * pr / b); }
      T.VEy = ilot ? .37 * L * (R.g * GG + GQ * Math.max(q, qs)) : .37 * uT * L + P; T.tVy = T.VEy / R.vy.VRd;
    }
    travees.push(T);
  }
  if (I.cotes === 4) travees.forEach(T => { if (T.tVy > T.tV) { T.court = true; T.tV = T.tVy; } });
  const poutres = [0, 1].map(j => {
    const part = X => Math.max(0, 1 - Math.abs(X - j * e) / e);
    let S = 0;
    if (ilot) {                                      // part de l'îlot portée par la poutre : intégrale exacte par morceaux linéaires
      const c = [I.x - I.lx / 2, I.x + I.lx / 2, (j - 1) * e, j * e, (j + 1) * e].filter(X => X >= I.x - I.lx / 2 - 1e-12 && X <= I.x + I.lx / 2 + 1e-12).sort((a, b) => a - b);
      for (let m = 1; m < c.length; m++) S += (c[m] - c[m - 1]) * (part(c[m]) + part(c[m - 1])) / 2;
    }
    const reac = files.reduce((s, X) => s + Q * part(X), 0), y1 = Math.max(0, I.y - I.ly / 2), y2 = Math.min(I.Lp, I.y + I.ly / 2);
    const cas = (gg, a, b) => ({ u: gg * R.gp + a * q * e, P: reac ? rangs.map(y => [b * reac, y]) : [], r: S ? [[(b * qs - a * q) * S, y1, y2]] : [] });
    const el = cas(GG, GQ, GQ), { M, m: Ma } = reprise(diagM(I.Lp, el, n), R.Hp?.souple ? R.Hp.MRd : 0, 1, I.cont === 2 ? 1 : 0), MEd = maxi(M), VEd = maxi(appuis(I.Lp, el)) + (I.cont === 1 ? Ma / I.Lp : 0);
    return { j, reac, S, Ma, cas: el, casQ: cas(1, I.psi2, psi), M, MEd, VEd, tM: MEd / R.p.MRd, tV: VEd / R.pv.VRd };
  });
  const plus = (t, f) => t.reduce((a, b) => f(b) > f(a) + 1e-9 ? b : a);
  const centre = [travees[1], travees[0], travees[2]];
  const D = plus(centre, t => Math.max(t.tM, t.trans)), DV = plus(centre, t => t.tV), P = plus(poutres, t => t.tM), PV = plus(poutres, t => t.tV);
  const po = ponctuel ? poinconnement(GQ * Q, I.plat, (I.d + I.dr) / 2, I.As / I.d, I.Asr / I.dr, I.fck) : null;
  const V = [
    { id: "dM", ou: "dalle", taux: D.tM, a: D.MEd, b: R.d.MRd, u: "kN·m/m", r: 1 },
    ...(ponctuel && !D.plaque?.retenue ? [{ id: "dT", ou: "dalle", taux: D.trans, a: D.trans * R.t.MRd, b: R.t.MRd, u: "kN·m/m", r: 1 }] : []),
    { id: "dV", ou: "dalle", taux: DV.tV, a: DV.court ? DV.VEy : DV.VEd, b: DV.court ? R.vy.VRd : R.v.VRd, u: "kN/m", r: 1 },
    ...(po ? [{ id: "dP", ou: "dalle", taux: po.taux, a: po.vEd, b: po.vRd, u: "MPa", r: 1 }] : []),
    { id: "pM", ou: "poutre", taux: P.tM, a: P.MEd, b: R.p.MRd, u: "kN·m", r: 1 },
    { id: "pV", ou: "poutre", taux: PV.tV, a: PV.VEd, b: R.pv.VRd, u: "kN", r: 1 }];
  V.push(...mobiles(I, k, o, R));
  if (!o.sansFleche) {
    D.f = plus(centre.map(t => { const f = fleches(L, t.casQ, R.g, R.sd, R.McrD, R.Ed); return t.plaque ? reduite(f, t, R, I) : f; }), f => f.max);
    P.f = plus(poutres.map(t => fleches(I.Lp, t.casQ, R.gp, R.sp, R.McrP, R.Ep)), f => f.max);
    for (const [ou, id, f] of [["dalle", "d", D.f], ["poutre", "p", P.f]]) V.push(
      { id: id + "F", ou, taux: f.max / f.l250, a: f.max, b: f.l250, u: "mm", r: 0 },
      { id: id + "A", ou, taux: f.ajout / f.l500, a: f.ajout, b: f.l500, u: "mm", r: 0 });
  }
  qualifier(V, [[I.fck < FCK_MIN, null, "hors", "beton"], [!R.d.plast || I.As < asMin(R.fctm, I.fyk, 1, I.d), ["dM"], "hors"], [!R.t.plast, ["dT"], "hors"], [!R.p.plast || I.Asp < asMin(R.fctm, I.fyk, I.bw, I.dp), ["pM"], "hors"],
    [cadresFaibles(I.Asw, I.s, I.bw, I.dp, I.fck, I.fyk), ["pV"], "hors"], [lisses(I), ["dV", "pV"], "nonv", I.barre]]);
  return { R, V, D, DV, P, PV, po, am, travees, poutres, files, rangs, q, Q, qs };
}

// Flèche au centre d'une plaque sur quatre côtés courbée par le retrait, rapportée à celle de la bande de portée L : même équation que la torsion d'un barreau rectangulaire (Poisson nul)
export const plaqueRetrait = (L, Ly) => 1 - 32 / Math.PI ** 3 * [1, 3, 5, 7, 9].reduce((s, n, i) => s + (i % 2 ? -1 : 1) / (n ** 3 * Math.cosh(n * Math.PI * Ly / L / 2)), 0);
// Flèche d'un panneau sur quatre côtés : celle de la bande, réduite dans le rapport des flèches élastiques (plaque / bande), dalle non fissurée. Le retrait a son propre rapport. Approximation.
function reduite(f, T, R, I) {
  const { C, us, cs } = T.plaque, EI = I.h ** 3 / 12, wp = maxi(C.xs.flatMap((_, i) => C.ys.map((_, j) => us * C.F0.w[i][j] + (C.F1 ? cs * C.F1.w[i][j] : 0))));
  const wb = maxi(deformee(R.L, diagM(R.L, T.casQ), { I1: EI, I2: EI }, Infinity, 1)) * EI, r = Math.min(1, wp / wb);
  const nu = fleches(R.L, T.casQ, R.g, { ...R.sd, k1: 0, k2: 0 }, R.McrD, R.Ed), rr = plaqueRetrait(R.L, I.Lp), part = (a, b) => a.map((x, i) => b[i] * r + (x - b[i]) * rr), w = part(f.w, nu.w), w0 = part(f.w0, nu.w0);
  return { ...f, w, w0, max: maxi(w), vide: maxi(w0), ajout: maxi(w.map((x, i) => x - w0[i])), rapport: r };
}

// Plus grande valeur de la charge étudiée : résistance seule, puis résistance et flèches
export function admissible(I) {
  const R = resistances(I), cle = { repartie: "q", machine: "Q", pied: "Q", ilot: "qs" }[I.mode], J = { ...I, [cle]: 1 };
  const max = sans => cherche(k => verifier(J, k, { R, sansFleche: sans, n: 240, sansQk: true }).V, 18);
  return { resistance: max(true), tout: max(false) };
}
// Aciers nécessaires dans la dalle sous la charge étudiée (cm² par mètre), puis barres et treillis du commerce qui conviennent.
// I.o1, I.e1, I.o2, I.e2 : diamètres (mm) et espacements (m) relevés ; panneaux : liste ADETS (D, d en mm ; E, e en mm).
export function armaturesDalle(I, r, panneaux = []) {
  const R = r.R, D = r.D, quatre = !!D.plaque?.retenue, conc = I.mode !== "repartie", lim = 0.0035 / (0.0035 + R.fyd / ES), P = D.plaque, aire1 = o => Math.PI * o * o / 4 * 1e-6;
  const pic = n => { let m = 0; P.C.xs.forEach((_, i) => P.C.ys.forEach((_, j) => { m = Math.max(m, P.u * P.C.F0[n][i][j] + (P.C.F1 ? P.c * P.C.F1[n][i][j] : 0)); })); return m; };
  const MR = (A, d) => flexionTe(A, d, 1, 1, I.h, R.fcd, R.fyd), Amax = d => lim * d * 0.8 * R.fcd / R.fyd;
  const cherche1 = (M, d) => { if (MR(Amax(d), d).MRd < M) return null; let a = 0, b = Amax(d); for (let i = 0; i < 60; i++) { const m = (a + b) / 2; MR(m, d).MRd < M ? a = m : b = m; } return b; };
  const mini = d => Math.max(0.26 * R.fctm / I.fyk, 0.0013) * d, Mx = quatre ? pic("x") : D.MEd, My = quatre ? pic("y") : conc ? D.trans * R.t.MRd : 0;
  const pas = (n, m) => Math.min(n * I.h, m), s1 = conc ? pas(2, .25) : pas(3, .4), s2 = conc ? (quatre ? s1 : pas(3, .4)) : quatre ? s1 : pas(3.5, .45);     // écartement maximal, 9.3.1.1 (3)
  const sens = (M, d, o0, smax, plancher) => {
    const As = cherche1(M, d), min = plancher ?? mini(d), requis = As === null ? null : Math.max(As, min), choix = [];
    if (requis !== null) for (const o of [6, 8, 10, 12, 14, 16]) {
      const dn = d + (o0 - o) / 2000, A1 = cherche1(M, dn); if (A1 === null) continue;
      const s = Math.floor(Math.min(aire1(o) / Math.max(A1, plancher ?? mini(dn)), smax) * 100 + 1e-9) / 100; if (s >= .07) choix.push({ o, s, A: aire1(o) / s, d: dn });
    }
    return { M, As, min, requis, smax, choix: choix.sort((a, b) => a.A - b.A).slice(0, 4) };
  };
  const X = sens(Mx, I.d, I.o1, s1), Y = sens(My, I.dr, I.o2, s2, quatre ? undefined : 0.2 * (X.requis ?? 0));   // deux côtés : répartition d'au moins 20 % des porteurs (9.3.1.1 (2))
  // Treillis : la dalle entière est recalculée avec le panneau posé grands fils dans le sens porteur, au même enrobage
  const poses = panneaux.map(p => {
    const As = aire1(p.D) * 1000 / p.E, Asr = aire1(p.d) * 1000 / p.e, d = I.d + (I.o1 - p.D) / 2000, dr = d - (p.D + p.d) / 2000;
    if (As < mini(d) || Asr < (quatre ? mini(dr) : .2 * (X.requis ?? 0)) || p.E / 1000 > s1 + 1e-9 || p.e / 1000 > s2 + 1e-9) return null;
    const J = { ...I, As, Asr, d, dr }, R2 = { ...resistances(J), champs4: R.champs4 }, v = verifier(J, 1, { R: R2, sansFleche: true, n: 240, mobile: true }), taux = Math.max(...v.travees.flatMap(T => [T.tM, T.trans]));
    return taux <= 1 && R2.d.xd <= lim ? { nom: p.nom, annee: p.annee, As, Asr, taux } : null;
  }).filter(Boolean).sort((a, b) => a.As + a.Asr - b.As - b.Asr).slice(0, 4);
  return { quatre, X, Y, poses, s1, s2 };
}
