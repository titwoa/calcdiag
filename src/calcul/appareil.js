// appareil.js — dessin d'un mur en petits éléments : assises, blocs et joints à l'échelle, dans l'épaisseur et de face. Rien ici ne sert au calcul.
// Dimensions d'exemple, quand rien n'est relevé (cm) : hauteur des blocs et joint, du plus petit au plus grand ; l : longueur vue de face ; p : profondeur dans le mur, quand il y en a plusieurs
export const TYPES = { brique: { h: [6, 6], j: [1, 1], l: [22, 22], p: 22 }, pierre: { h: [25, 35], j: [.8, 1.2], l: [40, 70], p: 30 }, connue: { h: [10, 25], j: [1.5, 3.5], l: [15, 40], p: 24 } };
// Tirage fixe : le même mur redonne le même dessin
const tirage = g => (a, b) => { g = (g * 16807) % 2147483647; return a + (b - a) * g / 2147483647; }, paire = (a, b, type) => a || b ? [Math.min(a || b, b || a), Math.max(a || b, b || a)] : type;
export function dimensions(matiere, E) { const T = TYPES[matiere], h = paire(E.hb1, E.hb2, T.h), j = paire(E.jb1 / 10, E.jb2 / 10, T.j); return { ...T, h, j, exemple: { h: !(E.hb1 || E.hb2), j: !(E.jb1 || E.jb2) }, brut: matiere === "connue" }; }
// Assises de bas en haut ou de haut en bas, jusqu'à remplir « total » (cm) : [{ y, h, j }], j : joint après l'assise. La plus petite et la plus grande sortent parmi les premières, pour être cotées
export function assises(D, total) {
  const al = tirage(4871), l = []; let y = 0, i = 0; const tire = ([a, b], rang, pas) => { const v = al(a, b); return rang === 0 ? b : rang === 1 ? a : Math.min(b, Math.max(a, Math.round(v / pas) * pas)); };
  while (y < total && i < 4000) { const h = tire(D.h, i, 1), j = tire(D.j, i, .1); l.push({ y, h, j }); y += h + j; i++; }
  return l;
}
// Longueurs ou profondeurs de blocs sur une assise : [[début, longueur]] ; les joints verticaux se décalent d'une assise à l'autre
function couper(total, i, al, moyen, j) {
  const l = []; let x = 0, d = i % 2 ? moyen() / 2 : moyen(); while (x < total - .5) { if (total - x - d - j < Math.min(5, d / 3)) d = total - x; l.push([x, Math.min(d, total - x)]); x += d + j; d = moyen(); } return l;
}
// Un bloc : rectangle, ou pierre brute aux angles abattus (en restant dans son rectangle)
const forme = (x, y, l, h, al) => { const n = v => v.toFixed(1); if (!al) return `M${n(x)} ${n(y)}h${n(l)}v${n(h)}h${n(-l)}z`; const a = () => al(.04, .22) * Math.min(l, h); return `M${n(x + a())} ${n(y)}L${n(x + l - a())} ${n(y + a() / 3)}L${n(x + l)} ${n(y + a())}L${n(x + l - a() / 3)} ${n(y + h - a())}L${n(x + l - a())} ${n(y + h)}L${n(x + a())} ${n(y + h - a() / 3)}L${n(x)} ${n(y + h - a())}L${n(x + a() / 3)} ${n(y + a())}z`; };
const trace = (d, fond) => d && `<path d="${d}" fill="${fond}" stroke="#a8694a" stroke-width=".5"/>`;
// Rectangle de l × h px, à k px par cm. coupe : le mur vu dans son épaisseur ; un seul : une brique ou une pierre fait toute l'épaisseur. null si les blocs seraient trop petits pour être lus
export function appareil(D, { x, y, l, h, k, coupe = false, seul = false, fond }) {
  if (D.h[1] * k < 3) return null; const al = tirage(977), A = assises(D, h / k); let d = "";
  A.forEach((a, i) => { const haut = Math.min(a.h, h / k - a.y); if (haut * k < .8) return; const moyen = coupe ? () => D.brut || D.l[0] !== D.l[1] ? al(.75, 1.2) * D.p : D.p : () => al(...D.l), P = coupe && seul ? [[0, l / k]] : couper(l / k, i, al, moyen, a.j); for (const [u, v] of P) d += forme(x + u * k, y + a.y * k, v * k, haut * k, D.brut && haut === a.h ? al : null); });
  return { dessin: trace(d, fond), assises: A };
}
