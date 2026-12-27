// moteur-ouvrage.js — ce qui sert à tout l'ouvrage : résistance du béton d'après les carottes, descente de charges.
import { longueur } from "./moteur.js";
// Carottes : [{ f: MPa à l'écrasement, D: diamètre (mm), l: longueur (mm) }] ; règles de la NF EN 13791/CN lues dans la fiche D1-7 (Université Gustave Eiffel, Cerema)
export function carottes(liste, KN) {
  const s = liste.map(c => { const E = c.l / c.D, K1 = 108.748 / (-.0003 * c.D ** 2 + .244 * c.D + 78.898), K2 = .18 * E + .64; return { ...c, E, K1, K2, fis: K1 * K2 * c.f, bon: E >= .995 && E <= 2.005 && c.D >= 50 }; }), ok = s.filter(c => c.bon), n = ok.length;
  if (n < 3) return { s, n, fck: null };
  const x = ok.map(c => c.fis), m = x.reduce((a, b) => a + b) / n, ec = Math.sqrt(x.reduce((a, b) => a + (b - m) ** 2, 0) / (n - 1)), sig = Math.max(ec, .08 * m), mini = Math.min(...x), marge = mini >= 20 ? 4 : mini >= 16 ? 3 : mini >= 12 ? 2 : 1;
  const i = KN.findLastIndex(([a]) => a <= n), [a, ka] = KN[i], [b, kb] = KN[i + 1] || KN[i], kn = b > a ? ka + (kb - ka) * (n - a) / (b - a) : ka, minimum = ok.some(c => c.D < 75) ? 12 : 8;
  const fis = Math.min(m - kn * sig, mini + marge);
  return { s, n, m, ec, sig, mini, marge, kn, fis, fck: fis / .85, norme: n >= minimum, minimum, dispersion: ec / m };
}
// Charges variables qui n'agissent pas toutes au plus fort en même temps : la principale entière, l'autre réduite par ψ0 (EN 1990, 6.4.3.2 et 6.5.3). D.psi = [ψ0 des planchers, ψ0 de la neige] ; sans lui, tout est ajouté en entier.
export const ensemble = (q, neige, D) => D.psi ? Math.max(q + D.psi[1] * neige, neige + D.psi[0] * q) : q + neige;
// Poteau d'une trame e × Lp. P : { g (kN/m²), poutre (kN/m, retombée), q, e, Lp, pose: [[kN, x, y]] } ; D : { n planchers, fe, fl (part de la travée de chaque côté : 1 ou 0,5), cont, gt, qt, plus (kN), poteau (kN, poids d'un poteau) }
export function surPoteau(P, D) {
  const S = P.e * D.fe * P.Lp * D.fl, etages = D.n - 1 + (D.gt > 0 ? 1 : 0);
  const planchers = D.cont * D.n * P.g * S, poutres = D.cont * D.n * P.poutre * P.Lp * D.fl, toit = D.cont * D.gt * S, dessus = etages * D.poteau;
  const coins = [[0, 0], [0, 1], [1, 0], [1, 1]].map(([i, j]) => P.pose.reduce((s, [Q, x, y]) => s + Q * (i ? x / P.e : 1 - x / P.e) * (j ? y / P.Lp : 1 - y / P.Lp), 0)), posee = Math.max(0, ...coins);
  const etalee = D.cont * D.n * P.q * S, neige = D.cont * D.qt * S;
  return { S, etages, planchers, poutres, toit, dessus, etalee, neige, posee, NG: planchers + poutres + toit + dessus + D.plus, NQ: ensemble(etalee + posee, neige, D) };
}
// Mur porteur, par mètre. P : { g, q, L, pose: [[kN, y]] (sur une largeur « large »), large } ; D : { n, cotes: 1 ou 2, gt, qt, plus, hm, gm (kN/m²), type (arme, seul, maconnerie), c (de la charge au bout du mur, m) }
export function surMur(P, D) {
  const S = P.L / 2 * D.cotes, planchers = D.n * P.g * S, mur = D.n * D.hm * D.gm, toit = D.gt * S, etalee = D.n * P.q * S, neige = D.qt * S;
  const R = Math.max(P.pose.reduce((s, [Q, y]) => s + Q * (1 - y / P.L), 0), P.pose.reduce((s, [Q, y]) => s + Q * y / P.L, 0)), pied = longueur({ a: P.large, H: D.hm, mur: D.type, c: D.c });
  return { S, planchers, mur, toit, etalee, neige, R, pied, libre: longueur({ a: P.large, H: D.hm, mur: D.type }), posee: R / pied, NG: planchers + mur + toit + D.plus, NQ: ensemble(etalee + R / pied, neige, D) };
}
// Ce que reçoit le mur de l'étage le plus bas, pour l'onglet Mur : sa charge venant d'au-dessus (s) et celle de son plancher (f), G et Q par mètre. R : résultat de surMur ; D : ses données. Planchers des deux côtés : un seul est compté décalé, l'autre au milieu du mur, ce qui est prudent. Le poids de l'étage étudié est ôté : l'onglet Mur l'ajoute lui-même.
export function versMur(R, D) {
  const part = D.n * D.cotes, NGf = R.planchers / part, NQf = R.etalee / part + R.posee;
  return { NGs: Math.max(0, R.NG - NGf - R.mur / D.n), NQs: Math.max(0, R.NQ - NQf), NGf, NQf };
}
// Cumul niveau par niveau, de la toiture au pied. R : résultat de surPoteau ou de surMur ; D : ses données ; { nom, i, G, Q (apportés), cG, cQ (cumulés), ELS, ELU }. La charge posée est comptée au plancher le plus bas ; chaque poteau pèse au niveau qu'il porte.
export function niveaux(R, D) {
  const n = D.n, poteau = R.dessus === undefined ? 0 : D.poteau, l = [], toit = D.gt > 0 || D.qt > 0 || D.plus > 0;
  if (toit) l.push({ nom: "toit", G: R.toit + D.plus + (D.gt > 0 ? poteau : 0), Q: R.neige });
  for (let i = n; i >= 1; i--) l.push({ nom: "plancher", i, G: (R.planchers + (R.poutres ?? 0) + (R.mur ?? 0)) / n + (i > 1 ? poteau : 0), Q: R.etalee / n + (i === 1 ? R.posee : 0) });
  let cG = 0, q = 0, s = 0; return l.map(x => { cG += x.G; x.nom === "toit" ? s += x.Q : q += x.Q; const cQ = ensemble(q, s, D); return { ...x, cG, cQ, ELS: cG + cQ, ELU: 1.35 * cG + 1.5 * cQ }; });
}
