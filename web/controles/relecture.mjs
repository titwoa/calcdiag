// relecture.mjs — ce qu'il faut à un relecteur pour une page : données, lignes de calcul et résultats de trois cas, en JSON sur la sortie. Lu par travail/outils/relecture.py.
import { jouer, lignesDe, textesDe } from "./lignes.mjs";
const CAS = {
  poutre: [["L'exemple de la page", {}, {}, "repartie"], ["Charge concentrée au tiers d'une portée plus courte", { L: 5.4, x: 1.8, Q: 60, q: 0, la: 40 }, {}, "ponctuelle"], ["Béton faible, section très armée", { fck: 12, o: 25, la: 60 }, {}, "repartie"]],
  plancher: [["L'exemple de la page", {}, {}, "repartie"], ["Machine à quatre pieds", { q: 0 }, {}, "machine"], ["Un pied près d'une poutre", { x: .4, Q: 30, q: 0 }, {}, "pied"]],
  dallage: [["L'exemple de la page", {}, {}, "machine"], ["Stockage étalé", {}, {}, "repartie"], ["Un pied dans l'angle du dallage", { x: .3, y: .3, Q: 20 }, {}, "pied"]],
  plancherbois: [["L'exemple de la page", {}, {}], ["Solives entaillées et filantes, bois C18", { hent: 14, q: 2.5 }, { boisS: "C18", pose: "filantes" }], ["Stockage, solives de mur à mur, bois attaqué", { Ls: 3, q: 3.5, pa: 5 }, { complet: "non", duree: "long", vib: "non" }]],
  feu: [["Une dalle, l'exemple de la page", {}, {}, "dalle"], ["Un poteau exposé sur plusieurs faces", {}, {}, "poteau"], ["Une poutre en bois massif, quatre faces exposées", { q: 4 }, { faces: "4", duree: "30" }, "bois"]],
  continue: [["L'exemple de la page", {}, {}], ["Trois travées inégales", { L1: 4, L2: 6, L3: 3, q: 25 }, { nt: "3" }], ["Semelle du haut libre, rouille", { pe: 1, q: 20 }, { haute: "non" }]],
  assemblage: [["Des plats tendus, l'exemple de la page", {}, {}, "traction"], ["Le bout d'une poutre", {}, {}, "about"], ["Des cordons de soudure, acier S355", { a: 4, l: 150 }, { nuance: "S355" }, "soudure"]],
  arc: [["L'exemple de la page", {}, {}, "repartie"], ["Charge concentrée au quart de l'ouverture", { xq: .75, Q: 15 }, {}, "ponctuelle"], ["Voûte plate retenue par des tirants", { L0: 4, f0: .5, e: 22 }, { appui: "tirant" }, "repartie"]],
  soutenement: [["Un mur poids en pierre, l'exemple de la page", {}, {}, "poids"], ["Mur poids incliné vers les terres, avec de l'eau", { hw: .6, q: 0, B: 1.6 }, { fruit: "amont" }, "poids"], ["Mur en béton armé avec talon, terrain en pente", { H: 3, beta: 10 }, {}, "console"]],
};
const demandees = process.argv.slice(2); for (const p of demandees) if (!CAS[p]) throw new Error(`Pas de dossier de relecture pour « ${p} ». Pages : ${Object.keys(CAS).join(", ")}`);
const sortie = {};
for (const [page, cas] of Object.entries(CAS).filter(([p]) => !demandees.length || demandees.includes(p))) {
  const t = textesDe(page), nom = v => (page === "plancher" ? { d: "Dalle, ", p: "Poutre, " }[v.id[0]] : t.parties?.[v.ou] ? `${t.parties[v.ou]}, ` : "") + t.verifs[v.id];
  sortie[page] = { cas: [] };
  for (const [titre, champs, choix, mode] of cas) {
    const { r, o, E, html } = await jouer(page, champs, choix, mode), liste = Object.values(o.champs).flat().filter(c => Array.isArray(c));
    if (r.bloque) throw new Error(`${page}, « ${titre} » : la page refuse ces données`);
    const vu = x => JSON.stringify(x.V?.map(v => [v.id, v.a, v.b])), utile = id => [.93, 1.07].some(k => vu(o.calculer({ ...E, [id]: E[id] * k }, mode)) !== vu(r));      // une donnée sans effet sur ce cas n'est pas donnée au relecteur
    sortie[page].cas.push({ titre, mode: t.modes?.[mode] ?? "", donnees: liste.filter(([id]) => E[id] && utile(id)).map(([id, unite]) => ({ id, nom: t.champs[id], valeur: E[id], unite })), lignes: lignesDe(html), verifs: r.V.map(v => ({ nom: nom(v), a: v.a, b: v.b, u: v.u, taux: v.taux })) });
  }
}
process.stdout.write(JSON.stringify(sortie));
