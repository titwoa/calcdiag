"""tableaux.py — les deux tableaux de bord de la note : un parc, et un seul pont.

Lit donnees/parc.csv (calculs.py), donnees/resultats_capteurs.json et donnees/ouvrage_tableau.json (capteurs.py).
Écrit tableaux/parc.html, tableaux/ouvrage.html et leurs captures images/tableau_*.png, par Edge sans fenêtre.
Présentation reprise d'un tableau de bord de l'auteur ; noms, carte et chiffres sont imaginaires.
"""
import csv
import json
import shutil
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from html import escape
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops

ICI = Path(__file__).resolve().parents[1]
EDGE = shutil.which("msedge") or "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
LARGEUR = 940
E = json.loads((ICI / "donnees/exemple.json").read_text(encoding="utf-8"))
R = json.loads((ICI / "donnees/resultats_capteurs.json").read_text(encoding="utf-8"))
O = json.loads((ICI / "donnees/ouvrage_tableau.json").read_text(encoding="utf-8"))
OK, VEILLE, PROG, CRIT, BLEU = "#109c4e", "#c9b100", "#e07800", "#d03b3b", "#1a5276"
fr = lambda v, d=0: f"{v:,.{d}f}".replace(",", "\u202f").replace(".", ",").replace("-", "−")

STYLE = """:root{--page:#f5f5f2;--surface:#fcfcfb;--ink:#0b0b0b;--ink2:#45443f;--muted:#65635d;--grid:#e1e0d9;--trait:rgba(11,11,11,.14);--ok:#109c4e;--veille:#c9b100;--prog:#e07800;--crit:#d03b3b;--bleu:#1a5276}
*{box-sizing:border-box}body{margin:0;background:var(--page);color:var(--ink);font:15px/1.45 "Segoe UI",Roboto,Arial,sans-serif}.enveloppe{width:940px;padding:16px 20px 20px}
.bandeau{display:flex;align-items:center;gap:14px;padding-bottom:10px;margin-bottom:12px;border-bottom:3px solid var(--bleu)}.nom{font-size:18px;font-weight:660;line-height:1.2}.service{font-size:14px;color:var(--ink2)}.horodate{margin-left:auto;text-align:right;font-size:13px;color:var(--muted)}
.simule{padding:7px 12px;border-radius:6px;background:#fdf3e2;border:1px solid #e8c98a;color:#6b4800;font-size:13.5px}h2{font-size:17px;margin:0 0 2px;font-weight:650}.chapeau{color:var(--ink2);font-size:14px;margin:0 0 10px}section{margin-top:20px}
.bloc{background:var(--surface);border:1px solid var(--trait);border-radius:9px;padding:12px 14px;margin-top:10px}.tuiles{display:grid;gap:10px;grid-template-columns:repeat(var(--n,5),1fr)}
.tuile{background:#f1f5f8;border:1px solid var(--trait);border-radius:8px;padding:9px 11px;border-left:4px solid var(--bleu)}.lab{font-size:13px;color:var(--ink2);line-height:1.3;min-height:2.6em}.val{font-size:26px;font-weight:660;letter-spacing:-.5px;line-height:1.3}.sub{font-size:13px;color:var(--ink2);line-height:1.3}
.ok{border-left-color:var(--ok);background:#eff6ef}.veille{border-left-color:var(--veille);background:#fbf8e4}.prog{border-left-color:var(--prog);background:#fdf3e6}.crit{border-left-color:var(--crit);background:#fbebe9}.crit .val{color:#a32320}.prog .val{color:#8a4a00}
table{width:100%;border-collapse:collapse;font-size:14px}th{text-align:left;font-weight:620;color:var(--ink2);border-bottom:1px solid #c9c7bd;padding:4px 7px}td{padding:4px 7px;border-bottom:1px solid #eceae4;vertical-align:middle}td.n,th.n{text-align:right;font-variant-numeric:tabular-nums}
.p{display:inline-block;width:11px;height:11px;border-radius:50%;margin-right:6px}.etiq{display:inline-block;padding:0 7px;border-radius:4px;font-size:13px;font-weight:650;color:#fff}.barre{display:grid;grid-template-columns:170px 1fr 92px;gap:9px;align-items:center;font-size:14px;margin:4px 0}.piste{background:#eceae4;border-radius:3px;height:15px;overflow:hidden}.piste i{display:block;height:100%;border-radius:3px}.barre b{text-align:right;font-weight:400;color:var(--ink2)}
.deux{display:grid;grid-template-columns:1fr 1fr;gap:14px}.legende{display:flex;flex-wrap:wrap;gap:4px 18px;font-size:13.5px;color:var(--ink2);margin-top:6px}.encadre{border-left:4px solid var(--crit);background:#fbebe9;padding:9px 13px;border-radius:0 6px 6px 0;font-size:14.5px;margin-top:10px}.encadre ol{margin:4px 0 0;padding-left:20px}svg text{font-family:"Segoe UI",Roboto,Arial,sans-serif}"""


def page(titre, service, date, corps, simule):
    return f"""<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>{escape(titre)}</title><style>{STYLE}</style></head><body><div class="enveloppe">
<div class="bandeau"><svg width="40" height="40" viewBox="0 0 40 40"><rect width="40" height="40" rx="7" fill="{BLEU}"/><path d="M5 27h30M8 27a6 6 0 0 1 12 0M20 27a6 6 0 0 1 12 0M5 16h30" fill="none" stroke="#fff" stroke-width="2.4"/></svg><div><div class="nom">{titre}</div><div class="service">{service}</div></div><div class="horodate">{date}</div></div>
{f'<div class="simule"><b>Simulation.</b> {simule}</div>' if simule else ''}{corps}</div></body></html>"""


def tuile(lab, val, sub, genre=""):
    return f'<div class="tuile {genre}"><div class="lab">{lab}</div><div class="val">{val}</div><div class="sub">{sub}</div></div>'


def tuiles(*l):
    return f'<div class="tuiles" style="--n:{len(l)}">{"".join(l)}</div>'


# ---- Un parc ----------------------------------------------------------------------------------------------------------------
P = [{k: float(v) if k != "classe" else v for k, v in l.items()} for l in csv.DictReader((ICI / "donnees/parc.csv").open(encoding="utf-8"), delimiter=";")]
N = len(P); compte = lambda f: sum(bool(f(p)) for p in P); pct = lambda n: f"{fr(100 * n / N, 1)} % du parc"
teinte = lambda g: CRIT if g >= 36 else PROG if g >= 24 else VEILLE if g >= 12 else OK
COUL = {"1": "#2a9134", "2": "#7cb518", "2E": "#f0b400", "3": "#e07800", "3U": "#c1272d"}; MOTS = {"1": "bon état", "2": "entretien courant", "2E": "entretien urgent", "3": "réparation", "3U": "réparation urgente"}
n3, n3u = compte(lambda p: p["classe"] in ("3", "3U")), compte(lambda p: p["classe"] == "3U")
s1 = '<section><h2>1 · L\'état du parc aujourd\'hui</h2><p class="chapeau">Ce que la base sait dire d\'elle-même.</p>' + tuiles(tuile("Ponts recensés", fr(N), "réseau imaginaire"), tuile("Cotés 3 ou 3U", fr(n3), pct(n3), "prog"), tuile("Dont 3U", fr(n3u), "réparation urgente", "crit"), tuile("Priorité 36 et plus", fr(compte(lambda p: p["gpc"] >= 36)), "action immédiate", "crit"), tuile("Désordres graves attendus", fr(sum(p["irp"] for p in P)), "en un an, somme des IRP", "prog"))
s1 += '<div class="bloc"><h2>Répartition par classe IQOA</h2>' + "".join(f'<div class="barre"><span>{c}, {MOTS[c]}</span><span class="piste"><i style="width:{100 * n / N * 2}%;background:{COUL[c]}"></i></span><b>{n} · {fr(100 * n / N, 1)} %</b></div>' for c in COUL for n in [compte(lambda p: p["classe"] == c)]) + "</div></section>"
s2 = '<section><h2>2 · Ce dont personne ne parle</h2><p class="chapeau">Un parc oublie moins les ponts mal jugés que les ponts dont personne n\'a parlé.</p>' + tuiles(tuile("Cotes de plus de trois ans", fr(compte(lambda p: p["retard"])), pct(compte(lambda p: p["retard"])), "prog"), tuile("Évolution inconnue", fr(compte(lambda p: p["inconnue"])), "stable ou non ? personne ne sait", "prog"), tuile("Les deux à la fois", fr(compte(lambda p: p["retard"] and p["inconnue"])), "à visiter d'abord", "crit"), tuile("Bien cotés, mais en rivière", fr(compte(lambda p: p["riviere"] and p["classe"] in ("1", "2", "2E"))), "la crue ne se voit pas dans la cote", "veille"), tuile("Desserte vitale", fr(compte(lambda p: p["enjeu"] == 4)), "aucun détour", "")) + "</section>"

g = np.random.default_rng(12); W, H = 880, 400; contour = [(W / 2 + (W / 2 - 12) * r * np.cos(a), H / 2 + (H / 2 - 10) * r * np.sin(a)) for a, r in zip(np.linspace(0, 2 * np.pi, 40, endpoint=False), np.clip(1 - np.abs(np.convolve(np.concatenate([g.normal(0, .12, 40)] * 3), np.ones(4) / 4, "same")[40:80]) * 1.6, .72, 1))]
dedans = lambda x, y: sum(((y1 > y) != (y2 > y)) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1 for (x1, y1), (x2, y2) in zip(contour, contour[1:] + contour[:1])) % 2
routes = []
while len(routes) < 26:
    x, y, a = g.uniform(60, W - 60), g.uniform(50, H - 50), g.uniform(0, 2 * np.pi); l = []
    for _ in range(int(g.integers(35, 80))):
        if not dedans(x, y): break
        l.append((x, y)); a += g.normal(0, .16); x += 7 * np.cos(a); y += 7 * np.sin(a)
    if len(l) > 20: routes.append(l)
longs = np.array([len(l) for l in routes], float); places = []
for i in range(N):
    l = routes[g.choice(len(routes), p=longs / longs.sum())]; u = g.uniform(0, len(l) - 1.01); k = int(u); (x1, y1), (x2, y2) = l[k], l[k + 1]; places.append((x1 + (u - k) * (x2 - x1), y1 + (u - k) * (y2 - y1)))
ordre = sorted(range(N), key=lambda i: P[i]["gpc"]); equipes = g.choice(N, C := E["reseau"]["parc_equipe"]["ponts"], replace=False)
carte = f'<svg viewBox="0 0 {W} {H}" width="100%"><polygon points="{" ".join(f"{x:.0f},{y:.0f}" for x, y in contour)}" fill="#eef1ef" stroke="#a9b1ad"/>' + "".join(f'<polyline points="{" ".join(f"{x:.0f},{y:.0f}" for x, y in l)}" fill="none" stroke="#c7cfcb" stroke-width="2.5"/>' for l in routes) + "".join(f'<circle cx="{places[i][0]:.1f}" cy="{places[i][1]:.1f}" r="{4.6 if P[i]["gpc"] >= 24 else 3.2}" fill="{teinte(P[i]["gpc"])}" stroke="#fff" stroke-width=".6"/>' for i in ordre) + "".join(f'<circle cx="{places[i][0]:.1f}" cy="{places[i][1]:.1f}" r="7.5" fill="none" stroke="{BLEU}" stroke-width="1.8"/>' for i in equipes) + "</svg>"
cles = lambda *l: '<div class="legende">' + "".join(f'<span><i class="p" style="background:{c}"></i>{t}</span>' for c, t in l) + f'<span><i class="p" style="border:2px solid {BLEU}"></i>pont équipé de capteurs</span></div>'
s3 = f'<section><h2>3 · Où ?</h2><p class="chapeau">Chaque pont est un point, sur une carte inventée.</p><div class="bloc">{carte}{cles((CRIT, "action immédiate (36 et plus)"), (PROG, "à programmer (24 à 35)"), (VEILLE, "surveillance rapprochée (12 à 23)"), (OK, "entretien courant"))}</div></section>'

seuils = E["parc"]["seuil_enjeu"]; tri = sorted(range(N), key=lambda i: -P[i]["irp"] / seuils[int(P[i]["enjeu"]) - 1])[:7]; ENJEU = {1: "détour court", 2: "détour long", 3: "desserte unique", 4: "desserte vitale"}
s4 = '<section><h2>4 · Qui d\'abord ?</h2><p class="chapeau">Tri par risque (IRP) divisé par le seuil fixé selon l\'enjeu.</p><div class="bloc"><table><tr><th class="n">Rang</th><th>Pont</th><th>IQOA</th><th class="n">Risque à un an</th><th class="n">Seuil</th><th>Enjeu</th><th>Rivière</th><th>Cote</th></tr>' + "".join(f'<tr><td class="n"><b>{r}</b></td><td>Pont {i + 1:04d}</td><td><span class="etiq" style="background:{COUL[P[i]["classe"]]}">{P[i]["classe"]}</span></td><td class="n">{fr(100 * P[i]["irp"], 1)} %</td><td class="n">{fr(100 * seuils[int(P[i]["enjeu"]) - 1], 1)} %</td><td>{ENJEU[int(P[i]["enjeu"])]}</td><td>{"oui" if P[i]["riviere"] else "non"}</td><td>{"plus de 3 ans" if P[i]["retard"] else "à jour"}</td></tr>' for r, i in enumerate(tri, 1)) + "</table></div></section>"

L = R["parc"]["liste"]; DIRE = {"vitesse de la dérive": lambda l: (f'La fissure avance de {fr(l["valeur"], 2)} mm par an, contre {fr(l["mediane"], 2)} ailleurs', "Visite, puis pronostic"), "réponse à la température": lambda l: (f'Elle réagit {fr(100 * abs(l["valeur"] - 1))} % de {"moins" if l["valeur"] < 1 else "plus"} à la température que l\'an passé', "Appui ou joint bloqué ? Visite" if abs(l["valeur"] - 1) > .4 else "Relire dans un mois"), "plus grand saut en 7 jours": lambda l: (f'Saut de {fr(l["valeur"], 2)} mm en sept jours, contre {fr(l["mediane"], 2)} ailleurs', "Visite sous 48 heures" if l["valeur"] > .3 else "Contrôler le capteur"), "bruit du capteur": lambda l: ("Mesure bien plus agitée qu'ailleurs", "Contrôler le capteur")}
def ligne(r, l):
    quoi, faire = DIRE[l["quoi"]](l); c = CRIT if "48" in faire else PROG if "Visite" in faire else VEILLE
    return f'<tr><td class="n"><b>{r}</b></td><td>Pont {int(equipes[l["pont"] - 1]) + 1:04d}</td><td class="n">{fr(l["note"], 2)}</td><td>{quoi}</td><td><i class="p" style="background:{c}"></i>{faire}</td></tr>'
niveaux = [DIRE[l["quoi"]](l)[1] for l in L]; visites = sum("isite" in x for x in niveaux); capteurs = sum("capteur" in x for x in niveaux)
s5 = f'<section><h2>5 · Ce que disent les capteurs</h2><p class="chapeau">{C} ponts équipés d\'un fissuromètre et d\'une sonde de température. Chaque pont est comparé aux autres.</p>' + tuiles(tuile("Ponts équipés", fr(C), f"soit {fr(C * 2 * 24 * 365)} mesures par an"), tuile("Comme les autres", fr(C - len(L)), "rien à lire", "ok"), tuile("À relire", fr(len(L)), "les plus inhabituels", "veille"), tuile("Visites à faire", fr(visites), "l'ouvrage est peut-être en cause", "crit"), tuile("Capteurs à contrôler", fr(capteurs), "la mesure est peut-être en cause", "prog")) + '<div class="bloc"><h2>Les plus inhabituels</h2><table><tr><th class="n">Rang</th><th>Pont</th><th class="n">Note</th><th>Ce qui sort de l\'ordinaire</th><th>Conduite à tenir</th></tr>' + "".join(ligne(r, l) for r, l in enumerate(L, 1)) + "</table></div></section>"
service, date = "Service ouvrages d'art · réseau imaginaire", "Situation au<br><b>31/12/2026</b>"; sim = "Aucun pont montré ici n'existe : ni la carte, ni les numéros, ni les chiffres."

# ---- Un seul pont -----------------------------------------------------------------------------------------------------------
t, noms = O["jour"], O["noms"]; note, seuil = O["ellipse"][-1], O["seuil"]; z = np.array(O["z"]); sig = dict(zip(noms, O["sigma"])); forts = sorted(noms, key=lambda k: -abs(sig[k]))[:4]
def etat(k): return CRIT if abs(sig[k]) >= O["seuil_un"] else PROG if abs(sig[k]) >= 2 else OK
POS = {"F1": (92, 118), "F2": (262, 88), "F3": (365, 62), "F4": (452, 172), "I1": (430, 122), "I2": (58, 88), "T1": (440, 222), "T2": (62, 212)}
def pastille(k):
    x, y = POS[k]; return f'<circle cx="{x}" cy="{y}" r="15" fill="{etat(k)}" stroke="#fff" stroke-width="2"/><text x="{x}" y="{y + 5}" text-anchor="middle" font-size="13.5" font-weight="700" fill="#fff">{k}</text>'
dessin = f'''<svg viewBox="0 0 880 262" width="100%"><rect x="110" y="196" width="660" height="34" fill="#cfe3ec"/><path d="M0 230h880v32H0z" fill="#d9d2c2"/><path d="M20 46H860V230H790A155 118 0 0 0 480 230H405A150 118 0 0 0 105 230H20Z" fill="#e4dccb" stroke="#8c8371" stroke-width="2"/><path d="M8 34H872V50H8Z" fill="#77746b"/><path d="M400 230h85v18h-85z" fill="#b9ae98" stroke="#8c8371"/><text x="600" y="222" font-size="14" fill="#1a5276">Eau : {fr(O["eau"], 1)} m</text><text x="600" y="26" font-size="14" fill="#45443f">Air : {fr(O["temp"], 0)} °C</text>{"".join(map(pastille, noms))}</svg>'''
def trace(k):
    v = z[:, noms.index(k)]; w, h = 330, 36; y = lambda a: h / 2 - a * h / 13; x = lambda i: i * w / (len(v) - 1); c = O["crue"] - O["debut"]
    return f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}"><rect y="{y(2):.1f}" width="{w}" height="{y(-2) - y(2):.1f}" fill="#e3edf2"/><path d="M{x(c):.1f} 0V{h}" stroke="{PROG}" stroke-dasharray="3 2"/><polyline points="{" ".join(f"{x(i):.1f},{y(a):.1f}" for i, a in enumerate(v))}" fill="none" stroke="{BLEU}" stroke-width="1.5"/></svg>'
unites = {k: v[1] for k, v in O["effets"].items()}; tab = "".join(f'<tr><td><i class="p" style="background:{etat(k)}"></i><b>{k}</b></td><td>{O["effets"][k][0]}</td><td>{trace(k)}</td><td class="n">{fr(sig[k], 1)} σ</td><td class="n">{fr(O["saut"][i], 2)} {unites[k]}</td><td class="n">{fr(100 * O["part_danger"][i])} %</td></tr>' for i, k in enumerate(noms))
def courbe():
    v = O["ellipse"]; w, h, m = 850, 170, 28; y = lambda a: h - 22 - a * (h - 44) / (max(v) * 1.08); x = lambda i: m + i * (w - m - 6) / t; A, B = O["app"], O["app"] + O["reg"]
    zones = "".join(f'<rect x="{x(a):.0f}" y="18" width="{x(b) - x(a):.0f}" height="{h - 40}" fill="{c}"/><text x="{(x(a) + x(b)) / 2:.0f}" y="12" text-anchor="middle" font-size="13.5" fill="#45443f">{n}</text>' for a, b, c, n in ((0, A, "#e3edf2", "apprendre : 12 mois"), (A, B, "#fbeed6", "régler : 6 mois"), (B, t, "#f3f2ee", "surveiller")))
    pts = "".join(f'<circle cx="{x(j):.1f}" cy="{y(v[j]):.1f}" r="3" fill="{CRIT}"/>' for j in O["alarmes"] if j >= B); f = O["fige"]
    return f'<svg viewBox="0 0 {w} {h}" width="100%">{zones}<polyline points="{" ".join(f"{x(i):.1f},{y(a):.1f}" for i, a in enumerate(v))}" fill="none" stroke="{BLEU}" stroke-width="1.2"/><path d="M{m} {y(seuil):.1f}H{w - 6}" stroke="#0b0b0b" stroke-dasharray="5 4"/><text x="{m + 6}" y="{y(seuil) - 5:.0f}" font-size="13.5">seuil : {fr(seuil, 1)}</text>{pts}<text x="{x(0):.0f}" y="{h - 5}" font-size="13" fill="#65635d">pose</text><text x="{x(t):.0f}" y="{h - 5}" font-size="13" text-anchor="end" fill="#65635d">aujourd\'hui, jour {t}</text></svg>'
premiere = next(j for j in O["alarmes"] if j >= O["crue"]); u1 = tuiles(tuile("Note d'ensemble", fr(note, 1), f"seuil {fr(seuil, 1)}, appris", "crit" if note > seuil else "veille"), tuile("Capteurs hors de leur seuil", f'{sum(abs(v) >= O["seuil_un"] for v in sig.values())} sur 8', f'le pire est à {fr(max(map(abs, sig.values())), 1)} σ, pour {fr(O["seuil_un"], 1)}', "ok"), tuile("Capteurs en service", "10 sur 10", f'{O["fige"]["capteur"]} remplacé au jour {O["fige"]["jour"] + O["fige"]["jours"]}', "ok"), tuile("Part du seuil de danger", f'{fr(100 * max(O["part_danger"]))} %', "capteur le plus proche", "ok"), tuile("Première alerte", f'{premiere - O["crue"] + 1} jours', "après la crue", ""))
haut = u1 + f'''<section><h2>1 · Où ça bouge</h2><div class="bloc">{dessin}<div class="legende"><span><i class="p" style="background:{OK}"></i>moins de 2 σ : ordinaire</span><span><i class="p" style="background:{PROG}"></i>2 σ et plus : inhabituel, sous le seuil</span><span><i class="p" style="background:{CRIT}"></i>seuil dépassé ({fr(O["seuil_un"], 1)} σ)</span></div></div></section>
<section><h2>2 · Tous les capteurs ensemble</h2><div class="bloc">{courbe()}</div></section>'''
bas = f'''<section><h2>3 · Capteur par capteur</h2><div class="bloc"><table><tr><th></th><th>Mesure</th><th>Quatre derniers mois, température et eau retirées</th><th class="n">Écart</th><th class="n">Soit</th><th class="n">Danger à 100 %</th></tr>{tab}</table></div></section>
<div class="encadre"><b>Conduite à tenir : aller voir, sous 48 heures.</b> {forts[0]}, {forts[1]}, {forts[2]} et {forts[3]} bougent ensemble depuis la crue : trois sont sur la pile, le quatrième sur la culée.<ol><li>Vérifier les capteurs par une mesure à la main.</li><li>Sonder le lit autour de la pile.</li><li>Rien vu, plus rien ne bouge : garder l'alerte ouverte un mois. Sinon, passer au niveau « protéger ».</li></ol></div>'''
assert set(forts) == {"F1", "F4", "I1", "T1"} and note > seuil and max(map(abs, sig.values())) < O["seuil_un"], "tableau du pont : le texte ne correspond plus aux mesures, relire la conduite à tenir et le chapitre 12"


def capturer(nom, html):
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        d = Path(d); (d / "p.html").write_text(html, encoding="utf-8")
        subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={d / 'profil'}", "--force-device-scale-factor=2", f"--window-size={LARGEUR},2400", f"--screenshot={d / 'p.png'}", (d / "p.html").as_uri()], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
        im = Image.open(d / "p.png").convert("RGB"); b = ImageChops.difference(im, Image.new("RGB", im.size, im.getpixel((2, 2)))).getbbox(); im = im.crop((0, 0, im.width, min(im.height, b[3] + 30)))
        im.quantize(128, dither=Image.Dither.NONE).save(ICI / f"images/tableau_{nom}.png", optimize=True); return f"tableau_{nom}.png {im.width} × {im.height}"


if __name__ == "__main__":
    titre = "Ponts du réseau : état et priorités"; pont, sp = "Un pont en maçonnerie, dix capteurs", "Pile en rivière · suivi après désordres · ouvrage imaginaire"; dp = f"Jour {t} depuis la pose<br><b>{fr(O['mesures'] * t / (O['app'] + O['reg'] + E['reseau']['exploitation_jours']))} mesures reçues</b>"
    (ICI / "tableaux").mkdir(exist_ok=True); (ICI / "tableaux/parc.html").write_text(page(titre, service, date, s1 + s2 + s3 + s4 + s5, sim), encoding="utf-8", newline="\n"); (ICI / "tableaux/ouvrage.html").write_text(page(pont, sp, dp, haut + bas, "Pont et mesures imaginaires."), encoding="utf-8", newline="\n")
    with ThreadPoolExecutor(4) as x: print(*x.map(lambda a: capturer(*a), (("parc", page(titre, service, date, s1 + s2 + s3, sim)), ("parc_capteurs", page(titre, service, date, s4 + s5, "")), ("ouvrage", page(pont, sp, dp, haut, "")), ("ouvrage_capteurs", page(pont, sp, dp, bas, "")))), sep="\n")
