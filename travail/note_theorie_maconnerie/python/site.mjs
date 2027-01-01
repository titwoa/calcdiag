// site.mjs — refait avec les programmes du site les exemples d'ouverture (mur, arc) et les exemples du livre ; écrit donnees/site_calcules.json
import { readFileSync, writeFileSync } from "node:fs";
const S = "../../../web/src/calcul/", m = await import(S + "moteur-mur.js"), arc = await import(S + "moteur-arc.js"), lire = f => JSON.parse(readFileSync(new URL(f, import.meta.url), "utf8"));
const cas = lire("../../../web/controles/cas.json").find(c => c.id.startsWith("mur") && c.moteur === "mur"), L = lire("../donnees/exemples_livre.json"), I = cas.entrees;
const r = m.verifier({ ...I, P: null }), p = m.verifier(I), n = x => ({ NEd: x.NEd, NRd: x.NRd, e: x.e, phi: x.phi });
const A = { mode: "repartie", L0: 3, f0: .9, e: .33, b: 1, hr: .3, gm: 20, gr: 17, g: 1, q: 2.5, Q: 15, xq: .8, matiere: "brique", fb: 12, fm: 1, fk: 1.5, gM: 3, appui: "culee", sain: true, B: 1.6, Hc: 2, Ns: 60, fv0: .1, ot: 24, nt: 2, fyt: 200 }, a = arc.verifier(A), b = arc.bornes(a);
// Mur de soutènement : exemple d'ouverture de la page, puis les mêmes données changées une à une
const page = await (await import("../../../web/controles/lignes.mjs")).jouer("soutenement", {}, {}, "poids"), so = await import(S + "moteur-soutenement.js"), Q = page.o.entrees(page.E, "poids"), deg = a => a * Math.PI / 180;
const essai = (nom, d) => { const v = so.verifier({ ...Q, ...d }), t = id => v.V.find(x => x.id === id).taux; return { nom, P: v.RC.H, N: v.RC.N, e: v.RC.e, G: t("G"), RC: t("RC"), RU: t("RU"), sol: Math.max(t("S"), t("U")), M: t("M") }; };
const soutenement = { I: Q, ka: so.rankine(Q.phi, Q.beta), cas: [essai("Mur de l’exemple", {}), essai("Sans la charge en surface", { q: 0 }), essai("Terres moins bonnes, φ = 25°", { phi: deg(25) }), essai("Base de 1,20 m", { B: 1.2 }), essai("Eau à mi-hauteur", { hw: Q.H / 2 }), essai("Eau jusqu’en haut", { hw: Q.H })] };
writeFileSync(new URL("../donnees/site_calcules.json", import.meta.url), JSON.stringify({
  mur: { I, fk: r.f.fk, fd: r.f.fd, hef: r.hef, el: r.el, einit: r.einit, ef: r.ef, mini: r.mini, tete: n(r.T), milieu: { ...n(r.M), lam: r.M.lam, u: r.M.u }, pied: n(r.B), appui: { beta: p.C.beta, NRd: p.C.NRd, NEd: p.C.NEd, le: p.C.le } },
  arc: { I: A, H: a.pire.H, Hmax: a.Hmax, d: a.pire.d, fd: a.f.fd, poids: a.poids, taux: a.pire.taux, Hmin: b[0], Hsup: b[1], Ri: a.G.Ri, culee: a.K.P.t, glisse: a.K.S.t },
  soutenement,
  ex52: L.ex52.murs.map(w => { const t = L.ex52.t, f = L.ex52.fd * t * 1e6, pt = m.phiTete(w.tete.e, t), q = m.phiMilieu(w.milieu.e, t, w.hef / t); return { nom: w.nom, tete: pt, NRdT: pt * f, milieu: q.phi, NRdM: q.phi * f }; }),
  ex54: L.ex54.appuis.map(w => { const X = { t: L.ex54.t, h: L.ex54.hc, Lw: w.l, lb: L.ex54.lb, pb: L.ex54.t, a1: 0, s: 99, matiere: "brique" }, c = m.appui(X, { fd: L.ex54.fd }); return { nom: w.nom, Aef: c.le * X.t, beta: c.beta, NRd: c.NRd * 1000 }; }),
}, null, 1) + "\n");
