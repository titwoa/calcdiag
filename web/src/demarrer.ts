// Branche le calcul sur chaque élément présent dans la page. Fichier unique : un onglet à la fois, choisi par l'ancre.
import './glossaire.js';
import { monter } from './calcul/commun.js';
import { monter as monterOuvrage } from './calcul/ouvrage.js';
const fichiers = import.meta.glob(['./calcul/*.js', '!./calcul/moteur*.js', '!./calcul/{commun,releve,onglet,recherche,appareil,doutes,sol,acier,ouvrage,reperes,usages-bois,eclisse,coupes}.js'], { eager: true, import: 'default' }) as Record<string, any>;
const modules = Object.fromEntries(Object.entries(fichiers).map(([k, v]) => [k.split('/').pop()!.replace('.js', ''), v]));
const textes = JSON.parse(document.getElementById('textes')!.textContent!), sections = [...document.querySelectorAll<HTMLElement>('[data-element]')], seul = !!document.querySelector('nav[data-seul]'), familles = [...document.querySelectorAll<HTMLAnchorElement>('nav[data-seul] [data-famille]')], prets = new Map<HTMLElement, any>();
function preparer(s: HTMLElement) { const id = s.dataset.element!; if (!textes[id]) return;                       // l'accueil, l'aide et la méthode n'ont rien à calculer
  if (prets.has(s)) return prets.get(s).relire(); prets.set(s, id === 'ouvrage' ? monterOuvrage(s, textes[id], null, id, modules) : monter(s, textes[id], modules[id], id, modules)); }
function ouvrir() {
  const ancre = location.hash.slice(1), voulu = ancre.split('-')[0], s = sections.find((x) => x.dataset.element === voulu) ?? sections[0];   // #poutre : l'onglet ; #poutre-3 : un titre de ses explications
  for (const x of sections) x.hidden = x !== s;
  for (const f of familles) f.dataset.famille!.split(' ').includes(s.dataset.element!) ? f.setAttribute('aria-current', 'true') : f.removeAttribute('aria-current');
  preparer(s);
  const cible = ancre.includes('-') && document.getElementById(ancre); cible ? cible.scrollIntoView() : scrollTo(0, 0);
}
if (seul) { addEventListener('hashchange', ouvrir); ouvrir(); } else sections.forEach(preparer);
// Le relevé a changé dans une autre fenêtre, ou l'on revient sur la page : tout relire
const relire = () => { for (const [s, p] of prets) if (!s.hidden && !s.contains(document.activeElement)) p.relire(); };
addEventListener('storage', relire); addEventListener('pageshow', (ev) => { if (ev.persisted) relire(); });
// Petit écran : le menu défile en largeur, l'élément ouvert est amené sous les yeux
const montrerMenu = () => document.querySelectorAll<HTMLElement>('.menu [aria-current], .familles [aria-current]').forEach((a) => { const m = a.parentElement!; if (a.offsetParent && m.scrollWidth > m.clientWidth) m.scrollLeft += a.getBoundingClientRect().left - m.getBoundingClientRect().left - 40; });
montrerMenu(); addEventListener('hashchange', montrerMenu);
