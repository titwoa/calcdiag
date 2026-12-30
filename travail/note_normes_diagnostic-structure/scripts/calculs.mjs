// calculs.mjs — calcule les exemples du rapport avec les moteurs du site CalcDiag, et écrit donnees/exemples.json, lu par note_normes_diagnostic-structure.typ.
// Un seul bâtiment : trame de 5 × 5 m, deux niveaux, dalle portée par des poutres. Unités : m, kN, MPa.
import { register } from "node:module";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
const CALCDIAG = new URL("../../../web/", import.meta.url), ICI = new URL("../donnees/", import.meta.url);
await import(new URL("controles/lignes.mjs", CALCDIAG));                  // ouvre l'import des .json dont les moteurs ont besoin
const moteur = n => import(new URL(`src/calcul/moteur${n}.js`, CALCDIAG));
const [base, plancher, poteau, semelle, filante, dallage] = await Promise.all(["", "-plancher", "-poteau", "-semelle", "-filante", "-dallage"].map(moteur));
const E = JSON.parse(readFileSync(new URL("entrees.json", ICI), "utf8")), HA = o => Math.PI * o * o / 4 * 1e-6;
const taux = V => Object.fromEntries(V.map(v => [v.id, { taux: v.taux, a: v.a, b: v.b, u: v.u, etat: v.etat ?? "" }]));

const D = E.dalle, P = E.poutre, m = E.materiaux;
const I = { e: E.trame, Lp: E.trame, h: D.h, chape: 0, bw: P.b, hp: P.h, grev: D.revetement, As: D.As / 1e4, d: D.d, Asr: D.Asr / 1e4, dr: D.dr, anc: 1, Asp: P.n * HA(P.o), dp: P.d, Asw: 2 * HA(P.cadre), s: P.pas, fck: m.fck, fyk: m.fyk,
  mode: "repartie", q: 0, Q: 0, plat: .2, a: 1, c: 1, qs: 0, lx: 1, ly: 1, x: E.trame / 2, y: E.trame / 2, psi2: .3, cotes: 2, barre: "relief", Qk: 0 };
const usages = E.usages.map(u => { const J = { ...I, q: u.q, psi2: u.psi2 }, r = plancher.verifier(J); return { ...u, V: taux(r.V), sans: undefined }; });
const R = plancher.resistances(I);
const capacite = Object.fromEntries(["dM", "dF", "dA", "pM", "pV", "pF"].map(id => { let a = 0, b = 60; for (let i = 0; i < 40; i++) { const q = (a + b) / 2; plancher.verifier({ ...I, q }).V.find(v => v.id === id).taux > 1 ? b = q : a = q; } return [id, a]; }));
const g = E.machine, F = g.phi * g.roue, machine = { F, V: taux(plancher.verifier({ ...I, mode: "pied", Q: F }).V) };

const niveau = R.gp * E.trame, NG = E.niveaux * niveau, S = E.semelle, C = E.poteau;
const appuis = E.usages.map(u => {
  const NQ = E.niveaux * u.q * E.trame ** 2, p = poteau.verifier({ b: C.cote, h: C.cote, H: C.H, c: C.c, phi: C.o / 1000, nx: 2, ny: 2, fck: m.fck, fyk: m.fyk, beta: 1, phief: 1.5, NG, NQ, M: 0, ex: 0 });
  const s = semelle.verifier({ A: S.cote, B: S.cote, a: C.cote, b: C.cote, h: S.h, dA: S.d, dB: S.d, ht: S.terre, gt: 18, AsA: S.As / 1e4, AsB: S.As / 1e4, NG: NG + p.pp, NQ, fck: m.fck, fyk: m.fyk, sol: S.sol, barre: "relief" });
  const N = s.Nser + s.pp + s.terre, e = S.moment / N;
  return { nom: u.nom, NG: NG + p.pp, NQ, NEd: p.NEd, poteau: taux(p.V), lam: p.D.lam, lim: p.D.lim, semelle: taux(s.V), p: s.p, e, pe: s.p / (1 - 2 * e / S.cote) };
});
const f = E.filante, fil = filante.verifier({ B: f.B, t: f.t, h: f.h, d: f.d, ht: 0, gt: 18, ex: f.ex, L: 10, As: f.As / 1e4, NG: f.G, NQ: f.Q, fck: m.fck, fyk: m.fyk, sol: S.sol, barre: "relief" });

const p = E.poinconnement, po = base.poinconnement(p.beta * p.V, p.c, p.d, p.rho, p.rho, m.fck), vmax = .4 * .6 * (1 - m.fck / 250) * m.fck / base.GC, v0 = p.beta * p.V / (4 * p.c * p.d) / 1000;

const T = E.dallage, sol = { H: T.H, fck: T.fck, couches: T.couches.map(c => ({ ...c, ep: c.ep ?? null })), Lx: T.panneau, Ly: T.panneau, mode: "pied", Q: T.roue }, RD = dallage.dallage(sol), non = { g: false, d: false, b: false, h: false }, oui = { g: true, d: true, b: true, h: true }, mi = T.panneau / 2;
const place = (nom, x, y, j) => ({ nom, taux: base.pire(dallage.verifier({ ...sol, x, y, j }, 1, RD).V).taux });
const places = [place("Milieu du panneau", mi, mi, non), place("Bord, joint relié", .1, mi, oui), place("Bord, joint libre", .1, mi, non), place("Angle, joints reliés", .1, .1, oui), place("Angle, joints libres", .1, .1, non)];

// ---- Aller au bout : charge admissible, solution, et vérification après travaux ----
const cherche = (ok, a, b) => { for (let i = 0; i < 50; i++) { const m = (a + b) / 2; ok(m) ? a = m : b = m; } return a; }, tauxDe = (J, id) => plancher.verifier(J).V.find(v => v.id === id).taux, U = E.usages.at(-1), J3 = { ...I, q: U.q, psi2: U.psi2 };
const besoin = { AsDalle: cherche(A => tauxDe({ ...J3, As: A }, "dM") > 1, 1e-4, 4e-3) * 1e4, AsPoutre: cherche(A => tauxDe({ ...J3, Asp: A }, "pM") > 1, 1e-4, 1e-2) * 1e4, pasCadres: P.pas / tauxDe(J3, "pV") };
const Fadm = cherche(Q => plancher.verifier({ ...I, mode: "pied", Q }).V.filter(v => v.r).every(v => v.taux <= 1), 0, 200);
// Renfort : un profilé à mi-portée de la dalle, posé sur deux poteaux et deux semelles neufs. La dalle, fissurée au-dessus de lui, porte alors sur deux travées simples.
const A = E.renfort, demi = E.trame / 2, L = E.trame, ga = R.g * demi + A.poids, fyA = 235, MRdA = A.Wpl * fyA / 1000, VRdA = A.Av * fyA / Math.sqrt(3) / 10;
const avec = plancher.verifier({ ...J3, e: demi, x: demi / 2 }), Ra = plancher.resistances({ ...J3, e: demi });
const pa = 1.35 * ga + 1.5 * U.q * demi, qa = ga + U.q * demi, Ma = pa * L ** 2 / 8, Va = pa * L / 2, wa = 5 * qa * L ** 4 / (384 * 210e6 * A.I * 1e-8) * 1000;
// Autour de la machine, la charge affichée reste permise (A.autour)
const pm = 1.35 * ga + 1.5 * A.autour * demi, Mm = pm * L ** 2 / 8 + 1.5 * F * L / 4, Vm = pm * L / 2 + 1.5 * F, wm = (5 * (ga + A.autour * demi) * L ** 4 / 384 + F * L ** 3 / 48) / (210e6 * A.I * 1e-8) * 1000;
const NserA = E.niveaux * qa * L / 2 + Math.max(0, F / 2 - (U.q - A.autour) * demi * L / 2), coteA = Math.ceil(Math.sqrt(NserA / (S.sol - 25 * S.h - 18 * S.terre)) * 10) / 10;
const NG2 = E.niveaux * Ra.gp * L, NQ2 = E.niveaux * U.q * demi * L, semelleDe = (cote, G, Q) => semelle.verifier({ A: cote, B: cote, a: C.cote, b: C.cote, h: S.h, dA: S.d, dB: S.d, ht: S.terre, gt: 18, AsA: S.As / 1e4, AsB: S.As / 1e4, NG: G, NQ: Q, fck: m.fck, fyk: m.fyk, sol: S.sol, barre: "relief" });
const pc = 25 * C.cote ** 2 * C.H, sol2 = semelleDe(S.cote, NG2 + pc, NQ2), pot2 = poteau.verifier({ b: C.cote, h: C.cote, H: C.H, c: C.c, phi: C.o / 1000, nx: 2, ny: 2, fck: m.fck, fyk: m.fyk, beta: 1, phief: 1.5, NG: NG2, NQ: NQ2, M: 0, ex: 0 });
const coteSansRenfort = Math.ceil(cherche(c => semelleDe(c, NG + pc, E.niveaux * U.q * L * L).V[0].taux > 1, 1, 4) * 20) / 20;
// Poteau neuf sous le profilé : flambement par l'axe faible, courbe c, longueur H (EN 1993-1-1, 6.3.1)
const PN = A.poteau, NPN = 1.35 * E.niveaux * ga * L / 2 + 1.5 * E.niveaux * U.q * demi * L / 2, lamN = C.H * 100 / PN.iz / (Math.PI * Math.sqrt(210000 / fyA)), phiN = .5 * (1 + .49 * (lamN - .2) + lamN ** 2), chiN = 1 / (phiN + Math.sqrt(phiN ** 2 - lamN ** 2));
const potNeuf = { nom: PN.nom, N: Math.max(NPN, NPN - Va + Vm), lam: lamN, chi: chiN, NRd: chiN * PN.A * fyA / 10 };
const Mcumul = Ma + 1.5 * F * L / 4, Fpied = cherche(Q => plancher.verifier({ ...I, e: demi, x: demi / 2, mode: "pied", Q }).V.filter(v => v.r).every(v => v.taux <= 1), 0, 200);
const renfort = { ...A, cumul: { M: Mcumul, taux: Mcumul / MRdA }, Fpied, potNeuf, MRd: MRdA, VRd: VRdA, stockage: { p: pa, M: Ma, V: Va, w: wa }, machine: { M: Mm, V: Vm, w: wm }, wlim: L * 1000 / 300, apres: taux(avec.V), semelle: taux(sol2.V), poteau: taux(pot2.V), neuve: { N: NserA, cote: coteA, p: NserA / coteA ** 2 + 25 * S.h + 18 * S.terre } };
// Poinçonnement : armatures (6.4.5) ou platine rigide sous la dalle
const fywd = Math.min(250 + .25 * p.d * 1000, m.fyk / 1.15), GJ = p.goujons, sr = GJ.pas, Asw = (po.vEd - .75 * po.vRd) * po.u1 * sr / (1.5 * fywd) * 1e6, uout = p.beta * p.V / (po.vRd * 1000 * p.d), rout = (uout - 4 * p.c) / (2 * Math.PI);
// 9.4.3 : dernier contour à 1,5 d au plus de u_out ; goujons d'un même contour à 1,5 d au plus les uns des autres
const contours = Math.max(2, Math.ceil((rout - 1.5 * p.d - GJ.premier) / sr) + 1), rmax = GJ.premier + (contours - 1) * sr, stmax = 1.5 * p.d;
if (rmax > 2 * p.d || sr > .75 * p.d || GJ.premier < .3 * p.d || GJ.premier > .5 * p.d) throw new Error('goujons : disposition hors de la figure 9.10');
const nb = 4 * Math.ceil(Math.max(8, Asw / (HA(GJ.o) * 1e6), (4 * p.c + 2 * Math.PI * rmax) / stmax) / 4), vcs = .75 * po.vRd + 1.5 * nb * HA(GJ.o) * fywd / (sr * po.u1);
const cote = cherche(c => base.poinconnement(p.beta * p.V, c, p.d, p.rho, p.rho, m.fck).taux > 1, p.c, 2), coteP = Math.ceil(cote * 20) / 20;
// Épaisseur de la platine, console de longueur a au nu du poteau. Uniforme : EN 1993-1-8, 6.2.5 (4), c = t √(fy / 3 fjd). Au bord : toute la charge sur le pourtour, là où la dalle appuie en fléchissant ;
// moment de la bande au-delà du nu (son bord et ses deux retours), repris par la seule largeur du poteau, section plastique.
const PL = p.platine, aP = (coteP - p.c) / 2, VP = p.beta * p.V, pP = VP / coteP ** 2, tUni = aP * Math.sqrt(3 * pP / (PL.fy * 1000)), qP = VP / (4 * coteP), MP = qP * coteP * aP + 2 * qP * aP ** 2 / 2;
const tBord = Math.sqrt(4 * MP / (p.c * PL.fy * 1000)), MRdP = p.c * PL.ep ** 2 * PL.fy * 1000 / 4, wP = MP / aP * aP ** 3 / (3 * 210e6 * p.c * PL.ep ** 3 / 12) * 1000;
if (PL.ep < Math.max(tUni, tBord)) throw new Error(`platine : ${PL.ep * 1000} mm, il en faut ${(tBord * 1000).toFixed(1)}`);
const platine = { ...PL, a: aP, p: pP, tUni, q: qP, M: MP, tBord, MRd: MRdP, taux: MP / MRdP, w: wP, masse: coteP ** 2 * PL.ep * 7850 };
const remede = { platine, contours, premier: GJ.premier, stmax, rout, fywd, sr, Asw, nb, vcs, taux: po.vEd / vcs, uout, Vadm: p.V / po.taux, cote, coteP, tauxP: base.poinconnement(p.beta * p.V, coteP, p.d, p.rho, p.rho, m.fck).taux };
// Dallage : roue admissible à chaque place, puis épaisseur qu'il faudrait dans l'angle libre
const lieux = [[mi, mi, non], [.1, mi, oui], [.1, mi, non], [.1, .1, oui], [.1, .1, non]];
places.forEach((l, i) => { const [x, y, j] = lieux[i]; l.Qadm = cherche(Q => base.pire(dallage.verifier({ ...sol, Q, x, y, j }, 1, RD).V).taux <= 1, 0, 500); });
const recul = 50, Trecul = Math.max(...[[recul / 100, mi], [recul / 100, recul / 100]].map(([x, y]) => base.pire(dallage.verifier({ ...sol, x, y, j: non }, 1, RD).V).taux));
const Hreq = Math.ceil(cherche(H => base.pire(dallage.verifier({ ...sol, H, x: .1, y: .1, j: non }).V).taux > 1, .1, .5) * 100) / 100;
const v1 = plancher.verifier({ ...I, q: E.usages[0].q }), detail = { rho: R.v.rho, k: R.v.k, vRd: Math.max(R.v.v, R.v.vmin), x: R.d.x, z: R.d.z, xp: R.p.x, zp: R.p.z, phi: R.phiD, Eeff: R.Ed, Ecm: R.Ecm, I1: R.sd.I1 * 1e4, I2: R.sd.I2 * 1e4, Mcr: R.McrD, Mqp: (R.g + .3 * E.usages[0].q) * R.L ** 2 / 8, w: v1.V.find(v => v.id === "dF").a, zc: R.pv.z, VRds: R.pv.VRds, VRdmax: R.pv.VRdmax };

const x = { recul: { cm: recul, taux: Trecul }, detail, besoin, Fadm, renfort, remede, Hreq, coteSansRenfort, dalle: { L: R.L, g: R.g, MRd: R.d.MRd, beff: R.beff }, poutre: { g: R.gp, MRd: R.p.MRd, As: I.Asp * 1e4 }, usages, capacite, machine, appuis, filante: { V: taux(fil.V), p: fil.p, NEd: fil.NEd }, poinconnement: { ...po, vmax, v0 }, dallage: { places, sl: RD.sl, Asmin: .004 * T.H * 1e4 } };

// Contrôles à la main, écrits à part des moteurs
const proche = (nom, a, b, t = .01) => { if (Math.abs(a / b - 1) > t) throw new Error(`${nom} : ${a} au lieu de ${b}`); };
const u = usages[0], qd = 1.35 * (25 * D.h + D.revetement) + 1.5 * u.q; proche("MEd dalle", u.V.dM.a, qd * R.L ** 2 / 8);
const qp = 1.35 * ((25 * D.h + D.revetement) * E.trame + 25 * P.b * (P.h - D.h)) + 1.5 * u.q * E.trame; proche("MEd poutre", u.V.pM.a, qp * E.trame ** 2 / 8); proche("VEd poutre", u.V.pV.a, qp * E.trame / 2);
const xd = D.As / 1e4 * m.fyk / 1.15 / (.8 * m.fck / 1.5); proche("MRd dalle", R.d.MRd, D.As / 1e4 * m.fyk / 1.15 * 1000 * (D.d - .4 * xd));
proche("contour", po.u1, 4 * p.c + 4 * Math.PI * p.d); proche("vRd,c", po.vRd, .12 * Math.min(2, 1 + Math.sqrt(.2 / p.d)) * Math.cbrt(100 * p.rho * m.fck));
proche("NEd poteau", appuis[0].NEd, 1.35 * (E.niveaux * qp0() + 25 * C.cote ** 2 * C.H) + 1.5 * E.niveaux * u.q * E.trame ** 2);
proche("MRd poutre", R.p.MRd, I.Asp * m.fyk / 1.15 * 1000 * (P.d - .4 * I.Asp * m.fyk / 1.15 / (.8 * R.beff * m.fck / 1.5)));
proche("armatures de poinçonnement", 1.5 * Asw / 1e6 * fywd / (sr * po.u1) + .75 * po.vRd, po.vEd); proche("pression de la semelle", appuis[0].p, (appuis[0].NG + appuis[0].NQ) / S.cote ** 2 + 25 * S.h + 18 * S.terre * (1 - C.cote ** 2 / S.cote ** 2));
function qp0() { return ((25 * D.h + D.revetement) * E.trame + 25 * P.b * (P.h - D.h)) * E.trame; }
mkdirSync(ICI, { recursive: true }); writeFileSync(new URL("exemples.json", ICI), JSON.stringify(x, null, 1) + "\n");
console.log("donnees/exemples.json écrit, 10 contrôles à la main réussis");
