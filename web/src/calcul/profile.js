// profile.js — onglet « Poutre en profilé ». Les textes sont dans textes/11-profile.md, le catalogue dans src/profils.json.
import { diagM, diagV } from "./moteur.js";
import { elancement } from "./reperes.js";
import { verifier, admissible, proposer, limite, E as MODULE } from "./moteur-acier.js";
import { fr, pct, classe, T, LG, RC, SVG, RG, fleches, nappe, chaine, coteH, coteV, trace, lire, tableau, borne, pas5, liste, avisEtat, derouleUsage } from "./commun.js";
import { contour, catalogue, champsProfil, NUANCE, listeProfils, brancherProfils, suivreProfil, nomProfil, profilDe, fauxProfil, dessinProfil, parSerie, cotesDe } from "./acier.js";
import { TEINTE, ouvrage, piece } from "./coupes.js";
import { premier } from "./recherche.js";
import { chariotDe, cachesUsage, CHARIOT, PNEUS } from "./moteur-usage.js";

export const champs = {
  geometrie: [["L", "m", 7.2, .5, 25], ...champsProfil.filter(c => c[0] !== "pe")],
  appuis: [["Lc", "m", 2.4, .2, 25], ["la", "cm", 15, 2, 100]],
  etat: [["pe", "mm", 0, 0, 20], ["fm", "mm", 0, 0, 300]],
  charge: [["g", "kN/m", 12, 0, 500], ["q", "kN/m", 7.5, 0, 500], ["Q", "kN", 40, 0, 3000], ["plat", "cm", 20, 2, 100], ["x", "m", 3.6, 0, 25], ["c", "m", 1, .1, 20]],
  fleches: [["lT", "", 250, 100, 1000], ["lA", "", 500, 100, 2000]],
  usage: [["Qk", "kN", 0, 0, 50], ["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1;
  // E.x : premier pied, depuis l'appui gauche ; le moteur attend le milieu des pieds
  const donnees = () => ({ chariot: chariotDe(E, C), Qk: E.Qk, mode, L: E.L, ...profilDe(E, C), tenue: C.tenue, Lc: E.Lc, la: E.la / 100, plat: E.plat / 100, g: E.g, q: E.q, Q: E.Q, x: E.x + (mode === "machine" ? E.c / 2 : 0), c: E.c, lT: E.lT, lA: E.lA }), demi = I => mode === "machine" ? I.c / 2 : 0;
  const erreurs = I => [...(fauxProfil(E) ? ["cotes"] : []), ...(mode === "machine" && I.c >= I.L ? ["ecart"] : [])].map(k => t("alertes." + k));
  function situer(I, r) {
    const S = r.S, l = 1.3;
    $("ouvrage").innerHTML = ouvrage(t, { portees: [I.L], la: I.la, li: 0, h: S.h, ailes: S.tf, fond: TEINTE.acier, dessus: null, ep: .15, note: t("vues.ouvrage.note") }, { g: l, d: l, murs: [false, false], la: 0, etage: false, ep: .15, h: S.h, pieces: [[0, (X, Y, k) => `<path d="${contour(S, X, Y, k)}" fill="${TEINTE.acier}" stroke="#16202a" stroke-width="1.6"/>`]], fond: [-Math.max(.2, S.b * .75), Math.max(.2, S.b * .75)], cotes: [[-S.b / 2, S.b / 2, `${fr(S.b * 100, 1)} cm`]] });
  }
  function elevation(I, r) {
    const W = 776, x0 = 96, k = 580 / I.L, h = Math.min(90, Math.max(22, r.S.h * k)), y0 = 84, X = x => x0 + x * k, b = .1 * Math.min(1, I.L / 4), H = y0 + h + (mode === "repartie" ? 82 : 102), tf = Math.max(3, r.S.tf / r.S.h * h); ech = k;
    let s = RC(X(-b), y0, (I.L + 2 * b) * k, h, 'fill="#d3e0ec" stroke="#16202a" stroke-width="1.5"') + RC(X(-b), y0, (I.L + 2 * b) * k, tf, 'fill="#a9c3db" stroke="#16202a"') + RC(X(-b), y0 + h - tf, (I.L + 2 * b) * k, tf, 'fill="#a9c3db" stroke="#16202a"');
    for (const x of [0, I.L]) s += `<path d="M${X(x)} ${y0 + h}l-8 14h16z" fill="#fff" stroke="#16202a"/>`;
    const tenus = C.tenue === "points" ? Array.from({ length: Math.max(0, Math.ceil(I.L / I.Lc - 1e-6) - 1) }, (_, i) => (i + 1) * I.Lc) : []; for (const x of [0, ...tenus, I.L]) s += `<path d="M${X(x) - 5} ${y0 + tf / 2 - 5}l10 10m0 -10l-10 10" stroke="#7a4100" stroke-width="2.2"/>`;
    if (C.tenue === "continue") s += LG(X(0), y0 + tf / 2, X(I.L), y0 + tf / 2, 'style="stroke:#7a4100" stroke-width="2.4" stroke-dasharray="3 4"');
    if (mode === "repartie") s += nappe(X(0), X(I.L), y0, 30, `${fr(I.q, 1)} kN/m`);
    else {
      if (I.q) s += nappe(X(0), X(I.L), y0, 16) + T(X(I.L) + 10, y0 - 6, `${fr(I.q, 1)} kN/m`, RG);
      const l = Math.max(60, 2 * demi(I) * k + 40); s += `<g data-charge>` + RC(X(I.x) - l / 2, y0 - 68, l, 68 + h, 'fill="#fff" fill-opacity="0"') + fleches(X, r.pieds, y0, 42, I.Q) + "</g>";
      s += chaine(X, [0, ...r.pieds, I.L], y0 + h + 36, y0 + h + 18);
    }
    s += coteV(y0, y0 + h, X(-b) - 24, `${fr(E.h, 0)} mm`, X(-b) - 4) + coteH(X(0), X(I.L), y0 + h + (mode === "repartie" ? 62 : 82), `L = ${fr(I.L)} m`, y0 + h + 18);
    $("elev").innerHTML = SVG(W, H, s, "Élévation du profilé, de ses appuis et de ses charges") + `<div class="legende"><span><i style="border:0;border-top:3px solid #7a4100;height:0"></i>${t("legende." + C.tenue)}</span></div>`;
    return { z: $("elev"), X, y2: y0 + h, W };
  }
  function coupe(I, r) { const d = dessinProfil(r.S, E); $("coupe").innerHTML = SVG(d.W, d.H, d.s, "Section du profilé") + `<div class="legende"><span>${t("vues.coupe.nom", { n: nomProfil(t, E), f: fr(I.fy, 0), m: fr(r.S.g / 9.81 * 1000, 1) })}</span></div>`; }
  function grandeurs(I, r) {
    const S = r.S, v = k => t("vues.grandeurs." + k), n = (k, f, x) => `<tr><td>${v(k)}<div class="num">${f}</div></td><td>${x}</td></tr>`, e = (x, p, u, d = 0) => `${fr(x * 10 ** p, d)} ${u}`;
    $("grandeurs").innerHTML = `<div class="deux"><div><table class="grandeurs"><tr><th>${v("section")}</th><th></th></tr>${n("A", "A", e(S.A, 4, "cm²", 1))}${n("Iy", "I<sub>y</sub>", e(S.Iy, 8, "cm⁴"))}${n("Wel", "W<sub>el,y</sub>", e(S.Wel, 6, "cm³"))}${n("Wpl", "W<sub>pl,y</sub>", e(S.Wpl, 6, "cm³"))}${n("Av", "A<sub>v</sub>", e(S.Av, 4, "cm²", 1))}</table></div><div><table class="grandeurs"><tr><th>${v("stabilite")}</th><th></th></tr>${n("classe", `c/t : ${fr(r.C.cs, 1)} ; ${fr(r.C.ca, 1)}`, r.C.classe)}${n("Iz", "I<sub>z</sub>", e(S.Iz, 8, "cm⁴"))}${n("It", "I<sub>t</sub>", e(S.It, 8, "cm⁴", 1))}${n("Iw", "I<sub>w</sub>", e(S.Iw, 9, "10³ cm⁶"))}${n("chi", "χ<sub>LT</sub>", fr(r.D.chi))}</table></div></div>`;
  }
  function choix(I) {
    const v = (k, o) => t("vues.choix." + k, o), masse = r => fr(r.S.g / 9.81 * 1000, 0), ici = verifier(I), Z = proposer(I, catalogue, tf => limite(C.nuance, tf, E.fy)), m = Math.max(...ici.V.map(x => x.taux));
    $("choix").innerHTML = `<table class="grandeurs"><tr>${["serie", "profil", "masse", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr><tr><td><b>${v("releve")}</b></td><td><b>${nomProfil(t, E)}</b></td><td>${masse(ici)} kg/m</td><td class="${classe(m) === "non" ? "nok" : "ok"}">${pct(m)}</td></tr>${Z.map(z => `<tr><td>${z.serie}</td>${z.p ? `<td>${z.p.nom}</td><td>${fr(z.m, 0)} kg/m</td><td class="ok">${pct(z.taux)}</td>` : `<td colspan="3">${v("aucun")}</td>`}</tr>`).join("")}</table><p class="aide">${v("note")}</p>`;
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v), f0 = v => fr(v, 0), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), P = r.pieds.length, cl = r.C.classe, S = r.S;
    h3(c("t1"));
    li("poids", "γ A", `77,0 kN/m³ × ${fr(S.A * 1e4, 1)} cm²`, `${f2(S.g)} kN/m`);
    li("moment", P ? "M<sub>Ed</sub>, avec 1,35 g + 1,5 q et 1,5 Q" : "M<sub>Ed</sub> = (1,35 g + 1,5 q) L² / 8", P ? `${f1(r.elu.u)} kN/m sur ${f2(I.L)} m, et ${r.pieds.map(x => `${f1(r.F)} kN à ${f2(x)} m`).join(", ")}` : `${f1(r.elu.u)} × ${f2(I.L)}² / 8`, `${f1(r.MEd)} kN·m`);
    li("tranchant", "V<sub>Ed</sub>, à l'appui le plus chargé", "", `${f1(r.VEd)} kN`);
    h3(c("t2"));
    li("epsilon", "ε = √(235 / f<sub>y</sub>)", `f<sub>y</sub> = ${f0(I.fy)} MPa (tableau 3.1)`, f2(r.C.e));
    li("semelle", "c / t<sub>f</sub> ≤ 9 ε ; 10 ε ; 14 ε", `${f1(r.C.cs)} pour ${[9, 10, 14].map(x => f1(x * r.C.e)).join(" ; ")}`, `${c("classe")} ${r.C.semelle}`);
    li("ame", "c / t<sub>w</sub> ≤ 72 ε ; 83 ε ; 124 ε", `${f1(r.C.ca)} pour ${[72, 83, 124].map(x => f1(x * r.C.e)).join(" ; ")}`, `${c("classe")} ${r.C.ame}`);
    h3(c("t3"));
    li("flexion_resistante", `M<sub>c,Rd</sub> = W<sub>${cl < 3 ? "pl" : "el"},y</sub> f<sub>y</sub> / γ<sub>M0</sub>`, `${f0((cl < 3 ? S.Wpl : S.Wel) * 1e6)} cm³ × ${f0(I.fy)} MPa`, `${f1(r.Mc)} kN·m`);
    li("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", `${f1(r.V[0].a)} / ${f1(r.MRd)}`, tx("M"));
    li("tranchant_resistant", "V<sub>pl,Rd</sub> = A<sub>v</sub> f<sub>y</sub> / (√3 γ<sub>M0</sub>)", `${f1(S.Av * 1e4)} cm² × ${f0(I.fy)} MPa / √3`, `${f1(r.Vpl)} kN`);
    li("effort_tranchant", "V<sub>Ed</sub> / V<sub>pl,Rd</sub>", `${f1(r.VEd)} / ${f1(r.Vpl)}`, tx("V"));
    h3(c("t4"));
    if (r.D.Mcr === Infinity) li("tenue", "χ<sub>LT</sub> = 1", "", "1,00");
    else {
      li("critique", C.tenue === "points" && I.Lc < I.L ? "M<sub>cr</sub>, sur L<sub>c</sub>, moment uniforme" : "M<sub>cr</sub>, par l'énergie, charge en haut du profilé", `longueur ${f2(C.tenue === "points" ? Math.min(I.Lc, I.L) : I.L)} m`, `${f1(r.D.Mcr)} kN·m`);
      li("elancement", "λ<sub>LT</sub> = √(W<sub>y</sub> f<sub>y</sub> / M<sub>cr</sub>)", `√(${f1(r.Mc)} / ${f1(r.D.Mcr)})`, f2(r.D.lambda));
      li("reduction", "χ<sub>LT</sub> = 1 / (Φ + √(Φ² − λ²)) (6.56)", `α<sub>LT</sub> = ${f2(r.D.al)} ; Φ = ${f2(r.D.phi)}`, f2(r.D.chi));
    }
    li("deversement", "M<sub>Ed</sub> / (χ<sub>LT</sub> M<sub>c,Rd</sub>)", `${f1(r.MEd)} / ${f1(r.MbRd)}`, tx("D"));
    h3(c("t5"));
    const ame = (n, a, id, F) => li(n, "F<sub>Ed</sub> / (χ<sub>F</sub> l<sub>y</sub> t<sub>w</sub> f<sub>y</sub> / γ<sub>M1</sub>)", `l<sub>y</sub> = ${f0(a.ly * 1000)} mm ; λ<sub>F</sub> = ${f2(a.lambda)} ; χ<sub>F</sub> = ${f2(a.chi)} ; ${f1(F)} / ${f1(a.FRd)} kN`, tx(id));
    ame("appui", r.B, "R", r.VEd); if (r.W) { ame("pied", r.W, "W", r.F); li("interaction", "(η<sub>2</sub> + 0,8 η<sub>1</sub>) / 1,4 (EN 1993-1-5, 7.2)", `(${f2(r.F / r.W.FRd)} + 0,8 × ${f2(r.n1)}) / 1,4`, tx("I")); }
    h3(c("t6"));
    li("rigidite", "E I<sub>y</sub>", `${f0(MODULE)} MPa × ${f0(S.Iy * 1e8)} cm⁴`, `${f0(MODULE * 1000 * S.Iy)} kN·m²`);
    li("totale", `L / ${f0(I.lT)}`, `${f1(r.max)} / ${f1(r.limT)} mm`, tx("F")); li("ajoutee", `L / ${f0(I.lA)}`, `${f1(r.ajout)} / ${f1(r.limA)} mm`, tx("A"));
    derouleUsage(t, { h3, li }, r.V, I.chariot, I.Qk); $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "pied", "machine"], visible: { repartie: ["g", "q"], pied: ["g", "q", "Q", "plat", "x"], machine: ["g", "q", "Q", "plat", "x", "c"] },
    choix: { chariot: CHARIOT, pneus: PNEUS, nuance: ["S235", "S275", "S355", "autre"], tenue: ["libre", "points", "continue"] }, plies: ["etat", "fleches", "usage"], communs: { Qk: "Qk", Q: "Q", plat: "plat" }, genres: { essieu: "charge", Qk: "charge", L: "portee", g: "charge", q: "charge", Q: "charge" },
    caches: (E, m, C) => [...cachesUsage(C, m, ["repartie"]), ...(C.nuance === "autre" ? [] : ["fy"]), ...(C.tenue === "points" ? [] : ["Lc"])],
    aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "pneus", PNEUS)}`, geometrie: listeProfils(t), appuis: liste(t, "tenue", ["libre", "points", "continue"]) }, branche({ poser }) { brancherProfils($, poser, recalculer); },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = fauxProfil(E) || mode === "machine" && I.c >= I.L; I.x = borne(I.x, demi(I), I.L - demi(I)); [E, mode] = g; if (non) return null; const r = verifier(I, 1, { n: 120 }); return r.C.classe > 3 ? null : r.V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    // Renfort : tenir la semelle comprimée du même profilé, ou le remplacer par un profilé neuf, sans rouille
    renforts(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), nuance = C.nuance, fy = E.fy, nom = nomProfil(t, E); I.x = borne(I.x, demi(I), I.L - demi(I));
      const voir = J => { const r = verifier(J, 1, { n: 120 }); return r.C.classe > 3 ? null : r.V.some(v => v.taux > 1) ? r.V : verifier(J).V; }, juger = p => voir({ ...I, P: p.P, pe: 0, fy: limite(nuance, p.tf / 1000, fy) }), dire = p => ({ nom: p.nom, detail: t("chercher.masses", { m: fr(p.m, 0), t: fr(p.m * I.L, 0) }), poids: p.m, E: { ...cotesDe(p), pe: 0, fm: 0 }, C: {} });
      return { cles: ["h", "b", "tw", "tf", "r", "pe", "fm", "tenue"], essais: [...(C.tenue === "continue" ? [] : [premier([0], () => voir({ ...I, tenue: "continue" }), () => ({ nom, detail: t("chercher.tenue"), poids: 0, E: {}, C: { tenue: "continue" } }), t("chercher.meme_profile"))]), ...parSerie().map(s => premier(s.liste, juger, dire, s.serie))] };
    },
    calculer(E_, mode_) {
      E = E_; mode = mode_; suivreProfil($, E); const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      if (mode !== "repartie") { const x = borne(I.x, demi(I), I.L - demi(I)); si(Math.abs(x - I.x) > 1e-6, "ramenee"); I.x = x; }
      const r = verifier(I); if (r.C.classe > 3) return { bloque: [t("alertes.classe4")] };
      const ame = r.V.some(v => /^[RWI]$/.test(v.id) && v.taux > 1); si(r.C.classe === 3, "classe3"); si(C.tenue === "libre" && r.D.chi < .8, "deverse", { p: fr((1 - r.D.chi) * 100, 0) }); si(C.tenue === "continue", "tenue"); si(E.pe > 0, "rouille", { p: fr(E.pe, 1) }); si(ame, "raidisseur"); avis.push(...avisEtat(t, E, [], r.max));
      const regle = elevation(I, r); situer(I, r); coupe(I, r); grandeurs(I, r); choix(I); deroule(I, r);
      const M = diagM(I.L, r.elu), V = diagV(I.L, r.elu); $("tgP").textContent = t("vues.efforts.poutre", { L: fr(I.L) }); $("gP").innerHTML = trace(I.L, M, V, r.w, Math.min(r.MRd, r.MbRd), r.Vpl, r.limT, "kN·m", "kN"); lire($("gP"), I.L, M, V, r.w, "kN·m", "kN", regle);
      const resume = [["profil", `${nomProfil(t, E)}, ${fr(I.fy, 0)} MPa`], elancement(t, E.L, E.h / 1000, nomProfil(t, E).startsWith("HE") ? "he" : "ipe"), ["moment", `${fr(r.MEd, 1)} / ${fr(r.MbRd, 1)} kN·m`, r.MEd > r.MbRd ? "non" : ""], ["tranchant", `${fr(r.VEd, 1)} / ${fr(r.Vpl, 1)} kN`, r.VEd > r.Vpl ? "non" : ""], ["fleche", `${fr(r.max, 1)} / ${fr(r.limT, 1)} mm`, r.max > r.limT ? "non" : ""]];
      return { V: r.V, resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: mode === "repartie" ? 1 : 0, lieu: mode !== "repartie", depart: { x: I.x - demi(I) }, glisser: (E, d, dx) => { E.x = borne(pas5(d.x + dx / ech), 0, E.L - 2 * demi(I)); } };
    },
  };
};
