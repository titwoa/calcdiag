#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Diagnostic des bâtiments anciens",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.1",
  version-date: "31/12/2026",
  version-description: "photos, pronostic",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_diagnostic_bati-ancien` de CalcDiag.

= Lire la note

*Objectif* : trouver une démarche, une valeur ou un moyen de sondage.

*Résultat attendu* : `note_diagnostic_bati-ancien.pdf`.

+ Lire la page 1 : les six règles, le résultat de l'exemple et le sommaire.
+ Bâtiment protégé : chapitre 2, avant la première visite.
+ Sur place : chapitre 5 pour nommer une altération d'après les photos, puis chapitres 6 et 7.
+ Pour dater les préconisations : chapitre 8.

*Contrôle* : un repère ou un taux en rouge signale un danger ou un dépassement.

= Changer l'exemple

*Objectif* : par exemple, passer la portée du plancher de 4,50 à 4,60 m.

*Résultat attendu* : `note_diagnostic_bati-ancien.pdf` avec les nouveaux résultats.

+ Ouvrir `donnees/exemple.json`. Dans `plancher`, écrire `"portee": 4.6`. Unités : mètres, kN, MPa.
+ Lancer `just rapport`.

*Contrôle* : si une conclusion change, la compilation s'arrête avec « relire le chapitre 9 ». Corriger alors les phrases du chapitre, puis la ligne `#assert` en tête du fichier `.typ`.

= Ajouter une photo

*Objectif* : par exemple, montrer une fonte fendue au chapitre 5.

*Résultat attendu* : la photo numérotée dans sa planche, et son crédit en fin de note.

+ Vérifier le droit de la publier : photo personnelle sans adresse ni visage, ou licence libre.
+ L'enregistrer en 720 × 540 pixels, sous `images/photos/metal_fonte.jpg`.
+ Dans `images/photos/credits.json`, ajouter `"metal_fonte": { "auteur": "Olivier Turlier", "licence": "EUPL 1.2", "page": "" }`.
+ Dans le `.typ`, ajouter `("metal_fonte", [*Fonte fendue*.]),` à la planche du métal, puis lancer `just rapport`.

*Contrôle* : la photo porte le numéro 28, et la ligne 28 des crédits donne son auteur.

= Faire une autre note avec la même couverture

*Objectif* : par exemple, une note sur les ponts, avec le même motif sur un fond vert.

*Résultat attendu* : un dossier `travail/note_diagnostic_ponts/` et sa couverture.

+ Copier le dossier `note_diagnostic_bati-ancien` sous le nouveau nom, puis renommer le fichier `.typ`.
+ Dans le `justfile`, changer `nom := "note_diagnostic_ponts"` et `fond := "#12332A"`. Prendre une couleur sombre : le titre est blanc.
+ Lancer `just couverture`, puis `just rapport`.

*Contrôle* : la recette affiche « couverture.svg écrit, fond \#12332A ».

#metadata((
  titre: "Mode d'emploi de la note « Diagnostic des bâtiments anciens »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "1.1",
  sujet: "Lire la note, changer l'exemple, faire une autre note.", mots_cles: ("mode d'emploi", "bâti ancien", "Typst"),
)) <pdfmeta>
