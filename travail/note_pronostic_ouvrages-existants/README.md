# Note « Calculer un pronostic »

Elle explique comment chiffrer ce qui risque d'arriver à un ouvrage si l'on ne fait rien : probabilité, échéance, effet des travaux. Quatre exemples complets : immeuble ancien, bâtiment récent, pont, mur de soutènement. Puis comment s'en servir pour un parc de mille ouvrages. Elle compare la méthode aux autres (IQOA, VSC, indicateur de criticité, matrices). Les ouvrages, le capteur et le parc sont imaginaires.

Résultat : `note_pronostic_ouvrages-existants.pdf`, 24 pages et une couverture, pour l'ingénieur du diagnostic et le gestionnaire d'ouvrages.

| Dossier ou fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_pronostic_ouvrages-existants.pdf` | La note | À lire ou à transmettre |
| `note_pronostic_ouvrages-existants.typ` | Le texte, et les calculs des quatre ouvrages | À modifier |
| `donnees/exemple.json` | Les valeurs des quatre ouvrages, du capteur et du parc | À modifier |
| `donnees/resultats.json` | Les résultats des simulations | Écrit par `just calculs`, ne pas modifier |
| `python/calculs.py` | Le capteur, la stabilité du mur, le parc et les courbes | Lancé par `just calculs` |
| `references.yml`, `francais.csl` | Les sources, et leur présentation | À compléter |
| `images/` | La couverture et les huit courbes, écrites par les recettes ; `photos/` : neuf photos et leurs auteurs (`credits.json`) | Les photos viennent des deux notes de diagnostic |
| `HOWTO.pdf` | Le mode d'emploi | À lire |

## Recettes

- `just calculs` : refait les simulations et les courbes, en quelques secondes.
- `just rapport` : compile la note. À lancer après `just calculs` si les données ont changé.
- `just couverture` : redessine la couverture, sur la couleur `fond` du `justfile`.
- `just howto` : compile le mode d'emploi.
- `just all` : tout.

À la racine du projet, `just note-pronostic` refait tout, puis copie la note dans `livrables/` et dans le site.

## Prérequis

Typst, Node, Ghostscript, Python avec numpy et matplotlib (`just outils`, à la racine). Le thème et la couverture sont ceux de `../note_normes_diagnostic-structure/`.

## Licence

© 2026 Olivier Turlier, EUPL 1.2.
