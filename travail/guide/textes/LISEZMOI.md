# Textes des deux guides PDF

Un fichier par partie, du même nom que son fichier Typst dans `../content/`. Chaque titre `## clé` ouvre un passage ; le fichier Typst l'appelle par `#texte("clé")`. Ne pas renommer une clé sans changer l'appel : la compilation s'arrête si un passage manque.

- `**gras**`, `*italique*`, `` `code` ``, `- ` pour une liste, `1. ` pour une liste numérotée. Un paragraphe tient sur une seule ligne.
- `{numero:p-dallage}` devient le numéro de la partie, même dans l'autre guide.
- `{source:dtu133-2005}` devient le renvoi à la bibliographie.

Restent dans `../content/*.typ` : les titres, les figures, les tableaux, les encadrés, les formules et les phrases qui contiennent un résultat de calcul.

Pour voir le résultat : `just compiler`. Pour publier : `just publier`.
