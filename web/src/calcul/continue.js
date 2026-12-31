// continue.js — onglet « Poutre continue » de la famille Acier : profilé sur trois à cinq appuis. Textes : textes/18-continue.md.
import { admissible, verifier } from "./moteur-continue.js";
import { elancement } from "./reperes.js";
import { contour, brancherProfils, champsProfil, dessinProfil, fauxProfil, listeProfils, NUANCE, nomProfil, profilDe, suivreProfil } from "./acier.js";
import { TEINTE, ouvrage, piece } from "./coupes.js";
import { fr, pct, T, LG, RC, SVG, nappe, coteH, tableau, liste } from "./commun.js";

export const champs = {
  travees: [["L1", "m", 5, .5, 20], ["L2", "m", 5, .5, 20], ["L3", "m", 5, .5, 20], ["L4", "m", 5, .5, 20]],
  profil: champsProfil,
  appuis: [["la", "cm", 15, 2, 60], ["li", "cm", 20, 2, 60], ["Lb", "m", 0, 0, 20]],
  charge: [["g", "kN/m", 8, 0, 500], ["q", "kN/m", 15, 0, 500]],
  fleches: [["lT", "", 250, 100, 1000], ["lA", "", 500, 100, 1000]],
};
const CHOIX = { nt: ["2", "3", "4"], nuance: NUANCE, haute: ["oui", "non"] };
export default ({ $, t, C, recalculer }) => {
  let E; const HAUT = 'paint-order="stroke" stroke="#fff" stroke-width="4"';
  const donnees = () => ({ L: [E.L1, E.L2, E.L3, E.L4].slice(0, +C.nt), ...profilDe(E, C), haute: C.haute === "oui", Lb: E.Lb, la: E.la / 100, li: E.li / 100, g: E.g, q: E.q, lT: E.lT, lA: E.lA }), erreurs = () => fauxProfil(E) ? [t("alertes.cotes")] : [], noms = i => String.fromCharCode(65 + i);
  const abs = L => L.reduce((s, l) => [...s, s.at(-1) + l], [0]);
  function situer(I, r) {
    const S = r.S, l = 1.3;
    $("ouvrage").innerHTML = ouvrage(t, { portees: I.L, la: I.la, li: I.li, h: S.h, ailes: S.tf, fond: TEINTE.acier, dessus: null, ep: .15, note: t("vues.ouvrage.note") }, { g: l, d: l, murs: [false, false], la: 0, etage: false, ep: .15, h: S.h, pieces: [[0, (X, Y, k) => `<path d="${contour(S, X, Y, k)}" fill="${TEINTE.acier}" stroke="#16202a" stroke-width="1.6"/>`]], fond: [-Math.max(.2, S.b * .75), Math.max(.2, S.b * .75)], cotes: [[-S.b / 2, S.b / 2, `${fr(S.b * 100, 1)} cm`]] });
  }
  function elevation(I, r) {
    const W = 760, A = abs(I.L), k = 640 / A.at(-1), x0 = 60, X = x => x0 + x * k, y0 = 92, h = Math.min(34, Math.max(12, r.S.h * k)), y1 = y0 + h, ch = r.tM.c.c; let s = nappe(X(0), X(A.at(-1)), y0 - 3, 20, "") + T(X(0), 40, t("vues.elev.charges", { g: fr(I.g + r.S.g, 1), q: fr(I.q, 1) }), 'style="fill:var(--charge)" font-weight="700"');
    ch.forEach((c, i) => { if (c) s += RC(X(A[i]) + 2, y0 - 38, I.L[i] * k - 4, 14, 'fill="#2b6cb0" fill-opacity=".45"'); }); s += RC(X(0), y0, A.at(-1) * k, h, 'fill="#a9c3db" stroke="#16202a" stroke-width="1.4"');
    A.forEach((x, i) => { s += `<path d="M${X(x)} ${y1}l-9 15h18z" fill="#fff" stroke="#16202a"/>` + T(X(x), y1 + 32, noms(i), 'text-anchor="middle" font-weight="700"') + T(X(x), y1 + 50, `${fr(r.R[i].max, 0)} kN`, 'text-anchor="middle" style="fill:#2b6cb0" font-weight="700"'); if (i) s += coteH(X(A[i - 1]), X(x), y1 + 84, `${fr(I.L[i - 1])} m`, y1 + 62); });
    const xm = A[r.tM.i] + r.tM.x; s += `<circle cx="${X(xm)}" cy="${y0 + h / 2}" r="6" fill="#a32020" stroke="#fff" stroke-width="2"/>`;
    $("elev").innerHTML = SVG(W, y1 + 104, s, "Poutre continue, appuis et réactions") + `<div class="legende"><span><i style="background:#2b6cb073;border-color:#2b6cb0"></i>${t("vues.elev.chargees")}</span><span><i style="background:#a32020;border-radius:50%"></i>${t("vues.elev.critique")}</span><span>${t("vues.elev.reactions")}</span></div>`;
  }
  // Enveloppe des moments : le plus grand et le plus petit en chaque point, toutes combinaisons de travées chargées ; le moment en travée est dessiné vers le bas
  function enveloppe(I, r) {
    const W = 760, A = abs(I.L), k = 640 / A.at(-1), X = x => 60 + x * k, m = Math.max(r.pos.M, r.neg.M, 1e-6), y0 = 150, h = 100 / m, pts = r.env.flatMap((e, i) => e.map(p => ({ X: X(A[i] + p.x), ...p }))), d = f => pts.map(p => `${p.X.toFixed(1)} ${(y0 + f(p) * h).toFixed(1)}`), v = (q, o) => t("vues.enveloppe." + q, o); let s = `<path d="M${d(p => p.M).join("L")}L${d(p => p.m).reverse().join("L")}Z" fill="#1f4e79" fill-opacity=".14" stroke="#1f4e79" stroke-width="1.5"/>` + LG(X(0), y0, X(A.at(-1)), y0);
    for (const [q, nomR] of [[r.H.MbRd, "resist"], [-r.B.MbRd, "resist_haut"]]) if (Math.abs(q) <= 1.25 * m) s += LG(X(0), y0 + q * h, X(A.at(-1)), y0 + q * h, 'stroke-width="1.4" stroke-dasharray="7 4" style="stroke:var(--rouge)"') + T(X(0) + 4, y0 + q * h + (q > 0 ? 15 : -5), v(nomR, { m: fr(Math.abs(q), 0) }), 'style="fill:var(--rouge)"');
    A.forEach((x, i) => s += LG(X(x), y0 - 5, X(x), y0 + 5, 'stroke-width="2"') + (i && i < I.L.length ? T(X(x), y0 - Math.max(...r.cas.map(c => -c.m[i])) * h - 7, `${fr(Math.max(...r.cas.map(c => -c.m[i])), 1)}`, `text-anchor="middle" font-weight="700" ${HAUT}`) : "")); I.L.forEach((l, i) => { const p = r.env[i].reduce((a, b) => b.M > a.M ? b : a); if (p.M > 0) s += T(X(A[i] + p.x), y0 + p.M * h + 17, fr(p.M, 1), `text-anchor="middle" font-weight="700" ${HAUT}`); });
    $("enveloppe").innerHTML = SVG(W, 290, s, "Enveloppe des moments") + `<div class="legende"><span>${v("combien", { n: r.cas.length })}</span></div>`;
  }
  function coupe(I, r) { const D = dessinProfil(r.S, E); $("coupe").innerHTML = SVG(D.W, D.H, D.s, "Section du profilé") + `<div class="legende"><span>${t("vues.coupe.nom", { n: nomProfil(t, E), f: fr(I.fy, 0), c: r.C.classe })}</span></div>`; }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), lesquelles = x => x.c.c.map((v, i) => v ? i + 1 : 0).filter(Boolean).join(", ") || c("aucune"), cas = x => c("cas").replace("{t}", lesquelles(x)).replace("{g}", fr(x.c.gG));
    h3(c("t1")); li("poids", "g = γ A + g<sub>saisi</sub>, γ = 77 kN/m³", `${f3(r.S.g)} + ${f2(I.g)}`, `${f2(r.g)} kN/m`); li("trois_moments", "M<sub>i−1</sub> L<sub>i</sub> + 2 M<sub>i</sub> (L<sub>i</sub> + L<sub>i+1</sub>) + M<sub>i+1</sub> L<sub>i+1</sub> = −(p<sub>i</sub> L<sub>i</sub>³ + p<sub>i+1</sub> L<sub>i+1</sub>³) / 4", c("combien").replace("{n}", r.cas.length), ""); li("moment_travee", c("maxi"), cas(r.pos), `${f1(r.pos.M)} kN·m`); li("moment_appui", c("maxi"), `${noms(r.neg.i)} ; ${cas(r.neg)}`, `${f1(r.neg.M)} kN·m`); li("reactions", c("maxi"), "", `${f1(r.rive)} ; ${f1(r.inter)} kN`);
    h3(c("t2")); li("classe", "tableau 5.2", "", r.C.classe); li("resistant", `M<sub>c,Rd</sub> = ${r.C.classe < 3 ? "W<sub>pl</sub>" : "W<sub>el</sub>"} f<sub>y</sub>`, `${f1((r.C.classe < 3 ? r.S.Wpl : r.S.Wel) * 1e6)} cm³ × ${fr(I.fy, 0)} MPa`, `${f1(r.Mc)} kN·m`); li("flexion", "M<sub>Ed</sub> / M<sub>V,Rd</sub>", `${f1(Math.abs(r.tM.M))} / ${f1(r.tM.r)}`, tx("M")); li("effort_tranchant", "V<sub>Ed</sub> / (A<sub>v</sub> f<sub>y</sub> / √3)", `${f1(r.VEd)} / ${f1(r.Vpl)}`, tx("V"));
    h3(c("t3")); if (I.haute) li("tenue_haute", "χ<sub>LT</sub> = 1", c("tenue"), tx("D")); else li("deversement_travee", "M<sub>Ed</sub> / (χ<sub>LT</sub> M<sub>c,Rd</sub>), C<sub>1</sub> = 1", `L = ${f2(r.H.l)} m ; M<sub>cr</sub> = ${f1(r.H.Mcr)} kN·m ; χ<sub>LT</sub> = ${f3(r.H.chi)}`, tx("D")); li("deversement_appui", "M<sub>Ed</sub> / (χ<sub>LT</sub> M<sub>c,Rd</sub>), C<sub>1</sub> = 1", `L = ${f2(r.B.l)} m ; M<sub>cr</sub> = ${f1(r.B.Mcr)} kN·m ; χ<sub>LT</sub> = ${f3(r.B.chi)}`, tx("B"));
    h3(c("t4")); li("ame_rive", "R / F<sub>Rd</sub>", `${f1(r.rive)} / ${f1(r.Ar.FRd)}`, tx("R")); li("ame_inter", "R / F<sub>Rd</sub>", `${f1(r.inter)} / ${f1(r.Ai.FRd)}`, tx("W")); li("interaction", "η<sub>2</sub> + 0,8 η<sub>1</sub> ≤ 1,4", `${f3(r.inter / r.Ai.FRd)} + 0,8 × ${f3(r.n1)}`, `${f3(r.V.find(v => v.id === "I").a)} ; ${tx("I")}`);
    h3(c("t5")); li("rigidite", "E I<sub>y</sub>", `210 GPa × ${fr(r.S.Iy * 1e8, 0)} cm⁴`, `${fr(r.EI, 0)} kN·m²`); li("totale", `w ≤ L / ${fr(I.lT, 0)}`, `${f1(r.T.w)} / ${f1(I.L[r.T.i] * 1000 / I.lT)}`, tx("F")); li("ajoutee", `w<sub>q</sub> ≤ L / ${fr(I.lA, 0)}`, `${f1(r.A.w)} / ${f1(I.L[r.A.i] * 1000 / I.lA)}`, tx("A"));
    $("calcul").innerHTML = html();
  }
  return {
    champs, choix: CHOIX, plies: ["fleches"], caches: (E, m, C) => [...["L3", "L4"].slice(+C.nt - 2), ...(C.nuance === "autre" ? [] : ["fy"])],
    aides: { travees: liste(t, "nt", CHOIX.nt), profil: listeProfils(t), appuis: liste(t, "haute", CHOIX.haute) }, genres: { L1: "portee", L2: "portee", L3: "portee", L4: "portee", la: "appui_mur", li: "appui_mur", g: "charge", q: "charge" },
    branche({ poser }) { brancherProfils($, poser, recalculer); },
    evaluer(E_) { const g = E; E = E_; const I = donnees(), non = erreurs().length; E = g; return non ? null : verifier(I).V; },
    entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; suivreProfil($, E); const l = erreurs(), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const I = donnees(), r = verifier(I); if (r.C.classe > 3) return { bloque: [t("alertes.classe4")] };
      si(I.haute, "tenue"); si(r.B.chi < .8, "deverse", { p: fr((1 - r.B.chi) * 100, 0) }); si(r.souleve < 0, "souleve", { r: fr(-r.souleve, 1) }); si(E.pe > 0, "rouille", { p: fr(E.pe, 1) }); si(r.V.some(v => /^[RWI]$/.test(v.id) && v.taux > 1), "raidisseur"); si(true, "continuite");
      elevation(I, r); situer(I, r); enveloppe(I, r); coupe(I, r); deroule(I, r);
      const G = r.cas[2 ** I.L.length - 1], total = G.u.reduce((s, u, i) => s + u * I.L[i], 0), somme = I.L.reduce((s, l, i) => s + (G.u[i] * l / 2 + (G.m[i + 1] - G.m[i]) / l) + (G.u[i] * l / 2 - (G.m[i + 1] - G.m[i]) / l), 0);
      const resume = [["profil", `${nomProfil(t, E)}, ${fr(I.fy, 0)} MPa`], elancement(t, Math.max(...I.L), E.h / 1000, nomProfil(t, E).startsWith("HE") ? "he" : "ipe"), ["appui", `${fr(r.neg.M, 1)} / ${fr(r.B.MbRd, 1)} kN·m`, r.neg.M > r.B.MbRd ? "non" : ""], ["travee", `${fr(r.pos.M, 1)} / ${fr(r.H.MbRd, 1)} kN·m`, r.pos.M > r.H.MbRd ? "non" : ""], ["fleche", `${fr(r.T.w, 1)} mm`]];
      return { V: r.V, interne: [["reactions", somme, total, "kN"]], resume, avis, adm: admissible(I), unite: t("unites.repartie"), decimales: 1 };
    },
  };
};
