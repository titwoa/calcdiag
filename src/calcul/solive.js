// solive.js — onglet « Poutre, solive » de la famille Bois : bois seul, flèche mesurée, renfort moisé (U ou Kerto-S) et éclisse. Textes : textes/13-solive.md ; U : src/profils-u.json.
import { maxi } from "./moteur.js";
import { elancement, rapport } from "./reperes.js";
import { comparer, COMMERCE } from "./usages-bois.js";
import { BOULONS, CLASSES, KMOD, admissible, courbes, enK, enU, essayer, mesure, placer, proposer, regler, renfortsK, renfortsU, verifier } from "./moteur-bois.js";
import { fr, pct, classe, T, LG, RC, SVG, RG, fleche, nappe, chaine, coteH, coteV, trace, lire, tableau, borne, pas5, liste, derouleUsage } from "./commun.js";
import { premier } from "./recherche.js";
import profils from "../profils-u.json";

const NOMS = ["UPE 160", ...profils.map(p => p.nom).filter(n => n !== "UPE 160")], EPAIS = [27, 33, 39, 45, 51, 57, 63, 69, 75];
export const champs = {
  geometrie: [["L", "m", 5, .5, 12], ["e", "m", 2.5, .1, 10], ["b", "cm", 20, 3, 60], ["h", "cm", 22, 5, 100], ["la", "cm", 12, 2, 60], ["pa", "mm", 0, 0, 60]],
  bois: [["fmk", "MPa", 18, 8, 50], ["Eb", "MPa", 9000, 4000, 18000]],
  etat: [["fm", "mm", 0, 0, 300], ["qm", "kN/m²", 0, 0, 10]],
  charge: [["g", "kN/m²", 1.5, 0, 20], ["q", "kN/m²", 1.5, 0, 30], ["Q", "kN", 3, 0, 200], ["x", "m", 2.5, 0, 12], ["psi2", "", .3, 0, 1]],
  usage: [["Qk", "kN", 0, 0, 50]],
  renfort: [["tk", "mm", 45, 21, 90], ["hk", "mm", 220, 40, 1000]],
  liaison: [["sb", "cm", 40, 5, 150], ["nbout", "nb", 2, 1, 8]],
  eclisse: [["pmax", "kg", 60, 10, 500], ["pos", "%", 33, 10, 50], ["ta", "mm", 12, 5, 30], ["tp", "mm", 12, 5, 30], ["p1", "mm", 70, 30, 200]],
  fleches: [["lI", "", 300, 100, 1000], ["lF", "", 250, 100, 1000]],
};
const DEFAUT = { essence: "C24", service: "1", duree: "moyen", module: "classe", nature: "U", profilU: "UPE 160", cotes: "2", nuanceR: "S235", pose: "soulagee", appuiR: "mur", calage: "centre", vis: "14", clb: "c88", coupe: "auto", plats: "bas", nf: "auto", nw: "auto", diam: "16", cle: "c88", nuanceP: "S355", serrage: "ajuste" };
// Valeurs saisies -> données du moteur
export function entrees(E, mode, C = DEFAUT) {
  const libre = C.essence === "autre", bois = libre ? { ...CLASSES.C18, fm: E.fmk, E: E.Eb } : CLASSES[C.essence], I = { mode, L: E.L, e: E.e, b: E.b / 100, h: E.h / 100, la: E.la / 100, pa: E.pa / 1000, bois, service: +C.service - 1, duree: C.duree, g: E.g, q: E.q, Q: E.Q, Qk: E.Qk, x: borne(E.x, 0, E.L), psi2: E.psi2, lI: E.lI, lF: E.lF, Em: null, R: null };
  if (C.module === "mesure" && E.fm > 0) I.Em = Math.min(18000, mesure(I, E.fm, E.qm).E);
  const R = { nuance: C.nuanceR, pose: C.pose, appui: C.appuiR, la: E.la / 100, db: +C.vis, clb: C.clb, calage: C.calage, sb: E.sb / 100, nbout: Math.round(E.nbout), eclisse: C.coupe, pos: E.pos / 100, pmax: E.pmax, X: { plats: C.plats, nf: +C.nf || 0, nw: +C.nw || 0, d: +C.diam, cl: C.cle, nuP: C.nuanceP, ta: E.ta, tp: E.tp, p1: E.p1, serrage: C.serrage, mu: .3 } };
  if (C.nature !== "aucun") I.R = { ...R, n: +C.cotes, S: C.nature === "U" ? enU(profils.find(p => p.nom === C.profilU)) : enK(E.tk / 1000, E.hk / 1000) };
  return { I, R };
}
const nomC = c => c.slice(1, -1) + "." + c.slice(-1), ECROU = { c46: 5, c56: 5, c68: 6, c88: 8, c109: 10 }, BOIS = "#e3cfa4", BORD = 'stroke="#16202a"', ACIER = "#a9c3db";
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1, suffit = "—", fixe = null;      // fixe : nombres de boulons retenus pour les valeurs saisies ; les doutes et la charge admissible les gardent
  const groupe = (g, cache) => { const z = $("saisie")?.querySelector?.(`[data-groupe="${g}"]`); if (z) z.hidden = cache; }, nomS = S => S.genre === "U" ? S.nom : `Kerto-S ${fr(S.t * 1000, 0)} × ${fr(S.h * 1000, 0)}`, coul = S => S.genre === "U" ? ACIER : "#cfa96b";
  const erreurs = I => [...(2 * E.pa / 10 >= Math.min(E.b, E.h) - 1 ? ["cotes"] : []), ...(I.R && I.R.S.h > I.h + 1e-9 ? ["haut"] : []), ...(I.R?.S.genre === "U" && C.coupe !== "non" && C.serrage === "precontraint" && !BOULONS[C.cle][2] ? ["classe_precontrainte"] : [])].map(k => t("alertes." + k));
  const fige = I => { if (I.R?.S.genre !== "U") return I; if (!fixe) { const { nf, nw } = regler(I).R.X; fixe = { nf, nw }; } return { ...I, R: { ...I.R, X: { ...I.R.X, ...fixe } } }; };
  function elevation(I, r) {
    const W = 776, x0 = 96, k = 580 / I.L, h = Math.min(100, Math.max(30, I.h * k)), kv = h / I.h, y0 = 84, X = x => x0 + x * k, b = Math.min(I.la * k, 60), H = y0 + h + 104, S = I.R?.S, xs = r.D?.x || [], y1 = y0 + h; ech = k;
    let s = RC(X(0) - b, y0, I.L * k + 2 * b, h, `fill="${BOIS}" ${BORD} stroke-width="1.5"`);
    for (const x of [X(0) - b, X(I.L)]) s += RC(x, y1, b, 30, `fill="#8a95a0" ${BORD}`);
    if (S) {
      const hs = S.h * kv, ys = y0 + (I.R.calage === "contact" ? 0 : (h - hs) / 2), mur = I.R.appui === "mur", a = mur ? X(0) - b : X(0) + 3, l = mur ? I.L * k + 2 * b : I.L * k - 6; s += RC(a, ys, l, hs, `fill="${coul(S)}" fill-opacity=".9" ${BORD} stroke-width="1.2"`);
      if (S.genre === "U") for (const y of [ys + Math.max(2, S.tf * kv), ys + hs - Math.max(2, S.tf * kv)]) s += LG(a, y, a + l, y, 'stroke-width=".8"');
      for (const [x, haut] of r.trous_bois.tous) s += `<circle cx="${X(x)}" cy="${y0 + (haut ? r.F.haut : r.F.bas) * kv}" r="2.6" fill="#16202a"/>`;
      const lp = Math.max(16, (r.X?.long || 0) / 1000 * k);
      for (const z of xs) { s += RC(X(z) - lp / 2, ys - (r.X.deux ? 3 : 0), lp, hs + (r.X.deux ? 6 : 3), `fill="#1f4e79" fill-opacity=".85" ${BORD}`) + LG(X(z), ys - 3, X(z), ys + hs + 3, 'style="stroke:#fff" stroke-width="1.4"'); if (I.R.n > 1 && !xs.some(y => Math.abs(y - I.L + z) < .01)) s += RC(X(I.L - z) - lp / 2, ys - 3, lp, hs + 6, 'fill="none" stroke="#1f4e79" stroke-width="1.6" stroke-dasharray="5 3"'); }
    }
    const ql = I.q * I.e;
    if (mode === "repartie") s += nappe(X(0), X(I.L), y0, 30, `${fr(ql)} kN/m`);
    else { if (ql) s += nappe(X(0), X(I.L), y0, 16) + T(X(I.L) + 10, y0 - 6, `${fr(ql)} kN/m`, RG); s += `<g data-charge>` + RC(X(I.x) - 26, y0 - 68, 52, 68 + h, 'fill="#fff" fill-opacity="0"') + fleche(X(I.x), y0, 42) + T(X(I.x), y0 - 49, `${fr(I.Q, 1)} kN`, `text-anchor="middle" ${RG}`) + "</g>"; }
    s += chaine(X, xs.length ? [0, ...xs, I.L] : mode === "ponctuelle" ? [0, I.x, I.L] : [0], y1 + 46, y1 + 32) + coteV(y0, y1, X(0) - b - 22, `${fr(E.h, 0)} cm`, X(0) - b - 4) + coteH(X(0), X(I.L), y1 + 90, `L = ${fr(I.L)} m`, y1 + 32);
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutre en bois, de son renfort et de ses charges") + `<div class="legende"><span><i style="background:${BOIS};border-color:#16202a"></i>${t("legende.bois")}</span>${S ? `<span><i style="background:${coul(S)};border-color:#16202a"></i>${nomS(S)}</span>` : ""}${xs.length ? `<span><i style="background:#1f4e79"></i>${t("legende.eclisse")}</span>${I.R.n > 1 && xs.length === 1 ? `<span><i style="border:1.6px dashed #1f4e79;background:none"></i>${t("legende.autre")}</span>` : ""}` : ""}${S ? `<span>${t(r.F.deux ? "legende.boulons" : "legende.boulons_1", { h: fr(r.F.haut * 1000, 0), b: fr(r.F.bas * 1000, 0), d: C.vis, t: +C.vis + 1, s: fr(E.sb, 0) })}</span>` : ""}</div>`;
    return { z: $("elev"), X, y2: y1, W };
  }
  // La section relevée face aux sections du commerce, et l'entraxe qu'elle accepte
  function usages(I) {
    const u = k => (v => t("vues.usages." + k, v)), U = comparer(I), cm = v => fr(v * 100, 0), sec = s => `${s.b} × ${s.h} mm`, solive = I.e <= 1, p = rapport(I.L, I.h, solive ? "solive" : "poutreBois"), l = (a, b, x, c = "") => `<tr><td>${a}</td><td><b class="${c}">${b}</b></td><td>${x}</td></tr>`, coul = x => x > 1 ? "non" : "";
    const lignes = [
      l(u("rapport")(), fr(p.r, 1), u("rapport_" + p.etat)({ a: p.bas, b: p.haut, q: u(solive ? "solive" : "poutre")() })),
      l(u("releve")(), `${cm(I.b)} × ${cm(I.h)} cm`, u("taux")({ t: pct(U.nu) }), coul(U.nu)),
      l(u("proche")(), sec(U.proche), u(U.proche.dehors ? "plus_forte" : "taux")({ t: pct(U.proche.taux) }), coul(U.proche.taux)),
      l(u("suffit")(), U.suffit ? sec(U.suffit) : "—", U.suffit ? u("taux")({ t: pct(U.suffit.taux) }) : u("aucune")()),
      l(u("hauteur")({ b: cm(I.b) }), U.hauteur ? `${fr(Math.ceil(U.hauteur * 100), 0)} cm` : "—", U.hauteur ? u("hauteur_note")() : u("hauteur_aucune")()),
      l(u("emax")(), U.emax ? `${fr(Math.floor(U.emax * 100) / 100)} m` : "—", U.emax ? u(U.emax < I.e ? "emax_moins" : "emax_plus")({ e: fr(I.e) }) : u("emax_aucun")(), U.emax && U.emax >= I.e ? "" : "non")];
    const dims = [...new Set(COMMERCE.map(s => s.b))].map(b => `<tr><td><b>${b}</b></td><td>${COMMERCE.filter(s => s.b === b).map(s => s.h).join(", ")}</td></tr>`).join(""); suffit = U.suffit ? sec(U.suffit) : u("aucun")();
    $("usages").innerHTML = `<table class="tableau"><tbody>${lignes.join("")}</tbody></table>${solive ? `<h4>${u("entraxes")()}</h4><table class="tableau"><thead><tr><th>${u("entraxe")()}</th>${U.entraxes.map(x => `<th>${cm(x.e)} cm</th>`).join("")}</tr></thead><tbody><tr><td>${u("taux_nom")()}</td>${U.entraxes.map(x => `<td><b class="${coul(x.taux)}">${pct(x.taux)}</b></td>`).join("")}</tr></tbody></table>` : ""}<h4>${u("liste")()}</h4><table class="tableau dims"><thead><tr><th>${u("largeur")()}</th><th>${u("hauteurs")()}</th></tr></thead><tbody>${dims}</tbody></table><p class="aide">${u("note")()}${I.Qk > 0 || I.mode !== "repartie" ? "" : " " + u("sans_qk")()}</p>`;
  }
  const contourU = (S, x, y, k, s) => { const X = v => x + s * v * k, Y = v => y + v * k, a = S.r * k, o = s > 0 ? 1 : 0; return `M${X(0)} ${Y(0)}H${X(S.b)}V${Y(S.tf)}H${X(S.tw + S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw)} ${Y(S.tf + S.r)}V${Y(S.h - S.tf - S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw + S.r)} ${Y(S.h - S.tf)}H${X(S.b)}V${Y(S.h)}H${X(0)}Z`; };
  function coupe(I, r) {
    const S = I.R?.S, n = I.R?.n || 0, ls = S ? (S.genre === "U" ? S.b : S.t) : 0, W = 400, k = Math.min(230 / (I.b + 2 * ls), 230 / I.h), x0 = W / 2 + 14, y0 = 34, X = x => x0 + x * k, Y = z => y0 + z * k, H = Y(I.h) + 62;
    let s = RC(X(-I.b / 2), Y(0), I.b * k, I.h * k, `fill="${BOIS}" ${BORD} stroke-width="1.6"`); if (I.pa) s += RC(X(-r.b / 2), Y(I.pa), r.b * k, r.h * k, 'fill="none" stroke="#2b6cb0" stroke-dasharray="5 3"');
    if (S) { const ys = I.R.calage === "contact" ? 0 : (I.h - S.h) / 2, cotes = n > 1 ? [-1, 1] : [1]; for (const c of cotes) s += S.genre === "U" ? `<path d="${contourU(S, X(c * I.b / 2), Y(ys), k, c)}" fill="${ACIER}" ${BORD} stroke-width="1.4"/>` : RC(c > 0 ? X(I.b / 2) : X(-I.b / 2 - S.t), Y(ys), S.t * k, S.h * k, `fill="${coul(S)}" ${BORD} stroke-width="1.4"`);
      const g = n > 1 ? X(-I.b / 2 - (S.genre === "U" ? S.tw : S.t)) - 9 : X(-I.b / 2) - 9, d = X(I.b / 2 + (S.genre === "U" ? S.tw : S.t)) + 9; for (const [ya, o] of r.F.deux ? [[r.F.haut, ""], [r.F.bas, ' opacity=".4"']] : [[r.F.haut, ""]]) s += `<g${o}>` + LG(g, Y(ya), d, Y(ya), 'stroke-width="3"') + RC(g - 1, Y(ya) - 7, 5, 14, 'fill="#16202a"') + RC(d - 4, Y(ya) - 7, 5, 14, 'fill="#16202a"') + "</g>"; if (Math.abs(S.h - I.h) > .001) s += coteV(Y(ys), Y(ys + S.h), X(I.b / 2 + ls) + 26, fr(S.h * 1000, 0), X(I.b / 2 + ls) + 4); }
    const g0 = X(-I.b / 2 - (n > 1 ? ls : 0)); s += coteV(Y(0), Y(I.h), g0 - 24, `h = ${fr(I.h * 1000, 0)}`, g0 - 4) + coteH(X(-I.b / 2), X(I.b / 2), Y(I.h) + 28, `b = ${fr(I.b * 1000, 0)}`, Y(I.h) + 5);
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la poutre et de ses renforts") + `<div class="legende"><span>${S ? t("vues.coupe.nom", { n: n > 1 ? "2 " + nomS(S) : nomS(S), m: fr(n * S.m, 1) }) : t("vues.coupe.nu")}</span></div>`;
  }
  function partage(r) {
    const v = (k, o) => t("vues.partage." + k, o), W = 400, l = (y, n, p) => T(14, y - 7, n) + RC(14, y, 372 * (1 - p), 26, `fill="${BOIS}" ${BORD} stroke-width=".8"`) + RC(14 + 372 * (1 - p), y, 372 * p, 26, `fill="${r.S ? coul(r.S) : ACIER}" ${BORD} stroke-width=".8"`) + (p < .88 ? T(24, y + 18, `${v("bois")} ${fr(100 * (1 - p), 0)} %`) : "") + (p > .12 ? T(376, y + 18, `${v("renfort")} ${fr(100 * p, 0)} %`, 'text-anchor="end"') : "");
    $("partage").innerHTML = SVG(W, 132, l(26, v("debut"), r.ri) + l(88, v("fin"), r.rf), "Part de charge du bois et du renfort") + `<p class="aide">${v(!r.S ? "nu" : r.S.genre === "U" ? "acier" : "kerto")}</p>`;
  }
  function fleches(I, r) {
    const v = (k, o) => t("vues.mesure." + k, o), z = mesure(I, E.fm, E.qm), l = [["debut", z.debut, "#d8c08c"], ["long", z.long, "#b8995a"], ...(E.fm ? [["mesuree", E.fm, "#2b6cb0"]] : []), ...(r.S ? [["renforcee", r.fin, "#1f4e79"]] : [])], m = Math.max(...l.map(x => x[1]), r.limF) * 1.12, W = 760, x0 = 268, k = 400 / m, H = l.length * 36 + 26;
    const s = l.map(([n, x, c], i) => T(x0 - 10, 27 + i * 36, v(n), 'text-anchor="end"') + RC(x0, 10 + i * 36, x * k, 25, `fill="${c}" fill-opacity=".85"`) + T(x0 + x * k + 7, 27 + i * 36, `${fr(x, 1)} mm`, 'font-weight="700" stroke="#fff" stroke-width="4" paint-order="stroke"')).join("") + LG(x0 + r.limF * k, 2, x0 + r.limF * k, H - 18, 'stroke-dasharray="6 4" stroke-width="1.3"') + T(x0 + r.limF * k, H - 4, `L / ${fr(I.lF, 0)} = ${fr(r.limF, 1)} mm`, 'text-anchor="middle"');
    $("mesure").innerHTML = SVG(W, H, s, "Flèche calculée et flèche mesurée") + `<p class="aide">${v(z.etat, { m: fr(E.fm, 0), a: fr(z.debut, 1), b: fr(z.long, 1), e: z.E ? fr(Math.round(z.E / 100) * 100, 0) : "" })}</p>`;
    return z;
  }
  const vide = r => t("vues.joint." + (!r.S ? "sans" : r.S.genre === "K" ? "kerto" : "entier"), { p: r.D ? fr(r.D.P, 0) : "", m: fr(E.pmax, 0) }), colonnes = (P, n, p) => Array.from({ length: n }, (_, i) => P.e1 + 2.5 + i * p);
  const noms = P => ({ nf: P.nf, nw: P.nw, d: C.diam, cl: nomC(C.cle), ec: ECROU[C.cle], d0: P.d0, l: fr(P.long, 0), hp: fr(P.hp, 0), ta: fr(E.ta, 0), tp: fr(E.tp, 0), b: fr(I0.S.b * 1000, 0), nu: C.nuanceP, m: fr(P.masse, 1) }); let I0;
  function dessinEclisse(I, r) {
    const P = r.X, S = r.S, v = (k, o) => t("vues.joint." + k, o); I0 = r; if (!P) { $("joint").innerHTML = `<p class="aide">${vide(r)}</p>`; return; }
    const W = 760, h = S.h * 1000, b = S.b * 1000, dem = P.long / 2 + 45, k = Math.min(500 / (2 * dem), 190 / h), xc = 270, y0 = 74, X = x => xc + x * k, Y = z => y0 + z * k, tf = S.tf * 1000, tw = S.tw * 1000, { ta } = E, tp = E.tp, D = +C.diam, axe = b - P.ef;
    const rond = (x, y) => `<circle cx="${X(x)}" cy="${Y(y)}" r="${Math.max(3.5, D / 2 * k)}" fill="#fff" stroke="#16202a" stroke-width="1.5"/>` + LG(X(x) - 3, Y(y), X(x) + 3, Y(y)) + LG(X(x), Y(y) - 3, X(x), Y(y) + 3);
    let s = ""; for (const c of [-1, 1]) { const g = c < 0 ? X(-dem) : X(2.5), l = (dem - 2.5) * k; s += RC(g, Y(0), l, h * k, `fill="#d3e0ec" ${BORD} stroke-width="1.3"`); for (const y of [0, h - tf]) s += RC(g, Y(y), l, tf * k, `fill="${ACIER}" ${BORD} stroke-width=".8"`); }
    s += RC(X(-P.long / 2), Y((h - P.hp) / 2), P.long * k, P.hp * k, `fill="#7fa6c9" fill-opacity=".92" ${BORD} stroke-width="1.3"`) + LG(X(0), Y(0), X(0), Y(h), 'stroke-dasharray="4 3"');
    for (const c of [-1, 1]) for (const x of colonnes(P, P.nc, P.pw)) for (const y of [-1, 1]) s += rond(c * x, h / 2 + y * P.p2 / 2);
    const vis = (x, a, z) => LG(x, a, x, z, 'stroke-width="3.5"') + RC(x - 7, a, 14, 4.5, 'fill="#16202a"') + RC(x - 7, z - 4.5, 14, 4.5, 'fill="#16202a"'), ep = Math.max(4, tp * k);
    for (const y of P.deux ? [-1, 1] : [1]) { s += RC(X(-P.long / 2), y > 0 ? Y(h) : Y(0) - ep, P.long * k, ep, `fill="#1f4e79" ${BORD}`); for (const c of [-1, 1]) for (const x of colonnes(P, P.nf, P.p1)) s += y > 0 ? vis(X(c * x), Y(h - tf) - 5, Y(h) + ep + 5) : vis(X(c * x), Y(0) - ep - 5, Y(tf) + 5); }
    s += coteH(X(-P.long / 2), X(P.long / 2), Y(h) + 40, `${fr(P.long, 0)} mm`, Y(h) + ep + 8);
    // Coupe au droit d'un boulon : le bois est à gauche, contre le dos du U
    const xa = 610, U = x => xa + x * k, bo = (x1, y1, x2, y2) => LG(x1, y1, x2, y2, 'stroke-width="3"'); s += RC(xa - 26, Y(I.R.calage === "contact" ? 0 : -14 / k), 26, h * k + (I.R.calage === "contact" ? 16 : 28), `fill="${BOIS}"`) + `<path d="${contourU({ b, tw, tf, r: S.r * 1000, h }, U(0), Y(0), k, 1)}" fill="${ACIER}" ${BORD} stroke-width="1.3"/>` + RC(U(tw), Y((h - P.hp) / 2), Math.max(4, ta * k), P.hp * k, `fill="#7fa6c9" ${BORD}`) + RC(U(0), Y(h), b * k, ep, `fill="#1f4e79" ${BORD}`) + (P.deux ? RC(U(0), Y(0) - ep, b * k, ep, `fill="#1f4e79" ${BORD}`) : "");
    for (const y of [-1, 1]) s += bo(U(0) - 5, Y(h / 2 + y * P.p2 / 2), U(tw + ta) + 8, Y(h / 2 + y * P.p2 / 2)); s += bo(U(axe), Y(h - tf) - 7, U(axe), Y(h) + ep + 6) + (P.deux ? bo(U(axe), Y(0) - ep - 6, U(axe), Y(tf) + 7) : "") + coteH(U(0), U(b), Y(h) + 40, fr(b, 0), Y(h) + ep + 8);
    s += T(14, 20, v("effort", { z: fr(P.z), m: fr(P.M, 1), v: fr(P.V, 1) }), 'font-weight="700"') + T(14, 38, v(P.deux ? "deux" : "bas", { n: fr(P.N, 1), a: fr(P.Ma / 1000, 1) }));
    $("joint").innerHTML = SVG(W, Y(h) + 56, s, "Éclisse du U : vue de côté et coupe") + `<p class="aide">${v("legende", noms(P))}</p>`;
  }
  // Plan de perçage : plat d'âme, puis plat d'aile, chacun avec ses chaînes de cotes
  function percage(I, r) {
    const P = r.X, v = (k, o) => t("vues.percage." + k, o); I0 = r; if (!P) { $("percage").innerHTML = `<p class="aide">${vide(r)}</p>`; return; }
    const W = 760, b = r.S.b * 1000, h = r.S.h * 1000, k = Math.min(600 / P.long, 170 / P.hp), x0 = 400 - P.long * k / 2, X = x => x0 + (x + P.long / 2) * k, nE = r.D.x.length * r.n, R = Math.max(3.2, P.d0 / 2 * k), n1 = v => fr(v, v % 1 ? 1 : 0), q = noms(P);
    const plat = (y0, H, cols, rangs, coul, titre) => {
      const Y = y => y0 + y * k, y1 = Y(H), xs = [...cols.map(x => -x).reverse(), ...cols], pts = [-P.long / 2, ...xs, P.long / 2]; let s = T(X(-P.long / 2), y0 - 12, titre, 'font-weight="700"') + RC(X(-P.long / 2), y0, P.long * k, H * k, `fill="${coul}" fill-opacity=".45" ${BORD} stroke-width="1.4"`) + LG(X(0), y0 - 6, X(0), y1 + 6, 'stroke-dasharray="8 3 2 3"');
      for (const y of rangs) { s += LG(X(-P.long / 2), Y(y), X(P.long / 2), Y(y), 'stroke-width=".5" stroke-dasharray="8 3 2 3"'); for (const x of xs) s += LG(X(x), Y(y) - R - 4, X(x), Y(y) + R + 4, 'stroke-width=".6"') + `<circle cx="${X(x)}" cy="${Y(y)}" r="${R}" fill="#fff" stroke="#16202a" stroke-width="1.4"/>`; }
      for (let i = 1; i < pts.length; i++) { const d = pts[i] - pts[i - 1], serre = d * k < 26 && i % 2; s += coteH(X(pts[i - 1]), X(pts[i]), y1 + 26, "", y1 + 5) + T((X(pts[i - 1]) + X(pts[i])) / 2, y1 + (serre ? 42 : 21), n1(d), 'text-anchor="middle"'); }
      s += coteH(X(-P.long / 2), X(P.long / 2), y1 + 58, `${n1(P.long)} mm`, y1 + 30); const ys = [0, ...rangs, H]; for (let i = 1; i < ys.length; i++) s += coteV(Y(ys[i - 1]), Y(ys[i]), X(-P.long / 2) - 20, n1(ys[i] - ys[i - 1]), X(-P.long / 2) - 4);
      return [s + coteV(y0, y1, X(-P.long / 2) - 48, n1(H), X(-P.long / 2) - 24), y1 + 74];
    };
    const [s1, y1] = plat(34, P.hp, colonnes(P, P.nc, P.pw), [P.e2, P.hp - P.e2], "#7fa6c9", v("ame", { ...q, n: nE, t: 2 * P.nw })), [s2, y2] = plat(y1 + 26, b, colonnes(P, P.nf, P.p1), [b - P.ef], "#1f4e79", v("aile", { ...q, n: nE * (P.deux ? 2 : 1), t: 2 * P.nf }));
    $("percage").innerHTML = SVG(W, y2, s1 + s2, "Plan de perçage des plats d'éclisse") + `<p class="aide">${v("u", { ...q, a: n1((h - P.p2) / 2), p: n1(P.p2), e: n1(b - P.ef), x: n1(P.e1), j: 5 })}</p><p class="aide">${v("total", { ...q, n: nE, t: nE * 2 * (P.nw + P.nf * (P.deux ? 2 : 1)) })}</p>`;
  }
  function places(I, r) {
    const v = (k, o) => t("vues.places." + k, o); if (!r.S || r.S.genre !== "U") { $("places").innerHTML = `<p class="aide">${v("sans")}</p>`; return; }
    const Z = placer(I, [.2, .25, 1 / 3, .5], [3, 4, 6]), noms = ["p5", "p4", "p3", "p2"];
    $("places").innerHTML = `<div class="table-large"><table class="grandeurs"><tr><th>${v("place")}</th><th>${v("part")}</th>${[3, 4, 6].map((n, i) => `<th>${n} + ${Z[0].l[i].nw} ${v("boulons")}</th>`).join("")}</tr>${Z.map((z, i) => `<tr><td>${v(noms[i])}</td><td>${fr(100 * z.part, 0)} %</td>${z.l.map(x => `<td class="${classe(x.taux) === "non" ? "nok" : "ok"}">${pct(x.taux)}</td>`).join("")}</tr>`).join("")}</table></div><p class="aide">${v(I.R.n > 1 ? "note2" : "note")}</p>`;
  }
  function choix(I, R, r) {
    const v = (k, o) => t("vues.choix." + k, o), Z = proposer({ ...I, R: null }, { ...R, eclisse: C.coupe === "oui" ? "auto" : C.coupe }, profils, EPAIS, E.h / 100), m = maxi(r.V.map(x => x.taux)), M = (m, p, n) => `<td>${fr(m, 0)} kg/m</td><td>${p} × ${fr(n, 0)} kg</td>`, ici = I.R ? `<tr><td><b>${v("releve")}</b></td><td><b>${I.R.n} ${nomS(r.S)}</b></td>${M(r.S.m * r.n, r.D.n * r.n, r.D.poids)}<td>${r.X ? `${r.X.nf} + ${r.X.nw}` : "—"}</td><td class="${classe(m) === "non" ? "nok" : "ok"}">${pct(m)}</td></tr>` : "";
    $("choix").innerHTML = `<div class="table-large"><table class="grandeurs"><tr>${["serie", "renfort", "masse", "pieces", "boulons", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${ici}${Z.map(z => `<tr><td>${z.serie}, ${v(z.n > 1 ? "deux" : "un")}</td>${z.S ? `<td>${z.n} ${nomS(z.S)}</td>${M(z.m, z.pieces, z.poids)}<td>${z.nf ? `${z.nf} + ${z.nw}` : "—"}</td><td class="ok">${pct(z.taux)}</td>` : `<td colspan="5">${v("aucun")}</td>`}</tr>`).join("")}</table></div><p class="aide">${v("note")}</p>`;
  }
  function deroule(I, r, z) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v), f0 = v => fr(v, 0), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), S = r.S, B = I.bois, P = r.X, acier = S?.genre === "U", km = r.km;
    h3(c("t1"));
    li("poids", "ρ<sub>m</sub> b h", `${f0(B.rm)} kg/m³ × ${f1(E.b)} × ${f1(E.h)} cm`, `${f2(r.pp)} kN/m`);
    li("permanente", "g e + poids propre", `${f2(I.g)} × ${f2(I.e)} + ${f2(r.pp)}`, `${f2(r.g)} kN/m`);
    li("moment", "M<sub>Ed</sub>, avec 1,35 g + 1,5 q", mode === "ponctuelle" ? `et 1,5 × ${f1(I.Q)} kN à ${f2(r.x)} m` : `${f2(r.C.u + r.C.du)} × ${f2(I.L)}² / 8`, `${f1(r.MEd)} kN·m`);
    h3(c("t2"));
    li("kmod", "k<sub>mod</sub> (tableau 3.1)", `${t("listes.duree.v_" + C.duree)} ; ${t("listes.service.v_" + C.service)}`, f2(km));
    li("rigidite_bois", "E I", `${f0(r.E)} MPa × ${f0(r.Iw * 1e8)} cm⁴`, `${f0(r.Ew)} kN·m²`);
    if (S) { li("rigidite_renfort", acier ? "E<sub>s</sub> I<sub>y</sub>" : "E<sub>k</sub> I", `${r.n} × ${acier ? "210 000" : "13 800"} MPa × ${f0(S.I * 1e8)} cm⁴`, `${f0(r.Er)} kN·m²`); li("part_debut", "E<sub>r</sub> I<sub>r</sub> / Σ E I", `${f0(r.Er)} / ${f0(r.Er + r.Ew)}`, `${f0(100 * r.ri)} %`); li("part_fin", "bois divisé par 1 + k<sub>def</sub> (2.3.2.2)", `k<sub>def</sub> = ${f2(r.kd)}`, `${f0(100 * r.rf)} %`); }
    h3(c("t3"));
    li("flexion", "M / W ≤ k<sub>mod</sub> k<sub>h</sub> f<sub>m,k</sub> / γ<sub>M</sub>", `${f1(r.bM.a * r.W * 1000)} kN·m / ${f0(r.W * 1e6)} cm³ = ${f1(r.bM.a)} MPa ; ${f2(r.bM.k)} × ${f2(r.kh)} × ${f0(B.fm)} / 1,3 = ${f1(r.bM.b)} MPa`, tx("bM"));
    li("cisaillement", "1,5 V / (0,67 b h) ≤ k<sub>mod</sub> f<sub>v,k</sub> / γ<sub>M</sub>", `${f1(r.bV.v)} kN ; ${f2(r.bV.a)} / ${f2(r.bV.b)} MPa`, tx("bV"));
    li("appui", "V / (b l<sub>ef</sub>) ≤ k<sub>mod</sub> f<sub>c,90,k</sub> / γ<sub>M</sub>", `l<sub>ef</sub> = ${f1(r.lef * 100)} cm ; ${f2(r.bR.a)} / ${f2(r.bR.b)} MPa`, tx("bR"));
    if (S) {
      h3(c("t4"));
      li("renfort_flexion", acier ? "M / (W<sub>el,y</sub> f<sub>y</sub>)" : "M / (W k<sub>mod</sub> k<sub>h</sub> f<sub>m,k</sub> / 1,2)", `${f1(r.Mr)} / ${f1(r.MrRd)} kN·m`, tx("rM")); li("renfort_tranchant", acier ? "V / (A<sub>vz</sub> f<sub>y</sub> / √3)" : "1,5 V / (b h k<sub>mod</sub> f<sub>v,k</sub> / 1,2)", `${f1(r.Vr)} / ${f1(r.VrRd)} kN`, tx("rV"));
      h3(c("t5"));
      li("boulon_resistance", "k<sub>mod</sub> F<sub>v,Rk</sub> / 1,3 (8.2)", `F<sub>v,Rk</sub> = ${f2(r.FRk)} kN par plan, M${C.vis} classe ${nomC(C.clb)}`, `${f2(r.FRd)} kN`); li("boulon", "charge transmise × espacement", `${f2(r.pr)} kN/m × ${f2(r.sbe)} m${r.C.P ? ` + ${f1(r.rf * r.C.P / r.n)} / 2` : ""} = ${f2(r.FB)} kN`, tx("lB"));
      if (r.Fe && I.R.appui !== "mur") li("bouts", "V du renfort / nombre de boulons", `${f1(r.Vr)} / ${I.R.nbout} = ${f2(r.Fe)} kN`, tx("lE")); li("fendage", "F<sub>90,Rk</sub> = 14 b √(h<sub>e</sub> / (1 − h<sub>e</sub>/h)) (8.4)", `h<sub>e</sub> = ${f1(r.he * r.h * 100)} cm ; ${f2(r.F9)} / ${f2(r.F90)} kN`, tx("lF"));
      li("distances", "4 d, au bord chargé (tableau 8.4)", `files à ${f0(r.F.haut * 1000)}${r.F.deux ? ` et ${f0(r.F.bas * 1000)}` : ""} mm du dessus ; ${f0(r.F.min * 1000)} pour ${f0(r.F.reel * 1000)} mm`, tx("lD")); h3(c("t6")); li("masse", "masse × longueur", `${f1(S.m)} kg/m × ${f2(r.D.lr)} m = ${f0(r.D.P)} kg`, `${r.D.n} × ${f0(r.D.poids)} kg`);
      if (P) {
        li("moment_eclisse", "M du U, au bord de l'éclisse", `éclisse à ${f2(P.z)} m ; V = ${f1(P.V)} kN`, `${f1(P.M)} kN·m`);
        li("section_plats", "I<sub>net</sub>, trous déduits", `âme ${f0(P.hp)} × ${f0(E.ta)}, aile${P.deux ? "s" : ""} ${f0(S.b * 1000)} × ${f0(E.tp)} mm`, `${f0(P.I / 1e4)} cm⁴`); li("plat", "M y / I<sub>net</sub> ≤ f<sub>y</sub>", `${f0(P.sig)} / ${f0(P.fp)} MPa`, tx("xP")); li("plat_tranchant", "V ≤ A<sub>net</sub> f<sub>y</sub> / (1,5 √3)", `${f1(P.V)} / ${f1(P.VaRd)} kN`, tx("xV"));
        li("effort_aile", "contrainte moyenne × section nette", `sous l'aile basse${P.deux ? " et sur l'aile haute" : ", rendu par l'âme"}`, `${f1(P.N)} kN`); li("boulon_eclisse", "N / n ≤ min (F<sub>v,Rd</sub> ; F<sub>b,Rd</sub>)", `${f1(P.N)} / ${P.nf} = ${f1(P.F)}, pour ${f1(P.Fvf)} et ${f1(P.Fb)} kN`, tx("xB"));
        li("moment_groupe", "M<sub>âme</sub> + V a", `${f1(P.Ma / 1000)} + ${f1(P.V)} × ${f0(P.a)} mm`, `${f1(P.Mg / 1000)} kN·m`); li("boulon_ame", "√((N / n + M z / Σr²)² + (V / n + M x / Σr²)²)", `Σr² = ${f0(P.J / 100)} cm² ; ${f1(P.Fa)} / ${f1(P.FaRd)} kN`, tx("xW"));
        li("section_nette", "M / (W<sub>net</sub> f<sub>y</sub>), trous déduits", `${f1(P.M)} / ${f1(P.MnRd)} kN·m`, tx("xN")); if (P.Fs < Infinity) li("glissement", "μ 0,7 f<sub>ub</sub> A<sub>s</sub> / 1,1 (3.9)", `${f1(P.glisse)} / ${f1(P.Fs)} kN, en service`, tx("xS"));
      }
    }
    h3(c(S ? "t7" : "t4b")); li("fleche_debut", "sous g + q, dès la mise en charge", `${f1(r.inst)} / ${f1(r.limI)} mm (L / ${f0(I.lI)})`, tx("wI")); li("fleche_finale", "fluage du bois compris, avec ψ<sub>2</sub> q", `${f1(r.fin)} / ${f1(r.limF)} mm (L / ${f0(I.lF)})`, tx("wF"));
    if (z.E) li("module", "E × flèche calculée / flèche mesurée", `${f0(I.bois.E)} × ${f1(z.long)} / ${f0(E.fm)}`, `${f0(z.E)} MPa`);
    derouleUsage(t, { h3, li }, r.V, null, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q", "psi2"], ponctuelle: ["g", "q", "Q", "x", "psi2"] }, plies: ["fleches", "usage"], communs: { Qk: "Qk" }, genres: { Qk: "charge", L: "portee", g: "charge", q: "charge", Q: "charge" },
    choix: { essence: ["C24", "C18", "D24", "autre"], service: ["1", "2", "3"], duree: ["moyen", "long", "court"], module: ["classe", "mesure"], nature: ["U", "K", "aucun"], profilU: NOMS, cotes: ["2", "1"], nuanceR: ["S235", "S275", "S355"], pose: ["soulagee", "charge"], appuiR: ["mur", "poutre"], calage: ["centre", "contact"], vis: ["14", "16", "18", "20"], clb: ["c88", "c109", "c68", "c56", "c46"], coupe: ["auto", "oui", "non"], plats: ["bas", "deux"], nf: ["auto", "3", "4", "5", "6"], nw: ["auto", "4", "6", "8", "10", "12"], diam: ["16", "14", "18", "20"], cle: ["c88", "c109", "c68", "c56", "c46"], nuanceP: ["S355", "S235", "S275"], serrage: ["ajuste", "precontraint", "jeu"] },
    caches: (E, m, C) => [...(m === "repartie" ? [] : ["Qk"]), ...(C.essence === "autre" ? [] : ["fmk", "Eb"]), ...(C.nature === "K" ? [] : ["tk", "hk"]), ...(C.nature === "U" ? [] : ["profilU", "nuanceR"]), ...(C.nature === "aucun" ? ["cotes", "pose", "appuiR", "calage", "vis", "clb", "sb", "nbout"] : C.appuiR === "mur" ? ["nbout"] : []), ...(C.nature === "U" ? [] : ["coupe", "pmax", "pos", "plats", "nf", "nw", "diam", "cle", "nuanceP", "ta", "tp", "p1", "serrage"]), ...(C.coupe === "non" ? ["pos", "plats", "nf", "nw", "diam", "cle", "nuanceP", "ta", "tp", "p1", "serrage"] : [])],
    aides: { bois: liste(t, "essence", ["C18", "C24", "D24", "autre"]) + liste(t, "service", ["1", "2", "3"]) + liste(t, "duree", ["court", "moyen", "long"]), etat: liste(t, "module", ["classe", "mesure"]), renfort: liste(t, "nature", ["aucun", "U", "K"]) + `<label class="choix large" data-c="profilU"><span class="nom">${t("listes.profilU.titre")}</span><select data-choix="profilU">${["UPE", "UPN"].map(s => `<optgroup label="${s}">${profils.filter(p => p.nom.startsWith(s)).map(p => `<option value="${p.nom}">${p.nom}, ${fr(p.G, 1)} kg/m</option>`).join("")}</optgroup>`).join("")}</select></label>` + liste(t, "cotes", ["1", "2"], 1) + liste(t, "nuanceR", ["S235", "S275", "S355"], 1) + liste(t, "pose", ["soulagee", "charge"]) + liste(t, "appuiR", ["mur", "poutre"]) + liste(t, "calage", ["centre", "contact"]), liaison: liste(t, "vis", ["14", "16", "18", "20"], 1) + liste(t, "clb", ["c46", "c56", "c68", "c88", "c109"]), eclisse: liste(t, "coupe", ["auto", "oui", "non"]) + liste(t, "plats", ["bas", "deux"]) + liste(t, "nf", ["auto", "3", "4", "5", "6"], 1) + liste(t, "nw", ["auto", "4", "6", "8", "10", "12"], 1) + liste(t, "diam", ["14", "16", "18", "20"], 1) + liste(t, "cle", ["c46", "c56", "c68", "c88", "c109"]) + liste(t, "nuanceP", ["S235", "S275", "S355"], 1) + liste(t, "serrage", ["ajuste", "precontraint", "jeu"]) },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const { I } = entrees(E, mode, C), non = erreurs(I).length; [E, mode] = g; return non ? null : verifier(fige(I)).V; },
    // Renfort moisé : U ou Kerto, d'un côté ou des deux ; pour un U coupé, l'éclisse peut changer de place ou recevoir des plats des deux côtés. Pose, bouts, boulons et poids admis par pièce : ceux de la saisie
    renforts(E_, mode_) {
      const { I, R } = entrees(E_, mode_, C), { coupe, plats } = C, J = { ...I, R: null }, places = [...new Set([E_.pos, 25, 20])];
      const variantes = coupe === "non" ? [{ pos: E_.pos, plats }] : [plats, ...(plats === "deux" ? [] : ["deux"])].flatMap(p => places.map(pos => ({ pos, plats: p }))), croiser = (l, n) => l.flatMap(S => (S.genre === "U" ? variantes : [{ pos: E_.pos, plats }]).map(v => ({ S, n, v })));
      const memo = new Map(), essai = x => { if (!memo.has(x)) memo.set(x, essayer(J, { ...R, pos: x.v.pos / 100, X: { ...R.X, plats: x.v.plats } }, x.S, x.n)); return memo.get(x); };
      const dire = x => { const { S, n, v } = x, r = essai(x), cotes = t(n > 1 ? "chercher.deux_cotes" : "chercher.un_cote"), U = S.genre === "U"; return { nom: `${n > 1 ? "2 " : ""}${nomS(S)}, ${cotes}`, detail: r.poids ? [t(r.pieces > 1 ? "chercher.pieces" : "chercher.piece", { n: r.pieces, p: fr(r.poids, 0) }), ...(r.nf ? [t("chercher.eclisse", { f: r.nf, w: r.nw, p: fr(v.pos, 0) }) + (v.plats === "deux" ? t("chercher.plats") : "")] : [])].join(" ; ") : "", poids: n * S.m, rang: 2 - n, E: U ? { pos: v.pos } : { tk: Math.round(S.t * 1000), hk: Math.round(S.h * 1000) }, C: U ? { nature: "U", profilU: S.nom, cotes: String(n), plats: v.plats } : { nature: "K", cotes: String(n) } }; };
      return { cles: ["tk", "hk", "pos", "nature", "profilU", "cotes", "plats"], essais: [2, 1].flatMap(n => [...["UPE", "UPN"].map(s => premier(croiser(renfortsU(I, profils, s), n), x => essai(x).V, dire, s)), premier(croiser(renfortsK(I, EPAIS, E_.h / 100), n), x => essai(x).V, dire, "Kerto-S")]) };
    },
    calculer(E_, mode_) {
      E = E_; mode = mode_; groupe("liaison", C.nature === "aucun"); groupe("eclisse", C.nature !== "U"); const { I: Is, R } = entrees(E, mode, C), l = erreurs(Is), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      fixe = null; const I = fige(Is), r = verifier(I), nu = verifier({ ...I, R: null }), regle = elevation(I, r); coupe(I, r); usages(I); partage(r); const z = fleches(I, r); dessinEclisse(I, r); percage(I, r); places(I, r); choix(I, R, r); deroule(I, r, z);
      // Trois graphiques à la même échelle : la poutre d'origine sans renfort, puis la part du bois et celle d'un renfort dans la poutre renforcée
      const I0 = { ...I, R: null }, K = courbes(I, r), K0 = courbes(I0, nu), haut = l => Math.max(...l.flat().map(Math.abs)), ech = { M: haut([K0.Mw, K.Mw]), V: haut([K0.Vw, K.Vw]), w: haut([nu.wf, r.wf]) }, u = k => t("vues.efforts." + k, { n: r.n > 1 ? t("vues.efforts.deux") : t("vues.efforts.un"), s: r.S ? nomS(r.S) : "" });
      const graphe = (id, M, V, x, MR, VR, titre, fond, croquis) => { $(id).innerHTML = trace(I.L, M, V, x.wf, MR, VR, x.limF, "kN·m", "kN", 0, { titre, fond, ech }); lire($(id), I.L, M, V, x.wf, "kN·m", "kN", croquis, ech); };
      for (const id of ["gP", "gN"]) { $(id).parentElement.hidden = !r.S; if (!r.S) $(id).innerHTML = ""; } graphe("gD", K0.Mw, K0.Vw, nu, nu.MwRd, nu.VwRd, u(r.S ? "origine" : "bois"), "#e3e7eb", r.S ? null : regle);
      if (r.S) { graphe("gP", K.Mw, K.Vw, r, r.MwRd, r.VwRd, u("part_bois"), BOIS, regle); graphe("gN", K.Mr, K.Vr, r, r.MrRd, r.VrRd, u("part_renfort"), coul(r.S)); }
      si(mode === "ponctuelle" && E.x > E.L, "ramenee"); si(E.pa > 0, "abime", { p: fr(E.pa, 0) }); si(z.etat === "anormal", "fleche_anormale", { m: fr(E.fm, 0), b: fr(z.long, 1) }); si(I.Em && I.Em > I.bois.E, "module_haut"); si(C.service === "3", "humide");
      if (r.S) { si(I.R.n === 1, "un_cote"); si(!r.F.deux, "une_file"); si(r.F.deux && Math.min(Math.abs(r.F.haut - I.h / 2), Math.abs(r.F.bas - I.h / 2)) < .1 * I.h, "file_axe", { x: fr(1000 * Math.min(Math.abs(r.F.haut - I.h / 2), Math.abs(r.F.bas - I.h / 2)), 0) }); si(C.pose === "charge", "sans_etai"); si(C.appuiR === "poutre", "bouts"); si(r.D.poids > E.pmax + .5, "lourd", { p: fr(r.D.poids, 0), m: fr(E.pmax, 0) }); si(r.X?.jeu, "jeu", { w: fr(r.wj, 0), d: fr((r.X?.d0 || 0) - +C.diam, 0) }); si(C.serrage === "precontraint" && r.X, "precontrainte"); si(r.X?.deux && C.calage === "contact", "plat_haut", { e: fr(E.tp, 0) }); si(r.X && r.X.bord > 2 * r.X.pw + r.X.e1, "ame_courte"); si(C.nature === "U" && /^UP[EN] (2[2-9]|3|4)/.test(C.profilU), "delai"); }
      const pire = x => maxi(x.V.map(v => v.taux)), resume = [elancement(t, E.L, E.h / 100, E.e <= 1 ? "solive" : "poutreBois"), ["usage", suffit], ["renfort", r.S ? `${r.n > 1 ? "2 " : ""}${nomS(r.S)}` : t("vues.coupe.nu")], ["nu", pct(pire(nu)), pire(nu) > 1 ? "non" : ""], ["renforce", pct(pire(r)), pire(r) > 1 ? "non" : ""], ["fleche", `${fr(r.fin, 1)} / ${fr(r.limF, 1)} mm`, r.fin > r.limF ? "non" : ""], ...(r.S ? [["pieces", `${r.D.n * r.n} × ${fr(r.D.poids, 0)} kg`, r.D.poids > E.pmax + .5 ? "non" : ""]] : [])];
      return { plan: { solive: { I, r, C: { ...C }, E: { ...E }, ecrou: ECROU, classe: nomC } }, V: r.V, groupes: ["bois", "renfort", "liaison", "eclisse", "fleches"].filter(g => r.V.some(v => v.ou === g)), resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: 1, lieu: mode !== "repartie", depart: { x: I.x }, glisser: (E, d, dx) => { E.x = borne(pas5(d.x + dx / ech), 0, E.L); } };
    },
  };
};
export { KMOD, DEFAUT };
