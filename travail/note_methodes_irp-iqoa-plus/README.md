# Deux méthodes en projet : IRP et IQOA+

Note de sept pages sur deux méthodes que citent les autres notes de CalcDiag : l'indice de risque prévisionnel (IRP) et la fiche de visite IQOA+. **Ce sont des propositions, pas encore appliquées ni validées.** La note dit de quelles méthodes publiées elles partent, donne leurs formules et leurs seuils, leurs limites, les essais à faire, et une fiche vierge de chaque. Elle produit `note_methodes_irp-iqoa-plus.pdf`, à télécharger sur la page Livrables du site.

© 2026 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_methodes_irp-iqoa-plus.pdf` | La note | À lire ; les fiches vierges sont page 6 |
| `note_methodes_irp-iqoa-plus.typ` | Le texte et les calculs de l'exemple | À modifier pour changer le texte |
| `donnees/exemple.json` | Délais, probabilités et seuils de la maison d'exemple | À modifier pour changer l'exemple |
| `images/couverture.svg` | Le motif commun des notes, sur fond violet | Écrit par `just couverture` |
| `references.yml`, `francais.csl` | Sources citées, avec leurs adresses, et leur présentation | Bibliographie |

Le thème, le dessin de couverture et la finition du PDF sont ceux de `../note_normes_diagnostic-structure/`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just couverture` | Redessine la couverture ; la couleur est `fond`, en tête du `justfile` |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-methodes` refait la note et la copie dans `livrables/` et dans le site.

## Prérequis

Typst, Node.js, et les bibliothèques Python de CalcDiag (`just installer`, à la racine). Police : Atkinson Hyperlegible Next.

Méthodes : `HOWTO.pdf`.
