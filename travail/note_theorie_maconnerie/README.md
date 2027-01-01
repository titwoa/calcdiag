# Théorie de la maçonnerie

Note de trente et une pages (CD-T-01) qui démontre les formules que les guides et le site CalcDiag emploient pour un mur, un appui, un arc, un mur poussé de côté ou un mur de soutènement, puis les compare à un livre publié. Un chapitre calcule une cheminée industrielle de 37 m ; un autre relie chaque fissure à la force qui la crée ; un troisième calcule ce qu'apportent les boutisses et le harpage des angles. Elle s'adresse à qui veut comprendre d'où vient une formule et jusqu'où la croire. Elle produit `note_theorie_maconnerie.pdf`. C'est la première d'une série prévue par famille ; elle n'a pas encore été relue par un ingénieur extérieur.

© 2027 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_theorie_maconnerie.pdf` | La note | À lire ; le suivi des versions est en dernière page |
| `note_theorie_maconnerie_c.pdf` | La même, allégée | À envoyer par courriel ; écrite seulement quand la note dépasse la limite de taille |
| `note_theorie_maconnerie.typ` | Le texte | À modifier pour changer le texte |
| `donnees/exemples_livre.json` | Données et résultats publiés de quatre exemples | À modifier pour corriger ou ajouter un exemple ; lu aussi par les contrôles du site |
| `donnees/cheminee.json` | Dimensions, matériaux et vent de la cheminée d'exemple, supposés | À modifier pour calculer une autre cheminée |
| `donnees/*_calcules.json` | Résultats du site et des calculs de la note | Écrits par `just calculs`, ne pas modifier |
| `python/` | Les calculs et le tracé des figures | À lire pour vérifier un nombre |
| `donnees/photo.json`, `photo_epaisse.json` | La cheminée des photos : parois supposées, puis une demi-brique de plus | Calculées au paragraphe 9.7 ; `python/cheminee.py photo` |
| `donnees/coupe.json` | Cotes de la coupe de principe de la cheminée, à remplacer par un relevé ; `python/coupe.py` la dessine | Modifiable ; `just calculs` refait la coupe |
| `images/photos/` | Photos d'une cheminée réelle, par O. Turlier, sans lieu ni position GPS | Chapitre 9 |
| `images/` | Les figures ; `croquis_*.svg`, les croquis faits dans Rhino | Écrites par `just calculs` et, à la racine de CalcDiag, `just croquis-theorie` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |

La mise en page vient de `../assets/templates/note_technique_mdl.typ`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just calculs` | Refait les exemples avec les programmes du site, les calculs théoriques et les figures |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-maconnerie` refait la note et la copie dans `livrables/`.

## Prérequis

Typst, Node.js, et les bibliothèques Python de CalcDiag (`just installer`, à la racine). Les polices sont dans `../assets/fonts`.

Méthodes : `HOWTO.pdf`.
