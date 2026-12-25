// Branche le calcul sur chaque élément présent dans la page. Fichier unique : un onglet à la fois, choisi par l'ancre.
import './glossaire.js';
import { monter } from './calcul/commun.js';
import { monter as monterOuvrage } from './calcul/ouvrage.js';
const fichiers = import.meta.glob(['./calcul/*.js', '!./calcul/moteur*.js', '!./calcul/{commun,releve,onglet,doutes,sol,ouvrage}.js'], { eager: true, import: 'default' }) as Record<string, any>;
const modules = Object.fromEntries(Object.entries(fichiers).map(([k, v]) => [k.split('/').pop()!.replace('.js', ''), v]));
const textes = JSON.parse(document.getElementById('textes')!.textContent!), sections = [...document.querySelectorAll<HTMLElement>('[data-element]')], onglets = [...document.querySelectorAll<HTMLAnchorElement>('[role=tab]')], prets = new Map<HTMLElement, any>();
function preparer(s: HTMLElement) { const id = s.dataset.element!; if (id === 'site') return;                     // l'accueil n'a rien à calculer
  if (prets.has(s)) return prets.get(s).relire(); prets.set(s, id === 'ouvrage' ? monterOuvrage(s, textes[id], null, id, modules) : monter(s, textes[id], modules[id], id, modules)); }
function ouvrir() {
  const ancre = location.hash.slice(1), voulu = ancre.split('-')[0], s = sections.find((x) => x.dataset.element === voulu) ?? sections[0];   // #poutre : l'onglet ; #poutre-3 : un titre de ses explications
  for (const x of sections) x.hidden = x !== s;
  for (const o of onglets) { const actif = o.hash === `#${s.dataset.element}`; o.setAttribute('aria-selected', String(actif)); o.tabIndex = actif ? 0 : -1; }
  if (s.dataset.element === 'site') onglets[0].tabIndex = 0;
  preparer(s);
  const cible = ancre.includes('-') && document.getElementById(ancre); cible ? cible.scrollIntoView() : scrollTo(0, 0);
}
if (onglets.length) {
  addEventListener('hashchange', ouvrir);
  onglets.forEach((o, i) => o.addEventListener('keydown', (ev) => {
    const j = { ArrowRight: i + 1, ArrowLeft: i - 1 }[ev.key]; if (j === undefined) return;
    const cible = onglets[(j + onglets.length) % onglets.length]; ev.preventDefault(); cible.focus(); cible.click();
  }));
  ouvrir();
} else sections.forEach(preparer);
// Le relevé a changé dans une autre fenêtre, ou l'on revient sur la page : tout relire
const relire = () => { for (const [s, p] of prets) if (!s.hidden && !s.contains(document.activeElement)) p.relire(); };
addEventListener('storage', relire); addEventListener('pageshow', (ev) => { if (ev.persisted) relire(); });
