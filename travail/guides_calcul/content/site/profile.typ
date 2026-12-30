// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Poutre en profilé d’acier"; <s-profile>

#vous-etes-ici(<s-profile>)

#ouverture-site("profile", [#"Un profilé IPE ou HE sur deux appuis simples : poutre existante, ou renfort posé de mur à mur.";], [#"Poutre en profilé d’acier";], [#"Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5)";])


#"Un profilé d’acier porte beaucoup pour son poids. Il sert de poutre, ou de renfort : posé de mur à mur au-dessus d’un plancher fragile, sans le toucher, il lui évite toute charge. La page vérifie un profilé IPE ou HE posé sur deux appuis simples.";

#"L’acier plie avant de rompre, mais une poutre mince a deux faiblesses : partir sur le côté, et s’écraser là où l’on appuie.";

== #"Le calcul, pas à pas";

#"Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture : un HE 300 B de 7,20 m, avec les charges de l’exemple de la poutre en béton armé. Les vôtres sont dans « Note de calcul ».";

=== #"1. Les efforts";

#formule-site[#"Poids du profilé";][#"77 × A, soit 7 850 kg/m³";]

#formule-site[#"Moment demandé";][#"M";#sub[#"Ed";];#" = (1,35 g + 1,5 q) L² / 8";]

#formule-site[#"Tranchant demandé";][#"V";#sub[#"Ed";];#" = (1,35 g + 1,5 q) L / 2";]

#astuce-exemple[#"Le profilé pèse 1,15 kN/m. M";#sub[#"Ed";];#" = ";#strong[#"187,9 kN·m";];#" ; V";#sub[#"Ed";];#" = ";#strong[#"104,4 kN";];#".";]

=== #"2. La section peut-elle se plastifier ?";

#"Une plaque mince et comprimée se voile. L’Eurocode 3 range les sections en quatre classes, d’après la minceur c/t de la semelle et de l’âme. En classe 1 ou 2, toute la section travaille à sa limite ; en classe 3, le calcul s’arrête quand le bord atteint cette limite.";

#formule-site[#"Coefficient de nuance";][#"ε = √(235 / f";#sub[#"y";];#")";]

#formule-site[#"Semelle comprimée";][#"c / t";#sub[#"f";];#" comparé à 9 ε, 10 ε et 14 ε";]

#formule-site[#"Âme fléchie";][#"c / t";#sub[#"w";];#" comparé à 72 ε, 83 ε et 124 ε";]

#astuce-exemple[#"Semelle : 6,2 ; âme : 18,9. Section de ";#strong[#"classe 1";];#".";]

=== #"3. La section résiste-t-elle ?";

#formule-site[#"Moment résistant de la section";][#"M";#sub[#"c,Rd";];#" = W";#sub[#"pl,y";];#" f";#sub[#"y";];#" en classe 1 ou 2, W";#sub[#"el,y";];#" f";#sub[#"y";];#" en classe 3";]

#formule-site[#"Tranchant résistant";][#"V";#sub[#"pl,Rd";];#" = A";#sub[#"v";];#" f";#sub[#"y";];#" / √3";]

#astuce-exemple[#"Flexion : 187,9 / 439,1 = ";#strong[#"0,43";];#". Tranchant : 104,4 / 643,5 = ";#strong[#"0,16";];#".";]

#"Si le tranchant dépasse la moitié de sa résistance, le moment résistant est réduit (6.2.8).";

=== #"4. Part-elle sur le côté ?";

#"La semelle comprimée peut fuir latéralement en tournant : c’est le déversement. Le risque croît avec la distance entre points tenus. Il est plus fort quand la charge est posée sur le dessus, ce que la page suppose toujours.";

#formule-site[#"Moment critique élastique";][#"M";#sub[#"cr";];#", moment qui ferait déverser une poutre parfaite, d’après I";#sub[#"z";];#", I";#sub[#"t";];#", I";#sub[#"w";];#" et la longueur libre";]

#formule-site[#"Élancement réduit";][#"λ";#sub[#"LT";];#" = √(W";#sub[#"y";];#" f";#sub[#"y";];#" / M";#sub[#"cr";];#")";]

#formule-site[#"Coefficient de réduction";][#"χ";#sub[#"LT";];#" = 1 / (Φ + √(Φ² − λ";#sub[#"LT";];#"²)), avec Φ = 0,5 (1 + α";#sub[#"LT";];#" (λ";#sub[#"LT";];#" − 0,2) + λ";#sub[#"LT";];#"²)";]

#formule-site[#"Déversement";][#"M";#sub[#"Ed";];#" / (χ";#sub[#"LT";];#" M";#sub[#"c,Rd";];#")";]

#astuce-exemple[#"M";#sub[#"cr";];#" = 752,6 kN·m ; λ";#sub[#"LT";];#" = 0,76 ; χ";#sub[#"LT";];#" = 0,82. Taux : ";#strong[#"0,52";];#".";]

#"Entre deux points tenus, la page prend un moment uniforme, ce qui est prudent.";

=== #"5. L’âme s’écrase-t-elle ?";

#"Sous un pied et sur les appuis, la charge passe dans l’âme sur une courte longueur. Elle peut s’y écraser ou s’y voiler.";

#formule-site[#"Âme sur l’appui";][#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#"), l";#sub[#"y";];#" étant la longueur d’âme qui travaille";]

#formule-site[#"Âme et flexion ensemble";][#"η";#sub[#"2";];#" + 0,8 η";#sub[#"1";];#" ≤ 1,4, sous un pied";]

#astuce-exemple[#"Sur l’appui : 104,4 / 644,2 = ";#strong[#"0,16";];#".";]

=== #"6. Plie-t-elle trop ?";

#formule-site[#"Flèche totale";][#"5 (g + q) L⁴ / (384 E I";#sub[#"y";];#"), au plus L / 250";]

#formule-site[#"Flèche ajoutée";][#"la même, sous q seule, au plus L / 500";]

#astuce-exemple[#"Totale : 13,7 mm pour 28,8. Ajoutée : 5,0 mm pour 14,4.";]

=== #"7. Le verdict";

#"On garde le taux le plus élevé.";

#astuce-exemple[#"Taux de ";#strong[#"0,52";];#" ; le profilé accepterait ";#strong[#"21,7 kN/m";];#" au lieu de 7,5.";]

== #"Cas particuliers";

=== #"Un renfort de mur à mur";

#"Deux profilés, un sous chaque file de pieds, portent la machine sans charger le plancher. Il faut les caler sur les murs et garder un vide sous eux, plus grand que leur flèche. Choisissez « Deux pieds » pour vérifier l’un d’eux. Le mur doit supporter la réaction : la page ne le vérifie pas.";

=== #"Un profilé posé sur le plancher";

#"S’il s’appuie sur les poutrelles, il ne travaille plus de la même façon : voir l’onglet Longrine de répartition.";

=== #"Un acier ancien";

#"La nuance ne se lit pas à l’œil. Sans document ni essai, choisissez « Autre » et saisissez une valeur prudente, puis faites essayer un prélèvement. Un acier ancien peut aussi mal se souder.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"Les cotes";];#" : hauteur, largeur, épaisseurs de la semelle et de l’âme, au pied à coulisse, écailles de rouille enlevées.";], [#strong[#"Les appuis";];#" : longueur posée sur le mur, état de la maçonnerie dessous.";], [#strong[#"Ce qui tient la semelle du haut";];#" : solives, attaches, contreventement.";], [#strong[#"La rouille";];#", surtout dans les murs humides et sur les appuis.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Déversement";], [#"Tenir la semelle comprimée entre les appuis";], [#"Âme sous charge locale";], [#"Platine plus longue ; raidisseurs soudés";], [#"Flexion ou flèche";], [#"Alléger ; second profilé à côté ; appui intermédiaire";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.


=== #"Répartie";


#donnees-site((([#"Portée";], [#"7,2 m";]), ([#"Hauteur h";], [#"300 mm";]), ([#"Largeur b";], [#"300 mm";]), ([#"Âme tw";], [#"11 mm";]), ([#"Semelle tf";], [#"19 mm";]), ([#"Congé r";], [#"27 mm";]), ([#"Longueur d’appui sur le mur";], [#"15 cm";]), ([#"Épaisseur perdue par la rouille, par face";], [#"0 mm";]), ([#"Flèche mesurée";], [#"0 mm";]), ([#"Charge permanente, hors poids du profilé";], [#"12 kN/m";]), ([#"Charge répartie";], [#"7,5 kN/m";]), ([#"Flèche totale : portée divisée par";], [#"250";]), ([#"Flèche ajoutée : portée divisée par";], [#"500";]), ([#"Charge ponctuelle de l’usage, Qk";], [#"0 kN";]), ([#"Chariot élévateur";], [#"Aucun";]), ([#"Nuance d’acier";], [#"S235";]), ([#"Semelle comprimée tenue sur le côté";], [#"Aux appuis seulement";]),))


#dessin-site("profile-repartie-ouvrage.svg", [#"L’ouvrage étudié";])


#dessin-site("profile-repartie-ouvrage1.svg", [#"L’ouvrage étudié, suite";])


#dessin-site("profile-repartie-elev.svg", [#"Élévation";])


#dessin-site("profile-repartie-coupe.svg", [#"Section";])


#calcul-site(((titre: [#"1. Charges et efforts";]),
  (nom: [#"Poids du profilé";], formule: [#"77 A";], valeurs: [#"77,0 × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (nom: [#"Moment demandé";], formule: [#"M";#sub[#"Ed";];#" = (1,35 g + 1,5 q) L² / 8";], valeurs: [#"29,0 × 7,20² / 8";], resultat: [#"187,9 kN·m";]),
  (nom: [#"Tranchant demandé";], formule: [#"V";#sub[#"Ed";];#", à l’appui le plus chargé";], valeurs: [], resultat: [#"104,4 kN";]),
  (titre: [#"2. Classe de la section (tableau 5.2)";]),
  (nom: [#"Coefficient de nuance";], formule: [#"ε = √(235 / f";#sub[#"y";];#")";], valeurs: [#"f";#sub[#"y";];#" = 235 MPa (tableau 3.1)";], resultat: [#"1,00";]),
  (nom: [#"Semelle comprimée";], formule: [#"c / t";#sub[#"f";];#" ≤ 9 ε ; 10 ε ; 14 ε";], valeurs: [#"6,2 pour 9,0 ; 10,0 ; 14,0";], resultat: [#"classe 1";]),
  (nom: [#"Âme fléchie";], formule: [#"c / t";#sub[#"w";];#" ≤ 72 ε ; 83 ε ; 124 ε";], valeurs: [#"18,9 pour 72,0 ; 83,0 ; 124,0";], resultat: [#"classe 1";]),
  (titre: [#"3. Résistance de la section";]),
  (nom: [#"Moment résistant de la section";], formule: [#"M";#sub[#"c,Rd";];#" = W";#sub[#"pl,y";];#" f";#sub[#"y";];#" / γ";#sub[#"M0";];], valeurs: [#"1 869 cm³ × 235 MPa";], resultat: [#"439,1 kN·m";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], valeurs: [#"187,9 / 439,1";], resultat: [#"0,43";]),
  (nom: [#"Tranchant résistant";], formule: [#"V";#sub[#"pl,Rd";];#" = A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#")";], valeurs: [#"47,4 cm² × 235 MPa / √3";], resultat: [#"643,5 kN";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"pl,Rd";];], valeurs: [#"104,4 / 643,5";], resultat: [#"0,16";]),
  (titre: [#"4. Déversement (6.3.2.2)";]),
  (nom: [#"Moment critique élastique";], formule: [#"M";#sub[#"cr";];#", par l’énergie, charge en haut du profilé";], valeurs: [#"longueur 7,20 m";], resultat: [#"752,6 kN·m";]),
  (nom: [#"Élancement réduit";], formule: [#"λ";#sub[#"LT";];#" = √(W";#sub[#"y";];#" f";#sub[#"y";];#" / M";#sub[#"cr";];#")";], valeurs: [#"√(439,1 / 752,6)";], resultat: [#"0,76";]),
  (nom: [#"Coefficient de réduction";], formule: [#"χ";#sub[#"LT";];#" = 1 / (Φ + √(Φ² − λ²)) (6.56)";], valeurs: [#"α";#sub[#"LT";];#" = 0,21 ; Φ = 0,85";], resultat: [#"0,82";]),
  (nom: [#"Déversement";], formule: [#"M";#sub[#"Ed";];#" / (χ";#sub[#"LT";];#" M";#sub[#"c,Rd";];#")";], valeurs: [#"187,9 / 358,2";], resultat: [#"0,52";]),
  (titre: [#"5. Âme sous charge locale (EN 1993-1-5)";]),
  (nom: [#"Âme sur l’appui";], formule: [#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 249 mm ; λ";#sub[#"F";];#" = 0,35 ; χ";#sub[#"F";];#" = 1,00 ; 104,4 / 644,2 kN";], resultat: [#"0,16";]),
  (titre: [#"6. Flèches, charges réelles";]),
  (nom: [#"Rigidité";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Flèche totale";], formule: [#"L / 250";], valeurs: [#"13,7 / 28,8 mm";], resultat: [#"0,47";]),
  (nom: [#"Flèche ajoutée";], formule: [#"L / 500";], valeurs: [#"5,0 / 14,4 mm";], resultat: [#"0,34";]),))


#verifs-site((([#"Flexion";], [#"6.2.5 et 6.2.8";], [#"188 pour 439 kN·m";], 0.4279), ([#"Effort tranchant";], [#"6.2.6";], [#"104 pour 643 kN";], 0.1622), ([#"Déversement";], [#"6.3.2.2";], [#"188 pour 358 kN·m";], 0.5246), ([#"Âme sur l’appui";], [#"EN 1993-1-5, 6";], [#"104 pour 644 kN";], 0.1620), ([#"Flèche totale";], [#"7.2.1";], [#"13,7 pour 28,8 mm";], 0.4747), ([#"Flèche ajoutée";], [#"7.2.1";], [#"4,97 pour 14,4 mm";], 0.3449),))


=== #"Un pied";


Ce qui change dans les données :


#donnees-site((([#"Charge par pied";], [#"40 kN";]), ([#"Longueur de la platine, le long du profilé";], [#"20 cm";]), ([#"Du pied de gauche à l’appui gauche";], [#"3,6 m";]),))


#dessin-site("profile-pied-elev.svg", [#"Élévation";])


#dessin-site("profile-pied-gP.svg", [#"Ce que subit le profilé";])


#calcul-site(((titre: [#"1. Charges et efforts";]),
  (nom: [#"Poids du profilé";], formule: [#"77 A";], valeurs: [#"77,0 × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (nom: [#"Moment demandé";], formule: [#"M";#sub[#"Ed";];#", avec 1,35 g + 1,5 q et 1,5 Q";], valeurs: [#"29,0 kN/m sur 7,20 m, et 60,0 kN à 3,60 m";], resultat: [#"295,9 kN·m";]),
  (nom: [#"Tranchant demandé";], formule: [#"V";#sub[#"Ed";];#", à l’appui le plus chargé";], valeurs: [], resultat: [#"134,4 kN";]),
  (titre: [#"2. Classe de la section (tableau 5.2)";]),
  (nom: [#"Coefficient de nuance";], formule: [#"ε = √(235 / f";#sub[#"y";];#")";], valeurs: [#"f";#sub[#"y";];#" = 235 MPa (tableau 3.1)";], resultat: [#"1,00";]),
  (nom: [#"Semelle comprimée";], formule: [#"c / t";#sub[#"f";];#" ≤ 9 ε ; 10 ε ; 14 ε";], valeurs: [#"6,2 pour 9,0 ; 10,0 ; 14,0";], resultat: [#"classe 1";]),
  (nom: [#"Âme fléchie";], formule: [#"c / t";#sub[#"w";];#" ≤ 72 ε ; 83 ε ; 124 ε";], valeurs: [#"18,9 pour 72,0 ; 83,0 ; 124,0";], resultat: [#"classe 1";]),
  (titre: [#"3. Résistance de la section";]),
  (nom: [#"Moment résistant de la section";], formule: [#"M";#sub[#"c,Rd";];#" = W";#sub[#"pl,y";];#" f";#sub[#"y";];#" / γ";#sub[#"M0";];], valeurs: [#"1 869 cm³ × 235 MPa";], resultat: [#"439,1 kN·m";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], valeurs: [#"295,9 / 439,1";], resultat: [#"0,67";]),
  (nom: [#"Tranchant résistant";], formule: [#"V";#sub[#"pl,Rd";];#" = A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#")";], valeurs: [#"47,4 cm² × 235 MPa / √3";], resultat: [#"643,5 kN";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"pl,Rd";];], valeurs: [#"134,4 / 643,5";], resultat: [#"0,21";]),
  (titre: [#"4. Déversement (6.3.2.2)";]),
  (nom: [#"Moment critique élastique";], formule: [#"M";#sub[#"cr";];#", par l’énergie, charge en haut du profilé";], valeurs: [#"longueur 7,20 m";], resultat: [#"788,1 kN·m";]),
  (nom: [#"Élancement réduit";], formule: [#"λ";#sub[#"LT";];#" = √(W";#sub[#"y";];#" f";#sub[#"y";];#" / M";#sub[#"cr";];#")";], valeurs: [#"√(439,1 / 788,1)";], resultat: [#"0,75";]),
  (nom: [#"Coefficient de réduction";], formule: [#"χ";#sub[#"LT";];#" = 1 / (Φ + √(Φ² − λ²)) (6.56)";], valeurs: [#"α";#sub[#"LT";];#" = 0,21 ; Φ = 0,84";], resultat: [#"0,82";]),
  (nom: [#"Déversement";], formule: [#"M";#sub[#"Ed";];#" / (χ";#sub[#"LT";];#" M";#sub[#"c,Rd";];#")";], valeurs: [#"295,9 / 362,2";], resultat: [#"0,82";]),
  (titre: [#"5. Âme sous charge locale (EN 1993-1-5)";]),
  (nom: [#"Âme sur l’appui";], formule: [#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 249 mm ; λ";#sub[#"F";];#" = 0,35 ; χ";#sub[#"F";];#" = 1,00 ; 134,4 / 644,2 kN";], resultat: [#"0,21";]),
  (nom: [#"Âme sous un pied";], formule: [#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 436 mm ; λ";#sub[#"F";];#" = 0,44 ; χ";#sub[#"F";];#" = 1,00 ; 60,0 / 1 128,2 kN";], resultat: [#"0,05";]),
  (nom: [#"Âme et flexion ensemble";], formule: [#"(η";#sub[#"2";];#" + 0,8 η";#sub[#"1";];#") / 1,4 (EN 1993-1-5, 7.2)";], valeurs: [#"(0,05 + 0,8 × 0,67) / 1,4";], resultat: [#"0,42";]),
  (titre: [#"6. Flèches, charges réelles";]),
  (nom: [#"Rigidité";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Flèche totale";], formule: [#"L / 250";], valeurs: [#"19,6 / 28,8 mm";], resultat: [#"0,68";]),
  (nom: [#"Flèche ajoutée";], formule: [#"L / 500";], valeurs: [#"10,9 / 14,4 mm";], resultat: [#"0,75";]),))


#verifs-site((([#"Flexion";], [#"6.2.5 et 6.2.8";], [#"296 pour 439 kN·m";], 0.6739), ([#"Effort tranchant";], [#"6.2.6";], [#"134 pour 643 kN";], 0.2089), ([#"Déversement";], [#"6.3.2.2";], [#"296 pour 362 kN·m";], 0.8170), ([#"Âme sous un pied";], [#"EN 1993-1-5, 6";], [#"60 pour 1128,2 kN";], 0.0532), ([#"Âme et flexion ensemble";], [#"EN 1993-1-5, 7.2";], [#"0,592 pour 1,4";], 0.4231), ([#"Âme sur l’appui";], [#"EN 1993-1-5, 6";], [#"134 pour 644 kN";], 0.2086), ([#"Flèche totale";], [#"7.2.1";], [#"19,6 pour 28,8 mm";], 0.6791), ([#"Flèche ajoutée";], [#"7.2.1";], [#"10,9 pour 14,4 mm";], 0.7536),))


=== #"Deux pieds";


Ce qui change dans les données :


#donnees-site((([#"Écart entre les deux pieds";], [#"1 m";]),))


#dessin-site("profile-machine-elev.svg", [#"Élévation";])


#dessin-site("profile-machine-gP.svg", [#"Ce que subit le profilé";])


#calcul-site(((titre: [#"1. Charges et efforts";]),
  (nom: [#"Poids du profilé";], formule: [#"77 A";], valeurs: [#"77,0 × 149,1 cm²";], resultat: [#"1,15 kN/m";]),
  (nom: [#"Moment demandé";], formule: [#"M";#sub[#"Ed";];#", avec 1,35 g + 1,5 q et 1,5 Q";], valeurs: [#"29,0 kN/m sur 7,20 m, et 60,0 kN à 3,60 m, 60,0 kN à 4,60 m";], resultat: [#"373,9 kN·m";]),
  (nom: [#"Tranchant demandé";], formule: [#"V";#sub[#"Ed";];#", à l’appui le plus chargé";], valeurs: [], resultat: [#"172,7 kN";]),
  (titre: [#"2. Classe de la section (tableau 5.2)";]),
  (nom: [#"Coefficient de nuance";], formule: [#"ε = √(235 / f";#sub[#"y";];#")";], valeurs: [#"f";#sub[#"y";];#" = 235 MPa (tableau 3.1)";], resultat: [#"1,00";]),
  (nom: [#"Semelle comprimée";], formule: [#"c / t";#sub[#"f";];#" ≤ 9 ε ; 10 ε ; 14 ε";], valeurs: [#"6,2 pour 9,0 ; 10,0 ; 14,0";], resultat: [#"classe 1";]),
  (nom: [#"Âme fléchie";], formule: [#"c / t";#sub[#"w";];#" ≤ 72 ε ; 83 ε ; 124 ε";], valeurs: [#"18,9 pour 72,0 ; 83,0 ; 124,0";], resultat: [#"classe 1";]),
  (titre: [#"3. Résistance de la section";]),
  (nom: [#"Moment résistant de la section";], formule: [#"M";#sub[#"c,Rd";];#" = W";#sub[#"pl,y";];#" f";#sub[#"y";];#" / γ";#sub[#"M0";];], valeurs: [#"1 869 cm³ × 235 MPa";], resultat: [#"439,1 kN·m";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], valeurs: [#"373,9 / 439,1";], resultat: [#"0,85";]),
  (nom: [#"Tranchant résistant";], formule: [#"V";#sub[#"pl,Rd";];#" = A";#sub[#"v";];#" f";#sub[#"y";];#" / (√3 γ";#sub[#"M0";];#")";], valeurs: [#"47,4 cm² × 235 MPa / √3";], resultat: [#"643,5 kN";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"pl,Rd";];], valeurs: [#"172,7 / 643,5";], resultat: [#"0,27";]),
  (titre: [#"4. Déversement (6.3.2.2)";]),
  (nom: [#"Moment critique élastique";], formule: [#"M";#sub[#"cr";];#", par l’énergie, charge en haut du profilé";], valeurs: [#"longueur 7,20 m";], resultat: [#"771,4 kN·m";]),
  (nom: [#"Élancement réduit";], formule: [#"λ";#sub[#"LT";];#" = √(W";#sub[#"y";];#" f";#sub[#"y";];#" / M";#sub[#"cr";];#")";], valeurs: [#"√(439,1 / 771,4)";], resultat: [#"0,75";]),
  (nom: [#"Coefficient de réduction";], formule: [#"χ";#sub[#"LT";];#" = 1 / (Φ + √(Φ² − λ²)) (6.56)";], valeurs: [#"α";#sub[#"LT";];#" = 0,21 ; Φ = 0,84";], resultat: [#"0,82";]),
  (nom: [#"Déversement";], formule: [#"M";#sub[#"Ed";];#" / (χ";#sub[#"LT";];#" M";#sub[#"c,Rd";];#")";], valeurs: [#"373,9 / 360,4";], resultat: [#"1,04";]),
  (titre: [#"5. Âme sous charge locale (EN 1993-1-5)";]),
  (nom: [#"Âme sur l’appui";], formule: [#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 249 mm ; λ";#sub[#"F";];#" = 0,35 ; χ";#sub[#"F";];#" = 1,00 ; 172,7 / 644,2 kN";], resultat: [#"0,27";]),
  (nom: [#"Âme sous un pied";], formule: [#"F";#sub[#"Ed";];#" / (χ";#sub[#"F";];#" l";#sub[#"y";];#" t";#sub[#"w";];#" f";#sub[#"y";];#" / γ";#sub[#"M1";];#")";], valeurs: [#"l";#sub[#"y";];#" = 436 mm ; λ";#sub[#"F";];#" = 0,44 ; χ";#sub[#"F";];#" = 1,00 ; 60,0 / 1 128,2 kN";], resultat: [#"0,05";]),
  (nom: [#"Âme et flexion ensemble";], formule: [#"(η";#sub[#"2";];#" + 0,8 η";#sub[#"1";];#") / 1,4 (EN 1993-1-5, 7.2)";], valeurs: [#"(0,05 + 0,8 × 0,85) / 1,4";], resultat: [#"0,52";]),
  (titre: [#"6. Flèches, charges réelles";]),
  (nom: [#"Rigidité";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 000 MPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Flèche totale";], formule: [#"L / 250";], valeurs: [#"24,8 / 28,8 mm";], resultat: [#"0,86";]),
  (nom: [#"Flèche ajoutée";], formule: [#"L / 500";], valeurs: [#"16,1 / 14,4 mm";], resultat: [#"1,12";]),))


#verifs-site((([#"Flexion";], [#"6.2.5 et 6.2.8";], [#"374 pour 439 kN·m";], 0.8515), ([#"Effort tranchant";], [#"6.2.6";], [#"173 pour 643 kN";], 0.2684), ([#"Déversement";], [#"6.3.2.2";], [#"374 pour 360 kN·m";], 1.0376), ([#"Âme sous un pied";], [#"EN 1993-1-5, 6";], [#"60 pour 1128,2 kN";], 0.0532), ([#"Âme et flexion ensemble";], [#"EN 1993-1-5, 7.2";], [#"0,734 pour 1,4";], 0.5245), ([#"Âme sur l’appui";], [#"EN 1993-1-5, 6";], [#"173 pour 644 kN";], 0.2681), ([#"Flèche totale";], [#"7.2.1";], [#"24,8 pour 28,8 mm";], 0.8623), ([#"Flèche ajoutée";], [#"7.2.1";], [#"16,1 pour 14,4 mm";], 1.1202),))

== #"Ce que cette page ne vérifie pas";

#list([#"Une poutre continue : voir la page ";#link("https://regrain.fr/calcdiag/continue/")[#"Poutre continue";];#". Une poutre encastrée, un porte-à-faux, un effort normal, la torsion.";], [#"Les assemblages, les soudures et les trous de boulons : voir la page ";#link("https://regrain.fr/calcdiag/assemblage/")[#"Assemblages";];#".";], [#"Le mur sous l’appui.";], [#"La fatigue, les vibrations, l’incendie.";])

#"Hypothèses : appuis simples, qui empêchent le profilé de se coucher ; charges appliquées sur la semelle du haut et dans l’axe de l’âme ; E = 210 000 MPa, G = 81 000 MPa ; γ";#sub[#"M0";];#" = γ";#sub[#"M1";];#" = 1,0, valeurs recommandées par l’Eurocode. L’annexe nationale française n’a pas été lue en entier : elle peut les modifier.";

#"Sources : EN 1993-1-1:2005 ; EN 1993-1-5:2006 ; catalogue ArcelorMittal V2026-3.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 1 900 résultats sont comparés : propriétés des 90 profilés aux valeurs imprimées du catalogue, moment critique au document NCCI SN003b et à un calcul par différences finies, vérifications à un second programme. L’écart le plus grand est de 1,17 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"HEB 300 ou HE 300 B ?";

#"C’est le même profilé. HE 300 B est la désignation du catalogue ; HEB 300 est l’usage courant.";

=== #"IPE ou HE ?";

#"À poids égal, un IPE est plus haut, donc plus raide. Un HE est plus large : il tient mieux sur le côté et sous les charges locales, et passe là où la hauteur manque.";

=== #"Pourquoi la flèche limite-t-elle souvent ?";

#"L’acier est très résistant, mais une pièce élancée plie avant d’atteindre sa résistance. Prendre un acier S355 au lieu de S235 augmente la résistance, pas la raideur.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Classe de la section";], [#"EN 1993-1-1:2005, 5.5, tableaux 3.1 et 5.2";], [#"lu en anglais";], [#"Flexion d’un profilé";], [#"EN 1993-1-1:2005, 6.2.5 et 6.2.8";], [#"lu en anglais";], [#"Effort tranchant d’un profilé";], [#"EN 1993-1-1:2005, 6.2.6";], [#"lu en anglais";], [#"Déversement";], [#"EN 1993-1-1:2005, 6.3.2.2, expression (6.56)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Moment critique : méthode de l’énergie, comparée à la note NCCI SN003b.";]], [#"lu en anglais";], [#"Âme sous une charge concentrée";], [#"EN 1993-1-5:2006, 6 et 7.2";], [#"lu en anglais";], [#"Flèches d’un profilé";], [#"EN 1993-1-1:2005, 7.2.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’Eurocode ne fixe pas de limite : elle est à choisir pour l’ouvrage.";]], [#"lu en anglais";])
