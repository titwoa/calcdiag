// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Assemblages d’acier, boulons et soudures"; <s-assemblage>

#vous-etes-ici(<s-assemblage>)

#ouverture-site("assemblage", [#"Des plats boulonnés qu’on tire, l’attache d’une poutre par un plat soudé, un cordon de soudure : qu’est-ce qui lâche en premier ?";], [#"Assemblages d’acier, boulons et soudures";], [#"Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-8 et EN 1993-1-1) ; guide SCI-BCSA P358";])


#"Un assemblage peut céder de plusieurs façons : les boulons se coupent, les trous s’ovalisent, le plat se déchire, un morceau s’arrache. La plus faible décide. La page les essaie toutes.";

== #"Le calcul, pas à pas";

=== #"1. Des plats qu’on tire";

#calculs-site((([#"Résistance d’un boulon coupé";], [#"F";#sub[#"v,Rd";];#" = α";#sub[#"v";];#" f";#sub[#"ub";];#" A";#sub[#"s";];#" / 1,25";], [#"M16 : A";#sub[#"s";];#" = 157 mm²";#linebreak();#"classe 8.8 : f";#sub[#"ub";];#" = 800 MPa, α";#sub[#"v";];#" = 0,6";], [#"0,6 × 800 × 157 / 1,25";], [#strong[#"= 60,3 kN";];]),
  ([#"Pression dans les trous";], [#"F";#sub[#"b,Rd";];#" = k";#sub[#"1";];#" α";#sub[#"b";];#" f";#sub[#"u";];#" d t / 1,25";], [#"N = 1,35 × 30 kN + 1,5 × 40 kN";#linebreak();#"3 boulons ; t = 10 mm";#linebreak();#"e";#sub[#"1";];#" = 45 mm ; p";#sub[#"1";];#" = 70 mm";], [#"100,5 / 3 / 96,0";], [#strong[#"= 0,35";];]),))

#astuce-exemple[#"Trois boulons M16 de classe 8.8, 100 kN environ : boulon à 0,56, trou à 0,35, plat au droit des trous à ";#strong[#"0,47";];#".";]

=== #"2. Le bout d’une poutre";

#"Un plat est soudé sur la pièce qui porte. L’âme de la poutre y est boulonnée. L’effort est décalé de la soudure : les boulons ne portent pas tous autant.";

#calculs-site((([#"Boulon le plus chargé";], [#"F = √(F";#sub[#"x";];#"² + (V / n + F";#sub[#"z";];#")²)";], [#"V = 100,5 kN";#linebreak();#"décalage z = 60 mm";#linebreak();#"3 boulons, écart = 70 mm";], [#"√(43,1² + 33,5²)";], [#strong[#"= 54,6 kN";];]),
  ([#"Pression dans les trous";], [#"√((F";#sub[#"x";];#" / F";#sub[#"b,x";];#")² + (F";#sub[#"z";];#" / F";#sub[#"b,z";];#")²) ≤ 1";], [#"âme = 7,1 mm ; plat = 10 mm";#linebreak();#"e";#sub[#"2";];#" = 40 mm";#linebreak();#"F = 54,6 kN";], [#"âme : √((43,1 / 75,7)² + (33,5 / 68,2)²)";], [#strong[#"= 0,75";];]),))

#"Les deux directions se combinent. Le plat et l’âme de la poutre sont vérifiés tous les deux.";

#astuce-exemple[#"Avec un décalage de 60 mm, le boulon le plus chargé reçoit 54,6 kN, au lieu de 33,5 kN sans décalage. Trous : ";#strong[#"0,75";];#".";]

#"Cette attache doit pouvoir tourner un peu, sinon les boulons ou la soudure cassent. La page prévient quand elle s’écarte des proportions essayées : plat ou âme mince, trous loin des bords, plat assez haut, soudure plus forte que le plat.";

=== #"3. Un cordon de soudure";

#"La page prend la méthode simple de l’Eurocode : la même résistance dans toutes les directions. Elle est prudente.";

#calculs-site((([#"Résistance de la gorge";], [#"f";#sub[#"vw,d";];#" = f";#sub[#"u";];#" / (√3 β";#sub[#"w";];#" × 1,25)";], [#"S235 : f";#sub[#"u";];#" = 360 MPa, β";#sub[#"w";];#" = 0,8";#linebreak();#"1,25 : EN 1993-1-8, 2.2";], [#"360 / (√3 × 0,8 × 1,25)";], [#strong[#"= 207,8 MPa";];]),))

== #"Cas particuliers";

=== #"Une platine soudée au bout de la poutre";

#"C’est un autre assemblage. La platine est soudée à la poutre, puis boulonnée au poteau. Si elle dépasse les semelles ou si elle est épaisse, elle reprend un moment : les boulons du haut sont tirés. La page ne la calcule pas.";

=== #"Des cornières boulonnées";

#"Deux cornières de part et d’autre de l’âme, fréquentes dans l’ancien. Chaque aile a ses propres boulons. La page ne les calcule pas.";

=== #"Deux poutres mises bout à bout";

#"Des plats boulonnés sur les semelles et sur l’âme rétablissent la poutre. La page calcule un plat tendu de semelle, pas l’ensemble.";

=== #"Un rivet ancien";

#"La page ne connaît que les boulons. Pour des rivets, faire essayer l’acier, et confier le calcul à un ingénieur.";

=== #"Un fer ou un acier d’avant 1900";

#"Il se soude mal, ou pas du tout. Faire analyser l’acier avant toute soudure.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"Les marques";];#" sur la tête des boulons, et leur nombre.";], [#strong[#"Les distances";];#" entre trous et aux bords.";], [#strong[#"Les épaisseurs";];#", rouille enlevée.";], [#strong[#"La gorge des soudures";];#", leur longueur, leurs fissures.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Boulons";], [#"Classe supérieure, à diamètre égal ; boulons ajoutés";], [#"Trous ou bloc arraché";], [#"Plat plus épais ; boulons plus éloignés du bord";], [#"Plat au droit des trous";], [#"Plat plus large ; boulons sur une seule file";], [#"Soudure";], [#"Cordon plus long, puis gorge plus forte";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Plats tendus";


#donnees-site((([#"Effort permanent";], [#"30 kN";], [#"Exemple : à remplacer par la réaction donnée par la page de la poutre";]), ([#"Effort d’exploitation";], [#"40 kN";], [#"Exemple : à remplacer par la réaction donnée par la page de la poutre";]), ([#"Boulons dans le sens de l’effort";], [#"3";], [#"Exemple : à compter sur place";]), ([#"Files de boulons, 1 ou 2";], [#"1";], [#"Exemple : à compter sur place";]), ([#"Du bord au premier trou, dans le sens de l’effort e₁";], [#"45 mm";], [#"Exemple : à mesurer ; 22 mm au moins pour un M16 (EN 1993-1-8, tableau 3.3)";]), ([#"Entre trous, dans le sens de l’effort p₁";], [#"70 mm";], [#"Exemple : à mesurer ; 40 mm au moins pour un M16 (EN 1993-1-8, tableau 3.3)";]), ([#"Du bord au trou, en travers e₂";], [#"40 mm";], [#"Exemple : à mesurer ; 22 mm au moins pour un M16 (EN 1993-1-8, tableau 3.3)";]), ([#"Largeur des plats";], [#"100 mm";], [#"Exemple : à mesurer sur place";]), ([#"Épaisseur du plat";], [#"10 mm";], [#"Exemple : à mesurer au pied à coulisse";]), ([#"Épaisseur de l’autre plat, ou des deux couvre-joints ensemble";], [#"10 mm";], [#"Exemple : à mesurer au pied à coulisse";]), ([#"Diamètre";], [#"M16";], [#"Exemple : à mesurer au pied à coulisse";]), ([#"Classe";], [#"8.8";], [#"Exemple : à lire sur la tête du boulon ; sans marque, prendre 4.6";]), ([#"Acier des plats";], [#"S235";], [#"Choix prudent : la plus basse des nuances courantes";]), ([#"Le boulon est coupé";], [#"Une fois : deux plats l’un sur l’autre";], [#"Exemple : deux plats l’un sur l’autre";]),))


#dessin-site("assemblage-traction-elev.svg", [#"L’assemblage";])


#dessin-site("assemblage-traction-ruine.svg", [#"Ce qui lâche en premier";])


#calcul-site(((titre: [#"1. Effort et boulon";]),
  (nom: [#"Effort majoré";], formule: [#"1,35 G + 1,5 Q";], valeurs: [#"1,35 × 30,0 + 1,5 × 40,0";], resultat: [#"100,5 kN";]),
  (nom: [#"Résistance d’un boulon coupé";], formule: [#"F";#sub[#"v,Rd";];#" = α";#sub[#"v";];#" f";#sub[#"ub";];#" A";#sub[#"s";];#" / 1,25";], valeurs: [#"un plan de coupe, filetage compris";], resultat: [#"60,3 kN";]),
  (titre: [#"2. Les boulons (tableau 3.4)";]),
  (nom: [#"Boulon le plus chargé";], formule: [#"(N / n) / F";#sub[#"v,Rd";];], valeurs: [#"100,5 / 3 / 60,3";], resultat: [#"0,56";]),
  (nom: [#"Pression dans les trous";], formule: [#"(N / n) / F";#sub[#"b,Rd";];], valeurs: [#"100,5 / 3 / 96,0";], resultat: [#"0,35";]),
  (titre: [#"3. Les plats";]),
  (nom: [#"Section entière";], formule: [#"N / (A f";#sub[#"y";];#")";], valeurs: [#"100,5 kN / (10,00 cm² × 235 MPa)";], resultat: [#"0,43";]),
  (nom: [#"Section au droit des trous";], formule: [#"N / (0,9 A";#sub[#"net";];#" f";#sub[#"u";];#" / 1,25)";], valeurs: [#"100,5 kN / (0,9 × 8,20 cm² × 360 MPa / 1,25)";], resultat: [#"0,47";]),
  (nom: [#"Bloc arraché (3.10.2)";], formule: [#"N / V";#sub[#"eff,Rd";];], valeurs: [#"A";#sub[#"nt";];#" = 3,10 cm² ; A";#sub[#"nv";];#" = 14,00 cm² ; 100,5 / 234,6 kN";], resultat: [#"0,43";]),))


#verifs-site((([#"Boulons coupés";], [#"EC3-1-8, tableau 3.4";], [#"33,5 pour 60,3 kN";], 0.5557), ([#"Trous ovalisés";], [#"EC3-1-8, tableau 3.4 ; P358";], [#"33,5 pour 96 kN";], 0.3490), ([#"Plat étiré";], [#"EC3-1-1, 6.2.3";], [#"101 pour 235 kN";], 0.4277), ([#"Plat rompu au droit des trous";], [#"EC3-1-1, 6.2.3";], [#"101 pour 213 kN";], 0.4728), ([#"Bloc arraché";], [#"EC3-1-8, 3.10.2";], [#"101 pour 235 kN";], 0.4284), ([#"Distances entre trous et aux bords";], [#"EC3-1-8, tableau 3.3";], [#"39,6 pour 70 mm";], 0.5657),))


=== #"Bout de poutre";


Ce qui change dans les données :


#donnees-site((([#"Hauteur du plat";], [#"230 mm";], [#"Calcul : 45 + 2 × 70 + 45 mm";]), ([#"Épaisseur de l’âme de la poutre";], [#"7,1 mm";], [#"Catalogue ArcelorMittal : IPE 300, poutre choisie pour l’exemple";]), ([#"Hauteur de la poutre";], [#"300 mm";], [#"Catalogue ArcelorMittal : IPE 300";]), ([#"Jeu entre le bout de la poutre et son support";], [#"10 mm";], [#"Exemple : à mesurer sur place";]), ([#"De la soudure au centre des boulons";], [#"60 mm";], [#"Exemple : jeu de 10 mm, puis 50 mm jusqu’aux boulons";]), ([#"Gorge de la soudure a";], [#"5 mm";], [#"Exemple : à mesurer avec un calibre";]),))


#dessin-site("assemblage-about-elev.svg", [#"L’assemblage";])


#dessin-site("assemblage-about-ruine.svg", [#"Ce qui lâche en premier";])


#calcul-site(((titre: [#"1. Effort et boulon";]),
  (nom: [#"Effort majoré";], formule: [#"1,35 G + 1,5 Q";], valeurs: [#"1,35 × 30,0 + 1,5 × 40,0";], resultat: [#"100,5 kN";]),
  (nom: [#"Résistance d’un boulon coupé";], formule: [#"F";#sub[#"v,Rd";];#" = α";#sub[#"v";];#" f";#sub[#"ub";];#" A";#sub[#"s";];#" / 1,25";], valeurs: [#"un plan de coupe, filetage compris";], resultat: [#"60,3 kN";]),
  (titre: [#"2. Les boulons (tableau 3.4)";]),
  (nom: [#"Moment dû au décalage";], formule: [#"M = V z";], valeurs: [#"100,5 kN × 60 mm";], resultat: [#"6,03 kN·m";]),
  (nom: [#"Effort du boulon le plus chargé";], formule: [#"F = √(F";#sub[#"x";];#"² + (V / n + F";#sub[#"z";];#")²)";], valeurs: [#"√(43,1² + 33,5²)";], resultat: [#"54,6 kN";]),
  (nom: [#"Boulon le plus chargé";], formule: [#"F / F";#sub[#"v,Rd";];], valeurs: [#"54,6 / 60,3";], resultat: [#"0,91";]),
  (nom: [#"Pression dans les trous";], formule: [#"√((F";#sub[#"x";];#" / F";#sub[#"b,x";];#")² + (F";#sub[#"z";];#" / F";#sub[#"b,z";];#")²)";], valeurs: [#"âme : √((43,1 / 75,7)² + (33,5 / 68,2)²)";], resultat: [#"0,75";]),
  (titre: [#"3. Les plats";]),
  (nom: [#"Plat coupé, section entière";], formule: [#"V / (h t f";#sub[#"y";];#" / (1,27 √3))";], valeurs: [#"100,5 / 245,7";], resultat: [#"0,41";]),
  (nom: [#"Plat coupé, au droit des trous";], formule: [#"V / (A";#sub[#"v,net";];#" f";#sub[#"u";];#" / (√3 × 1,25))";], valeurs: [#"100,5 / 292,6";], resultat: [#"0,34";]),
  (nom: [#"Plat plié";], formule: [#"V z / (t h² / 6) / f";#sub[#"y";];], valeurs: [#"68,4 / 235";], resultat: [#"0,29";]),
  (nom: [#"Âme de la poutre coupée";], formule: [#"V / V";#sub[#"b,Rd";];], valeurs: [#"A";#sub[#"v";];#" = 0,9 × 300 × 7,1 ; 100,5 / 255,0";], resultat: [#"0,39";]),
  (nom: [#"Bloc arraché (3.10.2)";], formule: [#"V / V";#sub[#"eff,2,Rd";];], valeurs: [#"100,5 / 166,6";], resultat: [#"0,60";]),
  (titre: [#"4. La soudure (4.5.3.3)";]),
  (nom: [#"Résistance de la gorge";], formule: [#"f";#sub[#"vw,d";];#" = f";#sub[#"u";];#" / (√3 β";#sub[#"w";];#" × 1,25)";], valeurs: [], resultat: [#"207,8 MPa";]),
  (nom: [#"Cordons du plat";], formule: [#"√(w";#sub[#"x";];#"² + w";#sub[#"z";];#"²) / (a f";#sub[#"vw,d";];#")";], valeurs: [#"√(0,374² + 0,228²)";], resultat: [#"0,438 kN/mm ; 0,42";]),))


#verifs-site((([#"Boulons coupés";], [#"EC3-1-8, tableau 3.4";], [#"54,6 pour 60,3 kN";], 0.9051), ([#"Trous ovalisés";], [#"EC3-1-8, tableau 3.4 ; P358";], [#"54,6 pour 72,6 kN";], 0.7517), ([#"Plat coupé";], [#"EC3-1-1, 6.2.6";], [#"101 pour 246 kN";], 0.4090), ([#"Plat coupé au droit des trous";], [#"EC3-1-8, 3.10.2";], [#"101 pour 293 kN";], 0.3434), ([#"Âme de la poutre coupée";], [#"EC3-1-1, 6.2.6";], [#"101 pour 255 kN";], 0.3941), ([#"Plat plié ou déversé";], [#"EC3-1-1, 6.2.5 ; P358";], [#"68,4 pour 235 MPa";], 0.2910), ([#"Bloc arraché";], [#"EC3-1-8, 3.10.2";], [#"101 pour 167 kN";], 0.6034), ([#"Soudure";], [#"EC3-1-8, 4.5.3.3";], [#"87,6 pour 208 MPa";], 0.4215), ([#"Distances entre trous et aux bords";], [#"EC3-1-8, tableau 3.3";], [#"39,6 pour 70 mm";], 0.5657),))


=== #"Soudure seule";


Ce qui change dans les données :


#donnees-site((([#"Longueur d’un cordon";], [#"120 mm";], [#"Exemple : à mesurer sur place";]), ([#"Nombre de cordons";], [#"2";], [#"Exemple : un cordon de chaque côté";]),))


#dessin-site("assemblage-soudure-elev.svg", [#"L’assemblage";])


#dessin-site("assemblage-soudure-ruine.svg", [#"Ce qui lâche en premier";])


#calcul-site(((titre: [#"1. Effort et boulon";]),
  (nom: [#"Effort majoré";], formule: [#"1,35 G + 1,5 Q";], valeurs: [#"1,35 × 30,0 + 1,5 × 40,0";], resultat: [#"100,5 kN";]),
  (titre: [#"4. La soudure (4.5.3.3)";]),
  (nom: [#"Résistance de la gorge";], formule: [#"f";#sub[#"vw,d";];#" = f";#sub[#"u";];#" / (√3 β";#sub[#"w";];#" × 1,25)";], valeurs: [], resultat: [#"207,8 MPa";]),
  (nom: [#"Cordons";], formule: [#"N / (n (l − 2 a) a f";#sub[#"vw,d";];#")";], valeurs: [#"100,5 kN / (2 × 110,0 mm × 5,0 mm × 207,8 MPa)";], resultat: [#"0,44";]),))


#verifs-site((([#"Soudure";], [#"EC3-1-8, 4.5.3.3";], [#"101 pour 229 kN";], 0.4396), ([#"Longueur du cordon";], [#"EC3-1-8, 4.5.1 (2)";], [#"30 pour 110 mm";], 0.2727), ([#"Gorge, 3 mm au moins";], [#"EC3-1-8, 4.5.2 (2)";], [#"3 pour 5 mm";], 0.6000),))

== #"Ce que cette page ne vérifie pas";

#list([#"Les platines d’about et les assemblages qui reprennent un moment.";], [#"La pièce qui porte le plat : âme de poutre, poteau, mur, chevilles.";], [#"Les doubles cornières, et la reconstitution complète d’une poutre coupée.";], [#"Une poutre dont la semelle est grugée au droit de l’assemblage.";], [#"La traction dans les boulons, l’effet de levier et le serrage contrôlé.";], [#"Les rivets, les soudures en bouchon et les soudures à pleine pénétration.";], [#"La fatigue, la rupture fragile par le froid, le feu et le séisme.";])

#"Hypothèses : trous ronds normaux ; efforts partagés de façon élastique ; plat du bout de poutre encastré dans la soudure ; soudures en cordons d’angle, sur toute la hauteur du plat et des deux côtés ; bouts de cordon déduits. L’âme de la poutre est comptée sans ses semelles. La réduction du plat coupé (1,27) tient compte du moment dans le plat.";

#"Sources : EN 1993-1-8:2005, tableaux 3.1, 3.3, 3.4 et 4.1, articles 3.6 à 3.12 et 4.5 ; EN 1993-1-1:2005. Lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Bout de poutre : SCI-BCSA, ";#emph[#"Joints in steel construction, simple joints to Eurocode 3";];#", publication P358, édition de 2014, chapitre 5, lu en anglais. Ses exemples résolus sont retrouvés. Il suit l’annexe nationale britannique ; la page garde γM2 = 1,25 partout, ce qui est plus prudent.";

== #"Comment ce calcul est contrôlé";

#"2 100 résultats sont comparés à un second programme, écrit à part. L’écart le plus grand est de 0,01 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Plus de boulons, est-ce toujours mieux ?";

#"Non. Chaque trou en travers affaiblit le plat. Mieux vaut les mettre à la suite, dans le sens de l’effort.";

=== #"Peut-on additionner boulons et soudures ?";

#"Non, sauf cas très particulier. La soudure est plus raide : elle prend tout l’effort en premier.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Pièce d’acier tendue, section entière et section percée";], [#"EN 1993-1-1:2005, 6.2.3"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM2 = 1,25, valeur conseillée.";]], [#"lu en anglais";], [#"Boulons, pression dans les trous, bloc arraché";], [#"EN 1993-1-8:2005, 3.6 et 3.10.2, tableaux 3.1, 3.3 et 3.4"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Filetage supposé dans la partie coupée.";]], [#"lu en anglais";], [#"Plat soudé au bout d’une poutre : effort décalé des boulons";], [#"SCI-BCSA P358 (2014), chapitre 5 ; EN 1993-1-1:2005, 6.2.5 et 6.2.6"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Pression dans les trous combinée dans les deux directions, plat coupé réduit par 1,27, plat long déversé. Les exemples résolus du guide sont retrouvés. γM2 = 1,25 partout, au lieu de 1,1 dans l’annexe britannique pour les sections percées.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Le plat est supposé encastré dans la soudure : les boulons reprennent tout le moment dû au décalage.";]], [#"lu en anglais";], [#"Cordons de soudure, méthode simplifiée";], [#"EN 1993-1-8:2005, 4.5.1 à 4.5.3.3, tableau 4.1";], [#"lu en anglais";])
