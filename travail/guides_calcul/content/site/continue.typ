// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Poutre en acier continue"; <s-continue>

#vous-etes-ici(<s-continue>)

#ouverture-site("continue", [#"Un profilé d’une seule pièce sur trois, quatre ou cinq appuis : le moment se partage entre les travées et les appuis.";], [#"Poutre en acier continue";], [#"Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5)";])


#"Une poutre d’une seule pièce sur plusieurs appuis fléchit moins qu’une suite de poutres courtes. En échange, elle travaille à l’envers au-dessus des appuis du milieu : c’est là qu’elle casse ou se tord en premier.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux de l’exemple affiché à l’ouverture : deux travées de 5 m. Les vôtres sont dans « Note de calcul ».";

=== #"1. Quelles travées charger ?";

#"Charger tout le plancher n’est pas toujours le pire. Une travée chargée à côté d’une travée vide plie davantage. La page essaie toutes les combinaisons.";

#calculs-site((([#"Équation des trois moments";], [#"M";#sub[#"i−1";];#" L";#sub[#"i";];#" + 2 M";#sub[#"i";];#" (L";#sub[#"i";];#" + L";#sub[#"i+1";];#") + M";#sub[#"i+1";];#" L";#sub[#"i+1";];#" = −(p";#sub[#"i";];#" L";#sub[#"i";];#"³ + p";#sub[#"i+1";];#" L";#sub[#"i+1";];#"³) / 4";], [#"deux travées de 5 m";#linebreak();#"permanente : 9,15 kN/m";#linebreak();#"q = 15 kN/m";#linebreak();#"exploitation sur une travée, l’autre, ou les deux";], [#"8 combinaisons ; la pire charge les deux travées";], [#strong[#"= 108,9 kN·m sur l’appui";];]),))

#astuce-exemple[#"En travée : 75,2 kN·m ; sur l’appui : ";#strong[#"108,9 kN·m";];#".";]

=== #"2. La section résiste-t-elle ?";

#calculs-site((([#"Flexion, avec le tranchant au même endroit";], [#"M";#sub[#"Ed";];#" ≤ W";#sub[#"pl";];#" f";#sub[#"y";];#", résistance réduite si l’effort tranchant dépasse la moitié de sa limite";], [#"M";#sub[#"Ed";];#" = 108,9 kN·m";#linebreak();#"HE 300 B, S235 : 439,1 kN·m";], [#"108,9 / 439,1";], [#strong[#"= 0,25";];]),))

=== #"3. Se tord-elle sur le côté ?";

#"En travée, la semelle du haut est comprimée : le plancher peut la tenir. Près d’un appui du milieu, c’est la semelle du bas, que rien ne tient d’ordinaire.";

#astuce-exemple[#"Près des appuis : taux ";#strong[#"0,27";];#", pour une semelle du bas libre.";]

#"La page suppose un moment uniforme sur toute la longueur libre. C’est prudent, parfois beaucoup.";

=== #"4. L’âme tient-elle sur les appuis ?";

#"La réaction d’un appui du milieu est forte. Elle arrive là où le moment est déjà le plus grand.";

#astuce-exemple[#"Âme sur l’appui du milieu : taux ";#strong[#"0,19";];#".";]

=== #"5. Flèches";

#astuce-exemple[#"Flèche totale : 2,2 mm, taux 0,11.";]

== #"Cas particuliers";

=== #"Un appui qui descend";

#"Un poteau ou un mur qui s’enfonce de quelques millimètres décharge son appui et surcharge les travées. La page ne le compte pas. À étudier si les appuis sont de nature différente.";

=== #"Une poutre raboutée";

#"Si l’assemblage est au-dessus d’un appui, il doit reprendre tout le moment. Sinon, la poutre n’est pas continue.";

=== #"Un appui qui se soulève";

#"Une travée courte à côté d’une longue peut décoller de son appui. La page le signale.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La continuité";];#" : le profilé est-il d’une seule pièce au-dessus de chaque appui ?";], [#strong[#"Ce qui tient les semelles";];#", en haut et en bas.";], [#strong[#"Les longueurs d’appui";];#", les plaques et les raidisseurs.";], [#strong[#"La rouille";];#", surtout près des murs.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Déversement près des appuis";], [#"Tenir la semelle du bas par des bracons ou des entretoises";], [#"Âme sur un appui";], [#"Raidisseurs soudés ; plaque d’appui plus longue";], [#"Flexion sur appui";], [#"Plats soudés sur les semelles près de l’appui ; moins de charge";], [#"Flexion ou flèche en travée";], [#"Appui intermédiaire ; profilé doublé";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


#donnees-site((([#"Travée 1";], [#"5 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Travée 2";], [#"5 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Hauteur h";], [#"300 mm";], [#"Catalogue ArcelorMittal : HE 300 B, profilé choisi pour l’exemple";]), ([#"Largeur b";], [#"300 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Âme tw";], [#"11 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Semelle tf";], [#"19 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Congé r";], [#"27 mm";], [#"Catalogue ArcelorMittal : HE 300 B";]), ([#"Épaisseur perdue par la rouille, par face";], [#"0 mm";], [#"Exemple : acier sain";]), ([#"Longueur d’appui aux deux bouts";], [#"15 cm";], [#"Exemple : à mesurer aux deux bouts";]), ([#"Longueur d’appui au milieu";], [#"20 cm";], [#"Exemple : à mesurer sur l’appui du milieu";]), ([#"Semelle du bas : écart entre points tenus, ou 0";], [#"0 m";], [#"Choix prudent : semelle du bas tenue aux appuis seulement";]), ([#"Charge permanente, hors poids du profilé";], [#"8 kN/m";], [#"Exemple : dalle nue de 16 cm sur 2 m, 2 × 0,16 × 25";]), ([#"Charge d’exploitation";], [#"15 kN/m";], [#"Exemple : stockage, 7,5 kN/m² sur 2 m (EN 1991-1-1, tableau 6.4)";]), ([#"Flèche totale : portée divisée par";], [#"250";], [#"Reprise du béton armé (EN 1992-1-1, 7.4.1) ; l’Eurocode 3 laisse ce choix au projet";]), ([#"Flèche ajoutée : portée divisée par";], [#"500";], [#"Reprise du béton armé (EN 1992-1-1, 7.4.1) ; l’Eurocode 3 laisse ce choix au projet";]), ([#"Nombre de travées";], [#"Deux";], [#"Exemple : à constater sur place";]), ([#"Nuance d’acier";], [#"S235";], [#"Choix prudent : la plus basse des nuances courantes";]), ([#"Semelle du haut tenue sur le côté";], [#"Oui, par le plancher, partout";], [#"Exemple : dalle supposée attachée ; à vérifier sur place";]),))


#dessin-site("continue-ouvrage.svg", [#"L’ouvrage étudié";])


#dessin-site("continue-ouvrage1.svg", [#"L’ouvrage étudié, suite";])


#dessin-site("continue-elev.svg", [#"La poutre et ses appuis";])


#dessin-site("continue-enveloppe.svg", [#"Moments, tous cas réunis";])


#calcul-site(((titre: [#"1. Efforts";]),
  (nom: [#"Charge permanente";], formule: [#"g = γ A + g";#sub[#"saisi";];#", γ = 77 kN/m³";], valeurs: [#"1,148 + 8,00";], resultat: [#"9,15 kN/m";]),
  (nom: [#"Équation des trois moments";], formule: [#"M";#sub[#"i−1";];#" L";#sub[#"i";];#" + 2 M";#sub[#"i";];#" (L";#sub[#"i";];#" + L";#sub[#"i+1";];#") + M";#sub[#"i+1";];#" L";#sub[#"i+1";];#" = −(p";#sub[#"i";];#" L";#sub[#"i";];#"³ + p";#sub[#"i+1";];#" L";#sub[#"i+1";];#"³) / 4";], valeurs: [#"8 combinaisons";], resultat: []),
  (nom: [#"Moment en travée";], formule: [#"le plus grand de toutes les combinaisons";], valeurs: [#"travées chargées : 2 ; permanentes × 1,35";], resultat: [#"75,2 kN·m";]),
  (nom: [#"Moment sur appui";], formule: [#"le plus grand de toutes les combinaisons";], valeurs: [#"B ; travées chargées : 1, 2 ; permanentes × 1,35";], resultat: [#"108,9 kN·m";]),
  (nom: [#"Réactions, bouts puis milieu";], formule: [#"le plus grand de toutes les combinaisons";], valeurs: [], resultat: [#"72,4 ; 217,8 kN";]),
  (titre: [#"2. Section (6.2)";]),
  (nom: [#"Classe de la section";], formule: [#"tableau 5.2";], valeurs: [], resultat: [#"1";]),
  (nom: [#"Moment résistant";], formule: [#"M";#sub[#"c,Rd";];#" = W";#sub[#"pl";];#" f";#sub[#"y";];], valeurs: [#"1 868,7 cm³ × 235 MPa";], resultat: [#"439,1 kN·m";]),
  (nom: [#"Flexion, avec le tranchant au même endroit";], formule: [#"M";#sub[#"Ed";];#" / M";#sub[#"V,Rd";];], valeurs: [#"108,9 / 439,1";], resultat: [#"0,25";]),
  (nom: [#"Effort tranchant";], formule: [#"V";#sub[#"Ed";];#" / (A";#sub[#"v";];#" f";#sub[#"y";];#" / √3)";], valeurs: [#"108,9 / 643,5";], resultat: [#"0,17";]),
  (titre: [#"3. Déversement (6.3.2.2)";]),
  (nom: [#"En travée";], formule: [#"χ";#sub[#"LT";];#" = 1";], valeurs: [#"semelle du haut tenue";], resultat: [#"0,17";]),
  (nom: [#"Près des appuis";], formule: [#"M";#sub[#"Ed";];#" / (χ";#sub[#"LT";];#" M";#sub[#"c,Rd";];#"), C";#sub[#"1";];#" = 1";], valeurs: [#"L = 5,00 m ; M";#sub[#"cr";];#" = 1 442,6 kN·m ; χ";#sub[#"LT";];#" = 0,907";], resultat: [#"0,27";]),
  (titre: [#"4. Âme sur les appuis (EN 1993-1-5, 6 et 7.2)";]),
  (nom: [#"Appuis de bout";], formule: [#"R / F";#sub[#"Rd";];], valeurs: [#"72,4 / 644,2";], resultat: [#"0,11";]),
  (nom: [#"Appuis du milieu";], formule: [#"R / F";#sub[#"Rd";];], valeurs: [#"217,8 / 1 128,2";], resultat: [#"0,19";]),
  (nom: [#"Réaction et moment ensemble";], formule: [#"η";#sub[#"2";];#" + 0,8 η";#sub[#"1";];#" ≤ 1,4";], valeurs: [#"0,193 + 0,8 × 0,248";], resultat: [#"0,391 ; 0,28";]),
  (titre: [#"5. Flèches (7.2.1)";]),
  (nom: [#"Raideur";], formule: [#"E I";#sub[#"y";];], valeurs: [#"210 GPa × 25 166 cm⁴";], resultat: [#"52 848 kN·m²";]),
  (nom: [#"Flèche totale";], formule: [#"w ≤ L / 250";], valeurs: [#"2,2 / 20,0";], resultat: [#"0,11";]),
  (nom: [#"Flèche ajoutée";], formule: [#"w";#sub[#"q";];#" ≤ L / 500";], valeurs: [#"1,6 / 10,0";], resultat: [#"0,16";]),))


#verifs-site((([#"Flexion";], [#"6.2.5 et 6.2.8";], [#"109 pour 439 kN·m";], 0.2480), ([#"Effort tranchant";], [#"6.2.6";], [#"109 pour 643 kN";], 0.1692), ([#"Déversement en travée";], [#"6.3.2.2";], [#"75,2 pour 439 kN·m";], 0.1711), ([#"Déversement près des appuis";], [#"6.3.2.2";], [#"109 pour 398 kN·m";], 0.2733), ([#"Âme sur les appuis de bout";], [#"EC3-1-5, 6";], [#"72,4 pour 644 kN";], 0.1123), ([#"Âme sur les appuis du milieu";], [#"EC3-1-5, 6";], [#"218 pour 1128,2 kN";], 0.1931), ([#"Âme : réaction et moment ensemble";], [#"EC3-1-5, 7.2";], [#"0,391 pour 1,4";], 0.2796), ([#"Flèche totale";], [#"7.2.1";], [#"2,2 pour 20 mm";], 0.1101), ([#"Flèche ajoutée par la charge";], [#"7.2.1";], [#"1,62 pour 10 mm";], 0.1623),))

== #"Ce que cette page ne vérifie pas";

#list([#"Les charges concentrées et les charges différentes d’une travée à l’autre.";], [#"L’enfoncement d’un appui, et les poutres en porte-à-faux.";], [#"Les raboutages, soudés ou boulonnés : voir la page Assemblages.";], [#"La redistribution plastique des moments, qui donnerait un peu plus de marge.";], [#"Les poteaux et les murs qui reçoivent les réactions.";], [#"Les sections de classe 4, la torsion, la fatigue, le feu et le séisme.";])

#"Hypothèses : section constante ; appuis simples, au même niveau ; appuis tenus contre le basculement ; efforts élastiques ; charge permanente à 1,35 ou à 1,0 sur toutes les travées à la fois ; moment uniforme pour le déversement (C";#sub[#"1";];#" = 1).";

#"Sources : EN 1993-1-1:2005 et EN 1993-1-5:2006, lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Équation des trois moments : résistance des matériaux.";

== #"Comment ce calcul est contrôlé";

#"1 503 résultats sont comparés à un second programme, écrit à part, qui calcule les efforts par une autre méthode. L’écart le plus grand est de 0,14 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Continue ou coupée sur l’appui : que choisir pour un renfort ?";

#"Continue, la flèche est bien plus petite. Mais la réaction du milieu augmente d’un quart, et il faut tenir la semelle du bas. Coupée, elle se pose et se calcule plus simplement.";

=== #"Pourquoi le moment sur appui ne dépend-il pas du profilé ?";

#"La section est la même partout : sa raideur se simplifie dans les équations. Un renfort local près de l’appui changerait le partage.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Classe de la section";], [#"EN 1993-1-1:2005, 5.5, tableaux 3.1 et 5.2";], [#"lu en anglais";], [#"Flexion d’un profilé";], [#"EN 1993-1-1:2005, 6.2.5 et 6.2.8";], [#"lu en anglais";], [#"Effort tranchant d’un profilé";], [#"EN 1993-1-1:2005, 6.2.6";], [#"lu en anglais";], [#"Déversement";], [#"EN 1993-1-1:2005, 6.3.2.2, expression (6.56)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Moment critique : méthode de l’énergie, comparée à la note NCCI SN003b.";]], [#"lu en anglais";], [#"Âme sous une charge concentrée";], [#"EN 1993-1-5:2006, 6 et 7.2";], [#"lu en anglais";], [#"Flèches d’un profilé";], [#"EN 1993-1-1:2005, 7.2.1"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’Eurocode ne fixe pas de limite : elle est à choisir pour l’ouvrage.";]], [#"lu en anglais";], [#"Poutre continue : moments, réactions et charges placées par travées";], [#"Équation des trois moments ; travées chargées ou non : EN 1990:2002, 6.4.3.2 et A1.3"; #linebreak();#text(size: 0.9em)[*Écart :* #"La charge permanente prend le même coefficient, 1,35 ou 1,0, sur toutes les travées à la fois.";]], [#"statique ou choix du site";])
