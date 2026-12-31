# Normes applicables au diagnostic structurel

Rapport de synthèse : quels textes suivre pour évaluer une structure existante, et un exemple calculé jusqu'à la décision et aux travaux. Il produit `note_normes_diagnostic-structure.pdf`, première note thématique de CalcDiag, à télécharger sur la page Livrables du site.

© 2026 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_normes_diagnostic-structure.pdf` | Le rapport | À lire |
| `note_normes_diagnostic-structure.typ` | Le texte du rapport : état des lieux, cas projeté, pronostic, préconisations | À modifier pour changer le texte |
| `annexe-armatures.typ` | Sections des treillis et des barres | Annexe A |
| `report-theme.typ` | Couleurs, marges, tableaux, barres de taux | À modifier pour changer la forme |
| `donnees/entrees.json` | Dimensions, aciers et charges de l'exemple | À modifier pour changer l'exemple |
| `donnees/exemples.json` | Résultats des calculs | Écrit par `just calculs`, ne pas modifier |
| `scripts/` | Calculs, dessins Rhino (`figures.py` : une figure par bloc), couverture | Appelés par les recettes |
| `images/rhino/` | Plan, coupes, élévation, perspectives, et la maquette `batiment.3dm` | Écrit par `just dessins` |
| `images/couverture.svg` | Lignes de niveau des moments dans une dalle | Écrit par `just couverture` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |
| `../../DE/note_normes_diagnostic-structure/` | Présentation d'origine et liens vers le DTU 13.3 | Archive, dépôt privé |

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just calculs` | Recalcule l'exemple |
| `just dessins` | Redessine plan, coupes, élévation et perspectives avec Rhino (30 s) |
| `just couverture` | Redessine la couverture |
| `just rapport` | Compile `note_normes_diagnostic-structure.pdf`, vérifie les titres en bas de page, ajoute métadonnées, signets et affichage en double page. Au-delà de 2,5 Mo, écrit aussi `note_normes_diagnostic-structure_c.pdf`, allégé |
| `just howto` | Compile `HOWTO.pdf` |

## Prérequis

Typst, Node.js, ImageMagick, Ghostscript, Rhino 9 (pour `just dessins` ; les styles de cote viennent du plan DUO de `Canopee/Affaires/cours-Rhino/`) et les bibliothèques Python de CalcDiag (`just installer`, à la racine). Les calculs sont faits par les programmes du site, dans `web/src/calcul/`. Polices : Atkinson Hyperlegible Next, ISOCPEUR.

Méthodes : `HOWTO.pdf`.
