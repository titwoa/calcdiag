# Participer à CalcDiag

Ce qu'il reste à faire est listé sur la page d'accueil du site ; la liste est dans `textes/0-participer.md`.

## Une question, une erreur

Ouvrez une « Issue ». Pour une erreur de calcul, indiquez la page, les valeurs saisies, le résultat affiché et le résultat attendu, avec sa source.

## Un texte à corriger

Tous les textes sont dans `textes/`, un fichier par page. Lisez d'abord `textes/0-LISEZMOI.md`. Sur GitHub, ouvrez le fichier, cliquez sur le crayon, corrigez, puis proposez une « Pull Request ». Une seule correction par demande.

## Un calcul à modifier

1. Ouvrez une « Issue » pour en parler avant d'écrire du code.
2. Citez la norme, son édition et l'article. Reformulez la règle : ne copiez pas le texte.
3. Donnez un exemple résolu, avec ses nombres.
4. Les calculs sont dans `src/calcul/moteur-*.js`, séparés du dessin et des textes.
5. Vérifiez que le site se construit : `npm ci`, puis `npm run build`.

Les calculs sont comparés à un second programme, en Python, qui n'est pas dans ce dépôt. Cette comparaison est refaite avant d'accepter la modification.

## Règles

- Rien d'inventé : une valeur vient d'une norme, d'un document de fabricant ou d'une mesure, et sa source est citée. Ce qui n'a pas été vérifié est signalé.
- Pas de nom, d'adresse ni de plan d'un client ; pas de copie de norme. Tout ce qui est envoyé est public.
- Des phrases courtes, en français courant ; les termes du calcul de structures sont expliqués dans `textes/0-glossaire.md`.

## Licence de votre contribution

En proposant une modification, vous acceptez de la diffuser sous la licence du projet, EUPL 1.2 (`LICENSE`).
