// chapitres_site.mjs — chapitres des guides tirés du site : texte de la page, exemple d'ouverture calculé par le moteur, dessins, règles suivies.
// Lit web/textes/<n>-<page>.md et les programmes du site ; écrit travail/guides_calcul/content/site/<page>.typ et images/site/<page>-*.svg. Ne pas modifier ces fichiers à la main.
//    node travail/outils/chapitres_site.mjs
import { mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";
const R = new URL("../../", import.meta.url), chemin = p => new URL(p, R), G = chemin("travail/guides_calcul/");
const { jouer, reglesDe, textesDe } = await import(chemin("web/controles/lignes.mjs")), { exemples } = await import(chemin("web/src/exemples.js")), { visibles } = await import(chemin("web/src/calcul/onglet.js")), { PAGES: DONNEES, VARIANTES } = await import("./donnees_formules.mjs");
const { Marked } = createRequire(chemin("web/package.json"))("marked"), marked = new Marked(), versions = JSON.parse(readFileSync(chemin("web/package.json"), "utf8")).dependencies;
const guides = JSON.parse(readFileSync(new URL("donnees/guides.json", G), "utf8")).guides, SITE = "https://regrain.fr/calcdiag/", N = "\u00a0";
const yaml = await import(chemin("web/node_modules/js-yaml/dist/js-yaml.mjs")), ORIGINES = yaml.load(readFileSync(new URL("donnees/origines.yml", G), "utf8")), origines = new Set();
const PAGES = Object.values(guides).flatMap(g => g.parties.map(p => p[0]).filter(p => p.startsWith("s-")).map(p => p.slice(2)));
const fichiers = readdirSync(chemin("web/textes/")).filter(f => /^[1-9]/.test(f)), brut = id => readFileSync(chemin(`web/textes/${fichiers.find(f => f.endsWith(`-${id}.md`))}`), "utf8").replaceAll("\r\n", "\n");

// ---- HTML -> Typst : le texte devient des chaînes, rien n'est à échapper
const ENT = { "&nbsp;": N, "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": '"', "&#39;": "’" };
const dec = s => s.replace(/&(?:nbsp|amp|lt|gt|quot|#39);/g, m => ENT[m]).replace(/ ([:;!?%»])/g, `${N}$1`).replaceAll("« ", `«${N}`).replace(/(\p{L})'/gu, "$1’").replace(/(\d) (cm²|cm|mm|m²|m|kN\/m²|kN\/m|kN·m|kN|kPa|MPa)(?![\p{L}\d])/gu, `$1${N}$2`);
const chaine = s => `#${JSON.stringify(dec(s))};`;
function arbre(html) {
  const racine = { t: "", f: [] }, pile = [racine];
  for (const m of html.matchAll(/<(\/?)([a-z][a-z0-9]*)([^>]*?)(\/?)>|([^<]+)|</gi)) {
    const haut = pile.at(-1); if (m[5] !== undefined) { haut.f.push(m[5]); continue; } if (!m[2]) { haut.f.push("<"); continue; }
    const t = m[2].toLowerCase(); if (m[1]) { while (pile.length > 1 && pile.pop().t !== t); continue; }
    const n = { t, a: m[3], f: [] }; haut.f.push(n); if (!m[4] && !["br", "hr", "img"].includes(t)) pile.push(n);
  }
  return racine;
}
const dans = n => n.f.map(rendre).join(""), crochets = n => `[${dans(n)}]`, enfants = (n, ...t) => n.f.flatMap(x => typeof x === "string" ? [] : t.includes(x.t) ? [x] : enfants(x, ...t));
function rendre(n) {
  if (typeof n === "string") return n.trim() ? chaine(n.replace(/\s+/g, " ")) : n.includes("\n") ? "" : n ? " " : "";
  const c = (n.a || "").match(/class="([^"]+)"/)?.[1];
  switch (n.t) {
    case "sub": case "sup": return n.t === "sub" ? `#sub${crochets(n)};` : `#super${crochets(n)};`;
    case "b": case "strong": return `#strong${crochets(n)};`; case "em": case "i": return `#emph${crochets(n)};`; case "code": return `#raw(${JSON.stringify(dec(n.f.join("")))});`; case "br": return "#linebreak();";
    case "a": return `#link(${JSON.stringify(n.a.match(/href="([^"]+)"/)?.[1] || SITE)})${crochets(n)};`;
    case "h2": return `\n\n== ${dans(n)}\n\n`; case "h3": return `\n\n=== ${dans(n)}\n\n`;
    case "p": return c === "exemple" ? `\n\n#astuce-exemple${crochets(n)}\n\n` : `\n\n${dans(n)}\n\n`;
    case "ul": case "ol": return `\n\n#${n.t === "ul" ? "list" : "enum"}(${enfants(n, "li").map(crochets).join(", ")})\n\n`;
    case "table": { const l = enfants(n, "tr").map(r => enfants(r, "td", "th")), k = l[0].length; return `\n\n#tableau(colonnes: (${k === 2 ? "1fr, 1.7fr" : Array(k).fill("1fr").join(", ")}), entete: (${l[0].map(crochets).join(", ")},), ${l.slice(1).flat().map(crochets).join(", ")})\n\n`; }
    case "formule": return `\n\n#formule-site${crochets(n.f[0])}${crochets(n.f[1])}\n\n`;
    case "calculs": return `\n\n#calculs-site((${n.f.map(l => `(${l.f.map(crochets).join(", ")})`).join(",\n  ")},))\n\n`;
    default: return dans(n);
  }
}
const typ = html => rendre(arbre(html)), ligne = html => typ(html).replace(/\n+/g, " ").trim();

// ---- Tableau « formule, données, application numérique » : chaque suite de [formule], avec les nombres de la note de calcul du site. L'[exemple] qui la suit répéterait ces nombres : il est retiré.
const LIGNE = /<tr data-cle="([^"]+)"(?: data-regle="([^"]*)")?><td>([\s\S]*?)<\/td><td>([\s\S]*?)<div class="num">([\s\S]*?)<\/div><\/td><td>([\s\S]*?)<\/td><\/tr>/g;
async function tableaux(id, s) {
  if (!DONNEES[id]) return s;
  const J = await jouer(id), m = textesDe(id), t = cle => String(cle.split(".").reduce((o, k) => o?.[k], m)), cle = x => x.replaceAll("’", "'").replaceAll(N, " "), notes = new Map(), premier = J.o.modes?.length ? J.o.modes[0] : undefined, lus = new Set();
  for (const mode of J.o.modes?.length ? J.o.modes : [undefined]) { const n = {}; for (const l of (await jouer(id, {}, {}, mode)).html.matchAll(LIGNE)) (n[cle(l[3])] ??= []).push({ formule: l[4], valeurs: l[5], resultat: l[6] }); notes.set(mode, n); }
  const chercher = (nom, mode = premier, rang = 0) => notes.get(mode)?.[nom]?.[rang], ligneDe = (...a) => { const l = chercher(...a); if (!l) throw new Error(`${id} : ligne de calcul inconnue, « ${a[0]} »`); return l; };
  const res = (...a) => { const r = ligneDe(...a).resultat; if (!r) throw new Error(`${id} : « ${a[0]} » n'a pas de résultat`); return r; }, val = (...a) => ligneDe(...a).valeurs, x = k => `{exemple:${k}}`;
  const champs = Object.fromEntries(Object.values(J.o.champs).flat().map(c => [c[0], c[1]])), v = (k, symbole) => { if (!(k in champs)) throw new Error(`${id} : champ inconnu, ${k}`); const u = champs[k], a = `${String(J.E[k]).replace(/\B(?=(\d{3})+(?!\d))(?<!\.\d*)/g, N).replace(".", ",")}${u && u !== "nb" ? N + u : ""}`; return symbole ? `${symbole} = ${a}` : a; };
  const vu = (nom, nombre, texte) => { if (!val(nom).includes(nombre)) throw new Error(`${id} : « ${nom} » n'emploie plus ${nombre}, revoir donnees_formules.mjs`); return texte; };
  const { garder = [], taire = [], ...D } = DONNEES[id]({ ...J, t, v, res, val, x, vu }), rangs = {};
  const cellules = (...c) => `<l>${c.map(x => `<i>${x}</i>`).join("")}</l>`, egal = r => `<b>${/^[\d{]/.test(r) ? "= " : ""}${r}</b>`;
  const cellule = (nom, f, d) => { const l = d.de ? ligneDe(...d.de) : chercher(nom) || {}, calcul = d.calcul ?? l.valeurs, resultat = d.resultat ?? l.resultat; if (!calcul || !resultat) throw new Error(`${id} : « ${nom} » n'a pas d'application numérique`); return cellules(nom, f, d.donnees.join("<br>"), calcul, egal(resultat)); };
  const etape = e => { const n = +e.match(/^### (\d+)\. /)?.[1]; if (taire.includes(n)) e = e.replace(/^\[exemple\] .*\n+/gm, ""); const garde = garder.includes(n);
    return e.replace(/(?:^\[formule\] .*\n+)+(?:^\[exemple\] .*\n?)?/gm, bloc => `<calculs>${[...bloc.matchAll(/^\[formule\] (.*?) \| (.*)$/gm)].map(([, nom, f]) => {
      let d = D[nom]; if (!d) throw new Error(`${id} : « ${nom} » n'a pas de données dans donnees_formules.mjs`); lus.add(nom); if (Array.isArray(d)) d = d[rangs[nom] = (rangs[nom] ?? -1) + 1];
      return cellule(nom, marked.parseInline(f), d) + (d.encore || []).map(y => cellule(nom, "", y)).join("") + Object.entries(d.puis || {}).map(([p, donnees]) => cellule(p, ligneDe(p).formule, Array.isArray(donnees) ? { donnees } : donnees)).join("");
    }).join("")}</calculs>\n\n${garde ? (bloc.match(/^\[exemple\] .*$/m)?.[0] ?? "") + "\n\n" : ""}`); };
  const sortie = s.split(/(?=^## )/m).map(p => p.startsWith("## Le calcul, pas à pas") ? p.split(/(?=^### )/m).map(etape).join("") : p).join("");
  for (const nom of Object.keys(D)) if (!lus.has(nom)) throw new Error(`${id} : « ${nom} », dans donnees_formules.mjs, n'est pas une [formule] du calcul pas à pas`);
  if (!VARIANTES[id]) return sortie;
  const V = VARIANTES[id]({ ...J, t }), etapes = sortie.split(/(?=^#{2,3} )/m).map(e => { const n = e.match(/^### (\d+)\. /)?.[1]; if (!V[n]) return e; const x = `${e.trimEnd()}\n\n[exemple] ${V[n]}\n\n`; delete V[n]; return x; }).join("");
  if (Object.keys(V).length) throw new Error(`${id} : étapes absentes du texte, ${Object.keys(V).join(", ")}`);
  return etapes;
}

// ---- Texte de la page
async function texte(id) {
  const t = (await tableaux(id, brut(id).split(/\n---\n/).slice(1).join("\n---\n"))).replace(/\{version:([^}]+)\}/g, (_, p) => versions[p]).replace(/\{exemple:([\w-]+)\}/g, (_, k) => { if (exemples[k] === undefined) throw new Error(`${id} : exemple inconnu, ${k}`); return exemples[k]; })
    .replace(/\{renvoi:([\w-]+)\}/g, (_, k) => `⟦${k}⟧`).replace(/\{onglet:(\w+)\}/g, (_, p) => textesDe(p).onglet).replace(/\(lien:(\w+)\)/g, `(${SITE}$1/)`)
    .replace(/^\[formule\] (.*?) \| (.*)$/gm, (_, n, f) => `<formule><i>${n}</i><i>${marked.parseInline(f)}</i></formule>\n`).replace(/^\[exemple\] (.*)$/gm, (_, s) => `<p class="exemple">${marked.parseInline(s)}</p>\n`).replace(/^\[voir\] .*$/gm, "");
  return typ(marked.parse(t)).replace(/⟦([\w-]+)⟧/g, (_, k) => `"; partie #numero-de(<${k}>)#"`).replaceAll('#"";', "").replace(/\n{3,}/g, "\n\n");
}

// ---- Exemple d'ouverture, dans chaque mode
const COUL = { accent: "#1f4e79", acier: "#1f4e79", charge: "#2b6cb0", bande: "#dbe6f0", discret: "#4a5662", rouge: "#a32020", ambre: "#7a4100", vert: "#1c6b45", texte: "#16202a", trait: "#d5dae0", "trait-fort": "#8a95a0", blanc: "#ffffff" };
const dessin = s => s.replace(/ data-[\w-]+(?:="[^"]*")?(?=[ \/>])/g, "").replace(/var\(--([\w-]+)\)/g, (_, k) => { if (!COUL[k]) throw new Error(`couleur inconnue : ${k}`); return COUL[k]; }).replace(/&nbsp;/g, N).replace(/<svg /, `<svg ${/xmlns=/.test(s.slice(0, 300)) ? "" : 'xmlns="http://www.w3.org/2000/svg" '}font-family="IBM Plex Sans, DejaVu Sans" `);
const fr = v => String(+v.toPrecision(v >= 1000 ? 5 : 3)).replace(".", ","), MAX = 4;
function origine(id, cle, valeur) {
  const o = ORIGINES[id]?.[cle]; if (!o) throw new Error(`${id} : la donnée « ${cle} » (${valeur}) n'a pas d'origine dans donnees/origines.yml`);
  if (String(o[0]) !== String(valeur)) throw new Error(`${id} : la donnée « ${cle} » vaut ${valeur}, son origine est écrite pour ${o[0]} ; revoir donnees/origines.yml`);
  origines.add(`${id}.${cle}`); return o[1];
}
async function exemple(id) {
  const m = textesDe(id), regles = reglesDe(id), t0 = await jouer(id), modes = t0.o.modes?.length ? t0.o.modes : [undefined]; let s = `\n\n== L'exemple, calculé ligne à ligne\n\nCe sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.\n\nChaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.\n`;
  const vus = new Set();
  for (const mode of modes) {
    const { r, o, S, html, vues } = await jouer(id, {}, {}, mode); if (r.bloque) throw new Error(`${id}, ${mode} : exemple refusé`);
    if (mode && modes.length > 1) s += `\n\n=== ${chaine(m.modes[mode])}\n`;
    const vu = visibles(o, S), D = Object.values(o.champs).flat().filter(c => vu(c[0])).map(c => [m.champs[c[0]], origine(id, c[0], S.E[c[0]]), `${String(S.E[c[0]]).replace(".", ",")}${c[1] && c[1] !== "nb" ? N + c[1] : ""}`]); for (const [k, l] of Object.entries(o.choix || {})) if (vu(k) && l.length > 1 && m.listes?.[k]?.titre && m.listes[k]["v_" + S.choix[k]]) D.push([m.listes[k].titre, origine(id, k, S.choix[k]), m.listes[k]["v_" + S.choix[k]]]);
    const neuves = D.filter(d => d[0] && !vus.has(d.join())), suite = mode !== modes[0]; for (const d of neuves) vus.add(d.join());
    if (suite) s += neuves.length ? "\n\nCe qui change dans les données :\n" : "\n\nAvec les mêmes données.\n";
    if (neuves.length) s += `\n\n#donnees-site((${neuves.map(d => `([${chaine(d[0])}], [${chaine(d[2])}], [${ligne(d[1])}])`).join(", ")},))\n`;
    let n = 0; const V = vues(), noms = Object.keys(m.vues || {}).flatMap(k => k === "efforts" ? ["gP", "gN"] : [k]);
    for (const k of noms) for (const [i, g] of [...(V[k] || "").matchAll(/<svg[\s\S]*?<\/svg>/g)].entries()) if (n < MAX && g[0].length < 150000 && !vus.has(g[0])) {
      vus.add(g[0]);
      const f = `${id}${mode ? "-" + mode : ""}-${k}${i || ""}.svg`; writeFileSync(new URL(`images/site/${f}`, G), dessin(g[0])); n++; const v = m.vues[k] || m.vues.efforts; s += `\n\n#dessin-site("${f}", [${i ? chaine(v.titre + ", suite") : chaine(v.titre)}])\n`;
    }
    const L = [...html.matchAll(/<tr><td colspan="3"><h3>([\s\S]*?)<\/h3><\/td><\/tr>|<tr data-cle="([^"]+)"(?: data-regle="([^"]*)")?><td>([\s\S]*?)<\/td><td>([\s\S]*?)<div class="num">([\s\S]*?)<\/div><\/td><td>([\s\S]*?)<\/td><\/tr>/g)];
    s += `\n\n#calcul-site((${L.map(l => l[1] !== undefined ? `(titre: [${ligne(l[1])}])` : `(nom: [${ligne(l[4])}], formule: [${ligne(l[5])}], valeurs: [${ligne(l[6])}], resultat: [${ligne(l[7])}])`).join(",\n  ")},))\n`;
    const nom = v => (m.verifs?.[v.id] || m.verifs?.[v.cause] || m.verifs_usage?.[v.id])?.split("|"), T = r.V.filter(v => nom(v) && Number.isFinite(v.taux));
    if (T.length) s += `\n\n#verifs-site((${T.map(v => { const [a, b = ""] = nom(v); return `([${chaine(a.replace(/\{\w+\}/g, "").trim())}], [${chaine(b.trim())}], [${v.a !== undefined && v.b !== undefined ? chaine(`${fr(v.a)} pour ${fr(v.b)} ${v.u || ""}`.trim()) : ""}], ${v.taux.toFixed(4)})`; }).join(", ")},))\n`;
  }
  return s;
}
const regles = yaml.load(readFileSync(chemin("web/textes/0-regles.md"), "utf8").replaceAll("\r\n", "\n").match(/^---\n([\s\S]*?)\n---/)[1]);
function textesSuivis(id) {
  const L = regles.regles.filter(r => r.lignes?.[id]); if (!L.length) return "";
  return `\n\n== Les textes suivis\n\n#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), ${L.map(r => `[${chaine(r.nom)}], [${chaine(r.texte)}${r.note ? ` #linebreak();#text(size: 0.9em, fill: luma(90))[${chaine(r.note)}]` : ""}${r.ecart ? ` #linebreak();#text(size: 0.9em)[*Écart :* ${chaine(r.ecart)}]` : ""}], [${chaine(regles.etats[r.etat])}]`).join(", ")})\n`;
}

for (const d of ["content/site/", "images/site/"]) { rmSync(new URL(d, G), { recursive: true, force: true }); mkdirSync(new URL(d, G), { recursive: true }); }
for (const id of PAGES) {
  const m = textesDe(id), corps = await texte(id), i = corps.search(/\n== /), coupe = corps.search(/\n== [^\n]*(ne vérifie pas|ne vérifient pas)/);
  const debut = i < 0 ? corps : corps.slice(0, i), milieu = coupe < 0 ? corps.slice(i) : corps.slice(i, coupe), fin = coupe < 0 ? "" : corps.slice(coupe);
  writeFileSync(new URL(`content/site/${id}.typ`, G), `// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.\n#import "../communs.typ": *\n\n#nouveau-chapitre()\n\n= ${chaine(m.titre)} <s-${id}>\n\n#vous-etes-ici(<s-${id}>)\n\n#ouverture-site("${id}", [${chaine(m.chapeau)}], [${chaine(m.titre)}], [${chaine(m.normes || "")}])\n${debut}${milieu}${await exemple(id)}${fin}${textesSuivis(id)}`);
}
const inutiles = Object.entries(ORIGINES).flatMap(([p, l]) => Object.keys(l).map(k => `${p}.${k}`)).filter(k => !origines.has(k)); if (inutiles.length) throw new Error(`origines.yml, lignes qui ne servent plus : ${inutiles.join(", ")}`);
console.log(`chapitres tirés du site : ${PAGES.length} (${PAGES.join(", ")}), ${origines.size} données avec leur origine, ${readdirSync(new URL("images/site/", G)).length} dessins`);
process.exit(0);
