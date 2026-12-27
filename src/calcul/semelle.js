// semelle.js — onglet « Semelle ». Les textes sont dans textes/7-semelle.md.
import { reste } from "./moteur.js";
import { verifier, admissible, armatures, dimensions, mini, nombre, BORD } from "./moteur-semelle.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, coteH, coteV, tableau, liste, avisEtat, briseeH, repere, survoler, regles, BARRE, anciennes } from "./commun.js";
import { champsSol, choixSol, communsSol, genresSol, cachesSol, aideSol, terrain, dessinSol, legendeSol, derouleSol, avisSol } from "./sol.js";

export const champs = {
  geometrie: [["A", "m", 1.2, .3, 8], ["B", "m", 1.2, .3, 8], ["h", "cm", 35, 10, 200], ["a", "cm", 30, 10, 200], ["b", "cm", 30, 10, 200], ["ht", "cm", 19, 0, 500]],
  aciers: [["oA", "mm", 10, 5, 32], ["eA", "cm", 15, 5, 40], ["dA", "cm", 30, 5, 195], ["oB", "mm", 10, 5, 32], ["eB", "cm", 15, 5, 40], ["dB", "cm", 29, 5, 195]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  sol: champsSol,
  etat: [["rA", "mm", 0, 0, 32], ["rB", "mm", 0, 0, 32], ["N0", "kN", 0, 0, 20000, 1]],
  charge: [["NG", "kN", 70, 0, 20000], ["NQ", "kN", 27, 0, 20000], ["psi2", "", .8, 0, 1, 1]],
};
export default ({ $, t, C }) => {
  let E;
  const donnees = () => ({ A: E.A, B: E.B, h: E.h / 100, a: E.a / 100, b: E.b / 100, ht: E.ht / 100, gt: 18, AsA: aire(reste(E.oA, E.rA)) * 100 / E.eA, AsB: aire(reste(E.oB, E.rB)) * 100 / E.eB, dA: E.dA / 100, dB: E.dB / 100, fck: E.fck, fyk: E.fyk, barre: C.barre, nue: C.arme === "0", N0: E.N0, psi2: E.psi2, ...terrain(E, C), NG: E.NG, NQ: E.NQ });

  const ecr = x => fr(x * 100, Math.abs(x * 100 - Math.round(x * 100)) < .01 ? 0 : 1), cm2 = x => `${fr(x * 1e4)} cm²/m`, lits = I => { const A = { k: "A", o: E.oA, e: E.eA, n: nombre(I.B, E.eA / 100), As: I.AsA, d: I.dA }, B = { k: "B", o: E.oB, e: E.eB, n: nombre(I.A, E.eB / 100), As: I.AsB, d: I.dB }; return I.dA >= I.dB ? [A, B] : [B, A]; };      // lit 1 : au plus près du sol
  const theta = (d, S) => S.deb > 0 ? Math.atan(d / S.deb) * 180 / Math.PI : 90, leg = (f, x, lit) => `<span${lit ? ` data-lit="${lit}"` : ""}>${f ? `<i style="${f}"></i>` : ""}${x}</span>`;
  function plan(I, r) {
    const W = 760, k = Math.min(480 / I.A, 330 / I.B), x0 = 380, y0 = 50 + I.B * k / 2, X = x => x0 + x * k, Y = y => y0 + y * k, H = Y(I.B / 2) + 54, a = I.a / 2, b = I.b / 2, x = r.P.x, e = BORD, L = lits(I), v = (c, o) => t("vues.plan." + c, o);
    let s = RC(X(-I.A / 2), Y(-I.B / 2), I.A * k, I.B * k, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"');
    if (!I.nue) for (const [i, l] of [...L.entries()].reverse()) {                            // barres réparties d'un bord à l'autre, au plus à l'espacement relevé
      const w = l.k === "A" ? I.B : I.A, g = []; for (let j = 0; j < l.n; j++) { const p = -w / 2 + e + (w - 2 * e) * j / (l.n - 1); g.push(l.k === "A" ? LG(X(-I.A / 2 + e), Y(p), X(I.A / 2 - e), Y(p), `${AC} stroke-width="${i ? 1.1 : 2}"`) : LG(X(p), Y(-I.B / 2 + e), X(p), Y(I.B / 2 - e), `${AC} stroke-width="${i ? 1.1 : 2}"`)); }
      s += `<g data-lit="${i + 1}">${g.join("")}</g>`;
    }
    if (x) s += RC(X(-a - x), Y(-b - x), (I.a + 2 * x) * k, (I.b + 2 * x) * k, `fill="none" style="stroke:var(--charge)" stroke-width="1.8" stroke-dasharray="7 4" rx="${x * k}"`);
    s += RC(X(-a), Y(-b), I.a * k, I.b * k, 'fill="#8a95a0" stroke="#16202a" stroke-width="1.4"');
    const g = X(-I.A / 2) - 20, d = X(I.A / 2) + 20; s += LG(g, Y(0), d, Y(0), 'stroke-width="1.1" stroke-dasharray="12 3 3 3"') + LG(g, Y(0) - 6, g, Y(0) + 6, 'stroke-width="2"') + LG(d, Y(0) - 6, d, Y(0) + 6, 'stroke-width="2"') + T(g, Y(0) - 11, "X", 'text-anchor="middle" font-weight="700"') + T(d, Y(0) - 11, "X", 'text-anchor="middle" font-weight="700"');
    if (!I.nue) L.forEach((l, i) => { s += `<g data-lit="${i + 1}">${repere(X((i ? 1 : -1) * I.A / 4), Y((i ? 1 : -1) * I.B * .34), i + 1, `Ø ${fr(l.o, 0)} · e = ${fr(l.e, 0)} cm`)}</g>`; });
    s += coteH(X(-I.A / 2), X(I.A / 2), Y(I.B / 2) + 34, `A = ${fr(I.A)} m`, Y(I.B / 2) + 5) + coteV(Y(-I.B / 2), Y(I.B / 2), X(-I.A / 2) - 50, `B = ${fr(I.B)} m`, X(-I.A / 2) - 5) + coteH(X(-a), X(a), Y(-I.B / 2) - 18, `a = ${fr(E.a, 0)} cm`) + coteV(Y(-b), Y(b), X(I.A / 2) + 62, `b = ${fr(E.b, 0)} cm`);
    $("plan").innerHTML = SVG(W, H, s, "Plan de la semelle, de ses aciers et du poteau");
    $("legPlan").innerHTML = (I.nue ? "" : L.map((l, i) => leg("", `<b class="lit">${i + 1}</b>${v(i ? "lit2" : "lit1", { n: l.n, o: fr(l.o, 0), s: l.k })}`, i + 1)).join("")) + leg("background:#8a95a0;border-color:#16202a", v("poteau", { a: fr(E.a, 0), b: fr(E.b, 0) })) + (x ? leg("border:0;border-top:2px dashed var(--charge);height:0", t("legende.contour")) : "") + leg("border:0;border-top:1px dashed #16202a;height:0", v("axe")) + (I.nue ? "" : `<span class="aide">${v("survol")}</span>`);
  }
  function coupe(I, r, Z) {
    const W = 760, k = Math.min(500 / I.A, 200 / I.h), x0 = 380, haut = Math.max(50, Math.min(90, I.ht * k + 24)), y0 = 56 + haut, X = x => x0 + x * k, Y = z => y0 + z * k, a = I.a / 2, D = I.A / 2, H = Y(I.h) + 118, e = BORD, n = 18, c = I.nue ? I.h : I.dA, L = lits(I), v = (q, o) => t("vues.coupe." + q, o), ocre = 'style="stroke:#7a4100"', th = theta(c, r.X);
    let s = I.ht ? [-1, 1].map(c => `<path d="M${X(c * D) + c * 40} ${Y(0) - Math.min(haut - 14, I.ht * k)}H${X(c * a)}V${Y(0)}H${X(c * D)}V${Y(I.h)}H${X(c * D) + c * 40}Z" fill="#f3ead9"/>`).join("") : "";
    s += RC(X(-D), Y(0), I.A * k, I.h * k, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + RC(X(-a), Y(0) - haut, I.a * k, haut, 'fill="#dfe3e8"') + LG(X(-a), Y(0) - haut, X(-a), Y(0), 'stroke-width="1.2"') + LG(X(a), Y(0) - haut, X(a), Y(0), 'stroke-width="1.2"') + briseeH(Y(0) - haut, X(-a) - 6, X(a) + 6);
    for (let i = 0; i <= 8; i++) { const f = -1 + i / 4, bord = i % 8 === 0; s += LG(X(f * a), Y(0), X(f * D), Y(c), `${ocre} stroke-width="${bord ? 2 : 1.1}"${bord ? "" : ' stroke-dasharray="6 4"'}`); }
    if (!I.nue) {
      const long = `<g data-lit="${L[0].k === "A" ? 1 : 2}">${LG(X(-D + e), Y(I.dA), X(D - e), Y(I.dA), AC + ' stroke-width="3.2"')}</g>`, nb = L.find(l => l.k === "B").n, pts = Array.from({ length: nb }, (_, j) => `<circle cx="${X(-D + e + (I.A - 2 * e) * j / (nb - 1))}" cy="${Y(I.dB)}" r="${Math.max(3.4, E.oB / 2000 * k)}" style="fill:var(--acier)"/>`).join("");
      s += long + `<g data-lit="${L[0].k === "B" ? 1 : 2}">${pts}</g>`;
      if (th < 80) { const q = 44, rd = th * Math.PI / 180, xa = X(-D), ya = Y(c); s += `<path d="M${xa + q} ${ya}A${q} ${q} 0 0 0 ${xa + q * Math.cos(rd)} ${ya - q * Math.sin(rd)}" fill="none" ${ocre} stroke-width="1.6"/>` + T(xa + q + 6, ya - 13, `θ = ${fr(th, 0)}°`, 'style="fill:#7a4100" font-weight="700" stroke="#e8ebee" stroke-width="4" paint-order="stroke"'); }
    }
    for (let i = 0; i <= n; i++) s += `<path d="M${X(-D + I.A * i / n)} ${Y(I.h) + 26}v-22m-3 6l3 -6l3 6" fill="none" stroke="#4a5662"/>`;
    s += LG(X(-D), Y(I.h) + 26, X(D), Y(I.h) + 26, 'style="stroke:#4a5662"') + fleche(X(0), Y(0) - haut - 4, 30) + T(X(0) + 14, Y(0) - haut - 24, `N<tspan font-size="9" dy="3">Ed</tspan><tspan dy="-3"> = ${fr(r.NEd, 0)} kN (ELU)</tspan>`, RG) + T(X(0) + 14, Y(0) - haut - 8, `N = ${fr(r.Nser, 0)} kN (ELS)`, 'style="fill:var(--charge)"') + T(X(D) + 8, Y(I.h) + 22, `p = ${fr(r.p, 0)} kPa`, 'font-weight="700"');
    if (r.X.deb > 0) s += coteH(X(-D), X(-a), Y(I.h) + 62, fr(r.X.deb * 100, 1), Y(I.h) + 30) + coteH(X(a), X(D), Y(I.h) + 62, fr(r.X.deb * 100, 1), Y(I.h) + 30);
    s += T(X(0), Y(I.h) + 57, `a = ${fr(E.a, 0)}`, 'text-anchor="middle"') + coteH(X(-D), X(D), Y(I.h) + 96, `A = ${fr(I.A * 100, 0)}`) + coteV(Y(0), Y(I.h), X(-D) - 60, `h = ${fr(E.h, 0)}`, X(-D) - 5) + (I.nue ? "" : coteV(Y(0), Y(I.dA), X(D) + 62, `d = ${fr(E.dA, 1)}`, X(D) + 5));
    const acier = (l, i) => v(l.k === "A" ? "long" : "coupe", { i: i + 1, n: l.n, o: fr(l.o, 0), a: fr(l.As * 1e4) }) + (Z?.A ? v("requis", { r: fr(Z[l.k].requis * 1e4) }) : "");
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la semelle : bielles, aciers et pression du sol") + `<div class="legende">${I.nue ? "" : L.map((l, i) => leg(l.k === "A" ? "border:0;border-top:3px solid var(--acier);height:0" : "background:var(--acier);border-radius:50%;width:10px;height:10px", acier(l, i), i + 1)).join("")}${leg("border:0;border-top:2px solid #7a4100;height:0", I.nue ? v("chemin") : v("bielle", { t: fr(th, 0) }))}${leg("border:0;border-top:2px solid #4a5662;height:0", v("sol", { p: fr(r.p, 0), a: fr(r.G.adm, 0) }))}${I.nue ? "" : leg("", v("enrobage", { c: fr((I.h - L[0].d) * 1000 - L[0].o / 2, 0) }))}</div>`;
  }
  // Ce qu'il faudrait pour la charge étudiée, dans chaque sens, à côté de ce qui est relevé
  function armer(I, r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), l = (n, f, x, c = "") => `<tr><td>${n}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`;
    if (!Z || Z.mince) { $("armatures").innerHTML = `<p class="aide">${v(Z ? "mince" : "nue")}</p>`; return; }
    const sens = (S, k, o, e, As) => `<div><table class="grandeurs"><tr><th>${v("sens", { s: k })}</th><th>A<sub>s</sub></th></tr>${l(v("calcul"), "T / f<sub>yd</sub>", cm2(S.calcul))}${l(v("minimum"), "9.2.1.1", cm2(S.min))}${l(`<b>${v("releve")}</b>`, `Ø ${fr(o, 0)}, ${fr(e, 0)} cm`, `<b>${cm2(As)}</b>`, As >= S.requis * .9999 ? "ok" : "nok")}</table></div><div>${S.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>A<sub>s</sub></th><th>${v("ecart")}</th></tr>${S.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${v("pas", { n: c.n, o: c.o, s: ecr(c.s) })}${i ? "" : `</b> <span class="num">${v("proche")}</span>`}</td><td>${cm2(c.A)}</td><td>+${fr((c.A / S.requis - 1) * 100, 0)} %</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`}</div>`;
    $("armatures").innerHTML = `<div class="deux">${sens(Z.A, "A", E.oA, E.eA, I.AsA)}${sens(Z.B, "B", E.oB, E.eB, I.AsB)}</div><p class="aide">${Z.P === null ? "" : v(Z.P <= 1 ? "poinc_oui" : "poinc_non", { p: pct(Z.P) }) + " "}${v("hypotheses")}</p>`;
  }
  function grandeurs(I, r, G) {
    const v = k => t("vues.grandeurs." + k), n = (k, f, x, c = "") => `<tr><td>${v(k)}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`, c1 = x => `${fr(x * 100, 1)} cm`, axb = (a, b) => `${fr(a)} × ${fr(b)} m`, assez = r.G.V.every(x => x.taux <= 1);
    $("grandeurs").innerHTML = `<table class="grandeurs">` + (G ? n("surface", v("poids_compris"), `${fr(G.S0)} m²`) + n("cotes", v("proportions"), axb(G.A0, G.B0)) + n("arrondi", G.h ? `h = ${fr(G.h * 100, 0)} cm` : v("cinq"), axb(G.A, G.B)) : n("surface", v("trop_faible"), "—")) + n("releve", `${fr(r.S)} m² ; h = ${fr(E.h, 0)} cm`, axb(I.A, I.B), assez ? "ok" : "nok") + n("pression", v("sur_admissible"), `${fr(r.p, 0)} / ${fr(r.G.adm, 0)} kPa`) + n("NEd", "1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>", `${fr(r.NEd, 0)} kN`) + (I.nue ? "" : n("d", "d<sub>A</sub> ; d<sub>B</sub>", `${c1(I.dA)} ; ${c1(I.dB)}`) + n("theta", v("deux_sens"), `${fr(theta(I.dA, r.X), 0)}° ; ${fr(theta(I.dB, r.Y), 0)}°`) + n("T", "T = N<sub>Ed</sub> (A − a) / (8 d)", `${fr(r.X.T, 0)} ; ${fr(r.Y.T, 0)} kN`)) + (r.w != null ? n("w", v("menard"), `${fr(r.w * 1000, 0)} mm`) : "") + `</table>`;
  }
  function pratique(I, r, Z) {
    if (I.nue) { $("pratique").innerHTML = `<p class="aide">${t("vues.pratique.nue")}</p>`; return; }
    const c0 = v => `${fr(v, 0)} cm`, c1 = v => `${fr(v * 100, 1)} cm`, [L1] = lits(I), enr = (I.h - L1.d) * 1000 - L1.o / 2, smax = Math.min(25, 2 * E.h), rap = Math.abs(I.A / I.B / (I.a / I.b) - 1), mA = mini(I, I.dA), mB = mini(I, I.dB);
    $("pratique").innerHTML = regles(t, [["rigideA", c1(I.dA), `≥ ${c1(r.X.dmin)}`, I.dA >= r.X.dmin], ["rigideB", c1(I.dB), `≥ ${c1(r.Y.dmin)}`, I.dB >= r.Y.dmin], ["miniA", cm2(I.AsA), `≥ ${cm2(mA)}`, I.AsA >= mA], ["miniB", cm2(I.AsB), `≥ ${cm2(mB)}`, I.AsB >= mB], ["barres", `Ø ${fr(Math.min(E.oA, E.oB), 0)}`, "≥ Ø 8", Math.min(E.oA, E.oB) >= 8], ["pas", c0(Math.max(E.eA, E.eB)), `≤ ${c0(smax)}`, Math.max(E.eA, E.eB) <= smax], ["enrobage", `${fr(enr, 0)} mm`, "≥ 30 mm", enr >= 30 - 1e-6], ["homothetie", `${fr(I.A / I.B)} ; ${fr(I.a / I.b)}`, "A / B = a / b", rap <= .1]]);
  }
  const dims = (li, c, G) => li("necessaires", "p − q<sub>0</sub> ≤ i<sub>e</sub> q<sub>net</sub> / 2,76, ou p ≤ pression admissible", `${fr(G.A0)} × ${fr(G.B0)} m, soit ${fr(G.S0)} m²`, `${fr(G.A)} × ${fr(G.B)} m`);
  function deroule(I, r, Z, G) {
    const tab = tableau(t), { h3, li, html } = tab, tx = id => pct(r.V.find(v => v.id === id).taux), c = k => t("calcul." + k), f0 = v => fr(v, 0), f1 = v => fr(v, 1), f2 = v => fr(v, 2);
    h3(c("t1"));
    li("semelle", "25 A B h", `25 × ${f2(I.A)} × ${f2(I.B)} × ${f2(I.h)}`, `${f1(r.pp)} kN`);
    li("terre", "18 (A B − a b) h<sub>t</sub>", `18 × ${f2(r.S - I.a * I.b)} × ${f2(I.ht)}`, `${f1(r.terre)} kN`);
    li("pression", "p = (N<sub>G</sub> + N<sub>Q</sub> + poids) / (A B)", `(${f1(r.Nser)} + ${f1(r.pp + r.terre)}) / ${f2(r.S)}`, `${f1(r.p)} kPa`);
    derouleSol(t, r, tab, C.methode, E);
    h3(c(I.nue ? "t_nue" : "t2"));
    li("elu", "N<sub>Ed</sub> = 1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>", `1,35 × ${f1(I.NG)} + 1,5 × ${f1(I.NQ)}`, `${f1(r.NEd)} kN`);
    if (I.nue) { li("nue", "3 σ<sub>gd</sub> (a / 0,85 h)² ≤ f<sub>ctd,pl</sub> (12.9.3)", `σ<sub>gd</sub> = ${f1(r.pd)} kPa ; a = ${f2(Math.max(r.X.deb, r.Y.deb))} m ; ${f2(r.C.a)} / ${f2(r.C.b)} MPa`, tx("C")); if (G) { h3(c("t4_nue")); dims(li, c, G); } $("calcul").innerHTML = html(); return; }
    li("rigide", "d ≥ (A − a) / 4 ; d ≥ (B − b) / 4", `${fr(I.dA * 100, 1)} ≥ ${fr(r.X.dmin * 100, 1)} cm ; ${fr(I.dB * 100, 1)} ≥ ${fr(r.Y.dmin * 100, 1)} cm`, r.rigide ? c("oui") : c("non"));
    for (const [k, S, A, a, B, d, As, i] of [["A", r.X, I.A, I.a, I.B, I.dA, I.AsA, "X"], ["B", r.Y, I.B, I.b, I.A, I.dB, I.AsB, "Y"]]) {
      li(["traction", { s: k }], `T = N<sub>Ed</sub> (${k} − ${k.toLowerCase()}) / (8 d)`, `${f1(r.NEd)} × ${f2(A - a)} / (8 × ${fr(d, 3)})`, `${f1(S.T)} kN`);
      li(["aciers", { s: k }], "T / (A<sub>s</sub> f<sub>yd</sub>)", `${f2(As * B * 1e4)} cm² × ${f0(r.fyd)} MPa = ${f1(S.R)} kN`, tx(i));
    }
    h3(c("t3"));
    if (r.P.x) {
      li("contour", "u = 2 (a + b) + 2 π x, x ≤ 2 d", `x = ${fr(r.P.x * 100, 1)} cm`, `${f2(r.P.u)} m`);
      li("reduit", "v<sub>Ed</sub> = (N<sub>Ed</sub> − pression sous le contour) / (u d)", `(${f1(r.NEd)} − ${f1(r.pd * r.P.aire)}) / (${f2(r.P.u)} × ${fr(r.d, 3)})`, `${f2(r.P.vEd)} MPa`);
      li("resistance", "v<sub>Rd</sub> = v<sub>Rd,c</sub> × 2 d / x", `${f2(r.v0)} × ${f2(2 * r.d)} / ${fr(r.P.x, 3)}`, `${f2(r.P.vRd)} MPa`);
    }
    li("poinconnement", "v<sub>Ed</sub> / v<sub>Rd</sub>", r.P.x ? "" : c("trapue"), tx("P"));
    h3(c("t4")); if (G) dims(li, c, G);
    li("minimum", "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) d (9.2.1.1)", `d = ${fr(I.dA * 100, 1)} ; ${fr(I.dB * 100, 1)} cm`, `${f2(mini(I, I.dA) * 1e4)} ; ${f2(mini(I, I.dB) * 1e4)} cm²/m`);
    if (Z?.A) for (const k of ["A", "B"]) li(["requis", { s: k }], "max(T / f<sub>yd</sub> ; minimum)", Z[k].choix[0] ? t("vues.armatures.pas", { n: Z[k].choix[0].n, o: Z[k].choix[0].o, s: ecr(Z[k].choix[0].s) }) + ` : ${f2(Z[k].choix[0].A * 1e4)} cm²/m` : "", `${f2(Z[k].requis * 1e4)} cm²/m`);
    $("calcul").innerHTML = html();
  }
  const erreurs = I => [...(!I.nue && (I.dA >= I.h || I.dB >= I.h) ? ["d"] : []), ...(I.a > I.A || I.b > I.B ? ["poteau"] : [])].map(k => t("alertes." + k));
  return {
    champs, choix: { barre: BARRE, arme: ["1", "0"], ...choixSol }, plies: ["etat"], communs: { fck: "fck", fyk: "fyk", barre: "barre", psi2: "psi2", ...communsSol }, anciens: anciennes, aides: { materiaux: liste(t, "barre", BARRE), aciers: liste(t, "arme", ["1", "0"]), sol: aideSol(t) },
    caches: (E, m, C) => [...cachesSol(C), ...(C.arme === "0" ? ["oA", "eA", "dA", "oB", "eB", "dB", "rA", "rB", "fyk", "barre"] : [])],
    genres: { A: "fouille", B: "fouille", h: "fouille_cm", dA: "fouille_cm", dB: "fouille_cm", ht: "fouille_cm", fck: "beton", fyk: "acier", NG: "charge", NQ: "charge", ...genresSol },
    evaluer(E_) { const g = E; E = E_; const I = donnees(); E = g; return erreurs(I).length ? null : verifier(I).V; }, entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; const I = donnees(), l = erreurs(I), avis = [];
      if (l.length) return { bloque: l };
      const r = verifier(I);
      if (I.nue) avis.push(t("alertes.nue")); else { if (!r.rigide) avis.push(t("alertes.souple")); if (Math.abs(I.A / I.B - I.a / I.b) > 0.1 * I.a / I.b) avis.push(t("alertes.homothetie")); avis.push(...avisEtat(t, E, [["oA", "rA"], ["oB", "rB"]])); }
      avis.push(...avisSol(t, r, E, C));
      const Z = armatures(I, r), G = dimensions(I); plan(I, r); coupe(I, r, Z); survoler($("plan"), $("legPlan"), $("coupe")); armer(I, r, Z); grandeurs(I, r, G); pratique(I, r, Z); $("sol").innerHTML = dessinSol(t, r) + `<div class="conclusion">${legendeSol(t, r)}</div>`; deroule(I, r, Z, G);
      const L = lits(I), resume = [["dims", `${fr(I.A)} × ${fr(I.B)} m`], ["h", `${fr(E.h, 0)} cm`], ...(I.nue ? [["nue", t("resume.sans")]] : L.map((l, i) => [i ? "lit2" : "lit1", `${l.n} Ø ${fr(l.o, 0)}`])), ["pression", `${fr(r.p, 0)} / ${fr(r.G.adm, 0)} kPa`, r.p > r.G.adm ? "non" : ""], ...(G ? [["utile", `${fr(G.A)} × ${fr(G.B)} m`]] : [])];
      return { V: r.V, interne: [["sol", r.p * I.A * I.B, r.Nser + r.pp + r.terre, "kN"]], resume, avis, adm: admissible(I), unite: t("unites.semelle"), decimales: 0 };
    },
  };
};
