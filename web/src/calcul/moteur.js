// moteur.js — outils communs à tous les éléments : mêmes formules que calculs.py et mezzanine.py (Eurocode 2).
// Unités : kN, m, kN/m² ; contraintes en MPa. Aucun accès à la page : contrôlé hors navigateur par controle_web.py.
export const GC = 1.5, GS = 1.15, GG = 1.35, GQ = 1.5, ES = 200000, N = 720;

// État d'une vérification, en plus de son taux : « hors » (hors du domaine des formules) ou « nonv » (non vérifiée). Absent : vérifiée. Un tel résultat n'est jamais « OK » et ne donne pas de charge admissible.
// cas : [condition, clés des vérifications (null : toutes), état, motif] ; motif : texte commun « etats.motifs », facultatif
export function qualifier(V, cas) { for (const [si, ids, etat, motif] of cas) if (si) for (const v of V) if (!ids || ids.includes(v.id)) { if (v.etat !== "hors") v.etat = etat; if (motif) v.motifs = [...(v.motifs || []), motif]; } return V; }
export const issue = V => V.some(v => v.taux > 1) ? "nok" : V.some(v => v.etat === "hors") ? "hors" : V.some(v => v.etat) || V.manque ? "nonv" : "ok";
export const FCK_MIN = 12;                                              // C12/15, plus basse classe du tableau 3.1
export const lisses = I => (I.barre || "relief") !== "relief", asMin = (fctm, fyk, b, d) => Math.max(0.26 * fctm / fyk, 0.0013) * b * d;       // 9.2.1.1
export const cadresFaibles = (Asw, s, b, d, fck, fyk) => Asw / (s * b) < 0.08 * Math.sqrt(fck) / fyk || s > 0.75 * d;                         // 9.2.2

// Diffusion d'une charge concentrée dans un mur, commune à la semelle filante et à la descente de charges : longueur chargée au pied (m).
// arme : 30° sur la verticale ; seul (béton sans armatures) : 1 pour 3 (DTU 23.1, lu dans un résumé) ; maconnerie : 60° sur l'horizontale, comptés sur la moitié haute du mur, là où l'EN 1996-1-1 (6.1.3) les emploie ; en dessous, la largeur ne change plus (choix prudent du site)
// P : { a (appui), H (hauteur sous l'appui), mur, c (distance de l'axe au bout du mur), L (longueur du mur) }
export const PENTE = { arme: Math.tan(Math.PI / 6), seul: 1 / 3, maconnerie: Math.tan(Math.PI / 6) }, MURS = Object.keys(PENTE);
export const hauteurDiffusion = P => P.mur === "maconnerie" ? P.H / 2 : P.H;
export const etalee = P => P.a + 2 * hauteurDiffusion(P) * PENTE[P.mur], longueur = P => Math.min(etalee(P), 2 * Math.min(P.c ?? Infinity, (P.L ?? Infinity) / 2));

// Flexion simple, diagramme rectangulaire (3.1.7 (3)), acier tendu seul. sig : contrainte de l'acier (MPa), compatible avec l'allongement que permet le béton (0,0035 au bord comprimé, 6.1) ; plast : l'acier atteint fyd
export function flexionTe(As, d, b, beff, hf, fcd, fyd) {
  const f = fcd * 1000, Ft = (beff - b) * hf * f, table = x => beff === b || 0.8 * x <= hf + 1e-12;
  let F = As * fyd * 1000, x = F / (0.8 * beff * f); if (!table(x)) x = (F - Ft) / (b * f) / 0.8;
  const plast = 0.0035 * (d - x) >= fyd / ES * x;
  if (!plast) {                                                        // trop d'acier : 0,8 x béton = As × 0,0035 Es (d − x) / x, équation du second degré en x
    const E = As * 0.0035 * ES * 1000, racine = (a, c) => (-c + Math.sqrt(c * c + 4 * a * E * d)) / (2 * a);
    x = racine(0.8 * beff * f, E); if (!table(x)) x = racine(0.8 * b * f, E + Ft); F = E * (d - x) / x;
  }
  const ame = !table(x), Fa = F - Ft, z = ame ? (Ft * (d - hf / 2) + Fa * (d - 0.4 * x)) / F : d - 0.4 * x;
  return { F, x, z, MRd: F * z, ame, xd: x / d, plast, sig: F / As / 1000 };
}
export const kEc2 = d => Math.min(2, 1 + Math.sqrt(0.2 / d));
export const vminEc2 = (k, fck) => 0.035 * k ** 1.5 * Math.sqrt(fck);
export function tranchantSans(As, bw, d, fck) {
  const k = kEc2(d), rho = Math.min(0.02, As / (bw * d)), v = 0.18 / GC * k * Math.cbrt(100 * rho * fck), vmin = vminEc2(k, fck);
  return { k, rho, v, vmin, VRd: Math.max(v, vmin) * 1000 * bw * d };
}
export function tranchantCadres(Asw, s, bw, d, fck, fcd, fyd) {
  const z = 0.9 * d, cot = 2.5, VRds = Asw / s * z * fyd * 1000 * cot;
  const VRdmax = bw * z * 0.6 * (1 - fck / 250) * fcd * 1000 / (cot + 1 / cot);
  return { z, cot, VRds, VRdmax, VRd: Math.min(VRds, VRdmax) };
}
export function poinconnement(Qd, c, d, rx, ry, fck) {
  const u1 = 4 * c + 4 * Math.PI * d, k = kEc2(d), rho = Math.min(0.02, Math.sqrt(rx * ry));
  const v = 0.18 / GC * k * Math.cbrt(100 * rho * fck), vmin = vminEc2(k, fck), vRd = Math.max(v, vmin), vEd = Qd / (u1 * d) / 1000;
  return { u1, d, k, rho, v, vmin, vRd, vEd, taux: vEd / vRd };
}
export function fluage(fck, h0mm, RH = 50, t0 = 28) {      // annexe B, forme de base ; au-delà de fcm = 35 MPa elle majore le fluage
  return (1 + (1 - RH / 100) / (0.1 * Math.cbrt(h0mm))) * 16.8 / Math.sqrt(fck + 8) / (0.1 + t0 ** 0.2);
}
// Retrait final (3.1.4 et annexe B.2, ciment de classe N) : cd0 (séchage, avant l'effet de l'épaisseur), kh, ca (endogène), cs (total)
export function retrait(fck, h0mm, RH = 50) {
  const T = [[100, 1], [200, .85], [300, .75], [500, .7]], i = T.findIndex(([h]) => h0mm <= h), kh = i < 0 ? .7 : i === 0 ? 1 : T[i - 1][1] + (T[i][1] - T[i - 1][1]) * (h0mm - T[i - 1][0]) / (T[i][0] - T[i - 1][0]);
  const cd0 = .85 * (220 + 110 * 4) * Math.exp(-.12 * (fck + 8) / 10) * 1.55 * (1 - (RH / 100) ** 3) * 1e-6, ca = 2.5 * Math.max(0, fck - 10) * 1e-6;
  return { kh, cd0, ca, cs: kh * cd0 + ca };
}
// Part du retrait encore à venir quand le béton a t jours : 3.1.4 (6), expressions (3.10), (3.12) et (3.13), séchage compté dès le coulage
export function retraitRestant(fck, h0mm, t, RH = 50) { const r = retrait(fck, h0mm, RH), s = .04 * h0mm ** 1.5; return r.kh * r.cd0 * s / (t + s) + r.ca * Math.exp(-.2 * Math.sqrt(t)); }
// Courbures dues au retrait (7.21), section non fissurée (k1) et fissurée (k2), en 1/m ; E : module effectif du béton (MPa)
export const courber = (s, As, d, cs, E) => { const c = cs * ES / E * As; return { ...s, k1: c * (d - s.x1) / s.I1, k2: c * (d - s.x2) / s.I2 }; };
export function section(As, d, beff, bw, hf, h, n) {
  const A1 = beff * hf, A2 = bw * (h - hf), a = (n - 1) * As;
  const x1 = (A1 * hf / 2 + A2 * (hf + h) / 2 + a * d) / (A1 + A2 + a);
  const I1 = beff * hf ** 3 / 12 + A1 * (x1 - hf / 2) ** 2 + bw * (h - hf) ** 3 / 12 + A2 * ((hf + h) / 2 - x1) ** 2 + a * (d - x1) ** 2;
  let x2 = (-n * As + Math.sqrt((n * As) ** 2 + 2 * beff * n * As * d)) / beff;
  if (x2 > hf) {                                    // axe neutre dans l'âme : équilibre des moments statiques, par dichotomie
    let lo = hf, hi = d;
    for (let i = 0; i < 60; i++) { const x = (lo + hi) / 2; (beff * x * x - (beff - bw) * (x - hf) ** 2) / 2 < n * As * (d - x) ? lo = x : hi = x; }
    x2 = lo;
  }
  const I2 = (beff * x2 ** 3 - (x2 > hf ? (beff - bw) * (x2 - hf) ** 3 : 0)) / 3 + n * As * (d - x2) ** 2;
  return { x1, I1, x2, I2 };
}

// Poutre isostatique : cas = { u: kN/m, P: [[kN, a]], r: [[kN/m, a1, a2]] }
export function appuis(L, c) {
  let A = c.u * L / 2, T = c.u * L;
  for (const [P, a] of c.P) { A += P * (L - a) / L; T += P; }
  for (const [p, a, b] of c.r) { A += p * (b - a) * (L - (a + b) / 2) / L; T += p * (b - a); }
  return [A, T - A];
}
export function momentEn(x, A, c) {
  let m = A * x - c.u * x * x / 2;
  for (const [P, a] of c.P) if (x > a) m -= P * (x - a);
  for (const [p, a, b] of c.r) if (x > a) { const l = Math.min(x, b) - a; m -= p * l * (x - a - l / 2); }
  return m;
}
export function diagM(L, c, n = N) { const [A] = appuis(L, c), o = new Array(n + 1); for (let i = 0; i <= n; i++) o[i] = momentEn(L * i / n, A, c); return o; }
export function diagV(L, c, n = N) {
  const [A] = appuis(L, c), o = [];
  for (let i = 0; i <= n; i++) {
    const x = L * i / n; let v = A - c.u * x;
    for (const [P, a] of c.P) if (x > a) v -= P;
    for (const [p, a, b] of c.r) if (x > a) v -= p * (Math.min(x, b) - a);
    o.push(v);
  }
  return o;
}
export const maxi = t => t.reduce((a, b) => Math.max(a, b), -Infinity);

export function deformee(L, diag, s, Mcr, E) {             // flèche (mm) : courbures 7.4.3 (ζ, β = 0,5), retrait compris si s.k1 et s.k2 existent, puis double intégration
  const dx = L / N, k1 = s.k1 || 0, k2 = s.k2 || 0, k = diag.map(m => { const z = m > Mcr ? 1 - 0.5 * (Mcr / m) ** 2 : 0; return (z * m / s.I2 + (1 - z) * m / s.I1) / (E * 1000) + z * k2 + (1 - z) * k1; });
  const g = [0], d = [0];
  for (let i = 1; i <= N; i++) { g.push(g[i - 1] + k[i] * i * dx * dx); d.push(d[i - 1] + k[N - i] * i * dx * dx); }
  return k.map((ki, i) => ((L - i * dx) / L * g[i] + i * dx / L * (d[N - i] - ki * (N - i) * dx * dx)) * 1000);
}

// Les deux flèches d'une poutre isostatique : cas de longue durée, charge permanente g, section s, moment de fissuration Mcr, module E
export function fleches(L, cas, g, s, Mcr, E) {
  const w = deformee(L, diagM(L, cas), s, Mcr, E), w0 = deformee(L, diagM(L, { u: g, P: [], r: [] }), s, Mcr, E);
  return { w, w0, max: maxi(w), vide: maxi(w0), ajout: maxi(w.map((x, i) => x - w0[i])), l250: L * 4, l500: L * 2 };
}
export const pire = V => V.reduce((a, b) => b.taux > a.taux ? b : a);
// Plus grand multiplicateur k pour lequel verif(k) garde tous ses taux sous 1 : { val, cause (identifiant de la vérification) }
export function cherche(verif, tours = 24) {
  if (pire(verif(0)).taux > 1) return { val: 0, cause: pire(verif(0)).id };
  let lo = 0, hi = 1; while (pire(verif(hi)).taux < 1 && hi < 20000) hi *= 2;
  for (let i = 0; i < tours; i++) { const m = (lo + hi) / 2; pire(verif(m)).taux <= 1 ? lo = m : hi = m; }
  return { val: lo, cause: pire(verif(hi)).id };
}

// Appuis continus : le moment repris par les chapeaux soulage la travée (théorème statique). Plafond : la moitié du moment isostatique. g, d : 1 si la pièce continue à gauche, à droite
export function reprise(M, MRa, g, d, part = .5) {
  const m = Math.min(MRa, part * maxi(M)), n = M.length - 1;
  return { m, M: m > 0 && (g || d) ? M.map((v, i) => v - m * (g * (1 - i / n) + d * i / n)) : M };
}
// Ancrage des barres du bas sur un appui simple (8.4.3, 8.4.4 et 9.2.1.4) : na barres de diamètre phi (m), longueur disponible la (m)
export function ancrage(VEd, T, na, phi, la, fck, fyd, crosse) {
  const cot = Math.min(2.5, Math.max(1, 2.5 * VEd / T.VRds)), F = VEd * cot / 2, fbd = 2.25 * .7 * .3 * fck ** (2 / 3) / GC * (phi > .032 ? (132 - phi * 1000) / 100 : 1), sig = F / (na * Math.PI * phi ** 2 / 4) / 1000;
  const brut = phi / 4 * sig / fbd, lmin = Math.max(.3 * phi / 4 * fyd / fbd, 10 * phi, .1), lbd = Math.max((crosse ? .7 : 1) * brut, lmin);
  return { cot, F, fbd, sig, lbd, lmin, taux: Math.max(lbd / la, sig / fyd) };
}
export const reste = (o, r) => r > 0 && r < o ? r : o;                 // diamètre qui reste (mm) ; 0 : pas de rouille
