// batiment.js — le dessin de l'accueil : coupe au trait d'un bâtiment imaginaire. Chaque étiquette ouvre la page d'un élément.
const N = "#16202a", A = "#1f4e79", G = "#4a5662", BETON = 'fill="url(#beton-coupe)" stroke="#16202a" stroke-width="1.3"', VU = 'fill="#fff" stroke="#16202a" stroke-width="1"';
const R = (x, y, l, h, o = BETON) => `<rect x="${x}" y="${y}" width="${l}" height="${h}" ${o}/>`, L = (a, b, c, d, o) => `<path d="M${a} ${b}L${c} ${d}" fill="none" ${o}/>`, acier = (a, b, c, d, e = 1.8) => L(a, b, c, d, `stroke="${A}" stroke-width="${e}"`);
const fleche = (x, y1, y2) => L(x, y1, x, y2 - 5, `stroke="${A}" stroke-width="1.2"`) + `<path d="M${x - 3.5} ${y2 - 8}L${x} ${y2}L${x + 3.5} ${y2 - 8}z" fill="${A}"/>`;
const cote = (a, b, c, d) => L(a, b, c, d, `stroke="${G}" stroke-width=".8"`) + [[a, b], [c, d]].map(([x, y]) => L(x - 4, y + 4, x + 4, y - 4, `stroke="${G}" stroke-width="1"`)).join("");
const X1 = 210, X2 = 450, X3 = 690, SOL = 400;                          // mur, poteau intérieur, poteau de droite ; dessus du dallage
export function batiment(noms, lien, alt) {                             // noms : { id: nom affiché }
  let s = "";
  // Sol : ligne du terrain et hachures
  for (const [a, b] of [[150, X1 - 8], [X3 + 11, 760]]) { s += L(a, SOL + 10, b, SOL + 10, `stroke="${N}" stroke-width="1.3"`); for (let x = a + 8; x < b; x += 14) s += L(x, SOL + 10, x - 8, SOL + 19, `stroke="${G}" stroke-width=".8"`); }
  // Dallage, mur et semelle filante, poteaux et semelles isolées
  s += R(X1 + 14, SOL, X3 - X1 - 25, 13);
  s += R(X1 - 32, SOL + 42, 70, 20) + R(X1 - 8, 70, 22, SOL - 28) + acier(X1 - 26, SOL + 57, X1 + 32, SOL + 57);
  for (const x of [X2, X3]) { s += R(x - 40, SOL + 40, 80, 26) + R(x - 11, 126, 22, SOL - 86, VU) + acier(x - 34, SOL + 60, x + 34, SOL + 60); for (const d of [-7, 7]) s += acier(x + d, 126, x + d, SOL + 56, 1.3); for (let y = 160; y < SOL + 36; y += 16) if (y < 228 || y > 280) s += acier(x - 7, y, x + 7, y, .8); }
  // Plancher haut : poutrelles et entrevous vus en bout, sur une poutre vue de côté
  s += R(X1 - 8, 70, X3 - X1 + 19, 9); for (let x = X1 + 18; x < X3 - 24; x += 34) s += `<path d="M${x + 6} 79h22v13l-3 4h-16l-3 -4z" ${VU}/><path d="M${x - 3} 79h7v12h3v5h-13v-5h3z" ${BETON}/>`;
  s += R(X1 + 14, 96, X3 - X1 - 3, 30, VU) + acier(X1 + 18, 121, X3 + 6, 121, 2.2) + acier(X1 + 18, 100, X3 + 6, 100, 1.2); for (let x = X1 + 26; x < X3 + 4; x += 14) s += acier(x, 100, x, 121, .7);
  // Plancher bas : dalle pleine, poutres coupées
  s += R(X1 + 14, 232, X3 - X1 - 3, 15) + acier(X1 + 18, 243, X3 + 6, 243, 1.4); for (const x of [X2, X3]) { s += R(x - 14, 232, 28, 46) + `<rect x="${x - 9}" y="237" width="18" height="36" fill="none" stroke="${A}" stroke-width="1.1"/>`; for (const d of [-6, 0, 6]) s += `<circle cx="${x + d}" cy="270" r="2" fill="${A}"/>`; }
  // Charge répartie, pression du sol, cotes
  s += L(X1 - 8, 44, X3 + 11, 44, `stroke="${A}" stroke-width="1.2"`); for (let i = 0; i <= 12; i++) s += fleche(X1 - 8 + i * (X3 - X1 + 19) / 12, 44, 68);
  for (const x of [X2, X3]) for (const d of [-30, -10, 10, 30]) s += L(x + d, SOL + 88, x + d, SOL + 73, `stroke="${G}" stroke-width="1"`) + `<path d="M${x + d - 3} ${SOL + 76}l3 -7l3 7z" fill="${G}"/>`;
  s += cote(X1 + 3, SOL + 112, X2, SOL + 112) + cote(X2, SOL + 112, X3, SOL + 112);
  // Étiquettes : [élément, x, y, point visé]
  const etiquette = ([id, x, y, px, py]) => { const g = x < 400, l = 146, bas = y > 480, ax = bas ? x + l / 2 : g ? x + l : x, ay = bas ? y : y + 16;
    return `<a href="${lien(id)}"><path d="M${ax} ${ay}L${px} ${py}" stroke="${G}" stroke-width=".9" fill="none"/><circle cx="${px}" cy="${py}" r="2.6" fill="${G}"/><rect x="${x}" y="${y}" width="${l}" height="32" rx="4" fill="#fff" stroke="#8a95a0"/><text x="${x + l / 2}" y="${y + 21}" text-anchor="middle" font-size="14" font-weight="600" fill="${A}">${noms[id]}</text></a>`; };
  s += [["poutrelles", 0, 60, 236, 86], ["plancher", 0, 196, 262, 239], ["filante", 0, 420, 182, 452], ["poutre", 760, 72, 640, 112], ["poteau", 760, 176, 696, 190], ["descente", 760, 290, 456, 330], ["semelle", 760, 430, 726, 452], ["dallage", 497, 520, 570, 408]].map(etiquette).join("");
  return `<svg viewBox="-4 30 914 526" role="group" aria-label="${alt}">${s}</svg>`;
}
