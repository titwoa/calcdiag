# Livrables

Les recettes du `justfile` écrivent ici les PDF, les classeurs et la version hors ligne du site. Rien ne s'y modifie à la main : la prochaine recette l'écraserait. Les sources sont dans `travail/` et `web/`.

| Fichier | Source à modifier | Recette, à la racine |
|---|---|---|
| `guide_investigations_ouvrages-existants.pdf`, `guide_calcul_sol-fondations.pdf`, `guide_calcul_beton-arme.pdf`, `guide_calcul_maconnerie.pdf`, `guide_calcul_bois.pdf`, `guide_calcul_metal.pdf` | Même nom en `.typ` dans `travail/guides_calcul/` : il assemble des parties de `content/`. Les parties de `content/site/` viennent des textes du site, `web/textes/` | `just publier` |
| `note_normes_diagnostic-structure.pdf` | `travail/note_normes_diagnostic-structure/note_normes_diagnostic-structure.typ` | `just note-diagnostic` |
| `note_diagnostic_bati-ancien.pdf` | `travail/note_diagnostic_bati-ancien/note_diagnostic_bati-ancien.typ` | `just note-ancien` |
| `note_pronostic_ouvrages-existants.pdf` | `travail/note_pronostic_ouvrages-existants/note_pronostic_ouvrages-existants.typ` | `just note-pronostic` |
| `note_diagnostic_ponts.pdf` | `travail/note_diagnostic_ponts/note_diagnostic_ponts.typ` | `just note-ponts` |
| `HOWTO.pdf` | `travail/HOWTO.typ` | `just howto` |
| `dossiers/<nom>/` | `releves/Releves_<nom>.xlsx` et `travail/note/Note.typ` | `just dossier <nom>` |
| `relecture/` | Textes du site, `web/textes/` | `just relecture` |
| `calcdiag.html` | Le site, `web/` | `just web` |
| `classeurs/` | `travail/outils/classeurs_site.py` et `classeur_contre_calcul.py` | `just classeurs-site`, puis `just web` |

`just etat-pdf` dit quels PDF sont à refaire. Tout est versionné, pour le retrouver sur chaque ordinateur. Le site prend ses copies dans `web/public/guides/` et `web/public/classeurs/`.
