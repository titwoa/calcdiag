// lancer.mjs — contrôle des calculs, sans dépendance : « npm run controle ». Un écart arrête tout, et donc la publication (.github/workflows).
// 1. Cas de référence : controles/cas.json, entrées et résultats attendus, avec leur source. 2. Invariants : ce qui doit rester vrai pour toute donnée, sur des cas tirés au hasard et aux limites.
import { readFileSync } from "node:fs";
import * as m from "../src/calcul/moteur.js";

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

const nb = v => Number.isFinite(v) ? v.toLocaleString("fr-FR", { maximumSignificantDigits: 5 }) : String(v);
console.log("| Page | Grandeur | Obtenu | Attendu | Écart |\n|---|---|---|---|---|"); for (const l of lignes) console.log(`| ${l.page} | ${l.quoi} | ${nb(l.x)} | ${nb(l.ref)} | ${(l.e * 100).toFixed(2).replace(".", ",")} %${l.bon ? "" : " NON"} |`);
console.log(`\n${lignes.length} valeurs de référence, ${n} invariants.`);
if (fautes.length) { console.error(`\n${fautes.length} faute(s) :\n${fautes.slice(0, 12).join("\n")}`); process.exit(1); }
console.log("Contrôle réussi.");
