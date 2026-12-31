#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Deux méthodes en projet",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.0",
  version-date: "31/12/2026",
  version-description: "première édition",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_methodes_irp-iqoa-plus` de CalcDiag.

= Lire la note

*Objectif* : comprendre l'IRP ou IQOA+, et savoir ce qu'ils valent.

*Résultat attendu* : `note_methodes_irp-iqoa-plus.pdf`.

+ Lire la page 1 : le statut, et le tableau des deux méthodes.
+ Pour critiquer un seuil : chapitre 2, « Les valeurs choisies, et pourquoi ».
+ Pour savoir ce qu'IQOA+ ajoute vraiment : chapitre 3, colonne « Existe déjà ? ».

*Contrôle* : chaque chapitre sur une méthode commence par la mention rouge « Statut ».

= Essayer une fiche

*Objectif* : par exemple, remplir une fiche IQOA+ pendant la visite d'un ponceau.

*Résultat attendu* : une fiche remplie, à côté du procès-verbal officiel.

+ Imprimer la page 6 du PDF.
+ Donner d'abord la classe avec le catalogue IQOA, puis remplir les champs 1 à 8.
+ Noter le temps passé en plus : c'est le premier essai du chapitre 4.

*Contrôle* : aucune ligne n'a de case « Vu ou reconduit de » vide.

= Changer l'exemple

*Objectif* : par exemple, donner à la voûte un premier délai de 1 an au lieu de 2.

*Résultat attendu* : la note avec le nouvel IRP.

+ Ouvrir `donnees/exemple.json`. Dans `voute`, écrire `"delais": [1, 8, 20]`.
+ Lancer `just rapport`.

*Contrôle* : l'IRP passe de 12,1 à 16,7 %, toujours « élevé ». Corriger alors à la main « 0,95 » dans le calcul de l'IRP, qui devient « 0,90 ». Si un niveau change, la compilation s'arrête et dit quel chapitre relire.

#metadata((
  titre: "Mode d'emploi de la note « Deux méthodes en projet »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "1.0",
  sujet: "Lire la note, essayer une fiche, changer l'exemple.", mots_cles: ("mode d'emploi", "IRP", "IQOA+", "Typst"),
)) <pdfmeta>
