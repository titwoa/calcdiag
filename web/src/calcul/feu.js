// feu.js — onglet « Tenue au feu » : dalle, poutre ou poteau en béton armé par les tableaux de l'EN 1992-1-2 ; poutre en bois par la section réduite de l'EN 1995-1-2. Textes : textes/17-feu.md.
import { BOIS, D0, DUREES, admissible, tenue, verifier } from "./moteur-feu.js";
import { fr, pct, T, LG, RC, SVG, coteH, coteV, tableau, liste } from "./commun.js";

export const champs = {
  charge: [["tf", "", 1, .05, 1], ["eta", "", .7, .1, 1], ["Lb", "m", 4, .5, 12], ["g", "kN/m", 1, 0, 200], ["q", "kN/m", 2, 0, 200], ["psi", "", .5, 0, 1]],
  section: [["hd", "mm", 150, 40, 600], ["b", "mm", 250, 60, 1500], ["h", "mm", 400, 60, 2000]],
  aciers: [["a", "mm", 30, 5, 150], ["al", "mm", 40, 5, 200], ["n", "nb", 8, 4, 40], ["rho", "%", 1, .1, 8]],
  poteau: [["lo", "m", 2.5, .3, 15], ["ex", "mm", 20, 0, 500], ["mu", "", .5, .05, 1]],
  bois: [["bb", "cm", 20, 4, 60], ["hb", "cm", 30, 6, 120], ["gb", "kN/m³", 4.2, 3, 11]],
};
const MODES = ["dalle", "poutre", "poteau", "bois"], T_ = DUREES.map(String), CHOIX = { duree: ["60", "30", "90", "120", "180", "240"], sens: ["0", "1", "2"], appuis: ["simple", "continue"], role: ["rei", "r"], cote: ["plusieurs", "une"], essence: ["C24", "C18", "D24", "GL24"], faces: ["3", "4"] };
const PAR = { dalle: ["tf", "eta", "hd", "a", "sens", "appuis", "role"], poutre: ["tf", "eta", "b", "h", "a", "al", "appuis"], poteau: ["b", "h", "a", "n", "rho", "lo", "ex", "mu", "cote"], bois: ["Lb", "g", "q", "psi", "bb", "hb", "gb", "essence", "faces"] };
export default ({ $, t, C }) => {
  let E, mode;
  const donnees = () => mode === "bois" ? { genre: "bois", t: +C.duree, L: E.Lb, b: E.bb / 100, h: E.hb / 100, faces: +C.faces, classe: C.essence, g: E.g, q: E.q, psi: E.psi, gb: E.gb } : { genre: mode, t: +C.duree, a: E.a, eta: E.eta, tf: E.tf, h: mode === "dalle" ? E.hd : E.h, b: E.b, al: E.al, sens: +C.sens, continue: C.appuis === "continue", rei: C.role === "rei", lo: E.lo, ex: E.ex, rho: E.rho, n: E.n, mu: E.mu, une: C.cote === "une" };
  const erreurs = I => [...(mode !== "bois" && I.a >= (mode === "poteau" ? Math.min(I.b, I.h) / 2 : I.h) ? ["axe"] : []), ...(mode === "poutre" && I.al > I.b / 2 ? ["cote"] : [])].map(k => t("alertes." + k)), nom = id => t("verifs." + id).split("|")[0].trim();
  const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, FEU = 'fill="#d9622b" fill-opacity=".85"', flamme = (x, y, s = 1) => `<path transform="translate(${x} ${y}) scale(${s})" d="M0 0c-9 0 -10 -9 -5 -14c0 4 3 4 3 1c0 -5 1 -8 5 -11c-1 6 7 9 6 16c-1 5 -4 8 -9 8z" ${FEU}/>`;
  function coupe(I, r) {
    const W = 760, bois = mode === "bois", u = bois ? 1000 : 1, b = mode === "dalle" ? 600 : I.b * u, h = I.h * u, k = Math.min(420 / b, 270 / h), x0 = (W - b * k) / 2, y0 = 44, X = x => x0 + x * k, Y = z => y0 + z * k, face = (mode === "poteau" && !I.une) || I.faces === 4; let s = "";
    if (bois) {
      const d = r.R.def * 1000, c = r.R.dchar, haut = I.faces === 4; s += RC(X(0), Y(0), b * k, h * k, 'fill="#3b332c" stroke="#16202a"');
      const zone = (m, f) => b > 2 * m && h > (haut ? 2 : 1) * m ? RC(X(m), Y(haut ? m : 0), (b - 2 * m) * k, (h - (haut ? 2 : 1) * m) * k, f) : ""; s += zone(c, 'fill="#c98d56"') + zone(d, 'fill="#e8cfa6" stroke="#16202a" stroke-dasharray="6 3"');
    } else {
      s += RC(X(0), Y(0), b * k, h * k, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.6"'); const a = I.a, al = mode === "poutre" ? I.al : a, R = Math.max(4, 8 * k), rond = (x, z) => `<circle cx="${X(x)}" cy="${Y(z)}" r="${R}" style="fill:var(--acier)"/>`;
      if (mode === "poteau") { const c = Math.max(1, Math.round(I.n / 4)); for (let i = 0; i <= c; i++) for (const [x, z] of [[a + (b - 2 * a) * i / c, a], [a + (b - 2 * a) * i / c, h - a], [a, a + (h - 2 * a) * i / c], [b - a, a + (h - 2 * a) * i / c]]) s += rond(x, z); } else for (let i = 0; i < 4; i++) s += rond(al + (b - 2 * al) * i / 3, h - a);
      const q = r.areq; if (q < h) s += LG(X(0) - 12, Y(h - q), X(b) + 12, Y(h - q), 'stroke-width="1.6" stroke-dasharray="7 4" style="stroke:var(--rouge)"') + T(X(b) + 16, Y(h - q) + 4, t("vues.coupe.demande", { a: fr(q, 0) }), 'style="fill:var(--rouge)"'); s += coteV(Y(h - a), Y(h), X(0) - 24, `a = ${fr(a, 0)}`, X(0) - 4);
    }
    for (let i = 0; i < 9; i++) s += flamme(X(b * (i + .5) / 9), Y(h) + 34); if (mode !== "dalle" && !(mode === "poteau" && I.une)) for (const x of [X(0) - 56, X(b) + (bois || mode === "poteau" ? 22 : 100)]) for (let i = 0; i < 4; i++) s += flamme(x, Y(h * (i + .7) / 4), .8); if (face) for (let i = 0; i < 9; i++) s += flamme(X(b * (i + .5) / 9), Y(0) - 10, .7);
    s += (mode === "dalle" ? "" : coteH(X(0), X(b), Y(h) + 62, `${fr(b, 0)} mm`, Y(h) + 40)) + coteV(Y(0), Y(h), X(b) + (bois ? 64 : 146), fr(h, 0), X(b) + 5);
    $("coupe").innerHTML = SVG(W, Y(h) + 80, s, "Section exposée au feu") + `<div class="legende">${bois ? leg("background:#3b332c", t("vues.coupe.charbon", { d: fr(r.R.dchar, 0) })) + leg("background:#c98d56", t("vues.coupe.chaude", { d: fr(r.R.def * 1000 - r.R.dchar, 0) })) + leg("background:#e8cfa6;border-color:#16202a", t("vues.coupe.reste", { b: fr(Math.max(0, r.R.b) * 1000, 0), h: fr(Math.max(0, r.R.h) * 1000, 0) })) : leg("border:0;border-top:2px dashed var(--rouge);height:0", t("vues.coupe.distance"))}</div>`;
  }
  // Une ligne par durée : ce que demande chacune, et si la pièce la tient
  function durees(I) {
    const v = k => t("vues.durees." + k), l = DUREES.map(x => { const r = verifier({ ...I, t: x }), p = r.V.reduce((a, b) => b.taux > a.taux ? b : a), ici = x === I.t; return `<tr${ici ? ' style="font-weight:700"' : ""}><td>${I.genre === "dalle" && I.rei ? "REI" : "R"} ${x}</td><td>${mode === "bois" ? `${fr(r.R.def * 1000, 0)} mm` : mode === "dalle" ? `${fr(r.hmin, 0)} mm` : `${fr(r.bmin, 0)} mm`}</td><td>${mode === "bois" ? r.R.W ? `${fr(r.R.b * 1000, 0)} × ${fr(r.R.h * 1000, 0)} mm` : "—" : `${fr(r.areq, 0)} mm`}</td><td>${nom(p.id)}</td><td class="${p.taux > 1 ? "nok" : "ok"}">${pct(p.taux)}</td></tr>`; }).join("");
    $("durees").innerHTML = `<table class="grandeurs"><tr>${["duree", mode === "bois" ? "perdu" : mode === "dalle" ? "epaisseur" : "largeur", mode === "bois" ? "reste" : "axe", "cause", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${l}</table>`;
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f0 = v => fr(v, 0), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux);
    if (mode === "bois") {
      const B = BOIS[I.classe], R = r.R; h3(c("t1")); li("carbone", "d<sub>char,n</sub> = β<sub>n</sub> t", `${f2(B.beta)} × ${f0(I.t)}`, `${f1(R.dchar)} mm`); li("efficace", "d<sub>ef</sub> = d<sub>char,n</sub> + k<sub>0</sub> × 7 mm", `${f1(R.dchar)} + ${f2(R.k0)} × ${D0}`, `${f1(R.def * 1000)} mm`); li("restante", `b − 2 d<sub>ef</sub> ; h − ${I.faces === 4 ? "2 " : ""}d<sub>ef</sub>`, "", `${f0(Math.max(0, R.b) * 1000)} × ${f0(Math.max(0, R.h) * 1000)} mm`);
      h3(c("t2")); li("charge_feu", "p<sub>fi</sub> = g + ρ b h + ψ q", `${f2(I.g)} + ${f3(r.pp)} + ${f2(I.psi)} × ${f2(I.q)}`, `${f2(r.p)} kN/m`); li("moment", "M<sub>fi</sub> = p<sub>fi</sub> L² / 8", `${f2(r.p)} × ${f2(I.L)}² / 8`, `${f2(r.M)} kN·m`); li("resistance_bois", "f<sub>m,fi</sub> = k<sub>fi</sub> f<sub>m,k</sub>", `${f2(B.kfi)} × ${f0(B.fm)}`, `${f1(r.f)} MPa`); li("flexion_feu", "M<sub>fi</sub> / W<sub>ef</sub> / f<sub>m,fi</sub>", R.W ? `${f2(r.M)} kN·m / ${f1(R.W * 1e6)} cm³ / ${f1(r.f)} MPa` : c("plus_rien"), tx("bF"));
    } else {
      if (mode !== "poteau") { h3(c("t3")); li("contrainte", "σ<sub>s,fi</sub> / f<sub>yk</sub> = η<sub>fi</sub> × taux / 1,15", `${f2(I.eta)} × ${f2(I.tf)} / 1,15`, f3(r.ks)); li("critique", "θ<sub>cr</sub>, courbe 1 de la figure 5.1", "", `${f0(r.th)} °C`); li("correction", "Δa = 0,1 (500 − θ<sub>cr</sub>)", `0,1 × (500 − ${f0(r.th)})`, `${f1(r.da)} mm`); }
      h3(c("t4")); if (mode === "dalle") { li("epaisseur", c("lu_dalle"), "", `${f0(r.hmin)} mm`); li("distance", c("lu_dalle"), `${f0(r.a0)} + ${f1(Math.max(0, r.da))}`, `${f1(r.areq)} mm ; ${tx("dA")}`); }
      else if (mode === "poutre") { li("largeur", c(I.continue ? "lu_continue" : "lu_simple"), "", `${f0(r.bmin)} mm`); li("distance", c(I.continue ? "lu_continue" : "lu_simple"), `max(10 ; ${f1(r.a0)} + ${f1(r.da)})`.replace("+ −", "− "), `${f1(r.areq)} mm ; ${tx("pA")}`); li("distance_cote", "a<sub>sd</sub> = a, ou a + 10 mm", `${f1(r.areq)} + ${f0(r.lat)}`, `${f1(r.areq + r.lat)} mm ; ${tx("pL")}`); }
      else { li("largeur", c("lu_poteau"), I.une ? "" : `μ<sub>fi</sub> = ${f2(I.mu)}`, `${f0(r.bmin)} mm`); li("distance", c("lu_poteau"), "", `${f1(r.areq)} mm ; ${tx("cA")}`); li("domaine", "l<sub>0,fi</sub> ≤ 3 m ; e ≤ 0,15 h ; ρ < 4 %", `${f2(I.lo)} m ; ${f0(I.ex)} / ${f1(.15 * I.h)} mm ; ${f1(I.rho)} %`, pct(Math.max(...r.V.filter(v => /^c[LER]$/.test(v.id)).map(v => v.taux)))); }
    }
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: MODES, visible: Object.fromEntries(MODES.map(m => [m, champs.charge.map(c => c[0]).filter(k => PAR[m].includes(k))])), choix: CHOIX, caches: (E, m) => [...Object.values(champs).flat().map(c => c[0]), ...Object.keys(CHOIX).filter(k => k !== "duree")].filter(k => !PAR[m].includes(k)),
    aides: { charge: liste(t, "duree", T_), section: liste(t, "role", CHOIX.role) + liste(t, "sens", CHOIX.sens) + liste(t, "appuis", CHOIX.appuis), poteau: liste(t, "cote", CHOIX.cote), bois: liste(t, "essence", CHOIX.essence) + liste(t, "faces", CHOIX.faces) },
    genres: { Lb: "portee", g: "charge", q: "charge" },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; [E, mode] = g; return non ? null : verifier(I).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const r = verifier(I), d = tenue(I); si(mode === "poutre" && I.continue, "redistribution"); si(mode === "poutre" && I.t >= 90 && I.continue, "chapeaux"); si(mode !== "bois" && r.areq >= 70, "eclat"); si(mode === "poteau" && !I.une && I.mu > r.mumax, "mu"); si(mode === "bois", "assemblages"); si(mode === "bois" && r.R.W && Math.min(r.R.b, r.R.h) < .04, "mince"); si(mode !== "bois" && mode !== "poteau" && I.tf < 1, "taux_froid"); si(true, "etat");
      coupe(I, r); durees(I); deroule(I, r); const resume = [["exigee", `${I.t} min`], ["tenue", mode === "bois" ? d >= 240 ? t("resume_plus") : `${fr(Math.floor(d), 0)} min` : d ? `${mode === "dalle" && I.rei ? "REI" : "R"} ${d}` : t("resume_moins"), d < I.t ? "non" : ""], ...(mode === "bois" ? [["restante", `${fr(Math.max(0, r.R.b) * 1000, 0)} × ${fr(Math.max(0, r.R.h) * 1000, 0)} mm`]] : [["demandee", `${fr(r.areq, 0)} mm`]])];
      return { V: r.V, resume, avis, adm: admissible(I) || undefined, unite: t("unites." + mode), decimales: 1 };
    },
  };
};
