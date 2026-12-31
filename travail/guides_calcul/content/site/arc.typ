// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Arc ou voûte en maçonnerie"; <s-arc>

#vous-etes-ici(<s-arc>)

#ouverture-site("arc", [#"Un arc de pierre ou de brique tient tant que la poussée reste dans son épaisseur. Et ce qui le porte doit résister à cette poussée.";], [#"Arc ou voûte en maçonnerie";], [#"Eurocode 0 (EN 1990) ; Eurocode 6 (EN 1996-1-1) ; calcul à la rupture";])


#"Un arc ne travaille pas en flexion : ses pierres se serrent les unes contre les autres. La charge suit un chemin courbe, la ligne de poussée. Tant qu’une telle ligne tient dans l’épaisseur, l’arc tient.";

#"En échange, l’arc pousse sur ses appuis. Beaucoup de voûtes tombent parce que le mur s’est écarté, non parce que l’arc a cédé.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux de l’exemple affiché à l’ouverture. Les vôtres sont dans « Note de calcul ».";

=== #"1. Le poids";

#"L’arc porte son poids, celui du remblai et celui du sol. Un arc aime être chargé régulièrement.";

#calculs-site((([#"Rayon du dessous de l’arc";], [#"R";#sub[#"i";];#" = (L";#sub[#"0";];#"² / 4 + f";#sub[#"0";];#"²) / (2 f";#sub[#"0";];#")";], [#"L";#sub[#"0";];#" = 3 m";#linebreak();#"f";#sub[#"0";];#" = 0,9 m";], [#"(3,00² / 4 + 0,90²) / (2 × 0,90)";], [#strong[#"= 1,700 m";];]),))

=== #"2. Chercher la ligne de poussée";

#"Il en existe une infinité. Il suffit d’en trouver une qui tient dans l’épaisseur : c’est le théorème statique du calcul à la rupture. La page cherche celle qui demande la plus petite épaisseur.";

#calculs-site((([#"Demi-épaisseur nécessaire";], [#"|e";#sub[#"i";];#"| + N";#sub[#"i";];#" / (2 b f";#sub[#"d";];#"), au joint le plus défavorable";], [#"épaisseur e = 33 cm";#linebreak();#"f";#sub[#"d";];#" = 1,044 MPa";#linebreak();#"poids : 67,3 kN";#linebreak();#"q = 2,5 kN/m²";], [#"4,30 / 16,50";], [#strong[#"= 0,26";];]),))

#"Le second terme compte la maçonnerie qui s’écrase : la poussée ne peut pas passer juste sur le bord.";

#astuce-exemple[#"Épaisseur nécessaire : 8,6 cm sur 33. Taux : ";#strong[#"0,26";];#".";]

=== #"3. La poussée sur les appuis";

#astuce-exemple[#"L’arc pousse de ";#strong[#"36,0 kN par mètre";];#" sur chaque mur.";]

=== #"4. Le mur ou le tirant";

#"La poussée cherche à faire basculer et glisser le mur. Son poids, et ce qu’il porte, le retiennent.";

#calculs-site((([#"Glissement";], [#"H ≤ (f";#sub[#"v0";];#" l";#sub[#"c";];#" b + 0,4 N) / γ";#sub[#"M";];], [#"f";#sub[#"v0";];#" = 0,1 MPa";#linebreak();#"γ";#sub[#"M";];#" = 3";#linebreak();#"poids du mur : 64,0 kN";#linebreak();#"charge au-dessus = 60 kN/m";], [#"36,0 / 70,2";], [#strong[#"= 0,51";];]),))

#astuce-exemple[#"Pied du mur : taux 0,36 ; glissement : ";#strong[#"0,51";];#".";]

== #"Cas particuliers";

=== #"Une charge sur une moitié";

#"Elle déplace la ligne de poussée bien plus qu’une charge partout. La page l’essaie toujours.";

=== #"Plusieurs voûtes côte à côte";

#"Les poussées de deux voûtes égales s’annulent sur le mur du milieu, si elles sont chargées pareil. Restent les murs du bout. Si l’on démolit une voûte, l’autre pousse seule.";

=== #"Une voûte fissurée";

#"Des fissures fines à la clé et aux reins sont normales : l’arc s’est adapté à un petit écartement. Si elles s’ouvrent encore, ou si l’arc est déformé, choisissez « Déformé » : la page ne conclut plus.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"L’épaisseur réelle de l’arc";];#", par un sondage à la clé. Un parement épais peut cacher un arc mince.";], [#strong[#"La forme";];#", par un relevé en cinq points au moins : un arc aplati à la clé est un signal.";], [#strong[#"Le remblai";];#" : sa nature et sa hauteur.";], [#strong[#"L’aplomb des murs";];#", et les fissures le long des naissances.";], [#strong[#"Les tirants";];#" : présence, rouille, tension.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#"Étayer sur cintre avant de toucher à une voûte. Ne jamais enlever le remblai d’un seul côté.";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Épaisseur de l’arc";], [#"Répartir la charge par une dalle ; rejointoyer ; contre-arc au-dessus";], [#"Pied du mur ou glissement";], [#"Tirants aux naissances ; contrefort ; charge ajoutée sur le mur";], [#"Tirant";], [#"Tirants ajoutés ; remplacement, l’un après l’autre";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Charge répartie";


#donnees-site((([#"Ouverture";], [#"3 m";], [#"Exemple : à mesurer aux naissances";]), ([#"Hauteur sous clé, au-dessus des naissances";], [#"0,9 m";], [#"Exemple : à mesurer sous la clé";]), ([#"Épaisseur de l’arc";], [#"33 cm";], [#"Exemple : à mesurer par un percement à la clé";]), ([#"Largeur étudiée";], [#"1 m";], [#"Choix de calcul : une bande de 1 m de voûte";]), ([#"Remblai au-dessus de la clé";], [#"0,3 m";], [#"Exemple : à mesurer par le même percement";]), ([#"Poids de la maçonnerie";], [#"20 kN/m³";], [#"Exemple : ordre de grandeur d’une maçonnerie de briques pleines";]), ([#"Poids du remblai";], [#"17 kN/m³";], [#"Exemple : ordre de grandeur d’un remblai de gravats";]), ([#"Résistance des briques ou des pierres fb";], [#"12 MPa";], [#"Exemple : à remplacer par un essai sur des briques prélevées";]), ([#"Résistance du mortier fm";], [#"1 MPa";], [#"Exemple : mortier faible, plus bas que les mortiers anciens mesurés (1,4 à 2,9 MPa)";]), ([#"Coefficient de sécurité γM";], [#"3";], [#"EN 1996-1-1, 2.4.3 : la valeur la plus prudente pour des blocs ordinaires";]), ([#"Épaisseur du mur ou de la culée";], [#"1,6 m";], [#"Exemple : à mesurer sur place";]), ([#"Hauteur du mur, du pied aux naissances";], [#"2 m";], [#"Exemple : à mesurer sur place";]), ([#"Charge permanente posée sur le mur, dans son axe";], [#"60 kN/m";], [#"Exemple : près de 1,90 m de ce mur au-dessus des naissances, 1,6 × 20 × 1,9";]), ([#"Adhérence du mortier fvk0";], [#"0,1 MPa";], [#"EN 1996-1-1, 3.6.2 : mortier faible";]), ([#"Sol, revêtement";], [#"1 kN/m²";], [#"Exemple : à calculer d’après les couches trouvées";]), ([#"Charge d’exploitation";], [#"2,5 kN/m²";], [#"Exemple : bureaux (EN 1991-1-1, tableau 6.2 : 2 à 3 kN/m²)";]), ([#"Maçonnerie";], [#"Briques pleines";], [#"Exemple : à constater sur place";]), ([#"La poussée est reprise par";], [#"Un mur ou une culée";], [#"Exemple : pas de tirant";]), ([#"État de l’arc";], [#"Régulier, joints pleins, sans fissure ouverte";], [#"Exemple : à constater sur place";]),))


#dessin-site("arc-repartie-elev.svg", [#"La ligne de poussée";])


#calcul-site(((titre: [#"1. Géométrie et poids";]),
  (nom: [#"Rayon du dessous de l’arc";], formule: [#"R";#sub[#"i";];#" = (L";#sub[#"0";];#"² / 4 + f";#sub[#"0";];#"²) / (2 f";#sub[#"0";];#")";], valeurs: [#"(3,00² / 4 + 0,90²) / (2 × 0,90)";], resultat: [#"1,700 m";]),
  (nom: [#"Demi-angle";], formule: [#"φ = arcsin(L";#sub[#"0";];#" / (2 R";#sub[#"i";];#"))";], valeurs: [], resultat: [#"61,9°";]),
  (nom: [#"Poids permanent, non majoré";], formule: [#"arc, remblai et revêtement, morceau par morceau";], valeurs: [], resultat: [#"67,3 kN";]),
  (titre: [#"2. Maçonnerie (EN 1996-1-1, 3.6.1.2)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];], valeurs: [#"0,55 × 12,0";#super[#"0,7";];#" × 1,0";#super[#"0,3";];], resultat: [#"3,13 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,13 / 3,0";], resultat: [#"1,044 MPa";]),
  (titre: [#"3. Ligne de poussée";]),
  (nom: [#"Cas le plus défavorable";], formule: [#"le taux le plus élevé de tous les cas";], valeurs: [#"poids × 1,35, charge sur une moitié";], resultat: []),
  (nom: [#"Poussée horizontale";], formule: [#"celle qui demande la plus petite épaisseur";], valeurs: [], resultat: [#"H = 33,1 kN";]),
  (nom: [#"Demi-épaisseur nécessaire";], formule: [#"δ = max(|e";#sub[#"i";];#"| + N";#sub[#"i";];#" / (2 b f";#sub[#"d";];#")) ≤ e / 2";], valeurs: [#"4,30 / 16,50";], resultat: [#"0,26";]),
  (titre: [#"4. Mur ou culée";]),
  (nom: [#"Poids du mur";], formule: [#"W = γ B H";#sub[#"c";];#" b";], valeurs: [#"20,0 × 1,60 × 2,00 × 1,00";], resultat: [#"64,0 kN";]),
  (nom: [#"Écart de l’effort au pied";], formule: [#"e";#sub[#"c";];#" = (H z";#sub[#"h";];#" − V z";#sub[#"v";];#") / N";], valeurs: [#"(36,0 × 2,078 − 52,1 × 0,654) / 219,5";], resultat: [#"0,185 m";]),
  (nom: [#"Pied du mur";], formule: [#"|e";#sub[#"c";];#"| + N / (2 b f";#sub[#"d";];#") ≤ B / 2";], valeurs: [#"0,185 + 0,105";], resultat: [#"0,291 m ; 0,36";]),
  (nom: [#"Glissement";], formule: [#"H / ((f";#sub[#"v0";];#" l";#sub[#"c";];#" b + 0,4 N) / γ";#sub[#"M";];#")";], valeurs: [#"36,0 / 70,2";], resultat: [#"0,51";]),))


#verifs-site((([#"Poussée dans l’épaisseur de l’arc";], [#"équilibre, EC6 6.1.1";], [#"4,3 pour 16,5 cm";], 0.2603), ([#"Pied du mur : écrasement et bascule";], [#"EC6, 6.1.2";], [#"29,1 pour 80 cm";], 0.3633), ([#"Glissement au pied du mur";], [#"EC6, 6.2 et 3.6.2";], [#"36 pour 70,2 kN";], 0.5128),))


=== #"Avec une charge concentrée";


Ce qui change dans les données :


#donnees-site((([#"Charge concentrée";], [#"15 kN";], [#"Exemple : à remplacer par la charge réelle";]), ([#"De la naissance de gauche à cette charge";], [#"0,8 m";], [#"Exemple : près du quart de l’ouverture, mauvaise place pour un arc";]),))


#dessin-site("arc-ponctuelle-elev.svg", [#"La ligne de poussée";])


#calcul-site(((titre: [#"1. Géométrie et poids";]),
  (nom: [#"Rayon du dessous de l’arc";], formule: [#"R";#sub[#"i";];#" = (L";#sub[#"0";];#"² / 4 + f";#sub[#"0";];#"²) / (2 f";#sub[#"0";];#")";], valeurs: [#"(3,00² / 4 + 0,90²) / (2 × 0,90)";], resultat: [#"1,700 m";]),
  (nom: [#"Demi-angle";], formule: [#"φ = arcsin(L";#sub[#"0";];#" / (2 R";#sub[#"i";];#"))";], valeurs: [], resultat: [#"61,9°";]),
  (nom: [#"Poids permanent, non majoré";], formule: [#"arc, remblai et revêtement, morceau par morceau";], valeurs: [], resultat: [#"67,3 kN";]),
  (titre: [#"2. Maçonnerie (EN 1996-1-1, 3.6.1.2)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];], valeurs: [#"0,55 × 12,0";#super[#"0,7";];#" × 1,0";#super[#"0,3";];], resultat: [#"3,13 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,13 / 3,0";], resultat: [#"1,044 MPa";]),
  (titre: [#"3. Ligne de poussée";]),
  (nom: [#"Cas le plus défavorable";], formule: [#"le taux le plus élevé de tous les cas";], valeurs: [#"poids × 1,0, charge sur une moitié, charge concentrée";], resultat: []),
  (nom: [#"Poussée horizontale";], formule: [#"celle qui demande la plus petite épaisseur";], valeurs: [], resultat: [#"H = 37,9 kN";]),
  (nom: [#"Demi-épaisseur nécessaire";], formule: [#"δ = max(|e";#sub[#"i";];#"| + N";#sub[#"i";];#" / (2 b f";#sub[#"d";];#")) ≤ e / 2";], valeurs: [#"10,56 / 16,50";], resultat: [#"0,64";]),
  (titre: [#"4. Mur ou culée";]),
  (nom: [#"Poids du mur";], formule: [#"W = γ B H";#sub[#"c";];#" b";], valeurs: [#"20,0 × 1,60 × 2,00 × 1,00";], resultat: [#"64,0 kN";]),
  (nom: [#"Écart de l’effort au pied";], formule: [#"e";#sub[#"c";];#" = (H z";#sub[#"h";];#" − V z";#sub[#"v";];#") / N";], valeurs: [#"(41,1 × 2,078 − 46,8 × 0,654) / 170,8";], resultat: [#"0,320 m";]),
  (nom: [#"Pied du mur";], formule: [#"|e";#sub[#"c";];#"| + N / (2 b f";#sub[#"d";];#") ≤ B / 2";], valeurs: [#"0,320 + 0,082";], resultat: [#"0,402 m ; 0,50";]),
  (nom: [#"Glissement";], formule: [#"H / ((f";#sub[#"v0";];#" l";#sub[#"c";];#" b + 0,4 N) / γ";#sub[#"M";];#")";], valeurs: [#"49,1 / 64,7";], resultat: [#"0,76";]),))


#verifs-site((([#"Poussée dans l’épaisseur de l’arc";], [#"équilibre, EC6 6.1.1";], [#"10,6 pour 16,5 cm";], 0.6403), ([#"Pied du mur : écrasement et bascule";], [#"EC6, 6.1.2";], [#"40,2 pour 80 cm";], 0.5022), ([#"Glissement au pied du mur";], [#"EC6, 6.2 et 3.6.2";], [#"49,1 pour 64,7 kN";], 0.7580),))

== #"Ce que cette page ne vérifie pas";

#list([#"Les arcs brisés, en anse de panier, les voûtes d’arêtes, les coupoles et les arcs biais.";], [#"Le glissement d’une pierre sur l’autre dans l’arc, possible près des naissances d’un plein cintre.";], [#"L’effet d’un appui qui s’écarte ou s’enfonce.";], [#"Le mur au-dessus de son pied, son flambement, sa fondation et le sol.";], [#"L’ancrage des tirants, et l’arrachement du mur derrière les plaques.";], [#"L’eau, le gel, les vibrations, la circulation de véhicules et le séisme.";], [#"Les ponts : leurs charges et leurs règles sont différentes.";])

#"Hypothèses : arc de cercle d’épaisseur constante ; maçonnerie sans résistance à la traction ; joints dirigés vers le centre ; remblai compté comme un poids vertical, sans poussée ; charge concentrée non étalée par le remblai, ce qui est prudent ; mur vertical, en maçonnerie du même poids que l’arc. Le mur est vérifié avec la poussée qui convient le mieux à l’arc.";

#"Sources : calcul à la rupture, théorème statique, appliqué aux arcs en maçonnerie ; EN 1996-1-1:2005 pour les résistances, lue en anglais avec ses valeurs conseillées ; annexe nationale non lue. La limite 0,065 f";#sub[#"b";];#" du cisaillement (3.6.2) n’est pas contrôlée : elle est loin d’être atteinte dans un mur courant.";

== #"Comment ce calcul est contrôlé";

#"804 résultats sont comparés à un second programme, qui cherche la ligne de poussée avec une autre méthode. L’écart le plus grand est de 0,07 %. Un plein cintre sous son seul poids redonne aussi l’épaisseur minimale publiée : 10,75 % du rayon moyen. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Pourquoi un arc ancien, sans calcul, tient-il depuis des siècles ?";

#"Parce que sa forme est bonne. La résistance de la pierre compte peu : c’est la géométrie qui décide. Tant que la forme et les appuis ne changent pas, l’arc tient.";

=== #"Peut-on supprimer un tirant qui gêne ?";

#"Non, pas sans calcul. Il retient souvent toute la poussée. Le couper peut faire tomber la voûte en quelques secondes.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Pièce d’acier tendue, section entière et section percée";], [#"EN 1993-1-1:2005, 6.2.3"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM2 = 1,25, valeur conseillée.";]], [#"lu en anglais";], [#"Résistance d’une maçonnerie en compression";], [#"EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.";]], [#"lu en anglais";], [#"Arc : ligne de poussée contenue dans l’épaisseur";], [#"Calcul à la rupture, théorème statique ; section comprimée : EN 1996-1-1:2005, 6.1.2.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Un plein cintre sous son poids redonne l’épaisseur minimale publiée : 10,75 % du rayon moyen.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Glissement d’un joint sur l’autre non vérifié dans l’arc. Remblai compté comme un poids, sans poussée.";]], [#"statique ou choix du site";], [#"Glissement au pied d’un mur en maçonnerie";], [#"EN 1996-1-1:2005, 3.6.2, expression (3.5), tableau 3.4, et 6.2"; #linebreak();#text(size: 0.9em)[*Écart :* #"La limite 0,065 fb n’est pas contrôlée.";]], [#"lu en anglais";])
