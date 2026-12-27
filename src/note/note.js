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
import { autrait, matiere, planche } from "./plan.js";
import { planSolive } from "./plan-solive.js";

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

// Vues qui sont des dessins : reprises au trait sur la feuille A3 ; les autres, efforts et graphiques, restent dans le texte
const DESSINS = new Set(["plan", "long", "coupe", "elev", "joints", "bande", "joint", "percage"]), COUPES = /^(long|coupe|bande|joints)$/, LARG = 382, HAUT = 211;
const hexa = s => { const m = (s.match(/[\d.]+/g) || []).map(Number); return !m.length || m[3] === 0 ? null : "#" + m.slice(0, 3).map(x => Math.round(x).toString(16).padStart(2, "0")).join(""); };
function legende(leg, texte, coupe) {                               // légende d'un croquis au trait : point noir, hachure ou trait, puis le texte ; ce qui ne tenait qu'à une couleur disparaît
  return (leg ? [...leg.children].filter(e => !e.classList.contains("aide")) : []).map(e => {
    const i = e.querySelector("i"), mot = texte(e).replace(/&/g, "&amp;").replace(/</g, "&lt;"); if (!mot || /:\s*$/.test(mot)) return null; if (!i) return { forme: "", mot };
    const c = getComputedStyle(i), h = hexa(c.backgroundColor), m = matiere(h);
    if (h && /, 0?\.[0-5]\d*\)$/.test(c.backgroundColor)) return { forme: '<rect x="0" y="-2.1" width="6" height="2.4" fill="none" stroke="#000" stroke-width=".2" stroke-dasharray="1 .6"/>', mot };   // zone translucide : contour en tirets, comme sur le dessin
    if (h) return !coupe || !m ? null : { forme: /Ø/.test(mot) || c.borderTopLeftRadius === "50%" ? '<circle cx="3" cy="-.9" r=".9"/>' : `<rect x="0" y="-2.1" width="6" height="2.4" fill="url(#${m}-m)" stroke="#000" stroke-width=".2"/>`, mot };
    return { forme: `<path d="M0 -.9h6" stroke="#000" stroke-width="${Math.min(.6, parseFloat(c.borderTopWidth) * .2)}"${c.borderTopStyle === "dashed" ? ' stroke-dasharray="1.6 .9"' : ""}/>`, mot };
  }).filter(Boolean);
}

// Ce que vaut la note : version du programme, textes suivis, ce qui est vérifié ou non, origine des valeurs
function portee(racine, t, verifs, empreinte, ecarts) {
  const v = __VERSION__, N = k => t("note." + k), brut = n => [...n.childNodes].filter(x => x.nodeType === 3 || x.classList?.contains("terme")).map(x => x.textContent).join("").trim(), noms = l => l.length ? l.map(n => brut(n)).join(" ; ") : N("p_rien");
  const juge = n => [t("verdict.ligne_ok"), t("verdict.ligne_non")].includes(n.querySelector("b .issue").textContent), titre = [...racine.querySelectorAll("h2")].find(h => /^Ce que cette page ne (vérifie|fait) pas/.test(h.textContent)), jamais = []; for (let n = titre?.nextElementSibling; n && n.tagName !== "H2"; n = n.nextElementSibling) if (n.tagName === "UL") jamais.push(...[...n.children].map(x => x.textContent.trim().replace(/\s+/g, " ")));
  const o = {}; for (const c of racine.querySelectorAll(".saisie .case")) if (!c.closest("[hidden]") && !c.closest("fieldset[data-vide='1']")) { const s = c.querySelector("[data-origine]"), k = s?.value ? s.selectedOptions[0].textContent.trim() : N("p_sans_origine"); (o[k] ??= []).push(c.querySelector(".nom").textContent.trim()); }
  const version = v.commit ? t("version.texte", { c: v.commit, j: v.date.split("-").reverse().join("/") }) + (v.modifie ? `, ${t("version.modifie")}` : "") : t("version.inconnue");
  return [[N("p_programme"), `${N("site")}, ${N("adresse")}. ${version}.`], ...(t("revision_page") ? [[N("p_revision"), t("revision_page")]] : []), [N("p_relecture"), t("relecture_page")], [N("p_controles"), `${N("p_controles_texte")} ${racine.querySelector('[data-id="interne"]')?.textContent.trim() ?? ""}`.trim()], [N("p_referentiel"), `${t("normes")}. ${N("p_statut")}`], [N("p_verifie"), noms(verifs.filter(juge))], [N("p_non_verifie"), noms(verifs.filter(n => !juge(n)))], ...(ecarts.length ? [[N("p_ecarts"), ecarts.join(" ")]] : []), ...["s", "n"].map(k => [N("p_cas_" + k), t("cas_page." + k.toUpperCase())]).filter(l => l[1]), ...(jamais.length ? [[N("p_jamais"), jamais.join(" ")]] : []),
    [N("p_origines"), Object.entries(o).map(([k, l]) => `${k} (${l.length}) : ${l.join(", ")}`).join(". ") + "."], ...(empreinte ? [[N("p_empreinte"), t("note.p_empreinte_texte", { h: empreinte })]] : [])];
}
export async function note(racine, t, plan) {
  const q = s => racine.querySelector(s), id = s => q(`[data-id="${s}"]`), txt = n => n?.textContent.trim() ?? "", styles = getComputedStyle(document.documentElement), fichiers = [];
  const classe = n => ["ok", "juste", "non"].find(c => n.classList.contains(c)) || "ok", V = id("verdict"), vis = n => !n.closest("[hidden]");
  const verifs = [...V.querySelectorAll("h3, .ligne")].filter(n => !n.closest(".comparer")).map(n => n.tagName === "H3" ? liste([ch(txt(n))]) : (() => { const b = n.querySelector("b"), nom = [...n.childNodes].filter(x => x.nodeType === 3 || x.classList?.contains("terme")).map(x => x.textContent).join("").trim(); return liste([ch(nom), ch(txt(n.querySelector("small"))), ch(txt(b.querySelector("span"))), ch(classe(b)), ch(txt(b.querySelector(".issue")))]); })());
  // Sous chaque valeur : le doute et l'origine, sans les boutons
  const etat = c => { const e = c.querySelector(".etat").cloneNode(true); e.querySelectorAll("button").forEach(b => b.remove()); return txt(e).replace(/^·\s*/, ""); };
  const valeurs = [], noter = (n, v) => (valeurs.push(`${n} : ${v}`), [ch(n), ch(v)]);
  const donnees = [...id("saisie").querySelectorAll("fieldset")].filter(f => !f.dataset.vide && !f.hidden).map(f => {
    const l = [...f.querySelectorAll("select:not([data-origine])")].filter(vis).map(s => liste([...noter(txt(s.closest("label")?.querySelector(".nom")) || s.getAttribute("aria-label") || "", txt(s.selectedOptions[0])), ch("")]));
    const mode = f.querySelector("[data-mode][aria-pressed=true]"); if (mode) l.push(liste([...noter(t("note.cas"), txt(mode)), ch("")]));
    for (const c of [...f.querySelectorAll(".case")].filter(vis)) { const i = c.querySelector(".champ input"); l.push(liste([...noter(txt(c.querySelector(".nom")), `${i.value} ${txt(i.parentNode.querySelector("span"))}`.trim()), ch(etat(c))])); }
    return dico({ titre: ch(txt(f.querySelector("legend"))), lignes: liste(l) });
  });
  const texteLeg = x => { const n = x.querySelector(".lit"); return n ? `${txt(n)} : ${txt(x).slice(txt(n).length).trim()}` : txt(x); };      // numéro du lit détaché du nombre de barres
  const sections = [...racine.querySelectorAll('[data-vue="croquis"] section')].map(s => ({ s, cle: [...s.classList].find(c => c.startsWith("v-"))?.slice(2), titre: txt(s.querySelector("h3")), svgs: [...s.querySelectorAll("svg")] })).filter(x => x.svgs.length), dessine = x => DESSINS.has(x.cle);
  const graphes = sections.filter(x => !dessine(x) || x.s.querySelector("image")).map(x => dico({ titre: ch(x.titre), images: liste(x.svgs.map(g => { const nom = `/f${fichiers.length}.svg`; fichiers.push([nom, dessin(g, styles)]); return ch(nom); })), large: String(+x.svgs[0].getAttribute("viewBox").split(" ")[2] > 500), noms: liste([...x.s.querySelectorAll("h4")].map(h => ch(txt(h)))) }));
  const P = plan?.solive ? planSolive(plan.solive, t, LARG, HAUT) : (() => { const V = sections.filter(dessine).flatMap(x => x.svgs.map(g => ({ titre: x.titre, svg: autrait(g, COUPES.test(x.cle)), legende: legende(x.s.querySelector(".legende"), texteLeg, COUPES.test(x.cle)) }))); return { titre: t("note.croquis"), planches: V.length ? planche(V, LARG, HAUT) : [], nomenclature: [], entete: [], notes: [t("note.sans_echelle"), t("note.plan_note")] }; })();
  const planches = P.planches.map((s, i) => { const nom = `/p${i}.svg`; fichiers.push([nom, s]); return ch(nom); });
  const local = /^(127\.|localhost|\[::1\])/.test(location.hostname) || !location.hostname, adresse = local ? t("note.adresse") : new URL(import.meta.env.BASE_URL, location.origin).href, suivies = new Set(), D = t.detail, ancre = r => `${adresse}methode/#methode-${r}`;      // en ligne : adresse réelle du site ; sur le poste : celle de 0-site.md
  const calcul = []; for (const tr of id("calcul").querySelectorAll("tr")) {
    const h = tr.querySelector("h3"); if (h) { calcul.push([ch(txt(h)), []]); continue; }
    const [a, b, c] = tr.cells, num = b.querySelector(".num"), f = b.cloneNode(true), r = tr.dataset.regle; f.querySelector(".num")?.remove(); f.querySelector(".regle")?.remove(); if (r) suivies.add(r); calcul.at(-1)[1].push(liste([contenu(a), contenu(f), num && txt(num) ? contenu(num) : "none", contenu(c), r ? dico({ lien: ch(ancre(r)), mot: ch(D[r].court) }) : "none"]));
  }
  const empreinte = globalThis.crypto?.subtle ? [...new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(valeurs.join("\n"))))].map(x => x.toString(16).padStart(2, "0")).join("") : "";
  const annexe = id("annexe")?.checked ? [...suivies].map(r => liste([ch(D[r].nom), ch(D[r].texte), ch(D[r].lu), ch([D[r].note, D[r].ecart].filter(Boolean).join(" ")), ch(ancre(r))])) : [];
  const { ouvrage: O } = lire(), F = V.querySelector(".fourche"), cmp = V.querySelector(".comparer table");
  const doute = F ? dico({ titre: ch(t("note.doutes")), issue: ch(["passe", "refus", "sans", "probable", "improbable", "doute"].find(c => F.classList.contains(c))), mot: ch(txt(F.querySelector("strong"))), texte: liste([...F.querySelectorAll("p")].map(x => ch(txt(x)))), effets: liste([...F.querySelectorAll("li")].map(x => liste([ch((n => n.slice(0, n.findIndex(e => e.classList?.contains("plage"))).map(e => e.textContent).join("").trim())([...x.childNodes])), ch(txt(x.querySelector("small")))]))) }) : "none";
  const comparer = cmp ? dico({ titre: ch(t("comparer.titre")), lignes: liste([...cmp.rows].map(r => liste([...r.cells].map(c => ch(txt(c)))))) }) : "none";
  const adm = V.querySelector(".adm"), d = dico({ doute, comparer, nom: ch(O.nom), auteur: ch(O.auteur), jour: ch(O.date.split("-").reverse().join("/")),
    normes: ch(t("normes")), fiche: ch(t("note.fiche")), suivant: ch(t("note.suivant")), origine: ch(t("note.avis_site")), sous_site: ch(t("note.sous_site")), mots: dico(Object.fromEntries(["feuille", "format", "echelles", "echelles_plan", "cotes_plan", "notes", "nomenclature", "date", "avis_plan"].map(k => [k, ch(t("note." + k))]))),
    echelle: String(!!plan?.solive),
    site: ch(t("note.site")), adresse: ch(adresse), titre: ch(txt(q(".titre h1, .titre h2"))), date: ch(new Date().toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric" })), page: ch(t("note.page")), cadre: liste([ch(t("note.ouvrage")), ch(t("note.releve"))]),
    t_portee: ch(t("note.portee")), portee: liste(portee(racine, t, [...V.querySelectorAll(".ligne")].filter(n => !n.closest(".comparer")), empreinte, [...suivies].map(r => D[r].ecart).filter(Boolean)).map(l => liste(l.map(ch)))),
    t_verdict: ch(t("verdict.titre")), t_annexe: ch(t("note.annexe")), annexe: liste(annexe), t_donnees: ch(t("note.donnees")), t_graphes: ch(t("note.graphes")), t_calcul: ch(t("calcul_titre")),
    classe: ch(classe(V.querySelector(".grand"))), taux: ch(txt(V.querySelector(".grand"))), mot: ch(txt(V.querySelector(".puce"))), cause: ch(txt(V.querySelector(".puce + p"))), adm: liste(adm ? [ch(`${txt(adm.children[0])} : ${txt(adm.children[1])}`), ...[...adm.children].slice(2).map(x => ch(txt(x)))] : []),
    verifs: liste(verifs), avis: liste([...V.querySelectorAll(".alerte")].map(x => ch(txt(x)))), donnees: liste(donnees), graphes: liste(graphes), planches: liste(planches), plan: dico({ titre: ch(P.titre), entete: liste(P.entete.map(ch)), lignes: liste(P.nomenclature.map(l => liste(l.map(ch)))), notes: liste(P.notes.map(ch)) }), calcul_note: ch(txt(q('[data-vue="calcul"] > .aide'))), calcul: liste(calcul.map(([titre, l]) => dico({ titre, lignes: liste(l) }))), pied: ch(txt(document.querySelector("footer p"))) });
  const c = await compilateur(); c.resetShadow(); for (const [n, s] of fichiers) c.mapShadow(n, new TextEncoder().encode(s)); c.addSource("/note.typ", `#let d = ${d}\n${modele}`);
  const { result, diagnostics } = await c.compile({ mainFilePath: "/note.typ", format: CompileFormatEnum.pdf, diagnostics: "unix" });
  if (!result) throw new Error(`Typst : ${(diagnostics || []).join("\n")}`);
  return result;
}
