// batiment.js — le dessin de l'accueil : coupe d'un bâtiment imaginaire. Chaque étiquette donne le taux de l'exemple et ouvre l'onglet.
const B = "#e9ecea", BT = "#0f261d", AC = "#7cc4e0", CH = "#ff9d8a", COUL = { ok: "#1f6b4b", juste: "#8a5600", non: "#b52a2a" };
const R = (x, y, l, h, o = `fill="${B}"`) => `<rect x="${x}" y="${y}" width="${l}" height="${h}" ${o}/>`, L = (a, b, c, d, o) => `<line x1="${a}" y1="${b}" x2="${c}" y2="${d}" ${o}/>`, acier = (a, b, c, d, e = 2) => L(a, b, c, d, `stroke="${AC}" stroke-width="${e}"`);
const fleche = (x, y1, y2, o = "") => L(x, y1, x, y2 - 5, `stroke="${CH}" stroke-width="2" ${o}`) + `<path d="M${x - 4.5} ${y2 - 9}L${x} ${y2}L${x + 4.5} ${y2 - 9}z" fill="${CH}"/>`;
const X1 = 200, X2 = 450, X3 = 690, SOL = 408;                          // mur, poteau intérieur, poteau de droite ; dessus du dallage
export function batiment(e, lien, alt) {                                // e : { id: { nom, taux, classe, passe } }
  let s = "";
  // Sol en couches, puis dallage et sa forme
  s += R(150, SOL + 12, 600, 38, 'fill="#5b5140"') + R(150, SOL + 50, 600, 62, 'fill="#453d31"');
  for (let i = 0; i < 46; i++) s += `<circle cx="${160 + (i * 233.7 + 40 * Math.sin(i * 5.3)) % 580}" cy="${(SOL + 82 + 22 * Math.sin(i * 12.9)).toFixed(1)}" r="1.3" fill="#8d8069"/>`;
  s += R(X1 + 14, SOL, X3 - X1 - 28, 13) + L(330, SOL, 330, SOL + 5, `stroke="${BT}" stroke-width="2"`) + L(570, SOL, 570, SOL + 5, `stroke="${BT}" stroke-width="2"`);
  // Mur et semelle filante ; poteaux et semelles isolées
  s += R(X1 - 8, 70, 22, SOL - 70 + 42) + R(X1 - 32, SOL + 42, 70, 20) + acier(X1 - 26, SOL + 57, X1 + 32, SOL + 57);
  for (const x of [X2, X3]) { s += R(x - 11, 116, 22, SOL - 116 + 40) + R(x - 40, SOL + 40, 80, 26) + acier(x - 34, SOL + 60, x + 34, SOL + 60); for (const d of [-7, 7]) s += acier(x + d, 116, x + d, SOL + 58, 1.6); for (let y = 160; y < SOL + 40; y += 14) if (y < 228 || y > 278) s += acier(x - 7, y, x + 7, y, .9); }
  // Plancher haut : poutrelles et entrevous vus en bout, dalle de compression, sur une poutre vue de côté
  s += R(X1 - 8, 70, X3 - X1 + 19, 8) + R(X3 - 14, 78, 25, 18); for (let x = X1 + 18; x < X3 - 24; x += 34) s += `<path d="M${x + 5} 78h24v14l-3 4h-18l-3 -4z" fill="#b9a58a" stroke="${BT}" stroke-width="1"/><circle cx="${x + 12}" cy="87" r="2.6" fill="${BT}"/><circle cx="${x + 22}" cy="87" r="2.6" fill="${BT}"/><path d="M${x - 3} 78h6v13h4v5h-14v-5h4z" fill="${B}"/>`;
  s += R(X1 - 8, 96, X3 - X1 + 19, 30) + acier(X1, 121, X3 + 6, 121, 2.6) + acier(X1, 100, X3 + 6, 100, 1.4); for (let x = X1 + 20, i = 0; x < X3 - 8; x += 13, i++) if (Math.abs(x - X2) > 10) s += acier(x, 100, x, 121, .9);
  // Plancher bas : dalle pleine, poutres vues en bout
  s += R(X1, 232, X3 - X1 + 11, 15) + acier(X1 + 4, 243, X3 + 6, 243, 1.8); for (let x = X1 + 24; x < X3; x += 16) s += `<circle cx="${x}" cy="239.500" r="1.3" fill="${AC}"/>`;
  for (const x of [X2, X3]) { s += R(x - 14, 232, 28, 46, `fill="${B}" stroke="${BT}" stroke-width="1"`) + `<rect x="${x - 9}" y="237" width="18" height="36" fill="none" stroke="${AC}" stroke-width="1.4"/>`; for (const d of [-6, 0, 6]) s += `<circle cx="${x + d}" cy="270" r="2" fill="${AC}"/>`; }
  // Charges : répartie en haut, machine sur la dalle, chariot sur le dallage
  s += L(X1 + 20, 46, X3 - 10, 46, `stroke="${CH}" stroke-width="2"`); for (let x = X1 + 20; x <= X3 - 10; x += 40) s += fleche(x, 46, 69);
  s += R(300, 184, 66, 40, 'rx="3" fill="#33564a" stroke="#9fc3b3"') + R(310, 192, 26, 16, 'fill="#9fc3b3"') + `<circle cx="352" cy="200" r="6" fill="none" stroke="#9fc3b3" stroke-width="2"/>` + R(304, 224, 8, 8, 'fill="#9fc3b3"') + R(354, 224, 8, 8, 'fill="#9fc3b3"');
  s += `<path d="M545 398v-20h14l8 -22h20l8 22v20z" fill="#33564a" stroke="#9fc3b3"/><path d="M541 350v50M541 398h-26" stroke="#9fc3b3" stroke-width="3" fill="none"/><circle cx="555" cy="400" r="8" fill="#17382b" stroke="#9fc3b3" stroke-width="2.500"/><circle cx="587" cy="400" r="8" fill="#17382b" stroke="#9fc3b3" stroke-width="2.500"/>` + R(515, 376, 22, 20, 'fill="#b9a58a"');
  // La charge descend jusqu'au sol
  s += fleche(X2 + 26, 290, 392, 'stroke-dasharray="6 4"') + [-26, 0, 26].map(d => fleche(X2 + d, SOL + 70, SOL + 92)).join("");
  // Étiquettes : [élément, x, y, point visé]
  const etiquette = ([id, x, y, px, py]) => { const v = e[id], g = x < 400, bas = y > 480, ax = bas ? x + 77 : g ? x + 154 : x, ay = bas ? y : y + 24;
    return `<a href="${lien(id)}" aria-label="${v.nom} : taux ${v.taux}, ${v.passe ? "OK" : "NOK"}"><path d="M${ax} ${ay}L${px} ${py}" stroke="#fff" stroke-width="1.3" fill="none"/><circle cx="${px}" cy="${py}" r="4" fill="#fff" stroke="${BT}"/><rect x="${x}" y="${y}" width="154" height="48" rx="6" fill="#fff"/><rect x="${x}" y="${y}" width="5" height="48" rx="2" fill="${COUL[v.classe]}"/><text x="${x + 14}" y="${y + 18}" font-size="13.500" fill="#4c5852">${v.nom}</text><text x="${x + 14}" y="${y + 39}" font-size="19" font-weight="700" fill="${COUL[v.classe]}">${v.taux}</text><text x="${x + 142}" y="${y + 39}" font-size="13" font-weight="700" text-anchor="end" fill="${COUL[v.classe]}">${v.passe ? "OK" : "NOK"}</text></a>`; };
  s += [["poutrelles", 0, 62, 235, 86], ["plancher", 0, 200, 262, 239], ["filante", 0, 400, 176, 460], ["poutre", 736, 74, 620, 112], ["poteau", 736, 178, 690, 190], ["descente", 736, 290, 482, 336], ["semelle", 736, 420, 722, 460], ["dallage", 262, 494, 300, 415]].map(etiquette).join("");
  return `<svg viewBox="-2 30 894 516" role="group" aria-label="${alt}">${s}</svg>`;
}
