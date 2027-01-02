# Calculer une structure avec Python

Note (CD-T-02) pour un ingénieur ou un technicien qui n'est pas informaticien : comment commander un calcul par écrit, chercher une portée, une section ou un renfort par essais successifs, puis passer au site CalcDiag. Dix programmes courts (charges d'un plancher, poutre en bois, lot de poutres lues dans un tableau, choix d'une section de bois, des barres d'une poutre, du treillis d'une dalle ou d'un profilé de renfort dans un catalogue) et les tests qui les contrôlent. Elle produit `note_calcul-structure_python.pdf`. Les écrans viennent de vraies exécutions.

© 2027 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_calcul-structure_python.pdf` | La note | À lire ; le suivi des versions est en dernière page |
| `note_calcul-structure_python.typ` | Le texte ; les extraits de programme sont lus dans `exemples/` | À modifier pour changer le texte |
| `exemples/` | Le dossier de calcul type : dix programmes, nommés d'après ce que l'on cherche, et leurs tests | À lancer, à copier, à adapter |
| `exemples/catalogues/` | Profilés IPE, HEA, HEB, UPE et UPN, barres HA, treillis soudés, sections de bois, poids volumiques | À compléter, une ligne par produit |
| `exemples/fiches/` | Un élément par fichier : `poutre_bois`, `solive_bois`, `plancher`, `poutre_ba`, `dalle_ba`, `renfort` (dimensions, charges, matériau) ; `poutres.csv`, un relevé | À copier et à remplir pour calculer un autre élément |
| `exemples/projet.toml` | Nom du projet, lieu, auteur | À remplir une fois : repris sur toutes les fiches de calcul |
| `exemples/resultats/` | Une fiche de calcul `.md` par calcul (projet, objet, données, résultats, limites) ; un CSV en plus pour un relevé | Écrites par les programmes ; à imprimer, ne pas modifier |
| `python/figures.py`, `python/captures.py` | Tracé des courbes ; captures du terminal avec pyclishot | Lancés par `just calculs` |
| `python/section_ba.py` | Section en béton armé, calculée par tranches | Second calcul, pour contrôler la formule de `verifier.py` ; lu par `figures.py` |
| `python/capture_calcdiag.mjs` | Photographie la page Solive de CalcDiag à la largeur d'un téléphone | Lancé par `just calcdiag` |
| `images/`, `donnees/` | Courbes, captures, résultats ; `croquis_*.svg`, les croquis faits dans Rhino | Écrits par `just calculs` et, à la racine de CalcDiag, `just croquis-theorie` ; ne pas modifier |
| `exemples/fiches/poutre.inp`, `donnees/calculix_*.txt` | La même poutre pour CalculiX, logiciel libre, et sa réponse gardée | Montrés au paragraphe 1.3 |
| `images/photos/` | Trois photos libres de droits | Sources dans `../../LICENCES-TIERS.md` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |

La mise en page vient de `../assets/templates/note_technique_mdl.typ`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just tests` | Lance les treize tests |
| `just calculs` | Lance les tests, refait les courbes et les captures |
| `just calcdiag` | Refait les quatre images de CalcDiag (chapitre 10) ; lancer d'abord `just web` à la racine |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-python` refait la note et la copie dans `livrables/`.

## Prérequis

Typst, et les bibliothèques Python de CalcDiag (`just installer`, à la racine), dont pytest et pyclishot ; Node et Edge ou Chrome pour `just calcdiag`. Les programmes d'`exemples/` n'ont besoin que de Python. Les polices sont dans `../assets/fonts`.

Méthodes : `HOWTO.pdf`.
