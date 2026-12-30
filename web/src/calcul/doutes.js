// doutes.js — chaque grandeur douteuse au plus bas et au plus haut : même méthode que travail/outils/dossier.py.
// evaluer(E) -> liste de vérifications { id, taux }, ou null si les données sont impossibles ; doutes : { clé: [bas, haut] }
const borner = t => Number.isFinite(t) ? Math.min(t, 99) : 99;
const table = V => V && Object.fromEntries(V.map(v => [v.id, borner(v.taux)]));
// Réponse : passe (même le pire cas), refus (même le meilleur cas), probable ou improbable (la fourchette probable tient d'un seul côté de 1, pas le cas extrême), doute (elle est à cheval) ; sans : un cas essayé est hors domaine ou non vérifié, et rien ne montre que la charge ne passe pas
export function fourchette(evaluer, E, doutes) {
  let sans = false; const voir = V => { if (V && (V.manque || V.some(v => v.etat))) sans = true; return table(V); }, cles = Object.keys(doutes), base = voir(evaluer(E)); if (!base || !cles.length) return null;
  const memo = new Map(), avec = o => { const c = JSON.stringify(o); if (!memo.has(c)) memo.set(c, voir(evaluer({ ...E, ...o }))); return memo.get(c); }, exclus = [];
  const seuls = cles.map(k => { const [b, h] = doutes[k], r = { k, b: avec({ [k]: b }), h: avec({ [k]: h }) }; if (!r.b || !r.h) { exclus.push(k); return null; } return r; }).filter(Boolean);
  const ids = Object.keys(base).filter(id => seuls.every(s => id in s.b && id in s.h));
  const res = ids.map(id => {
    const t = base[id], effets = seuls.map(s => ({ k: s.k, bas: Math.min(t, s.b[id], s.h[id]), haut: Math.max(t, s.b[id], s.h[id]), cote: s.b[id] > s.h[id] ? 0 : 1 }));
    const tout = mauvais => avec(Object.fromEntries(effets.map(e => [e.k, doutes[e.k][mauvais ? e.cote : 1 - e.cote]])))?.[id];
    const pire = Math.max(tout(true) ?? 99, ...effets.map(e => e.haut)), mieux = Math.min(tout(false) ?? t, ...effets.map(e => e.bas));
    const somme = (l, f) => Math.sqrt(l.reduce((s, e) => s + f(e) ** 2, 0)), haut = l => Math.min(pire, t + somme(l, e => e.haut - t)), bas = Math.max(mieux, t - somme(effets, e => t - e.bas));
    effets.sort((a, b) => (b.haut - b.bas) - (a.haut - a.bas));
    const h = haut(effets), verdict = pire <= 1 ? "passe" : h <= 1 ? "probable" : mieux > 1 ? "refus" : bas > 1 ? "improbable" : "doute", decisif = effets.find(e => (e.haut > 1) !== (e.bas > 1)) || effets[0];
    return { id, t, bas, haut: h, pire, mieux, verdict, effets: effets.filter(e => e.haut - e.bas > .005), decisif, suffit: haut(effets.filter(e => e !== decisif)) <= 1 };
  });
  const rang = { refus: 4, improbable: 3, doute: 2, probable: 1, passe: 0 }, haut = r => r.verdict === "probable" ? r.pire : r.haut, chef = res.reduce((a, b) => rang[b.verdict] > rang[a.verdict] || (rang[b.verdict] === rang[a.verdict] && haut(b) > haut(a)) ? b : a);
  const verdict = chef.verdict === "passe" && exclus.length ? "probable" : chef.verdict;
  return { verdict: sans && rang[verdict] < 3 ? "sans" : verdict, chef, detail: Object.fromEntries(res.map(r => [r.id, r])), exclus };
}
// Doute proposé quand rien n'est mesuré : hypothèses du guide (feuille Projet du relevé), à remplacer par une mesure
const autour = (b, h) => v => [v - b, v + h], fois = (b, h) => v => [v * b, v * h];
export const PROPOSES = { d: autour(1, 1), treillis: autour(.5, .5), beton: autour(5, 2), acier: v => [Math.min(v, 400), v], portee: autour(.1, .1), portee_courte: autour(.05, .05), revetement: autour(.6, .6), leger: autour(.2, .3), charge: fois(.9, 1.1), module: fois(.5, 2), portance: fois(.75, 1.25), epaisseur: autour(.5, .5), fouille: autour(.05, .05), fouille_cm: autour(4, 4), terres: fois(.9, 1.1), moment: fois(0, 1.5), bloc: fois(.7, 1.3), mortier: fois(.5, 2), maconnerie: fois(.7, 1.3), appui_mur: autour(5, 5) };
export const proposer = (genre, v, min, max) => { const [b, h] = PROPOSES[genre](v), r = x => +Math.min(max, Math.max(min, x)).toFixed(3); return r(b) === r(h) ? null : [r(b), r(h)]; };
