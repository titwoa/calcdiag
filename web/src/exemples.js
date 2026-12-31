// Valeurs citées dans les textes ({exemple:…}) : calculées par les moteurs, sur l'exemple affiché à l'ouverture de chaque onglet.
import donnees from "./donnees.json";
import { champs as cPoutrelles } from "./calcul/poutrelles.js";
import { champs as cDalle } from "./calcul/plancher.js";
import { aire, fr } from "./calcul/commun.js";
import { champs as cPoutre } from "./calcul/poutre.js";
import { champs as cPoteau } from "./calcul/poteau.js";
import { champs as cSemelle } from "./calcul/semelle.js";
import { champs as cFilante } from "./calcul/filante.js";
import { admissible as admFilante, armatures as armFilante, largeur, verifier as verFilante } from "./calcul/moteur-filante.js";
import { champs as cDallage, entrees as eDallage } from "./calcul/dallage.js";
import { admissibleIci as admDallage, ensemble as verDallage } from "./calcul/moteur-dallage.js";
import { admissible as admPoutre, armatures as armPoutre, verifier as verPoutre } from "./calcul/moteur-poutre.js";
import { admissible as admPoteau, pliReel, recoupe, verifier as verPoteau } from "./calcul/moteur-poteau.js";
import { admissible as admSemelle, armatures as armSemelle, dimensions, verifier as verSemelle } from "./calcul/moteur-semelle.js";
import { admissible as admPoutrelles, retraitDalle, verifier as verPoutrelles } from "./calcul/moteur-poutrelles.js";
import { surPoteau } from "./calcul/moteur-ouvrage.js";
import { admissible as admDalle, verifier as verDalle } from "./calcul/moteur-plancher.js";
import { champs as cPortance } from "./calcul/portance.js";
import { champs as cProfile } from "./calcul/profile.js";
import { champs as cLongrine } from "./calcul/longrine.js";
import { profilDe } from "./calcul/acier.js";
import { champs as cMur } from "./calcul/mur.js";
import { champs as cLinteau } from "./calcul/linteau.js";
import { verifier as verLinteau, perteLimite } from "./calcul/moteur-linteau.js";
import { verifier as verMur } from "./calcul/moteur-mur.js";
import { largeur as largPortance, verifier as verPortance } from "./calcul/moteur-portance.js";
import { E as EA, admissible as admAcier, verifier as verAcier } from "./calcul/moteur-acier.js";
import { champs as cSolive, entrees as eSolive } from "./calcul/solive.js";
import { mesure as mesureBois, regler, verifier as verBois } from "./calcul/moteur-bois.js";
import { admissible as admLongrine, verifier as verLongrine } from "./calcul/moteur-longrine.js";

import { etatDe, sansPage } from "./calcul/onglet.js";
import { vide } from "./calcul/releve.js";
import pagePlancherbois from "./calcul/plancherbois.js";
import pageFeu from "./calcul/feu.js";
import pageContinue from "./calcul/continue.js";
import pageAssemblage from "./calcul/assemblage.js";
import pageArc from "./calcul/arc.js";
import pageSoutenement from "./calcul/soutenement.js";
import { verifier as verSoutenement } from "./calcul/moteur-soutenement.js";
import { verifier as verPb } from "./calcul/moteur-plancherbois.js";
import { tenue, verifier as verFeu } from "./calcul/moteur-feu.js";
import { verifier as verContinue } from "./calcul/moteur-continue.js";
import { verifier as verAssemblage } from "./calcul/moteur-assemblage.js";
import { verifier as verArc } from "./calcul/moteur-arc.js";

const val = c => Object.fromEntries(Object.values(c).flat().map(x => [x[0], x[2]])), bas = v => fr(Math.floor(v * 10 + 1e-9) / 10, 1);
const p = val(cPoutrelles), P = { ...p, chi: p.chi / 100, ht: p.ht / 100, hf: p.hf / 100, I: p.I * 1e-8, As: aire(p.oL) * 100 / p.eL, As2: aire(p.oT) * 100 / p.eT, dt: p.dt / 100, plat: p.plat / 100 };
const d = val(cDalle), D = { ...d, h: d.h / 100, chape: d.chape / 100, bw: d.bw / 100, hp: d.hp / 100, As: aire(d.o1) * 100 / d.e1, d: d.d / 100, anc: 1, Asr: aire(d.o2) * 100 / d.e2, dr: d.dr / 100, Asp: d.np * aire(d.op), dp: d.dp / 100, Asw: 2 * aire(d.oc), s: d.ec / 100, plat: d.plat / 100, mode: "repartie", q: 1 };
const seule = V => Math.max(...V.filter(v => v.ou === "dalle" && v.r).map(v => v.taux));      // dalle seule, sans la poutre
let lo = 0, hi = 100; for (let i = 0; i < 40; i++) { const m = (lo + hi) / 2; seule(verDalle(D, m, { sansFleche: true }).V) <= 1 ? lo = m : hi = m; }
const m164 = donnees.dta.filter(m => m.montage === "16+4" && m.ht === 20).map(m => m.MRdu);
// Exemple affiché à l'ouverture de chaque onglet, étape par étape
const f1 = v => fr(v, 1), f2 = v => fr(v, 2), de = (r, id) => r.V.find(v => v.id === id);
const o0 = val(cPoutre), o = { ...o0, beff: 0, hf: 0 }, O = { n: o0.n, o: o0.o, oc: o0.oc, br: o0.br, mode: "repartie", L: o.L, b: o.b / 100, h: o.h / 100, beff: o.beff / 100, hf: o.hf / 100, As: o.n * aire(o.o), d: o.d / 100, na: o.na, phi: o.o / 1000, la: o.la / 100, crosse: 0, Asw: o.br * aire(o.oc), s: o.ec / 100, fck: o.fck, fyk: o.fyk, g: o.g, q: o.q, Q: o.Q, x: o.x, psi2: o.psi2 }, ro = verPoutre(O), zo = armPoutre(O, ro);
const t = val(cPoteau), Pt = { b: t.b / 100, h: t.h / 100, H: t.H, beta: 1, nx: t.nx, ny: t.ny, phi: t.o / 1000, c: t.c / 100, fck: t.fck, fyk: t.fyk, phief: t.phief, ep: 0, ej: 0, NG: t.NG, NQ: t.NQ, M: t.M }, rt = verPoteau(Pt);
const sol = v => ({ EM: v.EM, al: v.al, psi2: v.psi2, terrain: { methode: "pressio", nature: "argile", pl: v.pl, encastre: false } });
const fi = val(cFilante), Fi = { B: fi.B, t: fi.t / 100, h: fi.h / 100, d: fi.d / 100, ht: fi.ht / 100, gt: 18, ex: fi.ex / 100, L: fi.L, As: aire(fi.o) * 100 / fi.eo, fck: fi.fck, fyk: fi.fyk, ...sol(fi), NG: fi.NG, NQ: fi.NQ }, rf = verFilante(Fi);
const s = val(cSemelle), Se = { A: s.A, B: s.B, h: s.h / 100, a: s.a / 100, b: s.b / 100, ht: s.ht / 100, gt: 18, AsA: aire(s.oA) * 100 / s.eA, AsB: aire(s.oB) * 100 / s.eB, dA: s.dA / 100, dB: s.dB / 100, fck: s.fck, fyk: s.fyk, ...sol(s), NG: s.NG, NQ: s.NQ }, rs = verSemelle(Se);
const Dm = { ...D, mode: "machine", q: d.q }, rd = verDalle(Dm), Pm = { ...P, mode: "machine" }, rp = verPoutrelles(Pm);
const dl = val(cDallage), Dl = eDallage(dl, "machine", "panda", { scie: 1, coupe: 0 }), rl = verDallage(Dl), sols = ['machine', 'repartie'].map(m => [.5, 2].map(k => verDallage(eDallage({ ...dl, q2: dl.q2 * k, q1: dl.q1 }, m, 'panda', { scie: 1, coupe: 0 })).V.reduce((a, v) => Math.max(a, v.taux), 0))), coin = verDallage({ ...Dl, x: Dl.a / 2 + .15, y: Dl.c / 2 + .15 });
// Cas de base des planchers : charge répartie de 2,5 kN/m² ; chaîne de la descente de charges
const Dr = { ...D, q: 2.5 }, br = verDalle(Dr), Pr = { ...P, mode: "repartie", q: 2.5, psi2: .3 }, bp = verPoutrelles(Pr), max = r => Math.max(...r.V.map(v => v.taux));
const de0 = surPoteau({ g: 25 * D.h + D.grev, poutre: 25 * D.bw * (D.hp - D.h), q: 2.5, e: D.e, Lp: D.Lp, pose: [] }, { n: 1, fe: 1, fl: 1, cont: 1, gt: 0, qt: 0, plus: 0, poteau: 0 });
const sl = val(cPortance), Sl = { ...sl, ...sol(sl) }, rl0 = verPortance(Sl), libre = { nuance: "S235" };
const ac = { ...val(cProfile), pe: 0 }, Ac = { mode: "repartie", L: ac.L, ...profilDe(ac, libre), tenue: "libre", la: ac.la / 100, g: ac.g, q: ac.q, lT: ac.lT, lA: ac.lA }, ra = verAcier(Ac);
const lg = val(cLongrine), Lo = { ...P, ...lg, mode: "machine", chi: P.chi, ht: P.ht, hf: P.hf, I: P.I, plat: lg.plat / 100, ...profilDe(lg, libre) }, rg = verLongrine(Lo), EIp = rg.Ecm * 1000 * Lo.I, EIl = EA * 1000 * rg.S.Iy;
const so = regler(eSolive(val(cSolive), "repartie").I), so0 = verBois({ ...so, R: null }), so1 = verBois(so), soE = X => verBois({ ...so, R: { ...so.R, X: { ...so.R.X, ...X } } }).V.filter(v => v.ou === "eclisse").reduce((a, v) => Math.max(a, v.taux), 0), soM = mesureBois(so, 0, 0);
const mr = val(cMur), Mu = { t: mr.t / 100, h: mr.h, Lw: mr.Lw, w: 0, matiere: "brique", joint: true, fb: mr.fb, fm: mr.fm, gM: mr.gM, gm: mr.gm, plancher: "bois", sain: true, NGs: mr.NGs, NQs: mr.NQs, NGf: mr.NGf, NQf: mr.NQf, a: mr.a / 100, lb: mr.lb / 100, pb: mr.pb / 100, a1: mr.a1, s: mr.s, P: null }, rm = verMur(Mu), rmP = verMur({ ...Mu, P: { G: mr.PG, Q: mr.PQ } });
const lt = val(cLinteau), Li = { ...lt, mode: "repartie", a: lt.a / 100, b: lt.b / 100, h: lt.h / 100, d: lt.d / 100, phi: lt.o / 1000, phic: lt.oc / 1000, s: lt.ec / 100, la: lt.la / 100, crosse: 0, barre: "relief", tm: lt.tm / 100, decharge: "triangle", matiere: "brique", joint: true }, rli = verLinteau(Li), rli2 = verLinteau({ ...Li, decharge: "hauteur" });
const ouverte = (id, faire, mode = "", plus = {}) => { const { o, C } = sansPage(faire), S = etatDe(vide(), id, o); if (mode) { S.mode = mode; o.surMode?.(S.E, mode); } Object.assign(C, S.choix); return o.entrees({ ...S.E, ...plus }, mode); };      // données de l'exemple affiché, dans les unités du moteur
const pb = verPb(ouverte("plancherbois", pagePlancherbois)), pbe = verPb(ouverte("plancherbois", pagePlancherbois, "", { hent: 14 })), [fd, fc, fw] = ["dalle", "poteau", "bois"].map(m => ouverte("feu", pageFeu, m)), [rfd, rfc, rfw] = [fd, fc, fw].map(I => verFeu(I)), co = verContinue(ouverte("continue", pageContinue)), [as1, as2, as3] = ["traction", "about", "soudure"].map(m => verAssemblage(ouverte("assemblage", pageAssemblage, m))), ar = verArc(ouverte("arc", pageArc, "repartie")), Mp = ouverte("soutenement", pageSoutenement, "poids"), mp = verSoutenement(Mp), ml = verSoutenement(ouverte("soutenement", pageSoutenement, "console"));
const defauts = Object.fromEntries(Object.entries({ poutre: cPoutre, plancher: cDalle, poutrelles: cPoutrelles, semelle: cSemelle }).flatMap(([n, c]) => Object.entries(val(c)).map(([k, v]) => [`c_${n}_${k}`, fr(v, String(v).split(".")[1]?.length ?? 0)])));      // {exemple:c_poutre_L} : valeur affichée à l'ouverture
const controles = Object.fromEntries(Object.entries(donnees.controles).flatMap(([k, [n, e]]) => [[`n_${k}`, fr(n, 0)], [`e_${k}`, e]]));
export const exemples = {
  ...controles, ...defauts,
  pt_As: f2(rt.As * 1e4), pt_NR: fr(rt.NRd, 0), pt_n: f2(rt.D.n), pt_om: f2(rt.D.om), pt_Kr: f2(rt.D.Kr), pt_Kp: f2(rt.D.Kphi), pt_d: fr(rt.D.d * 1000, 0),
  po_Areq: f2(zo.As * 1e4), po_Amin: f2(zo.min * 1e4), po_choix: `${zo.choix[0].n} HA ${zo.choix[0].o}`, po_Achoix: f2(zo.choix[0].A * 1e4), po_aw: f2(zo.aw * 1e4), po_VRc: f1(ro.VRc), po_tF: f2(de(ro, "F").taux),
  po_x: f1(ro.R.x * 100), po_VRs: f1(ro.T.VRds), po_VRm: f1(ro.T.VRdmax), po_fbd: f2(ro.K.fbd), po_phi: f2(ro.phi), po_E: f1(ro.E / 1000), po_Mcr: f1(ro.Mcr),
  dr_g: f2(br.R.g), dr_gp: f2(br.R.gp), dr_L: f2(br.R.L), dr_p: f2(br.D.u), dr_M: f1(br.D.MEd), dr_V: f1(br.DV.VEd), dr_As: f2(D.As * 1e4), dr_z: fr(br.R.d.z, 3), dr_tM: f2(br.D.tM), dr_VR: f1(br.R.v.VRd), dr_tV: f2(br.DV.tV), dr_pM: f1(br.P.MEd), dr_pR: f1(br.R.p.MRd), dr_ptM: f2(br.P.tM), dr_pV: f1(br.PV.VEd), dr_pVR: f1(br.R.pv.VRd), dr_ptV: f2(br.PV.tV),
  dr_f: f1(br.D.f.max), dr_f250: f1(br.D.f.l250), dr_a: f1(br.D.f.ajout), dr_a500: f1(br.D.f.l500), dr_pf: f1(br.P.f.max), dr_pf250: f1(br.P.f.l250), dr_pa: f1(br.P.f.ajout), dr_pa500: f1(br.P.f.l500), dr_t: f2(max(br)), dr_adm: bas(admDalle(Dr).tout.val),
  pr_q: f2(2.5 * P.chi), pr_M: f1(bp.MEd), pr_V: f1(bp.VEd), pr_tM: f2(de(bp, "M").taux), pr_tV: f2(de(bp, "V").taux), pr_Ms: f1(bp.Mser), pr_tS: f2(de(bp, "S").taux), pr_Mq: f1(bp.Mqp), pr_tP: f2(de(bp, "P").taux), pr_f: f1(bp.wmax), pr_ret: f2(bp.ret.w), pr_ret6: f1(retraitDalle({ ...P, age: .5 }).w), pr_t: f2(max(bp)),
  dl_phi: f2(rl.phi), dl_Eb: fr(rl.Eb, 0), dl_K: fr(rl.K, 0), dl_M8: f2(rl.Q / 8), dl_M: f2(rl.C.M), se_tX: f2(de(rs, "X").taux), se_x: f1(rs.P.x * 100), se_vE: f2(rs.P.vEd), se_vR: f2(rs.P.vRd), fi_tX: f2(de(rf, "X").taux),
  de_S: f2(de0.S), de_pl: f1(de0.planchers), de_po: f1(de0.poutres), de_G: f1(de0.NG), de_Q: f1(de0.NQ),
  po_g: fr(ro.g), po_pu: f1(ro.elu.u), po_MEd: f1(ro.MEd), po_VEd: f1(ro.VEd), po_As: fr(O.As * 1e4), po_z: fr(ro.R.z, 3), po_MRd: f1(ro.R.MRd), po_tM: f2(de(ro, "M").taux), po_VRd: f1(ro.T.VRd), po_V45: f1(ro.T.VRds / ro.T.cot), po_tV: f2(de(ro, "V").taux),
  po_tK: f2(de(ro, "K").taux), po_lb: fr(ro.K.lbd * 100, 0), po_F: fr(ro.K.F, 0),
  po_f: f1(ro.f.max), po_f250: f1(ro.f.l250), po_a: f1(ro.f.ajout), po_a500: f1(ro.f.l500), po_adm: bas(admPoutre(O).tout.val),
  da_MRd: f1(de(rd, "dM").b), da_bem: f2(rd.D.files[0].bem), da_P: f1(rd.D.cas.P[0][0]), da_MEd: f1(de(rd, "dM").a), da_tM: f2(de(rd, "dM").taux), da_VEd: f1(de(rd, "dV").a), da_VRd: f1(de(rd, "dV").b), da_tV: f2(de(rd, "dV").taux), da_tP: f2(de(rd, "dP").taux),
  da_pM: f1(de(rd, "pM").a), da_pR: f1(de(rd, "pM").b), da_ptM: f2(de(rd, "pM").taux), da_a: f1(de(rd, "dA").a), da_a500: f1(de(rd, "dA").b), da_adm: fr(Math.floor(admDalle(Dm).tout.val), 0),
  pp_g: f2(rp.g), pp_gl: f2(rp.g * P.chi), pp_MEd: f1(rp.MEd), pp_MRd: f1(P.MRdu), pp_tM: f2(de(rp, "M").taux), pp_VEd: f1(rp.VEd), pp_VRd: f1(rp.VRd), pp_tV: f2(de(rp, "V").taux), pp_Ms: f1(rp.Mser), pp_Mc: f1(P.Mfic), pp_tS: f2(de(rp, "S").taux), pp_Mq: f1(rp.Mqp), pp_Mqp: f1(P.Mfiqp), pp_tP: f2(de(rp, "P").taux), pp_f: f1(rp.wmax), pp_f500: f1(rp.lim), pp_adm: bas(admPoutrelles(Pm).tout.val),
  pt_rp: fr(recoupe(Pt).NRd, 0), pt_trp: f2(recoupe(Pt).taux), pt_w: f1(1000 * pliReel(Pt, rt.D)), pt_dec: fr(1000 * verPoteau({ ...Pt, ex: .05 }).D.etot, 0), pt_dect: f2(verPoteau({ ...Pt, ex: .05 }).D.taux), pt_t0: f2(rt.NEd / rt.NRd),
  pt_pp: f1(rt.pp), pt_N: f1(rt.NEd), pt_lam: f1(rt.D.lam), pt_lim: f1(rt.D.lim), pt_M0: f1(rt.D.M0), pt_e2: fr(rt.D.e2, 4), pt_M: f1(rt.D.MEd), pt_MR: f1(rt.D.MRd), pt_t: f2(rt.D.taux), pt_ei: f1(1000 * rt.D.ei), pt_emin: fr(1000 * rt.D.e0, 0), pt_e0: f1(1000 * rt.D.M0 / rt.NEd), pt_e2mm: f1(1000 * rt.D.e2), pt_et: f1(1000 * rt.D.etot), pt_etm: fr(rt.D.etot, 4), pt_em: fr(1000 * rt.D.MRd / rt.NEd, 0), pt_adm: fr(Math.floor(admPoteau(Pt).val), 0),
  se_pp: f1(rs.pp), se_te: f1(rs.terre), se_S: f2(rs.S), se_p: f1(rs.p), se_N: fr(rs.NEd, 0), se_T: f1(rs.X.T), se_R: f1(rs.X.R), se_tP: f2(rs.P.taux), se_tS: f2(de(rs, "S").taux), se_adm: fr(Math.floor(admSemelle(Se).val), 0),
  se_kp: f2(rs.G.kp), se_qn: fr(rs.G.qnet, 0), se_q0: f1(rs.G.q0), se_ad: f1(rs.G.adm), se_w: fr(rs.w * 1000, 0),
  se_A0: f2(dimensions(Se).A0), se_A: f2(dimensions(Se).A), se_rA: f2(armSemelle(Se, rs).A.requis * 1e4), se_aA: f2(Se.AsA * 1e4), fi_B0: f2(largeur(Fi).B0), fi_B: f2(largeur(Fi).B), fi_rq: f2(armFilante(Fi, rf).requis * 1e4), fi_As: f2(Fi.As * 1e4),
  fi_W: f1(rf.pp + rf.terre), fi_p: f1(rf.p), fi_kp: f2(rf.G.kp), fi_q0: f1(rf.G.q0), fi_ad: f1(rf.G.adm), fi_tS: f2(de(rf, "S").taux), fi_w: fr(rf.w * 1000, 0), fi_N: f1(rf.NEd), fi_T: f1(rf.Td), fi_R: f1(rf.Rd), fi_adm: bas(admFilante(Fi).val),
  dl_E: f1(Dl.couches[1].Es), dl_D: f2(rl.D), dl_sl: f2(rl.sl), dl_s: f2(rl.C.sigma), dl_t: f2(rl.V[0].taux), dl_adm: fr(Math.floor(admDallage(Dl).val), 0), dl_mou: f2(sols[0][0]), dl_raide: f2(sols[0][1]), dl_smou: f2(sols[1][0]), dl_sraide: f2(sols[1][1]), dl_angle: f2(de(coin, "A").taux),
  sl_p: f1(rl0.p), sl_pu: f1(rl0.pu), sl_kp: f2(rl0.G.kp), sl_qn: fr(rl0.G.qnet, 0), sl_q0: f1(rl0.G.q0), sl_ad: f1(rl0.G.adm), sl_tS: f2(de(rl0, "S").taux), sl_tU: f2(de(rl0, "U").taux), sl_w: fr(rl0.w * 1000, 0), sl_B: f2(largPortance(Sl)),
  ac_g: f2(ra.S.g), ac_M: f1(ra.MEd), ac_V: f1(ra.VEd), ac_cs: f1(ra.C.cs), ac_ca: f1(ra.C.ca), ac_cl: ra.C.classe, ac_Mc: f1(ra.Mc), ac_tM: f2(de(ra, "M").taux), ac_Vpl: f1(ra.Vpl), ac_tV: f2(de(ra, "V").taux), ac_Mcr: f1(ra.D.Mcr), ac_la: f2(ra.D.lambda), ac_chi: f2(ra.D.chi), ac_tD: f2(de(ra, "D").taux), ac_R: f1(ra.B.FRd), ac_tR: f2(de(ra, "R").taux),
  ac_f: f1(ra.max), ac_f250: f1(ra.limT), ac_a: f1(ra.ajout), ac_a500: f1(ra.limA), ac_t: f2(max(ra)), ac_tp: String(Math.round(max(ra) * 100)), ac_adm: bas(admAcier(Ac).tout.val),
  lo_EIp: fr(EIp, 0), lo_EIl: fr(EIl, 0), lo_rap: fr(EIl / EIp, 0), lo_g: f1(rg.S.g * Lo.Lr), lo_n: rg.contact, lo_R: f1(Math.max(...rg.R)), lo_M: f1(rg.MEd), lo_MR: f1(Lo.MRdu), lo_tM: f2(de(rg, "M").taux), lo_Mq: f1(rg.Mqp), lo_Mqp: f1(Lo.Mfiqp), lo_tP: f2(de(rg, "P").taux), lo_tH: f2(de(rg, "H").taux), lo_t: f2(max(rg)), lo_nu: f2(max({ V: rp.V.filter(v => v.id !== "T") })), lo_adm: bas(admLongrine(Lo).tout.val),
  so_M0: f1(so0.MEd), so_s0: f1(so0.bM.a), so_f: f1(so0.bM.b), so_t0M: f2(so0.bM.taux), so_w0: f1(so0.fin), so_lF: f1(so0.limF), so_t0: f2(max(so0)), so_d: f1(soM.debut), so_l: f1(soM.long), so_ri: fr(100 * so1.ri, 0), so_rf: fr(100 * so1.rf, 0), so_tM: f2(so1.bM.taux), so_tR: f2(de(so1, "rM").taux), so_FB: f2(so1.FB), so_FR: f2(so1.FRd), so_tB: f2(de(so1, "lB").taux),
  so_lr: f2(so1.D.lr), so_P: fr(so1.D.P, 0), so_p: fr(so1.D.poids, 0), so_nf: so1.X.nf, so_nw: so1.X.nw, so_xM: f1(so1.X.M), so_xN: f1(so1.X.N), so_x6: f2(soE({})), so_x4: f2(soE({ nuP: "S235" })), so_xa: f2(soE({ plats: "deux" })), so_w: f1(so1.fin), so_t: f2(max(so1)),
  mu_fk: f2(rm.f.fk), mu_fd: f2(rm.f.fd), mu_ef: f1(rm.ef * 100), mu_el: f1(rm.el), mu_phiT: f2(rm.T.phi), mu_phiM: f2(rm.M.phi), mu_tT: f2(de(rm, "T").taux), mu_tM: f2(de(rm, "M").taux), mu_tB: f2(de(rm, "B").taux), mu_beta: f2(rmP.C.beta), mu_tC: f2(de(rmP, "C").taux),
  li_L: f2(rli.L), li_ht: f2(rli.C.ht), li_W: f1(rli.C.W), li_W2: f1(rli2.C.W), li_M: f1(rli.MEd), li_MR: f1(rli.R.MRd), li_tM: f2(de(rli, "M").taux), li_V: f1(rli.VEd), li_Vc: f1(rli.VRc), li_tV: f2(de(rli, "V").taux), li_lb: f1(rli.K.lbd * 100), li_tK: f2(de(rli, "K").taux), li_tC: f2(de(rli, "C").taux), li_p: f1(perteLimite(Li).p * 1000),
  pb_M: f2(pb.s.MEd), pb_sM: f2(de(pb, "sM").taux), pb_sF: f2(de(pb, "sF").taux), pb_kv: f2(pbe.N.kv), pb_sV: f2(de(pb, "sV").taux), pb_sN: f2(de(pbe, "sN").taux), pb_B: fr(pb.bande), pb_pM: f2(de(pb, "pM").taux), pb_pF: f2(de(pb, "pF").taux), pb_mA: f2(de(pb, "mA").taux), pb_f1: f1(pb.X.f1), pb_w: f2(pb.X.w),
  fe_da: f1(de(rfd, "dA").a), fe_dt: f2(de(rfd, "dA").taux), fe_ca: f1(de(rfc, "cA").a), fe_ct: f2(de(rfc, "cA").taux), fe_bd: f1(rfw.R.def * 1000), fe_bt: f2(de(rfw, "bF").taux), fe_bm: fr(Math.floor(tenue(fw)), 0),
  co_pos: f1(co.pos.M), co_neg: f1(Math.abs(co.neg.M)), co_tM: f2(de(co, "M").taux), co_tB: f2(de(co, "B").taux), co_tW: f2(de(co, "W").taux), co_w: f1(de(co, "F").a), co_tF: f2(de(co, "F").taux),
  as_tF: f2(de(as1, "F").taux), as_tP: f2(de(as1, "P").taux), as_tN: f2(de(as1, "N").taux), as_F: f1(as2.F), as_F0: f1(as2.N / as2.n), as_Pb: f2(de(as2, "P").taux), as_fw: f1(as3.fw),
  ar_e: f1(200 * ar.pire.d), ar_tL: f2(de(ar, "L").taux), ar_H: f1(ar.Hmax), ar_tC: f2(de(ar, "C").taux), ar_tS: f2(de(ar, "S").taux),
  mp_H: f2(Mp.H), mp_P: f1(mp.S.F.G + mp.S.F.Q * Mp.q), ...Object.fromEntries(["G", "RC", "S", "U", "M", "J"].map(k => [`mp_${k}`, f2(de(mp, k).taux)])), ml_M: f1(ml.v.MEd), ...Object.fromEntries(["G", "vM", "tM", "pM"].map(k => [`ml_${k}`, f2(de(ml, k).taux)])),
  dalle_seule: bas(lo), dalle_poutre: bas(admDalle(D).tout.val),
  poutrelles_bureaux: bas(admPoutrelles({ ...P, mode: "repartie", psi2: .3 }).tout.val), poutrelles_pied: bas(admPoutrelles({ ...P, mode: "pied", q: 0 }).resistance.val),
  dta_mini: fr(Math.min(...m164)), dta_maxi: fr(Math.max(...m164)),
};
