// soutenement.js — onglet « Mur de soutènement » : mur poids en pierre, ou mur en béton armé avec talon. Textes : textes/21-soutenement.md.
import { EAU, admissible, largeur, necessaires, rad, reaction, verifier } from "./moteur-soutenement.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, coteH, coteV, tableau, liste, BARRE, anciennes } from "./commun.js";
import { champsSol, choixSol, communsSol, genresSol, cachesSol, aideSol, terrain, dessinSol } from "./sol.js";

export const champs = {
  charge: [["q", "kN/m²", 2.5, 0, 100], ["psi2", "", .3, 0, 1]],
  mur: [["H", "m", 2.2, .4, 8], ["et", "cm", 60, 20, 300], ["B", "m", 1.5, .3, 6], ["ev", "cm", 25, 12, 100], ["hs", "cm", 30, 12, 120], ["lp", "m", .3, 0, 4], ["lt", "m", 1, .2, 6]],
  terres: [["phi", "°", 30, 15, 45], ["gt", "kN/m³", 19, 12, 24], ["beta", "°", 0, 0, 35], ["D", "m", .4, 0, 3], ["hw", "m", 0, 0, 8], ["gsat", "kN/m³", 20, 15, 24]],
  maconnerie: [["gm", "kN/m³", 22, 15, 30], ["fb", "MPa", 20, 1, 150], ["fm", "MPa", 1, .1, 20], ["fk", "MPa", 1.5, .1, 30], ["gM", "", 3, 1, 6], ["fv0", "MPa", .1, 0, .4]],
  beton: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500], ["c", "cm", 5, 2, 15]],
  aciers: [["ov", "mm", 12, 5, 32], ["sv", "cm", 15, 5, 40], ["ot", "mm", 12, 5, 32], ["st", "cm", 15, 5, 40], ["op", "mm", 12, 5, 32], ["sp", "cm", 15, 5, 40]],
  sol: [["phf", "°", 30, 10, 45], ...champsSol.filter(([k]) => k !== "EM" && k !== "al").map(c => c[0] === "pl" ? ["pl", "MPa", .6, .05, 10] : c)],
};
const CHOIX = { fruit: ["aval", "amont"], sain: ["oui", "non"], matiere: ["pierre", "brique", "connue"] }, BA = ["ev", "hs", "lp", "lt", "fck", "fyk", "c", "barre", "ov", "sv", "ot", "st", "op", "sp"], MP = ["et", "B", "fruit", "gm", "matiere", "fb", "fm", "fk", "gM", "fv0"], TERRE = "#efe6d8", ROUGE = "#a32020", BLEU = "#2b7bb0";
export default ({ $, t, C }) => {
  let E, mode;
  const poids = () => mode === "poids", fer = (o, s) => aire(o) * 100 / s;
  const donnees = () => ({ type: mode, H: E.H, beta: rad(E.beta), phi: rad(E.phi), gt: E.gt, gsat: E.gsat, q: E.q, psi2: E.psi2, hw: Math.min(E.hw, E.H), D: E.D, phf: rad(E.phf), terrain: terrain(E, C).terrain, sain: C.sain === "oui", ...(poids() ? { et: E.et / 100, B: E.B, fruit: C.fruit, gm: E.gm, matiere: C.matiere, fb: E.fb, fm: E.fm, fk: E.fk, gM: E.gM, fv0: E.fv0 } : { ev: E.ev / 100, hs: E.hs / 100, lp: E.lp, lt: E.lt, B: E.lp + E.ev / 100 + E.lt, fck: E.fck, fyk: E.fyk, barre: C.barre, c: E.c / 100, As: { v: fer(E.ov, E.sv), t: fer(E.ot, E.st), p: fer(E.op, E.sp) } }) });
  const erreurs = () => [...(E.beta > E.phi ? ["pente"] : []), ...(E.hw > E.H ? ["eau"] : []), ...(poids() ? E.et / 100 > E.B + 1e-9 ? ["tete"] : [] : [...(E.hs / 100 >= E.H * .6 ? ["semelle"] : []), ...(Math.min(E.ev, E.hs) < 2 * E.c ? ["enrobage"] : [])])].map(k => t("alertes." + k));
  const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, quel = c => [t(c.gW > 1 ? "cas.lourd" : "cas.leger"), t(["cas.sans", "cas.derriere", "cas.partout"][c.s])].join(", ");
  // Contour du mur, en mètres : x depuis l'avant de la base, z depuis son dessous
  const contour = I => I.type === "poids" ? I.fruit === "aval" ? [[0, 0], [I.B - I.et, I.H], [I.B, I.H], [I.B, 0]] : [[0, 0], [0, I.H], [I.et, I.H], [I.B, 0]] : [[0, 0], [0, I.hs], [I.lp, I.hs], [I.lp, I.H], [I.lp + I.ev, I.H], [I.lp + I.ev, I.hs], [I.B, I.hs], [I.B, 0]];
  function assises(I, X, Y, k) {                                                  // pierres : assises et joints décalés, coupés par le contour
    const n = Math.max(3, Math.round(I.H / .28)), h = I.H / n; let s = "";
    for (let i = 0; i < n; i++) { if (i) s += LG(X(0), Y(i * h), X(I.B), Y(i * h), 'stroke-width=".7"'); for (let x = (i % 2 ? .22 : .42) - (i % 3) * .06; x < I.B; x += .36 + .08 * ((i * 7 + Math.round(x * 10)) % 3)) s += LG(X(x), Y(i * h), X(x), Y((i + 1) * h), 'stroke-width=".7"'); }
    return s;
  }
  function coupe(I, r) {
    const { S } = r, W = 760, h = S.h, dehors = Math.max(.9, I.H * .55), k = Math.min(500 / (I.B + 2 * dehors), 300 / (Math.max(h, I.H) + dehors * Math.tan(I.beta) + .3)), larg = I.B + 2 * dehors, x0 = (W - 110 - larg * k) / 2 + dehors * k, haut = I.H + (I.B + dehors) * Math.tan(I.beta), yh = 56, X = x => x0 + x * k, Y = z => yh + (haut - z) * k, P = contour(I), pt = p => p.map(([x, z]) => `${X(x).toFixed(1)} ${Y(z).toFixed(1)}`).join("L"), xt = poids() ? I.fruit === "aval" ? I.B : I.et : I.lp + I.ev, bord = I.B + dehors, zb = I.H + (bord - xt) * Math.tan(I.beta), bas = -.18 * I.H, bleu = `style="fill:${BLEU}"`;
    let s = `<path d="M${pt([[-dehors, I.D], [bord, I.D], [bord, bas], [-dehors, bas]])}Z" fill="${TERRE}"/><path d="M${pt([[xt, I.H], [bord, zb], [bord, bas], [xt, bas]])}Z" fill="${TERRE}"/>`;
    if (I.hw > 0) s += `<path d="M${pt([[xt, I.hw], [bord, I.hw], [bord, bas], [xt, bas]])}Z" fill="${BLEU}" fill-opacity=".16"/>` + LG(X(xt), Y(I.hw), X(bord), Y(I.hw), `style="stroke:${BLEU}" stroke-width="1.6" stroke-dasharray="8 4"`);
    if (poids()) s += `<clipPath id="murpoids"><path d="M${pt(P)}Z"/></clipPath><path d="M${pt(P)}Z" fill="#dccbb3"/><g clip-path="url(#murpoids)">${assises(I, X, Y, k)}</g><path d="M${pt(P)}Z" fill="none" stroke="#16202a" stroke-width="1.8"/>`;
    else { const c = I.c, f = p => `<path d="M${pt(p)}" fill="none" ${AC} stroke-width="2.6"/>`; s += `<path d="M${pt(P)}Z" fill="#e3e6e9" stroke="#16202a" stroke-width="1.8"/>` + f([[xt - c, I.H - .04], [xt - c, c], [Math.max(.05, I.lp - .15), c]]) + f([[I.lp + .04, I.hs - c], [I.B - .05, I.hs - c]]) + (I.lp > 0 ? f([[.05, c], [xt - c, c]]) : ""); }
    s += LG(X(-dehors), Y(I.D), X(poids() && I.fruit === "aval" ? (I.B - I.et) * I.D / I.H : I.D > (I.hs || 0) ? I.lp || 0 : 0), Y(I.D), 'stroke-width="1.6"') + LG(X(xt), Y(I.H), X(bord), Y(zb), 'stroke-width="1.6"');
    if (I.q > 0) { const n = Math.max(3, Math.round((bord - xt) * k / 34)); for (let i = 0; i <= n; i++) { const x = xt + (bord - xt) * i / n; s += fleche(X(x), Y(I.H + (x - xt) * Math.tan(I.beta)), 20); } s += T(X((xt + bord) / 2), Y(zb) - 28, `q = ${fr(I.q, 1)} kN/m²`, `text-anchor="middle" ${RG}`); }
    // Poussée sur le plan arrière : terres, exploitation, eau
    const F = S.F, plan = Math.max(xt, S.l), pied = F.pied + F.Q / h * I.q + F.eau, kp = 78 / Math.max(1, pied), xp = X(bord) + 20, tri = (l, c) => `<path d="M${l.map(([v, z]) => `${xp + v * kp} ${Y(z)}`).join("L")}Z" fill="${c}" fill-opacity=".75"/>`, qk = F.Q / h * I.q, w = S.w;
    s += LG(X(S.l), Y(0), X(S.l), Y(h), 'stroke-width="1.3" stroke-dasharray="6 4"') + tri([[0, h], [qk, h], [qk, 0], [0, 0]], "#2b6cb0") + tri([[qk, h], [qk + F.nappe, w], [qk + F.pied, 0], [qk, 0]], "#b07a3c") + (w > 0 ? tri([[qk + F.nappe, w], [qk + F.pied + F.eau, 0], [qk + F.pied, 0]], BLEU) : "") + LG(xp, Y(h), xp, Y(0), 'stroke-width="1.2"') + T(xp + pied * kp + 5, Y(0) - 2, `${fr(pied, 0)} kPa`, 'font-weight="700"');
    // Réaction du sol, charges réelles, cas de la portance
    const c = r.Sels.c, R = reaction(c.N, c.xR, I.B), ks = 44 / R.max, y0 = Y(0), pts = Array.from({ length: 41 }, (_, i) => [I.B * i / 40, R.p(I.B * i / 40)]); s += `<path d="M${X(0)} ${y0}L${pts.map(([x, p]) => `${X(x).toFixed(1)} ${(y0 + p * ks).toFixed(1)}`).join("L")}L${X(I.B)} ${y0}Z" fill="#8a95a0" fill-opacity=".55" stroke="#4a5662"/>` + T(X(c.e >= 0 ? 0 : I.B) + (c.e >= 0 ? -8 : 8), y0 + 34, `${fr(R.max, 0)} kPa`, `text-anchor="${c.e >= 0 ? "end" : "start"}" font-weight="700"`);
    const yc = y0 + 72; s += coteH(X(0), X(I.B), yc + (poids() ? 0 : 26), `B = ${fr(I.B)} m`, y0 + 48) + (poids() ? coteH(X(I.fruit === "aval" ? I.B - I.et : 0), X(xt), Y(I.H) - (I.q > 0 && I.fruit === "amont" ? 14 : 12), fr(I.et), Y(I.H) - 3) : (I.lp > 0 ? coteH(X(0), X(I.lp), yc, fr(I.lp), y0 + 48) : "") + coteH(X(xt), X(I.B), yc, fr(I.lt), y0 + 48)) + coteV(Y(I.H), y0, X(-dehors) - 24, `H = ${fr(I.H)} m`, X(-dehors) - 4);
    if (I.D > 0) s += T(X(-dehors) + 6, Y(I.D) - 6, `D = ${fr(I.D)} m`); if (I.hw > 0) s += T(X(bord) - 6, Y(I.hw) - 6, fr(I.hw) + " m", `text-anchor="end" ${bleu}`);
    $("coupe").innerHTML = SVG(W, yc + (poids() ? 30 : 56), s, "Coupe du mur, terres retenues, poussée et réaction du sol") + `<div class="legende">${leg("background:#b07a3c", t("vues.coupe.terres"))}${I.q > 0 ? leg("background:#2b6cb0", t("vues.coupe.charge")) : ""}${I.hw > 0 ? leg(`background:${BLEU}`, t("vues.coupe.eau")) : ""}${leg("background:#8a95a0", t("vues.coupe.sol"))}${leg("border:0;border-top:2px dashed #16202a;height:0", t("vues.coupe.plan"))}</div>`;
  }
  // Où passe la charge sous la base : les trois limites et les trois points
  function base(I, r) {
    const W = 760, x0 = 210, l = 400, X = x => x0 + l * Math.min(1.12, Math.max(-.12, x / I.B)); let s = "", y = 30;
    for (const [id, c, part] of [["RQ", r.RQ, 1 / 4], ["RC", r.RC, 1 / 4], ["RU", r.RU, 7 / 15]]) {
      const v = r.V.find(v => v.id === id), bon = v.taux <= 1; s += T(x0 - 16, y + 18, t("vues.base." + id), 'text-anchor="end"') + RC(x0, y, l, 26, 'fill="#eef1f4" stroke="#8a95a0"') + RC(x0 + l * (.5 - part), y, l * 2 * part, 26, 'fill="#cfe5d6"') + LG(x0 + l / 2, y - 3, x0 + l / 2, y + 29, 'stroke-width="1" stroke-dasharray="4 3"');
      s += `<path d="M${X(c.xR)} ${y + 1}v24" stroke="${bon ? "#1c6b45" : ROUGE}" stroke-width="4"/><circle cx="${X(c.xR)}" cy="${y + 13}" r="6" fill="${bon ? "#1c6b45" : ROUGE}"/>` + T(x0 + l + 60, y + 18, pct(v.taux), `font-weight="700" ${bon ? "" : 'style="fill:var(--rouge)"'}`); y += 46;
    }
    s += T(x0, y + 6, t("vues.base.avant")) + T(x0 + l, y + 6, t("vues.base.arriere"), 'text-anchor="end"'); $("base").innerHTML = SVG(W, y + 18, s, "Place de la charge sous la base, et limites");
  }
  function dedans(I, r) {
    const v = (k, o) => t("vues.dedans." + k, o);
    if (poids()) {
      const W = 760, k = Math.min(330 / I.H, 420 / I.B), x0 = 380 - I.B * k / 2, X = x => x0 + x * k, Y = t => 20 + t * k, P = contour(I).map(([x, z]) => `${X(x).toFixed(1)} ${Y(I.H - z).toFixed(1)}`).join("L"), av = j => I.fruit === "aval" ? I.B - j.l : 0; let s = `<path d="M${P}Z" fill="#dccbb3" stroke="#16202a" stroke-width="1.6"/>`;
      for (const j of r.joints) s += LG(X(av(j)), Y(j.t), X(av(j) + j.l), Y(j.t), 'stroke-width=".6"'); s += `<path d="M${r.joints.map(j => `${X(av(j) + Math.max(-.1 * I.B, Math.min(j.l + .1 * I.B, j.xR))).toFixed(1)} ${Y(j.t).toFixed(1)}`).join("L")}" fill="none" stroke="${ROUGE}" stroke-width="2.6"/>` + r.joints.map(j => `<circle cx="${X(av(j) + Math.max(-.1 * I.B, Math.min(j.l + .1 * I.B, j.xR)))}" cy="${Y(j.t)}" r="3.4" fill="${ROUGE}"/>`).join("");
      $("dedans").innerHTML = SVG(W, Y(I.H) + 16, s, "Ligne de poussée dans le mur") + `<div class="legende">${leg(`border:0;border-top:3px solid ${ROUGE};height:0`, v("ligne"))}<span>${v("pire", { t: fr(r.M.t), v: pct(r.M.tm) })}</span></div>`; return;
    }
    const N = necessaires(r), cm = x => `${fr(x * 1e4)} cm²/m`, l = [["v", E.ov, E.sv], ["t", E.ot, E.st], ...(I.lp > 0 ? [["p", E.op, E.sp]] : [])];
    $("dedans").innerHTML = `<table class="grandeurs"><tr>${["piece", "moment", "faut", "place"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l.map(([k, o, e]) => `<tr><td>${v("p_" + k)}<div class="num">${v("o_" + k)}</div></td><td>${fr(r[k].MEd, 1)} kN·m/m</td><td>${N[k] === null ? v("mince") : cm(N[k])}${N[k] === r[k].min ? `<div class="num">${v("mini")}</div>` : ""}</td><td class="${N[k] !== null && I.As[k] >= N[k] * .9999 ? "ok" : "nok"}">Ø ${fr(o, 0)}, ${fr(e, 0)} cm : ${cm(I.As[k])}</td></tr>`).join("")}</table>`;
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), { S } = r, F = S.F, dg = x => x * 180 / Math.PI;
    h3(c("t1")); li("ka", "K<sub>a</sub> = cos β (cos β − √(cos² β − cos² φ)) / (cos β + √(cos² β − cos² φ))", `φ = ${f1(E.phi)}° ; β = ${f1(E.beta)}°`, f3(r.ka)); li("hauteur", c("hauteur_methode"), "", `h = ${f2(S.h)} m`);
    li("poussee_terres", S.w > 0 ? c("poussee_nappe") : "K<sub>a</sub> γ h² / 2", S.w > 0 ? "" : `${f3(r.ka)} × ${f1(I.gt)} × ${f2(S.h)}² / 2`, `${f1(F.G)} kN/m`); if (I.q > 0) li("poussee_charge", "K<sub>a</sub> q h", `${f3(r.ka)} × ${f1(I.q)} × ${f2(S.h)}`, `${f1(F.Q * I.q)} kN/m`); if (S.w > 0) li("poussee_eau", "9,81 h<sub>w</sub>² / 2", `${f2(EAU)} × ${f2(S.w)}² / 2`, `${f1(F.U)} kN/m`); li("poids_mur", c("poids_methode"), "", `${f1(S.P.reduce((a, [p]) => a + p, 0))} kN/m`);
    h3(c("t2")); const G = r.G; li("combinaison", c("pire"), quel(G), ""); li("effort_h", c("h_methode"), "", `H<sub>d</sub> = ${f1(G.H)} kN/m`); li("effort_v", c("v_methode"), "", `V<sub>d</sub> = ${f1(G.N)} kN/m`); li("glissement", "H<sub>d</sub> ≤ V<sub>d</sub> tan δ / (1,1 × 0,9)", `${f1(G.H)} / (${f1(G.N)} × ${f3(r.tan)} / 0,99)`, tx("G"));
    h3(c("t3")); for (const [id, x, k, lim] of [["RQ", r.RQ, "ecart_qp", "B / 4"], ["RC", r.RC, "ecart_car", "B / 4"], ["RU", r.RU, "ecart_elu", "7 B / 15"]]) li(k, `|e| = |B / 2 − (M<sub>stab</sub> − M<sub>renv</sub>) / V| ≤ ${lim}`, `|${f3(I.B / 2)} − (${f1(x.stab)} − ${f1(x.renv)}) / ${f1(x.N)}| = ${f3(Math.abs(x.e))} m`, tx(id));
    h3(c("t4")); for (const [q, k, id, R] of [[r.Sels, "ELS", "S", "rELS"], [r.Selu, "ELU", "U", "rELU"]]) if (q) { li("pression", "p = V / B", `${quel(q.c)} : ${f1(q.c.N)} / ${f2(I.B)}`, `${f1(q.p)} kPa`); li("reduction", "i = (1 − 2 e / B) × i<sub>δ</sub>", `δ = ${f1(dg(Math.atan(q.c.H / q.c.N)))}° ; ${f2(q.ie)} × ${f2(q.id)}`, f2(q.ie * q.id)); if (q.P.kp) { if (k === "ELS") { li("portance.facteur", "k<sub>p</sub>", `D<sub>e</sub> / B = ${f2(q.P.DB)}`, f2(q.P.kp)); li("portance.resistance", "q<sub>net</sub> = k<sub>p</sub> p<sub>l</sub>*", `${f2(q.P.kp)} × ${fr(q.P.pl * 1000, 0)}`, `${fr(q.P.qnet, 0)} kPa`); } li(k === "ELS" ? "portance.taux_els" : "portance.taux_elu", `(p − q<sub>0</sub>) / (i q<sub>net</sub> / (1,2 × ${k === "ELS" ? "2,3" : "1,4"}))`, `(${f1(q.p)} − ${f1(q.P.q0)}) / (${f2(q.ie * q.id)} × ${f1(q.P[R])})`, tx(id)); } else li("portance.taux_els", "p / (i × pression admissible)", `${f1(q.p)} / (${f2(q.ie * q.id)} × ${f1(q.P.adm)})`, tx(id)); }
    if (poids()) {
      const { R, M, J } = r; h3(c("t5")); if (I.matiere === "connue") li("fk_connue", "f<sub>k</sub>, saisie", "", `${f2(R.fk)} MPa`); else li("fk", "f<sub>k</sub> = K f<sub>b</sub><sup>0,7</sup> f<sub>m</sub><sup>0,3</sup>", `${f2(R.k)} × ${f1(R.fb)}<sup>0,7</sup> × ${f1(R.fm)}<sup>0,3</sup>`, `${f2(R.fk)} MPa`); li("fd", "f<sub>d</sub> = f<sub>k</sub> / γ<sub>M</sub>", `${f2(R.fk)} / ${f1(I.gM)}`, `${f3(R.fd)} MPa`);
      li("joint", "|e| + N / (2 f<sub>d</sub>) ≤ l / 2", `${c("a_profondeur")} ${f2(M.t)} m : ${f3(Math.abs(M.e))} + ${f3(M.n)} ≤ ${f3(M.l / 2)}`, tx("M")); li("cisaillement", "H ≤ (f<sub>v0</sub> l<sub>c</sub> + 0,4 N) / γ<sub>M</sub>", `${c("a_profondeur")} ${f2(J.t)} m : ${f1(J.H)} / ${f1(J.VR)}`, tx("J"));
    } else {
      h3(c("t6")); for (const k of ["v", "t", ...(I.lp > 0 ? ["p"] : [])]) { const x = r[k]; li("moment_" + k, c("moment_" + k + "_methode"), "", `${f1(x.MEd)} kN·m/m`); li(["resistant", { s: t("vues.dedans.p_" + k).toLowerCase() }], "M<sub>Rd</sub> = A<sub>s</sub> f<sub>yd</sub> z", `${f2(x.As * 1e4)} cm² × ${fr(x.F.sig, 0)} MPa × ${f3(x.F.z)} m`, `${f1(x.MRd)} kN·m/m ; ${tx(k + "M")}`); li(["tranchant", { s: t("vues.dedans.p_" + k).toLowerCase() }], "V<sub>Ed</sub> / V<sub>Rd,c</sub>", `${f1(x.VEd)} / ${f1(x.T.VRd)}`, tx(k + "V")); }
    }
    $("calcul").innerHTML = html();
  }
  const evalue = I => verifier(I).V;
  return {
    champs, modes: ["poids", "console"], choix: { ...CHOIX, barre: BARRE, ...choixSol }, communs: { fck: "fck", fyk: "fyk", barre: "barre", ...Object.fromEntries(Object.entries(communsSol).filter(([k]) => k !== "EM" && k !== "al")) }, anciens: anciennes,
    caches: (E, m, C) => [...(m === "poids" ? [...BA, ...(C.matiere === "connue" ? ["fb", "fm"] : ["fk"])] : MP), ...(E.hw > 0 ? [] : ["gsat"]), ...cachesSol(C)],
    aides: { mur: liste(t, "fruit", CHOIX.fruit) + liste(t, "sain", CHOIX.sain), maconnerie: liste(t, "matiere", CHOIX.matiere), beton: liste(t, "barre", BARRE), sol: aideSol(t) }, genres: { q: "charge", phi: "terres", phf: "terres", gt: "terres", B: "fouille", hs: "fouille_cm", lp: "fouille", lt: "fouille", fb: "bloc", fm: "mortier", fk: "maconnerie", fck: "beton", fyk: "acier", ...Object.fromEntries(Object.entries(genresSol).filter(([k]) => k !== "EM")) },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const V = erreurs().length ? null : evalue(donnees()); [E, mode] = g; return V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const l = erreurs(), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const I = donnees(), r = verifier(I), large = largeur(I); si(I.hw === 0, "drain"); si(true, "ensemble"); si(I.D > 0 && C.encastre === "1" && C.methode !== "etude", "devant"); si(Math.abs(r.RU.e) > I.B / 3, "tolerance"); si(poids() && I.matiere === "connue", "moellons"); si(!poids(), "attentes"); if (C.methode === "penetro") avis.push(t("portance.al_calage")); if (C.methode === "etude") avis.push(t("alertes.etude"));
      coupe(I, r); base(I, r); $("sol").innerHTML = dessinSol(t, { G: r.Sels.P, p: r.Sels.p }); dedans(I, r); deroule(I, r);
      const H = r.els.reduce((a, c) => Math.max(a, c.H), 0), resume = [["poussee", `${fr(H, 1)} kN/m`], ["pression", `${fr(r.Sels.p, 0)} / ${fr(r.Sels.P.adm * (r.Sels.P.qnet ? 1 : r.Sels.ie * r.Sels.id), 0)} kPa`, r.Sels.v.taux > 1 ? "non" : ""], ["largeur", `${fr(I.B)} m`], ["utile", large === null ? "—" : `${fr(large)} m`, large === null || large > I.B + 1e-9 ? "non" : ""]];
      const c = r.Sels.c, R = reaction(c.N, c.xR, I.B), n = 4000, som = c.xR > 0 && c.xR < I.B ? Array.from({ length: n }, (_, i) => R.p((i + .5) * I.B / n)).reduce((a, b) => a + b, 0) * I.B / n : c.N;
      return { V: r.V, interne: [["sol", som, c.N, "kN"]], resume, avis, adm: admissible(I), unite: t("unites.q"), decimales: 1 };
    },
  };
};
