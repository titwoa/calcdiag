// coupes.js — « L'ouvrage étudié » : deux coupes à l'échelle, le long de la pièce puis en travers, pour les pages bois et acier. Textes : « ouvrage » dans commun, 0-site.md.
import { fr, T, LG, RC, SVG, coteH, coteV, fleche, briseeH, brisee, etiquette } from "./commun.js";
export const TEINTE = { bois: "#e8cfa6", poutre: "#c99b5d", acier: "#a9c3db", mur: "#cfc6b8", loin: "#eeeae3", plancher: "#d9d4ca" };
const ETAGE = 2.5, HAUT = .75, BORD = 'stroke="#16202a"';                                    // hauteur sous la pièce et mur au-dessus du plancher, en m : décor, dit dans le texte
const personne = (X, Y, k, x) => { const h = 1.72, u = v => v * k; return `<g fill="#aeb6bf"><circle cx="${X(x)}" cy="${Y(h) + u(.11)}" r="${u(.11)}"/><path d="M${X(x) - u(.2)} ${Y(1.42)}q${u(.2)} ${-u(.09)} ${u(.4)} 0l${u(.03)} ${u(.66)}h${-u(.08)}l${-u(.04)} ${-u(.42)}v${u(1.18)}h${-u(.13)}l${-u(.02)} ${-u(.62)}l${-u(.02)} ${u(.62)}h${-u(.13)}v${-u(1.18)}l${-u(.04)} ${u(.42)}h${-u(.08)}z"/></g>`; };
const poteau = (x, y1, y2, l) => RC(x - l / 2, y1, l, y2 - y1, `fill="${TEINTE.mur}" ${BORD}`);
// o : { portees: [m], la, li, h, fond, ailes (épaisseur des semelles, m), dessus: { e, b, h } solives posées dessus ou null, ep (plancher, m), q (texte), nom }
function long(t, o) {
  const L = o.portees.reduce((a, b) => a + b, 0), wm = Math.max(.3, o.la + .12), hd = o.dessus?.h || 0, z1 = ETAGE + o.h, z2 = z1 + hd, z3 = z2 + o.ep, W = 760, k = Math.min(600 / (L + 2 * wm), 290 / (z3 + HAUT)), x0 = (W - L * k) / 2, yh = 30, X = x => x0 + x * k, Y = z => yh + (z3 + HAUT - z) * k, i = o.la / 2; let s = "", c = 0;
  s += LG(X(-wm) - 40, Y(0), X(L + wm) + 40, Y(0), 'stroke-width="1.6"') + personne(X, Y, k, Math.min(.9, L * .3));
  for (const x of [-(wm - i), L - i]) s += RC(X(x), Y(z3 + HAUT), wm * k, (z3 + HAUT) * k, `fill="${TEINTE.mur}" ${BORD}`) + briseeH(Y(z3 + HAUT), X(x) - 5, X(x + wm) + 5);
  for (const p of o.portees.slice(0, -1)) { c += p; s += poteau(X(c), Y(ETAGE), Y(0), Math.max(.12, o.li) * k); }
  s += RC(X(-i), Y(z1), (L + o.la) * k, o.h * k, `fill="${o.fond}" ${BORD} stroke-width="1.5"`) + (o.ailes ? [z1 - o.ailes, ETAGE + o.ailes].map(z => LG(X(-i), Y(z), X(L + i), Y(z), 'stroke-width=".8"')).join("") : "");
  if (hd) { const n = Math.floor((L - o.la) / o.dessus.e + 1e-9), d = (L - n * o.dessus.e) / 2; for (let j = 0; j <= n; j++) s += RC(X(d + j * o.dessus.e - o.dessus.b / 2), Y(z2), o.dessus.b * k, hd * k, `fill="${TEINTE.bois}" ${BORD} stroke-width=".9"`); }
  s += RC(X(i), Y(z3), (L - o.la) * k, Math.max(3, o.ep * k), `fill="${TEINTE.plancher}" ${BORD}`); const n = Math.max(4, Math.round(L * k / 60)); for (let j = 0; j <= n; j++) s += fleche(X(i + (L - o.la) * j / n), Y(z3) - 2, 15);
  const m = X(L * (o.portees.length > 1 ? .18 : .56)); for (const [y, q] of [[Y(z3) - 30, 1], [Y(ETAGE) + 34, -1]]) s += LG(m, y, m, y + q * 14, 'stroke-width="2"') + `<path d="M${m} ${y}h10m-5 -4l5 4l-5 4" fill="none" stroke="#16202a" stroke-width="1.6"/>` + etiquette(m - 11, y + 6, "A");
  c = 0; for (const p of o.portees) { s += coteH(X(c), X(c + p), Y(0) + 26, `${fr(p)} m`, Y(0) + 4); c += p; } s += coteV(Y(z1), Y(ETAGE), X(L + wm - i) + 34, `${fr(o.h * 100, 1)} cm`, X(L + wm - i) + 4);
  return SVG(W, Y(0) + 46, s, t("ouvrage.long"));
}
// v : { g, d (largeurs montrées), murs: [gauche, droite], la, etage (toute la hauteur), filent: hauteur des pièces qui vont de part et d'autre, ep, pieces: [[x, dessin(X, Y, k, z du dessous)]], h, cote: [x1, x2, texte], fond : mur ou poteau vu derrière, largeur }
function travers(t, v) {
  const bas = v.etage ? 0 : ETAGE - .32, z1 = ETAGE + v.h, z2 = z1 + (v.filent?.h || 0), z3 = z2 + v.ep, H = v.etage ? HAUT : .16, wm = v.la + .12, W = 760, gg = v.g + (v.murs[0] ? wm : .05), dd = v.d + (v.murs[1] ? wm : .05), k = Math.min(600 / (gg + dd), 270 / (z3 + H - bas)), x0 = (W - (gg + dd) * k) / 2 + gg * k, yh = 30, X = x => x0 + x * k, Y = z => yh + (z3 + H - z) * k; let s = "";
  if (v.etage) s += LG(X(-gg) - 30, Y(0), X(dd) + 30, Y(0), 'stroke-width="1.6"'); s += RC(X(v.fond[0]), Y(ETAGE), (v.fond[1] - v.fond[0]) * k, (ETAGE - bas) * k, `fill="${TEINTE.loin}" stroke="#8a95a0"`); if (v.etage) s += personne(X, Y, k, v.d > .9 ? v.d * .5 : -v.g * .5); else s += briseeH(Y(bas), X(v.fond[0]) - 8, X(v.fond[1]) + 8);
  const mur = (x, l) => RC(X(x), Y(z3 + H), l * k, (z3 + H - bas) * k, `fill="${TEINTE.mur}" ${BORD}`) + briseeH(Y(z3 + H), X(x) - 5, X(x + l) + 5); if (v.murs[0]) s += mur(-v.g - wm, wm); if (v.murs[1]) s += mur(v.d, wm);
  const a = -v.g - (v.murs[0] && v.filent ? v.la : 0), b = v.d + (v.murs[1] && v.filent ? v.la : 0); if (v.filent) for (const [p, q] of v.filent.coupe ? [[a, 0], [0, b]] : [[a, b]]) if (q - p > 1e-6) s += RC(X(p), Y(z2), (q - p) * k, v.filent.h * k, `fill="${TEINTE.bois}" ${BORD}`);
  s += RC(X(-v.g), Y(z3), (v.g + v.d) * k, Math.max(3, v.ep * k), `fill="${TEINTE.plancher}" ${BORD}`); for (const [x, f] of v.pieces) s += f(z => X(x + z), z => Y(z1 - z), k);
  if (!v.murs[0]) s += brisee(X(-v.g), Y(z3) - 8, Y(z2) + 8); if (!v.murs[1]) s += brisee(X(v.d), Y(z3) - 8, Y(z2) + 8); const n = Math.max(4, Math.round((v.g + v.d) * k / 60)); for (let j = 0; j <= n; j++) s += fleche(X(-v.g + (v.g + v.d) * j / n), Y(z3) - 2, 15);
  for (const [x1, x2, txt] of v.cotes) s += coteH(X(x1), X(x2), Y(bas) + 26, txt, Y(v.etage ? 0 : ETAGE) + 6);
  return SVG(W, Y(bas) + 46, s, t("ouvrage.travers"));
}
export const ouvrage = (t, o, v) => `<h4>${t("ouvrage.long")}</h4>${long(t, o)}<h4>${t("ouvrage.travers")}</h4>${travers(t, v)}<p class="aide">${t("ouvrage.decor")}${o.note ? " " + o.note : ""}</p>`;
export const piece = (b, h, fond) => (X, Y, k) => RC(X(-b / 2), Y(0), b * k, h * k, `fill="${fond}" ${BORD} stroke-width="1.6"`);
