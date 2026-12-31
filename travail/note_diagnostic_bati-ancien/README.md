# Diagnostic des bâtiments anciens

Note de onze pages : diagnostiquer un bâtiment d'avant le béton armé, protégé ou non. Démarches au titre des monuments historiques, matériaux, désordres, sondages, et un exemple calculé. Elle produit `note_diagnostic_bati-ancien.pdf`, à télécharger sur la page Livrables du site.

© 2026 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_diagnostic_bati-ancien.pdf` | La note | À lire |
| `note_diagnostic_bati-ancien.typ` | Le texte et les calculs de l'exemple | À modifier pour changer le texte |
| `donnees/exemple.json` | Dimensions, matériaux et charges de l'exemple | À modifier pour changer l'exemple |
| `images/couverture.svg` | Le motif commun des notes, sur fond brun | Écrit par `just couverture` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |

Le thème (`report-theme.typ`), le dessin de couverture et la finition du PDF sont ceux de `../note_normes_diagnostic-structure/`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just couverture` | Redessine la couverture ; la couleur est `fond`, en tête du `justfile` |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-ancien` refait la note et la copie dans `livrables/` et dans le site.

## Prérequis

Typst, Node.js, et les bibliothèques Python de CalcDiag (`just installer`, à la racine). Police : Atkinson Hyperlegible Next.

Méthodes : `HOWTO.pdf`.
