// batiment.js — le dessin de l'accueil : coupe d'un bâtiment imaginaire. Chaque étiquette donne le taux de l'exemple et ouvre l'onglet.
const B = "#cfd8d3", BT = "#33453d", AC = "#1f7fa6", CH = "#d6452f", COUL = { ok: "#1f6b4b", juste: "#8a5600", non: "#b52a2a" };
const R = (x, y, l, h, o = `fill="${B}"`) => `<rect x="${x}" y="${y}" width="${l}" height="${h}" ${o}/>`, L = (a, b, c, d, o) => `<line x1="${a}" y1="${b}" x2="${c}" y2="${d}" ${o}/>`, acier = (a, b, c, d, e = 2) => L(a, b, c, d, `stroke="${AC}" stroke-width="${e}"`);
const fleche = (x, y1, y2, o = "") => L(x, y1, x, y2 - 5, `stroke="${CH}" stroke-width="2" ${o}`) + `<path d="M${x - 4.5} ${y2 - 9}L${x} ${y2}L${x + 4.5} ${y2 - 9}z" fill="${CH}"/>`;
const X1 = 200, X2 = 450, X3 = 690, SOL = 408;                          // mur, poteau intérieur, poteau de droite ; dessus du dallage
export function batiment(e, lien, alt) {                                // e : { id: { nom, taux, classe, passe } }
  // Une personne casquée, un mètre ou une tablette à la main ; pieds en (x, y), tournée vers la droite (1) ou la gauche (-1)
  const qui = (x, y, veste, casque, sens) => `<g transform="translate(${x} ${y}) scale(${sens} 1)"><path d="M-6 0L-4 -22H5L7 0H2L.5 -15L-1.500 0z" fill="#3a4a5a"/><path d="M-6 -22V-39q0 -5 5 -5h3q5 0 5 5v17z" fill="${veste}"/><path d="M-6 -31H7" stroke="#ffe9a8" stroke-width="2.500"/><path d="M4 -39L14 -31" stroke="${veste}" stroke-width="4" stroke-linecap="round"/><rect x="13" y="-36" width="8" height="11" rx="1.500" fill="#fff" stroke="#33453d"/><circle cx="1" cy="-50" r="5.500" fill="#d9a27c"/><path d="M-6 -51a7 7 0 0 1 14 0h3v2H-6z" fill="${casque}" stroke="#33453d" stroke-width=".8"/></g>`;
  let s = "";
  // Ciel, nuages, arbres ; sol en couches, sous l'herbe
  s += '<defs><linearGradient id="ciel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a9d8ec"/><stop offset="1" stop-color="#eaf6f4"/></linearGradient></defs>' + R(-16, 0, 922, 560, 'fill="url(#ciel)"');
  const nuage = (x, y, k) => `<path transform="translate(${x} ${y}) scale(${k})" d="M0 0a13 13 0 0 1 3 -25a20 20 0 0 1 37 -6a15 15 0 0 1 24 12a10 10 0 0 1 0 19z" fill="#fff" fill-opacity=".85"/>`, arbre = (x, k, c, f) => `<g transform="translate(${x} ${SOL + 14}) scale(${k})"><path d="M-4 0V-46H4V0z" fill="#8a6242"/><circle cx="0" cy="-72" r="32" fill="${c}"/><circle cx="-20" cy="-54" r="21" fill="${c}"/><circle cx="21" cy="-52" r="20" fill="${c}"/><circle cx="-8" cy="-80" r="15" fill="${f}"/></g>`;
  s += nuage(28, 46, .95) + nuage(620, 34, .7) + nuage(792, 58, 1.05) + arbre(112, .98, "#69a765", "#83bd78") + arbre(46, .72, "#4f9160", "#69a765") + arbre(784, .86, "#69a765", "#83bd78") + arbre(852, 1.05, "#4f9160", "#69a765");
  s += R(-16, SOL + 12, 922, 38, 'fill="#c99a63"') + R(-16, SOL + 50, 922, 102, 'fill="#a97a4b"') + R(-16, SOL + 10, 922, 6, 'fill="#6fae62"');
  s += R(X1 + 14, 126, X3 - X1 - 25, 106, 'fill="#fff6df"') + R(X1 + 14, 247, X3 - X1 - 25, 161, 'fill="#fdebc9"') + R(X1 + 14, SOL + 10, X3 - X1 - 25, 6, 'fill="#c99a63"');   // pièces éclairées
  for (const [x, y] of [[498, 146], [560, 146], [622, 146]]) s += R(x, y, 32, 40, 'rx="2" fill="#bfe3ef" stroke="#fff" stroke-width="3"');
  for (const [x, y] of [[250, 272], [330, 272], [600, 290]]) s += R(x, y, 46, 48, 'rx="2" fill="#bfe3ef" stroke="#fff" stroke-width="3"') + L(x + 23, y, x + 23, y + 48, 'stroke="#fff" stroke-width="2.500"');
  for (let i = 0; i < 70; i++) s += `<circle cx="${-8 + (i * 233.7 + 40 * Math.sin(i * 5.3)) % 900}" cy="${(SOL + 82 + 22 * Math.sin(i * 12.9)).toFixed(1)}" r="1.3" fill="#dcb98c"/>`;
  s += R(X1 + 14, SOL, X3 - X1 - 28, 13) + L(330, SOL, 330, SOL + 5, `stroke="${BT}" stroke-width="2"`) + L(570, SOL, 570, SOL + 5, `stroke="${BT}" stroke-width="2"`);
  // Mur et semelle filante ; poteaux et semelles isolées
  s += R(X1 - 8, 70, 22, SOL - 70 + 42) + R(X1 - 32, SOL + 42, 70, 20) + acier(X1 - 26, SOL + 57, X1 + 32, SOL + 57);
  for (const x of [X2, X3]) { s += R(x - 11, 116, 22, SOL - 116 + 40) + R(x - 40, SOL + 40, 80, 26) + acier(x - 34, SOL + 60, x + 34, SOL + 60); for (const d of [-7, 7]) s += acier(x + d, 116, x + d, SOL + 58, 1.6); for (let y = 160; y < SOL + 40; y += 14) if (y < 228 || y > 278) s += acier(x - 7, y, x + 7, y, .9); }
  // Plancher haut : poutrelles et entrevous vus en bout, dalle de compression, sur une poutre vue de côté
  s += R(X1 - 8, 70, X3 - X1 + 19, 8) + R(X3 - 14, 78, 25, 18); for (let x = X1 + 18; x < X3 - 24; x += 34) s += `<path d="M${x + 5} 78h24v14l-3 4h-18l-3 -4z" fill="#e08a5b" stroke="${BT}" stroke-width="1"/><circle cx="${x + 12}" cy="87" r="2.6" fill="${BT}"/><circle cx="${x + 22}" cy="87" r="2.6" fill="${BT}"/><path d="M${x - 3} 78h6v13h4v5h-14v-5h4z" fill="${B}"/>`;
  s += R(X1 - 8, 96, X3 - X1 + 19, 30) + acier(X1, 121, X3 + 6, 121, 2.6) + acier(X1, 100, X3 + 6, 100, 1.4); for (let x = X1 + 20, i = 0; x < X3 - 8; x += 13, i++) if (Math.abs(x - X2) > 10) s += acier(x, 100, x, 121, .9);
  // Plancher bas : dalle pleine, poutres vues en bout
  s += R(X1, 232, X3 - X1 + 11, 15) + acier(X1 + 4, 243, X3 + 6, 243, 1.8); for (let x = X1 + 24; x < X3; x += 16) s += `<circle cx="${x}" cy="239.500" r="1.3" fill="${AC}"/>`;
  for (const x of [X2, X3]) { s += R(x - 14, 232, 28, 46, `fill="${B}" stroke="${BT}" stroke-width="1"`) + `<rect x="${x - 9}" y="237" width="18" height="36" fill="none" stroke="${AC}" stroke-width="1.4"/>`; for (const d of [-6, 0, 6]) s += `<circle cx="${x + d}" cy="270" r="2" fill="${AC}"/>`; }
  // Charges : répartie en haut, machine sur la dalle, chariot sur le dallage
  s += L(X1 + 20, 46, X3 - 10, 46, `stroke="${CH}" stroke-width="2"`); for (let x = X1 + 20; x <= X3 - 10; x += 40) s += fleche(x, 46, 69);
  s += R(300, 184, 66, 40, 'rx="4" fill="#2f8f83" stroke="#1d5f57"') + R(310, 192, 26, 16, 'fill="#d8f3ec"') + `<circle cx="352" cy="200" r="6" fill="#f4c542" stroke="#1d5f57" stroke-width="2"/>` + R(304, 224, 8, 8, 'fill="#1d5f57"') + R(354, 224, 8, 8, 'fill="#1d5f57"');
  s += `<path d="M545 398v-20h14l8 -22h20l8 22v20z" fill="#f4b62e" stroke="#8f6408"/><path d="M541 350v50M541 398h-26" stroke="#4b5a54" stroke-width="3" fill="none"/><circle cx="555" cy="400" r="8" fill="#33453d" stroke="#aebbb5" stroke-width="2.500"/><circle cx="587" cy="400" r="8" fill="#33453d" stroke="#aebbb5" stroke-width="2.500"/>` + R(515, 376, 22, 20, 'fill="#c98a52" stroke="#8a5a2e"') + qui(278, SOL, "#e2643c", "#f4c542", 1) + qui(410, 232, "#3b76b5", "#fff", -1);
  // La charge descend jusqu'au sol
  s += fleche(X2 + 26, 290, 392, 'stroke-dasharray="6 4"') + [-26, 0, 26].map(d => fleche(X2 + d, SOL + 70, SOL + 92)).join("");
  // Étiquettes : [élément, x, y, point visé]
  const etiquette = ([id, x, y, px, py]) => { const v = e[id], g = x < 400, bas = y > 480, ax = bas ? x + 77 : g ? x + 154 : x, ay = bas ? y : y + 24;
    return `<a href="${lien(id)}" aria-label="${v.nom} : taux ${v.taux}, ${v.passe ? "OK" : "NOK"}"><path d="M${ax} ${ay}L${px} ${py}" stroke="#33453d" stroke-width="1.3" fill="none"/><circle cx="${px}" cy="${py}" r="4" fill="#fff" stroke="${BT}"/><rect x="${x}" y="${y}" width="154" height="48" rx="9" fill="#fff" stroke="#33453d" stroke-opacity=".18"/><rect x="${x}" y="${y}" width="7" height="48" rx="3.500" fill="${COUL[v.classe]}"/><text x="${x + 14}" y="${y + 18}" font-size="13.500" fill="#4c5852">${v.nom}</text><text x="${x + 14}" y="${y + 39}" font-size="19" font-weight="700" fill="${COUL[v.classe]}">${v.taux}</text><text x="${x + 142}" y="${y + 39}" font-size="13" font-weight="700" text-anchor="end" fill="${COUL[v.classe]}">${v.passe ? "OK" : "NOK"}</text></a>`; };
  s += [["poutrelles", 0, 62, 235, 86], ["plancher", 0, 200, 262, 239], ["filante", 0, 400, 176, 460], ["poutre", 736, 74, 620, 112], ["poteau", 736, 178, 690, 190], ["descente", 736, 290, 482, 336], ["semelle", 736, 420, 722, 460], ["dallage", 262, 494, 300, 415]].map(etiquette).join("");
  return `<svg viewBox="-16 0 922 560" role="group" aria-label="${alt}">${s}</svg>`;
}
