"""explorateur.py — page HTML autonome : carte interactive des emplacements possibles d'une charge sur le dallage.

Les distances interdites (angles, bords) sont calculées ici par le programme du guide (calculs.distances_interdites),
pour des charges de 5 à 60 kN, et intégrées à la page ; la page ne fait qu'interpoler et dessiner.

    python travail/outils/explorateur.py   → livrables/Carte_joints.html
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import calculs as C  # noqa: E402

RACINE = Path(__file__).resolve().parents[1]
SORTIE = RACINE.parent / "livrables" / "Carte_joints.html"


def donnees():
    A = json.loads((RACINE / "guide_calcul_plancher" / "donnees" / "fil_rouge.json").read_text(encoding="utf-8"))["A"]
    K = A["carte"]
    table = []
    for q in range(5, 61):
        d = C.distances_interdites(float(q), A["H"], A["Deq"], A["s"], A["beton"]["sigma_lim"])
        table.append(dict(Q=q, centre=d["taux_centre"], angles=d["angles"], bords=d["bords"]))
    return dict(cal=K["calepinage"], tx=K["types_x"], ty=K["types_y"], Lsa=A["s"]["Lsa"], Lsb=A["s"]["Lsb"],
                H=A["H"], Deq=A["Deq"], slim=A["beton"]["sigma_lim"], forage=A["pire"], table=table)


PAGE = r"""<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Où poser une charge sur le dallage — carte des joints</title>
<style>
  :root { --texte:#1d1d1d; --discret:#666; --trait:#c9c9c9; --accent:#2e7d5b; --rouge:#b52a2a; --zone:#f6b2b2; --fond:#fafaf8; }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: "Atkinson Hyperlegible", "Segoe UI", system-ui, sans-serif; color: var(--texte); background: var(--fond); }
  main { max-width: 1180px; margin: 0 auto; padding: 24px 20px 40px; }
  h1 { font-family: Jost, "Segoe UI", sans-serif; font-weight: 600; font-size: 1.55rem; margin: 0 0 4px; }
  .sous { color: var(--discret); margin: 0 0 18px; font-size: .95rem; }
  .commandes { display: flex; flex-wrap: wrap; gap: 18px 28px; align-items: center; padding: 12px 16px; background: #fff;
               border: 1px solid var(--trait); border-radius: 6px; margin-bottom: 14px; }
  .commandes label { font-size: .95rem; display: flex; align-items: center; gap: 8px; }
  input[type=range] { width: 220px; accent-color: var(--accent); }
  input[type=checkbox] { width: 18px; height: 18px; accent-color: var(--accent); }
  .q { font-variant-numeric: tabular-nums; font-weight: 700; min-width: 4.2em; display: inline-block; }
  .carte { background: #fff; border: 1px solid var(--trait); border-radius: 6px; padding: 10px; }
  #plan { width: 100%; height: auto; display: block; cursor: crosshair; }
  .legende svg { flex: none; }
  .etat { margin-top: 12px; padding: 10px 14px; border-radius: 6px; background: #fff; border: 1px solid var(--trait); min-height: 3.2em; font-size: .95rem; }
  .etat b.ok { color: var(--accent); } .etat b.non { color: var(--rouge); }
  .legende { display: flex; flex-wrap: wrap; gap: 8px 22px; margin-top: 12px; font-size: .88rem; color: var(--discret); }
  .legende span { display: inline-flex; align-items: center; gap: 7px; }
  .tableau { margin-top: 18px; border-collapse: collapse; font-size: .9rem; background: #fff; }
  .tableau th, .tableau td { border-bottom: 1px solid #e6e6e6; padding: 5px 12px; text-align: right; font-variant-numeric: tabular-nums; }
  .tableau th:first-child, .tableau td:first-child { text-align: left; }
  .tableau thead th { font-size: .78rem; letter-spacing: .04em; text-transform: uppercase; color: var(--discret); }
  .note { color: var(--discret); font-size: .85rem; margin-top: 16px; line-height: 1.45; }
</style>
</head>
<body>
<main>
  <h1>Où poser une charge sur le dallage</h1>
  <p class="sous">Dallage de <span id="dim"></span>, joints selon le DTU 13.3 (2005), article 5.6. Fil rouge du guide : forage <span id="forage"></span>, H = <span id="H"></span> m, D<sub>eq</sub> = <span id="Deq"></span> m.</p>

  <div class="commandes">
    <label for="q">Charge d'un pied <input id="q" type="range" min="5" max="60" step="1" value="30"> <span class="q" id="qv"></span></label>
    <label><input id="ca" type="checkbox"> Arrêts de coulage conjugués (goujons, clavetage)</label>
    <label><input id="cr" type="checkbox" checked> Joints sciés conjugués (treillis continu)</label>
  </div>

  <div class="carte"><svg id="plan" role="img" aria-label="Plan du dallage avec les zones où l'axe d'un pied est interdit"></svg></div>
  <div class="etat" id="etat" aria-live="polite">Survolez le plan : la page indique si l'axe d'un pied peut se trouver à cet endroit.</div>

  <div class="legende">
    <span><svg width="26" height="12"><rect width="26" height="12" fill="var(--zone)"/></svg>axe du pied interdit</span>
    <span><svg width="30" height="12"><line x1="0" y1="6" x2="30" y2="6" stroke="#1d1d1d" stroke-width="3"/></svg>arrêt de coulage</span>
    <span><svg width="30" height="12"><line x1="0" y1="6" x2="30" y2="6" stroke="#555" stroke-width="1.2" stroke-dasharray="5 3"/></svg>joint de retrait scié</span>
    <span><svg width="30" height="12"><line x1="0" y1="6" x2="30" y2="6" stroke="#1d1d1d" stroke-width="1.5"/></svg>bord, joint d'isolement (non conjugué)</span>
  </div>

  <table class="tableau" aria-label="Distances interdites pour la charge choisie">
    <thead><tr><th>Position</th><th style="text-transform:none">ω</th><th>Distance interdite</th></tr></thead>
    <tbody id="tab"></tbody>
  </table>

  <p class="note">Distances calculées par le programme du guide (DTU 13.3, annexe C : charges d'angle et de bord, C.3.2.2 et C.3.2.3), pour une platine dont l'axe est à la distance indiquée du joint ou du sommet de l'angle, et pour une seule charge à la fois : plusieurs pieds proches se cumulent et demandent le calcul complet du guide. Un taux au centre supérieur à 1 interdit tout le dallage. Hypothèses et limites : voir le guide, partie 3.</p>
</main>
<script>
const D = __DONNEES__;
const $ = id => document.getElementById(id);
const fr = (v, d = 2) => v.toLocaleString("fr-FR", { minimumFractionDigits: d, maximumFractionDigits: d });
$("dim").textContent = `${fr(D.cal.X, 0)} m × ${fr(D.cal.Y, 0)} m`;
$("forage").textContent = D.forage; $("H").textContent = fr(D.H, 3); $("Deq").textContent = fr(D.Deq, 2);

const PX = 30, M = 24;                      // pixels par mètre, marge
const W = D.cal.X * PX + 2 * M, Hh = D.cal.Y * PX + 2 * M;
const svg = $("plan");
svg.setAttribute("viewBox", `0 0 ${W} ${Hh}`);
const xs = [...Array(D.cal.nx + 1).keys()].map(i => i * D.cal.px);
const ys = [...Array(D.cal.ny + 1).keys()].map(j => j * D.cal.py);
const X = x => M + x * PX, Y = y => M + (D.cal.Y - y) * PX;

function distances(q) {                     // interpolation linéaire dans la table du programme
  const t = D.table, i = Math.max(0, Math.min(t.length - 2, Math.floor(q - t[0].Q)));
  const a = t[i], b = t[i + 1], u = (q - a.Q) / (b.Q - a.Q);
  const mix = (o1, o2) => Object.fromEntries(Object.keys(o1).map(k => [k, o1[k] + u * (o2[k] - o1[k])]));
  return { centre: a.centre + u * (b.centre - a.centre), angles: mix(a.angles, b.angles), bords: mix(a.bords, b.bords) };
}
function conj(type) { return type === "R" ? $("cr").checked : type === "A" ? $("ca").checked : false; }
function cleAngle(v, h) { const n = (+v) + (+h) + (+(v && h)); return { 3: "3 angles", 2: "2 angles", 1: "1 angle", 0: "aucun" }[n]; }
const OMEGA = { "3 angles": "0,5", "2 angles": "0,3", "1 angle": "0,15", "aucun": "0" };

function el(nom, att) { const e = document.createElementNS("http://www.w3.org/2000/svg", nom); for (const k in att) e.setAttribute(k, att[k]); return e; }

function dessiner() {
  const q = +$("q").value; $("qv").textContent = `${q} kN`;
  const d = distances(q);
  svg.replaceChildren();
  svg.append(el("rect", { x: X(0), y: Y(D.cal.Y), width: D.cal.X * PX, height: D.cal.Y * PX, fill: d.centre > 1 ? "var(--zone)" : "#fff" }));
  const g = el("g", { fill: "var(--zone)" }); svg.append(g);
  if (d.centre <= 1) {
    for (let i = 0; i < D.cal.nx; i++) for (let j = 0; j < D.cal.ny; j++) {
      const xa = xs[i], xb = xs[i + 1], ya = ys[j], yb = ys[j + 1];
      const bandes = [[D.tx[i], (w) => [xa, ya, w, yb - ya]], [D.tx[i + 1], (w) => [xb - w, ya, w, yb - ya]],
                      [D.ty[j], (w) => [xa, ya, xb - xa, w]], [D.ty[j + 1], (w) => [xa, yb - w, xb - xa, w]]];
      for (const [t, f] of bandes) {
        const w = d.bords[conj(t) ? "conjugué" : "non conjugué"];
        if (w > 1e-4) { const [x, y, l, h] = f(w); g.append(el("rect", { x: X(x), y: Y(y + h), width: l * PX, height: h * PX })); }
      }
      for (const [cx, cy, sx, sy, kv, kh] of [[xa, ya, 1, 1, i, j], [xb, ya, -1, 1, i + 1, j], [xa, yb, 1, -1, i, j + 1], [xb, yb, -1, -1, i + 1, j + 1]]) {
        const r = d.angles[cleAngle(conj(D.tx[kv]), conj(D.ty[kh]))];
        if (r > 1e-4) {
          const p0 = [X(cx), Y(cy)], p1 = [X(cx + sx * r), Y(cy)], p2 = [X(cx), Y(cy + sy * r)];
          const balayage = (sx * sy > 0) ? 0 : 1;
          g.append(el("path", { d: `M${p0} L${p1} A${r * PX},${r * PX} 0 0 ${balayage} ${p2} Z` }));
        }
      }
    }
  }
  const traits = el("g", {}); svg.append(traits);
  const style = t => t === "A" ? { stroke: "#1d1d1d", "stroke-width": 3 } : t === "R" ? { stroke: "#555", "stroke-width": 1.2, "stroke-dasharray": "5 3" } : { stroke: "#1d1d1d", "stroke-width": 1.5 };
  xs.forEach((x, i) => traits.append(el("line", { x1: X(x), y1: Y(0), x2: X(x), y2: Y(D.cal.Y), ...style(D.tx[i]) })));
  ys.forEach((y, j) => traits.append(el("line", { x1: X(0), y1: Y(y), x2: X(D.cal.X), y2: Y(y), ...style(D.ty[j]) })));
  const cotes = el("g", { "font-size": 11, fill: "#666", "text-anchor": "middle" }); svg.append(cotes);
  const t1 = el("text", { x: X(D.cal.X / 2), y: Hh - 6 }); t1.textContent = `X = ${fr(D.cal.X, 0)} m ; panneaux de ${fr(D.cal.px)} × ${fr(D.cal.py)} m`; cotes.append(t1);
  const t2 = el("text", { x: 12, y: Y(D.cal.Y / 2), transform: `rotate(-90 12 ${Y(D.cal.Y / 2)})` }); t2.textContent = `Y = ${fr(D.cal.Y, 0)} m`; cotes.append(t2);
  const curseur = el("circle", { id: "curseur", r: 4, fill: "none", stroke: "#1d1d1d", "stroke-width": 1.5, visibility: "hidden" }); svg.append(curseur);

  const lignes = [["Centre d'un panneau (taux)", "", fr(d.centre, 2)]];
  for (const k of ["3 angles", "2 angles", "1 angle", "aucun"]) lignes.push([`Angle, ${k === "aucun" ? "aucun angle conjugué" : k + " conjugué" + (k === "1 angle" ? "" : "s")}`, OMEGA[k], d.angles[k] > 1e-4 ? `${fr(d.angles[k] * 100, 0)} cm` : "—"]);
  lignes.push(["Bord d'un joint conjugué", "0,5", d.bords["conjugué"] > 1e-4 ? `${fr(d.bords["conjugué"] * 100, 0)} cm` : "—"]);
  lignes.push(["Bord non conjugué (arrêt lisse, mur)", "0", d.bords["non conjugué"] > 1e-4 ? `${fr(d.bords["non conjugué"] * 100, 0)} cm` : "—"]);
  $("tab").replaceChildren(...lignes.map(l => { const tr = document.createElement("tr"); l.forEach(c => { const td = document.createElement("td"); td.textContent = c; tr.append(td); }); return tr; }));
  return d;
}

let dCourant = dessiner();
for (const id of ["q", "ca", "cr"]) $(id).addEventListener("input", () => { dCourant = dessiner(); });

svg.addEventListener("mousemove", ev => {
  const pt = svg.createSVGPoint(); pt.x = ev.clientX; pt.y = ev.clientY;
  const p = pt.matrixTransform(svg.getScreenCTM().inverse());
  const x = (p.x - M) / PX, y = D.cal.Y - (p.y - M) / PX;
  const c = $("curseur");
  if (x < 0 || y < 0 || x > D.cal.X || y > D.cal.Y) { c.setAttribute("visibility", "hidden"); return; }
  c.setAttribute("cx", p.x); c.setAttribute("cy", p.y); c.setAttribute("visibility", "visible");
  const d = dCourant;
  const i = Math.min(D.cal.nx - 1, Math.floor(x / D.cal.px)), j = Math.min(D.cal.ny - 1, Math.floor(y / D.cal.py));
  const dx = [x - xs[i], xs[i + 1] - x], dy = [y - ys[j], ys[j + 1] - y];
  const tvx = [D.tx[i], D.tx[i + 1]], thy = [D.ty[j], D.ty[j + 1]];
  let raison = null;
  if (d.centre > 1) raison = `taux ${fr(d.centre)} même au centre d'un panneau`;
  for (let a = 0; a < 2 && !raison; a++) for (let b = 0; b < 2 && !raison; b++) {
    const k = cleAngle(conj(tvx[a]), conj(thy[b])), r = d.angles[k];
    if (Math.hypot(dx[a], dy[b]) < r) raison = `angle (${k === "aucun" ? "aucun angle conjugué" : k + " conjugué" + (k === "1 angle" ? "" : "s")}) : ${fr(Math.hypot(dx[a], dy[b]) * 100, 0)} cm du sommet, ${fr(r * 100, 0)} cm exigés`;
  }
  const bords = [[dx[0], tvx[0]], [dx[1], tvx[1]], [dy[0], thy[0]], [dy[1], thy[1]]];
  for (const [dist, t] of bords) {
    if (raison) break;
    const w = d.bords[conj(t) ? "conjugué" : "non conjugué"];
    if (dist < w) raison = `bord ${t === "A" ? "d'un arrêt de coulage" : t === "R" ? "d'un joint scié" : "du dallage"}${conj(t) ? " conjugué" : " non conjugué"} : ${fr(dist * 100, 0)} cm, ${fr(w * 100, 0)} cm exigés`;
  }
  $("etat").innerHTML = `x = ${fr(x)} m, y = ${fr(y)} m : ` + (raison ? `<b class="non">interdit</b> — ${raison}.` : `<b class="ok">possible</b> pour un pied isolé de ${$("q").value} kN.`);
});
svg.addEventListener("mouseleave", () => $("curseur").setAttribute("visibility", "hidden"));
</script>
</body>
</html>
"""


def main():
    SORTIE.parent.mkdir(exist_ok=True)
    SORTIE.write_text(PAGE.replace("__DONNEES__", json.dumps(donnees(), ensure_ascii=False)), encoding="utf-8")
    print("écrit", SORTIE.relative_to(RACINE.parent))


if __name__ == "__main__":
    main()
