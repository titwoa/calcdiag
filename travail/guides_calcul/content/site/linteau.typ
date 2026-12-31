// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Linteau en béton armé"; <s-linteau>

#vous-etes-ici(<s-linteau>)

#ouverture-site("linteau", [#"Le linteau d’une porte ou d’une fenêtre porte-t-il le mur et le plancher qui sont au-dessus ?";], [#"Linteau en béton armé";], [#"Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; Eurocode 6 (EN 1996-1-1)";])


#"Un linteau est une petite poutre qui ferme le haut d’une ouverture. La question n’est pas seulement ce qu’il peut porter, mais ce qu’il porte vraiment : souvent un triangle de mur, parfois le mur entier.";

#"La page calcule un linteau en béton armé déjà en place, d’après ses aciers relevés et leur rouille.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux de l’exemple affiché à l’ouverture : un linteau de 40 × 25 cm au-dessus d’une ouverture de 1,80 m. Les vôtres sont dans « Note de calcul ».";

=== #"1. Quelle part du mur porte-t-il ?";

#"Au-dessus d’une ouverture, un mur sain forme un arc. Il dévie son poids vers les côtés, et le linteau ne porte que le triangle qui reste dessous.";

#calculs-site((([#"Portée de calcul";], [#"L = L";#sub[#"0";];#" + 2 × la plus petite valeur entre h / 2 et a / 2";], [#"L";#sub[#"0";];#" = 1,8 m";#linebreak();#"h = 25 cm ; a = 25 cm";], [#"1,80 + 2 × min(0,25 ; 0,250) / 2";], [#strong[#"= 2,050 m";];]),
  ([#"Hauteur du triangle";], [#"h";#sub[#"t";];#" = (L / 2) tan 60°";], [#"L = 2,050 m";], [#"2,050 / 2 × 1,732";], [#strong[#"= 1,78 m";];]),
  ([#"Maçonnerie portée";], [#"W = ½ L h";#sub[#"t";];#" t γ, ou L h";#sub[#"mur";];#" t γ pour le mur entier";], [#"L = 2,050 m ; h";#sub[#"t";];#" = 1,78 m";#linebreak();#"mur t = 40 cm";#linebreak();#"γ = 20 kN/m³";], [#"0,5 × 2,050 × 1,78 × 0,40 × 20,0";], [#strong[#"= 14,6 kN";];]),))

#astuce-exemple[#"L = 2,05 m ; h";#sub[#"t";];#" = 1,78 m ; W = ";#strong[#"14,6 kN";];#". Avec tout le mur : 49,2 kN.";]

#"Une fissure en escalier, une fenêtre au-dessus, un angle tout proche : l’arc ne se forme plus. Choisissez alors « Tout le mur ».";

=== #"2. Plie-t-il trop ?";

#calculs-site((([#"Moment maximal";], [#"M";#sub[#"Ed";];#" = 1,35 (W L / 6 + g";#sub[#"r";];#" L² / 8) + 1,5 q L² / 8, avec L / 8 au lieu de L / 6 pour le mur entier";], [#"W = 14,6 kN";#linebreak();#"g";#sub[#"r";];#" = 10,50 kN/m, dont 8 kN/m de plancher";#linebreak();#"q = 8 kN/m";], [#"1,35 × (14,6 × 2,050 / 6 + 10,50 × 2,050² / 8) + 1,5 × 8,00 × 2,050² / 8";], [#strong[#"= 20,5 kN·m";];]),
  ([#"Moment résistant";], [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" σ";#sub[#"s";];#" z";], [#"4 HA 14 mm : 6,16 cm²";#linebreak();#"d = 21 cm";#linebreak();#"f";#sub[#"yd";];#" = 500 MPa / 1,15";], [#"6,16 cm² × 434,8 MPa × 0,1849 m";], [#strong[#"= 49,5 kN·m";];]),
  ([#"Flexion";], [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], [#"M";#sub[#"Ed";];#" = 20,5 kN·m";#linebreak();#"M";#sub[#"Rd";];#" = 49,5 kN·m";], [#"20,5 / 49,5";], [#strong[#"= 0,41";];]),))

=== #"3. Le béton se coupe-t-il près de l’appui ?";

#"Deux résistances sont possibles : le béton seul, ou les cadres. La plus forte compte. Des cadres trop rares ou trop espacés ne sont pas comptés.";

#calculs-site((([#"Effort tranchant";], [#"V";#sub[#"Ed";];#" / max(V";#sub[#"Rd,c";];#" ; V";#sub[#"Rd,s";];#")";], [#"V";#sub[#"Ed";];#" = 36,7 kN";#linebreak();#"cadres HA 6 mm tous les 15 cm";#linebreak();#"avec les cadres : 77,4 kN";], [#"36,7 / 77,4";], [#strong[#"= 0,47";];]),))

#astuce-exemple[#"V";#sub[#"Ed";];#" = 36,7 kN ; béton seul : 48,7 kN. Taux : ";#strong[#"0,47";];#".";]

=== #"4. Les barres tiennent-elles dans l’appui ?";

#"Un linteau a peu de longueur pour ancrer ses barres : seulement celle de son appui.";

#calculs-site((([#"Traction à ancrer";], [#"F";#sub[#"Ed";];#" = V";#sub[#"Ed";];#" cot θ / 2, ou V";#sub[#"Ed";];#" / 0,9 sans cadres comptés";], [#"V";#sub[#"Ed";];#" = 36,7 kN";#linebreak();#"cot θ : inclinaison des bielles de béton";], [#"36,7 × 1,18 / 2";], [#strong[#"= 21,7 kN";];]),))

#astuce-exemple[#"Longueur nécessaire : 19,7 cm, pour 22 relevés. Taux : ";#strong[#"0,89";];#".";]

#"Pour des barres lisses, la page prend les 50 diamètres du BAEL 91. Le résultat reste « non vérifié » : leur tenue dépend surtout de leurs crochets.";

=== #"5. Le mur s’écrase-t-il sous l’appui ?";

#calculs-site((([#"Mur sous l’appui";], [#"V";#sub[#"Ed";];#" / (β A";#sub[#"b";];#" f";#sub[#"d";];#")";], [#"V";#sub[#"Ed";];#" = 36,7 kN";#linebreak();#"A";#sub[#"b";];#" = 25 cm × 40 cm";#linebreak();#"f";#sub[#"b";];#" = 12 MPa ; f";#sub[#"m";];#" = 2 MPa ; γ";#sub[#"M";];#" = 3";], [#"36,7 / (1,179 × 1 000 cm² × 1,028 MPa)";], [#strong[#"= 0,30";];]),))

== #"Cas particuliers";

=== #"Un linteau rouillé";

#"Saisissez le diamètre restant. Le tableau « Et si la rouille avance ? » montre combien de millimètres peuvent encore partir. Dans l’exemple : ";#strong[#"4,9 mm";];#".";

=== #"Un linteau très haut pour sa portée";

#"Si la portée fait moins de trois fois la hauteur, l’Eurocode 2 (5.3.1) ne parle plus de poutre. Le résultat est « non vérifié ».";

=== #"Une poutre posée sur le linteau";

#"Choisissez « Avec une poutre ». Sa charge est comptée en entier : le mur ne la détourne pas.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"Le mur au-dessus";];#" : fissures en escalier, ouvertures, chaînages, planchers.";], [#strong[#"Les aciers";];#" : nombre, diamètre, crantés ou lisses, crochets.";], [#strong[#"L’appui";];#" : sa longueur de chaque côté, et l’état de la maçonnerie dessous.";], [#strong[#"La rouille";];#" : diamètre restant, béton éclaté, profondeur carbonatée.";], [#strong[#"La flèche et les fissures";];#" du linteau.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#"Étayer d’abord, si le linteau est fissuré ou très rouillé.";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Flexion";], [#"Moins de charge ; profilés d’acier de chaque côté ; linteau neuf";], [#"Effort tranchant ou ancrage";], [#"Réduire l’ouverture ; poteaux sous les bouts du linteau ; linteau neuf";], [#"Mur sous l’appui";], [#"Appui plus long ; sommier ; poteau";], [#"Rouille";], [#"Dégager et traiter l’acier, réparer le béton, couper l’arrivée d’eau";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Mur et plancher";


#donnees-site((([#"Largeur de l’ouverture";], [#"1,8 m";], [#"Exemple : à mesurer sur place";]), ([#"Largeur du linteau, dans l’épaisseur du mur";], [#"40 cm";], [#"Exemple : l’épaisseur du mur porté";]), ([#"Hauteur du linteau";], [#"25 cm";], [#"Exemple : à mesurer sur place";]), ([#"Appui de chaque côté";], [#"25 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"Barres du bas";], [#"4";], [#"Exemple : à relever au détecteur, puis par un sondage";]), ([#"Barres : Ø";], [#"14 mm";], [#"Exemple : à mesurer au pied à coulisse";]), ([#"Hauteur utile d";], [#"21 cm";], [#"Calcul : 25 cm, moins 2,5 cm d’enrobage, 6 mm de cadre et 7 mm, arrondi";]), ([#"Cadres : Ø, ou 0 sans cadres";], [#"6 mm";], [#"Exemple : à relever au détecteur";]), ([#"Cadres : espacement";], [#"15 cm";], [#"Exemple : à relever au détecteur";]), ([#"Cadres : brins";], [#"2";], [#"Exemple : un cadre simple";]), ([#"Longueur ancrée, depuis le bord de l’ouverture";], [#"22 cm";], [#"Calcul : 25 cm d’appui, moins 3 cm au bout des barres";]), ([#"Béton, fck";], [#"20 MPa";], [#"Exemple : béton ancien, à confirmer par des carottes";]), ([#"Acier, fyk";], [#"500 MPa";], [#"Exemple : barres à reliefs ; à vérifier selon l’époque";]), ([#"Épaisseur du mur porté";], [#"40 cm";], [#"Exemple : à mesurer dans l’ouverture";]), ([#"Hauteur de mur au-dessus du linteau";], [#"3 m";], [#"Exemple : à mesurer sur place";]), ([#"Poids du mur";], [#"20 kN/m³";], [#"Exemple : ordre de grandeur d’une maçonnerie de briques pleines enduite";]), ([#"Résistance des briques ou des pierres fb";], [#"12 MPa";], [#"Exemple : à remplacer par un essai sur des briques prélevées";]), ([#"Résistance du mortier fm";], [#"2 MPa";], [#"Mortiers anciens mesurés : 1,4 à 2,9 MPa (Łątka et Matysek, 2020)";]), ([#"Coefficient de sécurité γM";], [#"3";], [#"EN 1996-1-1, 2.4.3 : la valeur la plus prudente pour des blocs ordinaires";]), ([#"Largeur de mur à côté de l’ouverture";], [#"1,2 m";], [#"Exemple : à mesurer sur place";]), ([#"Hauteur de mur sous le linteau";], [#"2,1 m";], [#"Exemple : hauteur d’une porte";]), ([#"Barres du bas rouillées : Ø restant";], [#"0 mm";], [#"Exemple : barres supposées saines";]), ([#"Cadres rouillés : Ø restant";], [#"0 mm";], [#"Exemple : cadres supposés sains";]), ([#"Fissure la plus ouverte";], [#"0 mm";], [#"Exemple : pas de fissure";]), ([#"Flèche mesurée";], [#"0 mm";], [#"Exemple : flèche non mesurée";]), ([#"Profondeur carbonatée mesurée";], [#"0 mm";], [#"Exemple : carbonatation non mesurée";]), ([#"Plancher : charge permanente";], [#"8 kN/m";], [#"Exemple : 2,5 kN/m² sur 3,2 m de plancher";]), ([#"Plancher : charge d’exploitation";], [#"8 kN/m";], [#"Exemple : bureaux, 2,5 kN/m² sur 3,2 m de plancher";]), ([#"Part de longue durée ψ₂";], [#"0,3";], [#"EN 1990, tableau A1.1 : habitation ou bureaux";]), ([#"Part du mur portée par le linteau";], [#"Un triangle : mur sain au-dessus et à côté";], [#"Exemple : mur supposé sain, sans ouverture au-dessus";]), ([#"Surface des barres";], [#"À reliefs (crantées, nervurées)";], [#"Exemple : à voir dans un sondage";]), ([#"Bout des barres du bas";], [#"Droit, ou inconnu";], [#"Choix prudent : crochet non vu";]), ([#"Maçonnerie";], [#"Briques pleines";], [#"Exemple : à constater sous l’enduit";]), ([#"Joint de mortier dans l’épaisseur";], [#"Oui : plusieurs briques ou pierres dans l’épaisseur";], [#"Exemple : mur de 40 cm, fait de plusieurs briques";]),))


#dessin-site("linteau-repartie-elev.svg", [#"Ce que porte le linteau";])


#dessin-site("linteau-repartie-coupe.svg", [#"Coupe";])


#dessin-site("linteau-repartie-gP.svg", [#"Ce que subit le linteau";])


#calcul-site(((titre: [#"1. Ce que porte le linteau (5.3.2.2)";]),
  (nom: [#"Portée de calcul";], formule: [#"L = L";#sub[#"0";];#" + 2 × min(h ; a) / 2";], valeurs: [#"1,80 + 2 × min(0,25 ; 0,250) / 2";], resultat: [#"2,050 m";]),
  (nom: [#"Hauteur du triangle";], formule: [#"h";#sub[#"t";];#" = (L / 2) tan 60°";], valeurs: [#"2,050 / 2 × 1,732";], resultat: [#"1,78 m";]),
  (nom: [#"Maçonnerie portée";], formule: [#"W = ½ L h";#sub[#"t";];#" t γ";], valeurs: [#"0,5 × 2,050 × 1,78 × 0,40 × 20,0";], resultat: [#"14,6 kN";]),
  (nom: [#"Poids du linteau et plancher";], formule: [#"g";#sub[#"r";];#" = 25 b h + g";], valeurs: [#"25 × 0,40 × 0,25 + 8,00";], resultat: [#"10,50 kN/m";]),
  (nom: [#"Moment maximal";], formule: [#"M";#sub[#"Ed";];#" = 1,35 (W L / 6 + g";#sub[#"r";];#" L² / 8) + 1,5 q L² / 8";], valeurs: [#"1,35 × (14,6 × 2,050 / 6 + 10,50 × 2,050² / 8) + 1,5 × 8,00 × 2,050² / 8";], resultat: [#"20,5 kN·m";]),
  (nom: [#"Tranchant maximal";], formule: [#"V";#sub[#"Ed";];#" = (1,35 (W + g";#sub[#"r";];#" L) + 1,5 q L) / 2";], valeurs: [#"(1,35 × (14,6 + 10,50 × 2,050) + 1,5 × 8,00 × 2,050) / 2";], resultat: [#"36,7 kN";]),
  (titre: [#"2. Flexion (6.1)";]),
  (nom: [#"Résistances de calcul";], formule: [#"f";#sub[#"cd";];#" = f";#sub[#"ck";];#" / 1,5 ; f";#sub[#"yd";];#" = f";#sub[#"yk";];#" / 1,15";], valeurs: [], resultat: [#"13,3 ; 434,8 MPa";]),
  (nom: [#"Section d’acier restante";], formule: [#"A";#sub[#"s";];#" = n π Ø² / 4, avec le Ø restant";], valeurs: [#"4 × π × (14,0 mm)² / 4";], resultat: [#"6,16 cm²";]),
  (nom: [#"Axe neutre et bras de levier";], formule: [#"x = A";#sub[#"s";];#" σ";#sub[#"s";];#" / (0,8 b f";#sub[#"cd";];#") ; z = d − 0,4 x";], valeurs: [], resultat: [#"6,3 ; 18,5 cm";]),
  (nom: [#"Moment résistant";], formule: [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" σ";#sub[#"s";];#" z";], valeurs: [#"6,16 cm² × 434,8 MPa × 0,1849 m";], resultat: [#"49,5 kN·m";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], valeurs: [#"20,5 / 49,5";], resultat: [#"0,41";]),
  (titre: [#"3. Effort tranchant (6.2)";]),
  (nom: [#"Résistance du béton seul";], formule: [#"V";#sub[#"Rd,c";];#", béton seul (6.2.2)";], valeurs: [], resultat: [#"48,7 kN";]),
  (nom: [#"Résistance avec les cadres";], formule: [#"V";#sub[#"Rd,s";];#" = (A";#sub[#"sw";];#" / s) 0,9 d f";#sub[#"yd";];#" × 2,5, sans dépasser V";#sub[#"Rd,max";];], valeurs: [#"min(0,565 cm² / 0,15 m × 0,9 × 0,210 m × 434,8 MPa × 2,500 ; 191,9 kN)";], resultat: [#"77,4 kN";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / max(V";#sub[#"Rd,c";];#" ; V";#sub[#"Rd,s";];#")";], valeurs: [#"36,7 / 77,4";], resultat: [#"0,47";]),
  (titre: [#"4. Ancrage sur l’appui (8.4.4 et 9.2.1.4)";]),
  (nom: [#"Traction à ancrer";], formule: [#"F";#sub[#"Ed";];#" = V";#sub[#"Ed";];#" cot θ / 2";], valeurs: [#"36,7 × 1,18 / 2";], resultat: [#"21,7 kN";]),
  (nom: [#"Longueur d’ancrage";], formule: [#"l";#sub[#"bd";];#" = (Ø / 4) σ";#sub[#"s";];#" / f";#sub[#"bd";];#", au moins l";#sub[#"b,min";];], valeurs: [#"σ";#sub[#"s";];#" = 35,2 MPa ; f";#sub[#"bd";];#" = 2,32 MPa ; l";#sub[#"b,min";];#" = 19,7 cm";], resultat: [#"19,7 cm ; 0,89";]),
  (titre: [#"5. Mur sous l’appui (EN 1996-1-1, 6.1.3)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];#", K réduit de 20 %";], valeurs: [#"0,44 × 12,0";#super[#"0,7";];#" × 2,0";#super[#"0,3";];], resultat: [#"3,08 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,08 / 3,0";], resultat: [#"1,028 MPa";]),
  (nom: [#"Mur sous l’appui";], formule: [#"V";#sub[#"Ed";];#" / (β A";#sub[#"b";];#" f";#sub[#"d";];#")";], valeurs: [#"36,7 / (1,179 × 1 000 cm² × 1,028 MPa)";], resultat: [#"0,30";]),
  (titre: [#"6. Flèches, fluage et retrait compris (7.4.3)";]),
  (nom: [#"Module du béton de longue durée";], formule: [#"E";#sub[#"c,eff";];#" = E";#sub[#"cm";];#" / (1 + φ)";], valeurs: [#"29 962 / (1 + 2,83)";], resultat: [#"7 821 MPa";]),
  (nom: [#"Moment de fissuration";], formule: [#"M";#sub[#"cr";];#" = f";#sub[#"ctm";];#" I";#sub[#"1";];#" / (h − x";#sub[#"1";];#")";], valeurs: [], resultat: [#"9,9 kN·m";]),
  (nom: [#"Retrait final du béton (3.1.4)";], formule: [#"ε";#sub[#"cs";];#" = k";#sub[#"h";];#" ε";#sub[#"cd,0";];#" + ε";#sub[#"ca";];], valeurs: [#"0,83 × 0,544 ‰ + 0,025 ‰";], resultat: [#"0,48 ‰";]),
  (nom: [#"Courbure due au retrait (7.4.3 (6))";], formule: [#"1 / r";#sub[#"cs";];#" = ε";#sub[#"cs";];#" (E";#sub[#"s";];#" / E";#sub[#"c,eff";];#") A";#sub[#"s";];#" (d − x) / I";], valeurs: [#"section non fissurée, puis fissurée";], resultat: [#"0,90 et 2,66 ‰/m";]),
  (nom: [#"Flèche totale";], formule: [#"w ≤ L / 250";], valeurs: [#"2,28 / 8,20";], resultat: [#"0,28";]),
  (nom: [#"Flèche ajoutée par la charge";], formule: [#"w";#sub[#"q";];#" ≤ L / 500";], valeurs: [#"0,45 / 4,10";], resultat: [#"0,11";]),))


#verifs-site((([#"Flexion";], [#"6.1";], [#"20,5 pour 49,5 kN·m";], 0.4134), ([#"Effort tranchant";], [#"6.2";], [#"36,7 pour 77,4 kN";], 0.4733), ([#"Ancrage des barres du bas";], [#"8.4.4 et 9.2.1.4";], [#"19,7 pour 22 cm";], 0.8941), ([#"Mur sous l’appui";], [#"EC6, 6.1.3";], [#"36,7 pour 121 kN";], 0.3024), ([#"Flèche totale";], [#"7.4.1 (4), L/250";], [#"2,28 pour 8,2 mm";], 0.2779), ([#"Flèche ajoutée";], [#"7.4.1 (5), L/500";], [#"0,455 pour 4,1 mm";], 0.1109),))


=== #"Avec une poutre";


Ce qui change dans les données :


#donnees-site((([#"Poutre : réaction permanente";], [#"5 kN";], [#"Exemple : 6 m² de plancher en bois à 0,8 kN/m² environ";]), ([#"Poutre : réaction d’exploitation";], [#"15 kN";], [#"Exemple : bureaux, 6 m² à 2,5 kN/m²";]), ([#"Poutre : distance au bord de l’ouverture";], [#"0,9 m";], [#"Calcul : le milieu de l’ouverture, la pire place en flexion";]),))


#dessin-site("linteau-ponctuelle-elev.svg", [#"Ce que porte le linteau";])


#dessin-site("linteau-ponctuelle-gP.svg", [#"Ce que subit le linteau";])


#calcul-site(((titre: [#"1. Ce que porte le linteau (5.3.2.2)";]),
  (nom: [#"Portée de calcul";], formule: [#"L = L";#sub[#"0";];#" + 2 × min(h ; a) / 2";], valeurs: [#"1,80 + 2 × min(0,25 ; 0,250) / 2";], resultat: [#"2,050 m";]),
  (nom: [#"Hauteur du triangle";], formule: [#"h";#sub[#"t";];#" = (L / 2) tan 60°";], valeurs: [#"2,050 / 2 × 1,732";], resultat: [#"1,78 m";]),
  (nom: [#"Maçonnerie portée";], formule: [#"W = ½ L h";#sub[#"t";];#" t γ";], valeurs: [#"0,5 × 2,050 × 1,78 × 0,40 × 20,0";], resultat: [#"14,6 kN";]),
  (nom: [#"Poids du linteau et plancher";], formule: [#"g";#sub[#"r";];#" = 25 b h + g";], valeurs: [#"25 × 0,40 × 0,25 + 8,00";], resultat: [#"10,50 kN/m";]),
  (nom: [#"Moment maximal";], formule: [#"Maximum le long de la portée, avec la poutre";], valeurs: [], resultat: [#"35,5 kN·m";]),
  (nom: [#"Tranchant maximal";], formule: [#"La plus forte des deux réactions, avec la poutre";], valeurs: [], resultat: [#"51,3 kN";]),
  (titre: [#"2. Flexion (6.1)";]),
  (nom: [#"Résistances de calcul";], formule: [#"f";#sub[#"cd";];#" = f";#sub[#"ck";];#" / 1,5 ; f";#sub[#"yd";];#" = f";#sub[#"yk";];#" / 1,15";], valeurs: [], resultat: [#"13,3 ; 434,8 MPa";]),
  (nom: [#"Section d’acier restante";], formule: [#"A";#sub[#"s";];#" = n π Ø² / 4, avec le Ø restant";], valeurs: [#"4 × π × (14,0 mm)² / 4";], resultat: [#"6,16 cm²";]),
  (nom: [#"Axe neutre et bras de levier";], formule: [#"x = A";#sub[#"s";];#" σ";#sub[#"s";];#" / (0,8 b f";#sub[#"cd";];#") ; z = d − 0,4 x";], valeurs: [], resultat: [#"6,3 ; 18,5 cm";]),
  (nom: [#"Moment résistant";], formule: [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" σ";#sub[#"s";];#" z";], valeurs: [#"6,16 cm² × 434,8 MPa × 0,1849 m";], resultat: [#"49,5 kN·m";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];], valeurs: [#"35,5 / 49,5";], resultat: [#"0,72";]),
  (titre: [#"3. Effort tranchant (6.2)";]),
  (nom: [#"Résistance du béton seul";], formule: [#"V";#sub[#"Rd,c";];#", béton seul (6.2.2)";], valeurs: [], resultat: [#"48,7 kN";]),
  (nom: [#"Résistance avec les cadres";], formule: [#"V";#sub[#"Rd,s";];#" = (A";#sub[#"sw";];#" / s) 0,9 d f";#sub[#"yd";];#" × 2,5, sans dépasser V";#sub[#"Rd,max";];], valeurs: [#"min(0,565 cm² / 0,15 m × 0,9 × 0,210 m × 434,8 MPa × 2,500 ; 191,9 kN)";], resultat: [#"77,4 kN";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / max(V";#sub[#"Rd,c";];#" ; V";#sub[#"Rd,s";];#")";], valeurs: [#"51,3 / 77,4";], resultat: [#"0,66";]),
  (titre: [#"4. Ancrage sur l’appui (8.4.4 et 9.2.1.4)";]),
  (nom: [#"Traction à ancrer";], formule: [#"F";#sub[#"Ed";];#" = V";#sub[#"Ed";];#" cot θ / 2";], valeurs: [#"51,3 × 1,66 / 2";], resultat: [#"42,4 kN";]),
  (nom: [#"Longueur d’ancrage";], formule: [#"l";#sub[#"bd";];#" = (Ø / 4) σ";#sub[#"s";];#" / f";#sub[#"bd";];#", au moins l";#sub[#"b,min";];], valeurs: [#"σ";#sub[#"s";];#" = 68,9 MPa ; f";#sub[#"bd";];#" = 2,32 MPa ; l";#sub[#"b,min";];#" = 19,7 cm";], resultat: [#"19,7 cm ; 0,89";]),
  (titre: [#"5. Mur sous l’appui (EN 1996-1-1, 6.1.3)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];#", K réduit de 20 %";], valeurs: [#"0,44 × 12,0";#super[#"0,7";];#" × 2,0";#super[#"0,3";];], resultat: [#"3,08 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,08 / 3,0";], resultat: [#"1,028 MPa";]),
  (nom: [#"Mur sous l’appui";], formule: [#"V";#sub[#"Ed";];#" / (β A";#sub[#"b";];#" f";#sub[#"d";];#")";], valeurs: [#"51,3 / (1,179 × 1 000 cm² × 1,028 MPa)";], resultat: [#"0,42";]),
  (titre: [#"6. Flèches, fluage et retrait compris (7.4.3)";]),
  (nom: [#"Module du béton de longue durée";], formule: [#"E";#sub[#"c,eff";];#" = E";#sub[#"cm";];#" / (1 + φ)";], valeurs: [#"29 962 / (1 + 2,83)";], resultat: [#"7 821 MPa";]),
  (nom: [#"Moment de fissuration";], formule: [#"M";#sub[#"cr";];#" = f";#sub[#"ctm";];#" I";#sub[#"1";];#" / (h − x";#sub[#"1";];#")";], valeurs: [], resultat: [#"9,9 kN·m";]),
  (nom: [#"Retrait final du béton (3.1.4)";], formule: [#"ε";#sub[#"cs";];#" = k";#sub[#"h";];#" ε";#sub[#"cd,0";];#" + ε";#sub[#"ca";];], valeurs: [#"0,83 × 0,544 ‰ + 0,025 ‰";], resultat: [#"0,48 ‰";]),
  (nom: [#"Courbure due au retrait (7.4.3 (6))";], formule: [#"1 / r";#sub[#"cs";];#" = ε";#sub[#"cs";];#" (E";#sub[#"s";];#" / E";#sub[#"c,eff";];#") A";#sub[#"s";];#" (d − x) / I";], valeurs: [#"section non fissurée, puis fissurée";], resultat: [#"0,90 et 2,66 ‰/m";]),
  (nom: [#"Flèche totale";], formule: [#"w ≤ L / 250";], valeurs: [#"3,30 / 8,20";], resultat: [#"0,40";]),
  (nom: [#"Flèche ajoutée par la charge";], formule: [#"w";#sub[#"q";];#" ≤ L / 500";], valeurs: [#"0,79 / 4,10";], resultat: [#"0,19";]),))


#verifs-site((([#"Flexion";], [#"6.1";], [#"35,5 pour 49,5 kN·m";], 0.7162), ([#"Effort tranchant";], [#"6.2";], [#"51,3 pour 77,4 kN";], 0.6621), ([#"Ancrage des barres du bas";], [#"8.4.4 et 9.2.1.4";], [#"19,7 pour 22 cm";], 0.8941), ([#"Mur sous l’appui";], [#"EC6, 6.1.3";], [#"51,3 pour 121 kN";], 0.4231), ([#"Flèche totale";], [#"7.4.1 (4), L/250";], [#"3,3 pour 8,2 mm";], 0.4027), ([#"Flèche ajoutée";], [#"7.4.1 (5), L/500";], [#"0,791 pour 4,1 mm";], 0.1930),))

== #"Ce que cette page ne vérifie pas";

#list([#"La poussée de l’arc sur les côtés de l’ouverture, ni leur stabilité.";], [#"Le mur à côté de l’ouverture, sous toute sa charge : voir la page Mur.";], [#"Les linteaux en bois, en acier, en pierre ou en brique, et les linteaux précontraints.";], [#"L’adhérence perdue par la rouille, la torsion, le feu et le séisme.";], [#"L’étaiement et les phases de travaux.";])

#"Hypothèses : appuis simples ; triangle à 60° sur la portée de calcul ; charges du plancher et de la poutre comptées en entier. L’angle de 60° est une pratique courante, pas une règle de l’Eurocode. La norme britannique BS 5977-1, connue par des citations seulement, retient un triangle plus plat, à 45°, donc plus léger.";

#"Sources : EN 1992-1-1:2004 et EN 1996-1-1:2005, lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Barres lisses : BAEL 91 révisé 99, A.6.1,221. Carbonatation en racine du temps : fiche D1-1 archivée avec le guide.";

== #"Comment ce calcul est contrôlé";

#"2 812 résultats sont comparés à un second programme, écrit à part. L’écart le plus grand est de 0,08 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Pourquoi ne pas toujours compter tout le mur ?";

#"C’est plus sûr, mais trop sévère pour un mur haut et sain. Essayez les deux : si le linteau tient avec tout le mur, la question ne se pose plus.";

=== #"Le linteau est fissuré au milieu. Est-ce grave ?";

#"Une fissure fine est normale dans le béton armé. Au-delà de 0,3 mm, ou si elle est en biais près d’un appui, il faut en chercher la cause.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Résistances de calcul du béton et de l’acier";], [#"EN 1992-1-1:2004, 3.1.6 et 3.2.7, tableau 2.1N"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"αcc = 1,0, valeur conseillée. L’annexe française la garde, d’après un guide du Sétra.";]], [#"lu en anglais";], [#"Flexion : sections planes, diagramme rectangulaire du béton";], [#"EN 1992-1-1:2004, 3.1.7 (3) et 6.1";], [#"lu en anglais";], [#"Portée de calcul et largeur de dalle associée à la poutre";], [#"EN 1992-1-1:2004, 5.3.2.1 et 5.3.2.2";], [#"lu en anglais";], [#"Effort tranchant, béton sans cadres";], [#"EN 1992-1-1:2004, 6.2.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"vmin : valeur conseillée, gardée par l’annexe française pour les poutres, d’après un guide du Sétra. Pour une dalle qui répartit la charge en travers, l’annexe donne 0,34 √fck / γc, plus élevée. Le site ne l’applique pas : c’est prudent.";]], [#"lu en anglais";], [#"Effort tranchant, avec cadres verticaux";], [#"EN 1992-1-1:2004, 6.2.3 (3), expressions (6.8) et (6.9)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Inclinaison des bielles : cot θ = 2,5, la plus favorable permise. L’annexe française garde cette limite en flexion simple, d’après un guide du Sétra.";]], [#"lu en anglais";], [#"Ancrage des barres sur l’appui";], [#"EN 1992-1-1:2004, 8.4.2 à 8.4.4 et 9.2.1.4"; #linebreak();#text(size: 0.9em)[*Écart :* #"Adhérence médiocre comptée d’office (η1 = 0,7), faute de connaître le coulage.";]], [#"lu en anglais";], [#"Flèches, section fissurée, fluage et retrait compris";], [#"EN 1992-1-1:2004, 3.1.4, 7.4.1 (4) et (5), 7.4.3, annexe B"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Retrait : effet de l’épaisseur, part endogène et évolution dans le temps lus dans les Techniques de l’Ingénieur, qui citent l’Eurocode. La formule du retrait de séchage (annexe B.2, ciment de classe N) est écrite de mémoire, et retrouvée sur cinq valeurs du tableau 3.2. Fluage de l’annexe B lu dans un guide du Sétra. Les limites L/250 et L/500 sont celles de l’Eurocode.";]], [#"lu en anglais";], [#"Aires des barres et des treillis, choix du commerce";], [#"Géométrie ; treillis : catalogue ADETS";], [#"statique ou choix du site";], [#"Part du mur portée par un linteau";], [#"Triangle à 60° sur la portée de calcul, ou toute la hauteur du mur"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Pratique courante. La BS 5977-1, connue par des citations seulement, retient un triangle à 45°, plus léger.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Les charges posées au-dessus du triangle sont comptées en entier.";]], [#"statique ou choix du site";], [#"Ancrage des barres lisses";], [#"BAEL 91 révisé 99, A.6.1,221 et A.6.1,253"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"50 diamètres pour les nuances Fe E 215 et Fe E 235. Avec un crochet, le BAEL admet 0,6 fois cette longueur ; le site retient 0,7.";]], [#"édition ancienne lue";], [#"Avance de la carbonatation";], [#"Profondeur proportionnelle à la racine carrée du temps"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans la fiche D1-1 du cahier interactif sur l’auscultation des ouvrages d’art (2017).";]], [#"source secondaire";], [#"Résistance d’une maçonnerie en compression";], [#"EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.";]], [#"lu en anglais";], [#"Charge concentrée sur un mur";], [#"EN 1996-1-1:2005, 6.1.3, expressions (6.9) à (6.11)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Aucune majoration pour des moellons ou une maçonnerie de résistance saisie.";]], [#"lu en anglais";])
