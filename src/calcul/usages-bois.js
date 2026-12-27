// usages-bois.js — la section relevée, comparée aux sections du commerce, pour la même portée et les mêmes charges ; et l'entraxe que cette section accepte. Même moteur que la page (moteur-bois.js), bois seul.
// Sections commerciales de bois scié, en mm : Codifab, « Initiation à la charpente », tableaux Sol et Port ; elles y perdent 2 % de chaque côté pour le calcul. Pas de vérification des vibrations.
import { verifier } from "./moteur-bois.js";
const H = [100, 115, 125, 150, 165, 175, 200, 225, 250], LISTE = [[50, [125, 150, 165, 175, 200, 225, 250]], [65, H], [75, [...H, 280, 300]], [100, [...H, 280, 300]]];
export const COMMERCE = LISTE.flatMap(([b, l]) => l.map(h => ({ b, h }))), ENTRAXES = [.4, .5, .6];
export const REDUIT = .98;
const pire = I => Math.max(...verifier(I).V.map(v => v.taux)), W = (b, h) => b * h * h / 6;
// Le bois neuf garde la classe, le milieu et les limites saisis ; il n'est ni abîmé, ni renforcé, et son module est celui de la classe
const neuf = (I, b, h) => ({ ...I, R: null, Em: null, pa: 0, b, h }), taille = (I, s) => neuf(I, s.b / 1000 * REDUIT, s.h / 1000 * REDUIT);
// Plus grande valeur qui passe, entre a et b, quand le taux croît avec elle ; null si a ne passe pas
const plusGrand = (f, a, b) => { if (f(a) > 1) return null; if (f(b) <= 1) return b; for (let i = 0; i < 30; i++) { const m = (a + b) / 2; f(m) > 1 ? b = m : a = m; } return a; };
export function comparer(I0) {
  const I = { ...I0, R: null }, w = W(I.b - 2 * I.pa, I.h - 2 * I.pa) * 1e9, taux = s => pire(taille(I, s)), aire = s => s.b * s.h;
  const proche = COMMERCE.reduce((a, s) => Math.abs(Math.log(W(s.b, s.h) / w)) < Math.abs(Math.log(W(a.b, a.h) / w)) ? s : a);
  const suffit = [...COMMERCE].sort((a, c) => aire(a) - aire(c) || a.h - c.h).find(s => taux(s) <= 1) || null;
  const hmax = plusGrand(d => pire(neuf(I, I.b, 1 / d)), 1, 20);      // hauteur utile à la largeur relevée, de 5 cm à 1 m
  return { nu: pire(I), proche: { ...proche, taux: taux(proche), dehors: w > 1.15 * W(100, 300) }, suffit: suffit && { ...suffit, taux: taux(suffit) }, hauteur: hmax && 1 / hmax, entraxes: ENTRAXES.map(e => ({ e, taux: pire({ ...I, e }) })), emax: plusGrand(e => pire({ ...I, e }), .05, 10) };
}
