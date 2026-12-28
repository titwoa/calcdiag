// relecture.mjs — ce qu'il faut à un relecteur pour une page : données, lignes de calcul et résultats de trois cas, en JSON sur la sortie. Lu par travail/outils/relecture.py.
import { jouer, lignesDe, textesDe } from "./lignes.mjs";
const CAS = {
  poutre: [["L'exemple de la page", {}, {}, "repartie"], ["Charge concentrée au tiers d'une portée plus courte", { L: 5.4, x: 1.8, Q: 60, q: 0, la: 40 }, {}, "ponctuelle"], ["Béton faible, section très armée", { fck: 12, o: 25, la: 60 }, {}, "repartie"]],
  plancher: [["L'exemple de la page", {}, {}, "repartie"], ["Machine à quatre pieds", { q: 0 }, {}, "machine"], ["Un pied près d'une poutre", { x: .4, Q: 30, q: 0 }, {}, "pied"]],
  dallage: [["L'exemple de la page", {}, {}, "machine"], ["Stockage étalé", {}, {}, "repartie"], ["Un pied dans l'angle du dallage", { x: .3, y: .3, Q: 20 }, {}, "pied"]],
};
const sortie = {};
for (const [page, cas] of Object.entries(CAS)) {
  const t = textesDe(page), nom = v => (page === "plancher" ? { d: "Dalle, ", p: "Poutre, " }[v.id[0]] : "") + t.verifs[v.id];
  sortie[page] = { cas: [] };
  for (const [titre, champs, choix, mode] of cas) {
    const { r, o, E, html } = await jouer(page, champs, choix, mode), liste = Object.values(o.champs).flat().filter(c => Array.isArray(c));
    if (r.bloque) throw new Error(`${page}, « ${titre} » : la page refuse ces données`);
    const vu = x => JSON.stringify(x.V?.map(v => [v.id, v.a, v.b])), utile = id => [.93, 1.07].some(k => vu(o.calculer({ ...E, [id]: E[id] * k }, mode)) !== vu(r));      // une donnée sans effet sur ce cas n'est pas donnée au relecteur
    sortie[page].cas.push({ titre, mode: t.modes[mode], donnees: liste.filter(([id]) => E[id] && utile(id)).map(([id, unite]) => ({ id, nom: t.champs[id], valeur: E[id], unite })), lignes: lignesDe(html), verifs: r.V.map(v => ({ nom: nom(v), a: v.a, b: v.b, u: v.u, taux: v.taux })) });
  }
}
process.stdout.write(JSON.stringify(sortie));
