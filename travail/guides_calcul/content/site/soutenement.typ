// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Mur de soutènement"; <s-soutenement>

#vous-etes-ici(<s-soutenement>)

#ouverture-site("soutenement", [#"Un mur poids en pierre, ou un mur en béton armé avec semelle et talon : tient-il les terres, et quelle charge peut-on poser derrière lui ?";], [#"Mur de soutènement";], [#"Eurocode 0 (EN 1990) ; NF P94-281 ; NF P94-261 ; Eurocode 6 (EN 1996-1-1) ; Eurocode 2 (EN 1992-1-1)";])


#"Un mur de soutènement ne lutte pas contre un poids, mais contre une poussée. Les terres poussent à l’horizontale ; l’eau pousse encore plus fort. Le mur résiste par son poids, ou par celui des terres posées sur son talon.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux des exemples affichés à l’ouverture. Les vôtres sont dans « Note de calcul ».";

=== #"1. La poussée";

#"Les terres poussent d’autant plus qu’on descend. La pression dépend de leur angle de frottement : à 30°, elle vaut un tiers du poids des terres situées au-dessus.";

#formule-site[#"Coefficient de poussée (Rankine)";][#"terrain plat : K";#sub[#"a";];#" = (1 − sin φ) / (1 + sin φ)";]

#formule-site[#"Poussée des terres";][#"P = K";#sub[#"a";];#" γ h² / 2 + K";#sub[#"a";];#" q h";]

#"Avec un mur deux fois plus haut, la poussée est quatre fois plus forte.";

#astuce-exemple[#"Mur en pierre de 2,20 m : ";#strong[#"17,2 kN par mètre";];#", charge comprise.";]

=== #"2. Le glissement";

#formule-site[#"Glissement";][#"H";#sub[#"d";];#" ≤ V";#sub[#"d";];#" tan δ / (1,1 × 0,9)";]

#"Le poids est compté sans majoration : ici, il aide. La terre devant le mur n’est pas comptée, car on peut la creuser un jour.";

#astuce-exemple[#"Mur en pierre : taux ";#strong[#"0,79";];#". Mur en béton armé : ";#strong[#"0,67";];#".";]

=== #"3. La bascule";

#"La poussée décale la charge vers l’avant de la base. La page vérifie que cette charge reste assez loin du bord.";

#formule-site[#"Charges majorées";][#"1 − 2 e / B ≥ 1/15";]

#formule-site[#"Charge complète";][#"1 − 2 e / B ≥ 1/2";]

#astuce-exemple[#"Mur en pierre, charge complète : taux 0,18.";]

=== #"4. Le sol";

#"Une charge décalée et inclinée réduit beaucoup ce que le sol peut porter. La page multiplie les deux réductions.";

#astuce-exemple[#"Mur en pierre : taux 0,41 avec les charges réelles, 0,49 avec les charges majorées.";]

=== #"5. Le mur lui-même";

#"Un mur en pierre ne résiste pas à la traction. À chaque hauteur, la charge doit rester dans l’épaisseur, avec assez de pierre comprimée autour d’elle.";

#astuce-exemple[#"Joint le plus chargé : taux 0,25 ; glissement d’un joint : 0,41.";]

#"Un mur en béton armé travaille comme trois consoles : le voile, le talon et le patin. Les aciers sont du côté tendu.";

#astuce-exemple[#"Au pied du voile : 12,0 kN·m par mètre, taux ";#strong[#"0,19";];#". Talon : 0,15. Patin : 0,04.";]

== #"Cas particuliers";

=== #"De l’eau derrière le mur";

#"Sans drain, l’eau monte derrière le mur. Elle pousse, et elle allège le mur par-dessous. Saisissez une hauteur d’eau pour voir : beaucoup de murs qui « tiennent » ne tiennent plus.";

=== #"Un terrain en pente";

#"La poussée augmente avec la pente, et elle devient parallèle au terrain. La pente ne peut pas dépasser l’angle de frottement.";

=== #"Un bâtiment ou une route tout près";

#"Une charge concentrée près du mur le pousse plus fort qu’une charge étalée. La page ne la traite pas.";

=== #"Un mur en pierres sèches";

#"Mettez l’adhérence à zéro. Avec γ";#sub[#"M";];#" = 3, la page est alors sévère sur le glissement des joints : ces murs relèvent de règles propres, non lues ici.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"L’épaisseur";];#", en tête et au pied, par un trou à travers le mur : c’est elle qui décide.";], [#strong[#"La profondeur et la largeur de la base";];#", par une fouille courte, jamais sur toute la longueur.";], [#strong[#"Les trous d’évacuation";];#" : coulent-ils après la pluie ? Des traces d’eau sur le mur montrent un drain bouché.";], [#strong[#"L’aplomb";];#", mesuré à plusieurs dates : un mur qui bouge encore est une urgence.";], [#strong[#"Les aciers";];#", au radar, du côté des terres : ils ne se voient pas de l’autre face si le mur est épais.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#"Éloigner tout de suite les charges de la tête du mur. Ne pas creuser au pied.";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"L’eau";], [#"Déboucher ou percer des évacuations ; drain derrière le mur";], [#"Glissement ou bascule";], [#"Remplacer des terres par un remblai plus léger ; baisser le terrain ; contreforts ; tirants";], [#"Portance du sol";], [#"Élargir la base ; reprise en sous-œuvre, par petites longueurs";], [#"Joint du mur en pierre";], [#"Rejointoyer ; épaissir le mur ; tirants";], [#"Voile, talon ou patin";], [#"Contreforts ; tirants ; nouveau mur devant l’ancien";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.


=== #"Mur poids en pierre";


#donnees-site((([#"Charge sur les terres";], [#"2,5 kN/m²";]), ([#"Part de longue durée ψ₂";], [#"0,3";]), ([#"Hauteur, du dessous de la base à la tête";], [#"2,2 m";]), ([#"Épaisseur en tête";], [#"60 cm";]), ([#"Largeur à la base";], [#"1,5 m";]), ([#"Angle de frottement des terres φ";], [#"30 °";]), ([#"Poids des terres";], [#"19 kN/m³";]), ([#"Pente du terrain au-dessus";], [#"0 °";]), ([#"Hauteur de terre devant le mur";], [#"0,4 m";]), ([#"Eau derrière le mur, au-dessus de la base";], [#"0 m";]), ([#"Poids de la maçonnerie";], [#"22 kN/m³";]), ([#"Résistance des pierres fb";], [#"20 MPa";]), ([#"Résistance du mortier fm";], [#"1 MPa";]), ([#"Coefficient de sécurité γM";], [#"3";]), ([#"Adhérence du mortier fvk0";], [#"0,1 MPa";]), ([#"Frottement du sol sous la base";], [#"30 °";]), ([#"Pression limite pl*";], [#"0,6 MPa";]), ([#"Face inclinée";], [#"Devant ; l’arrière est vertical";]), ([#"État du mur";], [#"Droit, sans ventre ni fissure ouverte";]), ([#"Maçonnerie";], [#"Pierres de taille";]), ([#"Ce que l’on sait du sol";], [#"Essai au pressiomètre";]), ([#"Nature du sol";], [#"Argile ou limon";]), ([#"Terre autour de la semelle";], [#"peut être enlevée, ou a été remuée";]),))


#dessin-site("soutenement-poids-coupe.svg", [#"Le mur, les terres et l’eau";])


#dessin-site("soutenement-poids-base.svg", [#"Où passe la charge sous la base";])


#dessin-site("soutenement-poids-dedans.svg", [#"À l’intérieur du mur";])


#dessin-site("soutenement-poids-sol.svg", [#"Ce que le sol peut porter";])


#calcul-site(((titre: [#"1. Poussée et poids";]),
  (nom: [#"Coefficient de poussée (Rankine)";], formule: [#"K";#sub[#"a";];#" = cos β (cos β − √(cos² β − cos² φ)) / (cos β + √(cos² β − cos² φ))";], valeurs: [#"φ = 30,0° ; β = 0,0°";], resultat: [#"0,333";]),
  (nom: [#"Hauteur poussée";], formule: [#"du dessous de la base au terrain, à l’arrière de la base";], valeurs: [], resultat: [#"h = 2,20 m";]),
  (nom: [#"Poussée des terres";], formule: [#"K";#sub[#"a";];#" γ h² / 2";], valeurs: [#"0,333 × 19,0 × 2,20² / 2";], resultat: [#"15,3 kN/m";]),
  (nom: [#"Poussée due à la charge";], formule: [#"K";#sub[#"a";];#" q h";], valeurs: [#"0,333 × 2,5 × 2,20";], resultat: [#"1,8 kN/m";]),
  (nom: [#"Poids du mur et des terres qu’il porte";], formule: [#"chaque partie, non majorée";], valeurs: [], resultat: [#"50,8 kN/m";]),
  (titre: [#"2. Glissement";]),
  (nom: [#"Cas le plus défavorable";], formule: [#"le taux le plus élevé de tous les cas";], valeurs: [#"poids × 1,0, charge derrière le mur seulement";], resultat: []),
  (nom: [#"Effort horizontal majoré";], formule: [#"poussée des terres, de la charge et de l’eau";], valeurs: [], resultat: [#"H";#sub[#"d";];#" = 23,4 kN/m";]),
  (nom: [#"Effort vertical";], formule: [#"poids, moins la pression de l’eau sous la base";], valeurs: [], resultat: [#"V";#sub[#"d";];#" = 50,8 kN/m";]),
  (nom: [#"Glissement";], formule: [#"H";#sub[#"d";];#" ≤ V";#sub[#"d";];#" tan δ / (1,1 × 0,9)";], valeurs: [#"23,4 / (50,8 × 0,577 / 0,99)";], resultat: [#"0,79";]),
  (titre: [#"3. Place de la charge sous la base";]),
  (nom: [#"Longue durée";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ B / 4";], valeurs: [#"|0,750 − (47,9 − 11,8) / 50,8| = 0,040 m";], resultat: [#"0,11";]),
  (nom: [#"Charge complète";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ B / 4";], valeurs: [#"|0,750 − (47,9 − 13,3) / 50,8| = 0,068 m";], resultat: [#"0,18";]),
  (nom: [#"Charges majorées";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ 7 B / 15";], valeurs: [#"|0,750 − (47,9 − 18,2) / 50,8| = 0,165 m";], resultat: [#"0,24";]),
  (titre: [#"4. Portance du sol";]),
  (nom: [#"Pression moyenne";], formule: [#"p = V / B";], valeurs: [#"poids × 1,0, charge derrière le mur seulement : 50,8 / 1,50";], resultat: [#"33,9 kPa";]),
  (nom: [#"Réduction, charge décalée et inclinée";], formule: [#"i = (1 − 2 e / B) × i";#sub[#"δ";];], valeurs: [#"δ = 18,7° ; 0,91 × 0,34";], resultat: [#"0,31";]),
  (nom: [#"Facteur de portance (tableau 11)";], formule: [#"k";#sub[#"p";];], valeurs: [#"D";#sub[#"e";];#" / B = 0,00";], resultat: [#"0,80";]),
  (nom: [#"Pression de rupture";], formule: [#"q";#sub[#"net";];#" = k";#sub[#"p";];#" p";#sub[#"l";];#"*";], valeurs: [#"0,80 × 600";], resultat: [#"480 kPa";]),
  (nom: [#"Sol, charges réelles (ELS)";], formule: [#"(p − q";#sub[#"0";];#") / (i q";#sub[#"net";];#" / (1,2 × 2,3))";], valeurs: [#"(33,9 − 7,2) / (0,31 × 208,7)";], resultat: [#"0,41";]),
  (nom: [#"Pression moyenne";], formule: [#"p = V / B";], valeurs: [#"poids × 1,0, charge derrière le mur seulement : 50,8 / 1,50";], resultat: [#"33,9 kPa";]),
  (nom: [#"Réduction, charge décalée et inclinée";], formule: [#"i = (1 − 2 e / B) × i";#sub[#"δ";];], valeurs: [#"δ = 24,8° ; 0,78 × 0,20";], resultat: [#"0,16";]),
  (nom: [#"Sol, charges majorées (ELU)";], formule: [#"(p − q";#sub[#"0";];#") / (i q";#sub[#"net";];#" / (1,2 × 1,4))";], valeurs: [#"(33,9 − 7,2) / (0,16 × 342,9)";], resultat: [#"0,49";]),
  (titre: [#"5. Dans le mur";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];], valeurs: [#"0,45 × 20,0";#super[#"0,7";];#" × 1,0";#super[#"0,3";];], resultat: [#"3,66 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,66 / 3,0";], resultat: [#"1,221 MPa";]),
  (nom: [#"Joint le plus chargé";], formule: [#"|e| + N / (2 f";#sub[#"d";];#") ≤ l / 2";], valeurs: [#"à 2,20 m : 0,165 + 0,021 ≤ 0,750";], resultat: [#"0,25";]),
  (nom: [#"Glissement d’un joint";], formule: [#"H ≤ (f";#sub[#"v0";];#" l";#sub[#"c";];#" + 0,4 N) / γ";#sub[#"M";];], valeurs: [#"à 2,20 m : 23,4 / 56,8";], resultat: [#"0,41";]),))


#verifs-site((([#"Glissement sur le sol";], [#"NF P94-281, 9.3";], [#"23,4 pour 29,6 kN";], 0.7909), ([#"Bascule, charges majorées";], [#"NF P94-281, 9.2";], [#"16,5 pour 70 cm";], 0.2361), ([#"Décollement de la base, charge complète";], [#"NF P94-281, 12.3";], [#"6,8 pour 37,5 cm";], 0.1813), ([#"Décollement de la base, longue durée";], [#"NF P94-281, 12.3";], [#"4,02 pour 37,5 cm";], 0.1072), ([#"Portance du sol, charges réelles";], [#"ELS, NF P94-281, 12.2";], [#"85,6 pour 209 kPa";], 0.4103), ([#"Portance du sol, charges majorées";], [#"ELU, NF P94-281, 9.2";], [#"169 pour 343 kPa";], 0.4934), ([#"Joint du mur : écrasement et bascule";], [#"EC6, 6.1.2";], [#"18,6 pour 75 cm";], 0.2481), ([#"Joint du mur : glissement";], [#"EC6, 6.2 et 3.6.2";], [#"23,4 pour 56,8 kN";], 0.4129),))


=== #"Béton armé, avec talon";


Ce qui change dans les données :


#donnees-site((([#"Épaisseur du voile";], [#"25 cm";]), ([#"Épaisseur de la semelle";], [#"30 cm";]), ([#"Patin, devant le voile";], [#"0,3 m";]), ([#"Talon, sous les terres";], [#"1 m";]), ([#"Béton fck";], [#"25 MPa";]), ([#"Acier fyk";], [#"500 MPa";]), ([#"Du parement à l’axe des barres";], [#"5 cm";]), ([#"Voile, face aux terres : Ø";], [#"12 mm";]), ([#"Voile : tous les";], [#"15 cm";]), ([#"Talon, dessus : Ø";], [#"12 mm";]), ([#"Talon : tous les";], [#"15 cm";]), ([#"Patin, dessous : Ø";], [#"12 mm";]), ([#"Patin : tous les";], [#"15 cm";]), ([#"Surface des barres";], [#"À reliefs (crantées, nervurées)";]),))


#dessin-site("soutenement-console-coupe.svg", [#"Le mur, les terres et l’eau";])


#dessin-site("soutenement-console-base.svg", [#"Où passe la charge sous la base";])


#dessin-site("soutenement-console-sol.svg", [#"Ce que le sol peut porter";])


#calcul-site(((titre: [#"1. Poussée et poids";]),
  (nom: [#"Coefficient de poussée (Rankine)";], formule: [#"K";#sub[#"a";];#" = cos β (cos β − √(cos² β − cos² φ)) / (cos β + √(cos² β − cos² φ))";], valeurs: [#"φ = 30,0° ; β = 0,0°";], resultat: [#"0,333";]),
  (nom: [#"Hauteur poussée";], formule: [#"du dessous de la base au terrain, à l’arrière de la base";], valeurs: [], resultat: [#"h = 2,20 m";]),
  (nom: [#"Poussée des terres";], formule: [#"K";#sub[#"a";];#" γ h² / 2";], valeurs: [#"0,333 × 19,0 × 2,20² / 2";], resultat: [#"15,3 kN/m";]),
  (nom: [#"Poussée due à la charge";], formule: [#"K";#sub[#"a";];#" q h";], valeurs: [#"0,333 × 2,5 × 2,20";], resultat: [#"1,8 kN/m";]),
  (nom: [#"Poids du mur et des terres qu’il porte";], formule: [#"chaque partie, non majorée";], valeurs: [], resultat: [#"59,6 kN/m";]),
  (titre: [#"2. Glissement";]),
  (nom: [#"Cas le plus défavorable";], formule: [#"le taux le plus élevé de tous les cas";], valeurs: [#"poids × 1,0, charge derrière le mur seulement";], resultat: []),
  (nom: [#"Effort horizontal majoré";], formule: [#"poussée des terres, de la charge et de l’eau";], valeurs: [], resultat: [#"H";#sub[#"d";];#" = 23,4 kN/m";]),
  (nom: [#"Effort vertical";], formule: [#"poids, moins la pression de l’eau sous la base";], valeurs: [], resultat: [#"V";#sub[#"d";];#" = 59,6 kN/m";]),
  (nom: [#"Glissement";], formule: [#"H";#sub[#"d";];#" ≤ V";#sub[#"d";];#" tan δ / (1,1 × 0,9)";], valeurs: [#"23,4 / (59,6 × 0,577 / 0,99)";], resultat: [#"0,67";]),
  (titre: [#"3. Place de la charge sous la base";]),
  (nom: [#"Longue durée";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ B / 4";], valeurs: [#"|0,775 − (52,0 − 11,8) / 59,6| = 0,102 m";], resultat: [#"0,26";]),
  (nom: [#"Charge complète";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ B / 4";], valeurs: [#"|0,775 − (52,0 − 13,3) / 59,6| = 0,126 m";], resultat: [#"0,32";]),
  (nom: [#"Charges majorées";], formule: [#"|e| = |B / 2 − (M";#sub[#"stab";];#" − M";#sub[#"renv";];#") / V| ≤ 7 B / 15";], valeurs: [#"|0,775 − (52,0 − 18,2) / 59,6| = 0,209 m";], resultat: [#"0,29";]),
  (titre: [#"4. Portance du sol";]),
  (nom: [#"Pression moyenne";], formule: [#"p = V / B";], valeurs: [#"poids × 1,0, charge derrière le mur seulement : 59,6 / 1,55";], resultat: [#"38,5 kPa";]),
  (nom: [#"Réduction, charge décalée et inclinée";], formule: [#"i = (1 − 2 e / B) × i";#sub[#"δ";];], valeurs: [#"δ = 16,1° ; 0,84 × 0,41";], resultat: [#"0,35";]),
  (nom: [#"Facteur de portance (tableau 11)";], formule: [#"k";#sub[#"p";];], valeurs: [#"D";#sub[#"e";];#" / B = 0,00";], resultat: [#"0,80";]),
  (nom: [#"Pression de rupture";], formule: [#"q";#sub[#"net";];#" = k";#sub[#"p";];#" p";#sub[#"l";];#"*";], valeurs: [#"0,80 × 600";], resultat: [#"480 kPa";]),
  (nom: [#"Sol, charges réelles (ELS)";], formule: [#"(p − q";#sub[#"0";];#") / (i q";#sub[#"net";];#" / (1,2 × 2,3))";], valeurs: [#"(38,5 − 7,2) / (0,35 × 208,7)";], resultat: [#"0,43";]),
  (nom: [#"Pression moyenne";], formule: [#"p = V / B";], valeurs: [#"poids × 1,0, charge derrière le mur seulement : 59,6 / 1,55";], resultat: [#"38,5 kPa";]),
  (nom: [#"Réduction, charge décalée et inclinée";], formule: [#"i = (1 − 2 e / B) × i";#sub[#"δ";];], valeurs: [#"δ = 21,5° ; 0,73 × 0,27";], resultat: [#"0,20";]),
  (nom: [#"Sol, charges majorées (ELU)";], formule: [#"(p − q";#sub[#"0";];#") / (i q";#sub[#"net";];#" / (1,2 × 1,4))";], valeurs: [#"(38,5 − 7,2) / (0,20 × 342,9)";], resultat: [#"0,46";]),
  (titre: [#"5. Béton armé";]),
  (nom: [#"Moment au pied du voile";], formule: [#"poussée au-dessus de la semelle, majorée";], valeurs: [], resultat: [#"12,0 kN·m/m";]),
  (nom: [#"Moment résistant : voile";], formule: [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" f";#sub[#"yd";];#" z";], valeurs: [#"7,54 cm² × 435 MPa × 0,190 m";], resultat: [#"62,3 kN·m/m ; 0,19";]),
  (nom: [#"Effort tranchant : voile";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"Rd,c";];], valeurs: [#"17,8 / 101,4";], resultat: [#"0,18";]),
  (nom: [#"Moment dans le talon";], formule: [#"terres et charge au-dessus, moins la réaction du sol";], valeurs: [], resultat: [#"11,4 kN·m/m";]),
  (nom: [#"Moment résistant : talon";], formule: [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" f";#sub[#"yd";];#" z";], valeurs: [#"7,54 cm² × 435 MPa × 0,240 m";], resultat: [#"78,7 kN·m/m ; 0,15";]),
  (nom: [#"Effort tranchant : talon";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"Rd,c";];], valeurs: [#"16,6 / 114,1";], resultat: [#"0,15";]),
  (nom: [#"Moment dans le patin";], formule: [#"réaction du sol, moins le poids du béton";], valeurs: [], resultat: [#"2,9 kN·m/m";]),
  (nom: [#"Moment résistant : patin";], formule: [#"M";#sub[#"Rd";];#" = A";#sub[#"s";];#" f";#sub[#"yd";];#" z";], valeurs: [#"7,54 cm² × 435 MPa × 0,240 m";], resultat: [#"78,7 kN·m/m ; 0,04";]),
  (nom: [#"Effort tranchant : patin";], formule: [#"V";#sub[#"Ed";];#" / V";#sub[#"Rd,c";];], valeurs: [#"18,9 / 114,1";], resultat: [#"0,17";]),))


#verifs-site((([#"Glissement sur le sol";], [#"NF P94-281, 9.3";], [#"23,4 pour 34,8 kN";], 0.6744), ([#"Bascule, charges majorées";], [#"NF P94-281, 9.2";], [#"20,9 pour 72,3 cm";], 0.2883), ([#"Décollement de la base, charge complète";], [#"NF P94-281, 12.3";], [#"12,6 pour 38,8 cm";], 0.3241), ([#"Décollement de la base, longue durée";], [#"NF P94-281, 12.3";], [#"10,2 pour 38,8 cm";], 0.2630), ([#"Portance du sol, charges réelles";], [#"ELS, NF P94-281, 12.2";], [#"90,2 pour 209 kPa";], 0.4321), ([#"Portance du sol, charges majorées";], [#"ELU, NF P94-281, 9.2";], [#"156 pour 343 kPa";], 0.4561), ([#"Voile, flexion";], [#"EC2, 6.1";], [#"12 pour 62,3 kN·m";], 0.1930), ([#"Voile, effort tranchant";], [#"EC2, 6.2.2";], [#"17,8 pour 101 kN";], 0.1756), ([#"Talon, flexion";], [#"EC2, 6.1";], [#"11,4 pour 78,7 kN·m";], 0.1450), ([#"Talon, effort tranchant";], [#"EC2, 6.2.2";], [#"16,6 pour 114 kN";], 0.1454), ([#"Patin, flexion";], [#"EC2, 6.1";], [#"2,91 pour 78,7 kN·m";], 0.0369), ([#"Patin, effort tranchant";], [#"EC2, 6.2.2";], [#"18,9 pour 114 kN";], 0.1659),))

== #"Ce que cette page ne vérifie pas";

#list([#"Le glissement général du terrain avec le mur, surtout sur une pente ou un sol mou.";], [#"Les charges concentrées, les véhicules, les bâtiments voisins et les chocs.";], [#"Les terres gonflantes, tassées à l’engin ou gelées, qui poussent plus fort.";], [#"L’eau qui circule sous le mur, et le ravinement au pied.";], [#"Le tassement et l’inclinaison du mur dans le temps.";], [#"L’ancrage des barres, l’ouverture des fissures et la rouille du béton armé.";], [#"Les murs ancrés, cloués, à contreforts, en gabions, et les parois enterrées.";], [#"Le mur encastré dans un plancher ou tenu en tête, comme un mur de cave : il est poussé plus fort.";], [#"Le séisme.";])

#"Hypothèses : terres sans cohésion ; mur libre de bouger un peu, ce qui suffit à réduire la poussée ; poussée de Rankine sur le plan vertical à l’arrière de la base, sans frottement contre le mur ; eau immobile, au même niveau que la base devant le mur ; pression de l’eau sous la base qui diminue de l’arrière vers l’avant ; semelle rigide ; mur long, étudié par mètre.";

#"Sources : poussée, théorie classique de Rankine. Base du mur : règles de la NF P94-281 et de la NF P94-261, lues dans les guides du Cerema de mai 2017 et décembre 2015. La NF EN 1997-1 n’a pas été lue. Ces limites sont propres aux murs de soutènement : celles d’une semelle de bâtiment sont plus sévères. Pierre et béton armé : EN 1996-1-1 et EN 1992-1-1, lues en anglais avec leurs valeurs conseillées. Annexes nationales non lues.";

== #"Comment ce calcul est contrôlé";

#"2 798 résultats sont comparés à un second programme, qui découpe les terres, l’eau et le mur en tranches fines au lieu d’employer des formules. L’écart le plus grand est de 0,22 %. Le poids, la poussée, la réduction d’inclinaison et le glissement sont aussi comparés aux exemples 2 et 4 du guide du Cerema. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Mon mur tient depuis cent ans : pourquoi le calcul dit-il non ?";

#"Trois raisons courantes : les terres ont un peu d’adhérence, que le calcul ignore ; la terre devant le mur l’aide ; il n’a jamais connu le cas défavorable, par exemple une nappe haute. Il tient, mais avec moins de marge qu’un mur neuf.";

=== #"À quoi sert le talon ?";

#"Les terres posées dessus pèsent sur la semelle et empêchent le mur de glisser et de basculer. Un talon plus long coûte moins cher qu’un voile plus épais.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Flexion : sections planes, diagramme rectangulaire du béton";], [#"EN 1992-1-1:2004, 3.1.7 (3) et 6.1";], [#"lu en anglais";], [#"Effort tranchant, béton sans cadres";], [#"EN 1992-1-1:2004, 6.2.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"vmin : valeur conseillée, gardée par l’annexe française pour les poutres, d’après un guide du Sétra. Pour une dalle qui répartit la charge en travers, l’annexe donne 0,34 √fck / γc, plus élevée. Le site ne l’applique pas : c’est prudent.";]], [#"lu en anglais";], [#"Poussée des terres et de l’eau sur un mur";], [#"Théorie de Rankine, terres sans cohésion"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"NF P94-281 lue dans le guide du Cerema de mai 2017, qui admet Rankine pour les formes simples. NF EN 1997-1 non lue.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Frottement des terres contre le mur non compté : c’est prudent. Terre devant le mur non comptée.";]], [#"statique ou choix du site";], [#"Glissement d’un mur sur le sol";], [#"NF P94-281, article 9.3.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Adhérence du sol et butée devant la base non comptées.";]], [#"source secondaire";], [#"Charge décalée : limites sous un mur de soutènement";], [#"NF P94-281, formules 9.2.2 et 12.3.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";]], [#"source secondaire";], [#"Portance sous une charge décalée et inclinée";], [#"NF P94-261, annexe D, tableaux 15 et 16"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Sol compté comme frottant : c’est le cas le plus sévère des trois. Coefficient de modèle de 1,0, propre aux murs de soutènement (NF P94-281, 9.2.1).";]], [#"source secondaire";], [#"Résistance d’une maçonnerie en compression";], [#"EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.";]], [#"lu en anglais";], [#"Mur comprimé, en tête, à mi-hauteur et au pied";], [#"EN 1996-1-1:2005, 6.1.2, expressions (6.2) à (6.8), et annexe G"; #linebreak();#text(size: 0.9em)[*Écart :* #"Moment supposé nul au pied, donc moitié moindre à mi-hauteur. Les charges permanentes sont aussi essayées à 1,0.";]], [#"lu en anglais";], [#"Glissement au pied d’un mur en maçonnerie";], [#"EN 1996-1-1:2005, 3.6.2, expression (3.5), tableau 3.4, et 6.2"; #linebreak();#text(size: 0.9em)[*Écart :* #"La limite 0,065 fb n’est pas contrôlée.";]], [#"lu en anglais";])
