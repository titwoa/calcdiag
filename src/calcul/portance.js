// portance.js — onglet « Portance ». Les textes sont dans textes/10-portance.md ; champs et croquis du sol : sol.js, partagé avec les semelles.
import { verifier, admissible, largeur } from "./moteur-portance.js";
import { fr, pct, classe, T, LG, RC, SVG, RG, fleche, coteH, coteV, tableau, liste, brisee } from "./commun.js";
import { champsSol, choixSol, communsSol, genresSol, cachesSol, aideSol, terrain, dessinSol, legendeSol, derouleSol, avisSol } from "./sol.js";
import { maj } from "./releve.js";

export const champs = {
  geometrie: [["B", "m", 1.2, .3, 10], ["L", "m", 1.2, .3, 50], ["D", "m", .54, 0, 6]],
  sol: champsSol,
  charge: [["NG", "kN", 87, 0, 50000], ["NQ", "kN", 27, 0, 50000], ["psi2", "", .8, 0, 1, 1]],
};
export default ({ $, t, C }) => {
  let E; const filante = () => C.forme === "filante", u = () => filante() ? "kN/m" : "kN";
  const donnees = () => ({ B: filante() ? E.B : Math.min(E.B, E.L), L: filante() ? Infinity : Math.max(E.B, E.L), D: E.D, NG: E.NG, NQ: E.NQ, psi2: E.psi2, ...terrain(E, C) });
  function coupe(I, r) {
    const W = 760, k = Math.min(250 / I.B, 150 / Math.max(I.D, .3), 200), x0 = 380, y0 = 40, X = x => x0 + x * k, Y = z => y0 + z * k, b = I.B / 2, h = Math.min(.35, Math.max(.12, I.D * .7)), prof = 1.5 * I.B, kb = Math.min(k, 230 / prof), YB = z => Y(I.D) + z * kb, H = YB(prof) + 40, n = 12;
    let s = RC(60, y0, 640, H - y0 - 12, 'fill="#f3ead9"') + RC(X(-b) - 10, y0, I.B * k + 20, Y(I.D) - y0, 'fill="#efe3c9"') + LG(60, y0, 700, y0, 'stroke-width="1.6"') + brisee(60, y0 - 8, H - 8) + brisee(700, y0 - 8, H - 8);
    s += `<path d="M${X(-b)} ${Y(I.D)}C${X(-b) - 60} ${YB(prof * .6)} ${X(0) - 70} ${YB(prof)} ${X(0)} ${YB(prof)}C${X(0) + 70} ${YB(prof)} ${X(b) + 60} ${YB(prof * .6)} ${X(b)} ${Y(I.D)}Z" fill="#c9a24b" fill-opacity=".28" stroke="#9a6200" stroke-dasharray="7 4"/>`;
    s += RC(X(-b), Y(I.D - h), I.B * k, h * k, 'fill="#e9ecea" stroke="#1d2521" stroke-width="1.5"') + RC(X(0) - 18, y0 - 12, 36, Y(I.D - h) - y0 + 12, 'fill="#dfe5e2" stroke="#1d2521" stroke-width="1.5"');
    s += fleche(X(0), y0 - 14, 22) + T(X(0) + 26, y0 - 20, `${fr(E.NG + E.NQ, 0)} ${u()}`, RG);
    for (let i = 0; i <= n; i++) s += `<path d="M${X(-b + I.B * i / n)} ${Y(I.D) + 22}v-19m-3 6l3 -6l3 6" fill="none" stroke="#5f6b65"/>`;
    s += T(X(0), Y(I.D) + 40, `p = ${fr(r.p, 0)} kPa`, 'text-anchor="middle" font-weight="700"') + coteV(y0, Y(I.D), X(-b) - 54, `D = ${fr(I.D)} m`, X(-b) - 14) + coteV(Y(I.D), YB(prof), X(b) + 110, `1,5 B = ${fr(prof, 1)} m`, X(b) + 8) + coteH(X(-b), X(b), YB(prof) + 26, `B = ${fr(I.B)} m`);
    $("coupe").innerHTML = SVG(W, H, s, "Coupe de la semelle et du sol qu'elle sollicite");
  }
  function largeurs(I, r) {
    const v = (k, o) => t("vues.largeurs." + k, o), B0 = largeur(I), pas = x => Math.ceil(x * 20 - 1e-9) / 20, l = [...new Set([.75, 1, 1.25, 1.5, 2].map(f => f === 1 ? I.B : pas(I.B * f)).concat(B0 ? [pas(B0)] : []))].sort((a, b) => a - b);
    $("largeurs").innerHTML = `<table class="grandeurs"><tr>${["B", "p", "adm", "taux", "w"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l.map(B => { const x = verifier({ ...I, B, L: I.L / I.B * B }), m = Math.max(...x.V.map(y => y.taux)), g = B === I.B; return `<tr><td>${g ? "<b>" : ""}${fr(B)} m${g ? `</b> <span class="num">${v("releve")}</span>` : B0 && B === pas(B0) ? ` <span class="num">${v("mini")}</span>` : ""}</td><td>${fr(x.p, 0)} kPa</td><td>${fr(x.G.adm, 0)} kPa</td><td class="${classe(m) === "non" ? "nok" : "ok"}">${pct(m)}</td><td>${x.w == null ? "—" : `${fr(x.w * 1000, 0)} mm`}</td></tr>`; }).join("")}</table><p class="aide">${v(B0 ? "note" : "aucune")}</p>`;
  }
  function deroule(I, r) {
    const tab = tableau(), { h3, li, html } = tab, c = k => t("calcul." + k), f1 = v => fr(v, 1), f2 = v => fr(v), S = filante() ? "B" : "(B L)", nS = filante() ? f2(I.B) : `(${f2(I.B)} × ${f2(I.L)})`;
    h3(c("t1"));
    li(c("reelle"), `p = (N<sub>G</sub> + N<sub>Q</sub>) / ${S}`, `(${f1(I.NG)} + ${f1(I.NQ)}) / ${nS}`, `${f1(r.p)} kPa`);
    li(c("majoree"), `p<sub>u</sub> = (1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>) / ${S}`, `(1,35 × ${f1(I.NG)} + 1,5 × ${f1(I.NQ)}) / ${nS}`, `${f1(r.pu)} kPa`);
    derouleSol(t, r, tab, C.methode, E); const B0 = largeur(I); h3(c("t3")); li(c("largeur"), "la plus petite largeur B telle que tous les taux restent sous 1", B0 ? "" : c("impossible"), B0 ? `${f2(B0)} m` : "—");
    $("calcul").innerHTML = html();
  }
  const reporter = () => { const caches = cachesSol(C); maj(r => { const S = r.onglets.portance || {}; for (const [k, ck] of Object.entries(communsSol)) { if (caches.includes(k)) continue; r.communs[ck] = k in E ? E[k] : C[k]; for (const z of ["doutes", "origines"]) S[z]?.[k] ? r[z][ck] = S[z][k] : delete r[z][ck]; } }); $("reporte").textContent = t("reporter.fait"); };
  return {
    champs, choix: { forme: ["rect", "filante"], ...choixSol }, communs: { ...communsSol, psi2: "psi2" }, aides: { geometrie: liste(t, "forme", ["rect", "filante"]), sol: aideSol(t) },
    caches: (E, m, C) => [...cachesSol(C), ...(C.forme === "filante" ? ["L"] : [])], genres: { B: "fouille", L: "fouille", D: "fouille", NG: "charge", NQ: "charge", ...genresSol },
    evaluer(E_) { const g = E; E = E_; const I = donnees(); E = g; return verifier(I).V; }, entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; const I = donnees();
      const r = verifier(I), B0 = largeur(I); coupe(I, r); $("sol").innerHTML = dessinSol(t, r) + `<div class="conclusion">${legendeSol(t, r)}</div><p class="report"><button type="button" data-id="reporter">${t("reporter.bouton")}</button> <span data-id="reporte" role="status"></span></p>`; $("reporter").onclick = reporter; largeurs(I, r); deroule(I, r);
      const resume = [["dims", filante() ? `B = ${fr(I.B)} m` : `${fr(I.B)} × ${fr(I.L)} m`], ["pression", `${fr(r.p, 0)} / ${fr(r.G.adm, 0)} kPa`, r.p > r.G.adm ? "non" : ""], ...(r.w == null ? [] : [["tassement", `${fr(r.w * 1000, 0)} mm`]]), ["utile", B0 ? `${fr(Math.ceil(B0 * 20 - 1e-9) / 20)} m` : "—"]];
      return { V: r.V, resume, avis: avisSol(t, r, { ...E, N0: 0 }, C), adm: admissible(I), unite: t(filante() ? "unites.filante" : "unites.rect"), decimales: 0 };
    },
  };
};
