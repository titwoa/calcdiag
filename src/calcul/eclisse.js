// eclisse.js — éclisse d'un U : vue de côté, plan de perçage et tableau des places. Partagé par les pages du bois et de la poutre en béton ; textes : vues.joint, vues.percage et vues.places de chaque page.
import { fr, pct, classe, T, LG, RC, SVG, coteH, coteV } from "./commun.js";
export const nomC = c => c.slice(1, -1) + "." + c.slice(-1), ECROU = { c46: 5, c56: 5, c68: 6, c88: 8, c109: 10 };
const BORD = 'stroke="#16202a"', ACIER = "#a9c3db";
export const contourU = (S, x, y, k, s) => { const X = v => x + s * v * k, Y = v => y + v * k, a = S.r * k, o = s > 0 ? 1 : 0; return `M${X(0)} ${Y(0)}H${X(S.b)}V${Y(S.tf)}H${X(S.tw + S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw)} ${Y(S.tf + S.r)}V${Y(S.h - S.tf - S.r)}A${a} ${a} 0 0 ${1 - o} ${X(S.tw + S.r)} ${Y(S.h - S.tf)}H${X(S.b)}V${Y(S.h)}H${X(0)}Z`; };
// valeurs() : champs saisis ; fond : couleur de la poutre ; placer : essai de l'éclisse à d'autres places. Un résultat r : { X (éclisse), S (le U), D (découpe), n (nombre de U) }
export function dessinsEclisse({ $, t, C, valeurs, fond, placer }) {
  let E = valeurs();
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
    const xa = 610, U = x => xa + x * k, bo = (x1, y1, x2, y2) => LG(x1, y1, x2, y2, 'stroke-width="3"'); s += RC(xa - 26, Y(I.R.calage === "contact" ? 0 : -14 / k), 26, h * k + (I.R.calage === "contact" ? 16 : I.R.calage === "bas" ? 14 : 28), `fill="${fond}"`) + `<path d="${contourU({ b, tw, tf, r: S.r * 1000, h }, U(0), Y(0), k, 1)}" fill="${ACIER}" ${BORD} stroke-width="1.3"/>` + RC(U(tw), Y((h - P.hp) / 2), Math.max(4, ta * k), P.hp * k, `fill="#7fa6c9" ${BORD}`) + RC(U(0), Y(h), b * k, ep, `fill="#1f4e79" ${BORD}`) + (P.deux ? RC(U(0), Y(0) - ep, b * k, ep, `fill="#1f4e79" ${BORD}`) : "");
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
    $("places").innerHTML = `<div class="table-large"><table class="grandeurs"><tr><th>${v("place")}</th><th>${v("part")}</th>${[3, 4, 6].map(n => `<th>${n} ${v("boulons")}</th>`).join("")}</tr>${Z.map((z, i) => `<tr><td>${v(noms[i])}</td><td>${fr(100 * z.part, 0)} %</td>${z.l.map((x, i) => `<td class="${classe(x.taux) === "non" ? "nok" : "ok"}">${pct(x.taux)} <span class="num">(${[3, 4, 6][i]} + ${x.nw})</span></td>`).join("")}</tr>`).join("")}</table></div><p class="aide">${v(I.R.n > 1 ? "note2" : "note")}</p>`;
  }
  const avec = f => (I, r) => { E = valeurs(); f(I, r); };
  return { dessinEclisse: avec(dessinEclisse), percage: avec(percage), places: avec(places) };
}
