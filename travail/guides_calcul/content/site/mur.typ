// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Mur en pierre ou en brique"; <s-mur>

#vous-etes-ici(<s-mur>)

#ouverture-site("mur", [#"Le mur porte-t-il le plancher qu’on veut charger ? La poutre peut-elle s’appuyer directement dessus ?";], [#"Mur en pierre ou en brique";], [#"Eurocode 0 (EN 1990) ; Eurocode 6 (EN 1996-1-1)";])


#"Un mur ancien est souvent épais, et peu chargé pour son épaisseur. Il casse rarement parce qu’il porte trop, mais parce qu’une charge tombe au mauvais endroit : au bord, ou sur quelques centimètres carrés sous une poutre.";

#"La page vérifie un mur plein, sans acier, tenu en haut et en bas par des planchers.";

== #"Le calcul, pas à pas";

#"Les nombres sont ceux de l’exemple affiché à l’ouverture : un mur de briques de 50 cm, haut de 3,50 m, qui porte un plancher en bois. Les vôtres sont dans « Note de calcul ».";

=== #"1. Que vaut la maçonnerie ?";

#"Un mur est plus faible que ses briques, et plus fort que son mortier.";

#calculs-site((([#"Résistance de la maçonnerie";], [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];#", avec K = 0,55 pour la brique pleine et 0,45 pour la pierre de taille";], [#"f";#sub[#"b";];#" = 12 MPa";#linebreak();#"f";#sub[#"m";];#" = 2 MPa";#linebreak();#"brique pleine : K = 0,55, moins 20 % pour le joint dans l’épaisseur";], [#"0,44 × 12,0";#super[#"0,7";];#" × 2,0";#super[#"0,3";];], [#strong[#"= 3,08 MPa";];]),
  ([#"Résistance de calcul";], [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], [#"f";#sub[#"k";];#" = 3,08 MPa";#linebreak();#"γ";#sub[#"M";];#" = 3";], [#"3,08 / 3,0";], [#strong[#"= 1,028 MPa";];]),))

#"K baisse de 20 % quand un joint de mortier court dans l’épaisseur du mur : c’est le cas dès qu’il y a plus d’une brique dans l’épaisseur.";

=== #"2. De combien les charges sont-elles décalées ?";

#"Le plancher ne s’appuie que sur un bord du mur. La page place sa charge au tiers de l’appui, du côté du vide.";

#calculs-site((([#"Écart de la charge du plancher";], [#"e";#sub[#"f";];#" = t / 2 − a / 3";], [#"t = 50 cm";#linebreak();#"appui a = 20 cm";], [#"50,0 / 2 − 20,0 / 3";], [#strong[#"= 18,3 cm";];]),))

#"Un plancher qui fléchit tourne sur son appui : l’arrière se soulève, et l’arête du mur prend tout. Choisissez alors « plancher fléchi ». L’arête s’écrase sur une petite profondeur, et la charge s’éloigne de l’axe.";

#calculs-site((([#"Profondeur écrasée à l’arête (annexe C)";], [#"x";#sub[#"c";];#" = R / f";#sub[#"d";];#", au plus t / 10 ; puis e";#sub[#"f";];#" = t / 2 − x";#sub[#"c";];#" / 2";], [#"variante : choix « plancher fléchi »";#linebreak();#"R = 1,35 × G = 3 kN/m + 1,5 × Q = 10 kN/m";#linebreak();#"f";#sub[#"d";];#" = 1,028 MPa";], [#"19,1 kN/m / 1,03 MPa ; puis 50 / 2 − 1,9 / 2";], [#strong[#"x";#sub[#"c";];#" = 1,9 cm ; e";#sub[#"f";];#" = 24,1 cm";];]),
  ([#"Défaut de construction";], [#"e";#sub[#"init";];#" = h";#sub[#"ef";];#" / 450, ou le défaut mesuré s’il est plus grand";], [#"h";#sub[#"ef";];#" = 3,50 m";#linebreak();#"défaut mesuré = 0 mm";], [#"max(1000 × 3,50 / 450 ; 0)";], [#strong[#"= 7,8 mm";];]),))

=== #"3. Le mur tient-il sous le plancher ?";

#calculs-site((([#"Réduction en tête";], [#"Φ";#sub[#"i";];#" = 1 − 2 e";#sub[#"i";];#" / t";], [#"e";#sub[#"i";];#" = 5,1 cm";#linebreak();#"t = 50 cm";], [#"1 − 2 × 5,1 / 50,0";], [#strong[#"= 0,795";];]),
  ([#"Mur en tête";], [#"N";#sub[#"Ed";];#" / (Φ";#sub[#"i";];#" t f";#sub[#"d";];#")";], [#"dessus G = 40 kN/m ; Q = 5 kN/m";#linebreak();#"plancher G = 3 kN/m ; Q = 10 kN/m";#linebreak();#"Φ";#sub[#"i";];#" = 0,795 ; f";#sub[#"d";];#" = 1,028 MPa";], [#"80,6 / (0,795 × 0,50 m × 1,028 MPa)";], [#strong[#"= 0,20";];]),))

=== #"4. Et à mi-hauteur, là où il plie ?";

#calculs-site((([#"Élancement";], [#"h";#sub[#"ef";];#" / t, au plus 27";], [#"h";#sub[#"ef";];#" = 3,50 m";#linebreak();#"t = 50 cm";], [#"3,50 / 0,50 = 7,0";], [#strong[#"= 0,26";];]),
  ([#"Réduction à mi-hauteur";], [#"Φ";#sub[#"m";];#", d’après l’élancement et l’écart à l’axe";], [#"e";#sub[#"mk";];#" = 2,5 cm";#linebreak();#"t = 50 cm";], [#"λ = 0,221 ; u = 0,236";], [#strong[#"= 0,875";];]),
  ([#"Mur à mi-hauteur";], [#"N";#sub[#"md";];#" / (Φ";#sub[#"m";];#" t f";#sub[#"d";];#")";], [#"N";#sub[#"md";];#" = 104,2 kN/m";#linebreak();#"Φ";#sub[#"m";];#" = 0,875";#linebreak();#"f";#sub[#"d";];#" = 1,028 MPa";], [#"104,2 / (0,875 × 0,50 m × 1,028 MPa)";], [#strong[#"= 0,23";];]),))

#calculs-site((([#"Mur au pied";], [#"le même calcul, avec tout le poids du mur";], [#"tout le poids du mur :";#linebreak();#"20 kN/m³ × 50 cm × 3,5 m";#linebreak();#"f";#sub[#"d";];#" = 1,028 MPa";], [#"127,8 / (0,900 × 0,50 m × 1,028 MPa)";], [#strong[#"= 0,28";];]),))

=== #"5. La poutre écrase-t-elle son appui ?";

#"Sous une petite surface, la maçonnerie voisine aide : l’Eurocode permet jusqu’à 50 % de plus. La page ne compte pas cette aide pour des moellons.";

#calculs-site((([#"Appui de la poutre";], [#"N";#sub[#"Edc";];#" / (β A";#sub[#"b";];#" f";#sub[#"d";];#")";], [#"P";#sub[#"G";];#" = 10 kN ; P";#sub[#"Q";];#" = 30 kN";#linebreak();#"A";#sub[#"b";];#" = 20 cm × 25 cm";#linebreak();#"β = 1,50 ; f";#sub[#"d";];#" = 1,028 MPa";], [#"58,5 / (1,50 × 500 cm² × 1,028 MPa)";], [#strong[#"= 0,76";];]),
  ([#"Écart de la poutre à l’axe";], [#"e";#sub[#"c";];#" = (t − p";#sub[#"b";];#") / 2, au plus t / 4";], [#"t = 50 cm";#linebreak();#"p";#sub[#"b";];#" = 25 cm";], [#"(50,0 − 25,0) / 2";], [#strong[#"= 12,5 cm";];]),))

#"L’appui doit donc entrer d’au moins la moitié du mur. Sinon, la règle de l’Eurocode ne s’applique plus, et la page répond « hors domaine ».";

== #"Cas particuliers";

=== #"Un mur en moellons";

#"L’Eurocode ne donne pas de formule pour des pierres irrégulières. Choisissez « Moellons », et saisissez une résistance mesurée, par exemple avec des vérins plats. La valeur de 1,5 MPa affichée au départ n’est qu’un exemple.";

=== #"Un mur à deux parements";

#"Beaucoup de murs épais sont faits de deux faces en pierre et d’un remplissage. Si elles ne sont pas liées, chaque face travaille seule. La page ne sait pas le voir : percez ou sondez.";

=== #"Un plancher qui a fléchi";

#list([#strong[#"Une dalle en béton";];#" porte presque toujours sur l’arête dès qu’elle a pris une flèche visible. Choisissez « plancher fléchi ».";], [#strong[#"Des solives en bois";];#" s’écrasent en travers et répartissent mieux. Le choix « plancher fléchi » est alors prudent.";], [#strong[#"Un mur mince, au dernier étage,";];#" y perd le plus : rien au-dessus ne ramène la charge vers l’axe.";])

#"Sur place, cherchez des éclats sous l’arête côté pièce, un jour à l’arrière de l’appui, et une fissure horizontale dehors, au niveau du plancher.";

=== #"Un trumeau entre deux fenêtres";

#"Il porte aussi ce qui passe au-dessus des fenêtres. Divisez toute cette charge par la longueur du trumeau, et saisissez cette longueur.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"L’épaisseur";];#", enduits déduits, à une ouverture ou par un trou.";], [#strong[#"Les fissures, les ventres et les vides";];#" : frapper le mur, tendre un fil à plomb.";], [#strong[#"La hauteur des blocs et l’épaisseur des joints";];#", les plus petites et les plus grandes, sur un mètre de haut.";], [#strong[#"Le mortier";];#" : s’il se gratte à l’ongle, il est très faible.";], [#strong[#"Les appuis";];#" : ouvrir un empochement pour mesurer la profondeur, et voir l’état du bois ou de l’acier.";], [#strong[#"Les attaches";];#" entre plancher et mur.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#"« Chercher un renfort » essaie un appui plus grand sous la poutre, et un plancher posé plus loin dans le mur. L’épaisseur de la platine ou du sommier reste à calculer.";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Appui de la poutre";], [#"Platine plus longue ; sommier en béton ; poteau contre le mur";], [#"Mur en tête ou à mi-hauteur";], [#"Appui plus profond du plancher ; moins de charge ; appui intermédiaire";], [#"Arête écrasée sous le plancher";], [#"Étayer et réduire la flèche ; reculer la charge par une semelle centrée ou une bande souple le long de l’arête";], [#"Élancement";], [#"Attacher les planchers au mur ; mur de refend";], [#"Mur abîmé";], [#"Rejointoyer, reprendre ou injecter, après l’avis d’un ingénieur";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Plancher";


#donnees-site((([#"Épaisseur du mur, sans l’enduit";], [#"50 cm";], [#"Exemple : à mesurer dans une ouverture, sans l’enduit";]), ([#"Hauteur entre sol et plancher";], [#"3,5 m";], [#"Exemple : à mesurer sur place";]), ([#"Longueur du mur, ou du trumeau";], [#"5 m";], [#"Exemple : à mesurer sur place";]), ([#"Faux aplomb ou bombement mesuré";], [#"0 mm";], [#"Exemple : mur d’aplomb ; à contrôler au fil";]), ([#"Résistance des briques ou des pierres fb";], [#"12 MPa";], [#"Exemple : à remplacer par un essai sur des briques prélevées";]), ([#"Résistance du mortier fm";], [#"2 MPa";], [#"Mortiers anciens mesurés : 1,4 à 2,9 MPa (Łątka et Matysek, 2020)";]), ([#"Poids du mur";], [#"20 kN/m³";], [#"Exemple : ordre de grandeur d’une maçonnerie de briques pleines enduite";]), ([#"Coefficient de sécurité γM";], [#"3";], [#"EN 1996-1-1, 2.4.3 : la valeur la plus prudente pour des blocs ordinaires";]), ([#"Blocs : la plus petite hauteur";], [#"0 cm";], [#"Non relevé : ne sert qu’au dessin";]), ([#"Blocs : la plus grande hauteur";], [#"0 cm";], [#"Non relevé : ne sert qu’au dessin";]), ([#"Joints : le plus mince";], [#"0 mm";], [#"Non relevé : ne sert qu’au dessin et à un avertissement";]), ([#"Joints : le plus épais";], [#"0 mm";], [#"Non relevé : ne sert qu’au dessin et à un avertissement";]), ([#"Charge permanente : murs, planchers, toit";], [#"40 kN/m";], [#"Exemple : un étage de mur 0,50 × 3,5 × 20 = 35, plancher et toit 5";]), ([#"Charge variable : planchers, neige";], [#"5 kN/m";], [#"Exemple : 2 kN/m² (étage et toit) sur 2,5 m";]), ([#"Plancher : charge permanente";], [#"3 kN/m";], [#"Exemple : 1,2 kN/m² sur 2,5 m, la moitié d’une portée de 5 m";]), ([#"Plancher : charge d’exploitation";], [#"10 kN/m";], [#"Exemple : salle de réunion, 4 kN/m² sur 2,5 m (EN 1991-1-1, tableau 6.2)";]), ([#"Profondeur d’appui du plancher";], [#"20 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"Maçonnerie";], [#"Briques pleines";], [#"Exemple : à constater sous l’enduit";]), ([#"Joint de mortier dans l’épaisseur";], [#"Oui : plusieurs briques ou pierres dans l’épaisseur";], [#"Exemple : mur de 50 cm, fait de plusieurs briques";]), ([#"Plancher qui tient le mur";], [#"En bois";], [#"Exemple : à constater sur place";]), ([#"Appui du plancher sur le mur";], [#"À plat : charge au tiers de l’appui";], [#"Exemple : plancher posé à plat ; choisir « plancher fléchi » s’il a pris de la flèche";]), ([#"État du mur";], [#"Sain : ni fissure, ni ventre, ni vide";], [#"Exemple : à constater sur place";]),))


#dessin-site("mur-plancher-coupe.svg", [#"Où la charge appuie";])


#dessin-site("mur-plancher-elev.svg", [#"Le mur, vu de face";])


#calcul-site(((titre: [#"1. Résistance de la maçonnerie (3.6.1.2)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];#", K réduit de 20 %";], valeurs: [#"0,44 × 12,0";#super[#"0,7";];#" × 2,0";#super[#"0,3";];], resultat: [#"3,08 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,08 / 3,0";], resultat: [#"1,028 MPa";]),
  (titre: [#"2. Hauteur et écarts (5.5.1)";]),
  (nom: [#"Hauteur de flambement";], formule: [#"h";#sub[#"ef";];#" = ρ";#sub[#"2";];#" h";], valeurs: [#"1,00 × 3,50";], resultat: [#"3,50 m";]),
  (nom: [#"Élancement";], formule: [#"h";#sub[#"ef";];#" / t ≤ 27";], valeurs: [#"3,50 / 0,50 = 7,0";], resultat: [#"0,26";]),
  (nom: [#"Défaut de construction";], formule: [#"e";#sub[#"init";];#" = h";#sub[#"ef";];#" / 450, ou le défaut mesuré s’il est plus grand";], valeurs: [#"max(1000 × 3,50 / 450 ; 0)";], resultat: [#"7,8 mm";]),
  (nom: [#"Écart de la charge du plancher";], formule: [#"e";#sub[#"f";];#" = t / 2 − a / 3";], valeurs: [#"50,0 / 2 − 20,0 / 3";], resultat: [#"18,3 cm";]),
  (titre: [#"3. En tête, sous le plancher (6.1.2)";]),
  (nom: [#"Écart à l’axe, en tête";], formule: [#"e";#sub[#"i";];#" = M";#sub[#"id";];#" / N";#sub[#"id";];#" + e";#sub[#"init";];#" ≥ 0,05 t";], valeurs: [#"1,35 G + 1,5 Q";#sub[#"dessus";];#" + 1,5 Q";#sub[#"plancher";];#" ; max(100 × 3,49 / 80,6 + 0,78 ; 0,05 × 50,0)";], resultat: [#"5,1 cm";]),
  (nom: [#"Réduction en tête";], formule: [#"Φ";#sub[#"i";];#" = 1 − 2 e";#sub[#"i";];#" / t";], valeurs: [#"1 − 2 × 5,1 / 50,0";], resultat: [#"0,795";]),
  (nom: [#"Mur en tête";], formule: [#"N";#sub[#"Ed";];#" / (Φ";#sub[#"i";];#" t f";#sub[#"d";];#")";], valeurs: [#"80,6 / (0,795 × 0,50 m × 1,028 MPa)";], resultat: [#"0,20";]),
  (titre: [#"4. À mi-hauteur (6.1.2 et annexe G)";]),
  (nom: [#"Effort à mi-hauteur";], formule: [#"N";#sub[#"md";];#", avec la moitié du poids du mur";], valeurs: [#"1,35 G + 1,5 Q";#sub[#"dessus";];#" + 1,5 Q";#sub[#"plancher";];#" ; 80,6 + 1,35 × 35,0 / 2";], resultat: [#"104,2 kN/m";]),
  (nom: [#"Écart à l’axe, à mi-hauteur";], formule: [#"e";#sub[#"mk";];#" = M";#sub[#"md";];#" / N";#sub[#"md";];#" + e";#sub[#"init";];#" ≥ 0,05 t";], valeurs: [#"max(100 × 1,75 / 104,2 + 0,78 ; 0,05 × 50,0)";], resultat: [#"2,5 cm";]),
  (nom: [#"Réduction à mi-hauteur";], formule: [#"Φ";#sub[#"m";];#" = (1 − 2 e";#sub[#"mk";];#" / t) e";#super[#"−u²/2";];], valeurs: [#"λ = 0,221 ; u = 0,236";], resultat: [#"0,875";]),
  (nom: [#"Mur à mi-hauteur";], formule: [#"N";#sub[#"md";];#" / (Φ";#sub[#"m";];#" t f";#sub[#"d";];#")";], valeurs: [#"104,2 / (0,875 × 0,50 m × 1,028 MPa)";], resultat: [#"0,23";]),
  (titre: [#"5. Au pied (6.1.2)";]),
  (nom: [#"Mur au pied";], formule: [#"N";#sub[#"Ed";];#" / (Φ t f";#sub[#"d";];#"), avec tout le poids du mur";], valeurs: [#"127,8 / (0,900 × 0,50 m × 1,028 MPa)";], resultat: [#"0,28";]),))


#verifs-site((([#"Mur en tête";], [#"6.1.2";], [#"80,5 pour 409 kN/m";], 0.1970), ([#"Mur à mi-hauteur";], [#"6.1.2 et annexe G";], [#"104 pour 450 kN/m";], 0.2315), ([#"Mur au pied";], [#"6.1.2";], [#"128 pour 463 kN/m";], 0.2762), ([#"Élancement du mur";], [#"5.5.1.4";], [#"7 pour 27";], 0.2593),))


=== #"Plancher et poutre";


Ce qui change dans les données :


#donnees-site((([#"Poutre : réaction permanente";], [#"10 kN";], [#"Exemple : 12 m² de plancher en bois à 0,8 kN/m² environ";]), ([#"Poutre : réaction d’exploitation";], [#"30 kN";], [#"Exemple : 12 m² à 2,5 kN/m²";]), ([#"Appui de la poutre, le long du mur";], [#"20 cm";], [#"Exemple : largeur de la poutre, à mesurer";]), ([#"Appui de la poutre, dans l’épaisseur";], [#"25 cm";], [#"Exemple : à mesurer par un sondage à l’appui";]), ([#"De l’appui au bout du mur le plus proche";], [#"2 m";], [#"Exemple : à mesurer sur place";]), ([#"Écart entre deux poutres";], [#"4 m";], [#"Exemple : à mesurer sur place";]),))


#dessin-site("mur-poutre-coupe.svg", [#"Où la charge appuie";])


#dessin-site("mur-poutre-elev.svg", [#"Le mur, vu de face";])


#calcul-site(((titre: [#"1. Résistance de la maçonnerie (3.6.1.2)";]),
  (nom: [#"Résistance de la maçonnerie";], formule: [#"f";#sub[#"k";];#" = K f";#sub[#"b";];#super[#"0,7";];#" f";#sub[#"m";];#super[#"0,3";];#", K réduit de 20 %";], valeurs: [#"0,44 × 12,0";#super[#"0,7";];#" × 2,0";#super[#"0,3";];], resultat: [#"3,08 MPa";]),
  (nom: [#"Résistance de calcul";], formule: [#"f";#sub[#"d";];#" = f";#sub[#"k";];#" / γ";#sub[#"M";];], valeurs: [#"3,08 / 3,0";], resultat: [#"1,028 MPa";]),
  (titre: [#"2. Hauteur et écarts (5.5.1)";]),
  (nom: [#"Hauteur de flambement";], formule: [#"h";#sub[#"ef";];#" = ρ";#sub[#"2";];#" h";], valeurs: [#"1,00 × 3,50";], resultat: [#"3,50 m";]),
  (nom: [#"Élancement";], formule: [#"h";#sub[#"ef";];#" / t ≤ 27";], valeurs: [#"3,50 / 0,50 = 7,0";], resultat: [#"0,26";]),
  (nom: [#"Défaut de construction";], formule: [#"e";#sub[#"init";];#" = h";#sub[#"ef";];#" / 450, ou le défaut mesuré s’il est plus grand";], valeurs: [#"max(1000 × 3,50 / 450 ; 0)";], resultat: [#"7,8 mm";]),
  (nom: [#"Écart de la charge du plancher";], formule: [#"e";#sub[#"f";];#" = t / 2 − a / 3";], valeurs: [#"50,0 / 2 − 20,0 / 3";], resultat: [#"18,3 cm";]),
  (titre: [#"3. En tête, sous le plancher (6.1.2)";]),
  (nom: [#"Écart à l’axe, en tête";], formule: [#"e";#sub[#"i";];#" = M";#sub[#"id";];#" / N";#sub[#"id";];#" + e";#sub[#"init";];#" ≥ 0,05 t";], valeurs: [#"1,35 G + 1,5 Q";#sub[#"dessus";];#" + 1,5 Q";#sub[#"plancher";];#" + 1,5 Q";#sub[#"poutre";];#" ; max(100 × 3,49 / 80,6 + 0,78 ; 0,05 × 50,0)";], resultat: [#"5,1 cm";]),
  (nom: [#"Réduction en tête";], formule: [#"Φ";#sub[#"i";];#" = 1 − 2 e";#sub[#"i";];#" / t";], valeurs: [#"1 − 2 × 5,1 / 50,0";], resultat: [#"0,795";]),
  (nom: [#"Mur en tête";], formule: [#"N";#sub[#"Ed";];#" / (Φ";#sub[#"i";];#" t f";#sub[#"d";];#")";], valeurs: [#"80,6 / (0,795 × 0,50 m × 1,028 MPa)";], resultat: [#"0,20";]),
  (titre: [#"4. À mi-hauteur (6.1.2 et annexe G)";]),
  (nom: [#"Effort à mi-hauteur";], formule: [#"N";#sub[#"md";];#", avec la moitié du poids du mur et la charge de la poutre étalée";], valeurs: [#"1,35 G + 1,5 Q";#sub[#"dessus";];#" + 1,5 Q";#sub[#"plancher";];#" + 1,5 Q";#sub[#"poutre";];#" ; 80,6 + 26,3 + 1,35 × 35,0 / 2";], resultat: [#"130,5 kN/m";]),
  (nom: [#"Écart à l’axe, à mi-hauteur";], formule: [#"e";#sub[#"mk";];#" = M";#sub[#"md";];#" / N";#sub[#"md";];#" + e";#sub[#"init";];#" ≥ 0,05 t";], valeurs: [#"max(100 × 3,39 / 130,5 + 0,78 ; 0,05 × 50,0)";], resultat: [#"3,4 cm";]),
  (nom: [#"Réduction à mi-hauteur";], formule: [#"Φ";#sub[#"m";];#" = (1 − 2 e";#sub[#"mk";];#" / t) e";#super[#"−u²/2";];], valeurs: [#"λ = 0,221 ; u = 0,243";], resultat: [#"0,840";]),
  (nom: [#"Mur à mi-hauteur";], formule: [#"N";#sub[#"md";];#" / (Φ";#sub[#"m";];#" t f";#sub[#"d";];#")";], valeurs: [#"130,5 / (0,840 × 0,50 m × 1,028 MPa)";], resultat: [#"0,30";]),
  (titre: [#"5. Au pied (6.1.2)";]),
  (nom: [#"Mur au pied";], formule: [#"N";#sub[#"Ed";];#" / (Φ t f";#sub[#"d";];#"), avec tout le poids du mur";], valeurs: [#"154,1 / (0,900 × 0,50 m × 1,028 MPa)";], resultat: [#"0,33";]),
  (titre: [#"6. Appui de la poutre (6.1.3)";]),
  (nom: [#"Charge de la poutre";], formule: [#"N";#sub[#"Edc";];#" = 1,35 P";#sub[#"G";];#" + 1,5 P";#sub[#"Q";];], valeurs: [#"1,35 × 10,0 + 1,5 × 30,0";], resultat: [#"58,5 kN";]),
  (nom: [#"Longueur de diffusion";], formule: [#"l";#sub[#"efm";];#" = l";#sub[#"b";];#" + h / √3, au plus jusqu’aux bouts du mur et à la poutre voisine";], valeurs: [], resultat: [#"2,22 m";]),
  (nom: [#"Majoration sous l’appui";], formule: [#"β = (1 + 0,3 a";#sub[#"1";];#" / h) (1,5 − 1,1 A";#sub[#"b";];#" / A";#sub[#"ef";];#")";], valeurs: [#"min(max((1 + 0,3 × 2,00 / 3,50) × (1,5 − 1,1 × 0,045) ; 1) ; 1,500)";], resultat: [#"1,50";]),
  (nom: [#"Écart de la poutre à l’axe";], formule: [#"e";#sub[#"c";];#" = (t − p";#sub[#"b";];#") / 2 ≤ t / 4";], valeurs: [#"(50,0 − 25,0) / 2";], resultat: [#"12,5 cm";]),
  (nom: [#"Appui de la poutre";], formule: [#"N";#sub[#"Edc";];#" / (β A";#sub[#"b";];#" f";#sub[#"d";];#")";], valeurs: [#"58,5 / (1,50 × 500 cm² × 1,028 MPa)";], resultat: [#"0,76";]),))


#verifs-site((([#"Mur en tête";], [#"6.1.2";], [#"80,5 pour 409 kN/m";], 0.1970), ([#"Mur à mi-hauteur";], [#"6.1.2 et annexe G";], [#"131 pour 432 kN/m";], 0.3024), ([#"Mur au pied";], [#"6.1.2";], [#"154 pour 463 kN/m";], 0.3332), ([#"Élancement du mur";], [#"5.5.1.4";], [#"7 pour 27";], 0.2593), ([#"Appui de la poutre";], [#"6.1.3";], [#"58,5 pour 77,1 kN";], 0.7586),))

== #"Ce que cette page ne vérifie pas";

#list([#"Le vent, la poussée des terres, d’une voûte ou d’une charpente, et le séisme.";], [#"Les arcs et les voûtes : voir la page ";#link("https://regrain.fr/calcdiag/arc/")[#"Arc, voûte";];#". Un linteau en béton armé a sa propre page, Linteau.";], [#"Un mur libre en haut, ou un plancher qui n’est pas attaché au mur.";], [#"Les saignées, les conduits de cheminée, les murs creux.";], [#"L’eau, le gel et le feu.";], [#"La fondation : voir l’onglet Semelle filante.";])

#"Hypothèses : charge d’au-dessus dans l’axe du mur ; mur tenu en haut et en bas ; moment nul au pied ; E = 1 000 f";#sub[#"k";];#". Les murs de refend ne sont pas comptés, ce qui est prudent.";

#"Sources : EN 1996-1-1:2005, lue en anglais avec ses valeurs conseillées. L’annexe nationale française n’a pas été lue : elle peut changer K et γ";#sub[#"M";];#". Mortiers anciens : Łątka et Matysek, ";#emph[#"Materials";];#", 2020 ; Matysek et Witkowski, ";#emph[#"Materials";];#", 2025. Classes de chaux : EN 459-1, d’après la fiche 21 de la Mineral Products Association.";

== #"Comment ce calcul est contrôlé";

#"2 493 résultats sont comparés à un second programme, écrit à part. L’écart le plus grand est de 0,00 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Quelle résistance prendre pour un mortier de chaux ?";

#"Sans essai, 2 MPa, avec un doute de 1 à 4. Des mesures faites dans des bâtiments anciens de Cracovie donnent 1,4 à 2,9 MPa ; une autre étude, 6 MPa au plus dans les parties d’origine. Une valeur de 4 MPa convient plutôt à un mortier récent de chaux hydraulique : la classe NHL 3,5 donne de 3,5 à 10 MPa, mais en laboratoire.";

=== #"Le mur est fissuré. Puis-je quand même calculer ?";

#"Le calcul s’affiche, mais la page ne dira jamais « vérifié ». Une fissure veut dire que le mur ne travaille plus comme prévu : il faut d’abord en trouver la cause.";

=== #"Pourquoi une charge plus lourde au-dessus peut-elle aider ?";

#"Elle ramène l’effort vers l’axe du mur. C’est pourquoi la page essaie aussi le cas où cette charge est plus faible que prévu.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Résistance d’une maçonnerie en compression";], [#"EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.";]], [#"lu en anglais";], [#"Hauteur de flambement et élancement d’un mur";], [#"EN 1996-1-1:2005, 5.5.1.1, 5.5.1.2 et 5.5.1.4"; #linebreak();#text(size: 0.9em)[*Écart :* #"Les murs de refend ne sont pas comptés : c’est prudent.";]], [#"lu en anglais";], [#"Place de la charge du plancher sur le mur";], [#"Appui triangulaire : charge au tiers de la profondeur"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Pour un plancher resté à plat. S’il a fléchi, choisir « plancher fléchi ».";]], [#"statique ou choix du site";], [#"Plancher fléchi : arête du mur écrasée";], [#"EN 1996-1-1:2005, annexe C, (5) et figure C.2"; #linebreak();#text(size: 0.9em)[*Écart :* #"L’annexe l’admet quand l’écart calculé dépasse 0,45 t ; le site l’applique au choix de l’utilisateur, et vérifie en plus la pression sur tout l’appui.";]], [#"lu en anglais";], [#"Mur comprimé, en tête, à mi-hauteur et au pied";], [#"EN 1996-1-1:2005, 6.1.2, expressions (6.2) à (6.8), et annexe G"; #linebreak();#text(size: 0.9em)[*Écart :* #"Moment supposé nul au pied, donc moitié moindre à mi-hauteur. Les charges permanentes sont aussi essayées à 1,0.";]], [#"lu en anglais";], [#"Charge concentrée sur un mur";], [#"EN 1996-1-1:2005, 6.1.3, expressions (6.9) à (6.11)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Aucune majoration pour des moellons ou une maçonnerie de résistance saisie.";]], [#"lu en anglais";])
