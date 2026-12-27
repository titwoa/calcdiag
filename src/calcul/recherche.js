// recherche.js — cherche un renfort qui passe toutes les vérifications. Chaque onglet dit ce qu'il peut faire varier : renforts(E, mode) rend { cles, essais } ; un essai est un générateur qui rend la main après chaque calcul, puis rend sa meilleure solution.
// Solution : { serie, nom, detail, poids (pour classer), taux, E, C } ; E et C : valeurs et choix à poser dans l'onglet. vers : { page, mode, E, C } si elle se vérifie dans une autre page ; rang : 1 pour passer après les autres. Sans solution : { serie, rien: true, nom, taux, id }, le meilleur essai et ce qui le bloque.
const pire = V => V.reduce((a, b) => b.taux > a.taux ? b : a), refuse = V => !V || V.some(v => v.etat);
// Bilan d'une liste d'essais classés du plus léger au plus lourd : juger(x) -> vérifications ou null ; le premier qui passe est gardé
export function* premier(liste, juger, dire, serie) {
  let mieux = null;
  for (const x of liste) { yield; const V = juger(x); if (refuse(V)) continue; const p = pire(V); if (p.taux <= 1) return { serie, taux: p.taux, ...dire(x) }; if (!mieux || p.taux < mieux.taux) mieux = { serie, rien: true, taux: p.taux, id: p.d || p.id, ou: p.ou, nom: dire(x).nom }; }
  return mieux;
}
// Classe les solutions, sans répéter deux fois la même
export function classer(l) {
  const vus = new Set(), bons = l.filter(s => s && !s.rien).sort((a, b) => (a.rang || 0) - (b.rang || 0) || a.poids - b.poids).filter(s => { const c = JSON.stringify([s.E, s.C, s.vers]); return !vus.has(c) && vus.add(c); }), rates = l.filter(s => s?.rien).sort((a, b) => a.taux - b.taux);
  return { bons, mieux: rates[0] || null, rates };
}
export function toutDeSuite({ essais }) { return classer(essais.map(g => { let r; do r = g.next(); while (!r.done); return r.value; })); }
// Dans la page : par tranches de 25 ms, pour ne pas la figer ; continuer() rend faux dès qu'une donnée change
export async function parTranches({ essais }, continuer) {
  const l = []; let debut = performance.now();
  for (const g of essais) for (;;) { const r = g.next(); if (r.done) { l.push(r.value); break; } if (performance.now() - debut > 25) { await new Promise(f => setTimeout(f)); if (!continuer()) return null; debut = performance.now(); } }
  return classer(l);
}
