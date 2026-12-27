// dallage.js — onglet « Dallage » : dallage non armé posé sur le sol. Les textes sont dans textes/2-dallage.md.
import { ensemble, chariot, admissibleIci, lignes, carte, pieds, avecSol } from "./moteur-dallage.js";
import { fr, pct, T, LG, RC, SVG, RG, fleche, coteH, coteV, briseeH, etiquette, tableau, borne, pas5, liste, cadre, derouleUsage } from "./commun.js";
import { chariotDe, cachesUsage, CHARIOT, TRAFICS } from "./moteur-usage.js";

export const champs = {
  geometrie: [["H", "cm", 15.8, 8, 60], ["fck", "MPa", 25, 12, 40], ["X", "m", 36, 2, 200], ["Y", "m", 24, 2, 200], ["sx", "m", 6, 1, 30], ["sy", "m", 6, 1, 30], ["fx", "m", 18, 1, 200], ["fy", "m", 12, 1, 200]],
  sol: [["e1", "cm", 38, 0, 200, 1], ["E1", "MPa", 40, 1, 500], ["q1", "MPa", 16, .1, 100], ["i1", "mm/coup", 6.25, .5, 200], ["k1", "", 2.5, .3, 10],
    ["e2", "m", 1.64, .1, 30, 1], ["E2", "MPa", 5.9, .3, 500], ["EM", "MPa", 2.9, .2, 300], ["al", "", .5, .2, 1], ["q2", "MPa", 2.2, .1, 100], ["i2", "mm/coup", 45, .5, 200], ["k2", "", 2.67, .3, 10], ["E3", "MPa", 80, .3, 1000, 1]],
  etat: [["wf", "mm", 0, 0, 20], ["df", "mm", 0, 0, 50]],
  charge: [["q", "kN/m²", 16.7, 0, 500], ["Q", "kN", 20, 0, 500], ["plat", "cm", 20, 5, 100], ["a", "m", 1.6, .1, 12], ["c", "m", 1, .1, 12], ["x", "m", 9, 0, 200], ["y", "m", 9, 0, 200]],
  usage: [["essieu", "kN", 26, 1, 300], ["voie", "m", .85, .3, 3]],
};
const GENRES = ["scie", "coupe"], ESSAIS = ["pressio", "panda", "dcp", "module"], VUS = { pressio: ["E1", "EM", "al"], panda: ["q1", "k1", "q2", "k2"], dcp: ["i1", "k1", "i2", "k2"], module: ["E1", "E2"] }, TOUJOURS = ["e1", "e2", "E3"];
// Modules des couches selon l'essai choisi
export const modules = (E, essai) => essai === "pressio" ? [E.E1, E.EM / E.al, E.E3] : essai === "panda" ? [E.q1 * E.k1, E.q2 * E.k2, E.E3] : essai === "dcp" ? [100 / E.i1 * E.k1, 100 / E.i2 * E.k2, E.E3] : [E.E1, E.E2, E.E3];
const pas = (f, s) => Math.max(1, Math.round(f / s));               // un joint de fractionnement tombe sur un joint de retrait (DTU 13.3, 5.6.1)
export const entrees = (E, mode, essai, relie) => {
  const [m1, m2, m3] = modules(E, essai);
  return { mode, H: E.H / 100, fck: E.fck, X: E.X, Y: E.Y, relie, lx: lignes(E.X, E.sx, pas(E.fx, E.sx)), ly: lignes(E.Y, E.sy, pas(E.fy, E.sy)), q: E.q, Q: E.Q, plat: E.plat / 100, a: E.a, c: E.c, x: E.x, y: E.y, couches: [...(E.e1 ? [{ id: "forme", ep: E.e1 / 100, Es: m1 }] : []), { id: "sol", ep: E.e2, Es: m2 }, { id: "fond", ep: null, Es: m3 }] };
};
export default ({ $, t, C }) => {
  let E, mode, ech = 1, essai, memo = {}; const relie = {}, prendre = () => { essai = C.essai; for (const c of GENRES) relie[c] = +C[c]; };
  const demi = I => mode === "machine" ? [I.a / 2, I.c / 2] : [0, 0];

  const seul = I => I.mode !== "repartie";
  const TEINTES = ["#eef6fa", "#cfe5ef", "#9fcadd", "#62a5c2", "#2b7a9b"];
  // Carte des charges admissibles : une image d'un point par case, et des seuils ronds
  function fond(I) {
    const cle = JSON.stringify({ ...I, x: 0, y: 0, Q: 0, q: 0, plat: 0 }); if (memo.cle === cle) return memo;
    const p = Math.max(.25, Math.sqrt(I.X * I.Y / 14000)), c = carte(I, p), v = c.val.filter(x => x != null); if (!v.length) return memo = { cle };
    const mini = Math.min(...v), maxi = Math.max(...v), brut = (maxi - mini) / 5, dix = 10 ** Math.floor(Math.log10(brut || 1)), saut = [1, 2, 5, 10].map(m => m * dix).find(m => m >= brut * .999) || 1, base = Math.ceil(mini / saut) * saut, seuils = [0, 1, 2, 3].map(i => base + i * saut).filter(x => x < maxi - .3 * saut);
    return memo = { cle, c, mini, maxi, seuils };
  }
  function image(m, Q) {                                            // teinte selon la charge admissible ; rouge là où la charge étudiée ne passe pas
    const { nx, ny, val } = m.c, cv = document.createElement("canvas"); cv.width = nx; cv.height = ny; const g = cv.getContext("2d");
    val.forEach((v, n) => { g.fillStyle = v == null ? "#e3e6e4" : v < Q ? "#e9a9a4" : TEINTES[m.seuils.filter(s => v >= s).length]; g.fillRect(n % nx, ny - 1 - Math.floor(n / nx), 1, 1); });
    return cv.toDataURL();
  }
  // Coupe A-A, commune au plan et à la coupe : par une rangée de pieds, dans le sens du joint le plus proche ; positions en m le long de la coupe
  function trace(I, r) {
    const P = pieds(I), dist = (l, v) => Math.min(...l.map(j => Math.abs(j.pos - v))), milieu = [I.lx[1].pos / 2, I.ly[1].pos / 2], proche = (l, n) => Math.min(...P.map(p => dist(l, p[n]))), s = P.length && proche(I.ly, 1) < proche(I.lx, 0) - 1e-6 ? 1 : 0;   // s : 0 coupe selon x, 1 selon y
    const J = s ? I.ly : I.lx, o = 1 - s, rangs = [...new Set(P.map(p => p[o]))].sort((a, b) => dist(s ? I.lx : I.ly, a) - dist(s ? I.lx : I.ly, b) || a - b), fixe = rangs[0] ?? milieu[o], F = P.filter(p => p[o] === fixe).map(p => p[s]).sort((a, b) => a - b);
    let de = (F[0] ?? milieu[s]) - r.D / 2 - .15, a = (F.at(-1) ?? milieu[s]) + r.D / 2 + .15; const base = a - de;
    if (F.length) { const g = Math.max(...J.map(j => j.pos).filter(p => p <= F[0] + 1e-9)), d = Math.min(...J.map(j => j.pos).filter(p => p >= F.at(-1) - 1e-9)), eg = F[0] - g, ed = d - F.at(-1); for (const [e, v] of [[eg, g - .5], [ed, d + .5]].sort((x, y) => x[0] - y[0])) { const n = [Math.min(de, v), Math.max(a, v)]; if (n[1] - n[0] <= Math.max(2.4 * base, 7)) [de, a] = n; } }
    return { s, fixe, F, de, a, J: J.filter(j => j.pos > de + 1e-6 && j.pos < a - 1e-6) };
  }
  function plan(I, r, A) {
    const W = 760, k = Math.min(600 / I.X, 440 / I.Y), x0 = (W - I.X * k) / 2 + 8, y0 = 44, X = x => x0 + x * k, Y = y => y0 + (I.Y - y) * k, H = Y(0) + 84, B = [X(0), Y(I.Y), I.X * k, I.Y * k], seul = mode !== "repartie", m = seul ? fond(I) : null; ech = k;
    let s = m?.c ? `<image href="${image(m, I.Q)}" x="${B[0]}" y="${B[1]}" width="${B[2]}" height="${B[3]}" preserveAspectRatio="none" style="image-rendering:pixelated"/>` : RC(...B, 'fill="#e8ebee"');
    const style = g => g === "scie" ? 'stroke-width="1.3" stroke-dasharray="8 5"' : `stroke-width="${g === "bord" ? 2.4 : 4}"`;
    for (const j of I.lx) s += LG(X(j.pos), Y(0), X(j.pos), Y(I.Y), style(j.genre)); for (const j of I.ly) s += LG(X(0), Y(j.pos), X(I.X), Y(j.pos), style(j.genre));
    { const f = A.fixe, lim = A.s ? I.Y : I.X, p = Math.max(A.de, 0), q = Math.min(A.a, lim), pt = (v, d) => A.s ? [X(f), Y(v) - d] : [X(v) + d, Y(f)], bout = (v, d) => { const [x, y] = pt(v, 0), [u, w] = pt(v, d), [tx, ty] = pt(v, d * 2.1); s += LG(x, y, u, w, 'stroke-width="3"') + `<text x="${tx}" y="${ty + 5}" font-size="14" font-weight="700" fill="#16202a" stroke="#fff" stroke-width="4" paint-order="stroke" text-anchor="middle">A</text>`; }; s += LG(...pt(p, 0), ...pt(q, 0), 'stroke-width="1.1" stroke-dasharray="9 3 2 3"'); bout(p, -9); bout(q, 9); }
    if (seul) {
      const P = pieds(I), [dx, dy] = demi(I), p = Math.max(I.plat, 6 / k), e = Math.max(0, 40 - (2 * Math.min(dx, dy) + p) * k) / 2;
      s += "<g data-charge>" + RC(X(I.x - dx - p / 2) - e, Y(I.y + dy + p / 2) - e, (2 * dx + p) * k + 2 * e, (2 * dy + p) * k + 2 * e, 'fill="#fff" fill-opacity="0"') + (mode === "machine" ? RC(X(I.x - dx - p / 2), Y(I.y + dy + p / 2), (2 * dx + p) * k, (2 * dy + p) * k, 'fill="#fff" fill-opacity=".55" stroke="#2b6cb0" stroke-width="1.4"') : "");
      for (const [x, y] of P) s += RC(X(x - p / 2), Y(y + p / 2), p * k, p * k, 'fill="#2b6cb0"');
      s += etiquette(X(I.x), Y(I.y + dy) - p * k / 2 - 8, `${mode === "machine" ? "4 × " : ""}${fr(I.Q, 0)} kN`) + "</g>";
      if (I.x * k > 46) s += coteH(X(0), X(I.x), y0 - 16, `${fr(I.x)} m`); if (I.y * k > 46) s += coteV(Y(I.y), Y(0), X(I.X) + 40, `${fr(I.y)} m`);
    } else s += etiquette(X(I.lx[1].pos / 2), Y(I.ly[1].pos / 2) - 12, `${fr(I.q, 1)} kN/m²`);
    const a = I.lx[1].pos, b = I.ly[1].pos;
    s += coteH(X(0), X(a), Y(0) + 26, `${fr(a)}`, Y(0) + 6) + coteH(X(0), X(I.X), Y(0) + 54, `${fr(I.X)} m`, Y(0) + 6) + coteV(Y(b), Y(0), X(0) - 24, `${fr(b)}`, X(0) - 6) + coteV(Y(I.Y), Y(0), X(0) - 54, `${fr(I.Y)} m`, X(0) - 6);
    $("plan").innerHTML = SVG(W, H, s, "Plan du dallage, de ses joints, de la charge et des charges admissibles");
    $("aidePlan").textContent = t(seul ? "vues.plan.glisser" : "vues.plan.partout");
    const trait = o => `<i style="border:0;border-top:${o};height:0"></i>`, S = m?.seuils || [], unite = t("unites." + mode), cases = m?.c ? [...S, null].map((x, i) => ({ c: TEINTES[i], bas: i ? S[i - 1] : m.mini, haut: x ?? m.maxi })).filter(z => z.haut > I.Q) : [];
    $("legPlan").innerHTML = `<span>${trait("2px dashed #16202a")}${t("legende.scie")}</span><span>${trait("4px solid #16202a")}${t("legende.coupe")}</span>${m?.c ? `<span>${t("legende.carte", { u: unite })}</span>` + (m.mini < I.Q ? `<span><i style="background:#e9a9a4"></i>${t("legende.refus", { q: fr(I.Q, 0) })}</span>` : "") + cases.map(z => `<span><i style="background:${z.c};border-color:#9db4bf"></i>${fr(Math.floor(z.bas), 0)} à ${fr(Math.floor(z.haut), 0)}</span>`).join("") + `<span><i style="background:#e3e6e4"></i>${t("legende.dehors")}</span>` : ""}`;
  }
  function joints() {                                              // les deux sortes de joints, en coupe
    const W = 760, H = 230, y = 70, h = 84, acier = 'style="stroke:var(--acier)" stroke-width="2.4"', un = (x, titre, note, dessin) => T(x + 165, 24, titre, 'text-anchor="middle" font-weight="700"') + RC(x, y, 330, h, 'fill="#e8ebee" stroke="#16202a" stroke-width="1.4"') + RC(x, y + h, 330, 24, 'fill="#e6dcc6"') + dessin + T(x + 165, y + h + 48, note, 'text-anchor="middle"');
    const a = 25, b = 405, ma = a + 165, mb = b + 165;
    let s = un(a, t("vues.joints.scie"), t(relie.scie ? "vues.joints.scie_relie" : "vues.joints.scie_libre"), RC(ma - 2, y - 1, 4, 28, 'fill="#fff" stroke="#16202a"') + `<path d="M${ma} ${y + 27}l-4 14l6 14l-5 14l3 15" fill="none" stroke="#16202a" stroke-width="1.1"/>` + (relie.scie ? LG(a + 12, y + h * .78, a + 318, y + h * .78, acier) + [0, 1, 2, 3, 4, 5, 6, 7].map(i => `<circle cx="${a + 25 + i * 40}" cy="${y + h * .78 - 5}" r="3" style="fill:var(--acier)"/>`).join("") : ""));
    s += un(b, t("vues.joints.coupe"), t(relie.coupe ? "vues.joints.coupe_relie" : "vues.joints.coupe_libre"), LG(mb, y, mb, y + h, 'stroke-width="3.2"') + (relie.coupe ? LG(mb - 62, y + h / 2, mb + 62, y + h / 2, 'style="stroke:var(--acier)" stroke-width="7"') : ""));
    $("joints").innerHTML = SVG(W, H, s, "Coupes d'un joint scié et d'un joint de fractionnement");
  }
  // Couches alignées à gauche, du côté des cotes ; à droite, chacune s'arrête avant celle du dessous. Lignes brisées : la matière continue au-delà du dessin.
  function coupe(I, r, A) {
    const vue = I.couches.map(c => c.ep == null ? .5 : Math.min(c.ep, 3)), prof = I.H + vue.reduce((a, b) => a + b, 0), W = 760, l = 380, k = Math.min(300 / prof, l / (A.a - A.de)), x0 = 96, marche = 24, y0 = 92, mil = (A.de + A.a) / 2, X = v => x0 + l / 2 + (v - mil) * k, xc = x0 + l / 2, bords = A.J.filter(j => j.genre === "bord").map(j => j.pos), fin = A.s ? I.Y : I.X, xg = bords.includes(0) ? X(0) : x0, xd = bords.includes(fin) ? X(fin) : null;
    const cm = v => v < 1 ? `${fr(v * 100, v * 100 % 1 > .05 ? 1 : 0)} cm` : `${fr(v)} m`, coupee = (x, y1, y2) => { const m = (y1 + y2) / 2, b = Math.min(7, (y2 - y1) / 4.5); return `L${x} ${m - 2 * b}L${x - 5} ${m - b}L${x + 5} ${m + b}L${x} ${m + 2 * b}L${x} ${y2}`; };
    const C_ = [{ ep: I.H, h: Math.max(18, I.H * k), f: "#e8ebee", nom: t("couches.beton"), trait: 1.5 }, ...I.couches.map((c, i) => ({ ep: c.ep, h: Math.max(18, vue[i] * k), f: { forme: "#e6dcc6", sol: "#f3ead9", fond: "#d9cbae" }[c.id], nom: `${t("couches." + c.id)} : E = ${fr(c.Es, 1)} MPa`, trait: .8 }))];
    let s = "", z = y0; const hd = C_[0].h, bas = y0 + C_.reduce((a, c) => a + c.h, 0), xt = x0 + l + marche * (C_.length - 1) + 18;
    C_.forEach((c, i) => {
      if (!i) { const y2 = z + c.h, x2 = xd ?? x0 + l, cote = xd ? `L${xd} ${y2}` : coupee(x2, z, y2); s += `<path d="M${xg} ${z}L${x2} ${z}${cote}L${xg} ${y2}Z" fill="${c.f}" stroke="#16202a" stroke-width="1.5"/>` + LG(x2 + 8, z + c.h / 2, xt - 5, z + c.h / 2, 'stroke-width=".7" style="stroke:var(--discret)"') + T(xt, z + c.h / 2 + 4.5, c.nom, 'font-weight="700"') + T(x0 - 32, z + c.h / 2 + 4.5, cm(c.ep), 'text-anchor="end"'); if (xg > x0) s += LG(x0 - 4, z, xg, z, 'stroke-width=".8"'); s += LG(x0, y2, x0 + l, y2, 'stroke-width=".8"'); z = y2; return; }
      const y2 = z + c.h, x2 = x0 + l + marche * i, dernier = i === C_.length - 1, ym = z + c.h / 2;
      s += `<path d="M${x0} ${z}L${x2} ${z}${coupee(x2, z, y2)}L${x0} ${y2}Z" fill="${c.f}"/><path d="M${x0} ${z}L${x2} ${z}${coupee(x2, z, y2)}${dernier ? "" : `L${x0} ${y2}`}" fill="none" stroke="#16202a" stroke-width="${c.trait}"/>`;
      s += LG(x2 + 8, ym, xt - 5, ym, 'stroke-width=".7" style="stroke:var(--discret)"') + T(xt, ym + 4.5, c.nom, 'font-weight="700"');
      if (c.ep != null) s += T(x0 - 32, ym + 4.5, cm(c.ep), 'text-anchor="end"');
      z = y2;
    });
    s += briseeH(bas, x0, x0 + l + marche * (C_.length - 1)) + `<path d="M${x0} ${xg > x0 ? y0 + hd : y0}${coupee(x0, y0 + hd, bas)}" fill="none" stroke="#16202a" stroke-width="1"/>`;
    // Cotes en chaîne, une par couche d'épaisseur connue
    let y = y0; const xa = x0 - 24, tiret = v => LG(xa - 4, v + 4, xa + 4, v - 4, 'stroke-width="1.4"') + LG(xa + 5, v, x0 - 4, v, 'stroke-width=".8"'), connues = C_.filter(c => c.ep != null);
    s += tiret(y); for (const c of connues) { y += c.h; s += tiret(y); } s += LG(xa, y0 - 6, xa, y + 6, 'stroke-width=".8"');
    const rx = r.D / 2 * k, ax = A.F.length ? A.F.map(X) : [xc]; for (const c of ax) s += `<path d="M${c - rx} ${y0 + hd}A${rx} ${Math.min(rx, bas - y0 - hd)} 0 0 0 ${c + rx} ${y0 + hd}" fill="#1f4e79" fill-opacity=".1" stroke="#1f4e79" stroke-width="1.3" stroke-dasharray="6 4"/>`; z = bas;
    // Joints traversés, à leur place : trait de scie et fissure, ou coupure sur toute l'épaisseur ; acier s'ils sont reliés
    const ya = y0 + hd * .75, acier = 'style="stroke:var(--acier)"', noms = [];
    for (const j of A.J) {
      const x = X(j.pos), scie = j.genre === "scie"; if (scie) s += (relie.scie ? LG(x - 24, ya, x + 24, ya, acier + ' stroke-width="2"') : "") + `<path d="M${x} ${y0 + hd / 3}l-2 ${hd / 6}l4 ${hd / 4}l-2 ${hd / 4}" fill="none" stroke="#16202a" stroke-width="1.1"/>` + RC(x - 1.8, y0 - .8, 3.6, hd / 3 + .8, 'fill="#fff" stroke="#16202a" stroke-width=".9"');
      else if (j.genre === "coupe") s += LG(x, y0, x, y0 + hd, 'stroke-width="3.4"') + (relie.coupe ? LG(x - 18, y0 + hd / 2, x + 18, y0 + hd / 2, acier + ' stroke-width="4"') : "");
      if (noms.every(n => Math.abs(n - x) > 104)) { noms.push(x); s += LG(x, 22, x, y0 - 3, 'stroke-width=".7" style="stroke:var(--discret)"') + T(x, 16, t("vues.coupe." + j.genre), 'text-anchor="middle"'); }
    }
    if (mode === "repartie") { const g = xg, d = xd ?? x0 + l; for (let i = 0; i <= 12; i++) s += fleche(g + (d - g) * i / 12, y0, 26); s += LG(g, y0 - 26, d, y0 - 26, 'style="stroke:var(--charge)" stroke-width="2"') + T(xc, y0 - 33, `${fr(I.q, 1)} kN/m²`, `text-anchor="middle" ${RG}`); }
    else {
      const lp = Math.max(5, I.plat * k), serre = ax.length > 1 && ax[1] - ax[0] < 52; for (const c of ax) s += RC(c - lp / 2, y0 - 4, lp, 4, 'fill="#2b6cb0"') + fleche(c, y0 - 3, 32);
      for (const c of serre ? [(ax[0] + ax[1]) / 2] : ax) s += etiquette(c, y0 - 42, `${serre ? "2 × " : ""}${fr(I.Q, 0)} kN`);
      const pts = [...new Set([...A.J.map(j => j.pos), ...A.F].map(v => Math.round(v * 1000) / 1000))].sort((a, b) => a - b); for (let i = 1; i < pts.length; i++) { const u = X(pts[i - 1]), v = X(pts[i]), e = fr(pts[i] - pts[i - 1]), petit = v - u < 30; if (v - u < 3) continue; s += coteH(u, v, z + 30, petit ? "" : e, z + 6) + (petit ? T(i === 1 ? u - 9 : v + 9, z + (i === 1 || i === pts.length - 1 ? 27 : 44), e, `text-anchor="${i === 1 ? "end" : "start"}"`) : ""); }
    }
    const yd = z + (seul(I) ? 58 : 30); s += coteH(ax[0] - rx, ax[0] + rx, yd, `Deq = ${fr(r.D)} m`, yd - 14);
    $("coupe").innerHTML = SVG(W, yd + 20, s, "Coupe du dallage et des couches de sol");
  }
  function doute(I) {                                               // taux selon le module du sol naturel, de 4 fois plus mou à 4 fois plus raide
    const i = I.couches.findIndex(c => c.id === "sol"), fs = [.25, .35, .5, .7, 1, 1.4, 2, 2.8, 4], v = fs.map(f => avecSol(I, f, i)), m = Math.max(1.15, ...v) * 1.08, W = 760, x = f => 70 + 640 * Math.log(f / .25) / Math.log(16), y = a => 210 - 180 * a / m;
    let s = LG(70, 210, 710, 210) + LG(70, y(1), 710, y(1), 'stroke-width="1.4" stroke-dasharray="7 4"') + T(62, y(1) + 4, "1", 'text-anchor="end"') + T(62, 214, "0", 'text-anchor="end"') + `<path d="M${fs.map((f, n) => `${x(f)} ${y(v[n])}`).join("L")}" fill="none" stroke="#1f4e79" stroke-width="2.4"/>`;
    for (const f of [.25, .5, 1, 2, 4]) { const a = v[fs.indexOf(f)]; s += `<circle cx="${x(f)}" cy="${y(a)}" r="${f === 1 ? 6 : 4}" fill="${a > 1 ? "#a32020" : "#1f4e79"}" stroke="#fff" stroke-width="1.5"/>` + T(x(f), y(a) - 12, fr(a), `text-anchor="middle"${f === 1 ? ' font-weight="700"' : ""} stroke="#fff" stroke-width="4" paint-order="stroke"`) + T(x(f), 230, `${fr(I.couches[i].Es * f, 1)}`, 'text-anchor="middle"'); }
    s += T(390, 252, t("vues.doute.axe"), 'text-anchor="middle"') + T(70, 16, t("vues.doute.taux"), 'font-weight="700"');
    $("doute").innerHTML = SVG(W, 262, s, "Taux de travail selon le module du sol");
    return v[2];
  }
  function deroule(I, r) {
    const { h3, li, html } = tableau(t), c = (k, v) => t("calcul." + k, v), f1 = v => fr(v, 1), f2 = v => fr(v, 2), [m1, m2] = modules(E, essai), taux = id => pct(r.V.find(v => v.id === id).taux);
    h3(c("t1"));
    const mesure = (n, m) => { const nom = c("module_de", { s: t("couches." + (n === 1 ? "forme" : "sol")) }); if (essai === "panda") li(["module_de", null, nom], "E<sub>s</sub> = k q<sub>d</sub>", `${f2(E["k" + n])} × ${f1(E["q" + n])}`, `${f1(m)} MPa`); else if (essai === "dcp") li(["module_de", null, nom], "q<sub>d</sub> ≈ 100 / enfoncement par coup ; E<sub>s</sub> = k q<sub>d</sub>", `100 / ${f1(E["i" + n])} = ${f1(100 / E["i" + n])} MPa ; × ${f2(E["k" + n])}`, `${f1(m)} MPa`); else if (essai === "pressio" && n === 2) li(["module_de", null, nom], "E<sub>s</sub> = E<sub>M</sub> / α", `${f1(E.EM)} / ${f2(E.al)}`, `${f1(m)} MPa`); else li(["module_de", null, nom], c("saisi"), "", `${f1(m)} MPa`); };
    if (E.e1) mesure(1, m1); mesure(2, m2); li(["module_de", { s: t("couches.fond") }], c("saisi"), "", `${f1(E.E3)} MPa`);
    h3(c("t2"));
    li("beton", "E<sub>bv</sub> = E<sub>cm</sub> / (1 + φ)", `${fr(r.Ecm, 0)} / (1 + ${f2(r.phi)})`, `${fr(r.Eb, 0)} MPa`);
    li("deq", "1/K = Σ [I(h<sub>i</sub>) − I(b<sub>i</sub>)] (1 − ν²) D<sub>eq</sub> / E<sub>i</sub> ; D<sub>eq</sub> = 1,72 (E<sub>bv</sub> H³ / K)<sup>1/4</sup>", `K = ${fr(r.K, 0)} kN/m³`, `${f2(r.D)} m`);
    li("part", c("part_f"), r.detail.map(d => `${t("couches." + d.id)} : ${fr(d.part * 100, 0)} %`).join(" ; "), "");
    li("limite", "σ<sub>lim</sub> = 0,21 f<sub>ck</sub><sup>2/3</sup>", `0,21 × ${f1(I.fck)}<sup>2/3</sup>`, `${f2(r.sl)} MPa`);
    h3(c("t3"));
    if (r.q) { li("moment", "M = 0,035 q D<sub>eq</sub>²", `0,035 × ${f1(I.q)} × ${f2(r.D)}²`, `${f2(r.q.M)} kN·m/m`); li("contrainte", "σ = 6 M / H²", `6 × ${f2(r.q.M)} / ${fr(I.H, 3)}² = ${f2(r.q.sigma)} MPa, pour ${f2(r.sl)}`, taux("R")); }
    else {
      li("seul", "M = Q / 8", `${f1(r.Q)} / 8`, `${f2(r.Q / 8)} kN·m/m`);
      if (r.P.length > 1) li("ensemble", c("ensemble_f"), "", `${f2(r.C.M)} kN·m/m`);
      li("contrainte", "σ = 6 M / H²", `6 × ${f2(r.C.M)} / ${fr(I.H, 3)}² = ${f2(r.C.sigma)} MPa, pour ${f2(r.sl)}`, taux("C"));
      li("tassement", "w = 4 Q / (π D<sub>eq</sub>² K)", `4 × ${f1(r.Q)} / (π × ${f2(r.D)}² × ${fr(r.K, 0)})`, `${f1(r.w)} mm`);
      h3(c("t4"));
      li("souleve", "L<sub>s</sub> = (0,0375 ε E<sub>bv</sub> H / γ)<sup>1/2</sup>", `ε = ${fr(r.s.eps * 1e4, 2)} × 10⁻⁴`, `${f2(r.s.Ls)} m`);
      if (r.B) { li("bord", "Q<sub>e</sub> = (1 − ω) 6 H / (L + 6 H) Σ Q (1 − d / L<sub>s</sub>)", `ω = ${f1(r.B.om)} ; L = ${f2(r.B.L)} m ; ${c(r.B.Qe <= r.B.Qs ? "en_l_air" : "pose", { q: f1(r.B.Qs) })}`, `${f1(r.B.Qe)} kN`); li("contrainte", "σ = 6 M / H²", `6 × ${f2(r.B.M)} / ${fr(I.H, 3)}² = ${f2(r.B.sigma)} MPa, pour ${f2(r.sl)}`, taux("B")); }
      if (r.A) { li("angle", "Q<sub>e</sub> = (1 − ω) Σ Q (1 − d / L<sub>s</sub>)", `ω = ${f2(r.A.om)} ; ${c(r.A.Qe <= r.A.Qs ? "en_l_air" : "pose", { q: f1(r.A.Qs) })}`, `${f1(r.A.Qe)} kN`); li("contrainte", "σ = 6 M / H²", `6 × ${f2(r.A.M)} / ${fr(I.H, 3)}² = ${f2(r.A.sigma)} MPa, pour ${f2(r.sl)}`, taux("A")); }
      if (!r.B && !r.A) li("loin", c("loin_f"), "", "—");
    }
    derouleUsage(t, { h3, li }, r.V, chariotDe(E, C), 0, true); $("calcul").innerHTML = html();
  }
  const caches = (E, m, C) => [...cachesUsage(C, m), ...champs.sol.map(c => c[0]).filter(k => !(TOUJOURS.includes(k) || VUS[C.essai].includes(k)) || (!E.e1 && ["E1", "q1", "i1", "k1"].includes(k)))];
  return {
    champs, modes: ["repartie", "machine", "pied"], mode0: "machine", visible: { repartie: ["q"], machine: ["Q", "plat", "a", "c", "x", "y"], pied: ["Q", "plat", "x", "y"] },
    choix: { chariot: CHARIOT, trafic: TRAFICS, essai: ["panda", "pressio", "dcp", "module"], scie: ["1", "0"], coupe: ["0", "1"] }, caches, plies: ["etat", "usage"],
    communs: { fck: "fck", q: "q", Q: "Q", plat: "plat", essai: "methode", q2: "qd", EM: "EM", al: "al" }, traduire: { essai: { penetro: "panda", etude: "" } },
    genres: { essieu: "charge", H: "epaisseur", fck: "beton", q2: "module", i2: "module", EM: "module", E2: "module", E1: "module", q1: "module", i1: "module", Q: "charge", q: "charge" },
    aides: { usage: `${liste(t, "chariot", CHARIOT)}${liste(t, "trafic", TRAFICS)}`, geometrie: cadre(GENRES.map(c => liste(t, c, ["1", "0"], true)).join("")), sol: liste(t, "essai", ["pressio", "panda", "dcp", "module"]) + '<p class="aide avant" data-id="aideEssai"></p>' },
    evaluer(E, mode) { prendre(); const I = entrees(E, mode, essai, { ...relie }), [dx, dy] = mode === "machine" ? [I.a / 2, I.c / 2] : [0, 0]; if (mode !== "repartie") { if (2 * dx > I.X || 2 * dy > I.Y) return null; I.x = borne(I.x, dx, I.X - dx); I.y = borne(I.y, dy, I.Y - dy); } return [...ensemble(I).V, ...chariot({ ...I, chariot: chariotDe(E, C) })]; },
    calculer(E_, mode_) {
      E = E_; mode = mode_; prendre(); $("aideEssai").textContent = t("aides_essais." + essai);
      const I = entrees(E, mode, essai, { ...relie }), [dx, dy] = demi(I), avis = [], seul = mode !== "repartie";
      if (seul && (2 * dx > I.X || 2 * dy > I.Y)) return { bloque: [t("alertes.trop_grande")] };
      if (seul) { const x = borne(I.x, dx, I.X - dx), y = borne(I.y, dy, I.Y - dy); if (Math.abs(x - I.x) + Math.abs(y - I.y) > 1e-6) avis.push(t("alertes.ramenee")); I.x = x; I.y = y; }
      const r = ensemble(I); r.V.push(...chariot({ ...I, chariot: chariotDe(E, C) })); const p = Math.max(...r.V.map(v => v.taux));
      const A = trace(I, r); plan(I, r, A); joints(); coupe(I, r, A); const mou = doute(I); deroule(I, r);
      if (essai === "panda" || essai === "dcp") avis.push(t(essai === "dcp" ? "alertes.calage_dcp" : "alertes.calage"));
      if (Math.max(mou, p) > 1 && p <= 1) avis.push(t("alertes.sol_mou", { t: fr(mou) }));
      if (seul && I.plat <= .3 && r.C.taux !== 0 && r.C.sigma / r.sl > .5 && r.C.sigma <= r.sl) avis.push(t("alertes.platine"));
      if (seul && I.Q > 80) avis.push(t("alertes.poinconnement")); if (!seul) avis.push(t("alertes.stockage", { l: fr(r.s.Ls) })); const [px, py] = [I.lx[1].pos, I.ly[1].pos], rap = Math.max(px, py) / Math.min(px, py);
      if (Math.max(px, py) > 6.6) avis.push(t("alertes.panneau")); else if (rap > 1.5) avis.push(t("alertes.rapport", { r: fr(rap) }));
      const fx = pas(E.fx, E.sx) * E.sx, fy = pas(E.fy, E.sy) * E.sy; if (Math.abs(fx - E.fx) + Math.abs(fy - E.fy) > 1e-6) avis.push(t("alertes.fraction", { x: fr(fx), y: fr(fy) }));
      if (seul && r.tous.length > 1) avis.push(t("alertes.a_cheval"));
      if (E.wf > 0) avis.push(t("alertes.fissure")); if (E.df > 2) avis.push(t("alertes.desaffleur", { d: fr(E.df, 0) }));
      const pv = r.V.reduce((a, b) => b.taux > a.taux ? b : a), resume = [["H", `${fr(E.H, 1)} cm`], ["panneau", `${fr(E.sx)} × ${fr(E.sy)} m`], ["Deq", `${fr(r.D)} m`], ["contrainte", `${fr(pv.a)} / ${fr(pv.b)} MPa`, pv.taux > 1 ? "non" : ""], ...(seul ? [["w", `${fr(r.w, 1)} mm`]] : [])];
      return { V: r.V, resume, avis, adm: admissibleIci(I), unite: t("unites." + mode), decimales: seul ? 0 : 1, lieu: seul, depart: { x: I.x, y: I.y }, glisser: (E, d, gx, gy) => { E.x = borne(pas5(d.x + gx / ech), dx, E.X - dx); E.y = borne(pas5(d.y - gy / ech), dy, E.Y - dy); } };
    },
  };
};
