// Les éléments du site : un fichier textes/<n>-<nom>.md et un module src/calcul/<nom>.js. Leur place dans les menus vient de « familles », dans textes/0-site.md.
import { existsSync, statSync } from 'node:fs';
import { lire, lienGuide, noms } from './textes';
import { detailRegles, reglesPage, relectures, relecturesDe } from './regles';
import { revisionDe } from './revisions';
export const seul = !!process.env.SEUL;
export const site = lire('0-site');
export const glossaire = lire('0-glossaire').meta;
export const colophon = lire('0-colophon');
const lus = new Map(noms.map((nom) => [nom.replace(/^\d+-/, ''), { id: nom.replace(/^\d+-/, ''), ...lire(nom) }]));
// Les familles (onglets du haut) et leurs éléments (menu de gauche). « voir » : éléments d'une autre famille, rappelés sous le menu.
const trouver = (id: string) => { const e = lus.get(id); if (!e) throw new Error(`textes/0-site.md, familles : « ${id} » n'a pas de fichier de textes`); return e; };
export const familles = (site.meta.familles as { id: string; nom: string; elements?: string[]; voir?: string[] }[]).map((f) => ({ id: f.id, nom: f.nom, elements: (f.elements ?? []).map(trouver), voir: (f.voir ?? []).map(trouver) }));
export const elements = familles.flatMap((f) => f.elements);
for (const id of lus.keys()) if (elements.filter((e) => e.id === id).length !== 1) throw new Error(`textes/0-site.md, familles : « ${id} » doit figurer dans une famille, et une seule`);
export const familleDe = (id: string) => familles.find((f) => f.elements.some((e) => e.id === id))!;
const base = import.meta.env.BASE_URL.replace(/\/?$/, '/');
export const lien = (id = '') => seul ? `#${id}` : base + (id && `${id}/`);
// Charges comptées ou non par une page (« cas_charges », dans textes/0-site.md) ; « cas_page » : les mêmes, en deux phrases, pour la note PDF
export const chargesDe = (id: string) => { const c = site.meta.commun.cas_charges, i = c.pages.split(' ').indexOf(id); if (i < 0) return []; return (c.lignes as string[][]).map(([nom, l, note]) => { if (l.length !== c.pages.split(' ').length || !c.etats[l[i]]) throw new Error(`textes/0-site.md, cas_charges : ligne « ${nom} »`); return { nom, note, etat: l[i], mot: c.etats[l[i]] }; }); };
const casDe = (id: string) => Object.fromEntries(['S', 'N'].map((e) => [e, chargesDe(id).filter((x) => x.etat === e).map((x) => x.nom).join(' ; ')]));
export const relectureDe = (id: string) => { const m = relectures.meta, l = relecturesDe(id); return l.length ? l.map((x) => m.relue.replace('{n}', x.nom).replace('{q}', x.qualite).replace('{j}', x.date.split('-').reverse().join('/')).replace('{r}', x.revision).replace('{p}', x.portee)).join(' ') : m.page as string; };
// Textes d'un onglet : les mots communs, puis les siens ; « listes » et « champs » s'ajoutent au lieu de se remplacer
export const textesDe = (id: string) => {
  const m = elements.find((x) => x.id === id)!.meta, c = site.meta.commun, autres = elements.filter((x) => x.id !== 'ouvrage');
  return { ...c, ...m, listes: { ...c.listes, ...m.listes }, champs: { ...c.champs, ...m.champs }, groupes: { ...c.groupes, ...m.groupes }, aides: { ...c.aides, ...m.aides }, cas_charges: undefined, cas_page: casDe(id), regles_page: reglesPage(id), regles_detail: detailRegles(id), chercher: { ...c.chercher, ...m.chercher }, lien_profile: lien('profile'), regles_lien: lien('methode') + (seul ? '-' : '#methode-'), revision_page: revisionDe(id), relecture_page: relectureDe(id), ...(id === 'ouvrage' ? { elements: Object.fromEntries(autres.map((x) => [x.id, `${familleDe(x.id).nom} : ${x.meta.onglet}`])), liens: Object.fromEntries(autres.map((x) => [x.id, lien(x.id)])) } : {}) };
};
// Grand écran : les parties d'un texte se placent côte à côte au lieu d'une seule colonne. Un titre h2 qui a au moins deux sous-titres h3 les range en colonnes ; des h2 courts qui se suivent se rangent entre eux. L'ordre de lecture va de gauche à droite, puis vers le bas.
export function colonnes(html: string) {
  const ranger = (l: string[]) => l.length < 2 ? l.join('') : `<div class="colonnes">${l.map((x) => `<section>${x}</section>`).join('')}</div>`, sorties: string[] = []; let courts: string[] = [];
  // Un tableau de cinq colonnes ou plus garde toute la largeur ; sur un téléphone, il défile de côté
  html = html.replace(/<table>[\s\S]*?<\/table>/g, (t) => (t.match(/<th[ >]/g) ?? []).length < 5 ? t : `<div class="table-large tres-large">${t}</div>`);
  for (const partie of html.split(/(?=<h2)/)) {
    const [tete, ...sous] = partie.split(/(?=<h3)/); if (!sous.length && tete.startsWith('<h2') && !tete.includes('table-large tres-large')) { courts.push(tete); continue; }
    sorties.push(ranger(courts), tete, ranger(sous)); courts = [];
  }
  return [...sorties, ranger(courts)].join('');
}
// Pages autour des calculs : « pages » dans textes/0-site.md
export const infos = Object.entries(site.meta.pages as Record<string, { nom: string }>).map(([id, p]) => { const l = lire(id === 'methode' ? '0-regles' : `0-${id}`); return { id, nom: p.nom, titre: (l.meta.titre_page ?? l.meta.titre) as string, chapeau: (l.meta.chapeau_page ?? l.meta.chapeau ?? '') as string, html: l.html }; });
// Guides PDF : copiés dans public/guides par « just publier »
export const documents = (site.meta.documents as { guide: string; fichier: string; titre: string; texte: string; pages?: string }[]).map((d) => {
  const f = `public/guides/${d.fichier}`;
  if (!existsSync(f)) throw new Error(`Guide absent : web/${f}. Lancer « just guides-site ».`);
  return { ...d, lien: lienGuide(d.guide), poids: `${(statSync(f).size / 1e6).toFixed(1).replace('.', ',')}\u00a0Mo` };
});
