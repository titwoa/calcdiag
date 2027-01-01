// lancer.mjs — contrôle des calculs, sans dépendance : « npm run controle ». Un écart arrête tout, et donc la publication (.github/workflows).
// « node controles/lancer.mjs --figer » réécrit les témoins (temoins.json) : seulement après un changement voulu, contrôlé et expliqué dans le commit.
// 1. Cas de référence : controles/cas.json, entrées et résultats attendus, avec leur source. 2. Invariants : ce qui doit rester vrai pour toute donnée, sur des cas tirés au hasard et aux limites. 3. Témoins : tous les taux de l'exemple d'ouverture de chaque page, dans chaque mode ; ils ne prouvent pas qu'un calcul est juste, ils empêchent qu'il change sans qu'on le voie.
import { readFileSync, writeFileSync } from "node:fs";
import "./lignes.mjs";                                                  // import des .json, comme dans le site
import * as m from "../src/calcul/moteur.js";
import * as poutre from "../src/calcul/moteur-poutre.js";
import * as filante from "../src/calcul/moteur-filante.js";
import { MRd } from "../src/calcul/moteur-poteau.js";
import { plaque } from "../src/calcul/moteur-plaque.js";
import { surMur } from "../src/calcul/moteur-ouvrage.js";
import { fourchette } from "../src/calcul/doutes.js";

let temoins = 0; const lignes = [], fautes = [];
const noter = (page, quoi, x, ref, tol) => { const e = ref ? Math.abs(x / ref - 1) : Math.abs(x), bon = e <= tol; lignes.push({ page, quoi, x, ref, e, bon }); if (!bon || !Number.isFinite(x)) fautes.push(`${page}, ${quoi} : ${x} au lieu de ${ref}`); };
const vrai = (page, quoi, ok, detail) => { if (!ok) fautes.push(`${page}, ${quoi} : ${detail}`); };

// ---- 1. Cas de référence
for (const c of JSON.parse(readFileSync(new URL("cas.json", import.meta.url), "utf8"))) {
  const r = (await import(`../src/calcul/moteur-${c.moteur}.js`))[c.fonction](c.entrees);
  for (const [k, [ref, tol]] of Object.entries(c.attendus)) noter(c.page, `${c.id}, ${k}`, k.split(".").reduce((o, x) => o?.[x], r), ref, tol);
}

// ---- 1 ter. Guide Cerema des murs de soutènement (NF P94-281, mai 2017) : tableaux 58, 60 et 86
{
  const { GLISSE, inclinaison } = await import("../src/calcul/moteur-soutenement.js"), page = "Mur de soutènement";
  for (const [ex, H, N, De, B, i] of [["2, ELU 1", 184.5, 688.8, .28, 6.3, .46], ["2, ELU 2", 184.5, 526.1, .28, 6.3, .33], ["4, ELU 1", 77.7, 265, 1, 2, .5], ["4, ELU 2", 86.7, 265, 1, 2, .46], ["4, ELU 4", 86.7, 199.4, 1, 2, .35]]) noter(page, `Cerema, exemple ${ex}, inclinaison`, inclinaison(H, N, De, B), i, .03);
  for (const [N, R] of [[688.8, 487.2], [526.1, 372.1], [510.2, 360.9]]) noter(page, `Cerema, exemple 2, glissement sous ${N} kN`, N * Math.tan(35 * Math.PI / 180) / GLISSE, R, .001);
}

// ---- 1 quinquies. Guide d'application de l'Eurocode 6 (Hurez, Juraszek, Pelcé, 2009), exemples 5.2 et 5.4. Les écarts e sont ceux du livre. Ses résistances sous appui ne sont pas reprises : elles ne correspondent pas au fd qu'il annonce (travail/note_theorie_maconnerie, chapitre 10). Tolérance de 2 % : le livre arrondit Φ et l'aire à deux chiffres
{
  const { appui, phiMilieu, phiTete } = await import("../src/calcul/moteur-mur.js"), page = "Mur", L = JSON.parse(readFileSync(new URL("../../travail/note_theorie_maconnerie/donnees/exemples_livre.json", import.meta.url), "utf8"));
  for (const w of L.ex52.murs) { const t = L.ex52.t; noter(page, `Eurocode 6, exemple 5.2, ${w.nom}, Φ en tête`, phiTete(w.tete.e, t), w.tete.phi, .02); noter(page, `Eurocode 6, exemple 5.2, ${w.nom}, Φ au milieu`, phiMilieu(w.milieu.e, t, w.hef / t).phi, w.milieu.phi, .02); }
  for (const w of L.ex54.appuis) { const c = appui({ t: L.ex54.t, h: L.ex54.hc, Lw: w.l, lb: L.ex54.lb, pb: L.ex54.t, a1: 0, s: 99, matiere: "brique" }, { fd: L.ex54.fd }); noter(page, `Eurocode 6, exemple 5.4, ${w.nom}, aire`, c.le * L.ex54.t, w.Aef, .02); noter(page, `Eurocode 6, exemple 5.4, ${w.nom}, β`, c.beta, w.beta, .01); }
}

// ---- 1 sexies. Plancher fléchi, arête écrasée : mur d'exemple, contre le calcul de la note théorique (travail/note_theorie_maconnerie/python/calculs.py, appui_tournant), écrit à part
{
  const { verifier } = await import("../src/calcul/moteur-mur.js"), lire = f => JSON.parse(readFileSync(new URL(`../../travail/note_theorie_maconnerie/donnees/${f}`, import.meta.url), "utf8")), I = lire("site_calcules.json").mur.I, b = lire("resultats_calcules.json").arete.dalle, r = verifier({ ...I, P: null, pose: "arete" });
  noter("Mur", "arête écrasée, profondeur (m)", r.pose.xc, b.plein, 1e-6); noter("Mur", "arête écrasée, Φ en tête", r.T.phi, b.bord.phi, 1e-6);
}

// ---- 1 quater. Bout de poutre sur un plat soudé : exemples 1 et 3 du guide SCI-BCSA P358 (2014), résistances en kN. fu = 410 MPa y est pris pour l’acier S275, 430 ici ; écarts jusqu’à 3 %, car le guide arrondit α et β à deux chiffres
{
  const { deverse, verifier } = await import("../src/calcul/moteur-assemblage.js"), base = { genre: "about", G: 100 / 1.35, Q: 0, cl: "c88", d: 20, nuance: "S275", e1: 40, p1: 70, e2: 50, p2: 60, tp: 10, jeu: 10, a: 5.7 }, k = 410 / 430;
  for (const [nom, I, [F, Pp, Pa, Mp]] of [["406 UKB", { n1: 4, n2: 1, z: 50, hp: 290, tw: 9.5, hb: 412.8 }, [288, 332, 291, 771]], ["533 UKB", { n1: 5, n2: 2, z: 80, hp: 360, tw: 10.1, hb: 533.1 }, [577, 586, 565, 742]]]) {
    const r = verifier({ ...base, ...I }), R = id => { const v = r.V.find(v => v.id === id); return 100 / v.taux; };
    noter("Assemblages", `P358, ${nom}, boulons`, R("F"), F, .015); noter("Assemblages", `P358, ${nom}, trous du plat`, 100 / r.trous[0].taux * k, Pp, .03); noter("Assemblages", `P358, ${nom}, trous de l'âme`, 100 / r.trous[1].taux * k, Pa, .03); noter("Assemblages", `P358, ${nom}, plat plié`, R("Mp"), Mp, .005);
  }
  for (const [l, chi] of [[.5, .78], [1, .47], [2, .18]]) noter("Assemblages", `P358, tableau 5.2, élancement ${l}`, deverse(1.5 * (l * 93.9 * Math.sqrt(235 / 275) / 2.8) ** 2, 1, 1, 275).chi, chi, .03);
}

// ---- 1 bis. Cas publiés de code_aster : controles/code_aster.json, avec la source de chaque cas et les écarts attendus
{
  const D = JSON.parse(readFileSync(new URL("code_aster.json", import.meta.url), "utf8")), F = D.flexion, T = D.tranchant, I = D.interaction, fc = c => c.fck / m.GC, fy = c => c.fyk / m.GS;
  for (const c of F.cas) noter("code_aster", `SSLL13, cas ${c.n}, MRd`, m.flexionTe(c.As / 1e4, c.d, c.b, c.b, 0, fc(F), fy(F)).MRd, c.M, F.tol);
  for (const [rho, V, tol] of T.sans) noter("code_aster", `SSLL13, VRd,c, acier ${(rho * 100).toFixed(2)} %`, m.tranchantSans(rho * T.b * T.d, T.b, T.d, T.fck).VRd, V, tol);
  noter("code_aster", "SSLL13, VRd,s", m.tranchantCadres(T.cadres[0] / 1e4, 1, T.b, T.d, T.fck, fc(T), fy(T)).VRds, T.cadres[1], T.cadres[2]);
  const L = [[I.c, I.A / 1e4], [I.h - I.c, I.A / 1e4]];
  for (const [nom, N, M] of I.points) { let a = 0, b = 2; for (let i = 0; i < 50; i++) { const k = (a + b) / 2; MRd(N * k, I.b, I.h, fc(I), fy(I), L) >= M * k ? a = k : b = k; } noter("code_aster", `SSLS142, point ${nom}, effort admis à même excentricité (kN)`, N * a, N, I.tol); }
  const k = 60, sin = i => Math.sin(Math.PI * (i + .5) / k), R = []; for (let i = 0; i < k; i++) for (let j = 0; j < k; j++) R.push([sin(i) * sin(j), i / k, (i + 1) / k, j / k, (j + 1) / k]);
  const r = plaque(1, 1, R, [.5], [.5]); noter("code_aster", "SSLS118, flèche au centre", r.w[0][0], 1 / (4 * Math.PI ** 4), .001); noter("code_aster", "SSLS118, moment au centre", r.x[0][0], 1 / (4 * Math.PI ** 2), .001);
}

// ---- 2. Invariants
let graine = 20261227; const al = (a, b) => { graine = (graine * 16807) % 2147483647; return a + (b - a) * graine / 2147483647; };       // hasard refait à l'identique d'une fois à l'autre
let n = 0;
for (let i = 0; i < 4000; i++) {                                         // section en té ou rectangulaire, de très peu à beaucoup trop armée
  const b = al(.1, .5), te = i % 2, d = al(.1, 1.2), hf = te ? al(.05, .3) : 10, beff = te ? b + al(.05, 2) : b, fck = al(10, 50), fyk = [235, 400, 500][i % 3], As = al(.0005, .08) * b * d, fcd = fck / m.GC, fyd = fyk / m.GS;
  const r = m.flexionTe(As, d, b, beff, hf, fcd, fyd), h = .8 * r.x, Fc = (Math.min(h, hf) * beff + Math.max(0, h - hf) * b) * fcd * 1000, eps = .0035 * (d - r.x) / r.x, Fs = As * Math.min(fyd, eps * m.ES) * 1000; n += 3;
  const cas = `b ${b.toFixed(3)}, beff ${beff.toFixed(3)}, hf ${hf.toFixed(3)}, d ${d.toFixed(3)}, As ${(As * 1e4).toFixed(1)} cm², C${fck.toFixed(0)}, B${fyk}`;
  vrai("Flexion", "x < d", r.x > 0 && r.x < d, `x = ${r.x} ; ${cas}`);
  vrai("Flexion", "équilibre béton-acier", Math.abs(Fc / Fs - 1) < 1e-6, `${Fc} et ${Fs} kN ; ${cas}`);
  const plus = m.flexionTe(As * 1.02, d, b, beff, hf, fcd, fyd); vrai("Flexion", "plus d'acier ne diminue pas MRd", plus.MRd >= r.MRd * (1 - 1e-9), cas);
}

// ---- 3. Les doutes : « Oui, malgré les doutes » seulement si le pire cas passe aussi (revue du 27 décembre 2026, A2)
{
  const A = d => Math.PI * d * d / 4, base = { n: 4, L: 7.2, b: .25, h: 55, hf: 0, beff: 0, d: 50.2, fck: 25, fyk: 500, g: 12, q: 6 };
  const I = E => ({ ...E, h: E.h / 100, d: E.d / 100, As: 4 * A(.02), Asw: 2 * A(.008), s: .2, Q: 0, x: 0, psi2: .8, mode: "repartie", na: 4, phi: .02, la: .4, crosse: 0, cg: 0, cd: 0, Asp: 0 });
  const f = fourchette(E => poutre.verifier(I(E), 1, { sansFleche: true }).V, base, { d: [49.2, 51.2], h: [54.5, 55.5], fck: [20, 27], fyk: [400, 500], g: [10.8, 13.2] }), M = f.detail.M;
  noter("Doutes", "poutre q = 6, flexion probable", M.haut, .99, .006); noter("Doutes", "poutre q = 6, flexion au pire", M.pire, 1.10, .006);
  vrai("Doutes", "poutre q = 6, réponse", f.verdict === "probable", `${f.verdict} au lieu de probable`);
  for (let i = 0; i < 2000; i++) {
    const E = { a: al(.3, 1.4), b: al(.5, 1.5), c: al(.5, 1.5) }, D = Object.fromEntries(Object.entries(E).map(([k, v]) => [k, [v * al(.7, 1), v * al(1, 1.3)]])), ev = e => [{ id: "M", taux: e.a * e.b / e.c }], r = fourchette(ev, E, D), d = r.chef; n += 2;
    let haut = 0, bas = 99; for (const x of D.a) for (const y of D.b) for (const z of D.c) { haut = Math.max(haut, x * y / z); bas = Math.min(bas, x * y / z); }
    vrai("Doutes", "oui : le pire cas passe", r.verdict !== "passe" || haut <= 1 + 1e-9, haut); vrai("Doutes", "non : le meilleur cas ne passe pas", r.verdict !== "refus" || bas > 1 - 1e-9, bas);
  }
}

// ---- 4. Les états : jamais « OK » si une vérification de résistance sort du domaine ou n'est pas faite (A3, A5)
{
  const cas = JSON.parse(readFileSync(new URL("cas.json", import.meta.url), "utf8")).find(c => c.id === "poutre-exemple").entrees, etat = (quoi, plus, voulu) => { const r = m.issue(poutre.verifier({ ...cas, q: 1, la: .6, ...plus }).V); n++; vrai("États", quoi, r === voulu, `${r} au lieu de ${voulu}`); };
  etat("poutre courante", {}, "ok"); etat("béton de 11 MPa", { fck: 11, L: 4 }, "hors"); etat("trop d'acier", { As: .0045 }, "hors"); etat("presque pas d'acier", { As: 1e-4, L: 1 }, "hors"); etat("cadres trop espacés", { s: .4 }, "hors"); etat("trop peu de cadres", { Asw: 1e-5, L: 1 }, "hors");
  etat("barres lisses", { barre: "lisse" }, "nonv"); etat("barres inconnues, acier de 500 MPa", { barre: "inconnue" }, "nonv"); etat("barres à reliefs, acier de 235 MPa", { fyk: 235, L: 4 }, "ok"); etat("lisses et trop chargée", { barre: "lisse", q: 90 }, "nok");
  const f = fourchette(E => poutre.verifier({ ...cas, q: 1, la: .6, L: 4, ...E }).V, { fck: 14 }, { fck: [10, 16] }); vrai("États", "doute qui sort du domaine", f.verdict === "sans", f.verdict);
}

// ---- 5. Charge concentrée sur un mur : la même longueur dans la descente de charges et dans la semelle filante (A4)
for (let i = 0; i < 500; i++) {
  const P = { a: al(.1, 2), H: al(.5, 5), mur: m.MURS[i % 3], c: i % 2 ? 50 : al(.3, 2) }, f = filante.verifier({ B: .6, t: .2, h: .3, d: .25, ht: .5, gt: 18, ex: 0, L: 100, As: 5e-4, fck: 25, fyk: 500, sol: 200, NG: 50, NQ: 10, P: { ...P, L: 100, G: 10, Q: 10 } }).Ld, s = surMur({ g: 3, q: 2, L: 5, pose: [[20, 1]], large: P.a }, { n: 1, cotes: 1, gt: 0, qt: 0, plus: 0, hm: P.H, gm: 3, type: P.mur, c: P.c }).pied; n++;
  vrai("Mur", "même diffusion dans les deux pages", Math.abs(f - s) < 1e-9 && s <= 2 * P.c + 1e-9, `${f} et ${s}`);
}
noter("Mur", "2,5 m, appui de 20 cm, sans armatures", m.longueur({ a: .2, H: 2.5, mur: "seul" }), 1.867, .001); noter("Mur", "2,5 m, appui de 20 cm, armé", m.longueur({ a: .2, H: 2.5, mur: "arme" }), 3.087, .001); noter("Mur", "2,5 m, appui de 20 cm, maçonnerie", m.longueur({ a: .2, H: 2.5, mur: "maconnerie" }), 1.643, .001);

// ---- 6. Témoins : chaque page, chaque mode ; et la charge admissible, juste sous et juste au-dessus
{
  const { sansPage, etatDe } = await import("../src/calcul/onglet.js"), { vide } = await import("../src/calcul/releve.js"), f = new URL("temoins.json", import.meta.url), T = {}, pages = {};
  for (const id of ["dallage", "plancher", "poutrelles", "poutre", "poteau", "semelle", "filante", "portance", "profile", "longrine", "solive", "descente", "mur", "linteau", "plancherbois", "feu", "continue", "assemblage", "arc", "soutenement"]) pages[id] = (await import(`../src/calcul/${id}.js`)).default;
  for (const [id, faire] of Object.entries(pages)) {
    const { o, C } = sansPage(x => faire({ ...x, autres: pages }));
    for (const mode of o.modes || [""]) {
      const S = etatDe(vide(), id, o); S.mode = mode; o.surMode?.(S.E, mode); Object.assign(C, S.choix); const V = o.evaluer(S.E, mode); T[`${id}${mode && ", " + mode}`] = Object.fromEntries(V.map(v => [v.id, [+v.taux.toPrecision(8), v.etat || ""]]));
      const M = await import(`../src/calcul/moteur-${{ profile: "acier", solive: "bois", descente: "ouvrage" }[id] || id}.js`); if (!M.admissible || !o.entrees || ["solive", "profile", "dallage", "longrine"].includes(id)) continue;
      const I = o.entrees(S.E, mode), adm = M.admissible(I); if (!adm) continue; const val = (adm.tout || adm).val, cle = { plancherbois: { "": "q" }, continue: { "": "q" }, feu: { bois: "q" }, arc: { repartie: "q" }, soutenement: { poids: "q", console: "q" }, linteau: { repartie: "q", ponctuelle: "PQ" }, poutre: { repartie: "q", ponctuelle: "Q" }, plancher: { repartie: "q", ilot: "qs" }, poutrelles: { repartie: "q", ilot: "qs" } }[id]?.[mode] || (["semelle", "filante", "portance", "poteau"].includes(id) ? "NQ" : id === "mur" ? "NQf" : "Q");
      if (val > 0) { const t = k => Math.max(...M.verifier(I.P?.Q >= 0 ? { ...I, P: { ...I.P, Q: val * k } } : { ...I, [cle]: val * k }).V.map(v => v.taux)); n += 2; vrai(id, `charge admissible, ${mode}`, t(.999) <= 1 && t(1.002) > 1, `${val} : taux ${t(.999)} et ${t(1.002)}`); }
    }
  }
  if (process.argv.includes("--figer")) { writeFileSync(f, JSON.stringify(T, null, 1) + "\n"); console.log(`Témoins écrits : ${Object.keys(T).length} cas.`); }
  const A = JSON.parse(readFileSync(f, "utf8")); temoins = Object.values(A).reduce((s, x) => s + Object.keys(x).length, 0);
  for (const c of new Set([...Object.keys(A), ...Object.keys(T)])) for (const v of new Set([...Object.keys(A[c] || {}), ...Object.keys(T[c] || {})])) { const a = A[c]?.[v], b = T[c]?.[v]; vrai("Témoin", `${c}, ${v}`, a && b && a[1] === b[1] && Math.abs(a[0] - b[0]) <= 1e-6 * Math.max(1, Math.abs(a[0])), `${b} au lieu de ${a}`); }
}

// ---- 6 bis. Retrait (EN 1992-1-1, 3.1.4 et 7.4.3 (6)) : tableau 3.2, puis courbure refaite par équilibre de tranches de béton qui se raccourcissent, acier compris, sans aucun effort extérieur
{
  for (const [fck, RH, ref] of [[20, 60, .49], [20, 40, .58], [20, 80, .30], [40, 60, .38], [40, 80, .24]]) noter("Retrait", `séchage, C${fck}, humidité ${RH} % (‰), tableau 3.2`, m.retrait(fck, 100, RH).cd0 * 1000, ref, .025);
  noter("Retrait", "endogène, C25 (‰)", m.retrait(25, 100).ca * 1000, .0375, 1e-9); for (const [h0, kh] of [[80, 1], [150, .925], [200, .85], [400, .725], [800, .7]]) noter("Retrait", `k_h, h0 = ${h0} mm`, m.retrait(25, h0).kh, kh, 1e-9);
  for (let i = 0; i < 300; i++) {
    const h = al(.12, .9), b = al(.15, .5), te = i % 2, beff = te ? b + al(.2, 2) : b, hf = te ? al(.08, .11) : 0, d = h - al(.025, .06), As = al(.003, .02) * b * d, E = al(8000, 14000), cs = al(2e-4, 6e-4), s = m.courber(m.section(As, d, beff, b, hf, h, m.ES / E), As, d, cs, E);
    for (const [quoi, ht, k] of [["non fissurée", h, s.k1], ["fissurée", s.x2, s.k2]]) {                       // déformation e0 + c z ; béton : E (e0 + c z + cs), acier : Es (e0 + c d) ; N = 0 et M = 0
      const plein = quoi === "fissurée" ? 0 : -E * As; let S0 = m.ES * As + plein, S1 = S0 * d, S2 = S1 * d, T0 = plein * cs, T1 = T0 * d;   // plein : le béton n'est pas là où passe l'acier
      const nb = 1500, dz = ht / nb; for (let j = 0; j < nb; j++) { const z = (j + .5) * dz, a = E * (z < hf ? beff : b) * dz; S0 += a; S1 += a * z; S2 += a * z * z; T0 += a * cs; T1 += a * z * cs; }
      const c = Math.abs((S0 * T1 - S1 * T0) / (S0 * S2 - S1 * S1)); n++; vrai("Retrait", `courbure, section ${quoi}`, Math.abs(c / k - 1) < .01, `${c} contre ${k} ; h ${h}, b ${b}, beff ${beff}`);
    }
  }
  const { plaqueRetrait } = await import("../src/calcul/moteur-plancher.js"); noter("Retrait", "plaque carrée / bande (équation de Poisson : 0,0737 / 0,125)", plaqueRetrait(1, 1), .5894, .001); noter("Retrait", "plaque très longue / bande", plaqueRetrait(1, 12), 1, 1e-6);
}

// ---- 7. Charges mobiles (EN 1991-1-1, 6.3.2.3 et 6.2.1), poids favorable et ψ0. Références : calcul Python du guide, travail/outils/complements.py ; puis comparaison à un balayage fin des places
{
  const { sansPage, etatDe } = await import("../src/calcul/onglet.js"), { vide } = await import("../src/calcul/releve.js"), G = await import("../src/calcul/moteur-plancher.js"), J = await import("../src/calcul/moteur-poutrelles.js"), P = await import("../src/calcul/moteur-poteau.js"), O = await import("../src/calcul/moteur-ouvrage.js");
  const page = async (id, plus, choix = {}) => { const { o, C } = sansPage((await import(`../src/calcul/${id}.js`)).default), S = etatDe(vide(), id, o); Object.assign(C, S.choix, choix); const E = { ...S.E, ...plus }; return { V: o.evaluer(E, o.modes?.[0] || ""), I: o.entrees?.(E, o.modes?.[0] || "") }; }, max = (V, f) => Math.max(...V.filter(f).map(v => v.taux));
  for (const [cl, pneus, sol, dalle] of [["FL1", "pneus", 1.0091, .8742], ["FL1", "pleins", 1.0091, 1.1622], ["FL2", "pneus", 1.4756, 1.2022]]) { noter("Chariot", `dallage, ${cl}, angle libre`, max((await page("dallage", {}, { chariot: cl })).V, v => v.d), sol, .002); noter("Chariot", `dalle, ${cl}, ${pneus}, sans stockage`, max((await page("plancher", { q: 0 }, { chariot: cl, pneus })).V, v => v.d && v.ou === "dalle"), dalle, .003); }
  const pj = (await page("poutrelles", { q: 0 })).I; for (const [cl, axe, ref] of [["FL1", 26, 2.6246], ["FL2", 40, 3.7203]]) noter("Chariot", `poutrelle, ${cl}, une roue`, J.verifier({ ...pj, mode: "pied", Q: .7 * axe, plat: .2, y: pj.L / 2 }).V.find(v => v.id === "M").taux, ref, .001);
  for (const cotes of [2, 4]) for (const [axe, voie] of [[26, .85], [63, 1], [0, 0]]) {                  // les places essayées contre un balayage : au plus 1,5 % d'écart
    const I = { ...(await page("plancher", {})).I, cotes, chariot: axe ? { axe, voie, phi: 1.4 } : null, Qk: axe ? 0 : 7 }, V = G.verifier(I).V, plat = axe ? .2 : .05, t = { dalle: 0, poutre: 0 };
    for (const sens of axe ? [0, 1] : [0]) for (let a = 0; a <= 12; a++) for (let b = 1; b <= 12; b++) { const d = axe ? [0, voie] : [0], fx = sens ? d.map(z => I.e * a / 24 + z) : [I.e * a / 24], fy = sens ? [I.Lp * b / 24] : d.map(z => I.Lp * b / 24 + z); for (const v of G.verifier({ ...I, mode: "essieu", Q: axe ? .7 * axe : 7, plat, q: axe ? I.q : 0, fx, fy }, 1, { n: 120, sansFleche: true, mobile: true }).V) if (v.r) t[v.ou] = Math.max(t[v.ou], v.taux); }
    for (const ou of ["dalle", "poutre"]) { n++; vrai("Charge mobile", `${ou}, ${cotes} côtés, essieu ${axe}`, max(V, v => v.d && v.ou === ou) >= t[ou] * .985, `${max(V, v => v.d && v.ou === ou)} contre ${t[ou]} au balayage`); }
  }
  for (const id of ["plancher", "poutrelles", "poutre", "profile"]) { let avant = 0; for (const c of ["FL1", "FL2", "FL3", "FL4", "FL5", "FL6"]) { const x = max((await page(id, {}, { chariot: c })).V, v => v.d); n++; vrai(id, "un chariot plus lourd ne diminue pas le taux", x >= avant, `${c} : ${x} après ${avant}`); avant = x; } }
  for (let i = 0; i < 200; i++) {                                              // le mur ne perd aucune charge : dessus + plancher + son étage = pied
    const D = { n: 1 + i % 4, cotes: 1 + i % 2, gt: al(0, 2), qt: al(0, 1), plus: al(0, 5), hm: 3, gm: al(3, 12), type: "maconnerie", c: 5, ...(i % 3 ? {} : { psi: [.7, .5] }) }, R = O.surMur({ g: al(2, 5), q: al(1, 5), L: al(3, 6), pose: i % 2 ? [[20, 1]] : [], large: 1 }, D), W = O.versMur(R, D); n += 2;
    vrai("Descente", "mur : charges permanentes conservées", Math.abs(W.NGs + W.NGf + D.hm * D.gm - R.NG) < 1e-9, JSON.stringify(W)); vrai("Descente", "mur : charges variables conservées, ou plus", W.NQs + W.NQf >= R.NQ - 1e-9 && (D.psi || Math.abs(W.NQs + W.NQf - R.NQ) < 1e-9), JSON.stringify(W));
  }
  { const D = { n: 2, cotes: 2, gt: 1, qt: 2, plus: 0, hm: 2.5, gm: 3, type: "seul", c: 5 }, Q = { g: 3, q: 4, L: 5, pose: [], large: 1 }, ent = O.surMur(Q, D).NQ, psi = O.surMur(Q, { ...D, psi: [.7, .5] }); noter("Descente", "planchers et neige en entier (kN/m)", ent, 2 * 4 * 5 + 2 * 5, 1e-9); noter("Descente", "planchers entiers, neige × 0,5 (kN/m)", psi.NQ, 45, 1e-9); noter("Descente", "au pied, niveau par niveau (kN/m)", O.niveaux(psi, { ...D, psi: [.7, .5] }).at(-1).cQ, 45, 1e-9); }
  const po = (await page("poteau", {})).I, X = (M, NG) => P.verifier({ ...po, M, NG, NQ: 600 }); for (let i = 0; i < 300; i++) { const M = al(5, 80), g = al(5, 400), r = X(M, g), seul = P.verifier({ ...po, M, NG: g, NQ: -(m.GG - 1) / m.GQ * (g + r.pp) }).V[0].taux; n++; vrai("Poteau", "le cas du poids seul à 1,0 est couvert", r.V[0].taux >= seul * (1 - 1e-6), `${r.V[0].taux} contre ${seul} ; M ${M}, G ${g}`); }
  const fi = (await page("filante", {})).I; for (let i = 0; i < 300; i++) { const I = { ...fi, ex: al(.01, .2) * fi.B, ht: al(.1, 2), terrain: { methode: "pressio", nature: "argile", pl: .8, EM: 8, al: .67, encastre: false } }, r = filante.verifier(I), u = r.V.find(v => v.id === "U"), W = r.pp + r.terre, NEd = r.NEd, e = I.ex * NEd / (NEd + W), ie = 1 - 2 * e / I.B, p = (NEd + W) / I.B; n++; vrai("Semelle filante", "poids favorable à 1,0 couvert", !u || ie < .02 || u.taux >= (p - r.G.q0) / (ie * r.G.rELU) * (1 - 1e-9), `${u?.taux}`); }
}

// ---- 8. Journal du calcul de la poutre : chaque étape refaite d'après sa formule écrite, puis l'équilibre de la section
{
  let faites = 0; for (let i = 0; i < 1500; i++) {
    const h = al(.2, 1), b = al(.12, .5), te = i % 2, d = h - al(.03, .06), phi = [.012, .016, .02, .025][i % 4], nb = 2 + i % 5, I = { mode: i % 3 ? "repartie" : "ponctuelle", L: al(2, 10), b, h, hf: te ? al(.08, .16) : 0, beff: te ? b + al(.2, 1.5) : 0, n: nb, phi, As: nb * Math.PI * phi ** 2 / 4, d, cg: +(i % 5 === 0), cd: 0, Ash: i % 5 ? 0 : 2e-4, dh: d, na: nb, la: al(.1, .5), Asp: i % 7 ? 0 : 3e-4, dp: h + .02, Asw: 1e-4, s: al(.08, .4), fck: al(15, 50), fyk: 500, g: al(0, 20), q: al(0, 30), Q: al(0, 100), x: 1, psi2: .3 };
    const r = poutre.verifier(I), e = poutre.equilibre(r); n++; vrai("Poutre", "le béton comprimé équilibre l'acier", Math.abs(e.Fc / e.Fs - 1) < 1e-9, `${e.Fc} contre ${e.Fs} kN`);
    for (const p of poutre.journal(I, r)) { if (!p.refaire) continue; faites++; const v = [].concat(p.refaire()); n++; vrai("Poutre", `journal, étape ${p.cle}`, v.every((x, j) => Math.abs(x - p.res[j][0]) <= 1e-9 * Math.max(1, Math.abs(x))), `${v} au lieu de ${p.res.map(x => x[0])}`); }
  }
  vrai("Poutre", "journal", faites > 15000, `${faites} étapes refaites`);
}

// ---- 8 bis. Carbone collé : second calcul écrit à part, par tranches de béton, avec les valeurs des avis techniques 3.3/20-1021_V3 et 3.3/19-1005_V3
{
  const { PLATS, BANDES } = await import("../src/calcul/moteur-carbone.js"), proche = (quoi, a, b, tol) => { n++; vrai("Carbone", quoi, Math.abs(a / b - 1) <= tol, `${a} au lieu de ${b}`); }; let faits = 0, dec = 0;
  const tranches = (I, te, ec, x, sigma, ss, Ed, ei) => { const nb = 1500, dy = x / nb; let F = 0, Mo = 0; for (let i = 0; i < nb; i++) { const y = (i + .5) * dy, s = sigma(ec * (1 - y / x)) * (te && y < I.hf ? I.beff : I.b) * dy * 1000; F += s; Mo += s * (I.h - y); } const Fs = I.As * ss(ec * (I.d / x - 1)) * 1000, ef = Math.max(0, ec * (I.h / x - 1) - ei), Ff = I.carb.n * I.carb.bf * I.carb.t * Ed * ef * 1000; return { N: F - Fs - Ff, M: Mo - Fs * (I.h - I.d), ef, sc: sigma(ec) }; };
  const dich = (f, a, b) => { for (let i = 0; i < 45; i++) { const k = (a + b) / 2; f(k) < 0 ? a = k : b = k; } return (a + b) / 2; };
  proche("module de calcul des plats, exemple de l'avis (annexe 4)", 165000 / 1.1 / 1.05, 142900, 1e-3);
  for (let i = 0; i < 160; i++) {
    const te = i % 2 === 1, h = al(.35, .9), b = al(.2, .45), d = h - al(.04, .06), phi = .016, nb = 2 + i % 4, noms = ["p50", "p80", "p100", "p120", "p150"], carb = { ...PLATS[noms[i % 5]], n: 1, x0: .1 }, I = { mode: "repartie", L: al(4, 9), b, h, d, hf: te ? .12 : 0, beff: te ? b + al(.3, 1.2) : 0, n: nb, phi, As: nb * Math.PI * phi ** 2 / 4, na: nb, la: .3, Asw: 1e-4, s: .15, fck: al(20, 45), fyk: 500, g: al(1, 10), q: al(1, 30), Q: 0, x: 0, psi2: .3, carb };
    const r = poutre.verifier(I), c = r.cb, fcd = I.fck / 1.5, fyd = 500 / 1.15, Ed = 165000 / (1.1 * 1.05), acier = e => Math.max(-fyd, Math.min(fyd, 2e5 * e)), pr = e => fcd * (e >= .002 ? 1 : 1 - (1 - e / .002) ** 2);
    // Allongement initial : section fissurée sous g seul, module de longue durée
    const lin = (E, M, ei, sansCarbone) => { const J = sansCarbone ? { ...I, carb: { ...carb, n: 0 } } : I, eq = ec => { const x = dich(x => tranches(J, te, ec, x, e => E * e, e => 2e5 * e, Ed, ei).N, .001, h * .999); return { x, ec, ...tranches(J, te, ec, x, e => E * e, e => 2e5 * e, Ed, ei) }; }; return eq(dich(ec => eq(ec).M - M, 1e-7, .01)); };
    if (i < 24) { const E = r.E, M0 = r.g * I.L ** 2 / 8, s0 = lin(E, M0, 0, true); proche("allongement initial", c.ei, s0.ec * (h / s0.x - 1), 3e-3); const s1 = lin(r.Ecm, r.q * I.L ** 2 / 8, 0); proche("contrainte du béton en service", c.serv[0][1], s0.sc + s1.sc, 4e-3); }
    const ecDe = x => Math.min(.0035, (.008 + c.ei) / (h / x - 1)), x = dich(x => tranches(I, te, ecDe(x), x, pr, acier, Ed, c.ei).N, .001, h * .99), u = tranches(I, te, ecDe(x), x, pr, acier, Ed, c.ei); faits++;
    proche("moment résistant", c.MRd, u.M, 2e-3); n++; vrai("Carbone", "le carbone ne diminue pas la flexion", !c.plast || c.MRd >= r.R.MRd * .985, `${c.MRd} contre ${r.R.MRd}`);
    const bare = poutre.verifier({ ...I, carb: null }).f; n++; vrai("Carbone", "flèche entre poutre nue et charges permanentes seules", r.f.max <= bare.max * (1 + 1e-9) && r.f.max >= bare.vide * (1 - 1e-9) && r.f.ajout <= bare.ajout * (1 + 1e-6), `${r.f.max}, nue ${bare.max}, vide ${bare.vide}`);
    const ft = .21 * I.fck ** (2 / 3), lm = .7 * Math.sqrt(Ed * carb.t * 1000 / ft), kb = 1.06 * Math.sqrt((2 - carb.bf / b) / (1 + carb.bf / .4)); proche("longueur d'ancrage", c.lmax * 1000, lm, 1e-9); proche("effort d'ancrage", c.Tmax, .5 * kb * carb.bf * 1000 * Math.sqrt(Ed * carb.t * 1000 * ft) / 1000, 1e-9);
    if (c.dec) { dec++; const pu = 1.35 * r.g + 1.5 * r.q, y0 = Math.sqrt(2 * (r.MEd - c.y.M) / pu); proche("longueur où l'acier est à sa limite", c.dec.dx, y0, .03); proche("cisaillement de la colle", c.dec.tau, carb.t * (c.e.sf - c.y.sf) / c.dec.dx + 7.8 * (1.1 - c.y.M / r.MEd) * ft, 1e-9); }
    const W = { ...BANDES[i % 3 ? "w230" : "w300"], b: .1, s: .2 }, v = poutre.verifier({ ...I, bande: W }).bd, Et = 220000 / 1.32 * W.t * 1000, z = Math.min(.9 * d, h - (te ? .12 : 0) - .7 * Math.sqrt(Et / ft) / 3000), e = Math.min(.0156 / 1.5 / 2, .5 * Math.sqrt(ft / Et), .004); proche("bandes", v.VRdf, 2 * W.t * .5 * z * e * 220000 / 1.32 * 1000, 1e-9); n++; vrai("Carbone", "bandes sous la limite du béton", v.VRd <= r.T.VRdmax && v.VRd >= r.T.VRd - 1e-9, `${v.VRd}`);
    const rr = poutre.verifier({ ...I, bande: W }); for (const p of poutre.journal({ ...I, bande: W }, rr)) if (p.refaire) { const w = [].concat(p.refaire()); n++; vrai("Carbone", `journal, étape ${p.cle}`, w.every((y, j) => Math.abs(y - p.res[j][0]) <= 1e-9 * Math.max(1, Math.abs(y))), `${w} au lieu de ${p.res.map(y => y[0])}`); }
    // Plus de charge ne baisse aucun taux propre au carbone
    const plus = poutre.verifier({ ...I, q: I.q * 1.1 }); for (const k of ["M", "N", "S", "R", "D"]) { const a = r.V.find(v => v.id === k), b = plus.V.find(v => v.id === k); if (a && b) { n++; vrai("Carbone", `taux ${k} croissant`, b.taux >= a.taux * (1 - 1e-6), `${b.taux} après ${a.taux}`); } }
  }
  vrai("Carbone", "cas essayés", faits === 160 && dec > 10, `${faits} sections, ${dec} avec décollement`);
}

// ---- 8 ter. Poutre en béton entre deux U : partage refait à part, avec la section fissurée résolue par dichotomie
{
  const cat = JSON.parse(readFileSync(new URL("../src/profils-u.json", import.meta.url), "utf8")), proche = (quoi, a, b, tol) => { n++; vrai("Moise", quoi, Math.abs(a - b) <= tol * Math.max(1e-9, Math.abs(b)), `${a} au lieu de ${b}`); };
  for (let i = 0; i < 300; i++) {
    const h = al(.4, .8), b = al(.2, .4), d = h - .05, p = cat[i % cat.length], q = al(2, 30), ponct = i % 3 === 0, I = { mode: ponct ? "ponctuelle" : "repartie", L: al(4, 9), b, h, d, hf: 0, beff: 0, n: 4, phi: .02, As: 4 * Math.PI * .02 ** 2 / 4, na: 4, la: .3, Asw: 1e-4, s: .15, fck: al(20, 40), fyk: 500, g: al(2, 12), q: ponct ? 0 : q, Q: ponct ? q * 3 : 0, x: 0, psi2: .5 }; I.x = I.L / 2;
    const U = { h: p.h / 1000, I: p.Iy * 1e-8, W: p.Wel * 1e-6, Av: p.Avz * 1e-4, G: p.G, fy: 235 }, r = poutre.verifier({ ...I, U }), lourde = poutre.verifier({ ...I, g: I.g + 2 * p.G * 9.81 / 1000 }), t = (V, id) => V.find(v => v.id === id).taux;
    const EI = E => { let a = 0, z = d; const N = 2e5 / E * I.As; for (let k = 0; k < 60; k++) { const x = (a + z) / 2; b * x * x / 2 < N * (d - x) ? a = x : z = x; } return E * (b * a ** 3 / 3 + N * (d - a) ** 2); }, u = 2 * 210000 * U.I, add = ponct ? 1.5 * I.Q * I.L / 4 : 1.5 * q * I.L ** 2 / 8, part = E => u / (u + EI(E));
    proche("moment resté dans la poutre", r.Mb, lourde.MEd - part(r.Ecm) * add, 1e-6); proche("taux des U en flexion", t(r.V, "U"), part(r.E) * add / (2 * U.W * 235e3), 1e-6); proche("effort tranchant inchangé", t(r.V, "V"), t(lourde.V, "V"), 1e-9);
    const c = ponct ? I.Q * .5 * I.L ** 3 / 48 : 5 * q * .5 * I.L ** 4 / 384, eb = c / lourde.f.ajout; proche("flèche ajoutée partagée", r.f.ajout, c / (eb + u), .004); n++; vrai("Moise", "flèche entre à vide et sans U", r.f.max >= lourde.f.vide - 1e-9 && r.f.max <= lourde.f.max + 1e-9, `${r.f.max}`);
    for (const e of poutre.journal({ ...I, U }, r)) if (e.refaire) { const w = [].concat(e.refaire()); n++; vrai("Moise", `journal, étape ${e.cle}`, w.every((y, j) => Math.abs(y - e.res[j][0]) <= 1e-9 * Math.max(1, Math.abs(y))), `${w} au lieu de ${e.res.map(y => y[0])}`); }
  }
}

// ---- 8 quater. Attaches des deux U : boulon dans le béton, trous, suspentes, éclisse et collage refaits à part
{
  const cat = JSON.parse(readFileSync(new URL("../src/profils-u.json", import.meta.url), "utf8")), bois = await import("../src/calcul/moteur-bois.js"), proche = (quoi, a, b, tol) => { n++; vrai("Attaches", quoi, Math.abs(a - b) <= tol * Math.max(1e-9, Math.abs(b)), `${a} au lieu de ${b}`); }, dit = (quoi, ok, x = "") => { n++; vrai("Attaches", quoi, ok, String(x)); }; let eclisses = 0;
  for (let i = 0; i < 160; i++) {
    const h = al(.45, .9), b = al(.2, .4), d = h - .05, te = i % 2, hf = te ? .12 : 0, beff = te ? 1 : 0, p = cat.filter(p => p.h / 1000 < h - hf - .1 && p.h >= 160)[i % 9], q = al(5, 25), ponct = i % 3 === 0, D = [14, 16, 18, 20][i % 4], cl = ["c46", "c56", "c68", "c88", "c109"][i % 5], sb = al(.3, .7), nbout = 2 + i % 4, L = al(4, 9); if (!p) continue;
    const S0 = bois.enU(p), I = { mode: ponct ? "ponctuelle" : "repartie", L, b, h, d, hf, beff, n: 4, phi: .02, As: 4 * Math.PI * .02 ** 2 / 4, na: 4, la: .3, Asw: 1e-4, s: .15, fck: al(20, 40), fyk: 500, g: al(2, 12), q: ponct ? 2 : q, Q: ponct ? q * 3 : 0, x: L * al(.2, .8), psi2: .5, U: { ...S0, G: p.G, fy: 235 }, R: { S: S0, n: 2, appui: "poutre", nuance: "S235", db: D, clb: cl, sb, nbout, lit: d - .01, eclisse: "auto", pos: .33, pmax: 60, X: { plats: i % 4 ? "bas" : "deux", nf: 0, nw: 0, d: 16, cl: "c88", nuP: "S355", ta: 12, tp: 12, p1: 70, serrage: i % 7 ? "ajuste" : "jeu", mu: .3 } } };
    const r = poutre.verifier(I), S = r.um.S, F = r.um.F, t = id => S.V.find(v => v.id === id).taux;
    // Boulon : profondeur de béton écrasé x trouvée par dichotomie, moment du boulon égal à sa résistance plastique
    const fub = { c46: 400, c56: 500, c68: 600, c88: 800, c109: 1000 }[cl], fy = { c46: .6, c56: .6, c68: .8, c88: .8, c109: .9 }[cl] * fub, As = { 14: 115, 16: 157, 18: 192, 20: 245 }[D], Mp = fy / 1.25 * (4 * As / Math.PI) ** 1.5 / 6, pr = Math.sqrt(3) * I.fck / 1.5 * D; let lo = 0, hi = b * 500; for (let k = 0; k < 60; k++) { const x = (lo + hi) / 2; pr * x * (p.tw / 2 + x / 2) < Mp ? lo = x : hi = x; }
    const FR = Math.min(pr * lo, ({ c46: .6, c56: .6, c68: .5, c88: .6, c109: .5 })[cl] * fub * As / 1.25, 2.5 * Math.min(1, fub / 360) * 360 * D * p.tw / 1.25) / 1000, Va = ponct ? Math.max(1.5 * I.Q * (L - I.x) / L, 1.5 * I.Q * I.x / L) + 1.5 * I.q * L / 2 : 1.5 * q * L / 2;
    proche("résistance d'un boulon", S.B.FRd, FR, 1e-6); proche("boulons des bouts", t("lE"), S.p * Va / 2 / nbout / FR, 1e-6);
    // Trous : au-dessus des barres, dans l'âme du U ; U dans la hauteur de la poutre
    const rt = (D + (D >= 16 ? 2 : 1)) / 2000; if (t("lD") <= 1) dit("trous au-dessus des barres et hors des congés", F.bas + rt <= I.R.lit - .02 + 1e-9 && F.haut >= F.y0 + (p.tf + p.r + D) / 1000 - 1e-9 && F.bas <= F.y0 + (p.h - p.tf - p.r - D) / 1000 + 1e-9 && F.y0 + p.h / 1000 <= h + 1e-9, JSON.stringify(F));
    const xs = S.trous_bois.xs, bt = xs.slice(0, nbout); dit("boulons rangés, symétriques, sans vide", xs.every((x, j) => (!j || x > xs[j - 1]) && Math.abs(x + xs.at(-1 - j) - L) < 1e-6) && S.trous_bois.large <= Math.max(sb, S.vide + .1) + 1e-6, `${S.trous_bois.large} pour ${sb} et ${S.vide}`);
    const c = d - (F.haut + F.bas) / 2, lz = Math.min(.06, c) + bt.at(-1) - bt[0] + c, cad = 1e-4 / .15 * lz * 500 / 1.15 * 1000; proche("cadres des bouts", t("lS"), S.p * Va / cad + (r.VEd > r.VRc ? r.VEd / r.T.VRds : 0), 1e-6);
    // Collage : la même section, découpée en 4 000 tranches, U ramenés à une bande de même aire et de même inertie
    { const E = r.Ecm, A = 2 * p.A * 1e-4, y = F.y0 + p.h / 2000, bt2 = z => te && z < hf ? beff : b; let u = 0, v = h; const N = 4000; for (let k = 0; k < 50; k++) { const x = (u + v) / 2; let s = 0; for (let j = 0; j < N; j++) { const z = x * (j + .5) / N; s += bt2(z) * x / N * (x - z); } s < 2e5 / E * I.As * (d - x) + 2.1e5 / E * A * (y - x) ? u = x : v = x; } let J = 0; for (let j = 0; j < N; j++) { const z = u * (j + .5) / N; J += bt2(z) * u / N * (u - z) ** 2; } proche("rigidité collée", r.um.colle.ici, E * J + 2e5 * I.As * (d - u) ** 2 + 2.1e5 * (A * (y - u) ** 2 + 2 * p.Iy * 1e-8), 2e-3); dit("un collage raidit", r.um.colle.ici >= r.um.colle.libre * .999, `${r.um.colle.ici} contre ${r.um.colle.libre}`); }
    if (S.X) { eclisses++; const X = S.X, m = z => (1.5 * I.q * z * (L - z) / 2 + (ponct ? 1.5 * I.Q * (z <= I.x ? z * (L - I.x) : I.x * (L - z)) / L : 0)) * S.p / 2, a = X.z - X.long / 2000, e = X.z + X.long / 2000; let mx = 0; for (let j = 0; j <= 400; j++) mx = Math.max(mx, m(Math.min(L, Math.max(0, a + (e - a) * j / 400)))); proche("moment à l'éclisse", X.M, mx, 4e-3); dit("aucun boulon sous l'éclisse", S.D.x.every(z => xs.slice(nbout, -nbout).every(x => Math.abs(x - z) >= X.long / 2000 - 1e-6)) || L < 5); dit("pièces plus légères que le U entier", S.D.poids < p.G * L); }
    const fixe = { ...I, R: { ...I.R, X: { ...I.R.X, nf: S.X?.nf || 3, nw: S.X?.nw || 4 } } }, r1 = poutre.verifier(fixe), r2 = poutre.verifier({ ...fixe, q: I.q * 1.2, Q: I.Q * 1.2 }); for (const v of r1.um.S.V) { const w = r2.um.S.V.find(w => w.id === v.id); dit(`taux ${v.id} croissant`, w.taux >= v.taux * (1 - 1e-9), `${w.taux} après ${v.taux}`); }
    for (const e of poutre.journal(I, r)) if (e.refaire) { const w = [].concat(e.refaire()); dit(`journal, étape ${e.cle}`, w.every((y, j) => Math.abs(y - e.res[j][0]) <= 1e-9 * Math.max(1, Math.abs(y))), `${w} au lieu de ${e.res.map(y => y[0])}`); }
  }
  dit("des éclisses essayées", eclisses > 40, eclisses);
}

// ---- 9. Mur en maçonnerie : ce qui doit rester vrai
{
  const W = await import("../src/calcul/moteur-mur.js"), x = r => W.taux(r);
  for (let i = 0; i < 3000; i++) {
    const t = al(.1, 1), Lw = al(.5, 10), lb = al(.05, .4), I = { t, h: al(1, 6), Lw, w: i % 4 ? 0 : al(0, .05), matiere: ["brique", "pierre", "connue"][i % 3], joint: i % 2 === 0, fb: al(3, 80), fm: al(.3, 12), fk: al(.5, 8), gM: al(1.5, 3), gm: 20, plancher: i % 2 ? "beton" : "bois", sain: true, NGs: al(1, 200), NQs: al(0, 60), NGf: al(0, 30), NQf: al(0, 60), a: al(.2, 1) * t, lb, pb: al(.3, 1) * t, a1: al(0, Lw - lb), s: al(.5, 6), P: i % 5 ? { G: al(0, 80), Q: al(1, 120) } : null }, r = W.verifier(I), cas = `cas ${i}`; n += 8;
    { const A = W.verifier({ ...I, pose: "arete" }), q = id => A.V.find(v => v.id === id).taux / r.V.find(v => v.id === id).taux; vrai("Mur", "arête écrasée : jamais plus favorable que le tiers", q("T") >= 1 - 1e-9 && q("M") >= 1 - 1e-9, cas); }
    vrai("Mur", "réductions entre 0 et 1", [r.T, r.M, r.B].every(z => z.phi > 0 && z.phi <= .9 + 1e-9), cas); vrai("Mur", "mi-hauteur plus sévère que la seule excentricité", r.M.phi <= W.phiTete(r.M.e, t) + 1e-12, cas); if (r.C) vrai("Mur", "majoration entre 1 et 1,5", r.C.beta >= 1 && r.C.beta <= 1.5 && r.C.le <= Math.max(Lw, lb) + 1e-9, `${r.C.beta} ; ${cas}`);
    vrai("Mur", "un mortier plus fort n'augmente pas le taux", x(W.verifier({ ...I, fm: I.fm * 1.2 })) <= x(r) * (1 + 1e-9), cas); vrai("Mur", "un défaut d'aplomb n'aide pas", x(W.verifier({ ...I, w: (I.w || 0) + .02 })) >= x(r) * (1 - 1e-9), cas);
    vrai("Mur", "une charge d'exploitation plus forte n'aide pas", x(W.verifier({ ...I, NQf: I.NQf + 5, NQs: I.NQs + 5 })) >= x(r) * (1 - 1e-9), cas); vrai("Mur", "mur abîmé : jamais vérifié", m.issue(W.verifier({ ...I, sain: false }).V) !== "ok", cas);
    if (I.P) { const l = W.longueurAppui(I, I.pb); if (l > .02) { const q = W.appui({ ...I, lb: l }, r.f); n++; vrai("Mur", "longueur d'appui juste suffisante", Math.abs((m.GG * I.P.G + m.GQ * I.P.Q) / q.NRd - 1) < 1e-6 || q.beta === 1, `${l} ; ${cas}`); } }
  }
}

// ---- 12. Photos : chacune a son fichier et son style, sinon la page montre un cadre vide
{
  const { existsSync } = await import("node:fs"), lire = f => readFileSync(new URL(f, import.meta.url), "utf8"), site = lire("../textes/0-site.md"), css = lire("../src/style.css"), bloc = site.slice(site.search(/^photos:/m), site.indexOf("# Page d'accueil")), noms = [...bloc.matchAll(/^ {2}(\w+): \{ alt/gm)].map(m => m[1]);
  vrai("Photos", "liste lue", noms.length > 5, noms.join()); for (const k of noms) vrai("Photos", k, css.includes(`.photo-${k} {`) && existsSync(new URL(`../src/images/photo-${k}_c.webp`, import.meta.url)), "style ou fichier absent");
}

// ---- 11. Linteau : ce qui doit rester vrai
{
  const Y = await import("../src/calcul/moteur-linteau.js"), pire = r => Math.max(...r.V.filter(v => v.r).map(v => v.taux)), T = r => r.V.filter(v => "MVKC".includes(v.id)).map(v => v.taux);
  for (let i = 0; i < 1500; i++) {
    const h = al(.15, .6), L0 = al(.6, 5), I = { mode: i % 2 ? "ponctuelle" : "repartie", L0, a: al(.1, .5), b: al(.15, .5), h, d: h - al(.03, .06), n: 1 + i % 6, phi: al(.008, .025), phic: i % 5 ? al(.005, .01) : 0, br: 2, s: al(.08, .4), la: al(.08, .5), crosse: i % 3 ? 0 : 1, fck: al(12, 40), fyk: al(215, 500), barre: ["relief", "lisse", "inconnue"][i % 3], tm: al(.2, .6), hm: al(0, 8), gm: al(15, 25), decharge: i % 4 ? "triangle" : "hauteur", g: al(0, 30), q: al(0, 30), PG: al(0, 30), PQ: al(0, 60), x: al(0, 1) * L0, psi2: al(0, .8), matiere: ["brique", "pierre", "connue"][i % 3], joint: i % 2 === 0, fb: al(5, 40), fm: al(.5, 10), fk: al(.5, 5), gM: al(1.5, 3), Lt: al(.6, 3), Hp: al(1.5, 3) }, r = Y.verifier(I, 1, { n: 120 }), cas = JSON.stringify(I); n++;
    const W = r.C.r.reduce((s, [p, a, b]) => s + p * (b - a), r.C.u * r.L); vrai("Linteau", "les bandes du triangle redonnent son poids", Math.abs(W - r.C.W) < 1e-6, `${W} ; ${r.C.W}`);
    const H = Y.verifier({ ...I, decharge: "hauteur" }, 1, { n: 120 }), Tr = Y.verifier({ ...I, decharge: "triangle" }, 1, { n: 120 }); vrai("Linteau", "tout le mur pèse au moins autant que le triangle", H.C.W >= Tr.C.W - 1e-9 && H.MEd >= Tr.MEd - 1e-9, cas);
    const plus = Y.verifier({ ...I, q: I.q + 5, PQ: I.PQ + 5 }, 1, { n: 120 }); vrai("Linteau", "plus de charge n'aide pas", T(plus).every((x, j) => x >= T(r)[j] * (1 - 1e-9)), cas);
    vrai("Linteau", "la rouille n'aide pas en flexion", Y.verifier({ ...I, perte: .002 }, 1, { n: 120 }).R.MRd <= r.R.MRd + 1e-9, cas); if (I.barre !== "relief") vrai("Linteau", "barres lisses ou inconnues : jamais vérifié", m.issue(r.V) !== "ok", cas); vrai("Linteau", "barre inconnue : au moins aussi sévère", Y.verifier({ ...I, barre: "inconnue" }, 1, { n: 120 }).K.lbd >= Y.verifier({ ...I, barre: "relief" }, 1, { n: 120 }).K.lbd - 1e-12, cas);
    const use = Y.verifier({ ...I, perte: .001 }, 1, { n: 120 }); if (use.faible === r.faible) vrai("Linteau", "la rouille n'aide pas l'ancrage", use.K.lbd >= r.K.lbd - 1e-12, cas);      // des cadres qui ne comptent plus changent la règle : V d / z au lieu de V cot θ / 2
    if (i % 5 === 0) { const P = Y.perteLimite(I), X = p => Y.tauxPerte(I, p).taux; if (P?.id) vrai("Linteau", "perte limite : juste avant et juste après", X(P.p) <= 1 + 1e-9 && X(P.p + 2e-6) > 1, `${P.p} ; ${cas}`); }
  }
  const K = Y.carbonatation(20, 25, 40); vrai("Linteau", "carbonatation : 20 mm en 25 ans, 40 mm à 100 ans", Math.abs(K.K - 4) < 1e-9 && Math.abs(K.restant - 75) < 1e-9, JSON.stringify(K));
}

// ---- 10. Dessin des murs : hauteurs et joints entre les valeurs relevées, extrêmes compris ; aucun bloc hors du mur
{
  const { appareil, assises, dimensions } = await import("../src/calcul/appareil.js");
  for (let i = 0; i < 300; i++) {
    const E = { hb1: Math.round(al(4, 20)), hb2: Math.round(al(20, 40)), jb1: Math.round(al(2, 10)), jb2: Math.round(al(10, 40)) }, D = dimensions(["brique", "pierre", "connue"][i % 3], E), A = assises(D, 300), H = A.map(a => a.h), J = A.map(a => a.j * 10); n += 2;
    vrai("Mur", "assises entre les hauteurs et les joints relevés", Math.min(...H) === E.hb1 && Math.max(...H) === E.hb2 && Math.abs(Math.min(...J) - E.jb1) < 1e-6 && Math.abs(Math.max(...J) - E.jb2) < 1e-6, JSON.stringify(E));
    const d = appareil(D, { x: 0, y: 0, l: 230, h: 300, k: 4, coupe: i % 2 > 0, seul: i % 4 === 1, fond: "#fff" }).dessin.match(/ d="([^"]+)"/)[1], M = [...d.matchAll(/M([-\d.]+) ([-\d.]+)h([\d.]+)v([\d.]+)/g)].map(m => m.slice(1).map(Number)); vrai("Mur", "blocs dans le mur", !/NaN|Infinity/.test(d) && M.every(([x, y, l, h]) => x >= -.1 && y >= -.1 && x + l <= 230.2 && y + h <= 300.2), JSON.stringify(E));
  }
}

const nb = v => Number.isFinite(v) ? v.toLocaleString("fr-FR", { maximumSignificantDigits: 5 }) : String(v);
console.log("| Page | Grandeur | Obtenu | Attendu | Écart |\n|---|---|---|---|---|"); for (const l of lignes) console.log(`| ${l.page} | ${l.quoi} | ${nb(l.x)} | ${nb(l.ref)} | ${(l.e * 100).toFixed(2).replace(".", ",")} %${l.bon ? "" : " NON"} |`);
console.log(`\n${lignes.length} valeurs de référence, ${n} invariants, ${temoins} taux témoins.`);
if (process.env.GITHUB_STEP_SUMMARY) writeFileSync(process.env.GITHUB_STEP_SUMMARY, `${fautes.length ? `**Contrôle en échec** : ${fautes.length} faute(s).` : "**Contrôle réussi.**"} ${lignes.length} valeurs de référence, ${n} invariants, ${temoins} taux témoins.\n\n| Page | Grandeur | Obtenu | Attendu | Écart |\n|---|---|---|---|---|\n${lignes.map(l => `| ${l.page} | ${l.quoi} | ${nb(l.x)} | ${nb(l.ref)} | ${(l.e * 100).toFixed(2).replace(".", ",")} % |`).join("\n")}\n`, { flag: "a" });
if (fautes.length) { console.error(`\n${fautes.length} faute(s) :\n${fautes.slice(0, 12).join("\n")}`); process.exit(1); }
console.log("Contrôle réussi.");
