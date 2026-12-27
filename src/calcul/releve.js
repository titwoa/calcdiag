// releve.js — le relevé d'un ouvrage : gardé dans ce navigateur (localStorage), enregistré et rouvert en fichier JSON. Rien n'est envoyé.
// { format, version, ouvrage: { nom, date, auteur }, communs: {clé: valeur}, doutes, origines (des valeurs communes), carottes: [], onglets: { id: { E, mode, choix, doutes, origines, libres, avant } } }
const CLE = "calculs-ba", FORMAT = "calculs-BA";
export const ORIGINES = ["mesure", "plan", "document", "descente", "suppose"];
export const vide = () => ({ format: FORMAT, version: 1, ouvrage: { nom: "", date: "", auteur: "" }, communs: {}, doutes: {}, origines: {}, carottes: [], onglets: {} });
const objet = x => x && typeof x === "object" && !Array.isArray(x) ? x : {}, texte = (x, n = 120) => typeof x === "string" ? x.slice(0, n) : "", nom = k => /^[A-Za-z]\w{0,20}$/.test(k) && !(k in Object.prototype);
const nombres = x => Object.fromEntries(Object.entries(objet(x)).filter(([k, v]) => nom(k) && Number.isFinite(v)));
const mots = x => Object.fromEntries(Object.entries(objet(x)).filter(([k, v]) => nom(k) && typeof v === "string").map(([k, v]) => [k, v.slice(0, 40)]));
const communs = x => ({ ...nombres(x), ...mots(x) });
const paires = x => Object.fromEntries(Object.entries(objet(x)).filter(([k, v]) => nom(k) && Array.isArray(v) && v.length === 2 && v.every(Number.isFinite) && v[0] <= v[1]));
const onglet = x => ({ E: nombres(x.E), mode: texte(x.mode, 20), choix: mots(x.choix), doutes: paires(x.doutes), origines: mots(x.origines), libres: (Array.isArray(x.libres) ? x.libres : []).filter(k => typeof k === "string" && nom(k)),
  ...(x.avant ? { avant: { t: +objet(x.avant).t || 0, etat: ["hors", "nonv"].includes(objet(x.avant).etat) ? x.avant.etat : "", adm: texte(objet(x.avant).adm), cause: texte(objet(x.avant).cause), haut: Number.isFinite(objet(x.avant).haut) ? x.avant.haut : null } } : {}) });
// Ne garde d'un fichier que ce qui a la forme attendue ; les bornes de chaque champ sont vérifiées par l'onglet
export function nettoyer(x) {
  if (objet(x).format !== FORMAT || x.version !== 1) return null;
  return { ...vide(), ouvrage: { nom: texte(objet(x.ouvrage).nom), date: texte(objet(x.ouvrage).date, 10), auteur: texte(objet(x.ouvrage).auteur) }, communs: communs(x.communs), doutes: paires(x.doutes), origines: mots(x.origines),
    carottes: (Array.isArray(x.carottes) ? x.carottes : []).slice(0, 60).map(nombres).filter(c => c.f > 0 && c.D > 0 && c.l > 0).map(({ f, D, l }) => ({ f, D, l })),
    onglets: Object.fromEntries(Object.entries(objet(x.onglets)).filter(([k, v]) => nom(k) && v && typeof v === "object").map(([k, v]) => [k, onglet(v)])) };
}
let memoire = null, bloque = false;                                    // si le navigateur refuse d'enregistrer : la page garde tout en mémoire
export function lire() {
  if (!bloque) try { const s = localStorage.getItem(CLE); return s ? nettoyer(JSON.parse(s)) || vide() : vide(); } catch { bloque = true; }
  return structuredClone(memoire || vide());
}
export function ecrire(r) { memoire = r; try { localStorage.setItem(CLE, JSON.stringify(r)); } catch { bloque = true; } return r; }
export const maj = f => { const r = lire(); f(r); return ecrire(r); };
export const enMemoire = () => bloque;
