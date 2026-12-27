// descente.js — onglet « Descente de charges » : reprend les autres onglets, additionne ce qui descend et cherche le maillon faible. Textes : textes/9-descente.md.
import { issue } from "./moteur.js";
import { surPoteau, surMur, versMur, niveaux } from "./moteur-ouvrage.js";
import { fr, pct, T, LG, RC, SVG, tableau, liste, classe } from "./commun.js";
import { lire, maj } from "./releve.js";
import { etatDe, sansPage } from "./onglet.js";
import { borne } from "./commun.js";

export const champs = {
  niveaux: [["n", "nb", 1, 1, 20], ["cont", "", 1, 1, 1.25]],
  toiture: [["gt", "kN/m²", 0, 0, 20], ["qt", "kN/m²", 0, 0, 20], ["plus", "kN", 0, 0, 20000, 1], ["plusm", "kN/m", 0, 0, 2000, 1], ["p0q", "", .7, 0, 1], ["p0n", "", .5, 0, 1]],
  mur: [["hm", "m", 2.9, .5, 12], ["gm", "kN/m²", 3, .3, 25], ["cb", "m", 5, .1, 100]],
};
const PART = { interieur: [1, 1], rive_dalle: [.5, 1], rive_poutre: [1, .5], angle: [.5, .5] }, SOL = ["S", "U", "E"];
const pire = V => { const p = V.reduce((a, b) => b.taux > a.taux ? b : a), e = issue(V.map(v => ({ ...v, taux: 0 }))); return e === "ok" ? p : { ...p, etat: e, motifs: V.flatMap(v => v.motifs || []) }; };      // le plus chargé, avec l'état le moins sûr du groupe
export default ({ $, t, C, autres = {} }) => {
  // Un autre onglet : son état dans le relevé, son calcul, ses données
  const autre = (r, id) => { const x = sansPage(autres[id]), S = etatDe(r, id, x.o); Object.assign(x.C, S.choix); return { S, taux: f => x.o.evaluer({ ...S.E, ...f }, S.mode), I: () => x.o.entrees({ ...S.E }, S.mode) }; };
  const un = (id, v, extra) => v && { id, taux: v.taux, a: v.a, b: v.b, u: v.u, r: v.r, etat: v.etat, motifs: v.motifs, cause: v.id, ...extra };
  function chaine(E, r = lire()) {
    const sur = C.chaine === "poteau", P = autre(r, sur ? "plancher" : "poutrelles"), I = P.I(), V = P.taux(); if (!V) return null;
    if (sur) {
      if (I.mode !== "repartie") { I.x = borne(I.x, 0, I.e); I.y = borne(I.y, 0, I.Lp); }
      const pose = I.mode === "machine" ? [-1, 1].flatMap(i => [-1, 1].map(j => [I.Q, I.x + i * I.a / 2, I.y + j * I.c / 2])) : I.mode === "pied" ? [[I.Q, I.x, I.y]] : I.mode === "ilot" ? [[(I.qs - I.q) * I.lx * I.ly, I.x, I.y]] : [];
      const Po = autre(r, "poteau"), Se = autre(r, "semelle"), p = Po.S.E, poids = 25 * p.b * p.h * p.H / 1e4, [fe, fl] = PART[C.place];
      const psi = C.cumul === "psi0" ? [E.p0q, E.p0n] : null, donnees = { psi, n: Math.round(E.n), fe, fl, cont: E.cont, gt: E.gt, qt: E.qt, plus: E.plus, poteau: poids }, D = surPoteau({ g: 25 * I.h + I.grev, poutre: 25 * I.bw * (I.hp - I.h), q: I.q, e: I.e, Lp: I.Lp, pose }, donnees);
      const M = C.noeud === "toujours" || (C.noeud === "rive" && ["rive_poutre", "angle"].includes(C.place)) ? .15 * V.find(v => v.id === "pM").a : 0, vP = Po.taux({ NG: D.NG, NQ: D.NQ, M }), vS = Se.taux({ NG: D.NG + poids, NQ: D.NQ }), dalle = V.filter(v => v.ou === "dalle"), poutre = V.filter(v => v.ou === "poutre");
      const l = [un("dalle", pire(dalle), { onglet: "plancher", passe: null }), un("poutre", pire(poutre), { onglet: "plancher" }), un("poteau", vP && pire(vP), { onglet: "poteau", passe: [D.NG, D.NQ] }), un("semelle", vS && pire(vS.filter(v => !SOL.includes(v.id))), { onglet: "semelle", passe: [D.NG + poids, D.NQ] }), un("sol", vS && pire(vS.filter(v => SOL.includes(v.id))), { onglet: "semelle" })];
      return { l, D, N: niveaux(D, donnees), I, M, poids, u: "kN", report: { poteau: { NG: D.NG, NQ: D.NQ, M }, semelle: { NG: D.NG + poids, NQ: D.NQ } }, exemples: [["plancher", P], ["poteau", Po], ["semelle", Se]].filter(x => !x[1].S.touche).map(x => x[0]) };
    }
    if (I.mode !== "repartie") I.y = borne(I.y, 0, I.L);
    const pose = I.mode === "machine" ? [-1, 1].map(i => [2 * I.Q, I.y + i * I.a / 2]) : I.mode === "pied" ? [[I.Q, I.y]] : I.mode === "ilot" ? [[(I.qs - I.q) * I.lx * I.ly, I.y]] : [], large = I.mode === "machine" ? I.c + I.plat : I.mode === "pied" ? I.plat : I.mode === "ilot" ? I.ly : 1;
    const Fi = autre(r, "filante"), psi = C.cumul === "psi0" ? [E.p0q, E.p0n] : null, donnees = { psi, n: Math.round(E.n), cotes: +C.cotes, gt: E.gt, qt: E.qt, plus: E.plusm, hm: E.hm, gm: E.gm, type: C.mur, c: E.cb }, D = surMur({ g: I.Pm + I.grev, q: I.q, L: I.L, pose, large }, donnees), vF = Fi.taux({ NG: D.NG, NQ: D.NQ }), Mu = C.mur === "maconnerie" ? autre(r, "mur") : null, W = Mu && versMur(D, donnees), vM = Mu && Mu.taux(W);
    const l = [un("poutrelle", pire(V), { onglet: "poutrelles" }), Mu ? un("mur", vM && pire(vM), { onglet: "mur", passe: [W.NGs + W.NGf, W.NQs + W.NQf] }) : { id: "mur", taux: null, onglet: null, passe: [D.NG, D.NQ] }, un("filante", vF && pire(vF.filter(v => !SOL.includes(v.id))), { onglet: "filante", passe: [D.NG, D.NQ] }), un("sol", vF && pire(vF.filter(v => SOL.includes(v.id))), { onglet: "filante" })];
    return { l, D, N: niveaux(D, donnees), I, u: "kN/m", report: { ...(W ? { mur: W } : {}), filante: { NG: D.NG, NQ: D.NQ } }, exemples: [["poutrelles", P], ...(Mu ? [["mur", Mu]] : []), ["filante", Fi]].filter(x => !x[1].S.touche).map(x => x[0]) };
  }
  const calcules = R => { const V = R.l.filter(x => x && x.taux != null), trous = R.l.filter(x => x && x.taux == null); if (trous.length) V.manque = trous.map(x => t("verifs." + x.id).split("|")[0].trim().toLowerCase()).join(" ; "); return V; };       // un maillon non calculé, comme le mur : pas de « OK » pour la chaîne
  function dessin(R) {
    const faible = pire(calcules(R)), W = 760, h = 58, pas = 92, x0 = 150, l = 330; let y = 14, s = "";
    const couleur = { ok: ["#e2f1e8", "#1c6b45"], juste: ["#fcefd9", "#7a4100"], non: ["#fae5e3", "#a32020"], rien: ["#e8ebee", "#4a5662"] };
    R.l.forEach((x, i) => {
      if (!x) return; const [f, c] = couleur[x.taux == null ? "rien" : x.etat && x.taux <= 1 ? "juste" : classe(x.taux)], fort = x === faible;
      if (i) s += LG(x0 + l / 2, y - pas + h, x0 + l / 2, y - 4, 'stroke-width="2"') + `<path d="M${x0 + l / 2 - 5} ${y - 12}l5 9l5 -9" fill="none" stroke="#16202a" stroke-width="2"/>`;
      if (x.passe) s += T(x0 + l / 2 + 14, y - 12, t("vues.chaine.passe", { g: fr(x.passe[0], 0), q: fr(x.passe[1], 0), u: R.u }), 'style="fill:var(--charge)"');
      s += RC(x0, y, l, h, `rx="6" fill="${f}" stroke="${c}" stroke-width="${fort ? 3.4 : 1.4}"`) + T(x0 + 16, y + 25, t("verifs." + x.id).split("|")[0], 'font-weight="700"') + T(x0 + 16, y + 45, x.taux == null ? t("vues.chaine.non_calcule") : `${fr(x.a, 1)} ${t("verdict.pour")} ${fr(x.b, 1)} ${x.u}`) + (x.taux == null ? "" : `<text x="${x0 + l - 16}" y="${y + 38}" font-size="24" font-weight="700" text-anchor="end" fill="${c}">${pct(x.taux)}</text>`);
      if (fort) s += `<path d="M${x0 + l + 12} ${y + 29}l10 -6v12z" fill="${c}"/>` + T(x0 + l + 28, y + 34, t("vues.chaine.faible"), 'font-weight="700"'); y += pas;
    });
    $("chaine").innerHTML = SVG(W, y - pas + h + 14, s, "La charge, du plancher au sol, et le taux de chaque élément");
  }
  function apports(R) {
    const D = R.D, cles = C.chaine === "poteau" ? ["planchers", "poutres", "toit", "dessus", "etalee", "neige", "posee"] : ["planchers", "mur", "toit", "etalee", "neige", "posee"], lignes = cles.map(k => [k, D[k]]).filter(x => x[1] > .005), m = Math.max(...lignes.map(x => x[1]), 1), W = 760, x0 = 300;
    let s = ""; lignes.forEach(([k, v], i) => { const y = 10 + i * 32, q = ["etalee", "neige", "posee"].includes(k); s += T(x0 - 12, y + 17, t("vues.apports." + k), 'text-anchor="end"') + RC(x0, y, 360 * v / m, 22, `fill="${q ? "#2b6cb0" : "#8a95a0"}" fill-opacity=".75"`) + T(x0 + 360 * v / m + 8, y + 17, `${fr(v, 1)} ${R.u}`, 'font-weight="700"'); });
    $("apports").innerHTML = SVG(W, 16 + lignes.length * 32, s, "Ce que porte l'appui, origine par origine") + `<div class="legende"><span><i style="background:#8a95a0"></i>${t("vues.apports.permanent")}</span><span><i style="background:#2b6cb0"></i>${t("vues.apports.exploitation")}</span></div><p class="report"><button type="button" data-id="reporter">${t("reporter.bouton")}</button> <span data-id="reporte" role="status"></span></p>`;
    $("reporter").onclick = () => { maj(r => { for (const [id, v] of Object.entries(R.report)) { const { o } = sansPage(autres[id]), S = etatDe(r, id, o), arr = Object.fromEntries(Object.entries(v).map(([k, x]) => [k, +x.toFixed(1)])), or = Object.fromEntries(Object.keys(v).map(k => [k, "descente"])); for (const k of Object.keys(v)) delete S.doutes[k];
      r.onglets[id] = { E: { ...S.E, ...arr }, mode: S.mode || "", choix: S.choix, doutes: S.doutes, origines: { ...S.origines, ...or }, libres: [...S.libres], ...(S.avant ? { avant: S.avant } : {}) }; } }); $("reporte").textContent = t("reporter.fait"); };
  }
  function cumul(R) {
    const v = (k, o) => t("vues.niveaux." + k, o), f = x => fr(x, 1), n = R.N.length;
    $("niveaux").innerHTML = `<table class="grandeurs cumul"><tr>${["niveau", "G", "Q", "cG", "cQ", "ELS", "ELU"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${R.N.map((x, i) => `<tr${i === n - 1 ? ' class="pied"' : ""}><td>${x.nom === "toit" ? v("toit") : v("plancher", { i: x.i })}${i === n - 1 ? ` <span class="num">${v("pied")}</span>` : ""}</td>${[x.G, x.Q, x.cG, x.cQ, x.ELS].map(y => `<td>${f(y)}</td>`).join("")}<td><b>${f(x.ELU)}</b></td></tr>`).join("")}</table><p class="aide">${v("note", { u: R.u })}</p>`;
  }
  function deroule(R, E) {
    const { h3, li, html } = tableau(t), D = R.D, I = R.I, f1 = v => fr(v, 1), f2 = v => fr(v, 2), c = k => t("calcul." + k), u = R.u, n = Math.round(E.n);
    h3(c("surface"));
    if (C.chaine === "poteau") {
      const [fe, fl] = PART[C.place]; li("aire", "S = part × e × L<sub>p</sub>", `${f2(fe)} × ${f2(I.e)} × ${f2(fl)} × ${f2(I.Lp)}`, `${f2(D.S)} m²`);
      h3(c("permanent")); li("planchers", "n × g × S × majoration", `${n} × ${f2(25 * I.h + I.grev)} × ${f2(D.S)} × ${f2(E.cont)}`, `${f1(D.planchers)} kN`); li("poutres", "n × 25 b (h<sub>p</sub> − h) × L<sub>p</sub> × part × majoration", `${n} × ${f2(25 * I.bw * (I.hp - I.h))} × ${f2(I.Lp)} × ${f2(fl)} × ${f2(E.cont)}`, `${f1(D.poutres)} kN`);
      if (D.toit) li("toit", "g<sub>t</sub> × S × majoration", `${f2(E.gt)} × ${f2(D.S)} × ${f2(E.cont)}`, `${f1(D.toit)} kN`); if (D.dessus) li("dessus", "poteaux × 25 b h H", `${D.etages} × ${f1(R.poids)}`, `${f1(D.dessus)} kN`);
    } else {
      li("largeur", "portée / 2, de chaque côté qui s'appuie", `${C.cotes} × ${f2(I.L)} / 2`, `${f2(D.S)} m`);
      h3(c("permanent")); li("planchers", "n × g × largeur", `${n} × ${f2(I.Pm + I.grev)} × ${f2(D.S)}`, `${f1(D.planchers)} kN/m`); li("mur", "n × hauteur × poids du mur", `${n} × ${f2(E.hm)} × ${f2(E.gm)}`, `${f1(D.mur)} kN/m`); if (D.toit) li("toit", "g<sub>t</sub> × largeur", `${f2(E.gt)} × ${f2(D.S)}`, `${f1(D.toit)} kN/m`);
    }
    li("total_g", "N<sub>G</sub>", "", `${f1(D.NG)} ${u}`);
    h3(c("exploitation")); const po = C.chaine === "poteau", maj = po ? " × majoration" : "", parMaj = po ? ` × ${f2(E.cont)}` : ""; li("etalee", `n × q × ${po ? "S" : "largeur"}${maj}`, `${n} × ${f2(I.q)} × ${f2(D.S)}${parMaj}`, `${f1(D.etalee)} ${u}`); if (D.neige) li("neige", `q<sub>t</sub> × ${po ? "S" : "largeur"}${maj}`, `${f2(E.qt)} × ${f2(D.S)}${parMaj}`, `${f1(D.neige)} ${u}`);
    if (D.posee > 0) li("posee", C.chaine === "poteau" ? "chaque pied se partage selon sa distance aux quatre poteaux" : `réaction sur le mur, étalée ${C.mur === "seul" ? "à 1 pour 3 sur la hauteur du mur" : C.mur === "arme" ? "à 30° sur la hauteur du mur" : "à 30° sur la moitié de la hauteur du mur"}${D.pied < D.libre - 1e-9 ? ", limitée par le bout du mur" : ""}`, C.chaine === "poteau" ? "" : `${f1(D.R)} kN sur ${f2(D.pied)} m`, `${f1(D.posee)} ${u}`);
    li("total_q", "N<sub>Q</sub>", "", `${f1(D.NQ)} ${u}`); if (R.M) li("moment", "M = 0,15 M<sub>travée</sub> (9.2.1.2)", "", `${f1(R.M)} kN·m`);
    $("calcul").innerHTML = html();
  }
  return {
    champs, choix: { cumul: ["entier", "psi0"], chaine: ["poteau", "mur"], place: ["interieur", "rive_dalle", "rive_poutre", "angle"], noeud: ["rive", "toujours", "jamais"], cotes: ["2", "1"], mur: ["maconnerie", "seul", "arme"] }, genres: { gt: "revetement", plus: "charge", plusm: "charge" },
    aides: { toiture: liste(t, "cumul", ["entier", "psi0"]), niveaux: liste(t, "chaine", ["poteau", "mur"]) + liste(t, "place", Object.keys(PART)) + liste(t, "noeud", ["rive", "toujours", "jamais"]) + liste(t, "cotes", ["2", "1"]), mur: liste(t, "mur", ["maconnerie", "seul", "arme"]) },
    caches: (E, m, C) => C.chaine === "poteau" ? ["cotes", "mur", "hm", "gm", "cb", "plusm"] : ["place", "noeud", "cont", "plus"],
    evaluer: E => { const R = chaine(E); return R && calcules(R); },
    calculer(E) {
      const R = chaine(E); $("saisie").querySelector('[data-groupe="mur"]').hidden = C.chaine === "poteau"; if (!R) return { bloque: [t("alertes.impossible")] };
      const avis = [], V = calcules(R); if (R.exemples.length) avis.push(t("alertes.exemples", { l: R.exemples.map(x => t("noms." + x)).join(", ") })); if (R.l.some(x => !x)) avis.push(t("alertes.incomplet")); if (C.chaine === "mur") avis.push(t(C.mur === "maconnerie" ? "alertes.mur_onglet" : "alertes.mur")); if (E.n > 1) avis.push(t("alertes.etages"));
      dessin(R); cumul(R); apports(R); deroule(R, E); const p = R.N.at(-1), resume = [["ELU", `${fr(p.ELU, 1)} ${R.u}`], ["ELS", `${fr(p.ELS, 1)} ${R.u}`], ["G", `${fr(p.cG, 1)} ${R.u}`], ["Q", `${fr(p.cQ, 1)} ${R.u}`], ["surface", C.chaine === "poteau" ? `${fr(R.D.S)} m²` : `${fr(R.D.S)} m`]]; return { V, resume, avis };
    },
  };
};
