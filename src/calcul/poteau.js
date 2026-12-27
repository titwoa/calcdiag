// poteau.js — onglet « Poteau ». Les textes sont dans textes/6-poteau.md.
import { reste } from "./moteur.js";
import { verifier, admissible, pliReel, recoupe, armatures } from "./moteur-poteau.js";
import { premier } from "./recherche.js";
import { fr, pct, T, LG, RC, SVG, RG, AC, fleche, coteH, coteV, tableau, borne, liste, avisEtat } from "./commun.js";

export const champs = {
  geometrie: [["b", "cm", 30, 10, 150], ["h", "cm", 30, 10, 150], ["H", "m", 2.94, .5, 12, 1]],
  charge: [["NG", "kN", 300, 0, 20000, 1], ["NQ", "kN", 150, 0, 20000, 1]],
  aciers: [["nx", "nb", 2, 2, 10], ["ny", "nb", 2, 2, 10], ["o", "mm", 16, 6, 40], ["c", "cm", 3.9, 1, 15], ["oc", "mm", 6, 4, 16], ["ec", "cm", 20, 5, 60]],
  materiaux: [["fck", "MPa", 25, 12, 50], ["fyk", "MPa", 500, 200, 500]],
  decalage: [["ex", "cm", 0, 0, 100, 1], ["M", "kN·m", 0, 0, 5000, 1]],
  reglages: [["phief", "", 2, 0, 4, 1]],
  etat: [["r", "mm", 0, 0, 40], ["ep", "cm", 0, 0, 10], ["wf", "mm", 0, 0, 20]],
  renfort: [["ej", "cm", 0, 0, 30], ["jx", "nb", 2, 2, 10], ["jy", "nb", 2, 2, 10], ["oj", "mm", 12, 6, 40], ["cj", "cm", 4, 2, 15]],
};
// Appuis, en pied puis en tête : longueur de flambement (figure 5.7 de l'EN 1992-1-1), forme du pli (z de 0 en tête à 1 en pied), points de moment nul
const K = 4.4934, APPUIS = {
  rr: { beta: 1, y: z => Math.sin(Math.PI * z), nul: [0, 1] }, er: { beta: .7, y: z => (Math.sin(K * z) - z * Math.sin(K)) / 1.72, nul: [0, Math.PI / K] },
  ee: { beta: .5, y: z => (1 - Math.cos(2 * Math.PI * z)) / 2, nul: [.25, .75] }, ed: { beta: 1, y: z => (1 + Math.cos(Math.PI * z)) / 2, nul: [.5] }, el: { beta: 2, y: z => 1 - Math.sin(Math.PI / 2 * z), nul: [0] },
};
export default ({ $, t, C }) => {
  let E, ech = 1;
  const donnees = () => ({ b: E.b / 100, h: E.h / 100, H: E.H, beta: APPUIS[C.appuis].beta, depl: C.appuis === "ed" || C.appuis === "el", nx: Math.round(E.nx), ny: Math.round(E.ny), o: E.o, phi: reste(E.o, E.r) / 1000, oc: E.oc, sc: E.ec / 100, ep: E.ep / 100, ej: E.ej / 100, jx: Math.round(E.jx), jy: Math.round(E.jy), pj: E.oj / 1000, cj: E.cj / 100, c: E.c / 100, fck: E.fck, fyk: E.fyk, phief: E.phief, NG: E.NG, NQ: E.NQ, M: E.M, ex: E.ex / 100 });

  // À gauche le poteau et ses barres, à droite le schéma de calcul : forces, appuis, forme du pli
  function elevation(I, r) {
    const D = r.D, A = APPUIS[C.appuis], W = 760, hp = 300, k = hp / I.H, y0 = 92, y1 = y0 + hp, l = Math.max(26, Math.min(110, D.h * k)), x0 = 190, xs = 540, Y = z => y0 + z * hp, w = pliReel(donnees(), D), amp = 34, bleu = 'style="stroke:var(--acier)"', hach = (x, y, n, dx, dy, ox, oy) => Array.from({ length: n }, (_, i) => LG(x + i * dx, y + i * dy, x + i * dx + ox, y + i * dy + oy, 'stroke-width=".9"')).join("");
    let s = T(x0, 22, t("vues.elev.barres"), 'text-anchor="middle" style="fill:var(--discret)"') + T(xs, 22, t("vues.elev.schema"), 'text-anchor="middle" style="fill:var(--discret)"');
    // Le poteau
    s += RC(x0 - l / 2, y0, l, hp, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.5"') + RC(x0 - l / 2 - 26, y0 - 14, l + 52, 14, 'fill="#cfd5dc" stroke="#16202a"') + RC(x0 - l / 2 - 26, y1, l + 52, 14, 'fill="#cfd5dc" stroke="#16202a"');
    const c = Math.min(l * .3, Math.max(4, I.c * k)); for (let z = E.ec / 200; z < I.H; z += E.ec / 100) s += LG(x0 - l / 2 + c, y0 + z * k, x0 + l / 2 - c, y0 + z * k, AC + ' stroke-width="1"');
    const zc = Math.min(Math.max(I.b, I.h), I.H / 2), smax = Math.min(20 * E.o, 400, 10 * Math.min(E.b, E.h)) / 10, dx = x0 + l / 2 + 40; for (const [a, b, q] of [[0, zc, .6], [zc, I.H - zc, 1], [I.H - zc, I.H, .6]]) { if (q < 1) s += RC(x0 - l / 2, y0 + a * k, l, (b - a) * k, 'fill="#1f4e79" fill-opacity=".16"'); s += LG(dx, y0 + a * k, dx, y0 + b * k, 'stroke-width=".8"') + LG(dx - 4, y0 + a * k, dx + 4, y0 + a * k) + LG(dx - 4, y0 + b * k, dx + 4, y0 + b * k) + T(dx + 8, y0 + (a + b) / 2 * k + (q < 1 ? 4 : 22), `e ≤ ${fr(Math.floor(q * smax + 1e-9), 0)} cm`, 'style="fill:var(--acier)"'); }
    for (const e of [-1, 1]) s += LG(x0 + e * (l / 2 - c), y0 - 10, x0 + e * (l / 2 - c), y1 + 10, AC + ' stroke-width="2.6"');
    s += coteV(y0, y1, x0 - l / 2 - 52, `H = ${fr(I.H)} m`, x0 - l / 2 - 28) + LG(x0 - l / 2 - 16, Y(.5), x0 + l / 2 + 16, Y(.5), 'stroke-width=".8" stroke-dasharray="10 3 2 3"') + T(x0 + l / 2 + 22, Y(.5) + 4, "A", 'font-weight="700"') + T(x0 - l / 2 - 26, Y(.5) + 4, "A", 'font-weight="700"');
    // Le schéma : axe, pli, points de moment nul
    const haut = A === APPUIS.el ? 1 : 0, X = z => xs + amp * A.y(z), xt = X(0);
    s += LG(xs, y0, xs, y1, 'stroke-width=".9" stroke-dasharray="12 3 3 3"') + `<path d="M${Array.from({ length: 41 }, (_, i) => `${X(i / 40).toFixed(1)} ${Y(i / 40).toFixed(1)}`).join("L")}" fill="none" ${bleu} stroke-width="2.6"/>`;
    // Appui en tête
    const guide = (x, d) => LG(x, y0 - 14, x, y0 + 14) + hach(x, y0 - 12, 5, 0, 6, d * 7, -5);
    const glisse = C.appuis === "ed"; if (glisse) s += LG(xt - 6, y0, xt + 34, y0, 'stroke-width="2.6"') + hach(xt + 8, y0, 5, 6, 0, 5, -8) + `<path d="M${xs - 34} ${y0 - 10}h30m-6 -4l6 4l-6 4m-18 -8l-6 4l6 4" fill="none" stroke="#16202a" stroke-width="1.3"/>`;
    else if (!haut) s += guide(xs - 15, -1) + guide(xs + 15, 1); if (C.appuis === "ee") s += RC(xs - 14, y0 - 4, 28, 8, 'fill="#16202a"');
    // Appui en pied
    if (C.appuis === "rr") s += `<path d="M${xs} ${y1}l-13 20h26z" fill="#fff" stroke="#16202a" stroke-width="1.4"/>` + LG(xs - 20, y1 + 20, xs + 20, y1 + 20) + hach(xs - 18, y1 + 20, 7, 6, 0, -5, 7); else s += LG(xs - 24, y1, xs + 24, y1, 'stroke-width="2.6"') + hach(xs - 21, y1, 8, 6, 0, -6, 8);
    for (const z of A.nul) s += `<circle cx="${X(z)}" cy="${Y(z)}" r="4.5" fill="#fff" ${bleu} stroke-width="1.8"/>`;
    // Forces : N en tête (décalée si besoin), moment de la poutre, réaction en pied
    const dec = D === r.X && I.ex > 0 ? Math.min(30, Math.max(12, I.ex * 200)) : 0, xn = xt + dec; if (dec) s += LG(xt, y0 - 5, xn, y0 - 5, 'stroke-width="2.4"') + T(xn + 10, y0 - 22, t("vues.elev.decalage", { e: fr(E.ex, 1) }), RG);
    s += fleche(xn, y0 - 6, 38) + T(xn - 10, y0 - 32, `N = ${fr(r.NEd, 0)} kN`, `text-anchor="end" ${RG}`);
    if (I.M > 0) s += `<path d="M${xt - 20} ${y0 + 34}a22 22 0 0 0 40 0m-7 3l7 -4l3 8" fill="none" style="stroke:var(--charge)" stroke-width="2"/>` + T(xs - 28, y0 + 44, `M = ${fr(I.M, 1)} kN·m`, `text-anchor="end" ${RG}`);
    s += `<path d="M${xs} ${y1 + 66}v-32m-5 9l5 -9l5 9" fill="none" stroke="#2b6cb0" stroke-width="2.2"/>` + T(xs + 12, y1 + 58, `R = ${fr(r.NEd, 0)} kN`, 'style="fill:var(--accent)" font-weight="700"');
    // Longueur de flambement et pli estimé
    if (haut) s += T(xs + 74, Y(.42), `l0 = 2 H = ${fr(D.l0)} m`, 'font-weight="700"'); else if (glisse) s += coteV(Y(.5), Y(1), xs + 66, `l0 / 2 = ${fr(D.l0 / 2)} m`, xs + 22); else { const [a, b] = A.nul; s += coteV(Y(a), Y(b), xs + 66, `l0 = ${fr(D.l0)} m`, xs + 22); }
    (glisse ? t("vues.elev.deplace") : w == null ? t("vues.elev.fissure") : t(w < .001 ? "vues.elev.petit" : "vues.elev.pli", { w: fr(w * 1000, 0) })).split(/(?<=:)\s/).forEach((l, i) => { s += T(xs + (haut ? 74 : 84), Y(.5) + (haut ? 8 : 4) + i * 14, l, 'style="fill:var(--acier)"'); });      // sur deux lignes, pour tenir dans le dessin
    const leg = (f, x) => `<span><i style="${f}"></i>${x}</span>`;
    $("elev").innerHTML = SVG(W, y1 + 74, s, "Élévation du poteau et schéma de calcul : forces, appuis et forme du pli") + `<div class="legende">${leg("border:0;border-top:3px solid var(--acier);height:0", t("vues.elev.l_barres", { n: 2 * (I.nx + I.ny) - 4, o: fr(E.o, 0), c: fr(E.oc, 0), e: fr(E.ec, 0) }))}${leg("background:#1f4e7929", t("vues.elev.l_zone", { z: fr(Math.max(I.b, I.h) * 100, 0) }))}${leg("border:0;border-top:3px solid var(--charge);height:0", t("vues.elev.l_charge"))}${leg("border:0;border-top:3px solid var(--accent);height:0", t("vues.elev.l_reaction"))}${leg("border:2px solid var(--acier);border-radius:50%;width:10px;height:10px", t("vues.elev.l_nul"))}</div><div class="conclusion"><p>${t("vues.elev." + C.appuis)}</p></div>`;
  }
  function coupe(I, r, Z) {
    const W = 360, k = 210 / Math.max(I.b, I.h), x0 = 190, y0 = 60, X = x => x0 + x * k, Y = y => y0 + y * k, c = I.c; ech = k;
    const L = I.b / 2, e = c - I.phi / 2, pts = [];
    for (let i = 0; i < I.nx; i++) for (const y of [c, I.h - c]) pts.push([-L + c + (I.b - 2 * c) * i / (I.nx - 1), y]);
    for (let j = 1; j < I.ny - 1; j++) for (const x of [-L + c, L - c]) pts.push([x, c + (I.h - 2 * c) * j / (I.ny - 1)]);
    let s = RC(X(-L), Y(0), I.b * k, I.h * k, `fill="${I.ej ? "#d9ece2" : "#e8ebee"}" stroke="#16202a" stroke-width="1.5"`) + (I.ej ? RC(X(-L + I.ej), Y(I.ej), (I.b - 2 * I.ej) * k, (I.h - 2 * I.ej) * k, 'fill="#e8ebee" stroke="#16202a" stroke-width=".9" stroke-dasharray="5 3"') : "") + RC(X(-L + e), Y(e), (I.b - 2 * e) * k, (I.h - 2 * e) * k, `fill="none" ${AC} stroke-width="2" rx="5"`);
    if (I.ej) for (const a of [I.cj, I.h - I.cj]) for (let i = 0; i < I.jx; i++) s += `<circle cx="${X(-L + I.cj + (I.b - 2 * I.cj) * i / (I.jx - 1))}" cy="${Y(a)}" r="${Math.max(3, I.pj / 2 * k)}" style="fill:var(--accent)"/>`;
    if (I.ej) for (let j = 1; j < I.jy - 1; j++) for (const x of [-L + I.cj, L - I.cj]) s += `<circle cx="${X(x)}" cy="${Y(I.cj + (I.h - 2 * I.cj) * j / (I.jy - 1))}" r="${Math.max(3, I.pj / 2 * k)}" style="fill:var(--accent)"/>`;
    for (const [x, y] of pts) s += `<circle cx="${X(x)}" cy="${Y(y)}" r="${Math.max(3, I.phi / 2 * k)}" style="fill:var(--acier)"/>`;
    // Croix rouge : la charge telle qu'elle est saisie. Flèche bleue : l'écart total compté par le calcul
    const py = Math.max(-.04, I.h / 2 - I.ex), et = Math.min(r.D.etot, .56 * r.D.h), sens = r.D === r.X, ax = sens ? 0 : et, ay = sens ? I.h / 2 - et : I.h / 2, croix = (x, y, q, c) => `<circle cx="${x}" cy="${y}" r="${q}" fill="#fff" stroke="${c}" stroke-width="2"/><path d="M${x - q * .7} ${y - q * .7}l${q * 1.4} ${q * 1.4}m0 ${-q * 1.4}l${-q * 1.4} ${q * 1.4}" stroke="${c}" stroke-width="2"/>`;
    s += LG(X(-L) - 10, Y(I.h / 2), X(L) + 10, Y(I.h / 2), 'stroke-width=".7" stroke-dasharray="12 3 3 3"') + LG(X(0), Y(0) - 10, X(0), Y(I.h) + 10, 'stroke-width=".7" stroke-dasharray="12 3 3 3"') + LG(X(0), Y(I.h / 2), X(ax), Y(ay), 'style="stroke:var(--acier)" stroke-width="2.4"') + croix(X(ax), Y(ay), 5, "#1f4e79") + T(X(ax) + (sens ? 12 : -2), Y(ay) + (sens ? 4 : -14), `e = ${fr(r.D.etot * 1000, 0)} mm`, 'style="fill:var(--acier)" font-weight="700" paint-order="stroke" stroke="#e8ebee" stroke-width="4"') + `<g data-charge style="cursor:grab"><circle cx="${X(0)}" cy="${Y(py)}" r="18" fill="transparent"/>${croix(X(0), Y(py), 7, "#2b6cb0")}</g>`;
    s += coteH(X(-L), X(L), Y(0) - 20, `b = ${fr(I.b * 100, 0)}`, Y(0) - 4) + coteV(Y(0), Y(I.h), X(-L) - 26, `h = ${fr(I.h * 100, 0)}`, X(-L) - 4) + T(X(0), Y(I.h) + 34, `${2 * (I.nx + I.ny) - 4} Ø ${fr(E.o, 0)}`, 'text-anchor="middle" style="fill:var(--acier)" font-weight="700"');
    $("coupe").innerHTML = SVG(W, Y(I.h) + 50, s, "Coupe du poteau, aciers et position de la charge") + `<div class="legende"><span><i style="background:var(--acier);border-radius:50%;width:10px"></i>${t("vues.coupe.barres", { n: 2 * (I.nx + I.ny) - 4, o: fr(E.o, 0), a: fr(r.As * 1e4) })}${Z?.requis ? t("vues.coupe.requis", { r: fr(Z.requis * 1e4) }) : ""}</span><span><i style="background:none;border:2px solid var(--acier);border-radius:3px;width:12px;height:12px"></i>${t("vues.coupe.cadres", { o: fr(E.oc, 0), c: fr(E.c * 10 - E.o / 2 - E.oc, 0) })}</span><span><i style="background:#2b6cb0;border-radius:50%;width:10px"></i>${t("vues.coupe.charge")}</span><span><i style="background:none;border:2px solid var(--acier);border-radius:50%;width:11px;height:11px"></i>${t("vues.coupe.ecart")}</span></div><p class="aide">${t("vues.coupe.libre", { l: fr(Math.min((I.b - 2 * I.c) / (I.nx - 1), (I.h - 2 * I.c) / (I.ny - 1)) * 1000 - E.o, 0), m: fr(Math.max(E.o, 25), 0) })}</p>`;
  }
  // Second ordre : élancement comparé à sa limite, puis les écarts qui s'additionnent jusqu'au moment de calcul
  function ordre(I, r) {
    const D = r.D, W = 420, x0 = 10, l = 400, m = Math.max(165, D.lam * 1.12, D.lim * 1.12), X = v => x0 + l * v / m, mm = v => v * 1000, plie = D.e2 > 0, base = mm(D.M0 / D.N), decale = D === r.X ? mm(I.ex) : 0, poutre = mm(D.M1 / D.N) - decale, tot = mm(D.etot);
    let s = T(x0, 16, t("vues.ordre.elancement"), 'font-weight="700"') + RC(X(0), 44, X(D.lim) - x0, 14, 'fill="#bfe3d0"') + RC(X(D.lim), 44, x0 + l - X(D.lim), 14, 'fill="#fbe6bd"') + (D.lim < 150 ? RC(X(150), 44, x0 + l - X(150), 14, 'fill="#f6cfcd"') + LG(X(150), 38, X(150), 64, 'style="stroke:var(--rouge)" stroke-width="2"') + (X(150) - X(D.lim) > 90 ? T(X(150), 80, "150", 'text-anchor="middle"') : "") : "") + LG(X(D.lim), 38, X(D.lim), 64, 'style="stroke:var(--accent)" stroke-width="2"') + LG(X(D.lam), 36, X(D.lam), 66, 'stroke-width="4"');
    s += T(X(D.lam), 32, `λ = ${fr(D.lam, 1)}`, `text-anchor="${X(D.lam) < 50 ? "start" : "middle"}" font-weight="700"`) + T(X(D.lim), 80, `${t("vues.ordre.limite")} ${fr(D.lim, 1)}`, `text-anchor="${X(D.lim) < 70 ? "start" : X(D.lim) > 350 ? "end" : "middle"}"`);
    s += T(x0, 118, t("vues.ordre.ecarts"), 'font-weight="700"') + T(x0 + l, 118, `e = ${fr(tot, 0)} mm`, 'text-anchor="end" font-weight="700"');
    const parts = [["decale", decale, "#b0563a"], ["poutre", poutre, "#7a4100"], ["minimum", Math.max(0, base - mm(D.ei) - poutre - decale), "#b9c3be"], ["aplomb", mm(D.ei), "#8fb8c9"], ["pli", mm(D.e2), "#1f4e79"]].filter(p => p[1] >= .05); let x = 0;
    for (const [, v, c] of parts) { s += RC(x0 + l * x / tot, 128, l * v / tot, 16, `fill="${c}"`); x += v; }
    $("ordre").innerHTML = SVG(W, 150, s, "Élancement du poteau et écarts cumulés") + `<div class="legende">${parts.map(([k, v, c]) => `<span><i style="background:${c}"></i>${fr(v, 1)} mm : ${t("vues.ordre." + k)}</span>`).join("")}</div><div class="conclusion"><p>${t(plie ? "vues.ordre.compte" : "vues.ordre.neglige")}${plie ? ` K<sub>φ</sub> = <b>${fr(D.Kphi)}</b> ; K<sub>r</sub> = <b>${fr(D.Kr)}</b>.` : ""}</p><p>M<sub>Ed</sub> = N × e = ${fr(D.N, 0)} kN × ${fr(D.etot, 4)} m = <b>${fr(D.MEd, 1)} kN·m</b></p><p>M<sub>Rd</sub> = <b>${fr(D.MRd, 1)} kN·m</b> : ${t(D.taux <= 1 ? "vues.ordre.oui" : "vues.ordre.non")}</p></div>`;
  }
  // Ce qu'il faudrait pour la charge étudiée, à côté de ce qui est relevé
  function armer(r, Z) {
    const v = (k, o) => t("vues.armatures." + k, o), cm = x => `${fr(x * 1e4)} cm²`, l = (n, f, x, c = "") => `<tr><td>${n}<div class="num">${f}</div></td><td class="${c}">${x}</td></tr>`;
    if (!Z) { $("armatures").innerHTML = `<p class="aide">${v("chemise")}</p>`; return; }
    const tient = r.V.every(x => x.taux <= 1), releve = `<table class="grandeurs"><tr><th>${v("barres")}</th><th>A<sub>s</sub></th></tr>${l(v("calcul"), Z.As === 0 ? v("beton_seul") : "6.1, 5.8.8", Z.As === null ? "—" : cm(Z.As))}${l(v("minimum"), "9.5.2", cm(Z.min))}${l(`<b>${v("releve")}</b>`, `${2 * (E.nx + E.ny) - 4} Ø ${fr(reste(E.o, E.r), 0)}`, `<b>${cm(r.As)}</b>`, tient && r.As >= Z.min ? "ok" : "nok")}</table>`;
    const choix = Z.choix.length ? `<table class="grandeurs"><tr><th>${v("choix")}</th><th>A<sub>s</sub></th><th>${v("ecart")}</th><th>${v("cadres")}</th></tr>${Z.choix.map((c, i) => `<tr><td>${i ? "" : "<b>"}${c.n} HA ${c.o}${i ? "" : `</b> <span class="num">${v("proche")}</span>`}${c.n > 4 ? `<div class="num">${v("faces", { x: c.nx, y: c.ny })}</div>` : ""}${Z.domaine ? `<div class="num${c.avis > 1 ? " refus" : ""}">${c.avis === null ? v("avis_hors") : v(c.avis > 1 ? "avis_non" : "avis_oui", { p: pct(c.avis) })}</div>` : ""}</td><td>${cm(c.A)}</td><td>${Z.requis ? `+${fr((c.A / Z.requis - 1) * 100, 0)} %` : "—"}</td><td>${v("pas", { o: c.oc, s: fr(Math.floor(c.s * 100 + 1e-9), 0) })}</td></tr>`).join("")}</table>` : `<p class="alerte">${v("impossible")}</p>`;
    $("armatures").innerHTML = `<div class="deux"><div>${releve}</div><div>${choix}</div></div><p class="aide">${v("hypotheses")}</p>`;
  }
  // Les nombres du calcul, puis les règles de bonne construction comparées au relevé
  function grandeurs(I, r, Z) {
    const D = r.D, R = recoupe(donnees()), n = (k, f, v) => `<tr><td>${t("vues.grandeurs." + k)}<div class="num">${f}</div></td><td>${v}</td></tr>`, mm = v => fr(v * 1000, 1) + " mm";
    $("grandeurs").innerHTML = `<table class="grandeurs">` + n("charge", D.fav ? "N<sub>Ed</sub> = 1,0 G" : "N<sub>Ed</sub> = 1,35 G + 1,5 Q", `${fr(D.N, 0)} kN`) + n("l0", "l<sub>0</sub> = β H", `${fr(D.l0)} m`) + n("lam", "λ = l<sub>0</sub> √12 / côté", fr(D.lam, 1)) + n("lim", `λ<sub>lim</sub> = 20 A B C / √n, avec n = ${fr(D.n)}`, fr(D.lim, 1)) + (D.M1 > 0 ? n("e1", "e<sub>1</sub> = M<sub>1</sub> / N<sub>Ed</sub>", mm(D.M1 / D.N)) : "") + n("e0", "e<sub>0</sub> = max(côté / 30 ; 20 mm)", mm(D.e0)) + n("ei", "e<sub>i</sub> = l<sub>0</sub> / 400", mm(D.ei)) + n("base", "max(e<sub>1</sub> ; e<sub>0</sub>) + e<sub>i</sub>", mm(D.M0 / D.N)) + n("e2", D.e2 ? `e<sub>2</sub>, courbure nominale ; K<sub>φ</sub> = ${fr(D.Kphi)}, K<sub>r</sub> = ${fr(D.Kr)}, d = ${fr(D.d * 1000, 0)} mm` : "λ ≤ λ<sub>lim</sub>", mm(D.e2)) + n("etot", "e", mm(D.etot)) + n("MEd", "M<sub>Ed</sub> = N<sub>Ed</sub> e", `${fr(D.MEd, 1)} kN·m`) + n("MRd", "M<sub>Rd</sub>(N<sub>Ed</sub>)", `${fr(D.MRd, 1)} kN·m`) + n("NRd", "N<sub>Rd</sub> = A<sub>c</sub> f<sub>cd</sub> + 400 A<sub>s</sub> au plus", `${fr(r.NRd, 0)} kN`) + (Z ? n("requis", "A<sub>s</sub>, 9.5.2 compris", Z.requis === null ? "—" : `${fr(Z.requis * 1e4)} cm²`) : "") + `</table><div class="conclusion"><p>${R ? t(R.taux <= 1 ? "vues.grandeurs.rp_oui" : "vues.grandeurs.rp_non", { n: fr(R.NRd, 0), p: pct(R.taux) }) : t("vues.grandeurs.rp_hors")}</p></div>`;
    const smax = Math.min(20 * E.o, 400, 10 * Math.min(E.b, E.h)) / 10, l = (k, releve, regle, ok) => `<tr><td>${t("vues.pratique." + k, { z: fr(Math.max(E.b, E.h), 0) })}</td><td>${releve}</td><td>${regle}</td><td class="${ok ? "ok" : "nok"}">${t("vues.pratique." + (ok ? "ok" : k === "bouts" ? "voir" : "nok"))}</td></tr>`, cm2 = v => fr(v * 1e4) + " cm²";
    $("pratique").innerHTML = `<table class="grandeurs"><tr>${["regle", "releve", "limite", "etat"].map(k => `<th>${t("vues.pratique." + k)}</th>`).join("")}</tr>` + l("mini", cm2(r.As), "≥ " + cm2(r.AsMin), r.As >= r.AsMin) + l("maxi", cm2(r.As), "≤ " + cm2(r.AsMax), r.As <= r.AsMax) + l("barres", `Ø ${fr(E.o, 0)}`, "≥ Ø 8", E.o >= 8) + l("cadres", `Ø ${fr(E.oc, 0)}`, `≥ Ø ${fr(Math.max(6, E.o / 4), 0)}`, E.oc >= Math.max(6, E.o / 4)) + l("courant", `${fr(E.ec, 0)} cm`, `≤ ${fr(smax, 0)} cm`, E.ec <= smax) + l("bouts", `${fr(E.ec, 0)} cm`, `≤ ${fr(.6 * smax, 0)} cm`, E.ec <= .6 * smax) + `</table>`;
  }
  function deroule(I, r, Z) {
    const { h3, li, html } = tableau(t), c = (k, v) => t("calcul." + k, v), f1 = v => fr(v, 1), f2 = v => fr(v, 2), mm = v => fr(v * 1000, 1);
    h3(c("t1"));
    li("poids", "25 b h H", `25 × ${f2(I.b)} × ${f2(I.h)} × ${f2(I.H)}`, `${f1(r.pp)} kN`);
    li("effort", "N<sub>Ed</sub> = 1,35 (N<sub>G</sub> + poids) + 1,5 N<sub>Q</sub>", `1,35 × ${f1(I.NG + r.pp)} + 1,5 × ${f1(I.NQ)}`, `${f1(r.NEd)} kN`);
    li("resistances", "f<sub>cd</sub> = f<sub>ck</sub> / 1,5 ; f<sub>yd</sub> = f<sub>yk</sub> / 1,15", `${f1(I.fck)} / 1,5 ; ${fr(I.fyk, 0)} / 1,15`, `${f1(r.fcd)} et ${fr(r.fyd, 0)} MPa`);
    li("section", "A<sub>s</sub> = n π Ø² / 4", "", `${f2(r.As * 1e4)} cm²`);
    li("centre", "N<sub>Rd</sub> = A<sub>c</sub> f<sub>cd</sub> + A<sub>s</sub> min(f<sub>yd</sub> ; 400)", `${fr(r.Ac * 1e4, 0)} cm² × ${f1(r.fcd)} MPa + ${f2(r.As * 1e4)} cm² × ${fr(r.sc, 0)} MPa`, `${fr(r.NRd, 0)} kN`);
    li("compression", "N<sub>Ed</sub> / N<sub>Rd</sub>", `${f1(r.NEd)} / ${f1(r.NRd)}`, pct(r.V[2].taux));
    for (const [i, k] of [[2, "X"], [3, "Y"]]) {
      const D = r[k]; h3(c("t" + k, { n: i }));
      li("elancement", "λ = l<sub>0</sub> √12 / h, avec l<sub>0</sub> = β H", `${f2(D.l0)} × 3,464 / ${f2(D.h)}`, f1(D.lam));
      li("limite", "λ<sub>lim</sub> = 20 A B C / √n (5.8.3.1)", `n = ${f2(D.n)} ; ω = ${f2(D.om)} ; C = 0,7`, f1(D.lim));
      li("defaut", "e<sub>i</sub> = l<sub>0</sub> / 400 (5.2) ; e<sub>0</sub> = max(h/30 ; 20 mm) (6.1)", `${mm(D.ei)} mm ; ${mm(D.e0)} mm`, "");
      if (k === "X" && (I.M || I.ex)) li("decalage", "M + N<sub>Ed</sub> e", `${f1(I.M)} + ${f1(D.N)} × ${f2(I.ex)}`, `${f1(D.M1)} kN·m`);
      li("premier", "M<sub>0</sub> = max(M<sub>1</sub> ; N e<sub>0</sub>) + N e<sub>i</sub>", `max(${f1(D.M1)} ; ${f1(D.N * D.e0)}) + ${f1(D.N * D.ei)}`, `${f1(D.M0)} kN·m`);
      if (D.e2) li("second", "e<sub>2</sub> = K<sub>r</sub> K<sub>φ</sub> (f<sub>yd</sub> / E<sub>s</sub>) / (0,45 d) × l<sub>0</sub>² / 10 (5.8.8)", `K<sub>r</sub> = ${f2(D.Kr)} ; K<sub>φ</sub> = ${f2(D.Kphi)} ; d = ${fr(D.d * 1000, 0)} mm`, `${mm(D.e2)} mm`);
      else li("second", "λ ≤ λ<sub>lim</sub>", c("neglige"), "0 mm");
      li("total", "M<sub>Ed</sub> = M<sub>0</sub> + N e<sub>2</sub>", `${f1(D.M0)} + ${f1(D.N * D.e2)}`, `${f1(D.MEd)} kN·m`);
      li("composee", "M<sub>Ed</sub> / M<sub>Rd</sub>(N<sub>Ed</sub>)", `${f1(D.MEd)} / ${f1(D.MRd)}`, pct(D.taux));
    }
    const R = recoupe(donnees());
    if (R) { h3(c("t4")); li("rp", "N<sub>Rd</sub> = k<sub>h</sub> k<sub>s</sub> α (A<sub>c</sub> f<sub>cd</sub> + A<sub>s</sub> f<sub>yd</sub>)", `k<sub>h</sub> = ${f2(R.kh)} ; k<sub>s</sub> = ${f2(R.ks)} ; α = ${f2(R.al)}`, `${fr(R.NRd, 0)} kN`); li("rp_taux", "N<sub>Ed</sub> / N<sub>Rd</sub>", `${f1(r.NEd)} / ${f1(R.NRd)}`, pct(R.taux)); }
    if (Z) {
      h3(c("t5", { n: R ? 5 : 4 })); li("requise", "tous les taux ≤ 1, même disposition des barres", "", Z.As === null ? "—" : `${f2(Z.As * 1e4)} cm²`); li("minimum", "max(0,10 N<sub>Ed</sub> / f<sub>yd</sub> ; 0,002 A<sub>c</sub>) (9.5.2)", "", `${f2(Z.min * 1e4)} cm²`);
      if (Z.choix[0]) li("commerce", `${Z.choix[0].n} HA ${Z.choix[0].o}`, c("commerce_taux", { p: pct(Z.choix[0].taux) }), `${f2(Z.choix[0].A * 1e4)} cm²`);
    }
    $("calcul").innerHTML = html();
  }
  const erreurs = I => [...(2 * (I.c - I.ep) >= Math.min(I.b, I.h) - 2 * I.ep || I.c <= I.ep ? ["c"] : []), ...(I.NG + I.NQ <= 0 ? ["effort"] : []), ...(2 * I.ep >= Math.min(I.b, I.h) * .6 ? ["eclats"] : [])].map(k => t("alertes." + k));
  return {
    champs, choix: { appuis: ["rr", "er", "ee", "ed", "el"] }, aides: { geometrie: liste(t, "appuis", ["rr", "er", "ee", "ed", "el"]) }, plies: ["decalage", "reglages", "etat", "renfort"], communs: { fck: "fck", fyk: "fyk" }, caches: E => E.ej ? [] : ["jx", "jy", "oj", "cj"],
    genres: { b: "epaisseur", h: "epaisseur", H: "portee", c: "d", fck: "beton", fyk: "acier", NG: "charge", NQ: "charge", M: "moment" },
    evaluer(E_) { const g = E; E = E_; const I = donnees(); E = g; return erreurs(I).length ? null : verifier(I).V; }, entrees(E_) { E = E_; return donnees(); },
    // Renfort : béton ajouté sur chaque face, avec le moins de barres neuves qui convienne ; barres à 30 cm au plus (choix du site), section d'acier entre les limites de l'EN 1992-1-1, 9.5.2
    renforts(E_) {
      E = E_; const I = donnees(), cj = E.ej ? E.cj : 4, barres = (l, ej) => Math.max(2, Math.ceil((l + 2 * ej - 2 * cj) / 30 - 1e-9) + 1), aire = x => (2 * (x.jx + x.jy) - 4) * Math.PI * x.oj ** 2 / 400;
      const juger = x => { const r = verifier({ ...I, ej: x.ej / 100, jx: x.jx, jy: x.jy, pj: x.oj / 1000, cj: cj / 100 }); return r.As < r.AsMin || r.As > r.AsMax ? null : r.V; };
      const dire = x => ({ nom: t("chercher.chemise", { e: x.ej, n: 2 * (x.jx + x.jy) - 4, o: x.oj }), detail: t("chercher.coupe", { b: fr(E.b + 2 * x.ej, 0), h: fr(E.h + 2 * x.ej, 0), a: fr(aire(x), 1) }), poids: x.ej, E: { ...x, cj }, C: {} });
      return { max: 3, cles: ["ej", "jx", "jy", "oj", "cj"], essais: [8, 10, 12, 15, 20, 25, 30].filter(ej => cj + 1.6 <= ej).map(ej => premier([0, 1, 2].flatMap(p => [12, 14, 16, 20, 25].map(oj => ({ ej, jx: Math.min(10, barres(E.b, ej) + p), jy: Math.min(10, barres(E.h, ej) + p), oj }))).filter(x => cj + x.oj / 20 <= ej).sort((a, b) => aire(a) - aire(b)), juger, dire, t("chercher.epaisseur", { e: ej }))) };
    },
    calculer(E_) {
      E = E_; const I0 = donnees(), avis = [], si = (c, k, v) => c && avis.push(t("alertes." + k, v)), l = erreurs(I0);
      if (l.length) return { bloque: l };
      const r = verifier(I0), I = r.I, eMax = Math.min(20 * E.o, 400, 10 * Math.min(E.b, E.h)) / 10;
      const R = recoupe(I0); si(R && R.taux > 1 && r.V.every(v => v.taux <= 1), "recoupe", { p: pct(R?.taux ?? 0) });
      si(r.X.fav, "favorable", { n: fr(r.X.N, 0) }); si(r.D.e2 > 0, "elance", { l: fr(r.D.lam, 0), m: fr(r.D.lim, 0) }); si(r.As < r.AsMin, "peu_acier", { a: fr(r.As * 1e4), m: fr(r.AsMin * 1e4) }); si(r.As > r.AsMax, "trop_acier");
      si(E.ec > eMax, "cadres", { a: fr(E.ec, 0), m: fr(eMax, 0) }); si(E.oc < Math.max(6, E.o / 4), "cadres_fins"); si(Math.min(E.b, E.h) * 4 < Math.max(E.b, E.h), "voile");
      si((E.ex > 0 || E.M > 0) && r.D !== r.X, "autre_sens"); si(C.appuis === "ee" || C.appuis === "er", "encastre"); si(C.appuis === "el", "libre"); si(C.appuis === "ed", "deplacable"); si(E.ep > 0, "eclat", { e: fr(E.ep, 1) }); si(E.ej > 0, "chemise"); avis.push(...avisEtat(t, E, [["o", "r"]]));
      const Z = armatures(I0); elevation(I, r); coupe(I, r, Z); ordre(I, r); armer(r, Z); grandeurs(I, r, Z); deroule(I, r, Z);
      const resume = [["requis", !Z || Z.requis === null ? "—" : `${fr(Z.requis * 1e4)} cm²`], ["releve", `${2 * (I.nx + I.ny) - 4} Ø ${fr(E.o, 0)}, ${fr(r.As * 1e4)} cm²`], ["cadres", `Ø ${fr(E.oc, 0)}, ${fr(E.ec, 0)} cm`], ["moment", `${fr(r.D.MEd, 1)} / ${fr(r.D.MRd, 1)} kN·m`, r.D.taux > 1 ? "non" : ""], ["effort", `${fr(r.NEd, 0)} / ${fr(r.NRd, 0)} kN`, r.NEd > r.NRd ? "non" : ""]];
      return { V: r.V, resume, avis, adm: admissible(I0), unite: t("unites.poteau"), decimales: 0, depart: { ex: E.ex }, glisser: (E, d, dx, dy) => { E.ex = Math.round(2 * borne(d.ex - dy / ech * 100, 0, I.h * 50)) / 2; } };
    },
  };
};
