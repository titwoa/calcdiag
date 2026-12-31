// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Poteau"; <s-poteau>

#vous-etes-ici(<s-poteau>)

#ouverture-site("poteau", [#"Un poteau rectangulaire, chargé au milieu comme presque toujours en bâtiment. Un décalage de la charge peut être ajouté.";], [#"Poteau";], [#"Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1)";])


#"Un poteau descend la charge des planchers et des poutres jusqu’à la semelle. Il peut céder de deux façons : le béton s’écrase sous la compression, ou le poteau se courbe sur le côté, ce qu’on appelle le flambement. On vérifie les deux.";

== #"Le calcul, pas à pas";

#"Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture ; les vôtres sont dans « Note de calcul ».";

=== #"1. La charge en pied du poteau";

#"On ajoute le poids du poteau, puis on majore les charges, par sécurité : 1,35 pour ce qui pèse toujours, 1,5 pour ce qui vient et repart.";

#calculs-site((([#"Poids du poteau";], [#"25 × b × h × H";], [#"béton armé : 25 kN/m³";#linebreak();#"b = 30 cm ; h = 30 cm";#linebreak();#"H = 2,94 m";], [#"25 × 0,30 × 0,30 × 2,94";], [#strong[#"= 6,6 kN";];]),
  ([#"Effort de calcul, en pied";], [#"N";#sub[#"Ed";];#" = 1,35 (N";#sub[#"G";];#" + poids) + 1,5 N";#sub[#"Q";];], [#"N";#sub[#"G";];#" = 300 kN";#linebreak();#"N";#sub[#"Q";];#" = 150 kN";#linebreak();#"poids : 6,6 kN";], [#"1,35 × 306,6 + 1,5 × 150,0";], [#strong[#"= 638,9 kN";];]),))

=== #"2. Ce que valent le béton et l’acier";

#"On ne calcule jamais avec la résistance mesurée : on la divise par un coefficient de sécurité.";

#calculs-site((([#"Résistances de calcul";], [#"f";#sub[#"cd";];#" = f";#sub[#"ck";];#" / 1,5    f";#sub[#"yd";];#" = f";#sub[#"yk";];#" / 1,15";], [#"f";#sub[#"ck";];#" = 25 MPa";#linebreak();#"f";#sub[#"yk";];#" = 500 MPa";#linebreak();#"1,5 et 1,15 : EN 1992-1-1, 2.4.2.4";], [#"25,0 / 1,5 ; 500 / 1,15";], [#strong[#"= 16,7 et 435 MPa";];]),))

#calculs-site((([#"Section d’acier relevée";], [#"A";#sub[#"s";];#" = nombre de barres × π Ø² / 4";], [#"4 barres, une par angle";#linebreak();#"Ø = 16 mm";], [#"4 × π × 1,6² / 4";], [#strong[#"= 8,04 cm²";];]),))

=== #"3. Le poteau peut-il s’écraser ?";

#"Le béton et les barres portent ensemble. L’acier est limité à 400 MPa : il se raccourcit comme le béton, qui s’écrase avant que l’acier donne toute sa force.";

#calculs-site((([#"Résistance en compression seule";], [#"N";#sub[#"Rd";];#" = A";#sub[#"c";];#" f";#sub[#"cd";];#" + A";#sub[#"s";];#" × 400 MPa (ou f";#sub[#"yd";];#", s’il est plus petit)";], [#"A";#sub[#"c";];#" = 30 cm × 30 cm";#linebreak();#"f";#sub[#"cd";];#" et f";#sub[#"yd";];#" : 16,7 et 435 MPa";#linebreak();#"A";#sub[#"s";];#" = 8,04 cm²";], [#"900 cm² × 16,7 MPa + 8,04 cm² × 400 MPa";], [#strong[#"= 1 822 kN";];]),
  ([#"Compression seule";], [#"N";#sub[#"Ed";];#" / N";#sub[#"Rd";];], [#"N";#sub[#"Ed";];#" = 638,9 kN";#linebreak();#"N";#sub[#"Rd";];#" = 1 822 kN";], [#"638,9 / 1 821,7";], [#strong[#"= 0,35";];]),))

=== #"4. Le poteau est-il assez mince pour flamber ?";

#"On cherche d’abord la longueur de flambement l";#sub[#"0";];#", la distance entre deux points où le poteau peut tourner. Avec une rotule à chaque bout, choix prudent en bâtiment, β = 1.";

#calculs-site((([#"Longueur de flambement";], [#"l";#sub[#"0";];#" = β H";], [#"β = 1 : rotule en pied et en tête";#linebreak();#"H = 2,94 m";], [#"1 × 2,94 m";], [#strong[#"= 2,94 m";];]),))

#"L’élancement λ compare cette longueur à l’épaisseur du poteau.";

#calculs-site((([#"Élancement";], [#"λ = l";#sub[#"0";];#" √12 / h";], [#"l";#sub[#"0";];#" = 2,94 m";#linebreak();#"h = 30 cm";], [#"2,94 × 3,464 / 0,30";], [#strong[#"= 33,9";];]),
  ([#"Élancement limite";], [#"λ";#sub[#"lim";];#" = 20 A B C / √n";], [#"n = N";#sub[#"Ed";];#" / (A";#sub[#"c";];#" f";#sub[#"cd";];#")";#linebreak();#"ω = A";#sub[#"s";];#" f";#sub[#"yd";];#" / (A";#sub[#"c";];#" f";#sub[#"cd";];#")";#linebreak();#"C = 0,7 (5.8.3.1)";], [#"n = 0,43 ; ω = 0,23 ; C = 0,7";], [#strong[#"= 18,6";];]),))

#list([#"n = N";#sub[#"Ed";];#" / (A";#sub[#"c";];#" f";#sub[#"cd";];#") : la part de la résistance du béton déjà utilisée.";], [#"A = 1 / (1 + 0,2 φ";#sub[#"ef";];#") : l’effet du fluage, soit 0,71 pour φ";#sub[#"ef";];#" = 2.";], [#"B = √(1 + 2 ω), avec ω = A";#sub[#"s";];#" f";#sub[#"yd";];#" / (A";#sub[#"c";];#" f";#sub[#"cd";];#") : l’aide des barres.";], [#"C = 0,7 : valeur prudente.";])

#"Si λ reste sous la limite, on néglige le flambement. Sinon, on le compte à l’étape 5.";

#astuce-exemple[#"λ = 2,94 × 3,464 / 0,30 = 33,9. Avec n = 0,43 et ω = 0,23, λ";#sub[#"lim";];#" = 18,6. Le flambement est donc compté.";]

=== #"5. De combien le calcul écarte-t-il la charge ?";

#"Même si la charge est au milieu, la page compte un petit écart, car aucun poteau n’est parfait. Il a deux parts, additionnées.";

#calculs-site((([#"Écart minimal";], [#"e";#sub[#"0";];#" = le plus grand de h / 30 et 20 mm (6.1). Si le moment ou le décalage saisi donne davantage, c’est lui qui compte";], [#"h = 30 cm";#linebreak();#"décalage saisi = 0 cm";], [#"max(300 / 30 ; 20)";], [#strong[#"= 20 mm";];]),
  ([#"Défaut d’aplomb";], [#"e";#sub[#"i";];#" = l";#sub[#"0";];#" / 400 (5.2)";], [#"l";#sub[#"0";];#" = 2,94 m";], [#"2 940 / 400";], [#strong[#"= 7,4 mm";];]),
  ([#"Écart hors flambement";], [#"e";#sub[#"0";];#" + e";#sub[#"i";];], [#"les deux lignes précédentes";], [#"20 + 7,4";], [#strong[#"= 27,4 mm";];]),))

#"Si le poteau est élancé, on ajoute ce dont il se courberait juste avant la rupture.";

#calculs-site((([#"Écart dû au flambement";], [#"e";#sub[#"2";];#" = K";#sub[#"r";];#" K";#sub[#"φ";];#" × (f";#sub[#"yd";];#" / E";#sub[#"s";];#") / (0,45 d) × l";#sub[#"0";];#"² / 10";], [#"l";#sub[#"0";];#" = 2,94 m";#linebreak();#"f";#sub[#"yd";];#" / E";#sub[#"s";];#" = 435 / 200 000";#linebreak();#"K";#sub[#"r";];#", K";#sub[#"φ";];#" : 5.8.8.3";], [#"K";#sub[#"r";];#" = 0,97 ; K";#sub[#"φ";];#" = 1,50 ; d = 261 mm";], [#strong[#"= 23,2 mm";];]),))

#list([#"K";#sub[#"r";];#" = (1 + ω − n) / (0,6 + ω), au plus 1 : un poteau très chargé se courbe moins avant de céder.";], [#"K";#sub[#"φ";];#" = 1 + (0,35 + f";#sub[#"ck";];#" / 200 − λ / 150) φ";#sub[#"ef";];#", au moins 1 : le fluage augmente la courbure.";], [#"d : distance entre le bord comprimé et les barres tendues ; E";#sub[#"s";];#" = 200 000 MPa.";])

#calculs-site((([#"Écart total";], [#"e = écart hors flambement + e";#sub[#"2";];], [#"écart hors flambement";#linebreak();#"e";#sub[#"2";];#" = 23,2 mm";], [#"27,4 + 23,2";], [#strong[#"= 50,6 mm";];]),))

=== #"6. Le poteau tient-il, charge et flambement ensemble ?";

#"Une charge écartée de l’axe crée un moment. On le compare à celui que la section peut reprendre sous la même charge.";

#calculs-site((([#"Moment à reprendre";], [#"M";#sub[#"Ed";];#" = N";#sub[#"Ed";];#" × e";], [#"N";#sub[#"Ed";];#" = 638,9 kN";#linebreak();#"e = 50,6 mm";], [#"638,9 × 0,0506";], [#strong[#"= 32,3 kN·m";];]),
  ([#"Moment que la section reprend";], [#"M";#sub[#"Rd";];#"(N";#sub[#"Ed";];#") : équilibre du béton comprimé et des barres, avec 3,5 ‰ de raccourcissement au plus sur le bord";], [#"b = 30 cm ; h = 30 cm";#linebreak();#"A";#sub[#"s";];#" = 8,04 cm²";#linebreak();#"face au centre des barres = 3,9 cm";], [#"équilibre calculé par le programme";], [#strong[#"= 93,8 kN·m";];]),
  ([#"Effort et moment ensemble";], [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];#"(N";#sub[#"Ed";];#")";], [#"M";#sub[#"Ed";];#" = 32,3 kN·m";#linebreak();#"M";#sub[#"Rd";];#" = 93,8 kN·m";], [#"32,3 / 93,8";], [#strong[#"= 0,34";];]),))

#"Le calcul est refait dans l’autre sens, avec l’autre côté du poteau.";

#"La page cherche aussi l’inverse : la section d’acier qui ramène tous les taux à 1, puis les barres du commerce juste au-dessus.";

#calculs-site((([#"Section d’acier nécessaire";], [#"la plus petite A";#sub[#"s";];#" telle que M";#sub[#"Ed";];#" ≤ M";#sub[#"Rd";];#" dans les deux sens et N";#sub[#"Ed";];#" ≤ N";#sub[#"Rd";];#", sans descendre sous le minimum";], [#"mêmes charges, même béton";#linebreak();#"minimum compté à part : 1,80 cm²";], [#"cherchée par le programme";], [#strong[#"= 0,00 cm²";];]),))

=== #"7. Le verdict";

#"On garde le taux le plus élevé. Sous 1, le poteau tient. La page cherche aussi la plus grande charge d’exploitation qui garde tous les taux sous 1.";

#astuce-exemple[#"Compression seule : 0,35. Compression et flambement : 0,34. Le poteau accepterait ";#strong[#"670 kN";];#" d’exploitation au lieu de 150, si la semelle et le sol suivent.";]

=== #"8. Un second avis";

#"Les Recommandations professionnelles françaises donnent une formule plus rapide. Elle vaut pour un poteau articulé, chargé au milieu, avec deux lits de barres et λ ≤ 120.";

#calculs-site((([#"Charge que le poteau peut porter";], [#"N";#sub[#"Rd";];#" = k";#sub[#"h";];#" k";#sub[#"s";];#" α (A";#sub[#"c";];#" f";#sub[#"cd";];#" + A";#sub[#"s";];#" f";#sub[#"yd";];#")";], [#"A";#sub[#"c";];#" = 30 cm × 30 cm";#linebreak();#"A";#sub[#"s";];#" = 8,04 cm²";#linebreak();#"k";#sub[#"h";];#", k";#sub[#"s";];#", α : d’après b et λ";], [#"k";#sub[#"h";];#" = 0,89 ; k";#sub[#"s";];#" = 1,00 ; α = 0,66";], [#strong[#"= 1 094 kN";];]),
  ([#"Taux, hors verdict";], [#"N";#sub[#"Ed";];#" / N";#sub[#"Rd";];], [#"N";#sub[#"Ed";];#" = 638,9 kN";], [#"638,9 / 1 093,7";], [#strong[#"= 0,58";];]),))

#list([#"α = 0,86 / (1 + (λ / 62)²) jusqu’à λ = 60, puis (32 / λ)";#super[#"1,3";];#" : l’effet du flambement.";], [#"k";#sub[#"h";];#" = (0,75 + 0,5 h) (1 − 6 ρ δ) si h est sous 0,50 m, avec ρ = A";#sub[#"s";];#" / A";#sub[#"c";];#" et δ la distance du bord aux barres divisée par h. Sinon 1.";], [#"k";#sub[#"s";];#" = 1 jusqu’à f";#sub[#"yk";];#" = 500 MPa.";])

#"Elle est plus sévère que l’Eurocode, surtout pour les petites sections. Elle ne change pas le verdict, mais la page vous avertit si elle le contredit.";

=== #"9. Les règles de construction";

#"Des barres trop fines ou des cadres trop espacés laissent les barres se tordre, même si le calcul passe.";

#calculs-site((([#"Acier, au moins";], [#"le plus grand de 0,10 N";#sub[#"Ed";];#" / f";#sub[#"yd";];#" et 0,002 A";#sub[#"c";];], [#"N";#sub[#"Ed";];#" = 638,9 kN";#linebreak();#"A";#sub[#"c";];#" = 30 cm × 30 cm";], [#"max(0,10 × 0,639 / 435 ; 0,002 × 0,09), en m²";], [#strong[#"= 1,80 cm²";];]),
  ([#"Écart entre cadres";], [#"au plus 20 Ø, le petit côté du poteau, ou 40 cm ; multiplié par 0,6 près des planchers et des poutres";], [#"Ø des barres = 16 mm";#linebreak();#"petit côté = 30 cm";#linebreak();#"cadres relevés tous les 20 cm";], [#"min(20 × 1,6 ; 30 ; 40)";], [#strong[#"= 30 cm";];]),))

== #"Cas particuliers";

=== #"La charge n’est pas au milieu";

#"C’est rare en bâtiment : une poutre posée sur un corbeau, ou un poteau décalé de celui du dessus. Ouvrez « Cas rare : charge pas au milieu » et saisissez le décalage en cm, ou faites glisser la croix bleue sur la coupe. Il s’ajoute alors à l’écart de l’étape 5.";

#formule-site[#"Moment dû au décalage et à la poutre";][#"M";#sub[#"1";];#" = M + N";#sub[#"Ed";];#" × décalage";]

#astuce-exemple[#"Un décalage de 5 cm porterait l’écart total à 81 mm, et le taux de 0,34 à 0,55.";]

=== #"Le poteau est en rive ou dans un angle";

#"Le plus souvent, 0. Un poteau intérieur, avec des travées voisines semblables et des charges comparables, reçoit peu de moment. Un poteau de rive ou d’angle coulé avec la poutre en reçoit davantage : la descente de charges propose alors 15 % du moment au milieu de la poutre. C’est un ordre de grandeur ; un calcul de portique donne la vraie valeur.";

=== #"Le poteau n’a pas une rotule à chaque bout";

#tableau(colonnes: (1fr, 1fr, 1fr), entete: ([#"Appuis";], [#"β";], [#"Longueur de flambement";],), [#"Rotule en pied et en tête";], [#"1";], [#"H";], [#"Encastré en pied, rotule en tête";], [#"0,7";], [#"0,7 H";], [#"Encastré en pied et en tête";], [#"0,5";], [#"0,5 H";], [#"Encastré en pied et en tête, tête déplaçable";], [#"1";], [#"H";], [#"Encastré en pied, libre en tête";], [#"2";], [#"2 H";])

#"Les encastrements réduisent l0, donc le flambement, mais ils supposent un appui qui ne tourne pas du tout : une petite semelle sur un sol moyen ne l’assure pas. Les valeurs de β sont celles de la figure 5.7 de l’Eurocode 2.";

#"La tête est « déplaçable » quand aucun mur, noyau ou croix de contreventement ne retient le bâtiment sur le côté : le portique seul résiste. Choisissez-la en cas de doute sur ce point, car β = 0,5 ne vaut que pour une tête tenue. Le résultat reste une limite basse : si les poutres sont souples, β dépasse 1, et peut dépasser 2.";

=== #"Le poteau est abîmé ou renforcé";

#"Une barre rouillée compte avec le diamètre qui reste. Le béton éclaté est retiré sur les quatre faces. Un renfort de béton et de barres tout autour est compté comme s’il portait dès le départ : c’est vrai seulement si le poteau est déchargé pendant les travaux.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La charge.";];#" C’est la donnée la plus souvent oubliée. L’onglet Descente de charges la calcule depuis le plancher.";], [#strong[#"Les deux côtés et la hauteur libre";];#", du sol au dessous de la poutre.";], [#strong[#"Ce qui tient le poteau";];#" en haut et en bas : plancher, poutres dans les deux sens, murs.";], [#strong[#"Les barres";];#" : nombre, diamètre, distance à la face. Un poteau ancien en a parfois très peu.";], [#strong[#"Les cadres";];#" : trop espacés, ils laissent les barres se tordre. Mesurez aussi leur écart près des planchers et des poutres, où ils doivent être plus serrés.";], [#strong[#"Les dégâts";];#" : éclats en pied, rouille, choc de chariot.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Charge trop forte";], [#"Alléger les planchers portés ; ajouter un appui voisin";], [#"Flambement";], [#"Le tenir à mi-hauteur, dans les deux sens";], [#"Section trop faible";], [#"Ajouter du béton et des barres tout autour ; l’étude revient à un ingénieur";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


#donnees-site((([#"Côté b";], [#"30 cm";], [#"Combe : poteaux de la mezzanine, au mètre";]), ([#"Côté h";], [#"30 cm";], [#"Combe : poteaux de la mezzanine, au mètre";]), ([#"Hauteur libre, du sol au dessous de la poutre";], [#"2,94 m";], [#"Combe : du dessus de la semelle au-dessous de la poutre";]), ([#"Poids permanent : planchers, poutres, toiture";], [#"300 kN";], [#"Exemple : deux planchers de 30 m² à 5 kN/m²";]), ([#"Ce qui vient et repart : personnes, stockage, machines";], [#"150 kN";], [#"Exemple : deux planchers de 30 m² à 2,5 kN/m²";]), ([#"Barres en haut de la coupe";], [#"2";], [#"Combe : quatre barres, au scanner";]), ([#"Barres sur un côté de la coupe";], [#"2";], [#"Combe : quatre barres, au scanner";]), ([#"Barres : Ø";], [#"16 mm";], [#"Combe : HA16, au scanner";]), ([#"De la face au centre des barres";], [#"3,9 cm";], [#"Calcul : 25 mm d’enrobage, cadre de 6 mm et un demi-diamètre de 8 mm";]), ([#"Cadres : Ø";], [#"6 mm";], [#"Combe : cadres HA6, au scanner";]), ([#"Cadres : espacement";], [#"20 cm";], [#"Exemple : à relever au scanner";]), ([#"Béton, fck";], [#"25 MPa";], [#"Combe : C25/30, d’après les carottes de la mezzanine";]), ([#"Acier, fyk";], [#"500 MPa";], [#"Combe : barres à verrous, et date de construction";]), ([#"De combien la charge est décalée";], [#"0 cm";], [#"Exemple : charge centrée";]), ([#"Moment apporté par la poutre, déjà majoré";], [#"0 kN·m";], [#"Exemple : poteau intérieur, sans moment de poutre";]), ([#"Fluage effectif φef";], [#"2";], [#"Valeur courante quand on ne sait rien ; la réduire suppose un calcul (EN 1992-1-1, 5.8.4)";]), ([#"Barres rouillées : Ø restant";], [#"0 mm";], [#"Exemple : barres supposées saines";]), ([#"Éclats : béton perdu par face";], [#"0 cm";], [#"Exemple : pas d’éclat";]), ([#"Fissure la plus ouverte";], [#"0 mm";], [#"Exemple : pas de fissure";]), ([#"Béton ajouté sur chaque face";], [#"0 cm";], [#"Exemple : pas de renfort";]), ([#"Appuis du poteau";], [#"Rotule en pied et en tête (β = 1)";], [#"Choix prudent dans un bâtiment tenu par des murs ou des croix";]),))


#dessin-site("poteau-elev.svg", [#"Élévation et flambement";])


#dessin-site("poteau-coupe.svg", [#"Coupe A-A";])


#dessin-site("poteau-ordre.svg", [#"Second ordre";])


#calcul-site(((titre: [#"1. L’effort";]),
  (nom: [#"Poids du poteau";], formule: [#"25 b h H";], valeurs: [#"25 × 0,30 × 0,30 × 2,94";], resultat: [#"6,6 kN";]),
  (nom: [#"Effort de calcul, en pied";], formule: [#"N";#sub[#"Ed";];#" = 1,35 (N";#sub[#"G";];#" + poids) + 1,5 N";#sub[#"Q";];], valeurs: [#"1,35 × 306,6 + 1,5 × 150,0";], resultat: [#"638,9 kN";]),
  (nom: [#"Résistances de calcul";], formule: [#"f";#sub[#"cd";];#" = f";#sub[#"ck";];#" / 1,5 ; f";#sub[#"yd";];#" = f";#sub[#"yk";];#" / 1,15";], valeurs: [#"25,0 / 1,5 ; 500 / 1,15";], resultat: [#"16,7 et 435 MPa";]),
  (nom: [#"Section d’acier relevée";], formule: [#"A";#sub[#"s";];#" = n π Ø² / 4";], valeurs: [], resultat: [#"8,04 cm²";]),
  (nom: [#"Résistance sans aucun moment";], formule: [#"N";#sub[#"Rd";];#" = A";#sub[#"c";];#" f";#sub[#"cd";];#" + A";#sub[#"s";];#" min(f";#sub[#"yd";];#" ; 400)";], valeurs: [#"900 cm² × 16,7 MPa + 8,04 cm² × 400 MPa";], resultat: [#"1 822 kN";]),
  (nom: [#"Compression seule";], formule: [#"N";#sub[#"Ed";];#" / N";#sub[#"Rd";];], valeurs: [#"638,9 / 1 821,7";], resultat: [#"0,35";]),
  (titre: [#"2. Dans le sens de h";]),
  (nom: [#"Élancement";], formule: [#"λ = l";#sub[#"0";];#" √12 / h, avec l";#sub[#"0";];#" = β H";], valeurs: [#"2,94 × 3,464 / 0,30";], resultat: [#"33,9";]),
  (nom: [#"Élancement limite";], formule: [#"λ";#sub[#"lim";];#" = 20 A B C / √n (5.8.3.1)";], valeurs: [#"n = 0,43 ; ω = 0,23 ; C = 0,7";], resultat: [#"18,6";]),
  (nom: [#"Défauts à compter d’office";], formule: [#"e";#sub[#"i";];#" = l";#sub[#"0";];#" / 400 (5.2) ; e";#sub[#"0";];#" = max(h/30 ; 20 mm) (6.1)";], valeurs: [#"7,4 mm ; 20,0 mm";], resultat: []),
  (nom: [#"Moment sans le flambement";], formule: [#"M";#sub[#"0";];#" = max(M";#sub[#"1";];#" ; N e";#sub[#"0";];#") + N e";#sub[#"i";];], valeurs: [#"max(0,0 ; 12,8) + 4,7";], resultat: [#"17,5 kN·m";]),
  (nom: [#"Écart dû au flambement";], formule: [#"e";#sub[#"2";];#" = K";#sub[#"r";];#" K";#sub[#"φ";];#" (f";#sub[#"yd";];#" / E";#sub[#"s";];#") / (0,45 d) × l";#sub[#"0";];#"² / 10 (5.8.8)";], valeurs: [#"K";#sub[#"r";];#" = 0,97 ; K";#sub[#"φ";];#" = 1,50 ; d = 261 mm";], resultat: [#"23,2 mm";]),
  (nom: [#"Moment de calcul";], formule: [#"M";#sub[#"Ed";];#" = M";#sub[#"0";];#" + N e";#sub[#"2";];], valeurs: [#"17,5 + 14,8";], resultat: [#"32,3 kN·m";]),
  (nom: [#"Effort et moment ensemble";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];#"(N";#sub[#"Ed";];#")";], valeurs: [#"32,3 / 93,8";], resultat: [#"0,34";]),
  (titre: [#"3. Dans le sens de b";]),
  (nom: [#"Élancement";], formule: [#"λ = l";#sub[#"0";];#" √12 / h, avec l";#sub[#"0";];#" = β H";], valeurs: [#"2,94 × 3,464 / 0,30";], resultat: [#"33,9";]),
  (nom: [#"Élancement limite";], formule: [#"λ";#sub[#"lim";];#" = 20 A B C / √n (5.8.3.1)";], valeurs: [#"n = 0,43 ; ω = 0,23 ; C = 0,7";], resultat: [#"18,6";]),
  (nom: [#"Défauts à compter d’office";], formule: [#"e";#sub[#"i";];#" = l";#sub[#"0";];#" / 400 (5.2) ; e";#sub[#"0";];#" = max(h/30 ; 20 mm) (6.1)";], valeurs: [#"7,4 mm ; 20,0 mm";], resultat: []),
  (nom: [#"Moment sans le flambement";], formule: [#"M";#sub[#"0";];#" = max(M";#sub[#"1";];#" ; N e";#sub[#"0";];#") + N e";#sub[#"i";];], valeurs: [#"max(0,0 ; 12,8) + 4,7";], resultat: [#"17,5 kN·m";]),
  (nom: [#"Écart dû au flambement";], formule: [#"e";#sub[#"2";];#" = K";#sub[#"r";];#" K";#sub[#"φ";];#" (f";#sub[#"yd";];#" / E";#sub[#"s";];#") / (0,45 d) × l";#sub[#"0";];#"² / 10 (5.8.8)";], valeurs: [#"K";#sub[#"r";];#" = 0,97 ; K";#sub[#"φ";];#" = 1,50 ; d = 261 mm";], resultat: [#"23,2 mm";]),
  (nom: [#"Moment de calcul";], formule: [#"M";#sub[#"Ed";];#" = M";#sub[#"0";];#" + N e";#sub[#"2";];], valeurs: [#"17,5 + 14,8";], resultat: [#"32,3 kN·m";]),
  (nom: [#"Effort et moment ensemble";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"Rd";];#"(N";#sub[#"Ed";];#")";], valeurs: [#"32,3 / 93,8";], resultat: [#"0,34";]),
  (titre: [#"4. Second avis : formule des Recommandations professionnelles françaises";]),
  (nom: [#"Charge que le poteau peut porter";], formule: [#"N";#sub[#"Rd";];#" = k";#sub[#"h";];#" k";#sub[#"s";];#" α (A";#sub[#"c";];#" f";#sub[#"cd";];#" + A";#sub[#"s";];#" f";#sub[#"yd";];#")";], valeurs: [#"k";#sub[#"h";];#" = 0,89 ; k";#sub[#"s";];#" = 1,00 ; α = 0,66";], resultat: [#"1 094 kN";]),
  (nom: [#"Taux, hors verdict";], formule: [#"N";#sub[#"Ed";];#" / N";#sub[#"Rd";];], valeurs: [#"638,9 / 1 093,7";], resultat: [#"0,58";]),
  (titre: [#"5. Armatures nécessaires pour cette charge";]),
  (nom: [#"Section d’acier nécessaire";], formule: [#"tous les taux ≤ 1, même disposition des barres";], valeurs: [], resultat: [#"0,00 cm²";]),
  (nom: [#"Section minimale";], formule: [#"max(0,10 N";#sub[#"Ed";];#" / f";#sub[#"yd";];#" ; 0,002 A";#sub[#"c";];#") (9.5.2)";], valeurs: [], resultat: [#"1,80 cm²";]),
  (nom: [#"Barres du commerce, au plus proche";], formule: [#"4 HA 8";], valeurs: [#"taux le plus élevé : 0,49";], resultat: [#"2,01 cm²";]),))


#verifs-site((([#"Compression et flambement, vers le haut de la coupe";], [#"6.1 et 5.8.8";], [#"32,3 pour 93,8 kN·m";], 0.3443), ([#"Compression et flambement, vers le côté de la coupe";], [#"6.1 et 5.8.8";], [#"32,3 pour 93,8 kN·m";], 0.3443), ([#"Compression seule";], [#"6.1";], [#"639 pour 1821,7 kN";], 0.3507),))

== #"Ce que cette page ne vérifie pas";

#list([#"Les poteaux d’un bâtiment sans murs pour le tenir, et les moments dans les deux sens à la fois.";], [#"L’effort tranchant, les nœuds entre poutre et poteau, les recouvrements de barres.";], [#"La liaison entre l’ancien poteau et le béton ajouté.";], [#"Le feu, le séisme et le choc d’un chariot.";])

#"Hypothèses : coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; C = 0,7 dans l’élancement limite, valeur prudente ; courbure nominale avec c = 10 ; acier limité à 400 MPa en compression sans moment. Béton comprimé : diagramme rectangulaire de l’Eurocode 2 (3.1.7). Pour un poteau très chargé, il donne un moment résistant un peu plus fort que le diagramme parabole-rectangle : 4 % de plus sur un exemple publié par CalculPro.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 557 résultats sont comparés à ceux des programmes du guide et à un exemple publié par CalculPro. L’écart le plus grand est de 4,42 %. Il vient de la façon de décrire le béton comprimé. En cas de désaccord plus fort, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Compression, flambement : que veulent dire ces deux vérifications ?";

#strong[#"Compression seule.";];#" L’effort normal est supposé centré : N";#sub[#"Ed";];#" ≤ N";#sub[#"Rd";];#". À l’état limite ultime, la déformation du béton est limitée à 2 ‰, d’où une contrainte d’acier de 400 MPa au plus. Ce n’est plus la vérification en contrainte admissible des anciens règlements : les actions sont pondérées, et les résistances divisées par des coefficients partiels.";

#strong[#"Compression et flambement.";];#" C’est la vérification en flexion composée : M";#sub[#"Ed";];#" ≤ M";#sub[#"Rd";];#"(N";#sub[#"Ed";];#"). Le moment M";#sub[#"Ed";];#" = N";#sub[#"Ed";];#" × e comprend l’excentricité du premier ordre et l’excentricité du second ordre e";#sub[#"2";];#", due au flambement. La déformation du béton est limitée à 3,5 ‰ sur la fibre la plus comprimée.";

#"L’amplitude du flambement est donc l’excentricité e";#sub[#"2";];#", en mm ; le taux affiché est M";#sub[#"Ed";];#" / M";#sub[#"Rd";];#".";

=== #"Pourquoi compter un écart si la charge est au milieu ?";

#"Parce qu’un vrai poteau n’est jamais parfait. Il est coulé avec un léger défaut d’aplomb, et la poutre n’appuie jamais exactement sur l’axe. L’Eurocode 2 demande donc de vérifier le poteau comme si la charge était décalée d’au moins 20 mm ; la page y ajoute le défaut d’aplomb, l";#sub[#"0";];#" / 400. Si le poteau est mince, on ajoute ce qu’il se courberait juste avant la rupture : 23,2 mm dans l’exemple. Votre charge reste au milieu : cet écart est une précaution de calcul, pas une mesure.";

=== #"Le poteau se déforme-t-il vraiment autant ?";

#"Non. La réserve pour le flambement (23,2 mm dans l’exemple) décrit le poteau juste avant la rupture. Sous la charge réelle, la flèche estimée est de 0,5 mm : on ne la voit pas. L’estimation suppose un béton non fissuré et tient compte du fluage. Si vous mesurez une courbure visible, arrêtez de charger et faites venir un ingénieur.";

=== #"Mon poteau dépasse l’élancement limite. Est-il dangereux ?";

#"Non, pas forcément. Dépasser cette limite n’est pas un défaut : il faut seulement compter le flambement, et la page le fait.";

=== #"Pourquoi le poteau supporte-t-il parfois mieux une charge moyenne qu’une charge faible ?";

#"Une charge moyenne serre le béton et retarde la traction des barres : le poteau résiste mieux au moment. Trop forte, elle ne laisse plus de réserve.";

=== #"Pourquoi un autre outil donne-t-il un moment plus faible ?";

#"L’Eurocode 2 donne un écart minimal de 20 mm (6.1) et un défaut d’aplomb de l";#sub[#"0";];#" / 400 (5.2). Cette page les additionne : c’est le choix le plus sévère. D’autres calculs gardent seulement le plus grand des deux.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Résistances de calcul du béton et de l’acier";], [#"EN 1992-1-1:2004, 3.1.6 et 3.2.7, tableau 2.1N"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"αcc = 1,0, valeur conseillée. L’annexe française la garde, d’après un guide du Sétra.";]], [#"lu en anglais";], [#"Armatures minimales et espacements";], [#"EN 1992-1-1:2004, 9.2.1.1, 9.2.2 et 9.5.2";], [#"lu en anglais";], [#"Aires des barres et des treillis, choix du commerce";], [#"Géométrie ; treillis : catalogue ADETS";], [#"statique ou choix du site";], [#"Poteau : compression simple";], [#"EN 1992-1-1:2004, 6.1 et 3.1.7"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Acier comprimé limité à 400 MPa : raccourcissement de 2 ‰ du béton.";]], [#"lu en anglais";], [#"Poteau : élancement et élancement limite";], [#"EN 1992-1-1:2004, 5.8.3.1 et 5.8.3.2";], [#"lu en anglais";], [#"Poteau : défaut d’aplomb et excentricité minimale";], [#"EN 1992-1-1:2004, 5.2 (7) et 6.1 (4)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Le site additionne l’excentricité minimale et le défaut d’aplomb ; le texte ne le demande pas. C’est prudent.";]], [#"lu en anglais";], [#"Poteau : second ordre, par la courbure nominale";], [#"EN 1992-1-1:2004, 5.8.8";], [#"lu en anglais";], [#"Poteau : second avis, formule simplifiée";], [#"Règles professionnelles, reprises dans un classeur d’Henry Thonier (EGF)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Second avis seulement : ne décide pas du verdict.";]], [#"source secondaire";])
