// moteur-poutre.js — poutre rectangulaire ou en té sur deux appuis simples, aciers relevés (Eurocode 2).
import { qualifier, FCK_MIN, lisses, asMin, cadresFaibles, GC, GS, GG, GQ, ES, N, flexionTe, tranchantCadres, tranchantSans, fluage, retrait, courber, section, reprise, ancrage, appuis, diagM, maxi, fleches, cherche } from "./moteur.js";
import { resume, ROUE, CARRE } from "./moteur-usage.js";
import { flexion, tranchant, sansRenfort, largeurs, fctk, FTK_MIN } from "./moteur-carbone.js";
import { moise, profils, fleche, loge, gU, colle, combinaisons, ECLISSE } from "./moteur-moise.js";

// I : L, b, h, hf, beff, d, s, x en m ; As, Asw en m² ; g (hors poids propre), q en kN/m ; Q en kN ; k : multiplicateur de la charge étudiée
// Facultatifs : cg, cd (1 : la poutre continue à gauche, à droite), Ash, dh (chapeaux) ; na, phi, la, crosse (barres du bas à l'appui) ; Asp, dp (aciers ajoutés) ; carb { bf, t, n, x0 } (plats de carbone collés dessous), bande { t, b, s } (tissu en U), enr (enrobage des cadres) ; U { h, I, W, Av, G, fy } (deux U moisés, sans appui sur les murs), R (leurs attaches, voir moteur-moise.js)
export function verifier(I, k = 1, o = {}) {
  if (I.U && I.R && !(I.R.X.nf && I.R.X.nw)) I = regler(I, k);
  const te = I.beff > I.b && I.hf > 0, beff = te ? I.beff : I.b, hf = te ? I.hf : 0, n = o.n || N, L = I.L;
  const fcd = I.fck / GC, fyd = I.fyk / GS, fctm = 0.3 * I.fck ** (2 / 3), Ecm = 22000 * ((I.fck + 8) / 10) ** 0.3;
  const plus = I.Asp > 0, pp = 25 * I.b * (I.h - hf + (plus ? Math.max(0, I.dp + .04 - I.h) : 0)), g = pp + I.g + gU(I), ponct = I.mode === "ponctuelle", q = ponct ? I.q : I.q * k, Q = ponct ? I.Q * k : 0;
  const As = I.As + (plus ? I.Asp : 0), dm = plus ? (I.As * I.d + I.Asp * I.dp) / As : I.d;                    // aciers ajoutés : même acier, à plein, une fois le béton durci
  const R = flexionTe(As, dm, I.b, beff, te ? hf : I.h, fcd, fyd), T = tranchantCadres(I.Asw, I.s, I.b, I.d, I.fck, fcd, fyd);
  const cas = (gg, a, b) => ({ u: gg * g + a * q, P: Q ? [[b * Q, I.x]] : [], r: [] }), elu = cas(GG, GQ, GQ), qp = cas(1, I.psi2, I.psi2);
  const H = I.Ash > 0 && (I.cg || I.cd) ? flexionTe(I.Ash, I.dh, I.b, I.b, I.h, fcd, fyd) : null, souple = H && H.xd <= .25;      // 5.6.2 : rotation possible sans calcul si x/d ≤ 0,25
  const { m: Ma, M } = reprise(diagM(L, elu, n), souple ? H.MRd : 0, I.cg, I.cd), [Ag, Ad] = appuis(L, elu), dV = ((I.cg || 0) - (I.cd || 0)) * Ma / L, MEd = maxi(M), VEd = Math.max(Ag + dV, Ad - dV);
  const base = { H, souple, Ma, As, te, bw: I.b, beff, hf, fcd, fyd, fctm, Ecm, g, q, Q, R, T, elu, M, MEd, VEd }, cb = I.carb ? flexion(I, base) : null, bd = I.bande ? tranchant(I, base) : null, VRd = bd ? bd.VRd : T.VRd, um = I.U ? moise(I, base) : null, Mb = um ? maxi(um.M) : MEd;
  const V = [...(cb ? cb.V : [{ id: "M", taux: Mb / R.MRd, a: Mb, b: R.MRd, u: "kN·m", r: 1 }]), { id: "V", taux: VEd / VRd, a: VEd, b: VRd, u: "kN", r: 1 }, ...(cb || bd ? [sansRenfort(I, base)] : [])];
  const Vs = Math.max(I.cg ? 0 : Ag + dV, I.cd ? 0 : Ad - dV), K = I.na && Vs > 0 ? ancrage(Vs, T, I.na, I.phi, I.la, I.fck, fyd, I.crosse) : null;
  if (K) V.push({ id: "K", taux: K.taux, a: K.lbd * 100, b: I.la * 100, u: "cm", r: 1 });
  const VRc = tranchantSans((I.na && I.n ? Math.min(1, I.na / I.n) : 1) * I.As, I.b, I.d, I.fck).VRd;          // béton seul (6.2.2), avec les barres qui arrivent sur l'appui
  if (I.mode === "repartie" && !o.mobile) {                                // charges mobiles : l'essieu entier sur l'élément, en un point (prudent) ; Qk seule
    const calcul = (Q, q, x) => verifier({ ...I, mode: "ponctuelle", Q, q, x }, 1, { n: 120, sansFleche: true, mobile: true }).V;
    if (I.chariot) V.push(...resume("h", [L / 2, ROUE / 2].map(x => calcul(I.chariot.phi * I.chariot.axe, q, x)))); if (I.Qk > 0 && !o.sansQk) V.push(...resume("k", [L / 2, CARRE / 2].map(x => calcul(I.Qk, 0, x))));
  }
  const r = { V, um, Mb, cb, bd, VRd, H, souple, VRc, Ma, K, As, dm, te, bw: I.b, beff, hf, fcd, fyd, fctm, Ecm, pp, g, q, Q, R, T, elu, qp, M, MEd, VEd };
  if (um || !o.sansFleche) {
    const perim = beff + (te ? beff - I.b : 0) + 2 * (I.h - hf) + (te ? 0 : I.b), h0 = 2 * (beff * hf + I.b * (I.h - hf)) / perim * 1000;   // te : dessus et dessous de dalle, joues, sans le dessous de l'âme
    const phi = fluage(I.fck, h0), E = Ecm / (1 + phi), hs = te ? hf : 0, ret = retrait(I.fck, h0);
    const s0 = section(As, dm, beff, I.b, hs, I.h, ES / Ecm), s = courber(section(As, dm, beff, I.b, hs, I.h, ES / E), As, dm, ret.cs, E);
    if (um) { um.S = profils(I, { ...base, VRc }, um, E * s.I2); um.colle = { ici: colle(I, base, Ecm), milieu: colle(I, base, Ecm, I.h / 2), libre: um.EIu + um.EIb }; V.push(...um.S.V); }
    if (!o.sansFleche) {
    r.phi = phi; r.ret = ret; r.E = E; r.s = s; r.Mcr = fctm * 1000 * s0.I1 / (I.h - s0.x1); r.f = fleches(L, qp, g, s, r.Mcr, E);
    if (cb) {                                                              // carbone : la flèche des charges permanentes est déjà prise sans lui ; il ne raidit que pour la suite, compté en section d'acier équivalente ; le retrait est déjà pris, lui aussi
      const eq = cb.Af * cb.Ed / ES, A = As + eq, dc = (As * dm + eq * I.h) / A, sc = { ...section(A, dc, beff, I.b, hs, I.h, ES / E), k1: s.k1, k2: s.k2 }, fc = fleches(L, qp, g, sc, r.Mcr, E), sans = r.f, vides = fleches(L, { u: g, P: [], r: [] }, g, s, r.Mcr, E).w, videc = fleches(L, { u: g, P: [], r: [] }, g, sc, r.Mcr, E).w;
      const w = fc.w.map((x, i) => vides[i] + x - videc[i]); r.f = { ...sans, w, max: maxi(w), ajout: fc.ajout, sans: sans.max };
    }
    if (um) r.f = fleche(I, r, um);
    V.push({ id: "F", taux: r.f.max / r.f.l250, a: r.f.max, b: r.f.l250, u: "mm", r: 0 }, { id: "A", taux: r.f.ajout / r.f.l500, a: r.f.ajout, b: r.f.l500, u: "mm", r: 0 });
    }
  }
  qualifier(V, [[um && !loge(I), ["U"], "hors"], [um && cadresFaibles(I.Asw, I.s, I.b, I.d, I.fck, I.fyk), ["lS"], "hors"], [um && (I.cg || I.cd), ["U"], "nonv", "moise_continu"], [I.fck < FCK_MIN, null, "hors", "beton"], [!(cb || R).plast || As < asMin(fctm, I.fyk, I.b, dm) || cb && !largeurs(I), ["M"], "hors"], [bd && (!bd.pas || !bd.suit || Ma > 0), ["V"], "hors"], [(cb || bd) && fctk(I.fck) < FTK_MIN, [cb ? "M" : "V"], "nonv", "carbone_beton"], [cadresFaibles(I.Asw, I.s, I.b, I.d, I.fck, I.fyk), ["V"], "hors"], [lisses(I), [K ? "K" : "V"], "nonv", I.barre]]);
  return r;
}
// Nombres de boulons d'éclisse laissés au choix du site (0) : les moins nombreux qui conviennent, sinon les meilleurs
export function regler(I, k = 1) {
  const avec = ([nf, nw]) => ({ ...I, R: { ...I.R, X: { ...I.R.X, nf, nw } } }), l = combinaisons(I.R); let m = null;
  for (const c of l) { const J = avec(c), r = verifier(J, k, { sansFleche: true, n: 120 }); if (!r.um.S.X) return J; const t = maxi(r.V.filter(v => ECLISSE.has(v.d || v.id)).map(v => v.taux)); if (t <= 1) return J; if (!m || t < m.t - 1e-9) m = { t, J }; }
  return m.J;
}
// Même U, éclisse à d'autres places et avec d'autres nombres de boulons par aile : taux de l'éclisse seule
export const placer = (I, places, nombres) => places.map(p => { const f = nf => { const r = verifier({ ...I, R: { ...I.R, eclisse: "oui", pmax: 1e9, pos: p, X: { ...I.R.X, nf, nw: 0 } } }, 1, { sansFleche: true, n: 120, sansQk: true }), S = r.um.S; return { nw: S.X.nw, taux: maxi(S.V.filter(v => ECLISSE.has(v.id) && (v.id !== "xG" || v.taux > 1)).map(v => v.taux)), part: S.X.M / (S.M / 2) }; }, l = nombres.map(f); return { p, part: l[0].part, l }; });
// Journal du calcul, lu par la page, par la note et par les contrôles. Une étape : { cle (nom : calcul.cle ; règle : textes/0-regles.md), f (formule), app (application, {x} : valeur de e), e : { x: [valeur, décimales] }, res : [[valeur, décimales, unité]], refaire }
// « refaire » recalcule le résultat d'après la formule écrite, sans passer par « verifier » : controles/lancer.mjs compare les deux sur des poutres tirées au hasard.
export function journal(I, r) {
  const v = id => r.V.find(x => x.id === id), taux = id => [[v(id).taux, 2, "taux"]], P = I.mode === "ponctuelle", R = r.R, T = r.T, K = r.K, l = [];
  const pas = (cle, f, app, e, res, refaire) => l.push({ cle, f, app, e, res, refaire }), titre = t => l.push({ titre: t });
  const rapport = (cle, f, id, a, b, d = 1, u = "") => pas(cle, f, `{a} / {b}${u}`, { a: [a, d], b: [b, d] }, taux(id), () => a / b);
  titre("t1");
  pas("poids", r.te ? "25 b (h − h<sub>f</sub>)" : "25 b h", `25 × {b} × {h}${I.Asp ? ", et le béton ajouté sous la poutre" : ""}`, { b: [I.b, 2], h: [I.h - r.hf, 2] }, [[r.pp, 2, "kN/m"]], I.Asp ? null : () => 25 * I.b * (I.h - r.hf));
  pas("permanent", "g<sub>tot</sub>", I.U ? "{p} + {g} + {u}" : "{p} + {g}", { p: [r.pp, 2], g: [I.g, 2], u: [gU(I), 2] }, [[r.g, 2, "kN/m"]], () => r.pp + I.g + (I.U ? 2 * I.U.G * .00981 : 0));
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
  const cb = r.cb, bd = r.bd, um = r.um; if (!cb && !um) rapport("flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", "M", r.MEd, R.MRd);
  titre("t3");
  pas("cadres", "V<sub>Rd,s</sub> = (A<sub>sw</sub> / s) 0,9 d f<sub>yd</sub> × 2,5", "{A} cm² / {s} m × 0,9 × {d} m × {f} MPa × 2,5", { A: [I.Asw * 1e4, 2], s: [I.s, 2], d: [I.d, 3], f: [r.fyd, 0] }, [[T.VRds, 1, "kN"]], () => I.Asw / I.s * .9 * I.d * r.fyd * 1000 * 2.5);
  pas("bielles", "V<sub>Rd,max</sub> = b 0,9 d ν<sub>1</sub> f<sub>cd</sub> / (2,5 + 0,4), ν<sub>1</sub> = 0,6 (1 − f<sub>ck</sub> / 250)", "{b} m × 0,9 × {d} m × {n} × {f} MPa / 2,9", { b: [I.b, 3], d: [I.d, 3], n: [.6 * (1 - I.fck / 250), 3], f: [r.fcd, 2] }, [[T.VRdmax, 1, "kN"]], () => I.b * .9 * I.d * .6 * (1 - I.fck / 250) * r.fcd * 1000 / 2.9);
  if (!bd) rapport("effort_tranchant", "V<sub>Ed</sub> / min(V<sub>Rd,s</sub> ; V<sub>Rd,max</sub>)", "V", r.VEd, T.VRd);
  if (K) {
    pas("ancrer", "F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2 (9.2.1.4)", "cot θ = {c}", { c: [K.cot, 2] }, [[K.F, 1, "kN"]]);
    pas("longueur", "l<sub>bd</sub> = Ø σ<sub>sd</sub> / (4 f<sub>bd</sub>), au moins l<sub>b,min</sub> (8.4.4)", "σ<sub>sd</sub> = {s} MPa ; f<sub>bd</sub> = {f} MPa ; {l} cm pour {a}", { s: [K.sig, 0], f: [K.fbd, 2], l: [K.lbd * 100, 0], a: [I.la * 100, 0] }, taux("K"), () => Math.max(Math.max(I.crosse ? .7 * I.phi * K.sig / (4 * K.fbd) : I.phi * K.sig / (4 * K.fbd), K.lmin) / I.la, K.sig / r.fyd));
  }
  if (um) {
    const S = um.S, U = I.U; titre("tu");
    pas("u_acier", "2 E I des U", "2 × 210 GPa × {i} cm⁴", { i: [U.I * 1e8, 0] }, [[um.EIu, 1, "MN·m²"]], () => 2 * 210000 * U.I);
    pas("u_beton", "E I de la poutre fissurée", "béton jeune ; béton flué", {}, [[um.EIb, 1, "MN·m²"], [S.EIl, 1, "MN·m²"]]);
    pas("u_part", "part des U = 2 E I<sub>U</sub> / (2 E I<sub>U</sub> + E I<sub>poutre</sub>)", "{u} / ({u} + {b}) ; {u} / ({u} + {l})", { u: [um.EIu, 1], b: [um.EIb, 1], l: [S.EIl, 1] }, [[um.p, 2, ""], [S.p, 2, ""]], () => [um.EIu / (um.EIu + um.EIb), um.EIu / (um.EIu + S.EIl)]);
    pas("u_moment", "M<sub>Ed</sub> resté dans la poutre", "{m} kN·m avec toute la charge", { m: [r.MEd, 1] }, [[r.Mb, 1, "kN·m"]]);
    rapport("u_flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>, poutre", "M", r.Mb, R.MRd);
    if (I.R) pas("u_perce", "W d'un U percé, un trou par section", "W entier : {w} cm³", { w: [U.W * 1e6, 1] }, [[S.W * 1e6, 1, "cm³"]]);
    rapport("u_profil", "M / (2 W f<sub>y</sub>), dans les U", "U", S.M, S.MRd);
    rapport("u_tranchant", "V / (2 A<sub>v</sub> f<sub>y</sub> / √3), dans les U", "W", S.bout, S.VRd);
    pas("u_bout", "effort à rendre à la poutre, à chaque bout", "{p} × {v} kN", { p: [S.p, 2], v: [um.Va, 1] }, [[S.bout, 1, "kN"]], () => S.p * um.Va);
    if (I.R) {
      const B = S.B, F = um.F, R = I.R, X = S.X, mm = 1000; titre("tl");
      pas("u_trous", "trou du bas à 2 cm au-dessus des barres, au moins", "dessus des barres à {l} mm du dessus de la poutre ; U posé à {y} mm", { l: [R.lit * mm, 0], y: [F.y0 * mm, 0] }, [[F.haut * mm, 0, "mm"], [F.bas * mm, 0, "mm"]]);
      pas("u_pression", "√(A<sub>c1</sub> / A<sub>c0</sub>) f<sub>cd</sub>, avec A<sub>c1</sub> / A<sub>c0</sub> = 3", "√3 × {f} MPa", { f: [I.fck / 1.5, 2] }, [[B.q / R.db, 1, "MPa"]], () => Math.sqrt(3) * I.fck / 1.5);
      pas("u_goujon", "F<sup>2</sup> / 2q + F e = M<sub>p</sub>, avec M<sub>p</sub> = f<sub>yd</sub> d<sub>s</sub>³ / 6", "q = {q} N/mm ; e = {e} mm ; M<sub>p</sub> = {m} N·m", { q: [B.q, 0], e: [B.e, 2], m: [B.Mp / mm, 0] }, [[B.Fc, 1, "kN"]], () => Math.min(B.q * I.b * 500, B.q * (Math.sqrt(B.e ** 2 + 2 * B.Mp / B.q) - B.e)) / 1000);
      pas("u_boulon", "min(béton et flexion ; α<sub>v</sub> f<sub>ub</sub> A<sub>s</sub> / 1,25 ; pression sur l'âme du U)", "min({c} ; {a} ; {p})", { c: [B.Fc, 1], a: [B.Fa, 1], p: [B.Fp, 1] }, [[B.FRd, 1, "kN"]], () => Math.min(B.Fc, B.Fa, B.Fp));
      rapport("u_courant", "effort d'un boulon courant, par joue / F<sub>Rd</sub>", "lB", S.FB, B.FRd);
      rapport("u_bouts", "effort d'un boulon des bouts, par joue / F<sub>Rd</sub>", "lE", S.Fe, B.FRd);
      pas("u_suspentes", "part des cadres prise par V<sub>Ed</sub> + effort des bouts / (A<sub>sw</sub> / s × l<sub>z</sub> f<sub>yd</sub>)", "{t} + {v} / {f} ; l<sub>z</sub> = {z} cm", { t: [S.tV, 2], v: [S.bout, 1], f: [S.Fs, 1], z: [S.lz * 100, 1] }, taux("lS"), () => S.tV + S.bout / S.Fs);
      pas("u_colle", "E I si rien ne glissait, pour comparer", "boulons seuls : {a} MN·m² ; collé, U à mi-hauteur : {b} MN·m²", { a: [um.colle.libre, 1], b: [um.colle.milieu, 1] }, [[um.colle.ici, 1, "MN·m²"]]);
      if (X) {
        titre("te");
        pas("moment_eclisse", "M d'un U, au bord de l'éclisse", "éclisse à {z} m ; V = {v} kN", { z: [X.z, 2], v: [X.V, 1] }, [[X.M, 1, "kN·m"]]);
        pas("effort_aile", "contrainte moyenne × section nette du plat d'aile", "", {}, [[X.N, 1, "kN"]]);
        rapport("plat", "contrainte la plus forte / f<sub>y</sub> des plats", "xP", X.sig, X.fp, 0, " MPa");
        rapport("boulon_eclisse", "effort par boulon d'aile / F<sub>Rd</sub>", "xB", X.F, X.FRd);
        rapport("boulon_ame", "effort par boulon d'âme / F<sub>Rd</sub>", "xW", X.Fa, X.FaRd);
        rapport("section_nette", "M / (W<sub>net</sub> f<sub>y</sub>), U percé", "xN", X.M, X.MnRd);
      }
    }
  }
  if (cb || bd) titre("tc");
  if (cb) {
    const c = I.carb, u = cb.u, a = cb.a, N1 = v("N"), mm = 1000;
    pas("c_section", "A<sub>f</sub> = n b<sub>f</sub> t<sub>f</sub>", "{n} × {b} × {t} mm", { n: [c.n, 0], b: [c.bf * mm, 0], t: [c.t * mm, 1] }, [[cb.Af * 1e6, 0, "mm²"]], () => c.n * c.bf * c.t * 1e6);
    pas("c_initial", "ε<sub>i</sub> = M<sub>0</sub> (h − x) / (E<sub>c,eff</sub> I)", "M<sub>0</sub> = {m} kN·m, charges permanentes seules", { m: [cb.M0, 1] }, [[cb.ei * mm, 2, "‰"]]);
    pas("c_deformation", "ε<sub>f</sub> ≤ min(ε<sub>fk</sub> / γ ; 8 ‰)", "acier : ε<sub>s</sub> = {s} ‰ ; béton : ε<sub>c</sub> = {c} ‰ ; x = {x} cm", { s: [u.es * mm, 2], c: [u.ec * mm, 2], x: [u.x * 100, 1] }, [[u.ef * mm, 2, "‰"]]);
    pas("c_traction", "F<sub>f</sub> = A<sub>f</sub> E<sub>fd</sub> ε<sub>f</sub>", "{A} mm² × {E} GPa × {e} ‰", { A: [cb.Af * 1e6, 0], E: [cb.Ed / 1000, 1], e: [u.ef * mm, 2] }, [[u.Ff, 1, "kN"]], () => cb.Af * cb.Ed * u.ef * 1000);
    pas("c_mrd", "M<sub>Rd</sub>, avec A<sub>s</sub> σ<sub>s</sub> et F<sub>f</sub>", "sans carbone : {m} kN·m", { m: [R.MRd, 1] }, [[cb.MRd, 1, "kN·m"]]);
    rapport("c_flexion", "M<sub>Ed</sub> / M<sub>Rd</sub>", "M", r.MEd, cb.MRd);
    if (cb.dec) pas("c_decollement", "τ<sub>m</sub> + τ<sub>sc</sub> ≤ min(4,5 f<sub>ctk</sub> / 1,5 ; 2)", "τ<sub>m</sub> = {m} MPa ; τ<sub>sc</sub> = {s} MPa ; limite : {l} MPa", { m: [cb.dec.tm, 2], s: [cb.dec.tsc, 2], l: [cb.taulim, 2] }, [[cb.dec.tau, 2, "MPa"]], () => cb.dec.tm + cb.dec.tsc);
    pas("c_longueur", "l<sub>t</sub>, au-delà de la section où M<sub>Ed</sub> = M<sub>Rd</sub> sans carbone, moins z cot θ / 2 ; au moins 50 cm", "{p} m − {a} m − {o} m", { p: [cb.xa, 2], a: [cb.al, 2], o: [cb.x0, 2] }, [[cb.lt, 2, "m"]], () => cb.xa - cb.al - cb.x0);
    pas("c_ancrage", "F<sub>f</sub> ≤ T<sub>k,max</sub> = 0,5 k<sub>b</sub> b<sub>f</sub> √(E<sub>fd</sub> t<sub>f</sub> f<sub>ctk</sub>)", "F<sub>f</sub> = {f} kN ; T<sub>k</sub> = {t} kN, pour l<sub>t,max</sub> = {l} mm", { f: [a.Ff, 1], t: [cb.Tk, 1], l: [cb.lmax * mm, 0] }, [[N1.taux, 2, "taux"]]);
    if (cb.serv) pas("c_service", "σ<sub>c</sub> ≤ 0,6 f<sub>ck</sub> et 0,45 f<sub>ck</sub> ; σ<sub>s</sub> ≤ 0,8 f<sub>yk</sub> ; σ<sub>f</sub> ≤ 0,72 f<sub>yk</sub>", "béton : {a} et {b} MPa ; acier : {s} MPa ; carbone : {f} MPa", { a: [cb.serv[0][1], 1], b: [cb.serv[1][1], 1], s: [cb.serv[2][1], 0], f: [cb.serv[3][1], 0] }, taux("S"));
  }
  if (bd) {
    const w = I.bande;
    pas("c_bandes", "V<sub>Rd,f</sub> = 2 t<sub>f</sub> (b<sub>f</sub> / s<sub>f</sub>) z<sub>f</sub> σ<sub>f</sub>", "2 × {t} mm × {b} / {s} × {z} m × {f} MPa", { t: [w.t * 1000, 3], b: [w.b * 100, 0], s: [w.s * 100, 0], z: [bd.z, 3], f: [bd.sig, 0] }, [[bd.VRdf, 1, "kN"]], () => 2 * w.t * w.b / w.s * bd.z * bd.sig * 1000);
    pas("c_vrd", "V<sub>Rd</sub> = min(V<sub>Rd,s</sub> + V<sub>Rd,f</sub> ; V<sub>Rd,max</sub>)", "min({s} + {f} ; {m})", { s: [T.VRds, 1], f: [bd.VRdf, 1], m: [T.VRdmax, 1] }, [[bd.VRd, 1, "kN"]], () => Math.min(T.VRds + bd.VRdf, T.VRdmax));
    rapport("c_tranchant", "V<sub>Ed</sub> / V<sub>Rd</sub>", "V", r.VEd, bd.VRd);
  }
  if (cb || bd) { const s = v("R"); pas("c_sans", s.u === "kN" ? "V(G + Q) / V<sub>Rd</sub>, sans carbone" : "M(G + Q) / M<sub>Rd</sub>, sans carbone", "{a} / {b}", { a: [s.a, 1], b: [s.b, 1] }, taux("R"), () => s.a / s.b); }
  if (!r.f) return l;
  titre("t4");
  pas("module", "E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)", "{E} / (1 + {p})", { E: [r.Ecm, 0], p: [r.phi, 2] }, [[r.E / 1000, 1, "GPa"]], () => r.Ecm / (1 + r.phi) / 1000);
  pas("fissuration", "M<sub>cr</sub> = f<sub>ctm</sub> I<sub>1</sub> / (h − x<sub>1</sub>)", "f<sub>ctm</sub> = {f} MPa", { f: [r.fctm, 2] }, [[r.Mcr, 1, "kN·m"]]);
  pas("retrait", "ε<sub>cs</sub> = k<sub>h</sub> ε<sub>cd,0</sub> + ε<sub>ca</sub>", "{k} × {c} ‰ + {a} ‰", { k: [r.ret.kh, 2], c: [r.ret.cd0 * 1000, 3], a: [r.ret.ca * 1000, 3] }, [[r.ret.cs * 1000, 2, "‰"]], () => (r.ret.kh * r.ret.cd0 + r.ret.ca) * 1000);
  pas("courbure", "1 / r<sub>cs</sub> = ε<sub>cs</sub> (E<sub>s</sub> / E<sub>c,eff</sub>) A<sub>s</sub> (d − x) / I", "section non fissurée, puis fissurée", {}, [[r.s.k1 * 1000, 2, "‰/m"], [r.s.k2 * 1000, 2, "‰/m"]], () => [[r.s.x1, r.s.I1], [r.s.x2, r.s.I2]].map(([x, J]) => r.ret.cs * ES / r.E * r.As * (r.dm - x) / J * 1000));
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
