// Lit textes/*.md : un en-tête YAML (libellés, alertes, verdicts) puis le texte « Comprendre le résultat ».
//   {version:paquet} : version lue dans package.json ;
//   {renvoi:cle} : partie et page du guide (donnees.json), avec un lien vers le PDF à cette page ; {exemple:cle} : valeur calculée par les moteurs ; {x} : valeur mise par la page.
import { load } from 'js-yaml';
import { Marked } from 'marked';
import donnees from './donnees.json';
import collection from '../../travail/guides_calcul/donnees/guides.json';
import paquets from '../package.json';
import { exemples } from './exemples.js';

const bruts = import.meta.glob('../textes/*.md', { query: '?raw', import: 'default', eager: true }) as Record<string, string>;
export const noms = Object.keys(bruts).map((k) => k.split('/').pop()!.replace('.md', '')).filter((n) => !n.startsWith('0-')).sort((a, b) => parseInt(a) - parseInt(b));
const N = '\u00a0', marked = new Marked();
const insecables = (s: string) => s.replace(/ ([:;!?%»])/g, `${N}$1`).replaceAll('« ', `«${N}`).replace(/(\d) (\d{3})(?!\d)/g, `$1${N}$2`)
  .replace(/(\d|\}) (cm|mm|m|kN|kPa|MPa|kN\/m²|kN·m)(?![\p{L}\d])/gu, `$1${N}$2`).replace(/(\p{L})'/gu, '$1’');

const guides = collection.guides as Record<string, { fichier: string; court: string }>;
// Les guides et les notes : dans guides/ sur le site ; à côté du fichier hors ligne, dans livrables/
export const lienGuide = (g: string) => (process.env.SEUL ? '' : `${import.meta.env.BASE_URL.replace(/\/?$/, '/')}guides/`) + (guides[g]?.fichier ?? ({ ancien: 'note_diagnostic_bati-ancien', pronostic: 'note_pronostic_ouvrages-existants', ponts: 'note_diagnostic_ponts', methodes: 'note_methodes_irp-iqoa-plus', theorie: 'note_theorie_maconnerie', python: 'note_calcul-structure_python' } as Record<string, string>)[g] ?? 'note_normes_diagnostic-structure') + '.pdf';
//   [formule] Nom | formule ; [exemple] texte ; [voir] texte : blocs du calcul pas à pas. Le nom d'une formule, et les « noms » cités par [voir], doivent être affichés plus haut dans l'onglet : sinon, la page n'est pas produite.
const mots = (x: any): string[] => typeof x === 'string' ? [x.split('|')[0].trim()] : x && typeof x === 'object' ? Object.values(x).flatMap(mots) : [];
let communs: any;
function blocs(texte: string, meta: any, nom: string) {
  communs ??= lire('0-site').meta.commun;
  const motifs = [...mots({ calcul: meta.calcul, vues: meta.vues, verifs: meta.verifs, champs: meta.champs, portance: communs.portance })].map((s) => new RegExp('^' + s.split(/\{\w+\}/).map((p) => p.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('.+') + '$', 'i'));
  const connu = (s: string) => { if (!motifs.some((r) => r.test(s.trim()))) throw new Error(`textes/${nom}.md : « ${s.trim()} » n'est affiché nulle part dans l'onglet`); };
  const enLigne = (s: string) => marked.parseInline(s) as string;
  return texte.replace(/^\[(formule|exemple|voir)\] (.*)$/gm, (_, genre, s) => {
    if (genre === 'exemple') return `<p class="exemple"><b>Exemple.</b> ${enLigne(s)}</p>`;
    if (genre === 'voir') { for (const c of s.matchAll(/«\s*(.+?)\s*»/g)) connu(c[1]); return `<p class="voir">${enLigne(s)}</p>`; }
    const i = s.indexOf(' | '), n = s.slice(0, i); connu(n); return `<div class="formule"><span class="nom-formule">${n}</span>${enLigne(s.slice(i + 3))}</div>`;
  });
}
//   {onglet:nom} : nom court d'une page ; (lien:nom) : adresse d'une page du site
const onglet = (p: string) => { const n = noms.find((x) => x.replace(/^\d+-/, '') === p); if (!n) throw new Error(`Page inconnue : « ${p} »`); const m = bruts[`../textes/${n}.md`].match(/^onglet: "([^"]+)"/m); if (!m) throw new Error(`textes/${n}.md : « onglet » absent`); return m[1]; };      // lu dans le texte brut : deux pages peuvent se citer l'une l'autre
export const renvoi = (cle: string) => { const r = (donnees.renvois as any)[cle]; if (!r) throw new Error(`Renvoi inconnu : « ${cle} »`); return `<a class='pdf' target='_blank' rel='noopener' href='${lienGuide(r.guide)}#page=${r.page}'>guide ${guides[r.guide].court.replaceAll(' ', N)}, partie${N}${r.numero}, page${N}${r.page}</a>`; };
export function lire(nom: string) {
  const brut = bruts[`../textes/${nom}.md`];
  if (!brut) throw new Error(`Texte introuvable : textes/${nom}.md`);
  const complet = brut.replaceAll('\r\n', '\n').replace(/\{version:([^}]+)\}/g, (_, p) => { const v = (paquets.dependencies as any)[p]; if (!v) throw new Error(`textes/${nom}.md : paquet inconnu, « ${p} »`); return v; }).replace(/\{(renvoi|exemple):([\w-]+)\}/g, (_, genre, cle) => {
    const r = genre === 'renvoi' ? (donnees.renvois as any)[cle] : (exemples as any)[cle];
    if (r === undefined) throw new Error(`textes/${nom}.md : ${genre} inconnu, « ${cle} »`);
    return genre === 'renvoi' ? `⟦${cle}⟧` : r;
  });
  const m = insecables(complet).replace(/⟦([\w-]+)⟧/g, (_, cle) => renvoi(cle)).replace(/\{onglet:(\w+)\}/g, (_, p) => onglet(p)).replace(/\(lien:(\w+)\)/g, (_, p) => `(${process.env.SEUL ? `#${p}` : `${import.meta.env.BASE_URL.replace(/\/?$/, '/')}${p}/`})`).match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
  if (!m) throw new Error(`En-tête absent : textes/${nom}.md`);
  // Chaque titre « ## » reçoit une ancre (#poutre-3) ; sous « ## Questions fréquentes », chaque « ### » devient une question dépliable.
  const id = nom.replace(/^\d+-/, ''), sommaire: { ancre: string; titre: string }[] = [];
  const meta = load(m[1]) as Record<string, any>, [texte, faq = ''] = (nom.startsWith('0-') ? m[2] : blocs(m[2], meta, nom)).split(/^(?=## Questions fréquentes)/m);
  const titres = (h: string) => h.replace(/<h2>(.*?)<\/h2>/g, (_, titre) => { const ancre = `${id}-${sommaire.length + 1}`; sommaire.push({ ancre, titre: titre.replace(/<[^>]+>/g, '') }); return `<h2 id="${ancre}">${titre}</h2>`; });
  const [debut, ...questions] = faq.split(/^### /m), html = (s: string) => marked.parse(s) as string;
  const plis = questions.map((q) => { const i = q.indexOf('\n'); return `<details><summary>${marked.parseInline(q.slice(0, i).trim())}</summary>${html(q.slice(i))}</details>`; }).join('');
  return { meta, html: titres(html(texte)) + titres(html(debut)) + plis, sommaire };
}
