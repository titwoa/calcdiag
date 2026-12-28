// plancher.js — onglet « Plancher » : saisie, croquis, calcul déroulé. Les textes sont dans textes/3-plancher.md.
import { section } from "./moteur-interne.js";
import { elancement } from "./reperes.js";
import { diagV, reste } from "./moteur.js";
import { verifier, admissible, armaturesDalle } from "./moteur-plancher.js";
import { plaque } from "./moteur-plaque.js";
import { fr, pct, aire, T, LG, RC, SVG, coteH, coteV, trace, lire, tableau, borne, pas5, treillis, liste, avisEtat, brisee, repere, survoler, BARRE, anciennes, derouleUsage } from "./commun.js";
import { treillis as panneaux } from "../donnees.json";
import { chariotDe, cachesUsage, CHARIOT, PNEUS } from "./moteur-usage.js";

export const champs = {
  geometrie: [["e", "m", 3, 1, 8], ["Lp", "m", 7.2, 2, 15], ["h", "cm", 16, 6, 40], ["chape", "cm", 5, 0, 20], ["bw", "cm", 25, 10, 100], ["hp", "cm", 55, 15, 150], ["grev", "kN/m²", 1, 0, 10, 1]],
  aciers: [["o1", "mm", 10, 4, 25], ["e1", "cm", 15, 5, 40], ["d", "cm", 13, 3, 38], ["anc", "%", 100, 25, 100, 1], ["o2", "mm", 8, 3, 25], ["e2", "cm", 25, 5, 50], ["dr", "cm", 12, 3, 38], ["np", "nb", 4, 1, 20], ["op", "mm", 20, 6, 40], ["dp", "cm", 50.2, 10, 145], ["oc", "mm", 8, 4, 16], ["ec", "cm", 20, 5, 60]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  appuis: [["o3", "mm", 0, 0, 25], ["e3", "cm", 15, 5, 40], ["d3", "cm", 13, 3, 38], ["nh", "nb", 0, 0, 20], ["oh", "mm", 16, 6, 40], ["dh", "cm", 51, 10, 145]],
  etat: [["r1", "mm", 0, 0, 25], ["rp", "mm", 0, 0, 40], ["rc", "mm", 0, 0, 16], ["wf", "mm", 0, 0, 20], ["fm", "mm", 0, 0, 200]],
  charge: [["q", "kN/m²", 0, 0, 60], ["Q", "kN", 20, 0, 500], ["plat", "cm", 20, 5, 100], ["a", "m", 1, .1, 6], ["c", "m", 1.6, .1, 8], ["qs", "kN/m²", 16.7, 0, 100], ["lx", "m", 2.4, .2, 6], ["ly", "m", 3, .2, 12], ["x", "m", 1.5, 0, 8], ["y", "m", 3.6, 0, 15], ["psi2", "", .8, 0, 1, 1]],
  usage: [["Qk", "kN", 0, 0, 50], ["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1; const maille = treillis({ $, t }, panneaux, ["o1", "e1", "o2", "e2"], recalculer);
  const donnees = () => ({ chariot: chariotDe(E, C), Qk: E.Qk, mode, o1: reste(E.o1, E.r1), e1: E.e1 / 100, o2: E.o2, e2: E.e2 / 100, cotes: +C.cotes, cont: +C.cont, Ah: E.o3 ? aire(E.o3) * 100 / E.e3 : 0, dh: E.d3 / 100, Ahp: E.nh * aire(E.oh), dhp: E.dh / 100, e: E.e, Lp: E.Lp, h: E.h / 100, chape: E.chape / 100, grev: E.grev, bw: E.bw / 100, hp: E.hp / 100, fck: E.fck, fyk: E.fyk, barre: C.barre, As: aire(reste(E.o1, E.r1)) * 100 / E.e1, d: E.d / 100, anc: E.anc / 100, Asr: aire(E.o2) * 100 / E.e2, dr: E.dr / 100, Asp: E.np * aire(reste(E.op, E.rp)), dp: E.dp / 100, Asw: 2 * aire(reste(E.oc, E.rc)), s: E.ec / 100, q: E.q, Q: E.Q, plat: E.plat / 100, a: E.a, c: E.c, lx: E.lx, ly: E.ly, qs: E.qs, x: E.x, y: E.y, psi2: E.psi2 });
  const demi = I => I.mode === "machine" ? (I.c + I.plat) / 2 : I.mode === "pied" ? I.plat / 2 : I.ly / 2;
  const D4 = I => I.cotes === 4;
  function erreurs(I) {
    const l = [];
    if (I.d >= I.h || I.dr >= I.h) l.push("d_dalle");
    if (I.Ah > 0 && I.dh >= I.h) l.push("d_dalle");
    if (I.dp >= I.hp || I.hp <= I.h || (I.cont && I.dhp >= I.hp)) l.push("h_poutre");
    if (I.bw >= I.e) l.push("bw");
    if (I.mode !== "repartie" && 2 * demi(I) > I.Lp) l.push("trop_longue");
    if ((I.mode === "ilot" && I.lx > I.e) || (I.mode === "machine" && I.a > I.e)) l.push("trop_large");
    return l.map(k => t("alertes." + k));
  }
  function avis(I, r) {
    const R = r.R, l = [], si = (c, k, v) => c && l.push(t("alertes." + k, v)), asMin = (d, b) => Math.max(0.26 * R.fctm / I.fyk, 0.0013) * b * d, rw = I.Asw / (I.s * I.bw), rwMin = 0.08 * Math.sqrt(I.fck) / I.fyk, eMax = Math.min(2 * E.h, 25);
    si(mode !== "repartie" && (Math.abs(I.x - E.x) > 1e-6 || Math.abs(I.y - E.y) > 1e-6), "ramenee");
    si(!R.d.plast || !R.p.plast, "trop_acier", { s: fr(Math.min(R.d.sig, R.p.sig), 0) });
    si(I.As < asMin(I.d, 1), "dalle_peu_armee", { a: fr(I.As * 1e4), m: fr(asMin(I.d, 1) * 1e4) });
    si(I.Asp < asMin(I.dp, I.bw), "poutre_peu_armee", { a: fr(I.Asp * 1e4), m: fr(asMin(I.dp, I.bw) * 1e4) });
    si(rw < rwMin, "peu_cadres", { a: fr(rw * 100), m: fr(rwMin * 100) });
    si(I.s > 0.75 * I.dp, "cadres_espaces", { a: fr(E.ec, 0), m: fr(75 * I.dp, 0) });
    si(r.PV.tV <= 1 && r.PV.VEd > R.pv.VRds / R.pv.cot, "ancrage");
    si((mode === "machine" || mode === "pied") && E.e1 > eMax, "porteurs_espaces", { a: fr(E.e1, 0), m: fr(eMax, 0) });
    si(mode === "repartie" && E.e1 > Math.min(3 * E.h, 40), "porteurs_ecartes", { a: fr(E.e1, 0), m: fr(Math.min(3 * E.h, 40), 0) });
    si(C.barre === "relief" && I.fyk < 300, "barre_douteuse"); si(I.cotes === 4, "quatre_cotes"); si(I.cotes === 4 && I.Lp > 2.5 * R.L, "allongee");
    si(mode === "machine" && r.D.files?.some(f => !f.deux || !f.deuxV), "pieds_ecartes");
    si(D4(I) && I.Ah > 0, "chapeaux_quatre"); si((R.Hd && !R.Hd.souple) || (R.Hp && !R.Hp.souple), "chapeaux_trop"); si(r.D.Ma > 0 || r.P.Ma > 0, "chapeaux");
    return [...l, ...avisEtat(t, E, [["o1", "r1"], ["op", "rp"], ["oc", "rc"]], Math.max(r.D.f.max, r.P.f.max))];
  }
  function plan(I, r) {
    const e = I.e, bord = e * 0.45, k = Math.min(640 / (e + 2 * bord), 460 / I.Lp), W = 760, x0 = (W - e * k) / 2 + 20, y0 = 46, H = I.Lp * k + y0 + 52;
    const X = x => x0 + x * k, Y = y => y0 + (I.Lp - y) * k, g = X(-bord), d = X(e + bord);
    ech = k;
    let s = RC(g, y0, d - g, I.Lp * k, 'fill="#fff" stroke="#b7c0c9" stroke-dasharray="5 4"');
    const T0 = r.D, f = T0.plaque?.retenue ? null : T0.files;
    if (f) for (const z of f) { const bem = Math.min(z.bem, I.Lp), c = z.deux ? [I.y] : r.rangs; for (const y of c) { const a = Math.max(0, y - bem / 2), b = Math.min(I.Lp, y + bem / 2); s += RC(X(T0.i * e + r.R.dec), Y(b), r.R.L * k, (b - a) * k, 'fill="#dbe6f0" opacity=".75"'); } }
    s += '<g data-lit="1">'; for (let y = I.s ? E.e1 / 200 : 0; y < I.Lp; y += E.e1 / 100) s += LG(X(I.bw / 2 - .1), Y(y), X(e - I.bw / 2 + .1), Y(y), 'style="stroke:var(--acier)" stroke-width=".9"'); s += '</g><g data-lit="2">';
    for (let x = I.bw / 2 + E.e2 / 200; x < e - I.bw / 2; x += E.e2 / 100) s += LG(X(x), Y(0), X(x), Y(I.Lp), 'style="stroke:var(--acier)" stroke-width=".6" stroke-dasharray="7 3"');
    s += '</g>';
    for (const x of [0, e]) s += RC(X(x - I.bw / 2), y0, I.bw * k, I.Lp * k, 'fill="#cfd5dc" fill-opacity=".85" stroke="#16202a"') + LG(X(x), y0 - 8, X(x), Y(0) + 8, 'stroke-width=".8" stroke-dasharray="12 3 3 3"');
    if (I.cotes === 4) for (const y of [0, I.Lp]) s += RC(g, Y(y) - 5, d - g, 10, 'fill="#cfd5dc" stroke="#16202a"');
    // Chapeaux : 0,2 fois la portée depuis l'appui (9.3.1.2) ; relevés, ou zone où les chercher
    const lc = .2 * r.R.ln, lcy = .2 * I.Lp, ch = I.Ah > 0, zone = (x, y, l, h) => RC(x, y, l, h, 'fill="#7a4100" fill-opacity=".09"');
    for (const [a, b] of [[I.bw / 2, I.bw / 2 + lc], [e - I.bw / 2 - lc, e - I.bw / 2]]) { s += zone(X(a), y0, (b - a) * k, I.Lp * k) + LG(X(a < e / 2 ? b : a), y0, X(a < e / 2 ? b : a), Y(0), 'style="stroke:var(--ambre)" stroke-dasharray="4 3"'); if (ch) for (let y = E.e3 / 200; y < I.Lp; y += E.e3 / 100) s += LG(X(a), Y(y) + 2, X(b), Y(y) + 2, 'style="stroke:var(--ambre)" stroke-width="1.2"'); }
    if (I.cotes === 4) for (const y of [lcy, I.Lp]) s += zone(X(I.bw / 2), Y(y), (e - I.bw) * k, lcy * k) + LG(X(I.bw / 2), Y(y === lcy ? lcy : I.Lp - lcy), X(e - I.bw / 2), Y(y === lcy ? lcy : I.Lp - lcy), 'style="stroke:var(--ambre)" stroke-dasharray="4 3"');
    const yc = mode === "repartie" ? I.Lp / 2 : I.y;
    s += LG(g - 14, Y(yc), g + 14, Y(yc), 'stroke-width="1.6"') + LG(d - 14, Y(yc), d + 14, Y(yc), 'stroke-width="1.6"') + T(g - 26, Y(yc) + 5, "A", 'font-weight="700"') + T(d + 18, Y(yc) + 5, "A", 'font-weight="700"');
    const rg = 'style="fill:var(--charge);stroke:var(--charge)"';
    if (mode === "repartie") s += RC(X(e / 2) - 88, Y(I.Lp / 2) - 15, 176, 26, 'rx="4" fill="#fff" stroke="#2b6cb0"') + T(X(e / 2), Y(I.Lp / 2) + 3, `${fr(I.q, 1)} kN/m² partout`, 'text-anchor="middle"');
    else {
      const lx = mode === "machine" ? I.a + I.plat : mode === "pied" ? I.plat : I.lx, ly = 2 * demi(I), marge = Math.max(0, 40 - Math.min(lx, ly) * k) / 2;
      s += `<g data-charge>` + RC(X(I.x - lx / 2) - marge, Y(I.y + ly / 2) - marge, lx * k + 2 * marge, ly * k + 2 * marge, 'fill="#fff" fill-opacity="0"') + RC(X(I.x - lx / 2), Y(I.y + ly / 2), lx * k, ly * k, `fill="#2b6cb0" fill-opacity="${mode === "ilot" ? .3 : .1}" stroke="#2b6cb0" stroke-width="1.4"`);
      if (mode !== "ilot") for (const fx of r.files) for (const y of r.rangs) s += RC(X(fx - I.plat / 2), Y(y + I.plat / 2), I.plat * k, I.plat * k, rg);
      const txt = mode === "ilot" ? `${fr(I.qs, 1)} kN/m²` : `${mode === "machine" ? "4 × " : ""}${fr(I.Q, 0)} kN`;
      s += `<text x="${X(I.x)}" y="${mode === "pied" ? Y(I.y) - I.plat * k / 2 - 7 : Y(I.y) + 5}" font-size="14" font-weight="700" fill="#1f4e79" stroke="#fff" stroke-width="4" paint-order="stroke" text-anchor="middle">${txt}</text></g>`;
      if (I.x * k > 12) s += coteH(X(0), X(I.x), y0 - 14, `${fr(I.x)} m`);
      s += coteV(Y(I.y), Y(0), d + 62, `${fr(I.y)} m`, d + 40);
    }
    for (const [i, o, p, v] of [[1, E.o1, E.e1, .84], [2, E.o2, E.e2, .16]]) s += `<g data-lit="${i}">${repere(X(e / 2), Y(I.Lp * v), i, `Ø ${fr(o, 0)} · e = ${fr(p, 0)} cm`)}</g>`;
    s += coteH(X(0), X(e), Y(0) + 34, `e = ${fr(e)} m`, Y(0) + 10) + coteV(y0, Y(0), g - 40, `Lp = ${fr(I.Lp)} m`, g - 6);
    $("plan").innerHTML = SVG(W, H, s, "Plan de la travée de dalle, des poutres, des aciers et de la charge");
    $("aidePlan").textContent = t(mode === "repartie" ? "vues.plan.partout" : "vues.plan.glisser");
    $("legPlan").innerHTML = `<span><i style="background:#cfd5dc;border-color:#16202a"></i>${t("legende.poutre")}</span><span data-lit="1"><b class="lit">1</b>${t("legende.porteurs", { o: fr(E.o1, 0), e: fr(E.e1, 0) })}</span><span data-lit="2"><b class="lit">2</b>${t("legende.repartition", { o: fr(E.o2, 0), e: fr(E.e2, 0) })}</span>${f ? `<span><i style="background:var(--bande)"></i>${t("legende.bande", { b: fr(f[0].bem) })}</span>` : ""}<span><i style="background:#f5ecdc;border:1px dashed var(--ambre)"></i>${t(ch ? "legende.chapeaux" : "legende.chapeaux_non", { o: fr(E.o3, 0), e: fr(E.e3, 0), l: fr(lc), ly: I.cotes === 4 ? t("legende.chapeaux_y", { l: fr(lcy) }) : "" })}</span><span class="aide">${t("legende.survol")}</span>`;
  }
  function coupe(I, r) {
    const e = I.e, bord = e * 0.3, W = 760, k = 560 / (e + 2 * bord), kv = 2 * k, x0 = 90 + bord * k, y0 = 92, X = x => x0 + x * k, Y = z => y0 + z * kv, g = X(-bord), d = X(e + bord), H = Y(I.hp) + 62;
    const c = [[g, Y(0)], [d, Y(0)], [d, Y(I.h)], [X(e + I.bw / 2), Y(I.h)], [X(e + I.bw / 2), Y(I.hp)], [X(e - I.bw / 2), Y(I.hp)], [X(e - I.bw / 2), Y(I.h)], [X(I.bw / 2), Y(I.h)], [X(I.bw / 2), Y(I.hp)], [X(-I.bw / 2), Y(I.hp)], [X(-I.bw / 2), Y(I.h)], [g, Y(I.h)]];
    const ac = 'style="stroke:var(--acier)"', pt = (x, z, o) => `<circle cx="${X(x)}" cy="${Y(z)}" r="${Math.max(2, o / 2000 * k * 1.4)}" style="fill:var(--acier)"/>`;
    let s = (I.chape ? RC(g, Y(-I.chape), d - g, I.chape * kv, 'fill="#fff" stroke="#8a95a0" stroke-width=".8"') : "") + `<path d="M${c.map(p => p.join(" ")).join("L")}Z" fill="#e8ebee"/><path d="M${g} ${Y(0)}H${d}M${c.slice(2).map(p => p.join(" ")).join("L")}" fill="none" stroke="#16202a" stroke-width="1.5"/>`;
    for (const x of [g, d]) s += brisee(x, Y(-I.chape) - 8, Y(I.h) + 8);
    s += LG(g + 4, Y(I.d), d - 4, Y(I.d), ac + ` stroke-width="${Math.max(2, E.o1 / 1000 * kv)}"`);
    for (let x = I.bw / 2 + E.e2 / 200; x < e - I.bw / 2; x += E.e2 / 100) s += pt(x, I.dr, E.o2);
    for (const a of [0, e]) { const b = I.bw / 2 - .03; s += RC(X(a - b), Y(.03), 2 * b * k, (I.hp - .055) * kv, `fill="none" ${ac} stroke-width="1.6" rx="3"`); const n = Math.min(E.np, 8), l = b - .015; for (let i = 0; i < n; i++) s += pt(n < 2 ? a : a - l + 2 * l * i / (n - 1), I.dp, E.op); }
    const fl = (x, lib) => { const y = Y(-I.chape); return `<path d="M${X(x)} ${y - 34}V${y - 3}m-4 -9l4 9l4 -9" fill="none" stroke="#2b6cb0" stroke-width="2"/>` + (lib ? T(X(x), y - 40, lib, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"') : ""); };
    if (mode === "machine" || mode === "pied") for (const f of r.files) s += RC(X(f - I.plat / 2), Y(-I.chape) - 3, I.plat * k, 3, 'fill="#2b6cb0"') + fl(f, r.files.length > 1 && I.a * k < 90 ? (f === r.files[0] ? "" : "") : `${mode === "machine" ? "2 × " : ""}${fr(I.Q, 0)} kN`);
    if (mode === "machine" && I.a * k < 90) s += T(X(I.x), Y(-I.chape) - 40, `2 files de 2 × ${fr(I.Q, 0)} kN`, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"');
    if (mode === "ilot" || mode === "repartie") { const [a, b] = mode === "ilot" ? [I.x - I.lx / 2, I.x + I.lx / 2] : [-bord, e + bord], n = Math.max(3, Math.round((b - a) * k / 45)); s += LG(X(a), Y(-I.chape) - 34, X(b), Y(-I.chape) - 34, 'style="stroke:var(--charge)" stroke-width="2"'); for (let i = 0; i <= n; i++) s += fl(a + (b - a) * i / n); s += T(X((a + b) / 2), Y(-I.chape) - 41, `${fr(mode === "ilot" ? I.qs : I.q, 1)} kN/m²`, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"'); }
    s += coteV(Y(0), Y(I.h), d + 26, `h = ${fr(E.h, 0)}`, d + 4) + coteV(Y(0), Y(I.d), d + 82, `d = ${fr(E.d, 1)}`, d + 30) + coteV(Y(0), Y(I.hp), g - 24, `${fr(E.hp, 0)}`, g - 4) + coteV(Y(0), Y(I.dp), g - 50, `d = ${fr(E.dp, 1)}`, g - 30);
    s += coteH(X(-I.bw / 2), X(I.bw / 2), Y(I.hp) + 24, `${fr(E.bw, 0)}`, Y(I.hp) + 5) + coteH(X(I.bw / 2), X(e - I.bw / 2), Y(I.hp) + 24, `${fr(r.R.ln * 100, 0)} entre poutres`, Y(I.h) + 8) + coteH(X(0), X(e), Y(I.hp) + 50, `entraxe ${fr(e * 100, 0)}`);
    $("coupe").innerHTML = SVG(W, H, s, "Coupe en travers des poutres");
    return r.D.i === 0 && r.DV.i === 0 ? { z: $("coupe"), X: x => X(r.R.dec + x), y2: Y(I.h), W } : null;      // règle : seulement si la travée la plus chargée est celle du dessin
  }
  // Un mètre de dalle au milieu de la portée, à l'échelle : la coupe est parallèle aux poutres, les porteurs s'y voient en bout
  function bande(I, r, Z) {
    const R = r.R, W = 760, k = Math.min(540, 210 / I.h), l = k, x0 = (W - l) / 2 - 6, y0 = 26, X = x => x0 + x * l, Y = z => y0 + z * k, H = Y(I.h) + 74, x = R.d.x, f1 = v => fr(v * 100, 1), ry = o => Math.max(2.5, o / 2000 * k);
    let s = RC(X(0), Y(0), l, I.h * k, 'fill="#e8ebee"') + RC(X(0), Y(0), l, .8 * x * k, 'fill="#2b6cb0" fill-opacity=".32"') + LG(X(0), Y(0), X(1), Y(0), 'stroke-width="1.6"') + LG(X(0), Y(I.h), X(1), Y(I.h), 'stroke-width="1.6"') + [0, 1].map(v => brisee(X(v), Y(0) - 8, Y(I.h) + 8)).join("");
    s += LG(X(0) - 6, Y(x), X(1) + 6, Y(x), 'style="stroke:var(--acier)" stroke-width="1.6" stroke-dasharray="7 4"') + `<g data-lit="2">${LG(X(0) + 5, Y(I.dr), X(1) - 5, Y(I.dr), `style="stroke:var(--acier)" stroke-width="${Math.max(2, I.o2 / 1000 * k)}" stroke-opacity=".6"`)}</g>`;
    const n = Math.floor(.499 / I.e1), pos = Array.from({ length: 2 * n + 1 }, (_, i) => .5 + (i - n) * I.e1); for (const p of pos) s += `<circle data-lit="1" cx="${X(p)}" cy="${Y(I.d)}" r="${ry(I.o1)}" style="fill:var(--acier)"/>`;
    s += coteV(Y(0), Y(x), X(0) - 22, `x = ${f1(x)}`, X(0) - 4) + coteV(Y(0), Y(I.h), X(0) - 60, `h = ${fr(E.h, 0)}`, X(0) - 26) + coteV(Y(0), Y(I.d), X(1) + 30, `d = ${f1(I.d)}`, X(1) + 4) + coteV(Y(I.d - R.d.z), Y(I.d), X(1) + 64, `z = ${f1(R.d.z)}`, X(1) + 34);
    if (pos.length > 1) s += coteH(X(pos[n]), X(pos[n + 1] ?? pos[n]), Y(I.h) + 26, `e = ${fr(E.e1, 0)}`, Y(I.h) + 5);
    s += coteH(X(0), X(1), Y(I.h) + 56, "100", Y(I.h) + 12);
    const leg = (f, x, l) => `<span${l ? ` data-lit="${l}"` : ""}><i style="${f}"></i>${x}</span>`, v = (c, o) => t("vues.bande." + c, o), a = (S, A) => ({ a: fr(A * 1e4), r: S.requis === null ? "—" : fr(S.requis * 1e4) });
    $("bande").innerHTML = SVG(W, H, s, "Coupe d'un mètre de dalle : aciers, béton comprimé, axe neutre et bras de levier") + `<div class="legende">${leg("background:var(--acier);border-radius:50%;width:10px;height:10px", v("porteurs", { o: fr(I.o1, 0), e: fr(E.e1, 0), ...a(Z.X, I.As) }), 1)}${leg("border:0;border-top:3px solid var(--acier);height:0;opacity:.6", v("repartition", { o: fr(I.o2, 0), e: fr(E.e2, 0), ...a(Z.Y, I.Asr) }), 2)}${leg("background:#b3cae5", v("comprime", { x: f1(.8 * x) }))}${leg("border:0;border-top:2px dashed var(--acier);height:0", v("neutre", { x: f1(x) }))}<span>${v("enrobage", { c: fr((I.h - I.d) * 1000 - E.o1 / 2, 0) })}</span></div>`;
  }
  function grandeurs(I, r, Z) {
    const R = r.R, D = r.D, P = r.P, v = (k, o) => t("vues.grandeurs." + k, o), n = (k, f, x, c = "") => `<tr><td>${v(k)}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`, cm = x => `${fr(x * 100, 1)} cm`, f1 = x => fr(x, 1), ilot = I.mode === "ilot";
    const pas = (k, e, m) => n(k, `≤ ${fr(m * 100, 0)} cm (9.3.1.1)`, `${fr(e * 100, 0)} cm`, e <= m + 1e-9 ? "ok" : "nok");
    $("grandeurs").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("dalle")}</th><th></th></tr>` + n("pu", ilot ? "1,35 g" : "p<sub>u</sub> = 1,35 g + 1,5 q", `${fr(D.u)} kN/m²`) + n(Z.quatre ? "Mx" : "MEd", Z.quatre ? "M<sub>x</sub>" : "M<sub>Ed</sub>", `${f1(Z.X.M)} kN·m/m`) + (Z.quatre || Z.Y.M ? n(Z.quatre ? "My" : "Mt", Z.quatre ? "M<sub>y</sub>" : "M<sub>Ed,t</sub>", `${f1(Z.Y.M)} kN·m/m`) : "") + n("VEd", "V<sub>Ed</sub>", `${f1(r.DV.court ? r.DV.VEy : r.DV.VEd)} kN/m`) + n("d", "d", cm(I.d)) + n("z", "z = d − 0,4 x", cm(R.d.z)) + n("x", "x", cm(R.d.x)) + pas("pas1", I.e1, Z.s1) + pas("pas2", I.e2, Z.s2) + `</table></div><div><table class="grandeurs"><tr><th>${v("poutre")}</th><th></th></tr>` + n("gp", "g<sub>p</sub>", `${f1(R.gp)} kN/m`) + n("beff", "b<sub>eff</sub>", `${fr(R.beff)} m`) + n("MEd", "M<sub>Ed</sub>", `${f1(P.MEd)} kN·m`) + n("VEd", "V<sub>Ed</sub>", `${f1(r.PV.VEd)} kN`) + n("d", "d", cm(I.dp)) + n("z", "z", cm(R.p.z)) + n("x", "x", cm(R.p.x)) + `</table></div></div>`;
  }
  // Ce qu'il faudrait dans la dalle pour la charge étudiée, à côté de ce qui est relevé
  function armer(I, r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), cm = x => `${fr(x * 1e4)} cm²/m`, l = (n, f, x, c = "") => `<tr><td>${n}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`;
    const sens = (S, nom, A, o, e, min) => `<div><table class="grandeurs"><tr><th>${nom}</th><th>${v("section")}</th></tr>${l(v("flexion"), S.M ? `M<sub>Ed</sub> = ${fr(S.M, 1)} kN·m/m` : v("sans"), S.As === null ? "—" : cm(S.As))}${l(v("minimum"), min, cm(S.min))}${l(`<b>${v("releve")}</b>`, `Ø ${fr(o, 0)}, ${fr(e * 100, 0)} cm`, `<b>${cm(A)}</b>`, S.requis !== null && A >= S.requis * .9999 ? "ok" : "nok")}</table></div><div>${S.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>${v("section")}</th><th>${v("ecart")}</th></tr>${S.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${v("pas", { o: c.o, s: fr(c.s * 100, 0) })}${i ? "" : `</b> <span class="num">${v("proche")}</span>`}</td><td>${cm(c.A)}</td><td>+${fr((c.A / S.requis - 1) * 100, 0)} %</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`}</div>`;
    const nappes = Z.poses.length ? `<table class="grandeurs"><tr><th>${v("treillis")}</th><th>${v("porteurs")}</th><th>${v("repartition")}</th></tr>${Z.poses.map((p, i) => `<tr><td>${i ? p.nom : `<b>${p.nom}</b>`}${p.annee ? ` (${p.annee})` : ""}${i ? "" : ` <span class="num">${v("proche")}</span>`}</td><td>${cm(p.As)}</td><td>${cm(p.Asr)}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("sans_treillis")}</p>`;
    $("armatures").innerHTML = `<div class="deux">${sens(Z.X, v("porteurs"), I.As, I.o1, I.e1, "9.2.1.1")}${sens(Z.Y, v("repartition"), I.Asr, I.o2, I.e2, Z.quatre ? "9.2.1.1" : v("vingt"))}</div>${nappes}<p class="aide">${v("hypotheses")}${Z.quatre ? ` ${v("angles")}` : ""}</p>`;
  }
  function elevation(I, r) {
    const W = 760, x0 = 96, k = 580 / I.Lp, kv = Math.min(k, 95 / I.hp), y0 = 70, X = x => x0 + x * k, Y = z => y0 + z * kv, P = r.P, H = Y(I.hp) + 74, ac = 'style="stroke:var(--acier)"', rg = 'style="stroke:var(--charge)" stroke-width="2"', b = .1;
    let s = RC(X(-b), Y(0), (I.Lp + 2 * b) * k, I.hp * kv, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + LG(X(-b), Y(I.h), X(I.Lp + b), Y(I.h), 'stroke-width=".8" stroke-dasharray="6 3"');
    for (let x = I.s / 2; x < I.Lp; x += I.s) s += LG(X(x), Y(.03), X(x), Y(I.hp - .025), ac + ' stroke-width="1"');
    s += LG(X(-b + .03), Y(I.dp), X(I.Lp + b - .03), Y(I.dp), ac + ' stroke-width="3"');
    for (const x of [0, I.Lp]) s += `<path d="M${X(x)} ${Y(I.hp)}l-8 14h16z" fill="#fff" stroke="#16202a"/>`;
    const fl = (x, h) => `<path d="M${X(x)} ${Y(0) - h}V${Y(0) - 2}m-4 -8l4 8l4 -8" fill="none" ${rg}/>`, nappe = (a, c, h, lib) => { let o = LG(X(a), Y(0) - h, X(c), Y(0) - h, rg); const n = Math.max(2, Math.round((c - a) * k / 34)); for (let i = 0; i <= n; i++) o += fl(a + (c - a) * i / n, h); return o + T(X((a + c) / 2), Y(0) - h - 7, lib, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"'); };
    const c = P.cas, autour = r.q * I.e;
    if (autour) s += c.P.length || c.r.length ? nappe(0, I.Lp, 18, "") + T(X(0), Y(0) - 25, `autour : ${fr(autour, 1)} kN/m`, 'style="fill:var(--charge)"') : nappe(0, I.Lp, 26, `${fr(autour, 1)} kN/m`);
    for (const [, y] of c.P) s += fl(y, 36) + T(X(y), Y(0) - 42, `${fr(P.reac, 1)} kN`, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"');
    for (const [, a, z] of c.r) s += nappe(a, z, 32, `${fr(P.S * r.qs, 1)} kN/m`);
    s += coteV(Y(0), Y(I.hp), X(-b) - 24, `${fr(E.hp, 0)} cm`, X(-b) - 4) + coteH(X(0), X(I.Lp), Y(I.hp) + 40, `Lp = ${fr(I.Lp)} m`, Y(I.hp) + 18) + T(X(0), Y(I.hp) + 64, `${fr(E.np, 0)} barres Ø ${fr(E.op, 0)} en bas ; cadres Ø ${fr(E.oc, 0)} tous les ${fr(E.ec, 0)} cm`, 'style="fill:var(--acier)"');
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutre, de ses aciers et de ses charges");
    return { z: $("elev"), X, y2: Y(I.hp), W };
  }
  function graphes(I, r, rC, rE) {
    const D = r.D, DV = r.DV, P = r.P, R = r.R, p = D.plaque?.retenue ? D.plaque : null; let M = D.M;
    if (p) { const n = D.M.length - 1, xs = D.M.map((_, i) => R.L * i / n), a = plaque(R.L, I.Lp, [[p.u, 0, R.L, 0, I.Lp], ...p.C.rects.map(([q, ...z]) => [q * p.c, ...z])], xs, [p.y]); M = a.x.map(v => v[0]); }
    $("tgD").textContent = t("vues.efforts.dalle", { L: fr(R.L) }); $("tgP").textContent = t("vues.efforts.poutre", { L: fr(I.Lp) });
    $("gD").innerHTML = trace(R.L, M, diagV(R.L, DV.casV), D.f.w, R.d.MRd, R.v.VRd, D.f.l250, "kN·m/m", "kN/m");
    $("gP").innerHTML = trace(I.Lp, P.M, diagV(I.Lp, r.PV.cas), P.f.w, R.p.MRd, R.pv.VRd, P.f.l250, "kN·m", "kN");
    lire($("gD"), R.L, M, diagV(R.L, DV.casV), D.f.w, "kN·m/m", "kN/m", rC); lire($("gP"), I.Lp, P.M, diagV(I.Lp, r.PV.cas), P.f.w, "kN·m", "kN", rE);
    if (!rC) $("coupe").onpointermove = $("coupe").onpointerdown = null;
  }
  function deroule(I, r, Z) {
    const R = r.R, D = r.D, P = r.P, { h3, li, html } = tableau(t);
    const f2 = v => fr(v, 2), f1 = v => fr(v, 1), cm2 = a => fr(a * 1e4, 2);
    h3(t("calcul.charges_permanentes_et_portees"));
    li("poids_de_la_dalle", "g = 25 h + revêtement", `25 × ${f2(I.h)} + ${f2(I.grev)}`, `${f2(R.g)} kN/m²`);
    li("poids_porte_par_la_poutre", "g<sub>p</sub> = g e + 25 b (h<sub>p</sub> − h)", `${f2(R.g)} × ${f2(I.e)} + 25 × ${f2(I.bw)} × ${f2(I.hp - I.h)}`, `${f2(R.gp)} kN/m`);
    li("portee_de_calcul_de_la", "L = l<sub>n</sub> + 2 min(h/2 ; b/2)", `${f2(R.ln)} + 2 × ${fr(R.ai, 3)}`, `${f2(R.L)} m`);
    h3(t("calcul.ce_que_la_dalle_peut"));
    li("resistances_de_calcul", "f<sub>cd</sub> = f<sub>ck</sub> / 1,5 ; f<sub>yd</sub> = f<sub>yk</sub> / 1,15", `${f1(I.fck)} / 1,5 ; ${fr(I.fyk, 0)} / 1,15`, `${f1(R.fcd)} et ${fr(R.fyd, 0)} MPa`);
    li("section_d_acier_relevee", "A<sub>s</sub> = (π Ø² / 4) / espacement", `Ø ${fr(E.o1, 0)} tous les ${f1(E.e1)} cm`, `${cm2(I.As)} cm²/m`);
    li("sigma", "σ<sub>s</sub> = min(f<sub>yd</sub> ; 0,0035 E<sub>s</sub> (d − x) / x)", `min(${fr(R.fyd, 0)} ; 0,0035 × 200 000 × (${fr(R.d.x / R.d.xd, 3)} − ${fr(R.d.x, 3)}) / ${fr(R.d.x, 3)})`, `${fr(R.d.sig, 0)} MPa`);
    li("moment_resistant", "M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z, avec z = d − 0,4 x", `${f1(R.d.F)} kN × ${fr(R.d.z, 3)} m`, `${f1(R.d.MRd)} kN·m/m`);
    li("tranchant_resistant", "V<sub>Rd,c</sub> = max(0,12 k (100 ρ f<sub>ck</sub>)<sup>1/3</sup> ; v<sub>min</sub>) d", `max(${fr(R.v.v, 3)} ; ${fr(R.v.vmin, 3)}) MPa × ${fr(I.d, 3)} m ; ${fr(E.anc, 0)} % des porteurs comptés dans ρ`, `${f1(R.v.VRd)} kN/m`);
    h3(t("calcul.ce_que_la_charge_demande"));
    const p = D.plaque;
    if (p) { li("plaque", "plaque élastique sur quatre appuis, L<sub>x</sub> × L<sub>y</sub>, coefficient de Poisson nul", `${f2(R.L)} × ${f2(I.Lp)} m`, `x = ${f2(p.x)} ; y = ${f2(p.y)} m`); li("plaque_m", "m<sub>x</sub> ; m<sub>y</sub> ; m<sub>xy</sub> (torsion)", `${f1(p.mx)} ; ${f1(p.my)} ; ${f1(p.xy)} kN·m/m, pour ${f1(R.d.MRd)} et ${f1(R.t.MRd)}`, pct(p.t)); li("plaque_choix", "deux équilibres possibles : le plus favorable suffit", t(p.retenue ? "calcul.plaque_oui" : "calcul.plaque_non"), ""); }
    if (D.files && !p?.retenue) D.files.forEach((z, n) => {
      li(["file_appui", { n: n + 1 }], "b<sub>m</sub> = largeur de la charge + 2 (h + chape)", `${z.deux ? "deux pieds réunis" : "un pied seul"}`, `${f2(z.bm)} m`);
      li(["file_bande", { n: n + 1 }], "b<sub>em</sub> ≤ b<sub>m</sub> + 2 a (1 − a/L), limitée par les aciers de répartition", `au plus ${f2(z.bx)} m, à a = ${f2(z.pos)} m de l'appui`, `${f2(z.bem)} m`);
      li(["file_charge", { n: n + 1 }], "P = 1,5 Q / b<sub>em</sub>", `${f1(z.Q)} / ${f2(z.bem)}`, `${f1(z.Q / z.bem)} kN/m`);
    });
    li("charge_repartie_a_l_elu", I.mode === "ilot" ? "1,35 g (l'îlot et le stockage s'y ajoutent sur leur emprise)" : "1,35 g + 1,5 q", `1,35 × ${f2(R.g)}${I.mode === "ilot" ? "" : ` + 1,5 × ${f2(r.q)}`}`, `${f2(D.u)} kN/m²`);
    if (D.Ma > 0) li("chapeaux", "M<sub>a</sub> = min(M<sub>Rd</sub> des chapeaux ; la moitié du moment sans continuité)", `min(${f1(R.Hd.MRd)} ; …)`, `${f1(D.Ma)} kN·m/m`);
    if (!p?.retenue) li("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", `${f1(D.MEd)} / ${f1(R.d.MRd)}`, pct(D.tM));
    if (D.files && !p?.retenue) li("aciers_de_repartition", "M<sub>Ed,t</sub> = Q<sub>Ed</sub> (b<sub>em</sub> − b<sub>m</sub>) / (8 a<sub>m</sub>), comparé à M<sub>Rd,t</sub>", `a<sub>m</sub> = ${f2(r.am)} m ; ${f1(D.trans * R.t.MRd)} / ${f1(R.t.MRd)} kN·m/m`, pct(D.trans));
    li("tranchant", "V<sub>Ed</sub> / V<sub>Rd,c</sub>", r.DV.court ? `${f1(r.DV.VEy)} / ${f1(R.vy.VRd)}, ${t("calcul.petit_cote")}` : `${f1(r.DV.VEd)} / ${f1(R.v.VRd)}`, pct(r.DV.tV));
    if (r.po) li("poinconnement", "v<sub>Ed</sub> = 1,5 Q / (u<sub>1</sub> d), u<sub>1</sub> à 2 d de la platine", `${f1(1.5 * r.Q)} kN / (${f2(r.po.u1)} × ${fr(r.po.d, 3)} m²) = ${f2(r.po.vEd)} MPa, pour ${f2(r.po.vRd)} MPa`, pct(r.po.taux));
    h3(t("calcul.la_poutre"));
    li("largeur_de_dalle_qui_aide", "b<sub>eff</sub> = b + 2 min(0,2 b<sub>i</sub> + 0,1 L<sub>p</sub> ; 0,2 L<sub>p</sub> ; b<sub>i</sub>)", `${f2(I.bw)} + 2 × ${fr(R.bei, 3)}`, `${f2(R.beff)} m`);
    li("sigma", "σ<sub>s</sub> = min(f<sub>yd</sub> ; 0,0035 E<sub>s</sub> (d − x) / x)", `min(${fr(R.fyd, 0)} ; 0,0035 × 200 000 × (${fr(R.p.x / R.p.xd, 3)} − ${fr(R.p.x, 3)}) / ${fr(R.p.x, 3)})`, `${fr(R.p.sig, 0)} MPa`);
    li("moment_resistant_2", "M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z", `${cm2(I.Asp)} cm² ; ${f1(R.p.F)} kN × ${fr(R.p.z, 3)} m ; axe neutre dans ${R.p.ame ? "l'âme" : "la dalle"}`, `${f1(R.p.MRd)} kN·m`);
    li("tranchant_resistant_2", "V<sub>Rd</sub> = min(V<sub>Rd,s</sub> ; V<sub>Rd,max</sub>), cot θ = 2,5", `min(${f1(R.pv.VRds)} ; ${f1(R.pv.VRdmax)}) kN ; avec des bielles à 45°, les cadres seuls : ${f1(R.pv.VRds / R.pv.cot)} kN`, `${f1(R.pv.VRd)} kN`);
    if (P.reac) li("part_de_la_charge_sur", "chaque pied se partage entre deux poutres, selon sa distance", `${f1(P.reac)} kN, non pondérés, par rangée de pieds`, `${f1(P.reac * r.rangs.length)} kN`);
    if (P.S) li("part_de_l_ilot_sur", "largeur équivalente × charge de l'îlot", `${f2(P.S)} m × ${f1(r.qs)} kN/m²`, `${f1(P.S * r.qs)} kN/m`);
    if (P.Ma > 0) li("chapeaux", "M<sub>a</sub> = min(M<sub>Rd</sub> des chapeaux ; la moitié du moment sans continuité)", `min(${f1(R.Hp.MRd)} ; …), sur ${I.cont} appui${I.cont > 1 ? "s" : ""}`, `${f1(P.Ma)} kN·m`);
    li("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", `${f1(P.MEd)} / ${f1(R.p.MRd)}`, pct(P.tM));
    li("tranchant", "V<sub>Ed</sub> / V<sub>Rd</sub>", `${f1(r.PV.VEd)} / ${f1(R.pv.VRd)}`, pct(r.PV.tV));
    h3(t("calcul.les_fleches_fluage_compris"));
    li("module_du_beton_de_longue", "E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)", `dalle : φ = ${f2(R.phiD)} ; poutre : φ = ${f2(R.phiP)}`, `${fr(R.Ed / 1000, 1)} et ${fr(R.Ep / 1000, 1)} GPa`);
    for (const [n, x, s] of [["dalle", R.retD, R.sd], ["poutre", R.retP, R.sp]]) { li(["retrait", { ou: t("parties." + n) }], "ε<sub>cs</sub> = k<sub>h</sub> ε<sub>cd,0</sub> + ε<sub>ca</sub>", `${f2(x.kh)} × ${fr(x.cd0 * 1000, 3)} ‰ + ${fr(x.ca * 1000, 3)} ‰`, `${f2(x.cs * 1000)} ‰`); li(["courbure", { ou: t("parties." + n) }], "1 / r<sub>cs</sub> = ε<sub>cs</sub> (E<sub>s</sub> / E<sub>c,eff</sub>) A<sub>s</sub> (d − x) / I", t("calcul.courbure_etats"), `${f2(s.k1 * 1000)} et ${f2(s.k2 * 1000)} ‰/m`); }
    for (const [n, f] of [["dalle", D.f], ["poutre", P.f]]) { li(["fleche_totale", { ou: t("parties." + n) }], "limite L / 250", `${f1(f.max)} mm pour ${f1(f.l250)} mm`, pct(f.max / f.l250)); li(["fleche_ajoutee", { ou: t("parties." + n) }], "limite L / 500", `${f1(f.ajout)} mm pour ${f1(f.l500)} mm`, pct(f.ajout / f.l500)); }
    h3(t("calcul.t6"));
    for (const [n, S] of [["porteurs", Z.X], ["repartition", Z.Y]]) {
      li(["requise", null, `${t("calcul.requise")} : ${t("vues.armatures." + n).toLowerCase()}`], "M<sub>Rd</sub>(A<sub>s</sub>) = M<sub>Ed</sub>", `${f1(S.M)} kN·m/m`, S.As === null ? "—" : `${cm2(S.As)} cm²/m`);
      li("minimum", n === "porteurs" || Z.quatre ? "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) d (9.2.1.1)" : t("vues.armatures.vingt"), "", `${cm2(S.min)} cm²/m`);
      if (S.choix[0]) li("commerce", t("vues.armatures.pas", { o: S.choix[0].o, s: fr(S.choix[0].s * 100, 0) }), "", `${cm2(S.choix[0].A)} cm²/m`);
    }
    if (Z.poses[0]) li("treillis", Z.poses[0].nom, `${cm2(Z.poses[0].As)} et ${cm2(Z.poses[0].Asr)} cm²/m`, pct(Z.poses[0].taux));
    derouleUsage(t, { h3, li }, r.V, I.chariot, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "machine", "pied", "ilot"],
    visible: { repartie: ["q", "psi2"], machine: ["Q", "plat", "a", "c", "x", "y", "q", "psi2"], pied: ["Q", "plat", "x", "y", "q", "psi2"], ilot: ["qs", "lx", "ly", "x", "y", "q", "psi2"] },
    surMode: (E, mode) => { if (mode === "repartie" && !E.q) E.q = 2.5; if (mode !== "repartie" && E.q === 2.5) E.q = 0; },
    choix: { chariot: CHARIOT, pneus: PNEUS, barre: BARRE, cotes: ["2", "4"], cont: ["0", "1", "2"] }, plies: ["appuis", "etat", "usage"], caches: (E, m, C) => [...cachesUsage(C, m, ["repartie"]), ...(C.cont === "0" ? ["nh", "oh", "dh"] : []), ...(E.o3 ? [] : ["e3", "d3"])],
    communs: { Qk: "Qk", fck: "fck", fyk: "fyk", barre: "barre", q: "q", Q: "Q", plat: "plat", psi2: "psi2" }, genres: { essieu: "charge", Qk: "charge", e: "portee", Lp: "portee", h: "epaisseur", d: "d", dp: "d", d3: "d", dh: "d", grev: "revetement", fck: "beton", fyk: "acier", Q: "charge", qs: "charge", q: "charge" },
    anciens: anciennes, aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "pneus", PNEUS)}`, materiaux: liste(t, "barre", BARRE), geometrie: liste(t, "cotes", ["2", "4"]), aciers: maille.html, appuis: liste(t, "cont", ["0", "1", "2"]) },
    remise: () => maille.remise(), branche({ poser }) { maille.branche(poser); },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), m = demi(I), non = erreurs(I).length; if (!non && mode !== "repartie") { I.x = borne(I.x, 0, I.e); I.y = borne(I.y, m, I.Lp - m); } [E, mode] = g; return non ? null : verifier(I, 1, { n: 360 }).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; maille.suivre(E);
      const I = donnees(), err = erreurs(I), m = demi(I);
      if (err.length) return { bloque: err };
      if (mode !== "repartie") { I.x = borne(I.x, 0, I.e); I.y = borne(I.y, m, I.Lp - m); }
      const r = verifier(I);
      const Z = armaturesDalle(I, r, panneaux); plan(I, r); bande(I, r, Z); survoler($("plan"), $("legPlan"), $("bande")); grandeurs(I, r, Z); armer(I, r, Z); const rC = coupe(I, r), rE = elevation(I, r); graphes(I, r, rC, rE); deroule(I, r, Z);
      const ponctuel = mode === "machine" || mode === "pied";
      const c = S => S.requis === null ? "—" : `${fr(S.requis * 1e4)} cm²/m`, resume = [elancement(t, E.e, E.h / 100, "dalle"), ["requis1", c(Z.X)], ["releve1", `Ø ${fr(E.o1, 0)}, ${fr(E.e1, 0)} cm`], ["requis2", c(Z.Y)], ["releve2", `Ø ${fr(E.o2, 0)}, ${fr(E.e2, 0)} cm`], ["moment", `${fr(r.D.MEd, 1)} / ${fr(r.R.d.MRd, 1)} kN·m/m`, r.D.tM > 1 ? "non" : ""], ["poutre", `${fr(r.P.MEd, 1)} / ${fr(r.R.p.MRd, 1)} kN·m`, r.P.tM > 1 ? "non" : ""]];
      return { V: r.V, interne: [...section(r.R.d, I.As, I.d, 1, 1, I.h, r.R.fcd), ...section(r.R.p, I.Asp, I.dp, I.bw, r.R.beff, I.h, r.R.fcd)], resume, groupes: ["dalle", "poutre"], avis: avis(I, r), adm: admissible(I), unite: t("unites." + mode), decimales: ponctuel ? 0 : 1, lieu: true, depart: { x: I.x, y: I.y },
        glisser: (E, d, dx, dy) => { E.x = pas5(borne(d.x + dx / ech, 0, E.e)); E.y = borne(pas5(d.y - dy / ech), m, E.Lp - m); } };
    },
  };
};
