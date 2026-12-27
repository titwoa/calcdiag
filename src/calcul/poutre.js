// poutre.js — onglet « Poutre ». Les textes sont dans textes/5-poutre.md.
import { diagV, reste } from "./moteur.js";
import { verifier, admissible, armatures } from "./moteur-poutre.js";
import { fr, pct, aire, T, LG, RC, SVG, RG, AC, fleche, nappe, chaine, coteH, coteV, trace, lire, tableau, borne, pas5, liste, avisEtat, brisee, regles, BARRE, anciennes, derouleUsage } from "./commun.js";
import { chariotDe, cachesUsage, CHARIOT, PNEUS } from "./moteur-usage.js";

export const champs = {
  geometrie: [["L", "m", 7.2, 1, 20], ["b", "cm", 25, 8, 100], ["h", "cm", 55, 12, 200], ["beff", "cm", 224, 0, 600], ["hf", "cm", 16, 0, 60]],
  aciers: [["n", "nb", 4, 1, 20], ["o", "mm", 20, 6, 40], ["d", "cm", 50.2, 8, 195], ["oc", "mm", 8, 4, 16], ["ec", "cm", 20, 5, 60], ["br", "nb", 2, 1, 8]],
  materiaux: [["fck", "MPa", 25, 10, 50], ["fyk", "MPa", 500, 200, 500]],
  appuis: [["na", "nb", 4, 1, 20], ["la", "cm", 27, 5, 150], ["nh", "nb", 0, 0, 20], ["oh", "mm", 16, 6, 40], ["dh", "cm", 51, 8, 195]],
  etat: [["r", "mm", 0, 0, 40], ["rc", "mm", 0, 0, 16], ["wf", "mm", 0, 0, 20], ["fm", "mm", 0, 0, 200]],
  renfort: [["nr", "nb", 0, 0, 20], ["or", "mm", 16, 6, 40], ["dr", "cm", 58, 8, 220]],
  charge: [["g", "kN/m", 12, 0, 300, 1], ["q", "kN/m", 7.5, 0, 300], ["Q", "kN", 40, 0, 2000], ["x", "m", 3.6, 0, 20], ["psi2", "", .8, 0, 1]],
  usage: [["Qk", "kN", 0, 0, 50], ["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
export default ({ $, t, C }) => {
  let E, mode, ech = 1;
  const donnees = () => ({ chariot: chariotDe(E, C), Qk: E.Qk, mode, n: E.n, o: reste(E.o, E.r), oc: E.oc, br: E.br, L: E.L, b: E.b / 100, h: E.h / 100, beff: C.forme === "te" ? E.beff / 100 : 0, hf: C.forme === "te" ? E.hf / 100 : 0, As: E.n * aire(reste(E.o, E.r)), d: E.d / 100, cg: +(C.cont !== "0"), cd: +(C.cont === "2"), Ash: E.nh * aire(E.oh), dh: E.dh / 100, na: E.na, phi: reste(E.o, E.r) / 1000, la: E.la / 100, crosse: +C.bout, Asp: E.nr * aire(E.or), dp: E.dr / 100, Asw: E.br * aire(reste(E.oc, E.rc)), s: E.ec / 100, fck: E.fck, fyk: E.fyk, barre: C.barre, g: E.g, q: E.q, Q: E.Q, x: E.x, psi2: E.psi2 });

  const erreurs = I => [...(I.d >= I.h || (I.cg && I.dh >= I.h) ? ["d"] : []), ...(I.hf >= I.h ? ["hf"] : [])].map(k => t("alertes." + k));
  function elevation(I, r) {
    const W = 776, x0 = 96, k = 580 / I.L, kv = Math.min(k, 110 / I.h), y0 = 78, X = x => x0 + x * k, Y = z => y0 + z * kv, b = .1, H = Y(I.h) + (mode === "repartie" ? 74 : 94); ech = k;
    let s = RC(X(-b), Y(0), (I.L + 2 * b) * k, I.h * kv, 'fill="#e9ecea" stroke="#1d2521" stroke-width="1.5"') + (r.te ? LG(X(-b), Y(I.hf), X(I.L + b), Y(I.hf), 'stroke-width=".8" stroke-dasharray="6 3"') : "");
    for (let x = I.s / 2; x < I.L; x += I.s) s += LG(X(x), Y(.03), X(x), Y(I.h - .025), AC + ' stroke-width="1"');
    s += LG(X(-b + .03), Y(I.d), X(I.L + b - .03), Y(I.d), AC + ' stroke-width="3"');
    if (r.H) for (const [oui, x1, x2] of [[I.cg, -b, .25 * I.L], [I.cd, .75 * I.L, I.L + b]]) if (oui) s += LG(X(x1), Y(I.h - I.dh > 0 ? I.h - I.dh : .04), X(x2), Y(I.h - I.dh > 0 ? I.h - I.dh : .04), AC + ' stroke-width="3"');
    if (I.Asp) s += LG(X(.1), Y(I.dp), X(I.L - .1), Y(I.dp), 'style="stroke:var(--accent)" stroke-width="3"');
    for (const x of [0, I.L]) s += `<path d="M${X(x)} ${Y(I.h)}l-8 14h16z" fill="#fff" stroke="#1d2521"/>`;
    if (mode === "repartie") s += nappe(X(0), X(I.L), y0, 30, `${fr(I.q, 1)} kN/m`);
    else {
      if (I.q) s += nappe(X(0), X(I.L), y0, 16) + T(X(I.L) + 10, y0 - 6, `${fr(I.q, 1)} kN/m`, RG);
      s += `<g data-charge>` + RC(X(I.x) - 26, y0 - 64, 52, 64 + I.h * kv, 'fill="#fff" fill-opacity="0"') + fleche(X(I.x), y0, 42) + T(X(I.x), y0 - 49, `${fr(I.Q, 0)} kN`, `text-anchor="middle" ${RG}`) + "</g>";
      s += chaine(X, [0, I.x, I.L], Y(I.h) + 36, Y(I.h) + 18);
    }
    s += coteV(Y(0), Y(I.h), X(-b) - 24, `${fr(E.h, 0)} cm`, X(-b) - 4) + coteH(X(0), X(I.L), Y(I.h) + (mode === "repartie" ? 58 : 78), `L = ${fr(I.L)} m`, Y(I.h) + 18);
    $("elev").innerHTML = SVG(W, H, s, "Élévation de la poutre et de ses charges");
    return { z: $("elev"), X, y2: Y(I.h), W };
  }
  // La poutre remplit le dessin ; la dalle, s'il y en a une, est coupée par une ligne brisée de chaque côté
  function coupe(I, r) {
    const W = 400, k = Math.min(150 / I.b, 330 / I.h), m = I.b / 2, reel = r.beff / 2, M = r.te ? Math.min(reel, m + 44 / k) : m, coupee = M < reel - 1e-6, x0 = 196, y0 = 34, X = x => x0 + x * k, Y = z => y0 + z * k, H = Y(I.h) + 44, bas = Math.min(.8 * r.R.x, I.h), noir = 'stroke="#1d2521" stroke-width="1.6"';
    let s = r.te ? `<path d="M${X(-M)} ${Y(0)}H${X(M)}V${Y(I.hf)}H${X(m)}V${Y(I.h)}H${X(-m)}V${Y(I.hf)}H${X(-M)}Z" fill="#e9ecea"/>` : RC(X(-m), Y(0), I.b * k, I.h * k, 'fill="#e9ecea"');
    s += RC(X(-M), Y(0), 2 * M * k, Math.min(bas, r.te ? I.hf : bas) * k, 'fill="#2e7d5b" fill-opacity=".32"') + (r.te && bas > I.hf ? RC(X(-m), Y(I.hf), I.b * k, (bas - I.hf) * k, 'fill="#2e7d5b" fill-opacity=".32"') : "");
    s += r.te ? `<path d="M${X(-M)} ${Y(0)}H${X(M)}M${X(M)} ${Y(I.hf)}H${X(m)}V${Y(I.h)}H${X(-m)}V${Y(I.hf)}H${X(-M)}" fill="none" ${noir}/>` + [-M, M].map(x => coupee ? brisee(X(x), Y(0) - 8, Y(I.hf) + 8) : LG(X(x), Y(0), X(x), Y(I.hf), 'stroke-width="1.6"')).join("") : RC(X(-m), Y(0), I.b * k, I.h * k, `fill="none" ${noir}`);
    // Cadre, avec son crochet ; barres
    const oc = E.oc / 1000, enr = borne(I.h - I.d - E.o / 2000 - oc, .015, .06), e = Math.min(enr + oc / 2, I.b / 4), ec = Math.max(2, oc * k), cr = Math.min(18, I.b * k / 5);
    s += RC(X(-m + e), Y(e), (I.b - 2 * e) * k, (I.h - 2 * e) * k, `fill="none" ${AC} stroke-width="${ec}" rx="${2 * ec}"`) + `<path d="M${X(-m + e) + 1} ${Y(e) + 2 * ec}l${cr} ${cr}M${X(-m + e) + 2 * ec} ${Y(e) + 1}l${cr} ${cr}" fill="none" ${AC} stroke-width="${ec}" stroke-linecap="round"/>`;
    const ry = o => Math.max(3, o / 2000 * k), rang = (n, z, o, f) => { n = Math.min(n, 10); const l = m - e - oc / 2 - o / 2000; for (let i = 0; i < n; i++) s += `<circle cx="${X(n < 2 ? 0 : -l + 2 * l * i / (n - 1))}" cy="${Y(z)}" r="${ry(o)}" ${f}/>`; };
    rang(E.n, I.d, E.o, 'style="fill:var(--acier)"'); if (I.Asp) rang(E.nr, I.dp, E.or, 'style="fill:var(--accent)"'); if (r.H) rang(E.nh, I.h - I.dh, E.oh, 'fill="#fff" style="stroke:var(--acier)" stroke-width="2"');
    // Axe neutre, puis cotes : h et x à gauche, d et z à droite
    s += LG(X(-M) - 8, Y(r.R.x), X(M) + 8, Y(r.R.x), `${AC} stroke-width="1.6" stroke-dasharray="7 4"`);
    const g = X(-M), d = X(M), f1 = v => fr(v * 100, 1);
    s += coteV(Y(0), Y(r.R.x), g - 24, `x = ${f1(r.R.x)}`, g - 4) + coteV(Y(0), Y(I.h), g - 56, `h = ${fr(E.h, 0)}`, g - 28) + coteV(Y(0), Y(r.dm), d + 30, `d = ${f1(r.dm)}`, d + 4) + coteV(Y(r.dm - r.R.z), Y(r.dm), d + 60, `z = ${f1(r.R.z)}`, d + 34) + coteH(X(-m), X(m), Y(I.h) + 26, `b = ${fr(E.b, 0)}`, Y(I.h) + 5);
    const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, v = (k, o) => t("vues.coupe." + k, o);
    $("coupe").innerHTML = SVG(W, Math.max(H, Y(r.dm) + 20), s, "Coupe de la poutre : aciers, béton comprimé, axe neutre et bras de levier") + `<div class="legende">${leg("border:0;border-top:3px solid var(--acier);height:0", v("barres", { n: fr(E.n, 0), o: fr(E.o, 0), a: fr(I.As * 1e4), oc: fr(E.oc, 0), s: fr(E.ec, 0) }))}${leg("background:#b1cdc0", v("comprime", { x: f1(.8 * r.R.x) }))}${leg("border:0;border-top:2px dashed var(--acier);height:0", v("neutre", { x: f1(r.R.x) }))}${r.te ? leg("border:0;border-left:1px solid #1d2521;width:1px", v(coupee ? "dalle_coupee" : "dalle", { b: fr(r.beff * 100, 0) })) : ""}<span>${v("enrobage", { c: fr(enr * 1000, 0) })}</span></div>`;
  }
  function grandeurs(I, r) {
    const v = k => t("vues.grandeurs." + k), n = (k, f, x) => `<tr><td>${v(k)}<div class="num">${f}</div></td><td>${x}</td></tr>`, cm = x => `${fr(x * 100, 1)} cm`, kN = x => `${fr(x, 1)} kN`, m = x => `${fr(x, 1)} kN·m`;
    $("grandeurs").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("efforts")}</th><th></th></tr>` + n("g", "g<sub>tot</sub>", `${fr(r.g, 1)} kN/m`) + n("MEd", "M<sub>Ed</sub>", m(r.MEd)) + n("VEd", "V<sub>Ed</sub>", kN(r.VEd)) + n("d", "d", cm(r.dm)) + n("x", "x", cm(r.R.x)) + n("z", "z", cm(r.R.z)) + `</table></div><div><table class="grandeurs"><tr><th>${v("resistances")}</th><th></th></tr>` + n("MRd", "M<sub>Rd</sub> = A<sub>s</sub> f<sub>yd</sub> z", m(r.R.MRd)) + n("Mcr", "M<sub>cr</sub>", m(r.Mcr)) + n("VRdc", "V<sub>Rd,c</sub>", kN(r.VRc)) + n("VRds", "V<sub>Rd,s</sub>", kN(r.T.VRds)) + n("VRdmax", "V<sub>Rd,max</sub>", kN(r.T.VRdmax)) + `</table></div></div>`;
  }
  const entreBarres = I => { const oc = E.oc / 1000, enr = borne(I.h - I.d - E.o / 2000 - oc, .015, .06); return E.n < 2 ? null : ((I.b - 2 * (enr + oc) - E.o / 1000) / (E.n - 1)) * 1000 - E.o; };
  function pratique(I, r, m) {
    const libre = entreBarres(I), cm = x => `${fr(x * 1e4)} cm²`, p = x => `${fr(x * 100)} %`, sup = Math.max(E.o, 25);
    $("pratique").innerHTML = regles(t, [["mini", cm(r.As), `≥ ${cm(m.asMin)}`, r.As >= m.asMin], ["maxi", cm(r.As), `≤ ${cm(.04 * I.b * I.h)}`, r.As <= .04 * I.b * I.h], ...(libre === null ? [] : [["libre", libre > 0 ? `${fr(libre, 0)} mm` : t("vues.pratique.lits"), `≥ ${fr(sup, 0)} mm`, libre >= sup - 1e-6]]), ["cadres", p(m.rw), `≥ ${p(m.rwMin)}`, m.rw >= m.rwMin], ["pas", `${fr(E.ec, 0)} cm`, `≤ ${fr(Math.floor(75 * I.d + 1e-9), 0)} cm`, I.s <= .75 * I.d], ["elancement", fr(I.L / I.h, 1), "8 à 25", I.L / I.h >= 8 && I.L / I.h <= 25]]);
  }
  // Ce qu'il faudrait pour la charge étudiée, à côté de ce qui est relevé
  function armer(I, r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), cm = (x, u = "cm²") => `${fr(x * 1e4)} ${u}`, rel = r.As, relw = I.Asw / I.s, ecart = (a, b) => (a >= b ? "+" : "−") + fr(Math.abs(a / b - 1) * 100, 0) + " %", ligne = (n, f, x, c = "") => `<tr><td>${n}${f ? `<div class="num">${f}</div>` : ""}</td><td class="${c}">${x}</td></tr>`;
    const barres = `<table class="grandeurs"><tr><th>${v("barres")}</th><th>${v("section")}</th></tr>${ligne(v("flexion"), "M<sub>Rd</sub> = M<sub>Ed</sub>", Z.possible ? cm(Z.As) : "—")}${ligne(v("minimum"), "9.2.1.1", cm(Z.min))}${ligne(`<b>${v("releve")}</b>`, `${fr(E.n, 0)} Ø ${fr(E.o, 0)}${I.Asp ? ` + ${fr(E.nr, 0)} Ø ${fr(E.or, 0)}` : ""}`, `<b>${cm(rel)}</b>`, r.R.MRd >= r.MEd && rel >= Z.min ? "ok" : "nok")}</table>`;
    const choix = Z.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>A<sub>s</sub></th><th>${v("ecart")}</th></tr>${Z.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${c.n} HA ${c.o}${i ? "" : "</b>"}${c.lits > 1 ? ` <span class="num">${v("lits")}</span>` : ""}${i ? "" : ` <span class="num">${v("proche")}</span>`}</td><td>${cm(c.A)}</td><td>${ecart(c.A, Z.requis)}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`;
    const cad = `<table class="grandeurs"><tr><th>${v("cadres")}</th><th>A<sub>sw</sub> / s</th></tr>${ligne(v("necessaire"), Z.calcul > Z.wmin ? "V<sub>Rd,s</sub> = V<sub>Ed</sub>" : `${v("mini")} (9.2.2)`, Z.bielles ? cm(Z.aw, "cm²/m") : "—")}${ligne(`<b>${v("releve")}</b>`, `Ø ${fr(E.oc, 0)}, ${fr(E.ec, 0)} cm`, `<b>${cm(relw, "cm²/m")}</b>`, Z.bielles && relw >= Z.aw && I.s <= Z.smax + 1e-9 ? "ok" : "nok")}</table>`;
    const pas = Z.cadres.length ? `<table class="grandeurs"><tr><th>${v("choix_cadres", { n: fr(E.br, 0) })}</th><th>A<sub>sw</sub> / s</th></tr>${Z.cadres.map(c => `<tr><td>${v("pas", { o: c.o, s: fr(c.s * 100, 0) })}</td><td>${cm(c.a, "cm²/m")}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible_v")}</p>`;
    $("armatures").innerHTML = `<div class="deux"><div>${barres}</div><div>${choix}</div><div>${cad}</div><div>${pas}</div></div><p class="aide">${v("hypotheses")}</p>`;
  }
  function deroule(I, r, Z) {
    const { h3, li, html } = tableau(), f1 = v => fr(v, 1), f2 = v => fr(v, 2), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), P = mode === "ponctuelle";
    h3(c("t1"));
    li(c("poids"), r.te ? "25 b (h − h<sub>f</sub>)" : "25 b h", `25 × ${f2(I.b)} × ${f2(I.h - r.hf)}`, `${f2(r.pp)} kN/m`);
    li(c("permanent"), "g<sub>tot</sub>", `${f2(r.pp)} + ${f2(I.g)}`, `${f2(r.g)} kN/m`);
    li(c("moment"), P ? "M<sub>Ed</sub>, avec 1,35 g<sub>tot</sub> + 1,5 q et 1,5 Q" : "M<sub>Ed</sub> = (1,35 g<sub>tot</sub> + 1,5 q) L² / 8", P ? `${f1(r.elu.u)} kN/m sur ${f2(I.L)} m, et ${f1(1.5 * r.Q)} kN à ${f2(I.x)} m` : `${f1(r.elu.u)} × ${f2(I.L)}² / 8`, `${f1(r.MEd)} kN·m`);
    li(c("tranchant"), "V<sub>Ed</sub>, à l'appui le plus chargé", "", `${f1(r.VEd)} kN`);
    h3(c("t2"));
    li(c("resistances"), "f<sub>cd</sub> = f<sub>ck</sub> / 1,5 ; f<sub>yd</sub> = f<sub>yk</sub> / 1,15", "", `${f1(r.fcd)} et ${fr(r.fyd, 0)} MPa`);
    li(c("section"), "A<sub>s</sub> = n π Ø² / 4", `${fr(E.n, 0)} Ø ${fr(I.phi * 1000, 1)}${I.Asp ? ` + ${fr(E.nr, 0)} Ø ${fr(E.or, 0)} ajoutés, d moyen ${fr(r.dm * 100, 1)} cm` : ""}`, `${f2(r.As * 1e4)} cm²`);
    li(c("axe"), "x, puis z", `x = ${fr(r.R.x * 100, 1)} cm ; x / d = ${f2(r.R.xd)}`, `z = ${fr(r.R.z, 3)} m`);
    li(c("sigma"), "σ<sub>s</sub> = min(f<sub>yd</sub> ; 0,0035 E<sub>s</sub> (d − x) / x)", r.R.plast ? "" : `x / d = ${fr(r.R.xd, 2)}`, `${fr(r.R.sig, 0)} MPa`);
    li(c("mrd"), "M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z", `${f1(r.R.F)} kN × ${fr(r.R.z, 3)} m`, `${f1(r.R.MRd)} kN·m`);
    if (r.Ma > 0) li(c("chapeaux"), "M<sub>a</sub> = min(M<sub>Rd</sub> des chapeaux ; la moitié du moment sans continuité)", `min(${f1(r.H.MRd)} ; …) ; x / d = ${f2(r.H.xd)}`, `${f1(r.Ma)} kN·m`);
    li(c("flexion"), "M<sub>Ed</sub> / M<sub>Rd</sub>", `${f1(r.MEd)} / ${f1(r.R.MRd)}`, tx("M"));
    h3(c("t3"));
    li(c("cadres"), "V<sub>Rd,s</sub> = (A<sub>sw</sub> / s) 0,9 d f<sub>yd</sub> × 2,5", `${f2(I.Asw * 1e4)} cm² tous les ${fr(E.ec, 0)} cm ; à 45° : ${f1(r.T.VRds / r.T.cot)} kN`, `${f1(r.T.VRds)} kN`);
    li(c("bielles"), "V<sub>Rd,max</sub> = b 0,9 d ν<sub>1</sub> f<sub>cd</sub> / (2,5 + 0,4)", "", `${f1(r.T.VRdmax)} kN`);
    li(c("effort_tranchant"), "V<sub>Ed</sub> / min(V<sub>Rd,s</sub> ; V<sub>Rd,max</sub>)", `${f1(r.VEd)} / ${f1(r.T.VRd)}`, tx("V"));
    if (r.K) { li(c("ancrer"), "F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2 (9.2.1.4)", `cot θ = ${f2(r.K.cot)}`, `${f1(r.K.F)} kN`); li(c("longueur"), "l<sub>bd</sub> = Ø σ<sub>sd</sub> / (4 f<sub>bd</sub>), au moins l<sub>b,min</sub> (8.4.4)", `σ<sub>sd</sub> = ${fr(r.K.sig, 0)} MPa ; f<sub>bd</sub> = ${f2(r.K.fbd)} MPa ; ${fr(r.K.lbd * 100, 0)} cm pour ${fr(E.la, 0)}`, tx("K")); }
    h3(c("t4"));
    li(c("module"), "E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)", `${fr(r.Ecm, 0)} / (1 + ${f2(r.phi)})`, `${fr(r.E / 1000, 1)} GPa`);
    li(c("fissuration"), "M<sub>cr</sub> = f<sub>ctm</sub> I<sub>1</sub> / (h − x<sub>1</sub>)", "", `${f1(r.Mcr)} kN·m`);
    li(c("totale"), "L / 250", `${f1(r.f.max)} / ${f1(r.f.l250)} mm`, tx("F"));
    li(c("ajoutee"), "L / 500", `${f1(r.f.ajout)} / ${f1(r.f.l500)} mm`, tx("A"));
    h3(c("t5"));
    li(c("requise"), "M<sub>Rd</sub>(A<sub>s</sub>) = M<sub>Ed</sub>", Z.possible ? `d = ${fr(E.d, 1)} cm` : c("impossible"), Z.possible ? `${f2(Z.As * 1e4)} cm²` : "—");
    li(c("minimum"), "max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) b d (9.2.1.1)", "", `${f2(Z.min * 1e4)} cm²`);
    if (Z.choix[0]) li(c("commerce"), `${Z.choix[0].n} HA ${Z.choix[0].o}${Z.choix[0].lits > 1 ? `, ${t("vues.armatures.lits")}` : ""}`, `M<sub>Rd</sub> = ${f1(Z.choix[0].MRd)} kN·m, d = ${f1(Z.choix[0].d * 100)} cm`, `${f2(Z.choix[0].A * 1e4)} cm²`);
    li(c("cadres_requis"), "A<sub>sw</sub> / s = V<sub>Ed</sub> / (0,9 d f<sub>yd</sub> × 2,5), au moins 0,08 √f<sub>ck</sub> b / f<sub>yk</sub> (9.2.2)", Z.bielles ? `${f2(Z.calcul * 1e4)} ; ${f2(Z.wmin * 1e4)} cm²/m` : c("impossible_v"), Z.bielles ? `${f2(Z.aw * 1e4)} cm²/m` : "—");
    derouleUsage(t, { h3, li }, r.V, I.chariot, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    choix: { chariot: CHARIOT, pneus: PNEUS, barre: BARRE, forme: ["rect", "te"], cont: ["0", "1", "2"], bout: ["0", "1"] }, plies: ["appuis", "etat", "renfort", "usage"], caches: (E, m, C) => [...cachesUsage(C, m, ["repartie"]), ...(C.forme === "te" ? [] : ["beff", "hf"]), ...(C.cont === "0" ? ["nh", "oh", "dh"] : []), ...(C.cont === "2" ? ["na", "la", "bout"] : []), ...(E.nr ? [] : ["or", "dr"])],
    communs: { Qk: "Qk", fck: "fck", fyk: "fyk", barre: "barre", Q: "Q", psi2: "psi2" }, genres: { essieu: "charge", Qk: "charge", L: "portee", h: "epaisseur", d: "d", dh: "d", fck: "beton", fyk: "acier", g: "charge", q: "charge", Q: "charge" }, anciens: (s, choix) => { if (!s.choix?.forme && s.E?.beff > s.E?.b && s.E?.hf > 0) choix.forme = "te"; anciennes(s, choix); },      // relevés d'avant ce choix : la dalle comptait
    aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "pneus", PNEUS)}`, materiaux: liste(t, "barre", BARRE), geometrie: liste(t, "forme", ["rect", "te"]), appuis: liste(t, "cont", ["0", "1", "2"]) + liste(t, "bout", ["0", "1"]) },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; I.x = Math.min(I.x, I.L); [E, mode] = g; return non ? null : verifier(I, 1, { n: 360 }).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q", "psi2"], ponctuelle: ["g", "q", "Q", "x", "psi2"] },
    calculer(E_, mode_) {
      E = E_; mode = mode_;
      const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v));
      if (l.length) return { bloque: l };
      if (mode === "ponctuelle" && I.x > I.L) { I.x = I.L; avis.push(t("alertes.ramenee")); }
      const r = verifier(I), asMin = Math.max(0.26 * r.fctm / I.fyk, 0.0013) * I.b * I.d, rw = I.Asw / (I.s * I.b), rwMin = 0.08 * Math.sqrt(I.fck) / I.fyk;
      si(!r.R.plast, "trop_acier", { s: fr(r.R.sig, 0) }); si(I.As < asMin, "peu_armee", { a: fr(I.As * 1e4), m: fr(asMin * 1e4) });
      si(rw < rwMin, "peu_cadres", { a: fr(rw * 100), m: fr(rwMin * 100) }); si(I.s > 0.75 * I.d, "cadres_espaces", { a: fr(E.ec, 0), m: fr(75 * I.d, 0) });
      si(r.VEd <= r.T.VRd && r.VEd > r.T.VRds / r.T.cot && !r.K, "ancrage"); si(C.barre === "relief" && I.fyk < 300, "barre_douteuse"); si(r.H && !r.souple, "chapeaux_trop"); si(r.Ma > 0, "chapeaux"); si(r.K && E.na < E.n / 4, "quart"); si(I.Asp > 0, "renfort"); avis.push(...avisEtat(t, E, [["o", "r"], ["oc", "rc"]], r.f.max));
      const regle = elevation(I, r); const Z = armatures(I, r); coupe(I, r); grandeurs(I, r); armer(I, r, Z); pratique(I, r, { asMin, rw, rwMin }); deroule(I, r, Z);
      const V = diagV(I.L, r.elu); $("tgP").textContent = t("vues.efforts.poutre", { L: fr(I.L) });
      $("gP").innerHTML = trace(I.L, r.M, V, r.f.w, r.R.MRd, r.T.VRd, r.f.l250, "kN·m", "kN", r.VRc); lire($("gP"), I.L, r.M, V, r.f.w, "kN·m", "kN", regle);
      const resume = [["requis", Z.possible ? `${fr(Z.requis * 1e4)} cm²` : "—"], ["releve", `${fr(E.n, 0)} Ø ${fr(E.o, 0)}, ${fr(I.As * 1e4)} cm²`], ["cadres", `Ø ${fr(E.oc, 0)}, ${fr(E.ec, 0)} cm`], ["moment", `${fr(r.MEd, 1)} / ${fr(r.R.MRd, 1)} kN·m`, r.MEd > r.R.MRd ? "non" : ""], ["tranchant", `${fr(r.VEd, 1)} / ${fr(r.T.VRd, 1)} kN`, r.VEd > r.T.VRd ? "non" : ""]];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: mode === "ponctuelle" ? 0 : 1, lieu: mode === "ponctuelle", depart: { x: I.x }, glisser: (E, d, dx) => { E.x = pas5(borne(d.x + dx / ech, 0, E.L)); } };
    },
  };
};
