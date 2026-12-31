// couverture.mjs — image de couverture : lignes de niveau des moments (mx + my) dans une dalle de 5 × 7,07 m portée sur ses quatre côtés, sous cinq charges. Écrit images/couverture.svg.
// Une autre note reprend le motif sur un autre fond : node couverture.mjs "#3A1D17" ../note_diagnostic_bati-ancien/images/couverture.svg (chemin pris du dossier courant).
import { writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
const CALCDIAG = new URL("../../../web/", import.meta.url), [FOND = "#0E2438", CIBLE] = process.argv.slice(2), SORTIE = CIBLE ? pathToFileURL(CIBLE) : new URL("../images/couverture.svg", import.meta.url);
await import(new URL("controles/lignes.mjs", CALCDIAG));
const { plaque } = await import(new URL("src/calcul/moteur-plaque.js", CALCDIAG));
const L = 5, H = 5 * 297 / 210, NX = 150, NY = 212, DEB = .16;                       // DEB : la dalle dépasse un peu de la page, ses bords ne se voient pas
const charges = [[3.55, 1.75, 65], [1.55, 1.15, 24], [4.35, 3.55, 30], [2.45, 3.05, 20], [3.6, 5.6, 9]], c = .17;
const xs = Array.from({ length: NX + 1 }, (_, i) => L * i / NX), ys = Array.from({ length: NY + 1 }, (_, j) => H * j / NY);
const F = plaque(L, H, charges.map(([x, y, Q]) => [Q / (4 * c * c), x - c, x + c, y - c, y + c]), xs, ys), z = xs.map((_, i) => ys.map((_, j) => F.x[i][j] + F.y[i][j])), max = Math.max(...z.flat());
const px = x => ((x - DEB) / (L - 2 * DEB) * 210), py = y => ((y - DEB) / (H - 2 * DEB) * 297), n = v => v.toFixed(2);
function niveau(v) {                                                                    // carrés parcourus un à un, puis segments mis bout à bout
  const seg = [], P = (i, j, k, l) => { const t = (v - z[i][j]) / (z[k][l] - z[i][j]); return [px(xs[i] + t * (xs[k] - xs[i])), py(ys[j] + t * (ys[l] - ys[j]))]; };
  for (let i = 0; i < NX; i++) for (let j = 0; j < NY; j++) {
    const co = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]], p = []; for (let k = 0; k < 4; k++) { const a = co[k], b = co[(k + 1) % 4]; if ((z[a[0]][a[1]] > v) !== (z[b[0]][b[1]] > v)) p.push(a[0] < b[0] || a[1] < b[1] ? P(...a, ...b) : P(...b, ...a)); }
    for (let k = 0; k + 1 < p.length; k += 2) seg.push([p[k], p[k + 1]]);
  }
  const cle = q => q.map(n).join(), bouts = new Map(); seg.forEach((s, i) => s.forEach(q => { const k = cle(q); bouts.has(k) ? bouts.get(k).push(i) : bouts.set(k, [i]); }));
  const vu = new Set(), traits = [], suivre = q => { const l = []; for (;;) { const s = (bouts.get(cle(q)) || []).find(i => !vu.has(i)); if (s === undefined) return l; vu.add(s); q = cle(seg[s][0]) === cle(q) ? seg[s][1] : seg[s][0]; l.push(q); } };
  seg.forEach((s, i) => { if (vu.has(i)) return; vu.add(i); traits.push([...suivre(s[0]).reverse(), s[0], s[1], ...suivre(s[1])]); });
  return traits.map(t => "M" + t.map(q => q.map(n).join(" ")).join("L")).join("");
}
const N = 46, chemins = [];
for (let k = 1; k < N; k++) { const t = (k / N) ** 1.55, chaud = t > .36, f = Math.min(1, t / .36); chemins.push(`<path d="${niveau(t * max)}" fill="none" stroke="${chaud ? "#FF6A55" : "#7FD3DA"}" stroke-width="${k % 5 ? .22 : .5}" stroke-opacity="${chaud ? .95 : (.22 + .6 * f).toFixed(2)}" stroke-linejoin="round"/>`); }
writeFileSync(SORTIE, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 210 297" width="210mm" height="297mm"><rect width="210" height="297" fill="${FOND}"/>${chemins.join("")}</svg>\n`);
console.log("couverture.svg écrit, fond " + FOND);
