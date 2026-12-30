// moteur-interne.js — contrôles faits à chaque calcul, dans la page même. Un échec bloque la note : il signale une faute du programme, pas de l'ouvrage.
// propres : ceux d'une page, [clé, a, b, unité] pour deux valeurs qui doivent être égales, [clé, a, b, unité, "<"] pour a < b. Textes : « interne », dans textes/0-site.md.
export const TOL = 1e-6;
// Résultante du béton comprimé et traction de l'acier (kN), d'après le résultat R de flexionTe ; recalculées ici sans reprendre l'effort F
export function section(R, As, d, b, beff, hf, fcd) {
  const f = fcd * 1000, bas = .8 * R.x, Fc = (Math.min(bas, beff > b ? hf : bas) * beff + (beff > b ? Math.max(0, bas - hf) : 0) * b) * f; return [["equilibre", Fc, As * R.sig * 1000, "kN"], ["axe", R.x, d, "m", "<"]];
}
// evaluer(E) : les vérifications pour d'autres valeurs ; charges : clés des champs de charge à augmenter ensemble
export function interne(V, E, evaluer, charges, propres = []) {
  const pire = l => l.reduce((m, v) => v.vide ? m : Math.max(m, v.taux), 0), l = [];      // vide : jugé plancher vide, un poids ajouté peut le faire baisser
  l.push({ id: "nombres", ok: V.length > 0 && V.every(v => v.taux >= 0) });
  for (const [id, a, b, u, sens] of propres) l.push({ id, a, b, u, ok: sens === "<" ? a < b : Math.abs(a - b) <= TOL * Math.max(1, Math.abs(a), Math.abs(b)) });
  const cles = charges.filter(k => E[k]); if (cles.length) { const W = evaluer({ ...E, ...Object.fromEntries(cles.map(k => [k, E[k] * 1.1])) }), V0 = evaluer(E); if (W && V0) l.push({ id: "croissance", a: pire(V0), b: pire(W), u: "", ok: pire(W) >= pire(V0) * (1 - 1e-3) }); }
  return l;
}
