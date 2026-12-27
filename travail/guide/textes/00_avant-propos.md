## p-avant

Les parties sont numérotées à la suite des six du guide 1. Un numéro suivi d'une flèche ↗ ouvre l'autre guide à la bonne page. Pour choisir le plancher à étudier, partir de l'arbre de la section {numero:t-arbre}.

## ch-objet

Un exploitant veut installer une machine ou stocker des sacs sur un plancher existant ; il demande « est-ce que ça passe ? ». Ce guide répond à cette question en deux temps : il calcule d'abord la **charge admissible** du plancher (ce qu'il peut porter, en charge répartie et en charge concentrée), puis il vérifie les **charges d'exploitation** projetées, données par l'exploitant : pieds d'une machine (charges concentrées), îlot de stockage (charge répartie sur une surface réduite). Le rapport des deux est le **taux de travail** ; s'il dépasse 1, le guide propose des renforts et refait le calcul avec eux.

Trois familles de planchers sont traitées, parce qu'elles fonctionnent de trois façons différentes :

1. le **dallage sur terre-plein** (partie {numero:p-dallage}), qui ne porte rien par lui-même : il répartit les charges sur le sol, à travers une couche de forme. Son calcul suit le DTU 13.3 {source:dtu133-2005} ; le module du sol est tiré de sondages au pénétromètre faits dans les trous de carottage du béton ;
2. la **dalle en béton armé sur poutres** (partie {numero:p-dalle}), dont la partie haute des poutres fait partie de la dalle (poutres en té). Son calcul suit l'Eurocode 2 {source:ec2} ;
3. le **plancher à poutrelles, hourdis et dalle de compression** (partie {numero:p-poutrelles}), dont les poutrelles sont des produits industriels : leurs résistances se lisent dans le document technique du fabricant {source:kp1-dta}, comme celles des hourdis.

La partie {numero:p-comparaison} compare les trois familles : capacité, marge pour reprendre des surcharges, avantages et inconvénients, renforts possibles.

## ch-lire

Chaque partie suit le même ordre, signalé par une étiquette de couleur en tête de section :

## ch-lire-2

Un calcul se lit de gauche à droite : la grandeur cherchée, soulignée, la formule, les valeurs, puis le résultat, encadré. Seules les formules importantes portent un numéro, entre parenthèses à droite ; le texte y renvoie par ce numéro.

Exemple, tiré du fil rouge (partie {numero:p-dallage}) : la contrainte de flexion du dallage sous l'îlot de stockage, comparée à la contrainte limite.

## ch-lire-3

Tous les chiffres du fil rouge viennent du programme de calcul (`travail/outils/fil_rouge.py`) : le guide les lit dans un fichier de résultats et n'en tape aucun à la main. Un classeur Excel refait les mêmes calculs et doit retrouver ces résultats.

Le classeur Excel `Verification_planchers.xlsx`, livré avec ce guide, refait les calculs principaux des trois planchers, des étais, des poteaux et des murs porteurs avec des formules vivantes. Il s'emploie aussi seul, pour un autre bâtiment. On choisit dans la feuille Lisez-moi « fil rouge » ou « mon cas », puis on remplit la colonne jaune « Votre cas ». La feuille Charges reçoit trois machines ou stockages au choix. Chaque taux de travail porte à sa droite **OK** ou **NOK** ; un NOK est expliqué en gris. Les résultats du fil rouge sont contrôlés contre le programme du guide à chaque génération (écart relatif de 0,4 % au plus).

**Deux profondeurs de lecture.** Le texte courant et les calculs suffisent pour mener un contre-calcul. Les encadrés gris « Pour le spécialiste » donnent les hypothèses, les limites et la sensibilité ; ils peuvent être sautés sans perdre le fil. Les encadrés « Erreur classique » s'adressent à tous. Les trois parties de calcul suivent le même plan : état présent, état projeté, état renforcé, puis descente de la charge jusqu'au sol et note de synthèse.

## ch-els-elu

On choisit d'après la manière dont l'ouvrage périt. Un dallage qui se fissure ne tombe pas : le sol le porte. Une poutre qui casse tue.

## ch-els-elu-2

**Dans un contre-calcul, les deux approches se complètent.** L'ELU décide : un taux au-dessus de 1 suffit pour refuser la charge. L'ELS contrôle le modèle : la flèche et les fissures calculées aujourd'hui se comparent à ce que l'on voit sur place. On ne saute donc jamais l'état présent.

## ch-els-elu-3

**Pour le sol, oui.** Un dallage se recalcule comme une fondation superficielle très large et très souple : mêmes sondages, mêmes couches, même portance, même tassement. C'est la méthode du chapitre sur la portance (partie {numero:p-dallage}). **Pour le béton, non.** Trois différences changent le calcul :

## ch-eurocodes

Les Eurocodes sont une série de dix normes européennes, EN 1990 à EN 1999, pour calculer les bâtiments et les ouvrages de génie civil {source:jrc-eurocodes}. En France, chacune paraît avec le préfixe NF et une **annexe nationale** qui fixe certaines valeurs.

## ch-eurocodes-2

**Trois textes complètent la série.** Le DTU 13.3 calcule le dallage, qu'aucun Eurocode ne traite dans ce guide {source:dtu133-2021}. La norme NF P19-205 et le document technique du fabricant donnent la résistance des poutrelles. Et pour un bâtiment **existant**, un texte ajoute ses propres règles à l'EN 1990 : la spécification CEN/TS 17440, publiée en France en 2020 {source:xp-17440}, puis révisée par l'EN 1990-2 de 2026 {source:en1990-2}.

## ch-fourchettes

Les écarts s'ajoutent en carré parce que les doutes sont supposés **indépendants** : il est peu probable que l'épaisseur, le sol et le béton soient tous mauvais à la fois. Ce n'est pas impossible, surtout si les doutes ont une cause commune : ce cas extrême est donc calculé, et tracé en trait fin. Un « oui » n'est ferme que si le cas extrême passe aussi ; sinon, la réponse est « oui, probablement », à confirmer par une mesure.

Un doute ne vient pas d'une mesure mais de la **méthode** : là où les formules et les éléments finis diffèrent (section {numero:ch-log-comparaison}), l'écart entre eux entre dans la fourchette.

## ch-fil-rouge

L'atelier de conditionnement de la Combe est un bâtiment imaginaire, construit en trois temps, donc avec trois planchers : un hall de plain-pied sur dallage (zone A), une mezzanine en dalle de béton armé portée par des poutres (zone B), et un ancien bâtiment de bureaux à plancher de poutrelles et hourdis (zone C). L'exploitant veut installer, dans l'une de ces zones, une presse de conditionnement et un îlot de stockage de big-bags ; il demande où les placer.

## ch-fil-rouge-2

Les portées, entraxes, sections, panneaux et charges sont ceux des calculs. Le reste (murs, hauteurs, baies, toitures, parcelle) est inventé pour le dessin et n'entre dans aucun calcul. Les vues viennent d'une maquette FreeCAD, `livrables/Atelier_Combe.FCStd`, construite sur la même géométrie que les plans ; le relevé codé du bâtiment est au chapitre {numero:ch-inv-releves}.

## ch-fil-rouge-3

La charge répartie de l'îlot est celle de deux big-bags sur une palette :

## ch-fil-rouge-4

La presse est une charge permanente une fois installée, mais elle peut être déplacée : elle est traitée ici comme une charge d'exploitation (coefficient 1,5 à l'ELU), ce qui est le choix prudent. Ses effets dynamiques ne sont pas pris en compte : le constructeur ne les donne pas, et la presse est supposée posée sur plots antivibratiles ; une machine à chocs ou à balourd demanderait une étude particulière.
