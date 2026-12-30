#import "communs.typ": *
#let texte = lire-textes(read("../textes/20_dallage.md"))

#nouveau-chapitre()

= Le dallage sur terre-plein <p-dallage>

#vous-etes-ici(<p-dallage>)

#let A = D.A
#let F = A.forages.find(f => f.nom == A.pire)
#let s = A.s

== Comprendre le dallage <ch-dal-comprendre>

#nature("comprendre")

#en-une-phrase[Un dallage étale chaque charge sur une zone de sol de diamètre $D_"eq"$ ; plus le sol est mou, plus cette zone est grande et plus le béton fléchit. Près d'un joint, la zone est coupée en deux, dans un angle en quatre : le béton travaille alors en porte-à-faux.]

Le DTU 13.3 @dtu133-2005 calcule un dallage par deux notions (annexe C, C.3.1.1). Le *diamètre d'impact équivalent* $D_"eq"$ est celui d'une zone de sol circulaire qui, chargée directement d'une pression uniforme, tasserait en son centre autant que le dallage sous une charge concentrée de même résultante. Le *module de réaction conventionnel* $K_(D_"eq")$ est le rapport entre cette pression et ce tassement. Les deux dépendent à la fois du béton (module $E_b$, épaisseur $H$) et de toutes les couches du sol, jusqu'à une profondeur de plusieurs $D_"eq"$ : c'est ce qui distingue cette méthode d'un calcul sur « ressorts » à module de réaction constant, que le DTU écarte (C.4.1.4, note préliminaire).

Le béton du dallage sèche par le dessus ; il se raccourcit plus en surface qu'en sous-face. Ce *retrait différentiel* bombe chaque panneau : ses bords et ses angles se soulèvent, de quelques millimètres (le DTU cite 4 mm le long des joints et 8 mm aux angles dans les cas courants, 6.3.1.4, note). Une charge posée près d'un joint commence par appuyer ce porte-à-faux sur le sol ; tant qu'elle n'y suffit pas, le béton travaille en console. La charge $Q_s$ qui annule le soulèvement et la longueur soulevée $L_"sb"$ (bord) ou $L_"sa"$ (angle) en découlent (C.3.2.2 et C.3.2.3).

Un joint *conjugué* transmet une partie de la charge au panneau voisin : joint scié avec treillis soudé en tiers inférieur (5.6.5), clavetage, goujons. Un *arrêt de coulage* (joint de construction) sépare deux bétons coulés à des jours différents ; s'il n'a ni goujons ni clavetage, sa face lisse ne transmet rien. Le DTU traduit cette transmission par le coefficient $omega$ : 0,5 pour un angle entouré de trois angles conjugués, 0,3 ou 0,15 s'il n'en a que deux ou un, et 0 si les joints ne sont pas conjugués (C.3.2.2.3). En bordure, $omega = 0,5$ pour un joint conjugué (C.3.2.3.3).

#croquis("a_joints", [Trois joints de dallage en coupe : joint scié, dont la fissure engrenée et le treillis transmettent les charges ; arrêt de coulage à face lisse, qui ne transmet rien ; arrêt de coulage goujonné après coup (renfort, section #numero-de(<ch-dal-renforts>)).])

#croquis("a_mecanisme", [Ce que fait le retrait différentiel : la surface sèche et se raccourcit plus que la sous-face, le panneau se bombe et ses bords se soulèvent sur $L_"sb"$. Une charge posée là porte en console tant qu'elle n'a pas ramené le béton au contact du sol. Hauteurs exagérées ; valeurs du fil rouge.])

#norme[« Lorsque les risques d'adhérence existent, l'une des faces du clavetage doit être revêtue d'un produit désolidarisant » ; « l'un des deux côtés au moins du goujon doit être non adhérent » (DTU 13.3, 5.6.5). Et : « Un seul chargement fixe ou mobile au delà des données de calcul peut détruire la conjugaison des panneaux adjacents, et induire des pianotages générateurs des dégradations des lèvres des joints » (5.6.5, note 3).]

#texte("ch-dal-comprendre")

== Les données d'entrée : carottes et pénétromètre <ch-dal-donnees>

#nature("methode")

#fiche[Carotter le dallage et sonder le sol dans le trou] <f-carottes>

Chaque point de reconnaissance associe une carotte du dallage et un sondage au pénétromètre dynamique léger, battu dans le trou de carottage. La carotte donne l'épaisseur réelle $H$ et la résistance du béton en place (résistance caractéristique estimée selon la NF EN 13791 @en13791) ; le sondage donne, sous le dallage, l'épaisseur et la résistance de pointe $q_d$ de chaque couche, jusqu'au refus. Le DTU demande au moins 3 points de reconnaissance, plus 1 tous les 2 000 m² (5.1.2.2.3) : la même règle sert ici. Trois points suffisent pour le sol et l'épaisseur, pas pour la résistance caractéristique du béton, qui demande 8 carottes (fiches #numero-de(<f-carottes-nombre>) et #numero-de(<f-carottes-penalite>)) ; le plan d'investigation complet est à la section #numero-de(<t-dal-mesurer>).

#croquis("a_coupe_forage", [Coupe au droit du forage F2 de l'atelier de la Combe : carotte du dallage, puis Panda battu dans le trou jusqu'au refus sur la marne. Épaisseurs en cm, profondeur totale en m.], largeur: 80%)

#grid(columns: (1.15fr, 0.85fr), column-gutter: 1em,
  photo("photo_carottage_c.jpg", [Carottage au diamant : la carotteuse est fixée sur l'ouvrage, l'eau refroidit la couronne. Sur un dallage, on carotte verticalement, hors des joints et à l'écart des pieds de machine.], [USAID Vietnam, photo CDM Smith, domaine public @photo-carottage]),
  photo("photo_carotte_c.jpg", [Une carotte de béton : on y mesure l'épaisseur $H$, on y voit les granulats et les vides ; elle est ensuite écrasée pour estimer $f_"c28"$.], [Lorevdoreb, CC0 @photo-carotte]))

#fiche[Passer de la résistance de pointe au module du sol] <f-calage>

Le pénétromètre ne mesure pas de module : il mesure une résistance à l'enfoncement. Il n'existe pas de corrélation générale entre la résistance de pointe $q_d$ et le module à la plaque $E_"V2"$ @seral-panda ; la documentation du Panda ne publie que des corrélations vers la résistance de pointe statique ($q_d approx q_c$), la cohésion non drainée ($C_u = q_d slash 15$ à $q_d slash 20$, d'après Gourvès et Barjot, 1995) et l'indice CBR (corrélation du TRL) @panda-insitutek, p. 11-14.

Ce guide propose donc, pour chaque couche, de *caler* un coefficient $alpha$ sur une valeur de référence qui, elle, est un module, au droit d'un forage. Ce calage est une méthode de travail, pas une règle normalisée ; il suppose que la couche est de même nature d'un forage à l'autre, ce que le profil du pénétromètre permet justement de contrôler.

#formule($alpha_i$, $E_(s,"ref",i) / q_(d,"ref",i)$, donne: $"coefficient de la couche" i$, avec: $"module de référence" / "résistance de pointe au même endroit"$, lab: "eq-alpha")

#formule($E_(s,i)$, $alpha_i q_(d,i)$, donne: $"module de la couche" i$, avec: $"pour chaque forage"$)

*Où trouver la référence, sans camion dans le bâtiment :*

+ *Dans le dossier* : l'étude de sol d'origine (pressiomètre) et le procès-verbal de réception de la couche de forme (essai à la plaque, fait avant le dallage). C'est le cas du fil rouge.
+ *Dehors*, contre le bâtiment : un pressiomètre et un Panda côte à côte. Ils calent le sol naturel, qui est le même des deux côtés du mur ; le Panda du dedans, comparé à celui du dehors, dit si c'est bien vrai.
+ *Par défaut*, un $alpha$ prudent. Un essai en fosse, avec plaque et Panda sur les mêmes sols, a mesuré $E_"V2" slash q_d$ entre 2,4 et 3,7 pour un limon (moyenne 3,0), entre 1,6 et 3,4 pour un sable (moyenne 2,4) @aluz-panda[p. 80 et 83]. Une seule étude, sur deux sols : prendre le bas de la fourchette, et le dire dans la note de calcul.

#let sol = INV.sol
*Quelle couche soigner ?* Le sol naturel, pas la couche de forme. Sur le fil rouge, diviser par deux le module de la couche de forme n'enlève que #n(-sol.forme_moitie.dq * 100, d: 1)~% à la charge répartie admissible ; diviser par deux celui du limon en enlève #n(-sol.limon_moitie.dq * 100, d: 0)~%. Un essai à la plaque, qui ne voit que la couche de forme, apporterait donc peu ici, même en version portable (fiche #numero-de(<f-mat-plaque>)).

Sur une plate-forme neuve, un essai de plaque de Westergaard ($phi$ = 0,75 m) donne directement un module conventionnel : $E_s = 0,54 phi K_w$, pour une couche d'épaisseur égale au diamètre de la plaque (DTU 13.3, 5.1.2.3, note 2).

#fiche[Choisir le pénétromètre] <f-penetrometre>

#nature("reference")

Un pénétromètre manuel de type DCP ou DPL (fiche #numero-de(<f-mat-dpl>)) n'est pas plus adapté que le Panda pour obtenir un module : il mesure lui aussi un enfoncement par coup, que l'on convertit en indice CBR par une corrélation (CBR = 292 / DCP#super[1,12], DCP en mm par coup, attribuée à l'US Army Corps of Engineers @txdot-dcp). Le passage du CBR à un module demande une seconde corrélation, non vérifiée ici. Les deux appareils servent à *découper* le sol en couches et à en suivre l'homogénéité ; le module vient d'un essai de référence (fiche #numero-de(<f-calage>)).

#tableau(colonnes: (auto, 1fr, 1fr, 1fr),
  entete: ([Critère], [Panda (énergie variable)], [DCP (énergie constante)], [Essai de plaque, pressiomètre]),
  [Ce qu'il mesure], [Résistance de pointe dynamique $q_d$ (MPa), calculée coup par coup à partir de l'énergie mesurée du choc], [Enfoncement par coup (mm/coup) sous un mouton de 8 kg tombant de 575 mm (ASTM D6951) @astm-d6951], [Un module : $E_"V2"$ ou $K_w$ (plaque), module pressiométrique $E_M$],
  [Donne-t-il un module ?], [Non : corrélations vers $q_c$, $C_u$ et CBR seulement @panda-insitutek], [Non : corrélation vers le CBR @txdot-dcp], [Oui],
  [Passe dans un trou de carottage Ø 80 mm], [Oui], [Oui (tige de 16 mm)], [Non. Plaque de 0,60 ou 0,75 m : dallage ouvert et camion, donc exclue en intérieur ; pressiomètre : forage spécifique, dehors],
  [Norme], [NF P94-105 (octobre 2025, remplace la XP P94-105 de 2000) @nfp94-105], [ASTM D6951/D6951M-18 @astm-d6951 ; en France, contrôle de compactage à énergie constante : NF P94-063 @nfp94-063], [Plaque : NF P94-117-1 (citée par le DTU 13.3) ; pressiomètre : NF EN ISO 22476-4 (2021) @nfeniso22476-4],
  [Limites connues], [Profondeur de quelques mètres ; refus sur les graves grossières], [Ne convient ni aux matériaux traités ou cimentés, ni aux graves de plus de 50 mm @txdot-dcp], [Plaque : ne voit que la profondeur de l'ordre de son diamètre (DTU 13.3, C.3.1.1.2, note 3)],
  [Usage dans ce guide], [Découper les couches et suivre leur homogénéité ; outil retenu], [Possible à la place du Panda, mêmes limites], [Caler $alpha$ (une fois par couche et par site) : valeurs du dossier, ou pressiomètre dehors],
)

#fiche[Remblais, eau et vides : ce que le calcul ne voit pas] <f-dal-remblais>

#en-une-phrase[La formule suppose un sol plein, continu et stable ; un remblai mal tassé, une fuite ou un vide la rendent fausse sans prévenir.]

#texte("f-dal-remblais")

#tableau(colonnes: (1fr, 1.5fr, 1.7fr), entete: ([Cause], [Ce que l'on voit], [Ce que l'on fait]),
  [*Remblai* mal compacté], [creux local, souvent le long d'une longrine ou au-dessus d'une tranchée], [Panda dans chaque trou, et un point de plus au creux ; comparer les profils : une couche molle de plus change tout],
  [*Vide* sous le dallage], [son creux au marteau, joint qui bat au passage d'un chariot], [radar, puis carotte au droit du vide ; combler *avant* de calculer],
  [*Eau* : fuite, drainage bouché], [humidité, fines remontées aux joints, tassement qui continue], [chercher la canalisation, arrêter la fuite, puis refaire les sondages],
  [*Gonflement* : gypse, sulfates, argile], [panneau soulevé, fissures larges], [niveler par rapport à un point fixe, analyser le sol (fiche #numero-de(<f-mat-sol-labo>)) ; ne pas charger],
)

#texte("f-dal-remblais-2")

*Ce que coûte 1 m de remblai mou.* Remplaçons, au forage #A.pire, le premier mètre de limon par un remblai plus mou. Les modules sont des hypothèses, pour montrer l'effet :

#tableau(colonnes: (1.7fr, auto, auto, auto), entete: ([Premier mètre sous la couche de forme], [$D_"eq"$], [Charge répartie admissible], [Îlot]),
  ..(("sain", [limon mesuré, #u(CP.remblai.E_limon, "MPa", d: 1)]), ("demi", [remblai deux fois plus mou]), ("quart", [remblai quatre fois plus mou])).map(((k, t)) => { let r = CP.remblai.at(k); (t, [#u(r.Deq, "m")], [#u(r.q_adm, "kN/m²", d: 1)], [#taux(r.taux_ilot)]) }).flatten())

#attention[Un vide ne se calcule pas avec ces formules : le béton non armé y travaille en pont, et peut rompre sans prévenir. Tant qu'un vide est soupçonné, *aucune charge nouvelle*.]

== Calculer un dallage : la méthode <ch-dal-methode>

#nature("methode")

#fiche[Diamètre équivalent et module de réaction] <f-deq>

Sur un sol homogène de module $E_s$ (coefficient de Poisson $nu_s$ = 0,35), le DTU donne directement (C.3.1.1.1) :

#formule($D_"eq"$, $1,97 H (E_b / E_s)^(1 slash 3)$, donne: $"diamètre d'impact équivalent"$, avec: $"support homogène"$, lab: "eq-deq-homogene", ou: (($H$, [épaisseur du dallage], [m]), ($E_b$, [module du béton], [MPa]), ($E_s$, [module du sol], [MPa]),))

#formule($w$, $(0,57 Q) / (E_b H E_s^2)^(1 slash 3)$, donne: $"tassement sous la charge" Q$, avec: $"support homogène"$, ou: (($Q$, [charge concentrée], [kN]), ($w$, [tassement], [m]),))

Un vrai support a plusieurs couches (C.3.1.1.2). On part d'une valeur de $D_"eq"$ (par exemple $15 H$), on calcule $K_(D_"eq")$ par la somme sur les couches, on en déduit un nouveau $D_"eq"$, et on recommence jusqu'à ce que $D_"eq"$ ne change plus :

#formule($1 / K_(D_"eq")$, $sum_i [I(0, h_i) - I(0, b_i)] (1 - nu_s^2) D_"eq" / E_(s,i)$, donne: $"module de réaction du support"$, avec: $h_i, b_i = "toit et base de la couche" i "en unités de" D_"eq"$, lab: "eq-kdeq", ou: (($I(0, z)$, [coefficient d'influence du tableau C.1], none), ($nu_s$, [coefficient de Poisson du sol, 0,35], none), ($E_(s,i)$, [module de la couche $i$], [kPa]), ($K_(D_"eq")$, [module de réaction], [kN/m³]),))

#formule($D_"eq"$, $1,72 (E_b H^3 / K_(D_"eq"))^(1 slash 4)$, donne: $"diamètre équivalent"$, avec: $"nouvelle valeur, jusqu'à convergence"$, lab: "eq-deq", ou: (($E_b$, [module du béton], [kPa]), ($H$, [épaisseur], [m]), ($K_(D_"eq")$, [module de réaction], [kN/m³]),))

$I(0, z)$ est le coefficient d'influence du tableau C.1 du DTU, à la verticale du centre de la zone chargée, à la profondeur $z$ exprimée en $D_"eq"$ (extrait en annexe #numero-de(<an-c1>)). Le tassement au droit d'une charge $Q$ vaut alors $w = 4 Q slash (pi D_"eq"^2 K_(D_"eq"))$ (C.3.1.1, relation [1]).

Le module du béton à retenir est le module différé $E_"bv"$, les charges de stockage étant des charges de longue durée (6.3). Le DTU de 2005 renvoie aux « Règles en vigueur » ; ce guide applique l'Eurocode 2 @ec2, qui les a remplacées : $E_"bv"$ y est le module effectif, tiré du module sécant $E_"cm"$ (tableau 3.1) et du coefficient de fluage final $phi(infinity, t_0)$ (annexe B), avec $h_0 = 2 A_c slash u$ ; un dallage sur terre-plein ne sèche que par sa face supérieure ($u$ = 1 m par mètre de largeur), d'où $h_0 = 2 H$ @setra-ec2[annexe VI].

#formule($E_"bv"$, $E_"c,eff" = E_"cm" / (1 + phi(infinity, t_0))$, donne: $"module effectif (EC2, 7.4.3(5), expression 7.20)"$, avec: $E_"cm" = 22 (f_"cm" slash 10)^(0,3) "GPa" ; f_"cm" = f_"ck" + 8$, lab: "eq-ebv")

#formule($phi(infinity, t_0)$, $[1 + (1 - "RH" slash 100) / (0,1 h_0^(1 slash 3))] (16,8) / sqrt(f_"cm") 1 / (0,1 + t_0^(0,20))$, donne: $"coefficient de fluage final (annexe B, pour" f_"cm" <= 35 "MPa)"$, ou: (($"RH"$, [humidité relative ambiante], [%]), ($h_0$, [rayon moyen], [mm]), ($t_0$, [âge du béton au chargement], [jours]),))

Pour comparaison, les règles BAEL qui s'appliquaient en 2005 donnaient $E_"bv" = 3 700 f_"c28"^(1 slash 3)$ (A.2.1,22, commentaire @bael), soit #u(3700 * calc.pow(A.beton.fc28, 1 / 3), "MPa", d: 0) pour le béton du fil rouge, contre #u(A.beton.Ebv, "MPa", d: 0) ici : l'Eurocode donne un dallage plus souple, donc un $D_"eq"$ plus petit.

#fiche[Contrainte limite du béton non armé] <f-sigma-lim>

#formule($sigma_"lim"$, $0,21 f_"c28"^(2 slash 3)$, donne: $"contrainte admissible"$, avec: $"traction par flexion, ELS (DTU 13.3, 6.1.5)"$, lab: "eq-sigma-lim")

Le DTU précise que cette expression résulte de $sigma = 6 M slash H^2 <= 0,60 f_"t,flexion"$, avec des relations de corrélation issues de l'Eurocode 2 ; pour $f_"c28"$ = 25 MPa, elle donne 1,8 MPa (6.1.5, notes 1 et 2). Toutes les contraintes de flexion se calculent par $sigma = 6 M slash H^2$, $M$ étant un moment par unité de longueur.

#fiche[Charges en partie courante] <f-courante>

Une charge concentrée isolée crée sous elle un moment radial et un moment tangentiel égaux à $Q slash 8$ (C.4.1.4, tableau) :

#formule($M_0$, $Q / 8$, donne: $sigma = (6 M_0) / H^2 = (3 Q) / (4 H^2)$, avec: $"sous la charge"$, lab: "eq-m-centre")

Ce moment ne dépend pas du sol : une charge isolée au centre d'un panneau est limitée par le seul béton. À la distance $x$ de la charge, les moments tangentiel $M_t (x)$ et radial $M_r (x)$ décroissent, changent de signe vers $0,3 D_"eq"$ (pour $M_t$), et s'annulent vers $1,3 D_"eq"$ (tableau en annexe #numero-de(<an-moments>)). Sous plusieurs charges, on compose en un point $P$ les contraintes de chaque charge selon une droite $D_p$ d'inclinaison variable, et l'on garde le maximum (C.4.1.5) :

#formule($sigma_(r p)$, $sum_i (sigma_(r i) cos^2 psi_i + sigma_(t i) sin^2 psi_i)$, donne: $"contrainte au point" P$, avec: $psi_i = "angle entre" D_p "et la droite" P Q_i$)

Sous une charge uniforme $q$ appliquée sur une bande de largeur quelconque, le moment enveloppe vaut, en face inférieure comme en face supérieure (C.4.1.6) :

#formule($M_q$, $0,035 q D_"eq"^2$, donne: $"moment enveloppe"$, avec: $"bande chargée"$, lab: "eq-m-bande", ou: (($q$, [charge répartie], [kN/m²]), ($D_"eq"$, [diamètre équivalent], [m]), ($M_q$, [moment par mètre de largeur], [kN·m/m]),))

C'est cette formule qui donne la charge répartie admissible : le moment grandit comme $D_"eq"^2$, donc quand le sol mollit ; la charge admissible baisse d'autant, et une épaisseur plus forte ne compense pas un mauvais sol (C.4.1.6, note).

#attention[*La formule $Q slash 8$ oublie la pointe de contrainte sous une petite platine.* Sur une platine de 20 × 20 cm, les éléments finis trouvent jusqu'à #n(CP.pic, d: 1) fois plus (section #numero-de(<ch-log-comparaison>)). Pour un pied proche de la limite, diviser par deux la charge admissible du DTU, ou élargir la platine.]

#fiche[Charges près des joints : bords et angles] <f-joints>

Le retrait différentiel $epsilon''_r$ combine le retrait total du béton ($epsilon_r = 4 times 10^(-4)$ dans les conditions courantes, C.1) et le gradient thermique $C$ (20 °C/m pour un dallage à l'abri du soleil, C.3.2.1.5) :

#formule($epsilon''_r$, $epsilon_r plus.minus 1,1 Delta t times 10^(-5)$, donne: $"retrait différentiel équivalent"$, avec: $Delta t = C H ; "signe" - "si la face chaude est en surface"$, ou: (($epsilon_r$, [retrait total du béton, 4 × 10#super[−4]], none), ($C$, [gradient thermique, 20 °C/m à l'abri du soleil], none), ($H$, [épaisseur], [m]),))

#formule($L_"sb" = L_"sa"$, $(0,0375 epsilon''_r E_"bv" H / gamma)^(1 slash 2)$, donne: $"longueur soulevée (bord, angle)"$, avec: $gamma = "poids volumique du béton"$, lab: "eq-lsb", ou: (($E_"bv"$, [module différé du béton], [kPa]), ($H$, [épaisseur], [m]), ($gamma$, [poids volumique du béton, 25], [kN/m³]),))

La charge qui annule le soulèvement se calcule à partir d'un module $E_"sq"$ du support, lui-même tiré de $D_"eqv"$, diamètre équivalent calculé avec $E_"bv"$ (C.3.2.3.4 et C.3.2.2.4) :

#formule($Q_"ls"$, $0,017 epsilon''^2_r E_"bv" E_"sq" / gamma$, donne: $"charge linéique"$, avec: $E_"sq" = 7,645 E_"bv" (H / D_"eqv")^3$)

#formule($Q_s$, $Q_"ls" (2 L_"sb" + 6 H) "(bord)" ; Q_"ls" 2 L_"sb" "(angle)"$, donne: $"charge annulant le soulèvement"$)

Les charges situées dans le secteur d'angle (rayon $L_"sa"$) ou dans la bande de bord (largeur $L_"sb"$) sont ramenées à une *charge équivalente* $Q_e$ placée au sommet de l'angle ou au bord, d'autant plus faible qu'elles en sont loin (C.3.2.2.2, C.3.2.2.3, C.3.2.3.2) :

#formule($Q_e^"angle"$, $(1 - omega) sum_i Q_i (1 - d_i / L_"sa")$, donne: $"charge équivalente d'angle"$, avec: $d_i = "distance au sommet de l'angle"$, lab: "eq-qe-angle", ou: (($Q_i$, [charges situées dans le secteur d'angle], [kN]), ($omega$, [part transmise aux panneaux voisins], none), ($L_"sa"$, [longueur soulevée], [m]),))

#formule($Q_e^"bord"$, $(1 - omega) (6 H) / (L + 6 H) sum_i Q_i (1 - d_i / L_"sb")$, donne: $"charge équivalente de bord"$, avec: $d_i = "distance au joint" ; L = "distance entre charges extrêmes"$, ou: (($L$, [distance entre les charges extrêmes de la bande], [m]), ($L_"sb"$, [largeur de la bande soulevée], [m]),))

Pour plusieurs charges le long du bord, le DTU demande d'essayer plusieurs valeurs de $L$, « notamment $L = 0$ au droit d'une charge » (C.3.2.3.2), et de garder le *plus grand* $Q_e$. Compter d'office toutes les charges peut donner moins qu'une seule d'entre elles.

#en-clair[Le facteur $(1 - omega)$ est la part de la charge que le panneau garde pour lui. Pour un angle d'arrêts de coulage non conjugués, $omega = 0$ : le panneau garde tout. Pour un angle au croisement de deux joints sciés conjugués, $omega = 0,5$ : il n'en garde que la moitié. Le DTU écrit la transmission comme une diminution de la charge équivalente (C.3.2.2.3) ; ce guide applique $(1 - omega)$ à la charge, comme pour les bords.]

Le moment se calcule alors selon que la charge laisse le bord ou l'angle soulevé ($Q_e <= Q_s$), ou le ramène au contact du sol ($Q_e > Q_s$) :

#tableau(colonnes: (auto, 1fr, 1fr),
  entete: ([Cas], [Angle (C.4.2.3)], [Bord (C.4.2.4)]),
  [$Q_e <= Q_s$ : soulevé], [$M = Q_e slash 2$], [$M = Q_e / 2 dot L_"sb" / (3 H + L_"sb")$, fissure parallèle au joint],
  [$Q_e > Q_s$ : en appui], [$M = Q_s slash 2 + sum_i Q_(c i) slash 2 dot delta_i$, avec $Q_(c i) = Q_i (1 - omega) (1 - Q_s slash Q_e)$ et $delta_i = 1 - 1,64 (d_i slash D_"eq")^(1 slash 2)$], [$M = Q_s / 2 dot L_"sb" / (3 H + L_"sb") + 0,20 (Q_e - Q_s)$],
  [Dans les deux cas], [—], [moment orthogonal au joint : $0,32 Q_e$, soit $sigma = 1,92 Q_e slash H^2$],
)

#attention[Dans le texte disponible du DTU (édition 2005), la borne de $delta_i$ est illisible : « si 1,64 $(d_i slash D_"eq")^(1 slash 2)$ [signe perdu] 1, prendre $delta_i$ = 1 ». Ce guide borne $delta_i$ entre 0 et 1 ; prise à la lettre, la phrase donnerait 1, donc un moment plus grand, pour les charges éloignées de l'angle. Le classeur n° 107 d'Henry Thonier @egf-thonier fait le même choix que ce guide. Ce cas ($Q_e > Q_s$ en angle) ne se présente pas dans le fil rouge.]

#fiche[Tassements et désaffleur] <f-dal-tassement>

#texte("f-dal-tassement")

#tableau(colonnes: (1.3fr, 1.6fr, 1fr),
  entete: ([Critère], [Limite], [Article]),
  [Tassement absolu], [$L_1 slash 2000 + 20$ mm, et 30 mm au plus ; $L_1$ petit côté de l'ouvrage, charge $G + Q$ partout], [6.2.1],
  [Tassement différentiel], [$L_2 slash 2000 + 10$ mm, et 20 mm au plus ; $L_2$ distance entre les deux points], [6.2.2],
  [Désaffleur à un joint, charges roulantes], [2 mm si le joint est conjugué, 10 mm sinon], [6.2.3],
)

#formule($w$, $(1 - nu_s^2) q D sum_i (I(0, h_i) - I(0, b_i)) / E_(s,i)$, donne: $"tassement au centre d'une surface chargée"$, avec: $D = "diamètre du disque de même aire"$, lab: "eq-dal-tass", ou: (($q$, [charge répartie], [kN/m²]), ($h_i, b_i$, [toit et base de la couche $i$, en unités de $D$], none), ($E_(s,i)$, [module à long terme de la couche], [kPa]),))

#en-clair[Plus la surface chargée est grande, plus elle « sent » le sol en profondeur. Un pied de presse ne sollicite que le premier mètre ; un hall rempli de big-bags comprime toute l'épaisseur du limon.]

*Et le tranchant ?* Pour un dallage non armé, le DTU ne demande de vérifier le poinçonnement qu'au-delà de 80 kN par appui (6.3, édition de 2021). Les pieds de la presse (#u(D.machine.Q, "kN", d: 0)) en sont loin.

#fiche[Charges admissibles du dallage] <f-admissibles>

On cherche la charge qui porte la contrainte de flexion à $sigma_"lim"$ :

- charge répartie : $q_"adm" = sigma_"lim" H^2 slash (6 times 0,035 D_"eq"^2)$, d'après (@eq-m-bande) ;
- charge isolée au centre d'un panneau : $Q_"adm" = 8 sigma_"lim" H^2 slash 6$, d'après (@eq-m-centre) ;
- charge isolée en bord ou en angle : la relation entre $Q$ et $sigma$ change de forme au passage $Q_e = Q_s$ ; on cherche $Q$ par essais successifs (dichotomie dans le programme), pour une position de référence de la charge (ici, l'axe d'une platine de 20 cm, à 15 cm de chaque joint).

#en-30-secondes[Au centre d'un panneau, la charge isolée admissible ne dépend pas du sol : $M = Q slash 8$ et $sigma = 6 M slash H^2 <= sigma_"lim"$ donnent $Q_"adm" = 4 slash 3 thin sigma_"lim" H^2$. Pour le fil rouge : $4 slash 3 times #n(A.beton.sigma_lim * 1000, d: 0) times #n(A.H, d: 3)^2$ = #u(A.adm.Q_centre, "kN", d: 0), *à diviser par deux sous une platine de 20 cm*. Dans un angle d'arrêts lisses, compter trois fois moins que la formule (#u(A.adm.angles.aucun, "kN", d: 0) ici). La charge répartie, elle, dépend du sol, par $D_"eq"$ : le calcul complet est nécessaire.]

== État présent : le hall sur dallage <ch-dal-fil-rouge>

#nature("fil-rouge")


#projet[Le dallage du hall] <fr-dallage>

=== Du pénétromètre aux modules

#texte("fr-dallage")

#let ref = A.forages.find(f => f.nom == A.calage.forage)
#donnees(
  [Module de référence, couche de forme], [#u(A.calage.Es_ref.at("couche de forme"), "MPa", d: 0)], [#A.calage.origine.at("couche de forme")],
  [Module de référence, limon], [#u(A.calage.Es_ref.limon, "MPa", d: 0)], [#A.calage.origine.limon],
  [Module du substratum (marne raide)], [#u(A.substratum.Es, "MPa", d: 0)], [étude de sol d'origine ; refus du Panda],
  [Résistance du béton retenue $f_"c28"$], [#u(A.beton.fc28, "MPa", d: 0)], [carottes F1 à F3, NF EN 13791],
)

#calcul-developpe($alpha_"forme"$, $E_(s,"ref") / q_(d,"F1")$, $#n(A.calage.Es_ref.at("couche de forme"), d: 0) / #n(ref.couches.at(0).qd, d: 1)$, $#n(A.alpha.at("couche de forme"), d: 2)$)

#calcul-developpe($alpha_"limon"$, $E_(s,"ref") / q_(d,"F1")$, $#n(A.calage.Es_ref.limon, d: 0) / #n(ref.couches.at(1).qd, d: 1)$, $#n(A.alpha.limon, d: 2)$)

#tableau(colonnes: (auto, auto, auto, auto, auto, auto, auto),
  entete: ([Forage], [$H$ (cm)], [Forme : ép. (m)], [$q_d$ → $E_s$ (MPa)], [Limon : ép. (m)], [$q_d$ → $E_s$ (MPa)], [$D_"eq"$ (m)]),
  ..A.forages.map(f => ([#f.nom], [#n(f.H * 100, d: 1)], [#n(f.couches.at(0).ep)], [#n(f.couches.at(0).qd, d: 1) → #n(f.couches.at(0).Es, d: 1)], [#n(f.couches.at(1).ep)], [#n(f.couches.at(1).qd, d: 1) → #n(f.couches.at(1).Es, d: 1)], [#n(f.Deq, d: 3)])).flatten(),
)

Le forage #A.pire, où le dallage est le plus mince et le sol le plus mou, donne le plus grand $D_"eq"$ et donc le plus grand moment sous charge répartie : c'est lui qui est retenu pour toute la suite.

=== Diamètre équivalent au forage #A.pire

#calcul-developpe($E_"cm"$, $22 (f_"cm" slash 10)^(0,3)$, $22 times (#n(A.beton.fcm, d: 0) slash 10)^(0,3)$, $#u(A.beton.Ecm, "MPa", d: 0)$)

#calcul-developpe($phi(infinity, t_0)$, $[1 + (1 - "RH" slash 100) / (0,1 h_0^(1 slash 3))] (16,8) / sqrt(f_"cm") 1 / (0,1 + t_0^(0,20))$, $[1 + (1 - #n(A.beton.RH, d: 0) slash 100) / (0,1 times #n(A.beton.h0, d: 0)^(1 slash 3))] (16,8) / sqrt(#n(A.beton.fcm, d: 0)) 1 / (0,1 + #n(A.beton.t0, d: 0)^(0,20))$, $#n(A.beton.phi, d: 2)$)

#calcul-developpe($E_"bv"$, $E_"cm" / (1 + phi)$, $#n(A.beton.Ecm, d: 0) / (1 + #n(A.beton.phi, d: 2))$, $#u(A.beton.Ebv, "MPa", d: 0)$)

Hypothèses : $h_0 = 2 H$ avec l'épaisseur moyenne des carottes ; RH = #n(A.beton.RH, d: 0)~% (local chauffé, sous abri) ; dallage chargé à $t_0$ = #n(A.beton.t0, d: 0) jours. Un dallage ancien chargé aujourd'hui fluerait moins : l'hypothèse est du côté de la sécurité pour les contraintes.

Itérations des formules (@eq-kdeq) et (@eq-deq), à partir de $D_"eq" = 15 H$ :

#tableau(colonnes: (auto, 1fr, 1fr, 1fr),
  entete: ([Itération], [$D_"eq"$ de départ (m)], [$K_(D_"eq")$ (kN/m³)], [$D_"eq"$ obtenu (m)]),
  ..F.iterations.enumerate().map(((i, it)) => ([#(i + 1)], [#n(it.Deq, d: 3)], [#n(it.K, d: 0)], [#n(it.Deq_suivant, d: 3)])).flatten(),
)

Détail de la dernière itération, couche par couche ($z$ en unités de $D_"eq"$) :

#tableau(colonnes: (1.2fr, auto, auto, auto, auto, auto, auto),
  entete: ([Couche], [$E_s$ (MPa)], [$h_i$], [$b_i$], [$I(0, h_i)$], [$I(0, b_i)$], [terme (10⁻⁴ m³/kN)]),
  ..F.detail.zip(F.couches).map(((t, c)) => ([#c.nom], [#n(c.Es, d: 1)], [#n(t.h, d: 3)], [#if t.b == none [∞] else [#n(t.b, d: 3)]], [#n(t.Ih, d: 4)], [#n(t.Ib, d: 4)], [#n(t.terme * 1e4, d: 3)])).flatten(),
)

#calcul-developpe($D_"eq"$, $1,72 (E_"bv" H^3 / K_(D_"eq"))^(1 slash 4)$, $1,72 (#n(A.beton.Ebv * 1000, d: 0) times #n(A.H, d: 3)^3 / #n(A.KDeq, d: 0))^(1 slash 4)$, $#u(A.Deq, "m", d: 2)$)

Une charge est concentrée si sa plus grande dimension est inférieure à $D_"eq" slash 8$ = #u(A.Deq_sur_8, "m", d: 2) : c'est le cas des platines de 20 cm de la presse.

=== Contrainte limite et soulèvements

#calcul-developpe($sigma_"lim"$, $0,21 f_"c28"^(2 slash 3)$, $0,21 times #n(A.beton.fc28, d: 0)^(2 slash 3)$, $#u(A.beton.sigma_lim, "MPa", d: 2)$)

#calcul-developpe($epsilon''_r$, $epsilon_r - 1,1 C H times 10^(-5)$, $4 times 10^(-4) - 1,1 times 20 times #n(A.H, d: 3) times 10^(-5)$, $#n(s.eps2 * 1e4, d: 3) times 10^(-4)$)

#calcul-developpe($L_"sb"$, $(0,0375 epsilon''_r E_"bv" H / gamma)^(1 slash 2)$, $(0,0375 times #n(s.eps2 * 1e4, d: 3) times 10^(-4) times #n(A.beton.Ebv * 1000, d: 0) times #n(A.H, d: 3) / 25)^(1 slash 2)$, $#u(s.Lsb, "m", d: 2)$)

#calcul-developpe($E_"sq"$, $7,645 E_"bv" (H / D_"eqv")^3$, $7,645 times #n(A.beton.Ebv, d: 0) times (#n(A.H, d: 3) / #n(A.Deq, d: 3))^3$, $#u(s.Esq, "MPa", d: 2)$)

#calcul-developpe($Q_"ls"$, $0,017 epsilon''^2_r E_"bv" E_"sq" / gamma$, $"valeurs ci-dessus, en kN et m"$, $#u(s.Qls, "kN/m", d: 2)$)

#calcul-developpe($Q_s$, $Q_"ls" 2 L_"sb" "(angle)" ; Q_"ls" (2 L_"sb" + 6 H) "(bord)"$, $#n(s.Qls) times 2 times #n(s.Lsb) ; #n(s.Qls) times (2 times #n(s.Lsb) + 6 times #n(A.H, d: 3))$, $#u(s.Qs_angle, "kN", d: 1) ; #u(s.Qs_bord, "kN", d: 1)$)

=== Charges admissibles du dallage

#calcul-developpe($q_"adm"$, $(sigma_"lim" H^2) / (6 times 0,035 D_"eq"^2)$, $(#n(A.beton.sigma_lim * 1000, d: 0) times #n(A.H, d: 3)^2) / (0,21 times #n(A.Deq, d: 3)^2)$, $#u(A.adm.q_adm, "kN/m²", d: 1)$, lab: "eq-dal-qadm")

#calcul-developpe($Q_"adm"^"centre"$, $(8 sigma_"lim" H^2) / 6$, $(8 times #n(A.beton.sigma_lim * 1000, d: 0) times #n(A.H, d: 3)^2) / 6$, $#u(A.adm.Q_centre, "kN", d: 1)$, lab: "eq-dal-Qadm")

Charge isolée de référence, à #u(A.d_ref * 100, "cm", d: 0) de chaque joint ($d$ = #u(A.adm.d_angle, "m", d: 3) du sommet de l'angle) :

#tableau(colonnes: (1.6fr, auto, 1fr),
  entete: ([Position de la charge], [$omega$], [Charge admissible]),
  [Centre d'un panneau, formule du DTU], [—], [#u(A.adm.Q_centre, "kN", d: 1)],
  [Centre, platine de 20 cm, éléments finis], [—], [#u(A.adm.Q_centre / CP.pic, "kN", d: 1)],
  [Bord d'un joint conjugué], [0,5], [#u(A.adm.bords.at("conjugué"), "kN", d: 1)],
  [Bord d'un arrêt de coulage], [0], [#u(A.adm.bords.at("non conjugué"), "kN", d: 1)],
  [Angle, croisement de joints sciés (3 angles adjacents)], [0,5], [#u(A.adm.angles.at("3 angles"), "kN", d: 1)],
  [Angle, 2 angles adjacents], [0,3], [#u(A.adm.angles.at("2 angles"), "kN", d: 1)],
  [Angle, arrêt de coulage × joint scié (1 angle adjacent)], [0,15], [#u(A.adm.angles.at("1 angle"), "kN", d: 1)],
  [Angle, croisement d'arrêts de coulage], [0], [#u(A.adm.angles.aucun, "kN", d: 1)],
)

#en-clair[Le même dallage, sur le même sol, porte, selon le DTU, #u(A.adm.Q_centre, "kN", d: 0) au centre d'un panneau (la moitié sous une petite platine) et #u(A.adm.angles.aucun, "kN", d: 0) dans un angle d'arrêts de coulage. Un pied de machine de 20 kN, sans danger au centre, est à la limite dans l'angle.]

#attention[Ces charges sont celles des formules du DTU. Sous une petite platine de 20 × 20 cm, le calcul par éléments finis est plus sévère au centre et le long d'un bord libre : voir la section #numero-de(<ch-log-comparaison>) avant de les utiliser pour un pied plus lourd que ceux de la presse.]

#let T = ET.A.tassement
#let Ca = ET.A.cas
=== L'usage actuel

Le hall sert aujourd'hui de stockage courant, #u(ET.A.q, "kN/m²", d: 0) au plus (relevé fictif).

#verdict([état présent, contrainte ($0,035 q D_"eq"^2$)], Ca.present)

#verdict([état présent, tassement absolu (#u(T.present.w_abs, "mm", d: 1) pour #u(T.lim_abs, "mm", d: 0))], T.present.taux_abs)

#texte("fr-dallage-2")

== État projeté : la presse et l'îlot <ch-dal-projete>

#nature("fil-rouge")

=== La presse au centre d'un panneau (M1)

#texte("ch-dal-projete")

#tableau(colonnes: (auto, auto, auto, auto, auto, auto, auto),
  entete: ([Pied], [Distance (m)], [$x slash D_"eq"$], [$M_t$ (kN·m/m)], [$M_r$ (kN·m/m)], [$sigma_r$ (MPa)], [$sigma_t$ (MPa)]),
  ..A.m1.contributions.enumerate().map(((i, c)) => ([#(i + 1)], [#n(c.dist)], [#n(c.x_sur_Deq, d: 3)], [#n(c.Mt, d: 3)], [#n(c.Mr, d: 3)], [#n(c.sr, d: 3)], [#n(c.st, d: 3)])).flatten(),
)

Le maximum de la composition est atteint pour une droite $D_p$ inclinée de #n(A.m1.angle, d: 0)° :

#calcul-developpe($sigma_"max"$, $max_(D_p) sum_i (sigma_(r i) cos^2 psi_i + sigma_(t i) sin^2 psi_i)$, $"programme, pas de 1°"$, $#u(A.m1.sigma, "MPa", d: 3)$)

#verdict([presse au centre d'un panneau, $sigma slash sigma_"lim"$], A.m1.taux)

=== La presse dans un angle (M2 et M2')

Le pied 1 est à #u(A.d_ref * 100, "cm", d: 0) de chaque joint ; seuls les pieds situés à moins de $L_"sa"$ = #u(s.Lsa, "m", d: 2) du sommet comptent.

#croquis("a_angle", [Secteur d'angle de rayon $L_"sa"$ et position des pieds de la presse ; seul le pied 1 est dans le secteur.], largeur: 85%)

#for (nom, titre) in (("3 angles", [croisement de joints sciés (M2')]), ("1 angle", [arrêt de coulage × joint scié]), ("aucun", [croisement d'arrêts de coulage (M2)])) {
  let r = A.m2.at(nom)
  [*#titre* : $omega$ = #n(r.omega, d: 2).]
  calcul-developpe($Q_e$, $(1 - omega) sum_i Q_i (1 - d_i / L_"sa")$, $(1 - #n(r.omega, d: 2)) times #n(r.charges.at(0).Q, d: 0) times (1 - #n(r.charges.at(0).d, d: 3) / #n(s.Lsa, d: 3))$, $#u(r.Qe, "kN", d: 2)$)
  [$Q_e$ = #u(r.Qe, "kN", d: 2) #if r.Qe <= r.Qs [$<=$] else [$>$] $Q_s$ = #u(r.Qs, "kN", d: 2) : l'angle reste #if r.cas == "soulevé" [soulevé, $M = Q_e slash 2$.] else [en appui.]]
  calcul-developpe($sigma$, $(6 M) / H^2 = (3 Q_e) / H^2$, $(3 times #n(r.Qe, d: 2)) / #n(A.H, d: 3)^2$, $#u(r.sigma, "MPa", d: 2)$)
  verdict([presse dans l'angle : #titre], r.taux)
}

#attention[Le même pied, au même endroit d'un panneau, passe avec un taux de #n(A.m2.at("3 angles").taux) dans un angle de joints sciés et ne passe plus (#n(A.m2.aucun.taux)) dans un angle d'arrêts de coulage. C'est l'effet des joints de construction annoncé en tête de partie.]

=== La presse le long d'un arrêt de coulage (M3)

Deux pieds sont à #u(A.d_ref * 100, "cm", d: 0) de l'arrêt, à $L$ = #u(D.machine.entraxe_long, "m") l'un de l'autre. On essaie les deux longueurs, un pied seul ($L = 0$) puis les deux ensemble :

#tableau(colonnes: (1.4fr, auto, auto, auto), entete: ([Arrêt lisse, charges comptées], [$L$], [$Q_e$], [Taux]),
  ..A.m3.at("non conjugué").essais.slice(0, 2).map(r => (if r.n == 1 [un pied seul] else [les deux pieds], [#u(r.L, "m")], [#u(r.Qe, "kN", d: 1)], [#taux(r.taux)])).flatten())

#texte("ch-dal-projete-2")

#for (nom, r) in A.m3 {
  calcul-developpe($Q_e$, $(1 - omega) (6 H) / (L + 6 H) sum_i Q_i (1 - d_i / L_"sb")$, $(1 - #n(r.omega, d: 1)) times #n(6 * A.H, d: 3) / #n(r.L + 6 * A.H, d: 3) times #n(D.machine.Q, d: 0) times (1 - #n(A.d_ref) / #n(s.Lsb, d: 3))$, $#u(r.Qe, "kN", d: 2)$)
  [Joint #nom : bord #r.cas ; moment parallèle au joint $sigma$ = #u(r.sigma, "MPa", d: 3) ; moment orthogonal $sigma = 1,92 Q_e slash H^2$ = #u(r.sigma_orth, "MPa", d: 3).]
  verdict([presse le long d'un joint #nom], r.taux)
}

#attention[Le long d'un arrêt *non conjugué* (lisse), ce verdict du DTU n'est pas confirmé par les éléments finis : la contrainte y est plus forte, à la limite ou au-delà. Ne pas y poser la presse ; garder l'axe des pieds à plus de 25 cm de l'arrêt (section #numero-de(<ch-log-comparaison>)).]

=== L'îlot de big-bags

#calcul-developpe($M_q$, $0,035 q D_"eq"^2$, $0,035 times #n(A.stock.q) times #n(A.Deq, d: 3)^2$, $#u(A.stock.M, "kN·m/m", d: 2)$)

#calcul-developpe($sigma$, $(6 M_q) / H^2$, $(6 times #n(A.stock.M)) / #n(A.H, d: 3)^2$, $#u(A.stock.sigma, "MPa", d: 2)$)

#verdict([îlot de deux niveaux de big-bags, en partie courante], A.stock.taux)

Le dallage admet #u(A.adm.q_adm, "kN/m²", d: 1), soit #n(A.niveaux_max, d: 1) niveaux de big-bags : la contrainte permet de gerber jusqu'à 3 niveaux. Les tassements le permettent aussi, comme on va le voir.

=== Les charges qui cohabitent

La presse et l'îlot ne sont pas seuls dans le hall : le stockage courant de #u(ET.A.q, "kN/m²", d: 0) reste autour. Son moment enveloppe agit en face supérieure comme en face inférieure : on ajoute donc les contraintes, ce qui est prudent.

#let lc(nom, a, b, q) = ([#nom], [#taux(a)], [#taux(b)], [#q])
#tableau(colonnes: (2.4fr, 1fr, 1.2fr, 1.4fr),
  entete: ([Position de la presse], [Seule], [Avec 5 kN/m² autour], [Stockage admissible autour (kN/m²)]),
  ..lc([Centre d'un panneau (M1)], Ca.m1, Ca.m1_hall, n(Ca.q_max.m1, d: 1)),
  ..lc([Angle de deux joints sciés (M2')], Ca.angles.at("3 angles").seul, Ca.angles.at("3 angles").hall, n(Ca.q_max.at("3 angles"), d: 1)),
  ..lc([Angle arrêt de coulage × joint scié], Ca.angles.at("1 angle").seul, Ca.angles.at("1 angle").hall, n(Ca.q_max.at("1 angle"), d: 1)),
  ..lc([Angle de deux arrêts de coulage (M2)], Ca.angles.aucun.seul, Ca.angles.aucun.hall, [aucun]),
)

#attention[L'angle entre un arrêt de coulage et un joint scié passe si la presse est seule (#n(Ca.angles.at("1 angle").seul)) et *ne passe plus* avec le stockage courant autour (#n(Ca.angles.at("1 angle").hall)). Quant à l'îlot collé à la presse, au centre d'un panneau, il épuise tout (#n(Ca.m1_ilot, d: 3)) : les écarter de $1,3 D_"eq"$ = #u(ET.A.d_ecart, "m", d: 1), distance au-delà de laquelle les moments s'annulent.]

=== Tassements et désaffleur

#let lt(nom, r) = ([#nom], [#n(r.w_abs, d: 1)], [#taux(r.taux_abs)], [#n(r.w_dif, d: 1)], [#taux(r.taux_dif)])
#tableau(colonnes: (2.3fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Charge], [Absolu, tout le hall chargé (mm)], [Taux], [Différentiel, îlot seul (mm)], [Taux]),
  ..lt([Présent, #u(ET.A.q, "kN/m²", d: 0)], T.present),
  ..lt([Îlot de deux niveaux], T.ilot),
  ..lt([Trois niveaux], T.trois),
  ..lt([Deux niveaux, limon deux fois plus mou], T.ilot_mou),
  ..lt([Trois niveaux, limon deux fois plus mou], T.trois_mou),
)

Limites : #u(T.lim_abs, "mm", d: 0) en absolu (hall de #n(T.hall.at(1), d: 0) m de large) ; #u(T.ilot.lim_dif, "mm", d: 1) en différentiel, entre le centre de l'îlot et un point non chargé à #u(T.ilot.d2, "m", d: 0). *Trois niveaux passent*, même si le limon est deux fois plus mou que mesuré.

#let De = ET.A.desaffleur
#tableau(colonnes: (2.3fr, 1fr, 1fr, 1fr),
  entete: ([Presse dans un angle], [Enfoncement du coin (mm)], [Limite (mm)], [Taux]),
  [Deux joints sciés conjugués], [#n(De.at("3 angles").w, d: 1)], [2], [#taux(De.at("3 angles").taux)],
  [Un arrêt lisse, un joint conjugué], [#n(De.at("1 angle").w, d: 1)], [2], [#taux(De.at("1 angle").taux)],
  [Deux arrêts lisses], [#n(De.aucun.w, d: 1)], [10], [#taux(De.aucun.taux)],
)

#specialiste[Tassements élastiques d'une surface souple : la raideur du dallage, négligée, les réduit. Point voisin supposé immobile, ce qui majore le différentiel. Les modules $E_s$ doivent être ceux du _long terme_, fournis par l'étude géotechnique (6.3 de l'édition de 2021) : le calage au pénétromètre ne les donne pas, d'où la ligne « deux fois plus mou ». Le désaffleur est ici l'enfoncement total du coin (six fois le tassement au centre, soulèvement ignoré, C.3.2.2.5) ; le panneau voisin descend aussi quand le joint est conjugué, donc la vraie différence est plus faible. Le DTU vise les charges roulantes ; la limite est appliquée à la presse par analogie. Contrôle du calcul : le disque équivalent donne #u(ET.A.controle.disque, "mm", d: 2) sur sol homogène, contre #u(ET.A.controle.rect, "mm", d: 2) par la solution exacte de Boussinesq pour le rectangle.]

=== Ce qui fait varier le résultat

#texte("ch-dal-projete-3")

#courbe("sol_epaisseur", [Charge répartie admissible selon le module du limon, pour trois épaisseurs de dallage (forage #A.pire, couche de forme et marne inchangées). Le sol compte plus que l'épaisseur : passer de 14 à 20 cm gagne moins que doubler le module du limon.])

#courbe("position", [Charge isolée admissible selon sa position, platine à #u(A.d_ref * 100, "cm", d: 0) de chaque joint (fil rouge). Le même dallage porte trois fois moins dans un angle d'arrêts lisses qu'au centre d'un panneau.])

#courbe("distance_angle", [Taux de travail d'un pied de #u(D.machine.Q, "kN", d: 0) selon la distance de son axe au sommet de l'angle, pour les trois cas de conjugaison. Au-delà du point où chaque courbe rejoint le palier, c'est la charge au centre qui gouverne.])

== Où poser une charge : carte d'un dallage <ch-dal-carte>

#let K = A.carte

#astuce[La page `Carte_joints.html`, livrée avec ce guide, redessine cette carte pour une charge quelconque de 5 à 60 kN, avec ou sans conjugaison des arrêts de coulage et des joints sciés ; au survol, elle dit si l'axe d'un pied peut se trouver à l'endroit pointé, et pourquoi. Ses distances sont calculées par le programme du guide.]
#let cal = K.calepinage

#nature("methode")

#fiche[Disposer les joints selon le DTU 13.3] <f-joints-dtu>

#texte("f-joints-dtu")

#tableau(colonnes: (auto, 1fr),
  entete: ([Article], [Règle]),
  [5.6.6], [Joints de retrait d'un dallage non armé : le plus grand côté d'un panneau est au plus de 6 m sous abri, 5 m aux intempéries. Une couche de glissement en sable de 20 mm autorise 35 % de plus ; un panneau solidarisé sur un côté divise ces valeurs par 2. Le rapport des côtés est compris entre 1 et 1,5, sauf en périphérie. Les joints sciés ne sont pas nécessaires pour un dallage armé.],
  [5.6.1], [L'arrêt de coulage (joint de construction) coïncide généralement avec un joint de retrait, de dilatation ou d'isolement ; sinon, le monolithisme est assuré par des armatures de couture.],
  [5.6.5], [Tous les joints sont conjugués (clavetage, goujons lisses, ou treillis soudé général en tiers inférieur à 0,06 % pour les joints sciés), sauf zones non circulées délimitées par les documents du marché. Si deux panneaux voisins sont coulés à un mois d'intervalle ou plus, la conjugaison doit permettre leur retrait différentiel le long du joint.],
  [5.6.4], [Joint d'isolement (type 1), sur toute l'épaisseur, contre les poteaux, longrines, murs et massifs : il ne transmet rien.],
  [5.6.3], [Joints de dilatation : seulement pour les dallages non couverts, sauf usage particulier.],
  [5.6.7], [Un joint traversant (types 1, 2 ou 3) soumis à circulation est protégé (profilé scellé, par exemple) si son espacement dépasse les valeurs de 5.6.6.],
  [5.6], [Les joints font l'objet d'un calepinage ; les joints en quinconce ne sont pas admis.],
)

L'édition de 2021 @dtu133-2021 écrit 5 m ± 10~% et 6 m ± 10~% ; le signe était perdu dans le texte disponible de 2005. Dans la copie consultée, elle ne reprend pas la majoration de 35~% pour une couche de glissement. Cimbéton donne 6 m @cimbeton-ctb96[3.15.2.2] @cimbeton-2024[p. 54]. Ce guide applique 5 et 6 m, sans la tolérance : c'est le choix prudent.

#projet[Où poser la presse sur un dallage de 35 m × 15 m] <fr-carte>

On reprend le dallage du hall (même béton, même sol, forage #A.pire) sur une surface de #u(cal.X, "m", d: 0) × #u(cal.Y, "m", d: 0), sous abri. Les arrêts de coulage sont demandés tous les $X slash 3$ et $Y slash 3$.

*Joints de retrait.* Le plus petit nombre de panneaux égaux qui respecte 5.6.6 est #cal.nx × #cal.ny : panneaux de #u(cal.px, "m") × #u(cal.py, "m"), rapport des côtés #n(cal.rapport), compris entre 1 et 1,5. Un découpage en $X slash 6$ et $Y slash 6$ donnerait des panneaux de #n(cal.X / 6) × #n(cal.Y / 6) m, de rapport #n((cal.X / 6) / (cal.Y / 6)) : non conforme.

*Arrêts de coulage.* Tous les $X slash 3$ (#u(cal.X / 3, "m")) et $Y slash 3$ (#u(cal.Y / 3, "m")), ils tombent sur des joints de retrait, comme le demande 5.6.1. Dans le sens $Y$, les deux joints intérieurs sont donc des arrêts. Espacés de plus de 6 m dans le sens $X$, les arrêts circulés doivent être protégés (5.6.7).

#texte("fr-carte")

#croquis("a_carte_plan", [Dallage de 35 m × 15 m : joints de retrait sciés (tiretés), arrêts de coulage (traits forts), joints d'isolement le long des murs ; en rouge, les zones interdites à un pied de 30 kN quand les arrêts sont lisses (non conjugués). Le cadre en trait mixte est le détail des figures suivantes.])

#texte("fr-carte-2")

#let tiret(v) = if v < 0.005 { [—] } else { [#n(v)] }
#tableau(colonnes: (auto, auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Pied (kN)], [Taux au centre], [Angle $omega$ = 0,5 (m)], [Angle $omega$ = 0,3 (m)], [Angle $omega$ = 0,15 (m)], [Angle $omega$ = 0 (m)], [Bord conjugué (m)], [Bord non conjugué (m)]),
  ..K.distances.map(d => ([#n(d.Q, d: 0)], taux(d.taux_centre), tiret(d.angles.at("3 angles")), tiret(d.angles.at("2 angles")), tiret(d.angles.at("1 angle")), tiret(d.angles.aucun), tiret(d.bords.at("conjugué")), tiret(d.bords.at("non conjugué")))).flatten(),
)

Les angles du dallage prennent, selon le type des deux joints qui s'y croisent, les valeurs de $omega$ suivantes (C.3.2.2.3 ; le bord du dallage ne transmet rien) :

#let nom-joint = (P: [bord (isolement)], A: [arrêt de coulage], R: [joint scié])
#tableau(colonnes: (1fr, 1fr, auto, auto),
  entete: ([Joint dans le sens $Y$], [Joint dans le sens $X$], [Arrêts conjugués], [Arrêts lisses]),
  ..K.angles.conforme.zip(K.angles.arrets_lisses).map(((c, l)) => (nom-joint.at(c.at(0)), nom-joint.at(c.at(1)), [#c.at(2)], [#l.at(2)])).flatten(),
)

#croquis("a_carte_conforme", [Détail, arrêts de coulage conjugués (goujons ou clavetage, conforme au DTU) : pour un pied de 30 kN, seuls le bord le long du mur et les angles qui s'y appuient sont interdits.])

#croquis("a_carte_arrets_lisses", [Détail, arrêts de coulage lisses (non conjugués, défaut courant des dallages existants) : une bande de #u(K.distances.find(d => d.Q == 30).bords.at("non conjugué") * 100, "cm", d: 0) le long de chaque arrêt et un disque de #u(K.distances.find(d => d.Q == 30).angles.aucun * 100, "cm", d: 0) de rayon à leur croisement s'ajoutent aux zones du mur.])

#let d20 = K.distances.find(d => d.Q == 20)
#en-clair[Pour la presse (pieds de 20 kN), sur ce dallage aux arrêts lisses : aucun pied à moins de #u(d20.angles.aucun * 100, "cm", d: 0) d'un croisement d'arrêts, ou d'un angle formé par un arrêt et le mur, ni à moins de #u(d20.angles.at("1 angle") * 100, "cm", d: 0) d'un croisement entre un arrêt et un joint scié ; les bords seuls ne la limitent pas. Avec des arrêts conjugués, il ne reste que les angles contre le mur (#u(d20.angles.at("1 angle") * 100, "cm", d: 0)). Les zones sont étroites : il suffit d'orienter la machine pour que ses pieds les évitent.]

#croquis("m_dallage", [Où poser la presse : l'idéal est le centre d'un panneau, ses quatre pieds loin de tout joint ; un pied sur un croisement d'arrêts lisses est à éviter. Zones interdites tracées pour l'axe d'un pied de 20 kN.])

#texte("fr-carte-3")

Ces cartes valent pour une charge isolée. Les pieds d'une même machine, distants de plus de $L_"sa"$ = #u(A.s.Lsa, "m") l'un de l'autre, ne sont pas dans le même secteur d'angle ; le long d'un même bord, la formule de la charge équivalente réduit leur effet par le facteur $6 H slash (L + 6 H)$ : la carte d'une charge isolée est donc du côté de la sécurité. Elles ne disent rien des tassements, ni des charges réparties près des joints, non traitées ici.

== État renforcé : déplacer ou goujonner <ch-dal-renforts>

#nature("renfort")

Presse seule, la position qui ne passe pas est M2 : un pied dans l'angle de deux arrêts de coulage (taux #n(A.m2.aucun.taux)). Avec le stockage courant autour, l'angle qui garde un arrêt lisse ne passe pas non plus. Les solutions :

#tableau(colonnes: (1.4fr, 1fr, auto),
  entete: ([Solution], [Calcul], [Taux : seule ; avec 5 kN/m²]),
  [R1 : déplacer la presse au centre d'un panneau (position M1)], [C.4.1.5, section #numero-de(<ch-dal-projete>)], [#taux(ET.A.cas.m1) ; #taux(ET.A.cas.m1_hall)],
  [R2 : goujonner l'un des deux arrêts de coulage : l'angle n'a plus qu'un angle adjacent conjugué], [$omega$ = 0,15], [#taux(ET.A.cas.angles.at("1 angle").seul) ; #taux(ET.A.cas.angles.at("1 angle").hall)],
  [R2' : goujonner les deux arrêts : l'angle redevient un croisement conjugué], [$omega$ = 0,5], [#taux(ET.A.cas.angles.at("3 angles").seul) ; #taux(ET.A.cas.angles.at("3 angles").hall)],
  [R3 : massif indépendant sous la presse, désolidarisé par un joint d'isolement (5.6.4)], [à dimensionner (fondation)], [—],
)

*R1 est retenue* : elle ne coûte rien et laisse le plus de marge. Si la presse doit rester dans l'angle, goujonner *les deux* arrêts (R2') : un seul (R2) oblige à limiter le stockage voisin à #u(ET.A.cas.q_max.at("1 angle"), "kN/m²", d: 1).

Le goujonnage après coup suit les conditions du DTU pour les goujons (C.5.2) : goujons cylindriques lisses, non adhérents d'un côté au moins, à mi-épaisseur du dallage, avec une déviation de 5~% au plus, un diamètre d'au moins $0,1 H$ (soit #u(A.goujons.diam_min * 1000, "mm", d: 0) ici) et d'au plus 18 mm, à raison de 3 par mètre et d'une longueur de 500 mm ; ces dispositions ne valent pas pour un joint pouvant s'ouvrir de plus de 12 mm (édition de 2021).

#faire-eviter(
  faire: ([Relever le plan des joints *et* des arrêts de coulage avant de placer une machine ; un arrêt se reconnaît à un désaffleur, à une ligne droite sans trait de scie, à une fissure franche.], [Placer les pieds lourds à plus de $L_"sa"$ des joints, ou orienter la machine pour qu'aucun pied ne tombe dans un angle.], [Vérifier le dallage au forage le plus défavorable (le plus mince, le sol le plus mou).]),
  eviter: ([Calculer une charge de pied « au centre » sans regarder où tombent les joints.], [Compter sur un film polyéthylène ou un treillis non continu pour conjuguer un arrêt de coulage.], [Déduire un module du sol d'un pénétromètre sans essai de calage.]),
)

== Portance du sol : le sol peut-il céder ? <ch-dal-portance>

#nature("methode")

#let h = PO.hyp
#en-une-phrase[Le tassement dit de combien le sol s'enfonce ; la portance dit s'il peut *céder*. Ce sont deux calculs, et il faut les deux.]

La norme NF P94-261 calcule la portance à partir de la *pression limite* du pressiomètre. Formules et coefficients sont lus dans le guide du Cerema @cerema-fondations[p. 29 à 42].

#formule($q_"net"$, $k_p p_"le"^*$, donne: $"résistance nette du sol"$, avec: $k_p = 0,8 "au moins, pour une argile ou un limon"$, lab: "eq-qnet", ou: (($k_p$, [facteur de portance ; il augmente avec l'encastrement], none), ($p_"le"^*$, [pression limite nette moyenne sur 1,5 $B$ sous la semelle], [kPa]),))

#formule($"taux"$, $(V_d / A - q_0) (gamma_"R;v" gamma_"R;d;v") / q_"net"$, donne: $"pression ajoutée au poids des terres, comparée à ce que le sol peut recevoir ; à garder" <= 1$, avec: $gamma_"R;d;v" = 1,2 ; quad gamma_"R;v" = 2,3 "(ELS)" ; 1,4 "(ELU)" ; 1,2 "(accident)"$, lab: "eq-portance", ou: (($V_d$, [charge verticale sous la semelle, poids compris], [kN]), ($A$, [surface de la semelle], [m²]), ($q_0$, [pression des terres au niveau de l'assise], [kPa]),))

=== Du pénétromètre à la pression limite

La norme admet directement le pressiomètre et le pénétromètre _statique_. Tout autre essai exige un coefficient validé par des essais de chargement @cerema-fondations[p. 28]. Un Panda ou un DPL ne suffit donc pas seul ; *calé sur un pressiomètre voisin, il transporte la valeur sous chaque semelle.*

#formule($p_l^*$, $q_d / beta$, donne: $"pression limite à chaque point"$, avec: $beta = q_"d,ref" / p_"l,ref"^* "au point de calage"$, lab: "eq-beta")

#calcul-developpe($beta$, $q_"d,ref" / p_"l,ref"^*$, $#n(h.qd_ref, d: 1) / #n(h.pl_ref)$, $#n(h.beta, d: 1)$)
#calcul-developpe($p_l^*$, $q_d / beta$, $#n(h.qd, d: 1) / #n(h.beta, d: 1)$, $#u(h.pl, "MPa", d: 2)$)
#calcul-developpe($q_"net"$, $k_p p_"le"^*$, $0,8 times #n(h.pl * 1000, d: 0)$, $#u(h.qnet, "kPa", d: 0)$)

La référence, $p_l^*$ = #u(h.pl_ref, "MPa") au forage #h.ref, est une *hypothèse fictive*. Elle est cohérente avec le module retenu : $E_M slash p_l^*$ = #n(h.EM_ref / h.pl_ref, d: 0), dans la plage de 8 à 14 qui correspond à $alpha$ = 1/2 pour un limon @cerema-fondations[tableau 23]. Le forage #h.forage, le plus mou, sert pour toutes les semelles. Le sol peut alors recevoir #u(h.adm.ELS, "kPa", d: 0) en service et #u(h.adm.ELU, "kPa", d: 0) à l'ELU, en plus du poids des terres.

#attention[*Pourquoi pas une formule toute faite ?* Trois relations publiées entre $q_d$ et la cohésion @panda-insitutek[p. 13], suivies de $q_"net" = (pi + 2) c_u$, donneraient pour ce même limon #PO.seul.map(s => u(s.qnet, "kPa", d: 0)).join([, ], last: [ et ]), contre #n(h.qnet, d: 0) après calage. De un à plus de quatre, selon la relation choisie. Un seul essai pressiométrique, dehors, lève ce doute.]

=== Sous le dallage

#let dl(nom, c) = ([#nom], [#n(c.nets.ELS, d: 0)], [#taux(c.retenu.detail.ELS)], [#taux(c.retenu.detail.ELU)])
#tableau(colonnes: (2.4fr, 1.2fr, 1fr, 1fr),
  entete: ([Charge], [Pression ajoutée au limon (kPa)], [ELS], [ELU]),
  ..dl([Stockage actuel du hall], PO.dallage.hall), ..dl([Îlot, deux niveaux], PO.dallage.ilot), ..dl([Îlot, trois niveaux], PO.dallage.trois),
  ..dl([Presse, pied au centre, stockage autour], PO.dallage.centre), ..dl([Presse, pied dans un angle de deux arrêts lisses, stockage autour], PO.dallage.angle),
)

#texte("ch-dal-portance")

#specialiste[Majorant volontaire : la raideur de la dalle est ignorée. La charge du pied s'étale à 45° dans le béton et à 1 pour 2 dans la forme, sur un carré de #u(PO.c_centre, "m") de côté au centre ; dans l'angle, d'un seul côté, sur #u(PO.c_angle, "m"). Une plaque élastique sur le sol donnerait au centre $Q slash (3 sqrt(3) l^2)$, avec $l^3 = 2 D (1 - nu_s^2) slash E_s$, soit #u(PO.p_plaque, "kPa", d: 0) au lieu de #n(PO.dallage.centre.nets.ELS - ET.A.q, d: 0). Portance de la couche de forme elle-même non vérifiée : sa pression limite n'est pas mesurée. Marne ignorée, ce qui est prudent. Charges centrées et verticales ; court terme et long terme non distingués.]

== Bilan : la note de synthèse <ch-dal-bilan>

#nature("fil-rouge")

=== Jusqu'au sol

Dans un dallage, la descente de charge est courte : béton, couche de forme, limon, marne. Le tassement commande ; la portance, vérifiée à la section #numero-de(<ch-dal-portance>), a de la marge (#n(PO.dallage.angle.retenu.taux) au pire). Reste ce que la charge fait à ses voisins : un îlot posé contre un mur ou un poteau charge aussi leur fondation. Garder l'îlot à distance des murs, ou vérifier la semelle voisine comme à la section #numero-de(<ch-db-poteaux>).

#let T = ET.A.tassement
#let Ca = ET.A.cas
#let De = ET.A.desaffleur
#tableau(colonnes: (2.4fr, 1.1fr, 1.1fr, 1.1fr, 1.4fr),
  entete: ([Situation], [Contrainte de flexion], [Tassement (le pire)], [Désaffleur], [Conclusion]),
  [*Présent* : stockage de #u(ET.A.q, "kN/m²", d: 0)], [#taux(Ca.present)], [#taux(T.present.taux_abs)], [à mesurer], [admis],
  [*Projeté* : presse, angle de deux arrêts, stockage autour], [#taux(Ca.angles.aucun.hall)], [—], [#taux(De.aucun.taux)], [refusé],
  [*Projeté* : îlot, deux niveaux], [#taux(Ca.ilot)], [#taux(T.ilot.taux_dif)], [—], [admis, loin des joints lisses],
  [*Renforcé* (R1) : presse au centre, stockage autour], [#taux(Ca.m1_hall)], [—], [—], [admis, *recommandé*],
  [*Renforcé* (R2) : un arrêt goujonné, stockage autour], [#taux(Ca.angles.at("1 angle").hall)], [—], [#taux(De.at("1 angle").taux)], [refusé],
  [*Renforcé* (R2') : deux arrêts goujonnés, stockage autour], [#taux(Ca.angles.at("3 angles").hall)], [—], [#taux(De.at("3 angles").taux)], [admis],
)

=== Ce qui peut faire mentir le calcul

#tableau(colonnes: (2.2fr, 1fr, 1fr, 1.2fr),
  entete: ([Donnée changée], [Îlot], [Presse au centre], [Presse, angle conjugué]),
  ..ET.A.incertitudes.map(r => ([#r.nom], [#taux(r.ilot)], [#taux(r.centre)], [#taux(r.angle)])).flatten(),
)

#en-clair[Le sol commande l'îlot, l'épaisseur commande la presse. Avant d'installer du stockage, soigner le pénétromètre ; avant d'installer une machine, soigner les carottes. Même avec les trois erreurs à la fois, ces cas passent encore, sans stockage autour.]

=== Réserves

#tableau(colonnes: (auto, 1fr),
  entete: ([Sujet], [Ce qui n'est pas vérifié ici]),
  [Sol à long terme], [Consolidation du limon ; pression limite supposée (section #numero-de(<ch-dal-portance>)) : à mesurer au pressiomètre.],
  [Charges roulantes], [Chariots : voir la section #numero-de(<ch-comp-chariots>). La fatigue des joints sous des passages répétés n'est pas calculée.],
  [Remblais, eau, vides], [Le calcul suppose un sol continu et stable : voir la fiche #numero-de(<f-dal-remblais>).],
  [Vibrations], [Presse à chocs : un massif désolidarisé (R3) peut devenir nécessaire même si le dallage résiste.],
)

#let ex = EX.dallage
#testez-vous(
  [#etoiles(1) *#ex.at(0).titre.* Même dallage non armé, mais $H$ = #u(ex.at(0).donnees.H * 100, "cm", d: 0) et $f_"c28"$ = #u(ex.at(0).donnees.fck, "MPa", d: 0). Quelle charge isolée admet-il au centre d'un panneau ?],
  [#etoiles(2) *#ex.at(1).titre.* Sur le dallage du fil rouge, un pied de #u(ex.at(1).donnees.Q, "kN", d: 0) est posé à #u(A.d_ref * 100, "cm", d: 0) de chacun des deux joints d'un angle. Taux de travail si l'angle est le croisement de deux arrêts lisses ; puis de deux joints sciés. Conclusion ?],
  [#etoiles(3) *#ex.at(2).titre.* Le pénétromètre a été mal calé : le module du limon au forage #A.pire n'est que de #u(ex.at(2).donnees.Es, "MPa", d: 1). Recalculez $D_"eq"$ et la charge répartie admissible.],
  [#etoiles(2) *L'arrêt oublié.* La presse est dans l'angle d'un arrêt lisse et d'un joint scié. L'exploitant veut garder 5 kN/m² de stockage autour. Quelle consigne lui donnez-vous, et quels travaux la lèveraient ?],
)
