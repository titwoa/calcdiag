// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Tenue au feu, béton armé et bois"; <s-feu>

#vous-etes-ici(<s-feu>)

#ouverture-site("feu", [#"Combien de temps une dalle, une poutre ou un poteau tient-il dans un incendie normalisé ?";], [#"Tenue au feu, béton armé et bois";], [#"Eurocode 2 (EN 1992-1-2) ; Eurocode 5 (EN 1995-1-2)";])


#"Dans un incendie, le béton protège ses aciers et le bois se protège par son propre charbon. Tout dépend donc d’une épaisseur : celle du béton autour des barres, ou celle du bois qui brûlera.";

#"La page répond pour un feu normalisé, celui des essais. Elle ne dit pas quelle durée le règlement exige pour votre bâtiment.";

== #"Le calcul, pas à pas";

=== #"1. Une dalle ou une poutre en béton";

#"Un acier chauffé perd sa résistance : l’Eurocode ne compte plus que 60 % à 500 °C, dans ses tableaux. L’Eurocode donne, pour chaque durée, la distance qui garde les barres sous cette température.";

#calculs-site((([#"Distance demandée";], [#"celle du tableau, plus Δa = 0,1 (500 − θ";#sub[#"cr";];#")";], [#"dalle de 150 mm, 1 heure";#linebreak();#"θ";#sub[#"cr";];#" = 497 °C";#linebreak();#"barres à 30 mm";], [#"20 + 0,3";], [#strong[#"= 20,3 mm ; 0,68";];]),
  ([#"Distance demandée";], [], [#"poutre de 250 mm de large, 1 heure";#linebreak();#"barres à 30 mm";], [#"max(10 ; 27,5 + 0,3)";], [#strong[#"= 27,8 mm ; 0,93";];]),))

#"Des barres peu tendues supportent plus de 500 °C : la distance diminue, pour une poutre. Pour une dalle, la page ne prend pas cet avantage.";

=== #"2. Un poteau";

#"Le tableau croise la charge et la durée. Il ne vaut que dans un bâtiment contreventé, pour un poteau court et peu décentré.";

#astuce-exemple[#"Poteau de 25 × 40 cm, chargé à moitié, pour 1 heure : 33,5 mm demandés. Taux : ";#strong[#"1,12";];#".";]

=== #"3. Une poutre en bois";

#"Le bois brûle à vitesse connue. Sous le charbon, une couche chaude ne porte plus rien : on retire 7 mm de plus.";

#calculs-site((([#"Épaisseur perdue pour le calcul";], [#"d";#sub[#"ef";];#" = β";#sub[#"n";];#" t + 7 mm";], [#"β";#sub[#"n";];#" = 0,8 mm/min, résineux massif";#linebreak();#"t = 60 min";], [#"48,0 + 1,00 × 7";], [#strong[#"= 55,0 mm";];]),
  ([#"Flexion";], [#"M";#sub[#"fi";];#" / W";#sub[#"ef";];#" ≤ k";#sub[#"fi";];#" f";#sub[#"m,k";];], [#"b = 20 cm ; h = 30 cm";#linebreak();#"reste : 90 × 245 mm";#linebreak();#"portée = 4 m ; g = 1 kN/m ; q = 2 kN/m";#linebreak();#"ψ = 0,5";], [#"4,50 kN·m / 900,4 cm³ / 30,0 MPa";], [#strong[#"= 0,17";];]),))

#astuce-exemple[#"Poutre de 20 × 30 cm, 1 heure : 55,0 mm perdus par face, taux ";#strong[#"0,17";];#". Elle tient 103 minutes.";]

== #"Cas particuliers";

=== #"Une distance trop petite";

#"C’est fréquent dans les bâtiments anciens, où les barres sont à 15 ou 20 mm. Un plafond coupe-feu ou un enduit projeté peut remplacer le béton manquant. Son épaisseur vient du fabricant.";

=== #"Un plancher à poutrelles";

#"Les poutrelles précontraintes chauffent mal : l’Eurocode demande 10 à 15 mm de plus. Voir le document du fabricant.";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La distance des barres";];#", au détecteur puis par un sondage, à plusieurs endroits.";], [#strong[#"L’enrobage tombé";];#" ou fissuré.";], [#strong[#"Pour le bois";];#", la section réelle, les fentes et les faces exposées.";], [#strong[#"Les protections";];#" : plafond, plâtre, peinture, et leur procès-verbal d’essai.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Distance des barres";], [#"Calcul plus fin par un spécialiste ; plafond coupe-feu ; mortier ou plâtre projeté";], [#"Épaisseur de la dalle";], [#"Chape en béton ajoutée, si la dalle peut la porter ; plafond coupe-feu";], [#"Poteau trop petit";], [#"Encoffrement ; chemisage en béton";], [#"Poutre en bois";], [#"Habillage en plaques ; moins de charge ; section plus grande";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.

Chaque donnée porte son origine. « Combe » : relevé, fictif, de l'atelier de la Combe, le bâtiment d'exemple des guides. « Exemple » : valeur choisie pour montrer le calcul, à mesurer ou à calculer sur votre ouvrage. Les autres origines citent un document, un calcul ou un choix.


=== #"Dalle";


#donnees-site((([#"Taux de flexion à froid, sur la page Poutre ou Plancher";], [#"1";], [#"Choix prudent : pièce employée à 100 % à froid";]), ([#"Part de la charge présente pendant le feu ηfi";], [#"0,7";], [#"EN 1992-1-2, 2.4.2 : valeur conseillée faute de mieux";]), ([#"Épaisseur de la dalle";], [#"150 mm";], [#"Exemple : à mesurer dans un percement";]), ([#"De l’axe des barres à la face la plus proche a";], [#"30 mm";], [#"Exemple : à relever au détecteur, puis à vérifier par un sondage";]), ([#"Durée exigée";], [#"1 heure";], [#"Exemple : la durée exigée vient du règlement de sécurité du bâtiment";]), ([#"La dalle porte";], [#"Dans un seul sens";], [#"Exemple : à constater d’après les appuis et les aciers";]), ([#"Continuité";], [#"Sur deux appuis";], [#"Choix prudent : la continuité aide au feu";]), ([#"Rôle de la dalle";], [#"Porter et séparer deux étages (REI)";], [#"Exemple : plancher entre deux étages";]),))


#dessin-site("feu-dalle-coupe.svg", [#"La section dans le feu";])


#calcul-site(((titre: [#"1. Température que les aciers supportent (EN 1992-1-2, 5.2)";]),
  (nom: [#"Contrainte des aciers pendant le feu";], formule: [#"σ";#sub[#"s,fi";];#" / f";#sub[#"yk";];#" = η";#sub[#"fi";];#" × taux / 1,15";], valeurs: [#"0,70 × 1,00 / 1,15";], resultat: [#"0,609";]),
  (nom: [#"Température critique";], formule: [#"θ";#sub[#"cr";];#", courbe 1 de la figure 5.1";], valeurs: [], resultat: [#"497 °C";]),
  (nom: [#"Correction de la distance";], formule: [#"Δa = 0,1 (500 − θ";#sub[#"cr";];#")";], valeurs: [#"0,1 × (500 − 497)";], resultat: [#"0,3 mm";]),
  (titre: [#"Lecture du tableau";]),
  (nom: [#"Épaisseur demandée";], formule: [#"tableau 5.8";], valeurs: [], resultat: [#"80 mm";]),
  (nom: [#"Distance demandée";], formule: [#"tableau 5.8";], valeurs: [#"20 + 0,3";], resultat: [#"20,3 mm ; 0,68";]),))


#verifs-site((([#"Épaisseur, pour séparer";], [#"EC2-1-2, tableau 5.8";], [#"80 pour 150 mm";], 0.5333), ([#"Distance des barres";], [#"EC2-1-2, tableau 5.8";], [#"20,3 pour 30 mm";], 0.6775),))


=== #"Poutre";


Ce qui change dans les données :


#donnees-site((([#"Largeur b";], [#"250 mm";], [#"Exemple : à mesurer sur place";]), ([#"Hauteur h";], [#"400 mm";], [#"Exemple : à mesurer sur place";]), ([#"De l’axe des barres d’angle au côté";], [#"40 mm";], [#"Exemple : à relever au détecteur";]),))


#dessin-site("feu-poutre-coupe.svg", [#"La section dans le feu";])


#calcul-site(((titre: [#"1. Température que les aciers supportent (EN 1992-1-2, 5.2)";]),
  (nom: [#"Contrainte des aciers pendant le feu";], formule: [#"σ";#sub[#"s,fi";];#" / f";#sub[#"yk";];#" = η";#sub[#"fi";];#" × taux / 1,15";], valeurs: [#"0,70 × 1,00 / 1,15";], resultat: [#"0,609";]),
  (nom: [#"Température critique";], formule: [#"θ";#sub[#"cr";];#", courbe 1 de la figure 5.1";], valeurs: [], resultat: [#"497 °C";]),
  (nom: [#"Correction de la distance";], formule: [#"Δa = 0,1 (500 − θ";#sub[#"cr";];#")";], valeurs: [#"0,1 × (500 − 497)";], resultat: [#"0,3 mm";]),
  (titre: [#"Lecture du tableau";]),
  (nom: [#"Largeur demandée";], formule: [#"tableau 5.5";], valeurs: [], resultat: [#"120 mm";]),
  (nom: [#"Distance demandée";], formule: [#"tableau 5.5";], valeurs: [#"max(10 ; 27,5 + 0,3)";], resultat: [#"27,8 mm ; 0,93";]),
  (nom: [#"Distance demandée sur le côté";], formule: [#"a";#sub[#"sd";];#" = a, ou a + 10 mm";], valeurs: [#"27,8 + 0";], resultat: [#"27,8 mm ; 0,70";]),))


#verifs-site((([#"Largeur de la poutre";], [#"EC2-1-2, tableaux 5.5 et 5.6";], [#"120 pour 250 mm";], 0.4800), ([#"Distance des barres, dessous";], [#"EC2-1-2, tableaux 5.5 et 5.6";], [#"27,8 pour 30 mm";], 0.9275), ([#"Distance des barres, sur le côté";], [#"EC2-1-2, 5.6.1 (8)";], [#"27,8 pour 40 mm";], 0.6957),))


=== #"Poteau";


Ce qui change dans les données :


#donnees-site((([#"Nombre de barres";], [#"8";], [#"Exemple : à relever au détecteur";]), ([#"Aciers, en part de la section";], [#"1 %";], [#"Exemple : ordre de grandeur ; à calculer d’après les barres relevées";]), ([#"Longueur de flambement pendant le feu";], [#"2,5 m";], [#"Exemple : étage de 2,50 m, sans réduction, ce qui est prudent";]), ([#"Écart de la charge à l’axe du poteau";], [#"20 mm";], [#"Exemple : à déduire de la position de la charge";]), ([#"Taux de charge du poteau pendant le feu μfi";], [#"0,5";], [#"Exemple : poteau chargé à moitié";]), ([#"Faces du poteau exposées";], [#"Plusieurs";], [#"Exemple : poteau au milieu d’une pièce";]),))


#dessin-site("feu-poteau-coupe.svg", [#"La section dans le feu";])


#calcul-site(((titre: [#"Lecture du tableau";]),
  (nom: [#"Largeur demandée";], formule: [#"tableau 5.2a";], valeurs: [#"μ";#sub[#"fi";];#" = 0,50";], resultat: [#"200 mm";]),
  (nom: [#"Distance demandée";], formule: [#"tableau 5.2a";], valeurs: [], resultat: [#"33,5 mm ; 1,12";]),
  (nom: [#"Domaine du tableau";], formule: [#"l";#sub[#"0,fi";];#" ≤ 3 m ; e ≤ 0,15 h ; ρ ";#"<";#" 4 %";], valeurs: [#"2,50 m ; 20 / 60,0 mm ; 1,0 %";], resultat: [#"0,83";]),))


#verifs-site((([#"Taux de charge couvert par le tableau";], [#"EC2-1-2, tableau 5.2a";], [#"0,5 pour 0,7";], 0.7143), ([#"Plus petit côté du poteau";], [#"EC2-1-2, tableau 5.2a";], [#"200 pour 250 mm";], 0.8000), ([#"Distance des barres";], [#"EC2-1-2, tableau 5.2a";], [#"33,5 pour 30 mm";], 1.1167), ([#"Longueur de flambement, 3 m au plus";], [#"EC2-1-2, 5.3.2 (2)";], [#"2,5 pour 3 m";], 0.8333), ([#"Décentrement, 0,15 h au plus";], [#"EC2-1-2, 5.3.2 (2)";], [#"20 pour 60 mm";], 0.3333), ([#"Aciers, moins de 4 %";], [#"EC2-1-2, 5.3.2 (2)";], [#"1 pour 4 %";], 0.2500),))


=== #"Poutre en bois";


Ce qui change dans les données :


#donnees-site((([#"Portée";], [#"4 m";], [#"Exemple : à mesurer entre appuis";]), ([#"Charge permanente, hors poids de la poutre";], [#"1 kN/m";], [#"Exemple : 0,75 kN/m² sur 1,33 m de plancher";]), ([#"Charge d’exploitation";], [#"2 kN/m";], [#"Exemple : habitation, 1,5 kN/m² sur 1,33 m de plancher";]), ([#"Part de l’exploitation présente pendant le feu ψfi";], [#"0,5";], [#"EN 1990, tableau A1.1 : ψ₁, habitation ou bureaux";]), ([#"Largeur b";], [#"20 cm";], [#"Exemple : à mesurer sur place";]), ([#"Hauteur h";], [#"30 cm";], [#"Exemple : à mesurer sur place";]), ([#"Poids du bois";], [#"4,2 kN/m³";], [#"Classe C24 : 420 kg/m³ en moyenne (EN 338)";]), ([#"Bois";], [#"C24, résineux massif";], [#"Exemple : à confirmer par un classement";]), ([#"Faces exposées";], [#"Trois : plancher au-dessus";], [#"Exemple : le plancher protège la face du haut";]),))


#dessin-site("feu-bois-coupe.svg", [#"La section dans le feu";])


#calcul-site(((titre: [#"1. Ce que le feu enlève (EN 1995-1-2, 4.2.2)";]),
  (nom: [#"Épaisseur brûlée";], formule: [#"d";#sub[#"char,n";];#" = β";#sub[#"n";];#" t";], valeurs: [#"0,80 × 60";], resultat: [#"48,0 mm";]),
  (nom: [#"Épaisseur perdue pour le calcul";], formule: [#"d";#sub[#"ef";];#" = d";#sub[#"char,n";];#" + k";#sub[#"0";];#" × 7 mm";], valeurs: [#"48,0 + 1,00 × 7";], resultat: [#"55,0 mm";]),
  (nom: [#"Section qui reste";], formule: [#"b − 2 d";#sub[#"ef";];#" ; h − d";#sub[#"ef";];], valeurs: [], resultat: [#"90 × 245 mm";]),
  (titre: [#"2. Flexion pendant le feu";]),
  (nom: [#"Charge pendant le feu";], formule: [#"p";#sub[#"fi";];#" = g + ρ b h + ψ q";], valeurs: [#"1,00 + 0,252 + 0,50 × 2,00";], resultat: [#"2,25 kN/m";]),
  (nom: [#"Moment";], formule: [#"M";#sub[#"fi";];#" = p";#sub[#"fi";];#" L² / 8";], valeurs: [#"2,25 × 4,00² / 8";], resultat: [#"4,50 kN·m";]),
  (nom: [#"Résistance du bois";], formule: [#"f";#sub[#"m,fi";];#" = k";#sub[#"fi";];#" f";#sub[#"m,k";];], valeurs: [#"1,25 × 24";], resultat: [#"30,0 MPa";]),
  (nom: [#"Flexion";], formule: [#"M";#sub[#"fi";];#" / W";#sub[#"ef";];#" / f";#sub[#"m,fi";];], valeurs: [#"4,50 kN·m / 900,4 cm³ / 30,0 MPa";], resultat: [#"0,17";]),))


#verifs-site((([#"Flexion de la section qui reste";], [#"EC5-1-2, 4.2.2";], [#"5 pour 30 MPa";], 0.1667),))

== #"Ce que cette page ne vérifie pas";

#list([#"La durée exigée : elle vient du règlement de sécurité, selon l’usage et la hauteur du bâtiment.";], [#"La stabilité du bâtiment entier, et les pièces qui se dilatent et poussent.";], [#"L’effort tranchant, les nœuds, les aciers du haut des poutres continues.";], [#"L’éclatement du béton sous l’effet de la chaleur et de l’humidité.";], [#"Les assemblages du bois, le cisaillement, le flambement et le déversement.";], [#"Les pièces en acier, en maçonnerie, les poutrelles précontraintes et les planchers mixtes.";], [#"Les protections rapportées, et la réparation après un incendie.";])

#"Hypothèses : feu normalisé (ISO 834) ; aciers non précontraints ; béton à granulats siliceux ; bâtiment contreventé pour les poteaux ; bois non protégé, vitesse de combustion constante. Poutre en béton : âme de largeur constante, aciers comptés sur une seule nappe.";

#"Sources : EN 1992-1-2:2004, tableaux 5.2a, 5.5, 5.6 et 5.8 ; EN 1995-1-2:2004, tableaux 2.1 et 3.1, 4.2.2. Lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues.";

== #"Comment ce calcul est contrôlé";

#"1 432 résultats sont comparés à un second programme, écrit à part, avec sa propre copie des tableaux. L’écart le plus grand est de 0,16 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Que veulent dire R et REI ?";

#"R : la pièce porte pendant cette durée. E : elle arrête les flammes. I : elle arrête la chaleur. Une dalle entre deux logements doit souvent faire les trois.";

=== #"Le bois est-il pire que l’acier dans un feu ?";

#"Pas forcément. Une grosse poutre en bois brûle lentement et garde un cœur sain. Un profilé en acier nu perd sa résistance en un quart d’heure environ.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges pendant l’incendie";], [#"EN 1990:2002, 6.4.3.3 ; EN 1992-1-2:2004 et EN 1995-1-2:2004, 2.4.2"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Part de l’exploitation présente pendant le feu : à saisir. L’EN 1991-1-2 et son annexe nationale n’ont pas été lues.";]], [#"lu en anglais";], [#"Température que supportent les aciers";], [#"EN 1992-1-2:2004, 5.2, figure 5.1, expressions (5.2) et (5.3)"; #linebreak();#text(size: 0.9em)[*Écart :* #"Pour une dalle ou un poteau, la distance n’est jamais diminuée.";]], [#"lu en anglais";], [#"Béton armé au feu : dimensions et distances des aciers";], [#"EN 1992-1-2:2004, 5.3.2, 5.6 et 5.7, tableaux 5.2a, 5.5, 5.6 et 5.8"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Interpolation entre les valeurs des tableaux, permise par 5.1 (4).";]], [#"lu en anglais";], [#"Bois au feu : section réduite";], [#"EN 1995-1-2:2004, 2.3, 3.4.2 et 4.2.2, tableaux 2.1 et 3.1";], [#"lu en anglais";])
