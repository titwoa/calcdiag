// Écrit par travail/outils/chapitres_site.mjs, d'après web/textes et web/src/calcul : ne pas modifier ici.
#import "../communs.typ": *

#nouveau-chapitre()

= #"Portance du sol"; <s-portance>

#vous-etes-ici(<s-portance>)

#ouverture-site("portance", [#"Ce que le sol peut porter sous une semelle, d’après un essai fait sur place.";], [#"Portance du sol";], [#"NF P94-261";])


#"Tout ce que porte un bâtiment finit dans le sol. La portance est la pression que le sol accepte sous une semelle, sans rompre et sans trop s’enfoncer. Elle ne se devine pas : elle se déduit d’un essai fait sur place, et elle dépend aussi de la largeur et de la profondeur de la semelle.";

#"Cette page étudie le sol seul. Le béton et les aciers se vérifient dans les onglets Semelle isolée et Semelle filante, qui peuvent reprendre le sol saisi ici.";

== #"Le calcul, pas à pas";

#"Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l’exemple affiché à l’ouverture ; les vôtres sont dans « Note de calcul ».";

=== #"1. La pression sous la semelle";

#"La charge se répartit sur toute la surface. On la calcule deux fois : telle qu’elle est (ELS), puis majorée (ELU).";

#formule-site[#"Pression réelle";][#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#") / (B L)";]

#formule-site[#"Pression majorée";][#"p";#sub[#"u";];#" = (1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];#") / (B L)";]

#astuce-exemple[#"p = (87 + 27) / (1,20 × 1,20) = ";#strong[#"79,2 kPa";];#" ; p";#sub[#"u";];#" = 109,7 kPa.";]

=== #"2. Ce que le sol accepte";

#"Le pressiomètre gonfle une sonde dans un forage et donne la pression limite pl*. On en déduit la pression qui ferait rompre le sol sous la semelle, puis on applique une sécurité.";

#formule-site[#"Facteur de portance (tableau 11)";][#"k";#sub[#"p";];#", selon la nature du sol, la forme de la semelle et sa profondeur";]

#formule-site[#"Pression de rupture";][#"q";#sub[#"net";];#" = k";#sub[#"p";];#" × pl*";]

#formule-site[#"Poids des terres à côté de la semelle";][#"q";#sub[#"0";];#" = 18 × profondeur";]

#formule-site[#"Pression admissible, avec le poids des terres";][#"q";#sub[#"net";];#" / (1,2 × 2,3) + q";#sub[#"0";];]

#astuce-exemple[#"q";#sub[#"net";];#" = 0,80 × 300 = 240 kPa ; pression admissible : 240 / 2,76 + 9,7 = ";#strong[#"96,7 kPa";];#".";]

#formule-site[#"Sol, charges réelles (ELS)";][#"(p − q";#sub[#"0";];#") / (q";#sub[#"net";];#" / 2,76)";]

#formule-site[#"Sol, charges majorées (ELU)";][#"(p";#sub[#"u";];#" − q";#sub[#"0";];#") / (q";#sub[#"net";];#" / 1,68)";]

#astuce-exemple[#"Taux de ";#strong[#"0,80";];#" sous charges réelles et de ";#strong[#"0,70";];#" sous charges majorées.";]

=== #"3. De combien s’enfonce-t-il ?";

#"Un sol peut tenir sans rompre et s’enfoncer trop. Seule compte ici la charge qui reste longtemps. La formule de Ménard emploie le module E";#sub[#"M";];#", mesuré par le même essai, et un coefficient α : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave.";

#formule-site[#"Enfoncement (Ménard, annexe H)";][#"s = α λ";#sub[#"c";];#" B q / (9 E";#sub[#"M";];#") + 2 B";#sub[#"0";];#" q (λ";#sub[#"d";];#" B / B";#sub[#"0";];#")";#super[#"α";];#" / (9 E";#sub[#"M";];#"), avec q = (N";#sub[#"G";];#" + ψ";#sub[#"2";];#" N";#sub[#"Q";];#") / (B L) − q";#sub[#"0";];#" et B";#sub[#"0";];#" = 0,60 m";]

#astuce-exemple[#"Enfoncement calculé : ";#strong[#"6 mm";];#", à long terme.";]

#"La page signale plus de 10 mm. C’est un repère : ce qui casse un bâtiment, c’est surtout la différence entre deux appuis voisins.";

=== #"4. Quelle largeur faudrait-il ?";

#formule-site[#"Largeur minimale";][#"la plus petite largeur B, à mêmes proportions, dont les deux taux restent sous 1";]

#astuce-exemple[#"1,09 m suffiraient, pour 1,20 m relevés.";]

== #"Cas particuliers";

=== #"Quel essai utiliser ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce que l’on a";], [#"Ce que vaut le verdict";],), [#"Essai au pressiomètre";], [#"Bon, si l’essai est proche et à la bonne profondeur";], [#"Pénétromètre (Panda, DPL), calé sur un pressiomètre : pl* = qd / β";], [#"Moyen : tout dépend du calage β";], [#"Pression admissible écrite dans une étude de sol";], [#"Bon, si l’étude concerne cet ouvrage et cette largeur";])

=== #"Quand demander un essai";

#"Entrez avec ± la valeur la plus basse, puis la plus haute que le sol peut avoir, d’après une ancienne étude, un forage voisin (";#link("https://infoterre.brgm.fr")[#"InfoTerre";];#", sans frais) ou une fouille. Si la réponse est la même aux deux bouts, un essai de plus n’y changerait rien. Si elle bascule, demandez l’essai au pied de cet appui, et pas une campagne générale. Cette fourchette aide à décider d’un essai ; elle ne le remplace pas pour une charge nouvelle.";

=== #"La terre autour de la semelle";

#"Une semelle enterrée porte mieux, car la terre voisine s’oppose au soulèvement. La page ne compte cette aide que si vous choisissez « restera en place, jamais remuée ». Une tranchée la supprime.";

=== #"Un dallage";

#"Un dallage ne se juge pas avec cette page : il répartit la charge sur le sol par sa raideur. Voir l’onglet Dallage, qui reprend le module E";#sub[#"M";];#".";

== #"Ce qu’il faut relever avec soin";

#list([#strong[#"La largeur et la profondeur";];#" de la semelle, par une fouille. Un ingénieur doit dire où et jusqu’où creuser : une fouille mal placée affaiblit l’appui.";], [#strong[#"L’essai";];#", au pied de l’appui étudié, jusqu’à une fois et demie la largeur sous la semelle.";], [#strong[#"L’eau";];#" : son niveau, et la saison du relevé.";])

#"La page ";#link("https://regrain.fr/calcdiag/mesurer/")[#"Mesurer";];#" dit à quoi sert chaque essai, et quand il est inutile.";

== #"Que faire si la limite est dépassée ?";

#tableau(colonnes: (1fr, 1.7fr), entete: ([#"Ce qui bloque";], [#"Pistes, de la plus simple à la plus lourde";],), [#"Sol connu par un seul essai, ou mal calé";], [#"Compléter la reconnaissance du sol";], [#"Pression trop forte";], [#"Alléger l’appui ; élargir la semelle ; reprise en sous-œuvre";], [#"Enfoncement trop fort";], [#"Avis d’un géotechnicien";])


== L'exemple, calculé ligne à ligne

Ce sont les données affichées à l'ouverture de la page ; le calcul est celui du site, refait à chaque publication de ce guide.


#donnees-site((([#"Largeur B";], [#"1,2 m";]), ([#"Longueur L";], [#"1,2 m";]), ([#"Profondeur sous le sol fini";], [#"0,54 m";]), ([#"Pression limite pl*";], [#"0,3 MPa";]), ([#"Module EM";], [#"3 MPa";]), ([#"Coefficient α";], [#"0,5";]), ([#"Effort permanent, semelle et terres comprises";], [#"87 kN";]), ([#"Effort d’exploitation";], [#"27 kN";]), ([#"Part de longue durée ψ₂, pour l’enfoncement";], [#"0,8";]), ([#"Forme";], [#"Semelle isolée, carrée ou rectangulaire";]), ([#"Ce que l’on sait du sol";], [#"Essai au pressiomètre";]), ([#"Nature du sol";], [#"Argile ou limon";]), ([#"Terre autour de la semelle";], [#"peut être enlevée, ou a été remuée";]),))


#dessin-site("portance-coupe.svg", [#"Coupe";])


#dessin-site("portance-sol.svg", [#"Ce que le sol peut porter";])


#calcul-site(((titre: [#"1. La pression sous la semelle";]),
  (nom: [#"Pression réelle";], formule: [#"p = (N";#sub[#"G";];#" + N";#sub[#"Q";];#") / (B L)";], valeurs: [#"(87,0 + 27,0) / (1,20 × 1,20)";], resultat: [#"79,2 kPa";]),
  (nom: [#"Pression majorée";], formule: [#"p";#sub[#"u";];#" = (1,35 N";#sub[#"G";];#" + 1,5 N";#sub[#"Q";];#") / (B L)";], valeurs: [#"(1,35 × 87,0 + 1,5 × 27,0) / (1,20 × 1,20)";], resultat: [#"109,7 kPa";]),
  (titre: [#"2. Le sol : de l’essai à la pression admissible";]),
  (nom: [#"Facteur de portance (tableau 11)";], formule: [#"k";#sub[#"p";];#" = k";#sub[#"p0";];#" + (a + b D";#sub[#"e";];#"/B) (1 − e";#super[#"−c D";#sub[#"e";];#"/B";];#")";], valeurs: [#"D";#sub[#"e";];#" / B = 0,00";], resultat: [#"0,80";]),
  (nom: [#"Pression de rupture";], formule: [#"q";#sub[#"net";];#" = k";#sub[#"p";];#" p";#sub[#"l";];#"*";], valeurs: [#"0,80 × 300";], resultat: [#"240 kPa";]),
  (nom: [#"Poids des terres à côté de la semelle";], formule: [#"q";#sub[#"0";];#" = 18 D";], valeurs: [#"18 × 0,54";], resultat: [#"9,7 kPa";]),
  (nom: [#"Sol, charges réelles (ELS)";], formule: [#"(p − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 2,3))";], valeurs: [#"(79,2 − 9,7) / (1,00 × 87,0)";], resultat: [#"0,80";]),
  (nom: [#"Sol, charges majorées (ELU)";], formule: [#"(p";#sub[#"u";];#" − q";#sub[#"0";];#") / (i";#sub[#"e";];#" q";#sub[#"net";];#" / (1,2 × 1,4))";], valeurs: [#"(109,7 − 9,7) / (1,00 × 142,9)";], resultat: [#"0,70";]),
  (nom: [#"Enfoncement (Ménard, annexe H)";], formule: [#"s = α λ";#sub[#"c";];#" B q / (9 E";#sub[#"M";];#") + 2 B";#sub[#"0";];#" q (λ";#sub[#"d";];#" B / B";#sub[#"0";];#")";#super[#"α";];#" / (9 E";#sub[#"M";];#")";], valeurs: [#"q = 75,4 − 9,7 kPa ; E";#sub[#"M";];#" = 3,0 MPa ; α = 0,50";], resultat: [#"6,0 mm";]),
  (titre: [#"3. Largeur nécessaire";]),
  (nom: [#"Largeur minimale";], formule: [#"la plus petite largeur B telle que tous les taux restent sous 1";], valeurs: [], resultat: [#"1,09 m";]),))


#verifs-site((([#"Portance du sol, charges réelles";], [#"ELS, NF P94-261";], [#"69,4 pour 87 kPa";], 0.7986), ([#"Portance du sol, charges majorées";], [#"ELU, NF P94-261";], [#"100 pour 143 kPa";], 0.6998),))

== #"Ce que cette page ne vérifie pas";

#list([#"Une charge inclinée ou décalée, le glissement, le voisinage d’une pente ou d’une fouille.";], [#"Plusieurs couches de sol différentes : la page suppose un sol homogène.";], [#"La nappe d’eau, le gel, le retrait-gonflement des argiles.";], [#"La différence d’enfoncement entre deux appuis.";])

#"Hypothèses : terres à 18 kN/m³ ; sécurités de 1,2 × 2,3 (ELS) et 1,2 × 1,4 (ELU). Source : NF P94-261, lue dans le guide du Cerema sur les fondations superficielles (décembre 2015).";

== #"Comment ce calcul est contrôlé";

#"À chaque génération de la page, 372 résultats sont comparés à ceux des onglets de semelles et du programme du guide. L’écart le plus grand est de 0,00 %. En cas de désaccord, la page n’est pas produite. Aucun ingénieur structure n’a encore relu ces calculs.";

== #"Questions fréquentes";

=== #"Je n’ai aucun essai de sol. Que puis-je faire ?";

#"Lisez la valeur minimale de pl* affichée sous le schéma : c’est ce que l’essai devra trouver. La page ne peut pas conclure sans essai.";

=== #"Pourquoi une valeur « par nature de sol » ne suffit-elle pas ?";

#"Deux argiles de même aspect peuvent avoir des résistances très différentes, selon leur teneur en eau et leur histoire. La nature du sol sert ici à choisir le facteur de portance, jamais à deviner la résistance.";



== Les textes suivis

#tableau(colonnes: (1.1fr, 1.7fr, 0.7fr), entete: ([Règle], [Texte ; remarque], [Lecture]), [#"Charges majorées : 1,35 G + 1,5 Q";], [#"EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)";], [#"lu en anglais";], [#"Efforts et charges, par l’équilibre";], [#"Statique";], [#"statique ou choix du site";], [#"Portance d’une semelle, méthode du pressiomètre";], [#"NF P94-261"; #linebreak();#text(size: 0.9em, fill: luma(90))[#"Lue dans le guide du Cerema de décembre 2015, qui en détaille la méthode.";]], [#"source secondaire";])
