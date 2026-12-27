# CalcDiag

**Que peut porter cet ouvrage existant ?** CalcDiag vérifie la charge admissible d'un élément de structure d'après les mesures faites sur place : sol, bois, béton armé, acier.

**[Ouvrir le site : regrain.fr/calcdiag](https://regrain.fr/calcdiag/)**

![Page d'accueil de CalcDiag : coupe d'un bâtiment, avec un lien vers chaque élément](.github/images/accueil.webp)

> **Aide à la vérification.** Ce site ne remplace pas la note d'un ingénieur structure, et aucun ingénieur n'a encore relu ses calculs. En cas de fissure large, de rouille ou de plancher qui s'affaisse, arrêtez de charger et demandez un avis.

## État du projet

| | |
|---|---|
| Relecture par un ingénieur | aucune ; le registre est dans [textes/0-relectures.md](textes/0-relectures.md) |
| Textes suivis | Eurocodes, éditions anglaises, valeurs conseillées ; annexes nationales françaises non lues |
| Règle suivie par chaque ligne, et ce qui a été lu | [page Méthode](https://regrain.fr/calcdiag/methode/), d'après [textes/0-regles.md](textes/0-regles.md) |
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
- **Ce qu'il reste à faire** : la liste est dans [textes/0-participer.md](textes/0-participer.md), et sur la page Participer du site.
- **Une relecture** : la fiche à remplir est sur la page Méthode.

## Lancer le site sur son ordinateur

Il faut [Node.js](https://nodejs.org/) 26.

```sh
git clone https://github.com/titwoa/calcdiag.git
cd calcdiag
npm ci
npm run dev
```

L'adresse à ouvrir s'affiche dans le terminal. `npm run build` construit le site dans `dist/` ; `npm run controle` vérifie les calculs.

## Ce que contient le dépôt

| Dossier ou fichier | Contenu |
|---|---|
| `textes/` | Tous les textes, un fichier Markdown par page ; mode d'emploi dans `0-LISEZMOI.md` |
| `src/calcul/` | Les calculs (`moteur-*.js`) et leur affichage |
| `controles/` | Les cas de référence (dont des valeurs publiées par la validation de code_aster) les invariants et la relecture des lignes affichées, lancés par `npm run controle` et par GitHub avant toute publication |
| `src/note/` | La note en PDF, composée par Typst dans le navigateur |
| `src/composants/`, `src/pages/` | Les pages, construites avec Astro |
| `public/classeurs/` | Les classeurs Excel proposés au téléchargement |
| `public/guides/` | Les deux guides PDF joints au site |
| `.github/workflows/` | La construction et la mise en ligne automatiques |
| `LISEZMOI.md` | Le mode d'emploi détaillé, pour qui entretient le site |

Les commandes `just` citées dans `LISEZMOI.md` servent sur le poste de l'auteur. Elles comparent aussi les calculs à un second programme, en Python, qui n'est pas dans ce dépôt.

## Licence

Le programme, les textes et les classeurs Excel du site sont sous **licence publique de l'Union européenne, EUPL 1.2** : [texte anglais](LICENSE), [texte français officiel](EUPL-1.2-fr.pdf). Vous pouvez les utiliser, les modifier et les diffuser ; une version modifiée et diffusée reste sous une licence libre, dans les conditions de l'EUPL.

Ne sont pas couverts par cette licence :

- les **photos**, de Wikimedia Commons ou de Regrain : auteur et licence de chacune dans [textes/0-site.md](textes/0-site.md), sous `photos` ;
- les **polices** : celles de la note sous [licence OFL](src/note/polices/OFL.txt), IBM Plex Sans sous licence OFL également ;
- les **deux guides PDF** de `public/guides/`, qui portent leurs propres mentions ;
- les **bibliothèques** installées par `npm`, chacune sous sa licence.
