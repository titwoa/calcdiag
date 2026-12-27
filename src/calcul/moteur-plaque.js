// moteur-plaque.js — plaque rectangulaire posée sur ses quatre côtés (séries de Navier, coefficient de Poisson nul : béton fissuré). Contrôlée par différences finies dans controle_plancher.py.
const M = 45, PI = Math.PI;                                    // termes de la série, dans chaque sens
// rects : [[p (kN/m²), x1, x2, y1, y2]] ; xs, ys : points. Renvoie w·EI, mx, my, mxy (kN·m³ et kN·m/m) à chaque point [i][j]
// Les derniers résultats sont gardés : les doutes et la charge admissible redemandent les mêmes plaques (résultats à ne pas modifier)
const vus = new Map();
export function plaque(...a) { const c = JSON.stringify(a); let r = vus.get(c); if (!r) { if (vus.size > 800) vus.clear(); vus.set(c, r = series(...a)); } return r; }
function series(Lx, Ly, rects, xs, ys) {
  const bande = (L, a, b) => Array.from({ length: M }, (_, k) => { const m = k + 1; return (Math.cos(m * PI * a / L) - Math.cos(m * PI * b / L)) * 2 / (m * PI); });
  const R = rects.map(([p, a, b, c, d]) => [p, bande(Lx, Math.max(0, a), Math.min(Lx, b)), bande(Ly, Math.max(0, c), Math.min(Ly, d))]).filter(r => r[0]);
  const trig = (L, pts, f) => pts.map(x => Array.from({ length: M }, (_, k) => f((k + 1) * PI * x / L))), sx = trig(Lx, xs, Math.sin), cx = trig(Lx, xs, Math.cos), sy = trig(Ly, ys, Math.sin), cy = trig(Ly, ys, Math.cos);
  const o = { w: xs.map(() => ys.map(() => 0)), x: xs.map(() => ys.map(() => 0)), y: xs.map(() => ys.map(() => 0)), t: xs.map(() => ys.map(() => 0)) };
  for (let m = 0; m < M; m++) {
    const A = (m + 1) * PI / Lx, l = ys.map(() => [0, 0, 0, 0]);
    for (let n = 0; n < M; n++) {
      const B = (n + 1) * PI / Ly; let q = 0; for (const [p, a, b] of R) q += p * a[m] * b[n];
      const w = q / (A * A + B * B) ** 2;
      for (let j = 0; j < ys.length; j++) { const s = w * sy[j][n], z = l[j]; z[0] += s; z[1] += s * A * A; z[2] += s * B * B; z[3] += w * cy[j][n] * A * B; }
    }
    for (let i = 0; i < xs.length; i++) for (let j = 0; j < ys.length; j++) { const z = l[j], s = sx[i][m]; o.w[i][j] += z[0] * s; o.x[i][j] += z[1] * s; o.y[i][j] += z[2] * s; o.t[i][j] += z[3] * cx[i][m]; }
  }
  return o;
}
// Taux de flexion d'une nappe à deux sens (résistances Rx, Ry) sous mx, my et la torsion mxy : critère (Rx − mx)(Ry − my) ≥ mxy²
export const deuxSens = (mx, my, t, Rx, Ry) => { const a = mx / Rx, b = my / Ry; return (a + b + Math.sqrt((a - b) ** 2 + 4 * t * t / (Rx * Ry))) / 2; };
