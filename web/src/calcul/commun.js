// commun.js — ce que partagent tous les onglets : textes, dessin, graphiques, formulaire, verdict, calcul déroulé.
import { maxi, issue } from "./moteur.js";
import { fourchette, proposer } from "./doutes.js";
import { parTranches } from "./recherche.js";
import { interne } from "./moteur-interne.js";
import { lire as lireReleve, maj, ORIGINES } from "./releve.js";
import { etatDe, relier, plats, visibles, doutesUtiles } from "./onglet.js";

export const fr = (v, d = 2) => (Math.abs(v) < 0.5 * 10 ** -d ? 0 : v).toLocaleString("fr-FR", { minimumFractionDigits: d, maximumFractionDigits: d });
export const pct = t => t > 99 ? "> 99" : fr(t, 2);
export const aire = o => Math.PI * o * o / 4 * 1e-6;          // Ø en mm -> m²
export const classe = t => t > 1 ? "non" : t > 0.85 ? "juste" : "ok";

// ---- Dessin ------------------------------------------------------------------------------------------------------
export const T = (x, y, s, o = "") => `<text x="${x}" y="${y}" font-size="13" fill="#16202a" ${o}>${s}</text>`;
export const LG = (a, b, c, d, o = "") => `<line x1="${a}" y1="${b}" x2="${c}" y2="${d}" stroke="#16202a" ${o}/>`;
export const RC = (x, y, l, h, o = "") => `<rect x="${x}" y="${y}" width="${Math.max(0, l)}" height="${Math.max(0, h)}" ${o}/>`;
// Cotes à barres obliques, lignes de rappel décalées de l'objet
export function coteH(x1, x2, y, s, rappel) { const f = 'stroke-width=".8"', b = x => LG(x - 4, y + 4, x + 4, y - 4, 'stroke-width="1.4"'), petit = x2 - x1 < s.length * 6.5; return LG(x1 - 6, y, x2 + 6, y, f) + b(x1) + b(x2) + (rappel ? LG(x1, y - Math.sign(y - rappel) * -5, x1, rappel, f) + LG(x2, y - Math.sign(y - rappel) * -5, x2, rappel, f) : "") + (petit ? T(x2 + 9, y - 3, s) : T((x1 + x2) / 2, y - 5, s, 'text-anchor="middle"')); }
export function coteV(y1, y2, x, s, rappel) {
  if (s && y2 - y1 < s.length * 7) return coteV(y1, y2, x, "", rappel) + T(x, y1 - 12, s, 'text-anchor="middle"');   // cote courte : texte au-dessus
  const f = 'stroke-width=".8"', b = y => LG(x - 4, y + 4, x + 4, y - 4, 'stroke-width="1.4"'), m = (y1 + y2) / 2; return LG(x, y1 - 6, x, y2 + 6, f) + b(y1) + b(y2) + (rappel ? LG(x + Math.sign(x - rappel) * 5, y1, rappel, y1, f) + LG(x + Math.sign(x - rappel) * 5, y2, rappel, y2, f) : "") + `<text transform="translate(${x - 5} ${m}) rotate(-90)" font-size="13" fill="#16202a" text-anchor="middle">${s}</text>`; }
// Ligne brisée : la matière continue au-delà, le dessin est coupé là
export const brisee = (x, y1, y2) => { const m = (y1 + y2) / 2, a = Math.min(6, (y2 - y1) / 8); return `<path d="M${x} ${y1}V${m - 2 * a}L${x - a} ${m - a}L${x + a} ${m + a}L${x} ${m + 2 * a}V${y2}" fill="none" stroke="#16202a" stroke-width="1"/>`; };
export const briseeH = (y, x1, x2) => { const m = (x1 + x2) / 2, a = Math.min(6, (x2 - x1) / 8); return `<path d="M${x1} ${y}H${m - 2 * a}L${m - a} ${y - a}L${m + a} ${y + a}L${m + 2 * a} ${y}H${x2}" fill="none" stroke="#16202a" stroke-width="1"/>`; };
// Repère d'un lit d'armatures : numéro dans un disque, puis le texte. Porté par un groupe [data-lit], comme la légende : survoler l'un estompe les autres lits
export const repere = (x, y, n, s) => { const l = s.length * 6.6 + 40; return RC(x - l / 2, y - 12, l, 24, 'rx="12" fill="#fff" stroke="#1f4e79" stroke-width="1.2"') + `<circle cx="${x - l / 2 + 13}" cy="${y}" r="9" fill="#1f4e79"/><text x="${x - l / 2 + 13}" y="${y + 4.5}" font-size="12.5" font-weight="700" fill="#fff" text-anchor="middle">${n}</text>` + T(x - l / 2 + 28, y + 4.5, s); };
export function survoler(...zones) { for (const z of zones) { z.onpointerover = ev => { const l = ev.target.closest?.("[data-lit]")?.dataset.lit || ""; for (const y of zones) y.dataset.montre = l; }; z.onpointerleave = () => { for (const y of zones) y.dataset.montre = ""; }; } }
// Règles de construction : [clé, relevé, règle, respectée], textes dans « vues.pratique »
export const regles = (t, l) => `<table class="grandeurs"><tr>${["regle", "releve", "limite", "etat"].map(k => `<th>${t("vues.pratique." + k)}</th>`).join("")}</tr>${l.map(([k, a, b, ok]) => `<tr><td>${t("vues.pratique." + k)}</td><td>${a}</td><td>${b}</td><td class="${ok ? "ok" : "nok"}">${t("vues.pratique." + (ok ? "ok" : "nok"))}</td></tr>`).join("")}</table>`;
export const SVG = (l, h, s, t) => `<svg viewBox="0 0 ${l} ${h}" role="img" aria-label="${t}">${s}<g class="lect"></g></svg>`;    // .lect : règle de lecture, au-dessus du dessin

const G = 14, LARG = 372, BLOCS = { M: [30, 78, false], V: [152, 84, true], w: [278, 46, false] };      // cadre des trois graphiques : haut, hauteur, deux signes
const echelle = (v, y0, h, deux, min = 0) => { const ext = Math.max(min, Math.abs(maxi(v)), Math.abs(-maxi(v.map(a => -a))), 1e-9), k = (deux ? h / 2 : h) / ext, z = deux ? y0 + h / 2 : y0; return { z, ext, Y: a => z + (deux ? -a : a) * k }; };
// o : { titre, fond } bandeau qui nomme la pièce, dans le dessin pour suivre dans la note ; { ech : { M, V, w } } échelle commune à plusieurs graphiques
export const trace = (L, M, V, w, MR, VR, lim, uM, uV, VRc, o = {}) => {                                       // VRc : tranchant repris par le béton seul ; au-delà, zone foncée
  const W = 400, g = G, l = LARG, X = i => g + l * i / (M.length - 1); let s = "";
  const un = ([y0, h, deux], v, titre, coul, u, nd, cap, nomCap, min) => {
    const { z, ext, Y: Yv } = echelle(v, y0, h, deux, min);
    const im = v.reduce((a, x, i) => Math.abs(x) > Math.abs(v[a]) + 1e-9 ? i : a, 0);
    s += T(g, y0 - 11, titre, 'font-weight="700"') + T(g + l, y0 - 11, `${fr(Math.abs(v[im]), 1)} ${u}, ${nomCap} ${fr(cap, 1)}`, `text-anchor="end" style="fill:var(--${Math.abs(v[im]) > cap ? "rouge" : "discret"})"`);
    s += `<path d="M${g} ${z}L${v.map((a, i) => i % 6 && i !== v.length - 1 ? "" : `${X(i).toFixed(1)} ${Yv(a).toFixed(1)}`).filter(Boolean).join("L")}L${g + l} ${z}Z" fill="${coul}" fill-opacity="${nd ? 0 : .08}" stroke="${coul}" stroke-width="1.6"/>` + (nd ? "" : `<path d="${v.map((a, i) => i % 4 || Math.abs(Yv(a) - z) < 2 ? "" : `M${X(i).toFixed(1)} ${z}V${Yv(a).toFixed(1)}`).join("")}" stroke="${coul}" stroke-width=".6" stroke-opacity=".55"/>`) + LG(g, z, g + l, z, 'stroke-width="1"') + `<circle cx="${X(im)}" cy="${Yv(v[im])}" r="3" fill="${coul}"/>`;
    // Limite en tirets, si elle entre dans le cadre ; ce qui la dépasse, en rouge
    if (cap > 0 && cap <= ext) for (const c of deux ? [cap, -cap] : [cap]) {
      const y = Yv(c).toFixed(1), passe = v.map(a => a * Math.sign(c) > cap ? Yv(a).toFixed(1) : null); if (deux && !passe.some(Boolean)) continue;
      if (passe.some(Boolean)) s += `<path d="M${g} ${y}${passe.map((p, i) => `L${X(i).toFixed(1)} ${p ?? y}`).join("")}V${y}Z" fill-opacity=".45" style="fill:var(--rouge)"/>`;
      s += LG(g, y, g + l, y, 'stroke-width="1.3" stroke-dasharray="6 3" style="stroke:var(--rouge)"');
    }
  };
  un(BLOCS.M, M, "Moment M", "#1f4e79", uM, 0, MR, "résistant", o.ech?.M); un(BLOCS.V, V, "Tranchant V", "#1f4e79", uV, 0, VR, "résistant", o.ech?.V); un(BLOCS.w, w, "Déformée", "#4a5662", "mm", 1, lim, "limite", o.ech?.w);
  if (VRc && V.some(a => Math.abs(a) > VRc)) {
    const { z, Y: Yv } = echelle(V, BLOCS.V[0], BLOCS.V[1], true); let i = 0;
    while (i < V.length) { if (Math.abs(V[i]) <= VRc) { i++; continue; } let j = i; while (j + 1 < V.length && Math.abs(V[j + 1]) > VRc && V[j + 1] * V[i] > 0) j++; s += `<path d="M${X(i).toFixed(1)} ${z}L${Array.from({ length: j - i + 1 }, (_, k) => `${X(i + k).toFixed(1)} ${Yv(V[i + k]).toFixed(1)}`).join("L")}L${X(j).toFixed(1)} ${z}Z" fill="#1f4e79" fill-opacity=".42"/>`; i = j + 1; }
    for (const a of [VRc, -VRc]) if (V.some(v => v * a > 0 && Math.abs(v) > VRc)) s += LG(g, Yv(a), g + l, Yv(a), 'stroke-width=".9" stroke-dasharray="4 3" style="stroke:var(--discret)"');
    s += T(g + l / 2 + 8, Yv(VRc) - 4, `V<tspan font-size="9" dy="3">Rd,c</tspan><tspan dy="-3"> = ${fr(VRc, 1)}</tspan>`, 'style="fill:var(--discret)"');
  }
  for (const x of [g, g + l]) for (const y of [278]) s += `<path d="M${x} ${y}l-6 11h12z" fill="#fff" stroke="#16202a"/>`;
  if (!o.titre) return SVG(W, 356, s, "Moment, tranchant et déformée");
  return SVG(W, 392, RC(0, -36, W, 26, `fill="${o.fond}"`) + T(g, -18, o.titre, 'font-weight="700" style="fill:#16202a"') + s, `${o.titre} : moment, tranchant et déformée`).replace('viewBox="0 0', 'viewBox="0 -36');
};
// Vérifications qui se lisent sur ces graphiques ; les autres (assemblages, appuis, efforts locaux) sont nommées dessous
const LISIBLES = new Set("M V F A bM bV rM rV wI wF dM dV dF dA pM pV pF pA".split(" "));
// Règle de lecture : survoler un croquis ou son graphique montre la même abscisse sur les deux, avec M, V et la flèche.
// croquis : { z : conteneur, X : abscisse (m) -> SVG, y1, y2 : haut et bas de la pièce, W : largeur du SVG }
export function lire(z, L, M, V, w, uM, uV, croquis, ech = {}) {
  const n = M.length - 1, Xg = i => G + LARG * i / n, courbes = [[M, ...BLOCS.M, "#1f4e79", uM, ech.M], [V, ...BLOCS.V, "#1f4e79", uV, ech.V], [w, ...BLOCS.w, "#4a5662", "mm", ech.w]];
  const lect = b => b.querySelector(".lect"), halo = 'stroke="#fff" stroke-width="4" paint-order="stroke" font-weight="700"', vues = croquis ? [z, croquis.z] : [z];
  const montrer = i => {
    const x = Xg(i), droite = i > n * .62, lieu = `${fr(L * i / n)} m`;
    if (lect(z)) lect(z).innerHTML = LG(x, 24, x, 330, 'stroke-width="1" stroke-dasharray="4 3"') + courbes.map(([v, y0, h, deux, c, u, min]) => { const y = echelle(v, y0, h, deux, min).Y(v[i]); return `<circle cx="${x}" cy="${y}" r="4" fill="${c}" stroke="#fff" stroke-width="1.5"/>` + T(x + (droite ? -9 : 9), Math.min(Math.max(y + 4, y0 + 13), y0 + h), `${fr(v[i], 1)} ${u}`, `text-anchor="${droite ? "end" : "start"}" ${halo} style="fill:${c}"`); }).join("") + T(Math.min(Math.max(x, 60), 340), 346, `à ${lieu}`, 'text-anchor="middle" font-weight="700"');
    if (!croquis || !lect(croquis.z)) return;
    const xc = croquis.X(L * i / n), mot = (s, c) => `<tspan style="fill:${c}">${s}</tspan>`;
    lect(croquis.z).innerHTML = LG(xc, 20, xc, croquis.y2 + 8, 'stroke-width="1.2" stroke-dasharray="4 3"') + T(Math.min(Math.max(xc, 215), croquis.W - 215), 13, `à ${lieu} : ` + courbes.map(([v, , , , c, u], j) => mot(`${["M", "V", "flèche"][j]} = ${fr(v[i], 1)} ${u}`, c)).join(" ; "), `text-anchor="middle" ${halo}`);
  };
  const suivre = (b, versX) => { b.onpointermove = b.onpointerdown = ev => { const sv = b.querySelector("svg"); if (!sv) return; const p = new DOMPoint(ev.clientX, ev.clientY).matrixTransform(sv.getScreenCTM().inverse()); montrer(Math.round(Math.min(1, Math.max(0, versX(p.x))) * n)); }; b.onpointerleave = () => vues.forEach(v => { if (lect(v)) lect(v).innerHTML = ""; }); };
  suivre(z, x => (x - G) / LARG);
  if (croquis) suivre(croquis.z, x => (x - croquis.X(0)) / (croquis.X(L) - croquis.X(0)));
}
export const RG = 'style="fill:var(--charge)" font-weight="700"', AC = 'style="stroke:var(--acier)"';
export const fleche = (x, y, h) => `<path d="M${x} ${y - h}V${y - 2}m-4 -8l4 8l4 -8" fill="none" stroke="#2b6cb0" stroke-width="2"/>`;
export const nappe = (x1, x2, y, h, lib, pas = 34) => { let o = LG(x1, y - h, x2, y - h, 'style="stroke:var(--charge)" stroke-width="2"'); const n = Math.max(2, Math.round((x2 - x1) / pas)); for (let i = 0; i <= n; i++) o += fleche(x1 + (x2 - x1) * i / n, y, h); return o + (lib ? T((x1 + x2) / 2, y - h - 7, lib, `text-anchor="middle" ${RG}`) : ""); };
export const etiquette = (x, y, t) => `<text x="${x}" y="${y}" font-size="14" font-weight="700" fill="#1f4e79" stroke="#fff" stroke-width="4" paint-order="stroke" text-anchor="middle">${t}</text>`;

// Lignes du calcul déroulé. Une ligne est désignée par sa clé : « mrd » (calcul.mrd dans les textes de la page), « portance.facteur » (textes communs), ou [clé, valeurs du libellé, nom qui le remplace].
// La clé donne le nom affiché et la règle suivie (textes/0-regles.md) ; la note et les contrôles les relisent dans data-cle et data-regle.
export function tableau(t) {
  const O = [], regles = t.regles;
  const li = (cle, f, num, res) => { const [k, v, nom] = Array.isArray(cle) ? cle : [cle], r = regles?.[k]; O.push(`<tr data-cle="${k}"${r ? ` data-regle="${r}"` : ""}><td>${nom ?? t(k.includes(".") ? k : "calcul." + k, v)}</td><td>${f}<div class="num">${num}</div>${r && t.detail?.[r] ? `<a class="regle" href="${t.lienRegle}${r}" title="${t("version.regle")}">${t.detail[r].court}</a>` : ""}</td><td>${res}</td></tr>`); };
  return { h3: t => O.push(`<tr><td colspan="3"><h3>${t}</h3></td></tr>`), li, html: () => `<table>${O.join("")}</table>`,
    // Journal écrit par un moteur : [{ titre }] ou [{ cle, f, app, e, res }] ; seules les valeurs du moteur s'affichent, avec leur nombre de décimales
    journal: l => { for (const p of l) p.titre ? O.push(`<tr><td colspan="3"><h3>${t("calcul." + p.titre)}</h3></td></tr>`) : li(p.cle, p.f, remplir(p.app || "", p.e), p.res.map(([v, d, u]) => u === "taux" ? pct(v) : `${fr(v, d)}${u ? ` ${u}` : ""}`).join(p.lien || " ; ")); } };
}
const remplir = (s, e) => s.replace(/\{(\w+)\}/g, (_, k) => fr(...e[k]));

// Liste de choix d'un onglet : la valeur est dans C[cle], ses valeurs permises dans « choix » ; le titre est dans textes « listes.cle.titre »
// Type de barre, demandé et non déduit de fyk ; relevés d'avant cette question : sous 300 MPa, l'acier était tenu pour lisse
// Calcul déroulé des charges mobiles : l'essieu majoré par roue, puis la vérification qui commande
export function derouleUsage(t, { h3, li }, V, c, Qk, sol) {
  const l = V.filter(v => v.d); if (!l.length) return; h3(t("calcul_usage.titre"));
  if (c) li("calcul_usage.roue", sol ? "trafic × 1,15 × essieu / 2" : "φ × essieu / 2", `${fr(sol ? c.sol / 1.15 : c.phi, 2)}${sol ? " × 1,15" : ""} × ${fr(c.axe, 0)} / 2`, `${fr((sol ? c.sol : c.phi) * c.axe / 2, 1)} kN`); if (Qk > 0) li("calcul_usage.qk", "1,5 Q<sub>k</sub>, sans charge répartie", `1,5 × ${fr(Qk, 1)}`, `${fr(1.5 * Qk, 1)} kN`);
  for (const v of l) li(["calcul_usage.verif", null, `${v.ou ? t("parties." + v.ou) + ", " : ""}${t("verifs_usage." + v.id[0]).split("|")[0].trim().toLowerCase()}`], `${t("verifs." + v.d).split("|")[0].trim().toLowerCase()}, à la place la plus défavorable`, `${fr(v.a, 1)} ${t("verdict.pour")} ${fr(v.b, 1)} ${v.u}`, pct(v.taux));
}
export const BARRE = ["relief", "lisse", "inconnue"], anciennes = (s, choix) => { if (!s.choix?.barre && s.E?.fyk < 300) choix.barre = "lisse"; };
export const liste = (t, cle, valeurs, demi) => `<label class="choix${demi ? "" : " large"}" data-c="${cle}"><span class="nom">${t(`listes.${cle}.titre`)}</span><select data-choix="${cle}">${valeurs.map(v => `<option value="${v}">${t(`listes.${cle}.v_${v}`)}</option>`).join("")}</select></label>`;
export const cadre = (s, o = "") => `<div class="grille" ${o}>${s}</div>`, echappe = s => String(s).replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const lu = s => { const x = String(s).replace(/\s/g, "").replace(",", "."); return x === "" ? NaN : Number(x); }, dit = v => String(+v.toFixed(3)).replace(".", ",");

// Un onglet. racine : son <section> ; textes : en-tête du .md, complété par « commun » de 0-site.md ; faire(outils) décrit l'élément :
//   champs { groupe: [[clé, unité, valeur, mini, maxi, large]] }, modes, visible { mode: [clés] }, surMode(E, mode), aides { groupe: html }, branche(), remise()
//   choix { clé: [valeurs, la première par défaut] } lus dans C ; caches(E, mode, C) : clés cachées ; plies : groupes repliés ; communs { clé: valeur commune } ; genres { clé: genre de doute }
//   evaluer(E, mode) -> [vérifications] ou null, sans rien dessiner ; calculer(E, mode) -> { bloque } ou { bloque: [messages] } ou { V, groupes, avis, adm, unite, decimales, lieu, glisser }
export function monter(racine, textes, faire, id, autres = {}) {
  const $ = id => racine.querySelector(`[data-id="${id}"]`), tous = s => racine.querySelectorAll(s), un = s => racine.querySelector(s);
  const t = (cle, v = {}) => { const x = cle.split(".").reduce((o, k) => o?.[k], textes); if (x == null) throw new Error(`Texte absent des fichiers .md : ${cle}`); return String(x).replace(/\{(\w+)\}/g, (m, k) => k in v ? v[k] : m); }; t.regles = textes.regles_page; t.detail = textes.regles_detail; t.lienRegle = textes.regles_lien;
  const C = {}, o = faire({ $, t, C, textes, autres, recalculer: () => modifie() }), champs = plats(o), bornes = Object.fromEntries(champs.map(c => [c[0], c])), modes = o.modes || [];
  let S = etatDe(lireReleve(), id, o), E = S.E, dernier = null, attente = 0, prete = null, trouve = null, bilanNu = null;        // trouve : derniers renforts cherchés, gardés tant que le reste de la saisie ne change pas Object.assign(C, S.choix);
  const charger = () => { S = etatDe(lireReleve(), id, o); E = S.E; Object.assign(C, S.choix); };
  const ecrire = () => champs.forEach(([k]) => { if (document.activeElement !== $("i_" + k)) $("i_" + k).value = dit(E[k]); });
  const sansFaux = () => tous(".faux").forEach(x => x.classList.remove("faux"));
  const vue = v => { tous("[data-vue]").forEach(x => x.hidden = x.dataset.vue !== v); for (const k of ["croquis", "calcul"]) $("v_" + k).setAttribute("aria-pressed", v === k); $("titreVue").textContent = $("v_" + v).textContent; $("defile").scrollTop = 0; };
  const nomDe = k => t("champs." + k).split("|")[0].trim(), genre = k => o.genres?.[k];
  const sauver = () => { if (!S.touche) return; S.choix = { ...C }; maj(r => { r.onglets[id] = { E, mode: S.mode || "", choix: S.choix, doutes: S.doutes, origines: S.origines, libres: [...S.libres], ...(S.avant ? { avant: S.avant } : {}) }; }); };
  const modifie = () => { S.touche = true; S.choix = { ...C }; ecrire(); calculer(); sauver(); };

  const unChamp = ([k, u, , , , large]) => `<div class="case${large ? " large" : ""}" data-c="${k}"><label><span class="nom">${t("champs." + k)}</span><span class="champ"><input data-id="i_${k}" inputmode="decimal">${u ? `<span>${u}</span>` : ""}</span></label><button type="button" class="plus" data-plus="${k}" aria-expanded="false" title="${t("doutes.bouton")}" aria-label="${t("doutes.bouton")} : ${nomDe(k)}">±</button><div class="detail" data-detail="${k}" hidden><label>${t("doutes.bas")}<input data-borne="0" inputmode="decimal"></label><label>${t("doutes.haut")}<input data-borne="1" inputmode="decimal"></label><label class="large">${t("doutes.origine")}<select data-origine><option value="">${t("origines.aucune")}</option>${ORIGINES.map(x => `<option value="${x}">${t("origines." + x)}</option>`).join("")}</select></label></div><small class="etat" data-etat="${k}"></small></div>`;
  const unGroupe = ([g, l]) => { const dans = `${g === "charge" && modes.length ? `<div class="modes">${modes.map(m => `<button type="button" data-mode="${m}">${t("modes." + m)}</button>`).join("")}</div>` : ""}${o.aides?.[g] || ""}<div class="grille">${l.map(unChamp).join("")}</div>${textes.aides?.[g] ? `<details class="aide"><summary>${t("aide_ouvrir")}</summary><p>${textes.aides[g]}</p></details>` : ""}`; return o.plies?.includes(g) ? `<fieldset data-groupe="${g}"><details class="pli"><summary><legend>${t("groupes." + g)}</legend><small data-pli="${g}"></small></summary>${dans}</details></fieldset>` : `<fieldset data-groupe="${g}"><legend>${t("groupes." + g)}</legend>${dans}</fieldset>`; };
  $("saisie").innerHTML = `<div class="barre-doutes"><button type="button" data-id="proposer">${t("doutes.proposer")}</button><button type="button" data-id="sansDoute">${t("doutes.effacer")}</button></div>` + Object.entries(o.champs).map(unGroupe).join("");

  function marquer() {                                                // sous chaque champ : commun, doute, origine
    const r = lireReleve(), v = visibles(o, S);
    for (const [k] of champs) {
      const c = un(`.case[data-c="${k}"]`), d = S.doutes[k], or = S.origines[k], lie = S.lies.has(k), ck = o.communs?.[k]; c.hidden = !v(k); c.classList.toggle("lie", lie);
      $s(k).innerHTML = [lie ? `<em>${t("communs.lie")}</em>` : ck && r.communs[ck] !== undefined ? `<button type="button" data-relier="${k}">${t("communs.relier", { v: dit(r.communs[ck]) })}</button>` : "", d ? `${dit(d[0])} … ${dit(d[1])}` : "", or ? t("origines." + or).toLowerCase() : ""].filter(Boolean).join(" · ");
      const b = c.querySelectorAll("[data-borne]"); b.forEach((x, i) => { if (document.activeElement !== x) x.value = d ? dit(d[i]) : ""; }); c.querySelector("[data-origine]").value = or || "";
    }
    for (const s of tous("[data-choix]")) { s.value = C[s.dataset.choix]; const l = s.closest("[data-c]"); if (l) { l.hidden = !v(s.dataset.choix); l.classList.toggle("lie", S.lies.has(s.dataset.choix)); } }
    for (const g of o.plies || []) { const n = o.champs[g].filter(([k, , v0]) => v(k) && E[k] !== v0).length + (o.choixPlies?.[g] || []).filter(k => C[k] !== o.choix[k][0]).length; un(`[data-pli="${g}"]`).textContent = n ? t("plis.rempli") : t("plis.vide"); un(`[data-groupe="${g}"]`).dataset.vide = n ? "" : "1"; }
    $("sansDoute").disabled = !Object.keys(S.doutes).length;
  }
  const $s = k => un(`[data-etat="${k}"]`);
  function calculer() {
    for (const b of tous("[data-mode]")) b.setAttribute("aria-pressed", b.dataset.mode === S.mode);
    marquer();
    $("ouvrage").textContent = [lireReleve().ouvrage.nom, lireReleve().ouvrage.date.split("-").reverse().join("/")].filter(Boolean).join(", ");
    const q = un('.case[data-c="q"] .nom'); if (q && textes.champs.q_autour) q.textContent = t(S.mode === "repartie" ? "champs.q" : "champs.q_autour");
    const hors = [...(un(".case:not([hidden]) .champ.faux") ? [t("alertes.hors_limites")] : []), ...S.refus.map(k => t("communs.refus", { n: nomDe(k) }))], r = o.calculer(E, S.mode); clearTimeout(attente); prete = null;
    dernier = r; $("resume").innerHTML = (r.resume || []).map(([k, v, c]) => `<div><span>${t("resume." + k)}</span><b class="${c || ""}">${v}</b></div>`).join("");
    if (r.bloque) {
      $("verdict").innerHTML = Array.isArray(r.bloque) ? `<h2>${t("verdict.corriger")}</h2>${[...hors, ...r.bloque].map(x => `<p class="alerte">${x}</p>`).join("")}` : r.bloque;
      for (const x of tous("[data-dessin]")) x.innerHTML = `<p>${t(Array.isArray(r.bloque) ? "verdict.corriger_vue" : "verdict.inconnu_vue")}</p>`;
      for (const x of tous(".legende")) x.innerHTML = ""; return;
    }
    verdict(r, [...hors, ...r.avis]); prete = () => { prete = null; clearTimeout(attente); fourche(r); controler(r); }; attente = setTimeout(() => prete?.(), 90);
  }
  // ---- Chercher un renfort qui passe
  const hors = cles => JSON.stringify([S.mode, Object.entries(E).filter(([k]) => !cles.includes(k)), Object.entries(C).filter(([k]) => !cles.includes(k))]), pose = s => !s.vers && Object.entries(s.E).every(([k, v]) => Math.abs(E[k] - v) < 1e-9) && Object.entries(s.C).every(([k, v]) => C[k] === v);
  function renforts(taux, V) {
    if (trouve && trouve.saisie !== hors(trouve.cles)) trouve = null; if (!o.renforts || !trouve && taux <= 1 && !V.some(v => v.motifs?.includes("mur_axe"))) return "";
    const { bons, mieux } = trouve || {}, bouton = `<button type="button" class="fort" data-id="chercher">${t("chercher.bouton")}</button>`; if (!trouve) return `<div class="chercher">${bouton}<p class="aide">${t("chercher.page")}</p></div>`;
    // Carbone refusé : dire ce qui le bloque, au lieu de ne rien en dire
    const refus = textes.chercher.carbone_non && !bons.some(s => s.serie === "Carbone"), rate = refus && (trouve.rates || []).find(s => s.serie === "Carbone"), pourquoi = !refus ? "" : `<p class="alerte">${rate ? t("chercher.carbone_non", { t: pct(rate.taux), c: minus(nom({ id: rate.id })) }) + " " + (textes.chercher.raisons[rate.id] || "") : t("chercher.carbone_hors")}</p>`;
    if (!bons.length) return `<div class="chercher"><p><strong>${t("chercher.rien")}</strong></p>${mieux ? `<p>${t("chercher.mieux", { n: mieux.nom, t: pct(mieux.taux), c: minus((mieux.ou ? t("parties." + mieux.ou) + ", " : "") + minus(nom({ id: mieux.id }))) })}</p>` : ""}${pourquoi}<p>${t("chercher.page_rien")}</p></div>`;
    return `<div class="chercher"><p><strong>${t("chercher.titre")}</strong></p><ul>${bons.slice(0, trouve.max).map((s, i) => `<li><button type="button" data-essai="${i}" ${pose(s) ? "disabled" : ""}>${t(pose(s) ? "chercher.pose" : s.vers ? "chercher.ouvrir" : "chercher.poser")}</button><b>${echappe(s.nom)}</b> <span class="ok">${pct(s.taux)}</span><small>${echappe([s.nom.includes(s.serie) ? "" : s.serie, s.detail].filter(Boolean).join(" : "))}</small></li>`).join("")}</ul>${pourquoi}<p class="aide">${textes.chercher.page_note || t("chercher.note")}${Object.keys(doutesUtiles(o, S)).length ? ` ${t("chercher.doutes")}` : ""}</p></div>`;
  }
  function brancherRenforts() {
    const b = $("chercher"); if (b) b.onclick = async () => {
      const R = o.renforts(E, S.mode), saisie = hors(R.cles), tout = JSON.stringify([E, C, S.mode]), memes = () => tout === JSON.stringify([E, C, S.mode]); b.disabled = true; b.textContent = t("chercher.attente");
      const x = await parTranches(R, memes); if (x && memes()) { trouve = { ...x, max: R.max || 8, cles: R.cles, saisie }; calculer(); }
    };
    for (const x of tous("[data-essai]")) x.onclick = () => { const s = trouve.bons[x.dataset.essai];
      if (s.vers) { const { page, mode, E, C: choix } = s.vers; if (lireReleve().onglets[page] && !confirm(t("chercher.remplacer"))) return; maj(r => { r.onglets[page] = { E, mode, choix, doutes: {}, origines: {}, libres: ["Q", "plat"] }; }); location.href = textes.lien_profile; return; }
      S.avant ??= bilanNu; Object.assign(E, s.E); Object.assign(C, s.C); [...Object.keys(s.E), ...Object.keys(s.C)].forEach(libre); sansFaux(); modifie(); };
  }
  const minus = s => s && s[0].toLowerCase() + s.slice(1), mot = v => t(v.d ? "verifs_usage." + v.id[0] : "verifs." + v.id).split("|"), nom = v => mot(v)[0].trim() + (v.d ? ` : ${minus(t("verifs." + v.d).split("|")[0].trim())}` : ""), art = v => (mot(v)[1] || "").trim(), complet = v => (v.ou ? t("parties." + v.ou) + ", " : "") + minus(nom(v));
  function verdict({ V, groupes = [null], adm, unite, decimales = 1, lieu }, avis) {
    const p = V.reduce((a, b) => b.taux > a.taux ? b : a), iss = issue(V), sans = iss === "hors" || iss === "nonv", c = sans ? "juste" : classe(p.taux), non = V.filter(v => v.taux > 1), res = non.some(v => v.r), fl = non.some(v => !v.r);
    const mot = sans ? iss : !non.length ? (c === "ok" ? "ok" : "juste") : res && fl ? "non_deux" : res ? "non_resistance" : "non_fleche", bas = v => fr(Math.floor(v * 10 ** decimales + 1e-9) / 10 ** decimales, decimales), cause = id => minus(complet(V.find(v => v.id === id)));
    const adms = V.some(v => v.r && v.etat) ? `<div class="adm"><div>${t(lieu ? "verdict.admissible_ici" : "verdict.admissible")}</div><strong>—</strong><p>${t("etats.sans_charge")}</p></div>` : adm && `<div class="adm"><div>${t(lieu ? "verdict.admissible_ici" : "verdict.admissible")}</div><strong>${bas((adm.tout || adm).val)} ${unite}</strong><p>${t("verdict.limite")} : ${cause((adm.tout || adm).cause)}.</p>${adm.resistance ? `<div>${t("verdict.sans_fleche")} : ${bas(adm.resistance.val)} ${unite} (${cause(adm.resistance.cause)}).</div>` : ""}</div>`;
    const teinte = v => v.etat && v.taux <= 1 ? "juste" : classe(v.taux), ligne = v => { const d = v.u === "MPa" || !v.u ? 2 : 1; return `<div class="ligne"><b class="${teinte(v)}"><span>${pct(v.taux)}</span> <span class="issue">${v.taux > 1 ? t("verdict.ligne_non") : v.etat ? t("etats." + v.etat) : t("verdict.ligne_ok")}</span></b>${nom(v)}<div class="barre ${teinte(v)}"><i style="width:${Math.min(100, v.taux * 100)}%"></i></div><small>${fr(v.a, d)} ${t("verdict.pour")} ${fr(v.b, d)} ${v.u}${art(v) ? ` (${art(v)})` : ""}</small><small class="ecart" data-ecart="${v.id}"></small></div>`; };
    const nu = { t: p.taux, etat: sans ? iss : "", adm: adm && !V.some(v => v.r && v.etat) ? `${bas((adm.tout || adm).val)} ${unite}` : "", cause: minus(complet(p)) }, a = S.avant; bilanNu = nu; const comparer = `<div class="comparer"><h3>${t("comparer.titre")}</h3>${a ? `<table><tr><th></th><th>${t("comparer.avant")}</th><th>${t("comparer.apres")}</th></tr><tr><td>${t("comparer.taux")}</td><td class="${a.etat ? "juste" : classe(a.t)}">${pct(a.t)}${a.etat ? `, ${t("etats." + a.etat)}` : ""}</td><td class="${c}">${pct(p.taux)}${sans ? `, ${t("etats." + iss)}` : ""}</td></tr>${nu.adm || a.adm ? `<tr><td>${t("verdict.admissible")}</td><td>${echappe(a.adm) || "—"}</td><td>${nu.adm || "—"}</td></tr>` : ""}<tr><td>${t("verdict.limite_mot")}</td><td>${echappe(a.cause)}</td><td>${nu.cause}</td></tr></table><button type="button" data-avant="0">${t("comparer.oublier")}</button>` : `<p class="aide">${t("comparer.aide")}</p>`} <button type="button" data-avant="1">${t(a ? "comparer.refaire" : "comparer.garder")}</button></div>`;
    $("verdict").innerHTML = `<button type="button" class="rappel" data-id="rappel"><b class="${c}">${pct(p.taux)}</b> ${t("verdict." + mot)}</button><div class="bandeau-verdict ${c}"><h2>${t("verdict.titre")}</h2><div class="grand ${c}">${pct(p.taux)}</div> <small>${t("verdict.taux")}</small><div class="jauge" aria-hidden="true"><i style="left:${(Math.min(p.taux, 1.5) / 1.5 * 100).toFixed(1)}%"></i></div><span class="puce ${c}">${t("verdict." + mot)}</span><p class="cause">${t(non.length ? "verdict.bloque" : "verdict.limite_mot")} : ${(non.length ? non.sort((a, b) => b.taux - a.taux) : [p]).map(v => minus(complet(v))).join(" ; ")}.</p></div>${V.some(v => v.etat) ? ["hors", "nonv"].filter(e => V.some(v => v.etat === e)).map(e => `<p class="cause">${t("etats.cause_" + e)} : ${V.filter(v => v.etat === e).map(v => minus(complet(v))).join(" ; ")}.</p>`).join("") : ""}${V.manque ? `<p class="cause">${t("etats.cause_nonv")} : ${V.manque}.</p>` : ""}${renforts(p.taux, V)}<div data-id="fourche"></div><p data-id="interne"></p>${[...[...new Set(V.flatMap(v => v.motifs || []))].map(m => t("etats.motifs." + m)), ...avis].map(x => `<p class="alerte">${x}</p>`).join("")}${adms || ""}${groupes.map(g => `<h3>${g ? t("parties." + g) : t("verdict.detail")}</h3>${V.filter(v => !g || v.ou === g).map(ligne).join("")}`).join("")}${comparer}<p class="aide">${t("verdict.mise_en_garde")}</p>`;
    const ailleurs = non.filter(v => v.d || !LISIBLES.has(v.id)), zg = un("[data-hors-graphe]"); if (zg) { zg.hidden = !ailleurs.length; zg.textContent = ailleurs.length ? t("hors_graphe", { n: ailleurs.map(v => minus(complet(v).replace(/<[^>]+>/g, ""))).join(" ; ") }) : ""; }
    brancherRenforts(); $("rappel").onclick = () => $("verdict").scrollIntoView({ behavior: "smooth" });
    for (const b of tous("[data-avant]")) b.onclick = () => { S.avant = b.dataset.avant === "1" ? nu : null; modifie(); };
  }
  const poids = () => { const v = visibles(o, S); return [...(o.champs.charge || []), ...champs.filter(c => c[0] === "M")].filter(([k, u]) => /^kN/.test(u) && v(k)).map(c => c[0]); };
  function controler(r) {                                             // contrôles internes : un échec bloque la note
    r.controles = interne(r.V, E, e => o.evaluer?.(e, S.mode), o.evaluer ? poids() : [], r.interne); const non = r.controles.filter(c => !c.ok), z = $("interne"); $("imprimer").disabled = !!non.length; if (!z) return;
    z.className = non.length ? "alerte" : "aide"; z.textContent = non.length ? t("interne.echec", { n: non.map(c => t("interne." + c.id)).join(" ; ") }) : t("interne.oui", { n: r.controles.length });
  }
  function fourche(r) {                                               // le verdict à trois issues : oui, non, ou « mesurez d'abord »
    const D = doutesUtiles(o, S), z = $("fourche"); if (!z) return;
    if (!Object.keys(D).length) { z.innerHTML = `<p class="aide">${t("doutes.aucun")}</p>`; return; }
    const f = fourchette(e => o.evaluer(e, S.mode), E, D); if (!f) return;
    const c = f.chef, d = c.decisif, tiers = { probable: c.pire, improbable: c.mieux }[f.verdict], extreme = f.verdict === "sans" ? ` ${t("doutes.extreme_sans")}` : tiers === undefined ? "" : ` ${t("doutes.extreme_" + f.verdict, { t: tiers < 99 ? pct(tiers) : t("doutes.impossible") })}`, texte = f.verdict === "doute" ? `${t("doutes.mesurez")} : ${minus(nomDe(d.k))}` : t("doutes." + f.verdict), V = r.V.find(v => v.id === c.id);
    const effets = c.effets.slice(0, 4).map(e => { const m = Math.max(1.2, c.pire) , g = x => (Math.min(x, m) / m * 100).toFixed(1); return `<li>${nomDe(e.k)}<span class="plage"><i style="left:${g(e.bas)}%;width:${Math.max(1, g(e.haut) - g(e.bas))}%"></i><b style="left:${g(1)}%"></b></span><small>${pct(e.bas)} … ${pct(e.haut)}</small></li>`; }).join("");
    z.innerHTML = `<div class="fourche ${f.verdict}"><strong>${texte}</strong><p>${t("doutes.plage", { b: pct(c.bas), h: pct(c.haut), v: minus(complet(V)) })}${extreme}</p>${extreme && c.effets.length ? `<p>${t("doutes.mesurez")} : ${minus(nomDe(d.k))}. ${genre(d.k) ? t("mesures." + genre(d.k)) : t("mesures.autre")}</p>` : ""}${f.verdict === "doute" ? `<p>${genre(d.k) ? t("mesures." + genre(d.k)) : t("mesures.autre")} ${t(c.t > 1 ? "doutes.deja_non" : c.suffit ? "doutes.suffit" : "doutes.insuffisant")}</p>` : ""}${effets ? `<ul title="${t("doutes.effets")}">${effets}</ul>` : ""}${f.exclus.length ? `<p class="aide">${t("doutes.exclus", { n: f.exclus.map(nomDe).join(", ") })}</p>` : ""}</div>`;
    for (const x of tous("[data-ecart]")) { const e = f.detail[x.dataset.ecart]; x.textContent = e && e.haut - e.bas > .005 ? t("doutes.de_a", { b: pct(e.bas), h: pct(e.haut) }) : ""; }
  }
  // ---- Saisie
  const change = () => { o.surMode?.(E, S.mode); relier(lireReleve(), o, S); Object.assign(C, S.choix); modifie(); };
  const libre = k => { if (o.communs?.[k]) { S.libres.add(k); S.lies.delete(k); } S.touche = true; };
  champs.forEach(([k, , , min, max]) => $("i_" + k).addEventListener("input", ev => {
    const v = lu(ev.target.value), bon = isFinite(v) && v >= min && v <= max;
    ev.target.parentNode.classList.toggle("faux", !bon); ev.target.title = bon ? "" : `${dit(min)} … ${dit(max)}`; ev.target.setAttribute("aria-invalid", !bon);
    if (bon) { E[k] = v; libre(k); } calculer(); sauver();
  }));
  tous("[data-choix]").forEach(s => s.addEventListener("change", () => { C[s.dataset.choix] = s.value; libre(s.dataset.choix); modifie(); }));
  tous("[data-mode]").forEach(b => b.onclick = () => { S.mode = b.dataset.mode; change(); });
  tous("[data-plus]").forEach(b => b.onclick = () => { const d = un(`[data-detail="${b.dataset.plus}"]`); d.hidden = !d.hidden; b.setAttribute("aria-expanded", !d.hidden); d.closest(".case").classList.toggle("ouvert", !d.hidden); });
  tous("[data-detail]").forEach(d => {
    const k = d.dataset.detail, [, , , min, max] = bornes[k], b = [...d.querySelectorAll("[data-borne]")];
    b.forEach(x => x.addEventListener("input", () => { const v = b.map(y => lu(y.value)), vides = b.every(y => !y.value.trim()), bon = vides || v.every(y => y >= min && y <= max) && v[0] <= v[1]; b.forEach(y => y.classList.toggle("faux", !bon)); if (!bon) return; libre(k); vides ? delete S.doutes[k] : S.doutes[k] = v; calculer(); sauver(); }));
    d.querySelector("[data-origine]").addEventListener("change", ev => { libre(k); ev.target.value ? S.origines[k] = ev.target.value : delete S.origines[k]; modifie(); });
  });
  $("saisie").addEventListener("click", ev => { const k = ev.target.closest("[data-relier]")?.dataset.relier; if (!k) return; S.libres.delete(k); relier(lireReleve(), o, S); Object.assign(C, S.choix); modifie(); });
  $("proposer").onclick = () => { const v = visibles(o, S); for (const [k, , , min, max] of champs) if (genre(k) && v(k) && !S.doutes[k] && !S.lies.has(k)) { const d = proposer(genre(k), E[k], min, max); if (d) S.doutes[k] = d; } modifie(); };
  $("sansDoute").onclick = () => { for (const k of Object.keys(S.doutes)) if (!S.lies.has(k)) delete S.doutes[k]; modifie(); };
  $("saisie").onsubmit = ev => ev.preventDefault();
  $("raz").onclick = () => { if (S.touche && !confirm(t("boutons.raz_sur"))) return; maj(r => { delete r.onglets[id]; }); charger(); sansFaux(); o.remise?.(); o.surMode?.(E, S.mode); ecrire(); calculer(); };
  // Site en ligne : note en PDF par Typst ; fichier hors ligne (__SEUL__), ou si Typst échoue : impression du navigateur
  $("imprimer").onclick = async () => {
    prete?.(); if (__SEUL__) return print();
    const b = $("imprimer"), mot = b.textContent; if (b.disabled) return; b.disabled = true; b.textContent = t("note.attente");
    try {
      const { note } = await import("../note/note.js"), url = URL.createObjectURL(new Blob([await note(racine, t, dernier?.plan)], { type: "application/pdf" }));
      const a = Object.assign(document.createElement("a"), { href: url, download: `calcdiag_${racine.dataset.element}_${new Date().toISOString().slice(0, 10)}.pdf` }); document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(url), 60000);
    } catch (e) { console.error(e); print(); }
    b.disabled = false; b.textContent = mot;
  };
  for (const k of ["croquis", "calcul"]) $("v_" + k).onclick = () => vue(k);
  // Glisser la charge : le dessin porte un groupe [data-charge], r.glisser(E, depart, dx, dy) déplace la charge (dx, dy en unités du SVG)
  racine.addEventListener("pointerdown", ev => {
    const c = ev.target.closest("[data-charge]"); if (!c || !dernier?.glisser) return; ev.preventDefault();
    const boite = c.closest("[data-dessin]"), pos = e => new DOMPoint(e.clientX, e.clientY).matrixTransform(boite.querySelector("svg").getScreenCTM().inverse()), p0 = pos(ev), depart = { ...E, ...dernier.depart }, bouger = dernier.glisser; let att = 0;
    const bouge = e => { const p = pos(e); bouger(E, depart, p.x - p0.x, p.y - p0.y); S.touche = true; if (!att) att = requestAnimationFrame(() => { att = 0; ecrire(); calculer(); }); };
    const fin = () => { removeEventListener("pointermove", bouge); removeEventListener("pointerup", fin); removeEventListener("pointercancel", fin); sauver(); };
    addEventListener("pointermove", bouge); addEventListener("pointerup", fin); addEventListener("pointercancel", fin);
  });
  if (!S.touche) o.surMode?.(E, S.mode); relier(lireReleve(), o, S); Object.assign(C, S.choix); ecrire(); o.branche?.({ poser: v => { Object.assign(E, v); Object.keys(v).forEach(libre); sansFaux(); ecrire(); } }); calculer();
  return { relire() { charger(); sansFaux(); ecrire(); calculer(); }, prete: () => prete?.() };
}
// Liste des treillis soudés ADETS : remplit diamètres et espacements ; cles : [Ø porteur, espacement, Ø de l'autre sens, espacement]
export function treillis({ $, t }, panneaux, cles, apres) {
  const val = p => [p.D, p.E / 10, p.d, p.e / 10], nb = v => String(v).replace(".", ",");
  let choix = null;
  return {
    html: `<select data-id="treillis" aria-label="${t("treillis.titre")}"><option value="releve">${t("treillis.releve")}</option>${panneaux.map((p, i) => `<option value="${i}">${p.nom}${p.annee ? ` (${p.annee})` : ""} : Ø ${nb(p.D)} / ${nb(p.E / 10)} cm ; Ø ${nb(p.d)} / ${nb(p.e / 10)} cm</option>`).join("")}</select>`,
    branche: poser => { $("treillis").onchange = ev => { choix = ev.target.value; const p = panneaux[choix]; if (p) poser(Object.fromEntries(cles.map((k, i) => [k, val(p)[i]]))); apres(); }; },
    suivre: E => { const pareil = p => p && val(p).every((v, i) => Math.abs(v - E[cles[i]]) < 1e-6); if (!pareil(panneaux[choix]) && choix !== "releve") { const i = panneaux.findIndex(pareil); choix = i < 0 ? "releve" : String(i); } $("treillis").value = pareil(panneaux[choix]) ? choix : "releve"; },
    remise: () => { choix = null; },
  };
}
export const borne = (v, a, b) => Math.min(b, Math.max(a, v)), pas5 = v => Math.round(v * 20) / 20;
// État relevé sur place : alertes communes aux pièces en béton armé (rouille, fissures, flèche mesurée)
export function avisEtat(t, E, paires, fleche) {
  const l = []; for (const [k, r] of paires) if (E[r] > 0 && E[r] < E[k]) l.push(t("etat.rouille", { a: fr(E[k], 1), b: fr(E[r], 1), p: fr(100 * (1 - (E[r] / E[k]) ** 2), 0) }));
  if (E.wf > .3) l.push(t("etat.fissure", { w: fr(E.wf, 1) })); if (fleche && E.fm > fleche) l.push(t("etat.fleche", { m: fr(E.fm, 0), c: fr(fleche, 1) }));
  return l;
}
// Pieds sur une élévation : une flèche par pied ; une seule étiquette s'ils sont trop proches
export const fleches = (X, pieds, y, h, Q) => pieds.map(x => fleche(X(x), y, h)).join("") + (pieds.length > 1 && X(pieds[1]) - X(pieds[0]) < 64 ? T((X(pieds[0]) + X(pieds.at(-1))) / 2, y - h - 7, `${pieds.length} × ${fr(Q, 0)} kN`, `text-anchor="middle" ${RG}`) : pieds.map(x => T(X(x), y - h - 7, `${fr(Q, 0)} kN`, `text-anchor="middle" ${RG}`)).join(""));
// Cotes en chaîne : une cote par intervalle, texte sous la ligne si l'intervalle est court
export const chaine = (X, points, y, rappel) => points.slice(1).map((b, i) => { const a = points[i], l = X(b) - X(a), s = `${fr(b - a)} m`; return b - a < .005 ? "" : l < 60 ? coteH(X(a), X(b), y, "", rappel) + (i ? i === points.length - 2 ? T(X(b) - 5, y + 17, s, 'text-anchor="end"') : T((X(a) + X(b)) / 2, y + 17, s, 'text-anchor="middle"') : T(X(a) + 5, y + 17, s)) : coteH(X(a), X(b), y, s, rappel); }).join("");
