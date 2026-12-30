// plancherbois.js — onglet « Plancher complet » de la famille Bois : solives, poutre qui les porte, appuis, vibrations. Textes : textes/16-plancherbois.md.
import { deformee, diagM, diagV, maxi } from "./moteur.js";
import { CLASSES } from "./moteur-bois.js";
import { FMIN, admissible, verifier } from "./moteur-plancherbois.js";
import { elancement } from "./reperes.js";
import { TEINTE, ouvrage, piece } from "./coupes.js";
import { fr, pct, T, LG, RC, SVG, fleche, coteH, coteV, trace, lire, tableau, liste, brisee } from "./commun.js";

export const champs = {
  solives: [["Ls", "m", 4, .5, 9], ["es", "cm", 45, 10, 120], ["bs", "cm", 7.5, 2, 30], ["hs", "cm", 20, 5, 50], ["las", "cm", 10, 2, 50], ["hent", "cm", 0, 0, 50], ["xent", "cm", 5, 0, 50]],
  poutre: [["Lp", "m", 4.5, .5, 12], ["bp", "cm", 22, 5, 60], ["hp", "cm", 32, 8, 100], ["lap", "cm", 20, 3, 80]],
  appui: [["fk", "MPa", 2, .1, 30], ["gM", "", 3, 1.5, 6]],
  charge: [["g", "kN/m²", .5, 0, 20], ["q", "kN/m²", 1.5, 0, 30], ["psi2", "", .3, 0, 1]],
  souplesse: [["ep", "mm", 22, 8, 80], ["Ep", "MPa", 9000, 1000, 18000], ["B", "m", 4.5, .5, 20], ["aw", "mm/kN", 2, .5, 4]],
  etat: [["pa", "mm", 0, 0, 40]],
  fleches: [["lI", "", 300, 100, 1000], ["lF", "", 200, 100, 1000]],
};
const OUI = ["oui", "non"], BOIS = ["C18", "C24", "D24"], CHOIX = { complet: OUI, cotes: ["2", "1"], pose: ["coupees", "filantes"], boisS: BOIS, boisP: BOIS, service: ["1", "2", "3"], duree: ["moyen", "court", "long"], sous: ["mur", "autre"], vib: OUI };
export default ({ $, t, C }) => {
  let E;
  const donnees = () => ({ complet: C.complet === "oui", Ls: E.Ls, es: E.es / 100, bs: E.bs / 100, hs: E.hs / 100, las: E.las / 100, pa: E.pa / 1000, hent: E.hent / 100, xent: E.xent / 100, pose: C.pose, cotes: C.pose === "filantes" ? 2 : +C.cotes, Lp: E.Lp, bp: E.bp / 100, hp: E.hp / 100, lap: E.lap / 100, boisS: CLASSES[C.boisS], boisP: CLASSES[C.boisP], service: C.service - 1, duree: C.duree, g: E.g, q: E.q, psi2: E.psi2, ep: E.ep / 1000, Ep: E.Ep, B: E.B, vib: C.vib === "oui", aw: E.aw, lI: E.lI, lF: E.lF, mur: C.sous === "mur", fk: E.fk, gM: E.gM });
  const erreurs = I => [...(I.hent >= I.hs ? ["entaille"] : []), ...(I.es <= I.bs ? ["entraxe"] : []), ...(2 * I.pa >= Math.min(I.bs, I.hent || I.hs) - .01 ? ["rongee"] : [])].map(k => t("alertes." + k));
  const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`, BOISF = 'fill="#e8cfa6" stroke="#16202a"', POUTRE = 'fill="#c99b5d" stroke="#16202a"', MUR = 'fill="#8a95a0" stroke="#16202a"';
  // Plan : murs, poutre, solives ; en bleu, la bande de plancher que porte la poutre
  function dessus(I, r) {
    const deux = I.complet && I.cotes === 2, larg = I.Ls * (deux ? 2 : 1), haut = I.complet ? I.Lp : Math.min(I.B, 12 * I.es), k = Math.min(560 / larg, 330 / haut), W = 760, x0 = (W - larg * k) / 2, y0 = 50, X = x => x0 + x * k, Y = z => y0 + z * k, m = 14; let s = "";
    const n = Math.floor(haut / I.es + 1e-9), d0 = (haut - n * I.es) / 2; for (let i = 0; i <= n; i++) s += RC(X(0), Y(d0 + i * I.es) - Math.max(1.5, I.bs * k / 2), larg * k, Math.max(3, I.bs * k), BOISF + ' stroke-width=".7"');
    const xp = I.Ls; if (I.complet) { const a = Math.min(r.bande, larg), g = deux ? xp - a / 2 : xp - a; s += RC(X(Math.max(0, g)), Y(0), Math.min(a, larg) * k, haut * k, 'fill="#2b6cb0" fill-opacity=".16"') + RC(X(xp) - I.bp * k / 2, Y(0) - m, I.bp * k, haut * k + 2 * m, POUTRE); for (const y of [Y(0) - m - 6, Y(haut) + m - 8]) s += RC(X(xp) - Math.max(16, I.bp * k), y, 2 * Math.max(16, I.bp * k), 14, MUR); }
    s += RC(X(0) - m, Y(0), m, haut * k, MUR) + (deux || !I.complet ? RC(X(larg), Y(0), m, haut * k, MUR) : "") + coteH(X(0), X(I.Ls), y0 - 28, `${fr(I.Ls)} m`, y0 - 4) + (I.complet ? coteV(Y(0), Y(haut), X(0) - m - 26, `${fr(I.Lp)} m`, X(0) - m - 3) : "");
    $("dessus").innerHTML = SVG(W, Y(haut) + 34, s, "Plan du plancher : solives, poutre et murs") + `<div class="legende">${leg("background:#e8cfa6;border-color:#16202a", t("vues.dessus.solive", { b: fr(E.bs, 1), h: fr(E.hs, 1), e: fr(E.es, 0) }))}${I.complet ? leg("background:#c99b5d;border-color:#16202a", t("vues.dessus.poutre", { b: fr(E.bp, 1), h: fr(E.hp, 1) })) + leg("background:#2b6cb029;border-color:#2b6cb0", t("vues.dessus.bande", { b: fr(r.bande) })) : ""}${leg("background:#8a95a0;border-color:#16202a", t("vues.dessus.mur"))}</div>`;
  }
  // Coupe à l'échelle sur l'appui : la solive et la poutre, ou la solive et le mur, avec l'entaille
  function coupe(I, r) {
    const W = 760, a = I.complet ? I.bp : I.las, k = Math.min(560 / (a + 1.1), 250 / (I.hs + (I.complet ? I.hp : .2))), x0 = W / 2, X = x => x0 + x * k, y0 = 56, y1 = y0 + I.hs * k, bout = I.complet ? (I.cotes === 1 ? I.bp / 2 : 0) : I.las / 2, g = -a / 2 - .5, d = -g, he = I.hent > 0 ? I.hent : I.hs, xe = Math.min(I.xent, .4), y2 = y1 - (I.hs - he) * k; let s = "";
    const barre = (u, v, coupeG, coupeD) => `<path d="M${X(u)} ${y0}H${X(v)}V${coupeD ? y2 : y1}${coupeD ? `H${X(-a / 2 - xe)}V${y1}` : ""}H${X(coupeG ? a / 2 + xe : u)}${coupeG ? `V${y2}H${X(u)}` : ""}Z" ${BOISF} stroke-width="1.4"/>`;
    const seul = !I.complet || I.cotes === 1; if (r.file) s += `<path d="M${X(g)} ${y0}H${X(d)}V${y1}H${X(a / 2 + xe)}V${y2}H${X(-a / 2 - xe)}V${y1}H${X(g)}Z" ${BOISF} stroke-width="1.4"/>`; else s += barre(g, bout, false, true) + (seul ? "" : barre(0, d, true, false)); s += brisee(X(g), y0 - 6, y1 + 6) + (seul ? "" : brisee(X(d), y0 - 6, y1 + 6));
    const h2 = I.complet ? I.hp * k : 60; s += RC(X(-a / 2), y2, a * k, h2, I.complet ? POUTRE + ' stroke-width="1.6"' : MUR) + (I.complet ? "" : brisee(X(0), y2 + h2 - 14, y2 + h2 + 2)) + coteH(X(-a / 2), X(a / 2), y2 + h2 + 26, `${fr(a * 100, 1)} cm`, y2 + h2 + 5) + coteV(y0, y1, X(g) - 14, `${fr(E.hs, 1)}`, X(g) - 3) + (I.complet ? coteV(y2, y2 + h2, X(a / 2) + 40, `${fr(E.hp, 1)}`, X(a / 2) + 4) : "") + (I.hent > 0 ? coteV(y0, y2, X(a / 2) + 74 + (I.complet ? 0 : 20), fr(E.hent, 1), X(a / 2) + 4) : "");
    const R = I.complet ? r.C.v : r.s.bR.v; s += fleche(X(I.complet ? 0 : -a / 4), y0 - 3, 30) + T(X(I.complet ? 0 : -a / 4) + 12, y0 - 20, t("vues.coupe.reaction", { r: fr(R, 1) }), 'style="fill:var(--charge)" font-weight="700"');
    $("coupe").innerHTML = SVG(W, y2 + h2 + 46, s, "Coupe sur l'appui des solives") + `<div class="legende"><span>${I.hent > 0 ? t("vues.coupe.entaille", { k: fr(r.N ? r.N.kv : 1) }) : t("vues.coupe.pleine")}</span></div>`;
  }
  // L'ouvrage : le long de la poutre (ou de la solive), puis en travers
  function situer(I) {
    const cm = v => `${fr(v, 0)} cm`, ep = I.ep;
    if (I.complet) $("ouvrage").innerHTML = ouvrage(t, { portees: [I.Lp], la: I.lap, h: I.hp, fond: TEINTE.poutre, dessus: { e: I.es, b: I.bs, h: I.hs }, ep },
      { g: I.cotes === 1 ? I.bp / 2 : I.Ls, d: I.Ls, murs: [I.cotes === 2, true], la: I.las, etage: true, filent: { h: I.hs, coupe: I.cotes === 2 && I.pose === "coupees" }, ep, h: I.hp, pieces: [[0, piece(I.bp, I.hp, TEINTE.poutre)]], fond: [-Math.max(.15, I.bp / 2), Math.max(.15, I.bp / 2)], cotes: [...(I.cotes === 2 ? [[-I.Ls, 0, `${fr(I.Ls)} m`]] : []), [0, I.Ls, `${fr(I.Ls)} m`]] });
    else $("ouvrage").innerHTML = ouvrage(t, { portees: [I.Ls], la: I.las, h: I.hs, fond: TEINTE.bois, dessus: null, ep }, { g: 1.5 * I.es, d: 1.5 * I.es, murs: [false, false], la: 0, etage: false, ep, h: I.hs, pieces: [-1, 0, 1].map(i => [i * I.es, piece(I.bs, I.hs, TEINTE.bois)]), fond: [-1.5 * I.es, 1.5 * I.es], cotes: [[-I.es, 0, cm(E.es)], [0, I.es, cm(E.es)]] });
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), v = id => r.V.find(x => x.id === id), tx = id => pct(v(id).taux), S = r.s;
    const bloc = (x, p, L, gm) => {
      li("charge", "p = 1,35 g + 1,5 q", `1,35 × ${f3(x.g)} + 1,5 × ${f3(x.q)}`, `${f3(x.C.u)} kN/m`);
      li("moment", "M<sub>Ed</sub> = p L² / 8", `${f3(x.C.u)} × ${f2(L)}² / 8`, `${f2(x.MEd)} kN·m`);
      li("flexion", "σ<sub>m</sub> / f<sub>m,d</sub> ; W = b h² / 6", `W = ${fr(x.W * 1e6, 0)} cm³ ; ${f2(x.bM.a)} / ${f2(x.bM.b)} MPa`, tx(p + "M"));
      li("cisaillement", "1,5 V / (0,67 b h) / f<sub>v,d</sub>", `V = ${f2(x.bV.v * gm)} kN ; ${f2(x.bV.a * gm)} / ${f2(x.bV.b)} MPa`, tx(p + "V"));
      li("appui", "V / (b l<sub>ef</sub>) / f<sub>c,90,d</sub>", `${f2(x.bR.v)} kN / (${f1(x.b * 100)} cm × ${f1(x.lef * 100)} cm) ; ${f2(x.bR.a)} / ${f2(x.bR.b)} MPa`, tx(p + "R"));
      li("fleches", "w<sub>inst</sub> ≤ L / l<sub>I</sub> ; w<sub>fin</sub> ≤ L / l<sub>F</sub>", `${f1(v(p + "I").a)} / ${f1(v(p + "I").b)} mm ; ${f1(v(p + "F").a)} / ${f1(v(p + "F").b)} mm`, `${tx(p + "I")} ; ${tx(p + "F")}`);
    };
    h3(c("t1")); li("kmod", "k<sub>mod</sub> / γ<sub>M</sub>", `${f2(S.km)} / 1,3`, f3(S.km / 1.3)); li("part", "g<sub>s</sub> = g e + ρ b h ; q<sub>s</sub> = q e", `${f2(I.g)} × ${f2(I.es)} + ${f3(S.pp)}`, `${f3(S.g)} kN/m`); bloc(S, "s", I.Ls, r.coef);
    if (r.N) li("entaille", "1,5 V / (0,67 b h<sub>ef</sub>) / (k<sub>v</sub> f<sub>v,d</sub>)", `k<sub>v</sub> = ${f3(r.N.kv)} ; ${f2(r.N.a)} / ${f2(r.N.b)} MPa`, tx("sN"));
    if (r.p) {
      h3(c("t2")); li("bande", `B = ${I.cotes === 2 ? "2 × " : ""}L<sub>s</sub> / 2${r.file ? " × 1,25" : ""}`, `${I.cotes === 2 ? "2 × " : ""}${f2(I.Ls)} / 2${r.file ? " × 1,25" : ""}`, `${f2(r.bande)} m`); li("part_poutre", "g<sub>p</sub> = B g<sub>s</sub> / e + ρ b h", `${f3(r.bande)} × ${f3(S.g)} / ${f2(I.es)} + ${f3(r.p.pp)}`, `${f2(r.p.g)} kN/m`); bloc(r.p, "p", I.Lp, 1);
      h3(c("t3")); li("contact_solive", "R / (b<sub>s</sub> l<sub>ef</sub>) / f<sub>c,90,d</sub>", `${f2(r.C.v)} kN / (${f1(S.b * 100)} cm × ${f1(r.C.lef * 100)} cm) ; ${f2(r.C.a)} / ${f2(r.C.b)} MPa`, tx("sP")); li("contact_poutre", "R / (l (b<sub>s</sub> + 6 cm)) / f<sub>c,90,d</sub>", `${f2(r.D.v)} kN / (${f1(r.C.lc * 100)} cm × ${f1(r.D.large * 100)} cm) ; ${f2(r.D.a)} / ${f2(r.D.b)} MPa`, tx("pC"));
      if (r.mur) li("mur", "V<sub>Ed</sub> / (b<sub>p</sub> a<sub>p</sub>) / (f<sub>k</sub> / γ<sub>M</sub>)", `${f1(r.mur.v)} kN / (${f1(I.bp * 100)} cm × ${f1(I.lap * 100)} cm) ; ${f3(r.mur.a)} / ${f3(r.mur.b)} MPa`, tx("mA"));
    }
    if (r.X) {
      const x = r.X; h3(c("t4")); li("masse", "m = g<sub>s</sub> / (e × 9,81)", `${f3(S.g)} kN/m / ${f2(I.es)} m`, `${f1(x.m)} kg/m²`); li("raideurs", "(EI)<sub>ℓ</sub> = E b h³ / (12 e) ; (EI)<sub>b</sub> = E<sub>p</sub> t³ / 12", "", `${fr(x.EIl, 0)} ; ${f2(x.EIb)} kN·m²/m`);
      li("frequence", "f<sub>1</sub> = π / (2 L²) √((EI)<sub>ℓ</sub> / m)", `π / (2 × ${f2(I.Ls)}²) × √(${fr(x.EIl * 1000, 0)} / ${f1(x.m)})`, `${f1(x.f1)} Hz`); li("fleche_kn", "w ≤ a", c("fleche_kn_methode"), `${f2(x.w)} / ${f2(I.aw)} mm/kN`); li("modes", "n<sub>40</sub>, expression (7.7)", "", f2(x.n40));
      li("vitesse", "v = 4 (0,4 + 0,6 n<sub>40</sub>) / (m B L + 200)", `4 × (0,4 + 0,6 × ${f2(x.n40)}) / (${f1(x.m)} × ${f2(I.B)} × ${f2(I.Ls)} + 200)`, `${fr(x.v, 4)} m/(N·s²)`); li("vitesse_limite", "b<sup>(f<sub>1</sub> ζ − 1)</sup>, ζ = 0,01", `b = ${fr(x.b, 0)}`, `${fr(x.lim, 4)} m/(N·s²)`);
    }
    $("calcul").innerHTML = html();
  }
  return {
    champs, choix: CHOIX, plies: ["etat", "fleches"], communs: { psi2: "psi2" },
    caches: (E, m, C) => [...(C.complet === "oui" ? C.pose === "filantes" ? ["cotes"] : [] : ["cotes", "pose", "boisP", "sous", "Lp", "bp", "hp", "lap", "fk", "gM"]), ...(C.sous === "mur" ? [] : ["fk", "gM"]), ...(C.vib === "oui" ? [] : ["ep", "Ep", "B", "aw"]), ...(E.hent > 0 ? [] : ["xent"])],
    aides: { solives: liste(t, "boisS", BOIS), poutre: liste(t, "complet", OUI) + liste(t, "boisP", BOIS) + liste(t, "cotes", CHOIX.cotes) + liste(t, "pose", CHOIX.pose), appui: liste(t, "sous", CHOIX.sous), charge: liste(t, "service", CHOIX.service) + liste(t, "duree", CHOIX.duree), souplesse: liste(t, "vib", OUI) },
    genres: { Ls: "portee", Lp: "portee", hs: "epaisseur", bs: "epaisseur", hp: "epaisseur", bp: "epaisseur", las: "appui_mur", lap: "appui_mur", g: "revetement", q: "charge", fk: "maconnerie", Ep: "module" },
    evaluer(E_) { const g = E; E = E_; const I = donnees(), non = erreurs(I).length; E = g; return non ? null : verifier(I).V; },
    entrees(E_) { E = E_; return donnees(); },
    calculer(E_) {
      E = E_; const I = donnees(), l = erreurs(I), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const r = verifier(I), n = I.complet ? I.Lp / I.es : 9, P = I.complet ? r.p : r.s, L = I.complet ? I.Lp : I.Ls, B = I.complet ? I.boisP : I.boisS;
      si(I.vib && r.X.f1 < FMIN, "lent"); si(r.file, "filante"); si(I.complet && n < 5, "rares"); si(I.complet && I.hp > 4 * I.bp, "deverse"); si(I.pa > 0, "attaque"); si(I.service === 2, "humide"); si(I.hent > 0, "entaille_note"); si(I.vib && I.B < I.Ls, "etroit");
      dessus(I, r); situer(I); coupe(I, r); deroule(I, r);
      const cu = u => ({ u, P: [], r: [] }), M = diagM(L, cu(P.C.u)), V = diagV(L, cu(P.C.u)), w0 = deformee(L, diagM(L, cu(1)), { I1: P.Iw, I2: P.Iw }, Infinity, B.E), wf = r.V.find(v => v.id === (I.complet ? "pF" : "sF")), k = wf.a / maxi(w0), w = w0.map(x => x * k), MR = P.bM.b * P.W * 1000, VR = P.bV.b * .67 * P.b * P.h / 1.5 * 1000;
      $("tgP").textContent = t(I.complet ? "vues.efforts.poutre" : "vues.efforts.solive", { L: fr(L) }); $("gP").innerHTML = trace(L, M, V, w, MR, VR, wf.b, "kN·m", "kN"); lire($("gP"), L, M, V, w, "kN·m", "kN");
      const pireDe = ou => maxi(r.V.filter(v => v.ou === ou).map(v => v.taux)), ligne = (k, ou) => [k, pct(pireDe(ou)), pireDe(ou) > 1 ? "non" : ""];
      const resume = [ligne("solive", "solive"), elancement(t, E.Ls, I.hs, "solive"), ...(I.complet ? [ligne("poutre", "poutre"), elancement(t, E.Lp, I.hp, "poutreBois")] : []), ...(r.X ? [["vibrations", `${fr(r.X.f1, 1)} Hz ; ${fr(r.X.w, 1)} mm/kN`, pireDe("vibrations") > 1 ? "non" : ""]] : [])];
      const adm = admissible(I); return { V: r.V, interne: I.complet ? [["reactions", 2 * P.VEd, P.C.u * L, "kN"]] : [], groupes: ["solive", ...(I.complet ? ["poutre"] : []), ...(r.mur ? ["mur"] : []), ...(r.X ? ["vibrations"] : [])], resume, avis, adm, unite: t("unites.repartie"), decimales: 1 };
    },
  };
};
