// moteur-poutre.js — poutre rectangulaire ou en té sur deux appuis simples, aciers relevés (Eurocode 2).
import { qualifier, FCK_MIN, lisses, asMin, cadresFaibles, GC, GS, GG, GQ, ES, N, flexionTe, tranchantCadres, tranchantSans, fluage, section, reprise, ancrage, appuis, diagM, maxi, fleches, cherche } from "./moteur.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";

// I : L, b, h, hf, beff, d, s, x en m ; As, Asw en m² ; g (hors poids propre), q en kN/m ; Q en kN ; k : multiplicateur de la charge étudiée
// Facultatifs : cg, cd (1 : la poutre continue à gauche, à droite), Ash, dh (chapeaux) ; na, phi, la, crosse (barres du bas à l'appui) ; Asp, dp (aciers ajoutés)
export function verifier(I, k = 1, o = {}) {
  const te = I.beff > I.b && I.hf > 0, beff = te ? I.beff : I.b, hf = te ? I.hf : 0, n = o.n || N, L = I.L;
  const fcd = I.fck / GC, fyd = I.fyk / GS, fctm = 0.3 * I.fck ** (2 / 3), Ecm = 22000 * ((I.fck + 8) / 10) ** 0.3;
  const plus = I.Asp > 0, pp = 25 * I.b * (I.h - hf + (plus ? Math.max(0, I.dp + .04 - I.h) : 0)), g = pp + I.g, ponct = I.mode === "ponctuelle", q = ponct ? I.q : I.q * k, Q = ponct ? I.Q * k : 0;
  const As = I.As + (plus ? I.Asp : 0), dm = plus ? (I.As * I.d + I.Asp * I.dp) / As : I.d;                    // aciers ajoutés : même acier, à plein, une fois le béton durci
  const R = flexionTe(As, dm, I.b, beff, te ? hf : I.h, fcd, fyd), T = tranchantCadres(I.Asw, I.s, I.b, I.d, I.fck, fcd, fyd);
  const cas = (gg, a, b) => ({ u: gg * g + a * q, P: Q ? [[b * Q, I.x]] : [], r: [] }), elu = cas(GG, GQ, GQ), qp = cas(1, I.psi2, I.psi2);
  const H = I.Ash > 0 && (I.cg || I.cd) ? flexionTe(I.Ash, I.dh, I.b, I.b, I.h, fcd, fyd) : null, souple = H && H.xd <= .25;      // 5.6.2 : rotation possible sans calcul si x/d ≤ 0,25
  const { m: Ma, M } = reprise(diagM(L, elu, n), souple ? H.MRd : 0, I.cg, I.cd), [Ag, Ad] = appuis(L, elu), dV = ((I.cg || 0) - (I.cd || 0)) * Ma / L, MEd = maxi(M), VEd = Math.max(Ag + dV, Ad - dV);
  const V = [{ id: "M", taux: MEd / R.MRd, a: MEd, b: R.MRd, u: "kN·m", r: 1 }, { id: "V", taux: VEd / T.VRd, a: VEd, b: T.VRd, u: "kN", r: 1 }];
  const Vs = Math.max(I.cg ? 0 : Ag + dV, I.cd ? 0 : Ad - dV), K = I.na && Vs > 0 ? ancrage(Vs, T, I.na, I.phi, I.la, I.fck, fyd, I.crosse) : null;
  if (K) V.push({ id: "K", taux: K.taux, a: K.lbd * 100, b: I.la * 100, u: "cm", r: 1 });
  const VRc = tranchantSans((I.na && I.n ? Math.min(1, I.na / I.n) : 1) * I.As, I.b, I.d, I.fck).VRd;          // béton seul (6.2.2), avec les barres qui arrivent sur l'appui
  if (I.mode === "repartie" && !o.mobile) {                                // charges mobiles : l'essieu entier sur l'élément, en un point (prudent) ; Qk seule
    const calcul = (Q, q, x) => verifier({ ...I, mode: "ponctuelle", Q, q, x }, 1, { n: 120, sansFleche: true, mobile: true }).V;
    if (I.chariot) V.push(...resume("h", [L / 2, ROUE / 2].map(x => calcul(I.chariot.phi * I.chariot.axe, q, x)))); if (I.Qk > 0 && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(x => calcul(I.Qk, 0, x))));
  }
  const r = { V, H, souple, VRc, Ma, K, As, dm, te, bw: I.b, beff, hf, fcd, fyd, fctm, Ecm, pp, g, q, Q, R, T, elu, qp, M, MEd, VEd };
  if (!o.sansFleche) {
    const perim = beff + (te ? beff - I.b : 0) + 2 * (I.h - hf) + (te ? 0 : I.b), h0 = 2 * (beff * hf + I.b * (I.h - hf)) / perim * 1000;   // te : dessus et dessous de dalle, joues, sans le dessous de l'âme
    const phi = fluage(I.fck, h0), E = Ecm / (1 + phi), hs = te ? hf : 0;
    const s0 = section(As, dm, beff, I.b, hs, I.h, ES / Ecm), s = section(As, dm, beff, I.b, hs, I.h, ES / E);
    r.phi = phi; r.E = E; r.s = s; r.Mcr = fctm * 1000 * s0.I1 / (I.h - s0.x1); r.f = fleches(L, qp, g, s, r.Mcr, E);
    V.push({ id: "F", taux: r.f.max / r.f.l250, a: r.f.max, b: r.f.l250, u: "mm", r: 0 }, { id: "A", taux: r.f.ajout / r.f.l500, a: r.f.ajout, b: r.f.l500, u: "mm", r: 0 });
  }
  qualifier(V, [[I.fck < FCK_MIN, null, "hors", "beton"], [!R.plast || As < asMin(fctm, I.fyk, I.b, dm), ["M"], "hors"], [cadresFaibles(I.Asw, I.s, I.b, I.d, I.fck, I.fyk), ["V"], "hors"], [lisses(I), [K ? "K" : "V"], "nonv", I.barre]]);
  return r;
}
// Journal du calcul, lu par la page, par la note et par les contrôles. Une étape : { cle (nom : calcul.cle ; règle : textes/0-regles.md), f (formule), app (application, {x} : valeur de e), e : { x: [valeur, décimales] }, res : [[valeur, décimales, unité]], refaire }
// « refaire » recalcule le résultat d'après la formule écrite, sans passer par « verifier » : controles/lancer.mjs compare les deux sur des poutres tirées au hasard.
export function journal(I, r) {
  const v = id => r.V.find(x => x.id === id), taux = id => [[v(id).taux, 2, "taux"]], P = I.mode === "ponctuelle", R = r.R, T = r.T, K = r.K, l = [];
  const pas = (cle, f, app, e, res, refaire) => l.push({ cle, f, app, e, res, refaire }), titre = t => l.push({ titre: t });
  const rapport = (cle, f, id, a, b, d = 1, u = "") => pas(cle, f, `{a} / {b}${u}`, { a: [a, d], b: [b, d] }, taux(id), () => a / b);
  titre("t1");
  pas("poids", r.te ? "25 b (h − h<sub>f</sub>)" : "25 b h", `25 × {b} × {h}${I.Asp ? ", et le béton ajouté sous la poutre" : ""}`, { b: [I.b, 2], h: [I.h - r.hf, 2] }, [[r.pp, 2, "kN/m"]], I.Asp ? null : () => 25 * I.b * (I.h - r.hf));
  pas("permanent", "g<sub>tot</sub>", "{p} + {g}", { p: [r.pp, 2], g: [I.g, 2] }, [[r.g, 2, "kN/m"]], () => r.pp + I.g);
  if (P) pas("moment", "M<sub>Ed</sub>, avec 1,35 g<sub>tot</sub> + 1,5 q et 1,5 Q", "{u} kN/m sur {L} m, et {Q} kN à {x} m", { u: [r.elu.u, 1], L: [I.L, 2], Q: [GQ * r.Q, 1], x: [I.x, 2] }, [[r.MEd, 1, "kN·m"]]);
  else pas("moment", `M<sub>Ed</sub> = (1,35 g<sub>tot</sub> + 1,5 q) L² / 8${r.Ma > 0 ? ", moins la part des appuis" : ""}`, `{u} × {L}² / 8${r.Ma > 0 ? " = {m} kN·m, moins la part des chapeaux" : ""}`, { u: [r.elu.u, 1], L: [I.L, 2], m: [r.elu.u * I.L ** 2 / 8, 1] }, [[r.MEd, 1, "kN·m"]], r.Ma > 0 ? null : () => (GG * r.g + GQ * r.q) * I.L ** 2 / 8);
  pas("tranchant", "V<sub>Ed</sub>, à l'appui le plus chargé", "", {}, [[r.VEd, 1, "kN"]], P || r.Ma > 0 ? null : () => (GG * r.g + GQ * r.q) * I.L / 2);
  titre("t2");
  pas("resistances", "f<sub>cd</sub> = f<sub>ck</sub> / 1,5 ; f<sub>yd</sub> = f<sub>yk</sub> / 1,15", "{c} / 1,5 ; {s} / 1,15", { c: [I.fck, 1], s: [I.fyk, 0] }, [[r.fcd, 1, "MPa"], [r.fyd, 0, "MPa"]], () => [I.fck / 1.5, I.fyk / 1.15]);
  pas("section", "A<sub>s</sub> = n π Ø² / 4", `{n} Ø {o}${I.Asp ? " + {p} cm² ajoutés ; d moyen {dm} cm" : ""}`, { n: [I.n, 0], o: [I.phi * 1000, 1], p: [(I.Asp || 0) * 1e4, 2], dm: [r.dm * 100, 1] }, [[r.As * 1e4, 2, "cm²"]], () => (I.n * Math.PI * I.phi ** 2 / 4 + (I.Asp || 0)) * 1e4);
  pas("axe", "0,8 x b f<sub>cd</sub> = A<sub>s</sub> σ<sub>s</sub>", `x / d = {k}${R.ame ? " ; béton comprimé jusque dans l'âme" : ""}`, { k: [R.xd, 2] }, [[R.x * 100, 1, "cm"]], R.ame ? () => ((R.F - (r.beff - I.b) * r.hf * r.fcd * 1000) / (.8 * I.b * r.fcd * 1000)) * 100 : () => R.F / (.8 * r.beff * r.fcd * 1000) * 100);
  pas("sigma", "σ<sub>s</sub> = min(f<sub>yd</sub> ; 0,0035 E<sub>s</sub> (d − x) / x)", "min({f} ; 0,0035 × 200 000 × ({d} − {x}) / {x})", { f: [r.fyd, 0], d: [r.dm, 3], x: [R.x, 3] }, [[R.sig, 0, "MPa"]], () => Math.min(r.fyd, .0035 * ES * (r.dm - R.x) / R.x));
  pas("bras", R.ame ? "z, entre l'acier et la résultante du béton" : "z = d − 0,4 x", R.ame ? "" : "{d} − 0,4 × {x}", { d: [r.dm, 3], x: [R.x, 3] }, [[R.z, 3, "m"]], R.ame ? null : () => r.dm - .4 * R.x);
  pas("mrd", "M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z", "{A} cm² × {s} MPa × {z} m", { A: [r.As * 1e4, 2], s: [R.sig, 0], z: [R.z, 3] }, [[R.MRd, 1, "kN·m"]], () => r.As * R.sig * 1000 * R.z);
  if (r.Ma > 0) pas("chapeaux", "M<sub>a</sub> = min(M<sub>Rd</sub> des chapeaux ; la moitié du moment sans continuité)", "M<sub>Rd</sub> des chapeaux : {m} kN·m ; x / d = {k}", { m: [r.H.MRd, 1], k: [r.H.xd, 2] }, [[r.Ma, 1, "kN·m"]]);
  rapport("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", "M", r.MEd, R.MRd);
  titre("t3");
  pas("cadres", "V<sub>Rd,s</sub> = (A<sub>sw</sub> / s) 0,9 d f<sub>yd</sub> × 2,5", "{A} cm² / {s} m × 0,9 × {d} m × {f} MPa × 2,5", { A: [I.Asw * 1e4, 2], s: [I.s, 2], d: [I.d, 3], f: [r.fyd, 0] }, [[T.VRds, 1, "kN"]], () => I.Asw / I.s * .9 * I.d * r.fyd * 1000 * 2.5);
  pas("bielles", "V<sub>Rd,max</sub> = b 0,9 d ν<sub>1</sub> f<sub>cd</sub> / (2,5 + 0,4), ν<sub>1</sub> = 0,6 (1 − f<sub>ck</sub> / 250)", "{b} m × 0,9 × {d} m × {n} × {f} MPa / 2,9", { b: [I.b, 3], d: [I.d, 3], n: [.6 * (1 - I.fck / 250), 3], f: [r.fcd, 2] }, [[T.VRdmax, 1, "kN"]], () => I.b * .9 * I.d * .6 * (1 - I.fck / 250) * r.fcd * 1000 / 2.9);
  rapport("effort_tranchant", "V<sub>Ed</sub> / min(V<sub>Rd,s</sub> ; V<sub>Rd,max</sub>)", "V", r.VEd, T.VRd);
  if (K) {
    pas("ancrer", "F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2 (9.2.1.4)", "cot θ = {c}", { c: [K.cot, 2] }, [[K.F, 1, "kN"]]);
    pas("longueur", "l<sub>bd</sub> = Ø σ<sub>sd</sub> / (4 f<sub>bd</sub>), au moins l<sub>b,min</sub> (8.4.4)", "σ<sub>sd</sub> = {s} MPa ; f<sub>bd</sub> = {f} MPa ; {l} cm pour {a}", { s: [K.sig, 0], f: [K.fbd, 2], l: [K.lbd * 100, 0], a: [I.la * 100, 0] }, taux("K"), () => Math.max(Math.max(I.crosse ? .7 * I.phi * K.sig / (4 * K.fbd) : I.phi * K.sig / (4 * K.fbd), K.lmin) / I.la, K.sig / r.fyd));
  }
  if (!r.f) return l;
  titre("t4");
  pas("module", "E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)", "{E} / (1 + {p})", { E: [r.Ecm, 0], p: [r.phi, 2] }, [[r.E / 1000, 1, "GPa"]], () => r.Ecm / (1 + r.phi) / 1000);
  pas("fissuration", "M<sub>cr</sub> = f<sub>ctm</sub> I<sub>1</sub> / (h − x<sub>1</sub>)", "f<sub>ctm</sub> = {f} MPa", { f: [r.fctm, 2] }, [[r.Mcr, 1, "kN·m"]]);
  rapport("totale", "L / 250", "F", r.f.max, r.f.l250, 1, " mm"); rapport("ajoutee", "L / 500", "A", r.f.ajout, r.f.l500, 1, " mm");
  return l;
}
// Contrôle interne de la flexion : résultante du béton comprimé contre traction de l'acier (kN)
export const equilibre = r => { const R = r.R, f = r.fcd * 1000; return { Fc: R.ame ? (r.beff - r.bw) * r.hf * f + .8 * R.x * r.bw * f : .8 * R.x * r.beff * f, Fs: r.As * R.sig * 1000 }; };
export function admissible(I) {
  const J = { ...I, [I.mode === "ponctuelle" ? "Q" : "q"]: 1 }, max = sans => cherche(k => verifier(J, k, { sansFleche: sans, n: 240, sansQk: true }).V, 20);
  return { resistance: max(true), tout: max(false) };
}
// Armatures nécessaires sous la charge étudiée, et barres du commerce qui conviennent, de la plus juste à la plus forte.
// I.o, I.oc : diamètres relevés (mm) ; I.br : brins des cadres. Un seul diamètre par solution, deux lits au plus.
export const BARRES = [8, 10, 12, 14, 16, 20, 25, 32, 40], CADRES = [6, 8, 10, 12], JEU = .025;                 // JEU : écart libre entre barres, 8.2 : Ø, 20 mm, granulat (20 mm) + 5
const airem = o => Math.PI * o * o / 4 * 1e-6;
export function armatures(I, r) {
  const hf = r.hf || I.h, MR = (A, d) => flexionTe(A, d, I.b, r.beff, hf, r.fcd, r.fyd), lim = 0.0035 / (0.0035 + r.fyd / ES), d = I.d;
  const racine = (f, a, b) => { for (let i = 0; i < 60; i++) { const m = (a + b) / 2; f(m) ? a = m : b = m; } return (a + b) / 2; };
  const Amax = racine(A => MR(A, d).xd <= lim, 0, r.beff * I.h), possible = MR(Amax, d).MRd >= r.MEd, As = possible ? racine(A => MR(A, d).MRd < r.MEd, 0, Amax) : null;
  const min = Math.max(0.26 * r.fctm / I.fyk, 0.0013) * I.b * d, cadre = (I.oc || 8) / 1000, o0 = (I.o || I.phi * 1000) / 1000;
  const enrob = Math.min(.05, Math.max(.02, I.h - d - o0 / 2 - cadre)), libre = I.b - 2 * (enrob + cadre), choix = [];      // enrobage déduit du relevé
  if (possible) for (const o of BARRES) {
    const D = o / 1000, lit = Math.floor((libre + Math.max(D, JEU)) / (D + Math.max(D, JEU)) + 1e-9); if (lit < 2) continue;
    for (let n = 2; n <= 2 * lit; n++) {
      const haut = Math.max(0, n - lit), dn = d + o0 / 2 - D / 2 - haut / n * (D + Math.max(D, JEU)), A = n * airem(o), R = MR(A, dn);
      if (A >= min && R.MRd >= r.MEd) { if (R.xd <= lim) choix.push({ n, o, A, d: dn, lits: haut ? 2 : 1, MRd: R.MRd }); break; }
    }
  }
  choix.sort((a, b) => a.A - b.A);
  const cot = r.T.cot, bielles = r.VEd <= r.T.VRdmax, calcul = r.VEd > r.VRc ? r.VEd / (.9 * d * r.fyd * 1000 * cot) : 0, wmin = 0.08 * Math.sqrt(I.fck) / I.fyk * I.b, aw = Math.max(calcul, wmin), smax = .75 * d;
  const cadres = bielles ? CADRES.map(o => { const a = (I.br || 2) * airem(o), s = Math.floor(Math.min(a / aw, smax) * 100 + 1e-9) / 100; return { o, s, a: a / s }; }).filter(c => c.s >= .07) : [];
  return { possible, As, min, requis: possible ? Math.max(As, min) : null, choix: choix.slice(0, 5), calcul, wmin, aw, smax, bielles, cadres };
}
