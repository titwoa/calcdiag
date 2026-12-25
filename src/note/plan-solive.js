// plan-solive.js — plan A3 d'une poutre en bois et de son renfort : ensemble, coupes, éclisse et pièces à percer, à l'échelle, avec la nomenclature. Longueurs réelles en mm.
import { AXE, CACHE, FIN, FORT, MOYEN, boulon, dessin, feuille, hexagone, nombre, ranger } from "./plan.js";
const ECH = e => `Éch. 1:${nombre(e)}`;
export function planSolive({ I, r, C, E, ecrou, classe }, t, l, h) {
  const v = (k, o) => t("plan." + k, o), mm = x => x * 1000, L = mm(I.L), b = mm(I.b), H = mm(I.h), la = mm(I.la), R = I.R, S = r.S, U = S?.genre === "U", n = R?.n || 0, F = r.F, y0 = F ? mm(F.y0) : 0, hs = S ? mm(S.h) : 0, P = r.X, mur = R?.appui !== "poutre", db = R?.db, tw = U ? mm(S.tw) : S ? mm(S.t) : 0, tf = U ? mm(S.tf) : 0, bs = U ? mm(S.b) : tw, d = +C.diam;
  const cols = P ? Array.from({ length: P.nc }, (_, i) => P.e1 + i * P.pw) : [], ailes = P ? Array.from({ length: P.nf }, (_, i) => P.e1 + i * P.p1) : [], J = 2.5, yw = P ? [(hs - P.p2) / 2, (hs + P.p2) / 2] : [], axe = P ? bs - P.ef : 0;
  const debut = S && !mur ? 0 : -la, coupes = P ? r.D.x.map(mm) : [], deb = [debut, ...coupes, L - debut], pieces = deb.slice(1).map((q, i) => q - deb[i] - (i ? J : 0) - (i < coupes.length ? J : 0));
  const uniques = []; for (const p of pieces) { const u = uniques.find(q => Math.abs(q.l - p) < .6); u ? u.n++ : uniques.push({ l: p, n: 1 }); } const rep = p => uniques.findIndex(q => Math.abs(q.l - p) < .6) + 1, nU = S ? uniques.length : 0, nE = coupes.length * n;

  const ensemble = e => {                                          // élévation
    const D = dessin(v(n > 1 ? "elevation2" : "elevation"), ECH(e)), k = 1 / e, X = x => x * k, Y = y => y * k; for (const x of [-la, L]) D.rect(X(x), Y(H), la * k, 6, 0, "url(#beton-m)").ligne(X(x), Y(H), X(x), Y(H) + 6, MOYEN).ligne(X(x + la), Y(H), X(x + la), Y(H) + 6, MOYEN);
    D.rect(X(-la), 0, (L + 2 * la) * k, H * k, FORT, "#fff"); let y = Y(H) + 20;
    if (S) {
      D.rect(X(debut), Y(y0), (L - 2 * debut) * k, hs * k, MOYEN, "#fff"); if (U) for (const q of [y0 + tf, y0 + hs - tf]) D.ligne(X(debut), Y(q), X(L - debut), Y(q));
      for (const c of coupes) D.rect(X(c - P.long / 2), Y(y0 + (hs - P.hp) / 2), P.long * k, P.hp * k, MOYEN, "#fff").rect(X(c - P.long / 2), Y(y0 + hs), P.long * k, Math.max(.5, E.tp * k), MOYEN, "#fff").ligne(X(c), Y(y0), X(c), Y(y0 + hs), MOYEN, CACHE), P.deux && D.rect(X(c - P.long / 2), Y(y0) - Math.max(.5, E.tp * k), P.long * k, Math.max(.5, E.tp * k), MOYEN, "#fff");
      for (const [x, haut] of r.trous_bois.tous) D.trou(X(mm(x)), Y(mm(haut ? F.haut : F.bas)), Math.max(.55, db * k / 2));
      const xb = [debut, ...r.trous_bois.xs.map(mm), L - debut]; D.coteH(xb.map(X), xb.slice(1).map((q, i) => q - xb[i]), y, Y(H) + 7); y += 8;
      if (coupes.length) { D.coteH(deb.map(X), pieces, y); y += 8; }
      pieces.forEach((p, i) => { const xm = X((deb[i] + deb[i + 1]) / 2 + (i ? 150 : -150)); D.repere(xm, Y(y0 + hs * .3), xm + 5, -7, rep(p)); }); if (P) D.repere(X(coupes[0] + P.long / 2 - 30), Y(y0 + hs * .5), X(coupes[0]) + 12, -7, nU + 1);
      const xa = r.trous_bois.xs[0] ?? .3; D.marque(X(mm(xa)) - 2.5, -2.5, Y(H) + 6.5, "A"); if (P) D.marque(X(coupes[0] - J - cols[0]) - 1.5, -2.5, Y(H) + 6.5, "B", -1);
    }
    D.coteH([-la, 0, L, L + la].map(X), [la, L, la], y); return D.fin();
  };
  const profil = (D, x, y, k, s, fond) => { const p = q => x + s * q * k, q = z => y + z * k, a = mm(S.r) * k, o = s > 0 ? 0 : 1; D.chemin(`M${p(0)} ${q(0)}H${p(bs)}V${q(tf)}H${p(tw + mm(S.r))}A${a} ${a} 0 0 ${o} ${p(tw)} ${q(tf + mm(S.r))}V${q(hs - tf - mm(S.r))}A${a} ${a} 0 0 ${o} ${p(tw + mm(S.r))} ${q(hs - tf)}H${p(bs)}V${q(hs)}H${p(0)}Z`, FORT, `url(#${fond}-m)`, [p(0), q(0), p(bs), q(hs)]); };
  const debout = (D, x, y, l, h, c, ep = FORT) => { const id = `c${c}`, m = [x + l * .5, y + h * 1.25]; D.rect(x, y, l, h, 0, "#fff").brut(`<clipPath id="${id}"><rect x="${x}" y="${y}" width="${l}" height="${h}"/></clipPath><g clip-path="url(#${id})" fill="none" stroke="#000" stroke-width="${FIN}">${Array.from({ length: Math.ceil(1.5 * Math.hypot(l, h) / 2.6) }, (_, i) => `<circle cx="${m[0]}" cy="${m[1]}" r="${2.6 * (i + 1)}"/>`).join("")}</g>`, x, y, x + l, y + h); if (ep) D.rect(x, y, l, h, ep); };
  const courante = e => {                                          // coupe A-A, entre éclisses
    const D = dessin(v("coupe_a"), ECH(e)), k = 1 / e; debout(D, 0, 0, b * k, H * k, "a"); if (I.pa) D.rect(mm(I.pa) * k, mm(I.pa) * k, mm(r.b) * k, mm(r.h) * k, FIN, "none", CACHE);
    const xg = (n > 1 ? -bs : 0) * k, xd = (S ? b + bs : b) * k;
    if (S) {
      for (const c of n > 1 ? [-1, 1] : [1]) U ? profil(D, c > 0 ? b * k : 0, y0 * k, k, c, c > 0 ? "acier" : "acier2") : D.coupe(c > 0 ? b * k : -tw * k, y0 * k, tw * k, hs * k, "lvl");
      const g = (n > 1 ? -tw : 0) * k, q = (b + tw) * k; boulon(D, g, q, mm(F.haut) * k, db * k); if (F.deux) D.ligne(g - 4, mm(F.bas) * k, q + 4, mm(F.bas) * k, FIN, AXE);
      const f = F.deux ? [0, mm(F.haut), mm(F.bas), H] : [0, mm(F.haut), H]; D.coteV(f.map(z => z * k), f.slice(1).map((z, i) => z - f[i]), xd + 11, xd + 1);
      const m = [0, y0, y0 + hs, H].filter((z, i, a) => !i || z - a[i - 1] > .5); D.coteV(m.map(z => z * k), m.slice(1).map((z, i) => z - m[i]), xg - 7, xg - 1);
    }
    if (!S || hs < H - .5) D.coteV([0, H * k], [H], xg - (S ? 14 : 7), xg - 1); D.coteH([0, b * k], [b], H * k + 8, H * k + 1); return D.fin();
  };
  const jonction = e => {                                          // coupe B-B, au droit d'un boulon d'éclisse
    const D = dessin(v("coupe_b"), ECH(e)), k = 1 / e, ep = E.tp * k, w = Math.min(60, b * .4) * k, z = y => (y - y0) * k; debout(D, -w, z(0), w, H * k, "b", 0); D.ligne(0, z(0), 0, z(H), FORT).ligne(-w, z(0), 0, z(0), FORT).ligne(-w, z(H), 0, z(H), FORT).brisure(-w, z(0), z(H));
    profil(D, 0, 0, k, 1, "acier"); D.coupe(tw * k, (hs - P.hp) / 2 * k, E.ta * k, P.hp * k, "acier2").coupe(0, hs * k, bs * k, ep, "acier2"); if (P.deux) D.coupe(0, -ep, bs * k, ep, "acier2");
    for (const y of yw) boulon(D, 0, (tw + E.ta) * k, y * k, d * k); boulon(D, hs * k + ep, (hs - tf) * k, axe * k, d * k, 1); if (P.deux) boulon(D, -ep, tf * k, axe * k, d * k, 1);
    const x = bs * k + 9; D.coteV([0, ...yw, hs].map(y => y * k), [yw[0], P.p2, hs - yw[1]], x, bs * k + 1).coteV([0, hs * k], [hs], x + 7); const yb = Math.max(hs * k + ep + 2.6 * d * k, z(H)) + 6; D.coteH([0, axe * k, bs * k], [axe, P.ef], yb, hs * k + ep + 1);
    D.repere((tw + E.ta / 2) * k, hs * .4 * k, x + 15, hs * .4 * k, nU + 1).repere(bs * .85 * k, hs * k + ep / 2, x + 15, hs * k + 2, nU + 2); return D.fin();
  };
  const assemblage = e => {                                        // l'éclisse montée, vue de face
    const D = dessin(v("eclisse"), ECH(e), v("jeu")), k = 1 / e, m = P.long / 2 + 60, ep = E.tp * k; for (const c of [-1, 1]) { const x = c < 0 ? -m * k : J * k, w = (m - J) * k; D.rect(x, 0, w, hs * k, MOYEN, "#fff"); for (const y of [tf, hs - tf]) D.ligne(x, y * k, x + w, y * k); D.brisure(c * m * k, 0, hs * k); }
    D.rect(-P.long / 2 * k, (hs - P.hp) / 2 * k, P.long * k, P.hp * k, FORT, "#fff").rect(-P.long / 2 * k, hs * k, P.long * k, ep, FORT, "#fff"); if (P.deux) D.rect(-P.long / 2 * k, -ep, P.long * k, ep, FORT, "#fff"); for (const x of [-J, J]) D.ligne(x * k, 0, x * k, hs * k, FIN, CACHE);
    for (const c of [-1, 1]) { for (const x of cols) for (const y of yw) hexagone(D, c * (J + x) * k, y * k, d * k); for (const x of ailes) { boulon(D, hs * k + ep, (hs - tf) * k, c * (J + x) * k, d * k, 1, FIN); if (P.deux) boulon(D, -ep, tf * k, c * (J + x) * k, d * k, 1, FIN); } }
    D.coteH([-P.long / 2 * k, P.long / 2 * k], [P.long], hs * k + ep + 2.6 * d * k + 6, hs * k + ep + 1); return D.fin();
  };
  const plat = (e, titre, Hp, xs, rangs, ep, note) => {            // un plat à percer
    const D = dessin(titre, ECH(e), note), k = 1 / e, T = [...xs.map(x => -x - J).reverse(), ...xs.map(x => x + J)]; D.rect(-P.long / 2 * k, 0, P.long * k, Hp * k, FORT, "#fff").ligne(0, -3, 0, Hp * k + 3, FIN, AXE); for (const y of rangs) for (const x of T) D.trou(x * k, y * k, P.d0 * k / 2);
    const pts = [-P.long / 2, ...T, P.long / 2]; D.coteH(pts.map(x => x * k), pts.slice(1).map((x, i) => x - pts[i]), Hp * k + 8, Hp * k + 1).coteH([-P.long / 2 * k, P.long / 2 * k], [P.long], Hp * k + 15); const Y = [0, ...rangs, Hp]; D.coteV(Y.map(y => y * k), Y.slice(1).map((y, i) => y - Y[i]), -P.long / 2 * k - 7, -P.long / 2 * k - 1);
    if (rangs.length > 1) D.coteV([0, Hp * k], [Hp], -P.long / 2 * k - 14); return D.fin();
  };
  const bout = (e, aile) => {                                      // bout du U à percer
    const D = dessin(v(aile ? "bout_aile" : "bout_ame"), ECH(e), v("bout_note", { d0: P.d0 })), k = 1 / e, xs = aile ? ailes : cols, m = Math.max(...ailes, ...cols) + 70, Hp = aile ? bs : hs; D.rect(0, 0, m * k, Hp * k, MOYEN, "#fff"); D.ligne(0, 0, 0, Hp * k, FORT); if (!aile) for (const y of [tf, hs - tf]) D.ligne(0, y * k, m * k, y * k); else D.ligne(0, tw * k, m * k, tw * k, FIN, CACHE); D.brisure(m * k, 0, Hp * k);
    const rangs = aile ? [axe] : yw; for (const y of rangs) for (const x of xs) D.trou(x * k, y * k, P.d0 * k / 2); const X = [0, ...xs], Y = [0, ...rangs, Hp]; D.coteH(X.map(x => x * k), X.slice(1).map((x, i) => x - X[i]), Hp * k + 8, Hp * k + 1).coteV(Y.map(y => y * k), Y.slice(1).map((y, i) => y - Y[i]), -7, -1); if (aile) D.texte(m * k + 3, 3, v("dos"), { c: 2.6 }); return D.fin();
  };
  const detail = P ? { ame: { d0: P.d0, t: 2 * P.nw, n: nE, ep: nombre(E.ta), d }, aile: { d0: P.d0, t: 2 * P.nf, n: nE * (P.deux ? 2 : 1), ep: nombre(E.tp), d } } : null;
  const A = e => [ensemble(e), courante(5), ...(P ? [jonction(2.5)] : [])], B = (e, q) => P ? [plat(e, v("plat_ame", { r: nU + 1 }), P.hp, cols, [P.e2, P.hp - P.e2], E.ta, v("plat_note", detail.ame)), plat(e, v("plat_aile", { r: nU + 2 }), bs, ailes, [axe], E.tp, v("plat_note", detail.aile)), assemblage(q), bout(q, 0), bout(q, 1)] : [];
  const essayer = L => { for (const D of L) { const Q = ranger(D, l, h); if (Q) return feuille(D, Q, l, h); } return null; }, G = [20, 25, 50].filter(e => (L + 2 * la) / e < l - 6), D2 = [[2, 2.5], [2, 5], [2.5, 5], [5, 5], [5, 10]];
  const une = essayer(G.slice(0, 1).flatMap(g => (P ? D2 : [[5, 5]]).map(([e, q]) => [...A(g), ...B(e, q)]))), planches = une ? [une] : [essayer(G.map(A)), essayer(D2.map(([e, q]) => B(e, q)))].filter(Boolean);

  // Nomenclature : repère, désignation, nombre, matière, masse totale en kg
  const N = []; if (S) {
    for (const u of uniques) N.push([rep(u.l), U ? v("n_u", { nom: S.nom, l: nombre(u.l) }) : v("n_k", { nom: S.nom, l: nombre(u.l) }), u.n * n, U ? C.nuanceR : "LVL", u.n * n * S.m * u.l / 1000]);
    if (P) { N.push([nU + 1, v("n_ame", { a: nombre(P.hp), e: nombre(E.ta), l: nombre(P.long) }), nE, C.nuanceP, nE * 7.85e-6 * P.hp * E.ta * P.long], [nU + 2, v("n_aile", { a: nombre(bs), e: nombre(E.tp), l: nombre(P.long) }), nE * (P.deux ? 2 : 1), C.nuanceP, nE * (P.deux ? 2 : 1) * 7.85e-6 * bs * E.tp * P.long]);
      N.push(["", v("n_boulon_ame", { d, s: nombre(tw + E.ta) }), nE * 2 * P.nw, v("classe", { c: classe(C.cle), e: ecrou[C.cle] }), null], ["", v("n_boulon_aile", { d, s: nombre(tf + E.tp) }), nE * 2 * P.nf * (P.deux ? 2 : 1), v("classe", { c: classe(C.cle), e: ecrou[C.cle] }), null]); }
    N.push(["", v("n_boulon_bois", { d: db, s: nombre(b + n * tw) }), r.trous_bois.xs.length, v("classe", { c: classe(C.clb), e: ecrou[C.clb] }), null]);
  }
  return { titre: v(S ? "titre" : "titre_nu"), planches, nomenclature: N.map(q => q.map((x, i) => x == null ? "" : i === 4 ? nombre(x) : String(x))), entete: ["rep", "designation", "nombre", "matiere", "masse"].map(k => v(k)), notes: [v("note_cotes"), ...(S ? [v("note_bois", { t: db + 1 }), v("note_alterne")] : []), ...(P ? [v("note_percer"), v("note_tetes")] : []), v("note_site")] };
}
