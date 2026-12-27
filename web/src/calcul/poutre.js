// poutre.js — onglet « Poutre ». Les textes sont dans textes/5-poutre.md.
import { section } from "./moteur-interne.js";
import { elancement } from "./reperes.js";
import { appuis as appuisDe, diagV, momentEn, reste } from "./moteur.js";
import { verifier, admissible, armatures, placer, journal as journalDe } from "./moteur-poutre.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, nappe, chaine, coteH, coteV, trace, lire, tableau, borne, pas5, liste, avisEtat, brisee, regles, BARRE, anciennes, derouleUsage } from "./commun.js";
import { premier } from "./recherche.js";
import { PLATS, BANDES, largeurs } from "./moteur-carbone.js";
import { JEU_LIT, JEU_U, loge } from "./moteur-moise.js";
import { BOULONS, enU } from "./moteur-bois.js";
import { contourU, dessinsEclisse, ECROU, nomC } from "./eclisse.js";
import { limite } from "./moteur-acier.js";
import profils from "../profils-u.json";
const SERIES = ["UPN", "UPE"], NOMS_U = ["non", ...profils.map(p => p.nom)], enUfy = (nom, nuance) => { const p = profils.find(p => p.nom === nom); return p ? { ...enU(p), G: p.G, fy: limite(nuance, p.tf / 1000) } : null; };
import { chariotDe, cachesUsage, CHARIOT, PNEUS } from "./moteur-usage.js";

const ATTACHES = { vis: ["16", "14", "18", "20"], clb: ["c88", "c46", "c56", "c68", "c109"], coupe: ["auto", "oui", "non"], plats: ["bas", "deux"], nf: ["auto", "3", "4", "5", "6"], nw: ["auto", "4", "6", "8", "10", "12"], diam: ["16", "14", "18", "20"], cle: ["c88", "c46", "c56", "c68", "c109"], nuanceP: ["S355", "S235", "S275"], serrage: ["ajuste", "precontraint", "jeu"] }, POSE = ["pmax", "pos", "ta", "tp", "p1", "coupe", "plats", "nf", "nw", "diam", "cle", "nuanceP", "serrage"];
export const champs = {
  geometrie: [["L", "m", 7.2, 1, 20], ["b", "cm", 25, 8, 100], ["h", "cm", 55, 12, 200], ["beff", "cm", 224, 0, 600], ["hf", "cm", 16, 0, 60]],
  aciers: [["n", "nb", 4, 1, 20], ["o", "mm", 20, 6, 40], ["d", "cm", 50.2, 8, 195], ["oc", "mm", 8, 4, 16], ["ec", "cm", 20, 5, 60], ["br", "nb", 2, 1, 8]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  appuis: [["na", "nb", 4, 1, 20], ["la", "cm", 27, 5, 150], ["nh", "nb", 0, 0, 20], ["oh", "mm", 16, 6, 40], ["dh", "cm", 51, 8, 195]],
  etat: [["r", "mm", 0, 0, 40], ["rc", "mm", 0, 0, 16], ["wf", "mm", 0, 0, 20], ["fm", "mm", 0, 0, 200]],
  renfort: [["nr", "nb", 0, 0, 20], ["or", "mm", 16, 6, 40], ["dr", "cm", 58, 8, 220]],
  carbone: [["np", "nb", 1, 1, 6], ["nc", "nb", 1, 1, 2], ["xp", "cm", 15, 0, 300], ["lb", "cm", 10, 5, 60], ["sb", "cm", 20, 5, 100]],
  moise: [["eb", "cm", 50, 10, 150], ["nbout", "nb", 2, 1, 8]],
  eclisse: [["pmax", "kg", 60, 10, 500], ["pos", "%", 33, 10, 50], ["ta", "mm", 12, 5, 30], ["tp", "mm", 12, 5, 30], ["p1", "mm", 70, 30, 200]],
  charge: [["g", "kN/m", 12, 0, 300, 1], ["q", "kN/m", 7.5, 0, 300], ["Q", "kN", 40, 0, 2000], ["x", "m", 3.6, 0, 20], ["psi2", "", .8, 0, 1]],
  usage: [["Qk", "kN", 0, 0, 50], ["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
export default ({ $, t, C }) => {
  let E, mode, ech = 1, fixe = null;                                  // fixe : nombres de boulons d'éclisse retenus pour les valeurs saisies ; les doutes et la charge admissible les gardent
  const groupe = (g, cache) => { const z = $("saisie")?.querySelector?.(`[data-groupe="${g}"]`); if (z) z.hidden = cache; };
  // Dessus des barres du bas (m, depuis le dessus de la poutre). Si elles ne tiennent pas sur un lit, d est supposé au milieu de deux lits égaux
  const dessusLit = () => { const o = E.o / 1000, I = { h: E.h / 100, d: E.d / 100, b: E.b / 100 }, libre = entreBarres(I); return I.d - o / 2 - (libre !== null && libre < Math.max(20, E.o) - 1 ? (o + Math.max(o, .025)) / 2 : 0); };
  const attaches = () => ({ n: 2, appui: "poutre", calage: "bas", nuance: C.nuanceU, db: +C.vis, clb: C.clb, sb: E.eb / 100, nbout: Math.round(E.nbout), lit: dessusLit(), eclisse: C.coupe, pos: E.pos / 100, pmax: E.pmax, X: { plats: C.plats, nf: +C.nf || 0, nw: +C.nw || 0, d: +C.diam, cl: C.cle, nuP: C.nuanceP, ta: E.ta, tp: E.tp, p1: E.p1, serrage: C.serrage, mu: .3 } });
  const avecU = U => U ? { U, R: { S: U, ...attaches() } } : { U: null, R: null };
  const acierU = () => C.profilU !== "non", carbone = () => !acierU() && !!(PLATS[C.plat] || BANDES[C.bande]), enrobage = (h, d) => borne(h - d - E.o / 2000 - E.oc / 1000, .015, .06);
  // Longueur à garnir de bandes, depuis l'axe de chaque appui (m) : jusqu'où le tranchant dépasse ce que reprennent les cadres seuls, plus la hauteur utile
  const zones = (I, r) => { const V = diagV(I.L, r.elu), n = V.length - 1, g = V.findIndex(v => v <= r.T.VRd), d = n - V.findLastIndex(v => v >= -r.T.VRd); return [g, d].map(i => i > 0 ? Math.min(I.L / 2, Math.ceil((i * I.L / n + I.d) * 10) / 10) : 0); };
  const donnees = () => ({ chariot: chariotDe(E, C), Qk: E.Qk, mode, n: E.n, o: reste(E.o, E.r), oc: E.oc, br: E.br, L: E.L, b: E.b / 100, h: E.h / 100, beff: C.forme === "te" ? E.beff / 100 : 0, hf: C.forme === "te" ? E.hf / 100 : 0, As: E.n * aire(reste(E.o, E.r)), d: E.d / 100, cg: +(C.cont !== "0"), cd: +(C.cont === "2"), Ash: E.nh * aire(E.oh), dh: E.dh / 100, na: E.na, phi: reste(E.o, E.r) / 1000, la: E.la / 100, crosse: +C.bout, Asp: carbone() || acierU() ? 0 : E.nr * aire(E.or), ...avecU(enUfy(C.profilU, C.nuanceU)), carb: carbone() && PLATS[C.plat] ? { ...PLATS[C.plat], t: PLATS[C.plat].t * E.nc, n: E.np, x0: E.xp / 100 } : null, bande: carbone() && BANDES[C.bande] ? { ...BANDES[C.bande], b: E.lb / 100, s: E.sb / 100 } : null, enr: enrobage(E.h / 100, E.d / 100), dp: E.dr / 100, Asw: E.br * aire(reste(E.oc, E.rc)), s: E.ec / 100, fck: E.fck, fyk: E.fyk, barre: C.barre, g: E.g, q: E.q, Q: E.Q, x: E.x, psi2: E.psi2 });

  const figer = I => I.R && fixe ? { ...I, R: { ...I.R, X: { ...I.R.X, ...fixe } } } : I;
  const erreurs = I => [...(I.d >= I.h || (I.cg && I.dh >= I.h) ? ["d"] : []), ...(I.hf >= I.h ? ["hf"] : []), ...(I.U && C.coupe !== "non" && C.serrage === "precontraint" && !BOULONS[C.cle][2] ? ["classe_precontrainte"] : [])].map(k => t("alertes." + k));
  function elevation(I, r) {
    const W = 776, x0 = 96, k = 580 / I.L, kv = Math.min(k, 110 / I.h), y0 = 78, X = x => x0 + x * k, Y = z => y0 + z * kv, b = .1, H = Y(I.h) + (mode === "repartie" ? 74 : 94); ech = k;
    let s = RC(X(-b), Y(0), (I.L + 2 * b) * k, I.h * kv, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + (r.te ? LG(X(-b), Y(I.hf), X(I.L + b), Y(I.hf), 'stroke-width=".8" stroke-dasharray="6 3"') : "");
    for (let x = I.s / 2; x < I.L; x += I.s) s += LG(X(x), Y(.03), X(x), Y(I.h - .025), AC + ' stroke-width="1"');
    s += LG(X(-b + .03), Y(I.d), X(I.L + b - .03), Y(I.d), AC + ' stroke-width="3"');
    if (r.H) for (const [oui, x1, x2] of [[I.cg, -b, .25 * I.L], [I.cd, .75 * I.L, I.L + b]]) if (oui) s += LG(X(x1), Y(I.h - I.dh > 0 ? I.h - I.dh : .04), X(x2), Y(I.h - I.dh > 0 ? I.h - I.dh : .04), AC + ' stroke-width="3"');
    if (I.Asp) s += LG(X(.1), Y(I.dp), X(I.L - .1), Y(I.dp), 'style="stroke:var(--accent)" stroke-width="3"');
    if (I.U) {
      const Q = r.um.S, F = r.um.F, y = F.y0; s += RC(X(0), Y(y), I.L * k, I.U.h * kv, 'fill="#a9c3db" fill-opacity=".85" stroke="#16202a"'); for (const z of [y + I.U.tf, y + I.U.h - I.U.tf]) s += LG(X(0), Y(z), X(I.L), Y(z), 'stroke-width=".7"');
      s += LG(X(0), Y(I.d), X(I.L), Y(I.d), AC + ' stroke-width="1.4" stroke-dasharray="7 4"'); for (const [x, haut] of Q.trous_bois.tous) s += `<circle cx="${X(x)}" cy="${Y(haut ? F.haut : F.bas)}" r="2.4" fill="#16202a"/>`;
      if (Q.X) { const lp = Math.max(14, Q.X.long / 1000 * k), xs = Q.D.x; for (const z of xs) { s += RC(X(z) - lp / 2, Y(y), lp, I.U.h * kv + 2, 'fill="#1f4e79" fill-opacity=".85" stroke="#16202a"') + LG(X(z), Y(y) - 2, X(z), Y(y + I.U.h) + 3, 'style="stroke:#fff" stroke-width="1.4"'); if (!xs.some(q => Math.abs(q - I.L + z) < .01)) s += RC(X(I.L - z) - lp / 2, Y(y) - 2, lp, I.U.h * kv + 4, 'fill="none" stroke="#1f4e79" stroke-width="1.6" stroke-dasharray="5 3"'); } }
    }
    if (I.carb) s += RC(X(I.carb.x0), Y(I.h), (I.L - 2 * I.carb.x0) * k, 4, 'style="fill:#6b3fa0"');
    if (I.bande) { const [g, d] = zones(I, r), w = I.bande, haut = r.te ? I.hf : 0, une = x => RC(X(x), Y(haut), w.b * k, (I.h - haut) * kv + 3, 'style="fill:#6b3fa0;stroke:#6b3fa0" fill-opacity=".28" stroke-width=".8"'); for (let x = .05; x < g; x += w.s) s += une(x); for (let x = .05; x < d; x += w.s) s += une(I.L - x - w.b); }
    for (const x of [0, I.L]) s += `<path d="M${X(x)} ${Y(I.h)}l-8 14h16z" fill="#fff" stroke="#16202a"/>`;
    if (mode === "repartie") s += nappe(X(0), X(I.L), y0, 30, `${fr(I.q, 1)} kN/m`);
    else {
      if (I.q) s += nappe(X(0), X(I.L), y0, 16) + T(X(I.L) + 10, y0 - 6, `${fr(I.q, 1)} kN/m`, RG);
      s += `<g data-charge>` + RC(X(I.x) - 26, y0 - 64, 52, 64 + I.h * kv, 'fill="#fff" fill-opacity="0"') + fleche(X(I.x), y0, 42) + T(X(I.x), y0 - 49, `${fr(I.Q, 0)} kN`, `text-anchor="middle" ${RG}`) + "</g>";
      s += chaine(X, [0, I.x, I.L], Y(I.h) + 36, Y(I.h) + 18);
    }
    s += coteV(Y(0), Y(I.h), X(-b) - 24, `${fr(E.h, 0)} cm`, X(-b) - 4) + coteH(X(0), X(I.L), Y(I.h) + (mode === "repartie" ? 58 : 78), `L = ${fr(I.L)} m`, Y(I.h) + 18);
    const lg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, v = (q, o) => t("vues.elev." + q, o), Q = r.um?.S;
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutre et de ses charges") + (Q ? `<div class="legende">${lg("background:#a9c3db;border-color:#16202a", v("u", { n: C.profilU }))}${Q.X ? lg("background:#1f4e79", v("eclisse")) + (Q.D.x.length === 1 ? lg("border:1.6px dashed #1f4e79;background:none", v("autre")) : "") : ""}${lg("border:0;border-top:2px dashed var(--acier);height:0", v("barres"))}<span>${v("boulons", { d: C.vis, s: fr(E.eb, 0), n: fr(E.nbout, 0), h: fr(r.um.F.haut * 1000, 0), b: fr(r.um.F.bas * 1000, 0) })}</span></div>` : "");
    return { z: $("elev"), X, y2: Y(I.h), W };
  }
  // La poutre remplit le dessin ; la dalle, s'il y en a une, est coupée par une ligne brisée de chaque côté
  function coupe(I, r) {
    const W = 400, k = Math.min(150 / I.b, 330 / I.h, I.U ? 215 / (I.b + 2 * I.U.b) : 1e9), m = I.b / 2, reel = r.beff / 2, M = r.te ? Math.min(reel, m + 44 / k) : m, coupee = M < reel - 1e-6, x0 = 196, y0 = 34, X = x => x0 + x * k, Y = z => y0 + z * k, H = Y(I.h) + 44, bas = Math.min(.8 * r.R.x, I.h), noir = 'stroke="#16202a" stroke-width="1.6"';
    let s = r.te ? `<path d="M${X(-M)} ${Y(0)}H${X(M)}V${Y(I.hf)}H${X(m)}V${Y(I.h)}H${X(-m)}V${Y(I.hf)}H${X(-M)}Z" fill="#e8ebee"/>` : RC(X(-m), Y(0), I.b * k, I.h * k, 'fill="#e8ebee"');
    s += RC(X(-M), Y(0), 2 * M * k, Math.min(bas, r.te ? I.hf : bas) * k, 'fill="#2b6cb0" fill-opacity=".32"') + (r.te && bas > I.hf ? RC(X(-m), Y(I.hf), I.b * k, (bas - I.hf) * k, 'fill="#2b6cb0" fill-opacity=".32"') : "");
    s += r.te ? `<path d="M${X(-M)} ${Y(0)}H${X(M)}M${X(M)} ${Y(I.hf)}H${X(m)}V${Y(I.h)}H${X(-m)}V${Y(I.hf)}H${X(-M)}" fill="none" ${noir}/>` + [-M, M].map(x => coupee ? brisee(X(x), Y(0) - 8, Y(I.hf) + 8) : LG(X(x), Y(0), X(x), Y(I.hf), 'stroke-width="1.6"')).join("") : RC(X(-m), Y(0), I.b * k, I.h * k, `fill="none" ${noir}`);
    // Cadre, avec son crochet ; barres
    const oc = E.oc / 1000, enr = borne(I.h - I.d - E.o / 2000 - oc, .015, .06), e = Math.min(enr + oc / 2, I.b / 4), ec = Math.max(2, oc * k), cr = Math.min(18, I.b * k / 5);
    s += RC(X(-m + e), Y(e), (I.b - 2 * e) * k, (I.h - 2 * e) * k, `fill="none" ${AC} stroke-width="${ec}" rx="${2 * ec}"`) + `<path d="M${X(-m + e) + 1} ${Y(e) + 2 * ec}l${cr} ${cr}M${X(-m + e) + 2 * ec} ${Y(e) + 1}l${cr} ${cr}" fill="none" ${AC} stroke-width="${ec}" stroke-linecap="round"/>`;
    const ry = o => Math.max(3, o / 2000 * k), rang = (n, z, o, f) => { n = Math.min(n, 10); const l = m - e - oc / 2 - o / 2000; for (let i = 0; i < n; i++) s += `<circle cx="${X(n < 2 ? 0 : -l + 2 * l * i / (n - 1))}" cy="${Y(z)}" r="${ry(o)}" ${f}/>`; };
    rang(E.n, I.d, E.o, 'style="fill:var(--acier)"'); if (I.Asp) rang(E.nr, I.dp, E.or, 'style="fill:var(--accent)"'); if (r.H) rang(E.nh, I.h - I.dh, E.oh, 'fill="#fff" style="stroke:var(--acier)" stroke-width="2"');
    if (I.U) {
      const u = I.U, F = r.um.F, a = X(-m - u.tw) - 8, b = X(m + u.tw) + 8; for (const c of [-1, 1]) s += `<path d="${contourU(u, X(c * m), Y(F.y0), k, c)}" fill="#a9c3db" stroke="#16202a" stroke-width="1.4"/>`;
      for (const [z, o] of [[F.haut, ""], [F.bas, ' opacity=".45"']]) s += `<g${o}>` + LG(a, Y(z), b, Y(z), 'stroke-width="3"') + RC(a, Y(z) - 6, 4, 12, 'fill="#16202a"') + RC(b - 4, Y(z) - 6, 4, 12, 'fill="#16202a"') + "</g>";
    }
    // Carbone : bande en U sur les joues et dessous, plats collés dessous ; épaisseurs grossies
    if (I.carb) { const c = I.carb, vide = (I.b - c.n * c.bf) / (c.n + 1); for (let i = 0; i < c.n; i++) s += RC(X(-m + vide + i * (c.bf + vide)), Y(I.h) + 1, c.bf * k, 5, 'style="fill:#6b3fa0"'); }
    if (I.bande) { const e = I.carb ? 9 : 3, R = 7; s += `<path d="M${X(-m) - 3} ${Y(r.te ? I.hf : 0) + 2}V${Y(I.h) + e - R}q0 ${R} ${R} ${R}H${X(m) + 3 - R}q${R} 0 ${R} ${-R}V${Y(r.te ? I.hf : 0) + 2}" fill="none" style="stroke:#6b3fa0" stroke-width="2.5" stroke-dasharray="9 3"/>`; }
    // Axe neutre, puis cotes : h et x à gauche, d et z à droite
    s += LG(X(-M) - 8, Y(r.R.x), X(M) + 8, Y(r.R.x), `${AC} stroke-width="1.6" stroke-dasharray="7 4"`);
    const g = X(-Math.max(M, I.U ? m + I.U.b : 0)), d = X(Math.max(M, I.U ? m + I.U.b : 0)), f1 = v => fr(v * 100, 1);
    s += coteV(Y(0), Y(r.R.x), g - 24, `x = ${f1(r.R.x)}`, g - 4) + coteV(Y(0), Y(I.h), g - 56, `h = ${fr(E.h, 0)}`, g - 28) + coteV(Y(0), Y(r.dm), d + 30, `d = ${f1(r.dm)}`, d + 4) + coteV(Y(r.dm - r.R.z), Y(r.dm), d + 60, `z = ${f1(r.R.z)}`, d + 34) + coteH(X(-m), X(m), Y(I.h) + 26, `b = ${fr(E.b, 0)}`, Y(I.h) + (carbone() ? 13 : 5));
    const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, v = (k, o) => t("vues.coupe." + k, o);
    $("coupe").innerHTML = SVG(W, Math.max(H, Y(r.dm) + 20), s, "Coupe de la poutre : aciers, béton comprimé, axe neutre et bras de levier") + `<div class="legende">${leg("border:0;border-top:3px solid var(--acier);height:0", v("barres", { n: fr(E.n, 0), o: fr(E.o, 0), a: fr(I.As * 1e4), oc: fr(E.oc, 0), s: fr(E.ec, 0) }))}${leg("background:#b3cae5", v("comprime", { x: f1(.8 * r.R.x) }))}${leg("border:0;border-top:2px dashed var(--acier);height:0", v("neutre", { x: f1(r.R.x) }))}${I.U ? leg("background:#a9c3db", v("profils", { n: C.profilU, h: fr(r.um.F.haut * 100, 1), b: fr(r.um.F.bas * 100, 1) })) : ""}${I.carb ? leg("background:#6b3fa0", v(E.nc > 1 ? "plats_2" : "plats", { n: fr(I.carb.n, 0), l: t("listes.plat.v_" + C.plat) })) : ""}${I.bande ? leg("border:0;border-top:3px dashed #6b3fa0;height:0", v("bandes", { b: fr(E.lb, 0), s: fr(E.sb, 0) })) : ""}${r.te ? leg("border:0;border-left:1px solid #16202a;width:1px", v(coupee ? "dalle_coupee" : "dalle", { b: fr(r.beff * 100, 0) })) : ""}<span>${v("enrobage", { c: fr(enr * 1000, 0) })}</span></div>`;
  }
  function grandeurs(I, r) {
    const v = k => t("vues.grandeurs." + k), n = (k, f, x) => `<tr><td>${v(k)}<div class="num">${f}</div></td><td>${x}</td></tr>`, cm = x => `${fr(x * 100, 1)} cm`, kN = x => `${fr(x, 1)} kN`, m = x => `${fr(x, 1)} kN·m`;
    $("grandeurs").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("efforts")}</th><th></th></tr>` + n("g", "g<sub>tot</sub>", `${fr(r.g, 1)} kN/m`) + n("MEd", "M<sub>Ed</sub>", m(r.MEd)) + n("VEd", "V<sub>Ed</sub>", kN(r.VEd)) + n("d", "d", cm(r.dm)) + n("x", "x", cm(r.R.x)) + n("z", "z", cm(r.R.z)) + `</table></div><div><table class="grandeurs"><tr><th>${v("resistances")}</th><th></th></tr>` + n("MRd", "M<sub>Rd</sub> = A<sub>s</sub> f<sub>yd</sub> z", m(r.R.MRd)) + (r.cb ? n("MRdc", "M<sub>Rd</sub>", m(r.cb.MRd)) : "") + n("Mcr", "M<sub>cr</sub>", m(r.Mcr)) + n("VRdc", "V<sub>Rd,c</sub>", kN(r.VRc)) + n("VRds", "V<sub>Rd,s</sub>", kN(r.T.VRds)) + (r.bd ? n("VRdf", "V<sub>Rd,f</sub>", kN(r.bd.VRdf)) : "") + n("VRdmax", "V<sub>Rd,max</sub>", kN(r.T.VRdmax)) + `</table></div></div>`;
  }
  const entreBarres = I => { const oc = E.oc / 1000, enr = borne(I.h - I.d - E.o / 2000 - oc, .015, .06); return E.n < 2 ? null : ((I.b - 2 * (enr + oc) - E.o / 1000) / (E.n - 1)) * 1000 - E.o; };
  function pratique(I, r, m) {
    const libre = entreBarres(I), cm = x => `${fr(x * 1e4)} cm²`, p = x => `${fr(x * 100)} %`, sup = Math.max(E.o, 25);
    $("pratique").innerHTML = regles(t, [["mini", cm(r.As), `≥ ${cm(m.asMin)}`, r.As >= m.asMin], ["maxi", cm(r.As), `≤ ${cm(.04 * I.b * I.h)}`, r.As <= .04 * I.b * I.h], ...(libre === null ? [] : [["libre", libre > 0 ? `${fr(libre, 0)} mm` : t("vues.pratique.lits"), `≥ ${fr(sup, 0)} mm`, libre >= sup - 1e-6]]), ["cadres", p(m.rw), `≥ ${p(m.rwMin)}`, m.rw >= m.rwMin], ["pas", `${fr(E.ec, 0)} cm`, `≤ ${fr(Math.floor(75 * I.d + 1e-9), 0)} cm`, I.s <= .75 * I.d], ["elancement", fr(I.L / I.h, 1), "8 à 25", I.L / I.h >= 8 && I.L / I.h <= 25]]);
  }
  // Ce qu'il faudrait pour la charge étudiée, à côté de ce qui est relevé
  function armer(I, r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), cm = (x, u = "cm²") => `${fr(x * 1e4)} ${u}`, rel = r.As, relw = I.Asw / I.s, ecart = (a, b) => (a >= b ? "+" : "−") + fr(Math.abs(a / b - 1) * 100, 0) + " %", ligne = (n, f, x, c = "") => `<tr><td>${n}${f ? `<div class="num">${f}</div>` : ""}</td><td class="${c}">${x}</td></tr>`;
    const barres = `<table class="grandeurs"><tr><th>${v("barres")}</th><th>${v("section")}</th></tr>${ligne(v("flexion"), "M<sub>Rd</sub> = M<sub>Ed</sub>", Z.possible ? cm(Z.As) : "—")}${ligne(v("minimum"), "9.2.1.1", cm(Z.min))}${ligne(`<b>${v("releve")}</b>`, `${fr(E.n, 0)} Ø ${fr(E.o, 0)}${I.Asp ? ` + ${fr(E.nr, 0)} Ø ${fr(E.or, 0)}` : ""}`, `<b>${cm(rel)}</b>`, r.R.MRd >= r.MEd && rel >= Z.min ? "ok" : "nok")}</table>`;
    const choix = Z.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>A<sub>s</sub></th><th>${v("ecart")}</th></tr>${Z.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${c.n} HA ${c.o}${i ? "" : "</b>"}${c.lits > 1 ? ` <span class="num">${v("lits")}</span>` : ""}${i ? "" : ` <span class="num">${v("proche")}</span>`}</td><td>${cm(c.A)}</td><td>${ecart(c.A, Z.requis)}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`;
    const cad = `<table class="grandeurs"><tr><th>${v("cadres")}</th><th>A<sub>sw</sub> / s</th></tr>${ligne(v("necessaire"), Z.calcul > Z.wmin ? "V<sub>Rd,s</sub> = V<sub>Ed</sub>" : `${v("mini")} (9.2.2)`, Z.bielles ? cm(Z.aw, "cm²/m") : "—")}${ligne(`<b>${v("releve")}</b>`, `Ø ${fr(E.oc, 0)}, ${fr(E.ec, 0)} cm`, `<b>${cm(relw, "cm²/m")}</b>`, Z.bielles && relw >= Z.aw && I.s <= Z.smax + 1e-9 ? "ok" : "nok")}</table>`;
    const pas = Z.cadres.length ? `<table class="grandeurs"><tr><th>${v("choix_cadres", { n: fr(E.br, 0) })}</th><th>A<sub>sw</sub> / s</th></tr>${Z.cadres.map(c => `<tr><td>${v("pas", { o: c.o, s: fr(c.s * 100, 0) })}</td><td>${cm(c.a, "cm²/m")}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible_v")}</p>`;
    $("armatures").innerHTML = `<div class="deux"><div>${barres}</div><div>${choix}</div><div>${cad}</div><div>${pas}</div></div><p class="aide">${v("hypotheses")}</p>`;
  }
  const { dessinEclisse, percage, places } = dessinsEclisse({ $, t, C, valeurs: () => E, fond: "#d5dade", placer });
  // Attaches et éclisse des U : vues cachées sans U
  function attache(I, r) {
    for (const k of ["attaches", "joint", "percage", "places"]) { const z = $(k).parentElement; if (z) z.hidden = !I.U; } if (!I.U) return;
    const S = r.um.S, F = r.um.F, B = S.B, v = (k, o) => t("vues.attaches." + k, o), kN = x => `${fr(x, 1)} kN`, l = (k, x, y, c = "") => `<tr><td>${v(k)}</td><td>${x}</td><td class="${c}">${y}</td></tr>`, tx = id => S.V.find(q => q.id === id), jug = id => tx(id).taux > 1 ? "nok" : "ok", z = { X: S.X, S: I.U, D: S.D, n: 2 };
    $("attaches").innerHTML = `<div class="table-large"><table class="grandeurs"><tr><th></th><th>${v("demande")}</th><th>${v("admis")}</th></tr>${l("courant", kN(S.FB), kN(B.FRd), jug("lB"))}${l("bouts", kN(S.Fe), kN(B.FRd), jug("lE"))}${l("cadres", kN(tx("lS").a), kN(S.Fs), jug("lS"))}${l("files", `${fr(F.sep * 1000, 0)} mm`, `${fr(F.place * 1000, 0)} mm`, jug("lD"))}</table></div><p class="aide">${v("detail", { c: fr(B.Fc, 1), a: fr(B.Fa, 1), p: fr(B.Fp, 1), t: fr(100 * S.tV, 0), l: fr(S.lz * 100, 0), n: S.trous_bois.xs.length, m: C.vis, k: nomC(C.clb), e: ECROU[C.clb] })}</p>`;
    dessinEclisse(I, z); percage(I, z); places(I, z);
  }
  function deroule(I, r, Z) {
    const { h3, li, html, journal } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), c = k => t("calcul." + k);
    journal(journalDe(I, r));
    h3(c("t5"));
    li("requise", "M<sub>Rd</sub>(A<sub>s</sub>) = M<sub>Ed</sub>", Z.possible ? `d = ${fr(E.d, 1)} cm` : c("impossible"), Z.possible ? `${f2(Z.As * 1e4)} cm²` : "—");
    li("minimum", "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) b d (9.2.1.1)", "", `${f2(Z.min * 1e4)} cm²`);
    if (Z.choix[0]) li("commerce", `${Z.choix[0].n} HA ${Z.choix[0].o}${Z.choix[0].lits > 1 ? `, ${t("vues.armatures.lits")}` : ""}`, `M<sub>Rd</sub> = ${f1(Z.choix[0].MRd)} kN·m, d = ${f1(Z.choix[0].d * 100)} cm`, `${f2(Z.choix[0].A * 1e4)} cm²`);
    li("cadres_requis", "A<sub>sw</sub> / s = V<sub>Ed</sub> / (0,9 d f<sub>yd</sub> × 2,5), au moins 0,08 √f<sub>ck</sub> b / f<sub>yk</sub> (9.2.2)", Z.bielles ? `${f2(Z.calcul * 1e4)} ; ${f2(Z.wmin * 1e4)} cm²/m` : c("impossible_v"), Z.bielles ? `${f2(Z.aw * 1e4)} cm²/m` : "—");
    derouleUsage(t, { h3, li }, r.V, I.chariot, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    choix: { chariot: CHARIOT, pneus: PNEUS, barre: BARRE, forme: ["rect", "te"], cont: ["0", "1", "2"], bout: ["0", "1"], plat: Object.keys(PLATS), bande: Object.keys(BANDES), profilU: NOMS_U, nuanceU: ["S235", "S275", "S355"], ...ATTACHES }, plies: ["appuis", "etat", "carbone", "moise", "eclisse", "renfort", "usage"], choixPlies: { carbone: ["plat", "bande"], moise: ["profilU"] }, caches: (E, m, C) => [...cachesUsage(C, m, ["repartie"]), ...(C.forme === "te" ? [] : ["beff", "hf"]), ...(C.cont === "0" ? ["nh", "oh", "dh"] : []), ...(C.cont === "2" ? ["na", "la", "bout"] : []), ...(E.nr ? [] : ["or", "dr"]), ...(C.plat === "non" ? ["np", "nc", "xp"] : []), ...(C.bande === "non" ? ["lb", "sb"] : []), ...(C.profilU === "non" ? ["eb", "nbout", "nuanceU", "vis", "clb", ...POSE] : [])],
    communs: { Qk: "Qk", fck: "fck", fyk: "fyk", barre: "barre", Q: "Q", psi2: "psi2" }, genres: { essieu: "charge", Qk: "charge", L: "portee", h: "epaisseur", d: "d", dh: "d", fck: "beton", fyk: "acier", g: "charge", q: "charge", Q: "charge" }, anciens: (s, choix) => { if (!s.choix?.forme && s.E?.beff > s.E?.b && s.E?.hf > 0) choix.forme = "te"; anciennes(s, choix); },      // relevés d'avant ce choix : la dalle comptait
    aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "pneus", PNEUS)}`, materiaux: liste(t, "barre", BARRE), geometrie: liste(t, "forme", ["rect", "te"]), appuis: liste(t, "cont", ["0", "1", "2"]) + liste(t, "bout", ["0", "1"]), carbone: liste(t, "plat", Object.keys(PLATS)) + liste(t, "bande", Object.keys(BANDES)), moise: `<label class="choix large" data-c="profilU"><span class="nom">${t("listes.profilU.titre")}</span><select data-choix="profilU"><option value="non">${t("listes.profilU.v_non")}</option>${SERIES.map(s => `<optgroup label="${s}">${profils.filter(p => p.nom.startsWith(s)).map(p => `<option value="${p.nom}">${p.nom}, ${fr(p.G, 1)} kg/m</option>`).join("")}</optgroup>`).join("")}</select></label>` + liste(t, "nuanceU", ["S235", "S275", "S355"]) + liste(t, "vis", ATTACHES.vis) + liste(t, "clb", ATTACHES.clb), eclisse: ["coupe", "serrage", "plats", "nf", "nw", "diam", "cle", "nuanceP"].map(k => liste(t, k, ATTACHES[k])).join("") },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = figer(donnees()), non = erreurs(I).length; I.x = Math.min(I.x, I.L); [E, mode] = g; return non ? null : verifier(I, 1, { n: 360 }).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    // Renfort : carbone collé, ou barres ajoutées sous la poutre, sur un lit, à 4 cm des côtés au moins, avec un vide d'au moins 20 mm ou un diamètre (EN 1992-1-1, 8.2). Une section qui casse sans prévenir est écartée
    renforts(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), dr = E.nr ? E.dr : E.h + 3, l = E.b * 10 - 80; I.x = Math.min(I.x, I.L);
      const juger = ({ n, o }) => { const r = verifier({ ...I, carb: null, bande: null, U: null, Asp: n * aire(o), dp: dr / 100 }); return r.R.plast ? r.V : null; };
      const dire = ({ n, o }) => ({ nom: `${n} HA ${o}`, detail: t(n === E.n ? "chercher.barres_autant" : "chercher.barres", { a: fr(n * aire(o) * 1e4), d: fr(dr, 1) }), poids: n * aire(o), rang: 1, E: { nr: n, or: o, dr }, C: { plat: "non", bande: "non", profilU: "non" } });
      // Autant de barres que le lit existant, si elles tiennent en largeur ; sinon le nombre le plus proche. Seul le diamètre change
      function* barres() { let mieux = null; const nombres = Array.from({ length: 19 }, (_, i) => i + 2).sort((a, b) => Math.abs(a - E.n) - Math.abs(b - E.n) || a - b); for (const n of nombres) { const s = yield* premier([10, 12, 14, 16, 20, 25].filter(o => n <= Math.floor(l / (o + Math.max(20, o)))).map(o => ({ n, o })), juger, dire, "HA"); if (s && !s.rien) return s; if (s && (!mieux || s.taux < mieux.taux)) mieux = s; } return mieux; }
      // Deux U, un par joue : le plus léger de chaque série qui tient sous la dalle
      const hU = E.h / 100 - (I.beff > I.b ? I.hf : 0) - JEU_U, jugerU = p => {      // boulons des bouts : le moins possible
        let V = null; for (const n of [2, 3, 4, 6, 8]) { const A = avecU(enUfy(p.nom, C.nuanceU)), r = verifier({ ...I, carb: null, bande: null, Asp: 0, U: A.U, R: { ...A.R, nbout: n } }); V = r.V; Object.assign(p, { n, D: r.um.S.D }); const non = V.filter(v => v.taux > 1).map(v => v.d || v.id); if (!non.some(k => k === "lE" || k === "lS") || non.some(k => k !== "lE" && k !== "lS")) break; } return V; };
      const direU = p => ({ nom: `2 ${p.nom}`, detail: t(p.D.n > 1 ? "chercher.profils_coupes" : "chercher.profils", { m: fr(p.G, 1), t: fr(p.D.poids, 0), k: p.D.n * 2, n: p.n, d: C.vis }), poids: p.G, rang: .5, E: { ...(E.nr ? { nr: 0 } : {}), nbout: p.n }, C: { plat: "non", bande: "non", profilU: p.nom } });
      const moises = SERIES.map(s => premier(profils.filter(p => p.nom.startsWith(s) && p.h / 1000 <= hU).sort((a, b) => a.G - b.G).map(p => ({ ...p })), jugerU, direU, s));
      // Carbone d'abord : la bande la plus légère qui suffit au tranchant (les plats n'y changent rien), puis, par largeur de plat, le moins de matière. Barres ensuite : à enrober sous la poutre, elles sont plus difficiles à poser
      const nue = { ...I, Asp: 0, U: null, R: null, carb: null, bande: null }, tient = w => verifier({ ...nue, bande: w ? { ...BANDES[w.w], b: w.lb / 100, s: w.sb / 100 } : null }).V.filter(v => (v.d || v.id) === "V").every(v => v.taux <= 1 && !v.etat);
      const bandes = ["w230", "w300"].flatMap(w => [[10, 30], [10, 20], [15, 20], [30, 30]].map(([lb, sb]) => ({ w, lb, sb }))), w = tient(null) ? null : bandes.find(tient) || bandes.at(-1), xp = Math.min(E.xp, 15);
      const plat = x => x.p ? { ...PLATS[x.p], t: PLATS[x.p].t * x.nc, n: x.np, x0: xp / 100 } : null, aire2 = x => x.p ? x.np * x.nc * PLATS[x.p].bf * PLATS[x.p].t : 0;
      const jugerC = x => verifier({ ...nue, carb: plat(x), bande: w ? { ...BANDES[w.w], b: w.lb / 100, s: w.sb / 100 } : null }).V;
      const direC = x => { const { p, np, nc } = x, a = p ? t(nc > 1 ? "chercher.plats_2" : "chercher.plats", { n: np, l: t("listes.plat.v_" + p) }) : "", b = w ? t("chercher.bandes", { l: t("listes.bande.v_" + w.w), b: w.lb, s: w.sb }) : ""; return { nom: t("chercher.carbone"), detail: [a, b].filter(Boolean).join(" ; "), poids: aire2(x), E: { ...(E.nr ? { nr: 0 } : {}), ...(p ? { np, nc, xp } : {}), ...(w ? { lb: w.lb, sb: w.sb } : {}) }, C: { plat: p || "non", bande: w ? w.w : "non", profilU: "non" } }; };
      const parPlat = Object.keys(PLATS).filter(p => PLATS[p]).map(p => [1, 2].flatMap(nc => [1, 2, 3, 4].map(np => ({ p, np, nc }))).filter(x => largeurs({ ...I, carb: plat(x) })).sort((a, b) => aire2(a) - aire2(b) || a.nc - b.nc));
      const seules = w ? [premier([{}], jugerC, direC, "Carbone")] : [];
      return { cles: ["nr", "or", "dr", "np", "nc", "xp", "lb", "sb", "plat", "bande", "profilU", "nbout"], essais: [...seules, ...parPlat.map(l => premier(l, jugerC, direC, "Carbone")), ...moises, barres()] };
    },
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q", "psi2"], ponctuelle: ["g", "q", "Q", "x", "psi2"] },
    calculer(E_, mode_) {
      E = E_; mode = mode_;
      groupe("eclisse", !acierU()); fixe = null; let I = donnees(); const l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v));
      if (l.length) return { bloque: l };
      if (mode === "ponctuelle" && I.x > I.L) { I.x = I.L; avis.push(t("alertes.ramenee")); }
      const r = verifier(I); if (I.U) { fixe = { nf: r.um.S.X?.nf || +C.nf || 3, nw: r.um.S.X?.nw || +C.nw || 4 }; I = figer(I); }
      const asMin = Math.max(0.26 * r.fctm / I.fyk, 0.0013) * I.b * I.d, rw = I.Asw / (I.s * I.b), rwMin = 0.08 * Math.sqrt(I.fck) / I.fyk;
      si(!r.R.plast, "trop_acier", { s: fr(r.R.sig, 0) }); si(I.As < asMin, "peu_armee", { a: fr(I.As * 1e4), m: fr(asMin * 1e4) });
      si(rw < rwMin, "peu_cadres", { a: fr(rw * 100), m: fr(rwMin * 100) }); si(I.s > 0.75 * I.d, "cadres_espaces", { a: fr(E.ec, 0), m: fr(75 * I.d, 0) });
      si(r.VEd <= r.VRd && r.VEd > r.T.VRds / r.T.cot && !r.K, "ancrage"); si(C.barre === "relief" && I.fyk < 300, "barre_douteuse"); si(r.H && !r.souple, "chapeaux_trop"); si(r.Ma > 0, "chapeaux"); si(r.K && E.na < E.n / 4, "quart"); si(I.Asp > 0, "renfort"); if (I.U) {
        const S = r.um.S, F = r.um.F, k = r.um.colle, bloque = S.V.find(v => v.id === "lS").taux > 1;
        si(true, "moise"); si(loge(I), "moise_colle", { a: fr(k.libre, 0), b: fr(k.ici, 0), m: fr(k.milieu, 0) }); si(!loge(I), "moise_haut", { h: fr(100 * (I.h - (r.te ? I.hf : 0) - JEU_U), 0) }); si(loge(I) && F.y0 < I.h - I.U.h - .004, "moise_remonte", { x: fr(100 * (I.h - I.U.h - F.y0), 1), j: fr(100 * JEU_LIT, 0) }); si(bloque, "moise_cadres"); si(F.haut - F.d0 / 2 < .8 * r.R.x, "moise_comprime"); si(S.X, "moise_tetes");
        si(S.D.poids > E.pmax + .5, "lourd", { p: fr(S.D.poids, 0), m: fr(E.pmax, 0) }); si(S.X?.jeu, "jeu", { w: fr(r.f.wj, 1), d: fr((S.X?.d0 || 0) - +C.diam, 0) }); si(C.serrage === "precontraint" && S.X, "precontrainte"); si(E.nr > 0 || C.plat !== "non" || C.bande !== "non", "un_seul"); } if (carbone()) { const [g, d] = I.bande ? zones(I, r) : []; si(true, "carbone"); si(E.nr > 0, "un_seul"); si(I.carb && !largeurs(I), "carbone_large"); si(I.bande && !r.bd.pas, "bandes_pas", { m: fr(Math.floor((r.bd?.smax || 0) * 100 + 1e-9), 0) }); si(I.bande && r.Ma > 0, "bandes_continuite"); si(I.bande && (g || d), "bandes_zone", { g: fr(g || 0, 1), d: fr(d || 0, 1) }); si(I.bande && !g && !d, "bandes_inutiles"); } avis.push(...avisEtat(t, E, [["o", "r"], ["oc", "rc"]], r.f.max));
      const regle = elevation(I, r); const Z = armatures(I, r); coupe(I, r); attache(I, r); grandeurs(I, r); armer(I, r, Z); pratique(I, r, { asMin, rw, rwMin }); deroule(I, r, Z);
      const V = diagV(I.L, r.elu); $("tgP").textContent = t("vues.efforts.poutre", { L: fr(I.L) });
      $("gP").innerHTML = trace(I.L, r.um ? r.um.M : r.M, V, r.f.w, r.cb ? r.cb.MRd : r.R.MRd, r.VRd, r.f.l250, "kN·m", "kN", r.VRc); lire($("gP"), I.L, r.um ? r.um.M : r.M, V, r.f.w, "kN·m", "kN", regle);
      const resume = [elancement(t, E.L, E.h / 100, "poutre"), ["requis", Z.possible ? `${fr(Z.requis * 1e4)} cm²` : "—"], ["releve", `${fr(E.n, 0)} Ø ${fr(E.o, 0)}, ${fr(I.As * 1e4)} cm²`], ["cadres", `Ø ${fr(E.oc, 0)}, ${fr(E.ec, 0)} cm`], ["moment", `${fr(r.Mb, 1)} / ${fr((r.cb || r.R).MRd, 1)} kN·m`, r.Mb > (r.cb || r.R).MRd ? "non" : ""], ["tranchant", `${fr(r.VEd, 1)} / ${fr(r.VRd, 1)} kN`, r.VEd > r.VRd ? "non" : ""], ...(I.U ? [["pieces", `${r.um.S.D.n * 2} × ${fr(r.um.S.D.poids, 0)} kg`, r.um.S.D.poids > E.pmax + .5 ? "non" : ""]] : [])];
      return { V: r.V, interne: [...section(r.R, r.As, r.dm, I.b, r.beff, r.hf, r.fcd), ...(r.cb ? [["equilibre", r.cb.u.Fc, r.cb.u.Fs + r.cb.u.Ff, "kN"]] : []), ["appui", momentEn(I.L, appuisDe(I.L, r.elu)[0], r.elu), 0, "kN·m"]], resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: mode === "ponctuelle" ? 0 : 1, lieu: mode === "ponctuelle", depart: { x: I.x }, glisser: (E, d, dx) => { E.x = pas5(borne(d.x + dx / ech, 0, E.L)); } };
    },
  };
};
