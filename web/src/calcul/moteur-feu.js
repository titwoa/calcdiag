// moteur-feu.js — tenue au feu normalisé, par les tableaux (béton armé) ou par la section réduite (bois).
// Sources : EN 1992-1-2:2004+AC:2008 (5.2, tableaux 5.2a, 5.5, 5.6 et 5.8) ; EN 1995-1-2:2004 (2.3, 2.4.2, tableaux 2.1 et 3.1, 4.2.2, 4.3). Unités : kN, m ; dimensions des tableaux en mm ; durées en minutes.
import { cherche } from "./moteur.js";

export const DUREES = [30, 60, 90, 120, 180, 240], INDICES = [.2, .5, .7];
const T = l => Object.fromEntries(DUREES.map((d, i) => [d, l[i]]));
// Couples [largeur minimale, distance a de l'axe des barres à la face chauffée] ; * dans le tableau 5.2a : huit barres au moins
export const SIMPLE = T([[[80, 25], [120, 20], [160, 15], [200, 15]], [[120, 40], [160, 35], [200, 30], [300, 25]], [[150, 55], [200, 45], [300, 40], [400, 35]], [[200, 65], [240, 60], [300, 55], [500, 50]], [[240, 80], [300, 70], [400, 65], [600, 60]], [[280, 90], [350, 80], [500, 75], [700, 70]]]);
export const CONTINUE = T([[[80, 15], [160, 12]], [[120, 25], [200, 12]], [[150, 35], [250, 25]], [[200, 45], [300, 35], [450, 35], [500, 30]], [[240, 60], [400, 50], [550, 50], [600, 40]], [[280, 75], [500, 60], [650, 60], [700, 50]]]);
export const POTEAU = T([
  [[[200, 25]], [[200, 25]], [[200, 32], [300, 27]]], [[[200, 25]], [[200, 36], [300, 31]], [[250, 46], [350, 40]]], [[[200, 31], [300, 25]], [[300, 45], [400, 38]], [[350, 53], [450, 40, 1]]],
  [[[250, 40], [350, 35]], [[350, 45, 1], [450, 40, 1]], [[350, 57, 1], [450, 51, 1]]], [[[350, 45, 1]], [[350, 63, 1]], [[450, 70, 1]]], [[[350, 61, 1]], [[450, 75, 1]], null]]);
export const UNE_FACE = T([[155, 25], [155, 25], [155, 25], [175, 35], [230, 55], [295, 70]]);
export const DALLE = T([[60, 10, 10, 10], [80, 20, 10, 15], [100, 30, 15, 20], [120, 40, 20, 25], [150, 55, 30, 40], [175, 65, 40, 50]]);      // épaisseur, a dans un sens, a dans deux sens (≤ 1,5 ; ≤ 2)
// Distance demandée pour la largeur b : interpolée entre deux couples
export function couple(l, b) { if (b <= l[0][0]) return { a: l[0][1], huit: !!l[0][2] }; for (let i = 1; i < l.length; i++) if (b < l[i][0]) { const [x, y, n] = l[i - 1], [X, Y, m] = l[i]; return { a: y + (Y - y) * (b - x) / (X - x), huit: !!(n || m) }; } const z = l.at(-1); return { a: z[1], huit: !!z[2] }; }
// Température critique de l'acier, d'après la courbe 1 de la figure 5.1 ; ks : contrainte au feu / fyk. Entre 350 et 700 °C (5.2 (8))
export function critique(ks) { return ks >= 1 ? 350 : ks >= .6 ? Math.min(500, 350 + 150 * (1 - ks) / .4) : Math.min(700, 500 + 400 * Math.max(0, .61 - ks)); }

// Bois : vitesse de carbonisation fictive (mm/min) et kfi ; massif résineux, massif feuillu lourd, lamellé collé
export const BOIS = { C18: { fm: 18, beta: .8, kfi: 1.25 }, C24: { fm: 24, beta: .8, kfi: 1.25 }, D24: { fm: 24, beta: .55, kfi: 1.25 }, GL24: { fm: 24, beta: .7, kfi: 1.15 } }, D0 = 7;
export function reduite(I, t = I.t) { const B = BOIS[I.classe], dchar = B.beta * t, k0 = Math.min(1, t / 20), def = (dchar + k0 * D0) / 1000, b = I.b - 2 * def, h = I.h - (I.faces === 4 ? 2 : 1) * def; return { dchar, k0, def, b, h, W: b > 0 && h > 0 ? b * h * h / 6 : 0 }; }

const v = (id, a, b, u) => ({ id, taux: b > 0 ? a / b : 99, a, b, u, r: 1 });
// I : genre ("dalle", "poutre", "poteau", "bois"), t (min) ; béton : a (mm), eta (ηfi), tf (taux de flexion à froid) ; dalle : h (mm), sens (0, 1, 2), continue, rei ; poutre : b, al (axe du côté), continue ; poteau : b, h, lo (m), ex (mm), rho (%), n, mu, une ; bois : L, b, h (m), faces, classe, g, q (kN/m), psi, gb (kN/m³)
export function verifier(I, k = 1) {
  const V = [], r = { V };
  if (I.genre === "bois") {
    const R = reduite(I), pp = I.gb * I.b * I.h, p = I.g + pp + I.psi * I.q * k, M = p * I.L ** 2 / 8, f = BOIS[I.classe].kfi * BOIS[I.classe].fm; Object.assign(r, { R, pp, p, M, f }); V.push(v("bF", R.W ? M / R.W / 1000 : 99 * f, f, "MPa")); return r;
  }
  const ks = I.eta / 1.15 * I.tf, th = critique(ks), da = .1 * (500 - th); Object.assign(r, { ks, th, da });
  if (I.genre === "dalle") { const l = DALLE[I.t], c = I.continue ? (I.sens === 2 ? 3 : 2) : I.sens + 1; Object.assign(r, { hmin: l[0], a0: l[c], areq: l[c] + Math.max(0, da) }); if (I.rei) V.push(v("dH", l[0], I.h, "mm")); V.push(v("dA", r.areq, I.a, "mm")); return r; }
  if (I.genre === "poutre") {
    const l = (I.continue ? CONTINUE : SIMPLE)[I.t], c = couple(l, I.b), rang = I.continue ? 1 : 2, lat = I.b <= (l[rang] || l.at(-1))[0] ? 10 : 0; Object.assign(r, { bmin: l[0][0], a0: c.a, areq: Math.max(10, c.a + da), lat });
    V.push(v("pB", r.bmin, I.b, "mm"), v("pA", r.areq, I.a, "mm"), v("pL", r.areq + lat, I.al, "mm")); return r;
  }
  const cote = Math.min(I.b, I.h);
  if (I.une) { const [b, a] = UNE_FACE[I.t]; Object.assign(r, { bmin: b, areq: a, huit: false, mumax: .7 }); }
  else {
    const C = POTEAU[I.t], max = C[2] ? .7 : .5, mu = Math.min(Math.max(I.mu, .2), max), i = mu <= .5 ? 0 : 1, z = (mu - INDICES[i]) / (INDICES[i + 1] - INDICES[i]), A = couple(C[i], cote), B = couple(C[i + 1] || C[i], cote), mel = (x, y) => x + (y - x) * z;
    Object.assign(r, { mumax: max, bmin: mel(C[i][0][0], (C[i + 1] || C[i])[0][0]), areq: mel(A.a, B.a), huit: z < 1 && A.huit || z > 0 && B.huit });
  }
  V.push(v("cM", I.mu, r.mumax, ""), v("cB", r.bmin, cote, "mm"), v("cA", r.areq, I.a, "mm"), v("cL", I.lo, 3, "m"), v("cE", I.ex, .15 * I.h, "mm"), v("cR", I.rho, 4, "%")); if (r.huit) V.push(v("cN", 8, I.n, ""));
  return r;
}
// Durée que la pièce tient, en minutes : au plus 240. Béton : la dernière durée du tableau qui passe ; bois : à la minute
export function tenue(I) {
  const passe = t => verifier({ ...I, t }).V.every(x => x.taux <= 1); if (I.genre !== "bois") { let d = 0; for (const t of DUREES) if (passe(t)) d = t; else break; return d; }
  if (!passe(0)) return 0; let a = 0, b = 240; if (passe(b)) return b; while (b - a > .01) { const m = (a + b) / 2; passe(m) ? a = m : b = m; } return a;
}
export const admissible = I => I.genre === "bois" ? cherche(k => verifier({ ...I, q: 1 }, k).V) : null;
