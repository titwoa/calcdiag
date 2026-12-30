// assemblage.js — onglet « Assemblages » de la famille Acier : plats boulonnés tendus, plat d'about d'une poutre, cordons de soudure. Textes : textes/19-assemblage.md.
import { admissible, verifier } from "./moteur-assemblage.js";
import { fr, pct, T, LG, RC, SVG, coteH, coteV, tableau, liste } from "./commun.js";

export const champs = {
  charge: [["G", "kN", 30, 0, 2000], ["Q", "kN", 40, 0, 2000]],
  boulons: [["n1", "nb", 3, 1, 12], ["n2", "nb", 1, 1, 2], ["e1", "mm", 45, 10, 200], ["p1", "mm", 70, 20, 300], ["e2", "mm", 40, 10, 200], ["p2", "mm", 60, 20, 300]],
  plats: [["bl", "mm", 100, 20, 600], ["t1", "mm", 10, 3, 60], ["t2", "mm", 10, 3, 60], ["hp", "mm", 230, 40, 1000], ["tp", "mm", 10, 4, 40], ["tw", "mm", 7.1, 3, 40], ["z", "mm", 60, 15, 300]],
  soudure: [["a", "mm", 5, 2, 20], ["l", "mm", 120, 20, 2000], ["nc", "nb", 2, 1, 8]],
};
const MODES = ["traction", "about", "soudure"], CHOIX = { vis: ["16", "14", "18", "20"], clb: ["c88", "c46", "c56", "c68", "c109"], nuance: ["S235", "S275", "S355"], plans: ["1", "2"] }, VIS = ["14", "16", "18", "20"], CL = ["c46", "c56", "c68", "c88", "c109"];
const PAR = { traction: ["n1", "n2", "e1", "p1", "e2", "p2", "bl", "t1", "t2", "vis", "clb", "plans"], about: ["n1", "n2", "e1", "p1", "e2", "p2", "hp", "tp", "tw", "z", "a", "vis", "clb"], soudure: ["a", "l", "nc"] };
export default ({ $, t, C }) => {
  let E, mode;
  const donnees = () => ({ genre: mode, G: E.G, Q: E.Q, nuance: C.nuance, d: +C.vis, cl: C.clb, plans: +C.plans, ...Object.fromEntries(["n1", "n2", "e1", "p1", "e2", "p2", "bl", "t1", "t2", "hp", "tp", "tw", "z", "a", "l", "nc"].map(k => [k, E[k]])) });
  const erreurs = I => [...(["n1", "n2", "nc"].some(k => PAR[mode].includes(k) && I[k] % 1) ? ["entier"] : []), ...(mode === "traction" && I.n2 > 1 && 2 * I.e2 + I.p2 > I.bl + 1 ? ["large"] : []), ...(mode === "traction" && I.n2 < 2 && 2 * I.e2 > I.bl + 1 ? ["large"] : []), ...(mode === "about" && 2 * I.e1 + (I.n1 - 1) * I.p1 > I.hp + 1 ? ["haut"] : []), ...(mode === "about" && I.n1 < 2 ? ["deux"] : []), ...(mode === "about" && I.z < (I.n2 - 1) * I.p2 / 2 + I.d ? ["bras"] : [])].map(k => t("alertes." + k));
  const PLAT = 'fill="#a9c3db" stroke="#16202a" stroke-width="1.4"', AUTRE = 'fill="#dfe6ec" stroke="#16202a" stroke-width="1.2"', SOUD = 'fill="#d9622b" stroke="#16202a" stroke-width=".6"';
  const force = (x, y, dx, dy, s, o = "") => `<path d="M${x} ${y}l${dx} ${dy}" stroke="#2b6cb0" stroke-width="3" fill="none"/><path transform="translate(${x + dx} ${y + dy}) rotate(${Math.atan2(dy, dx) * 180 / Math.PI})" d="M4 0l-11 -6v12z" fill="#2b6cb0"/>` + T(x + dx / 2, y + dy / 2 - 10, s, `style="fill:var(--charge)" font-weight="700" text-anchor="middle" ${o}`);
  function elevation(I, r) {
    const W = 760, N = `${fr(r.N, 0)} kN`; let s = "", H = 330, L = "";
    if (mode === "traction") {
      const Lj = (I.n1 - 1) * I.p1, L0 = Lj + 2 * I.e1, k = Math.min(300 / L0, 190 / I.bl), X = x => W / 2 + x * k, y0 = 70, Y = z => y0 + z * k, m = I.bl / 2; H = Y(I.bl) + 150;
      s += RC(X(-L0 / 2), Y(0), W - 70 - X(-L0 / 2), I.bl * k, AUTRE) + RC(70, Y(0), X(L0 / 2) - 70, I.bl * k, PLAT + ' fill-opacity=".8"'); for (let i = 0; i < I.n1; i++) for (let j = 0; j < I.n2; j++) s += `<circle cx="${X(-Lj / 2 + i * I.p1)}" cy="${Y(m + (j - (I.n2 - 1) / 2) * I.p2)}" r="${r.d0 / 2 * k}" fill="#fff" stroke="#16202a" stroke-width="1.6"/>`;
      s += coteH(X(Lj / 2), X(L0 / 2), Y(I.bl) + 26, `e1 = ${fr(I.e1, 0)}`, Y(I.bl) + 4) + (I.n1 > 1 ? coteH(X(-Lj / 2), X(-Lj / 2 + I.p1), Y(I.bl) + 26, `p1 = ${fr(I.p1, 0)}`, Y(I.bl) + 4) : "") + coteV(Y(0), Y(I.bl), W - 104, fr(I.bl, 0), W - 104) + force(60, Y(m), -46, 0, "") + force(W - 60, Y(m), 46, 0, "") + T(W / 2, 40, `N = ${N}`, 'text-anchor="middle" style="fill:var(--charge)" font-weight="700"');
      const yt = Y(I.bl) + 70, q = Math.min(3, 34 / (I.t1 + I.t2)), t2 = I.plans === 2 ? I.t2 / 2 : I.t2; s += RC(X(-L0 / 2), yt + (I.plans === 2 ? t2 * q : 0), W - 70 - X(-L0 / 2), I.t1 * q, AUTRE); for (const y of I.plans === 2 ? [yt, yt + (t2 + I.t1) * q] : [yt + I.t1 * q]) s += RC(70, y, X(L0 / 2) - 70, t2 * q, PLAT); for (let i = 0; i < I.n1; i++) s += RC(X(-Lj / 2 + i * I.p1) - I.d * k / 2, yt - 7, I.d * k, (I.t1 + I.t2) * q + 14, 'fill="#fff" stroke="#16202a"'); L = t("vues.elev.traction");
    } else if (mode === "about") {
      const lp = I.z + (I.n2 - 1) * I.p2 / 2 + I.e2, k = Math.min(250 / I.hp, 300 / lp), x0 = 250, X = x => x0 + x * k, y0 = 60, Y = z => y0 + z * k, c = I.hp / 2, xp = I.z - (I.n2 - 1) * I.p2 / 2; H = Y(I.hp) + 74;
      s += RC(x0 - 70, y0 - 36, 70, I.hp * k + 72, 'fill="#8a95a0" stroke="#16202a"') + RC(X(xp - I.e2), y0 - 24, W - 60 - X(xp - I.e2), I.hp * k + 48, AUTRE) + RC(x0, y0, lp * k, I.hp * k, PLAT + ' fill-opacity=".85"') + `<path d="M${x0} ${y0}h${Math.max(6, I.a * 1.4 * k)}L${x0 + 2} ${Y(I.hp)}h-2z" ${SOUD}/>`;
      for (let i = 0; i < I.n1; i++) for (let j = 0; j < I.n2; j++) s += `<circle cx="${X(xp + j * I.p2)}" cy="${Y(c + (i - (I.n1 - 1) / 2) * I.p1)}" r="${r.d0 / 2 * k}" fill="#fff" stroke="#16202a" stroke-width="1.6"/>`;
      s += coteH(X(0), X(I.z), Y(I.hp) + 44, `z = ${fr(I.z, 0)}`, Y(I.hp) + 28) + coteV(Y(0), Y(I.hp), x0 - 86, fr(I.hp, 0), x0 - 74) + (I.n1 > 1 ? coteV(Y(c - (I.n1 - 1) / 2 * I.p1), Y(c - (I.n1 - 3) / 2 * I.p1), X(lp) + 34, `p1 = ${fr(I.p1, 0)}`, X(lp) + 4) : "") + force(W - 110, y0 + 10, 0, 74, "") + T(W - 96, y0 + 52, `V = ${N}`, 'style="fill:var(--charge)" font-weight="700"'); L = t("vues.elev.about");
    } else {
      const k = Math.min(420 / I.l, 3), X = x => W / 2 - I.l * k / 2 + x * k, y0 = 80, h = 90; H = 260; s += RC(X(0) - 60, y0 - 34, I.l * k + 170, h + 68, AUTRE) + RC(X(0), y0, I.l * k + 200, h, PLAT); for (const y of [y0 - 7, y0 + h]) s += RC(X(0), y, I.l * k, 7, SOUD); s += coteH(X(0), X(I.l), y0 + h + 60, `l = ${fr(I.l, 0)} mm`, y0 + h + 10) + force(X(I.l) + 204, y0 + h / 2, 44, 0, "") + T(X(I.l) + 60, y0 + h / 2 + 5, `N = ${N}`, 'style="fill:var(--charge)" font-weight="700"'); L = t("vues.elev.soudure", { n: fr(I.nc, 0), a: fr(I.a, 1) });
    }
    $("elev").innerHTML = SVG(W, H, s, "Assemblage vu de face") + `<div class="legende"><span>${L}</span></div>`;
  }
  // Chaque façon de rompre, de la plus faible à la plus forte
  function modesRuine(r) { const l = r.V.filter(v => v.u !== "mm").sort((a, b) => b.taux - a.taux), m = Math.max(1.05, l[0].taux), W = 760, X = x => 330 + 360 * Math.min(x, m) / m; let s = ""; l.forEach((v, i) => { const y = 24 + i * 30; s += T(318, y + 14, t("verifs." + v.id).split("|")[0].trim(), 'text-anchor="end"') + RC(330, y, X(v.taux) - 330, 19, `fill="${v.taux > 1 ? "#a32020" : "#1c6b45"}" fill-opacity="${i ? .55 : .95}"`) + T(X(v.taux) + 6, y + 14, pct(v.taux)); }); $("ruine").innerHTML = SVG(W, 34 + l.length * 30, s + LG(X(1), 14, X(1), 28 + l.length * 30, 'stroke-width="1.4" stroke-dasharray="7 4"'), "Taux de chaque façon de rompre"); }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f0 = v => fr(v, 0), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux); h3(c("t1")); li("effort", "1,35 G + 1,5 Q", `1,35 × ${f1(I.G)} + 1,5 × ${f1(I.Q)}`, `${f1(r.N)} kN`);
    if (mode !== "soudure") {
      li("boulon", "F<sub>v,Rd</sub> = α<sub>v</sub> f<sub>ub</sub> A<sub>s</sub> / 1,25", c("un_plan"), `${f1(r.Fv1)} kN`); h3(c("t2"));
      if (mode === "traction") { li("cisaillement", "(N / n) / F<sub>v,Rd</sub>", `${f1(r.N)} / ${f0(r.n)} / ${f1(r.Fv)}`, tx("F")); li("pression", "(N / n) / F<sub>b,Rd</sub>", `${f1(r.N)} / ${f0(r.n)} / ${f1(r.Fb)}`, tx("P")); h3(c("t3")); li("brute", "N / (A f<sub>y</sub>)", `${f1(r.N)} kN / (${f2(r.A / 100)} cm² × ${f0(r.f)} MPa)`, tx("A")); li("nette", "N / (0,9 A<sub>net</sub> f<sub>u</sub> / 1,25)", `${f1(r.N)} kN / (0,9 × ${f2(r.An / 100)} cm² × ${f0(r.fu)} MPa / 1,25)`, tx("N")); li("bloc", "N / V<sub>eff,Rd</sub>", `A<sub>nt</sub> = ${f2(r.Ant / 100)} cm² ; A<sub>nv</sub> = ${f2(r.Anv / 100)} cm² ; ${f1(r.N)} / ${f1(r.Bl)} kN`, tx("K")); }
      else { li("excentre", "M = V z", `${f1(r.N)} kN × ${f0(I.z)} mm`, `${f2(r.M / 1000)} kN·m`); li("plus_charge", "F = √(F<sub>x</sub>² + (V / n + F<sub>z</sub>)²)", `√(${f1(r.Fx)}² + ${f1(r.Fz)}²)`, `${f1(r.F)} kN`); li("cisaillement", "F / F<sub>v,Rd</sub>", `${f1(r.F)} / ${f1(r.Fv1)}`, tx("F")); li("pression", "F<sub>x</sub> / F<sub>b,x</sub> ; F<sub>z</sub> / F<sub>b,z</sub>", `${f1(r.Fx)} / ${f1(r.Fbx)} ; ${f1(r.Fz)} / ${f1(r.Fbz)}`, `${f2(r.Fx / r.Fbx)} ; ${f2(r.Fz / r.Fbz)}`); h3(c("t3")); li("brute_v", "V / (h t f<sub>y</sub> / (1,27 √3))", `${f1(r.N)} / ${f1(r.VgRd)}`, tx("Vg")); li("nette_v", "V / (A<sub>v,net</sub> f<sub>u</sub> / (√3 × 1,25))", `${f1(r.N)} / ${f1(r.VnRd)}`, tx("Vn")); li("flexion_plat", "V z / (t h² / 6) / f<sub>y</sub>", `${f1(r.sig)} / ${f0(r.f)}`, tx("Mp")); li("bloc", "V / V<sub>eff,2,Rd</sub>", `${f1(r.N)} / ${f1(r.Bl)}`, tx("K")); }
    }
    if (mode !== "traction") { h3(c("t4")); li("gorge", "f<sub>vw,d</sub> = f<sub>u</sub> / (√3 β<sub>w</sub> × 1,25)", "", `${f1(r.fw)} MPa`); if (mode === "soudure") li("cordon", "N / (n (l − 2 a) a f<sub>vw,d</sub>)", `${f1(r.N)} kN / (${f0(I.nc)} × ${f1(r.lef)} mm × ${f1(I.a)} mm × ${f1(r.fw)} MPa)`, tx("S")); else li("cordon_about", "√(w<sub>x</sub>² + w<sub>z</sub>²) / (a f<sub>vw,d</sub>)", `√(${f3(r.wx)}² + ${f3(r.wz)}²)`, `${f3(r.w * I.a / 1000)} kN/mm ; ${tx("S")}`); }
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: MODES, choix: CHOIX, caches: (E, m) => [...Object.values(champs).slice(1).flat().map(c => c[0]), "vis", "clb", "plans"].filter(k => !PAR[m].includes(k)).concat(PAR[m].includes("n1") ? [...(E.n1 > 1 ? [] : ["p1"]), ...(E.n2 > 1 ? [] : ["p2"])] : []),
    aides: { charge: liste(t, "nuance", CHOIX.nuance), boulons: liste(t, "vis", VIS, 1) + liste(t, "clb", CL, 1) + liste(t, "plans", CHOIX.plans) }, genres: { G: "charge", Q: "charge" },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; [E, mode] = g; return non ? null : verifier(I).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const r = verifier(I); si(mode === "traction" && !r.ductile, "fragile"); si(mode !== "soudure" && I.cl === "c109", "haute_resistance"); si(mode === "about", "porteur"); si(mode === "soudure" && I.l > 150 * I.a, "longue"); si(mode === "traction" && I.plans === 1 && I.n1 === 1, "tourne"); si(true, "releve");
      elevation(I, r); modesRuine(r); deroule(I, r); const p = r.V.filter(v => !["G", "L", "Z"].includes(v.id)).reduce((a, b) => b.taux > a.taux ? b : a), resume = [["effort", `${fr(r.N, 1)} kN`], ...(mode === "soudure" ? [["cordon", `${fr(r.Rd, 1)} kN`, r.N > r.Rd ? "non" : ""]] : [["boulons", `${fr(r.n, 0)} M${I.d}`], ["boulon", `${fr(r.F, 1)} / ${fr(mode === "about" ? r.Fv1 : r.Fv, 1)} kN`]]), ["decide", t("verifs." + p.id).split("|")[0].trim()]];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: 0 };
    },
  };
};
