// linteau.js — onglet « Linteau », en béton armé, existant, sous un mur en maçonnerie. Les textes sont dans textes/15-linteau.md.
import { section } from "./moteur-interne.js";
import { appuis as appuisDe, asMin, diagV, momentEn, reste } from "./moteur.js";
import { verifier, admissible, perteLimite, tauxPerte, carbonatation } from "./moteur-linteau.js";
import { appareil, dimensions } from "./appareil.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, nappe, coteH, coteV, trace, lire, tableau, borne, pas5, liste, avisEtat, brisee, briseeH, classe, BARRE, anciennes } from "./commun.js";

export const champs = {
  ouverture: [["L0", "m", 1.8, .4, 8], ["b", "cm", 40, 8, 120], ["h", "cm", 25, 8, 150], ["a", "cm", 25, 3, 150]],
  aciers: [["n", "nb", 4, 1, 20], ["o", "mm", 14, 6, 40], ["d", "cm", 21, 5, 145], ["oc", "mm", 6, 0, 16], ["ec", "cm", 15, 5, 100], ["br", "nb", 2, 1, 8], ["la", "cm", 22, 3, 150]],
  materiaux: [["fck", "MPa", 20, 8, 50], ["fyk", "MPa", 500, 200, 500]],
  mur: [["tm", "cm", 40, 8, 120], ["hm", "m", 3, 0, 20], ["gm", "kN/m³", 20, 8, 30]],
  maconnerie: [["fb", "MPa", 12, 1, 150], ["fm", "MPa", 2, .1, 20], ["fk", "MPa", 1.5, .1, 30], ["gM", "", 3, 1.5, 6], ["Lt", "m", 1.2, .1, 50], ["Hp", "m", 2.1, .3, 12]],
  etat: [["r", "mm", 0, 0, 40], ["rc", "mm", 0, 0, 16], ["wf", "mm", 0, 0, 20], ["fl", "mm", 0, 0, 200], ["dc", "mm", 0, 0, 150], ["c", "mm", 25, 0, 100], ["age", "ans", 60, 1, 150]],
  charge: [["g", "kN/m", 8, 0, 300], ["q", "kN/m", 8, 0, 300], ["PG", "kN", 5, 0, 1000], ["PQ", "kN", 15, 0, 1000], ["x", "m", .9, 0, 8], ["psi2", "", .3, 0, 1]],
};
const DECHARGE = ["triangle", "hauteur"], MATIERE = ["brique", "pierre", "connue"], JOINT = ["oui", "non"], BOUT = ["0", "1"], PERTES = [0, .5, 1, 1.5, 2, 3];
export default ({ $, t, C }) => {
  let E, mode, ech = 1;
  const donnees = () => ({ mode, L0: E.L0, a: E.a / 100, b: E.b / 100, h: E.h / 100, d: E.d / 100, n: E.n, phi: reste(E.o, E.r) / 1000, phi0: E.o / 1000, phic: reste(E.oc, E.rc) / 1000, br: E.br, s: E.ec / 100, la: E.la / 100, crosse: +C.bout, fck: E.fck, fyk: E.fyk, barre: C.barre, tm: E.tm / 100, hm: E.hm, gm: E.gm, decharge: C.decharge, g: E.g, q: E.q, PG: E.PG, PQ: E.PQ, x: E.x, psi2: E.psi2, matiere: C.matiere, joint: C.joint !== "non", fb: E.fb, fm: E.fm, fk: E.fk, gM: E.gM, Lt: E.Lt, Hp: E.Hp });
  const erreurs = I => [...(I.d >= I.h ? ["d"] : []), ...(I.a > I.Lt + 1e-9 ? ["trumeau"] : []), ...(I.la > I.a + .5 ? ["ancrage_long"] : [])].map(k => t("alertes." + k));
  const nom = id => t("verifs." + id).split("|")[0].trim(), leg = (f, x) => `<span>${f ? `<i style="${f}"></i>` : ""}${x}</span>`, halo = 'paint-order="stroke" style="stroke:#fff;stroke-width:4px"', rouge = "paint-order=\"stroke\" stroke=\"#fff\" stroke-width=\"4\"";

  // Élévation : l'ouverture, le linteau, le mur en blocs, et la part du mur qu'il porte
  function elevation(I, r) {
    const W = 776, v = (k, o) => t("vues.elev." + k, o), c = r.C, bord = Math.max(I.a + .12, .22 * I.L0), large = I.L0 + 2 * bord, vu = Math.min(I.hm, Math.max(.6, c.ht * 1.12)), coupe = vu < I.hm - 1e-6, sous = Math.max(.35 * I.L0, .5), k = Math.min(560 / large, 430 / (vu + I.h + sous)), x0 = W / 2 - 20 - I.L0 * k / 2, X = x => x0 + x * k, y0 = 30 + vu * k, y1 = y0 + I.h * k, y2 = y1 + sous * k, g = X(-bord), d = X(I.L0 + bord); ech = k;
    const A = appareil(dimensions(I.matiere, E), { x: g, y: 30, l: d - g, h: y2 - 30, k: k / 100, fond: "#f7e6da" });
    let s = RC(g, 30, d - g, y2 - 30, `fill="${A ? "#fff" : "#f7e6da"}"`) + (A ? A.dessin : "") + RC(X(0), y1, I.L0 * k, y2 - y1 + 1, 'fill="#fff"');
    // Part portée par le linteau : triangle à 60° sur la portée de calcul, ou toute la hauteur du mur
    const e = (r.L - I.L0) / 2, zone = c.voute ? `M${X(-e)} ${y0}L${X(I.L0 / 2)} ${y0 - c.ht * k}L${X(I.L0 + e)} ${y0}Z` : I.hm > 0 ? `M${X(-e)} ${y0}V30H${X(I.L0 + e)}V${y0}Z` : ""; if (zone) s += `<path d="${zone}" fill="#2b6cb0" fill-opacity=".2" style="stroke:var(--charge)" stroke-width="1.8" stroke-dasharray="7 4"/>`;
    s += coupe ? briseeH(30, g - 6, d + 6) : LG(g, 30, d, 30, 'stroke-width="1.5"'); for (const x of [g, d]) s += brisee(x, 30, y2); s += briseeH(y2, g - 6, X(0)) + briseeH(y2, X(I.L0), d + 6) + LG(X(0), y1, X(0), y2, 'stroke-width="1.5"') + LG(X(I.L0), y1, X(I.L0), y2, 'stroke-width="1.5"');
    s += RC(X(-I.a), y0, (I.L0 + 2 * I.a) * k, I.h * k, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"');
    if (I.phic > 0) for (let x = I.s / 2 - I.a; x < I.L0 + I.a - .02; x += I.s) s += LG(X(x), y0 + .03 * k, X(x), y1 - .025 * k, AC + ' stroke-width="1"');
    const lb = Math.min(I.la, I.a - .02); s += LG(X(-lb), y0 + I.d * k, X(I.L0 + lb), y0 + I.d * k, AC + ' stroke-width="3"') + (I.crosse ? [[-lb, 1], [I.L0 + lb, -1]].map(([x, q]) => `<path d="M${X(x)} ${y0 + I.d * k}v${-Math.min(14, I.d * k / 2)}h${6 * q}" fill="none" ${AC} stroke-width="3"/>`).join("") : "");
    if (I.g + I.q > 0) s += nappe(X(-e), X(I.L0 + e), y0 - 2, 22, "") + T(X(I.L0 / 2), y0 - 30, v("plancher", { g: fr(I.g, 1), q: fr(I.q, 1) }), `text-anchor="middle" ${RG} ${rouge}`);
    if (mode === "ponctuelle" && I.PG + I.PQ > 0) s += "<g data-charge>" + RC(X(I.x) - 28, y0 - 92, 56, 92 + I.h * k, 'fill="#fff" fill-opacity="0"') + fleche(X(I.x), y0, 60) + T(X(I.x), y0 - 66, `${fr(I.PG + I.PQ, 0)} kN`, `text-anchor="middle" ${RG} ${rouge}`) + "</g>";
    if (I.hm > 0) s += T(X(I.L0 / 2), c.voute ? y0 - Math.max(mode === "ponctuelle" ? 96 : 56, c.ht * k * .42) : 60, `${fr(c.W, 1)} kN`, `text-anchor="middle" font-weight="700" ${halo}`);
    s += coteH(X(0), X(I.L0), y2 - 14, `${fr(I.L0)} m`, y2 - 22) + coteH(X(-e), X(I.L0 + e), y2 + 30, v("portee", { L: fr(r.L) }), y1 + 6) + coteV(y0, y1, d + 34, `${fr(E.h, 0)} cm`, d + 6) + (c.voute ? coteV(y0 - c.ht * k, y0, g - 24, `${fr(c.ht)} m`, X(I.L0 / 2) - 8) : "") + coteH(X(-I.a), X(0), y1 + 20, fr(E.a, 0), y1 + 4).replace("<text", `<text ${halo}`);
    $("elev").innerHTML = SVG(W, y2 + 50, s, "Mur, ouverture et linteau vus de face, avec la maçonnerie portée") + `<div class="legende">${I.hm > 0 ? leg("background:#2b6cb033;border-color:#2b6cb0", v(c.voute ? "triangle" : "tout")) : ""}${leg("", v(coupe ? "mur_coupe" : "mur", { h: fr(I.hm) }))}${leg("", v("exemple"))}</div>`;
    return { z: $("elev"), X: x => X(x - e), y2: y1, W };
  }
  // Coupe au milieu : barres, cadre, béton comprimé, profondeur carbonatée
  function coupe(I, r) {
    const W = 400, k = Math.min(210 / I.b, 270 / I.h), x0 = 200, y0 = 30, X = x => x0 + x * k, Y = z => y0 + z * k, m = I.b / 2, v = (q, o) => t("vues.coupe." + q, o), f1 = x => fr(x * 100, 1), oc = E.oc / 1000, enr = borne(I.h - I.d - E.o / 2000 - oc, .01, .08), e = Math.min(enr + oc / 2, I.b / 4, I.h / 4), dc = Math.min(E.dc / 1000, m, I.h / 2);
    let s = RC(X(-m), Y(0), I.b * k, I.h * k, 'fill="#e8ebee"') + RC(X(-m), Y(0), I.b * k, Math.min(.8 * r.R.x, I.h) * k, 'fill="#2b6cb0" fill-opacity=".32"');
    if (dc > 0) s += `<path d="M${X(-m)} ${Y(0)}H${X(m)}V${Y(I.h)}H${X(-m)}ZM${X(-m + dc)} ${Y(dc)}V${Y(I.h - dc)}H${X(m - dc)}V${Y(dc)}Z" fill="#c0563b" fill-opacity=".22" stroke="#c0563b" stroke-width=".8" stroke-dasharray="4 3"/>`;
    s += RC(X(-m), Y(0), I.b * k, I.h * k, 'fill="none" stroke="#16202a" stroke-width="1.6"') + (oc > 0 ? RC(X(-m + e), Y(e), (I.b - 2 * e) * k, (I.h - 2 * e) * k, `fill="none" ${AC} stroke-width="${Math.max(2, oc * k)}" rx="4"`) : "");
    const nb = Math.min(I.n, 12), l = m - e - oc / 2 - E.o / 2000; for (let i = 0; i < nb; i++) s += `<circle cx="${X(nb < 2 ? 0 : -l + 2 * l * i / (nb - 1))}" cy="${Y(I.d)}" r="${Math.max(3, I.phi / 2 * k)}" style="fill:var(--acier)"/>`;
    s += LG(X(-m) - 8, Y(r.R.x), X(m) + 8, Y(r.R.x), `${AC} stroke-width="1.6" stroke-dasharray="7 4"`) + coteV(Y(0), Y(I.h), X(-m) - 26, `h = ${fr(E.h, 0)}`, X(-m) - 4) + coteV(Y(0), Y(I.d), X(m) + 28, `d = ${fr(E.d, 1)}`, X(m) + 4) + coteH(X(-m), X(m), Y(I.h) + 26, `b = ${fr(E.b, 0)}`, Y(I.h) + 5);
    $("coupe").innerHTML = SVG(W, Y(I.h) + 44, s, "Coupe du linteau : aciers, béton comprimé, profondeur carbonatée") + `<div class="legende">${leg("border:0;border-top:3px solid var(--acier);height:0", v("barres", { n: fr(E.n, 0), o: fr(E.o, 0), a: fr(r.As * 1e4) }))}${leg("", oc > 0 ? v("cadres", { o: fr(E.oc, 0), s: fr(E.ec, 0) }) : v("sans_cadres"))}${leg("background:#b3cae5", v("comprime", { x: f1(.8 * r.R.x) }))}${leg("border:0;border-top:2px dashed var(--acier);height:0", v("neutre", { x: f1(r.R.x) }))}${dc > 0 ? leg("background:#c0563b38;border-color:#c0563b", v("carbonate", { d: fr(E.dc, 0) })) : ""}</div>`;
  }
  // Ce que deviennent les taux si l'acier continue de rouiller
  function rouille(I, P) {
    const v = (k, o) => t("vues.rouille." + k, o), S0 = aire(E.o) * E.n, l = PERTES.filter(p => p / 1000 < Math.min(I.phi, I.phic || I.phi) - .001);
    let s = `<table class="grandeurs"><tr>${["perte", "reste", "acier", "taux", "cause"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l.map(p => { const x = tauxPerte(I, p / 1000), o = I.phi * 1000 - p; return `<tr><td>${p ? `${fr(p, 1)} mm` : v("aujourdhui")}</td><td>Ø ${fr(o, 1)}</td><td>${fr(100 * I.n * aire(o) / S0, 0)} %</td><td class="${classe(x.taux) === "non" ? "nok" : "ok"}">${pct(x.taux)}</td><td>${nom(x.id)}</td></tr>`; }).join("")}</table>`;
    s += `<p>${P === null ? v("deja") : P.id ? v("limite", { p: fr(P.p * 1000, 1), c: nom(P.id).toLowerCase() }) : v("jamais")}</p>`;
    const K = carbonatation(E.dc, E.age, E.c); if (K) s += `<p>${v(K.restant > 0 ? "carbo_reste" : "carbo_faite", { d: fr(E.dc, 0), a: fr(E.age, 0), c: fr(E.c, 0), n: fr(Math.abs(K.restant), 0), k: fr(K.K, 1) })}</p>`; $("rouille").innerHTML = s + `<p class="aide">${v("note")}</p>`;
  }
  function grandeurs(I, r) {
    const v = k => t("vues.grandeurs." + k), n = (k, f, x) => `<tr><td>${v(k)}<div class="num">${f}</div></td><td>${x}</td></tr>`, kN = x => `${fr(x, 1)} kN`, m = x => `${fr(x, 1)} kN·m`, c = x => `${fr(x * 100, 1)} cm`;
    $("grandeurs").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("efforts")}</th><th></th></tr>` + n("W", "W", kN(r.C.W)) + n("pp", "25 b h L", kN(r.C.pp * r.L)) + n("MEd", "M<sub>Ed</sub>", m(r.MEd)) + n("VEd", "V<sub>Ed</sub>", kN(r.VEd)) + n("F", "F<sub>Ed</sub>", kN(r.K.F)) + `</table></div><div><table class="grandeurs"><tr><th>${v("resistances")}</th><th></th></tr>` + n("MRd", "M<sub>Rd</sub>", m(r.R.MRd)) + n("VRdc", "V<sub>Rd,c</sub>", kN(r.VRc)) + n("VRds", "V<sub>Rd,s</sub>", r.faible ? v("non_comptes") : kN(r.T.VRds)) + n("lbd", "l<sub>bd</sub>", c(r.K.lbd)) + n("NRd", "N<sub>Rdc</sub>", kN(r.A.NRd)) + "</table></div></div>";
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), k = r.C, G = k.pp + I.g, point = mode === "ponctuelle" && I.PG + I.PQ > 0, div = k.voute ? 6 : 8, As = `${f2(r.As * 1e4)} cm²`;
    h3(c("t1"));
    li("portee", "L = L<sub>0</sub> + 2 × min(h ; a) / 2", `${f2(I.L0)} + 2 × min(${f2(I.h)} ; ${f3(I.a)}) / 2`, `${f3(r.L)} m`);
    li("triangle", "h<sub>t</sub> = (L / 2) tan 60°", `${f3(r.L)} / 2 × 1,732`, `${f2(k.ht)} m`);
    if (k.voute) li("maconnerie", "W = ½ L h<sub>t</sub> t γ", `0,5 × ${f3(r.L)} × ${f2(k.ht)} × ${f2(I.tm)} × ${f1(I.gm)}`, `${f1(k.W)} kN`); else li("maconnerie", "W = L h<sub>mur</sub> t γ", `${f3(r.L)} × ${f2(I.hm)} × ${f2(I.tm)} × ${f1(I.gm)}`, `${f1(k.W)} kN`);
    li("permanent", "g<sub>r</sub> = 25 b h + g", `25 × ${f2(I.b)} × ${f2(I.h)} + ${f2(I.g)}`, `${f2(G)} kN/m`);
    if (point) li("moment", c("point_m"), "", `${f1(r.MEd)} kN·m`), li("tranchant", c("point_v"), "", `${f1(r.VEd)} kN`);
    else li("moment", `M<sub>Ed</sub> = 1,35 (W L / ${div} + g<sub>r</sub> L² / 8) + 1,5 q L² / 8`, `1,35 × (${f1(k.W)} × ${f3(r.L)} / ${div} + ${f2(G)} × ${f3(r.L)}² / 8) + 1,5 × ${f2(I.q)} × ${f3(r.L)}² / 8`, `${f1(r.MEd)} kN·m`), li("tranchant", "V<sub>Ed</sub> = (1,35 (W + g<sub>r</sub> L) + 1,5 q L) / 2", `(1,35 × (${f1(k.W)} + ${f2(G)} × ${f3(r.L)}) + 1,5 × ${f2(I.q)} × ${f3(r.L)}) / 2`, `${f1(r.VEd)} kN`);
    h3(c("t2"));
    li("resistances", "f<sub>cd</sub> = f<sub>ck</sub> / 1,5 ; f<sub>yd</sub> = f<sub>yk</sub> / 1,15", "", `${f1(r.fcd)} ; ${f1(r.fyd)} MPa`);
    li("section", "A<sub>s</sub> = n π Ø² / 4, avec le Ø restant", `${fr(I.n, 0)} × π × (${f1(I.phi * 1000)} mm)² / 4`, `${f2(r.As * 1e4)} cm²`);
    li("axe", "x = A<sub>s</sub> σ<sub>s</sub> / (0,8 b f<sub>cd</sub>) ; z = d − 0,4 x", "", `${f1(r.R.x * 100)} ; ${f1(r.R.z * 100)} cm`);
    li("mrd", "M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z", `${As} × ${f1(r.R.sig)} MPa × ${fr(r.R.z, 4)} m`, `${f1(r.R.MRd)} kN·m`);
    li("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", `${f1(r.MEd)} / ${f1(r.R.MRd)}`, tx("M"));
    h3(c("t3"));
    li("sans", "V<sub>Rd,c</sub>, béton seul (6.2.2)", "", `${f1(r.VRc)} kN`);
    li("cadres", "V<sub>Rd,s</sub> = (A<sub>sw</sub> / s) 0,9 d f<sub>yd</sub> × 2,5, sans dépasser V<sub>Rd,max</sub>", r.faible ? "" : `min(${f3(r.Asw * 1e4)} cm² / ${f2(I.s)} m × 0,9 × ${f3(I.d)} m × ${f1(r.fyd)} MPa × ${f3(r.T.cot)} ; ${f1(r.T.VRdmax)} kN)`, r.faible ? c("non_comptes") : `${f1(r.T.VRd)} kN`);
    li("effort_tranchant", "V<sub>Ed</sub> / max(V<sub>Rd,c</sub> ; V<sub>Rd,s</sub>)", `${f1(r.VEd)} / ${f1(r.VRd)}`, tx("V"));
    h3(c("t4"));
    li("ancrer", r.K.sans ? "F<sub>Ed</sub> = V<sub>Ed</sub> / 0,9 (sans cadres comptés)" : "F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2", r.K.sans ? `${f1(r.VEd)} / 0,9` : `${f1(r.VEd)} × ${f2(r.K.cot)} / 2`, `${f1(r.K.F)} kN`);
    li(r.K.lisse ? "longueur_lisse" : "longueur", r.K.lisse ? c(C.barre === "lisse" ? "scel" : "scel_inconnue") : "l<sub>bd</sub> = (Ø / 4) σ<sub>s</sub> / f<sub>bd</sub>, au moins l<sub>b,min</sub>", `σ<sub>s</sub> = ${f1(r.K.sig)} MPa${r.K.lisse ? "" : ` ; f<sub>bd</sub> = ${f2(r.K.fbd)} MPa`} ; l<sub>b,min</sub> = ${f1(r.K.lmin * 100)} cm`, `${f1(r.K.lbd * 100)} cm ; ${tx("K")}`);
    h3(c("t5"));
    if (I.matiere === "connue") li("fk_connue", "f<sub>k</sub>, saisie", "", `${f2(r.f.fk)} MPa`); else li("fk", `f<sub>k</sub> = K f<sub>b</sub><sup>0,7</sup> f<sub>m</sub><sup>0,3</sup>${I.joint ? ", K réduit de 20 %" : ""}`, `${f2(r.f.k)} × ${f1(r.f.fb)}<sup>0,7</sup> × ${f1(r.f.fm)}<sup>0,3</sup>`, `${f2(r.f.fk)} MPa`);
    li("fd", `f<sub>d</sub> = f<sub>k</sub> / γ<sub>M</sub>${r.f.petit < 1 ? " × (0,7 + 3 A)" : ""}`, `${f2(r.f.fk)} / ${f1(I.gM)}${r.f.petit < 1 ? ` × (0,7 + 3 × ${f3(r.f.A)})` : ""}`, `${f3(r.f.fd)} MPa`);
    li("appui", "V<sub>Ed</sub> / (β A<sub>b</sub> f<sub>d</sub>)", `${f1(r.VEd)} / (${f3(r.A.beta)} × ${fr(r.A.Ab * 1e4, 0)} cm² × ${f3(r.f.fd)} MPa)`, tx("C"));
    h3(c("t6"));
    li("module", "E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)", `${fr(r.Ecm, 0)} / (1 + ${f2(r.fluage)})`, `${fr(r.E, 0)} MPa`);
    li("fissuration", "M<sub>cr</sub> = f<sub>ctm</sub> I<sub>1</sub> / (h − x<sub>1</sub>)", "", `${f1(r.Mcr)} kN·m`);
    li("retrait", "ε<sub>cs</sub> = k<sub>h</sub> ε<sub>cd,0</sub> + ε<sub>ca</sub>", `${f2(r.ret.kh)} × ${f3(r.ret.cd0 * 1000)} ‰ + ${f3(r.ret.ca * 1000)} ‰`, `${f2(r.ret.cs * 1000)} ‰`);
    li("courbure", "1 / r<sub>cs</sub> = ε<sub>cs</sub> (E<sub>s</sub> / E<sub>c,eff</sub>) A<sub>s</sub> (d − x) / I", c("courbure_etats"), `${f2(r.s.k1 * 1000)} et ${f2(r.s.k2 * 1000)} ‰/m`);
    li("totale", "w ≤ L / 250", `${f2(r.w.max)} / ${f2(r.w.l250)}`, tx("F")); li("ajoutee", "w<sub>q</sub> ≤ L / 500", `${f2(r.w.ajout)} / ${f2(r.w.l500)}`, tx("A"));
    const K = carbonatation(E.dc, E.age, E.c); if (K) { h3(c("t7")); li("carbonatation", "d<sub>c</sub> = K √t", `${f1(E.dc)} / √${fr(E.age, 0)}`, `K = ${f2(K.K)} mm/√an`); }
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q", "psi2"], ponctuelle: ["g", "q", "PG", "PQ", "x", "psi2"] }, choix: { decharge: DECHARGE, barre: BARRE, bout: BOUT, matiere: MATIERE, joint: JOINT }, plies: ["etat"],
    communs: { fck: "fck", fyk: "fyk", barre: "barre", psi2: "psi2" }, anciens: anciennes, caches: (E, m, C) => [...(C.matiere === "connue" ? ["fb", "fm", "joint"] : ["fk"]), ...(E.dc ? [] : ["c", "age"]), ...(E.oc ? [] : ["ec", "br", "rc"])],
    aides: { aciers: liste(t, "bout", BOUT), materiaux: liste(t, "barre", BARRE), mur: liste(t, "decharge", DECHARGE), maconnerie: liste(t, "matiere", MATIERE) + liste(t, "joint", JOINT) },
    genres: { L0: "portee_courte", h: "epaisseur", d: "d", la: "appui_mur", a: "appui_mur", fck: "beton", fyk: "acier", hm: "portee_courte", fb: "bloc", fm: "mortier", fk: "maconnerie", g: "charge", q: "charge", PG: "charge", PQ: "charge" },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; I.x = Math.min(I.x, I.L0); [E, mode] = g; return non ? null : verifier(I, 1, { n: 360 }).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      if (mode === "ponctuelle" && I.x > I.L0) { I.x = I.L0; avis.push(t("alertes.ramenee")); }
      const r = verifier(I), mini = asMin(r.fctm, I.fyk, I.b, I.d);
      si(I.decharge === "triangle" && !r.C.voute, "mur_bas", { h: fr(I.hm), t: fr(r.C.ht) }); si(r.C.voute, "poussee"); si(I.b > I.tm + 1e-9, "large"); si(r.seul && r.faible, "petit"); si(!r.R.plast, "trop_acier", { s: fr(r.R.sig, 0) }); si(r.As < mini, "peu_armee", { a: fr(r.As * 1e4), m: fr(mini * 1e4) }); si(C.barre === "relief" && I.fyk < 300, "barre_douteuse"); si(I.la > I.a + 1e-9, "ancrage_appui"); si(I.matiere === "connue", "moellons");
      if (E.dc > 0) si(E.dc >= E.c, "carbonate"); avis.push(...avisEtat(t, { ...E, fm: E.fl }, [["o", "r"], ["oc", "rc"]], r.w.max));
      const P = perteLimite(I), regle = elevation(I, r); coupe(I, r); rouille(I, P); grandeurs(I, r); deroule(I, r);
      const V = diagV(r.L, r.elu); $("tgP").textContent = t("vues.efforts.portee", { L: fr(r.L) }); $("gP").innerHTML = trace(r.L, r.M, V, r.w.w, r.R.MRd, r.VRd, r.w.l250, "kN·m", "kN"); lire($("gP"), r.L, r.M, V, r.w.w, "kN·m", "kN", regle);
      const resume = [["mur", `${fr(r.C.W, 1)} kN`], ["moment", `${fr(r.MEd, 1)} / ${fr(r.R.MRd, 1)} kN·m`, r.MEd > r.R.MRd ? "non" : ""], ["tranchant", `${fr(r.VEd, 1)} / ${fr(r.VRd, 1)} kN`, r.VEd > r.VRd ? "non" : ""], ["ancrage", `${fr(r.K.lbd * 100, 0)} / ${fr(E.la, 0)} cm`, r.K.taux > 1 ? "non" : ""], ["appui", `${fr(r.VEd, 0)} / ${fr(r.A.NRd, 0)} kN`, r.VEd > r.A.NRd ? "non" : ""]];
      return { V: r.V, interne: [...section(r.R, r.As, I.d, I.b, I.b, I.h, r.fcd), ["appui", momentEn(r.L, appuisDe(r.L, r.elu)[0], r.elu), 0, "kN·m"], ["reactions", r.C.r.reduce((s, [p, a, b]) => s + p * (b - a), r.C.u * r.L), r.C.W, "kN"]], resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: mode === "ponctuelle" ? 0 : 1, lieu: mode === "ponctuelle", depart: { x: I.x }, glisser: (E, d, dx) => { E.x = pas5(borne(d.x + dx / ech, 0, E.L0)); } };
    },
  };
};
