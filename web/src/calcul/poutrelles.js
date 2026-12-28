// poutrelles.js — onglet « Poutrelles-hourdis ». Les textes sont dans textes/4-poutrelles.md, les valeurs du fabricant dans src/donnees.json.
import { diagV } from "./moteur.js";
import { elancement } from "./reperes.js";
import { verifier, admissible, partage } from "./moteur-poutrelles.js";
import { fr, pct, T, LG, RC, SVG, RG, fleche, coteH, coteV, trace, lire, tableau, borne, pas5, aire, treillis, liste, avisEtat, brisee, derouleUsage } from "./commun.js";
import donneesSite from "../donnees.json";
import { chariotDe, cachesUsage, CHARIOT, PNEUS } from "./moteur-usage.js";

const { dta, treillis: panneaux } = donneesSite, X = dta.find(m => m.nom === "X114" && m.montage === "16+4");
export const CLES = ["chi", "ht", "hf", "Pm", "MRdu", "Mfic", "Mfiqp", "I", "Vwu", "Vcu", "Vpu"];
export const champs = {
  plancher: [["L", "m", 5, 1, 9], ["chi", "cm", X.chi, 30, 90], ["ht", "cm", X.ht, 10, 45], ["hf", "cm", X.hf, 2, 12], ["Pm", "kN/m²", X.Pm, .5, 8], ["grev", "kN/m²", 1, 0, 8], ["fck", "MPa", 25, 12, 27], ["age", "ans", 25, .1, 100]],
  fabricant: [["MRdu", "kN·m", X.MRdu, .5, 200], ["Mfic", "kN·m", X.Mfic, .5, 200], ["Mfiqp", "kN·m", X.Mfiqp, .5, 200], ["I", "cm⁴", X.I, 500, 200000], ["Vwu", "kN", X.Vwu, 1, 200], ["Vcu", "kN", X.Vcu, 1, 200], ["Vpu", "kN", X.Vpu, 1, 200]],
  treillis: [["oL", "mm", 5, 3, 16], ["eL", "cm", 20, 5, 40], ["oT", "mm", 5, 3, 16], ["eT", "cm", 20, 5, 40], ["dt", "cm", 2, 1, 10]],
  etat: [["wf", "mm", 0, 0, 20], ["fm", "mm", 0, 0, 200]],
  charge: [["q", "kN/m²", 0, 0, 60], ["Q", "kN", 20, 0, 500], ["plat", "cm", 20, 5, 100], ["a", "m", 1, .1, 8], ["c", "m", 1.6, .1, 8], ["qs", "kN/m²", 16.7, 0, 100], ["lx", "m", 2.4, .2, 9], ["ly", "m", 3, .2, 12], ["y", "m", 2.5, 0, 9], ["psi2", "", .8, 0, 1]],
  usage: [["Qk", "kN", 0, 0, 50], ["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1; const maille = treillis({ $, t }, panneaux, ["oL", "eL", "oT", "eT"], recalculer);
  const donnees = () => ({ chariot: chariotDe(E, C), Qk: E.Qk, mode, L: E.L, chi: E.chi / 100, ht: E.ht / 100, hf: E.hf / 100, Pm: E.Pm, grev: E.grev, fck: E.fck, age: E.age, MRdu: E.MRdu, Mfic: E.Mfic, Mfiqp: E.Mfiqp, I: E.I * 1e-8, Vwu: E.Vwu, Vcu: E.Vcu, Vpu: E.Vpu, As: aire(E.oL) * 100 / E.eL, As2: aire(E.oT) * 100 / E.eT, dt: E.dt / 100, q: E.q, Q: E.Q, plat: E.plat / 100, a: E.a, c: E.c, qs: E.qs, lx: E.lx, ly: E.ly, y: E.y, psi2: E.psi2 });
  const demi = I => I.mode === "machine" ? (I.a + I.plat) / 2 : I.mode === "pied" ? I.plat / 2 : I.lx / 2;
  const erreurs = I => [...(I.dt >= I.hf ? [t("alertes.treillis")] : []), ...(I.hf >= I.ht ? [t("alertes.hauteur")] : []), ...(mode !== "repartie" && 2 * demi(I) > I.L ? [t("alertes.trop_longue")] : [])];
  const chargees = I => mode === "machine" ? (I.c < I.chi ? [0] : [0, Math.round(I.c / I.chi)]) : mode === "pied" ? [0] : [];
  function plan(I, r) {
    const larg = mode === "machine" ? I.c : mode === "ilot" ? I.ly : 0, n = Math.min(24, Math.max(6, Math.ceil(larg / I.chi) + 4)), W = 760, k = Math.min(560 / I.L, 400 / (n * I.chi)), x0 = (W - I.L * k) / 2 + 10, y0 = 46, B = n * I.chi, H = y0 + B * k + 56;
    const X = x => x0 + x * k, Y = z => y0 + z * k, i0 = Math.max(1, Math.floor((n - larg / I.chi) / 2)), z0 = (i0 + .5) * I.chi, ch = chargees(I).map(j => j + i0), mur = 16;
    let s = RC(X(0), y0, I.L * k, B * k, 'fill="#fff" stroke="#b7c0c9" stroke-dasharray="5 4"');
    for (let j = 0; j < n; j++) { const z = (j + .5) * I.chi, on = ch.includes(j) || (mode === "ilot" && Math.abs(z - B / 2) < I.ly / 2 + I.chi / 2 - 1e-9); if (on) s += RC(X(0), Y(z - I.chi / 2), I.L * k, I.chi * k, 'fill="#dbe6f0"'); s += RC(X(0), Y(z) - 3.5, I.L * k, 7, `fill="#cfd5dc" stroke="#16202a" stroke-width=".8"`); }
    for (const x of [X(0) - mur, X(I.L)]) s += RC(x, y0 - 6, mur, B * k + 12, 'fill="#8a95a0" stroke="#16202a"');
    const xa = X(mode === "repartie" ? I.L / 2 : I.y);
    s += LG(xa, y0 - 30, xa, y0 - 10, 'stroke-width="1.6"') + LG(xa, Y(B) + 6, xa, Y(B) + 18, 'stroke-width="1.6"') + T(xa + 8, y0 - 18, "A", 'font-weight="700"') + T(xa + 8, Y(B) + 18, "A", 'font-weight="700"');
    const zc = mode === "machine" ? z0 + I.c / 2 : mode === "pied" ? z0 : B / 2, txt = (x, y, t) => `<text x="${x}" y="${y}" font-size="14" font-weight="700" fill="#1f4e79" stroke="#fff" stroke-width="4" paint-order="stroke" text-anchor="middle">${t}</text>`;
    if (mode === "repartie") s += txt(xa, Y(zc) + 5, `${fr(I.q, 1)} kN/m² partout`);
    else {
      const l = 2 * demi(I), h = mode === "machine" ? I.c + I.plat : mode === "pied" ? I.plat : I.ly, m = Math.max(0, 40 - Math.min(l, h) * k) / 2;
      s += `<g data-charge>` + RC(X(I.y - l / 2) - m, Y(zc - h / 2) - m, l * k + 2 * m, h * k + 2 * m, 'fill="#fff" fill-opacity="0"') + RC(X(I.y - l / 2), Y(zc - h / 2), l * k, h * k, `fill="#2b6cb0" fill-opacity="${mode === "ilot" ? .3 : .1}" stroke="#2b6cb0" stroke-width="1.4"`);
      if (mode !== "ilot") for (const x of r.pieds) for (const z of mode === "machine" ? [z0, z0 + I.c] : [z0]) s += RC(X(x - I.plat / 2), Y(z - I.plat / 2), I.plat * k, I.plat * k, 'fill="#2b6cb0"');
      s += txt(xa, mode === "pied" ? Y(z0) - I.plat * k / 2 - 8 : Y(zc) + 5, mode === "ilot" ? `${fr(I.qs, 1)} kN/m²` : `${mode === "machine" ? "4 × " : ""}${fr(I.Q, 0)} kN`) + "</g>";
      if (I.y * k > 40) s += coteH(X(0), xa, y0 - 14, `${fr(I.y)} m`);
    }
    s += coteH(X(0), X(I.L), Y(B) + 40, `L = ${fr(I.L)} m`, Y(B) + 12) + coteV(Y(.5 * I.chi), Y(1.5 * I.chi), X(0) - 34, "", X(0) - mur) + T(X(0) - 42, Y(I.chi) + 4, `${fr(E.chi, 1)} cm`, 'text-anchor="end"');
    $("plan").innerHTML = SVG(W, H, s, "Plan des poutrelles, des murs et de la charge"); ech = k;
    $("aidePlan").textContent = t(mode === "repartie" ? "vues.plan.partout" : "vues.plan.glisser");
    $("legPlan").innerHTML = `<span><i style="background:#8a95a0;border-color:#16202a"></i>${t("legende.mur")}</span><span><i style="background:#cfd5dc;border-color:#16202a"></i>${t("legende.poutrelle")}</span>${mode === "repartie" ? "" : `<span><i style="background:var(--bande)"></i>${t("legende.bande")}</span>`}`;
  }
  function coupe(I, r) {
    const ch = chargees(I), der = ch.length > 1 ? ch[1] : 0, n = Math.min(12, Math.max(4, der + 3)), W = 760, k = 600 / (n * I.chi), x0 = 84, y0 = 84, X = x => x0 + x * k, Y = z => y0 + z * k, B = n * I.chi, H = Y(I.ht) + 74, he = I.ht - I.hf, t = .055, am = .03, ht = Math.min(.045, he / 3), P0 = 1;
    let s = "";
    for (let j = 0; j <= n; j++) {                     // entrevous, coupés aux deux bords de la vue
      const a = Math.max(0, (j - .5) * I.chi + t - .015), b = Math.min(B, (j + .5) * I.chi - t + .015); if (b <= a) continue;
      s += RC(X(a), Y(I.hf), (b - a) * k, (he - ht) * k, 'fill="#fff" stroke="#16202a" stroke-width=".9"');
      const nb = Math.max(1, Math.round((b - a) / .16)), l = (b - a) / nb; for (let i = 0; i < nb; i++) s += RC(X(a + i * l + .015), Y(I.hf + .025), (l - .03) * k, (he - ht - .05) * k, 'fill="#f5f7f6" stroke="#8a95a0" stroke-width=".7" rx="4"');
    }
    s += RC(X(0), Y(0), B * k, I.hf * k, 'fill="#e8ebee"') + LG(X(0), Y(0), X(B), Y(0), 'stroke-width="1.2"') + LG(X(0), Y(I.hf), X(B), Y(I.hf), 'stroke-width="1.2"') + LG(X(0), Y(I.dt), X(B), Y(I.dt), 'style="stroke:var(--acier)" stroke-width="1.6" stroke-dasharray="9 3"');
    for (let j = 0; j < n; j++) { const x = (j + .5) * I.chi, on = ch.includes(j - P0); s += RC(X(x - t + .015), Y(I.hf) - 1, 2 * (t - .015) * k, (he - ht) * k + 1, 'fill="#e8ebee"') + `<path d="M${X(x - t)} ${Y(I.ht)}H${X(x + t)}V${Y(I.ht - ht)}H${X(x + am)}V${Y(I.hf + he * .3)}H${X(x - am)}V${Y(I.ht - ht)}H${X(x - t)}Z" fill="${on ? "#a9c3db" : "#cfd5dc"}" stroke="#16202a" stroke-width="1.2"/>`; for (const e of [-.025, 0, .025]) s += `<circle cx="${X(x + e)}" cy="${Y(I.ht - ht / 2)}" r="2" style="fill:var(--acier)"/>`; }
    for (const x of [X(0), X(B)]) s += brisee(x, Y(0) - 8, Y(I.ht) + 6);
    if (ch.length) (mode === "machine" ? [0, I.c] : [0]).forEach((c, i, l) => { const x = (P0 + .5) * I.chi + c, serre = I.c * k < 100 && l.length > 1; s += RC(X(x - I.plat / 2), Y(0) - 4, I.plat * k, 4, 'fill="#2b6cb0"') + fleche(X(x), Y(0) - 3, 32); if (!serre || !i) s += T(X(x + (serre ? I.c / 2 : 0)), Y(0) - 42, serre ? `2 files de 2 × ${fr(I.Q, 0)} kN` : `${mode === "machine" ? "2 × " : ""}${fr(I.Q, 0)} kN`, `text-anchor="middle" ${RG}`); });
    else { s += LG(X(0), Y(0) - 32, X(B), Y(0) - 32, 'style="stroke:var(--charge)" stroke-width="2"'); for (let i = 0; i <= 14; i++) s += fleche(X(B * i / 14), Y(0), 32); s += T(X(B / 2), Y(0) - 40, `${fr(mode === "ilot" ? I.qs : I.q, 1)} kN/m²`, `text-anchor="middle" ${RG}`); }
    s += coteH(X((n - 2.5) * I.chi), X((n - 1.5) * I.chi), Y(I.ht) + 26, `${fr(E.chi, 1)}`, Y(I.ht) + 5) + coteV(Y(0), Y(I.ht), X(0) - 26, fr(E.ht, 0), X(0) - 4) + coteV(Y(0), Y(I.hf), X(B) + 26, fr(E.hf, 1), X(B) + 4);
    if (mode === "machine" && I.c >= I.chi) s += coteH(X((P0 + .5) * I.chi), X((P0 + .5) * I.chi + I.c), Y(I.ht) + 54, `pieds : ${fr(I.c * 100, 0)}`);
    $("coupe").innerHTML = SVG(W, H, s, "Coupe en travers : poutrelles, entrevous, dalle de compression et charge");
  }
  function elevation(I, r) {
    const W = 760, x0 = 100, k = 560 / I.L, y0 = 76, h = Math.min(60, Math.max(26, I.ht * k)), X = x => x0 + x * k, H = y0 + h + 88, c = r.els;
    let s = RC(X(0) - 18, y0, I.L * k + 36, h, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + LG(X(0) - 18, y0 + h * I.hf / I.ht, X(I.L) + 18, y0 + h * I.hf / I.ht, 'stroke-width=".8" stroke-dasharray="6 3"') + LG(X(0) - 14, y0 + h * .9, X(I.L) + 14, y0 + h * .9, 'style="stroke:var(--acier)" stroke-width="2.4"');
    for (const x of [X(0) - 18, X(I.L)]) s += RC(x, y0 + h, 18, 34, 'fill="#8a95a0" stroke="#16202a"');
    const nappe = (a, b, t, v) => { let o = LG(X(a), y0 - t, X(b), y0 - t, 'style="stroke:var(--charge)" stroke-width="2"'); const n = Math.max(2, Math.round((b - a) * k / 34)); for (let i = 0; i <= n; i++) o += fleche(X(a + (b - a) * i / n), y0, t); return o + (v ? T(X((a + b) / 2), y0 - t - 7, v, `text-anchor="middle" ${RG}`) : ""); };
    const autour = r.q * I.chi;
    if (autour) s += mode === "repartie" ? nappe(0, I.L, 28, `${fr(autour)} kN/m`) : nappe(0, I.L, 16) + (c.P.length && Math.min(...c.P.map(p => p[1])) < I.L - Math.max(...c.P.map(p => p[1])) ? T(X(I.L), y0 - 24, `autour : ${fr(autour)} kN/m`, `text-anchor="end" ${RG}`) : T(X(0), y0 - 24, `autour : ${fr(autour)} kN/m`, RG));
    for (const [P, x] of c.P) s += fleche(X(x), y0, 38) + T(X(x), y0 - 45, `${fr(P, 1)} kN`, `text-anchor="middle" ${RG}`);
    if (r.ilot) s += nappe(r.a, r.b, 34, `${fr(I.qs * r.larg)} kN/m`);
    s += coteH(X(0), X(I.L), y0 + h + 56, `L = ${fr(I.L)} m`, y0 + h + 38) + T(X(0), y0 + h + 80, `bande de plancher portée : ${fr(E.chi, 1)} cm de large`);
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutrelle et de ses charges");
    return { z: $("elev"), X, y2: y0 + h, W };
  }
  function graphes(I, r, regle) {
    const V = diagV(I.L, r.elu);
    $("tgP").textContent = t("vues.efforts.poutrelle", { L: fr(I.L) });
    $("gP").innerHTML = trace(I.L, r.M, V, r.w, I.MRdu, r.VRd, r.lim, "kN·m", "kN"); lire($("gP"), I.L, r.M, V, r.w, "kN·m", "kN", regle);
    if (!r.pieds.length) { $("gN").innerHTML = `<p class="aide">${t("vues.efforts.sans_objet")}</p>`; return; }
    let nMin = 0; for (let n = 1; n <= 60 && !nMin; n++) if (partage(I, n) <= 1) nMin = n;
    const ns = [...new Set([1, 2, 4, 8, 12, 16, 20, ...(nMin ? [nMin] : [])])].sort((a, b) => a - b), taux = ns.map(n => partage(I, n)), W = 400, m = Math.max(...taux, 1.2), h = 210, y = v => 250 - h * v / m, l = 360 / ns.length;
    let s = ""; ns.forEach((n, i) => { const x = 30 + i * l, c = taux[i] > 1 ? "#a32020" : "#1c6b45"; s += RC(x + 4, y(taux[i]), l - 8, 250 - y(taux[i]), `fill="${c}" fill-opacity=".75"`) + T(x + l / 2, y(taux[i]) - 5, fr(taux[i]), 'text-anchor="middle"') + T(x + l / 2, 266, n, `text-anchor="middle"${n === nMin ? ' font-weight="700"' : ""}`); });
    s += LG(26, 250, 394, 250) + LG(26, y(1), 394, y(1), 'stroke-width="1.4" stroke-dasharray="7 4"') + T(24, y(1) + 4, "1", 'text-anchor="end"') + T(210, 286, t("vues.efforts.axe"), 'text-anchor="middle"') + T(30, 16, t("vues.efforts.taux"), 'font-weight="700"');
    $("gN").innerHTML = SVG(W, 296, s, "Taux de travail selon le nombre de poutrelles") + `<p class="aide">${nMin === 1 ? t("vues.efforts.une") : nMin ? t("vues.efforts.plusieurs", { n: nMin, m: fr(nMin * I.chi, 1) }) : t("vues.efforts.aucune")} ${t("vues.efforts.profile")}</p>`;
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), tx = id => pct(r.V.find(v => v.id === id).taux), chi = fr(I.chi, 3), P = r.pieds.length;
    const mom = (c, v) => P ? `${f2(c.u)} kN/m sur ${f2(I.L)} m, et ${c.P.map(([p, x]) => `${f1(p)} kN à ${f2(x)} m`).join(", ")}` : r.ilot ? `${f2(c.u)} kN/m sur ${f2(I.L)} m, et ${c.r.map(([p, a, b]) => `${f2(p)} kN/m de ${f2(a)} à ${f2(b)} m`).join(", ") || "aucune charge"}` : `${f2(c.u)} × ${f2(I.L)}² / 8`;
    h3(t("calcul.ce_que_porte_une_poutrelle"));
    li("poids_permanent", "g = P<sub>m</sub> + revêtement", `${f2(I.Pm)} + ${f2(I.grev)}`, `${f2(r.g)} kN/m²`);
    li("poids_par_metre_de_poutrelle", "g χ", `${f2(r.g)} × ${chi}`, `${f2(r.g * I.chi)} kN/m`);
    if (P) li("charge_concentree_recue", "un pied entier par rangée, ou deux si les files sont plus proches que l'entraxe", `${r.parNervure} × ${f1(r.Q)}`, `${f1(r.parNervure * r.Q)} kN`);
    else li("charge_etalee_recue", r.ilot ? "q<sub>s</sub> × largeur portée" : "q χ", r.ilot ? `${f2(r.qs)} × ${fr(r.larg, 3)}` : `${f2(r.q)} × ${chi}`, `${f2(r.ilot ? r.qs * r.larg : r.q * I.chi)} kN/m`);
    h3(t("calcul.securite_charges_ponderees"));
    li("moment_demande", "M<sub>Ed</sub>, avec 1,35 g et 1,5 q (ou 1,5 Q)", mom(r.elu), `${f1(r.MEd)} kN·m`);
    li("flexion", "M<sub>Ed</sub> / M<sub>Rd,u</sub>", `${f1(r.MEd)} / ${f2(I.MRdu)}`, tx("M"));
    li("tranchant_resistant", "V<sub>Rd</sub> = min(V<sub>wu</sub> ; V<sub>cu</sub> ; V<sub>pu</sub>)", `min(${f2(I.Vwu)} ; ${f2(I.Vcu)} ; ${f2(I.Vpu)})`, `${f2(r.VRd)} kN`);
    li("effort_tranchant", "V<sub>Ed</sub> / V<sub>Rd</sub>", `${f1(r.VEd)} / ${f2(r.VRd)}`, tx("V"));
    h3(t("calcul.service_traction_dans_le_bas"));
    li("charge_entiere", "M<sub>ser</sub> / M<sub>fi,c</sub>, avec g + q (ou g + Q)", `${f1(r.Mser)} / ${f2(I.Mfic)}`, tx("S"));
    li("longue_duree", `M<sub>qp</sub> / M<sub>fi,qp</sub>, avec g + ψ<sub>2</sub> q${P ? " ; la machine compte entière, car elle reste en place" : ""}`, `ψ<sub>2</sub> = ${f2(I.psi2)} ; ${f1(r.Mqp)} / ${f2(I.Mfiqp)}`, tx("P"));
    if (r.po) { h3(t("calcul.un_pied_pose_entre_deux"));
      li("contour_qui_resiste", "u<sub>1</sub>, à 2 d du bord de la platine", `4 × ${f2(I.plat)} + 4 π × ${fr(I.dt, 3)}`, `${f2(r.po.u1)} m`);
      li("poinconnement_de_la_dalle", "v<sub>Ed</sub> = 1,5 Q / (u<sub>1</sub> d), comparé à v<sub>Rd,c</sub>", `${f1(1.5 * r.Q)} kN / (${f2(r.po.u1)} × ${fr(I.dt, 3)} m²) = ${f2(r.po.vEd)} MPa, pour ${f2(r.po.vRd)} MPa`, tx("T")); }
    h3(t("calcul.titre_fleche", { n: r.po ? 5 : 4 }));
    li("rigidite_de_longue_duree", "E<sub>cm</sub> I / (1 + φ)", `${fr(r.Ecm, 0)} MPa × ${fr(E.I, 0)} cm⁴ / (1 + ${f2(r.phi)})`, `${fr(r.Ecm * 1000 * I.I / (1 + r.phi), 0)} kN·m²`);
    li("retrait", "ε<sub>reste</sub> χ h<sub>f</sub> e / I, puis L² / 8", `${fr(r.ret.eps * 1000, 3)} ‰ ; e = ${f1(r.ret.e * 100)} cm`, `${fr(r.ret.w, 2)} mm`);
    li("fleche_ajoutee", "limite L / 500 ; section supposée non fissurée, retrait à venir compris", `${f1(r.wmax)} mm pour ${f1(r.lim)} mm`, tx("F"));
    derouleUsage(t, { h3, li }, r.V, I.chariot, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "machine", "pied", "ilot"],
    visible: { repartie: ["q", "psi2"], machine: ["Q", "plat", "a", "c", "y", "q", "psi2"], pied: ["Q", "plat", "y", "q", "psi2"], ilot: ["qs", "lx", "ly", "y", "q", "psi2"] },
    surMode: (E, mode) => { if (mode === "repartie" && !E.q) E.q = 2.5; if (mode !== "repartie" && E.q === 2.5) E.q = 0; E.psi2 = mode === "repartie" ? .3 : .8; },
    choix: { chariot: CHARIOT, pneus: PNEUS, montage: ["connu", "inconnue"], talon: ["sain", "abime"] }, plies: ["etat", "usage"], caches: (E, m, C) => cachesUsage(C, m, ["repartie"]), communs: { Qk: "Qk", fck: "fck", q: "q", Q: "Q", plat: "plat", psi2: "psi2" }, genres: { essieu: "charge", Qk: "charge", L: "portee_courte", dt: "treillis", grev: "leger", fck: "beton", Q: "charge", qs: "charge", q: "charge" },
    aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "pneus", PNEUS)}`, etat: liste(t, "talon", ["sain", "abime"]), fabricant: `<select data-id="montage" aria-label="${t("choix.titre")}">${dta.map((m, i) => `<option value="${i}">KP1 ${m.nom}, ${t("choix.montage")} ${m.montage}</option>`).join("")}<option value="autre">${t("choix.autre")}</option><option value="inconnue">${t("choix.inconnue")}</option></select>`, treillis: maille.html },
    remise: () => maille.remise(),
    branche({ poser }) { maille.branche(poser); $("montage").onchange = ev => { const m = dta[ev.target.value]; C.montage = ev.target.value === "inconnue" ? "inconnue" : "connu"; if (m) poser(Object.fromEntries(CLES.map(k => [k, m[k]]))); recalculer(); }; },
    evaluer(E_, mode_) { if (C.montage === "inconnue" || C.talon === "abime") return null; const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), m = demi(I), non = erreurs(I).length; if (mode !== "repartie") I.y = borne(I.y, m, I.L - m); [E, mode] = g; return non ? null : verifier(I, 1, { pas: 360 }).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_;
      const memes = dta.findIndex(m => CLES.every(k => Math.abs(m[k] - E[k]) < 1e-9)); const choix = C.montage === "inconnue" ? "inconnue" : memes < 0 ? "autre" : String(memes);
      $("montage").value = choix; maille.suivre(E);
      if (C.talon === "abime") return { bloque: t("talon_abime") };
      if (choix === "inconnue") return { bloque: t("inconnue") };
      const I = donnees(), l = erreurs(I), m = demi(I), avis = [];
      if (l.length) return { bloque: l };
      if (mode !== "repartie") { const y = borne(I.y, m, I.L - m); if (Math.abs(y - I.y) > 1e-6) avis.push(t("alertes.ramenee")); I.y = y; }
      const r = verifier(I);
      if (r.Mser > I.Mfic || r.Mqp > I.Mfiqp) avis.push(t("alertes.fissure"));
      if (r.pieds.length) avis.push(t(r.parNervure > 1 ? "alertes.files_proches" : "alertes.une_poutrelle"));
      if (mode === "ilot" && I.ly < I.chi) avis.push(t("alertes.ilot_etroit"));
      avis.push(...avisEtat(t, E, [], r.wmax));
      plan(I, r); coupe(I, r); graphes(I, r, elevation(I, r)); deroule(I, r);
      const resume = [["portee", `${fr(I.L)} m`], elancement(t, E.L, E.ht / 100, "poutrelles"), ["moment", `${fr(r.MEd, 1)} / ${fr(I.MRdu, 1)} kN·m`, r.MEd > I.MRdu ? "non" : ""], ["tranchant", `${fr(r.VEd, 1)} / ${fr(r.VRd, 1)} kN`, r.VEd > r.VRd ? "non" : ""], ["service", `${fr(r.Mser, 1)} / ${fr(I.Mfic, 1)} kN·m`, r.Mser > I.Mfic ? "non" : ""], ["fleche", `${fr(r.wmax, 1)} / ${fr(r.lim, 1)} mm`, r.wmax > r.lim ? "non" : ""]];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites." + mode), lieu: mode !== "repartie", depart: { y: I.y }, glisser: (E, d, dx) => { E.y = borne(pas5(d.y + dx / ech), m, E.L - m); } };
    },
  };
};
