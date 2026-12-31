# Note « Calculer un pronostic »

Elle explique comment chiffrer ce qui risque d'arriver à un ouvrage si l'on ne fait rien : probabilité, échéance, effet des travaux. Quatre exemples complets : immeuble ancien, bâtiment récent, pont, mur de soutènement. Elle montre aussi comment surveiller un ouvrage par plusieurs capteurs : retirer le bruit, apprendre, régler un seuil, écrire la conduite à tenir. Puis comment s'en servir pour un parc de mille ouvrages. Elle compare la méthode aux autres (IQOA, VSC, indicateur de criticité, matrices). Les ouvrages, les capteurs et le parc sont imaginaires.

Résultat : `note_pronostic_ouvrages-existants.pdf`, 38 pages et une couverture, pour l'ingénieur du diagnostic et le gestionnaire d'ouvrages.

| Dossier ou fichier | Contenu | À quoi il sert |
|---|---|---|
| `note_pronostic_ouvrages-existants.pdf` | La note | À lire ou à transmettre |
| `note_pronostic_ouvrages-existants.typ` | Le texte, et les calculs des quatre ouvrages | À modifier |
| `donnees/exemple.json` | Les valeurs des quatre ouvrages, du capteur et du parc | À modifier |
| `donnees/resultats.json`, `resultats_capteurs.json`, `ouvrage_tableau.json`, `parc.csv` | Les résultats des simulations | Écrits par `just calculs`, ne pas modifier |
| `python/calculs.py` | Le capteur, la stabilité du mur, le parc et les courbes | Lancé par `just calculs` |
| `python/capteurs.py` | Le réseau de capteurs, et la comparaison des méthodes de détection | Lancé par `just calculs` |
| `python/croquis.py` | Les croquis avant / après des cas expliqués | Lancé par `just calculs` |
| `python/tableaux.py`, `tableaux/` | Les tableaux de bord d'un parc et d'un seul pont, en pages web | À ouvrir dans un navigateur |
| `references.yml`, `francais.csl` | Les sources, et leur présentation | À compléter |
| `images/` | La couverture, les courbes, les croquis et les captures des tableaux de bord, écrites par les recettes ; `photos/` : neuf photos et leurs auteurs (`credits.json`) | Les photos viennent des deux notes de diagnostic |
| `HOWTO.pdf` | Le mode d'emploi | À lire |

## Recettes

- `just calculs` : refait les simulations, les courbes, les croquis et les tableaux de bord, en une minute environ.
- `just tableaux` : refait seulement les tableaux de bord.
- `just rapport` : compile la note. À lancer après `just calculs` si les données ont changé.
- `just couverture` : redessine la couverture, sur la couleur `fond` du `justfile`.
- `just howto` : compile le mode d'emploi.
- `just all` : tout.

À la racine du projet, `just note-pronostic` refait tout, puis copie la note dans `livrables/` et dans le site.

## Prérequis

Typst, Node, Ghostscript, Edge, Python avec numpy, matplotlib, scikit-learn et Pillow (`just outils`, à la racine). Le thème et la couverture sont ceux de `../note_normes_diagnostic-structure/`.

## Licence

© 2026 Olivier Turlier, EUPL 1.2.
