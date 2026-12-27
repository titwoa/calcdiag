// codifab.mjs — la page Bois comparée au tableau « Sol 1 » du document Codifab « Initiation à la charpente » : solives C18 de logement (1,5 kN/m² et 2 kN concentrés), charge permanente maximale en daN/m.
// Cas courts où la flexion commande. Les portées longues sont limitées par les vibrations, que la page ne vérifie pas ; les très courtes, par l'appui, dont la longueur n'est pas donnée.
import { verifier, CLASSES } from "../src/calcul/moteur-bois.js";
import { REDUIT } from "../src/calcul/usages-bois.js";
const CAS = [[65, 175, .5, 3.25, 50], [75, 200, .6, 2, 545], [75, 200, .6, 2.5, 310], [65, 150, .6, 1.75, 235], [65, 150, .6, 2, 150], [100, 150, .6, 2.25, 255], [100, 150, .6, 2.5, 185], [75, 150, .6, 1.75, 310], [75, 175, .6, 2.5, 195]], fautes = [];
const base = { mode: "repartie", la: .1, pa: 0, bois: CLASSES.C18, service: 0, duree: "moyen", q: 1.5, Q: 0, Qk: 2, x: 0, psi2: .3, lI: 300, lF: 200, Em: null, R: null };
for (const [b, h, e, L, lu] of CAS) {
  let a = 0, c = 60; for (let i = 0; i < 40; i++) { const m = (a + c) / 2; Math.max(...verifier({ ...base, b: b / 1000 * REDUIT, h: h / 1000 * REDUIT, e, L, g: m / e }).V.map(v => v.taux)) > 1 ? c = m : a = m; }
  const g = a * 100; if (g < lu - 1 || g > lu + 5) fautes.push(`${b} × ${h}, ${L} m : ${g.toFixed(0)} daN/m pour ${lu}`);      // le tableau est arrondi à 5 daN/m vers le bas
}
if (fautes.length) { console.error(`Codifab, ${fautes.length} écart(s) :\n${fautes.join("\n")}`); process.exit(1); }
console.log(`Bois : ${CAS.length} cas du tableau Codifab retrouvés, à 5 daN/m près.`);
