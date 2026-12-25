// Les éléments du site : un fichier textes/<n>-<nom>.md et un module src/calcul/<nom>.js. Le numéro donne l'ordre du menu.
import { existsSync, statSync } from 'node:fs';
import { lire, lienGuide, noms } from './textes';
export const seul = !!process.env.SEUL;
export const site = lire('0-site');
export const glossaire = lire('0-glossaire').meta;
export const colophon = lire('0-colophon');
export const elements = noms.map((nom) => ({ id: nom.replace(/^\d+-/, ''), ...lire(nom) }));
const base = import.meta.env.BASE_URL.replace(/\/?$/, '/');
export const lien = (id = '') => seul ? `#${id}` : base + (id && `${id}/`);
// Textes d'un onglet : les mots communs, puis les siens ; « listes » et « champs » s'ajoutent au lieu de se remplacer
export const textesDe = (id: string) => {
  const m = elements.find((x) => x.id === id)!.meta, c = site.meta.commun, autres = elements.filter((x) => x.id !== 'ouvrage');
  return { ...c, ...m, listes: { ...c.listes, ...m.listes }, champs: { ...c.champs, ...m.champs }, ...(id === 'ouvrage' ? { elements: Object.fromEntries(autres.map((x) => [x.id, x.meta.onglet])), liens: Object.fromEntries(autres.map((x) => [x.id, lien(x.id)])) } : {}) };
};
// Guides PDF : copiés dans public/guides par « just publier »
export const documents = (site.meta.documents as { guide: string; fichier: string; titre: string; texte: string }[]).map((d) => {
  const f = `public/guides/${d.fichier}`;
  if (!existsSync(f)) throw new Error(`Guide absent : web/${f}. Lancer « just guides-site ».`);
  return { ...d, lien: lienGuide(d.guide), poids: `PDF, ${(statSync(f).size / 1e6).toFixed(1).replace('.', ',')}\u00a0Mo` };
});
