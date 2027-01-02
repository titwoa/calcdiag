# Site « CalcDiag »

Site Astro : un accueil, puis une page par élément. Le menu du haut donne les matériaux (relevé, sol, pierre, bois, béton armé, acier) ; dessous, les éléments du matériau ouvert. Quatre pages les entourent : Aide, Méthode, Participer et À propos (`pages:`, dans `textes/0-site.md` ; composant `Infos.astro`). Les mêmes sources donnent deux versions :

- le site, dans `web/dist/`, à héberger ;
- `livrables/calcdiag.html`, un seul fichier à onglets, qui s'ouvre sans connexion ; ses liens vers les guides supposent les deux PDF dans le même dossier.

## Modifier un texte

Mode d'emploi court : `textes/0-LISEZMOI.md`. Tous les textes sont dans `textes/`, un fichier par onglet ; le rôle des fichiers `0-…` y est donné. L'en-tête, entre les deux lignes `---`, porte les libellés et les alertes. Le reste est l'explication affichée sous l'outil.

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

`just publier`, `just note-diagnostic`, `just note-ancien`, `just note-pronostic`, `just note-ponts`, `just note-methodes`, `just note-maconnerie` et `just note-python` copient les six guides et les sept notes dans `public/guides/` ; `just web` refait la copie. Leur liste est dans `textes/0-site.md` (`documents:`). Tout lien vers un guide porte la classe `pdf`, qui affiche l'icône. La page Livrables les décrit, avec les classeurs : `textes/0-livrables.md`.

Les imagettes de la page Livrables sont dans `public/captures/`. `just web` refait celles des documents qui ont changé (`just captures`) ; la page montrée pour chaque guide se choisit dans `travail/outils/captures_livrables.py`.

## Valeurs communes, doutes et relevé

- Le relevé est gardé dans le navigateur et s'enregistre en JSON (`src/calcul/releve.js`). Un fichier rouvert est trié : seul ce qui a la forme attendue est repris.
- `communs`, dans le module d'un onglet, relie ses champs aux valeurs de la page Relevé. Un champ modifié sur place devient propre à l'onglet.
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

## Règles, relectures et révisions

- `src/regles.ts` rattache chaque ligne de calcul à une règle de `textes/0-regles.md` ; la page, la note et la page Méthode s'en servent.
- `src/revisions.ts` compte, dans Git, les commits qui ont touché le texte, le calcul ou les moteurs d'une page. C'est sa révision, reprise dans la note et dans les messages des lecteurs. GitHub doit avoir tout l'historique : `fetch-depth: 0`, dans les workflows. Les fichiers communs ne comptent pas : ils changent la version du site.

## Couleurs, pictogrammes et photos

La palette est nommée une seule fois, en tête de `src/style.css`. Le vert, l'ambre et le rouge servent aux verdicts, jamais à un dessin. Un matériau ne se voit qu'à son pictogramme (lignes `[data-mat=…]`). Les pictogrammes sont dans `src/icones.js` : un nouvel élément doit y avoir le sien, sinon la construction s'arrête.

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

1. Sur le compte `titwoa`, renommer le dépôt `regrain.fr` en `titwoa.github.io`, puis vérifier que https://regrain.fr répond toujours. Sans ce changement, le site serait servi à `titwoa.github.io/calcdiag/`.
2. Sur le même compte, créer le dépôt public `calcdiag`, vide : ni README, ni licence, ils sont déjà ici.
3. Dans ce dépôt : Settings, Pages, Source : « GitHub Actions ».
4. Avant chaque envoi, lancer `just web` : GitHub relance `npm run controle`, mais pas la comparaison au programme Python.
5. Envoyer la branche `main`. Si le premier envoi précède le réglage de l'étape 3, relancer l'action « Publier le site » depuis l'onglet Actions.

GitHub place les dépôts d'un compte sous le domaine de son site principal, celui du dépôt `<compte>.github.io` ([documentation](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/about-custom-domains-and-github-pages)). Relevé le 24 décembre 2026 : regrain.fr est servi par `titwoa/regrain.fr`, dossier `docs/` de la branche `master`.

`.github/workflows/verifier.yml` construit aussi le site pour chaque Pull Request, sans le publier. Le dépôt affiché sur le site se règle sous « avis », dans `textes/0-site.md`.

Le dépôt Git est le dossier `calcdiag/` entier : tout ce qu'il contient, sauf ce que cite `.gitignore`, sera public une fois envoyé. Il contient aussi les images de tiers des guides. Les normes et documents protégés vont dans `DE/`, qui est un dépôt privé à part. Avant d'ajouter un fichier, vérifier qu'il ne contient pas de donnée de client.
