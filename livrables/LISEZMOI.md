# Livrables

Les recettes du `justfile` écrivent ici les PDF, les classeurs et la version hors ligne du site. Rien ne s'y modifie à la main : la prochaine recette l'écraserait. Les sources sont dans `travail/` et `web/`.

| Fichier | Source à modifier | Recette, à la racine |
|---|---|---|
| `guide-planchers-1-terrain.pdf` | `travail/guide_calcul_plancher/Guide_1_terrain.typ`, qui assemble `travail/guide_calcul_plancher/content/t1_….typ` à `t6_….typ` | `just publier` |
| `guide-planchers-2-reference.pdf` | `travail/guide_calcul_plancher/Guide_2_reference.typ`, qui assemble `travail/guide_calcul_plancher/content/00_….typ` à `45_….typ` et `annexes.typ` | `just publier` |
| `note-theme-diagnostic.pdf` | `travail/note_theme_diagnostic/note_theme_diagnostic.typ` | `just note-diagnostic` |
| `HOWTO.pdf` | `travail/HOWTO.typ` | `just howto` |
| `dossiers/<nom>/` | `releves/Releves_<nom>.xlsx` et `travail/note/Note.typ` | `just dossier <nom>` |
| `relecture/` | Textes du site, `web/textes/` | `just relecture` |
| `calcdiag.html` | Le site, `web/` | `just web` |
| `classeurs/` | `travail/outils/classeurs_site.py` | `just classeurs-site`, puis `just web` |

`just etat-pdf` dit quels PDF sont à refaire. Tout est versionné, pour le retrouver sur chaque ordinateur. Le site prend ses copies dans `web/public/guides/` et `web/public/classeurs/`.
