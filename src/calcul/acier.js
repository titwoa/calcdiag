// acier.js — ce que partagent les onglets de profilés : liste du catalogue, nuance, section dessinée. Textes : « listes.nuance » et « profils » de 0-site.md.
import { limite, proprietes } from "./moteur-acier.js";
import { fr, LG, RC, coteH, coteV, liste } from "./commun.js";
import catalogue from "../profils.json";
export { catalogue };
export const COTES = ["h", "b", "tw", "tf", "r"], NUANCE = ["S235", "S275", "S355", "autre"], HEB300 = catalogue.find(p => p.nom === "HE 300 B");
export const champsProfil = [["h", "mm", HEB300.h, 60, 1200], ["b", "mm", HEB300.b, 30, 500], ["tw", "mm", HEB300.tw, 2, 60], ["tf", "mm", HEB300.tf, 2, 80], ["r", "mm", HEB300.r, 0, 40], ["fy", "MPa", 235, 160, 460], ["pe", "mm", 0, 0, 20]];
export const trouver = E => catalogue.findIndex(p => COTES.every(k => Math.abs(p[k] - E[k]) < 1e-9));
export const nomProfil = (t, E) => catalogue[trouver(E)]?.nom || t("profils.autre_court");
const serie = p => p.nom.startsWith("IPE") ? "IPE" : `HE ${p.nom.split(" ")[2]}`, series = [...new Set(catalogue.map(serie))];
// Le catalogue par série, du plus léger au plus lourd ; m : masse en kg/m
export const parSerie = () => series.map(s => ({ serie: s, liste: catalogue.filter(p => serie(p) === s).map(p => ({ ...p, P: { h: p.h / 1000, b: p.b / 1000, tw: p.tw / 1000, tf: p.tf / 1000, r: p.r / 1000 } })).map(p => ({ ...p, m: proprietes(p.P).g / 9.81 * 1000 })).sort((a, b) => a.m - b.m) }));
export const cotesDe = p => Object.fromEntries(COTES.map(k => [k, p[k]]));
export const listeProfils = t => `<label class="choix large"><span class="nom">${t("profils.titre")}</span><select data-id="profil">${series.map(s => `<optgroup label="${s}">${catalogue.map((p, i) => serie(p) === s ? `<option value="${i}">${p.nom}</option>` : "").join("")}</optgroup>`).join("")}<option value="autre">${t("profils.autre")}</option></select></label>` + liste(t, "nuance", NUANCE);
export const brancherProfils = ($, poser, recalculer) => { $("profil").onchange = ev => { const p = catalogue[ev.target.value]; if (p) poser(Object.fromEntries(COTES.map(k => [k, p[k]]))); recalculer(); }; };
export const suivreProfil = ($, E) => { const i = trouver(E); $("profil").value = i < 0 ? "autre" : String(i); };
export const profilDe = (E, C) => ({ P: { h: E.h / 1000, b: E.b / 1000, tw: E.tw / 1000, tf: E.tf / 1000, r: E.r / 1000 }, pe: E.pe / 1000, fy: limite(C.nuance, E.tf / 1000, E.fy) });
export const fauxProfil = E => E.tw <= 2 * E.pe + .5 || E.tf <= 2 * E.pe + .5 || E.b < E.tw + 2 * E.r || E.h <= 2 * (E.tf + E.r) + 1;
// Contour d'un profilé laminé, congés compris ; X, Y : m -> dessin, k : échelle, S : cotes en m, haut à zéro
export function contour(S, X, Y, k) {
  const b = S.b / 2, w = S.tw / 2, { h, tf, r } = S, a = r * k, arc = (x, y, sens) => `A${a} ${a} 0 0 ${sens} ${X(x)} ${Y(y)}`;
  return `M${X(-b)} ${Y(0)}H${X(b)}V${Y(tf)}H${X(w + r)}${arc(w, tf + r, 0)}V${Y(h - tf - r)}${arc(w + r, h - tf, 0)}H${X(b)}V${Y(h)}H${X(-b)}V${Y(h - tf)}H${X(-w - r)}${arc(-w, h - tf - r, 0)}V${Y(tf + r)}${arc(-w - r, tf, 0)}H${X(-b)}Z`;
}
export function dessinProfil(S, E, W = 400) {
  const k = Math.min(210 / S.b, 300 / S.h), x0 = W / 2, y0 = 52, X = x => x0 + x * k, Y = z => y0 + z * k, mm = v => fr(v, Math.abs(v - Math.round(v)) < .01 ? 0 : 1), p = E.pe;
  let s = `<path d="${contour(S, X, Y, k)}" fill="#a9c3db" stroke="#16202a" stroke-width="1.6"/>` + LG(X(-S.b / 2) - 14, Y(S.h / 2), X(S.b / 2) + 14, Y(S.h / 2), 'stroke-width=".9" stroke-dasharray="12 3 3 3"') + LG(X(0), Y(0) - 10, X(0), Y(S.h) + 10, 'stroke-width=".9" stroke-dasharray="12 3 3 3"');
  s += coteH(X(-S.b / 2), X(S.b / 2), Y(0) - 22, `b = ${mm(E.b - 2 * p)}`, Y(0) - 4) + coteV(Y(0), Y(S.h), X(-S.b / 2) - 40, `h = ${mm(E.h - 2 * p)}`, X(-S.b / 2) - 5) + coteV(Y(0), Y(S.tf), X(S.b / 2) + 34, "", X(S.b / 2) + 5) + `<text x="${X(S.b / 2) + 44}" y="${Y(S.tf / 2) + 4}" font-size="13" fill="#16202a">tf = ${mm(E.tf - 2 * p)}</text>` + coteH(X(-S.tw / 2), X(S.tw / 2), Y(S.h * .72), `tw = ${mm(E.tw - 2 * p)}`);
  return { s, H: Y(S.h) + 26, W };
}
export { RC };
