#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Diagnostic des ponts",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.2",
  version-date: "31/12/2026",
  version-description: "croquis et tableau de bord",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_diagnostic_ponts` de CalcDiag.

= Lire la note

*Objectif* : reconnaître un désordre, le coter, ou fixer une échéance.

*Résultat attendu* : `note_diagnostic_ponts.pdf`.

+ Lire la page 1 : les six règles, le résultat de l'exemple et le sommaire.
+ Avant la visite : chapitre 1, pour le point faible de la famille de pont.
+ Sur place : chapitre 3, avec les photos et la classe IQOA de chaque désordre.
+ Pont en rivière : chapitre 6. En cas de danger : chapitre 8.
+ Pour remplir une fiche : l'annexe montre le même pont noté en IQOA, en VSC et en IQOA+.

*Contrôle* : un repère ou une valeur en rouge signale un danger ou un seuil dépassé.

= Calculer un autre affouillement

*Objectif* : par exemple, passer la vitesse en crue de 2,5 à 2,2 m/s.

*Résultat attendu* : `note_diagnostic_ponts.pdf` avec les nouveaux creux.

+ Ouvrir `donnees/exemple.json`. Dans `riviere`, écrire `"vitesse": 2.2`. Unités : mètres, m/s ; les grains en millimètres.
+ Lancer `just rapport`.

*Contrôle* : avec 2,2 m/s, la compilation s'arrête sur « la stabilité de la pile a changé, relire le chapitre 9 ». Corriger alors les phrases du chapitre, puis la ligne `#assert` en tête du fichier `.typ`.

= Changer un pont du tableau de bord

*Objectif* : par exemple, voir ce que devient la buse P4 si elle est visitée en 2026.

*Résultat attendu* : `note_diagnostic_ponts.pdf`, avec les quatre files du chapitre 4 recalculées.

+ Ouvrir `donnees/exemple.json`. Dans `tableau_de_bord`, ligne `P4`, écrire `"vu": 2026`.
+ Lancer `just illustrations`, puis `just rapport`.

*Contrôle* : dans `tableaux/ponts.html`, P4 est passé dans « Suivre ». La compilation s'arrête sur « tableau de bord : une file a changé, relire le chapitre 4 ». Corriger les phrases du chapitre, puis la ligne `#assert` en tête du fichier `.typ`.

= Ouvrir le tableau de bord

*Objectif* : montrer les huit ponts sur un écran, en réunion.

*Résultat attendu* : une page web, sans connexion.

+ Double-cliquer sur `tableaux/ponts.html`.

*Contrôle* : la file « Agir » contient P1 et P6.

= Ajouter une photo

*Objectif* : par exemple, montrer une fissure en clé de voûte au chapitre 3.

*Résultat attendu* : la photo numérotée dans sa planche, et son crédit en fin de note.

+ Vérifier le droit de la publier : photo personnelle sans lieu reconnaissable, ou licence libre.
+ L'enregistrer en 720 × 540 pixels, sous `images/photos/mac_fissure.jpg`.
+ Dans `images/photos/credits.json`, ajouter `"mac_fissure": { "auteur": "Olivier Turlier", "licence": "EUPL 1.2", "page": "" }`.
+ Dans le `.typ`, ajouter `("mac_fissure", [*Fissure en clé*.]),` à la planche de la maçonnerie, puis lancer `just rapport`.

*Contrôle* : la photo porte le numéro 4, et la ligne 4 des crédits donne son auteur.

#metadata((
  titre: "Mode d'emploi de la note « Diagnostic des ponts »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "1.2",
  sujet: "Lire la note, changer l'exemple, ajouter une photo.", mots_cles: ("mode d'emploi", "pont", "Typst"),
)) <pdfmeta>
