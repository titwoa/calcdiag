"""ecran.py — tableaux de bord des notes : style, page, tuiles, et capture par Edge sans fenêtre."""
import shutil
import subprocess
import tempfile
from html import escape
from pathlib import Path

from PIL import Image, ImageChops

EDGE = shutil.which("msedge") or "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
LARGEUR = 940
OK, VEILLE, PROG, CRIT, BLEU = "#109c4e", "#c9b100", "#e07800", "#d03b3b", "#1a5276"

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


def capturer(images, nom, html):
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        d = Path(d); (d / "p.html").write_text(html, encoding="utf-8")
        subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={d / 'profil'}", "--force-device-scale-factor=2", f"--window-size={LARGEUR},2400", f"--screenshot={d / 'p.png'}", (d / "p.html").as_uri()], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
        im = Image.open(d / "p.png").convert("RGB"); b = ImageChops.difference(im, Image.new("RGB", im.size, im.getpixel((2, 2)))).getbbox(); im = im.crop((0, 0, im.width, min(im.height, b[3] + 30)))
        im.quantize(128, dither=Image.Dither.NONE).save(images / f"tableau_{nom}.png", optimize=True); return f"tableau_{nom}.png {im.width} × {im.height}"
