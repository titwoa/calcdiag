# Site « CalcDiag »

Site Astro : un accueil, puis une page par élément. Les onglets du haut sont les matériaux (ouvrage, sol, pierre, bois, béton armé, acier) ; le menu de gauche donne les éléments du matériau ouvert. Les mêmes sources donnent deux versions :

- le site, dans `web/dist/`, à héberger ;
- `livrables/calcdiag.html`, un seul fichier à onglets, qui s'ouvre sans connexion ; ses liens vers les guides supposent les deux PDF dans le même dossier.

## Modifier un texte

Mode d'emploi court : `textes/0-LISEZMOI.md`. Tous les textes sont dans `textes/`, un fichier par onglet ; `0-site.md` contient les mots communs (boutons, verdict) et la page d'accueil, `0-colophon.md` le colophon, `0-glossaire.md` les bulles d'aide. L'en-tête, entre les deux lignes `---`, porte les libellés et les alertes. Le reste est l'explication affichée sous l'outil.

- Garder les noms à gauche des deux-points et les mots entre accolades : le programme les cherche.
- `{renvoi:…}` devient la partie et la page du guide, avec un lien vers le PDF ; `{exemple:…}` devient une valeur calculée.
- Chaque titre `##` entre dans le sommaire. Sous `## Questions fréquentes`, chaque titre `###` devient une question dépliable.
- `guide:`, dans l'en-tête, remplit l'encadré « Dans les guides ».
- Les formules de la note de calcul restent dans le programme, `src/calcul/<élément>.js`.

## Commandes

- `just web-dev` : aperçu pendant la rédaction, mis à jour à chaque enregistrement.
- `just web` : contrôle les calculs et les textes, puis écrit le livrable. Rien n'est écrit si un contrôle échoue.

- `just web-essai` : ouvre le site construit dans Edge, sans fenêtre, essaie toutes les listes, les doutes, le relevé et les notes en PDF. Environ 20 secondes.

## Les guides en PDF

`just publier` copie les deux guides dans `public/guides/` à la fin de la publication ; `just web` refait la copie. Leur liste est dans `textes/0-site.md` (`documents:`). Tout lien vers un guide porte la classe `pdf`, qui affiche l'icône.

## Valeurs communes, doutes et relevé

- Le relevé est gardé dans le navigateur et s'enregistre en JSON (`src/calcul/releve.js`). Un fichier rouvert est trié : seul ce qui a la forme attendue est repris.
- `communs`, dans le module d'un onglet, relie ses champs aux valeurs de l'onglet Ouvrage. Un champ modifié sur place devient propre à l'onglet.
- `genres` indique, champ par champ, le doute proposé et la mesure conseillée (`src/calcul/doutes.js`).
- `evaluer(E, mode)` refait le calcul sans rien dessiner. Les doutes, le bilan et la descente de charges s'en servent.

## Ajouter une page de calcul

1. Écrire le texte `textes/14-<nom>.md`, sur le modèle d'un autre, puis ajouter `<nom>` (sans tiret) à sa famille, sous `familles`, dans `textes/0-site.md` : c'est l'ordre du menu. Une famille sans élément s'affiche en grisé.
2. Écrire le calcul `src/calcul/moteur-<nom>.js`, et l'affichage `src/calcul/<nom>.js`.
3. Ajouter son contrôle dans `../travail/outils/controle_web.py`.

Le menu, l'accueil, la page et l'onglet de la version hors ligne se créent tout seuls. Pour le croquis de sa carte, ajouter la vue à montrer dans `VUE`, `src/vignettes.js` ; pour une étiquette sur le dessin du bâtiment, `src/batiment.js`. La note montrée sur l'accueil se refait par `just web-notes`, puis `just web`.

## Les profilés d'acier

`src/profils.json` contient les cotes des 90 profilés IPE et HE. `travail/outils/profils_web.py` l'écrit d'après le catalogue ArcelorMittal archivé ; à relancer seulement si le catalogue change. Aire, inerties et modules sont calculés par `src/calcul/moteur-acier.js` et comparés aux valeurs imprimées.

`src/profils-u.json` contient les 30 profilés UPE et UPN, écrits par `travail/outils/profils_u.py`. Les deux fichiers se refont avec `just profils-site`.

## Couleurs, pictogrammes et photos

Chaque matériau a sa couleur, réglée une seule fois dans `src/style.css` (lignes `[data-mat=…]`). Les pictogrammes sont dans `src/icones.js` : un nouvel élément doit y avoir le sien, sinon la construction s'arrête.

Pour changer une photo : ranger l'original dans `src/images/img-orig/`, en faire une copie de 1 200 pixels de large (`magick original.jpg -resize 1200x -strip -quality 70 src/images/photo-<nom>_c.webp`), puis mettre à jour l'auteur, la licence et la page d'origine dans `textes/0-site.md`, sous `photos`. Ne prendre que des photos dont la licence permet la publication.

## La note en PDF

Sur le site en ligne, le bouton « Note en PDF » écrit la note avec Typst, dans le navigateur : aucun serveur, aucune donnée envoyée. Le compilateur (paquet `@myriaddreamin/typst-ts-web-compiler`, environ 11 Mo compressé) n'est chargé qu'au premier clic.

- Version : Typst 0.15.1, la même que sur le poste. Elle vient de la préversion `0.8.0-rc4` des paquets, fixée dans `package.json` : la dernière version stable (0.7.0) contient encore Typst 0.14.2. Passer à la 0.8.0 stable dès sa sortie.
- Fichier : `calcdiag_<élément>_<date>.pdf`. Pages A4 : en-tête encadré, verdict, données, calcul, sollicitations. Puis une feuille A3 en paysage, parfois deux : les dessins, au trait et sans aplat, avec le cartouche.
- Mise en forme : `src/note/note.typ`, un fichier Typst ordinaire.
- Dessins : `src/note/plan.js` donne les outils de tracé et de rangement, et reprend au trait les croquis de la page (vues listées dans `DESSINS`, `note.js`), sans échelle. `src/note/plan-solive.js` dessine à l'échelle la poutre en bois et son renfort, avec la nomenclature ; `solive.js` lui passe ses valeurs par `plan`.
- « CalcDiag », dans les en-têtes et le cartouche, est un lien vers le site : son adresse réelle quand il est en ligne, sinon `note.adresse` de `textes/0-site.md`.
- Normes citées dans l'en-tête : `normes:`, en tête de chaque fichier de `textes/`.
- Contenu : `src/note/note.js` le lit dans la page. Un nouvel élément n'a rien à ajouter.
- Polices : `src/note/polices/`, toutes libres (licence OFL). ISOCPEUR ne l'est pas : les croquis du PDF sont en Atkinson Hyperlegible.
- La version hors ligne garde l'impression du navigateur : le compilateur ne tient pas dans un fichier léger.

## Publier sur GitHub Pages

Le fichier `.github/workflows/publier.yml` construit et met en ligne le site à chaque envoi sur la branche `main`. L'adresse s'adapte au nom du dépôt.

1. Créer le dépôt vide `calcdiag` sur le compte `olitur`. Avec un compte gratuit, il doit être public.
2. Dans le dépôt : Settings, Pages, Source : « GitHub Actions ».
3. Avant chaque envoi, lancer `just web` : GitHub ne refait pas les contrôles de calcul.

4. Une fois le dépôt en ligne, mettre `ouvert: true` sous « avis » dans `textes/0-site.md`, puis reconstruire : les internautes peuvent alors poser une question ou laisser un commentaire. Les messages arrivent dans l'onglet « Issues » du dépôt, publics, et GitHub prévient le propriétaire.

### Adresse https://regrain.fr/calcdiag/

Relevé le 24 décembre 2026 : regrain.fr est servi par le dépôt `titwoa/regrain.fr` (dossier `docs/` de la branche `master`). Le compte `olitur` sert canopee.org : un dépôt créé sur ce compte n'apparaîtra pas sous regrain.fr.

GitHub place les dépôts d'un compte sous le domaine de son site principal, celui du dépôt `<compte>.github.io` ([documentation](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/about-custom-domains-and-github-pages)). Deux solutions :

- **A, conseillée.** Sur le compte `titwoa`, renommer le dépôt `regrain.fr` en `titwoa.github.io`, vérifier que regrain.fr répond toujours, puis créer sur ce même compte le dépôt `calcdiag`, en minuscules, avec `olitur` comme collaborateur. Chaque envoi sur `main` publie alors le site à cette adresse.
- **B.** Copier le site construit avec `BASE=/calcdiag` dans `public/calcdiag/` du dépôt `titwoa/regrain.fr`, puis reconstruire ce site. À refaire à chaque mise à jour. Le dossier `docs/` seul ne suffit pas : il est réécrit à chaque construction.

Reporter le dépôt choisi dans `depot:`, sous « avis », dans `textes/0-site.md`.

Le dépôt Git est ce dossier, `web/` : tout ce qu'il contient, sauf ce que cite `.gitignore`, sera public une fois envoyé. Normes, captures et relevés restent dans le reste de `guide-planchers/`, hors du dépôt ; les deux guides PDF, eux, sont publiés avec le site.
