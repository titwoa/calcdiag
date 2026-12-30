# Participer à CalcDiag

Ce qu'il reste à faire est listé sur la page Participer du site ; la liste est dans `web/textes/0-participer.md`.

## Une question, une erreur

Ouvrez une « Issue ». Pour une erreur de calcul, indiquez la page, les valeurs saisies, le résultat affiché et le résultat attendu, avec sa source.

## Un texte à corriger

Tous les textes sont dans `web/textes/`, un fichier par page. Lisez d'abord `web/textes/0-LISEZMOI.md`. Sur GitHub, ouvrez le fichier, cliquez sur le crayon, corrigez, puis proposez une « Pull Request ». Une seule correction par demande.

## Une relecture

Un ingénieur structure peut relire une page seule. La fiche à copier est sur la page Méthode du site. Pour Poutre, Plancher et Dallage, `just relecture` prépare un dossier PDF : hypothèses, règles, trois cas à refaire, résultats du site à la fin. Une relecture porte sur une révision et n'est inscrite, avec un nom, qu'avec un accord écrit.

## Un calcul à modifier

1. Ouvrez une « Issue » pour en parler avant d'écrire du code.
2. Citez la norme, son édition et l'article. Reformulez la règle : ne copiez pas le texte.
3. Donnez un exemple résolu, avec ses nombres.
4. Les calculs sont dans `web/src/calcul/moteur-*.js`, séparés du dessin et des textes.
5. Vérifiez que le site se construit : dans `web/`, `npm ci`, puis `npm run controle` et `npm run build`.
6. Rattachez chaque nouvelle ligne de calcul à une règle, dans `web/textes/0-regles.md` : sans règle, le contrôle s'arrête.

Les calculs sont comparés à un second programme, en Python, dans `travail/outils/` : `just controle-web`. Cette comparaison est refaite avant d'accepter la modification.

## Les guides en PDF

Leurs textes sont dans `travail/guide_calcul_plancher/textes/`. Une règle de calcul changée dans le site doit l'être aussi dans les guides, et l'inverse : `just web` compare les deux et s'arrête au premier désaccord. Marche à suivre : README, « Garder le site et les guides d'accord ».

## Règles

- Rien d'inventé : une valeur vient d'une norme, d'un document de fabricant ou d'une mesure, et sa source est citée. Ce qui n'a pas été vérifié est signalé.
- Pas de nom, d'adresse ni de plan d'un client ; pas de copie de norme. Tout ce qui est envoyé est public.
- Des phrases courtes, en français courant ; les termes du calcul de structures sont expliqués dans `web/textes/0-glossaire.md`.

## Licence de votre contribution

En proposant une modification, vous acceptez de la diffuser sous la licence du projet, EUPL 1.2 (`LICENSE`).
