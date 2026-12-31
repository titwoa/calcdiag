#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Calculer un pronostic",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "2.1",
  version-date: "31/12/2026",
  version-description: "capteurs et tableaux de bord",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_pronostic_ouvrages-existants` de CalcDiag.

= Lire la note

*Objectif* : chiffrer un pronostic, ou choisir une méthode.

*Résultat attendu* : `note_pronostic_ouvrages-existants.pdf`.

+ Lire la page 1 : les six règles et le résultat de l'exemple.
+ Pour débuter : chapitre 1, sans calcul.
+ Un seul ouvrage : chapitre 3, puis l'exemple qui lui ressemble, chapitres 6 à 9. Avec un capteur : chapitre 4. Avec plusieurs : chapitre 5.
+ Choisir entre IQOA, VSC, criticité et IRP : chapitres 2 et 11.
+ Un parc : chapitres 12 à 14. Présenter le résultat : chapitre 15.

*Contrôle* : une probabilité en rouge a atteint son seuil d'action.

= Changer le pont

*Objectif* : par exemple, un seuil de fissure de 10 mm au lieu de 12.

*Résultat attendu* : la note avec les nouveaux délais.

+ Ouvrir `donnees/exemple.json`. Dans `pont`, `fissure`, écrire `"seuil_mm": 10`. Unités : millimètres et années.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : au chapitre 8, le délai probable passe de 4,6 à 2,9 ans. Si une conclusion change, la compilation s'arrête avec « relire le chapitre… » : corriger les phrases de ce chapitre, puis la ligne `#assert` en tête du `.typ`.

= Changer le mur de soutènement

*Objectif* : par exemple, une base de 1,60 m au lieu de 1,40 m.

*Résultat attendu* : le tableau et la courbe du chapitre 9 refaits.

+ Dans `donnees/exemple.json`, dans `mur`, écrire `"base": 1.6`. Unités : mètres, kN/m³, degrés.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : la compilation s'arrête sur « mur : une conclusion a changé, relire le chapitre 9 », car le mur supporte alors plus de 1,20 m d'eau. Corriger les phrases du chapitre, puis la ligne `#assert`. Les immeubles se changent de la même façon, dans `ancien` et `recent`.

= Changer le parc

*Objectif* : par exemple, traiter 100 ponts par an au lieu de 60.

*Résultat attendu* : le tableau et la courbe « Qui d'abord ? » du chapitre 12 refaits.

+ Dans `donnees/exemple.json`, dans `parc`, écrire `"moyens": 100`.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : la ligne « Au hasard » du tableau affiche 10 %.

= Ouvrir les tableaux de bord

*Objectif* : montrer le tableau d'un parc, ou celui d'un seul pont.

*Résultat attendu* : une page web, sans connexion.

+ Ouvrir `tableaux/parc.html` ou `tableaux/ouvrage.html` dans un navigateur.
+ Après un changement de données : `just calculs`, ou `just tableaux` si seule la présentation a changé.

*Contrôle* : `just tableaux` affiche quatre lignes, une par capture.

= Changer la surveillance par capteurs

*Objectif* : par exemple, exiger cinq jours de suite avant une alerte, au lieu de trois.

*Résultat attendu* : les tableaux et les courbes du chapitre 5 refaits.

+ Dans `donnees/exemple.json`, dans `reseau`, écrire `"persistance_jours": 5`.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : la colonne « Fausses alertes par an » change. Si une conclusion change, le calcul ou la compilation s'arrête et nomme le chapitre à relire.

#metadata((
  titre: "Mode d'emploi de la note « Calculer un pronostic »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "2.1",
  sujet: "Lire la note, changer le pont, le mur, le parc, les capteurs, ouvrir les tableaux de bord.", mots_cles: ("mode d'emploi", "pronostic", "Typst"),
)) <pdfmeta>
