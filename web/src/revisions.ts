// La révision d'une page : nombre de commits qui ont touché son texte, son calcul ou les moteurs qu'il emploie, et date du dernier. Une page change de révision sans que les autres bougent : un message d'erreur dit alors laquelle est en cause.
// Le châssis commun (commun, onglet, releve, doutes) n'est pas compté ici : il change la version du site, écrite au pied des pages.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { lire } from './textes';
const git = (...a: string[]) => { try { return execFileSync('git', a, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return ''; } };
const COMMUNS = new Set(['commun.js', 'onglet.js', 'releve.js', 'doutes.js']), textes = readdirSync('textes'), complet = git('rev-parse', '--is-shallow-repository') === 'false';
function calculs(f: string, vus = new Set<string>()) {                 // le module de la page, et tout ce qu'il importe
  if (vus.has(f) || COMMUNS.has(f) || !existsSync(`src/calcul/${f}`)) return vus; vus.add(f);
  for (const [, g] of readFileSync(`src/calcul/${f}`, 'utf8').matchAll(/from "\.\/([\w-]+\.js)"/g)) calculs(g, vus); return vus;
}
export const sourcesDe = (id: string) => [...textes.filter((f) => f.replace(/^\d+-|\.md$/g, '') === id).map((f) => `textes/${f}`), ...[...calculs(`${id}.js`)].map((f) => `src/calcul/${f}`)];
const faites = new Map<string, string>();
export function revisionDe(id: string, sources = sourcesDe(id)) {       // « révision 14 du 27/12/2026 (45e8a15) » ; vide si l'historique de Git manque
  const cle = sources.join(); if (faites.has(cle)) return faites.get(cle)!;
  // Jusqu'au 27 décembre 2026, le site était à la racine du dépôt : on suit aussi l'ancien chemin, et le déplacement seul (R100) ne compte pas
  const faits = complet && sources.length ? git('log', '-M', '--diff-filter=AMD', '--abbrev=7', '--format=%h %cs', '--', ...sources.flatMap((f) => [`:/web/${f}`, `:/${f}`])).split('\n').filter((l) => /^\w+ \d/.test(l)) : [], n = String(faits.length), [commit, date] = faits.length ? faits[0].split(' ') : [], m = lire('0-site').meta.commun.version;
  const s = commit ? m.revision.replace('{n}', n).replace('{j}', date.split('-').reverse().join('/')).replace('{c}', commit) + (git('status', '--porcelain', '--', ...sources) ? `, ${m.modifie}` : '') : '';
  faites.set(cle, s); return s;
}
