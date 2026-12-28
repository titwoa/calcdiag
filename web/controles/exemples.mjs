// exemples.mjs — les valeurs affichées par le site, en JSON sur la sortie : lues par travail/outils/correspondance.py.
await import("./lignes.mjs");
const m = await import("../src/exemples.js");
process.stdout.write(JSON.stringify(m.default ?? m.exemples));
