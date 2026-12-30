// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Semelle isolée"; <s-semelle>

#vous-etes-ici(<s-semelle>)

#ouverture-site("semelle", [#"Une semelle rectangulaire, centrée sous un poteau, sans moment en pied.";], [#"Semelle isolée";], [#"Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; NF P94-261 pour le sol";])


#"La semelle est la dernière étape : tout ce que porte le bâtiment finit dans le sol. Elle est cachée, donc souvent oubliée. La page vérifie une semelle existante, carrée ou rectangulaire, centrée sous un poteau.";

#"Elle étale la charge du poteau pour que le sol la supporte. On vérifie trois choses : le sol, les aciers du bas, et le poinçonnement, c’est-à-dire le poteau qui traverserait la semelle.";

== #"Le calcul, pas à pas";

#"Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture ; les vôtres sont dans « Note de calcul ».";

=== #"1. La pression sous la semelle";

#"Pour le sol, on prend les charges réelles, avec le poids de la semelle et de la terre posée dessus.";

#formule-site[#"Poids de la semelle";][#"25 × A × B × h";]

#formule-site[#"Poids des terres";][#"18 × (A B − a b) × h";#sub[#"t";];#", h";#sub[#"t";];#" étant la hauteur de terre";]

#formule-site[#"Pression moyenne";][#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#" + poids) / (A B)";]

#astuce-exemple[#"p = (97 + 12,6 + 4,6) / 1,44 = ";#strong[#"79,3 kPa";];#".";]

=== #"2. Le sol tient-il ?";

#"La portance se déduit d’un essai fait sur place, jamais d’un tableau par nature de sol. Ici, un pressiomètre a donné la pression limite pl*, dans un limon. On la multiplie par le facteur de portance k";#sub[#"p";];#", puis on divise par une sécurité, et on ajoute le poids de la terre que le sol portait déjà.";

#formule-site[#"Rupture sous la semelle";][#"k";#sub[#"p";];#" × pl*";]

#formule-site[#"Après sécurité (÷ 2,76)";][#"k";#sub[#"p";];#" × pl* / 2,76, soit 1,2 × 2,3";]

#formule-site[#"Pression admissible, avec le poids des terres";][#"k";#sub[#"p";];#" × pl* / 2,76 + 18 × profondeur";]

#"k";#sub[#"p";];#" vaut 0,8 pour une argile ou un limon et 1 pour un sable, en surface. Il augmente si la semelle est enterrée dans un sol qui restera en place.";

#astuce-exemple[#"Rupture : 0,80 × 300 = 240 kPa. Admissible : 240 / 2,76 + 9,7 = ";#strong[#"96,7 kPa";];#". Taux, hors poids des terres : (79,3 − 9,7) / (240 / 2,76) = ";#strong[#"0,80";];#".";]

#"La page refait la vérification avec les charges majorées et une sécurité de 1,68.";

=== #"3. La semelle s’enfonce-t-elle trop ?";

#"Un sol peut tenir sans rompre et s’enfoncer trop. Le module E";#sub[#"M";];#", mesuré par le pressiomètre, donne l’enfoncement à long terme (formule de Ménard). Le coefficient α dépend du sol : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave. La page signale plus de 10 mm. C’est un repère : ce qui casse un bâtiment, c’est surtout la différence entre deux appuis voisins.";

#astuce-exemple[#"Enfoncement calculé : ";#strong[#"6 mm";];#".";]

=== #"4. Les aciers du bas suffisent-ils ?";

#"La charge descend en biais du poteau vers les bords, comme les pieds écartés d’un tabouret. Les aciers du bas empêchent ces pieds de glisser : c’est la méthode des bielles. Elle demande une semelle assez épaisse. Pour le béton et l’acier, on majore les charges.";

#formule-site[#"Effort pondéré";][#"N";#sub[#"Ed";];#" = 1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];]

#formule-site[#"Semelle assez épaisse";][#"d ≥ (A − a) / 4 et d ≥ (B − b) / 4";]

#formule-site[#"Traction dans le sens de A";][#"T = N";#sub[#"Ed";];#" (A − a) / (8 d)";]

#formule-site[#"Aciers dans le sens de A";][#"T / (A";#sub[#"s";];#" f";#sub[#"yd";];#")";]

#astuce-exemple[#"N";#sub[#"Ed";];#" = 135 kN ; T = 135 × 0,90 / (8 × 0,30) = 50,6 kN, pour 273,2 kN admis. Taux : ";#strong[#"0,19";];#".";]

#"Le calcul est refait dans l’autre sens, avec B, b et la hauteur utile des autres aciers.";

=== #"5. Le poteau peut-il traverser la semelle ?";

#"La page essaie tous les contours autour du poteau, à une distance x allant jusqu’à 2 d, et garde le plus défavorable.";

#formule-site[#"Contour le plus défavorable";][#"u = 2 (a + b) + 2 π x";]

#formule-site[#"Contrainte sur ce contour";][#"v";#sub[#"Ed";];#" = (N";#sub[#"Ed";];#" − pression sous le contour) / (u d)";]

#formule-site[#"Résistance à cette distance";][#"v";#sub[#"Rd";];#" = v";#sub[#"Rd,c";];#" × 2 d / x";]

#astuce-exemple[#"x = 19,8 cm ; v";#sub[#"Ed";];#" = 0,13 MPa, pour 1,28. Taux : ";#strong[#"0,10";];#".";]

=== #"6. Quelle semelle faudrait-il ?";

#"La page cherche aussi l’inverse : les côtés que demanderait le sol sous la charge étudiée, à mêmes proportions, puis les aciers.";

#formule-site[#"Dimensions nécessaires pour le sol";][#"les plus petits A et B tels que la pression, poids de la semelle et des terres compris, reste admissible ; arrondis aux 5 cm supérieurs";]

#formule-site[#"Section minimale, sens de A ; sens de B";][#"max(0,26 f";#sub[#"ctm";];#" / f";#sub[#"yk";];#" ; 0,0013) × d";]

#formule-site[#"Section d’acier nécessaire, sens de A";][#"le plus grand de T / f";#sub[#"yd";];#", par mètre de largeur, et du minimum";]

#astuce-exemple[#"Côtés nécessaires : 1,07 m, arrondis à ";#strong[#"1,10 m";];#". Aciers dans le sens de A : 4,00 cm²/m au moins, pour 5,24 relevés.";]

=== #"7. Le verdict";

#"On garde le taux le plus élevé.";

#astuce-exemple[#"Le sol limite, avec un taux de 0,80. La semelle accepterait ";#strong[#"51 kN";];#" d’exploitation au lieu de 27.";]

== #"Cas particuliers";

=== #"Une semelle sans acier";

#"Choisissez « Aucun, ou inconnus » : la page vérifie le béton seul, avec la règle des semelles non armées. Une semelle épaisse et peu débordante peut suffire. Une semelle mince et large sera refusée.";

#formule-site[#"Traction du béton sous le débord";][#"3 σ";#sub[#"gd";];#" (débord / 0,85 h)² ≤ f";#sub[#"ctd,pl";];]

=== #"Le sol est connu autrement";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce que l’on a";], [#"Ce que vaut le verdict";],), [#"Essai au pressiomètre : une sonde gonflée dans un forage donne la pression limite pl*";], [#"Bon, si l’essai est proche et à la bonne profondeur";], [#"Pénétromètre (Panda, DPL), calé sur un pressiomètre : pl* = qd / β";], [#"Moyen : tout dépend du calage β";], [#"Pression admissible écrite dans une étude de sol";], [#"Bon, si l’étude concerne cet ouvrage";])

#"Sans aucun essai, la page ne peut pas conclure. Elle indique tout de même la valeur minimale de pl* qu’il faudrait trouver : c’est la question à poser au bureau d’études de sol.";

=== #"L’ouvrage tient depuis cinquante ans";

#"C’est un bon indice pour les charges déjà portées, pas pour une charge plus forte. Saisissez la charge déjà portée sans désordre, sous « État et passé » : la page dit de combien vous la dépassez et quel enfoncement s’ajoute.";

=== #"Un sol qui trompe";

#list([#"Un essai fait trop haut : la semelle sollicite le sol jusqu’à environ une fois et demie sa largeur.";], [#"Un remblai, une ancienne cave, un sol remué.";], [#"L’eau : une nappe qui monte ou une fuite ramollit une argile.";], [#"Une argile qui gonfle et se rétracte selon les saisons.";])

#"Sources : NF P94-261, lue dans le guide du Cerema sur les fondations superficielles (décembre 2015).";

=== #"Un poteau décalé";

#"La pression devient plus forte d’un côté, et la méthode de cette page ne vaut plus. C’est fréquent en limite de propriété.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"Les dimensions et l’épaisseur";];#", par une fouille au pied du poteau. Un ingénieur doit dire où et jusqu’où creuser : une fouille mal placée affaiblit l’appui.";], [#strong[#"Les aciers";];#", s’il y en a. Beaucoup de semelles anciennes n’en ont pas.";], [#strong[#"Le sol";];#", par un essai au pied de la fondation.";], [#strong[#"Les signes d’enfoncement";];#" : fissures en escalier, sol creusé autour du poteau.";])

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Sol";], [#"Alléger le poteau ; élargir la semelle ; reprise en sous-œuvre";], [#"Aciers ou poinçonnement";], [#"Alléger le poteau ; épaissir la semelle par le dessus";])

#"Toute reprise de fondation demande un ingénieur et une étude de sol.";


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.


#donnees-site((([#"Longueur A";], [#"1,2 m";]), ([#"Largeur B";], [#"1,2 m";]), ([#"Épaisseur";], [#"35 cm";]), ([#"Poteau, sens de A";], [#"30 cm";]), ([#"Poteau, sens de B";], [#"30 cm";]), ([#"Terre au-dessus";], [#"19 cm";]), ([#"Sens de A : Ø";], [#"10 mm";]), ([#"Sens de A : espacement";], [#"15 cm";]), ([#"Sens de A : hauteur d";], [#"30 cm";]), ([#"Sens de B : Ø";], [#"10 mm";]), ([#"Sens de B : espacement";], [#"15 cm";]), ([#"Sens de B : hauteur d";], [#"29 cm";]), ([#"Béton, fck";], [#"25 MPa";]), ([#"Acier, fyk";], [#"500 MPa";]), ([#"Pression limite pl*";], [#"0,3 MPa";]), ([#"Module EM";], [#"3 MPa";]), ([#"Coefficient α";], [#"0,5";]), ([#"Aciers rouillés, sens de A : Ø restant";], [#"0 mm";]), ([#"Aciers rouillés, sens de B : Ø restant";], [#"0 mm";]), ([#"Charge déjà portée sans désordre, en pied de poteau";], [#"0 kN";]), ([#"Effort permanent";], [#"70 kN";]), ([#"Effort d’exploitation";], [#"27 kN";]), ([#"Part de longue durée ψ₂, pour l’enfoncement";], [#"0,8";]), ([#"Surface des barres";], [#"À reliefs (crantées, nervurées)";]), ([#"Aciers de la semelle";], [#"Relevés sur place";]), ([#"Ce que l’on sait du sol";], [#"Essai au pressiomètre";]), ([#"Nature du sol";], [#"Argile ou limon";]), ([#"Terre autour de la semelle";], [#"peut être enlevée, ou a été remuée";]),))


#dessin-site("semelle-plan.svg", [#"Plan de ferraillage";])


#dessin-site("semelle-coupe.svg", [#"Coupe X-X";])


#dessin-site("semelle-sol.svg", [#"Ce que le sol peut porter";])


#calcul-site(((titre: [#"1. La pression sous la semelle";]),
  (nom: [#"Poids de la semelle";], formule: [#"25 A B h";], valeurs: [#"25 × 1,20 × 1,20 × 0,35";], resultat: [#"12,6 kN";]),
  (nom: [#"Poids des terres";], formule: [#"18 (A B − a b) h";#sub[#"t";];], valeurs: [#"18 × 1,35 × 0,19";], resultat: [#"4,6 kN";]),
  (nom: [#"Pression moyenne";], formule: [#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#" + poids) / (A B)";], valeurs: [#"(97,0 + 17,2) / 1,44";], resultat: [#"79,3 kPa";]),
  (titre: [#"2. Le sol : de l’essai à la pression admissible";]),
  (nom: [#"Facteur de portance (tableau 11)";], formule: [#"k";#sub[#"p";];#" = k";#sub[#"p0";];#" + (a + b D";#sub[#"e";];#"/B) (1 − e";#super[#"−c D";#sub[#"e";];#"/B";];#")";], valeurs: [#"D";#sub[#"e";];#" / B = 0,00";], resultat: [#"0,80";]),
  (nom: [#"Pression de rupture";], formule: [#"q";#sub[#"net";];#" = k";#sub[#"p";];#" p";#sub[#"l";];#"*";], valeurs: [#"0,80 × 300";], resultat: [#"240 kPa";]),
  (nom: [#"Poids des terres à côté de la semelle";], formule: [#"q";#sub[#"0";];#" = 18 D";], valeurs: [#"18 × 0,54";], resultat: [#"9,7 kPa";]),
  (nom: [#"Sol, charges réelles (ELS)";], formule: [#"(p − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 2,3))";], valeurs: [#"(79,3 − 9,7) / (1,00 × 87,0)";], resultat: [#"0,80";]),
  (nom: [#"Sol, charges majorées (ELU)";], formule: [#"(p";#sub[#"u";];#" − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 1,4))";], valeurs: [#"(109,9 − 9,7) / (1,00 × 142,9)";], resultat: [#"0,70";]),
  (nom: [#"Enfoncement (Ménard, annexe H)";], formule: [#"s = α λ";#sub[#"c";];#" B q / (9 E";#sub[#"M";];#") + 2 B";#sub[#"0";];#" q (λ";#sub[#"d";];#" B / B";#sub[#"0";];#")";#super[#"α";];#" / (9 E";#sub[#"M";];#")";], valeurs: [#"q = 75,6 − 9,7 kPa ; E";#sub[#"M";];#" = 3,0 MPa ; α = 0,50";], resultat: [#"6,0 mm";]),
  (titre: [#"3. Les aciers du bas, méthode des bielles";]),
  (nom: [#"Effort pondéré";], formule: [#"N";#sub[#"Ed";];#" = 1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];], valeurs: [#"1,35 × 70,0 + 1,5 × 27,0";], resultat: [#"135,0 kN";]),
  (nom: [#"Semelle assez épaisse";], formule: [#"d ≥ (A − a) / 4 ; d ≥ (B − b) / 4";], valeurs: [#"30,0 ≥ 22,5 cm ; 29,0 ≥ 22,5 cm";], resultat: [#"oui";]),
  (nom: [#"Traction dans le sens de A";], formule: [#"T = N";#sub[#"Ed";];#" (A − a) / (8 d)";], valeurs: [#"135,0 × 0,90 / (8 × 0,300)";], resultat: [#"50,6 kN";]),
  (nom: [#"Aciers dans le sens de A";], formule: [#"T / (A";#sub[#"s";];#" f";#sub[#"yd";];#")";], valeurs: [#"6,28 cm² × 435 MPa = 273,2 kN";], resultat: [#"0,19";]),
  (nom: [#"Traction dans le sens de B";], formule: [#"T = N";#sub[#"Ed";];#" (B − b) / (8 d)";], valeurs: [#"135,0 × 0,90 / (8 × 0,290)";], resultat: [#"52,4 kN";]),
  (nom: [#"Aciers dans le sens de B";], formule: [#"T / (A";#sub[#"s";];#" f";#sub[#"yd";];#")";], valeurs: [#"6,28 cm² × 435 MPa = 273,2 kN";], resultat: [#"0,19";]),
  (titre: [#"4. Le poinçonnement (6.4.4)";]),
  (nom: [#"Contour le plus défavorable";], formule: [#"u = 2 (a + b) + 2 π x, x ≤ 2 d";], valeurs: [#"x = 19,8 cm";], resultat: [#"2,44 m";]),
  (nom: [#"Contrainte sur ce contour";], formule: [#"v";#sub[#"Ed";];#" = (N";#sub[#"Ed";];#" − pression sous le contour) / (u d)";], valeurs: [#"(135,0 − 42,3) / (2,44 × 0,295)";], resultat: [#"0,13 MPa";]),
  (nom: [#"Résistance à cette distance";], formule: [#"v";#sub[#"Rd";];#" = v";#sub[#"Rd,c";];#" × 2 d / x";], valeurs: [#"0,43 × 0,59 / 0,198";], resultat: [#"1,28 MPa";]),
  (nom: [#"Poinçonnement";], formule: [#"v";#sub[#"Ed";];#" / v";#sub[#"Rd";];], valeurs: [], resultat: [#"0,10";]),
  (titre: [#"5. Le dimensionnement";]),
  (nom: [#"Dimensions nécessaires pour le sol";], formule: [#"p − q";#sub[#"0";];#" ≤ i";#sub[#"e";];#" q";#sub[#"net";];#" / 2,76, ou p ≤ pression admissible";], valeurs: [#"1,07 × 1,07 m, soit 1,14 m²";], resultat: [#"1,10 × 1,10 m";]),
  (nom: [#"Section minimale, sens de A ; sens de B";], formule: [#"max(0,26 f";#sub[#"ctm";];#" / f";#sub[#"yk";];#" ; 0,0013) d (9.2.1.1)";], valeurs: [#"d = 30,0 ; 29,0 cm";], resultat: [#"4,00 ; 3,87 cm²/m";]),
  (nom: [#"Section d’acier nécessaire, sens de A";], formule: [#"max(T / f";#sub[#"yd";];#" ; minimum)";], valeurs: [#"10 HA 8 tous les 12,5 cm : 4,02 cm²/m";], resultat: [#"4,00 cm²/m";]),
  (nom: [#"Section d’acier nécessaire, sens de B";], formule: [#"max(T / f";#sub[#"yd";];#" ; minimum)";], valeurs: [#"7 HA 10 tous les 20 cm : 3,93 cm²/m";], resultat: [#"3,87 cm²/m";]),))


#verifs-site((([#"Portance du sol, charges réelles";], [#"ELS, NF P94-261";], [#"69,6 pour 87 kPa";], 0.8004), ([#"Portance du sol, charges majorées";], [#"ELU, NF P94-261";], [#"100 pour 143 kPa";], 0.7012), ([#"Aciers, sens de A";], [#"méthode des bielles";], [#"50,6 pour 273 kN";], 0.1853), ([#"Aciers, sens de B";], [#"méthode des bielles";], [#"52,4 pour 273 kN";], 0.1917), ([#"Poinçonnement";], [#"6.4.4";], [#"0,129 pour 1,28 MPa";], 0.1002),))

== #"Ce que cette page ne vérifie pas";

#list([#"Les semelles excentrées, ou avec un moment en pied. Sous un mur : voir l’onglet Semelle filante.";], [#"La différence d’enfoncement entre deux appuis, plusieurs couches de sol, une pente voisine.";], [#"La nappe d’eau, le gel et le retrait-gonflement des argiles.";], [#"L’ancrage des aciers et des barres du poteau.";])

#"Hypothèses : béton armé à 25 kN/m³, terres à 18 kN/m³ ; coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; pression uniforme sous la semelle. Le poinçonnement est cherché sur tous les contours jusqu’à 2 d du poteau.";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 358 résultats sont comparés à ceux des programmes du guide et à un exemple publié par CalculPro. L’écart le plus grand est de 0,18 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Je n’ai aucun essai de sol. Que puis-je faire ?";

#"Lisez la valeur minimale de pl* affichée sous le schéma du sol : c’est ce que l’essai devra trouver. Comparez aussi avec la charge déjà portée. Mais n’ajoutez pas de charge sur cette seule base.";

=== #"Pourquoi deux sortes de charges ?";

#"Pour le sol, on prend les charges réelles, car on cherche à limiter le tassement. Pour le béton et l’acier, on les majore, car on cherche à éviter la rupture.";

=== #"Que se passe-t-il sous la semelle ?";

#"Le sol se comprime d’abord : la semelle s’enfonce un peu. Si l’on charge trop, un coin de terre se forme dessous, pousse sur les côtés et soulève le sol voisin : c’est la rupture. La terre posée autour de la semelle s’oppose à ce soulèvement. Voilà pourquoi creuser une tranchée au pied d’une fondation est dangereux.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Poinçonnement";], [#"EN 1992-1-1:2004, 6.4.2 et 6.4.4";], [#"lu en anglais";], [#"Armatures minimales et espacements";], [#"EN 1992-1-1:2004, 9.2.1.1, 9.2.2 et 9.5.2";], [#"lu en anglais";], [#"Semelle armée : méthode des bielles";], [#"Pratique française, reprise du DTU 13.12"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’EN 1992-1-1, 9.8.2.2, demande un équilibre du même type, mais n’écrit pas cette formule. Le DTU 13.12 n’a pas été lu.";]], [#"source secondaire";], [#"Semelle sans armatures";], [#"EN 1992-1-1:2004, 12.9.3, expression (12.13)";], [#"lu en anglais";], [#"Portance d’une semelle, méthode du pressiomètre";], [#"NF P94-261"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema de décembre 2015, qui en détaille la méthode.";]], [#"source secondaire";])
