// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Plancher en bois : solives, poutre et appuis"; <s-plancherbois>

#vous-etes-ici(<s-plancherbois>)

#ouverture-site("plancherbois", [#"Un plancher en bois tient-il de bout en bout : les solives, la poutre qui les porte, leurs appuis, et le mur ?";], [#"Plancher en bois : solives, poutre et appuis";], [#"Eurocode 0 (EN 1990) ; Eurocode 5 (EN 1995-1-1) ; Eurocode 6 (EN 1996-1-1)";])


#"Un plancher ancien cède rarement où on l’attend. Une solive peut être assez forte et son appui trop court. Une poutre peut porter les solives, mais écraser le mur.";

#"La page suit la charge de haut en bas : les solives, la poutre, leurs contacts, puis le mur. Elle vérifie aussi que le plancher ne tremble pas trop sous les pas.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux de l’exemple affiché à l’ouverture. Les vôtres sont dans « Note de calcul ».";

=== #"1. Les solives";

#"Chaque solive porte la bande de plancher qui l’entoure.";

#calculs-site((([#"Moment maximal";], [#"M";#sub[#"Ed";];#" = (1,35 g + 1,5 q) L² / 8";], [#"L = 4 m ; écart = 45 cm";#linebreak();#"g = 0,281 kN/m";#linebreak();#"q = 1,5 kN/m² × 45 cm";], [#"1,392 × 4,00² / 8";], [#strong[#"= 2,78 kN·m";];]),))

#astuce-exemple[#"M";#sub[#"Ed";];#" = 2,78 kN·m. Taux en flexion : ";#strong[#"0,50";];#" ; flèche finale : 0,46.";]

=== #"2. Une solive entaillée";

#"Pour loger une solive, on la coupe parfois en bas, au bout. Le bois travaille alors en traction en travers des fibres, et se fend.";

#calculs-site((([#"Cisaillement dans l’entaille";], [#"τ";#sub[#"d";];#" ≤ k";#sub[#"v";];#" f";#sub[#"v,d";];#", avec k";#sub[#"v";];#" = 5 / (√h (√(α (1 − α)) + 0,8 (x / h) √(1 / α − α²))) et α = h";#sub[#"ef";];#" / h";], [#"hauteur gardée : 14 cm, pour montrer l’effet";#linebreak();#"h = 20 cm ; x = 5 cm";], [#"k";#sub[#"v";];#" = 0,54";], [#strong[#"= 0,52";];]),))

#astuce-exemple[#"En gardant 14 cm sur 20 : k";#sub[#"v";];#" = 0,54. Le taux de cisaillement passe de 0,20 à ";#strong[#"0,52";];#".";]

=== #"3. La poutre";

#calculs-site((([#"Largeur de plancher portée";], [#"la moitié de la portée des solives, de chaque côté";], [#"portée des solives = 4 m";#linebreak();#"solives des deux côtés";], [#"2 × 4,00 / 2";], [#strong[#"= 4,00 m";];]),))

#astuce-exemple[#"Bande de 4,00 m. Taux en flexion : ";#strong[#"0,77";];#" ; flèche finale : 0,50.";]

#"Des solives d’un seul tenant chargent plus la poutre : 25 % de plus, à cause de leur continuité.";

=== #"4. Les contacts et le mur";

#"Le bois est tendre en travers de ses fibres. On vérifie les deux pièces : la solive qui s’écrase sur la poutre, et la poutre qui s’écrase sous la solive.";

#calculs-site((([#"Mur sous la poutre";], [#"V";#sub[#"Ed";];#" / (b";#sub[#"p";];#" a";#sub[#"p";];#") ≤ f";#sub[#"k";];#" / γ";#sub[#"M";];], [#"b";#sub[#"p";];#" = 22 cm ; a";#sub[#"p";];#" = 20 cm";#linebreak();#"f";#sub[#"k";];#" = 2 MPa ; γ";#sub[#"M";];#" = 3";], [#"28,6 kN / (22,0 cm × 20,0 cm) ; 0,651 / 0,667 MPa";], [#strong[#"= 0,98";];]),))

=== #"5. Les vibrations";

#"Un plancher assez solide peut rester désagréable. L’Eurocode 5 demande trois choses, plancher vide : une fréquence de plus de 8 Hz, une petite flèche sous 1 kN, et une vitesse limitée après un choc.";

#calculs-site((([#"Première fréquence";], [#"f";#sub[#"1";];#" = π / (2 L²) √((EI)";#sub[#"ℓ";];#" / m)";], [#"L = 4 m";#linebreak();#"(EI)";#sub[#"ℓ";];#" : solives, par mètre de largeur";#linebreak();#"m : plancher sans personne, en kg/m²";], [#"π / (2 × 4,00²) × √(1 000 000 / 63,6)";], [#strong[#"= 12,3 Hz";];]),))

#astuce-exemple[#"f";#sub[#"1";];#" = 12,3 Hz ; flèche sous 1 kN : 1,28 mm, pour 2 admis.";]

== #"Cas particuliers";

=== #"Pas de poutre";

#"Choisissez « Non : solives de mur à mur ». Seules les solives, et leurs vibrations, sont vérifiées.";

=== #"Des solives sur une poutre en acier";

#"Vérifiez les solives ici, sans poutre. Puis reportez leur charge dans la page Poutre en profilé.";

=== #"Moins de 8 Hz";

#"L’Eurocode renvoie à une étude particulière. La page le signale comme un dépassement, car elle ne sait pas la faire.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"Les bouts des solives et de la poutre";];#", dans le mur : c’est là que le bois pourrit.";], [#strong[#"Les entailles";];#" : hauteur gardée, fissure horizontale à l’angle.";], [#strong[#"L’écart entre les solives";];#", et leur plus petite section.";], [#strong[#"Les solives filantes ou coupées";];#" au-dessus de la poutre.";], [#strong[#"Le mur sous la poutre";];#" : pierre d’appui, fissures, vide derrière l’enduit.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Solives, flexion ou flèche";], [#"Moins de charge ; solives ajoutées entre les anciennes ; solives doublées";], [#"Entaille";], [#"Étrier ou sabot qui reprend toute la hauteur ; vis de renfort en travers, à calculer";], [#"Appui trop court";], [#"Lambourde ou sabot contre le mur";], [#"Poutre";], [#"Poteau intermédiaire ; poutre moisée, voir la page ";#link("https://regrain.fr/calcdiag/solive/")[#"Poutre, solive";];], [#"Mur sous la poutre";], [#"Pierre ou plaque d’appui plus large ; voir la page ";#link("https://regrain.fr/calcdiag/mur/")[#"Mur et appui de poutre";];], [#"Vibrations";], [#"Planches vissées sur chaque solive ; entretoises ; panneau ajouté ; portée réduite";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


#donnees-site((([#"Portée des solives";], [#"4 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Écart entre solives, d’axe en axe";], [#"45 cm";], [#"Exemple : à mesurer d’axe en axe, garder le plus grand écart";]), ([#"Largeur des solives";], [#"7,5 cm";], [#"Exemple : à mesurer, garder la solive la plus faible";]), ([#"Hauteur des solives";], [#"20 cm";], [#"Exemple : à mesurer, garder la solive la plus faible";]), ([#"Appui des solives sur le mur";], [#"10 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"Solives entaillées à l’appui : hauteur gardée, ou 0";], [#"0 cm";], [#"Exemple : solives sans entaille";]), ([#"Portée de la poutre";], [#"4,5 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Largeur de la poutre";], [#"22 cm";], [#"Exemple : à mesurer, bois sain seulement";]), ([#"Hauteur de la poutre";], [#"32 cm";], [#"Exemple : à mesurer, bois sain seulement";]), ([#"Appui de la poutre sur le mur";], [#"20 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"Résistance de la maçonnerie fk";], [#"2 MPa";], [#"Exemple : à calculer dans la page Mur";]), ([#"Coefficient de sécurité γM";], [#"3";], [#"EN 1996-1-1, 2.4.3 : la valeur la plus prudente pour des blocs ordinaires";]), ([#"Charge permanente, hors poids du bois porteur";], [#"0,5 kN/m²";], [#"Exemple : planches 0,1 kN/m², plafond et sol 0,4";]), ([#"Charge d’exploitation";], [#"1,5 kN/m²";], [#"Habitation (EN 1991-1-1, tableau 6.2 : 1,5 à 2 kN/m²)";]), ([#"Part de longue durée ψ₂";], [#"0,3";], [#"EN 1990, tableau A1.1 : habitation";]), ([#"Épaisseur des planches ou du panneau";], [#"22 mm";], [#"Exemple : à mesurer dans un percement";]), ([#"Module E des planches, en travers des solives";], [#"9000 MPa";], [#"Classe C18 (EN 338) : planches en résineux courant";]), ([#"Largeur du plancher";], [#"4,5 m";], [#"Exemple : largeur de la pièce, égale à la portée de la poutre";]), ([#"Souplesse admise a";], [#"2 mm/kN";], [#"EN 1995-1-1, 7.3.3 : de 0,5 à 4 mm par kN ; valeur du milieu";]), ([#"Bois attaqué, par face";], [#"0 mm";], [#"Exemple : bois supposé sain";]), ([#"Flèche instantanée : portée divisée par";], [#"300";], [#"EN 1995-1-1, tableau 7.2 : de 300 à 500";]), ([#"Flèche finale : portée divisée par";], [#"200";], [#"EN 1995-1-1, tableau 7.2 : de 150 à 300";]), ([#"Une poutre porte-t-elle les solives ?";], [#"Oui";], [#"Exemple : à constater sur place";]), ([#"Solives posées sur la poutre";], [#"Des deux côtés";], [#"Exemple : à constater sur place";]), ([#"Solives au-dessus de la poutre";], [#"Coupées : deux pièces";], [#"Exemple : à constater au-dessus de la poutre";]), ([#"Bois des solives";], [#"C18, résineux courant";], [#"Choix prudent pour un résineux non classé";]), ([#"Bois de la poutre";], [#"C18, résineux courant";], [#"Choix prudent pour un résineux non classé";]), ([#"Milieu";], [#"Local chauffé (classe 1)";], [#"Exemple : logement chauffé";]), ([#"Usage du plancher";], [#"Logement, bureau (moyen terme)";], [#"EN 1995-1-1, 2.3.1.2 : charge d’exploitation d’un plancher";]), ([#"Appui de la poutre";], [#"Un mur en maçonnerie";], [#"Exemple : à constater sur place";]), ([#"Vérifier les vibrations";], [#"Oui : logement ou bureau";], [#"Exemple : logement, où les vibrations gênent";]),))


#dessin-site("plancherbois-ouvrage.svg", [#"L’ouvrage étudié";])


#dessin-site("plancherbois-ouvrage1.svg", [#"L’ouvrage étudié, suite";])


#dessin-site("plancherbois-dessus.svg", [#"Le plancher vu de dessus";])


#dessin-site("plancherbois-coupe.svg", [#"L’appui des solives";])


#calcul-site(((titre: [#"1. Une solive (6.1)";]),
  (nom: [#"Durée de la charge et milieu";], formule: [#"k";#sub[#"mod";];#" / γ";#sub[#"M";];], valeurs: [#"0,80 / 1,3";], resultat: [#"0,615";]),
  (nom: [#"Charge permanente, poids propre compris";], formule: [#"g";#sub[#"s";];#" = g e + ρ b h ; q";#sub[#"s";];#" = q e";], valeurs: [#"0,50 × 0,45 + 0,056";], resultat: [#"0,281 kN/m";]),
  (nom: [#"Charge majorée";], formule: [#"p = 1,35 g + 1,5 q";], valeurs: [#"1,35 × 0,281 + 1,5 × 0,675";], resultat: [#"1,392 kN/m";]),
  (nom: [#"Moment maximal";], formule: [#"M";#sub[#"Ed";];#" = p L² / 8";], valeurs: [#"1,392 × 4,00² / 8";], resultat: [#"2,78 kN·m";]),
  (nom: [#"Flexion";], formule: [#"σ";#sub[#"m";];#" / f";#sub[#"m,d";];#" ; W = b h² / 6";], valeurs: [#"W = 500 cm³ ; 5,57 / 11,08 MPa";], resultat: [#"0,50";]),
  (nom: [#"Cisaillement";], formule: [#"1,5 V / (0,67 b h) / f";#sub[#"v,d";];], valeurs: [#"V = 2,78 kN ; 0,42 / 2,09 MPa";], resultat: [#"0,20";]),
  (nom: [#"Appui sur le mur";], formule: [#"V / (b l";#sub[#"ef";];#") / f";#sub[#"c,90,d";];], valeurs: [#"2,78 kN / (7,5 cm × 13,0 cm) ; 0,29 / 1,35 MPa";], resultat: [#"0,21";]),
  (nom: [#"Flèches";], formule: [#"w";#sub[#"inst";];#" ≤ L / l";#sub[#"I";];#" ; w";#sub[#"fin";];#" ≤ L / l";#sub[#"F";];], valeurs: [#"7,1 / 13,3 mm ; 9,2 / 20,0 mm";], resultat: [#"0,53 ; 0,46";]),
  (titre: [#"2. La poutre";]),
  (nom: [#"Largeur de plancher portée";], formule: [#"B = 2 × L";#sub[#"s";];#" / 2";], valeurs: [#"2 × 4,00 / 2";], resultat: [#"4,00 m";]),
  (nom: [#"Charge permanente de la poutre";], formule: [#"g";#sub[#"p";];#" = B g";#sub[#"s";];#" / e + ρ b h";], valeurs: [#"4,000 × 0,281 / 0,45 + 0,262";], resultat: [#"2,76 kN/m";]),
  (nom: [#"Charge majorée";], formule: [#"p = 1,35 g + 1,5 q";], valeurs: [#"1,35 × 2,759 + 1,5 × 6,000";], resultat: [#"12,725 kN/m";]),
  (nom: [#"Moment maximal";], formule: [#"M";#sub[#"Ed";];#" = p L² / 8";], valeurs: [#"12,725 × 4,50² / 8";], resultat: [#"32,21 kN·m";]),
  (nom: [#"Flexion";], formule: [#"σ";#sub[#"m";];#" / f";#sub[#"m,d";];#" ; W = b h² / 6";], valeurs: [#"W = 3 755 cm³ ; 8,58 / 11,08 MPa";], resultat: [#"0,77";]),
  (nom: [#"Cisaillement";], formule: [#"1,5 V / (0,67 b h) / f";#sub[#"v,d";];], valeurs: [#"V = 28,63 kN ; 0,91 / 2,09 MPa";], resultat: [#"0,44";]),
  (nom: [#"Appui sur le mur";], formule: [#"V / (b l";#sub[#"ef";];#") / f";#sub[#"c,90,d";];], valeurs: [#"28,63 kN / (22,0 cm × 23,0 cm) ; 0,57 / 1,35 MPa";], resultat: [#"0,42";]),
  (nom: [#"Flèches";], formule: [#"w";#sub[#"inst";];#" ≤ L / l";#sub[#"I";];#" ; w";#sub[#"fin";];#" ≤ L / l";#sub[#"F";];], valeurs: [#"8,7 / 15,0 mm ; 11,4 / 22,5 mm";], resultat: [#"0,58 ; 0,50";]),
  (titre: [#"3. Les contacts et le mur";]),
  (nom: [#"Solive écrasée sur la poutre";], formule: [#"R / (b";#sub[#"s";];#" l";#sub[#"ef";];#") / f";#sub[#"c,90,d";];], valeurs: [#"2,78 kN / (7,5 cm × 14,0 cm) ; 0,27 / 1,35 MPa";], resultat: [#"0,20";]),
  (nom: [#"Poutre écrasée sous la solive";], formule: [#"R / (l (b";#sub[#"s";];#" + 6 cm)) / f";#sub[#"c,90,d";];], valeurs: [#"2,78 kN / (11,0 cm × 13,5 cm) ; 0,19 / 1,35 MPa";], resultat: [#"0,14";]),
  (nom: [#"Mur sous la poutre";], formule: [#"V";#sub[#"Ed";];#" / (b";#sub[#"p";];#" a";#sub[#"p";];#") / (f";#sub[#"k";];#" / γ";#sub[#"M";];#")";], valeurs: [#"28,6 kN / (22,0 cm × 20,0 cm) ; 0,651 / 0,667 MPa";], resultat: [#"0,98";]),
  (titre: [#"4. Les vibrations (7.3.3)";]),
  (nom: [#"Masse du plancher vide";], formule: [#"m = g";#sub[#"s";];#" / (e × 9,81)";], valeurs: [#"0,281 kN/m / 0,45 m";], resultat: [#"63,6 kg/m²";]),
  (nom: [#"Raideurs, le long et en travers des solives";], formule: [#"(EI)";#sub[#"ℓ";];#" = E b h³ / (12 e) ; (EI)";#sub[#"b";];#" = E";#sub[#"p";];#" t³ / 12";], valeurs: [], resultat: [#"1 000 ; 7,99 kN·m²/m";]),
  (nom: [#"Première fréquence";], formule: [#"f";#sub[#"1";];#" = π / (2 L²) √((EI)";#sub[#"ℓ";];#" / m)";], valeurs: [#"π / (2 × 4,00²) × √(1 000 000 / 63,6)";], resultat: [#"12,3 Hz";]),
  (nom: [#"Flèche sous 1 kN";], formule: [#"w ≤ a";], valeurs: [#"plaque raide dans les deux sens, sans dépasser une solive seule";], resultat: [#"1,28 / 2,00 mm/kN";]),
  (nom: [#"Nombre de modes sous 40 Hz";], formule: [#"n";#sub[#"40";];#", expression (7.7)";], valeurs: [], resultat: [#"6,62";]),
  (nom: [#"Vitesse après un choc";], formule: [#"v = 4 (0,4 + 0,6 n";#sub[#"40";];#") / (m B L + 200)";], valeurs: [#"4 × (0,4 + 0,6 × 6,62) / (63,6 × 4,50 × 4,00 + 200)";], resultat: [#"0,0130 m/(N·s²)";]),
  (nom: [#"Vitesse admise";], formule: [#"b";#super[#"(f";#sub[#"1";];#" ζ − 1)";];#", ζ = 0,01";], valeurs: [#"b = 80";], resultat: [#"0,0214 m/(N·s²)";]),))


#verifs-site((([#"Flexion";], [#"6.1.6";], [#"5,57 pour 11,1 MPa";], 0.5026), ([#"Cisaillement";], [#"6.1.7";], [#"0,415 pour 2,09 MPa";], 0.1986), ([#"Appui sur le mur";], [#"6.1.5";], [#"0,285 pour 1,35 MPa";], 0.2109), ([#"Flèche instantanée";], [#"7.2";], [#"7,08 pour 13,3 mm";], 0.5311), ([#"Flèche finale";], [#"7.2";], [#"9,23 pour 20 mm";], 0.4615), ([#"Appui sur la poutre";], [#"6.1.5";], [#"0,265 pour 1,35 MPa";], 0.1958), ([#"Flexion";], [#"6.1.6";], [#"8,58 pour 11,1 MPa";], 0.7745), ([#"Cisaillement";], [#"6.1.7";], [#"0,911 pour 2,09 MPa";], 0.4352), ([#"Appui sur le mur";], [#"6.1.5";], [#"0,566 pour 1,35 MPa";], 0.4180), ([#"Flèche instantanée";], [#"7.2";], [#"8,65 pour 15 mm";], 0.5767), ([#"Flèche finale";], [#"7.2";], [#"11,4 pour 22,5 mm";], 0.5045), ([#"Écrasement sous les solives";], [#"6.1.5";], [#"0,187 pour 1,35 MPa";], 0.1384), ([#"Mur sous la poutre";], [#"EC6, 6.1.3";], [#"0,651 pour 0,667 MPa";], 0.9761), ([#"Fréquence, au moins 8 Hz";], [#"7.3.3 (1)";], [#"8 pour 12,3 Hz";], 0.6500), ([#"Souplesse sous 1 kN";], [#"7.3.3 (2)";], [#"1,28 pour 2 mm/kN";], 0.6418), ([#"Vitesse après un choc";], [#"7.3.3 (2)";], [#"13 pour 21,4 mm/(N·s²)";], 0.6062),))

== #"Ce que cette page ne vérifie pas";

#list([#"Le déversement de la poutre, si les solives ne la tiennent pas.";], [#"Les charges concentrées : poêle, baignoire, cloison lourde posée sur une solive.";], [#"Les sabots, étriers, tenons et mortaises, clous et vis.";], [#"Le mur sous toute sa charge : seul l’écrasement local sous la poutre est vérifié.";], [#"L’attaque du bois par les insectes et les champignons, autrement que par l’épaisseur saisie.";], [#"Le plancher comme contreventement du bâtiment, le feu et le séisme.";])

#"Hypothèses : pièces sur appuis simples ; solives assez nombreuses pour charger la poutre comme une charge répartie ; bois sec à la pose ; amortissement de 1 % pour les vibrations. La flèche sous 1 kN n’a pas de formule dans l’Eurocode 5 : la page prend une plaque raide dans les deux sens, sans dépasser la flèche d’une solive seule. C’est un choix du site.";

#"Sources : EN 1995-1-1:2004+A1:2008, lue en anglais avec ses valeurs conseillées, figure 7.2 comprise ; annexe nationale non lue. Elle peut changer les limites de flèche et de vibration.";

== #"Comment ce calcul est contrôlé";

#"4 104 résultats sont comparés à un second programme, écrit à part. L’écart le plus grand est de 0,01 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Pourquoi mon plancher tremble-t-il, alors qu’il tient ?";

#"La solidité et le confort sont deux questions. Des solives longues et souples peuvent porter la charge et vibrer à chaque pas. Regardez la ligne « Souplesse sous 1 kN ».";

=== #"Quelle valeur choisir pour la souplesse a ?";

#"2 mm par kN est une valeur moyenne. Prenez 1 pour un plancher de qualité, et jusqu’à 4 si l’usage accepte un plancher souple.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Charge concentrée sur un mur";], [#"EN 1996-1-1:2005, 6.1.3, expressions (6.9) à (6.11)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Aucune majoration pour des moellons ou une maçonnerie de résistance saisie.";]], [#"lu en anglais";], [#"Durée de la charge, humidité, fluage du bois";], [#"EN 1995-1-1:2004+A1:2008, 2.3.2.2, tableaux 2.3, 3.1 et 3.2";], [#"lu en anglais";], [#"Bois : flexion, cisaillement, appui";], [#"EN 1995-1-1:2004+A1:2008, 3.2, 6.1.5, 6.1.6 et 6.1.7"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Classes C18 et C24 lues dans un guide du Codifab, D24 dans un cours de l’université technique de Poznań qui reproduit le tableau de l’EN 338:2016 ; pas dans la norme elle-même.";]], [#"lu en anglais";], [#"Flèches du bois";], [#"EN 1995-1-1:2004+A1:2008, 2.2.3 et 7.2";], [#"lu en anglais";], [#"Bois entaillé à l’appui";], [#"EN 1995-1-1:2004+A1:2008, 6.5.2, expressions (6.60) à (6.63)";], [#"lu en anglais";], [#"Vibrations d’un plancher en bois";], [#"EN 1995-1-1:2004+A1:2008, 7.3.1 et 7.3.3, expressions (7.3) à (7.7), figure 7.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Amortissement de 1 %, valeur conseillée. Relation entre a et b lue sur la figure 7.2.";]], [#"lu en anglais";], [#"Flèche d’un plancher en bois sous 1 kN";], [#"Plaque plus raide dans un sens que dans l’autre"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"L’EN 1995-1-1 fixe la limite, pas la façon de calculer cette flèche.";] #linebreak();#text(size: 0.9em)[*Écart :* #"Raideur en torsion négligée ; flèche limitée à celle d’une solive seule.";]], [#"statique ou choix du site";])
