---
titre: "À propos et colophon"
chapeau: "Qui a écrit ce site, comment, avec quels outils et sous quelles licences."
# La phrase affichée dépend de « avis: ouvert » dans 0-site.md : false avant la mise en ligne, true après.
etat_avant: "Le site n'est pas encore en ligne. Les étapes 5 et 6 décrivent la publication prévue."
etat_apres: "Ce site est en ligne, publié par GitHub Pages."
---

Ce site a été écrit par Claude, l'intelligence artificielle d'Anthropic (modèle Claude Opus 5.6, dans Claude Code), sous la direction et avec les corrections du bureau d'études [Regrain](https://regrain.fr/). Aucun ingénieur structure n'a encore relu les calculs.

### Le travail de Claude

- Les programmes de calcul, les schémas, la note en PDF et la mise en page.
- Les textes d'explication, le glossaire et les guides.
- Les contrôles : les calculs de chaque onglet sont comparés à des programmes Python écrits pour les guides. Le site n'est pas produit si l'écart dépasse la limite fixée.

### Les demandes et corrections de Regrain

- **L'objet du site** : contrôler des ouvrages existants à partir de mesures, avec leurs doutes, et non dimensionner du neuf.
- **La mise en page** : données à gauche, schémas au centre, vérifications à droite, explications dessous. Le principe vient de [CalculPro](https://calculpro.fr/) ; les dessins et les couleurs sont propres à ce site.
- **Les éléments ajoutés** : le dallage sur terre-plein, avec les essais au pressiomètre et au pénétromètre, le plan des joints, trois types de planchers et les panneaux de treillis courants.
- **Le poteau, repris plusieurs fois** : croix décentrée alors que la charge était centrée, déformée trop forte, saisie difficile à comprendre, graphiques obscurs. Un schéma d'appuis et de forces les remplace.
- **Les textes** : le calcul courant d'abord, pas à pas, puis les cas particuliers. Les définitions, jugées trop familières, reprennent les termes du calcul de structures.
- **Les outils** : textes séparés du programme, notes composées par Typst, guides joints en PDF, bulles d'aide.

### De l'écriture à la mise en ligne

1. **Écrire.** Les textes sont des fichiers Markdown, un par onglet, modifiés dans Visual Studio Code. Les calculs sont en JavaScript.
2. **Contrôler.** Python compare les calculs du site à ceux des guides. D'autres contrôles, sans Python, sont relancés par GitHub avant chaque publication : ils sont décrits sur la page [Méthode](lien:methode).
3. **Construire.** Astro assemble les pages. La même source donne aussi un fichier unique, qui s'ouvre sans connexion.
4. **Essayer.** Microsoft Edge, commandé par un script, ouvre chaque onglet, essaie les listes et les doutes, et produit les notes.
5. **Garder l'historique.** Git enregistre chaque version des textes et des programmes : ce qui a changé, quand et pourquoi. On peut revenir à tout état antérieur.
6. **Publier.** L'envoi vers GitHub déclenche GitHub Actions, qui reconstruit le site. GitHub Pages sert ensuite les pages, à l'adresse regrain.fr/calcdiag/.

### Les logiciels

| Rôle | Logiciels |
|---|---|
| Pages du site | Astro {version:astro}, marked {version:marked}, js-yaml {version:js-yaml}, Node.js 26.14.0 |
| Note de calcul, dans le navigateur | Typst, par typst.ts {version:@myriaddreamin/typst.ts}, qui contient Typst 0.15.1 |
| Guides en PDF | Typst 0.15.1 ; le détail est dans le colophon des guides |
| Contrôle des calculs | Python 3.13.17 |
| Enchaînement des tâches | just 1.59.0, PowerShell 7 |
| Historique des versions | Git 2.56.1 |
| Hébergement | GitHub Actions et GitHub Pages |

Les versions ont été relevées le 24 décembre 2026. Polices, toutes sous licence libre OFL : IBM Plex Sans pour le site ; Jost, Atkinson Hyperlegible et Noto Sans pour les notes.

Le programme et les textes du site sont sous licence libre EUPL 1.2 (licence publique de l'Union européenne). Les photos, les polices et les guides PDF ont leurs propres droits.

### Deux dépôts, et pourquoi

- **[Le dépôt CalcDiag](https://github.com/titwoa/calcdiag), public** : les calculs du site, le second programme en Python qui les contrôle, les sources des guides et des notes. De quoi tout vérifier et tout refaire.
- **Un dépôt privé** : les normes, livres, catalogues et guides consultés. Une norme se vend, et avoir le droit de la lire ne donne pas celui de la redonner. Sur une copie du projet, son dossier `DE/` reste donc vide.

Une présentation illustrée, sans informatique : [Comment CalcDiag est rangé](https://github.com/titwoa/calcdiag/blob/main/livrables/ARCHITECTURE.pdf).

Pour faire une remarque, corriger un texte ou reprendre le projet sur votre ordinateur : page [Participer](lien:participer).
