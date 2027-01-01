#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Théorie de la maçonnerie",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.0",
  version-date: "01/01/2027",
  version-description: "première édition",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_theorie_maconnerie` de CalcDiag.

= Lire la note

*Objectif* : comprendre d'où vient une formule de la page Mur, Linteau ou Arc.

*Résultat attendu* : `note_theorie_maconnerie.pdf`.

+ Lire les « Points clés », page 2.
+ Aller au chapitre de l'ouvrage : 4 pour un mur haut, 6 pour un appui, 7 pour un arc, 8 pour un mur de soutènement, 9 pour une cheminée, 11 pour les boutisses et les angles.
+ Pour une fissure, partir du tableau « Le tableau de départ » du chapitre 10, qui renvoie au bon chapitre.

*Contrôle* : le chapitre 14 dit quand la formule ne s'applique plus. Le lire avant de s'en servir.

= Refaire les calculs

*Objectif* : par exemple, après un changement dans le calcul des murs du site.

*Résultat attendu* : `donnees/site_calcules.json`, `donnees/resultats_calcules.json` et les figures, à jour.

+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : la ligne qui commence par `{'ep': 0.15` doit donner `'tmin': 0.1074…`. C'est l'épaisseur de Milankovitch, 0,1075 fois le rayon.

= Calculer une autre cheminée

*Objectif* : remplacer la cheminée d'exemple par une cheminée relevée.

*Résultat attendu* : `donnees/cheminee_calcules.json`, puis les tableaux et la figure du chapitre 9.

+ Ouvrir `donnees/cheminee.json`. La hauteur est `"h": 37`, le diamètre intérieur en tête `"bouche": 1.75`, le fruit `"fruit": 0.05`. Chaque palier de `"parois"` donne une hauteur et une épaisseur, en mètres : `[4.5, 0.72]`.
+ Changer aussi le vent de base, `"vb": 26`, d'après la carte de l'annexe nationale.
+ Pour garder l'exemple, copier plutôt `donnees/photo.json` sous un autre nom, par exemple `donnees/essai.json`, puis lancer, depuis le dossier de la note : `../../.venv/Scripts/python.exe python/cheminee.py essai`. Le résultat est dans `donnees/essai_calcules.json`.
+ Lancer `just calculs`, puis, à la racine de CalcDiag, `just croquis-theorie "cheminee anneau"` et `just note-maconnerie`.

*Contrôle de qualité* : avec les valeurs d'origine, `donnees/cheminee_calcules.json` donne `"W": 3019.4…` (poids, en kN) et `"f1": 0.957…` (fréquence, en Hz). Les phrases qui citent 37 m, les 12 cm par palier et l'origine des dimensions s'écrivent à la main, comme les cotes de hauteur et de diamètre du croquis. Ce calcul ne remplace pas celui d'un bureau d'études.

= Refaire les croquis

*Objectif* : mettre à jour un croquis, par exemple après avoir changé une cote ou une charge.

*Résultat attendu* : `images/croquis_<nom>.svg`.

+ À la racine de CalcDiag, lancer `just croquis-theorie arc`. Rhino 9 s'ouvre, puis se ferme seul. Sans nom, tous les croquis des deux notes sont refaits, en une minute environ.
+ Lancer `just note-maconnerie`.

*Contrôle de qualité* : la commande affiche `OK Rhino`, puis `Cotes posées`. Elle s'arrête si l'image et le modèle sont décalés de plus de 0,4 % : une cote serait fausse. Regarder ensuite chaque croquis dans la note.

Les formes sont dans `travail/outils/croquis_theorie.py`, les cotes et les diagrammes dans `travail/outils/cotes_theorie.py`.

= Contrôler le site contre le livre

*Objectif* : vérifier que la page Mur retrouve toujours les exemples 5.2 et 5.4.

*Résultat attendu* : une liste de valeurs, dans le terminal.

+ Depuis la racine de CalcDiag, lancer `npm --prefix web run controle`.

*Contrôle* : dix lignes « Mur | Eurocode 6, exemple … », toutes à moins de 2 %, et aucune faute à la fin.

= Corriger un exemple du livre

*Objectif* : par exemple, si une nouvelle édition du guide change un résultat.

*Résultat attendu* : la note et le contrôle du site avec la nouvelle valeur.

+ Ouvrir `donnees/exemples_livre.json`. Pour le mur 1, en tête, la valeur est `"phi": 0.90`.
+ Changer la valeur, puis lancer `just calculs` et `just rapport`.

*Contrôle* : relire le chapitre 13. Les nombres des tableaux changent seuls, les mots « retrouvé » et « non retrouvé » s'écrivent à la main.

#metadata((
  titre: "Mode d'emploi de la note « Théorie de la maçonnerie »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: "1.0",
  sujet: "Lire la note, refaire les calculs, les contrôler.", mots_cles: ("mode d'emploi", "maçonnerie", "Typst"),
)) <pdfmeta>
