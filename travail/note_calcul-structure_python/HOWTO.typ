#import "../assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "Calculer une structure avec Python",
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

Les commandes se lancent dans un terminal ouvert dans le dossier `travail/note_calcul-structure_python` de CalcDiag.

= Lancer un programme d'exemple

*Objectif* : par exemple, vérifier la poutre en bois de la note.

*Résultat attendu* : trois taux dans le terminal.

+ Aller dans le dossier : `cd exemples`.
+ Lancer `..\..\..\.venv\Scripts\python.exe calcul.py poutre_bois.toml`.

*Contrôle* : on lit « Flexion 0.92 OK », « Cisaillement 0.36 OK », « Flèche, L/250 1.10 NON ».

= Choisir un profilé de renfort

*Objectif* : trouver le profilé le plus léger qui soulage une poutre en bois.

*Résultat attendu* : la liste des profilés essayés, avec la cause de chaque refus, et le premier qui passe.

+ Dans `exemples`, copier `renfort.toml` sous un autre nom, par exemple `mon_renfort.toml`, et changer les valeurs. `hauteur_max` est le passage dont on dispose sous la poutre.
+ Lancer `..\..\..\.venv\Scripts\python.exe renfort.py mon_renfort.toml`.
+ Pour d'autres profilés, ajouter des lignes à `catalogue_acier.csv`.

*Contrôle* : avec le modèle non modifié, la dernière ligne est « HE 140 A 0.75 Flèche, L/250 OK ». C'est un point de départ : éclisse, boulons, appuis et étaiement restent à calculer.

= Calculer un élément à partir d'un fichier de données

*Objectif* : par exemple, vérifier une poutre relevée sur place, sans toucher au programme.

*Résultat attendu* : ses taux dans le terminal.

+ Aller dans le dossier : `cd exemples`.
+ Copier le modèle : `Copy-Item poutre_bois.toml ma_poutre.toml`. Pour du béton armé, partir de `poutre_ba.toml` ; pour une poutrelle métallique continue, de `continue.toml`.
+ Ouvrir `ma_poutre.toml` et changer les valeurs, en m, kN et kPa, avec un point décimal. Noter après `#` d'où vient chacune.
+ Lancer `..\..\..\.venv\Scripts\python.exe calcul.py ma_poutre.toml`.
+ Pour taper soi-même les calculs : `..\..\..\.venv\Scripts\python.exe -i donnees.py ma_poutre.toml`, puis par exemple `1.35 * d.charges.g`. `quit()` pour sortir.

*Contrôle* : avec le modèle non modifié, on lit « Flexion 0.92 OK », « Cisaillement 0.36 OK », « Flèche, L/250 1.10 NON ». Un message `has no attribute` donne le nom de la valeur qui manque ; `TOMLDecodeError`, la ligne mal écrite, souvent une virgule à la place d'un point.

= Trouver les aciers d'une poutre, sur un téléphone

*Objectif* : connaître la section d'acier qu'il faut en flexion, et les barres possibles.

*Résultat attendu* : le moment, la section en cm², deux à quatre choix de barres.

+ Installer une application Python : par exemple Pydroid 3 sur Android, a-Shell sur iPhone.
+ Copier dans un même dossier du téléphone `aciers.py`, `donnees.py` et `poutre_ba.toml`, pris dans `exemples/`.
+ Changer les valeurs de `poutre_ba.toml` : portée, `b`, `h`, `d`, charges, béton. `As` n'est pas lu.
+ Dans le terminal de l'application, aller dans ce dossier et lancer `python aciers.py poutre_ba.toml`. Sur l'ordinateur, depuis `exemples` : `..\..\..\.venv\Scripts\python.exe aciers.py poutre_ba.toml`.

*Contrôle* : avec le modèle non modifié, on lit « Moment 132.2 kN·m », « Acier, mini 7.27 cm² », « 3 HA20 9.42 cm² ». Le programme a été lancé sur ordinateur, pas encore sur un téléphone.

= Changer un programme

*Objectif* : par exemple, changer le coefficient de durée `kmod` dans `poutre.py`. Pour un autre bois, le programme ne change pas : il suffit de la fiche.

*Résultat attendu* : le programme modifié, et la note qui en montre le nouveau texte.

+ Modifier le fichier dans `exemples/`. Garder des lignes de 62 caractères au plus : elles tiennent alors dans une colonne.
+ Lancer `just tests`.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : `just tests` finit par « 13 passed ». Relire ensuite les nombres écrits dans le texte : ceux des captures changent seuls, pas tous ceux des phrases.

= Refaire les croquis

*Objectif* : mettre à jour un croquis, par exemple après avoir changé une cote ou une charge.

*Résultat attendu* : `images/croquis_<nom>.svg`.

+ À la racine de CalcDiag, lancer `just croquis-theorie poutre`. Rhino 9 s'ouvre, puis se ferme seul. Sans nom, tous les croquis des deux notes sont refaits, en une minute environ.
+ Lancer `just note-python`.

*Contrôle de qualité* : la commande affiche `OK Rhino`, puis `Cotes posées`. Elle s'arrête si l'image et le modèle sont décalés de plus de 0,4 % : une cote serait fausse. Regarder ensuite chaque croquis dans la note.

Les formes sont dans `travail/outils/croquis_theorie.py`, les cotes et les diagrammes dans `travail/outils/cotes_theorie.py`.

= Ajouter une capture d'écran

*Objectif* : montrer une nouvelle commande dans la note. L'outil, pyclishot, ne sert qu'à celui qui écrit la note : il refait toutes les images d'un coup. Le lecteur n'en a pas besoin.

*Résultat attendu* : une image dans `images/captures/`.

+ Dans `python/captures.py`, ajouter une ligne à la liste `CAPTURES`, sur le modèle de `"section": ["python section_ba.py"],`.
+ Lancer `just calculs`.
+ Dans la note, écrire par exemple `#ecran("section", [Ma légende.])`.

Pour montrer des lignes tapées dans Python ouvert, ajouter plutôt une entrée à `SESSIONS`, sur le modèle de `"session"`.

*Contrôle* : ouvrir l'image. Elle ne doit montrer ni nom de client, ni mot de passe, ni dossier personnel : le dépôt est public.

#metadata((
  titre: "Mode d'emploi de la note « Calculer une structure avec Python »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: "1.0",
  sujet: "Lire la note, refaire les calculs, les contrôler.", mots_cles: ("mode d'emploi", "Python", "Typst"),
)) <pdfmeta>
