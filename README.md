# CalcDiag

**Que peut porter cet ouvrage existant ?** CalcDiag vérifie la charge admissible d'un élément de structure d'après les mesures faites sur place : sol, bois, béton armé, acier.

**[Ouvrir le site : regrain.fr/calcdiag](https://regrain.fr/calcdiag/)**

![Page d'accueil de CalcDiag : coupe d'un bâtiment, avec un lien vers chaque élément](.github/images/accueil.webp)

> **Aide à la vérification.** Ce site ne remplace pas la note d'un ingénieur structure, et aucun ingénieur n'a encore relu ses calculs. En cas de fissure large, de rouille ou de plancher qui s'affaisse, arrêtez de charger et demandez un avis.

## État du projet

| | |
|---|---|
| Relecture par un ingénieur | aucune ; le registre est dans [web/textes/0-relectures.md](web/textes/0-relectures.md) |
| Textes suivis | Eurocodes, éditions anglaises, valeurs conseillées ; annexes nationales françaises non lues |
| Règle suivie par chaque ligne, et ce qui a été lu | [page Méthode](https://regrain.fr/calcdiag/methode/), d'après [web/textes/0-regles.md](web/textes/0-regles.md) |
| Version | commit et date au pied de chaque page ; chaque page a aussi sa propre révision, reprise dans la note |
| Écarts volontaires avec les textes | listés sur la page Méthode |

## Ce que l'on peut vérifier

| Matériau | Éléments |
|---|---|
| Sol | Portance sous une fondation |
| Bois | Poutre ou solive, et son renfort par des profilés en U ou du Kerto |
| Béton armé, maçonnerie | Linteau au-dessus d'une ouverture |
| Pierre, brique | Mur sous un plancher, appui d'une poutre |
| Béton armé | Dallage, plancher à dalle pleine, plancher à poutrelles-hourdis, poutre, poteau, semelle isolée, semelle filante |
| Acier | Poutre en profilé, longrine de répartition |

La descente de charges suit ensuite la charge du plancher jusqu'au sol, et désigne l'élément le plus faible.

- **Doutes chiffrés** : chaque mesure peut avoir une valeur basse et une valeur haute. La réponse est alors oui, non, « à confirmer », ou « mesurez d'abord ».
- **Note de calcul en PDF** : verdict, formules, articles des Eurocodes, graphiques et dessins cotés sur une feuille A3.
- **Rien n'est envoyé** : les calculs se font dans le navigateur, et les saisies y restent.

## Participer

- **Les défauts connus**, corrigés ou non : [DEFAUTS.md](DEFAUTS.md).
- **Une question, une erreur** : ouvrez une [Issue](https://github.com/titwoa/calcdiag/issues).
- **Une correction** : proposez une Pull Request, après avoir lu [CONTRIBUTING.md](CONTRIBUTING.md).
- **Ce qu'il reste à faire** : la liste est dans [web/textes/0-participer.md](web/textes/0-participer.md), et sur la page Participer du site.
- **Une relecture** : la fiche à remplir est sur la page Méthode ; `just relecture` prépare un dossier complet pour Poutre, Plancher et Dallage, dans `livrables/relecture/`.

## Auditer les calculs

| Quoi | Où |
|---|---|
| Les calculs du site | `web/src/calcul/moteur-*.js`, séparés du dessin et des textes |
| La règle suivie par chaque ligne, et ce qui a été lu | [web/textes/0-regles.md](web/textes/0-regles.md) |
| Les cas de référence, sans rien installer d'autre que Node.js | `web/controles/` : `cd web`, `npm ci`, `npm run controle` |
| Le second programme, en Python, qui refait les calculs des guides et ceux du site | `travail/outils/` : `just controle-web` |
| Les calculs par éléments finis (Pynite, CalculiX) | `just valider`, `just comparer` |
| Les défauts connus | [DEFAUTS.md](DEFAUTS.md) |

## Lancer le site sur son ordinateur

Il faut [Node.js](https://nodejs.org/) 26.

```sh
git clone https://github.com/titwoa/calcdiag.git
cd calcdiag/web
npm ci
npm run dev
```

L'adresse à ouvrir s'affiche dans le terminal. `npm run build` construit le site dans `web/dist/` ; `npm run controle` vérifie les calculs.

## Refaire les guides en PDF

Les recettes sont écrites pour Windows. Il faut [Python](https://www.python.org/) 3.13, [Typst](https://typst.app/) 0.15.1, [just](https://just.systems/), PowerShell 7, ImageMagick 7 et Ghostscript 10. ImageMagick et Ghostscript sont cherchés dans le `PATH`, puis dans les dossiers écrits en tête du `justfile`. [Rhino](https://www.rhino3d.com/) 9 ne sert qu'à refaire la maquette et ses trois vues (`just maquette`), déjà versionnées ; [FreeCAD](https://www.freecad.org/) 26.3 ne sert qu'à `just comparer`, pour CalculiX qu'il contient.

```sh
just installer     # bibliothèques Python, dans .venv
just compiler      # les deux guides, sans compression ni protection
just publier       # les deux guides, comme ils sont publiés
```

Les PDF sont écrits dans `livrables/`. Les textes sont dans `travail/guide/textes/` (Markdown), la mise en page et les tableaux dans `travail/guide/content/` (Typst), les nombres dans `travail/guide/donnees/`, écrits par les programmes. Les croquis et les courbes sont versionnés ; `just croquis` et `just courbes` les redessinent.

### Garder le site et les guides d'accord

La table `travail/guide/donnees/correspondance.yml` relie chaque règle du site à la section du guide, au programme Python et au classeur. `just correspondance` la contrôle, à la fin de `just web` aussi :

| Ce qui est comparé | Ce qui arrête le contrôle |
|---|---|
| Règles et formules | une règle ou une formule changée d'un seul côté, une section ou une fonction disparue |
| Constantes (γ, αcc, kmod…) | deux valeurs différentes |
| Exemples affichés | un nombre du site qui n'est plus celui du guide |
| Limites déclarées | une limite ajoutée ou retirée d'un côté |

Quand il s'arrête sur une règle : relire l'autre côté, le corriger s'il le faut, puis figer, par exemple `just correspondance-revue ec2-fleches`.

**Une chose manque, faute de droit de la diffuser : la police Satoshi**, gratuite, mais que sa licence interdit de redistribuer. La télécharger sur [Fontshare](https://www.fontshare.com/fonts/satoshi) et copier ses fichiers `.otf` dans `travail/assets/fonts/`. Sans elle, Typst prend une autre police et la mise en page change.

Dix-neuf photos et captures d'écran des guides appartiennent à des fabricants et à des éditeurs, et ne sont pas couvertes par la licence du projet. Liste et sources : [LICENCES-TIERS.md](LICENCES-TIERS.md).

Le dossier `DE/` de la racine (normes, catalogues et avis techniques consultés) n'est pas joint : ces documents sont cités, avec leur source, dans `travail/guide/references.yml`. Une recette qui relit l'un d'eux le dit quand il manque ; les valeurs déjà lues sont versionnées.

## Ce que contient le dépôt

| Dossier ou fichier | Contenu |
|---|---|
| `web/textes/` | Tous les textes du site, un fichier Markdown par page ; mode d'emploi dans `0-LISEZMOI.md` |
| `web/src/calcul/` | Les calculs du site et leur affichage |
| `web/controles/` | Les cas de référence, les invariants et la relecture des lignes affichées, lancés par GitHub avant toute publication |
| `web/src/note/` | La note en PDF, composée par Typst dans le navigateur |
| `web/public/` | Les classeurs Excel et les deux guides PDF joints au site |
| `web/LISEZMOI.md` | Le mode d'emploi détaillé, pour qui entretient le site |
| `travail/guide/` | Les sources des deux guides |
| `travail/diagnostic/` | Le guide 3, « Normes applicables au diagnostic structurel », avec son propre `justfile` ; pas encore joint au site |
| `travail/outils/` | Les programmes Python : calculs des guides, second calcul du site, croquis, contrôles |
| `travail/classeurs/` | Les programmes et les originaux des classeurs Excel, avant leurs corrections pour le site |
| `releves/` | Le relevé du bâtiment d'exemple, l'atelier de la Combe, qui est imaginaire |
| `justfile` | Toutes les recettes ; `just` seul en donne la liste |

## Licence

Les programmes, les textes et les classeurs Excel du site, ainsi que le guide 3 (`travail/diagnostic/`, © 2026 Olivier Turlier), sont sous **licence publique de l'Union européenne, EUPL 1.2** : [texte anglais](LICENSE), [texte français officiel](EUPL-1.2-fr.pdf). Vous pouvez les utiliser, les modifier et les diffuser ; une version modifiée et diffusée reste sous une licence libre, dans les conditions de l'EUPL.

Ne sont pas couverts par cette licence :

- les **photos**, de Wikimedia Commons ou de Regrain : auteur et licence de chacune dans [web/textes/0-site.md](web/textes/0-site.md), sous `photos` ;
- les **polices**, chacune sous sa licence : voir [LICENCES-TIERS.md](LICENCES-TIERS.md) ;
- les **deux premiers guides** (`travail/guide/` et leurs PDF), qui portent leurs propres mentions ;
- les **bibliothèques** installées par `npm`, chacune sous sa licence.
