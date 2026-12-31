// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Poutre ou solive en bois"; <s-solive>

#vous-etes-ici(<s-solive>)

#ouverture-site("solive", [#"Une poutre en bois sur deux appuis, seule ou renforcée par des profilés en U ou du lamibois boulonnés sur ses côtés.";], [#"Poutre ou solive en bois";], [#"Eurocode 0 (EN 1990) ; Eurocode 5 (EN 1995-1-1) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-8) ; NF EN 338 pour les classes de bois";])


#"Une vieille poutre en bois plie souvent trop avant de manquer de résistance. On la renforce en boulonnant sur ses côtés des pièces plus raides : c’est le moisage. Deux profilés en U la serrent, ou deux planches épaisses de lamibois.";

#"Dans un immeuble sans ascenseur, le poids décide autant que le calcul. Un U trop lourd se coupe en deux et se raccorde sur place par une éclisse. La page vérifie la poutre, le renfort, les boulons et l’éclisse.";

== #"Le calcul, pas à pas";

#"Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture : une poutre de 20 × 22 cm et de 5 m, dans un logement, avec deux UPE 160. Les vôtres sont dans « Note de calcul ».";

=== #"1. Le bois seul suffit-il ?";

#calculs-site((([#"Moment demandé";], [#"M";#sub[#"Ed";];#" = (1,35 g + 1,5 q) L² / 8";], [#"L = 5 m";#linebreak();#"g = 1,5 kN/m² × 2,5 m + poids propre = 3,93 kN/m";#linebreak();#"q = 1,5 kN/m² × 2,5 m";], [#"(1,35 × 3,93 + 1,5 × 3,75) × 5² / 8";], [#strong[#"= 34,2 kN·m";];]),
  ([#"Flexion du bois";], [#"M / W ≤ k";#sub[#"mod";];#" k";#sub[#"h";];#" f";#sub[#"m,k";];#" / 1,3";], [#"b = 20 cm ; h = 22 cm";#linebreak();#"C24 : 24 MPa ; k";#sub[#"mod";];#" = 0,80";#linebreak();#"bois seul, sans renfort";], [#"21,2 / 14,8 MPa";], [#strong[#"= 1,43";];]),
  ([#"Cisaillement du bois";], [#"1,5 V / (0,67 b h) ≤ k";#sub[#"mod";];#" f";#sub[#"v,k";];#" / 1,3";], [#"b = 20 cm ; h = 22 cm";#linebreak();#"C24 : 4,0 MPa";#linebreak();#"part du bois, avec le renfort";], [#"9,6 kN ; 0,49 / 2,46 MPa";], [#strong[#"= 0,20";];]),))

#"Le bois supporte mieux une charge brève qu’une charge durable : c’est le rôle de k";#sub[#"mod";];#". Le nombre 0,67 tient compte des fentes de séchage.";

#astuce-exemple[#"M";#sub[#"Ed";];#" = 34,2 kN·m, soit 21,2 MPa pour 14,8 admis : taux de ";#strong[#"1,43";];#". La flèche finale serait de 44,7 mm pour 20,0 : taux de ";#strong[#"2,23";];#". Il faut renforcer.";]

=== #"2. La flèche mesurée est-elle normale ?";

#"Le bois flue : sous une charge permanente, sa flèche continue de croître pendant des années. En local chauffé, elle augmente de 60 %.";

#astuce-exemple[#"Sans meubles, cette poutre fléchirait de 16,4 mm neuve, et de 26,2 mm après des années. Une mesure entre les deux est normale ; au-delà, il y a autre chose à chercher.";]

=== #"3. Qui porte quoi ?";

#"Les pièces boulonnées plient ensemble. Chacune prend donc une part égale à sa part de rigidité.";

#calculs-site((([#"Part du renfort, au début";], [#"E";#sub[#"r";];#" I";#sub[#"r";];#" / (E I + E";#sub[#"r";];#" I";#sub[#"r";];#")";], [#"bois : 1 952 kN·m²";#linebreak();#"deux UPE 160 : 3 826 kN·m²";], [#"3 826 / 5 778";], [#strong[#"= 66 %";];]),
  ([#"Part du renfort, après fluage";], [#"la même, le module du bois étant divisé par 1 + k";#sub[#"def";];], [#"mêmes rigidités";#linebreak();#"k";#sub[#"def";];#" : tableau 3.2, local chauffé";], [#"k";#sub[#"def";];#" = 0,60";], [#strong[#"= 76 %";];]),))

#astuce-exemple[#"Les deux U prennent 66 % de la charge au début, puis 76 %. Le bois descend à un taux de ";#strong[#"0,52";];#", et chaque U travaille à ";#strong[#"0,51";];#".";]

=== #"4. Les boulons passent-ils la charge ?";

#"La charge arrive sur le bois ; les boulons la transmettent aux renforts. Le bois peut s’écraser sous le boulon, le boulon plier, ou le bois se fendre.";

#calculs-site((([#"Boulons courants";], [#"charge transmise au mètre × espacement ≤ k";#sub[#"mod";];#" F";#sub[#"v,Rk";];#" / 1,3";], [#"écart maximal choisi = 40 cm";#linebreak();#"le boulon voisin de l’éclisse en porte davantage";#linebreak();#"un M14 porte 7,13 kN";], [#"4,32 kN/m × 0,47 m = 2,02 kN";], [#strong[#"= 0,28";];]),))

#"Les boulons sont alternés, l’un en haut, l’autre en bas. À mi-hauteur, le bois subit le cisaillement le plus fort et il est souvent déjà fendu : y aligner des trous le couperait en deux. Les trous sont déduits du bois et du renfort.";

#calculs-site((([#"Boulons, distance aux bords";], [#"au moins quatre fois le diamètre";], [#"M14, au milieu de la hauteur";#linebreak();#"h = 22 cm";], [#"4 × 14 = 56 mm, pour 70 mm au moins";], [#strong[#"respectée";];]),
  ([#"Fendage du bois";], [#"14 b √(h";#sub[#"e";];#" / (1 − h";#sub[#"e";];#" / h)), h";#sub[#"e";];#" étant la distance du boulon au bord chargé";], [#"b = 20 cm";#linebreak();#"h = 22 cm";#linebreak();#"h";#sub[#"e";];#" : du boulon au bord chargé";], [#"h";#sub[#"e";];#" = 7,0 cm ; 4,05 / 17,46 kN";], [#strong[#"= 0,23";];]),))

#"Aucun boulon ne traverse le bois au droit de l’éclisse : il en faut un de chaque côté, à 5 cm du bout des plats. Avec deux U aux coupes croisées, cela fait deux endroits. Ces boulons portent un peu plus que les autres, et le calcul en tient compte.";

=== #"5. Faut-il couper le U ?";

#astuce-exemple[#"Un UPE 160 de 5,24 m pèse 89 kg. Coupé au tiers, sa plus longue pièce pèse 59 kg.";]

#"Si la plus longue pièce reste trop lourde, la page prévoit deux coupes, donc trois pièces.";

=== #"6. L’éclisse tient-elle ?";

#"Au tiers, le moment est encore proche de son maximum. L’éclisse doit le transmettre presque entier, avec un plat sur l’âme et un plat sous l’aile du bas, de même longueur. Le plat du haut est facultatif : il gêne si le U est posé contre le plancher.";

#calculs-site((([#"Contrainte dans les plats";], [#"M y / I";#sub[#"net";];#" ≤ f";#sub[#"y";];#", les plats formant ensemble une seule section, trous déduits";], [#"plat d’âme = 12 mm ; plat d’aile = 12 mm";#linebreak();#"acier S355";#linebreak();#"M = 12,6 kN·m";], [#"301 / 355 MPa";], [#strong[#"= 0,85";];]),
  ([#"Boulons des ailes";], [#"effort du plat d’aile / nombre de boulons d’un côté";], [#"plat du bas : 106,4 kN";#linebreak();#"3 boulons M16, classe 8.8";], [#"106,4 / 3 = 35,5, pour 60,3 et 81,1 kN";], [#strong[#"= 0,59";];]),
  ([#"Boulons de l’âme";], [#"la part de moment de l’âme, le tranchant et, sans plat du haut, l’effort du plat du bas en sens inverse";], [#"6 boulons M16, classe 8.8";#linebreak();#"M = 12,6 kN·m";], [#"Σr² = 259 cm² ; 25,5 / 46,1 kN";], [#strong[#"= 0,55";];]),))

#astuce-exemple[#"M = 12,6 kN·m. Le plat du bas prend 106,4 kN. Avec 3 boulons par aile et 6 dans l’âme, des plats de 12 mm en S355 : taux de l’éclisse de ";#strong[#"0,85";];#". Les mêmes plats en S235 donneraient 1,28 : refusé.";]

#"Avec un second plat sur l’aile du haut, le taux tomberait à 0,72. Sans lui, ce sont les plats qui limitent, pas les boulons : les épaissir ou monter en nuance sert plus qu’ajouter des boulons.";

=== #"7. Plie-t-elle encore trop ?";

#calculs-site((([#"Flèche finale";], [#"charges durables avec le bois flué, puis le reste de q avec le bois non flué";], [#"L = 5 m";#linebreak();#"ψ";#sub[#"2";];#" = 0,3";#linebreak();#"limite : L / 250";#linebreak();#"renfort compris";], [#"12,4 / 20,0 mm (L / 250)";], [#strong[#"= 0,62";];]),))

#astuce-exemple[#"La flèche finale tombe de 44,7 mm à ";#strong[#"12,4 mm";];#", pour 20,0. Taux le plus élevé, tout compris : ";#strong[#"0,85";];#".";]

== #"Cas particuliers";

=== #"Comparer aux usages";

#"L’entraxe courant des solives est de 40 à 60 cm. Les planchers anciens ont souvent des solives plus serrées, tous les 30 à 50 cm. Au-delà de 60 cm, le plancher posé dessus travaille davantage : il se vérifie aussi.";

#"Une solive en bois scié porte d’habitude jusqu’à 4 ou 5 m, et les bois massifs du commerce font 6 à 7 m de long. Au-delà, on passe au lamellé-collé ou au lamibois.";

#"Une section ancienne plus forte que l’usage n’est pas une réserve certaine : le bois peut être abîmé, et sa classe est supposée. Une section plus faible n’est pas une faute : elle porte peut-être moins de plancher. C’est pourquoi la page refait le calcul au lieu de comparer des sections entre elles.";

=== #"Kerto ou acier ?";

#"Le Kerto-S est un lamibois : des feuilles d’épicéa collées dans le même sens. Deux pièces se montent à la main, se coupent à la scie et se passent d’éclisse. Mais il est quinze fois moins raide que l’acier : il aide une poutre un peu faible, rarement une poutre très insuffisante. Comparez les deux dans « Renforts qui conviennent ».";

=== #"Les boulons de l’âme, contre le bois";

#"Le dos du U est plaqué contre le bois : les têtes des boulons d’âme n’ont pas de place. Creuser le bois à cet endroit l’affaiblit. Mieux vaut des boulons qui traversent aussi la poutre, ou des têtes fraisées, à calculer à part.";

=== #"Le renfort ne va pas jusqu’aux murs";

#"Choisissez « Arrêtés au bord des murs ». Les bouts du renfort s’accrochent alors au bois, qui garde tout l’effort tranchant et tout l’appui. Cela ne convient pas si les bouts de la poutre sont abîmés.";

=== #"Pourquoi pas des UAP ?";

#"Les profilés UAP ne figurent plus au catalogue employé ici. Les UPE, à ailes parallèles eux aussi, les remplacent ; l’écrou y porte à plat. Les ailes des UPN sont en pente : il faut des rondelles biaises.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La section du bois";];#", au milieu et près des murs.";], [#strong[#"L’état des bouts";];#", dans les murs : c’est là que le bois pourrit. Percer ou sonder.";], [#strong[#"La flèche";];#", avec un fil tendu, et ce que porte le plancher ce jour-là.";], [#strong[#"Les entailles et les gros nœuds";];#", surtout en bas, au milieu.";], [#strong[#"Le chemin d’accès";];#" : escalier, paliers, longueur qui peut tourner.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Flèche";], [#"Soulager la poutre avant la pose ; renfort plus haut";], [#"Plats d’éclisse";], [#"Plats plus épais ou en S355 ; couper au quart ; plat sur l’aile du haut";], [#"Boulons d’éclisse";], [#"Laisser le site en ajouter, jusqu’à 6 par aile et par côté ; diamètre ou classe au-dessus";], [#"Boulons courants";], [#"Les rapprocher ; un diamètre au-dessus";], [#"Appui du bois";], [#"Poser les renforts sur les murs ; sabot ou corbeau";], [#"Pièce trop lourde";], [#"Kerto ; deux coupes ; U plus petit de chaque côté";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Répartie";


#donnees-site((([#"Portée, entre appuis";], [#"5 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Largeur de plancher portée";], [#"2,5 m";], [#"Exemple : écart entre poutres, à mesurer";]), ([#"Largeur b";], [#"20 cm";], [#"Exemple : à mesurer, bois sain seulement";]), ([#"Hauteur h";], [#"22 cm";], [#"Exemple : à mesurer, bois sain seulement";]), ([#"Longueur d’appui sur le mur";], [#"12 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"Bois abîmé, par face";], [#"0 mm";], [#"Exemple : bois supposé sain";]), ([#"Flèche mesurée";], [#"0 mm";], [#"Exemple : flèche non mesurée";]), ([#"Charge présente ce jour-là";], [#"0 kN/m²";], [#"Exemple : flèche non mesurée, donc sans objet";]), ([#"Plancher, hors poids de la poutre";], [#"1,5 kN/m²";], [#"Exemple : plancher et cloisons ; à calculer d’après les couches trouvées";]), ([#"Charge répartie";], [#"1,5 kN/m²";], [#"Habitation (EN 1991-1-1, tableau 6.2 : 1,5 à 2 kN/m²)";]), ([#"Part durable de q, ψ2";], [#"0,3";], [#"EN 1990, tableau A1.1 : habitation";]), ([#"Charge ponctuelle de l’usage, Qk";], [#"0 kN";], [#"Exemple : charge ponctuelle non étudiée";]), ([#"Espacement des boulons";], [#"40 cm";], [#"Projet de renfort : écart essayé, que le calcul vérifie";]), ([#"Poids maximal d’une pièce";], [#"60 kg";], [#"Choix de chantier : une pièce que deux personnes montent à la main";]), ([#"Place de l’éclisse, en part de la portée";], [#"33 %";], [#"Choix de projet : au tiers de la portée, loin du moment le plus fort";]), ([#"Épaisseur du plat d’âme";], [#"12 mm";], [#"Projet de renfort : épaisseur essayée, que le calcul vérifie";]), ([#"Épaisseur des plats d’aile";], [#"12 mm";], [#"Projet de renfort : épaisseur essayée, que le calcul vérifie";]), ([#"Écart entre boulons d’aile";], [#"70 mm";], [#"Projet de renfort : écart essayé, que le calcul vérifie";]), ([#"Au début : portée divisée par";], [#"300";], [#"EN 1995-1-1, tableau 7.2 : de 300 à 500";]), ([#"Finale : portée divisée par";], [#"250";], [#"EN 1995-1-1, tableau 7.2 : de 250 à 350";]), ([#"Classe du bois";], [#"C24, bon résineux";], [#"Exemple : à confirmer par un classement ; sinon, prendre C18";]), ([#"Milieu";], [#"Local chauffé (classe 1)";], [#"Exemple : logement chauffé";]), ([#"Usage du plancher";], [#"Logement, bureau (moyen terme)";], [#"EN 1995-1-1, 2.3.1.2 : charge d’exploitation d’un plancher";]), ([#"Raideur du bois employée";], [#"Celle de la classe";], [#"Exemple : flèche non mesurée, donc module de la classe";]), ([#"Renfort";], [#"Profilé en U, acier";], [#"Projet de renfort : choix à étudier";]), ([#"Côtés";], [#"Les deux";], [#"Projet de renfort : un U de chaque côté, sans torsion";]), ([#"Nuance";], [#"S235";], [#"Projet de renfort : nuance courante, à commander";]), ([#"Pose du renfort";], [#"Poutre soulagée par des étais";], [#"Projet de renfort : étais posés avant le boulonnage";]), ([#"Bouts du renfort";], [#"Posés sur les murs, comme la poutre";], [#"Projet de renfort : U aussi longs que la poutre";]), ([#"Hauteur de pose";], [#"Au milieu de la hauteur du bois";], [#"Projet de renfort";]), ([#"Diamètre";], [#"M14";], [#"Projet de renfort : diamètre essayé, que le calcul vérifie";]), ([#"Classe du boulon et de l’écrou";], [#"8.8, écrou 8";], [#"Projet de renfort : classe courante, à commander";]), ([#"Couper le U en plusieurs pièces";], [#"Si une pièce est trop lourde";], [#"Choix de calcul : le site coupe si une pièce dépasse 60 kg";]), ([#"Plats de l’éclisse";], [#"Âme et aile du bas";], [#"Projet de renfort";]), ([#"Boulons en ligne par aile, par côté";], [#"Au besoin";], [#"Choix de calcul : le plus petit nombre qui convient";]), ([#"Boulons d’âme, par côté";], [#"Au besoin";], [#"Choix de calcul : le plus petit nombre qui convient";]), ([#"Diamètre";], [#"M16";], [#"Projet de renfort : diamètre essayé, que le calcul vérifie";]), ([#"Classe du boulon et de l’écrou";], [#"8.8, écrou 8";], [#"Projet de renfort : classe courante, à commander";]), ([#"Nuance des plats";], [#"S355";], [#"Projet de renfort : nuance à commander";]), ([#"Trous et serrage";], [#"Trous percés ensemble, sans jeu";], [#"Projet de renfort : plats et U percés ensemble";]),))


#dessin-site("solive-repartie-ouvrage.svg", [#"L’ouvrage étudié";])


#dessin-site("solive-repartie-ouvrage1.svg", [#"L’ouvrage étudié, suite";])


#dessin-site("solive-repartie-elev.svg", [#"Élévation";])


#dessin-site("solive-repartie-coupe.svg", [#"Coupe";])


#calcul-site(((titre: [#"1. Charges et moment";]),
  (nom: [#"Poids de la poutre";], formule: [#"ρ";#sub[#"m";];#" b h";], valeurs: [#"420 kg/m³ × 20,0 × 22,0 cm";], resultat: [#"0,18 kN/m";]),
  (nom: [#"Charge permanente";], formule: [#"g e + poids propre";], valeurs: [#"1,50 × 2,50 + 0,18";], resultat: [#"3,93 kN/m";]),
  (nom: [#"Moment demandé";], formule: [#"M";#sub[#"Ed";];#", avec 1,35 g + 1,5 q";], valeurs: [#"11,38 × 5,00² / 8";], resultat: [#"35,6 kN·m";]),
  (titre: [#"2. Rigidités et partage";]),
  (nom: [#"Coefficient de durée et d’humidité";], formule: [#"k";#sub[#"mod";];#" (tableau 3.1)";], valeurs: [#"Logement, bureau (moyen terme) ; Local chauffé (classe 1)";], resultat: [#"0,80";]),
  (nom: [#"Rigidité du bois";], formule: [#"E I";], valeurs: [#"11 000 MPa × 17 747 cm⁴";], resultat: [#"1 952 kN·m²";]),
  (nom: [#"Rigidité des renforts";], formule: [#"E";#sub[#"s";];#" I";#sub[#"y";];], valeurs: [#"2 × 210 000 MPa × 911 cm⁴";], resultat: [#"3 826 kN·m²";]),
  (nom: [#"Part du renfort, au début";], formule: [#"E";#sub[#"r";];#" I";#sub[#"r";];#" / Σ E I";], valeurs: [#"3 826 / 5 778";], resultat: [#"66 %";]),
  (nom: [#"Part du renfort, après fluage";], formule: [#"bois divisé par 1 + k";#sub[#"def";];#" (2.3.2.2)";], valeurs: [#"k";#sub[#"def";];#" = 0,60";], resultat: [#"76 %";]),
  (titre: [#"3. Bois";]),
  (nom: [#"Flexion du bois";], formule: [#"M / W ≤ k";#sub[#"mod";];#" k";#sub[#"h";];#" f";#sub[#"m,k";];#" / γ";#sub[#"M";];], valeurs: [#"12,0 kN·m / 1 569 cm³ = 7,7 MPa ; 0,80 × 1,00 × 24 / 1,3 = 14,8 MPa";], resultat: [#"0,52";]),
  (nom: [#"Cisaillement du bois";], formule: [#"1,5 V / (0,67 b h) ≤ k";#sub[#"mod";];#" f";#sub[#"v,k";];#" / γ";#sub[#"M";];], valeurs: [#"9,6 kN ; 0,49 / 2,46 MPa";], resultat: [#"0,20";]),
  (nom: [#"Appui du bois sur le mur";], formule: [#"V / (b l";#sub[#"ef";];#") ≤ k";#sub[#"mod";];#" f";#sub[#"c,90,k";];#" / γ";#sub[#"M";];], valeurs: [#"l";#sub[#"ef";];#" = 15,0 cm ; 0,32 / 1,54 MPa";], resultat: [#"0,21";]),
  (titre: [#"4. Un renfort";]),
  (nom: [#"Flexion du renfort";], formule: [#"M / (W";#sub[#"el,y";];#" f";#sub[#"y";];#")";], valeurs: [#"13,5 / 26,4 kN·m";], resultat: [#"0,51";]),
  (nom: [#"Effort tranchant du renfort";], formule: [#"V / (A";#sub[#"vz";];#" f";#sub[#"y";];#" / √3)";], valeurs: [#"10,8 / 135,7 kN";], resultat: [#"0,08";]),
  (titre: [#"5. Boulons à travers le bois";]),
  (nom: [#"Résistance d’un boulon";], formule: [#"k";#sub[#"mod";];#" F";#sub[#"v,Rk";];#" / 1,3 (8.2)";], valeurs: [#"F";#sub[#"v,Rk";];#" = 11,59 kN par plan, M14 classe 8.8";], resultat: [#"7,13 kN";]),
  (nom: [#"Boulons courants";], formule: [#"charge transmise × espacement";], valeurs: [#"4,32 kN/m × 0,47 m = 2,02 kN";], resultat: [#"0,28";]),
  (nom: [#"Fendage du bois";], formule: [#"F";#sub[#"90,Rk";];#" = 14 b √(h";#sub[#"e";];#" / (1 − h";#sub[#"e";];#"/h)) (8.4)";], valeurs: [#"h";#sub[#"e";];#" = 7,0 cm ; 4,05 / 17,46 kN";], resultat: [#"0,23";]),
  (nom: [#"Distance des boulons aux bords";], formule: [#"4 d, au bord chargé (tableau 8.4)";], valeurs: [#"files à 70 et 150 mm du dessus ; 56 pour 70 mm";], resultat: [#"0,80";]),
  (titre: [#"6. Découpe et éclisse";]),
  (nom: [#"Pièces à monter, par renfort";], formule: [#"masse × longueur";], valeurs: [#"17,0 kg/m × 5,24 m = 89 kg";], resultat: [#"2 × 59 kg";]),
  (nom: [#"Moment à l’éclisse";], formule: [#"M du U, au bord de l’éclisse";], valeurs: [#"éclisse à 1,65 m ; V = 4,6 kN";], resultat: [#"12,6 kN·m";]),
  (nom: [#"Section des plats";], formule: [#"I";#sub[#"net";];#", trous déduits";], valeurs: [#"âme 115 × 12, aile 70 × 12 mm";], resultat: [#"384 cm⁴";]),
  (nom: [#"Contrainte dans les plats";], formule: [#"M y / I";#sub[#"net";];#" ≤ f";#sub[#"y";];], valeurs: [#"301 / 355 MPa";], resultat: [#"0,85";]),
  (nom: [#"Tranchant du plat d’âme";], formule: [#"V ≤ A";#sub[#"net";];#" f";#sub[#"y";];#" / (1,5 √3)";], valeurs: [#"4,6 / 129,5 kN";], resultat: [#"0,04";]),
  (nom: [#"Effort dans chaque plat d’aile";], formule: [#"contrainte moyenne × section nette";], valeurs: [#"sous l’aile basse, rendu par l’âme";], resultat: [#"106,4 kN";]),
  (nom: [#"Boulons des ailes";], formule: [#"N / n ≤ min (F";#sub[#"v,Rd";];#" ; F";#sub[#"b,Rd";];#")";], valeurs: [#"106,4 / 3 = 35,5, pour 60,3 et 81,1 kN";], resultat: [#"0,59";]),
  (nom: [#"Moment sur les boulons d’âme";], formule: [#"M";#sub[#"âme";];#" + V a";], valeurs: [#"3,5 + 4,6 × 113 mm";], resultat: [#"4,0 kN·m";]),
  (nom: [#"Boulons de l’âme";], formule: [#"√((N / n + M z / Σr²)² + (V / n + M x / Σr²)²)";], valeurs: [#"Σr² = 259 cm² ; 25,5 / 46,1 kN";], resultat: [#"0,55";]),
  (nom: [#"U percé, à l’éclisse";], formule: [#"M / (W";#sub[#"net";];#" f";#sub[#"y";];#"), trous déduits";], valeurs: [#"12,6 / 21,1 kN·m";], resultat: [#"0,60";]),
  (titre: [#"7. Flèches";]),
  (nom: [#"Flèche au début";], formule: [#"sous g + q, dès la mise en charge";], valeurs: [#"11,3 / 16,7 mm (L / 300)";], resultat: [#"0,68";]),
  (nom: [#"Flèche finale";], formule: [#"fluage du bois compris, avec ψ";#sub[#"2";];#" q";], valeurs: [#"12,4 / 20,0 mm (L / 250)";], resultat: [#"0,62";]),))


#verifs-site((([#"Flexion du bois";], [#"EN 1995-1-1, 6.1.6";], [#"7,66 pour 14,8 MPa";], 0.5185), ([#"Cisaillement du bois";], [#"6.1.7";], [#"0,489 pour 2,46 MPa";], 0.1987), ([#"Appui du bois sur le mur";], [#"6.1.5";], [#"0,32 pour 1,54 MPa";], 0.2083), ([#"Flexion du renfort";], [#"";], [#"13,5 pour 26,4 kN·m";], 0.5109), ([#"Effort tranchant du renfort";], [#"";], [#"10,8 pour 136 kN";], 0.0795), ([#"Boulons courants";], [#"8.2 et 8.5.1";], [#"2,02 pour 7,13 kN";], 0.2837), ([#"Fendage du bois";], [#"8.1.4";], [#"4,05 pour 17,5 kN";], 0.2317), ([#"Boulons, distance aux bords";], [#"8.5.1, tableau 8.4";], [#"56 pour 70 mm";], 0.8000), ([#"Boulons des ailes";], [#"EN 1993-1-8, 3.6";], [#"35,5 pour 60,3 kN";], 0.5882), ([#"Boulons de l’âme";], [#"EN 1993-1-8, 3.6";], [#"25,5 pour 46,1 kN";], 0.5529), ([#"Plats, contrainte la plus forte";], [#"EN 1993-1-1, 6.2.5";], [#"301 pour 355 MPa";], 0.8486), ([#"Plat d’âme, effort tranchant";], [#"EN 1993-1-1, 6.2.6";], [#"4,63 pour 130 kN";], 0.0357), ([#"U percé, à l’éclisse";], [#"trous déduits";], [#"12,6 pour 21,1 kN·m";], 0.5976), ([#"Place pour les boulons";], [#"EN 1993-1-8, tableau 3.3";], [#"37,6 pour 52,5 mm";], 0.7162), ([#"Flèche au début";], [#"7.2";], [#"11,3 pour 16,7 mm";], 0.6773), ([#"Flèche finale";], [#"7.2";], [#"12,4 pour 20 mm";], 0.6195),))


=== #"Et une charge concentrée";


Ce qui change dans les données :


#donnees-site((([#"Charge concentrée";], [#"3 kN";], [#"Exemple : à remplacer par la charge réelle";]), ([#"De la charge à l’appui gauche";], [#"2,5 m";], [#"Calcul : le milieu de la portée, la pire place en flexion";]),))


#dessin-site("solive-ponctuelle-elev.svg", [#"Élévation";])


#dessin-site("solive-ponctuelle-partage.svg", [#"Qui porte la charge ?";])


#dessin-site("solive-ponctuelle-mesure.svg", [#"La flèche mesurée est-elle normale ?";])


#dessin-site("solive-ponctuelle-gP.svg", [#"Ce que subit la poutre, avant et après renfort";])


#calcul-site(((titre: [#"1. Charges et moment";]),
  (nom: [#"Poids de la poutre";], formule: [#"ρ";#sub[#"m";];#" b h";], valeurs: [#"420 kg/m³ × 20,0 × 22,0 cm";], resultat: [#"0,18 kN/m";]),
  (nom: [#"Charge permanente";], formule: [#"g e + poids propre";], valeurs: [#"1,50 × 2,50 + 0,18";], resultat: [#"3,93 kN/m";]),
  (nom: [#"Moment demandé";], formule: [#"M";#sub[#"Ed";];#", avec 1,35 g + 1,5 q";], valeurs: [#"et 1,5 × 3,0 kN à 2,50 m";], resultat: [#"41,2 kN·m";]),
  (titre: [#"2. Rigidités et partage";]),
  (nom: [#"Coefficient de durée et d’humidité";], formule: [#"k";#sub[#"mod";];#" (tableau 3.1)";], valeurs: [#"Logement, bureau (moyen terme) ; Local chauffé (classe 1)";], resultat: [#"0,80";]),
  (nom: [#"Rigidité du bois";], formule: [#"E I";], valeurs: [#"11 000 MPa × 17 747 cm⁴";], resultat: [#"1 952 kN·m²";]),
  (nom: [#"Rigidité des renforts";], formule: [#"E";#sub[#"s";];#" I";#sub[#"y";];], valeurs: [#"2 × 210 000 MPa × 911 cm⁴";], resultat: [#"3 826 kN·m²";]),
  (nom: [#"Part du renfort, au début";], formule: [#"E";#sub[#"r";];#" I";#sub[#"r";];#" / Σ E I";], valeurs: [#"3 826 / 5 778";], resultat: [#"66 %";]),
  (nom: [#"Part du renfort, après fluage";], formule: [#"bois divisé par 1 + k";#sub[#"def";];#" (2.3.2.2)";], valeurs: [#"k";#sub[#"def";];#" = 0,60";], resultat: [#"76 %";]),
  (titre: [#"3. Bois";]),
  (nom: [#"Flexion du bois";], formule: [#"M / W ≤ k";#sub[#"mod";];#" k";#sub[#"h";];#" f";#sub[#"m,k";];#" / γ";#sub[#"M";];], valeurs: [#"13,9 kN·m / 1 569 cm³ = 8,9 MPa ; 0,80 × 1,00 × 24 / 1,3 = 14,8 MPa";], resultat: [#"0,60";]),
  (nom: [#"Cisaillement du bois";], formule: [#"1,5 V / (0,67 b h) ≤ k";#sub[#"mod";];#" f";#sub[#"v,k";];#" / γ";#sub[#"M";];], valeurs: [#"10,4 kN ; 0,53 / 2,46 MPa";], resultat: [#"0,21";]),
  (nom: [#"Appui du bois sur le mur";], formule: [#"V / (b l";#sub[#"ef";];#") ≤ k";#sub[#"mod";];#" f";#sub[#"c,90,k";];#" / γ";#sub[#"M";];], valeurs: [#"l";#sub[#"ef";];#" = 15,0 cm ; 0,35 / 1,54 MPa";], resultat: [#"0,22";]),
  (titre: [#"4. Un renfort";]),
  (nom: [#"Flexion du renfort";], formule: [#"M / (W";#sub[#"el,y";];#" f";#sub[#"y";];#")";], valeurs: [#"15,6 / 26,4 kN·m";], resultat: [#"0,59";]),
  (nom: [#"Effort tranchant du renfort";], formule: [#"V / (A";#sub[#"vz";];#" f";#sub[#"y";];#" / √3)";], valeurs: [#"11,6 / 135,7 kN";], resultat: [#"0,09";]),
  (titre: [#"5. Boulons à travers le bois";]),
  (nom: [#"Résistance d’un boulon";], formule: [#"k";#sub[#"mod";];#" F";#sub[#"v,Rk";];#" / 1,3 (8.2)";], valeurs: [#"F";#sub[#"v,Rk";];#" = 11,59 kN par plan, M14 classe 8.8";], resultat: [#"7,13 kN";]),
  (nom: [#"Boulons courants";], formule: [#"charge transmise × espacement";], valeurs: [#"4,32 kN/m × 0,47 m + 1,7 / 2 = 2,88 kN";], resultat: [#"0,40";]),
  (nom: [#"Fendage du bois";], formule: [#"F";#sub[#"90,Rk";];#" = 14 b √(h";#sub[#"e";];#" / (1 − h";#sub[#"e";];#"/h)) (8.4)";], valeurs: [#"h";#sub[#"e";];#" = 7,0 cm ; 5,75 / 17,46 kN";], resultat: [#"0,33";]),
  (nom: [#"Distance des boulons aux bords";], formule: [#"4 d, au bord chargé (tableau 8.4)";], valeurs: [#"files à 70 et 150 mm du dessus ; 56 pour 70 mm";], resultat: [#"0,80";]),
  (titre: [#"6. Découpe et éclisse";]),
  (nom: [#"Pièces à monter, par renfort";], formule: [#"masse × longueur";], valeurs: [#"17,0 kg/m × 5,24 m = 89 kg";], resultat: [#"2 × 59 kg";]),
  (nom: [#"Moment à l’éclisse";], formule: [#"M du U, au bord de l’éclisse";], valeurs: [#"éclisse à 1,65 m ; V = 5,5 kN";], resultat: [#"14,2 kN·m";]),
  (nom: [#"Section des plats";], formule: [#"I";#sub[#"net";];#", trous déduits";], valeurs: [#"âme 115 × 12, aile 70 × 12 mm";], resultat: [#"384 cm⁴";]),
  (nom: [#"Contrainte dans les plats";], formule: [#"M y / I";#sub[#"net";];#" ≤ f";#sub[#"y";];], valeurs: [#"339 / 355 MPa";], resultat: [#"0,96";]),
  (nom: [#"Tranchant du plat d’âme";], formule: [#"V ≤ A";#sub[#"net";];#" f";#sub[#"y";];#" / (1,5 √3)";], valeurs: [#"5,5 / 129,5 kN";], resultat: [#"0,04";]),
  (nom: [#"Effort dans chaque plat d’aile";], formule: [#"contrainte moyenne × section nette";], valeurs: [#"sous l’aile basse, rendu par l’âme";], resultat: [#"119,8 kN";]),
  (nom: [#"Boulons des ailes";], formule: [#"N / n ≤ min (F";#sub[#"v,Rd";];#" ; F";#sub[#"b,Rd";];#")";], valeurs: [#"119,8 / 3 = 39,9, pour 60,3 et 81,1 kN";], resultat: [#"0,66";]),
  (nom: [#"Moment sur les boulons d’âme";], formule: [#"M";#sub[#"âme";];#" + V a";], valeurs: [#"3,9 + 5,5 × 113 mm";], resultat: [#"4,5 kN·m";]),
  (nom: [#"Boulons de l’âme";], formule: [#"√((N / n + M z / Σr²)² + (V / n + M x / Σr²)²)";], valeurs: [#"Σr² = 259 cm² ; 28,8 / 46,1 kN";], resultat: [#"0,62";]),
  (nom: [#"U percé, à l’éclisse";], formule: [#"M / (W";#sub[#"net";];#" f";#sub[#"y";];#"), trous déduits";], valeurs: [#"14,2 / 21,1 kN·m";], resultat: [#"0,67";]),
  (titre: [#"7. Flèches";]),
  (nom: [#"Flèche au début";], formule: [#"sous g + q, dès la mise en charge";], valeurs: [#"12,6 / 16,7 mm (L / 300)";], resultat: [#"0,76";]),
  (nom: [#"Flèche finale";], formule: [#"fluage du bois compris, avec ψ";#sub[#"2";];#" q";], valeurs: [#"13,8 / 20,0 mm (L / 250)";], resultat: [#"0,69";]),))


#verifs-site((([#"Flexion du bois";], [#"EN 1995-1-1, 6.1.6";], [#"8,87 pour 14,8 MPa";], 0.6005), ([#"Cisaillement du bois";], [#"6.1.7";], [#"0,528 pour 2,46 MPa";], 0.2144), ([#"Appui du bois sur le mur";], [#"6.1.5";], [#"0,346 pour 1,54 MPa";], 0.2248), ([#"Flexion du renfort";], [#"";], [#"15,6 pour 26,4 kN·m";], 0.5916), ([#"Effort tranchant du renfort";], [#"";], [#"11,6 pour 136 kN";], 0.0858), ([#"Boulons courants";], [#"8.2 et 8.5.1";], [#"2,88 pour 7,13 kN";], 0.4033), ([#"Fendage du bois";], [#"8.1.4";], [#"5,75 pour 17,5 kN";], 0.3294), ([#"Boulons, distance aux bords";], [#"8.5.1, tableau 8.4";], [#"56 pour 70 mm";], 0.8000), ([#"Boulons des ailes";], [#"EN 1993-1-8, 3.6";], [#"39,9 pour 60,3 kN";], 0.6626), ([#"Boulons de l’âme";], [#"EN 1993-1-8, 3.6";], [#"28,8 pour 46,1 kN";], 0.6237), ([#"Plats, contrainte la plus forte";], [#"EN 1993-1-1, 6.2.5";], [#"339 pour 355 MPa";], 0.9559), ([#"Plat d’âme, effort tranchant";], [#"EN 1993-1-1, 6.2.6";], [#"5,48 pour 130 kN";], 0.0423), ([#"U percé, à l’éclisse";], [#"trous déduits";], [#"14,2 pour 21,1 kN·m";], 0.6732), ([#"Place pour les boulons";], [#"EN 1993-1-8, tableau 3.3";], [#"37,6 pour 52,5 mm";], 0.7162), ([#"Flèche au début";], [#"7.2";], [#"12,6 pour 16,7 mm";], 0.7584), ([#"Flèche finale";], [#"7.2";], [#"13,8 pour 20 mm";], 0.6900),))

== #"Ce que cette page ne vérifie pas";

#list([

#"La torsion due à un renfort d’un seul côté, et le déversement : le plancher et les boulons sont supposés tenir le haut de la poutre et du renfort.";

], [

#"Les entailles et les vibrations du plancher : voir la page ";#link("https://regrain.fr/calcdiag/plancherbois/")[#"Plancher complet";];#". L’incendie : voir la page ";#link("https://regrain.fr/calcdiag/feu/")[#"Tenue au feu";];#". L’acier apparent perd vite sa résistance au feu.";

], [

#"Le mur sous les appuis, et l’âme du U à cet endroit.";

], [

#"Le glissement des boulons dans le bois et la flèche d’effort tranchant, qui ajoutent un peu de flèche.";

], [

#"La distance des boulons aux bouts de la poutre (EN 1995-1-1, tableau 8.4), et l’état des fentes existantes.";

], [

#"La place de la clé et des écrous dans le creux du U, et l’écart entre les deux files de boulons d’âme des grands U.";

], [

#"Les boulons entre le bois et le Kerto : leurs formules (EN 1995-1-1, 8.6 et 8.7) restent à confronter au texte de la norme.";

])

#"Hypothèses : appuis simples ; filetage des boulons dans le plan de cisaillement ; effet de corde négligé ; valeurs recommandées par les Eurocodes. Les annexes nationales françaises n’ont pas été lues : elles peuvent modifier ces valeurs.";

#"Sources : EN 1995-1-1:2004 et A1:2008 ; EN 1993-1-1:2005 ; EN 1993-1-8:2005 ; classes C18 et C24 : extrait de la NF EN 338 dans le guide d’initiation à la charpente du Codifab ; classe D24 : EN 338:2016, d’après un ";#link("https://zbmb.put.poznan.pl/wp-content/uploads/2020/05/5_Structural_timber_theory.pdf")[#"cours de l’université technique de Poznań";];#" ; Kerto-S : déclaration de performances de Metsä Wood du 10 juillet 2023 ; profilés : catalogue ArcelorMittal V2026-3, pages 104 à 109.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 3 397 résultats sont comparés à un second programme, écrit séparément : poutres, renforts et éclisses tirés au hasard, et inertie des U recalculée d’après leurs cotes. L’écart le plus grand est de 0,30 %. En cas de désaccord, la page n’est pas produite. Neuf cas du tableau de solives publié par le Codifab sont aussi retrouvés, à 5 daN/m près : des portées de 1,75 à 3,25 m, où la flexion décide. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Pourquoi trois boulons en ligne sur les ailes ?";

#"L’aile d’un U est étroite : elle n’a la place que d’une file de trous. Trois boulons de chaque côté se partagent l’effort du plat. S’ils ne suffisent pas, on allonge l’éclisse, jusqu’à six.";

=== #"Pourquoi un plat d’âme aussi long ?";

#"Des boulons plus écartés résistent mieux à la rotation. Sans plat du haut, ils doivent en plus rendre tout l’effort du plat du bas.";

=== #"Pourquoi couper au tiers plutôt qu’au milieu ?";

#"Le moment y est un peu plus faible, et l’on évite le point de plus grande flèche. Le gain reste modeste : au quart, il est bien plus net, mais la grande pièce est plus lourde.";

=== #"Peut-on souder sur place ?";

#"Une soudure bien faite évite l’éclisse boulonnée. Contre du bois sec et un plancher ancien, le risque d’incendie est sérieux : à réserver à une entreprise équipée.";

=== #"Faut-il redresser la poutre ?";

#"Pas forcément. Les étais servent à la décharger, pour que le renfort porte aussi le poids du plancher. Remonter d’un coup une poutre déformée depuis longtemps peut la fendre, et fissurer les cloisons.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Flexion d’un profilé";], [#"EN 1993-1-1:2005, 6.2.5 et 6.2.8";], [#"lu en anglais";], [#"Effort tranchant d’un profilé";], [#"EN 1993-1-1:2005, 6.2.6";], [#"lu en anglais";], [#"Durée de la charge, humidité, fluage du bois";], [#"EN 1995-1-1:2004+A1:2008, 2.3.2.2, tableaux 2.3, 3.1 et 3.2";], [#"lu en anglais";], [#"Bois : flexion, cisaillement, appui";], [#"EN 1995-1-1:2004+A1:2008, 3.2, 6.1.5, 6.1.6 et 6.1.7"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Classes C18 et C24 lues dans un guide du Codifab, D24 dans un cours de l’université technique de Poznań qui reproduit le tableau de l’EN 338:2016 ; pas dans la norme elle-même.";]], [#"lu en anglais";], [#"Partage de la charge entre le bois et son renfort";], [#"Même flèche des deux pièces";], [#"statique ou choix du site";], [#"Boulons entre bois et acier, fendage, distances";], [#"EN 1995-1-1:2004+A1:2008, 8.1.4, 8.2.3 et 8.5.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Boulons entre bois et Kerto (8.6 et 8.7) : formules écrites de mémoire, copie peu lisible.";]], [#"lu en anglais";], [#"Éclisse : boulons d’acier, section nette, glissement";], [#"EN 1993-1-8:2005, 3.6 et 3.9 ; EN 1993-1-1:2005, 6.2.5";], [#"lu en anglais";], [#"Flèches du bois";], [#"EN 1995-1-1:2004+A1:2008, 2.2.3 et 7.2";], [#"lu en anglais";])
