// affichage.mjs — joue chaque page avec des saisies tirées au hasard, puis refait les applications numériques affichées (lignes.mjs). Une page qui s'arrête, ou une ligne fausse, arrête le contrôle.
// Une page par processus, toutes en même temps : « npm run controle », ou « node controles/affichage.mjs poutre » pour une seule page.
import { spawn } from "node:child_process";
import { PAGES, jouer, lignesDe, refaire } from "./lignes.mjs";
import { interne } from "../src/calcul/moteur-interne.js";
import { visibles } from "../src/calcul/onglet.js";
const CAS = +process.env.CAS || 36, seule = process.argv[2];
if (!seule) {
  const sorties = await Promise.all(PAGES.map(p => new Promise(r => { let s = "", e = ""; const c = spawn(process.execPath, ["--no-warnings", import.meta.filename, p]); c.stdout.on("data", d => { s += d; }); c.stderr.on("data", d => { e += d; }); c.on("close", code => r({ p, code, s, e })); })));
  console.log("\n| Page | Contrôles internes | Lignes affichées | Refaites | Jamais refaites (pas de calcul complet écrit) |\n|---|---|---|---|---|"); for (const { s } of sorties) process.stdout.write(s);
  const rates = sorties.filter(x => x.code); if (rates.length) { console.error(rates.map(x => x.e || `${x.p} : arrêt`).join("\n")); process.exit(1); } console.log("\nLignes affichées : contrôle réussi."); process.exit(0);
}
let g = 20261227; const al = (a, b) => { g = (g * 16807) % 2147483647; return a + (b - a) * g / 2147483647; }, fautes = [], cles = new Set(), faites = new Set(), ENTIERS = new Set(["n", "na", "nh", "nr", "br", "n1", "n2", "nc"]);
const { o } = await jouer(seule), champs = Object.values(o.champs).flat(), modes = o.modes?.length || 1; let total = 0, refait = 0, internes = 0;
for (let i = 0; i < CAS; i++) {
  const mode = o.modes?.[i % modes], choix = {}, E = {};
  if (i >= modes) { for (const [k, l] of Object.entries(o.choix || {})) choix[k] = l[Math.floor(al(0, l.length - .001))];
    for (const [k, , v, min, max] of champs) if (al(0, 1) < .5) { const x = Math.min(max, Math.max(min, ENTIERS.has(k) ? Math.round(v + al(-2, 3)) : v * al(.7, 1.4))); E[k] = Math.round(x * 100) / 100; } }
  let html, j; try { j = await jouer(seule, E, choix, mode); html = j.html; } catch (e) { fautes.push(`${seule} : la page s'arrête, ${e.message}, avec ${JSON.stringify({ mode, choix, E })}`); continue; }
  if (j.r.V) {                                                          // contrôles internes, comme dans la page (commun.js)
    const v = visibles(j.o, j.S), poids = [...(j.o.champs.charge || []), ...champs.filter(c => c[0] === "M")].filter(([k, u]) => /^kN/.test(u) && v(k)).map(c => c[0]);
    for (const c of interne(j.r.V, j.E, e => j.o.evaluer?.(e, j.S.mode), j.o.evaluer ? poids : [], j.r.interne)) { internes++; if (!c.ok) fautes.push(`${seule}, contrôle interne « ${c.id} » : ${c.a} et ${c.b}, avec ${JSON.stringify({ mode, choix, E })}`); }
  }
  for (const l of lignesDe(html)) { total++; cles.add(l.cle); if (!l.regle) fautes.push(`${seule}, ligne « ${l.cle} » : aucune règle dans textes/0-regles.md`); const r = refaire(l); if (!r) continue; refait++; faites.add(l.cle); for (const x of r) if (!x.ok) fautes.push(`${seule}, ${x.texte} : refait ${x.a}, affiché ${x.b}`); }
}
console.log(`| ${seule} | ${internes} | ${total} | ${refait} | ${[...cles].filter(k => !faites.has(k)).join(", ")} |`);
if (!total) fautes.push(`${seule} : aucune ligne lue`);
if (fautes.length) { console.error(`${fautes.length} faute(s) :\n${fautes.slice(0, 8).join("\n")}`); process.exit(1); }
