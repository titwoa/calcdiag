// Les règles suivies par les calculs (textes/0-regles.md) et les relectures reçues (textes/0-relectures.md) : pour la page « Méthode », pour les lignes de calcul et pour la note PDF.
import { lire } from './textes';
export type Regle = { id: string; nom: string; texte: string; etat: string; note?: string; ecart?: string; renvoi?: string; lignes: Record<string, string> };
const lu = lire('0-regles'), rel = lire('0-relectures');
export const methode = lu, relectures = rel;
export const regles = lu.meta.regles as Regle[];
for (const r of regles) if (!lu.meta.etats[r.etat]) throw new Error(`textes/0-regles.md : état inconnu pour « ${r.id} »`);
const de = (id: string) => ['commun', id].flatMap((p) => regles.flatMap((r) => (r.lignes[p] ?? '').split(' ').filter(Boolean).map((k) => [k, r.id] as const)));
// { clé de ligne: id de règle } ; et le détail des règles citées par la page
export const reglesPage = (id: string) => Object.fromEntries(de(id));
export const detailRegles = (id: string) => Object.fromEntries(regles.filter((r) => de(id).some(([, x]) => x === r.id)).map((r) => [r.id, { nom: r.nom, texte: r.texte, lu: lu.meta.etats[r.etat], court: r.texte + (r.etat === 'site' ? '' : ` (${lu.meta.etats[r.etat]})`), ...(r.note ? { note: r.note } : {}), ...(r.ecart ? { ecart: r.ecart } : {}) }]));
// Relectures d'une page par une personne qualifiée : vide tant que personne ne l'a relue
export const relecturesDe = (id: string) => ((rel.meta.relectures ?? []) as { page: string; nom: string; qualite: string; date: string; revision: string; portee: string }[]).filter((x) => x.page === id);
