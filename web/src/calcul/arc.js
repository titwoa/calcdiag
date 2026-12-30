// arc.js — onglet « Arc, voûte » de la famille Pierre, brique : ligne de poussée dans l'épaisseur, poussée sur la culée ou le tirant. Textes : textes/20-arc.md.
import { NV, admissible, bornes, verifier } from "./moteur-arc.js";
import { fr, pct, T, LG, RC, SVG, RG, fleche, coteH, coteV, tableau, liste, borne, pas5 } from "./commun.js";

export const champs = {
  arc: [["L0", "m", 3, .4, 15], ["f0", "m", .9, .05, 7.5], ["e", "cm", 33, 5, 150], ["b", "m", 1, .1, 10]],
  dessus: [["hr", "m", .3, 0, 5], ["gm", "kN/m³", 20, 8, 30], ["gr", "kN/m³", 17, 0, 25]],
  maconnerie: [["fb", "MPa", 12, 1, 150], ["fm", "MPa", 1, .1, 20], ["fk", "MPa", 1.5, .1, 30], ["gM", "", 3, 1, 6]],
  culee: [["B", "m", 1.6, .1, 10], ["Hc", "m", 2, 0, 15], ["Ns", "kN/m", 60, 0, 2000], ["fv0", "MPa", .1, 0, .4]],
  tirant: [["ot", "mm", 24, 6, 80], ["nt", "m", 2, .2, 10], ["fyt", "MPa", 200, 100, 500]],
  charge: [["g", "kN/m²", 1, 0, 50], ["q", "kN/m²", 2.5, 0, 100], ["Q", "kN", 15, 0, 1000], ["xq", "m", .8, 0, 15]],
};
const CHOIX = { matiere: ["brique", "pierre", "connue"], appui: ["culee", "tirant", "autre"], sain: ["oui", "non"] };
export default ({ $, t, C }) => {
  let E, mode, ech = 1;
  const donnees = () => ({ mode, L0: E.L0, f0: Math.min(E.f0, E.L0 / 2), e: E.e / 100, b: E.b, hr: E.hr, gm: E.gm, gr: E.gr, g: E.g, q: E.q, Q: E.Q, xq: Math.min(E.xq, E.L0), matiere: C.matiere, fb: E.fb, fm: E.fm, fk: E.fk, gM: E.gM, appui: C.appui, sain: C.sain === "oui", B: E.B, Hc: E.Hc, Ns: E.Ns, fv0: E.fv0, ot: E.ot, nt: E.nt, fyt: E.fyt });
  const erreurs = () => [...(E.f0 > E.L0 / 2 + 1e-9 ? ["fleche"] : []), ...(E.e / 100 > E.L0 / 2 ? ["epais"] : [])].map(k => t("alertes." + k)), leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`;
  const quel = c => [t(c.gG > 1 ? "cas.lourd" : "cas.leger"), t(["cas.sans", "cas.partout", "cas.moitie"][c.s]), ...(c.p ? [t("cas.pied")] : [])].join(", ");
  function elevation(I, r) {
    const { G, pire: P } = r, W = 760, cul = I.appui === "culee", dehors = cul ? I.B : Math.max(.35, I.e * 1.6), Hc = cul ? I.Hc : Math.min(1, I.L0 / 3), larg = I.L0 + 2 * dehors, y0r = G.Ri * Math.cos(G.phi), haut = I.hr + G.Re - y0r + Hc, k = Math.min(660 / larg, 380 / haut), X = x => W / 2 + x * k, yh = 66, Y = y => yh + (G.Re + I.hr - y) * k, sol = y0r - Hc; ech = k;
    const at = (rr, th) => `${X(rr * Math.sin(th)).toFixed(1)} ${Y(rr * Math.cos(th)).toFixed(1)}`, th = G.J.map(j => j.th), dos = th.map(a => at(G.Re, a)), creux = th.map(a => at(G.Ri, a)), top = G.Re + I.hr, bord = I.L0 / 2 + dehors; let s = "";
    s += `<path d="M${X(-bord)} ${Y(top)}H${X(bord)}V${Y(sol)}H${X(I.L0 / 2)}L${creux.slice().reverse().join("L")}L${X(-I.L0 / 2)} ${Y(sol)}H${X(-bord)}Z" fill="#efe6d8" stroke="none"/>`; for (const q of [-1, 1]) s += RC(q < 0 ? X(-bord) : X(I.L0 / 2), Y(y0r), dehors * k, Hc * k, 'fill="#dccbb3" stroke="#16202a"');
    s += `<path d="M${dos.join("L")}L${creux.slice().reverse().join("L")}Z" fill="#fff" stroke="#16202a" stroke-width="1.5"/>`; const nv = Math.max(7, Math.min(NV, Math.round(2 * G.phi * G.R / Math.max(.12, I.e * .5)))) | 1; for (let i = 1; i < nv; i++) { const a = G.phi * (2 * i / nv - 1); s += `<path d="M${at(G.Ri, a)}L${at(G.Re, a)}" stroke="#16202a" stroke-width=".7"/>`; } s += LG(X(-bord), Y(top), X(bord), Y(top), 'stroke-width="1.4"');
    // Ligne de poussée du cas le plus défavorable, coupée par chaque joint
    const pts = G.J.map((j, i) => { const c = P.a + P.b * j.x + P.st.M[i] / P.H, N = P.H * Math.cos(j.th) - P.st.T[i] * Math.sin(j.th), z = Math.max(-I.e, Math.min(I.e, (c - j.y) * P.H / N)); return at(G.R + z, j.th); }); s += `<path d="M${pts.join("L")}" fill="none" stroke="#a32020" stroke-width="2.4"/>`;
    if (I.appui === "tirant") s += LG(X(-bord) + 6, Y(y0r), X(bord) - 6, Y(y0r), 'style="stroke:var(--acier)" stroke-width="3"') + [-1, 1].map(q => LG(X(q * bord) - q * 6, Y(y0r) - 14, X(q * bord) - q * 6, Y(y0r) + 14, 'style="stroke:var(--acier)" stroke-width="4"')).join("");
    const H = `H = ${fr(P.H / I.b, 1)} kN/m`, yH = Y(y0r) - 12; for (const q of [-1, 1]) { const x = X(q * (I.L0 / 2 + I.e * .5)); s += `<path d="M${x} ${yH}h${q * 44}" stroke="#a32020" stroke-width="2.6"/><path d="M${x + q * 52} ${yH}l${-q * 11} -6v12z" fill="#a32020"/>`; } s += T(X(0) - 62, Y(y0r - .02) - 6, H, 'text-anchor="middle" font-weight="700" style="fill:var(--rouge)" paint-order="stroke" stroke="#fff" stroke-width="4"');
    if (P.s) for (let i = 0; i <= 14; i++) { const x = -I.L0 / 2 + I.L0 * i / 14; if (P.s === 1 || x <= 1e-9) s += fleche(X(x), Y(top), 18); } if (mode === "ponctuelle" && I.Q > 0) s += "<g data-charge>" + RC(X(I.xq - I.L0 / 2) - 28, Y(top) - 62, 56, 64, 'fill="#fff" fill-opacity="0"') + fleche(X(I.xq - I.L0 / 2), Y(top), 40) + T(X(I.xq - I.L0 / 2), Y(top) - 45, `${fr(I.Q, 0)} kN`, `text-anchor="middle" ${RG}`) + "</g>";
    s += coteH(X(-I.L0 / 2), X(I.L0 / 2), Y(sol) + 26, `${fr(I.L0)} m`, Y(sol) + 4) + coteV(Y(G.Ri), Y(y0r), X(0) + 34, `${fr(I.f0)} m`, X(0) + 6) + (cul ? coteH(X(I.L0 / 2), X(bord), Y(sol) + 26, fr(I.B), Y(sol) + 4) : "");
    $("elev").innerHTML = SVG(W, Y(sol) + 44, s, "Arc, remblai et ligne de poussée") + `<div class="legende">${leg("border:0;border-top:3px solid #a32020;height:0", t("vues.elev.ligne"))}${leg("background:#efe6d8;border-color:#16202a", t("vues.elev.remblai"))}<span>${t("vues.elev.cas", { c: quel(P) })}</span></div>`;
  }
  function lesCas(I, r) { const v = k => t("vues.lescas." + k), [mini, maxi] = bornes(r), f = x => x === null ? "—" : `${fr(x / I.b, 1)} kN/m`; $("lescas").innerHTML = `<table class="grandeurs"><tr>${["cas", "pousse", "epaisseur", "taux"].map(k => `<th>${v(k)}</th>`).join("")}</tr>${r.cas.map(c => `<tr${c === r.pire ? ' style="font-weight:700"' : ""}><td>${quel(c)}</td><td>${fr(c.H / I.b, 1)} kN/m</td><td>${fr(c.d * 200, 1)} / ${fr(E.e, 0)} cm</td><td class="${c.taux > 1 ? "nok" : "ok"}">${pct(c.taux)}</td></tr>`).join("")}</table><p class="aide">${t("vues.lescas.bornes", { a: f(mini), b: f(maxi) })}</p>`; }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), f1 = v => fr(v, 1), f2 = v => fr(v, 2), f3 = v => fr(v, 3), c = k => t("calcul." + k), tx = id => pct(r.V.find(v => v.id === id).taux), { G, pire: P, f, K } = r;
    h3(c("t1")); li("rayon", "R<sub>i</sub> = (L<sub>0</sub>² / 4 + f<sub>0</sub>²) / (2 f<sub>0</sub>)", `(${f2(I.L0)}² / 4 + ${f2(I.f0)}²) / (2 × ${f2(I.f0)})`, `${f3(G.Ri)} m`); li("angle", "φ = arcsin(L<sub>0</sub> / (2 R<sub>i</sub>))", "", `${f1(G.phi * 180 / Math.PI)}°`); li("poids", c("poids_methode"), "", `${f1(r.poids)} kN`);
    h3(c("t2")); if (I.matiere === "connue") li("fk_connue", "f<sub>k</sub>, saisie", "", `${f2(f.fk)} MPa`); else li("fk", "f<sub>k</sub> = K f<sub>b</sub><sup>0,7</sup> f<sub>m</sub><sup>0,3</sup>", `${f2(f.k)} × ${f1(f.fb)}<sup>0,7</sup> × ${f1(f.fm)}<sup>0,3</sup>`, `${f2(f.fk)} MPa`); li("fd", `f<sub>d</sub> = f<sub>k</sub> / γ<sub>M</sub>${f.petit < 1 ? " × (0,7 + 3 A)" : ""}`, `${f2(f.fk)} / ${f1(I.gM)}${f.petit < 1 ? ` × (0,7 + 3 × ${f3(f.A)})` : ""}`, `${f3(f.fd)} MPa`);
    h3(c("t3")); li("combinaison", c("pire"), quel(P), ""); li("poussee", c("poussee_methode"), "", `H = ${f1(P.H)} kN`); li("demi", "δ = max(|e<sub>i</sub>| + N<sub>i</sub> / (2 b f<sub>d</sub>)) ≤ e / 2", `${f2(P.d * 100)} / ${f2(E.e / 2)}`, tx("L"));
    if (I.appui === "culee") { const q = K.P, z = K.S; h3(c("t4")); li("culee_poids", "W = γ B H<sub>c</sub> b", `${f1(I.gm)} × ${f2(I.B)} × ${f2(I.Hc)} × ${f2(I.b)}`, `${f1(K.W)} kN`); li("culee_ecart", "e<sub>c</sub> = (H z<sub>h</sub> − V z<sub>v</sub>) / N", `(${f1(q.c.H)} × ${f3(K.bras)} − ${f1(q.Vv)} × ${f3(K.zv)}) / ${f1(q.N)}`, `${f3(q.ec)} m`); li("culee_base", "|e<sub>c</sub>| + N / (2 b f<sub>d</sub>) ≤ B / 2", `${f3(Math.abs(q.ec))} + ${f3(q.n)}`, `${f3(Math.abs(q.ec) + q.n)} m ; ${tx("C")}`); li("glissement", "H / ((f<sub>v0</sub> l<sub>c</sub> b + 0,4 N) / γ<sub>M</sub>)", `${f1(z.c.H)} / ${f1(z.R)}`, tx("S")); }
    if (I.appui === "tirant") { h3(c("t5")); li("tirant", "(H / b) s / (π Ø² / 4 × f<sub>y</sub>)", `${f1(K.F)} / ${f1(K.R)}`, tx("T")); }
    $("calcul").innerHTML = html();
  }
  return {
    champs, modes: ["repartie", "ponctuelle"], visible: { repartie: ["g", "q"], ponctuelle: ["g", "q", "Q", "xq"] }, choix: CHOIX, caches: (E, m, C) => [...(C.matiere === "connue" ? ["fb", "fm"] : ["fk"]), ...(C.appui === "culee" ? [] : ["B", "Hc", "Ns", "fv0"]), ...(C.appui === "tirant" ? [] : ["ot", "nt", "fyt"])],
    aides: { arc: liste(t, "sain", CHOIX.sain), maconnerie: liste(t, "matiere", CHOIX.matiere), culee: liste(t, "appui", CHOIX.appui) }, genres: { L0: "portee_courte", e: "epaisseur", fb: "bloc", fm: "mortier", fk: "maconnerie", g: "charge", q: "charge", Q: "charge" },
    evaluer(E_, mode_) { const g = [E, mode]; E = E_; mode = mode_; const I = donnees(), non = erreurs().length; [E, mode] = g; return non ? null : verifier(I).V; },
    entrees(E_, mode_) { E = E_; mode = mode_; return donnees(); },
    calculer(E_, mode_) {
      E = E_; mode = mode_; const l = erreurs(), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)); if (l.length) return { bloque: l };
      const I = donnees(), r = verifier(I); si(I.appui === "autre", "poussee_libre", { h: fr(r.Hmax / I.b, 1) }); si(I.appui === "tirant", "tirant"); si(I.f0 < I.L0 / 8, "plat"); si(I.appui === "culee" && I.Ns > 0, "charge_culee"); si(I.matiere === "connue", "moellons"); si(mode === "ponctuelle" && E.xq > E.L0, "ramenee");
      elevation(I, r); lesCas(I, r); deroule(I, r);
      const P = r.pire, resume = [["poussee", `${fr(r.Hmax / I.b, 1)} kN/m`], ["epaisseur", `${fr(P.d * 200, 1)} / ${fr(E.e, 0)} cm`, P.taux > 1 ? "non" : ""], ...(r.K?.P ? [["culee", `${fr(r.K.P.t, 2)} ; ${fr(r.K.S.t, 2)}`, Math.max(r.K.P.t, r.K.S.t) > 1 ? "non" : ""]] : []), ...(r.K?.F ? [["tirant", `${fr(r.K.F, 1)} / ${fr(r.K.R, 1)} kN`, r.K.F > r.K.R ? "non" : ""]] : [])];
      return { V: r.V, interne: [["reactions", P.st.S, P.P.reduce((s, p) => s + p[0], 0), "kN"]], resume, avis, adm: admissible(I), unite: t("unites." + mode), decimales: 1, lieu: mode === "ponctuelle", depart: { xq: I.xq }, glisser: (E, d, dx) => { E.xq = pas5(borne(d.xq + dx / ech, 0, E.L0)); } };
    },
  };
};
