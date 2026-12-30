#import "communs.typ": *
#let texte = lire-textes(read("../textes/17_materiel.md"))

#let phases(..p) = tableau(colonnes: (auto, 1fr), entete: ([Phase], [Quoi faire]), ..p.pos().map(((a, b)) => ([*#a*], b)).flatten())

#pagebreak(weak: true)

== Le matériel et son mode d'emploi <ch-inv-materiel>

#nature("reference")

#texte("ch-inv-materiel")

#fiche[Scanner d'armatures (Ferroscan)] <f-mat-ferroscan>

#photo("photo_ferroscan_c.jpg", [Balayage d'une dalle sur la trame quadrillée, fixée au sol : l'appareil roule ligne par ligne, puis colonne par colonne.], [photo Hilti @hilti-photos], largeur: 72%)

#tableau(colonnes: (auto, 1fr), entete: ([Hilti PS 300], [Caractéristiques @hilti-ps300[p. 12]]),
  [Mesure], [enrobage jusqu'à 200 mm, à ± 1 mm près jusqu'à 50 mm ; Ø 4 à 57 mm],
  [Appareil], [1,95 kg ; 284 × 163 × 154 mm ; batterie : 4 h ; vitesse de balayage : 0,50 m/s au plus],
  [Trames], [60 × 60 cm ou 120 × 120 cm],
  [En usine encombrée], [une surface libre de 60 × 60 cm suffit ; se tenir loin des masses métalliques et des moteurs, qui faussent la mesure],
)

#phases(
  ([1. Préparer], [Laisser l'appareil prendre la température du lieu. Brosser le béton. Balayage rapide pour trouver le sens des barres @hilti-ps300[p. 6 et 30].]),
  ([2. Poser la trame], [La tendre et la scotcher d'équerre avec les barres @hilti-ps300[p. 30]. Repérer ses coins sur le plan, avec le code de la zone.]),
  ([3. Balayer], [Suivre toutes les lignes dans l'ordre, les quatre roues au contact, sans passer sur une marche. Au-delà de la vitesse admise, l'appareil s'arrête et la ligne est à refaire @hilti-ps300[p. 6 et 31].]),
  ([4. Contrôler], [Lire l'image sur place : sens, espacement, enrobage. Refaire la zone si une barre manque.]),
  ([5. Tracer], [Reporter les barres à la craie, avant toute carotte (fiche #numero-de(<f-implanter>)).]),
  ([6. Étalonner], [Comparer à une découverte (fiche #numero-de(<f-etalonner>)). Ne jamais se fier au seul appareil @hilti-ps300[p. 6].]),
)

#pagebreak(weak: true)

#fiche[Radar géophysique] <f-mat-radar>

#grid(columns: (1.12fr, 0.88fr), column-gutter: 1em,
  photo("photo_radar_c.jpg", [Radar à main sur une dalle ; la tablette affiche le profil pendant le passage.], [photo Proceq, Screening Eagle @screening-eagle]),
  photo("photo_radargramme_c.jpg", [Un radargramme : chaque arche est une barre coupée par le profil. Son sommet donne la position et la profondeur.], [Université Gustave Eiffel et Cerema @cerema-e21]))

#tableau(colonnes: (auto, 1fr), entete: ([Proceq GP8800], [Caractéristiques @screening-eagle]),
  [Mesure], [400 à 6 000 MHz ; profondeur annoncée : 65 cm],
  [Appareil], [770 g ; 8,9 × 8,9 × 7,6 cm ; affichage sur tablette],
  [Autres modèles], [GP8000 : 1,8 kg, 200 à 4 000 MHz, 150 cm ; GP8100 : plusieurs antennes, 400 à 4 000 MHz, 80 cm],
  [En usine encombrée], [le petit modèle passe près des angles et entre les machines ; une bande libre d'environ 1 m suffit à un profil],
)

#phases(
  ([1. Préparer], [Choisir la fréquence selon la profondeur cherchée : plus elle est basse, plus on voit loin, et moins on sépare deux objets proches @cerema-e21.]),
  ([2. Tracer les profils], [Lignes parallèles, perpendiculaires aux barres cherchées @cerema-e21 ; puis une série dans l'autre sens. Coder chaque ligne.]),
  ([3. Caler la vitesse], [Sur une épaisseur mesurée (trémie, carotte) ou sur une barre découverte ; pas de valeur toute faite @cerema-e21.]),
  ([4. Passer], [Rouler droit, à vitesse régulière, roues au contact ; marquer les repères du plan au passage.]),
  ([5. Lire], [Arches : barres. Ligne continue : sous-face, ou fond du dallage. Écho fort et irrégulier sous le dallage : vide possible, à confirmer par une carotte.]),
  ([6. Corriger], [Appliquer le facteur de la fiche #numero-de(<f-etalonner>) à toutes les profondeurs, puis enregistrer.]),
)

#pagebreak(weak: true)

#fiche[Carotteuse] <f-mat-carotteuse>

#grid(columns: (1.2fr, 0.75fr, 0.65fr), column-gutter: 1em, align: bottom,
  photo("photo_carotteuse_c.jpg", [La carotteuse : une grosse perceuse à eau (en service : fiche #numero-de(<f-carottes>)).], [Hilti @hilti-carotteuse], hauteur: 4.8cm),
  photo("photo_couronne_c.jpg", [La couronne : diamants en bas, embout en haut.], [Hilti @hilti-couronne], hauteur: 5.2cm),
  photo("photo_colonne_c.jpg", [La colonne.], [Hilti @hilti-dd150], hauteur: 5.7cm),
)

#tableau(colonnes: (auto, 1fr), entete: ([Hilti DD 150-U], [Caractéristiques @hilti-dd150[p. 99]]),
  [Masse], [machine 8,4 kg ; colonne avec semelle 13,3 kg],
  [Couronne], [tube d'acier ; Ø 80 dans ce guide (Ø 100 si le plus gros granulat dépasse 27 mm), 162 mm au plus avec la semelle-ventouse ; profondeur 450 mm],
  [Embout], [il doit être celui de la machine : BI+ à verrouillage rapide sur ce modèle, vissé sur d'autres (filetage 1″ 1/4 UNC par exemple) @hilti-couronne],
  [Eau], [6 bar au plus ; aspirateur à eau obligatoire sous plafond],
  [*Fixation*], [*ventouse d'abord* : aucun trou à reboucher ; dépression d'au moins 0,65 bar. Cheville métallique M12 ou M16 seulement si la ventouse ne tient pas],
  [En usine encombrée], [démontable, portée par une personne ; prévoir une prise, de l'eau, et protéger les machines voisines des projections],
)

#phases(
  ([1. Implanter], [Au centre d'une maille, à l'écart des réseaux et des joints (fiche #numero-de(<f-implanter>)). Demander où passent les câbles, les fluides, le chauffage par le sol.]),
  ([2. Fixer], [*À la ventouse* : sol lisse, propre, non poreux, sans carrelage ni revêtement @hilti-dd150[p. 91]. Repère de la semelle à 292 mm du centre du trou, mise à niveau par les 4 vis ; aiguille du manomètre dans le vert avant et pendant le forage @hilti-dd150[p. 101]. Contre un mur ou sous un plafond, toujours une retenue en plus.]),
  ([3. Amorcer], [Ouvrir l'eau, mettre en marche, descendre la couronne au volant ; appuyer peu tant qu'elle n'est pas centrée @hilti-dd150[p. 108].]),
  ([4. Forer], [Augmenter l'appui, le garder régulier. Eau claire avec des copeaux de métal : la couronne coupe un acier @hilti-dd150[p. 113] ; arrêter et déplacer le point si l'acier compte.]),
  ([5. Sortir la carotte], [Couper l'alimentation, casser la carotte à sa base, la sortir entière. Mesurer l'épaisseur dans le trou, en plusieurs points.]),
  ([6. Repérer], [Écrire aussitôt sur la carotte son code, le haut et le bas ; la photographier avec une règle, à côté du trou.]),
  ([7. Finir], [Sur un dallage : pénétromètre dans le trou (fiche suivante). Puis reboucher au mortier de réparation à retrait compensé, classe R4. Si l'on a chevillé : retirer la cheville et reboucher son trou de même.]),
)

#attention[*Le mortier « sans retrait » n'existe pas.* Tout mélange qui contient de l'eau se rétracte en séchant. Un mortier de réparation est à retrait *compensé* : un agent expansif le fait gonfler d'autant. Sur un dallage, prendre toujours la *classe R4*, la plus résistante de la NF EN 1504-3 : au moins 45 MPa en compression, 2 MPa d'adhérence et 20 GPa de module @secil-r4[p. 2]. La classe ne dit rien de l'abrasion : sous le roulement des chariots, la vérifier sur la fiche du produit.]

#pagebreak(weak: true)

#fiche[Pénétromètre Panda] <f-mat-panda>

#grid(columns: (0.72fr, 1.28fr), column-gutter: 1em, align: horizon,
  photo("photo_panda_c.jpg", [Battage au marteau : une seule personne.], [photo Sol Solution @panda-brochure]),
  photo("photo_panda-valise_c.jpg", [Tout l'appareil tient dans une valise : marteau, tête de mesure, tiges, pointes, boîtier.], [photo Sol Solution @panda-brochure]))

#tableau(colonnes: (auto, 1fr), entete: ([Panda], [Caractéristiques]),
  [Mesure], [résistance de pointe $q_d$, à chaque coup, selon l'énergie reçue et l'enfoncement],
  [Appareil], [valise de 55 × 41 × 21 cm, 18,5 kg en tout @panda-brochure ; tiges de 0,50 m, Ø 14 mm @panda-insitutek],
  [Pointes], [2 cm² fixe (Ø 16) ou 4 cm² perdue (Ø 22,5) @panda-brochure @panda-insitutek : elles passent dans un trou Ø 80],
  [Profondeur], [4 à 6 m dans un sol dont la résistance ne dépasse pas 20 à 30 MPa @panda-insitutek],
  [En usine encombrée], [le mieux adapté : un trou de carotte, la place d'un homme debout, ni camion ni courant],
)

#phases(
  ([1. Préparer], [Choisir la pointe : perdue de 4 cm², plus large que la tige, pour limiter le frottement. Vider l'eau de carottage du trou.]),
  ([2. Régler le zéro], [Noter la profondeur du fond du trou : les couches se comptent depuis la sous-face du dallage. Entrer le code du point dans le boîtier.]),
  ([3. Battre], [Tige verticale, coups réguliers : l'appareil mesure l'énergie de chacun. Frapper plus fort dans un sol dur, moins fort dans un sol mou.]),
  ([4. Ajouter les tiges], [Tous les 0,50 m, tourner le train de tiges à la main pour sentir le frottement ; arrêter l'essai s'il fausse la mesure @panda-insitutek.]),
  ([5. Arrêter], [Au refus, ou à la profondeur voulue : au moins $D_"eq"$ sous le dallage si possible, puisque c'est la zone que la charge fait travailler.]),
  ([6. Exploiter], [Découper le profil en couches, moyenne de $q_d$ par couche ; reporter les valeurs selon la fiche #numero-de(<f-mat-report>).]),
)

#pagebreak(weak: true)

#fiche[Essais à la plaque] <f-mat-plaque>

#attention[*Jamais d'essai à la plaque statique dans un bâtiment en service.* Il lui faut un camion chargé, qui permette d'appliquer au moins 8 tonnes sur la plaque, avec ses pneus à 1,20 m au moins @cerema-portance[p. 10] ; encore 3,2 tonnes pour l'essai de Westergaard @cerema-portance[p. 15]. Il sert à recevoir une plate-forme neuve, dehors, avant le dallage.]

#grid(columns: (1fr, 41%, 20%, 1fr), column-gutter: 1em, align: horizon, [],
  photo("photo_plaque-camion_c.jpg", [Plaque statique : le camion sert d'appui au vérin, la poutre au sol mesure l'enfoncement.], [photo Cerema @cerema-portance]),
  photo("photo_plaque-legere_c.jpg", [Plaque dynamique légère.], [photo Zorn @zorn-zfg]))

#tableau(colonnes: (auto, 1fr, 1fr), entete: ([], [Plaque statique], [Plaque dynamique légère]),
  [Module], [$E_"V2"$ : enfoncement au second chargement @cerema-portance], [$E_"vd"$ : enfoncement sous le choc ; indicatif en France @cerema-portance[p. 16]],
  [Plaque], [Ø 60 cm], [Ø 30 cm],
  [Appui], [camion chargé], [aucun : masse de 10 kg, force de 7,07 kN @zorn-zfg],
  [Masse], [—], [environ 33 kg : 15 de guide et masse, 15 de plaque, 3,2 de boîtier @zorn-zfg],
  [Domaine], [20 à 250 MPa @cerema-portance[p. 9]], [15 à 70 MPa @zorn-zfg],
  [Profondeur vue], [de l'ordre du diamètre (DTU 13.3, C.3.1.1.2, note 3)], [30 à 40 cm @cerema-portance[p. 15], 35 cm mesurés en cuve @belien-plaque[p. 37] ; 60 cm selon le fabricant @zorn-zfg],
  [En usine encombrée], [*exclue*], [possible, mais il faut ouvrir le dallage sur 45 cm au moins],
)

#texte("f-mat-plaque")

#phases(
  ([1. Ouvrir], [Scier le dallage : la zone préparée doit valoir 1,5 fois la plaque @indot-lwd[6.0], soit 45 cm. Retirer le béton sans remuer la couche de forme.]),
  ([2. Préparer], [Niveler ; combler les creux au sable fin ; ôter ce qui dépasse. Pas d'essai sur sol gelé @indot-lwd[6.0].]),
  ([3. Mettre en place], [Poser la plaque, puis le guide, bien vertical. Trois coups pour asseoir la plaque @indot-lwd[7.3 et 7.4].]),
  ([4. Mesurer], [Trois coups de plus, en rattrapant la masse au rebond ; on garde la moyenne. Plaque qui glisse ou masse non rattrapée : essai nul, à refaire à 60 cm de là @indot-lwd[7.5].]),
  ([5. Interpréter], [Noter la teneur en eau : elle change le module de près de 30~% @belien-plaque[p. 37]. Ne pas convertir $E_"vd"$ en $E_"V2"$ par une formule générale : les écarts dépassent souvent 20~% @aluz-panda[p. 88].]),
  ([6. Refermer], [Recompacter, reboucher, et reporter l'ouverture sur le plan : c'est désormais un joint.]),
)

#pagebreak(weak: true)

#fiche[Pénétromètre léger DPL ou DCP, si le Panda manque] <f-mat-dpl>

#let pe = PO.pen
Deux appareils à main donnent le même genre de mesure que le Panda : on compte les coups d'une masse qui tombe toujours de la même hauteur. Le *DPL* suit la norme NF EN ISO 22476-2 ; il est fabriqué en France, par Apageo @apageo-dpl. Le *DCP* vient de la route et suit l'ASTM D6951 @astm-d6951. *Pour une semelle, prendre le DPL* : ses tiges vont assez profond.

#grid(columns: (1.35fr, 0.62fr, 0.72fr), column-gutter: 1em, align: horizon,
  photo("photo_dpl-valise_c.jpg", [DPL : mouton, tiges de 1 m, pointes perdues, lève-tige et caisses.], [photo Apageo @apageo-dpl]),
  photo("photo_dpl_c.jpg", [DPL monté.], [photo Apageo @apageo-dpl]),
  photo("photo_dcp_c.jpg", [DCP avec sa règle, essai en cuve.], [photo D. Tymosiak, CC BY @tymosiak-dcp]))

#tableau(colonnes: (auto, 1fr, 1fr), entete: ([], [DPL (Apageo)], [DCP]),
  [Mouton et chute], [#n(pe.m, d: 0) kg, 50 cm @apageo-dpl], [8 kg, 57,5 cm @astm-d6951],
  [Pointe], [10 cm² (Ø 35,7), 90°, fixe ou perdue @apageo-dpl @pren22476-2], [Ø 20, 60° @tymosiak-dcp],
  [Tiges], [Ø 22, 1 m, repère tous les 10 cm @apageo-dpl], [Ø 16 ; rallonges de 40 cm @matest-dcp],
  [Masse du lot], [75 kg en deux caisses @apageo-dpl], [29 kg environ @matest-dcp],
  [Profondeur], [plusieurs mètres, selon le nombre de tiges et le frottement], [0,80 m ; 2 m au plus avec rallonges @matest-dcp],
  [Ce qu'on lit], [$N_10$ : nombre de coups pour 10 cm], [enfoncement par coup, en mm],
  [Trou de carotte Ø 80], [passe ; tiges à guider], [passe],
)

#phases(
  ([1. Préparer], [Carotter le dallage. Vérifier la hauteur libre au-dessus du trou. Contrôler la pointe et la rectitude des tiges @pren22476-2.]),
  ([2. Traverser la forme], [Elle est trop dure pour le DPL : #n(pe.N_forme, d: 0) coups pour 10 cm au forage #PO.hyp.forage, au-delà de la plage utile de 3 à 50 @pren22476-2. La retirer ou la préforer, puis partir du dessus du limon.]),
  ([3. Battre], [Appareil vertical, à 2~% près ; 15 à 30 coups par minute ; lever le mouton sans tirer sur les tiges @pren22476-2. Ne jamais mettre la main sous le mouton.]),
  ([4. Compter], [DPL : les coups, tous les 10 cm @pren22476-2. DCP : la règle, à chaque coup ou tous les 5 coups en sol dur.]),
  ([5. Tourner les tiges], [Un tour et demi au moins tous les mètres, en notant l'effort @pren22476-2 : des tiges qui collent font croire à un sol plus dur.]),
  ([6. Arrêter], [Sous une semelle de largeur $B$ : 1,5 $B$ plus bas que son assise. Ici #u(pe.prof_semelle, "m", d: 1) sous le sol fini pour une semelle de #u(1.2, "m", d: 2), #u(pe.prof_mur, "m", d: 1) pour celle du mur.]),
)

#pagebreak(weak: true)

#fiche[Sondage pressiométrique : préparer et déclarer] <f-mat-sondage>

#texte("f-mat-sondage")

#croquis("a_sondage_pressio", [Le sondage P1 du fil rouge et, en cas de fissures, le sondage carotté P2. Dehors, les couches sont supposées aux mêmes niveaux que dans le forage F1. Sondeuse schématique.], largeur: 58%)

#phases(
  ([1. Choisir la place], [Au plus près d'un forage du dallage. Au-dessus : *jusqu'à 6 m libres* pour dresser le mât, sans auvent, passerelle ni ligne électrique. Au sol : l'accès et la place de la machine.]),
  ([2. DT et DICT], [Sur le guichet unique, gratuit et en ligne : il liste les exploitants des réseaux. La DT est faite par le responsable du projet, la DICT par l'entreprise de sondage. Pour un sondage d'étude de sol, une DT-DICT *conjointe* est possible @sp-dict.]),
  ([3. Attendre], [Réponse en ligne sous 9 jours pour la DT ou la conjointe, 7 jours pour la DICT, fériés non comptés. *Pas de forage avant les récépissés.* À refaire si rien n'a commencé 3 mois après la consultation @sp-dict.]),
  ([4. Réseaux de l'usine], [Demander en plus à l'usine ses propres plans : eau, incendie, gaz, électricité, égouts, câbles. Un réseau intérieur peut manquer au guichet. En cas de doute, faire passer un détecteur de réseaux.]),
  ([5. Marquer au sol], [Marquage-piquetage des réseaux, à la charge du responsable du projet, qui peut le confier à l'entreprise @ineris-faq. Déplacer P1 si un réseau est trop près.]),
  ([6. Plus de 10 m ?], [Au-delà de 10 m, le sondage se déclare aussi au titre du code minier (article L411-1), sur le site DUPLOS @sp-duplos.]),
)

#attention[*« Environ 10 m » tombe sur le seuil.* Pour essayer le sol à 10 m, le trou descend un peu plus bas, car la cellule de mesure est au milieu de la sonde. Soit on déclare, soit on arrête le trou à 10 m et on remonte le dernier essai.]

#pagebreak(weak: true)

#fiche[Pressiomètre Ménard, dehors] <f-mat-pressiometre>

#texte("f-mat-pressiometre")

#grid(columns: (1fr, 1.25fr), column-gutter: 1.2em, align: horizon,
  photo("photo_pressiometre_c.jpg", [La sonde, le contrôleur pression-volume sur son trépied et la bouteille d'azote.], [photo Apageo @apageo-pressiometre]),
  tableau(colonnes: (auto, 1fr), entete: ([], [Pressiomètre Ménard]),
    [Mesure], [$E_M$ (module), $p_f$ (fluage), $p_l$ (pression limite) @iso22476-4-extrait],
    [Sonde courante], [Ø 58 mm, trois cellules, 5 MPa au plus @iso22476-4-extrait],
    [Forage], [Ø 60 à 66 mm, parois intactes @iso22476-4-extrait],
    [Contrôleur], [manomètres de 25, 60 et 100 bar @apageo-pressiometre],
    [Matériel], [sondeuse ou tarière, azote, eau, tubulure de 25 m @apageo-pressiometre],
    [En usine encombrée], [*dehors*, avec jusqu'à 6 m de hauteur libre (fiche #numero-de(<f-mat-sondage>))],
  ))

#phases(
  ([1. Commander], [Demander $E_M$, $p_f$ et $p_l^*$, les courbes et la coupe du forage. Un essai par mètre sur 10 m (fiche #numero-de(<f-mat-sondage>)) : ici, deux dans le limon et huit dans la marne. L'essai à 2 m touche presque la marne : le remonter si le forage la trouve plus haut. Un pénétromètre à quelques mètres au plus.]),
  ([2. Étalonner], [Deux essais à vide : sonde à l'air libre (résistance de la membrane), puis sonde dans un tube d'acier (dilatation de l'appareil) @tlemcen-pressiometre[p. 10]. *Exiger ces deux courbes* : dans un limon mou, la membrane compte.]),
  ([3. Forer], [Trou à peine plus large que la sonde, outil adapté au sol pour ne pas remanier la paroi @tlemcen-pressiometre[p. 10]. Avancer par passes courtes et essayer aussitôt. *Dans le limon, jamais de tricône à l'eau claire* : tarière continue à sec, ou tricône avec boue @cerema-limons[p. 2]. L'eau fausse surtout $E_M$ @cerema-limons[p. 8].]),
  ([4. Charger], [Une dizaine de paliers égaux, $Delta p approx p_l slash 10$, atteints en moins de 20 s et tenus 60 s ; volumes lus à 1, 15, 30 et 60 s @tlemcen-pressiometre[p. 12]. Pour le limon du fil rouge : #u(PO.hyp.pl_ref * 100, "kPa", d: 0) par palier.]),
  ([5. Dépouiller], [Corriger la courbe, puis lire $E_M$ sur sa partie la moins pentue et $p_l$ quand la cavité a doublé de volume @iso22476-4-extrait @tlemcen-pressiometre[p. 13 à 16].]),
  ([6. Reporter], [$E_M$ et $p_l^*$ de chaque profondeur, onglet Autres, point P1. Si la marne ne cède pas à 5 MPa, noter « plus de 5 MPa ». En déduire $alpha$ (#formule-de(<eq-alpha>)) et $beta$ (#formule-de(<eq-beta>)) avec le pénétromètre voisin.]),
)

#formule($p_l^*$, $p_l - sigma_"h0"$, donne: $"pression limite nette, celle du calcul de portance"$, avec: $sigma_"h0" = "pression horizontale du sol avant l'essai"$)

#attention[*Trois contrôles avant d'accepter les chiffres.* Le rapport $E_M slash p_l^*$ : de 8 à 14 pour un limon normalement consolidé @cerema-fondations[tableau 23] ; hors de là, soupçonner un forage remanié ou une autre nature de sol. La valeur : sous 0,2 MPa, la portance demande une étude particulière @cerema-fondations[p. 30]. Le mot « nette » : si le rapport donne $p_l$ et non $p_l^*$, retrancher $sigma_"h0"$.]

#pagebreak(weak: true)

#fiche[Fissures : carotter le sol et l'analyser] <f-mat-sol-labo>

#texte("f-mat-sol-labo")

#phases(
  ([1. Carotter], [Dehors, à quelques mètres de P1. Ici, environ 4 m : tout le limon et le haut de la marne. *Sans eau si possible*, car elle change la teneur en eau que l'on vient mesurer.]),
  ([2. Emballer], [Aussitôt : carotte dans un étui étanche, à l'abri du soleil et des chocs. Noter le sondage, la profondeur, le haut et le bas, la date.]),
  ([3. Sous le dallage], [Par les trous de carottage F1 à F3, prélever à 20, 50 et 80 cm sous le dallage pour les *sulfates* @cimbeton-2024[p. 57]. Y mesurer aussi la teneur en eau, à comparer avec celle de dehors.]),
  ([4. Analyser], [D'abord les essais simples du tableau. Les essais de retrait et de gonflement ensuite, si le bleu dépasse 2,5.]),
  ([5. Chercher l'eau], [Fuite de réseau, descente d'eau cassée, arbre proche ou abattu. Une fuite peut soulever un dallage sur terre-plein @brgm-argic[p. 80].]),
)

#tableau(colonnes: (1.25fr, 0.75fr, 2fr), entete: ([Essai], [Échantillon], [Ce qu'on en tire]),
  [*Valeur de bleu* VBS (NF P94-068)], [remanié], [sensibilité au retrait-gonflement : *moins de 2,5 faible ; 2,5 à 6 moyenne ; 6 à 8 forte ; plus de 8 très forte* @brgm-argic[p. 38]],
  [Tamisage et sédimentométrie], [remanié], [part de fines (80 µm) et d'argile (2 µm) @brgm-argic[p. 38]],
  [Limites d'Atterberg], [remanié], [plasticité de l'argile],
  [Carbonates], [remanié], [utile pour une marne @brgm-argic[p. 39]],
  [*Sulfates solubles*], [remanié], [sous dallage : au plus 0,5 % de SO#sub[4] dans l'eau, ou 0,2 % de SO#sub[3] dans l'acide ; matériaux de démolition : 0,2 % de SO#sub[4] dans l'eau @cimbeton-2024[p. 57]],
  [Teneur en eau et densité sèche], [intact], [profil par profondeur ; à refaire en fin d'été et en fin d'hiver pour voir la variation @brgm-argic[p. 39]],
  [Retrait (dessiccation)], [intact], [tassement possible si le sol sèche ; 8 à 10 jours @brgm-argic[p. 39 et 40]],
  [*Gonflement* (XP P94-090-1 ou XP P94-091)], [intact], [pression et amplitude du gonflement ; elles dépendent beaucoup de la teneur en eau de départ @brgm-argic[p. 39 et 40]],
)

#attention[*Si le sol gonfle, les calculs de ce guide ne suffisent plus.* Les formules de déformation du DTU ne valent pas pour un sol soumis au retrait ou au gonflement @dtu133-2005[6.3.1], et un dallage y est à proscrire sans traitement particulier @dtu133-2005[A.2.1]. Dans ce cas, demander un diagnostic géotechnique avant de renforcer.]

#pagebreak(weak: true)

#fiche[Du terrain au calcul : les valeurs à reporter] <f-mat-report>

Le DPL donne $q_d$ par la formule des Hollandais (annexe E du projet de norme @pren22476-2) :

#formule($q_d$, $m / (m + m') (m g h) / (A e)$, donne: $"résistance dynamique de pointe"$, avec: $e = 0,1 slash N_10$, lab: "eq-dpl", ou: (($m$, [masse du mouton], [kg]), ($m'$, [masse des tiges et de l'enclume, tige guide comprise], [kg]), ($h$, [hauteur de chute], [m]), ($A$, [section de la pointe], [m²]), ($e$, [enfoncement par coup], [m]),))

#tableau(colonnes: (1.6fr, 1fr, 1fr, 1fr), entete: ([DPL, pointe de 10 cm²], [1 tige], [2 tiges], [3 tiges]),
  [$q_d$ (MPa) pour un coup par 10 cm], ..pe.k.map(k => [#n(k, d: 3)]),
  [$N_10$ attendu dans le limon du forage #PO.hyp.forage ($q_d$ = #u(PO.hyp.qd, "MPa", d: 1))], ..pe.N_limon.map(k => [#n(k, d: 0)]),
)

#en-30-secondes[DPL : *$q_d$ (MPa) ≈ $N_10$ / 4* avec une tige, $N_10$ / 5 avec trois. DCP : *$q_d$ (MPa) ≈ 100 / enfoncement par coup (mm)*, relation du TRL établie avec un Panda, sur une grave @panda-insitutek[p. 13]. Le limon du forage #PO.hyp.forage donnerait #u(pe.dcp_limon, "mm", d: 0) par coup au DCP.]

Masses $m'$ prises au maximum de la norme (enclume #n(pe.enclume, d: 0) kg, tiges #n(pe.tige, d: 0) kg/m) : peser les siennes.

#tableau(colonnes: (1fr, 1.25fr, 1.5fr, 1.6fr), entete: ([Appareil], [À noter sur place], [À reporter dans les données d'entrée], [Ce que le calcul en tire]),
  [Panda], [$q_d$ moyen par couche], [onglet Penetrometre : code, couche, épaisseur, $q_d$], [$E_s$ (fiche #numero-de(<f-calage>)) et $p_l^*$ (section #numero-de(<ch-dal-portance>)), après calage],
  [DPL], [$N_10$ tous les 10 cm, nombre de tiges], [les mêmes, $q_d$ par la formule (#formule-de(<eq-dpl>))], [idem, avec un calage propre au DPL],
  [DCP], [mm par coup], [les mêmes, $q_d$ ≈ 100 / (mm par coup)], [épaisseurs, repérage des zones molles ; portance à confirmer],
  [Plaque légère], [$E_"vd"$, teneur en eau], [module de la couche de forme], [$E_s$ de la forme, à titre de contrôle. *Pas de portance*],
  [Pressiomètre, dehors (fiche #numero-de(<f-mat-pressiometre>))], [$E_M$ et $p_l^*$ à chaque profondeur], [onglet Autres, point P1], [les deux calages : $alpha$ pour $E_s$, $beta$ pour $p_l^*$],
  [Laboratoire (fiche #numero-de(<f-mat-sol-labo>))], [VBS, teneur en eau, sulfates, gonflement], [onglet Autres, point P2], [aucun calcul : une alerte. Sol gonflant = diagnostic géotechnique],
)

#attention[*La plaque légère ne dit rien de la portance du limon.* Elle ne rompt pas le sol, elle ne voit que 30 à 40 cm, et le limon du fil rouge (#u(D.A.forages.find(f => f.nom == D.A.pire).couches.at(1).Es, "MPa", d: 0) environ) est sous sa plage de mesure, qui commence à 15 MPa @zorn-zfg. Posée en fond de fouille, elle peut seulement repérer une zone plus molle que les autres.]

#texte("f-mat-report")
