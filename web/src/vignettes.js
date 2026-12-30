// vignettes.js — à la construction : fait calculer et dessiner chaque onglet sur son exemple d'ouverture, sans navigateur. Donne à l'accueil le croquis et le taux de chaque élément.
import { classe, pct } from "./calcul/commun.js";
import { issue } from "./calcul/moteur.js";
import { etatDe } from "./calcul/onglet.js";
import { vide } from "./calcul/releve.js";
const fichiers = import.meta.glob(["./calcul/*.js", "!./calcul/moteur*.js", "!./calcul/{commun,releve,onglet,recherche,appareil,doutes,sol,acier,ouvrage,reperes,usages-bois,eclisse,coupes}.js"], { eager: true, import: "default" });
const modules = Object.fromEntries(Object.entries(fichiers).map(([k, v]) => [k.split("/").pop().replace(".js", ""), v]));
const VUE = { dallage: "coupe", plancher: "coupe", poutrelles: "coupe", poutre: "elev", poteau: "elev", semelle: "coupe", filante: "long", descente: "chaine", portance: "coupe", profile: "elev", longrine: "coupe", solive: "elev", mur: "elev", linteau: "elev", plancherbois: "dessus", feu: "coupe", continue: "elev", assemblage: "elev", arc: "elev", soutenement: "coupe" };      // la vue la plus parlante
const CADRE = { dallage: "30 0 500 286", plancher: "60 20 640 210", poutrelles: "75 30 610 115", poutre: "80 35 610 110", poteau: "140 30 480 436", semelle: "60 10 640 325", filante: "40 20 680 296", descente: "140 5 350 444", mur: "70 40 640 316", linteau: "120 20 560 400" };      // partie montrée, sans les marges
// Une zone de page qui n'existe pas : garde ce qu'on y écrit, ignore le reste
const zone = () => { const z = {}; return new Proxy(z, { get: (o, k) => k in o ? o[k] : k === "querySelectorAll" ? () => [] : k === "querySelector" ? () => zone() : k === "innerHTML" || k === "textContent" ? "" : k === Symbol.toPrimitive ? () => "" : () => zone() }); };
export function vignette(id, textes) {
  if (!modules[id]) return null;
  const zones = {}, $ = k => zones[k] ??= zone(), C = {};
  const t = (cle, v = {}) => { const x = cle.split(".").reduce((o, k) => o?.[k], textes); if (x == null) throw new Error(`Texte absent des fichiers .md : ${cle}`); return String(x).replace(/\{(\w+)\}/g, (m, k) => k in v ? v[k] : m); };
  const o = modules[id]({ $, t, C, textes, autres: modules, recalculer() {} }), S = etatDe(vide(), id, o); Object.assign(C, S.choix);
  const avant = globalThis.document; globalThis.document ??= { createElement: zone };                          // la carte de couleurs du dallage demande un navigateur : remplacée par une zone vide
  let r; try { r = o.calculer(S.E, S.mode); } finally { if (!avant) delete globalThis.document; }
  const svg = String(zones[VUE[id]]?.innerHTML || "").match(/<svg[\s\S]*?<\/svg>/)?.[0];
  if (!svg || !r?.V) throw new Error(`Accueil : pas de croquis ou de verdict pour « ${id} »`);
  const taux = Math.max(...r.V.map(v => v.taux));
  const e = issue(r.V); return { taux: pct(taux), classe: e === "hors" || e === "nonv" ? "juste" : classe(taux), issue: { ok: "vérifié", nok: "dépassé", hors: "hors domaine", nonv: "non vérifié" }[e], svg: svg.replace(/viewBox="[^"]*"/, m => CADRE[id] ? `viewBox="${CADRE[id]}"` : m).replace(/role="img" aria-label="[^"]*"/, 'aria-hidden="true"').replace(/ data-charge(="[^"]*")?/g, "").replace(/\b(id="|url\(#)([\w-]+)/g, `$1mini-${id}-$2`).replace(/ (tabindex|role|aria-[a-z]+)="[^"]*"/g, m => m.includes("aria-hidden") ? m : "") };
}
