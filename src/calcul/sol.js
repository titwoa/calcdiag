// sol.js — ce que partagent les deux onglets de semelles : champs du sol, croquis de la portance, calcul déroulé et alertes. Textes : « portance », « listes » et « champs » de 0-site.md.
import { fr, pct, T, LG, RC, SVG, liste, cadre } from "./commun.js";
import { GAM } from "./moteur-sol.js";

export const champsSol = [["qadm", "kPa", 95, 10, 2000, 1], ["pl", "MPa", .3, .05, 10], ["qd", "MPa", 2.2, .1, 100], ["rb", "", 7.5, 1, 60], ["EM", "MPa", 3, .2, 300], ["al", "", .5, .2, 1]];
export const choixSol = { methode: ["pressio", "penetro", "etude"], nature: ["argile", "sable", "craie", "marne"], encastre: ["0", "1"] };
export const communsSol = { methode: "methode", nature: "nature", qadm: "qadm", pl: "pl", qd: "qd", rb: "rb", EM: "EM", al: "al" };
export const genresSol = { qadm: "portance", pl: "portance", qd: "portance", rb: "portance", EM: "module" };
export const cachesSol = C => C.methode === "etude" ? ["pl", "qd", "rb", "EM", "al", "nature", "encastre"] : C.methode === "pressio" ? ["qadm", "qd", "rb"] : ["qadm", "pl"];
export const aideSol = t => liste(t, "methode", choixSol.methode) + cadre(liste(t, "nature", choixSol.nature, true) + liste(t, "encastre", choixSol.encastre, true));
export const terrain = (E, C) => ({ sol: E.qadm, EM: C.methode === "etude" ? 0 : E.EM, al: E.al, terrain: { methode: C.methode, qadm: E.qadm, nature: C.nature, pl: E.pl, qd: E.qd, rb: E.rb, encastre: C.encastre === "1" } });

// De l'essai à la pression admissible, en marches ; puis la pression réelle, à la même échelle
export function dessinSol(t, r) {
  const G = r.G, W = 760, x0 = 300, l = 380, etude = G.adm === G.V[0].b && !G.qnet, p = r.p / G.ie, lignes = etude ? [["admise", G.adm, "#1c6b45"]] : [["essai", G.pl * 1000, "#8a95a0"], ["net", G.qnet, "#8a95a0"], ["securite", G.rELS * G.ie, "#1c6b45"], ["terres", G.adm, "#1c6b45"]];
  lignes.push(["reelle", r.p, r.p > G.adm ? "#2b6cb0" : "#1f4e79"]); const m = Math.max(...lignes.map(x => x[1])) * 1.12, X = v => x0 + l * v / m; let y = 18, s = "";
  s += LG(X(G.adm), 12, X(G.adm), 18 + 40 * lignes.length - 4, 'stroke-width="1.4" stroke-dasharray="7 4"');
  for (const [k, v, c] of lignes) { s += T(x0 - 12, y + 19, t("portance." + k), `text-anchor="end"${k === "reelle" || k === "terres" || k === "admise" ? ' font-weight="700"' : ""}`) + RC(x0, y, X(v) - x0, 28, `fill="${c}" fill-opacity="${k === "essai" || k === "net" ? .35 : .8}"`) + T(X(v) + 7, y + 19, `${fr(v, 0)} kPa`, 'font-weight="700" stroke="#fff" stroke-width="5" paint-order="stroke"') + (k === "terres" ? RC(x0, y, X(G.q0) - x0, 28, 'fill="#c9a24b"') : ""); y += 40; }
  return SVG(W, y + 6, s, "De l'essai de sol à la pression admissible, comparée à la pression réelle");
}
export function legendeSol(t, r) {                                      // la conclusion en toutes lettres
  const G = r.G, l = [t("portance.lecture", { p: fr(r.p, 0), a: fr(G.adm, 0) })];
  if (G.plMin) l.push(t(G.qdMin ? "portance.minimum_qd" : "portance.minimum_pl", { v: fr(G.qdMin || G.plMin, 2) }));
  if (r.w != null) l.push(t("portance.tassement", { w: fr(r.w * 1000, 0) }) + (r.w0 != null ? " " + t("portance.tassement_plus", { w: fr(Math.max(0, r.w - r.w0) * 1000, 0) }) : ""));
  return l.map(x => `<p>${x}</p>`).join("");
}
export function derouleSol(t, r, { h3, li }, methode, E) {
  const G = r.G, c = k => t("portance." + k), f0 = v => fr(v, 0), f1 = v => fr(v, 1), f2 = v => fr(v, 2);
  h3(c("titre"));
  if (methode === "etude") { li("portance.taux_els", "p / pression admissible", `${f1(r.p / G.ie)} / ${f1(G.adm)}`, pct(G.V[0].taux)); return; }
  if (methode === "penetro") li("portance.calage", "p<sub>l</sub>* = q<sub>d</sub> / β", `${f2(E.qd)} / ${f1(E.rb)}`, `${f2(G.pl)} MPa`);
  li("portance.facteur", "k<sub>p</sub> = k<sub>p0</sub> + (a + b D<sub>e</sub>/B) (1 − e<sup>−c D<sub>e</sub>/B</sup>)", `D<sub>e</sub> / B = ${f2(G.DB)}`, f2(G.kp));
  li("portance.resistance", "q<sub>net</sub> = k<sub>p</sub> p<sub>l</sub>*", `${f2(G.kp)} × ${f0(G.pl * 1000)}`, `${f0(G.qnet)} kPa`);
  li("portance.au_dessus", "q<sub>0</sub> = 18 D", `18 × ${f2(r.ter.D)}`, `${f1(G.q0)} kPa`);
  if (G.ie < 1) li("portance.decalage", "i<sub>e</sub> = 1 − 2 e / B", "", f2(G.ie));
  li("portance.taux_els", "(p − q<sub>0</sub>) / (i<sub>e</sub> q<sub>net</sub> / (1,2 × 2,3))", `(${f1(r.p)} − ${f1(G.q0)}) / (${f2(G.ie)} × ${f1(G.rELS)})`, pct(G.V[0].taux));
  li("portance.taux_elu", "(p<sub>u</sub> − q<sub>0</sub>) / (i<sub>e</sub> q<sub>net</sub> / (1,2 × 1,4))", `(${f1(r.pu)} − ${f1(G.q0)}) / (${f2(G.ieu)} × ${f1(G.rELU)})`, pct(G.V[1].taux));
  if (r.w != null) li("portance.enfoncement", "s = α λ<sub>c</sub> B q / (9 E<sub>M</sub>) + 2 B<sub>0</sub> q (λ<sub>d</sub> B / B<sub>0</sub>)<sup>α</sup> / (9 E<sub>M</sub>)", `q = ${f1(r.pqp)} − ${f1(G.q0)} kPa ; E<sub>M</sub> = ${f1(E.EM)} MPa ; α = ${f2(E.al)}`, `${f1(r.w * 1000)} mm`);
}
export function avisSol(t, r, E, C) {
  const l = [], G = r.G, a = (k, v) => l.push(t("portance." + k, v));
  if (C.methode === "penetro") a("al_calage"); if (G.faible) a("al_faible"); if (C.encastre === "1" && C.methode !== "etude") a("al_encastre"); if (C.methode === "etude") a("al_etude");
  if (r.w > .01) a("al_tassement", { w: fr(r.w * 1000, 0) }); if (E.N0 > 0) { const h = r.Nser / E.N0 - 1; a(h > 0 ? "al_hausse" : "al_moins", { h: fr(Math.abs(h) * 100, 0) }); }
  return l;
}
