# Diagnostic des ponts

Note sur les ponts routiers, les ponceaux et les buses : surveiller, reconnaître les désordres en 27 photos, coter (IQOA, VSC et IQOA+ comparées), ranger huit ponts dans un tableau de bord, remplir les trois fiches du même pont, calculer un affouillement, mettre en sécurité, donner une échéance, et un exemple calculé. Elle produit `note_diagnostic_ponts.pdf`, à télécharger sur la page Livrables du site.

© 2026 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE). Les photos de Wikimedia Commons gardent leur propre licence.

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_diagnostic_ponts.pdf` | La note | À lire |
| `note_diagnostic_ponts.typ` | Le texte et les calculs de l'exemple | À modifier pour changer le texte |
| `donnees/exemple.json` | Rivière, pile, semelle, aciers et délais du pont d'exemple ; ses indices VSC ; huit ponts du tableau de bord | À modifier pour changer l'exemple |
| `images/photos/` | Les 27 photos, et `credits.json` : auteur, licence et page d'origine de chacune | Reprises en fin de note |
| `tableaux/ponts.html` | Le tableau de bord des huit ponts | À ouvrir dans un navigateur ; écrit par `just illustrations` |
| `images/croquis_*.svg`, `tableau_ponts.png` | Les croquis, et la capture du tableau de bord | Écrits par `just illustrations` |
| `python/illustrations.py` | Le dessin des croquis et du tableau de bord | À modifier pour changer un croquis |
| `images/couverture.svg` | Le motif commun des notes, sur fond vert | Écrit par `just couverture` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |

Le thème (`report-theme.typ`), le dessin de couverture, les outils de croquis (`scripts/dessin.py`, `scripts/ecran.py`) et la finition du PDF sont ceux de `../note_normes_diagnostic-structure/`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just couverture` | Redessine la couverture ; la couleur est `fond`, en tête du `justfile` |
| `just illustrations` | Redessine les croquis et le tableau de bord |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-ponts` refait la note et la copie dans `livrables/` et dans le site.

## Prérequis

Typst, Node.js, Microsoft Edge (pour la capture), et les bibliothèques Python de CalcDiag (`just installer`, à la racine). Police : Atkinson Hyperlegible Next.

Méthodes : `HOWTO.pdf`.
