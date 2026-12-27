// lancer.mjs — contrôle des calculs, sans dépendance : « npm run controle ». Un écart arrête tout, et donc la publication (.github/workflows).
// 1. Cas de référence : controles/cas.json, entrées et résultats attendus, avec leur source. 2. Invariants : ce qui doit rester vrai pour toute donnée, sur des cas tirés au hasard et aux limites.
import { readFileSync } from "node:fs";
import * as m from "../src/calcul/moteur.js";
import * as poutre from "../src/calcul/moteur-poutre.js";
import * as filante from "../src/calcul/moteur-filante.js";
import { surMur } from "../src/calcul/moteur-ouvrage.js";
import { fourchette } from "../src/calcul/doutes.js";

const lignes = [], fautes = [];
const noter = (page, quoi, x, ref, tol) => { const e = ref ? Math.abs(x / ref - 1) : Math.abs(x), bon = e <= tol; lignes.push({ page, quoi, x, ref, e, bon }); if (!bon || !Number.isFinite(x)) fautes.push(`${page}, ${quoi} : ${x} au lieu de ${ref}`); };
const vrai = (page, quoi, ok, detail) => { if (!ok) fautes.push(`${page}, ${quoi} : ${detail}`); };

// ---- 1. Cas de référence
for (const c of JSON.parse(readFileSync(new URL("cas.json", import.meta.url), "utf8"))) {
  const r = (await import(`../src/calcul/moteur-${c.moteur}.js`))[c.fonction](c.entrees);
  for (const [k, [ref, tol]] of Object.entries(c.attendus)) noter(c.page, `${c.id}, ${k}`, k.split(".").reduce((o, x) => o?.[x], r), ref, tol);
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
  const f = fourchette(E => poutre.verifier(I(E)).V, base, { d: [49.2, 51.2], h: [54.5, 55.5], fck: [20, 27], fyk: [400, 500], g: [10.8, 13.2] }), M = f.detail.M;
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
  etat("poutre courante", {}, "ok"); etat("béton de 11 MPa", { fck: 11 }, "hors"); etat("trop d'acier", { As: .0045 }, "hors"); etat("presque pas d'acier", { As: 1e-4, L: 1 }, "hors"); etat("cadres trop espacés", { s: .4 }, "hors"); etat("trop peu de cadres", { Asw: 1e-5, L: 1 }, "hors");
  etat("barres lisses", { barre: "lisse" }, "nonv"); etat("barres inconnues, acier de 500 MPa", { barre: "inconnue" }, "nonv"); etat("barres à reliefs, acier de 235 MPa", { fyk: 235, L: 4 }, "ok"); etat("lisses et trop chargée", { barre: "lisse", q: 90 }, "nok");
  const f = fourchette(E => poutre.verifier({ ...cas, q: 1, la: .6, ...E }).V, { fck: 14 }, { fck: [10, 16] }); vrai("États", "doute qui sort du domaine", f.verdict === "sans", f.verdict);
}

// ---- 5. Charge concentrée sur un mur : la même longueur dans la descente de charges et dans la semelle filante (A4)
for (let i = 0; i < 500; i++) {
  const P = { a: al(.1, 2), H: al(.5, 5), mur: m.MURS[i % 3], c: i % 2 ? 50 : al(.3, 2) }, f = filante.verifier({ B: .6, t: .2, h: .3, d: .25, ht: .5, gt: 18, ex: 0, L: 100, As: 5e-4, fck: 25, fyk: 500, sol: 200, NG: 50, NQ: 10, P: { ...P, L: 100, G: 10, Q: 10 } }).Ld, s = surMur({ g: 3, q: 2, L: 5, pose: [[20, 1]], large: P.a }, { n: 1, cotes: 1, gt: 0, qt: 0, plus: 0, hm: P.H, gm: 3, type: P.mur, c: P.c }).pied; n++;
  vrai("Mur", "même diffusion dans les deux pages", Math.abs(f - s) < 1e-9 && s <= 2 * P.c + 1e-9, `${f} et ${s}`);
}
noter("Mur", "2,5 m, appui de 20 cm, sans armatures", m.longueur({ a: .2, H: 2.5, mur: "seul" }), 1.867, .001); noter("Mur", "2,5 m, appui de 20 cm, armé", m.longueur({ a: .2, H: 2.5, mur: "arme" }), 3.087, .001); noter("Mur", "2,5 m, appui de 20 cm, maçonnerie", m.longueur({ a: .2, H: 2.5, mur: "maconnerie" }), 1.643, .001);

const nb = v => Number.isFinite(v) ? v.toLocaleString("fr-FR", { maximumSignificantDigits: 5 }) : String(v);
console.log("| Page | Grandeur | Obtenu | Attendu | Écart |\n|---|---|---|---|---|"); for (const l of lignes) console.log(`| ${l.page} | ${l.quoi} | ${nb(l.x)} | ${nb(l.ref)} | ${(l.e * 100).toFixed(2).replace(".", ",")} %${l.bon ? "" : " NON"} |`);
console.log(`\n${lignes.length} valeurs de référence, ${n} invariants.`);
if (fautes.length) { console.error(`\n${fautes.length} faute(s) :\n${fautes.slice(0, 12).join("\n")}`); process.exit(1); }
console.log("Contrôle réussi.");
