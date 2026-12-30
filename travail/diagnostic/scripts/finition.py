"""Après Rhino : fond gris du mode Concept passé en blanc et images allégées en JPEG par ImageMagick, et tableau des calques (OCG) retiré des PDF, que certaines visionneuses masquent."""
import subprocess
import sys
from pathlib import Path

import numpy as np
import pikepdf
from PIL import Image

D, clair = Path(sys.argv[1]), {}
for f in D.glob("*.png"):
    i = Image.open(f).convert("RGBA")
    fond = Image.new("RGBA", i.size, "white")
    fond.alpha_composite(i)
    t = np.array(fond.convert("RGB"))
    cote = f.with_suffix(".pdf").exists()
    if cote:
        t[(t == t[8, 8].copy()).all(axis=2)] = 255
        t[:3], t[-3:], t[:, :3], t[:, -3:] = 255, 255, 255, 255
    if f.stem.startswith("bat_"):
        clair[f.stem] = np.median(t[(t < 250).any(axis=2)])
    Image.fromarray(t).save(f)
    subprocess.run([sys.argv[2], f, "-strip", "-interlace", "JPEG", "-sampling-factor", "4:4:4" if cote else "4:2:0", "-quality", "88" if cote else "80", f.with_suffix(".jpg")], check=True)
    f.unlink()
for f in D.glob("*.pdf"):
    with pikepdf.open(f, allow_overwriting_input=True) as p:
        if "/OCProperties" in p.Root:
            del p.Root.OCProperties
        for page in p.pages:
            r = page.obj.get("/Resources", {})
            if "/Properties" in r:
                del r["/Properties"]
            page.contents_coalesce()
            ops = [o for o in pikepdf.parse_content_stream(page)]
            garde, pile = [], []
            for o in ops:
                k = str(o.operator)
                if k in ("BDC", "BMC"):
                    pile.append(k == "BDC" and str(o.operands[0]) == "/OC")
                    if pile[-1]:
                        continue
                elif k == "EMC" and pile and pile.pop():
                    continue
                garde.append(o)
            page.obj.Contents = p.make_stream(pikepdf.unparse_content_stream(garde))
        p.save(f)
if clair and min(clair.values()) < 150:
    sys.exit(f"Vue trop sombre, le mode Concept n'était pas prêt : relancer just dessins ({clair})")
