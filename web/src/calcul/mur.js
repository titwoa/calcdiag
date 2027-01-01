// mur.js — onglet « Mur et appui de poutre », en pierre ou en brique. Les textes sont dans textes/14-mur.md.
import { GG, GQ } from "./moteur.js";
import { verifier, admissible, longueurAppui, posePlancher, resistance, ARETE, ELANCEMENT, TAN } from "./moteur-mur.js";
import { appareil, dimensions } from "./appareil.js";
import { premier } from "./recherche.js";
import { fr, pct, T, LG, RC, SVG, RG, fleche, coteH, coteV, tableau, liste, brisee, briseeH, nappe, classe } from "./commun.js";

export const champs = {
  geometrie: [["t", "cm", 50, 8, 200], ["h", "m", 3.5, .5, 12], ["Lw", "m", 5, .2, 100], ["w", "mm", 0, 0, 300]],
  maconnerie: [["fb", "MPa", 12, 1, 150], ["fm", "MPa", 2, .1, 20], ["fk", "MPa", 1.5, .1, 30], ["gm", "kN/m³", 20, 10, 30], ["gM", "", 3, 1.5, 6]],
  blocs: [["hb1", "cm", 0, 0, 100], ["hb2", "cm", 0, 0, 100], ["jb1", "mm", 0, 0, 100], ["jb2", "mm", 0, 0, 100]],
  dessus: [["NGs", "kN/m", 40, 0, 3000], ["NQs", "kN/m", 5, 0, 2000]],
  charge: [["NGf", "kN/m", 3, 0, 1000], ["NQf", "kN/m", 10, 0, 1000], ["a", "cm", 20, 3, 200], ["PG", "kN", 10, 0, 3000], ["PQ", "kN", 30, 0, 3000], ["lb", "cm", 20, 3, 300], ["pb", "cm", 25, 3, 200], ["a1", "m", 2, 0, 50], ["s", "m", 4, .2, 50]],
};
const MATIERE = ["brique", "pierre", "connue"], JOINT = ["oui", "non"], PLANCHER = ["bois", "beton"], POSE = ["tiers", "arete"], SAIN = ["oui", "non"], ROUGE = "#efc9b0", JOINTS = "#f7efe6", etalee = ["NGf", "NQf", "a"];
export default ({ $, t, C }) => {
  let E, mode;
  const donnees = () => ({ t: E.t / 100, h: E.h, Lw: E.Lw, w: E.w / 1000, matiere: C.matiere, joint: C.joint !== "non", fb: E.fb, fm: E.fm, fk: E.fk, gM: E.gM, gm: E.gm, plancher: C.plancher, pose: C.pose, sain: C.sain !== "non", NGs: E.NGs, NQs: E.NQs, NGf: E.NGf, NQf: E.NQf, a: E.a / 100, lb: E.lb / 100, pb: E.pb / 100, a1: E.a1, s: E.s, P: mode === "poutre" ? { G: E.PG, Q: E.PQ } : null });
  const erreurs = I => [...(I.a > I.t + 1e-9 ? ["appui"] : []), ...(I.P && I.pb > I.t + 1e-9 ? ["profondeur"] : []), ...(I.P && I.a1 + I.lb > I.Lw + 1e-9 ? ["bout"] : []), ...(I.P && I.s < I.lb ? ["ecart"] : []), ...(I.NGs + I.NQs + I.NGf + I.NQf + (I.P ? I.P.G + I.P.Q : 0) > 0 ? [] : ["vide"])].map(k => t("alertes." + k));
  const cm = x => `${fr(x * 100, 1)} cm`, leg = (f, x) => `<span>${f ? `<i style="${f}"></i>` : ""}${x}</span>`;

  // Coupe dans l'épaisseur, au niveau du plancher : où chaque charge appuie
  function coupe(I, r) {
    const W = 760, k = 230 / I.t, x0 = 215, X = z => x0 + z * k, ys = 172, bas = 372, v = (q, o) => t("vues.coupe." + q, o), p = I.P ? I.pb : I.a, ep = 34, axe = X(I.t / 2), xf = X(I.t / 2 + r.ef), xp = X(I.t - I.pb / 2);
    const D = dimensions(I.matiere, E), kc = k / 100, A = appareil(D, { x: X(0), y: 58, l: 230, h: bas - 58, k: kc, coupe: true, seul: I.matiere !== "connue" && !I.joint, fond: ROUGE });
    let s = RC(X(0), 58, 230, bas - 58, `fill="${A ? JOINTS : ROUGE}"`) + (A ? A.dessin : "") + RC(X(I.t - p), ys - ep, p * k, ep, 'fill="#fff"') + LG(X(0), 58, X(0), bas, 'stroke-width="1.6"') + LG(X(I.t), 58, X(I.t), ys - ep, 'stroke-width="1.6"') + LG(X(I.t), ys, X(I.t), bas, 'stroke-width="1.6"') + briseeH(58, X(0) - 8, X(I.t) + 8) + briseeH(bas, X(0) - 8, X(I.t) + 8);
    s += RC(X(I.t - p), ys - ep, 640 - X(I.t - p), ep, `fill="${I.P ? "#d3e0ec" : I.plancher === "bois" ? "#e3cfa4" : "#e8ebee"}" stroke="#16202a" stroke-width="1.5"`) + brisee(640, ys - ep - 6, ys + 6) + T(X(I.t) + 60, ys - ep / 2 + 5, v(I.P ? "poutre" : "plancher"), 'font-weight="700"');
    s += LG(axe, 40, axe, bas + 3, 'stroke-width=".9" stroke-dasharray="12 4 2 4"') + T(axe, bas + 46, v("axe"), 'text-anchor="middle"');
    s += fleche(axe, 100, 46) + T(axe - 14, 34, v("dessus", { n: fr(GG * I.NGs + GQ * I.NQs, 1) }), `text-anchor="end" ${RG}`);
    const n = GG * I.NGf + GQ * I.NQf; if (n > 0) s += fleche(xf, ys + 50, 46) + T(X(I.t) + 14, ys + (I.P ? 66 : 44), v("du_plancher", { n: fr(n, 1), e: fr(r.ef * 100, 1) }), RG) + LG(xf, ys + 54, xf, ys + 60);
    if (I.pose === "arete" && n > 0) s += RC(X(I.t - r.pose.xc), ys, r.pose.xc * k, 16, 'fill="#a3341f" fill-opacity=".75"') + T(X(I.t) + 14, ys + 13, v("arete", { x: fr(r.pose.xc * 100, 1) }), RG);
    if (I.P) s += `<path d="M${xp} ${ys + 4}V${ys + 34}m-6 -11l6 11l6 -11" fill="none" stroke="#2b6cb0" stroke-width="3.5"/>` + T(X(I.t) + 14, ys + 34, v("de_la_poutre", { n: fr(r.C.NEd, 1), e: fr(r.C.e * 100, 1) }), RG);
    s += coteH(X(0), X(I.t), bas + 24, `t = ${fr(E.t, 0)} cm`, bas + 6) + coteH(X(I.t - p), X(I.t), 34, fr(p * 100, 0), 50);
    // Cotes des blocs et des joints, à gauche : autant d'assises que la place le permet, sous la charge
    if (A) {
      const xb = X(0) - 14, xj = X(0) - 96; let libre = 66, n = 0; const vus = A.assises.filter(a => 58 + (a.y + a.h) * kc < bas - 4);
      for (const a of vus) { const y1 = 58 + a.y * kc, y2 = y1 + a.h * kc, m = (y1 + y2) / 2, yj = y2 + a.j * kc / 2; if (m - 7 < libre + 14 || n > 7 || yj + 6 > bas) continue; s += LG(xb, y1, xb, y2, 'stroke-width=".8"') + [y1, y2].map(y => LG(xb - 4, y, X(0) - 3, y, 'stroke-width=".8"')).join("") + T(xb - 7, m + 4, fr(a.h, a.h % 1 ? 1 : 0), 'text-anchor="end"') + LG(xj + 4, yj, X(0) - 3, yj, 'stroke-width=".6" stroke-dasharray="2 2"') + T(xj, yj + 4, fr(a.j * 10, 0), 'text-anchor="end"'); libre = yj - 7; n++; }
      if (n) s += T(xb - 4, 74, v("blocs"), 'text-anchor="end" font-weight="700"') + T(xj, 74, v("joints"), 'text-anchor="end" font-weight="700"');
    }
    // Les quarts du mur : zone où une charge concentrée doit tomber
    if (I.P) s += RC(X(I.t / 4), ys + 74, I.t / 2 * k, 9, 'fill="#1c6b45" fill-opacity=".35"');
    $("coupe").innerHTML = SVG(W, bas + 56, s, "Coupe du mur au niveau du plancher : position des charges") + `<div class="legende">${I.P ? leg("background:#1c6b4559", v("tiers")) : ""}${leg("", v("elu"))}${A ? leg("", v(D.exemple.h && D.exemple.j ? "exemple" : D.exemple.h ? "exemple_h" : D.exemple.j ? "exemple_j" : "releves")) : ""}</div>`;
  }
  // Élévation : le mur de face, et la charge de la poutre qui s'y étale
  function elevation(I, r) {
    const W = 760, H = 250, k = Math.min(H / I.h, 560 / Math.min(I.Lw, 2.4 * I.h)), c = I.P ? I.a1 + I.lb / 2 : I.Lw / 2, xc = I.P ? Math.max(W / 2 - 140, Math.min(W / 2, 90 + c * k)) : W / 2, g = Math.min(290, c * k), d = Math.min(290, (I.Lw - c) * k), xg = xc - g, xd = xc + d, y0 = 96, yb = y0 + I.h * k, bouts = [c * k <= 290, (I.Lw - c) * k <= 290], v = (q, o) => t("vues.elev." + q, o);
    const A = appareil(dimensions(I.matiere, E), { x: xg, y: y0, l: g + d, h: yb - y0, k: k / 100, fond: "#f7e6da" });
    let s = RC(xg, y0, g + d, yb - y0, `fill="${A ? "#fff" : "#f7e6da"}"`) + (A ? A.dessin : "") + LG(xg, y0, xd, y0, 'stroke-width="1.5"') + LG(xg, yb, xd, yb, 'stroke-width="1.5"'); for (const [x, plein] of [[xg, bouts[0]], [xd, bouts[1]]]) s += plein ? LG(x, y0, x, yb, 'stroke-width="1.5"') : brisee(x, y0, yb);
    s += nappe(xg, xd, y0 - 6, 22, "") + T(xg, y0 - 40, v("lineaire", { n: fr(GG * (I.NGs + I.NGf) + GQ * (I.NQs + I.NQf), 0) }), RG);
    const milieu = (y0 + yb) / 2;
    if (I.P) {
      const a = I.lb / 2 * k, demi = I.h / 2 * TAN, mg = Math.min(demi, I.a1) * k, md = Math.min(demi, Math.max(0, I.Lw - I.a1 - I.lb)) * k, bord = (x, q, m) => `M${x} ${y0}L${x + q * m} ${y0 + m / k / TAN * k}V${milieu}`;
      s += `<path d="${bord(xc - a, -1, mg)}H${xc + a + md}V${y0 + md / k / TAN * k}L${xc + a} ${y0}Z" fill="#2b6cb0" fill-opacity=".16"/>`; for (const p of [bord(xc - a, -1, mg), bord(xc + a, 1, md)]) s += `<path d="${p}" fill="none" style="stroke:var(--charge)" stroke-width="1.6" stroke-dasharray="7 4"/>`;
      s += RC(xc - a, y0 - 6, 2 * a, 6, 'fill="#4a5662"') + `<path d="M${xc} 14V${y0 - 10}m-6 -11l6 11l6 -11" fill="none" stroke="#2b6cb0" stroke-width="3.5"/>` + T(xc + 12, 24, v("concentree", { p: fr(r.C.NEd, 0) }), RG) + coteH(xc - a - mg, xc + a + md, milieu + 26, `${fr(I.lb + (mg + md) / k)} m`, milieu).replace("<text", '<text paint-order="stroke" style="stroke:#fff;stroke-width:4px"');
      if (I.a1 * k > 26 && bouts[0]) s += coteH(xg, xc - a, yb + 26, `${fr(I.a1)} m`, yb + 4);
    } else s += LG(xg, milieu, xd, milieu, 'stroke-width="1" stroke-dasharray="6 5"') + T(xc, milieu - 6, v("milieu"), 'text-anchor="middle" font-weight="700" paint-order="stroke" style="stroke:#fff;stroke-width:4px"');
    s += coteV(y0, yb, xd + 30, `h = ${fr(I.h)} m`, xd + 5);
    $("elev").innerHTML = SVG(W, yb + 44, s, "Mur vu de face, et diffusion des charges") + `<div class="legende">${I.P ? leg("background:#2b6cb029;border-color:#2b6cb0", v("diffusion", { l: fr(r.C.le) })) : ""}${leg("", v(bouts[0] && bouts[1] ? "entier" : "coupe", { L: fr(I.Lw, 1) }))}</div>`;
  }
  function niveaux(I, r) {
    const v = k => t("vues.niveaux." + k), l = [["T", r.T], ["M", r.M], ["B", r.B]];
    $("niveaux").innerHTML = `<table class="grandeurs"><tr>${["ou", "effort", "ecart", "phi", "resiste", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l.map(([id, x]) => { const q = x.NEd / x.NRd; return `<tr><td>${v(id)}</td><td>${fr(x.NEd, 1)}</td><td>${fr(x.e * 100, 1)} cm</td><td>${fr(x.phi)}</td><td>${fr(x.NRd, 1)}</td><td class="${classe(q) === "non" ? "nok" : "ok"}">${pct(q)}</td></tr>`; }).join("")}</table><p class="aide">${v("note")}</p>`;
  }
  // L'appui à donner à la poutre, pour quelques profondeurs
  function appuis(I, r) {
    const v = (k, o) => t("vues.appuis." + k, o); if (!I.P) { $("appuis").innerHTML = `<p class="aide">${v("sans")}</p>`; return; }
    const l = [...new Set([I.pb, I.t / 2, I.t * 2 / 3, I.t].map(x => Math.round(x * 1000) / 1000))].sort((a, b) => a - b);
    $("appuis").innerHTML = `<table class="grandeurs"><tr>${["profondeur", "longueur"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l.map(p => { const x = longueurAppui(I, p); return `<tr><td>${Math.abs(p - I.pb) < 6e-4 ? `<b>${cm(p)}</b> <span class="num">${v("releve")}</span>` : cm(p)}</td><td>${x === null ? v((I.t - p) / 2 > I.t / 4 + 1e-9 ? "loin" : "aucune") : `${fr(Math.ceil(x * 100 - 1e-6), 0)} cm`}</td></tr>`; }).join("")}</table><p class="aide">${v("note")}</p>`;
  }
  // Ce que change la valeur la moins connue : le mortier, ou la maçonnerie entière
  function sensible(I) {
    const v = (k, o) => t("vues.sensible." + k, o), cle = I.matiere === "connue" ? "fk" : "fm", l = [...new Set([...(cle === "fk" ? [.5, 1, 1.5, 2, 3] : [.5, 1, 2, 4, 8]), I[cle]])].sort((a, b) => a - b);
    $("sensible").innerHTML = `<table class="grandeurs"><tr><th>${v(cle)}</th><th>f<sub>k</sub></th><th>${v("taux")}</th></tr>${l.map(x => { const J = { ...I, [cle]: x }, q = Math.max(...verifier(J).V.map(y => y.taux)), ici = x === I[cle]; return `<tr><td>${ici ? "<b>" : ""}${fr(x, x % 1 ? 1 : 0)} MPa${ici ? "</b>" : ""}</td><td>${fr(resistance(J).fk)} MPa</td><td class="${q > 1 ? "nok" : "ok"}">${pct(q)}</td></tr>`; }).join("")}</table><p class="aide">${v("note_" + cle)}</p>`;
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), f = r.f, cas = x => `${f2(x.gG)} G${x.qs ? " + 1,5 Q<sub>dessus</sub>" : ""}${x.qf ? " + 1,5 Q<sub>plancher</sub>" : ""}${x.qp ? " + 1,5 Q<sub>poutre</sub>" : ""}`, res = x => `${f3(x.phi)} × ${f2(I.t)} m × ${f3(f.fd)} MPa`;
    h3(c("t1"));
    if (I.matiere === "connue") li("fk_connue", "f<sub>k</sub>, saisie", "", `${f2(f.fk)} MPa`); else li("fk", `f<sub>k</sub> = K f<sub>b</sub><sup>0,7</sup> f<sub>m</sub><sup>0,3</sup>${I.joint ? ", K réduit de 20 %" : ""}`, `${f2(f.k)} × ${f1(f.fb)}<sup>0,7</sup> × ${f1(f.fm)}<sup>0,3</sup>`, `${f2(f.fk)} MPa`);
    li("fd", `f<sub>d</sub> = f<sub>k</sub> / γ<sub>M</sub>${f.petit < 1 ? " × (0,7 + 3 A)" : ""}`, `${f2(f.fk)} / ${f1(I.gM)}${f.petit < 1 ? ` × (0,7 + 3 × ${f3(f.A)})` : ""}`, `${f3(f.fd)} MPa`);
    h3(c("t2"));
    li("hauteur", `h<sub>ef</sub> = ρ<sub>2</sub> h`, `${f2(r.rho)} × ${f2(I.h)}`, `${f2(r.hef)} m`);
    li("elancement", `h<sub>ef</sub> / t ≤ ${ELANCEMENT}`, `${f2(r.hef)} / ${f2(I.t)} = ${f1(r.el)}`, tx("E"));
    li("einit", "e<sub>init</sub> = h<sub>ef</sub> / 450, ou le défaut mesuré s'il est plus grand", `max(1000 × ${f2(r.hef)} / 450 ; ${fr(E.w, 0)})`, `${f1(r.einit * 1000)} mm`);
    if (I.pose === "arete") { const n = r.T.Nf || GG * I.NGf + GQ * I.NQf, q = posePlancher(I, f.fd, n); li("arete", `x<sub>c</sub> = R / f<sub>d</sub> ≤ 0,1 t`, `min(${f2(n)} kN/m / ${f3(f.fd)} MPa ; 0,1 × ${f1(E.t)} ; ${f1(E.a)})`, `${f2(q.xc * 100)} cm`); li("ef_arete", "e<sub>f</sub> = t / 2 − x<sub>c</sub> / 2", `${f1(E.t)} / 2 − ${f2(q.xc * 100)} / 2`, `${f1(q.ef * 100)} cm`); }
    else li("ef", "e<sub>f</sub> = t / 2 − a / 3", `${f1(E.t)} / 2 − ${f1(E.a)} / 3`, `${f1(r.ef * 100)} cm`);
    h3(c("t3"));
    li("tete_e", `e<sub>i</sub> = M<sub>id</sub> / N<sub>id</sub> + e<sub>init</sub> ≥ 0,05 t`, `${cas(r.T)} ; max(100 × ${f2(r.T.M)} / ${f1(r.T.N)} + ${f2(r.einit * 100)} ; 0,05 × ${f1(E.t)})`, `${f1(r.T.e * 100)} cm`);
    li("tete_phi", "Φ<sub>i</sub> = 1 − 2 e<sub>i</sub> / t", `1 − 2 × ${f1(r.T.e * 100)} / ${f1(E.t)}`, f3(r.T.phi));
    li("tete", "N<sub>Ed</sub> / (Φ<sub>i</sub> t f<sub>d</sub>)", `${f1(r.T.NEd)} / (${res(r.T)})`, tx("T"));
    h3(c("t4"));
    li("milieu_n", `N<sub>md</sub>, avec la moitié du poids du mur${I.P ? " et la charge de la poutre étalée" : ""}`, `${cas(r.M)} ; ${f1(r.M.N)}${I.P ? ` + ${f1(r.M.p)}` : ""} + ${f2(r.M.gG)} × ${f1(r.poids)} / 2`, `${f1(r.M.NEd)} kN/m`);
    li("milieu_e", `e<sub>mk</sub> = M<sub>md</sub> / N<sub>md</sub> + e<sub>init</sub>${r.M.ek ? " + e<sub>k</sub>" : ""} ≥ 0,05 t`, `max(100 × ${f2(r.M.M)} / ${f1(r.M.NEd)} + ${f2(r.einit * 100)}${r.M.ek ? ` + ${f2(r.M.ek * 100)}` : ""} ; 0,05 × ${f1(E.t)})`, `${f1(r.M.e * 100)} cm`);
    li("milieu_phi", "Φ<sub>m</sub> = (1 − 2 e<sub>mk</sub> / t) e<sup>−u²/2</sup>", `λ = ${f3(r.M.lam)} ; u = ${f3(r.M.u)}`, f3(r.M.phi));
    li("milieu", "N<sub>md</sub> / (Φ<sub>m</sub> t f<sub>d</sub>)", `${f1(r.M.NEd)} / (${res(r.M)})`, tx("M"));
    h3(c("t5")); li("pied", "N<sub>Ed</sub> / (Φ t f<sub>d</sub>), avec tout le poids du mur", `${f1(r.B.NEd)} / (${res(r.B)})`, tx("B"));
    if (r.V.some(v => v.id === "F")) { h3(c("t7")); li("ecrase", "R / (a f<sub>d</sub>)", `${f1(GG * I.NGf + GQ * I.NQf)} / (${f1(E.a)} cm × ${f3(f.fd)} MPa)`, tx("F")); }
    if (I.P) {
      const a = r.C; h3(c("t6"));
      li("poutre_n", "N<sub>Edc</sub> = 1,35 P<sub>G</sub> + 1,5 P<sub>Q</sub>", `1,35 × ${f1(I.P.G)} + 1,5 × ${f1(I.P.Q)}`, `${f1(a.NEd)} kN`);
      li("diffusion", "l<sub>efm</sub> = l<sub>b</sub> + h / √3, au plus jusqu'aux bouts du mur et à la poutre voisine", "", `${f2(a.le)} m`);
      li("beta", I.matiere === "connue" ? "β = 1, sans majoration" : "β = (1 + 0,3 a<sub>1</sub> / h) (1,5 − 1,1 A<sub>b</sub> / A<sub>ef</sub>)", I.matiere === "connue" ? "" : `min(max((1 + 0,3 × ${f2(a.a1)} / ${f2(I.h)}) × (1,5 − 1,1 × ${f3(a.ra)}) ; 1) ; ${f3(a.plafond)})`, f2(a.beta));
      li("axe", "e<sub>c</sub> = (t − p<sub>b</sub>) / 2 ≤ t / 4", `(${f1(E.t)} − ${f1(E.pb)}) / 2`, `${f1(a.e * 100)} cm`);
      li("appui", "N<sub>Edc</sub> / (β A<sub>b</sub> f<sub>d</sub>)", `${f1(a.NEd)} / (${f2(a.beta)} × ${fr(a.Ab * 1e4, 0)} cm² × ${f3(f.fd)} MPa)`, tx("C"));
    }
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["plancher", "poutre"], visible: { plancher: etalee, poutre: [...etalee, "PG", "PQ", "lb", "pb", "a1", "s"] }, choix: { matiere: MATIERE, joint: JOINT, plancher: PLANCHER, pose: POSE, sain: SAIN }, communs: {},
    aides: { geometrie: liste(t, "sain", SAIN), maconnerie: liste(t, "matiere", MATIERE) + liste(t, "joint", JOINT), charge: liste(t, "plancher", PLANCHER) + liste(t, "pose", POSE) },
    plies: ["blocs"], caches: (E, m, C) => C.matiere === "connue" ? ["fb", "fm", "joint"] : ["fk"],
    genres: { t: "epaisseur", h: "portee_courte", fb: "bloc", fm: "mortier", fk: "maconnerie", NGs: "charge", NQs: "charge", NGf: "charge", NQf: "charge", PG: "charge", PQ: "charge", a: "appui_mur", pb: "appui_mur" },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; [E, mode] = g; return non ? null : verifier(I).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    // Renfort : répartir la charge de la poutre par une platine ou un sommier centré sur elle, et poser le plancher plus loin dans le mur. Au-delà de 40 cm, un sommier (choix du site)
    renforts(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), faible = verifier(I).V.some(v => v.id !== "C" && v.taux > 1), plus = (v, l) => [...new Set(l.map(x => Math.min(E.t, Math.ceil(x - 1e-9))))].filter(x => x > v + 1e-9), arrondi = v => +v.toFixed(4);
      const As = plus(E.a, [E.t / 2, E.t * 2 / 3, E.t]), poses = !I.P ? [] : [E.pb, ...plus(E.pb, [E.t / 2, E.t * 2 / 3, E.t])].map(pb => { const l = []; for (let lb = E.lb; lb <= 200; lb = Math.floor(lb / 5 + 1 + 1e-9) * 5) { const a1 = arrondi(E.a1 - (lb - E.lb) / 200); if (a1 < 0 || a1 + lb / 100 > E.Lw || lb / 100 > E.s) break; if (lb > E.lb || pb > E.pb) l.push({ lb, pb, a1 }); } return l; });
      const juger = x => verifier({ ...I, a: (x.a ?? E.a) / 100, ...(x.lb ? { lb: x.lb / 100, pb: x.pb / 100, a1: x.a1 } : {}) }).V, plancher = x => t("chercher.plancher", { a: fr(x.a, 0) }), dire = x => ({ nom: x.lb ? t(x.lb > 40 ? "chercher.sommier" : "chercher.platine", { l: fr(x.lb, 0), p: fr(x.pb, 0) }) : plancher(x), detail: x.lb && x.a ? plancher(x) : t(x.lb ? "chercher.centre" : "chercher.profond"), poids: (x.lb || 0) * (x.pb || 0) + (x.a || 0) / 1000, rang: x.a ? 1 : 0, E: { ...x }, C: {} });
      const sousPoutre = t("chercher.sous_poutre"), sousPlancher = t("chercher.sous_plancher");
      return { max: 4, cles: ["lb", "pb", "a1", "a"], essais: [...poses.map(l => premier(l, juger, dire, sousPoutre)), ...(faible || !I.P ? [premier(As.map(a => ({ a })), juger, dire, sousPlancher), ...As.flatMap(a => poses.map(l => premier(l.map(x => ({ ...x, a })), juger, dire, sousPoutre)))] : [])] };
    },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const r = verifier(I); si(I.matiere === "connue", "moellons"); si(I.matiere !== "connue" && E.fm > 3, "mortier"); si(I.matiere === "pierre", "taille"); { const j = [E.jb1, E.jb2].filter(x => x > 0); si(I.matiere !== "connue" && j.length && (Math.min(...j) < 6 || Math.max(...j) > 15), "joints"); } si(I.a < I.t * 2 / 3 - 1e-9, "appui_court"); si(r.eMax > I.t / 4, "excentre"); si(I.pose !== "arete" && I.plancher === "beton" && I.NGf + I.NQf > 0, "dalle"); si(I.pose === "arete", "arete"); si(I.pose === "arete" && r.pose.x > ARETE * I.t, "arete_large", { x: fr(r.pose.x * 100, 1), l: fr(ARETE * E.t, 1) }); si(r.f.petit < 1, "petit"); si(I.w > 0, "aplomb", { w: fr(E.w, 0), n: fr(r.hef / .45, 0) }); si(I.P, "poutre_axe");
      coupe(I, r); elevation(I, r); niveaux(I, r); appuis(I, r); sensible(I); deroule(I, r);
      const resume = [["mur", `${fr(E.t, 0)} cm × ${fr(I.h)} m`], ["fk", `${fr(r.f.fk)} / ${fr(r.f.fd)} MPa`], ["pire", `${fr(r.M.NEd, 0)} / ${fr(r.M.NRd, 0)} kN/m`, r.M.NEd > r.M.NRd ? "non" : ""], ...(I.P ? [["appui", `${fr(r.C.NEd, 0)} / ${fr(r.C.NRd, 0)} kN`, r.C.NEd > r.C.NRd ? "non" : ""]] : [])];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: mode === "poutre" ? 0 : 1 };
    },
  };
};
