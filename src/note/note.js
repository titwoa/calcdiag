// note.js — écrit la note de calcul en PDF, dans le navigateur, avec le compilateur Typst (WebAssembly). Rien n'est envoyé à un serveur.
// Chargé seulement au premier clic : le compilateur pèse environ 11 Mo une fois compressé.
import { createTypstCompiler, CompileFormatEnum } from "@myriaddreamin/typst.ts/compiler";
import { loadFonts } from "@myriaddreamin/typst.ts";
import wasm from "@myriaddreamin/typst-ts-web-compiler/pkg/typst_ts_web_compiler_bg.wasm?url";
import atkinson from "./polices/AtkinsonHyperlegible-Regular.ttf?url";
import atkinsonGras from "./polices/AtkinsonHyperlegible-Bold.ttf?url";
import jost from "./polices/Jost-SemiBold.ttf?url";
import grec from "./polices/NotoSans-grec.ttf?url";                  // lettres grecques et signes, absents d'Atkinson
import modele from "./note.typ?raw";
import { lire } from "../calcul/releve.js";

let pret;
const compilateur = () => pret ??= (async () => { const c = createTypstCompiler(); await c.init({ getModule: () => wasm, beforeBuild: [loadFonts([atkinson, atkinsonGras, jost, grec], { assets: false })] }); return c; })().catch(e => { pret = null; throw e; });

// ---- De la page vers Typst : tout texte passe par une chaîne Typst entre guillemets, rien n'est interprété comme du code
const ch = s => `"${String(s).replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\s*\n\s*/g, " ")}"`;
const contenu = n => !n ? "none" : `[${[...n.childNodes].map(x => x.nodeType === 3 ? `#${ch(x.data)};` : x.nodeType !== 1 ? "" : { SUB: `#sub${contenu(x)};`, SUP: `#super${contenu(x)};`, B: `#strong${contenu(x)};`, BR: "#linebreak();" }[x.tagName] ?? `#${contenu(x)};`).join("")}]`;
const liste = l => `(${l.map(x => x + ",").join("")})`, dico = o => `(${Object.entries(o).map(([k, v]) => `${k}: ${v}`).join(", ")})`;

function dessin(svg, styles) {                                      // un SVG autonome : couleurs résolues, police du PDF, sans la règle de lecture
  const c = svg.cloneNode(true), [, , l, h] = svg.getAttribute("viewBox").split(" "); c.querySelector(".lect")?.remove();
  c.setAttribute("xmlns", "http://www.w3.org/2000/svg"); c.setAttribute("width", l); c.setAttribute("height", h); c.setAttribute("font-family", "Atkinson Hyperlegible, Noto Sans");
  return new XMLSerializer().serializeToString(c).replace(/var\((--[\w-]+)\)/g, (_, v) => styles.getPropertyValue(v).trim());
}

const couleur = s => { const m = s.match(/[\d.]+/g).map(Number); return m[3] === 0 ? null : `rgb(${m[0]}, ${m[1]}, ${m[2]})`; };
function repere(i) {                                                // un repère de légende : aplat ou trait, avec sa couleur
  const c = getComputedStyle(i), fond = couleur(c.backgroundColor), coul = couleur(c.borderTopColor) || "luma(0)", ep = parseFloat(c.borderTopWidth) * .7;
  return fond ? `box(width: 14pt, height: 7pt, fill: ${fond}, stroke: 0.4pt + luma(150))` : `box(width: 16pt, height: 7pt, align(horizon, line(length: 100%, stroke: (paint: ${coul}, thickness: ${ep}pt, dash: ${c.borderTopStyle === "dashed" ? '"dashed"' : "none"}))))`;
}

export async function note(racine, t) {
  const q = s => racine.querySelector(s), id = s => q(`[data-id="${s}"]`), txt = n => n?.textContent.trim() ?? "", styles = getComputedStyle(document.documentElement), fichiers = [];
  const classe = n => ["ok", "juste", "non"].find(c => n.classList.contains(c)) || "ok", V = id("verdict"), vis = n => !n.closest("[hidden]");
  const verifs = [...V.querySelectorAll("h3, .ligne")].filter(n => !n.closest(".comparer")).map(n => n.tagName === "H3" ? liste([ch(txt(n))]) : (() => { const b = n.querySelector("b"), nom = [...n.childNodes].filter(x => x.nodeType === 3 || x.classList?.contains("terme")).map(x => x.textContent).join("").trim(); return liste([ch(nom), ch(txt(n.querySelector("small"))), ch(txt(b).split(" ").slice(0, -1).join(" ")), ch(classe(b))]); })());
  // Sous chaque valeur : le doute et l'origine, sans les boutons
  const etat = c => { const e = c.querySelector(".etat").cloneNode(true); e.querySelectorAll("button").forEach(b => b.remove()); return txt(e).replace(/^·\s*/, ""); };
  const donnees = [...id("saisie").querySelectorAll("fieldset")].filter(f => !f.dataset.vide && !f.hidden).map(f => {
    const l = [...f.querySelectorAll("select:not([data-origine])")].filter(vis).map(s => liste([ch(txt(s.closest("label")?.querySelector(".nom")) || s.getAttribute("aria-label") || ""), ch(txt(s.selectedOptions[0])), ch("")]));
    const mode = f.querySelector("[data-mode][aria-pressed=true]"); if (mode) l.push(liste([ch(t("note.cas")), ch(txt(mode)), ch("")]));
    for (const c of [...f.querySelectorAll(".case")].filter(vis)) { const i = c.querySelector(".champ input"); l.push(liste([ch(txt(c.querySelector(".nom"))), ch(`${i.value} ${txt(i.parentNode.querySelector("span"))}`.trim()), ch(etat(c))])); }
    return dico({ titre: ch(txt(f.querySelector("legend"))), lignes: liste(l) });
  });
  const texteLeg = x => { const n = x.querySelector(".lit"); return n ? `${txt(n)} : ${txt(x).slice(txt(n).length).trim()}` : txt(x); };      // numéro du lit détaché du nombre de barres
  const croquis = [...racine.querySelectorAll('[data-vue="croquis"] section')].map(s => {
    const images = [...s.querySelectorAll("svg")].map(g => { const nom = `/f${fichiers.length}.svg`; fichiers.push([nom, dessin(g, styles)]); return ch(nom); }), leg = s.querySelector(".legende");
    return images.length ? dico({ titre: ch(txt(s.querySelector("h3"))), images: liste(images), texte: leg && txt(leg) ? liste([...leg.children].filter(x => !x.classList.contains("aide")).map(x => `[${x.querySelector("i") ? `#${repere(x.querySelector("i"))}; ` : ""}#${ch(texteLeg(x))};]`)) : "none" }) : null;
  }).filter(Boolean);
  const calcul = []; for (const tr of id("calcul").querySelectorAll("tr")) {
    const h = tr.querySelector("h3"); if (h) { calcul.push([ch(txt(h)), []]); continue; }
    const [a, b, c] = tr.cells, num = b.querySelector(".num"), f = b.cloneNode(true); f.querySelector(".num")?.remove(); calcul.at(-1)[1].push(liste([contenu(a), contenu(f), num && txt(num) ? contenu(num) : "none", contenu(c)]));
  }
  const { ouvrage: O } = lire(), F = V.querySelector(".fourche"), cmp = V.querySelector(".comparer table");
  const doute = F ? dico({ titre: ch(t("note.doutes")), issue: ch(["passe", "refus", "doute"].find(c => F.classList.contains(c))), mot: ch(txt(F.querySelector("strong"))), texte: liste([...F.querySelectorAll("p")].map(x => ch(txt(x)))), effets: liste([...F.querySelectorAll("li")].map(x => liste([ch(x.firstChild.data.trim()), ch(txt(x.querySelector("small")))]))) }) : "none";
  const comparer = cmp ? dico({ titre: ch(t("comparer.titre")), lignes: liste([...cmp.rows].map(r => liste([...r.cells].map(c => ch(txt(c)))))) }) : "none";
  const adm = V.querySelector(".adm"), d = dico({ doute, comparer, nom: ch(O.nom), auteur: ch(O.auteur), jour: ch(O.date.split("-").reverse().join("/")),
    site: ch(t("note.site")), titre: ch(txt(q(".titre h1, .titre h2"))), date: ch(new Date().toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric" })), page: ch(t("note.page")), cadre: liste([ch(t("note.ouvrage")), ch(t("note.releve"))]),
    t_verdict: ch(t("verdict.titre")), t_donnees: ch(t("note.donnees")), t_croquis: ch(t("note.croquis")), t_calcul: ch(t("calcul_titre")),
    classe: ch(classe(V.querySelector(".grand"))), taux: ch(txt(V.querySelector(".grand"))), mot: ch(txt(V.querySelector(".puce"))), cause: ch(txt(V.querySelector(".puce + p"))), adm: liste(adm ? [ch(`${txt(adm.children[0])} : ${txt(adm.children[1])}`), ...[...adm.children].slice(2).map(x => ch(txt(x)))] : []),
    verifs: liste(verifs), avis: liste([...V.querySelectorAll(".alerte")].map(x => ch(txt(x)))), donnees: liste(donnees), croquis: liste(croquis), calcul_note: ch(txt(q('[data-vue="calcul"] > .aide'))), calcul: liste(calcul.map(([titre, l]) => dico({ titre, lignes: liste(l) }))), pied: ch(txt(document.querySelector("footer p"))) });
  const c = await compilateur(); c.resetShadow(); for (const [n, s] of fichiers) c.mapShadow(n, new TextEncoder().encode(s)); c.addSource("/note.typ", `#let d = ${d}\n${modele}`);
  const { result, diagnostics } = await c.compile({ mainFilePath: "/note.typ", format: CompileFormatEnum.pdf, diagnostics: "unix" });
  if (!result) throw new Error(`Typst : ${(diagnostics || []).join("\n")}`);
  return result;
}
