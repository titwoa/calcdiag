# Calculer une structure avec Python

Note (CD-T-02) pour un ingénieur ou un technicien qui n'est pas informaticien : comment commander un calcul par écrit, à quoi cela sert, sept exemples de difficulté croissante, lesquels méritent un programme, puis la pratique. Onze programmes courts (poutre en bois, lot de poutres lues dans un tableau, aciers d'une poutre en béton armé, choix d'un profilé de renfort dans un catalogue, section en béton armé, poutre continue écrite à la main puis avec Pynite, flambement, doutes) et les tests qui les contrôlent. Elle produit `note_calcul-structure_python.pdf`. Les écrans viennent de vraies exécutions.

© 2027 Olivier Turlier, sous [licence EUPL 1.2](../../LICENSE).

| Dossier / fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_calcul-structure_python.pdf` | La note | À lire ; le suivi des versions est en dernière page |
| `note_calcul-structure_python.typ` | Le texte ; les extraits de programme sont lus dans `exemples/` | À modifier pour changer le texte |
| `exemples/` | Les onze programmes et leurs tests ; `poutres.csv`, le relevé d'exemple ; `catalogue_acier.csv`, treize profilés | À lancer, à copier, à adapter |
| `exemples/*.toml` | Un élément par fichier : `poutre_bois`, `poutre_ba`, `continue`, `renfort` (dimensions, charges, matériau) | À copier et à remplir pour calculer un autre élément |
| `python/figures.py`, `python/captures.py` | Tracé des courbes ; captures du terminal avec pyclishot | Lancés par `just calculs` |
| `images/`, `donnees/` | Courbes, captures, résultats ; `croquis_*.svg`, les croquis faits dans Rhino | Écrits par `just calculs` et, à la racine de CalcDiag, `just croquis-theorie` ; ne pas modifier |
| `exemples/poutre.inp`, `donnees/calculix_*.txt` | La même poutre pour CalculiX, logiciel libre, et sa réponse gardée | Montrés au paragraphe 1.3 |
| `images/photos/` | Trois photos libres de droits | Sources dans `../../LICENCES-TIERS.md` |
| `references.yml`, `francais.csl` | Sources citées et leur présentation | Bibliographie |

La mise en page vient de `../assets/templates/note_technique_mdl.typ`.

## Recettes

| Recette | Effet |
|---|---|
| `just all` | Refait tout |
| `just tests` | Lance les treize tests |
| `just calculs` | Lance les tests, refait les courbes et les captures |
| `just rapport` | Compile la note, vérifie les titres en bas de page, ajoute métadonnées et signets |
| `just howto` | Compile `HOWTO.pdf` |

Depuis la racine de CalcDiag, `just note-python` refait la note et la copie dans `livrables/`.

## Prérequis

Typst, et les bibliothèques Python de CalcDiag (`just installer`, à la racine), dont Pynite, pytest et pyclishot. Les polices sont dans `../assets/fonts`.

Méthodes : `HOWTO.pdf`.
