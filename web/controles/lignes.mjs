// lignes.mjs — joue une page sans navigateur, relit son calcul déroulé et refait chaque application numérique affichée.
// Une ligne est refaite si son application est un calcul complet (nombres, unités, opérations) ; sinon elle est seulement comptée. Écart admis : celui qu'expliquent les arrondis affichés.
import { readFileSync, readdirSync } from "node:fs";
import { registerHooks } from "node:module";
import { load } from "js-yaml";
import { sansPage, etatDe } from "../src/calcul/onglet.js";
import { vide } from "../src/calcul/releve.js";

registerHooks({ load: (url, ctx, suite) => {                             // comme Vite : un .json s'importe sans attribut, clé par clé
  if (!url.endsWith(".json")) return suite(url, ctx);
  const d = JSON.parse(readFileSync(new URL(url), "utf8")), cles = Array.isArray(d) ? [] : Object.keys(d).filter(k => /^[A-Za-z_]\w*$/.test(k)); return { format: "module", shortCircuit: true, source: `const d = ${JSON.stringify(d)}; export default d; ${cles.map(k => `const _${k} = d.${k}; export { _${k} as ${k} };`).join(" ")}` };
} });
const dossier = new URL("../textes/", import.meta.url), entete = f => load(readFileSync(new URL(f, dossier), "utf8").replaceAll("\r\n", "\n").match(/^---\n([\s\S]*?)\n---/)[1]);
const site = entete("0-site.md").commun, fichiers = readdirSync(dossier).filter(f => /^[1-9]\d*-/.test(f));
export const PAGES = fichiers.map(f => f.replace(/^\d+-|\.md$/g, "")).filter(p => p !== "ouvrage");
const regles = entete("0-regles.md").regles;
export const reglesDe = id => Object.fromEntries(["commun", id].flatMap(p => regles.flatMap(r => (r.lignes[p] || "").split(" ").filter(Boolean).map(k => [k, r.id]))));
export const textesDe = id => { const m = entete(fichiers.find(f => f.endsWith(`-${id}.md`))), j = k => ({ ...site[k], ...m[k] }); return { ...site, ...m, listes: j("listes"), chercher: j("chercher"), champs: j("champs"), groupes: j("groupes"), aides: j("aides") }; };

// Faux éléments de page : tout y est permis, seul innerHTML est gardé
const faux = () => { const o = { innerHTML: "", dataset: {}, style: {} }; return new Proxy(function () {}, { get: (_, k) => k in o ? o[k] : k === Symbol.toPrimitive ? () => "" : k === Symbol.iterator ? [][Symbol.iterator] : k === "length" ? 0 : faux(), set: (_, k, v) => (o[k] = v, true), apply: () => faux() }); };
globalThis.document ??= faux(); const modules = {};
export async function jouer(id, champs = {}, choix = {}, mode) {
  const textes = textesDe(id), boites = {}, $ = k => boites[k] ??= faux(), t = (cle, v = {}) => { const x = cle.split(".").reduce((o, k) => o?.[k], textes); if (x == null) throw new Error(`Texte absent : ${cle}`); return String(x).replace(/\{(\w+)\}/g, (m, k) => k in v ? v[k] : m); }; t.regles = reglesDe(id);
  if (id === "descente") for (const p of PAGES) modules[p] ??= (await import(`../src/calcul/${p}.js`)).default;
  const faire = (await import(`../src/calcul/${id}.js`)).default, C = {}, o = faire({ $, t, C, textes, autres: modules, recalculer() {} }), S = etatDe(vide(), id, o); Object.assign(C, S.choix, choix); if (mode) { S.mode = mode; o.surMode?.(S.E, mode); }
  const E = { ...S.E, ...champs }, r = o.calculer(E, S.mode); return { r, o, S, E, html: r.bloque ? "" : $("calcul").innerHTML, vues: () => Object.fromEntries(Object.keys(boites).map(k => [k, $(k).innerHTML])) };
}
export const lignesDe = html => [...html.matchAll(/<tr data-cle="([^"]+)"(?: data-regle="([^"]*)")?><td>([\s\S]*?)<\/td><td>([\s\S]*?)<div class="num">([\s\S]*?)<\/div><\/td><td>([\s\S]*?)<\/td><\/tr>/g)].map(([, cle, regle, nom, f, num, res]) => ({ cle, regle, nom, f, num, res }));

// ---- Calcul d'une expression affichée, unités comprises (ramenées aux kN et aux m)
const U = { "kN·m²": 1, "kN·m/m": 1, "kN·m": 1, "kN/m²": 1, "kN/m³": 1, "kN/m": 1, kN: 1, kPa: 1, MPa: 1e3, GPa: 1e6, "cm²/m": 1e-4, "cm⁴": 1e-8, "cm³": 1e-6, "cm²": 1e-4, "m²": 1, mm: 1e-3, cm: 1e-2, m: 1, "‰": 1e-3 };
const nettoyer = s => s.replace(/<sup>2\/3<\/sup>/g, "^(2/3)").replace(/<sup>(\d[\d,]*)<\/sup>/g, "^$1").replace(/<[^>]+>/g, "").replace(/[\u00a0\u202f]/g, " ").trim();
function lecteur(texte, k) {                                           // k : décalage de chaque nombre, en demi-unité du dernier chiffre affiché
  let s = texte.replace(/(\d) (?=\d{3}(?!\d))/g, "$1"), rang = 0; const unites = Object.keys(U).join("|"), vus = [];
  const jeton = () => { s = s.trimStart(); const m = s.match(/^(\d+(?:,\d+)?|[×/+−()^]|min\(|max\(|;|√|π|²|³|⁴)/); if (!m) return null; return m[1]; }, avancer = j => { s = s.slice(j.length); };
  const nombre = j => { const d = (j.split(",")[1] || "").length, v = +j.replace(",", "."), i = rang++; vus.push(d); return v + (k?.[i] || 0) * .5 * 10 ** -d; };
  const puissance = v => { for (;;) { if (s[0] === "²") { v **= 2; s = s.slice(1); } else if (s[0] === "³") { v **= 3; s = s.slice(1); } else if (s[0] === "^") { s = s.slice(1); v **= facteur(); } else return v; } };
  function facteur() {
    const j = jeton(); if (j === null) throw 0; avancer(j); let v;
    if (j === "(") { v = somme(); if (jeton() !== ")") throw 0; avancer(")"); } else if (j === "min(" || j === "max(") { const l = [somme()]; while (jeton() === ";") { avancer(";"); l.push(somme()); } if (jeton() !== ")") throw 0; avancer(")"); v = Math[j.slice(0, 3)](...l); }
    else if (j === "√") return Math.sqrt(facteur()); else if (j === "π") v = Math.PI; else if (j === "−") return -facteur(); else if (/^\d/.test(j)) v = nombre(j); else throw 0;
    v = puissance(v); const u = s.match(new RegExp(`^ ?(${unites})(?![\\p{L}\\d²³⁴·])`, "u")); if (u) { s = s.slice(u[0].length); v *= U[u[1]]; } return puissance(v);
  }
  function produit() { let v = facteur(); for (;;) { const j = jeton(); if (j === "×") { avancer(j); v *= facteur(); } else if (j === "/") { avancer(j); v /= facteur(); } else return v; } }
  function somme() { let v = produit(); for (;;) { const j = jeton(); if (j === "+") { avancer(j); v += produit(); } else if (j === "−") { avancer(j); v -= produit(); } else return v; } }
  const v = somme(); if (s.trim()) throw 0; return { v, n: rang };
}
export function valeur(texte) {                                        // { v, e } : valeur, et écart que les arrondis affichés peuvent expliquer ; null si ce n'est pas un calcul
  try { const { v, n } = lecteur(texte); let e = 0; for (let i = 0; i < n; i++) e += Math.max(...[-1, 1].map(x => Math.abs(lecteur(texte, { [i]: x }).v - v))); return Number.isFinite(v) ? { v, e, n } : null; } catch (x) { if (x === 0) return null; throw x; }
}
const DIX = [1, 1e-4, 1e4, 1e-3, 1e3, 1e-2, 1e2, 1e-6, 1e6, 1e8, 1e-8];        // unités sous-entendues dans une application écrite sans unité
const calcule = s => /[×/+−]/.test(s.replace(/kN·m\/m|kN\/m[²³]?|cm²\/m/g, ""));
// Refait une ligne : « calcul » = « résultat », ou « calcul = valeur intermédiaire ». Rend null si rien n'est calculable, sinon la liste des égalités vérifiées
export function refaire(l) {
  const res = nettoyer(l.res), num = nettoyer(l.num).replace(/^(\d+) Ø ([\d,]+)/, "$1 × π × ($2 mm)² / 4").replace(/^Ø ([\d,]+) tous les ([\d,]+) cm$/, "π × ($1 mm)² / 4 / $2 cm").replace(/^([\d, ]+) mm pour ([\d, ]+) mm$/, "$1 / $2"), egalites = [];
  const couper = s => { const l = [""]; let p = 0; for (const c of s) { if (c === "(") p++; if (c === ")") p--; if (c === ";" && !p) l.push(""); else l[l.length - 1] += c; } return l.map(x => x.trim()); };
  const comparer = (a, b, texte) => { a = a.replace(/^([\d ,]+) \/ ([\d ,]+) (mm|kN|kN·m|kN·m\/m|kN\/m|MPa)$/, (x, p, q, u) => /\p{L}/u.test(b) ? x : `${p} / ${q}`); const A = valeur(a), B = valeur(b); if (!A || !B || B.n !== 1) return; const nu = !/\p{L}{1,3}/u.test(a.replace(/min|max|π/g, "")); egalites.push({ texte, ok: (nu ? DIX : [1]).some(k => Math.abs(A.v * k - B.v) <= (A.e * k + B.e) * 1.02 + 1e-9), a: A.v, b: B.v }); };
  const morceaux = couper(num), dernier = morceaux.at(-1);
  for (const m of morceaux) { const x = m.replace(/, (pour|moins) .*$/, "").split(" = "); if (x.length === 2 && /[×/+−]/.test(x[0])) comparer(x[0], x[1], `${l.cle} : ${m}`); }
  const seul = morceaux.length === 1 ? num.replace(/, (pour|moins) .*$/, "").split(" = ") : [], doubles = res.split(/ ; | et /);
  if (seul.length && calcule(seul[0])) comparer(seul[0], seul.length === 2 ? seul[1] : res, `${l.cle} : ${num} → ${res}`);
  else if (morceaux.length > 1 && doubles.length === morceaux.length) { const u = res.match(/[^\d,.; ]+$/)?.[0] || ""; morceaux.forEach((m, i) => calcule(m) && comparer(m, /\p{L}/u.test(doubles[i]) ? doubles[i] : `${doubles[i]} ${u}`, `${l.cle} : ${m} → ${doubles[i]}`)); }
  else if (calcule(dernier) && !/ = /.test(dernier)) comparer(dernier.replace(/^.* : /, ""), res, `${l.cle} : ${dernier} → ${res}`);
  return egalites.length ? egalites : null;
}
