#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Normes applicables au diagnostic structurel",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.1",
  version-date: "30/12/2026",
  version-description: "guide intégré à CalcDiag",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

#show table: set par(justify: false)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_normes_diagnostic-structure` de CalcDiag.

= Lire le rapport

*Objectif* : trouver un texte ou un résultat.

*Résultat attendu* : `note_normes_diagnostic-structure.pdf`.

+ Lire la page 1 : résultats de l'exemple et sommaire.
+ Au chapitre 5, descendre la marge : Données, Efforts, Résiste à, Taux, On décide.

*Contrôle* : un taux en rouge dépasse 1.

= Changer l'exemple

*Objectif* : par exemple, passer la dalle de 18 à 20 cm.

*Résultat attendu* : `note_normes_diagnostic-structure.pdf` avec les nouveaux résultats.

+ Ouvrir `donnees/entrees.json`. Dans `dalle`, écrire `"h": 0.20`, `"d": 0.17` et `"dr": 0.161`. Unités : mètres, kN, MPa ; aciers en cm² par mètre.
+ Lancer `just calculs`, puis `just dessins` : les plans et les perspectives suivent les dimensions.
+ Relire les tableaux du pronostic et des préconisations : les scores suivent le calcul, les délais et les remèdes sont écrits à la main.
+ Relire les phrases « On décide » et les dimensions écrites dans `note_normes_diagnostic-structure.typ` : elles ne changent pas toutes seules.
+ Lancer `just rapport`.

*Contrôle* : `just calculs` affiche « 10 contrôles à la main réussis ».

= Refaire les dessins

*Objectif* : mettre à jour le plan, les coupes, l'élévation et les perspectives.

*Résultat attendu* : les images de `images/rhino/` et la maquette `images/rhino/batiment.3dm`, à ouvrir dans Rhino.

+ Lancer `just dessins`. Rhino s'ouvre une demi-minute, puis se ferme seul. Ne pas y toucher.
+ Lancer `just rapport`.

Pour déplacer une cote ou une étiquette, modifier `scripts/figures.py` : une figure par bloc, coordonnées en mm.

*Contrôle* : la recette affiche « OK Rhino », puis « 14 dessins cotés, 10 perspectives ». Imprimé en A4 à 100 %, l'entraxe de 5000 mesure 50 mm sur le plan au 1/100.

= Changer la forme

*Objectif* : changer une couleur, une marge ou un tableau partout.

*Résultat attendu* : tout le rapport change d'un coup.

+ Ouvrir `report-theme.typ`. Les couleurs et les marges sont en tête du fichier, par exemple `report-accent` pour le turquoise.
+ Pour les titres en bas de page, changer `lignes-sous-titre = 6` : un titre passe à la page suivante s'il reste moins de lignes que ce nombre.
+ Lancer `just rapport`.

*Contrôle* : la recette affiche `OK note_normes_diagnostic-structure.pdf`, puis « 47 titres contrôlés, minimum 6 lignes : OK », et enfin le poids du PDF et le nombre de signets.

#metadata((
  titre: "Mode d'emploi du rapport « Normes applicables au diagnostic structurel »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "1.1",
  sujet: "Modifier l'exemple, refaire les dessins, publier le PDF.", mots_cles: ("mode d'emploi", "diagnostic structurel", "Typst"),
)) <pdfmeta>
