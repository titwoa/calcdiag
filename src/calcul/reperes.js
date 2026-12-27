// reperes.js — portée sur hauteur, comparée aux dimensions courantes. Un usage, jamais une vérification : il n'entre ni dans le taux, ni dans le verdict.
// Plages : manuel de contre-calculs de l'association Canopée, « Dispositions constructives et dimensions courantes ». Pour le bois, une solive porte 1 m de plancher au plus ; au-delà, c'est une poutre maîtresse.
import { fr } from "./commun.js";
export const PLAGES = { solive: [20, 24], poutreBois: [12, 15], ipe: [20, 25], he: [25, 30], dalle: [20, 30], poutre: [10, 16], poutrelles: [0, 22.5] };
export const rapport = (portee, hauteur, genre) => { const [bas, haut] = PLAGES[genre], r = portee / hauteur; return { r, bas, haut, etat: r > haut + 1e-9 ? "elance" : r < bas - 1e-9 ? "trapu" : "courant" }; };
// Ligne du résumé : [clé, valeur]
export const elancement = (t, portee, hauteur, genre) => { const { r, bas, haut, etat } = rapport(portee, hauteur, genre); return ["elancement", `${fr(r, 1)} <small>${t("reperes." + etat)}, ${t(bas ? "reperes.plage" : "reperes.maxi", { a: fr(bas, 0), b: fr(haut, haut % 1 ? 1 : 0) })}</small>`]; };
