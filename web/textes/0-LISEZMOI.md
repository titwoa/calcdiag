# Modifier les textes du site

Tous les textes du site sont dans ce dossier. Ouvrez un fichier dans VS Code, modifiez, enregistrez, puis lancez dans le terminal, depuis `guide-planchers` :

- `just web-dev` pour voir le résultat dans le navigateur, mis à jour à chaque enregistrement ;
- `just web` pour refaire `livrables/calcdiag.html`.

## Quel fichier ?

| Fichier | Contenu |
|---|---|
| `0-site.md` | Accueil, bandeau, pied de page, boutons, mots du verdict, module de questions |
| `0-aide.md` | Page Aide |
| `0-regles.md` | Page Méthode : règle suivie par chaque ligne de calcul, et ce qui a été lu. Ne jamais renommer un `id` : des notes déjà remises y renvoient |
| `0-relectures.md` | Registre des relectures par un ingénieur, et fiche à copier |
| `0-diagnostic.md` | Page Diagnostic, « Faut-il calculer ? » : désordres, causes, mesures, dimensions courantes |
| `0-mesurer.md` | Page Mesurer : à quoi sert chaque essai, et quand il est inutile |
| `0-livrables.md` | Page Livrables : guides PDF et fichiers Excel à télécharger, corrections faites et limites |
| `0-participer.md` | Page Participer : ce qu'il reste à faire, et comment aider |
| `0-colophon.md` | Page À propos |
| `0-glossaire.md` | Bulles d'aide au survol |
| `1-ouvrage.md` à `13-solive.md` | Un fichier par élément. Sa place dans les menus se règle dans `0-site.md`, sous `familles` |

## Les deux parties d'un fichier

1. **L'en-tête**, entre les deux lignes `---` : titres, noms des champs, légendes et alertes. Modifiez le texte entre guillemets, à droite des deux-points. Ne changez ni le mot à gauche, ni les espaces en début de ligne.
2. **Le texte**, après l'en-tête : les explications sous l'outil, en Markdown. `##` pour un titre, `**gras**`, `-` pour une liste. Sous « Questions fréquentes », chaque `###` devient une question dépliable.

## À garder tel quel

- Les mots entre accolades : `{exemple:pt_N}` est un nombre calculé, `{renvoi:…}` un lien vers un guide, `{v}` une valeur mise par la page.
- `[formule] Nom | formule` : le nom doit être celui affiché dans l'onglet. Pour le changer, changez-le aussi dans l'en-tête.
- Dans un texte entre guillemets droits, écrivez les citations avec « … ».

En cas d'erreur, la construction s'arrête. Pour un nom de formule ou un mot entre accolades inconnu, le message donne le fichier en cause ; le site précédent reste en place.

## Ce qui n'est pas ici

Les formules de la note de calcul et la description des schémas pour les lecteurs d'écran sont dans les programmes, `web/src/calcul/`.
