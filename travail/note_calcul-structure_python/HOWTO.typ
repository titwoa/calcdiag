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
+ Lancer `..\..\..\.venv\Scripts\python.exe verifier.py fiches/poutre_bois.toml`.

*Contrôle* : on lit « Flexion 0.92 OK », « Cisaillement 0.36 OK », « Flèche, L/250 1.10 NON ».

= Choisir un profilé de renfort

*Objectif* : trouver le profilé le plus léger qui soulage une poutre en bois.

*Résultat attendu* : la liste des profilés essayés, avec la cause de chaque refus, et le premier qui passe.

+ Dans `exemples/fiches`, copier `renfort.toml` sous un autre nom, par exemple `mon_renfort.toml`, et changer les valeurs. `hauteur_max` est le passage dont on dispose sous la poutre.
+ Lancer `..\..\..\.venv\Scripts\python.exe choisir_renfort_bois.py fiches/mon_renfort.toml`.
+ `familles` dit quels profilés essayer. Les U (UPE, UPN) sont au catalogue, mais écartés : un U seul sous une poutre se vrille.
+ Pour un moisage, un U de chaque côté du bois, partir de `moises.toml` : `nombre = 2` et `familles = ["UPE"]`.
+ Pour d'autres profilés, ajouter des lignes à `catalogues/profiles_acier.csv`.

*Contrôle* : avec le modèle non modifié, la dernière ligne est « HE 140 A 0.75 Flèche, L/250 OK ». Avec `moises.toml`, elle est « UPE 120 0.93 Flèche, L/250 OK ». C'est un point de départ : éclisse, boulons, appuis et étaiement restent à calculer.

= Calculer un élément à partir d'un fichier de données

*Objectif* : par exemple, vérifier une poutre relevée sur place, sans toucher au programme.

*Résultat attendu* : ses taux dans le terminal.

+ Aller dans le dossier : `cd exemples`.
+ Copier le modèle : `Copy-Item fiches/poutre_bois.toml fiches/ma_poutre.toml`. Pour du béton armé, partir de `poutre_ba.toml`.
+ Ouvrir `ma_poutre.toml` et changer les valeurs, en m, kN et kPa, avec un point décimal. Noter après `#` d'où vient chacune.
+ Lancer `..\..\..\.venv\Scripts\python.exe verifier.py fiches/ma_poutre.toml`.
+ Pour taper soi-même les calculs : `..\..\..\.venv\Scripts\python.exe -i donnees.py fiches/ma_poutre.toml`, puis par exemple `1.35 * d.charges.g`. `quit()` pour sortir.

*Contrôle* : avec le modèle non modifié, on lit « Flexion 0.92 OK », « Cisaillement 0.36 OK », « Flèche, L/250 1.10 NON ». Un message `has no attribute` donne le nom de la valeur qui manque ; `TOMLDecodeError`, la ligne mal écrite, souvent une virgule à la place d'un point.

= Imprimer la fiche d'un calcul

*Objectif* : garder ou transmettre la trace d'un calcul.

*Résultat attendu* : dans `exemples/resultats`, un fichier par calcul, par exemple `2027-01-01_poutre_bois_verifier.md`. Il donne le projet, l'objet, les données et leur origine, les résultats, ce qui n'est pas vérifié, et la place du relecteur.

+ Remplir une fois `exemples/projet.toml` : nom du projet, lieu, auteur.
+ Dans la fiche de données, remplir `[objet]` : `repere = "P1"`, `designation = "poutre du 1er étage, séjour"`.
+ Lancer le calcul. Le dernier mot affiché est le nom de la fiche écrite.
+ L'ouvrir avec le Bloc-notes et l'imprimer. Pour Word : `pandoc resultats/2027-01-01_poutre_bois_verifier.md -o P1.docx`.

*Contrôle* : la conclusion, en gras, ouvre les résultats. Dans Word, la fiche tient sur une page, ou deux si la liste des essais est longue. Les valeurs et les remarques sont celles de la fiche de données. Le même calcul, relancé le même jour, remplace la fiche ; un autre jour, il en écrit une nouvelle.

= Trouver les armatures d'une poutre ou d'une dalle

*Objectif* : connaître la section d'acier qu'il faut en flexion, et les barres ou les treillis possibles. Sur l'ordinateur ou sur un téléphone.

*Résultat attendu* : le moment, la section en cm², quelques choix.

+ Sur un téléphone : installer une application Python, par exemple Pydroid 3 sur Android, a-Shell sur iPhone, et y copier le dossier `exemples` entier.
+ Dans `fiches`, copier `poutre_ba.toml` ou `dalle_ba.toml` sous un autre nom, par exemple `poutre_P1.toml`, et changer les valeurs. Pour la poutre, `As` n'est pas lu. Pour la dalle, garder `b = 1.00` : les charges en kN/m² s'écrivent telles quelles.
+ Dans le terminal, depuis `exemples`, lancer `python choisir_armatures_poutre.py fiches/poutre_P1.toml`, ou `python choisir_treillis_dalle.py fiches/dalle_ba.toml`. Sur cet ordinateur, remplacer `python` par `..\..\..\.venv\Scripts\python.exe`.
+ Pour une barre ou un panneau de plus, ajouter une ligne à `catalogues/barres_ha.csv` ou `catalogues/treillis_soudes.csv`.

*Contrôle* : avec `poutre_ba.toml` non modifié, on lit « Moment 132.2 kN·m », « Acier, mini 7.27 cm² », « 3 HA20 9.42 cm² ». Avec `dalle_ba.toml`, « Acier, mini 3.00 cm² par m », puis « ST 35 3.85 ». Les programmes ont été lancés sur ordinateur, pas encore sur un téléphone.

= Calculer les charges d'un plancher

*Objectif* : trouver les charges au m² d'un plancher dont on connaît les couches.

*Résultat attendu* : le poids de chaque couche, puis `g` et `q` en kN/m².

+ Dans `exemples/fiches`, copier `plancher.toml` sous un autre nom, par exemple `plancher_R1.toml`. Écrire l'épaisseur de chaque couche en m ; son nom doit être celui de `catalogues/poids_volumiques.csv`.
+ Depuis `exemples`, lancer `..\..\..\.venv\Scripts\python.exe calculer_charges_plancher.py fiches/plancher_R1.toml`.
+ Recopier `g` et `q` dans la fiche de la solive.

*Contrôle* : avec la fiche non modifiée, on lit « g, permanente 0.53 » et « q, exploitation 2.00 ». Un matériau absent du catalogue arrête le calcul avec son nom : `KeyError`.

= Choisir une section de bois

*Objectif* : trouver la section du commerce qui convient à une solive ou une poutre neuve.

*Résultat attendu* : les trois sections qui passent avec le moins de bois.

+ Dans `exemples/fiches`, copier `solive_bois.toml` sous un autre nom, par exemple `solive_S1.toml`, et changer la portée, l'entraxe, les charges en kN/m², le bois.
+ Depuis `exemples`, lancer `..\..\..\.venv\Scripts\python.exe choisir_section_bois.py fiches/solive_S1.toml`.

*Contrôle* : avec la fiche non modifiée, la première ligne est « 50 × 200 mm 0.73 Flèche, L/250 ». Les vibrations ne sont pas vérifiées.

= Changer un programme

*Objectif* : par exemple, changer le coefficient de durée `kmod` dans `poutre.py`. Pour un autre bois, le programme ne change pas : il suffit de la fiche.

*Résultat attendu* : le programme modifié, et la note qui en montre le nouveau texte.

+ Modifier le fichier dans `exemples/`. Garder des lignes de 62 caractères au plus : elles tiennent alors dans une colonne.
+ Lancer `just tests`.
+ Lancer `just calculs`, puis `just rapport`.

*Contrôle* : `just tests` finit par « 12 passed ». Relire ensuite les nombres écrits dans le texte : ceux des captures changent seuls, pas tous ceux des phrases.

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

+ Dans `python/captures.py`, ajouter une ligne à la liste `CAPTURES`, sur le modèle de `"lot": ["python trouver_portee_bois.py"],`.
+ Lancer `just calculs`.
+ Dans la note, écrire par exemple `#ecran("lot", [Ma légende.])`.

Pour montrer des lignes tapées dans Python ouvert, ajouter plutôt une entrée à `SESSIONS`, sur le modèle de `"session"`.

*Contrôle* : ouvrir l'image. Elle ne doit montrer ni nom de client, ni mot de passe, ni dossier personnel : le dépôt est public.

= Refaire les images de CalcDiag

*Objectif* : remettre à jour les quatre écrans du chapitre 10, quand la page Solive du site a changé.

*Résultat attendu* : `images/captures/calcdiag_saisie.png`, `_verdict`, `_renfort` et `_boulons`.

+ À la racine de CalcDiag, lancer `just web`.
+ Dans le dossier de la note, lancer `just calcdiag`. Le programme remplit la page et la photographie, sans ouvrir de fenêtre.
+ Lancer `just rapport`.

*Contrôle* : la commande affiche « 1,10 Dépassé : flèche », puis « 0,80 Vérifié ». Si un nombre change, corriger aussi le chapitre 10, où ils sont écrits à la main.

#metadata((
  titre: "Mode d'emploi de la note « Calculer une structure avec Python »", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: "1.0",
  sujet: "Lire la note, refaire les calculs, les contrôler.", mots_cles: ("mode d'emploi", "Python", "Typst"),
)) <pdfmeta>
