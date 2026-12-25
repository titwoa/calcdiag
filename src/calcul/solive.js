// solive.js — onglet « Poutre, solive » de la famille Bois : bois seul, flèche mesurée, renfort moisé (U ou Kerto-S) et éclisse. Textes : textes/13-solive.md ; U : src/profils-u.json.
import { maxi } from "./moteur.js";
import { CLASSES, KMOD, admissible, courbes, enK, enU, mesure, placer, proposer, verifier } from "./moteur-bois.js";
import { fr, pct, classe, T, LG, RC, SVG, RG, fleche, nappe, chaine, coteH, coteV, trace, lire, tableau, borne, pas5, liste } from "./commun.js";
import profils from "../profils-u.json";

const NOMS = ["UPE 160", ...profils.map(p => p.nom).filter(n => n !== "UPE 160")], EPAIS = [27, 33, 39, 45, 51, 57, 63, 69, 75];
export const champs = {
  geometrie: [["L", "m", 5, .5, 12], ["e", "m", 2.5, .1, 10], ["b", "cm", 20, 3, 60], ["h", "cm", 22, 5, 100], ["la", "cm", 12, 2, 60], ["pa", "mm", 0, 0, 60]],
  bois: [["fmk", "MPa", 18, 8, 50], ["Eb", "MPa", 9000, 4000, 18000]],
  etat: [["fm", "mm", 0, 0, 300], ["qm", "kN/m²", 0, 0, 10]],
  charge: [["g", "kN/m²", 1.5, 0, 20], ["q", "kN/m²", 1.5, 0, 30], ["Q", "kN", 3, 0, 200], ["x", "m", 2.5, 0, 12], ["psi2", "", .3, 0, 1]],
  renfort: [["tk", "mm", 45, 21, 90], ["hk", "mm", 220, 40, 1000]],
  liaison: [["sb", "cm", 40, 5, 150], ["nbout", "nb", 2, 1, 8]],
  eclisse: [["pmax", "kg", 60, 10, 500], ["pos", "%", 33, 10, 50], ["tp", "mm", 8, 4, 30], ["p1", "mm", 70, 30, 200]],
  fleches: [["lI", "", 300, 100, 1000], ["lF", "", 250, 100, 1000]],
};
const DEFAUT = { essence: "C24", service: "1", duree: "moyen", module: "classe", nature: "U", profilU: "UPE 160", cotes: "2", nuanceR: "S235", pose: "soulagee", appuiR: "mur", vis: "12", coupe: "auto", forme: "semelles", nb: "6", diam: "16", serrage: "ajuste" };
// Valeurs saisies -> données du moteur
export function entrees(E, mode, C = DEFAUT) {
  const libre = C.essence === "autre", bois = libre ? { ...CLASSES.C18, fm: E.fmk, E: E.Eb } : CLASSES[C.essence], I = { mode, L: E.L, e: E.e, b: E.b / 100, h: E.h / 100, la: E.la / 100, pa: E.pa / 1000, bois, service: +C.service - 1, duree: C.duree, g: E.g, q: E.q, Q: E.Q, x: borne(E.x, 0, E.L), psi2: E.psi2, lI: E.lI, lF: E.lF, Em: null, R: null };
  if (C.module === "mesure" && E.fm > 0) I.Em = Math.min(18000, mesure(I, E.fm, E.qm).E);
  const R = { nuance: C.nuanceR, pose: C.pose, appui: C.appuiR, la: E.la / 100, db: +C.vis, sb: E.sb / 100, nbout: Math.round(E.nbout), eclisse: C.coupe, pos: E.pos / 100, pmax: E.pmax, X: { forme: C.forme, nb: +C.nb, d: +C.diam, tp: E.tp, p1: E.p1, serrage: C.serrage, mu: .3 } };
  if (C.nature !== "aucun") I.R = { ...R, n: +C.cotes, S: C.nature === "U" ? enU(profils.find(p => p.nom === C.profilU)) : enK(E.tk / 1000, E.hk / 1000) };
  return { I, R };
}
const BOIS = "#e3cfa4", BORD = 'stroke="#1d2521"', ACIER = "#9fc6d8";
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1;
  const groupe = (g, cache) => { const z = $("saisie")?.querySelector?.(`[data-groupe="${g}"]`); if (z) z.hidden = cache; }, nomS = S => S.genre === "U" ? S.nom : `Kerto-S ${fr(S.t * 1000, 0)} × ${fr(S.h * 1000, 0)}`, coul = S => S.genre === "U" ? ACIER : "#cfa96b";
  const erreurs = I => [...(2 * E.pa / 10 >= Math.min(E.b, E.h) - 1 ? ["cotes"] : []), ...(I.R && I.R.S.h > I.h + 1e-9 ? ["haut"] : [])].map(k => t("alertes." + k));
  function elevation(I, r) {
    const W = 776, x0 = 96, k = 580 / I.L, h = Math.min(100, Math.max(30, I.h * k)), kv = h / I.h, y0 = 84, X = x => x0 + x * k, b = Math.min(I.la * k, 60), H = y0 + h + 104, S = I.R?.S, xs = r.D?.x || [], y1 = y0 + h; ech = k;
    let s = RC(X(0) - b, y0, I.L * k + 2 * b, h, `fill="${BOIS}" ${BORD} stroke-width="1.5"`);
    for (const x of [X(0) - b, X(I.L)]) s += RC(x, y1, b, 30, `fill="#8b958f" ${BORD}`);
    if (S) {
      const hs = S.h * kv, ys = y0 + (h - hs) / 2, mur = I.R.appui === "mur", a = mur ? X(0) - b : X(0) + 3, l = mur ? I.L * k + 2 * b : I.L * k - 6; s += RC(a, ys, l, hs, `fill="${coul(S)}" fill-opacity=".9" ${BORD} stroke-width="1.2"`);
      if (S.genre === "U") for (const y of [ys + Math.max(2, S.tf * kv), ys + hs - Math.max(2, S.tf * kv)]) s += LG(a, y, a + l, y, 'stroke-width=".8"');
      for (let x = I.R.sb / 2; x < I.L; x += I.R.sb) if (!xs.some(z => Math.abs(z - x) * k < (r.X?.long || 0) / 2000 * k + 4)) s += `<circle cx="${X(x)}" cy="${ys + hs / 2}" r="2.6" fill="#1d2521"/>`;
      const lp = Math.max(16, (r.X?.long || 0) / 1000 * k);
      for (const z of xs) { s += RC(X(z) - lp / 2, ys - 3, lp, hs + 6, `fill="#1f6f8b" fill-opacity=".85" ${BORD}`) + LG(X(z), ys - 3, X(z), ys + hs + 3, 'style="stroke:#fff" stroke-width="1.4"'); if (I.R.n > 1 && !xs.some(y => Math.abs(y - I.L + z) < .01)) s += RC(X(I.L - z) - lp / 2, ys - 3, lp, hs + 6, 'fill="none" stroke="#1f6f8b" stroke-width="1.6" stroke-dasharray="5 3"'); }
    }
    const ql = I.q * I.e;
    if (mode === "repartie") s += nappe(X(0), X(I.L), y0, 30, `${fr(ql)} kN/m`);
    else { if (ql) s += nappe(X(0), X(I.L), y0, 16) + T(X(I.L) + 10, y0 - 6, `${fr(ql)} kN/m`, RG); s += `<g data-charge>` + RC(X(I.x) - 26, y0 - 68, 52, 68 + h, 'fill="#fff" fill-opacity="0"') + fleche(X(I.x), y0, 42) + T(X(I.x), y0 - 49, `${fr(I.Q, 1)} kN`, `text-anchor="middle" ${RG}`) + "</g>"; }
    s += chaine(X, xs.length ? [0, ...xs, I.L] : mode === "ponctuelle" ? [0, I.x, I.L] : [0], y1 + 46, y1 + 32) + coteV(y0, y1, X(0) - b - 22, `${fr(E.h, 0)} cm`, X(0) - b - 4) + coteH(X(0), X(I.L), y1 + 90, `L = ${fr(I.L)} m`, y1 + 32);
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutre en bois, de son renfort et de ses charges") + `<div class="legende"><span><i style="background:${BOIS};border-color:#1d2521"></i>${t("legende.bois")}</span>${S ? `<span><i style="background:${coul(S)};border-color:#1d2521"></i>${nomS(S)}</span>` : ""}${xs.length ? `<span><i style="background:#1f6f8b"></i>${t("legende.eclisse")}</span>${I.R.n > 1 && xs.length === 1 ? `<span><i style="border:1.6px dashed #1f6f8b;background:none"></i>${t("legende.autre")}</span>` : ""}` : ""}</div>`;
    return { z: $("elev"), X, y2: y1, W };
  }
  const contourU = (S, x, y, k, s) => { const X = v => x + s * v * k, Y = v => y + v * k, a = S.r * k, o = s > 0 ? 1 : 0; return `M${X(0)} ${Y(0)}H${X(S.b)}V${Y(S.tf)}H${X(S.tw + S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw)} ${Y(S.tf + S.r)}V${Y(S.h - S.tf - S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw + S.r)} ${Y(S.h - S.tf)}H${X(S.b)}V${Y(S.h)}H${X(0)}Z`; };
  function coupe(I, r) {
    const S = I.R?.S, n = I.R?.n || 0, ls = S ? (S.genre === "U" ? S.b : S.t) : 0, W = 400, k = Math.min(230 / (I.b + 2 * ls), 230 / I.h), x0 = W / 2 + 14, y0 = 34, X = x => x0 + x * k, Y = z => y0 + z * k, H = Y(I.h) + 62;
    let s = RC(X(-I.b / 2), Y(0), I.b * k, I.h * k, `fill="${BOIS}" ${BORD} stroke-width="1.6"`); if (I.pa) s += RC(X(-r.b / 2), Y(I.pa), r.b * k, r.h * k, 'fill="none" stroke="#b52a2a" stroke-dasharray="5 3"');
    if (S) { const ys = (I.h - S.h) / 2, cotes = n > 1 ? [-1, 1] : [1]; for (const c of cotes) s += S.genre === "U" ? `<path d="${contourU(S, X(c * I.b / 2), Y(ys), k, c)}" fill="${ACIER}" ${BORD} stroke-width="1.4"/>` : RC(c > 0 ? X(I.b / 2) : X(-I.b / 2 - S.t), Y(ys), S.t * k, S.h * k, `fill="${coul(S)}" ${BORD} stroke-width="1.4"`);
      const g = n > 1 ? X(-I.b / 2 - (S.genre === "U" ? S.tw : S.t)) - 9 : X(-I.b / 2) - 9, d = X(I.b / 2 + (S.genre === "U" ? S.tw : S.t)) + 9; s += LG(g, Y(I.h / 2), d, Y(I.h / 2), 'stroke-width="3"') + RC(g - 1, Y(I.h / 2) - 7, 5, 14, 'fill="#1d2521"') + RC(d - 4, Y(I.h / 2) - 7, 5, 14, 'fill="#1d2521"'); if (Math.abs(S.h - I.h) > .001) s += coteV(Y(ys), Y(ys + S.h), X(I.b / 2 + ls) + 26, fr(S.h * 1000, 0), X(I.b / 2 + ls) + 4); }
    const g0 = X(-I.b / 2 - (n > 1 ? ls : 0)); s += coteV(Y(0), Y(I.h), g0 - 24, `h = ${fr(I.h * 1000, 0)}`, g0 - 4) + coteH(X(-I.b / 2), X(I.b / 2), Y(I.h) + 28, `b = ${fr(I.b * 1000, 0)}`, Y(I.h) + 5);
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la poutre et de ses renforts") + `<div class="legende"><span>${S ? t("vues.coupe.nom", { n: n > 1 ? "2 " + nomS(S) : nomS(S), m: fr(n * S.m, 1) }) : t("vues.coupe.nu")}</span></div>`;
  }
  function partage(r) {
    const v = (k, o) => t("vues.partage." + k, o), W = 400, l = (y, n, p) => T(14, y - 7, n) + RC(14, y, 372 * (1 - p), 26, `fill="${BOIS}" ${BORD} stroke-width=".8"`) + RC(14 + 372 * (1 - p), y, 372 * p, 26, `fill="${r.S ? coul(r.S) : ACIER}" ${BORD} stroke-width=".8"`) + (p < .88 ? T(24, y + 18, `${v("bois")} ${fr(100 * (1 - p), 0)} %`) : "") + (p > .12 ? T(376, y + 18, `${v("renfort")} ${fr(100 * p, 0)} %`, 'text-anchor="end"') : "");
    $("partage").innerHTML = SVG(W, 132, l(26, v("debut"), r.ri) + l(88, v("fin"), r.rf), "Part de charge du bois et du renfort") + `<p class="aide">${v(!r.S ? "nu" : r.S.genre === "U" ? "acier" : "kerto")}</p>`;
  }
  function fleches(I, r) {
    const v = (k, o) => t("vues.mesure." + k, o), z = mesure(I, E.fm, E.qm), l = [["debut", z.debut, "#d8c08c"], ["long", z.long, "#b8995a"], ...(E.fm ? [["mesuree", E.fm, "#b52a2a"]] : []), ...(r.S ? [["renforcee", r.fin, "#1f6f8b"]] : [])], m = Math.max(...l.map(x => x[1]), r.limF) * 1.12, W = 760, x0 = 268, k = 400 / m, H = l.length * 36 + 26;
    const s = l.map(([n, x, c], i) => T(x0 - 10, 27 + i * 36, v(n), 'text-anchor="end"') + RC(x0, 10 + i * 36, x * k, 25, `fill="${c}" fill-opacity=".85"`) + T(x0 + x * k + 7, 27 + i * 36, `${fr(x, 1)} mm`, 'font-weight="700" stroke="#fff" stroke-width="4" paint-order="stroke"')).join("") + LG(x0 + r.limF * k, 2, x0 + r.limF * k, H - 18, 'stroke-dasharray="6 4" stroke-width="1.3"') + T(x0 + r.limF * k, H - 4, `L / ${fr(I.lF, 0)} = ${fr(r.limF, 1)} mm`, 'text-anchor="middle"');
    $("mesure").innerHTML = SVG(W, H, s, "Flèche calculée et flèche mesurée") + `<p class="aide">${v(z.etat, { m: fr(E.fm, 0), a: fr(z.debut, 1), b: fr(z.long, 1), e: z.E ? fr(Math.round(z.E / 100) * 100, 0) : "" })}</p>`;
    return z;
  }
  function dessinEclisse(I, r) {
    const P = r.X, S = r.S, v = (k, o) => t("vues.joint." + k, o); if (!P) { $("joint").innerHTML = `<p class="aide">${v(!S ? "sans" : S.genre === "K" ? "kerto" : "entier", { p: r.D ? fr(r.D.P, 0) : "", m: fr(E.pmax, 0) })}</p>`; return; }
    const W = 760, dem = P.long / 2 + 90, k = Math.min(640 / (2 * dem), 190 / (S.h * 1000)), h = S.h * 1000, xc = W / 2, y0 = 64, X = x => xc + x * k, Y = z => y0 + z * k, tf = S.tf * 1000, tp = E.tp, bo = (x, y) => `<circle cx="${X(x)}" cy="${Y(y)}" r="${Math.max(3.5, +C.diam / 2 * k)}" fill="#fff" stroke="#1d2521" stroke-width="1.6"/>` + LG(X(x) - 3, Y(y), X(x) + 3, Y(y)) + LG(X(x), Y(y) - 3, X(x), Y(y) + 3);
    let s = ""; for (const c of [-1, 1]) { const a = c < 0 ? X(-dem) : X(2.5), l = (dem - 2.5) * k; s += RC(a, Y(0), l, h * k, `fill="#cfe1ea" ${BORD} stroke-width="1.3"`) + RC(a, Y(0), l, tf * k, `fill="${ACIER}" ${BORD} stroke-width=".8"`) + RC(a, Y(h - tf), l, tf * k, `fill="${ACIER}" ${BORD} stroke-width=".8"`); }
    const semelles = P.forme === "semelles", lame = semelles ? P.lame : P.long; s += RC(X(-lame / 2), Y((h - P.hp) / 2), lame * k, P.hp * k, `fill="#6fa8c4" fill-opacity=".92" ${BORD} stroke-width="1.3"`) + LG(X(0), Y(0), X(0), Y(h), 'stroke-dasharray="4 3"');
    const col = semelles ? [P.e1 + 2.5] : Array.from({ length: P.nc }, (_, i) => P.e1 + 2.5 + i * P.p1); for (const c of [-1, 1]) for (const x of col) for (const y of [-1, 1]) s += bo(c * x, h / 2 + y * P.p2 / 2);
    if (semelles) for (const [y, ax] of [[-tp, -1], [h, 1]]) { s += RC(X(-P.long / 2), Y(y), P.long * k, Math.max(4, tp * k), `fill="#1f6f8b" ${BORD}`); for (const c of [-1, 1]) for (let i = 0; i < P.nf; i++) { const x = c * (P.e1 + 2.5 + i * P.p1), a = ax < 0 ? Y(-tp) - 9 : Y(h - tf) - 5, z = ax < 0 ? Y(tf) + 5 : Y(h + tp) + 9; s += LG(X(x), a, X(x), z, 'stroke-width="4"') + RC(X(x) - 8, ax < 0 ? a : z - 5, 16, 5, 'fill="#1d2521"') + RC(X(x) - 8, ax < 0 ? z - 5 : a, 16, 5, 'fill="#1d2521"'); } }
    const yb = Y(h + (semelles ? tp : 0)) + 34, pts = semelles ? [0, ...Array.from({ length: P.nf }, (_, i) => P.e1 + 2.5 + i * P.p1), P.long / 2] : [0, ...col, P.long / 2]; s += pts.slice(1).map((b, i) => { const a = pts[i], d = b - a, c = d * k < 34; return coteH(X(a), X(b), yb, "") + T((X(a) + X(b)) / 2, yb + (c ? 17 : -5), fr(d, d % 1 ? 1 : 0), 'text-anchor="middle"'); }).join("") + coteH(X(-P.long / 2), X(P.long / 2), yb + 36, `${fr(P.long, 0)} mm`, yb - 20);
    s += T(X(-dem), 18, v(semelles ? "effort_semelles" : "effort_ame", { n: fr(semelles ? P.N : P.M, 1), v: fr(P.V, 1), z: fr(P.z), m: fr(P.M, 1) }), 'font-weight="700"');
    $("joint").innerHTML = SVG(W, yb + 48, s, "Détail de l'éclisse") + `<p class="aide">${v(semelles ? "legende_semelles" : "legende_ame", { nb: C.nb, d: C.diam, nf: P.nf, tp: fr(E.tp, 0), b: fr(S.b * 1000, 0), hp: fr(P.hp, 0), d0: fr(P.d0, 0), l: fr(P.long, 0), a: fr(P.lame || 0, 0) })}</p>`;
  }
  function places(I, r) {
    const v = (k, o) => t("vues.places." + k, o); if (!r.S || r.S.genre !== "U") { $("places").innerHTML = `<p class="aide">${v("sans")}</p>`; return; }
    const Z = placer(I, [.2, .25, 1 / 3, .5], [4, 6, 8]), noms = ["p5", "p4", "p3", "p2"];
    $("places").innerHTML = `<div class="table-large"><table class="grandeurs"><tr><th>${v("place")}</th><th>${v("part")}</th>${[4, 6, 8].map(n => `<th>${n} ${v("boulons")}</th>`).join("")}</tr>${Z.map((z, i) => `<tr><td>${v(noms[i])}</td><td>${fr(100 * z.part, 0)} %</td>${z.l.map(x => `<td class="${classe(x) === "non" ? "nok" : "ok"}">${pct(x)}</td>`).join("")}</tr>`).join("")}</table></div><p class="aide">${v(I.R.n > 1 ? "note2" : "note")}</p>`;
  }
  function choix(I, R, r) {
    const v = (k, o) => t("vues.choix." + k, o), Z = proposer({ ...I, R: null }, { ...R, eclisse: C.coupe === "oui" ? "auto" : C.coupe }, profils, EPAIS, E.h / 100), m = maxi(r.V.map(x => x.taux)), M = (m, p, n) => `<td>${fr(m, 0)} kg/m</td><td>${p} × ${fr(n, 0)} kg</td>`, ici = I.R ? `<tr><td><b>${v("releve")}</b></td><td><b>${I.R.n} ${nomS(r.S)}</b></td>${M(r.S.m * r.n, r.D.n * r.n, r.D.poids)}<td>${r.D.x.length ? C.nb : "—"}</td><td class="${classe(m) === "non" ? "nok" : "ok"}">${pct(m)}</td></tr>` : "";
    $("choix").innerHTML = `<div class="table-large"><table class="grandeurs"><tr>${["serie", "renfort", "masse", "pieces", "boulons", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${ici}${Z.map(z => `<tr><td>${z.serie}, ${v(z.n > 1 ? "deux" : "un")}</td>${z.S ? `<td>${z.n} ${nomS(z.S)}</td>${M(z.m, z.pieces, z.poids)}<td>${z.nb || "—"}</td><td class="ok">${pct(z.taux)}</td>` : `<td colspan="5">${v("aucun")}</td>`}</tr>`).join("")}</table></div><p class="aide">${v("note")}</p>`;
  }
  function deroule(I, r, z) {
    const { h3, li, html } = tableau(), f1 = v => fr(v, 1), f2 = v => fr(v), f0 = v => fr(v, 0), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), S = r.S, B = I.bois, P = r.X, acier = S?.genre === "U", km = r.km;
    h3(c("t1"));
    li(c("poids"), "ρ<sub>m</sub> b h", `${f0(B.rm)} kg/m³ × ${f1(E.b)} × ${f1(E.h)} cm`, `${f2(r.pp)} kN/m`);
    li(c("permanente"), "g e + poids propre", `${f2(I.g)} × ${f2(I.e)} + ${f2(r.pp)}`, `${f2(r.g)} kN/m`);
    li(c("moment"), "M<sub>Ed</sub>, avec 1,35 g + 1,5 q", mode === "ponctuelle" ? `et 1,5 × ${f1(I.Q)} kN à ${f2(r.x)} m` : `${f2(r.C.u + r.C.du)} × ${f2(I.L)}² / 8`, `${f1(r.MEd)} kN·m`);
    h3(c("t2"));
    li(c("kmod"), "k<sub>mod</sub> (tableau 3.1)", `${t("listes.duree.v_" + C.duree)} ; ${t("listes.service.v_" + C.service)}`, f2(km));
    li(c("rigidite_bois"), "E I", `${f0(r.E)} MPa × ${f0(r.Iw * 1e8)} cm⁴`, `${f0(r.Ew)} kN·m²`);
    if (S) { li(c("rigidite_renfort"), acier ? "E<sub>s</sub> I<sub>y</sub>" : "E<sub>k</sub> I", `${r.n} × ${acier ? "210 000" : "13 800"} MPa × ${f0(S.I * 1e8)} cm⁴`, `${f0(r.Er)} kN·m²`); li(c("part_debut"), "E<sub>r</sub> I<sub>r</sub> / Σ E I", `${f0(r.Er)} / ${f0(r.Er + r.Ew)}`, `${f0(100 * r.ri)} %`); li(c("part_fin"), "bois divisé par 1 + k<sub>def</sub> (2.3.2.2)", `k<sub>def</sub> = ${f2(r.kd)}`, `${f0(100 * r.rf)} %`); }
    h3(c("t3"));
    li(c("flexion"), "M / W ≤ k<sub>mod</sub> k<sub>h</sub> f<sub>m,k</sub> / γ<sub>M</sub>", `${f1(r.bM.a * r.W * 1000)} kN·m / ${f0(r.W * 1e6)} cm³ = ${f1(r.bM.a)} ; ${f2(r.bM.k)} × ${f2(r.kh)} × ${f0(B.fm)} / 1,3 = ${f1(r.bM.b)} MPa`, tx("bM"));
    li(c("cisaillement"), "1,5 V / (0,67 b h) ≤ k<sub>mod</sub> f<sub>v,k</sub> / γ<sub>M</sub>", `${f1(r.bV.v)} kN ; ${f2(r.bV.a)} / ${f2(r.bV.b)} MPa`, tx("bV"));
    li(c("appui"), "V / (b l<sub>ef</sub>) ≤ k<sub>mod</sub> f<sub>c,90,k</sub> / γ<sub>M</sub>", `l<sub>ef</sub> = ${f1(r.lef * 100)} cm ; ${f2(r.bR.a)} / ${f2(r.bR.b)} MPa`, tx("bR"));
    if (S) {
      h3(c("t4"));
      li(c("renfort_flexion"), acier ? "M / (W<sub>el,y</sub> f<sub>y</sub>)" : "M / (W k<sub>mod</sub> k<sub>h</sub> f<sub>m,k</sub> / 1,2)", `${f1(r.Mr)} / ${f1(r.MrRd)} kN·m`, tx("rM")); li(c("renfort_tranchant"), acier ? "V / (A<sub>vz</sub> f<sub>y</sub> / √3)" : "1,5 V / (b h k<sub>mod</sub> f<sub>v,k</sub> / 1,2)", `${f1(r.Vr)} / ${f1(r.VrRd)} kN`, tx("rV"));
      h3(c("t5"));
      li(c("boulon_resistance"), "k<sub>mod</sub> F<sub>v,Rk</sub> / 1,3 (8.2)", `F<sub>v,Rk</sub> = ${f2(r.FRk)} kN par plan, M${C.vis} classe 8.8`, `${f2(r.FRd)} kN`); li(c("boulon"), "charge transmise × espacement", `${f2(r.pr)} kN/m × ${f2(I.R.sb)} m${r.C.P ? ` + ${f1(r.rf * r.C.P / r.n)} / 2` : ""} = ${f2(r.FB)} kN`, tx("lB"));
      if (r.Fe && I.R.appui !== "mur") li(c("bouts"), "V du renfort / nombre de boulons", `${f1(r.Vr)} / ${I.R.nbout} = ${f2(r.Fe)} kN`, tx("lE")); li(c("fendage"), "F<sub>90,Rk</sub> = 14 b √(h<sub>e</sub> / (1 − h<sub>e</sub>/h)) (8.4)", `${f2(r.F9)} / ${f2(r.F90)} kN`, tx("lF"));
      h3(c("t6")); li(c("masse"), "masse × longueur", `${f1(S.m)} kg/m × ${f2(r.D.lr)} m = ${f0(r.D.P)} kg`, `${r.D.n} × ${f0(r.D.poids)} kg`);
      if (P) {
        li(c("moment_eclisse"), "M du U, au bord de l'éclisse", `éclisse à ${f2(P.z)} m ; V = ${f1(P.V)} kN`, `${f1(P.M)} kN·m`);
        if (P.forme === "semelles") { li(c("effort_aile"), "N = M / h", `${f1(P.M)} / ${f2(S.h)} m`, `${f1(P.N)} kN`); li(c("boulon_eclisse"), "N / n<sub>f</sub> ≤ min (F<sub>v,Rd</sub> ; F<sub>b,Rd</sub>)", `${f1(P.F)} pour ${f1(P.Fv)} et ${f1(P.Fb)} kN`, tx("xB")); li(c("boulon_ame"), "V et V a, deux boulons", `${f1(P.Fa)} / ${f1(P.FaRd)} kN`, tx("xW")); li(c("plat"), "min (A f<sub>y</sub> ; 0,9 A<sub>net</sub> f<sub>u</sub> / 1,25)", `${f1(P.N)} / ${f1(P.NRd)} kN`, tx("xQ")); }
        else { li(c("moment_groupe"), "M + V a", `a = ${f0(P.a)} mm`, `${f1(P.Mg)} kN·m`); li(c("boulon_eclisse"), "F = √((M z / Σr²)² + (V / n + M x / Σr²)²)", `Σr² = ${f0(P.J / 100)} cm² ; F = ${f1(P.F)} kN`, tx("xB")); li(c("plat"), "M / (W<sub>net</sub> f<sub>y</sub>)", `${f1(P.M)} / ${f1(P.MRd)} kN·m`, tx("xP")); }
        li(c("section_nette"), "M / (W<sub>net</sub> f<sub>y</sub>), trous déduits", `${f1(P.M)} / ${f1(P.MnRd)} kN·m`, tx("xN")); if (P.Fs < Infinity) li(c("glissement"), "μ 0,7 f<sub>ub</sub> A<sub>s</sub> / 1,1 (3.9)", `${f1(P.glisse)} / ${f1(P.Fs)} kN, en service`, tx("xS"));
      }
    }
    h3(c(S ? "t7" : "t4b")); li(c("fleche_debut"), "sous g + q, dès la mise en charge", `${f1(r.inst)} / ${f1(r.limI)} mm (L / ${f0(I.lI)})`, tx("wI")); li(c("fleche_finale"), "fluage du bois compris, avec ψ<sub>2</sub> q", `${f1(r.fin)} / ${f1(r.limF)} mm (L / ${f0(I.lF)})`, tx("wF"));
    if (z.E) li(c("module"), "E × flèche calculée / flèche mesurée", `${f0(I.bois.E)} × ${f1(z.long)} / ${f0(E.fm)}`, `${f0(z.E)} MPa`);
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q", "psi2"], ponctuelle: ["g", "q", "Q", "x", "psi2"] }, plies: ["fleches"], genres: { L: "portee", g: "charge", q: "charge", Q: "charge" },
    choix: { essence: ["C24", "C18", "D24", "autre"], service: ["1", "2", "3"], duree: ["moyen", "long", "court"], module: ["classe", "mesure"], nature: ["U", "K", "aucun"], profilU: NOMS, cotes: ["2", "1"], nuanceR: ["S235", "S275", "S355"], pose: ["soulagee", "charge"], appuiR: ["mur", "poutre"], vis: ["12", "14", "16"], coupe: ["auto", "oui", "non"], forme: ["semelles", "ame"], nb: ["6", "4", "8"], diam: ["16", "12", "20"], serrage: ["ajuste", "precontraint", "jeu"] },
    caches: (E, m, C) => [...(C.essence === "autre" ? [] : ["fmk", "Eb"]), ...(C.nature === "K" ? [] : ["tk", "hk"]), ...(C.nature === "U" ? [] : ["profilU", "nuanceR"]), ...(C.nature === "aucun" ? ["cotes", "pose", "appuiR", "vis", "sb", "nbout"] : C.appuiR === "mur" ? ["nbout"] : []), ...(C.nature === "U" ? [] : ["coupe", "pmax", "pos", "forme", "nb", "diam", "tp", "p1", "serrage"]), ...(C.coupe === "non" ? ["pos", "forme", "nb", "diam", "tp", "p1", "serrage"] : [])],
    aides: { bois: liste(t, "essence", ["C18", "C24", "D24", "autre"]) + liste(t, "service", ["1", "2", "3"]) + liste(t, "duree", ["court", "moyen", "long"]), etat: liste(t, "module", ["classe", "mesure"]), renfort: liste(t, "nature", ["aucun", "U", "K"]) + `<label class="choix large" data-c="profilU"><span class="nom">${t("listes.profilU.titre")}</span><select data-choix="profilU">${["UPE", "UPN"].map(s => `<optgroup label="${s}">${profils.filter(p => p.nom.startsWith(s)).map(p => `<option value="${p.nom}">${p.nom}, ${fr(p.G, 1)} kg/m</option>`).join("")}</optgroup>`).join("")}</select></label>` + liste(t, "cotes", ["1", "2"], 1) + liste(t, "nuanceR", ["S235", "S275", "S355"], 1) + liste(t, "pose", ["soulagee", "charge"]) + liste(t, "appuiR", ["mur", "poutre"]), liaison: liste(t, "vis", ["12", "14", "16"]), eclisse: liste(t, "coupe", ["auto", "oui", "non"]) + liste(t, "forme", ["semelles", "ame"]) + liste(t, "nb", ["4", "6", "8"], 1) + liste(t, "diam", ["12", "16", "20"], 1) + liste(t, "serrage", ["ajuste", "precontraint", "jeu"]) },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const { I } = entrees(E, mode, C), non = erreurs(I).length; [E, mode] = g; return non ? null : verifier(I).V; },
    calculer(E_, mode_) {
      E = E_; mode = mode_; groupe("liaison", C.nature === "aucun"); groupe("eclisse", C.nature !== "U"); const { I, R } = entrees(E, mode, C), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const r = verifier(I), nu = verifier({ ...I, R: null }), regle = elevation(I, r); coupe(I, r); partage(r); const z = fleches(I, r); dessinEclisse(I, r); places(I, r); choix(I, R, r); deroule(I, r, z);
      const K = courbes(I, r); $("tgP").textContent = t(r.S ? "vues.efforts.bois_renforce" : "vues.efforts.bois"); $("gP").innerHTML = trace(I.L, K.Mw, K.Vw, r.wf, r.MwRd, r.VwRd, r.limF, "kN·m", "kN"); lire($("gP"), I.L, K.Mw, K.Vw, r.wf, "kN·m", "kN", regle);
      $("gN").innerHTML = r.S ? trace(I.L, K.Mr, K.Vr, r.wf, r.MrRd, r.VrRd, r.limF, "kN·m", "kN") : `<p class="aide">${t("vues.partage.nu")}</p>`;
      si(mode === "ponctuelle" && E.x > E.L, "ramenee"); si(E.pa > 0, "abime", { p: fr(E.pa, 0) }); si(z.etat === "anormal", "fleche_anormale", { m: fr(E.fm, 0), b: fr(z.long, 1) }); si(I.Em && I.Em > I.bois.E, "module_haut"); si(C.service === "3", "humide");
      if (r.S) { si(I.R.n === 1, "un_cote"); si(C.pose === "charge", "sans_etai"); si(C.appuiR === "poutre", "bouts"); si(r.D.poids > E.pmax + .5, "lourd", { p: fr(r.D.poids, 0), m: fr(E.pmax, 0) }); si(r.X?.jeu, "jeu", { w: fr(r.wj, 0), d: fr((r.X?.d0 || 0) - +C.diam, 0) }); si(C.serrage === "precontraint" && r.X, "precontrainte"); si(r.X?.forme === "ame", "ame_seule"); si(C.nature === "U" && /^UP[EN] (2[2-9]|3|4)/.test(C.profilU), "delai"); }
      const pire = x => maxi(x.V.map(v => v.taux)), resume = [["renfort", r.S ? `${r.n > 1 ? "2 " : ""}${nomS(r.S)}` : t("vues.coupe.nu")], ["nu", pct(pire(nu)), pire(nu) > 1 ? "non" : ""], ["renforce", pct(pire(r)), pire(r) > 1 ? "non" : ""], ["fleche", `${fr(r.fin, 1)} / ${fr(r.limF, 1)} mm`, r.fin > r.limF ? "non" : ""], ...(r.S ? [["pieces", `${r.D.n * r.n} × ${fr(r.D.poids, 0)} kg`, r.D.poids > E.pmax + .5 ? "non" : ""]] : [])];
      return { V: r.V, groupes: ["bois", "renfort", "liaison", "eclisse", "fleches"].filter(g => r.V.some(v => v.ou === g)), resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: 1, lieu: mode !== "repartie", depart: { x: I.x }, glisser: (E, d, dx) => { E.x = borne(pas5(d.x + dx / ech), 0, E.L); } };
    },
  };
};
export { KMOD, DEFAUT };
