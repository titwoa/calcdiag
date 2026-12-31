// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Semelle filante"; <s-filante>

#vous-etes-ici(<s-filante>)

#ouverture-site("filante", [#"La bande de béton qui court sous un mur porteur. Tout se compte pour 1 mètre de mur.";], [#"Semelle filante";], [#"Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; NF P94-261 pour le sol";])


#"Sous un mur porteur, la fondation est une longue bande de béton. Elle travaille en travers, jamais dans sa longueur : on en étudie donc une tranche de 1 mètre.";

#"Le mur pèse au milieu, le sol pousse sur toute la largeur. On vérifie le sol, puis les aciers en travers.";

== #"Le calcul, pas à pas";

#"Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture ; les vôtres sont dans « Note de calcul ».";

=== #"1. La pression sous la semelle";

#"Pour le sol, on prend les charges réelles, par mètre de mur, avec le poids de la semelle et de la terre posée dessus.";

#calculs-site((([#"Poids de la semelle";], [#"25 × B × h";], [#"béton armé : 25 kN/m³";#linebreak();#"B = 0,6 m ; h = 25 cm";], [#"25 × 0,60 × 0,25";], [#strong[#"= 3,8 kN/m";];]),
  ([#"Poids des terres";], [#"18 × (B − t) × h";#sub[#"t";];#", t étant l’épaisseur du mur";], [#"terres : 18 kN/m³";#linebreak();#"B = 0,6 m ; t = 20 cm";#linebreak();#"h";#sub[#"t";];#" = 29 cm";], [#"18 × 0,40 × 0,29";], [#strong[#"= 2,1 kN/m";];]),
  ([#"Pression moyenne";], [#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#" + poids) / B";], [#"N";#sub[#"G";];#" = 30 kN/m";#linebreak();#"N";#sub[#"Q";];#" = 10 kN/m";#linebreak();#"poids : 3,8 kN/m et 2,1 kN/m";], [#"(40,0 + 5,8) / 0,60";], [#strong[#"= 76,4 kPa";];]),))

=== #"2. Le sol tient-il ?";

#"La portance se déduit d’un essai fait sur place, jamais d’un tableau par nature de sol. Ici, un pressiomètre a donné la pression limite pl*, dans un limon. On la multiplie par le facteur de portance k";#sub[#"p";];#", puis on divise par une sécurité, et on ajoute le poids de la terre que le sol portait déjà.";

#calculs-site((([#"Rupture sous la semelle";], [#"k";#sub[#"p";];#" × pl*";], [#"k";#sub[#"p";];#" = 0,80, sans encastrement";#linebreak();#"pl* = 0,3 MPa";], [#"0,80 × 300";], [#strong[#"= 240 kPa";];]),
  ([#"Après sécurité (÷ 2,76)";], [#"k";#sub[#"p";];#" × pl* / 2,76, soit 1,2 × 2,3";], [#"rupture : 240 kPa";#linebreak();#"1,2 × 2,3 = 2,76 (NF P94-261)";], [#"240 / 2,76";], [#strong[#"= 87,0 kPa";];]),
  ([#"Pression admissible, avec le poids des terres";], [#"k";#sub[#"p";];#" × pl* / 2,76 + 18 × profondeur";], [#"pression après sécurité";#linebreak();#"terres : 18 × 0,54";], [#"240 / 2,76 + 9,7";], [#strong[#"= 96,7 kPa";];]),
  ([#"Sol, charges réelles (ELS)";], [#"(p − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 2,3))";], [#"p = 76,4 kPa";#linebreak();#"terres : 9,7 kPa";], [#"(76,4 − 9,7) / (1,00 × 87,0)";], [#strong[#"= 0,77";];]),))

#"k";#sub[#"p";];#" vaut 0,8 pour une argile ou un limon et 1 pour un sable, en surface. Il augmente si la semelle est enterrée dans un sol qui restera en place.";

#"La page refait la vérification avec les charges majorées et une sécurité de 1,68.";

=== #"3. La semelle s’enfonce-t-elle trop ?";

#"Un sol peut tenir sans rompre et s’enfoncer trop. Le module E";#sub[#"M";];#", mesuré par le pressiomètre, donne l’enfoncement à long terme (formule de Ménard). Le coefficient α dépend du sol : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave. La page signale plus de 10 mm. C’est un repère : ce qui casse un bâtiment, c’est surtout la différence entre deux appuis voisins.";

#astuce-exemple[#"Enfoncement calculé : ";#strong[#"6 mm";];#".";]

=== #"4. Les aciers en travers suffisent-ils ?";

#"Si la semelle est assez épaisse, la charge descend en biais du mur vers les bords. Les aciers retiennent les pieds de ces bielles. Pour le béton et l’acier, on majore les charges.";

#calculs-site((([#"Charge majorée";], [#"N";#sub[#"Ed";];#" = 1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];], [#"N";#sub[#"G";];#" = 30 kN/m";#linebreak();#"N";#sub[#"Q";];#" = 10 kN/m";#linebreak();#"ELU : 1,35 et 1,5 (EN 1990)";], [#"1,35 × 30,0 + 1,5 × 10,0 ; sous la semelle : 92,5 kPa";], [#strong[#"= 55,5 kN/m";];]),
  ([#"Semelle assez épaisse";], [#"d ≥ (B − t) / 4";], [#"d = 20 cm";#linebreak();#"B = 0,6 m ; t = 20 cm";], [#"20,0 ≥ 10,0 cm";], [#strong[#"oui";];]),
  ([#"Traction en travers";], [#"T = N";#sub[#"Ed";];#" (B − t) / (8 d)";], [#"N";#sub[#"Ed";];#" = 55,5 kN/m, soit p";#sub[#"d";];#" × B";#linebreak();#"B = 0,6 m ; t = 20 cm";#linebreak();#"d = 20 cm";], [#"92,5 × 0,60 × 0,40 / (8 × 0,20)";], [#strong[#"= 13,9 kN/m";];]),
  ([#"Aciers en travers";], [#"T / (A";#sub[#"s";];#" f";#sub[#"yd";];#")";], [#"T = 13,9 kN/m";#linebreak();#"HA 8 mm tous les 20 cm";#linebreak();#"f";#sub[#"yd";];#" = 500 MPa / 1,15";], [#"2,51 cm²/m × 435 MPa = 109,3 kN/m";], [#strong[#"= 0,13";];]),))

=== #"5. Quelle semelle faudrait-il ?";

#"La page cherche aussi l’inverse : la largeur que demanderait le sol sous la charge étudiée, puis les aciers.";

#calculs-site((([#"Largeur nécessaire pour le sol";], [#"la plus petite largeur B telle que la pression, poids compris, reste admissible ; arrondie aux 5 cm supérieurs";], [#"mêmes charges, même sol";#linebreak();#"largeur relevée = 0,6 m";], [#"0,46 m";], [#strong[#"= 0,50 m";];]),
  ([#"Section d’acier nécessaire";], [#"le plus grand de T / f";#sub[#"yd";];#" et de la section minimale, max(0,26 f";#sub[#"ctm";];#" / f";#sub[#"yk";];#" ; 0,0013) × d";], [#"T = 13,9 kN/m";#linebreak();#"f";#sub[#"ck";];#" = 25 MPa";#linebreak();#"d = 20 cm";], [#"HA 8 tous les 17,5 cm : 2,87 cm²/m";], [#strong[#"= 2,67 cm²/m";];]),))

#astuce-exemple[#"Largeur nécessaire : 0,46 m, arrondie à ";#strong[#"0,50 m";];#". Aciers en travers : 2,67 cm²/m au moins, pour 2,51 relevés.";]

=== #"6. Le verdict";

#"On garde le taux le plus élevé.";

#astuce-exemple[#"La semelle accepterait ";#strong[#"22,1 kN/m";];#" d’exploitation au lieu de 10.";]

== #"Cas particuliers";

=== #"Une charge concentrée sur le mur";

#"Une poutre ou un poteau posé sur le mur ne charge pas toute la semelle. Dans un mur en béton armé, sa charge s’étale en descendant, à 30° de la verticale de chaque côté. Dans un mur en béton sans armatures, elle s’étale moins : 1 de côté pour 3 de hauteur, soit environ 18°. Dans un mur en maçonnerie, elle s’étale aussi à 30° de la verticale, mais la page ne le compte que sur la moitié haute.";

#formule-site[#"Longueur de semelle chargée";][#"L";#sub[#"d";];#" = a + 2 H tan 30° ; sans armatures, L";#sub[#"d";];#" = a + 2 H / 3 ; en maçonnerie, L";#sub[#"d";];#" = a + H tan 30°";]

#formule-site[#"Charge ajoutée, puis total par mètre";][#"N";#sub[#"G";];#" + P";#sub[#"G";];#" / L";#sub[#"d";];#" et N";#sub[#"Q";];#" + P";#sub[#"Q";];#" / L";#sub[#"d";];]

#"a est la largeur d’appui et H la hauteur entre l’appui et la semelle. Près d’un bout de mur, la longueur est limitée à deux fois la distance au bout, pour rester centrée sous la charge. Deux charges voisines dont les zones se recouvrent s’additionnent : la page n’en traite qu’une.";

#"Le DTU 23.1 (NF P18-210, article 4.2.2.4) admet une pente de 2/3 pour un mur armé, soit 33,7° : les 30° retenus ici sont un peu plus prudents. Il donne 1/3 sans armatures. Cet article a été lu dans un résumé en ligne de l’édition de 1993, pas dans le texte officiel.";

#"Pour la maçonnerie, l’Eurocode 6 (EN 1996-1-1, article 6.1.3) étale la charge à 60° de l’horizontale pour vérifier le mur à mi-hauteur. Il ne dit rien de ce qui se passe plus bas : ne plus rien compter sous la mi-hauteur est un choix prudent de cette page, pas une règle du texte. Il a été lu dans une fiche, pas dans la norme française.";

=== #"Une semelle mince et large";

#"Si d est plus petit que (B − t) / 4, le débord plie comme une étagère. La page le calcule ainsi, à la place de l’étape 4.";

#formule-site[#"Flexion du débord";][#"M";#sub[#"Ed";];#" = p";#sub[#"d";];#" l² / 2, avec l = débord + 0,15 t";]

#formule-site[#"Effort tranchant du débord";][#"V";#sub[#"Ed";];#" / V";#sub[#"Rd,c";];#", à la distance d du mur";]

=== #"Une semelle sans acier";

#"Choisissez « Aucun, ou inconnus » : le béton résiste seul.";

#formule-site[#"Traction du béton sous le débord";][#"3 σ";#sub[#"gd";];#" (débord / 0,85 h)² ≤ f";#sub[#"ctd,pl";];]

=== #"Un mur décalé sur la semelle";

#"Le sol est plus chargé d’un côté. La page ne compte alors que la largeur utile, et le décalage ne doit pas la réduire de plus de moitié.";

#formule-site[#"Largeur utile, charge décalée";][#"1 − 2 e / B ≥ 1/2, avec e = décalage × N / (N + poids)";]

=== #"Le sol est connu autrement";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce que l’on a";], [#"Ce que vaut le verdict";],), [#"Essai au pressiomètre : une sonde gonflée dans un forage donne la pression limite pl*";], [#"Bon, si l’essai est proche et à la bonne profondeur";], [#"Pénétromètre (Panda, DPL), calé sur un pressiomètre : pl* = qd / β";], [#"Moyen : tout dépend du calage β";], [#"Pression admissible écrite dans une étude de sol";], [#"Bon, si l’étude concerne cet ouvrage";])

#"Sans aucun essai, la page ne peut pas conclure. Elle indique tout de même la valeur minimale de pl* qu’il faudrait trouver : c’est la question à poser au bureau d’études de sol.";

=== #"L’ouvrage tient depuis cinquante ans";

#"C’est un bon indice pour les charges déjà portées, pas pour une charge plus forte. Saisissez la charge déjà portée sans désordre, sous « État et passé » : la page dit de combien vous la dépassez et quel enfoncement s’ajoute.";

=== #"Un sol qui trompe";

#list([#"Un essai fait trop haut : la semelle sollicite le sol jusqu’à environ une fois et demie sa largeur.";], [#"Un remblai, une ancienne cave, un sol remué.";], [#"L’eau : une nappe qui monte ou une fuite ramollit une argile.";], [#"Une argile qui gonfle et se rétracte selon les saisons.";])

#"Sources : NF P94-261, lue dans le guide du Cerema sur les fondations superficielles (décembre 2015).";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La largeur et l’épaisseur";];#", par une fouille courte. Un ingénieur doit dire où creuser : dégarnir un mur sur une grande longueur peut le faire tomber.";], [#strong[#"La place du mur";];#" sur la semelle, surtout en limite de propriété.";], [#strong[#"La présence d’aciers en travers.";];#" Sans certitude, choisir « Aucun, ou inconnus ».";], [#strong[#"Le sol";];#", par un essai au pied de la fondation.";], [#strong[#"Les fissures en escalier";];#" du mur : elles signalent un sol qui cède.";])

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Sol";], [#"Alléger le mur ; élargir la semelle ; reprise en sous-œuvre, par petites longueurs";], [#"Béton";], [#"Alléger le mur ; épaissir la semelle";])

#"Pour étudier un élargissement, cliquez sur « Garder comme avant », puis changez la largeur. Toute reprise de fondation demande un ingénieur et une étude de sol.";


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


#donnees-site((([#"Largeur B";], [#"0,6 m";], [#"Exemple : à mesurer en fouille";]), ([#"Épaisseur";], [#"25 cm";], [#"Exemple : à mesurer en fouille";]), ([#"Épaisseur du mur";], [#"20 cm";], [#"Exemple : à mesurer dans une ouverture";]), ([#"Terre au-dessus";], [#"29 cm";], [#"Calcul : assise à 54 cm de profondeur, comme à la Combe, moins 25 cm";]), ([#"Longueur du mur";], [#"10 m";], [#"Exemple : à mesurer sur place";]), ([#"Décalage du mur, depuis le milieu";], [#"0 cm";], [#"Exemple : mur au milieu de sa semelle";]), ([#"Aciers en travers : Ø";], [#"8 mm";], [#"Exemple : à relever par un sondage";]), ([#"Aciers en travers : espacement";], [#"20 cm";], [#"Exemple : à relever par un sondage";]), ([#"Hauteur utile d";], [#"20 cm";], [#"Calcul : 25 cm, moins 4,6 cm d’enrobage et un demi-diamètre";]), ([#"Béton, fck";], [#"25 MPa";], [#"Exemple : C25/30, à confirmer par des carottes";]), ([#"Acier, fyk";], [#"500 MPa";], [#"Exemple : barres à reliefs récentes";]), ([#"Pression limite pl*";], [#"0,3 MPa";], [#"Combe : pénétromètre, q";#sub[#"d";];#" = 2,2 MPa, divisé par β = 7,5";]), ([#"Module EM";], [#"3 MPa";], [#"Combe : dix fois pl*, rapport mesuré au pressiomètre";]), ([#"Coefficient α";], [#"0,5";], [#"Limon : α = 1/2 (Ménard)";]), ([#"Aciers rouillés : Ø restant";], [#"0 mm";], [#"Exemple : acier supposé sain";]), ([#"Charge déjà portée sans désordre";], [#"0 kN/m";], [#"Exemple : passé de l’ouvrage supposé inconnu, ce qui est prudent";]), ([#"Charge permanente";], [#"30 kN/m";], [#"Exemple : mur 0,20 × 3 m × 25 = 15, et dalle nue de 15 cm sur 4 m = 15";]), ([#"Charge d’exploitation";], [#"10 kN/m";], [#"Exemple : 2,5 kN/m² sur 4 m de plancher";]), ([#"Part de longue durée ψ₂, pour l’enfoncement";], [#"0,8";], [#"EN 1990, tableau A1.1 : stockage, prudent pour un autre usage";]), ([#"Charge concentrée permanente";], [#"0 kN";], [#"Exemple : pas de poutre posée sur le mur";]), ([#"Charge concentrée d’exploitation";], [#"0 kN";], [#"Exemple : pas de poutre posée sur le mur";]), ([#"Largeur d’appui, le long du mur";], [#"20 cm";], [#"Sans effet ici : aucune charge concentrée";]), ([#"Hauteur, de l’appui à la semelle";], [#"2,5 m";], [#"Sans effet ici : aucune charge concentrée";]), ([#"Distance au bout de mur le plus proche";], [#"5 m";], [#"Sans effet ici : aucune charge concentrée";]), ([#"Surface des barres";], [#"À reliefs (crantées, nervurées)";], [#"Exemple : à voir dans le sondage";]), ([#"Aciers en travers";], [#"Relevés sur place";], [#"Exemple : aciers supposés vus dans la fouille";]), ([#"Le mur";], [#"Béton armé : diffusion à 30°";], [#"Exemple : à reconnaître au détecteur d’armatures";]), ([#"Ce que l’on sait du sol";], [#"Essai au pressiomètre";], [#"Combe : un pressiomètre dehors, pour caler le pénétromètre";]), ([#"Nature du sol";], [#"Argile ou limon";], [#"Combe : limon sous le dallage";]), ([#"Terre autour de la semelle";], [#"peut être enlevée, ou a été remuée";], [#"Choix prudent : une tranchée peut enlever la terre";]),))


#dessin-site("filante-long.svg", [#"Élévation, semelle coupée dans son débord";])


#dessin-site("filante-coupe.svg", [#"Coupe A-A, en travers du mur";])


#dessin-site("filante-sol.svg", [#"Ce que le sol peut porter";])


#calcul-site(((titre: [#"1. La pression sous la semelle";]),
  (nom: [#"Poids de la semelle";], formule: [#"25 B h";], valeurs: [#"25 × 0,60 × 0,25";], resultat: [#"3,8 kN/m";]),
  (nom: [#"Poids des terres";], formule: [#"18 (B − t) h";#sub[#"t";];], valeurs: [#"18 × 0,40 × 0,29";], resultat: [#"2,1 kN/m";]),
  (nom: [#"Pression moyenne";], formule: [#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#" + poids) / B";], valeurs: [#"(40,0 + 5,8) / 0,60";], resultat: [#"76,4 kPa";]),
  (titre: [#"2. Le sol : de l’essai à la pression admissible";]),
  (nom: [#"Facteur de portance (tableau 11)";], formule: [#"k";#sub[#"p";];#" = k";#sub[#"p0";];#" + (a + b D";#sub[#"e";];#"/B) (1 − e";#super[#"−c D";#sub[#"e";];#"/B";];#")";], valeurs: [#"D";#sub[#"e";];#" / B = 0,00";], resultat: [#"0,80";]),
  (nom: [#"Pression de rupture";], formule: [#"q";#sub[#"net";];#" = k";#sub[#"p";];#" p";#sub[#"l";];#"*";], valeurs: [#"0,80 × 300";], resultat: [#"240 kPa";]),
  (nom: [#"Poids des terres à côté de la semelle";], formule: [#"q";#sub[#"0";];#" = 18 D";], valeurs: [#"18 × 0,54";], resultat: [#"9,7 kPa";]),
  (nom: [#"Sol, charges réelles (ELS)";], formule: [#"(p − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 2,3))";], valeurs: [#"(76,4 − 9,7) / (1,00 × 87,0)";], resultat: [#"0,77";]),
  (nom: [#"Sol, charges majorées (ELU)";], formule: [#"(p";#sub[#"u";];#" − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 1,4))";], valeurs: [#"(105,6 − 9,7) / (1,00 × 142,9)";], resultat: [#"0,67";]),
  (nom: [#"Enfoncement (Ménard, annexe H)";], formule: [#"s = α λ";#sub[#"c";];#" B q / (9 E";#sub[#"M";];#") + 2 B";#sub[#"0";];#" q (λ";#sub[#"d";];#" B / B";#sub[#"0";];#")";#super[#"α";];#" / (9 E";#sub[#"M";];#")";], valeurs: [#"q = 73,1 − 9,7 kPa ; E";#sub[#"M";];#" = 3,0 MPa ; α = 0,50";], resultat: [#"5,5 mm";]),
  (titre: [#"3. Le béton de la semelle";]),
  (nom: [#"Charge majorée";], formule: [#"N";#sub[#"Ed";];#" = 1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];], valeurs: [#"1,35 × 30,0 + 1,5 × 10,0 ; sous la semelle : 92,5 kPa";], resultat: [#"55,5 kN/m";]),
  (nom: [#"Semelle assez épaisse";], formule: [#"d ≥ (B − t) / 4";], valeurs: [#"20,0 ≥ 10,0 cm";], resultat: [#"oui";]),
  (nom: [#"Traction en travers";], formule: [#"T = p";#sub[#"d";];#" B (B − t) / (8 d)";], valeurs: [#"92,5 × 0,60 × 0,40 / (8 × 0,20)";], resultat: [#"13,9 kN/m";]),
  (nom: [#"Aciers en travers";], formule: [#"T / (A";#sub[#"s";];#" f";#sub[#"yd";];#")";], valeurs: [#"2,51 cm²/m × 435 MPa = 109,3 kN/m";], resultat: [#"0,13";]),
  (titre: [#"4. Le dimensionnement";]),
  (nom: [#"Largeur nécessaire pour le sol";], formule: [#"p − q";#sub[#"0";];#" ≤ i";#sub[#"e";];#" q";#sub[#"net";];#" / 2,76, ou p ≤ pression admissible";], valeurs: [#"0,46 m";], resultat: [#"0,50 m";]),
  (nom: [#"Section minimale";], formule: [#"max(0,26 f";#sub[#"ctm";];#" / f";#sub[#"yk";];#" ; 0,0013) d (9.2.1.1)";], valeurs: [#"d = 20,0 cm";], resultat: [#"2,67 cm²/m";]),
  (nom: [#"Section d’acier nécessaire";], formule: [#"max(T / f";#sub[#"yd";];#" ; minimum)";], valeurs: [#"HA 8 tous les 17,5 cm : 2,87 cm²/m";], resultat: [#"2,67 cm²/m";]),))


#verifs-site((([#"Portance du sol, charges réelles";], [#"ELS, NF P94-261";], [#"66,7 pour 87 kPa";], 0.7668), ([#"Portance du sol, charges majorées";], [#"ELU, NF P94-261";], [#"95,9 pour 143 kPa";], 0.6714), ([#"Aciers en travers";], [#"méthode des bielles";], [#"13,9 pour 109 kN/m";], 0.1270),))

== #"Ce que cette page ne vérifie pas";

#list([#"Le mur lui-même, et la rotation d’une semelle décalée.";], [#"La résistance du mur sous une charge concentrée, et ses armatures horizontales.";], [#"Une ouverture dans le mur, qui concentre la charge de chaque côté.";], [#"La différence d’enfoncement le long du mur, plusieurs couches de sol, une pente voisine.";], [#"La nappe d’eau, le gel et le retrait-gonflement des argiles.";])

#"Hypothèses : béton à 25 kN/m³, terres à 18 kN/m³ ; coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; pression uniforme sur la largeur utile.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 438 résultats sont comparés à ceux des programmes du guide et à un calcul refait à part. L’écart le plus grand est de 0,00 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Comment connaître la charge du mur ?";

#"L’onglet Descente de charges la calcule, à partir du plancher à poutrelles et de la hauteur du mur, puis la reporte ici.";

=== #"La fondation est en pierres ou en gros béton. La page convient-elle ?";

#"Pour le sol, oui : la pression se calcule de la même façon. Pour le reste, non : la règle du béton sans acier ne vaut pas pour des pierres.";

=== #"Que se passe-t-il sous la semelle ?";

#"Le sol se comprime d’abord : la semelle s’enfonce un peu. Si l’on charge trop, un coin de terre se forme dessous, pousse sur les côtés et soulève le sol voisin : c’est la rupture. La terre posée autour de la semelle s’oppose à ce soulèvement. Voilà pourquoi creuser une tranchée au pied d’une fondation est dangereux.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Charge concentrée étalée dans un mur";], [#"EN 1996-1-1:2005, 6.1.3 (maçonnerie) ; DTU 23.1, 4.2.2.4 (béton sans armatures)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’EN 1996-1-1 a été lue en anglais ; le DTU 23.1 dans un résumé de l’édition de 1993.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Maçonnerie : la diffusion s’arrête à mi-hauteur du mur ; en dessous, le site ne compte rien de plus.";]], [#"source secondaire";], [#"Flexion : sections planes, diagramme rectangulaire du béton";], [#"EN 1992-1-1:2004, 3.1.7 (3) et 6.1";], [#"lu en anglais";], [#"Effort tranchant, béton sans cadres";], [#"EN 1992-1-1:2004, 6.2.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"vmin : valeur conseillée, gardée par l’annexe française pour les poutres, d’après un guide du Sétra. Pour une dalle qui répartit la charge en travers, l’annexe donne 0,34 √fck / γc, plus élevée. Le site ne l’applique pas : c’est prudent.";]], [#"lu en anglais";], [#"Armatures minimales et espacements";], [#"EN 1992-1-1:2004, 9.2.1.1, 9.2.2 et 9.5.2";], [#"lu en anglais";], [#"Semelle armée : méthode des bielles";], [#"Pratique française, reprise du DTU 13.12"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’EN 1992-1-1, 9.8.2.2, demande un équilibre du même type, mais n’écrit pas cette formule. Le DTU 13.12 n’a pas été lu.";]], [#"source secondaire";], [#"Semelle sans armatures";], [#"EN 1992-1-1:2004, 12.9.3, expression (12.13)";], [#"lu en anglais";], [#"Portance d’une semelle, méthode du pressiomètre";], [#"NF P94-261"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema de décembre 2015, qui en détaille la méthode.";]], [#"source secondaire";], [#"Semelle décalée sous un mur";], [#"NF P94-261, tableau 9 et article 9.5"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";]], [#"source secondaire";])
