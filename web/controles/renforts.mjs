// renforts.mjs — « Chercher un renfort qui convient » : pour des saisies tirées au hasard dont le verdict est « non », chaque solution proposée est posée dans la page, puis recalculée. Elle doit passer, et une solution au moins doit exister ou un blocage être nommé.
// Une page par processus, toutes en même temps ; « node controles/renforts.mjs longrine » pour une seule page.
import { spawn } from "node:child_process";
import { jouer, textesDe } from "./lignes.mjs";
import { toutDeSuite } from "../src/calcul/recherche.js";
const PAGES = ["longrine", "profile", "poutre", "poteau", "solive", "mur"], CAS = +process.env.CAS || 16, seule = process.argv[2];
if (!seule) {
  const S = await Promise.all(PAGES.map(p => new Promise(r => { let s = "", e = ""; const c = spawn(process.execPath, ["--no-warnings", import.meta.filename, p]); c.stdout.on("data", d => { s += d; }); c.stderr.on("data", d => { e += d; }); c.on("close", code => r({ p, code, s, e })); })));
  console.log("\n| Page | Verdicts « non » | Avec solution | Solutions posées et recalculées | Recherche la plus longue |\n|---|---|---|---|---|"); for (const { s } of S) process.stdout.write(s);
  const rates = S.filter(x => x.code); if (rates.length) { console.error(rates.map(x => x.e || `${x.p} : arrêt`).join("\n")); process.exit(1); } console.log("\nRenforts proposés : contrôle réussi."); process.exit(0);
}
let g = 20261227; const al = (a, b) => { g = (g * 16807) % 2147483647; return a + (b - a) * g / 2147483647; }, fautes = [], pire = V => Math.max(...V.map(v => v.taux)), ENTIERS = new Set(["n", "na", "nh", "nr", "np", "nc", "br", "nx", "ny", "jx", "jy", "nbout", "o", "oc", "or", "oj", "oh"]);
const { o } = await jouer(seule), T = textesDe(seule), bornes = Object.fromEntries(Object.values(o.champs).flat().map(c => [c[0], c])); let non = 0, avec = 0, posees = 0, long = 0;
for (let i = 0; non < CAS && i < 40 * CAS; i++) {
  const mode = o.modes?.[i % (o.modes.length || 1)], choix = {}, E = {};
  if (i > 2) { for (const [k, l] of Object.entries(o.choix || {})) if (!["montage", "talon"].includes(k) && al(0, 1) < .4) choix[k] = l[Math.floor(al(0, l.length - .001))];
    for (const [k, , v, min, max] of Object.values(o.champs).flat()) if (al(0, 1) < .35) { const x = Math.min(max, Math.max(min, ENTIERS.has(k) ? Math.round(v + al(-1, 2)) : v * al(.75, 1.5))); E[k] = Math.round(x * 100) / 100; } }
  const cas = JSON.stringify({ mode, choix, E }), j = await jouer(seule, E, choix, mode); if (!j.r.V || pire(j.r.V) <= 1) continue; non++;
  const t0 = performance.now(), R = j.o.renforts(j.E, j.S.mode), { bons, mieux } = toutDeSuite(R); long = Math.max(long, performance.now() - t0); if (bons.length) avec++;
  if (mieux && !(mieux.id in T.verifs || mieux.id in (T.verifs_usage || {}))) fautes.push(`${seule} : blocage sans nom, « ${mieux.id} », avec ${cas}`);
  for (const s of bons) {
    posees++; if (s.vers) { const n = await jouer(s.vers.page, s.vers.E, s.vers.C, s.vers.mode), V = n.r.V; if (!V || V.some(v => v.etat) || pire(V) > 1 || Math.abs(pire(V) - s.taux) > .005) fautes.push(`${seule}, « ${s.nom} », page ${s.vers.page} : annoncé ${s.taux.toFixed(3)}, recalculé ${V ? pire(V).toFixed(3) : "impossible"}, avec ${cas}`); continue; } for (const [k, v] of Object.entries(s.E)) if (!(v >= bornes[k][3] && v <= bornes[k][4])) fautes.push(`${seule}, « ${s.nom} » : ${k} = ${v} hors des limites, avec ${cas}`);
    for (const k of [...Object.keys(s.E), ...Object.keys(s.C)]) if (!R.cles.includes(k)) fautes.push(`${seule} : clé ${k} non déclarée`);
    for (const [k, v] of Object.entries(s.C)) if (!o.choix[k].includes(v)) fautes.push(`${seule}, « ${s.nom} » : choix ${k} = ${v} inconnu`);
    const n = await jouer(seule, { ...j.E, ...s.E }, { ...j.S.choix, ...choix, ...s.C }, mode), V = n.r.V; if (!V || V.some(v => v.etat) || pire(V) > 1 || Math.abs(pire(V) - s.taux) > .005) fautes.push(`${seule}, « ${s.nom} » : taux annoncé ${s.taux.toFixed(3)}, recalculé ${V ? pire(V).toFixed(3) : "impossible"}, avec ${cas}`);
  }
  if (process.env.VOIR) console.error(cas.slice(0, 160), "\n  avant", pire(j.r.V).toFixed(2), bons.map(s => `\n   ${s.serie} | ${s.nom} | ${s.detail} | ${s.taux.toFixed(2)}`).join(""), bons.length ? "" : `\n   rien : ${JSON.stringify(mieux)}`);
}
console.log(`| ${seule} | ${non} | ${avec} | ${posees} | ${Math.round(long)} ms |`); if (!posees) fautes.push(`${seule} : aucune solution essayée`);
if (fautes.length) { console.error(`${fautes.length} faute(s) :\n${fautes.slice(0, 6).join("\n")}`); process.exit(1); }
