"""images_absentes.py — remplace par une image grise, de mêmes dimensions, chaque photo ou capture d'un tiers que le dépôt public ne contient pas.

La pagination des guides ne change donc pas. Une image déjà présente n'est jamais touchée. Liste : travail/guide_calcul_plancher/images/absentes.json.
Pour retrouver l'original : la clé « source » renvoie à travail/guide_calcul_plancher/references.yml.
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

IMAGES = Path(__file__).resolve().parents[1] / "guide_calcul_plancher" / "images"
faites = []
for i in json.loads((IMAGES / "absentes.json").read_text(encoding="utf-8")):
    f = IMAGES / i["nom"]
    if f.exists():
        continue
    im = Image.new("RGB", (i["l"], i["h"]), "#d9dcde")
    d, corps = ImageDraw.Draw(im), max(12, min(i["l"], i["h"]) // 14)
    d.rectangle((0, 0, i["l"] - 1, i["h"] - 1), outline="#8b9296", width=max(1, corps // 8))
    d.multiline_text((i["l"] / 2, i["h"] / 2), f"Image non diffusée\n{i['de']}\nsource : {i['source']}", fill="#3c4347", font=ImageFont.load_default(corps), anchor="mm", align="center")
    im.save(f)
    faites.append(i["nom"])
print(f"images de tiers remplacées par une image grise : {len(faites)}" if faites else "images de tiers : toutes présentes")
