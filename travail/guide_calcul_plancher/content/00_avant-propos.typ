#import "communs.typ": *
#let texte = lire-textes(read("../textes/00_avant-propos.md"))

#nouveau-chapitre()

= Les bases <p-avant>

#vous-etes-ici(<p-avant>)

#deux-guides("2")

#texte("p-avant")

== Ce que fait ce guide <ch-objet>

#texte("ch-objet")

=== Ce qu'il ne traite pas

#tableau(colonnes: (1.2fr, 2fr), entete: ([Hors du domaine], [Pourquoi, et que faire]),
  [Dalles alvéolaires, prédalles, planchers collaborants (bac acier)], [autres modes de rupture ; documents du fabricant et Eurocodes 2 ou 4],
  [Planchers en bois], [une poutre ou une solive seulement : partie #numero-de(<p-bois>)],
  [Voûtains, planchers métalliques], [Eurocodes 6 ou 3, et un diagnostic du matériau],
  [Dallages armés ou de fibres, sols gonflants], [le DTU 13.3 les traite autrement, ou renvoie à des essais],
  [Séisme, machines à chocs ou tournantes, fatigue], [étude particulière],
)

#attention[Un plancher qui n'est pas l'un des trois types ne se calcule pas « par analogie » avec ce guide. Le reconnaître est la première décision.]

== Comment lire ce guide <ch-lire>

#texte("ch-lire")

#tableau(colonnes: (auto, 1fr),
  entete: ([Étiquette], [Ce que l'on y trouve]),
  nature("comprendre"), [Le fonctionnement du plancher, sans calcul : où il est fort, où il est faible, et pourquoi.],
  nature("methode"), [Les fiches de calcul, numérotées : chaque formule est d'abord écrite en lettres, avec sa source (article de la norme), puis appliquée.],
  nature("fil-rouge"), [Le calcul complet du cas commun, l'atelier de la Combe, pas à pas, formule puis nombres.],
  nature("renfort"), [Les solutions quand le taux de travail dépasse 1, recalculées.],
  nature("reference"), [Tableaux à consulter : coefficients, choix d'un appareil, données de catalogue.],
)

#texte("ch-lire-2")

#calcul-developpe($sigma$, $(6 M) / H^2$, $(6 times #n(D.A.stock.M, d: 2)) / #n(D.A.H, d: 3)^2$, $#u(D.A.stock.sigma, "MPa", d: 2)$)

#verdict([contrainte sous l'îlot ($sigma slash sigma_"lim"$ avec $sigma_"lim" = #u(D.A.beton.sigma_lim, "MPa", d: 2)$)], D.A.stock.taux)

#texte("ch-lire-3")

== Conventions <ch-conventions>

#mots(
  ([Charge admissible], [La plus grande charge (répartie en kN/m², ou concentrée en kN) que le plancher peut porter en plus de son poids propre, toutes vérifications satisfaites.]),
  ([Taux de travail], [Rapport entre l'effet de la charge d'exploitation et la résistance correspondante (moment, contrainte, effort tranchant). Vérifié s'il ne dépasse pas 1.]),
  ([ELU, ELS], [État limite ultime (la rupture, avec des charges majorées) ; état limite de service (l'usage normal : fissuration, déformation, avec des charges non majorées).]),
  ([Charge concentrée], [Charge appliquée sur une petite surface : pied de machine, roue, pied de rayonnage. Pour un dallage, une charge est concentrée si sa plus grande dimension est inférieure à $D_"eq" slash 8$ (DTU 13.3, C.3.1.1.2, note 4).]),
)

Unités : forces en kN, longueurs en m, pressions en kPa (= kN/m²) ; modules et contraintes en MPa. Les combinaisons d'actions suivent l'Eurocode 0 @ec0 : à l'ELU, $1,35 G + 1,5 Q$ (expression 6.10) ; à l'ELS caractéristique, $G + Q$. Le dallage, lui, ne se vérifie qu'aux états limites de service, comme le prévoit le DTU 13.3 (article 6), sans majoration des charges.

== ELS ou ELU : quelle approche pour quel ouvrage ? <ch-els-elu>

#nature("comprendre")

#en-une-phrase[L'ELU demande « est-ce que ça casse ? », avec des charges majorées et des résistances réduites ; l'ELS demande « est-ce que ça sert encore ? », avec les charges réelles.]

#texte("ch-els-elu")

#courbe("log_rupture", [Deux façons de casser (schéma de principe, sans échelle). À gauche, l'acier s'allonge et la poutre prévient. À droite, sans cadres, l'effort tranchant casse le béton d'un coup.])

#tableau(colonnes: (0.9fr, 1.15fr, 1.15fr, 1.6fr), entete: ([Ouvrage], [ELU : ne pas casser], [ELS : rester en service], [Pourquoi ce choix]),
  [*Dallage*], [non, pour le béton], [*traction du béton*, tassements, joints], [non armé et porté par le sol : sa ruine est une fissure, pas une chute (DTU 13.3, article 6)],
  [*Dalle et poutres en béton armé*], [*flexion, tranchant*, poinçonnement, liaison table-âme], [flèche $L slash 250$, puis flèche ajoutée $L slash 500$], [les deux comptent : l'ELU protège les personnes, l'ELS protège l'usage],
  [*Poutrelles et hourdis*], [*flexion et tranchant*, lus dans le DTA], [*traction du béton* (pas de fissure), flèche], [béton précontraint sans cadres : une fissure est déjà un défaut, et la rupture au tranchant est brutale],
  [*Étais, profilés*], [*résistance, flambement* ; accident : choc, feu], [flèche des profilés], [un poteau élancé flambe avant de s'écraser],
  [*Poteaux, murs*], [*compression avec flexion*, flambement], [non calculé], [ils portent tout ce qui est au-dessus : leur ruine entraîne le reste],
  [*Sol, semelles*], [portance, coefficient 1,4], [portance, coefficient 2,3 ; tassement], [les deux ; l'ELS commande souvent, à cause de son coefficient plus fort],
)

#texte("ch-els-elu-2")

=== Un dallage est-il une fondation ?

#texte("ch-els-elu-3")

#tableau(colonnes: (auto, 1fr, 1fr), entete: ([], [Semelle ou radier], [Dallage]),
  [Rôle], [porte le bâtiment], [porte ce que l'on pose dessus],
  [Traction], [reprise par des aciers, vérifiée à l'ELU], [reprise par le béton seul s'il n'est pas armé, vérifiée à l'ELS],
  [Points faibles], [poinçonnement sous le poteau, sol], [joints, bords et angles, retrait],
)

#attention[Si un mur porteur ou un poteau du bâtiment s'appuie sur le « dallage », ce n'est plus un dallage : c'est un radier ou une semelle. Il se calcule alors en béton armé, aux deux états limites.]

== Les Eurocodes, et ce à quoi ils servent <ch-eurocodes>

#nature("reference")

#texte("ch-eurocodes")

#tableau(colonnes: (auto, 1.2fr, 2fr), entete: ([Eurocode], [Objet], [Ce que ce guide en prend]),
  [*0* · EN 1990], [bases, sécurité, combinaisons], [$1,35 G + 1,5 Q$ et les états de service @ec0 : partout],
  [*1* · EN 1991], [les charges], [stockage et chariots (1-1) @ec1, feu (1-2) @ec1-feu, chocs (1-7) @ec1-7],
  [*2* · EN 1992], [béton], [dalle, poutre, poteau, module du dallage @ec2 : parties #numero-de(<p-dallage>) et #numero-de(<p-dalle>)],
  [*3* · EN 1993], [acier], [profilés et étais @ec3, leur tenue au feu @ec3-feu],
  [*4* · EN 1994], [acier et béton ensemble], [une seule règle, empruntée : la largeur de dalle sous une charge concentrée @ec4],
  [*5* · EN 1995], [bois], [une poutre ou une solive @ec5 : partie #numero-de(<p-bois>)],
  [*6* · EN 1996], [maçonnerie], [murs sous les profilés @ec6 : section #numero-de(<ch-pp-murs>)],
  [*7* · EN 1997], [sols et fondations], [portance, par sa norme française d'application NF P94-261 @cerema-fondations : section #numero-de(<ch-dal-portance>)],
  [*8* · EN 1998], [séisme], [rien : signalé en réserve],
  [*9* · EN 1999], [aluminium], [rien : sans objet],
)

#texte("ch-eurocodes-2")

#specialiste[Ce guide n'a pas lu l'EN 1990-2 et ne l'applique pas : il garde les coefficients du neuf. Le catalogue AFNOR consulté affiche encore la XP CEN/TS 17440 comme en vigueur, alors qu'un autre catalogue la donne retirée au 18 mars 2026. Vérifier l'état des deux textes avant un usage contractuel. L'annexe nationale de la XP CEN/TS 17440 (octobre 2023, 6.3 (2)) permet, sous conditions, de se référer aux règles de l'époque de construction : voir la section #numero-de(<ch-bois-methode>).]

== Pourquoi une fourchette, et comment <ch-fourchettes>

#nature("methode")

Un taux seul cache ce qu'on ignore. Chaque grandeur douteuse reçoit donc une valeur basse et une valeur haute (feuille Projet du relevé, section #numero-de(<t-doutes>)). Le classeur est recalculé pour chacune, les autres gardant leur valeur retenue : on obtient l'écart $Delta_i$ que ce doute, seul, donne au taux $t$.

#formule($t_"haut"$, $t + sqrt(sum_i Delta_i^2)$, donne: $"haut de la fourchette ; de même vers le bas"$, avec: $Delta_i "l'écart défavorable du doute" i$)

#texte("ch-fourchettes")

#tableau(colonnes: (1.6fr, auto, auto), entete: ([Méthode : éléments finis rapportés à la formule du guide], [Au plus bas], [Au plus haut]),
  ..(("centre", [Dallage, un pied au centre (pic sous la platine)]), ("bord", [Dallage, un pied au bord]), ("angle", [Dallage, un pied dans un angle]), ("ilot", [Dallage, îlot]), ("presse_dalle", [Dalle sous la presse]), ("ilot_dalle", [Dalle sous l'îlot]), ("partage", [Poutrelle la plus chargée, plancher entier])).map(((k, t)) => (t, [× #n(DO.methodes.at(k).at(0))], [× #n(DO.methodes.at(k).at(1))])).flatten())

#specialiste[Les coefficients partiels restent dans chaque calcul : la fourchette ne les remplace pas et ne les réduit pas. Elle dit si une mesure de plus peut changer la réponse. Les étendues sont des hypothèses, non des fractiles ; les rapports de méthode, mesurés sur le fil rouge, ne sont qu'un ordre de grandeur ailleurs.]

#en-clair[Une fourchette *n'est pas une probabilité*. Elle dit : « si chaque donnée se trompe d'autant, voilà jusqu'où va le taux ». Elle ne dit pas quelle est la chance que cela arrive, et une erreur plus grande que celles supposées en sort.]

== Avertissements <ch-avertissements>

#attention[Les formules du dallage viennent de l'édition de mars 2005 du DTU 13.3 (NF P 11-213-1, avec l'amendement A1 de mai 2007) @dtu133-2005. L'édition en vigueur est la NF DTU 13.3 P1-1-1 de décembre 2021 @dtu133-2021 : son texte, lu sur une copie en ligne non officielle, garde la même méthode, mais les formules n'y étaient pas affichées. Avant tout usage contractuel, contrôler la partie #numero-de(<p-dallage>) sur un exemplaire AFNOR.]

#attention[Les articles des Eurocodes sont cités d'après la première génération (NF EN 1992-1-1 d'octobre 2005 et son annexe nationale), sans avoir pu lire les versions françaises ni les annexes nationales. Une partie a été contrôlée sur les versions anglaises ou dans des guides officiels, le reste est cité de mémoire : l'annexe #numero-de(<an-verifier>) donne l'état de chaque point. Avant usage, vérifier chaque renvoi sur le texte français. AFNOR annonce une annexe nationale datée d'août 2026 pour la nouvelle génération de l'Eurocode 2 @ec2-na-2026 ; ce guide ne l'intègre pas.]

Les points non vérifiés portent la marque #a-verifier ; ils sont repris en annexe (#numero-de(<an-verifier>)).

== Le cas fil rouge : l'atelier de la Combe <ch-fil-rouge>

#nature("fil-rouge")

#texte("ch-fil-rouge")

#vue3d("exterieur", [L'atelier vu du sud-ouest : le hall et son portail, les bureaux à droite. La mezzanine est derrière le hall.], largeur: 84%)

#croquis("p_masse", [Plan masse, toitures vues de dessus.], largeur: 72%)

#vue3d("ecorche", [Écorché, toitures et façade sud retirées : à gauche la presse, au fond la mezzanine, à droite l'îlot de big-bags puis les bureaux.], largeur: 78%)

#croquis("p_sol", [Rez-de-chaussée : dallage du hall, joints sciés en tiretés, arrêts de coulage en trait fort ; en rouge, une implantation possible de la presse et de l'îlot.], largeur: 80%)

#croquis("p_etage", [Étage : mezzanine à + #n(AT.B.z) m et plancher des bureaux à + #n(AT.C.z) m ; poutres et poutrelles en tiretés.], largeur: 80%)

#vue3d("interieur", [Le hall vu depuis le mur des bureaux : la presse au fond, l'escalier et la mezzanine à droite, l'îlot à gauche.], largeur: 74%)

#texte("ch-fil-rouge-2")

#let M = D.machine
#let S = D.stockage
#donnees(
  [Presse : poids en service], [#u(M.poids, "kN", d: 0)], [fiche du constructeur (fictive)],
  [Presse : nombre de pieds, charge par pied], [#M.pieds × #u(M.Q, "kN", d: 0)], [poids réparti également (machine symétrique)],
  [Presse : platine des pieds], [#u(M.platine * 100, "cm", d: 0) × #u(M.platine * 100, "cm", d: 0)], [relevé sur une machine identique],
  [Presse : entraxe des pieds], [#u(M.entraxe_long, "m") × #u(M.entraxe_court, "m")], [plan d'implantation],
  [Big-bag : poids plein], [#u(S.sac, "kN", d: 0)], [fiche produit (fictive)],
  [Stockage : gerbage, palette], [#S.niveaux niveaux, #u(S.palette.at(0), "m") × #u(S.palette.at(1), "m")], [consigne d'exploitation],
  [Îlot de stockage], [#u(S.ilot.at(0), "m") × #u(S.ilot.at(1), "m")], [plan d'implantation],
)

#texte("ch-fil-rouge-3")

#calcul-developpe($q_"stock"$, $(n_"niv" P_"sac") / (a times b)$, $(#S.niveaux times #n(S.sac, d: 0)) / (#n(S.palette.at(0)) times #n(S.palette.at(1)))$, $#u(S.q, "kN/m²", d: 2)$, lab: "eq-q-stock")

#texte("ch-fil-rouge-4")
