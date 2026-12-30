// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Descente de charges"; <s-descente>

#vous-etes-ici(<s-descente>)

#ouverture-site("descente", [#"La charge descend du plancher au sol. Cette page la suit, additionne, et montre l’élément le plus faible.";], [#"Descente de charges";], [#"cumul de charges non pondérées ; chaque élément suit les normes de son propre onglet";])


#"Une charge posée sur un plancher ne s’arrête pas au plancher. Elle passe par la poutre, le poteau, la semelle, et finit dans le sol. Si un seul maillon est trop faible, toute la chaîne l’est.";

== #"Le calcul, pas à pas";

#"Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture ; les vôtres sont dans « Note de calcul ». L’exemple est un poteau au milieu du bâtiment, sous un seul plancher à dalle pleine.";

=== #"1. La part portée";

#"Chaque poteau porte la moitié de la travée, de chaque côté : un rectangle entier au milieu du bâtiment, la moitié en rive, le quart dans un angle.";

#formule-site[#"Surface de plancher portée";][#"S = part × e × L";#sub[#"p";];#", e étant l’écart entre poutres et L";#sub[#"p";];#" leur portée";]

#astuce-exemple[#"S = 1 × 3 × 7,2 = ";#strong[#"21,60 m²";];#".";]

=== #"2. Les charges permanentes";

#"Ce sont les charges qui pèsent toujours. On les additionne sur les n planchers portés, sans les majorer.";

#formule-site[#"Planchers";][#"n × g × S";]

#formule-site[#"Poutres, sous la dalle";][#"n × 25 b (h";#sub[#"p";];#" − h) × L";#sub[#"p";];]

#formule-site[#"Total permanent, autres charges comprises";][#"N";#sub[#"G";];#" = planchers + poutres + toiture + poteaux au-dessus + autres charges";]

#astuce-exemple[#"Planchers 108,0 kN, poutres 17,6 kN : N";#sub[#"G";];#" = ";#strong[#"125,6 kN";];#".";]

=== #"3. Les charges d’exploitation";

#"Ce sont celles qui viennent et repartent : personnes, stockage, neige.";

#formule-site[#"Charge répartie";][#"n × q × S";]

#formule-site[#"Total d’exploitation";][#"N";#sub[#"Q";];#" = charge répartie + neige ou entretien + machine";]

#astuce-exemple[#"N";#sub[#"Q";];#" = 1 × 2,5 × 21,60 = ";#strong[#"54,0 kN";];#".";]

=== #"4. Du poteau à la semelle";

#"Le poteau reçoit N";#sub[#"G";];#" et N";#sub[#"Q";];#". La semelle reçoit les mêmes, plus le poids du poteau. Chaque onglet fait ensuite ses propres vérifications et majore lui-même les charges.";

=== #"5. Le maillon le plus faible";

#"La page compare les taux de tous les éléments, du plancher au sol. Le plus élevé décide pour toute la chaîne.";

== #"Comment se servir de cette page ?";

#enum([#"Remplissez d’abord les onglets de votre bâtiment : le plancher, puis le poteau et sa semelle, ou le mur et sa semelle filante.";], [#"Choisissez ici le chemin de la charge et la place du poteau ou du mur.";], [#"Lisez le schéma : l’élément au cadre épais décide pour tous les autres.";], [#"Cliquez sur « Reporter » : les onglets Poteau et Semelle, ou Mur et Semelle filante, reçoivent les charges, marquées « descente de charges ». Vous n’avez rien à recopier.";])

== #"Cas particuliers";

=== #"Une poutre continue";

#"Une poutre continue sur plusieurs appuis charge davantage l’appui du milieu : 25 % de plus pour deux travées égales. C’est le rôle de la majoration, qui multiplie les planchers, les poutres et la charge répartie.";

=== #"Une machine";

#"Une machine se répartit entre les quatre poteaux voisins, selon sa distance à chacun. La page prend le poteau le plus chargé, avec la machine là où vous l’avez placée dans l’onglet du plancher. Au pire, elle est posée juste au-dessus d’un poteau, qui prend alors presque tout.";

=== #"Un poteau de rive ou d’angle";

#"En bâtiment, un poteau intérieur est compté chargé au milieu : la page ne lui donne aucun moment. En rive de poutre ou dans un angle, la poutre coulée avec le poteau le pousse d’un seul côté : la page compte 15 % du moment au milieu de la poutre. C’est un ordre de grandeur. Le guide applique ces 15 % à tous les poteaux, par prudence : choisissez « Toujours » pour faire de même, surtout si une machine lourde charge une seule travée.";

#formule-site[#"Moment transmis au poteau";][#"M = 0,15 × moment au milieu de la poutre";]

=== #"Un mur au lieu d’un poteau";

#"Un mur porte la moitié de la portée des poutrelles, d’un côté ou des deux. Le calcul se fait par mètre de mur.";

#formule-site[#"Largeur de plancher portée";][#"portée / 2, de chaque côté qui s’appuie";]

#formule-site[#"Mur";][#"n × hauteur × poids du mur au m²";]

#"Un mur en pierre ou en brique est vérifié à son étage le plus bas, avec les dimensions de l’onglet Mur. S’il porte des planchers des deux côtés, la page place la charge d’un seul côté hors de l’axe du mur, et l’autre au milieu : c’est prudent.";

#"Une machine ou un îlot appuie sur un bout de mur seulement. La charge s’étale en descendant, comme dans l’onglet Semelle filante : à 30° de la verticale dans un mur en béton armé, à 1 de côté pour 3 de hauteur sans armatures. En maçonnerie, les 30° ne sont comptés que sur la moitié haute du mur : c’est la hauteur pour laquelle l’Eurocode 6 (6.1.3) les donne. Près d’un bout de mur, la longueur est limitée à deux fois la distance au bout.";

== #"Ce que cette page ne fait pas";

#list([#"Elle suppose tous les étages identiques. Sinon, ajoutez la différence dans « Autre charge permanente ».";], [#"Elle ne vérifie pas un mur en béton.";], [#"Elle ne vérifie pas l’écrasement de la maçonnerie sous une poutrelle : une charge posée est comptée déjà étalée.";], [#"Elle ne compte ni le vent, ni le séisme.";], [#"Elle ne reprend pas les doutes des autres onglets : chacun garde les siens, réunis dans le tableau de la page Relevé.";])

== #"Questions fréquentes";

=== #"Mon plancher passe, mais pas la semelle. Que faire ?";

#"La charge admise est celle de la semelle. Allégez, déplacez la charge vers un autre appui, ou faites étudier un renfort de la fondation.";



== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.


#donnees-site((([#"Planchers portés, tous semblables";], [#"1";]), ([#"Majoration de continuité";], [#"1";]), ([#"Toiture : poids";], [#"0 kN/m²";]), ([#"Toiture : neige ou entretien";], [#"0 kN/m²";]), ([#"Autre charge permanente sur le poteau";], [#"0 kN";]), ([#"ψ₀ des planchers";], [#"0,7";]), ([#"ψ₀ de la toiture";], [#"0,5";]), ([#"Planchers et toiture chargés en même temps";], [#"Tout en entier (prudent)";]), ([#"Par où descend la charge ?";], [#"Dalle, poutre, poteau, semelle isolée";]), ([#"Place du poteau";], [#"À l’intérieur";]), ([#"Moment transmis par la poutre au poteau";], [#"Seulement en rive de poutre ou dans un angle";]),))


#dessin-site("descente-chaine.svg", [#"Du plancher au sol";])


#dessin-site("descente-apports.svg", [#"D’où vient la charge";])


#calcul-site(((titre: [#"1. La part portée";]),
  (nom: [#"Surface de plancher portée";], formule: [#"S = part × e × L";#sub[#"p";];], valeurs: [#"1,00 × 3,00 × 1,00 × 7,20";], resultat: [#"21,60 m²";]),
  (titre: [#"2. Les charges permanentes";]),
  (nom: [#"Planchers";], formule: [#"n × g × S × majoration";], valeurs: [#"1 × 5,00 × 21,60 × 1,00";], resultat: [#"108,0 kN";]),
  (nom: [#"Poutres, sous la dalle";], formule: [#"n × 25 b (h";#sub[#"p";];#" − h) × L";#sub[#"p";];#" × part × majoration";], valeurs: [#"1 × 2,44 × 7,20 × 1,00 × 1,00";], resultat: [#"17,6 kN";]),
  (nom: [#"Total permanent, autres charges comprises";], formule: [#"N";#sub[#"G";];], valeurs: [], resultat: [#"125,6 kN";]),
  (titre: [#"3. Les charges d’exploitation";]),
  (nom: [#"Charge répartie";], formule: [#"n × q × S × majoration";], valeurs: [#"1 × 2,50 × 21,60 × 1,00";], resultat: [#"54,0 kN";]),
  (nom: [#"Total d’exploitation";], formule: [#"N";#sub[#"Q";];], valeurs: [], resultat: [#"54,0 kN";]),))


#verifs-site((([#"Dalle";], [#"";], [#"11,1 pour 28 kN·m/m";], 0.3964), ([#"Poutre du plancher";], [#"";], [#"225 pour 270 kN·m";], 0.8341), ([#"Poteau";], [#"";], [#"13,3 pour 70,3 kN·m";], 0.1893), ([#"Semelle, béton et aciers";], [#"";], [#"101 pour 273 kN";], 0.3684), ([#"Sol sous la semelle";], [#"";], [#"132 pour 87 kPa";], 1.5125),))


== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³";], [#"EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Moment apporté au poteau par la poutre";], [#"EN 1992-1-1:2004, 9.2.1.2 (1)";], [#"lu en anglais";])
