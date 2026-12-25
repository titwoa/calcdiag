// filante.js — onglet « Semelle filante », pour 1 m de mur. Les textes sont dans textes/8-filante.md.
import { reste } from "./moteur.js";
import { verifier, admissible, armatures, largeur } from "./moteur-filante.js";
import { mini } from "./moteur-semelle.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, coteH, coteV, tableau, liste, avisEtat, briseeH, regles } from "./commun.js";
import { champsSol, choixSol, communsSol, genresSol, cachesSol, aideSol, terrain, dessinSol, legendeSol, derouleSol, avisSol } from "./sol.js";

export const champs = {
  geometrie: [["B", "m", .6, .2, 5], ["h", "cm", 25, 10, 200], ["t", "cm", 20, 8, 100], ["ht", "cm", 29, 0, 500], ["L", "m", 10, 1, 200], ["ex", "cm", 0, 0, 200]],
  aciers: [["o", "mm", 8, 5, 32], ["eo", "cm", 20, 5, 50], ["d", "cm", 20, 5, 195]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  sol: champsSol,
  etat: [["r", "mm", 0, 0, 32], ["N0", "kN/m", 0, 0, 5000, 1]],
  charge: [["NG", "kN/m", 30, 0, 5000], ["NQ", "kN/m", 10, 0, 5000], ["psi2", "", .8, 0, 1, 1]],
};
export default ({ $, t, C }) => {
  let E;
  const donnees = () => ({ B: E.B, t: E.t / 100, h: E.h / 100, d: E.d / 100, ht: E.ht / 100, gt: 18, ex: E.ex / 100, L: E.L, As: aire(reste(E.o, E.r)) * 100 / E.eo, fck: E.fck, fyk: E.fyk, nue: C.arme === "0", N0: E.N0, psi2: E.psi2, ...terrain(E, C), NG: E.NG, NQ: E.NQ });
  const erreurs = I => [...(!I.nue && I.d >= I.h ? ["d"] : []), ...(I.t > I.B ? ["mur"] : []), ...(I.ex > (I.B - I.t) / 2 + 1e-9 ? ["ex"] : [])].map(k => t("alertes." + k));

  const cm2 = x => `${fr(x * 1e4)} cm²/m`, ecr = x => fr(x * 100, Math.abs(x * 100 - Math.round(x * 100)) < .01 ? 0 : 1);
  function coupe(I, r, Z) {
    const W = 760, k = Math.min(420 / I.B, 200 / I.h), x0 = 380, haut = Math.max(70, Math.min(130, I.ht * k + 40)), y0 = 56 + haut, X = x => x0 + x * k, Y = z => y0 + z * k, m = I.t / 2, xm = I.ex, H = Y(I.h) + 122, e = .04, v = (q, o) => t("vues.coupe." + q, o), debs = [xm - m + I.B / 2, I.B / 2 - xm - m], th = Math.atan((I.nue ? I.h : I.d) / Math.max(1e-6, Math.max(...debs))) * 180 / Math.PI, g = Math.min(haut - 14, I.ht * k);
    let s = I.ht ? RC(X(-I.B / 2) - 40, Y(0) - g, I.B * k + 80, g + I.h * k, 'fill="#f3ead9"') : "";
    s += RC(X(-I.B / 2), Y(0), I.B * k, I.h * k, 'fill="#e9ecea" stroke="#1d2521" stroke-width="1.5"') + RC(X(xm - m), Y(0) - haut, I.t * k, haut, 'fill="#cfd6d2"') + LG(X(xm - m), Y(0) - haut, X(xm - m), Y(0), 'stroke-width="1.5"') + LG(X(xm + m), Y(0) - haut, X(xm + m), Y(0), 'stroke-width="1.5"') + briseeH(Y(0) - haut, X(xm - m) - 6, X(xm + m) + 6);
    for (let i = 0; i <= 8; i++) { const f = -1 + i / 4, bord = i % 8 === 0; s += LG(X(xm + f * m), Y(0), X(xm + Math.abs(f) * (Math.sign(f) * I.B / 2 - xm)), Y(I.nue ? I.h : I.d), `style="stroke:#9a6200" stroke-width="${bord ? 2 : 1.1}"${bord ? "" : ' stroke-dasharray="6 4"'}`); }
    if (!I.nue && th < 80) { const g = debs[0] >= debs[1], c = g ? 1 : -1, xa = X(g ? -I.B / 2 : I.B / 2), ya = Y(I.d), q = 44, rd = th * Math.PI / 180; s += `<path d="M${xa + c * q} ${ya}A${q} ${q} 0 0 ${g ? 0 : 1} ${xa + c * q * Math.cos(rd)} ${ya - q * Math.sin(rd)}" fill="none" stroke="#9a6200" stroke-width="1.6"/>` + T(xa + c * (q + 6), ya - 13, `θ = ${fr(th, 0)}°`, `text-anchor="${g ? "start" : "end"}" style="fill:#9a6200" font-weight="700" stroke="#e9ecea" stroke-width="4" paint-order="stroke"`); }
    if (!I.nue) { s += LG(X(-I.B / 2 + e), Y(I.d), X(I.B / 2 - e), Y(I.d), AC + ' stroke-width="3.2"'); for (const x of [-.8, 0, .8]) s += `<circle cx="${X(x * I.B / 2)}" cy="${Y(I.d) - 6}" r="4" style="fill:var(--acier)"/>`; }
    const u = I.B * r.ie, x1 = I.B / 2 - u; for (let i = 0; i <= 12; i++) s += `<path d="M${X(x1 + u * i / 12)} ${Y(I.h) + 26}v-22m-3 6l3 -6l3 6" fill="none" stroke="#5f6b65"/>`;
    s += fleche(X(xm), Y(0) - haut - 4, 30) + T(X(xm) + 14, Y(0) - haut - 24, `N<tspan font-size="9" dy="3">Ed</tspan><tspan dy="-3"> = ${fr(r.NEd, 0)} kN/m (ELU)</tspan>`, RG) + T(X(xm) + 14, Y(0) - haut - 8, `N = ${fr(r.Nser, 0)} kN/m (ELS)`, 'style="fill:var(--rouge)"') + T(X(x1 + u / 2), Y(I.h) + 44, `${fr(r.p / r.ie, 0)} kPa${r.ie < .999 ? `, sur ${fr(u)} m` : ""}`, 'text-anchor="middle" font-weight="700"');
    if (debs[0] > .01) s += coteH(X(-I.B / 2), X(xm - m), Y(I.h) + 72, fr(debs[0] * 100, 1), Y(I.h) + 50); if (debs[1] > .01) s += coteH(X(xm + m), X(I.B / 2), Y(I.h) + 72, fr(debs[1] * 100, 1), Y(I.h) + 50);
    s += coteH(X(-I.B / 2), X(I.B / 2), Y(I.h) + 102, `B = ${fr(I.B)} m`) + coteV(Y(0), Y(I.h), X(-I.B / 2) - 60, `h = ${fr(E.h, 0)}`, X(-I.B / 2) - 5) + (I.nue ? "" : coteV(Y(0), Y(I.d), X(I.B / 2) + 62, `d = ${fr(E.d, 0)}`, X(I.B / 2) + 5)) + coteH(X(xm - m), X(xm + m), Y(0) - haut + 26, `${fr(E.t, 0)}`);
    const leg = (f, x) => `<span>${f ? `<i style="${f}"></i>` : ""}${x}</span>`;
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la semelle filante sous le mur") + `<div class="legende">${I.nue ? "" : leg("border:0;border-top:3px solid var(--acier);height:0", v("travers", { o: fr(E.o, 0), e: fr(E.eo, 0), a: fr(I.As * 1e4) }) + (Z?.requis ? v("requis", { r: fr(Z.requis * 1e4) }) : "")) + leg("background:var(--acier);border-radius:50%;width:10px;height:10px", v("filants"))}${leg("border:0;border-top:2px solid #9a6200;height:0", I.nue ? v("chemin") : v("bielle", { t: fr(th, 0) }))}${leg("border:0;border-top:2px solid #5f6b65;height:0", v("sol", { p: fr(r.p / r.ie, 0), a: fr(r.G.adm, 0) }))}${I.nue ? "" : leg("", v("enrobage", { c: fr((I.h - I.d) * 1000 - E.o / 2, 0) }))}</div>`;
  }
  function armer(I, r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), l = (n, f, x, c = "") => `<tr><td>${n}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`;
    if (!Z) { $("armatures").innerHTML = `<p class="aide">${v("nue")}</p>`; return; }
    $("armatures").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("travers")}</th><th>A<sub>s</sub></th></tr>${l(v("calcul"), v(r.rigide ? "bielles" : "console"), Z.calcul === null ? "—" : cm2(Z.calcul))}${l(v("minimum"), "9.2.1.1", cm2(Z.min))}${l(`<b>${v("releve")}</b>`, `Ø ${fr(E.o, 0)}, ${fr(E.eo, 0)} cm`, `<b>${cm2(I.As)}</b>`, Z.requis !== null && I.As >= Z.requis * .9999 ? "ok" : "nok")}${Z.repart === null ? "" : l(v("filants"), v("vingt"), cm2(Z.repart))}</table></div><div>${Z.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>A<sub>s</sub></th><th>${v("ecart")}</th></tr>${Z.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${v("pas", { o: c.o, s: ecr(c.s) })}${i ? "" : `</b> <span class="num">${v("proche")}</span>`}</td><td>${cm2(c.A)}</td><td>+${fr((c.A / Z.requis - 1) * 100, 0)} %</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`}</div></div><p class="aide">${v("hypotheses")}</p>`;
  }
  function grandeurs(I, r, G) {
    const v = k => t("vues.grandeurs." + k), n = (k, f, x, c = "") => `<tr><td>${v(k)}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`, assez = r.V.every(x => !"SUE".includes(x.id) || x.taux <= 1);
    $("grandeurs").innerHTML = `<table class="grandeurs">` + n("largeur", v("poids_compris"), G ? `${fr(G.B0)} m` : "—") + (G ? n("arrondi", "B", `${fr(G.B)} m`) : "") + n("releve", `h = ${fr(E.h, 0)} cm`, `${fr(I.B)} m`, assez ? "ok" : "nok") + n("pression", v("sur_admissible"), `${fr(r.p / r.ie, 0)} / ${fr(r.G.adm, 0)} kPa`) + n("NEd", "1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>", `${fr(r.NEd, 1)} kN/m`) + (I.nue ? "" : n("d", `d ≥ (B − t) / 4 = ${fr(r.deb * 50, 1)} cm`, `${fr(I.d * 100, 1)} cm`)) + (I.nue || !r.rigide ? "" : n("T", "T = p<sub>d</sub> B (B − t) / (8 d)", `${fr(r.Td, 1)} kN/m`)) + (r.w != null ? n("w", v("menard"), `${fr(r.w * 1000, 0)} mm`) : "") + `</table>`;
  }
  function pratique(I, r) {
    if (I.nue) { $("pratique").innerHTML = `<p class="aide">${t("vues.pratique.nue")}</p>`; return; }
    const c1 = v => `${fr(v * 100, 1)} cm`, enr = (I.h - I.d) * 1000 - E.o / 2, smax = Math.min(25, 2 * E.h), m = mini(I, I.d);
    $("pratique").innerHTML = regles(t, [["rigide", c1(I.d), `≥ ${c1(r.deb / 2)}`, r.rigide], ["mini", cm2(I.As), `≥ ${cm2(m)}`, I.As >= m], ["barres", `Ø ${fr(E.o, 0)}`, "≥ Ø 8", E.o >= 8], ["pas", `${fr(E.eo, 0)} cm`, `≤ ${fr(smax, 0)} cm`, E.eo <= smax], ["enrobage", `${fr(enr, 0)} mm`, "≥ 30 mm", enr >= 30 - 1e-6]]);
  }
  function deroule(I, r, Z, G) {
    const tab = tableau(), { h3, li, html } = tab, c = k => t("calcul." + k), f1 = v => fr(v, 1), f2 = v => fr(v, 2), tx = id => pct(r.V.find(v => v.id === id).taux);
    h3(c("t1"));
    li(c("semelle"), "25 B h", `25 × ${f2(I.B)} × ${f2(I.h)}`, `${f1(r.pp)} kN/m`);
    li(c("terre"), "18 (B − t) h<sub>t</sub>", `18 × ${f2(I.B - I.t)} × ${f2(I.ht)}`, `${f1(r.terre)} kN/m`);
    li(c("pression"), "p = (N<sub>G</sub> + N<sub>Q</sub> + poids) / B", `(${f1(r.Nser)} + ${f1(r.pp + r.terre)}) / ${f2(I.B)}`, `${f1(r.p)} kPa`);
    if (I.ex) li(c("excentre"), "1 − 2 e / B ≥ 1/2, avec e = e<sub>mur</sub> N / (N + poids)", `e = ${f1(r.e * 100)} cm ; 1 − 2 e / B = ${f2(r.ie)}`, tx("E"));
    derouleSol(t, r, tab, C.methode, E);
    h3(c("t2"));
    li(c("elu"), "N<sub>Ed</sub> = 1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>", `1,35 × ${f1(I.NG)} + 1,5 × ${f1(I.NQ)} ; sous la semelle : ${f1(r.pd)} kPa`, `${f1(r.NEd)} kN/m`);
    if (I.nue) li(c("nue"), "3 σ<sub>gd</sub> (a / 0,85 h)² ≤ f<sub>ctd,pl</sub> (12.9.3)", `a = ${f2(r.deb)} m ; h = ${f2(I.h)} m ; ${f2(r.C.a)} / ${f2(r.C.b)} MPa`, tx("C"));
    else if (r.rigide) { li(c("rigide"), "d ≥ (B − t) / 4", `${f1(I.d * 100)} ≥ ${f1(r.deb * 50)} cm`, c("oui")); li(c("traction"), "T = p<sub>d</sub> B (B − t) / (8 d)", `${f1(r.pd)} × ${f2(I.B)} × ${f2(I.B - I.t)} / (8 × ${f2(I.d)})`, `${f1(r.Td)} kN/m`); li(c("aciers"), "T / (A<sub>s</sub> f<sub>yd</sub>)", `${f2(I.As * 1e4)} cm²/m × ${fr(r.fyd, 0)} MPa = ${f1(r.Rd)} kN/m`, tx("X")); }
    else { li(c("rigide"), "d ≥ (B − t) / 4", `${f1(I.d * 100)} < ${f1(r.deb * 50)} cm`, c("non")); li(c("flexion"), "M<sub>Ed</sub> = p<sub>d</sub> l² / 2, l = débord + 0,15 t", `l = ${f2(r.M.l)} m ; ${f1(r.M.MEd)} / ${f1(r.M.R.MRd)} kN·m/m`, tx("M")); li(c("tranchant"), "V<sub>Ed</sub> / V<sub>Rd,c</sub>, à d du mur (6.2.2)", `${f1(r.T.VEd)} / ${f1(r.T.v.VRd)} kN/m`, tx("V")); }
    h3(c("t3")); if (G) li(c("necessaire"), "p − q<sub>0</sub> ≤ i<sub>e</sub> q<sub>net</sub> / 2,76, ou p ≤ pression admissible", `${f2(G.B0)} m`, `${f2(G.B)} m`);
    if (Z) { li(c("minimum"), "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) d (9.2.1.1)", `d = ${f1(I.d * 100)} cm`, `${f2(Z.min * 1e4)} cm²/m`); li(c("requise"), r.rigide ? "max(T / f<sub>yd</sub> ; minimum)" : "M<sub>Rd</sub> ≥ M<sub>Ed</sub> et V<sub>Rd,c</sub> ≥ V<sub>Ed</sub>", Z.choix[0] ? `${t("vues.armatures.pas", { o: Z.choix[0].o, s: ecr(Z.choix[0].s) })} : ${f2(Z.choix[0].A * 1e4)} cm²/m` : "", Z.requis === null ? "—" : `${f2(Z.requis * 1e4)} cm²/m`); }
    $("calcul").innerHTML = html();
  }
  return {
    champs, choix: { arme: ["1", "0"], ...choixSol }, plies: ["etat"], communs: { fck: "fck", fyk: "fyk", psi2: "psi2", ...communsSol }, aides: { aciers: liste(t, "arme", ["1", "0"]), sol: aideSol(t) },
    caches: (E, m, C) => [...cachesSol(C), ...(C.arme === "0" ? ["o", "eo", "d", "r", "fyk"] : [])],
    genres: { B: "fouille", h: "fouille_cm", d: "fouille_cm", ht: "fouille_cm", fck: "beton", fyk: "acier", NG: "charge", NQ: "charge", ...genresSol },
    evaluer(E_) { const g = E; E = E_; const I = donnees(); E = g; return erreurs(I).length ? null : verifier(I).V; }, entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; const I = donnees(), l = erreurs(I); if (l.length) return { bloque: l };
      const r = verifier(I), avis = [];
      if (I.nue) avis.push(t("alertes.nue")); else { if (!r.rigide) avis.push(t("alertes.mince")); avis.push(...avisEtat(t, E, [["o", "r"]])); }
      if (I.ex) avis.push(t("alertes.decalee")); avis.push(...avisSol(t, r, E, C));
      const Z = armatures(I, r), G = largeur(I); coupe(I, r, Z); armer(I, r, Z); grandeurs(I, r, G); pratique(I, r); $("sol").innerHTML = dessinSol(t, r) + `<div class="conclusion">${legendeSol(t, r)}</div>`; deroule(I, r, Z, G);
      const resume = [["B", `${fr(I.B)} m`], ["h", `${fr(E.h, 0)} cm`], ["travers", I.nue ? t("resume.sans") : `Ø ${fr(E.o, 0)}, ${fr(E.eo, 0)} cm`], ["pression", `${fr(r.p / r.ie, 0)} / ${fr(r.G.adm, 0)} kPa`, r.V.some(v => "SU".includes(v.id) && v.taux > 1) ? "non" : ""], ...(G ? [["utile", `${fr(G.B)} m`]] : [])];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites.filante"), decimales: 0 };
    },
  };
};
