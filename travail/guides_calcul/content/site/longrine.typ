// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Longrine de répartition sur poutrelles"; <s-longrine>

#vous-etes-ici(<s-longrine>)

#ouverture-site("longrine", [#"Des profilés posés en travers d’un plancher à poutrelles et hourdis, sous les pieds d’une machine, pour partager la charge.";], [#"Longrine de répartition sur poutrelles";], [#"Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5) ; résistances données par le fabricant des poutrelles";])


#"Dans un plancher à poutrelles et hourdis, la dalle est trop mince pour partager une charge lourde : un pied de machine charge presque une seule poutrelle. Une longrine, c’est-à-dire un profilé raide posé en travers, répartit ce pied sur plusieurs poutrelles.";

#"Le partage n’est jamais égal. Le profilé plie un peu, et les poutrelles du milieu reçoivent toujours plus que celles des bouts. La page calcule ce partage, puis vérifie la poutrelle la plus chargée et le profilé.";

== #"Le calcul, pas à pas";

#"Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture : une machine de 4 × 20 kN sur deux HE 300 B de 6,60 m. Les vôtres sont dans « Note de calcul ».";

=== #"1. Les raideurs";

#"Chaque poutrelle s’enfonce comme un ressort sous la longrine. Plus on est près d’un mur, plus ce ressort est raide.";

#calculs-site((([#"Raideur d’une poutrelle, sous une longrine";], [#"k = 3 E";#sub[#"cm";];#" I L / (y² (L − y)²)";], [#"E";#sub[#"cm";];#" I = 3 320 kN·m²";#linebreak();#"L = 5 m";#linebreak();#"y : distance de la longrine au mur, 2 m";], [#"3 × 3 320 kN·m² × 5,00 / (2,00² × 3,00²)";], [#strong[#"= 1 383 kN/m";];]),
  ([#"Rigidité de la longrine";], [#"E I";#sub[#"y";];#" du profilé";], [#"HE 300 B";#linebreak();#"acier : 210 000 MPa";], [#"210 000 MPa × 25 166 cm⁴";], [#strong[#"= 52 848 kN·m²";];]),))

#astuce-exemple[#"Poutrelle : E";#sub[#"cm";];#" I = 3 320 kN·m². Longrine : E I";#sub[#"y";];#" = 52 848 kN·m², soit 16 fois plus.";]

#"La page prend la poutrelle non fissurée et sans fluage : plus raide, elle partage moins, ce qui est prudent. Avec deux longrines, elle compte aussi l’effet de l’une sur l’autre.";

=== #"2. Le partage";

#"La longrine est calculée comme une poutre posée sur ces ressorts, sans y être attachée. Une poutrelle dont le profilé se décolle ne compte plus.";

#calculs-site((([#"Somme des réactions d’une longrine";], [#"pieds + poids de la longrine";], [#"deux pieds de 20 kN";#linebreak();#"poids : 1,15 kN/m";#linebreak();#"longueur = 6,6 m";], [#"20,0 + 20,0 + 1,15 × 6,60";], [#strong[#"= 47,6 kN";];]),
  ([#"Réactions de la poutrelle la plus chargée";], [#"R";#sub[#"max";];#", la plus grande des réactions, la machine étant centrée sur une poutrelle ou entre deux";], [#"k = 1 383 kN/m";#linebreak();#"E I";#sub[#"y";];#" = 52 848 kN·m²";#linebreak();#"écart des poutrelles = 59,5 cm";], [#"machine centrée sur une poutrelle ; une valeur par longrine";], [#strong[#"= 4,6 ; 4,6 kN";];]),))

#astuce-exemple[#"Une longrine porte 2 × 20 kN et son poids, 7,6 kN. 11 poutrelles travaillent ; la plus chargée reçoit ";#strong[#"4,6 kN";];#" par longrine, au lieu de 20.";]

=== #"3. La poutrelle la plus chargée";

#"Elle porte sa bande de plancher, le stockage autour, et une réaction sous chaque longrine. Les vérifications sont celles de l’onglet Plancher poutrelles-hourdis.";

#calculs-site((([#"Flexion de la poutrelle";], [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd,u";];#", avec 1,35 g et 1,5 R";], [#"g = (2,94 kN/m² + 1 kN/m²) × 59,5 cm";#linebreak();#"R = 4,6 ; 4,6 kN";#linebreak();#"M";#sub[#"Rd,u";];#" = 16,77 kN·m";], [#"3,16 kN/m sur 5,00 m, et 7,0 kN à 2,00 m, 7,0 kN à 3,00 m : 23,8 / 16,77 kN·m";], [#strong[#"= 1,42";];]),
  ([#"Service, longue durée";], [#"M";#sub[#"qp";];#" / M";#sub[#"fi,qp";];#", la machine comptée entière";], [#"charges non majorées";#linebreak();#"M";#sub[#"fi,qp";];#" = 10,96 kN·m";], [#"16,6 / 10,96 kN·m";], [#strong[#"= 1,52";];]),
  ([#"Retrait à venir de la dalle";], [#"courbure ε";#sub[#"reste";];#" χ h";#sub[#"f";];#" e / I, puis flèche = courbure × L² / 8";], [#"plancher de 25 ans";#linebreak();#"h";#sub[#"f";];#" = 4 cm";#linebreak();#"I = 10 549 cm⁴";], [#"0,002 ‰ ; e = 3,3 cm";], [#strong[#"= 0,05 mm";];]),))

#astuce-exemple[#"Flexion : 23,8 / 16,8 = ";#strong[#"1,42";];#". Longue durée : 16,6 / 11,0 = ";#strong[#"1,52";];#". Sans longrine, le taux serait de 5,82.";]

=== #"4. La longrine";

#calculs-site((([#"Flexion et déversement du profilé";], [#"1,5 M / (χ";#sub[#"LT";];#" W f";#sub[#"y";];#"), sur toute la longueur du profilé";], [#"HE 300 B, S235";#linebreak();#"longueur non tenue = 6,6 m";], [#"classe 1 ; χ";#sub[#"LT";];#" = 0,86 ; 26,2 / 378,1 kN·m";], [#strong[#"= 0,07";];]),
  ([#"Âme sous un pied";], [#"1,5 Q / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#")";], [#"Q = 20 kN";#linebreak();#"platine = 20 cm";#linebreak();#"t";#sub[#"w";];#" = 11 mm";], [#"l";#sub[#"y";];#" = 436 mm ; χ";#sub[#"F";];#" = 1,00 ; 30,0 / 1 128,2 kN";], [#strong[#"= 0,03";];]),))

#astuce-exemple[#"Flexion du profilé : ";#strong[#"0,07";];#". Il est choisi pour sa raideur, pas pour sa résistance.";]

=== #"5. Le verdict";

#"On garde le taux le plus élevé, poutrelle ou longrine.";

#astuce-exemple[#"Taux de ";#strong[#"1,52";];#" : la charge est mieux partagée, mais le plancher ne tient pas encore. La page accepterait 5,7 kN par pied.";]

== #"Cas particuliers";

=== #"Quand la longrine ne suffit pas";

#"Allonger le profilé aide d’abord beaucoup, puis presque plus : ses bouts se soulèvent. S’il reste un dépassement, posez les profilés dans l’autre sens, de mur à mur, sans toucher le plancher. Les murs portent alors la machine : voir l’onglet Poutre en profilé.";

=== #"Plusieurs machines";

#"Deux machines voisines chargent les mêmes poutrelles. La page n’en étudie qu’une : saisissez le reste dans « Stockage autour », ou faites calculer l’ensemble.";

=== #"Une dalle pleine";

#"Une dalle pleine partage déjà la charge par ses aciers en travers. Voir l’onglet Plancher dalle pleine : ce calcul-ci ne lui convient pas.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La poutrelle";];#", sa référence et son entraxe : tout repose sur les valeurs du fabricant.";], [#strong[#"La position des poutrelles";];#" sous le revêtement, pour caler la longrine au bon endroit.";], [#strong[#"La planéité du sol";];#" : un vide sous le profilé annule le partage.";], [#strong[#"Le poids et les pieds de la machine";];#", d’après sa fiche.";])

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Poutrelle";], [#"Rapprocher la machine d’un mur ; profilé plus raide ; profilés de mur à mur ; étais ou poutre sous le plancher";], [#"Longrine";], [#"Profilé plus fort ; platine plus longue ou raidisseurs";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Machine à 4 pieds, 2 longrines";


#donnees-site((([#"Longueur des longrines";], [#"6,6 m";], [#"Combe : projet de renfort";]), ([#"Hauteur h";], [#"300 mm";], [#"Catalogue ArcelorMittal : HE 300 B, profilé du projet de renfort";]), ([#"Largeur b";], [#"300 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Âme tw";], [#"11 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Semelle tf";], [#"19 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Congé r";], [#"27 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Épaisseur perdue par la rouille, par face";], [#"0 mm";], [#"Projet : profilé neuf";]), ([#"Portée des poutrelles";], [#"5 m";], [#"Combe : portée du plancher des bureaux, au mètre laser";]), ([#"Entraxe des poutrelles";], [#"59,5 cm";], [#"Combe : scanner et radar, et DTA KP1";]), ([#"Hauteur totale";], [#"20 cm";], [#"DTA KP1 : entrevous de 16 cm et dalle de 4 cm";]), ([#"Dalle de compression";], [#"4 cm";], [#"Combe : mesurée dans quatre percements";]), ([#"Poids du plancher nu";], [#"2,94 kN/m²";], [#"DTA KP1, tableau 3";]), ([#"Poids du revêtement";], [#"1 kN/m²";], [#"Combe : revêtement vu en sondage";]), ([#"Béton coulé sur place, fck";], [#"25 MPa";], [#"DTA KP1 : minimum demandé ; les carottes donnent davantage";]), ([#"Âge du plancher";], [#"25 ans";], [#"Combe : âge du bâtiment, d’après la date de construction";]), ([#"MRd,u";], [#"16,77 kN·m";], [#"DTA KP1, tableau 3";]), ([#"Mfi,c";], [#"12,53 kN·m";], [#"DTA KP1, tableau 3";]), ([#"Mfi,qp";], [#"10,96 kN·m";], [#"DTA KP1, tableau 3";]), ([#"Inertie I";], [#"10549 cm⁴";], [#"DTA KP1, tableau 3";]), ([#"Vwu";], [#"18,75 kN";], [#"DTA KP1, tableau 3";]), ([#"Vcu";], [#"19,44 kN";], [#"DTA KP1, tableau 3";]), ([#"Vpu";], [#"14,41 kN";], [#"DTA KP1, tableau 3";]), ([#"Charge répartie";], [#"0 kN/m²";], [#"Exemple : plancher vide autour de la machine";]), ([#"Charge par pied";], [#"20 kN";], [#"Combe : presse de 80 kN sur quatre pieds, fiche du constructeur";]), ([#"Côté de la platine";], [#"20 cm";], [#"Combe : platine relevée sur une machine identique";]), ([#"Écart entre les deux longrines";], [#"1 m";], [#"Combe : écart entre les pieds de la presse, plan d’implantation";]), ([#"Écart entre les pieds d’une longrine";], [#"1,6 m";], [#"Combe : écart entre les pieds de la presse, plan d’implantation";]), ([#"Centre de la charge, depuis le mur gauche";], [#"2,5 m";], [#"Calcul : le milieu de la portée";]), ([#"Part de longue durée ψ₂";], [#"0,8";], [#"EN 1990, tableau A1.1 : stockage, retenu pour une machine qui reste en place";]), ([#"Talon des poutrelles";], [#"Sain";], [#"Exemple : à constater en sous-face";]), ([#"Nuance d’acier";], [#"S235";], [#"Choix prudent : la plus basse des nuances courantes";]),))


#dessin-site("longrine-machine-plan.svg", [#"Vue en plan";])


#dessin-site("longrine-machine-coupe.svg", [#"Coupe le long d’une longrine";])


#dessin-site("longrine-machine-longueurs.svg", [#"Quelle longueur donner aux longrines ?";])


#dessin-site("longrine-machine-gP.svg", [#"Ce que subit la poutrelle la plus chargée";])


#calcul-site(((titre: [#"1. Raideurs";]),
  (nom: [#"Raideur d’une poutrelle, sous une longrine";], formule: [#"k = 3 E";#sub[#"cm";];#" I L / (y² (L − y)²)";], valeurs: [#"3 × 3 320 kN·m² × 5,00 / (2,00² × 3,00²)";], resultat: [#"1 383 kN/m";]),
  (nom: [#"Rigidité de la longrine";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Poids de la longrine";], formule: [#"γ A";], valeurs: [#"77,0 kN/m³ × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (titre: [#"2. Partage entre les poutrelles";]),
  (nom: [#"Somme des réactions d’une longrine";], formule: [#"Σ R = pieds + poids de la longrine";], valeurs: [#"20,0 + 20,0 + 1,15 × 6,60";], resultat: [#"47,6 kN";]),
  (nom: [#"Réactions de la poutrelle la plus chargée";], formule: [#"R";#sub[#"max";];#", poutre sur appuis élastiques, sans soulèvement";], valeurs: [#"le plus défavorable : machine centrée sur une poutrelle";], resultat: [#"4,6 ; 4,6 kN";]),
  (titre: [#"3. La poutrelle la plus chargée";]),
  (nom: [#"Flexion de la poutrelle";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd,u";];#", avec 1,35 g et 1,5 R";], valeurs: [#"3,16 kN/m sur 5,00 m, et 7,0 kN à 2,00 m, 7,0 kN à 3,00 m : 23,8 / 16,77 kN·m";], resultat: [#"1,42";]),
  (nom: [#"Effort tranchant de la poutrelle";], formule: [#"V";#sub[#"Ed";];#" / min(V";#sub[#"wu";];#" ; V";#sub[#"cu";];#" ; V";#sub[#"pu";];#")";], valeurs: [#"14,9 / 14,41 kN";], resultat: [#"1,03";]),
  (nom: [#"Service, charge entière";], formule: [#"M";#sub[#"ser";];#" / M";#sub[#"fi,c";];], valeurs: [#"16,6 / 12,53 kN·m";], resultat: [#"1,33";]),
  (nom: [#"Service, longue durée";], formule: [#"M";#sub[#"qp";];#" / M";#sub[#"fi,qp";];#", machine comptée entière";], valeurs: [#"16,6 / 10,96 kN·m";], resultat: [#"1,52";]),
  (nom: [#"Retrait à venir de la dalle";], formule: [#"ε";#sub[#"reste";];#" χ h";#sub[#"f";];#" e / I, puis L² / 8";], valeurs: [#"0,002 ‰ ; e = 3,3 cm";], resultat: [#"0,05 mm";]),
  (nom: [#"Flèche ajoutée";], formule: [#"sous R, ψ";#sub[#"2";];#" q et le retrait à venir, module E";#sub[#"cm";];#" / (1 + φ) ; limite L / 500";], valeurs: [#"φ = 0,97 ; 13,6 / 10,0 mm";], resultat: [#"1,36";]),
  (nom: [#"Pour comparer : sans longrine";], formule: [#"un pied entier par poutrelle";], valeurs: [], resultat: [#"5,82";]),
  (titre: [#"4. La longrine";]),
  (nom: [#"Flexion et déversement du profilé";], formule: [#"1,5 M / (χ";#sub[#"LT";];#" W f";#sub[#"y";];#" / γ";#sub[#"M0";];#")";], valeurs: [#"classe 1 ; χ";#sub[#"LT";];#" = 0,86 ; 26,2 / 378,1 kN·m";], resultat: [#"0,07";]),
  (nom: [#"Effort tranchant du profilé";], formule: [#"1,5 V / (A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#"))";], valeurs: [#"21,7 / 643,5 kN";], resultat: [#"0,03";]),
  (nom: [#"Âme sous un pied";], formule: [#"1,5 Q / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 436 mm ; χ";#sub[#"F";];#" = 1,00 ; 30,0 / 1 128,2 kN";], resultat: [#"0,03";]),))


#verifs-site((([#"Flexion";], [#"MRd,u du fabricant";], [#"23,8 pour 16,8 kN·m";], 1.4209), ([#"Effort tranchant";], [#"plus petit de Vwu, Vcu, Vpu";], [#"14,9 pour 14,4 kN";], 1.0327), ([#"Traction en service, charge entière";], [#"Mfi,c du fabricant";], [#"16,6 pour 12,5 kN·m";], 1.3263), ([#"Traction en service, longue durée";], [#"Mfi,qp du fabricant";], [#"16,6 pour 11 kN·m";], 1.5163), ([#"Flèche ajoutée";], [#"L/500";], [#"13,6 pour 10 mm";], 1.3571), ([#"Flexion et déversement du profilé";], [#"EN 1993-1-1, 6.3.2.2";], [#"26,2 pour 378 kN·m";], 0.0692), ([#"Effort tranchant du profilé";], [#"EN 1993-1-1, 6.2.6";], [#"21,7 pour 643 kN";], 0.0336), ([#"Âme sous un pied";], [#"EN 1993-1-5, 6";], [#"30 pour 1128,2 kN";], 0.0266),))


=== #"2 pieds, 1 longrine";


Avec les mêmes données.


#dessin-site("longrine-paire-plan.svg", [#"Vue en plan";])


#dessin-site("longrine-paire-coupe.svg", [#"Coupe le long d’une longrine";])


#dessin-site("longrine-paire-longueurs.svg", [#"Quelle longueur donner aux longrines ?";])


#dessin-site("longrine-paire-gP.svg", [#"Ce que subit la poutrelle la plus chargée";])


#calcul-site(((titre: [#"1. Raideurs";]),
  (nom: [#"Raideur d’une poutrelle, sous une longrine";], formule: [#"k = 3 E";#sub[#"cm";];#" I L / (y² (L − y)²)";], valeurs: [#"3 × 3 320 kN·m² × 5,00 / (2,50² × 2,50²)";], resultat: [#"1 275 kN/m";]),
  (nom: [#"Rigidité de la longrine";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Poids de la longrine";], formule: [#"γ A";], valeurs: [#"77,0 kN/m³ × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (titre: [#"2. Partage entre les poutrelles";]),
  (nom: [#"Somme des réactions d’une longrine";], formule: [#"Σ R = pieds + poids de la longrine";], valeurs: [#"20,0 + 20,0 + 1,15 × 6,60";], resultat: [#"47,6 kN";]),
  (nom: [#"Réactions de la poutrelle la plus chargée";], formule: [#"R";#sub[#"max";];#", poutre sur appuis élastiques, sans soulèvement";], valeurs: [#"le plus défavorable : machine centrée sur une poutrelle";], resultat: [#"4,9 kN";]),
  (titre: [#"3. La poutrelle la plus chargée";]),
  (nom: [#"Flexion de la poutrelle";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd,u";];#", avec 1,35 g et 1,5 R";], valeurs: [#"3,16 kN/m sur 5,00 m, et 7,3 kN à 2,50 m : 19,0 / 16,77 kN·m";], resultat: [#"1,13";]),
  (nom: [#"Effort tranchant de la poutrelle";], formule: [#"V";#sub[#"Ed";];#" / min(V";#sub[#"wu";];#" ; V";#sub[#"cu";];#" ; V";#sub[#"pu";];#")";], valeurs: [#"11,6 / 14,41 kN";], resultat: [#"0,80";]),
  (nom: [#"Service, charge entière";], formule: [#"M";#sub[#"ser";];#" / M";#sub[#"fi,c";];], valeurs: [#"13,4 / 12,53 kN·m";], resultat: [#"1,07";]),
  (nom: [#"Service, longue durée";], formule: [#"M";#sub[#"qp";];#" / M";#sub[#"fi,qp";];#", machine comptée entière";], valeurs: [#"13,4 / 10,96 kN·m";], resultat: [#"1,22";]),
  (nom: [#"Retrait à venir de la dalle";], formule: [#"ε";#sub[#"reste";];#" χ h";#sub[#"f";];#" e / I, puis L² / 8";], valeurs: [#"0,002 ‰ ; e = 3,3 cm";], resultat: [#"0,05 mm";]),
  (nom: [#"Flèche ajoutée";], formule: [#"sous R, ψ";#sub[#"2";];#" q et le retrait à venir, module E";#sub[#"cm";];#" / (1 + φ) ; limite L / 500";], valeurs: [#"φ = 0,97 ; 7,6 / 10,0 mm";], resultat: [#"0,76";]),
  (nom: [#"Pour comparer : sans longrine";], formule: [#"un pied entier par poutrelle";], valeurs: [], resultat: [#"3,09";]),
  (titre: [#"4. La longrine";]),
  (nom: [#"Flexion et déversement du profilé";], formule: [#"1,5 M / (χ";#sub[#"LT";];#" W f";#sub[#"y";];#" / γ";#sub[#"M0";];#")";], valeurs: [#"classe 1 ; χ";#sub[#"LT";];#" = 0,86 ; 25,0 / 378,1 kN·m";], resultat: [#"0,07";]),
  (nom: [#"Effort tranchant du profilé";], formule: [#"1,5 V / (A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#"))";], valeurs: [#"21,2 / 643,5 kN";], resultat: [#"0,03";]),
  (nom: [#"Âme sous un pied";], formule: [#"1,5 Q / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 436 mm ; χ";#sub[#"F";];#" = 1,00 ; 30,0 / 1 128,2 kN";], resultat: [#"0,03";]),))


#verifs-site((([#"Flexion";], [#"MRd,u du fabricant";], [#"19 pour 16,8 kN·m";], 1.1341), ([#"Effort tranchant";], [#"plus petit de Vwu, Vcu, Vpu";], [#"11,6 pour 14,4 kN";], 0.8025), ([#"Traction en service, charge entière";], [#"Mfi,c du fabricant";], [#"13,4 pour 12,5 kN·m";], 1.0704), ([#"Traction en service, longue durée";], [#"Mfi,qp du fabricant";], [#"13,4 pour 11 kN·m";], 1.2237), ([#"Flèche ajoutée";], [#"L/500";], [#"7,55 pour 10 mm";], 0.7555), ([#"Flexion et déversement du profilé";], [#"EN 1993-1-1, 6.3.2.2";], [#"25 pour 378 kN·m";], 0.0661), ([#"Effort tranchant du profilé";], [#"EN 1993-1-1, 6.2.6";], [#"21,2 pour 643 kN";], 0.0329), ([#"Âme sous un pied";], [#"EN 1993-1-5, 6";], [#"30 pour 1128,2 kN";], 0.0266),))


=== #"Un pied";


Avec les mêmes données.


#dessin-site("longrine-pied-plan.svg", [#"Vue en plan";])


#dessin-site("longrine-pied-coupe.svg", [#"Coupe le long d’une longrine";])


#dessin-site("longrine-pied-longueurs.svg", [#"Quelle longueur donner aux longrines ?";])


#dessin-site("longrine-pied-gP.svg", [#"Ce que subit la poutrelle la plus chargée";])


#calcul-site(((titre: [#"1. Raideurs";]),
  (nom: [#"Raideur d’une poutrelle, sous une longrine";], formule: [#"k = 3 E";#sub[#"cm";];#" I L / (y² (L − y)²)";], valeurs: [#"3 × 3 320 kN·m² × 5,00 / (2,50² × 2,50²)";], resultat: [#"1 275 kN/m";]),
  (nom: [#"Rigidité de la longrine";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Poids de la longrine";], formule: [#"γ A";], valeurs: [#"77,0 kN/m³ × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (titre: [#"2. Partage entre les poutrelles";]),
  (nom: [#"Somme des réactions d’une longrine";], formule: [#"Σ R = pieds + poids de la longrine";], valeurs: [#"20,0 + 1,15 × 6,60";], resultat: [#"27,6 kN";]),
  (nom: [#"Réactions de la poutrelle la plus chargée";], formule: [#"R";#sub[#"max";];#", poutre sur appuis élastiques, sans soulèvement";], valeurs: [#"le plus défavorable : machine centrée sur une poutrelle";], resultat: [#"2,9 kN";]),
  (titre: [#"3. La poutrelle la plus chargée";]),
  (nom: [#"Flexion de la poutrelle";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd,u";];#", avec 1,35 g et 1,5 R";], valeurs: [#"3,16 kN/m sur 5,00 m, et 4,3 kN à 2,50 m : 15,3 / 16,77 kN·m";], resultat: [#"0,91";]),
  (nom: [#"Effort tranchant de la poutrelle";], formule: [#"V";#sub[#"Ed";];#" / min(V";#sub[#"wu";];#" ; V";#sub[#"cu";];#" ; V";#sub[#"pu";];#")";], valeurs: [#"10,1 / 14,41 kN";], resultat: [#"0,70";]),
  (nom: [#"Service, charge entière";], formule: [#"M";#sub[#"ser";];#" / M";#sub[#"fi,c";];], valeurs: [#"10,9 / 12,53 kN·m";], resultat: [#"0,87";]),
  (nom: [#"Service, longue durée";], formule: [#"M";#sub[#"qp";];#" / M";#sub[#"fi,qp";];#", machine comptée entière";], valeurs: [#"10,9 / 10,96 kN·m";], resultat: [#"1,00";]),
  (nom: [#"Retrait à venir de la dalle";], formule: [#"ε";#sub[#"reste";];#" χ h";#sub[#"f";];#" e / I, puis L² / 8";], valeurs: [#"0,002 ‰ ; e = 3,3 cm";], resultat: [#"0,05 mm";]),
  (nom: [#"Flèche ajoutée";], formule: [#"sous R, ψ";#sub[#"2";];#" q et le retrait à venir, module E";#sub[#"cm";];#" / (1 + φ) ; limite L / 500";], valeurs: [#"φ = 0,97 ; 4,5 / 10,0 mm";], resultat: [#"0,45";]),
  (nom: [#"Pour comparer : sans longrine";], formule: [#"un pied entier par poutrelle";], valeurs: [], resultat: [#"3,09";]),
  (titre: [#"4. La longrine";]),
  (nom: [#"Flexion et déversement du profilé";], formule: [#"1,5 M / (χ";#sub[#"LT";];#" W f";#sub[#"y";];#" / γ";#sub[#"M0";];#")";], valeurs: [#"classe 1 ; χ";#sub[#"LT";];#" = 0,86 ; 22,0 / 378,1 kN·m";], resultat: [#"0,06";]),
  (nom: [#"Effort tranchant du profilé";], formule: [#"1,5 V / (A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#"))";], valeurs: [#"13,9 / 643,5 kN";], resultat: [#"0,02";]),
  (nom: [#"Âme sous un pied";], formule: [#"1,5 Q / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 436 mm ; χ";#sub[#"F";];#" = 1,00 ; 30,0 / 1 128,2 kN";], resultat: [#"0,03";]),))


#verifs-site((([#"Flexion";], [#"MRd,u du fabricant";], [#"15,3 pour 16,8 kN·m";], 0.9110), ([#"Effort tranchant";], [#"plus petit de Vwu, Vcu, Vpu";], [#"10,1 pour 14,4 kN";], 0.6986), ([#"Traction en service, charge entière";], [#"Mfi,c du fabricant";], [#"10,9 pour 12,5 kN·m";], 0.8713), ([#"Traction en service, longue durée";], [#"Mfi,qp du fabricant";], [#"10,9 pour 11 kN·m";], 0.9961), ([#"Flèche ajoutée";], [#"L/500";], [#"4,48 pour 10 mm";], 0.4480), ([#"Flexion et déversement du profilé";], [#"EN 1993-1-1, 6.3.2.2";], [#"22 pour 378 kN·m";], 0.0582), ([#"Effort tranchant du profilé";], [#"EN 1993-1-1, 6.2.6";], [#"13,9 pour 643 kN";], 0.0216), ([#"Âme sous un pied";], [#"EN 1993-1-5, 6";], [#"30 pour 1128,2 kN";], 0.0266),))

== #"Ce que cette page ne vérifie pas";

#list([#"L’écrasement local du mortier et de la dalle sous le profilé, entre poutrelles.";], [#"Les murs, les fondations, les vibrations et les chocs de la machine.";], [#"La fixation de la machine sur les profilés et leur maintien en place.";], [#"Une machine posée au bord du plancher, où il y a moins de poutrelles d’un côté.";])

#"Hypothèses : poutrelles identiques, sur deux appuis simples ; contact sans attache ; dalle et hourdis comptés sans effet sur le partage ; pour le déversement, moment uniforme sur toute la longueur du profilé.";

#"Sources : méthode du guide ("; partie #numero-de(<ch-pp-renforts>)#") ; EN 1993-1-1:2005 ; EN 1993-1-5:2006 ; catalogue ArcelorMittal V2026-3 ; DTA KP1 n° 3.1/18-957_V4.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 152 résultats sont comparés à ceux du programme du guide, longueur par longueur, et à un second calcul de poutre sur ressorts. L’écart le plus grand est de 0,09 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Pourquoi ne pas diviser la charge par le nombre de poutrelles ?";

#"Ce serait vrai avec un profilé parfaitement rigide. Un vrai profilé plie : les poutrelles sous les pieds reçoivent plus que la moyenne.";

=== #"Peut-on remplacer le HE 300 B par des madriers de bois ?";

#"Le bois est environ vingt fois moins raide que l’acier, à section égale. Il partage donc beaucoup moins la charge. Cette page ne calcule que des profilés d’acier.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Résistances d’un plancher à poutrelles";], [#"Document technique d’application du fabricant";], [#"document du fabricant";], [#"Flèche d’une poutrelle, section non fissurée, retrait à venir compris";], [#"EN 1992-1-1:2004, 3.1.4 (6), 7.4.1 (5) et 7.4.3 (5)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Seul le retrait encore à venir à l’âge du béton est compté. Le fabricant ne donne que l’inertie : le centre de gravité est celui d’une section en T de même inertie.";]], [#"lu en anglais";], [#"Effort tranchant d’un profilé";], [#"EN 1993-1-1:2005, 6.2.6";], [#"lu en anglais";], [#"Déversement";], [#"EN 1993-1-1:2005, 6.3.2.2, expression (6.56)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Moment critique : méthode de l’énergie, comparée à la note NCCI SN003b.";]], [#"lu en anglais";], [#"Âme sous une charge concentrée";], [#"EN 1993-1-5:2006, 6 et 7.2";], [#"lu en anglais";], [#"Longrine sur des poutrelles qui fléchissent";], [#"Poutre sur appuis élastiques";], [#"statique ou choix du site";])
