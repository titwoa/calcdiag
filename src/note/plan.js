// plan.js — dessins au trait de la note en PDF, sur feuille A3. Toutes les longueurs sont en mm de papier.
// Traits : fort (contour coupé), moyen (contour vu), fin (cotes, hachures, axes). Aucun aplat de couleur : les matières coupées sont hachurées.
export const FORT = .5, MOYEN = .3, FIN = .15, AXE = "6 1.2 1 1.2", CACHE = "2.4 1.1";
const n1 = v => { const x = Math.round(v * 10) / 10; return (x % 1 ? x.toFixed(1).replace(".", ",") : String(x)).replace(/\B(?=(\d{3})+(?!\d))/g, "\u202f"); }, r3 = v => Math.round(v * 1000) / 1000;
export const nombre = n1;
const LARGEUR = (s, c) => String(s).length * c * .53;               // largeur approchée d'un texte

// Motifs de hachures, communs à toute la feuille : -m pour les dessins en mm, -w pour les croquis repris de la page, à l'échelle de la feuille. Un seul trait par bande, au milieu, et une bande plus longue que la feuille : aucun raccord ne coupe le trait
const motif = (id, k, pas, a, o = "") => `<pattern id="${id}" y="${-600 * k}" width="${pas * k}" height="${1200 * k}" patternUnits="userSpaceOnUse" patternTransform="rotate(${a})"><path d="M${pas * k / 2} 0V${1200 * k}" stroke="#000" stroke-width="${FIN * k}" ${o}/></pattern>`;
const jeu = (x, k) => motif("acier-" + x, k, 1.1, 45) + motif("acier2-" + x, k, 1.1, -45) + motif("beton-" + x, k, 2.6, 45) + motif("bois-" + x, k, 2, 80) + motif("lvl-" + x, k, .7, 0) + motif("maconnerie-" + x, k, 1.6, 45) + `<pattern id="sol-${x}" width="${3 * k}" height="${3 * k}" patternUnits="userSpaceOnUse"><circle cx="${.8 * k}" cy="${.8 * k}" r="${.16 * k}"/><circle cx="${2.2 * k}" cy="${2.1 * k}" r="${.1 * k}"/></pattern>`;
export const defs = (k = 1) => `<defs>${jeu("m", 1)}${jeu("w", 1 / k)}</defs>`;
// Épaisseur d'un trait de la page (en px) sur la feuille, en mm : coupé, FORT ; vu, .25 ; cotes et lignes brisées, FIN ; aciers, plus épais. Écrite @mm@, puis ramenée à l'échelle du croquis par feuille()
const trait = (px, tirets) => px < 1.05 ? FIN : px < 1.45 ? .25 : px < 1.75 ? (tirets ? .3 : FORT) : Math.min(1.1, px * .3), mm = x => `@${r3(x)}@`;

// Un dessin : on y trace en mm de papier, il retient son cadre
export function dessin(titre, ech, note = "") {
  let s = "", x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; const vu = (...p) => { for (let i = 0; i < p.length; i += 2) { x0 = Math.min(x0, p[i]); x1 = Math.max(x1, p[i]); y0 = Math.min(y0, p[i + 1]); y1 = Math.max(y1, p[i + 1]); } };
  const d = {
    ligne(a, b, c, e, ep = FIN, dash) { vu(a, b, c, e); s += `<path d="M${r3(a)} ${r3(b)}L${r3(c)} ${r3(e)}" fill="none" stroke="#000" stroke-width="${ep}"${dash ? ` stroke-dasharray="${dash}"` : ""}/>`; return d; },
    rect(x, y, l, h, ep = MOYEN, fond = "none", dash) { vu(x, y, x + l, y + h); s += `<rect x="${r3(x)}" y="${r3(y)}" width="${r3(l)}" height="${r3(h)}" fill="${fond}" stroke="${ep ? "#000" : "none"}" stroke-width="${ep}"${dash ? ` stroke-dasharray="${dash}"` : ""}/>`; return d; },
    coupe(x, y, l, h, m, ep = FORT) { return d.rect(x, y, l, h, 0, "#fff").rect(x, y, l, h, ep, `url(#${m}-m)`); },
    chemin(p, ep, fond, cadre) { vu(...cadre); s += `<path d="${p}" fill="#fff"/><path d="${p}" fill="${fond}" stroke="#000" stroke-width="${ep}" stroke-linejoin="round"/>`; return d; },
    brut(x, ...cadre) { vu(...cadre); s += x; return d; },
    cercle(x, y, r, ep = MOYEN, fond = "#fff") { vu(x - r, y - r, x + r, y + r); s += `<circle cx="${r3(x)}" cy="${r3(y)}" r="${r3(r)}" fill="${fond}" stroke="#000" stroke-width="${ep}"/>`; return d; },
    trou(x, y, r) { return d.cercle(x, y, r).ligne(x - r - 1.3, y, x + r + 1.3, y).ligne(x, y - r - 1.3, x, y + r + 1.3); },
    texte(x, y, t, { c = 3, a = "start", g, tourne } = {}) { const l = LARGEUR(t, c), g0 = a === "middle" ? l / 2 : a === "end" ? l : 0; tourne ? vu(x - c, y - l / 2, x, y + l / 2) : vu(x - g0, y - c * .8, x - g0 + l, y + c * .2); for (const halo of [' stroke="#fff" stroke-width=".7" fill="#fff"', ""]) s += `<text ${tourne ? `transform="translate(${r3(x)} ${r3(y)}) rotate(-90)"` : `x="${r3(x)}" y="${r3(y)}"`} font-size="${c}" text-anchor="${tourne ? "middle" : a}"${g ? ' font-weight="700"' : ""}${halo}>${t}</text>`; return d; },
    // Chaîne de cotes : X abscisses sur le papier, V valeurs réelles (mm) ; répétitions trop serrées regroupées ; de : bord d'où partent les lignes de rappel
    coteH(X, V, y, de) { const deja = new Set(); return chaine(X, V, (a, b, t, haut) => { d.ligne(a - 1.5, y, b + 1.5, y); for (const x of [a, b]) { if (deja.has(x)) continue; deja.add(x); d.ligne(x - 1, y + 1, x + 1, y - 1, MOYEN); if (de != null) d.ligne(x, de + Math.sign(y - de) * 1, x, y + Math.sign(y - de) * 1.2); } d.texte((a + b) / 2, y - 1 - (haut ? 2.9 : 0), t, { a: "middle" }); }), d; },
    coteV(Y, V, x, de) { const deja = new Set(); return chaine(Y, V, (a, b, t, haut) => { d.ligne(x, a - 1.5, x, b + 1.5); for (const y of [a, b]) { if (deja.has(y)) continue; deja.add(y); d.ligne(x - 1, y + 1, x + 1, y - 1, MOYEN); if (de != null) d.ligne(de + Math.sign(x - de) * 1, y, x + Math.sign(x - de) * 1.2, y); } d.texte(x - 1 - (haut ? 2.9 : 0), (a + b) / 2, t, { tourne: 1 }); }), d; },
    repere(x, y, xb, yb, n) { const a = Math.atan2(y - yb, x - xb); return d.ligne(x, y, xb + 2.6 * Math.cos(a), yb + 2.6 * Math.sin(a)).cercle(x, y, .4, 0, "#000").cercle(xb, yb, 2.6, MOYEN).texte(xb, yb + 1.1, n, { a: "middle", g: 1 }); },
    brisure(x, a, b) { const m = (a + b) / 2; vu(x - 1.5, a - 1, x + 1.5, b + 1); s += `<path d="M${x} ${a - 1}V${m - 2}L${x - 1.4} ${m - .8}L${x + 1.4} ${m + .8}L${x} ${m + 2}V${b + 1}" fill="none" stroke="#000" stroke-width="${FIN}"/>`; return d; },
    marque(x, a, b, l, sens = 1) { for (const [y, v] of [[a, -1], [b, 1]]) d.ligne(x, y, x, y + v * 4, .7).ligne(x, y + v * 4, x + sens * 4, y + v * 4, MOYEN).brut(`<path d="M${x + sens * 4} ${y + v * 4}l${-sens * 2} -.7v1.4z"/>`, x, y).texte(x + sens * 6, y + v * 4 + 1.2, l, { c: 4, a: "middle", g: 1 }); return d; },
    fin() { const t = `${titre}`, e = [ech, note].filter(Boolean).join(" · "), l = Math.max(x1 - x0, LARGEUR(t, 4) * 1.02, LARGEUR(e, 2.8)); return { l, h: y1 - y0 + 11, svg: `<text x="0" y="3.6" font-size="4" font-weight="700">${t}</text><path d="M0 4.9H${r3(Math.min(l, LARGEUR(t, 4) * 1.02))}" stroke="#000" stroke-width="${MOYEN}"/><text x="0" y="8.3" font-size="2.8">${e}</text><g transform="translate(${r3(-x0)} ${r3(11 - y0)})">${s}</g>` }; },
  };
  return d;
}
function chaine(X, V, trace) {
  let i = 0, haut = false; while (i < V.length) {
    let j = i; while (j + 1 < V.length && Math.abs(V[j + 1] - V[i]) < .5) j++; const n = j - i + 1, serre = X[i + 1] - X[i] < 9;
    if (n >= 3 && serre) { trace(X[i], X[j + 1], `${n} × ${n1(V[i])}`, false); haut = false; i = j + 1; continue; }
    const t = n1(V[i]), etroit = X[i + 1] - X[i] < LARGEUR(t, 3) + 1.6; haut = etroit && !haut; trace(X[i], X[i + 1], t, haut); i++;
  }
}
// Boulon vu de profil, axe horizontal ou vertical : tête en (a), écrou en (b), d en mm de papier
export function boulon(D, a, b, y, d, vertical, ep = MOYEN) {
  const [i, j] = a < b ? [-1, 1] : [1, -1], R = (p, q, l) => { const u = Math.min(p, q), w = Math.abs(q - p); vertical ? D.rect(y - l / 2, u, l, w, ep, "#fff") : D.rect(u, y - l / 2, w, l, ep, "#fff"); };
  R(a + i * .2 * d, b + j * 1.25 * d, d); R(a, a + i * .2 * d, 2 * d); R(a + i * .2 * d, a + i * .85 * d, 1.55 * d); R(b, b + j * .2 * d, 2 * d); R(b + j * .2 * d, b + j * d, 1.55 * d);
  const p = a + i * 2.2 * d, q = b + j * 2.6 * d; vertical ? D.ligne(y, p, y, q, FIN, AXE) : D.ligne(p, y, q, y, FIN, AXE);
}
export const hexagone = (D, x, y, d) => { const r = .9 * d, p = Array.from({ length: 6 }, (_, i) => `${r3(x + r * Math.cos(i * Math.PI / 3))} ${r3(y + r * Math.sin(i * Math.PI / 3))}`).join("L"); D.brut(`<path d="M${p}Z" fill="#fff" stroke="#000" stroke-width="${MOYEN}"/>`, x - r, y - r, x + r, y + r).ligne(x - r - 1, y, x + r + 1, y).ligne(x, y - r - 1, x, y + r + 1); };

// Range les dessins sur une feuille l × h, de haut en bas puis de gauche à droite ; null si tout ne tient pas
export function ranger(D, l, h, ecart = 7) {                         // plusieurs ordres d'essai : celui du plan, puis du plus haut, du plus large, du plus grand
  for (const cle of [null, d => d.h, d => d.l, d => d.l * d.h, d => d.h > 60 ? 1e6 + d.l : d.l]) { const o = D.map((_, i) => i); if (cle) o.sort((a, b) => cle(D[b]) - cle(D[a])); const P = poser(o.map(i => D[i]), l, h, ecart); if (P) { const Q = []; o.forEach((i, j) => { Q[i] = P[j]; }); return Q; } } return null;
}
function poser(D, l, h, ecart) {
  let ligne = [[0, 0, l]]; const P = [];                            // ligne d'horizon : [x, y, largeur]
  for (const d of D) {
    let m = null; for (let i = 0; i < ligne.length; i++) { const x = ligne[i][0]; if (x + d.l > l + .01) continue; let y = 0; for (const [a, b, c] of ligne) if (a < x + d.l + ecart && a + c > x) y = Math.max(y, b); if (y + d.h <= h && (!m || y < m.y - .01)) m = { x, y }; }
    if (!m) return null; P.push(m); const a = m.x, b = Math.min(l, a + d.l + ecart), N = [];
    for (const [x, y, c] of ligne) { if (x < a) N.push([x, y, Math.min(c, a - x)]); if (x + c > b) N.push([Math.max(x, b), y, x + c - Math.max(x, b)]); } N.push([a, m.y + d.h + ecart, b - a]); ligne = N.filter(q => q[2] > .01).sort((p, q) => p[0] - q[0]);
  }
  return P;
}
export const feuille = (D, P, l, h, k = 1) => { const bas = Math.max(...D.map((d, i) => P[i].y + d.h)), dy = Math.min(6, (h - bas) / 2); return `<svg xmlns="http://www.w3.org/2000/svg" width="${l}mm" height="${h}mm" viewBox="0 0 ${l} ${h}" font-family="Atkinson Hyperlegible, Noto Sans">${defs(k)}${D.map((d, i) => `<g transform="translate(${r3(P[i].x)} ${r3(P[i].y + dy)})">${d.svg.replace(/@([\d.]+)@/g, (_, x) => r3(x / k))}</g>`).join("")}</svg>`; };

// ---- Croquis de la page repris au trait : couleurs ôtées, matières hachurées dans les coupes ------------------------
const MATIERE = { efc9b0: "maconnerie", e8ebee: "beton", cfd5dc: "beton", b7c0c9: "beton", "8a95a0": "beton", "a9c3db": "acier", d3e0ec: "acier", "7fa6c9": "acier", "1f4e79": "acier", e3cfa4: "bois", cfa96b: "bois", e6dcc6: "sol", f3ead9: "sol", d9cbae: "sol", efe3c9: "sol", f5ecdc: "sol" };
export const matiere = c => { const m = String(c || "").match(/#([0-9a-f]{6})/i); return m && MATIERE[m[1].toLowerCase()]; };
export function autrait(svg, hachures) {
  const c = svg.cloneNode(true); c.querySelector(".lect")?.remove(); c.querySelectorAll("image, title").forEach(x => x.remove());
  const val = (e, k) => { for (let n = e; n && n !== c.parentNode; n = n.parentNode) { const v = n.style?.getPropertyValue(k) || n.getAttribute?.(k); if (v) return v.trim(); } return ""; };
  const blanc = v => /^(#fff(fff)?|white)$/i.test(v), L = [...c.querySelectorAll("rect, path, circle, line, polygon, polyline, ellipse, text, tspan")].map(e => { const f = val(e, "fill"), s = val(e, "stroke"), o = parseFloat(val(e, "fill-opacity") || val(e, "opacity") || 1); return [e, f, s, o]; });
  const textes = []; for (const [e, f, s, o] of L) {
    const px = parseFloat(val(e, "stroke-width")) || 1, tirets = val(e, "stroke-dasharray");
    for (const k of ["stroke-width", "fill", "stroke", "fill-opacity", "opacity"]) { e.style.removeProperty(k); e.removeAttribute(k); }
    if (/^t(ext|span)$/.test(e.tagName)) { e.setAttribute("fill", "#000"); if (e.tagName === "text") textes.push(e); continue; }
    const petit = e.tagName === "circle" ? +e.getAttribute("r") < 7 : e.tagName === "rect" && Math.min(+e.getAttribute("width"), +e.getAttribute("height")) < 7, m = matiere(f), noir = /^(#16202a|#000|black|)$/i.test(f), vide = f === "none" || e.tagName === "line";
    e.setAttribute("fill", vide || (o < .6 && !blanc(f)) ? "none" : blanc(f) ? "#fff" : noir || (petit && !m) || (petit && m === "acier") ? "#000" : hachures && m ? `url(#${m}-w)` : "#fff");
    e.setAttribute("stroke", s && s !== "none" ? (blanc(s) ? "#fff" : "#000") : vide || blanc(f) ? "none" : "#000"); const trace = s && s !== "none"; e.setAttribute("stroke-width", mm(!trace ? FIN : hachures && m && m !== "sol" && o >= .6 && !petit ? FORT : trait(px, tirets))); if (o < .6 && !blanc(f) && !vide) e.setAttribute("stroke-dasharray", "5 3");
  }
  for (const e of textes) { const b = e.cloneNode(true); for (const x of [b, ...b.querySelectorAll("*")]) { x.setAttribute("fill", "#fff"); x.setAttribute("stroke", "#fff"); x.setAttribute("stroke-width", "4"); } e.before(b); } // fond blanc : une copie dessous, sinon le contour d'une lettre ronge la précédente
  const [, , l, h] = svg.getAttribute("viewBox").split(/\s+/).map(Number); return { l, h, s: [...c.childNodes].map(x => new XMLSerializer().serializeToString(x)).join("") };
}
// Croquis de plusieurs vues : même échelle de papier pour tous, la plus grande qui les fait tenir sur une feuille, sinon deux feuilles
export function planche(vues, l, h) {
  const faire = (V, k) => V.map(v => {
    const t = v.titre, w = Math.max(v.svg.l * k, LARGEUR(t, 4) * 1.02), c = Math.floor((w - 7) / (2.6 * .5)); let y = 11 + v.svg.h * k, leg = "";
    for (const { forme, mot } of v.legende || []) { const L = [""]; for (const m of mot.split(" ")) (L.at(-1) + " " + m).length > c ? L.push(m) : L[L.length - 1] += (L.at(-1) ? " " : "") + m; leg += `<g transform="translate(0 ${r3(y)})">${forme}${L.map((x, i) => `<text x="${forme ? 7.5 : 0}" y="${r3(i * 3.3)}" font-size="2.6">${x}</text>`).join("")}</g>`; y += 3.3 * L.length + .5; }
    return { l: w, h: y - 3, svg: `<text x="0" y="3.6" font-size="4" font-weight="700">${t}</text><path d="M0 4.9H${r3(LARGEUR(t, 4) * 1.02)}" stroke="#000" stroke-width="${MOYEN}"/><g transform="translate(0 7) scale(${k})">${v.svg.s}</g>${leg}` };
  });
  const pose = (V, mini) => { for (let k = .36; k >= mini - 1e-9; k -= .01) { const D = faire(V, k), P = ranger(D, l, h); if (P) return feuille(D, P, l, h, k); } return null; };
  const une = pose(vues, .2); if (une) return [une]; const m = Math.ceil(vues.length / 2); return vues.length < 2 ? [pose(vues, .05)] : [...planche(vues.slice(0, m), l, h), ...planche(vues.slice(m), l, h)];
}
