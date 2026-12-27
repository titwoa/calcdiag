// filante.js — onglet « Semelle filante », pour 1 m de mur. Les textes sont dans textes/8-filante.md.
import { section } from "./moteur-interne.js";
import { reste, GG, GQ, PENTE, MURS, hauteurDiffusion, etalee } from "./moteur.js";
import { verifier, admissible, armatures, largeur } from "./moteur-filante.js";
import { mini } from "./moteur-semelle.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, coteH, coteV, tableau, liste, avisEtat, brisee, briseeH, nappe, regles, BARRE, anciennes } from "./commun.js";
import { champsSol, choixSol, communsSol, genresSol, cachesSol, aideSol, terrain, dessinSol, legendeSol, derouleSol, avisSol } from "./sol.js";

export const champs = {
  geometrie: [["B", "m", .6, .2, 5], ["h", "cm", 25, 10, 200], ["t", "cm", 20, 8, 100], ["ht", "cm", 29, 0, 500], ["L", "m", 10, 1, 200], ["ex", "cm", 0, 0, 200]],
  aciers: [["o", "mm", 8, 5, 32], ["eo", "cm", 20, 5, 50], ["d", "cm", 20, 5, 195]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  sol: champsSol,
  etat: [["r", "mm", 0, 0, 32], ["N0", "kN/m", 0, 0, 5000, 1]],
  charge: [["NG", "kN/m", 30, 0, 5000], ["NQ", "kN/m", 10, 0, 5000], ["psi2", "", .8, 0, 1, 1]],
  ponctuelle: [["PG", "kN", 0, 0, 5000, 1], ["PQ", "kN", 0, 0, 5000, 1], ["pa", "cm", 20, 5, 500], ["pH", "m", 2.5, .1, 20], ["pc", "m", 5, .1, 100]],
};
export default ({ $, t, C }) => {
  let E;
  const donnees = () => ({ B: E.B, t: E.t / 100, h: E.h / 100, d: E.d / 100, ht: E.ht / 100, gt: 18, ex: E.ex / 100, L: E.L, As: aire(reste(E.o, E.r)) * 100 / E.eo, fck: E.fck, fyk: E.fyk, barre: C.barre, nue: C.arme === "0", N0: E.N0, psi2: E.psi2, ...terrain(E, C), NG: E.NG, NQ: E.NQ, P: E.PG + E.PQ > 0 ? { G: E.PG, Q: E.PQ, a: E.pa / 100, H: E.pH, c: E.pc, L: E.L, mur: C.mur } : null });
  const erreurs = I => [...(!I.nue && I.d >= I.h ? ["d"] : []), ...(I.t > I.B ? ["mur"] : []), ...(I.ex > (I.B - I.t) / 2 + 1e-9 ? ["ex"] : []), ...(I.P && 2 * Math.min(I.P.c, I.L / 2) < I.P.a ? ["bout"] : [])].map(k => t("alertes." + k));

  const cm2 = x => `${fr(x * 1e4)} cm²/m`, ecr = x => fr(x * 100, Math.abs(x * 100 - Math.round(x * 100)) < .01 ? 0 : 1);
  // Élévation, coupée dans le débord de la semelle : seule la semelle est coupée, donc hachurée dans la note ; le mur, en arrière, est vu (teinte VU, absente des matières de plan.js).
  // Le mur et la semelle continuent au-delà du dessin, coupés par des lignes brisées ; un bout de mur proche est dessiné par un trait droit. Avec une charge concentrée, le mur est à l'échelle sur la hauteur de diffusion.
  const VU = "#dfe3e8";
  function long(I, r) {
    const P = I.P, W = 760, k = Math.min(200, 130 / I.h, ...(P ? [250 / P.H, 560 / Math.max(1, r.Ld)] : [])), c = P ? Math.min(P.c, I.L / 2) : I.L / 2, xc = W / 2, g = Math.min(320, c * k), d = Math.min(320, (I.L - c) * k), xg = xc - g, xd = xc + d, l = g + d, bouts = [c * k <= 320, (I.L - c) * k <= 320];
    const haut = P ? P.H * k : 120, y0 = (P ? 92 : 62) + haut, hs = I.h * k, yb = y0 + hs, v = (q, o) => t("vues.long." + q, o), noir = 'stroke-width="1.5"', p1 = Math.min(k / 2, g, d), yq = y0 - haut, libre = !P;
    // Contour d'une pièce : ses bords suivent les lignes brisées, pour que le dessin au trait de la note ne les double pas d'un trait droit
    const piece = (y1, y2, dessus, f) => { const m = (y1 + y2) / 2, a = Math.min(6, (y2 - y1) / 8), h = 6, bord = (x, c, plein) => plein ? "" : `L${x} ${m - c * 2 * a}L${x - c * a} ${m - c * a}L${x + c * a} ${m + c * a}L${x} ${m + c * 2 * a}`; return `<path d="M${xg} ${y1}${dessus ? `H${xc - 2 * h}L${xc - h} ${y1 - h}L${xc + h} ${y1 + h}L${xc + 2 * h} ${y1}` : ""}H${xd}${bord(xd, 1, bouts[1])}L${xd} ${y2}H${xg}${bord(xg, -1, bouts[0])}Z" fill="${f}"/>`; };
    let s = RC(xg, yb, l, 62, 'fill="#f3ead9"') + piece(yq, y0, libre, VU) + piece(y0, yb, false, "#e8ebee");
    if (P) {                                                                              // cône de diffusion, borné au bout du mur
      const a = P.a / 2 * k, m = r.Ld / 2 * k, z = (m - a) / PENTE[P.mur], Y = Math.min(y0, yq + z), bord = c => `${xc + c * a} ${yq}L${xc + c * m} ${Y}V${y0}`;
      s += `<path d="M${xc - a} ${yq}L${bord(1)}H${xc - m}V${Y}Z" fill="#2b6cb0" fill-opacity=".12"/>`; for (const c of [-1, 1]) s += `<path d="M${bord(c)}" fill="none" style="stroke:var(--charge)" stroke-width="1.6" stroke-dasharray="7 4"/>`;
      const ya = yq + Math.min(70, haut * .55), al = Math.atan(PENTE[P.mur]), R = ya - yq; s += LG(xc + a, yq, xc + a, ya + 6, 'stroke-width=".8" stroke-dasharray="4 3"') + `<path d="M${xc + a} ${yq + R}A${R} ${R} 0 0 0 ${xc + a + R * Math.sin(al)} ${yq + R * Math.cos(al)}" fill="none" stroke="#16202a"/>` + T(xc + a + R * Math.sin(al) + 10, yq + R * Math.cos(al) + 4, `${fr(al * 180 / Math.PI, 0)}°`, 'font-weight="700"');
    } else s += RC(xc - p1, yq, 2 * p1, haut + hs, 'fill="#1f4e79" fill-opacity=".13"');
    s += LG(xg, y0, xd, y0, noir) + LG(xg, yb, xd, yb, noir) + (libre ? briseeH(yq, xg, xd) : LG(xg, yq, xd, yq, 'stroke-width="1.2"'));
    for (const [x, plein] of [[xg, bouts[0]], [xd, bouts[1]]]) s += plein ? LG(x, yq, x, y0, 'stroke-width="1.2"') + LG(x, y0, x, yb, noir) : brisee(x, yq, y0) + brisee(x, y0, yb);
    if (!I.nue) { const yd = y0 + I.d * k, e = E.eo / 100 * k; s += LG(xg + 4, yd - 6, xd - 4, yd - 6, AC + ' stroke-width="1.6" stroke-dasharray="9 5"'); for (let i = -Math.floor((g - 8) / e); i <= (d - 8) / e; i++) s += `<circle cx="${(xc + i * e).toFixed(1)}" cy="${yd}" r="${Math.min(3.4, e / 3).toFixed(1)}" style="fill:var(--acier)"/>`; }
    const n = Math.max(4, Math.round(l / 32)); for (let i = 0; i <= n; i++) { const x = xg + 8 + (l - 16) * i / n, fort = P && Math.abs(x - xc) <= r.Ld / 2 * k + .5; s += `<path d="M${x} ${yb + (P && !fort ? 15 : 25)}V${yb + 4}m-3 6l3 -6l3 6" fill="none" stroke="${fort ? "#16202a" : "#4a5662"}"${fort ? ' stroke-width="1.8"' : ""}/>`; }
    const nEd = `N<tspan font-size="9" dy="3">Ed</tspan><tspan dy="-3">`;
    if (P) s += nappe(xg, xd, yq - 8, 24, "") + T(xg, yq - 40, v("lineaire", { n: fr(GG * I.NG + GQ * I.NQ, 0) }), RG) + RC(xc - P.a / 2 * k, yq - 7, P.a * k, 7, 'fill="#4a5662"') + `<path d="M${xc} ${yq - 74}V${yq - 10}m-6 -11l6 11l6 -11" fill="none" stroke="#2b6cb0" stroke-width="3.5"/>` + T(xc + 12, yq - 62, v("concentree", { p: fr(GG * P.G + GQ * P.Q, 0) }), RG);
    else { s += nappe(xg, xd, yq - 8, 26, `${nEd} = ${fr(r.NEd, 0)} kN par mètre de mur (ELU)</tspan>`); for (const x of [xc - p1, xc + p1]) s += LG(x, yq + 8, x, yb + 30, 'stroke-width=".9" stroke-dasharray="5 4" style="stroke:var(--acier)"'); }
    for (const y of [P ? y0 - 16 : yq + 22, yb + 38]) s += LG(xc, y - 9, xc, y + 9, 'stroke-width="2.2"') + T(xc + 8, y + 5, "A", 'font-weight="700"');
    const nom = (y, x) => T(xd - 20, y, x, 'font-weight="700" text-anchor="end"');
    s += nom((yq + y0) / 2 + 5, v("mur")) + (hs > 40 ? nom(y0 + 19, v("semelle")) : "") + coteV(y0, yb, xg - 28, `h = ${fr(E.h, 0)}`, xg - 5) + (P ? coteV(yq, y0, xd + 32, `${fr(P.H)} m`, xd + 5) + coteH(xc - r.Ld / 2 * k, xc + r.Ld / 2 * k, yb + 78, `${fr(r.Ld)} m`, yb + 30) : coteH(xc - p1, xc + p1, yb + 78, I.L < 1 ? `${fr(I.L)} m` : "1 m", yb + 52));
    const leg = (f, x) => `<span>${f ? `<i style="${f}"></i>` : ""}${x}</span>`;
    $("long").innerHTML = SVG(W, yb + 92, s, v("titre")) + `<div class="legende">${P ? leg("background:#2b6cb020;border-color:#2b6cb0", v("diffusion", { L: fr(r.Ld), n: fr(r.NEd, 0) })) : leg("background:#1f4e7922;border-color:#1f4e79", v("metre"))}${I.nue ? "" : leg("background:var(--acier);border-radius:50%;width:10px;height:10px", v("travers", { o: fr(E.o, 0), e: fr(E.eo, 0) })) + leg("border:0;border-top:2px dashed var(--acier);height:0", v("filants"))}${leg("", v(bouts[0] && bouts[1] ? "entier" : "coupe", { L: fr(I.L, I.L % 1 ? 1 : 0) }) + (P ? "" : v("hors_echelle")))}</div>`;
  }
  function coupe(I, r, Z) {
    const W = 760, k = Math.min(420 / I.B, 200 / I.h), x0 = 380, haut = Math.max(70, Math.min(130, I.ht * k + 40)), y0 = 56 + haut, X = x => x0 + x * k, Y = z => y0 + z * k, m = I.t / 2, xm = I.ex, H = Y(I.h) + 122, e = .04, v = (q, o) => t("vues.coupe." + q, o), debs = [xm - m + I.B / 2, I.B / 2 - xm - m], th = Math.atan((I.nue ? I.h : I.d) / Math.max(1e-6, Math.max(...debs))) * 180 / Math.PI, g = Math.min(haut - 14, I.ht * k);
    let s = I.ht ? [[-1, xm - m], [1, xm + m]].map(([c, a]) => `<path d="M${X(c * I.B / 2) + c * 40} ${Y(0) - g}H${X(a)}V${Y(0)}H${X(c * I.B / 2)}V${Y(I.h)}H${X(c * I.B / 2) + c * 40}Z" fill="#f3ead9"/>`).join("") : "";
    s += RC(X(-I.B / 2), Y(0), I.B * k, I.h * k, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + RC(X(xm - m), Y(0) - haut, I.t * k, haut, `fill="${VU}"`) + LG(X(xm - m), Y(0) - haut, X(xm - m), Y(0), 'stroke-width="1.2"') + LG(X(xm + m), Y(0) - haut, X(xm + m), Y(0), 'stroke-width="1.2"') + briseeH(Y(0) - haut, X(xm - m) - 6, X(xm + m) + 6);
    for (let i = 0; i <= 8; i++) { const f = -1 + i / 4, bord = i % 8 === 0; s += LG(X(xm + f * m), Y(0), X(xm + Math.abs(f) * (Math.sign(f) * I.B / 2 - xm)), Y(I.nue ? I.h : I.d), `style="stroke:#7a4100" stroke-width="${bord ? 2 : 1.1}"${bord ? "" : ' stroke-dasharray="6 4"'}`); }
    if (!I.nue && th < 80) { const g = debs[0] >= debs[1], c = g ? 1 : -1, xa = X(g ? -I.B / 2 : I.B / 2), ya = Y(I.d), q = 44, rd = th * Math.PI / 180; s += `<path d="M${xa + c * q} ${ya}A${q} ${q} 0 0 ${g ? 0 : 1} ${xa + c * q * Math.cos(rd)} ${ya - q * Math.sin(rd)}" fill="none" stroke="#7a4100" stroke-width="1.6"/>` + T(xa + c * (q + 6), ya - 13, `θ = ${fr(th, 0)}°`, `text-anchor="${g ? "start" : "end"}" style="fill:#7a4100" font-weight="700" stroke="#e8ebee" stroke-width="4" paint-order="stroke"`); }
    if (!I.nue) { s += LG(X(-I.B / 2 + e), Y(I.d), X(I.B / 2 - e), Y(I.d), AC + ' stroke-width="3.2"'); for (const x of [-.8, 0, .8]) s += `<circle cx="${X(x * I.B / 2)}" cy="${Y(I.d) - 6}" r="4" style="fill:var(--acier)"/>`; }
    const u = I.B * r.ie, x1 = I.B / 2 - u; for (let i = 0; i <= 12; i++) s += `<path d="M${X(x1 + u * i / 12)} ${Y(I.h) + 26}v-22m-3 6l3 -6l3 6" fill="none" stroke="#4a5662"/>`;
    s += fleche(X(xm), Y(0) - haut - 4, 30) + T(X(xm) + 14, Y(0) - haut - 24, `N<tspan font-size="9" dy="3">Ed</tspan><tspan dy="-3"> = ${fr(r.NEd, 0)} kN/m (ELU)</tspan>`, RG) + T(X(xm) + 14, Y(0) - haut - 8, `N = ${fr(r.Nser, 0)} kN/m (ELS)`, 'style="fill:var(--charge)"') + T(X(x1 + u / 2), Y(I.h) + 44, `${fr(r.p / r.ie, 0)} kPa${r.ie < .999 ? `, sur ${fr(u)} m` : ""}`, 'text-anchor="middle" font-weight="700"');
    if (debs[0] > .01) s += coteH(X(-I.B / 2), X(xm - m), Y(I.h) + 72, fr(debs[0] * 100, 1), Y(I.h) + 50); if (debs[1] > .01) s += coteH(X(xm + m), X(I.B / 2), Y(I.h) + 72, fr(debs[1] * 100, 1), Y(I.h) + 50);
    s += coteH(X(-I.B / 2), X(I.B / 2), Y(I.h) + 102, `B = ${fr(I.B)} m`) + coteV(Y(0), Y(I.h), X(-I.B / 2) - 60, `h = ${fr(E.h, 0)}`, X(-I.B / 2) - 5) + (I.nue ? "" : coteV(Y(0), Y(I.d), X(I.B / 2) + 62, `d = ${fr(E.d, 0)}`, X(I.B / 2) + 5)) + coteH(X(xm - m), X(xm + m), Y(0) - haut + 26, `${fr(E.t, 0)}`) + T(X(xm), Y(0) - haut / 2 + 14, t("vues.long.mur"), 'text-anchor="middle" font-weight="700"');
    const leg = (f, x) => `<span>${f ? `<i style="${f}"></i>` : ""}${x}</span>`;
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la semelle filante sous le mur") + `<div class="legende">${I.nue ? "" : leg("border:0;border-top:3px solid var(--acier);height:0", v("travers", { o: fr(E.o, 0), e: fr(E.eo, 0), a: fr(I.As * 1e4) }) + (Z?.requis ? v("requis", { r: fr(Z.requis * 1e4) }) : "")) + leg("background:var(--acier);border-radius:50%;width:10px;height:10px", v("filants"))}${leg("border:0;border-top:2px solid #7a4100;height:0", I.nue ? v("chemin") : v("bielle", { t: fr(th, 0) }))}${leg("border:0;border-top:2px solid #4a5662;height:0", v("sol", { p: fr(r.p / r.ie, 0), a: fr(r.G.adm, 0) }))}${I.nue ? "" : leg("", v("enrobage", { c: fr((I.h - I.d) * 1000 - E.o / 2, 0) }))}</div>`;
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
    const tab = tableau(t), { h3, li, html } = tab, c = k => t("calcul." + k), f1 = v => fr(v, 1), f2 = v => fr(v, 2), tx = id => pct(r.V.find(v => v.id === id).taux);
    if (I.P) { const P = I.P, l = etalee(P); h3(c("t0")); li("diffusion", `L<sub>d</sub> = a + ${P.mur === "maconnerie" ? "H" : "2 H"} ${P.mur === "seul" ? "/ 3" : "tan 30°"}${l > r.Ld + 1e-9 ? `, limitée à 2 c` : ""}`, `${f2(P.a)} + 2 × ${f2(hauteurDiffusion(P))} × ${fr(PENTE[P.mur], 3)} = ${f2(l)} m`, `${f2(r.Ld)} m`); li("ajout", "P / L<sub>d</sub>, ajouté à N<sub>G</sub> et à N<sub>Q</sub>", `${f1(P.G)} / ${f2(r.Ld)} = ${f1(P.G / r.Ld)} ; ${f1(P.Q)} / ${f2(r.Ld)} = ${f1(P.Q / r.Ld)}`, `${f1(r.Nser)} kN/m`); }
    h3(c("t1"));
    li("semelle", "25 B h", `25 × ${f2(I.B)} × ${f2(I.h)}`, `${f1(r.pp)} kN/m`);
    li("terre", "18 (B − t) h<sub>t</sub>", `18 × ${f2(I.B - I.t)} × ${f2(I.ht)}`, `${f1(r.terre)} kN/m`);
    li("pression", "p = (N<sub>G</sub> + N<sub>Q</sub> + poids) / B", `(${f1(r.Nser)} + ${f1(r.pp + r.terre)}) / ${f2(I.B)}`, `${f1(r.p)} kPa`);
    if (I.ex) li("excentre", "1 − 2 e / B ≥ 1/2, avec e = e<sub>mur</sub> N / (N + poids)", `e = ${f1(r.e * 100)} cm ; 1 − 2 e / B = ${f2(r.ie)}`, tx("E"));
    derouleSol(t, r, tab, C.methode, E);
    h3(c("t2"));
    li("elu", "N<sub>Ed</sub> = 1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>", `1,35 × ${f1(r.NG)} + 1,5 × ${f1(r.NQ)} ; sous la semelle : ${f1(r.pd)} kPa`, `${f1(r.NEd)} kN/m`);
    if (I.nue) li("nue", "3 σ<sub>gd</sub> (a / 0,85 h)² ≤ f<sub>ctd,pl</sub> (12.9.3)", `a = ${f2(r.deb)} m ; h = ${f2(I.h)} m ; ${f2(r.C.a)} / ${f2(r.C.b)} MPa`, tx("C"));
    else if (r.rigide) { li("rigide", "d ≥ (B − t) / 4", `${f1(I.d * 100)} ≥ ${f1(r.deb * 50)} cm`, c("oui")); li("traction", "T = p<sub>d</sub> B (B − t) / (8 d)", `${f1(r.pd)} × ${f2(I.B)} × ${f2(I.B - I.t)} / (8 × ${f2(I.d)})`, `${f1(r.Td)} kN/m`); li("aciers", "T / (A<sub>s</sub> f<sub>yd</sub>)", `${f2(I.As * 1e4)} cm²/m × ${fr(r.fyd, 0)} MPa = ${f1(r.Rd)} kN/m`, tx("X")); }
    else { li("rigide", "d ≥ (B − t) / 4", `${f1(I.d * 100)} < ${f1(r.deb * 50)} cm`, c("non")); li("flexion", "M<sub>Ed</sub> = p<sub>d</sub> l² / 2, l = débord + 0,15 t", `l = ${f2(r.M.l)} m ; ${f1(r.M.MEd)} / ${f1(r.M.R.MRd)} kN·m/m`, tx("M")); li("tranchant", "V<sub>Ed</sub> / V<sub>Rd,c</sub>, à d du mur (6.2.2)", `${f1(r.T.VEd)} / ${f1(r.T.v.VRd)} kN/m`, tx("V")); }
    h3(c("t3")); if (G) li("necessaire", "p − q<sub>0</sub> ≤ i<sub>e</sub> q<sub>net</sub> / 2,76, ou p ≤ pression admissible", `${f2(G.B0)} m`, `${f2(G.B)} m`);
    if (Z) { li("minimum", "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) d (9.2.1.1)", `d = ${f1(I.d * 100)} cm`, `${f2(Z.min * 1e4)} cm²/m`); li("requise", r.rigide ? "max(T / f<sub>yd</sub> ; minimum)" : "M<sub>Rd</sub> ≥ M<sub>Ed</sub> et V<sub>Rd,c</sub> ≥ V<sub>Ed</sub>", Z.choix[0] ? `${t("vues.armatures.pas", { o: Z.choix[0].o, s: ecr(Z.choix[0].s) })} : ${f2(Z.choix[0].A * 1e4)} cm²/m` : "", Z.requis === null ? "—" : `${f2(Z.requis * 1e4)} cm²/m`); }
    $("calcul").innerHTML = html();
  }
  return {
    champs, choix: { barre: BARRE, arme: ["1", "0"], mur: MURS, ...choixSol }, plies: ["etat", "ponctuelle"], communs: { fck: "fck", fyk: "fyk", barre: "barre", psi2: "psi2", ...communsSol }, anciens: anciennes, aides: { materiaux: liste(t, "barre", BARRE), aciers: liste(t, "arme", ["1", "0"]), ponctuelle: liste(t, "mur", MURS), sol: aideSol(t) },
    caches: (E, m, C) => [...cachesSol(C), ...(C.arme === "0" ? ["o", "eo", "d", "r", "fyk", "barre"] : [])],
    genres: { B: "fouille", h: "fouille_cm", d: "fouille_cm", ht: "fouille_cm", fck: "beton", fyk: "acier", NG: "charge", NQ: "charge", PG: "charge", PQ: "charge", pH: "portee", ...genresSol },
    evaluer(E_) { const g = E; E = E_; const I = donnees(); E = g; return erreurs(I).length ? null : verifier(I).V; }, entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; const I = donnees(), l = erreurs(I); if (l.length) return { bloque: l };
      const r = verifier(I), avis = [];
      if (I.nue) avis.push(t("alertes.nue")); else { if (!r.rigide) avis.push(t("alertes.mince")); avis.push(...avisEtat(t, E, [["o", "r"]])); }
      if (I.ex) avis.push(t("alertes.decalee")); if (r.fav) avis.push(t("alertes.favorable")); if (I.P) avis.push(t("alertes.concentree")); avis.push(...avisSol(t, r, E, C));
      const Z = armatures(I, r), G = largeur(I); long(I, r); coupe(I, r, Z); armer(I, r, Z); grandeurs(I, r, G); pratique(I, r); $("sol").innerHTML = dessinSol(t, r) + `<div class="conclusion">${legendeSol(t, r)}</div>`; deroule(I, r, Z, G);
      const resume = [["B", `${fr(I.B)} m`], ["h", `${fr(E.h, 0)} cm`], ["travers", I.nue ? t("resume.sans") : `Ø ${fr(E.o, 0)}, ${fr(E.eo, 0)} cm`], ["pression", `${fr(r.p / r.ie, 0)} / ${fr(r.G.adm, 0)} kPa`, r.V.some(v => "SU".includes(v.id) && v.taux > 1) ? "non" : ""], ...(G ? [["utile", `${fr(G.B)} m`]] : [])];
      return { V: r.V, interne: [["sol", r.p * I.B, r.Nser + r.pp + r.terre, "kN/m"], ...(r.M ? section(r.M.R, I.As, I.d, 1, 1, I.h, r.fcd) : [])], resume, avis, adm: admissible(I), unite: t("unites.filante"), decimales: 0 };
    },
  };
};
