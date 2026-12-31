// longrine.js — onglet « Longrine de répartition » : profilés posés en travers d'un plancher à poutrelles, sous les pieds d'une machine. Textes : textes/12-longrine.md ; valeurs du fabricant : src/donnees.json.
import { diagV, maxi } from "./moteur.js";
import { verifier, admissible, selonLongueur } from "./moteur-longrine.js";
import { verifier as sansLongrine } from "./moteur-poutrelles.js";
import { E as MODULE, limite, proprietes } from "./moteur-acier.js";
import { fr, pct, classe, T, LG, RC, SVG, fleches, coteH, coteV, trace, lire, tableau, borne, pas5, liste, avisEtat, brisee } from "./commun.js";
import { champs as cPoutrelles, CLES } from "./poutrelles.js";
import { champsProfil, listeProfils, brancherProfils, suivreProfil, nomProfil, profilDe, fauxProfil, parSerie, cotesDe, COTES } from "./acier.js";
import { premier } from "./recherche.js";
import profile, { champs as cProfile } from "./profile.js";
import donneesSite from "../donnees.json";

const { dta } = donneesSite;
export const champs = {
  longrine: [["Lr", "m", 6.6, .6, 15], ...champsProfil],
  plancher: cPoutrelles.plancher, fabricant: cPoutrelles.fabricant,
  charge: [["q", "kN/m²", 0, 0, 60], ["Q", "kN", 20, 0, 500], ["plat", "cm", 20, 5, 100], ["a", "m", 1, .1, 8], ["c", "m", 1.6, .1, 12], ["y", "m", 2.5, 0, 9], ["psi2", "", .8, 0, 1]],
};
export default ({ $, t, C, recalculer }) => {
  let E, mode, ech = 1; const VERT = 'style="fill:#2b6cb0" font-weight="700"';
  const donnees = () => ({ mode, L: E.L, chi: E.chi / 100, ht: E.ht / 100, hf: E.hf / 100, Pm: E.Pm, grev: E.grev, fck: E.fck, age: E.age, MRdu: E.MRdu, Mfic: E.Mfic, Mfiqp: E.Mfiqp, I: E.I * 1e-8, Vwu: E.Vwu, Vcu: E.Vcu, Vpu: E.Vpu, ...profilDe(E, C), Lr: E.Lr, Q: E.Q, q: E.q, plat: E.plat / 100, a: E.a, c: E.c, y: E.y, psi2: E.psi2 });
  const demi = I => mode === "machine" ? I.a / 2 : 0, erreurs = I => [...(fauxProfil(E) ? ["cotes"] : []), ...(I.hf >= I.ht ? ["hauteur"] : []), ...(2 * demi(I) >= I.L ? ["ecart"] : []), ...(mode !== "pied" && I.c > I.Lr ? ["pieds"] : []), ...(I.Lr < 2 * I.chi ? ["courte"] : [])];
  const nue = I => { const r = sansLongrine({ ...I, mode: mode === "machine" ? "machine" : "pied", As: 0, dt: .02 }, 1, { pas: 360 }), m = mode === "paire" && I.c < I.chi ? 2 : 1; return m === 2 ? null : maxi(r.V.filter(v => v.id !== "T").map(v => v.taux)); };
  function plan(I, r) {
    const nv = r.nervures, W = 760, B = I.Lr + 2 * I.chi, k = Math.min(520 / I.L, 420 / B), x0 = (W - I.L * k) / 2 + 20, y0 = 40, X = x => x0 + x * k, Y = z => y0 + (z + I.chi) * k, H = y0 + B * k + 58, mur = 16, R = nv.map((_, j) => maxi(r.G.R.map(l => l[j]))), m = Math.max(...R, 1e-9), bl = Math.max(5, r.S.b * k); ech = k;
    let s = RC(X(0), y0, I.L * k, B * k, 'fill="#fff" stroke="#b7c0c9" stroke-dasharray="5 4"');
    const toutes = [nv[0] - I.chi, ...nv, nv.at(-1) + I.chi].filter(z => z > -I.chi && z < I.Lr + I.chi);
    for (const z of toutes) { const j = nv.indexOf(z), p = j < 0 ? 0 : Math.max(0, R[j]) / m; s += RC(X(0), Y(z) - 3.5, I.L * k, 7, `fill="#cfd5dc" stroke="#16202a" stroke-width=".7"`) + (p > .01 ? RC(X(0), Y(z) - 3.5, I.L * k, 7, `fill="#2b6cb0" fill-opacity="${(.15 + .8 * p).toFixed(2)}"`) : ""); }
    for (const x of [X(0) - mur, X(I.L)]) s += RC(x, y0 - 4, mur, B * k + 8, 'fill="#8a95a0" stroke="#16202a"');
    s += "<g data-charge>"; for (const x of r.files) { s += RC(X(x) - bl / 2 - 14, Y(0), bl + 28, I.Lr * k, 'fill="#fff" fill-opacity="0"') + RC(X(x) - bl / 2, Y(0), bl, I.Lr * k, 'fill="#a9c3db" fill-opacity=".9" stroke="#16202a" stroke-width="1.2"') + LG(X(x), Y(0), X(x), Y(I.Lr), 'stroke-width=".8" stroke-dasharray="10 3 2 3"'); for (const [, z] of r.pieds) { const c = Math.max(7, I.plat * k); s += RC(X(x) - c / 2, Y(z) - c / 2, c, c, 'fill="#2b6cb0"'); } } s += "</g>";
    const [Q, z0] = r.pieds[0]; s += `<text x="${X(r.files.at(-1)) + bl / 2 + 8}" y="${Y(z0) + 5}" font-size="14" font-weight="700" fill="#1f4e79" stroke="#fff" stroke-width="4" paint-order="stroke">${fr(Q, 0)} kN</text>`;
    if (r.files.length > 1) s += coteH(X(r.files[0]), X(r.files[1]), y0 - 12, fr(I.a)); 
    s += coteH(X(0), X(I.L), Y(I.Lr + I.chi) + 40, `L = ${fr(I.L)} m`, Y(I.Lr + I.chi) + 10) + coteV(Y(0), Y(I.Lr), X(0) - 34, `${fr(I.Lr)} m`, X(0) - mur);
    $("plan").innerHTML = SVG(W, H, s, "Plan des poutrelles, des longrines et des pieds"); $("aidePlan").textContent = t("vues.plan.glisser");
    $("legPlan").innerHTML = `<span><i style="background:#8a95a0;border-color:#16202a"></i>${t("legende.mur")}</span><span><i style="background:#2b6cb0"></i>${t("legende.poutrelle")}</span><span><i style="background:#a9c3db;border-color:#16202a"></i>${t("legende.longrine")}</span>`;
  }
  function coupe(I, r) {
    const f = r.G.R.reduce((a, l, i) => l[r.j] > r.G.R[a][r.j] ? i : a, 0), R = r.G.R[f], nv = r.nervures, W = 760, k = 620 / I.Lr, x0 = 70, X = x => x0 + x * k, h = Math.min(46, Math.max(18, r.S.h * k)), y0 = 78, m = Math.max(...R), y1 = y0 + h, H = y1 + 176, tf = Math.max(2.5, h * r.S.tf / r.S.h), he = 34, serre = I.chi * k < 40;
    let s = RC(X(0) - 30, y1, I.Lr * k + 60, 9, 'fill="#e8ebee" stroke="#16202a"') + brisee(X(0) - 30, y1 - 8, y1 + he + 6) + brisee(X(I.Lr) + 30, y1 - 8, y1 + he + 6);
    // Longrine vue de côté, non coupée : teintes voisines de l'acier, mais absentes des matières de plan.js, donc sans hachures dans la note
    s += RC(X(0), y0, I.Lr * k, h, 'fill="#cfe1eb" stroke="#16202a" stroke-width="1.4"') + RC(X(0), y0, I.Lr * k, tf, 'fill="#9fc6d9" stroke="#16202a" stroke-width=".8"') + RC(X(0), y1 - tf, I.Lr * k, tf, 'fill="#9fc6d9" stroke="#16202a" stroke-width=".8"');
    for (const [, z] of r.pieds) s += RC(X(z) - I.plat * k / 2, y0 - 4, I.plat * k, 4, 'fill="#2b6cb0"'); s += fleches(X, r.pieds.map(p => p[1]), y0 - 4, 34, r.pieds[0][0]);
    nv.forEach((z, j) => { const l = Math.max(0, R[j]) / m * 62, x = X(z), fort = j === r.j; s += `<path d="M${x - 8} ${y1 + he}h16v-7h-5v-18h-6v18h-5z" fill="${fort ? "#2b6cb0" : "#cfd5dc"}" stroke="#16202a"/>` + (R[j] > 1e-6 ? `<path d="M${x} ${y1 + he + 8 + l}V${y1 + he + 6}m-4 7l4 -7l4 7" fill="none" stroke="#2b6cb0" stroke-width="2.2"/>` + (!serre || j % 2 === r.j % 2 ? T(x, y1 + he + 24 + l, fr(R[j], 1), `text-anchor="middle" ${VERT}`) : "") : T(x, y1 + he + 22, "0", 'text-anchor="middle" style="fill:var(--discret)"')); });
    if (nv.length > 1) s += coteH(X(nv[0]), X(nv[1]), H - 14, fr(E.chi, 1), H - 26);
    $("coupe").innerHTML = SVG(W, H, s, "Longrine posée sur les poutrelles et réaction de chacune") + `<div class="legende"><span>${t("vues.coupe.partage", { n: r.contact, r: fr(maxi(R), 1), p: fr(100 * maxi(R) / R.reduce((a, b) => a + b, 0), 0), d: t(r.dec ? "vues.coupe.entre" : "vues.coupe.dessus") })}</span></div>`;
  }
  function longueurs(I) {
    const v = (k, o) => t("vues.longueurs." + k, o), mini = Math.max(2 * I.chi, mode === "pied" ? 0 : I.c), l = [...new Set([mini, ...Array.from({ length: 7 }, (_, i) => mini + (12 - mini) * (i + 1) / 7)].map(x => Math.ceil(x * 10 - 1e-6) / 10).concat(I.Lr))].sort((a, b) => a - b), Z = selonLongueur(I, l).filter(z => z.taux != null), W = 760, m = Math.max(1.3, ...Z.map(z => z.taux)), h = 200, y0 = 50, x0 = 60, pas = 660 / Z.length, Y = x => y0 + h - h * x / m, ok = Z.find(z => z.taux <= 1);
    let s = ""; Z.forEach((z, i) => { const x = x0 + i * pas, ici = z.Lr === I.Lr; s += RC(x + 6, Y(z.taux), pas - 12, y0 + h - Y(z.taux), `fill="${z.taux > 1 ? "#a32020" : "#1c6b45"}" fill-opacity="${ici ? .95 : .55}"`) + T(x + pas / 2, Y(z.taux) - 6, fr(z.taux), 'text-anchor="middle"') + T(x + pas / 2, y0 + h + 17, `${fr(z.Lr, 1)} m`, `text-anchor="middle"${ici ? ' font-weight="700"' : ""}`) + T(x + pas / 2, y0 + h + 34, z.n, 'text-anchor="middle" style="fill:var(--discret)"'); });
    s += LG(x0, y0 + h, x0 + 660, y0 + h) + LG(x0, Y(1), x0 + 660, Y(1), 'stroke-width="1.4" stroke-dasharray="7 4"') + T(x0 - 6, Y(1) + 4, "1", 'text-anchor="end"') + T(x0, 14, v("axe"), 'font-weight="700"') + T(x0 + 330, y0 + h + 54, v("lignes"), 'text-anchor="middle"');
    $("longueurs").innerHTML = SVG(W, y0 + h + 62, s, "Taux de la poutrelle la plus chargée selon la longueur des longrines") + `<p class="aide">${ok ? v("suffit", { l: fr(ok.Lr, 1) }) : v("aucune")}</p>`;
  }
  function deroule(I, r, seul) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v), f0 = v => fr(v, 0), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), S = r.S, P = cas => `${f2(cas.u)} kN/m sur ${f2(I.L)} m, et ${cas.P.map(([p, x]) => `${f1(p)} kN à ${f2(x)} m`).join(", ")}`, y = r.files[0], b = I.L - y, EIp = r.Ecm * 1000 * I.I, k1 = 3 * EIp * I.L / (y * b) ** 2;
    h3(c("t1"));
    li("raideur", "k = 3 E<sub>cm</sub> I L / (y² (L − y)²)", `3 × ${f0(EIp)} kN·m² × ${f2(I.L)} / (${f2(y)}² × ${f2(b)}²)`, `${f0(k1)} kN/m`);
    li("rigidite", "E I<sub>y</sub>", `${f0(MODULE)} MPa × ${f0(S.Iy * 1e8)} cm⁴`, `${f0(MODULE * 1000 * S.Iy)} kN·m²`);
    li("poids", "γ A", `77,0 kN/m³ × ${f1(S.A * 1e4)} cm²`, `${f2(S.g)} kN/m`);
    h3(c("t2"));
    li("equilibre", "Σ R = pieds + poids de la longrine", `${r.pieds.map(p => f1(p[0])).join(" + ")} + ${f2(S.g)} × ${f2(I.Lr)}`, `${f1(r.G.R[0].reduce((a, b) => a + b, 0))} kN`);
    li("reaction", "R<sub>max</sub>, poutre sur appuis élastiques, sans soulèvement", c(r.dec ? "entre" : "dessus"), `${r.R.map(f1).join(" ; ")} kN`);
    h3(c("t3"));
    li("moment", "M<sub>Ed</sub> / M<sub>Rd,u</sub>, avec 1,35 g et 1,5 R", `${P(r.elu)} : ${f1(r.MEd)} / ${f2(I.MRdu)} kN·m`, tx("M"));
    li("tranchant", "V<sub>Ed</sub> / min(V<sub>wu</sub> ; V<sub>cu</sub> ; V<sub>pu</sub>)", `${f1(r.VEd)} / ${f2(r.VRd)} kN`, tx("V"));
    li("entiere", "M<sub>ser</sub> / M<sub>fi,c</sub>", `${f1(r.Mser)} / ${f2(I.Mfic)} kN·m`, tx("S")); li("longue", "M<sub>qp</sub> / M<sub>fi,qp</sub>, machine comptée entière", `${f1(r.Mqp)} / ${f2(I.Mfiqp)} kN·m`, tx("P"));
    li("retrait", "ε<sub>reste</sub> χ h<sub>f</sub> e / I, puis L² / 8", `${fr(r.ret.eps * 1000, 3)} ‰ ; e = ${f1(r.ret.e * 100)} cm`, `${fr(r.ret.w, 2)} mm`);
    li("fleche", "sous R, ψ<sub>2</sub> q et le retrait à venir, module E<sub>cm</sub> / (1 + φ) ; limite L / 500", `φ = ${f2(r.phi)} ; ${f1(r.wmax)} / ${f1(r.lim)} mm`, tx("F"));
    if (seul != null) li("sans", "un pied entier par poutrelle", "", pct(seul));
    h3(c("t4"));
    li("flexion", "1,5 M / (χ<sub>LT</sub> W f<sub>y</sub> / γ<sub>M0</sub>)", `classe ${r.C.classe} ; χ<sub>LT</sub> = ${f2(r.red.chi)} ; ${f1(r.ML)} / ${f1(r.red.chi * r.Mc)} kN·m`, tx("H"));
    li("cisaillement", "1,5 V / (A<sub>v</sub> f<sub>y</sub> / (√3 γ<sub>M0</sub>))", `${f1(r.VL)} / ${f1(r.Vpl)} kN`, tx("C"));
    li("ame", "1,5 Q / (χ<sub>F</sub> l<sub>y</sub> t<sub>w</sub> f<sub>y</sub> / γ<sub>M1</sub>)", `l<sub>y</sub> = ${f0(r.W.ly * 1000)} mm ; χ<sub>F</sub> = ${f2(r.W.chi)} ; ${f1(1.5 * r.Q)} / ${f1(r.W.FRd)} kN`, tx("W"));
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["machine", "paire", "pied"], visible: { machine: ["q", "Q", "plat", "a", "c", "y", "psi2"], paire: ["q", "Q", "plat", "c", "y", "psi2"], pied: ["q", "Q", "plat", "y", "psi2"] },
    choix: { montage: ["connu", "inconnue"], talon: ["sain", "abime"], nuance: ["S235", "S275", "S355", "autre"] }, caches: (E, m, C) => C.nuance === "autre" ? [] : ["fy"],
    communs: { fck: "fck", q: "q", Q: "Q", plat: "plat", psi2: "psi2" }, genres: { L: "portee_courte", grev: "leger", fck: "beton", Q: "charge", q: "charge" },
    aides: { longrine: listeProfils(t), plancher: liste(t, "talon", ["sain", "abime"]), fabricant: `<select data-id="montage" aria-label="${t("choix.titre")}">${dta.map((m, i) => `<option value="${i}">KP1 ${m.nom}, ${t("choix.montage")} ${m.montage}</option>`).join("")}<option value="autre">${t("choix.autre")}</option><option value="inconnue">${t("choix.inconnue")}</option></select>` },
    branche({ poser }) { brancherProfils($, poser, recalculer); $("montage").onchange = ev => { const m = dta[ev.target.value]; C.montage = ev.target.value === "inconnue" ? "inconnue" : "connu"; if (m) poser(Object.fromEntries(CLES.map(k => [k, m[k]]))); recalculer(); }; },
    evaluer(E_, mode_) { if (C.montage === "inconnue" || C.talon === "abime") return null; const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs(I).length; I.y = borne(I.y, demi(I) + .05, I.L - demi(I) - .05); [E, mode] = g; if (non) return null; const r = verifier(I, 1, { pas: 120 }); return !r || r.C.classe > 3 ? null : r.V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    // Profilés posés de mur à mur, le long des poutrelles, sans toucher le plancher : la recherche de la page Poutre en profilé, avec les mêmes pieds. Le plancher doit encore porter sa charge répartie
    // Renfort : autre profilé, autre longueur, ou les deux ; la longueur va jusqu'à 12 m, comme le graphique des longueurs
    renforts(E_, mode_) {
      E = E_; mode = mode_; const I = donnees(), n = mode === "machine" ? 2 : 1, ici = E.Lr, nuance = C.nuance, fy = E.fy, mini = Math.max(2 * I.chi, mode === "pied" ? 0 : I.c); I.y = borne(I.y, demi(I) + .05, I.L - demi(I) - .05);
      const longueurs = [...new Set([ici, ...Array.from({ length: 41 }, (_, i) => Math.ceil((mini + .3 * i) * 10 - 1e-6) / 10)])].filter(l => l >= mini && l <= Math.max(12, ici)).sort((a, b) => a - b), S = parSerie(), tous = S.flatMap(s => s.liste);
      const juger = ({ p, Lr, pe = 0 }) => { const J = { ...I, P: p.P, pe: pe / 1000, fy: limite(nuance, p.tf / 1000, fy), Lr }, r = verifier(J, 1, { pas: 120 }); if (!r || r.C.classe > 3) return null; return maxi(r.V.map(v => v.taux)) > 1 ? r.V : verifier(J).V; };
      const dire = ({ p, Lr, pe = 0 }) => ({ nom: `${n > 1 ? "2 " : ""}${p.nom}, ${fr(Lr, 1)} m`, detail: t("chercher.masses", { m: fr(p.m, 0), t: fr(p.m * Lr, 0) }), poids: n * p.m * Lr, E: { ...cotesDe(p), Lr, pe }, C: {} });
      const croiser = (l, L) => l.flatMap(p => L.map(Lr => ({ p, Lr }))).sort((a, b) => a.p.m * a.Lr - b.p.m * b.Lr), meme = { ...Object.fromEntries(COTES.map(k => [k, E[k]])), nom: nomProfil(t, E), P: I.P, m: proprietes(I.P, I.pe).g / 9.81 * 1000 }, pe = E.pe;
      const sol = maxi(sansLongrine({ ...I, Q: 1e-6, mode: "pied", As: 0, dt: .02 }, 1, { pas: 360 }).V.filter(v => v.id !== "T").map(v => v.taux)), CP = { chariot: "non", pneus: "pneus", nuance, tenue: "libre" }, mP = mode === "machine" ? "machine" : "pied", nP = mode === "pied" ? 1 : 2, P = profile({ $: () => null, t: (k, v) => /^(chercher|profils)\./.test(k) ? t(k, v) : k, C: CP, recalculer() {} });
      const EP = { ...Object.fromEntries(Object.values(cProfile).flat().map(c => [c[0], c[2]])), L: I.L, g: 0, q: 0, Q: I.Q, plat: E.plat, x: I.y - demi(I), c: mode === "machine" ? I.a : 1, fy };
      function* mur(g) { let s; for (;;) { const r = g.next(); if (r.done) { s = r.value; break; } yield; } return !s || s.rien ? null : { ...s, serie: t("chercher.mur"), nom: `${nP > 1 ? "2 " : ""}${s.nom}, ${t("chercher.mur_nom")}`, poids: nP * s.poids * I.L, E: {}, C: {}, vers: { page: "profile", mode: mP, E: { ...EP, ...s.E }, C: CP } }; }
      const bouge = Array.from({ length: Math.ceil(I.L / .05) }, (_, i) => i + 1).flatMap(i => [I.y - .05 * i, I.y + .05 * i]).filter(y => y >= demi(I) + .05 && y <= I.L - demi(I) - .05).map(y => Math.round(y * 100) / 100), deplacer = premier(bouge, y => { const J = { ...I, y }, r = verifier(J, 1, { pas: 120 }); return !r || r.C.classe > 3 ? null : r.V.some(v => v.taux > 1) ? r.V : verifier(J).V; }, y => ({ nom: t("chercher.deplacer", { y: fr(y) }), detail: t("chercher.deplacer_detail", { d: fr(Math.abs(y - I.y)) }), poids: 0, E: { y }, C: {} }), t("chercher.meme_profile"));
      return { cles: ["h", "b", "tw", "tf", "r", "pe", "Lr", "y"], essais: [deplacer, ...(sol <= 1 && I.Q > 0 && EP.x >= 0 ? P.renforts(EP, mP).essais.slice(1).map(mur) : []), premier(longueurs.filter(l => l > ici).map(Lr => ({ p: meme, Lr, pe })), juger, dire, t("chercher.meme_profile")), premier(croiser(tous, [ici]), juger, dire, t("chercher.meme_longueur")), ...S.map(s => premier(croiser(s.liste, longueurs), juger, dire, s.serie))] };
    },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const memes = dta.findIndex(m => CLES.every(k => Math.abs(m[k] - E[k]) < 1e-9)), choix = C.montage === "inconnue" ? "inconnue" : memes < 0 ? "autre" : String(memes); $("montage").value = choix; suivreProfil($, E);
      if (C.talon === "abime") return { bloque: t("talon_abime") }; if (choix === "inconnue") return { bloque: t("inconnue") };
      const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l.map(k => t("alertes." + k)) };
      const y = borne(I.y, demi(I) + .05, I.L - demi(I) - .05); si(Math.abs(y - I.y) > 1e-6, "ramenee"); I.y = y;
      const r = verifier(I); if (!r) return { bloque: [t("alertes.courte")] }; if (r.C.classe > 3) return { bloque: [t("alertes.classe4")] };
      const seul = nue(I), tp = maxi(r.V.filter(v => v.ou === "poutrelle").map(v => v.taux)); si(r.Mser > I.Mfic || r.Mqp > I.Mfiqp, "fissure"); si(r.contact < r.nervures.length, "souleve", { n: r.contact, m: r.nervures.length }); si(tp > 1, "mur"); si(E.pe > 0, "rouille", { p: fr(E.pe, 1) }); si(true, "calage"); avis.push(...avisEtat(t, E, [], r.wmax));
      plan(I, r); coupe(I, r); longueurs(I); deroule(I, r, seul);
      const V = diagV(I.L, r.elu); $("tgP").textContent = t("vues.efforts.poutrelle", { L: fr(I.L) }); $("gP").innerHTML = trace(I.L, r.M, V.filter((_, i) => i % 3 === 0), r.w.filter((_, i) => i % 3 === 0), I.MRdu, r.VRd, r.lim, "kN·m", "kN"); lire($("gP"), I.L, r.M, V.filter((_, i) => i % 3 === 0), r.w.filter((_, i) => i % 3 === 0), "kN·m", "kN");
      const resume = [["longrine", `${nomProfil(t, E)}, ${fr(I.Lr, 1)} m`], ["reaction", `${fr(maxi(r.R), 1)} kN`], ["avec", pct(tp), classe(tp) === "non" ? "non" : ""], ...(seul == null ? [] : [["sans", pct(seul), seul > 1 ? "non" : ""]]), ["moment", `${fr(r.ML, 1)} / ${fr(r.red.chi * r.Mc, 0)} kN·m`]];
      return { V: r.V, interne: [["reactions", r.G.R[0].reduce((a, b) => a + b, 0), r.pieds.reduce((a, p) => a + p[0], 0) + r.S.g * I.Lr, "kN"]], groupes: ["poutrelle", "longrine"], resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: 1, lieu: true, depart: { y: I.y }, glisser: (E, d, dx) => { E.y = borne(pas5(d.y + dx / ech), demi(I) + .05, E.L - demi(I) - .05); } };
    },
  };
};
