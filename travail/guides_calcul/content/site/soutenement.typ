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

#calculs-site((([#"Coefficient de poussée (Rankine)";], [#"terrain plat : K";#sub[#"a";];#" = (1 − sin φ) / (1 + sin φ)";], [#"φ = 30 °";#linebreak();#"terrain plat : β = 0 °";], [#"φ = 30,0° ; β = 0,0°";], [#strong[#"= 0,333";];]),
  ([#"Poussée des terres";], [#"P = K";#sub[#"a";];#" γ h² / 2 + K";#sub[#"a";];#" q h";], [#"K";#sub[#"a";];#" = 0,333";#linebreak();#"γ = 19 kN/m³";#linebreak();#"h = 2,2 m";#linebreak();#"charge sur les terres q = 2,5 kN/m²";], [#"0,333 × 19,0 × 2,20² / 2";], [#strong[#"= 15,3 kN/m";];]),
  ([#"Poussée due à la charge";], [#"K";#sub[#"a";];#" q h";], [#"mêmes données";#linebreak();#"q = 2,5 kN/m²";], [#"0,333 × 2,5 × 2,20";], [#strong[#"= 1,8 kN/m";];]),))

#"Avec un mur deux fois plus haut, la poussée est quatre fois plus forte.";

#astuce-exemple[#"Mur en pierre de 2,20 m : ";#strong[#"17,2 kN par mètre";];#", charge comprise.";]

=== #"2. Le glissement";

#calculs-site((([#"Glissement";], [#"H";#sub[#"d";];#" ≤ V";#sub[#"d";];#" tan δ / (1,1 × 0,9)";], [#"mur en pierre";#linebreak();#"H";#sub[#"d";];#" = 23,4 kN/m ; V";#sub[#"d";];#" = 50,8 kN/m";#linebreak();#"δ = 30 °";], [#"23,4 / (50,8 × 0,577 / 0,99)";], [#strong[#"= 0,79";];]),
  ([#"Glissement";], [], [#"mur en béton armé";#linebreak();#"H";#sub[#"d";];#" = 23,4 kN/m ; V";#sub[#"d";];#" = 59,6 kN/m";#linebreak();#"δ = 30 °";], [#"23,4 / (59,6 × 0,577 / 0,99)";], [#strong[#"= 0,67";];]),))

#"Le poids est compté sans majoration : ici, il aide. La terre devant le mur n’est pas comptée, car on peut la creuser un jour.";

=== #"3. La bascule";

#"La poussée décale la charge vers l’avant de la base. La page vérifie que cette charge reste assez loin du bord.";

#calculs-site((([#"Charges majorées";], [#"1 − 2 e / B ≥ 1/15";], [#"mur en pierre";#linebreak();#"B = 1,5 m";#linebreak();#"moments autour de l’avant de la base";], [#"|0,750 − (47,9 − 18,2) / 50,8| = 0,165 m";], [#strong[#"= 0,24";];]),
  ([#"Charges majorées";], [], [#"mur en béton armé";#linebreak();#"B = patin + voile + talon";#linebreak();#"0,3 m + 25 cm + 1 m";], [#"|0,775 − (52,0 − 18,2) / 59,6| = 0,209 m";], [#strong[#"= 0,29";];]),
  ([#"Charge complète";], [#"1 − 2 e / B ≥ 1/2";], [#"mur en pierre";#linebreak();#"B = 1,5 m";#linebreak();#"charges réelles";], [#"|0,750 − (47,9 − 13,3) / 50,8| = 0,068 m";], [#strong[#"= 0,18";];]),
  ([#"Charge complète";], [], [#"mur en béton armé";#linebreak();#"charges réelles";], [#"|0,775 − (52,0 − 13,3) / 59,6| = 0,126 m";], [#strong[#"= 0,32";];]),))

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

#list([#strong[#"L’épaisseur";];#", en tête et au pied, par un trou à travers le mur : c’est elle qui décide.";], [#strong[#"La profondeur et la largeur de la base";];#", par une fouille courte, jamais sur toute la longueur.";], [#strong[#"Les trous d’évacuation";];#" : coulent-ils après la pluie ? Des traces d’eau sur le mur montrent un drain bouché.";], [#strong[#"L’aplomb";];#", mesuré à plusieurs dates : un mur qui bouge encore est une urgence. Voir plus bas les repères.";], [#strong[#"Les aciers";];#", au radar, du côté des terres : ils ne se voient pas de l’autre face si le mur est épais.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Le mur penche : quand s’inquiéter ?";

#"Un mur qui retient des terres bouge toujours un peu : c’est ce petit mouvement qui réduit la poussée à la valeur calculée ici. Il se fait surtout au début, puis il s’arrête. Ce qui inquiète est un mur qui penche trop, ou qui continue.";

=== #"Mesurer l’inclinaison";

#enum([#"Posez une règle en tête du mur, qui dépasse du côté libre, et pendez-y un fil à plomb.";], [#"Mesurez la distance du fil au mur, en haut puis en bas, et la hauteur H entre les deux points. W est la distance du bas moins celle du haut : si W est positif, la tête surplombe le pied.";], [#"Recommencez tous les 2 ou 3 mètres, et dans une partie saine du même mur.";])

#strong[#"Ne pas confondre avec le fruit.";];#" Beaucoup de murs en pierre ont été bâtis penchés vers les terres. Un tel mur peut avoir basculé sans que sa tête surplombe le pied. Comparez-le à sa partie saine : c’est l’écart entre les deux qui compte.";

=== #"Les repères";

#tableau(colonnes: (1fr, 1fr, 1fr, 1fr, 1fr), entete: ([#"Déplacement en tête, vers le vide";], [#"Pour 2 m";], [#"Pour 3 m";], [#"Pour 4 m";], [#"Lecture";],), [#"Jusqu’à H / 500";], [#"4 mm";], [#"6 mm";], [#"8 mm";], [#"Mouvement normal, terres bien tassées";], [#"Jusqu’à H / 200";], [#"10 mm";], [#"15 mm";], [#"20 mm";], [#"Encore normal, terres lâches";], [#"Plus de H / 100";], [#"20 mm";], [#"30 mm";], [#"40 mm";], [#"Stabilité peut-être menacée : travaux urgents";])

#"Les deux premières lignes viennent de l’Eurocode 7 : c’est le mouvement qui met la poussée en jeu, quand le mur tourne autour de son pied. La dernière est le seuil du Cerema pour les murs de routes, en maçonnerie comme en béton armé. Entre les deux, ou si rien n’explique l’inclinaison, le Cerema demande déjà un entretien urgent. Ce sont des repères de visite, pas des limites de calcul.";

=== #"Ce qui aggrave, même sous H / 100";

#list([#strong[#"Le mouvement continue.";];#" C’est le signe le plus grave, quelle que soit l’inclinaison.";], [#strong[#"Une longue fissure dans le terrain, derrière le mur";];#", parallèle à lui, surtout si un bord est plus bas que l’autre.";], [#strong[#"Un ventre";];#", des joints vidés, des pierres tombées, ou une fracture horizontale dont les bords sont décalés.";], [#strong[#"Un mur mouillé";];#", dont les trous d’évacuation ne coulent pas.";], [#strong[#"Le pied qui se dérobe";];#" : terrain affaissé ou creusé par l’eau.";], [#strong[#"Un mur qui penche vers les terres";];#" alors qu’il a été bâti droit : le terrain glisse peut-être avec le mur entier. Le Cerema le classe toujours en travaux de réparation, urgents si le terrain est fissuré ou gonflé.";])

=== #"Savoir si le mur bouge encore";

#"Posez des repères fixes en tête et au pied, et une jauge sur chaque fissure. Mesurez toujours aux mêmes points, en notant la date, la température et la pluie récente. Suivez le mur sur une année au moins : il bouge aussi avec les saisons.";

#"Un suivi ne protège personne. Un mur en béton armé peut rompre d’un coup, sans que la mesure prévienne. Si la stabilité est en doute, éloignez d’abord les personnes et les charges.";

=== #"Dans le calcul";

#"La page ne prend pas de mur penché, et l’effet direct est faible : à H / 100, le poids d’un mur de 2 m se décale de 1 cm environ. L’inclinaison est surtout un symptôme. Choisissez « Bombé, penché, fissuré ou déplacé », puis cherchez la cause : essayez de l’eau derrière le mur, une base moins large, un sol moins bon.";

== #"Les investigations complémentaires";

#"Chaque essai doit répondre à une question. S’il ne peut pas changer le conseil, il est inutile. Commencez par ce qui ne coûte rien : regarder après la pluie, mesurer l’aplomb, chercher les plans.";

#"Sur un mur qui bouge, pas de fouille ni de perçage sans l’avis d’un ingénieur : creuser au pied retire un appui.";

=== #"Sur place";

#tableau(colonnes: (1fr, 1fr, 1fr), entete: ([#"Essai";], [#"Ce qu’il donne";], [#"Case de la page";],), [#strong[#"Fil à plomb, relevé de géomètre";];], [#"Inclinaison, ventre, mouvement entre deux dates";], [#"État du mur";], [#strong[#"Jauge de fissure";];], [#"L’ouverture, et si elle évolue";], [#"État du mur";], [#strong[#"Carottage à travers le mur";];], [#"Épaisseur, vides, état du mortier ; des échantillons pour le laboratoire";], [#"Épaisseur en tête, largeur à la base";], [#strong[#"Fouille étroite au pied";];#", perpendiculaire au mur";], [#"Profondeur et largeur de la base, patin, sol au contact";], [#"Largeur à la base, patin, terre devant le mur";], [#strong[#"Radar, détecteur d’aciers";];], [#"Aciers et épaisseur du voile. Mesure depuis la face libre : dans un voile épais ou très armé, les aciers côté terres peuvent échapper";], [#"Aciers, épaisseur du voile";], [#strong[#"Ouverture locale du béton";];], [#"Diamètre réel, rouille : cale le radar";], [#"Aciers";], [#strong[#"Piézomètre";];#" : tube crépiné dans le terrain, derrière le mur";], [#"Le niveau de l’eau, à suivre sur plusieurs saisons";], [#"Eau derrière le mur";], [#strong[#"Pénétromètre, pressiomètre";];], [#"Résistance du sol sous la base";], [#"Sol sous la base";], [#strong[#"Inclinomètre";];#" : tube vertical dans le terrain";], [#"La profondeur à laquelle le terrain glisse";], [#"Aucune : la page ne calcule pas ce glissement";])

=== #"Au laboratoire";

#tableau(colonnes: (1fr, 1fr, 1fr), entete: ([#"Prélèvement";], [#"Essai";], [#"Ce qu’il donne";],), [#strong[#"Terres";];#" derrière le mur, sol sous la base";], [#"Identification : grains, argile, teneur en eau";], [#"La nature du sol ; s’il draine ou s’il gonfle";], [#strong[#"Terres";];#", échantillon intact";], [#"Cisaillement à la boîte, ou essai triaxial";], [#"L’angle de frottement φ et la cohésion : la donnée qui pèse le plus sur la poussée";], [#strong[#"Pierres ou briques";];], [#"Écrasement";], [#"La résistance f";#sub[#"b";];], [#strong[#"Mortier";];], [#"Analyse chimique, microscope";], [#"Le liant, son dosage, son altération, les sels";], [#strong[#"Béton";];], [#"Écrasement, carbonatation, chlorures";], [#"La résistance f";#sub[#"ck";];#" ; le risque de rouille";], [#strong[#"Acier";];], [#"Traction";], [#"La limite f";#sub[#"yk";];], [#strong[#"Eau";];#" du terrain";], [#"Analyse chimique";], [#"Si elle attaque le mortier, le béton ou l’acier";])

#"Les terres d’un remblai sans cohésion se prélèvent rarement intactes. L’angle φ est alors estimé par un géotechnicien, d’après l’identification et les essais sur place.";

=== #"Combiner selon ce que l’on voit";

#"Un essai seul prouve rarement une cause. Chaque ligne réunit ceux qui, ensemble, permettent de trancher.";

#tableau(colonnes: (1fr, 1fr, 1fr, 1fr), entete: ([#"Ce que l’on voit";], [#"Causes à départager";], [#"Investigations à combiner";], [#"Ce qu’on en déduit";],), [#strong[#"Mur qui penche vers le vide";];], [#"Poussée trop forte, eau ; sol qui cède sous l’avant de la base ; pied creusé";], [#"Suivi de l’aplomb ; niveau d’eau ; fouille au pied ; pénétromètre ou pressiomètre ; φ des terres";], [#"Eau haute : drainer d’abord. Eau absente et sol faible : la base est en cause. Ni l’un ni l’autre : mur trop mince, ou charge trop proche";], [#strong[#"Ventre, joints ouverts";];], [#"Eau ; mortier disparu ; mur fait de deux parements décollés";], [#"Observation après la pluie ; carottage à travers le mur ; analyse du mortier";], [#"Vide au milieu : les deux parements ne travaillent plus ensemble, et l’épaisseur calculée est fausse";], [#strong[#"Mur déplacé vers l’avant";];#", sans pencher";], [#"Glissement sur la base ; glissement du terrain entier";], [#"Relevé de géomètre, mur et terrain ; fouille ; niveau d’eau ; inclinomètre devant ou derrière le mur";], [#"Le terrain bouge sous la base : le mur n’est pas seul en cause, une étude de sol s’impose";], [#strong[#"Fissure verticale ou en biais";];#", plus ouverte en haut ou en bas";], [#"Base qui s’enfonce plus d’un côté ; pied creusé par l’eau";], [#"Jauge ; relevé de niveau de la tête ; fouille aux deux bouts ; pénétromètre";], [#"Un écart de sol ou de profondeur entre les deux fouilles désigne la base";], [#strong[#"Mur mouillé, traces blanches, végétation";];], [#"Drain absent ou bouché ; fuite d’une canalisation";], [#"Test des trous d’évacuation ; recherche de fuite ; piézomètre ; analyse de l’eau";], [#"L’eau suit la pluie : drain. Elle coule par temps sec : canalisation ou nappe";], [#strong[#"Béton armé : voile courbé vers le vide, ou rouille";];#". La fissure du pied s’ouvre côté terres : elle ne se voit pas";], [#"Aciers trop faibles ou rouillés côté terres ; poussée trop forte";], [#"Radar et ouverture locale ; carbonatation, chlorures ; carotte ; niveau d’eau";], [#"Acier restant à saisir dans la page. Pour voir les aciers tendus, il faut ouvrir côté terres : déblai par petites longueurs, conduit par un ingénieur";], [#strong[#"Terrain fissuré ou affaissé derrière le mur";];], [#"Mur qui avance ; terres emportées par l’eau ; glissement du terrain entier";], [#"Relevé de géomètre ; état des trous d’évacuation et des canalisations ; inclinomètre ; sondages";], [#"Boue à la sortie des trous : l’eau emporte les terres. Mouvement en profondeur : glissement du terrain";])

#"Relevez au moins trois coupes : au plus haut, là où le mur a bougé, et dans une partie saine. La comparaison apprend souvent plus qu’un essai de plus.";

== #"Que faire si la limite est dépassée ?";

#"Éloigner tout de suite les charges de la tête du mur. Ne pas creuser au pied.";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"L’eau";], [#"Déboucher ou percer des évacuations ; drain derrière le mur";], [#"Glissement ou bascule";], [#"Remplacer des terres par un remblai plus léger ; baisser le terrain ; contreforts ; tirants";], [#"Portance du sol";], [#"Élargir la base ; reprise en sous-œuvre, par petites longueurs";], [#"Joint du mur en pierre";], [#"Rejointoyer ; épaissir le mur ; tirants";], [#"Voile, talon ou patin";], [#"Contreforts ; tirants ; nouveau mur devant l’ancien";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Mur poids en pierre";


#donnees-site((([#"Charge sur les terres";], [#"2,5 kN/m²";], [#"Exemple : piétons ou jardin";]), ([#"Part de longue durée ψ₂";], [#"0,3";], [#"EN 1990, tableau A1.1 : même valeur que pour l’habitation ou les bureaux";]), ([#"Hauteur, du dessous de la base à la tête";], [#"2,2 m";], [#"Exemple : à mesurer par une fouille au pied";]), ([#"Épaisseur en tête";], [#"60 cm";], [#"Exemple : à mesurer en tête";]), ([#"Largeur à la base";], [#"1,5 m";], [#"Exemple : à mesurer par une fouille au pied";]), ([#"Angle de frottement des terres φ";], [#"30 °";], [#"Exemple : à remplacer par la valeur de l’étude de sol";]), ([#"Poids des terres";], [#"19 kN/m³";], [#"Exemple : ordre de grandeur d’un remblai ; à remplacer par l’étude de sol";]), ([#"Pente du terrain au-dessus";], [#"0 °";], [#"Exemple : terrain plat";]), ([#"Hauteur de terre devant le mur";], [#"0,4 m";], [#"Exemple : la seule terre qui restera toujours devant le mur";]), ([#"Eau derrière le mur, au-dessus de la base";], [#"0 m";], [#"Exemple : mur drainé ; à vérifier sur place, l’eau change tout";]), ([#"Poids de la maçonnerie";], [#"22 kN/m³";], [#"Exemple : ordre de grandeur d’une maçonnerie de pierre";]), ([#"Résistance des pierres fb";], [#"20 MPa";], [#"Exemple : à remplacer par un essai sur les pierres";]), ([#"Résistance du mortier fm";], [#"1 MPa";], [#"Exemple : mortier faible, plus bas que les mortiers anciens mesurés (1,4 à 2,9 MPa)";]), ([#"Coefficient de sécurité γM";], [#"3";], [#"EN 1996-1-1, 2.4.3 : la valeur la plus prudente pour des blocs ordinaires";]), ([#"Adhérence du mortier fvk0";], [#"0,1 MPa";], [#"EN 1996-1-1, 3.6.2 : pierres taillées et mortier faible";]), ([#"Frottement du sol sous la base";], [#"30 °";], [#"Calcul : égal à φ, pour une base coulée en place";]), ([#"Pression limite pl*";], [#"0,6 MPa";], [#"Exemple : à remplacer par un essai";]), ([#"Face inclinée";], [#"Devant ; l’arrière est vertical";], [#"Exemple : à relever au fil à plomb";]), ([#"État du mur";], [#"Droit, sans ventre ni fissure ouverte";], [#"Exemple : à constater sur place";]), ([#"Maçonnerie";], [#"Pierres de taille";], [#"Exemple : à constater sur place";]), ([#"Ce que l’on sait du sol";], [#"Essai au pressiomètre";], [#"Exemple : sol supposé connu par un pressiomètre";]), ([#"Nature du sol";], [#"Argile ou limon";], [#"Exemple : à remplacer par l’étude de sol";]), ([#"Terre autour de la semelle";], [#"peut être enlevée, ou a été remuée";], [#"Choix prudent : une tranchée peut enlever la terre";]),))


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


#donnees-site((([#"Épaisseur du voile";], [#"25 cm";], [#"Exemple : à mesurer en tête ou par un percement";]), ([#"Épaisseur de la semelle";], [#"30 cm";], [#"Exemple : à mesurer par une fouille";]), ([#"Patin, devant le voile";], [#"0,3 m";], [#"Exemple : à mesurer par une fouille";]), ([#"Talon, sous les terres";], [#"1 m";], [#"Exemple : à trouver par un sondage derrière le mur";]), ([#"Béton fck";], [#"25 MPa";], [#"Exemple : C25/30, à confirmer par des carottes";]), ([#"Acier fyk";], [#"500 MPa";], [#"Exemple : barres à reliefs récentes";]), ([#"Du parement à l’axe des barres";], [#"5 cm";], [#"Calcul : 4,4 cm d’enrobage et un demi-diamètre de 6 mm";]), ([#"Voile, face aux terres : Ø";], [#"12 mm";], [#"Exemple : plan, ou sondage côté terres";]), ([#"Voile : tous les";], [#"15 cm";], [#"Exemple : plan, ou sondage côté terres";]), ([#"Talon, dessus : Ø";], [#"12 mm";], [#"Exemple : plan, ou sondage sur la semelle";]), ([#"Talon : tous les";], [#"15 cm";], [#"Exemple : plan, ou sondage sur la semelle";]), ([#"Patin, dessous : Ø";], [#"12 mm";], [#"Exemple : plan ; ces barres sont sous la semelle";]), ([#"Patin : tous les";], [#"15 cm";], [#"Exemple : plan ; ces barres sont sous la semelle";]), ([#"Surface des barres";], [#"À reliefs (crantées, nervurées)";], [#"Exemple : à voir dans un sondage";]),))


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

#list([#"Le glissement général du terrain avec le mur, surtout sur une pente ou un sol mou.";], [#"Les charges concentrées, les véhicules, les bâtiments voisins et les chocs.";], [#"Les terres gonflantes, tassées à l’engin ou gelées, qui poussent plus fort.";], [#"L’eau qui circule sous le mur, et le ravinement au pied.";], [#"Le tassement du mur, et l’effet d’un mur déjà penché : la page donne des repères, pas un calcul.";], [#"L’ancrage des barres, l’ouverture des fissures et la rouille du béton armé.";], [#"Les murs ancrés, cloués, à contreforts, en gabions, et les parois enterrées.";], [#"Le mur encastré dans un plancher ou tenu en tête, comme un mur de cave : il est poussé plus fort.";], [#"Le séisme.";])

#"Hypothèses : terres sans cohésion ; mur libre de bouger un peu, ce qui suffit à réduire la poussée ; poussée de Rankine sur le plan vertical à l’arrière de la base, sans frottement contre le mur ; eau immobile, au même niveau que la base devant le mur ; pression de l’eau sous la base qui diminue de l’arrière vers l’avant ; semelle rigide ; mur long, étudié par mètre.";

#"Sources : poussée, théorie classique de Rankine. Base du mur : règles de la NF P94-281 et de la NF P94-261, lues dans les guides du Cerema de mai 2017 et décembre 2015. La NF EN 1997-1 n’a pas été lue. Ces limites sont propres aux murs de soutènement : celles d’une semelle de bâtiment sont plus sévères. Pierre et béton armé : EN 1996-1-1 et EN 1992-1-1, lues en anglais avec leurs valeurs conseillées. Annexes nationales non lues.";

#"Inclinaison et désordres : ";#link("https://piles.cerema.fr/IMG/pdf/iqoa_catalogue_desordres_et_pv_de_visite_murs_poids_maconnerie_types1et2_avril2018_cle74acf4.pdf")[#"catalogue IQOA des murs poids en maçonnerie";];#", Cerema, 2018 (défauts 4110 et 4111) ; ";#link("https://piles.cerema.fr/IMG/pdf/cerema_guide_methodologique_analyse_des_risques_appliquee_aux_murs_en_beton_arme_sur_semelle_juin_2018__cle0f57ea.pdf")[#"analyse des risques des murs en béton armé sur semelle";];#", Cerema, 2018 (5.2.1, tableaux 15 et 16). Mouvement normal : NF EN 1997-1, tableau C.1, lu dans le guide du Cerema de 2017. Essais sur la maçonnerie : ";#link("https://piles.cerema.fr/IMG/pdf/rroa_2022_analyse_risques_murs_de_soutenement_en_maconnerie_methodologie_cle7c9954.pdf")[#"présentation du Cerema";];#" du 14 avril 2022. Ces documents visent les murs de routes. La comparaison à une partie saine, la durée du suivi, le nombre de coupes et le tableau qui combine les essais sont des avis de métier, pas des règles ; ils ne sont pas encore relus par un ingénieur.";

== #"Comment ce calcul est contrôlé";

#"2 798 résultats sont comparés à un second programme, qui découpe les terres, l’eau et le mur en tranches fines au lieu d’employer des formules. L’écart le plus grand est de 0,22 %. Le poids, la poussée, la réduction d’inclinaison et le glissement sont aussi comparés aux exemples 2 et 4 du guide du Cerema. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Mon mur tient depuis cent ans : pourquoi le calcul dit-il non ?";

#"Trois raisons courantes : les terres ont un peu d’adhérence, que le calcul ignore ; la terre devant le mur l’aide ; il n’a jamais connu le cas défavorable, par exemple une nappe haute. Il tient, mais avec moins de marge qu’un mur neuf.";

=== #"À quoi sert le talon ?";

#"Les terres posées dessus pèsent sur la semelle et empêchent le mur de glisser et de basculer. Un talon plus long coûte moins cher qu’un voile plus épais.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Flexion : sections planes, diagramme rectangulaire du béton";], [#"EN 1992-1-1:2004, 3.1.7 (3) et 6.1";], [#"lu en anglais";], [#"Effort tranchant, béton sans cadres";], [#"EN 1992-1-1:2004, 6.2.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"vmin : valeur conseillée, gardée par l’annexe française pour les poutres, d’après un guide du Sétra. Pour une dalle qui répartit la charge en travers, l’annexe donne 0,34 √fck / γc, plus élevée. Le site ne l’applique pas : c’est prudent.";]], [#"lu en anglais";], [#"Poussée des terres et de l’eau sur un mur";], [#"Théorie de Rankine, terres sans cohésion"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"NF P94-281 lue dans le guide du Cerema de mai 2017, qui admet Rankine pour les formes simples. NF EN 1997-1 non lue.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Frottement des terres contre le mur non compté : c’est prudent. Terre devant le mur non comptée.";]], [#"statique ou choix du site";], [#"Glissement d’un mur sur le sol";], [#"NF P94-281, article 9.3.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Adhérence du sol et butée devant la base non comptées.";]], [#"source secondaire";], [#"Charge décalée : limites sous un mur de soutènement";], [#"NF P94-281, formules 9.2.2 et 12.3.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";]], [#"source secondaire";], [#"Portance sous une charge décalée et inclinée";], [#"NF P94-261, annexe D, tableaux 15 et 16"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Sol compté comme frottant : c’est le cas le plus sévère des trois. Coefficient de modèle de 1,0, propre aux murs de soutènement (NF P94-281, 9.2.1).";]], [#"source secondaire";], [#"Résistance d’une maçonnerie en compression";], [#"EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.";]], [#"lu en anglais";], [#"Mur comprimé, en tête, à mi-hauteur et au pied";], [#"EN 1996-1-1:2005, 6.1.2, expressions (6.2) à (6.8), et annexe G"; #linebreak();#text(size: 0.9em)[*Écart :* #"Moment supposé nul au pied, donc moitié moindre à mi-hauteur. Les charges permanentes sont aussi essayées à 1,0.";]], [#"lu en anglais";], [#"Glissement au pied d’un mur en maçonnerie";], [#"EN 1996-1-1:2005, 3.6.2, expression (3.5), tableau 3.4, et 6.2"; #linebreak();#text(size: 0.9em)[*Écart :* #"La limite 0,065 fb n’est pas contrôlée.";]], [#"lu en anglais";])
