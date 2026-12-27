// onglet.js — l'état d'un onglet, sans la page : valeurs, choix, doutes, liens avec les valeurs communes ; et son bilan. Sert aux onglets, à l'ouvrage et à la descente de charges.
import { fourchette } from "./doutes.js";
import { issue } from "./moteur.js";
import { ORIGINES } from "./releve.js";
export const COULEUR = { passe: "ok", refus: "non", improbable: "non", probable: "juste", sans: "juste", doute: "juste" };                       // réponse avec les doutes -> couleur
export const plats = o => Object.values(o.champs).flat();
const dedans = (v, min, max) => Number.isFinite(v) && v >= min && v <= max;
export function etatDe(releve, id, o) {
  const s = releve.onglets[id] || {}, E = {}, doutes = {}, origines = {}, libres = new Set(s.libres || []), lies = new Set(), refus = [];
  for (const [k, , v0, min, max] of plats(o)) {
    E[k] = dedans(s.E?.[k], min, max) ? s.E[k] : v0; const d = s.doutes?.[k]; if (d && d.every(x => dedans(x, min, max))) doutes[k] = d; if (ORIGINES.includes(s.origines?.[k])) origines[k] = s.origines[k];
  }
  const mode = (o.modes || []).includes(s.mode) ? s.mode : o.mode0 || (o.modes || [])[0], choix = {};
  for (const [k, l] of Object.entries(o.choix || {})) choix[k] = l.includes(s.choix?.[k]) ? s.choix[k] : l[0];
  if (releve.onglets[id]) o.anciens?.(s, choix);
  const S = { E, mode, choix, doutes, origines, libres, lies, refus, avant: s.avant || null, touche: !!releve.onglets[id] }; if (!S.touche) o.surMode?.(E, mode); relier(releve, o, S); return S;
}
// Reporte les valeurs communes dans les champs qui ne sont pas « propres à l'onglet »
export function relier(releve, o, S) {
  S.lies.clear(); S.refus.length = 0; const bornes = Object.fromEntries(plats(o).map(c => [c[0], c]));
  for (const [k, ck] of Object.entries(o.communs || {})) {
    const v = releve.communs[ck]; if (v === undefined || S.libres.has(k)) continue;
    if (o.choix?.[k]) { const x = o.traduire?.[k]?.[v] ?? v; if (o.choix[k].includes(x)) { S.choix[k] = x; S.lies.add(k); } continue; }
    const [, , , min, max] = bornes[k]; if (!dedans(v, min, max)) { S.refus.push(k); continue; }
    S.E[k] = v; S.lies.add(k); const d = releve.doutes[ck]; d && d.every(x => dedans(x, min, max)) ? S.doutes[k] = d : delete S.doutes[k]; ORIGINES.includes(releve.origines[ck]) ? S.origines[k] = releve.origines[ck] : delete S.origines[k];
  }
}
const visibles = (o, S) => { const c = o.caches ? o.caches(S.E, S.mode, S.choix) : [], v = o.visible?.[S.mode], ch = new Set((o.champs.charge || []).map(x => x[0])); return k => !c.includes(k) && !(v && ch.has(k) && !v.includes(k)); };
export const doutesUtiles = (o, S) => { const v = visibles(o, S); return Object.fromEntries(Object.entries(S.doutes).filter(([k]) => v(k))); };
export { visibles };
// Un onglet sans page : même calcul, rien n'est dessiné
export function sansPage(faire) { const C = {}, o = faire({ $: () => null, t: k => k, C, recalculer() {} }); return { o, C }; }
export function bilan(releve, id, faire, forcer) {
  const { o, C } = sansPage(faire), S = etatDe(releve, id, o); Object.assign(S.E, forcer); Object.assign(C, S.choix);
  const V = o.evaluer(S.E, S.mode); if (!V) return { S, o, V: null };
  const D = doutesUtiles(o, S); for (const k of Object.keys(forcer || {})) delete D[k];
  return { S, o, C, V, pire: V.reduce((a, b) => b.taux > a.taux ? b : a), issue: issue(V), f: fourchette(E => o.evaluer(E, S.mode), S.E, D) };
}
