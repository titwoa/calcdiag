#import "communs.typ": *
#let texte = lire-textes(read("../textes/30_dalle-poutres.md"))

#nouveau-chapitre()

= La dalle en béton armé sur poutres <p-dalle>

#vous-etes-ici(<p-dalle>)

#let B = D.B
#let b = B.donnees
#let be = B.beton
#let M = D.machine
#let Z = MZ.poutre
#let Zd = MZ.dalle
#let E = MZ.etai
#let K = MZ.criteres
#let Kd = K.dalle
#let Kp = K.poutre
#let Hp = PT.hyp
#let Bp = PT.bilan
#let pot(etat, axe, file: "sud") = PT.etats.at(etat).find(c => c.axe == axe and c.file == file)
#let hausse(x) = [#(if x > 1.005 { "+\u{202F}" } else if x < 0.995 { "−\u{202F}" } else { "" })#n(calc.abs(x - 1) * 100, d: 0)~%]

== Comprendre la dalle sur poutres <ch-db-comprendre>

#nature("comprendre")

#en-une-phrase[La dalle porte d'une poutre à l'autre, les poutres portent d'un appui à l'autre ; chaque poutre travaille avec une largeur de dalle au-dessus d'elle, qui forme la table d'une section en té.]

#texte("ch-db-comprendre")

Une poutre coulée avec la dalle ne travaille pas seule : la dalle, comprimée au-dessus d'elle, forme la table d'une section en té. L'Eurocode 2 limite la largeur de table que l'on peut compter, la *largeur participante* $b_"eff"$ (NF EN 1992-1-1 @ec2, 5.3.2.1), parce que la compression ne se diffuse pas instantanément loin de l'âme.

#croquis("b_coupe", [Mezzanine de l'atelier (zone B) : coupe transversale, dalle de 16 cm sur poutres de 25 × 55 cm tous les 3,00 m, soit une portée libre de dalle de 2,75 m entre nus ; largeur participante d’une poutre.])

#croquis("b_mecanisme", [Comment résiste la poutre en té : une mince épaisseur de la table travaille en compression, les aciers du talon en traction ; le moment résistant est le produit de leur effort par le bras de levier $z$. Valeurs du fil rouge.])

#texte("ch-db-comprendre-2")

#croquis("b_charge_concentree", [Diffusion d'une charge concentrée : largeur $b_m$ au niveau des aciers, puis largeur mobilisée $b_"em"$ (flexion) et $b_"ev"$ (effort tranchant).], largeur: 85%)

#texte("ch-db-comprendre-3")

== Calculer une dalle sur poutres : la méthode <ch-db-methode>

#nature("methode")

#fiche[Relever la structure existante] <f-releve>

#texte("f-releve")

#fiche[Moment résistant d'une section en té] <f-mrd>

Avec le diagramme rectangulaire simplifié du béton (NF EN 1992-1-1, 3.1.7(3), $lambda = 0,8$, $eta = 1$ pour $f_"ck" <= 50$ MPa), et des aciers plastifiés :

#formule($x$, $(A_s f_"yd") / (0,8 b_"eff" f_"cd")$, donne: $"hauteur de l'axe neutre"$, avec: $f_"cd" = alpha_"cc" f_"ck" / gamma_c ; f_"yd" = f_"yk" / gamma_s$, ou: (($A_s$, [section des aciers tendus], [m²]), ($b_"eff"$, [largeur comprimée], [m]), ([$f_"cd"$, $f_"yd"$], [résistances de calcul du béton et de l'acier], [MPa]),))

Si $0,8 x <= h_f$ (épaisseur de la table), la section se calcule comme un rectangle de largeur $b_"eff"$ :

#formule($M_"Rd"$, $A_s f_"yd" (d - 0,4 x)$, donne: $"moment résistant"$, avec: $z = d - 0,4 x = "bras de levier"$, lab: "eq-mrd", ou: (($d$, [hauteur utile, du dessus de la dalle au centre des aciers tendus], [m]),))

Ces deux formules supposent que l'acier atteint $f_"yd"$. C'est le cas des dalles et des poutres en té peu armées, où $x slash d$ reste faible. Dans une section très armée ou en béton faible, le béton s'écrase avant : l'acier ne travaille qu'à la contrainte permise par son allongement (3.1.7 et 6.1), et $x$ se cherche par l'équilibre $0,8 b_"eff" x f_"cd" = A_s sigma_s$.

#formule($sigma_s$, $min(f_"yd" ; 0,0035 E_s (d - x) / x)$, donne: $"contrainte de l'acier tendu, à mettre à la place de" f_"yd"$, avec: $E_s = 200 " GPa"$)

Les programmes du guide et les pages de calcul appliquent cette règle ; $x$ y reste toujours plus petit que $d$.

#fiche[Peut-on toujours compter la dalle comme table du té ?] <f-table-te>

*Non.* La dalle n'aide la poutre qu'à quatre conditions :

#tableau(colonnes: (1.1fr, 1.5fr, 1.3fr), entete: ([Condition], [Pourquoi], [Comment le voir sur place]),
  [Dalle et poutre coulées ensemble, ou cousues], [sinon la dalle glisse sur la poutre], [pas de joint en sous-face, cadres qui montent dans la dalle],
  [Dalle comprimée], [en travée oui ; sur un appui continu ou en console, elle est tendue et ne compte pas], [forme du moment],
  [Aciers de la dalle *en travers* de la poutre], [ils cousent la table à l'âme], [ferroscan : barres perpendiculaires à la poutre, continues au-dessus d'elle],
  [Pas de trémie ni de fissure le long de la poutre], [la compression ne passe plus], [visite, plans],
)

#texte("f-table-te")

#let TT = json("../donnees/comparaison_planchers.json").table
#courbe("log_table", [Poutre de la mezzanine. À gauche, compression calculée par CalculiX en travers de la table. À droite, taux de travail si l'on compte une table plus étroite ; 0,25 m correspond à une poutre rectangulaire.])

*Faut-il réduire la largeur ?* L'intuition est bonne, et l'Eurocode 2 le fait déjà : la dalle dispose de #u(D.B.donnees.entraxe, "m") par poutre, il n'en retient que #u(TT.largeurs.at(0).b, "m"). Le calcul par éléments finis, élastique, confirme cette largeur : au milieu de la poutre, le bord de la table est comprimé à #n(TT.coupes.milieu.at(0) / calc.max(..TT.coupes.milieu) * 100, d: 0)~% du maximum. Réduire encore change peu la flexion. Avec une table de 1,00 m, le moment résistant baisse de #n((1 - TT.largeurs.at(2).MRd / TT.largeurs.at(0).MRd) * 100, d: 0)~% ; sans table du tout, de #n((1 - TT.largeurs.at(4).MRd / TT.largeurs.at(0).MRd) * 100, d: 0)~%. C'est l'acier qui commande, pas le béton.

*La règle de ce guide :* garder $b_"eff"$ si les quatre conditions sont vérifiées ; sinon, calculer la poutre rectangulaire. Au moindre doute, faire les deux calculs. Ici, sans table, la presse passe encore, sans marge (taux #n(TT.largeurs.at(4).presse)). Dans le classeur, la case « Largeur de table imposée » de la feuille Dalle_poutres fait ce calcul.

La liaison entre la table et l'âme se vérifie au cisaillement (NF EN 1992-1-1, 6.2.4 ; forme simplifiée du guide du Sétra @setra-ec2[p. 155-156]) :

#formule($v_"Ed"$, $V_"Ed" / z b_1 / b_"eff" 1 / h_f <= k f_"ctd"$, donne: $"cisaillement entre la table et l'âme ; en dessous, aucun acier de couture en plus de ceux de la flexion"$, avec: $k = 1 "sans reprise de bétonnage (annexe nationale)" ; f_"ctd" = 0,7 f_"ctm" slash 1,5$, lab: "eq-couture", ou: (($b_1$, [largeur de table d'un seul côté de l'âme], [m]), ($h_f$, [épaisseur de la table], [m]),))

Sous l'îlot, $v_"Ed"$ = #u(TT.couture.ilot.v, "MPa") pour #u(TT.fctd, "MPa") admis : la liaison passe. Avec une reprise de bétonnage verticale, $k$ tombe à 0,5 et la limite à #u(TT.fctd / 2, "MPa") : il faudrait alors #u(calc.ceil(TT.couture.ilot.A * 10) / 10, "cm²/m", d: 1) d'aciers en travers, au plus (bielles à 45°). La dalle en a #u(TT.As_dalle, "cm²/m", d: 1) en partie basse, à condition qu'ils traversent bien la poutre ; le cumul avec leur rôle dans la flexion de la dalle reste à vérifier.

#fiche[Effort tranchant résistant] <f-vrd>

#texte("f-vrd")

#formule($V_"Rd,c"$, $[C_"Rd,c" k (100 rho_l f_"ck")^(1 slash 3)] b_w d >= v_"min" b_w d$, donne: $"résistance du béton seul"$, avec: $C_"Rd,c" = 0,18 / gamma_c ; k = 1 + sqrt(200 / d) <= 2 ; rho_l = A_s / (b_w d) <= 0,02$, lab: "eq-vrdc", ou: (($rho_l$, [taux d'armatures longitudinales tendues], none), ($b_w$, [largeur de l'âme ou de la bande], [m]), ($d$, [hauteur utile ; en mm dans $k$], [m]),))

avec $v_"min" = 0,035 k^(3 slash 2) f_"ck"^(1 slash 2)$. L'annexe nationale française écrit $v_"min" = 0,053 slash gamma_c k^(3 slash 2) f_"ck"^(1 slash 2)$ pour les poutres et les dalles sans redistribution transversale, soit la même valeur avec $gamma_c$ = 1,5 ; elle admet $0,34 slash gamma_c f_"ck"^(1 slash 2)$, plus élevée, pour les dalles qui bénéficient d'une redistribution transversale sous le cas de charge considéré @setra-ec2[p. 76]. Ce guide garde la première, du côté de la sécurité.

Avec cadres verticaux (poutre), 6.2.3(3), en prenant $cot theta = 2,5$ (borne supérieure admise) et $z = 0,9 d$ :

#formule($V_"Rd"$, $min(A_"sw" / s z f_"ywd" cot theta ; (alpha_"cw" b_w z nu_1 f_"cd") / (cot theta + tan theta))$, donne: $"résistance avec cadres"$, avec: $nu_1 = 0,6 (1 - f_"ck" / 250) ; alpha_"cw" = 1$, ou: (($A_"sw"$, [section d'un cadre, tous brins], [m²]), ($s$, [espacement des cadres], [m]), ($theta$, [inclinaison des bielles de béton], none),))

#fiche[Largeur participante] <f-beff>

NF EN 1992-1-1, 5.3.2.1, expressions (5.7) et (5.7a, 5.7b), avec $l_0$ la distance entre points de moment nul ($l_0 = L$ pour une poutre isostatique) et $b_i$ la demi-distance libre entre poutres :

#formule($b_"eff"$, $b_w + sum_i b_("eff",i)$, donne: $"largeur de table"$, avec: $b_("eff",i) = min(0,2 b_i + 0,1 l_0 ; 0,2 l_0 ; b_i)$, ou: (($b_i$, [demi-distance libre entre poutres], [m]), ($l_0$, [distance entre points de moment nul], [m]),))

#fiche[Charge admissible] <f-db-qadm>

On cherche la charge d'exploitation $q$ qui porte le moment (ou l'effort tranchant) de calcul à la résistance, à l'ELU, la dalle et la poutre étant supposées isostatiques (on néglige la continuité, ce qui va dans le sens de la sécurité en travée, sauf si les chapeaux sur appuis sont insuffisants) :

#formule($q_"adm"^"dalle"$, $(8 M_"Rd" slash L^2 - 1,35 g) / (1,5)$, donne: $"charge admissible de la dalle"$, avec: $"bande de 1 m, portée de calcul" L$, lab: "eq-db-qadm", ou: (($M_"Rd"$, [moment résistant], [kN·m/m]), ($L$, [portée de calcul], [m]), ($g$, [charges permanentes], [kN/m²]),))

#formule($q_"adm"^"poutre"$, $(8 M_"Rd" slash L_p^2 - 1,35 g_p) / (1,5 e)$, donne: $"charge admissible de la poutre"$, avec: $e = "entraxe des poutres" ; g_p = "charge permanente par mètre de poutre"$)

La portée de calcul de la dalle est $L = l_n + a_1 + a_2$, avec $a_i = min(h slash 2 ; t slash 2)$ (5.3.2.2, expression 5.8).

#fiche[Charge concentrée sur la dalle] <f-db-conc>

Par analogie avec la NF EN 1994-1-1, 9.4.3 (expressions 9.1, 9.2 et 9.4), une charge de largeur $b_p$, appliquée à la distance $L_p$ de l'appui le plus proche, sur une dalle d'épaisseur $h_c$ revêtue d'une chape $h_f$, se répartit au plus sur :

#formule($b_"em,max"$, $b_m + 2 L_p (1 - L_p / L)$, donne: $"largeur mobilisée en flexion"$, avec: $b_m = b_p + 2 (h_c + h_f)$, lab: "eq-bem", ou: (($b_p$, [largeur de la charge], [m]), ($h_c$, [épaisseur de la dalle], [m]), ($h_f$, [épaisseur de la chape], [m]), ($L_p$, [distance de la charge à l'appui le plus proche], [m]),))

#formule($b_"ev"$, $b_m + L_p (1 - L_p / L)$, donne: $"largeur mobilisée à l'effort tranchant"$, avec: $"même notation"$)

#texte("f-db-conc")

*Deux pieds côte à côte : ensemble ou séparément ?* Soit $w$ la largeur mobilisée par un pied seul, et $c$ la distance entre les deux pieds, le long des poutres. Si $w >= c$, les deux zones se rejoignent : on réunit les pieds en une seule charge $2 Q$, de largeur $b_p = c + "platine"$. Si $w < c$, il reste entre eux une bande de dalle qui n'aide pas : on vérifie *un pied seul*, soit $Q slash w$ par mètre au lieu de $2 Q slash (w + c)$. Le contrôle se fait séparément en flexion (avec $b_"em"$) et à l'effort tranchant (avec $b_"ev"$, plus petit). C'est une règle de ce guide, déduite de la géométrie ; l'Eurocode ne traite pas ce cas.

*Un pied près d'une poutre.* Sa charge descend en partie droit dans la poutre. À l'effort tranchant, l'article 6.2.2 (6) permet de n'en compter que la part $beta = a_v slash (2 d)$, où $a_v$ va du bord de la poutre au bord de la platine, avec $a_v >= 0,5 d$ ; au-delà de $2 d$, on compte tout. Condition : les aciers porteurs sont bien ancrés sur la poutre @setra-ec2.

*Cette largeur se mérite.* Pour porter la charge jusqu'aux bords de $b_"em"$, la dalle fléchit aussi dans l'autre sens, et ce sont les aciers de répartition qui travaillent. Au-delà de 7,5 kN par charge, l'article 9.4.3 (6) demande de le vérifier. Le SCI propose @sci-ad450 :

#formule($M_"Ed,t"$, $(Q_"Ed" (b_"em" - b_m)) / (8 a_m)$, donne: $"moment transversal, à comparer au moment résistant des aciers de répartition"$, avec: $a_m = a_p + 2 (h_c + h_f)$, lab: "eq-db-met", ou: (($a_p$, [longueur de la charge dans le sens de la portée], [m]),))

La largeur $b_"em"$ se choisit librement entre $b_m$ (aucun report latéral, aucun acier transversal nécessaire) et $b_"em,max"$ @sci-ad477 : plus elle est grande, plus les aciers porteurs sont soulagés et plus les aciers de répartition sont sollicités. Le programme retient celle qui égalise les deux taux.

Le poinçonnement se vérifie sur le contour de contrôle $u_1$, à $2 d$ du bord de la platine, $d$ étant la moyenne des hauteurs utiles des deux nappes (6.4.2, expression 6.32), avec $v_"Ed" = beta V_"Ed" slash (u_1 d) <= v_"Rd,c"$ et $rho_l = sqrt(rho_(l y) rho_(l z))$ (6.4.4).

#fiche[Combiner les charges qui cohabitent] <f-db-cohabitation>

La machine ne chasse pas le stockage qui l'entoure. À l'ELU, l'expression 6.10 de la NF EN 1990 @ec0 s'écrit $1,35 G + 1,5 Q_1 + 1,5 psi_0 Q_2$ ; pour un stockage (catégorie E), $psi_0 = 1,0$ : aucune réduction, tout s'ajoute à plein. Aux états de service, la part de longue durée du stockage est $psi_2 = 0,8$ (valeurs recommandées, tableau A1.1). La presse, présente en permanence, est comptée entière.

Deux cas s'oublient facilement. *Un poids qui aide se compte à 1,0*, et non à 1,35 : sur un poteau peu chargé qui reçoit un moment, ou sur une semelle décalée sous un mur, ce cas peut être le plus sévère (tableau A1.2(B)). *Une charge ponctuelle $Q_k$ accompagne chaque usage* : on la vérifie seule, à la pire place (NF EN 1991-1-1, 6.3.1.2).

#erreur-classique[Vérifier la machine seule sur un plancher nu. Il faut soit garder autour d'elle la charge d'exploitation courante, soit écrire noir sur blanc la surface à laisser vide, et la matérialiser au sol.]

#fiche[Vérifier l'état de service] <f-db-els>

La rupture n'est pas le seul critère : un plancher peut tenir et devenir inutilisable. *Chaque situation se juge donc sur trois critères : flexion, tranchant et flèche*, pour la dalle et pour la poutre. Les contrôles de service se font en section fissurée (béton tendu négligé, aciers comptés $n = E_s slash E_c$ fois leur section) :

#tableau(colonnes: (1fr, auto, 1.5fr),
  entete: ([Contrôle], [Limite], [Origine (NF EN 1992-1-1, valeurs recommandées)]),
  [Contrainte des aciers, combinaison caractéristique], [$0,8 f_"yk"$], [7.2 (5) : au-delà, déformation irréversible],
  [Ouverture des fissures $w_k$, combinaison quasi permanente], [0,4 mm], [7.3.1, tableau 7.1N, intérieur sec (classe XC1)],
  [Flèche totale, combinaison quasi permanente], [$L slash 250$], [7.4.1 (4) : aspect et usage courant],
  [Flèche ajoutée après la pose des éléments fragiles], [$L slash 500$], [7.4.1 (5) : éléments voisins qu'une déformation peut abîmer],
)

#texte("f-db-els")

#formule($w_"aj"$, $w(G + psi_2 Q) - w(G)$, donne: $"flèche ajoutée par l'usage"$, avec: $"taux" = w_"aj" / (L slash 500)$, lab: "eq-db-ajout")

#attention[L/250 et L/500 sont des repères généraux. Une machine de précision, un rayonnage de grande hauteur ou un sol carrelé peut exiger moins. Demander par écrit au constructeur ou à l'exploitant la limite de son équipement, en mm ou en mm par mètre entre appuis : *la plus sévère l'emporte*.]

#formule($zeta$, $1 - 0,5 (M_"cr" / M)^2$, donne: $"part fissurée de la poutre, charges de longue durée (expression 7.19)"$, avec: $M_"cr" = "moment qui ouvre la première fissure"$, lab: "eq-db-zeta")

#formule($1 / r$, $zeta M / (E_"c,eff" I_"II") + (1 - zeta) M / (E_"c,eff" I_"I")$, donne: $"courbure en chaque section (expression 7.18)"$, avec: $"flèche = double intégration le long de la travée"$, lab: "eq-db-courbure", ou: (($I_"I"$, [inertie non fissurée], [m⁴]), ($I_"II"$, [inertie fissurée], [m⁴]), ($E_"c,eff"$, [module effectif, expression 7.20], [kPa]),))

#formule($1 / r_"cs"$, $epsilon_"cs" E_s / E_"c,eff" (A_s (d - x)) / I$, donne: $"courbure due au retrait (expression 7.21), à ajouter dans chaque état"$, avec: $x "et" I "ceux de l'état considéré"$, lab: "eq-db-retrait", ou: (($epsilon_"cs"$, [retrait final du béton, 3.1.4 et annexe B : #n(MZ.poutre.retrait * 1000)~‰ pour la poutre du fil rouge], none),))

#formule($w_k$, $s_"r,max" (epsilon_"sm" - epsilon_"cm")$, donne: $"ouverture de fissure (expression 7.8)"$, avec: $s_"r,max" = 3,4 c + 0,17 phi.alt / rho_"p,eff"$, lab: "eq-db-wk", ou: (($c$, [enrobage des aciers longitudinaux], [mm]), ($phi.alt$, [diamètre des barres], [mm]), ($rho_"p,eff"$, [section d'acier rapportée au béton tendu qui l'entoure], none),))

#en-clair[Le béton flue : sous une charge qui reste, il continue à se raccourcir pendant des années. Le module effectif traduit cela en divisant la raideur du béton par $1 + phi$. Une poutre déjà fissurée y perd peu, car ce sont les aciers qui la raidissent (#n((MZ.Ecm * MZ.poutre.inst.I2 / (MZ.poutre.Eceff * MZ.poutre.diff.I2) - 1) * 100, d: 0)~% de flèche en plus pour celle du fil rouge) ; une dalle peu fissurée y perd beaucoup. Le béton se raccourcit aussi en séchant, même sans charge : c'est le retrait. Les aciers du bas le freinent, le haut est libre, et la pièce se courbe vers le bas.]

#fiche[Ancrage et arrêt des barres] <f-db-ancrage>

#en-une-phrase[Une barre ne sert que si le béton la tient : il faut assez de longueur au-delà de l'endroit où l'on compte sur elle.]

Près du poteau, le moment est presque nul, mais les barres du bas *tirent encore* : les fissures inclinées de l'effort tranchant s'appuient sur elles. C'est la contrepartie du $cot theta = 2,5$ qui donne beaucoup de résistance aux cadres.

#formule($F_"Ed"$, $V_"Ed" a_l / z = V_"Ed" (cot theta) / 2$, donne: $"effort à ancrer sur l'appui (9.2.1.4, expression 9.3)"$, avec: $a_l = z (cot theta) / 2 "(expression 9.2)"$, lab: "eq-db-fe", ou: (($V_"Ed"$, [effort tranchant sur l'appui], [kN]), ($z$, [bras de levier, $0,9 d$], [m]), ($theta$, [inclinaison choisie pour les bielles de béton], [—]),))

#formule($l_"bd"$, $phi.alt / 4 dot sigma_"sd" / f_"bd" >= l_"b,min"$, donne: $"longueur d'ancrage d'une barre droite (8.4.3 et 8.4.4)"$, avec: $f_"bd" = 2,25 f_"ctd"$, lab: "eq-db-lbd", ou: (($sigma_"sd"$, [contrainte de la barre au début de l'ancrage], [MPa]), ($f_"bd"$, [adhérence de calcul, barres du bas], [MPa]), ($l_"b,min"$, [au moins $0,3 l_"b,rqd"$, $10 phi.alt$ et 10 cm], [m]),))

#texte("f-db-ancrage")

*La poutre de l'atelier.* Le relevé donne quatre HA20 à mi-portée ; il ne dit pas combien arrivent au poteau. Avec #u(CP.ancrage.fbd, "MPa") d'adhérence et #u(CP.ancrage.dispo * 100, "cm", d: 0) disponibles (poteau de #u(CP.ancrage.poteau * 100, "cm", d: 0), moins 3 cm d'enrobage), les barres étant droites :

#tableau(colonnes: (1.8fr, auto, 1fr, 1fr), entete: ([Longueur nécessaire], [$V_"Ed"$], [4 barres à l'appui], [2 barres à l'appui]),
  ..(("presse", [presse, plancher vide autour]), ("presse_autour", [presse, stockage actuel autour])).map(((k, t)) => { let r = CP.ancrage.cas.at(k); (t, [#u(r.V, "kN", d: 0)], ..("4", "2").map(i => [#u(r.at(i).raide.lbd * 100, "cm", d: 0) ; #u(r.at(i).doux.lbd * 100, "cm", d: 0)])) }).flatten())

Dans chaque case, la première valeur est pour $cot theta = 2,5$, la seconde pour l'inclinaison la plus forte que les cadres permettent. *Avec quatre barres, l'ancrage suffit* si l'on choisit cette inclinaison. Avec deux, il manque de la longueur dès que le stockage reste autour de la presse, sauf si les barres finissent par une crosse.

#courbe("arret_barres", [Combien de barres faut-il le long de la poutre, sous la presse ? Courbe bleue sous la ligne orange : deux barres suffisent. Pour arrêter les deux autres, il faut encore leur longueur d'ancrage, qui ramène ici presque jusqu'au poteau.], largeur: 92%)

En prenant $cot theta = 2,5$, les deux autres barres ne peuvent donc s'arrêter nulle part ; avec l'inclinaison la plus forte, elles peuvent s'arrêter à #u(CP.arret.doux.x_arret, "m", d: 1) de l'axe du poteau.

#attention[Sur place, *compter les barres du bas près du poteau*, pas seulement à mi-portée : un passage de scanner en sous-face, à 50 cm du poteau, suffit. Si deux barres manquent, refaire le calcul (feuille *Complements* du classeur) avant d'accorder quoi que ce soit.]

#specialiste[$V_"Ed"$ est pris à l'axe du poteau et les coefficients $alpha_1$ à $alpha_5$ à 1 (0,7 pour une crosse, tableau 8.2) : c'est prudent. Valeurs recommandées de l'EN 1992-1-1 ; annexe nationale non lue. Une poutre ancienne à barres lisses adhère beaucoup moins : ces formules ne s'y appliquent pas.]

#fiche[Soulager une poutre par des étais définitifs] <f-db-etai>

#texte("f-db-etai")

#formule($R$, $R_0 + w_Q / (f + s)$, donne: $"effort dans chaque étai"$, avec: $"deux étais symétriques, à la distance" x_1 "des appuis"$, lab: "eq-db-etai", ou: (($R_0$, [effort mis au vérin avant calage], [kN]), ($w_Q$, [flèche qu'auraient donnée au droit d'un étai les charges ajoutées, sans étais], [m]), ($f$, [flèche de la poutre au droit d'un étai quand chacun pousse 1 kN], [m/kN]), ($s$, [souplesse de l'appui : massif, voisin et raccourcissement de l'étai], [m/kN]),))

#formule($s$, $(1 - nu_s^2) D / A sum_i (I(0, h_i) - I(0, b_i)) / E_(s,i)$, donne: $"souplesse d'un massif sur un sol en couches"$, avec: $"mêmes coefficients" I "que pour le dallage"$, lab: "eq-db-massif", ou: (($A$, [surface du massif], [m²]), ($D$, [diamètre du disque de même surface], [m]),))

#erreur-classique[« Un appui au milieu divise le moment par quatre. » C'est vrai d'un appui qui ne bouge pas, sous une charge répartie, et la poutre se courbe alors dans l'autre sens au-dessus de l'appui : elle réclame des aciers _en haut_, là où une poutre sur deux appuis n'en a presque pas.]

#fiche[Vérifier un poteau en béton armé] <f-db-poteau>

#texte("f-db-poteau")

#formule($M_"Ed"$, $max(0,15 M_"travée" ; N_"Ed" times 20 "mm") + N_"Ed" l_0 / 400$, donne: $"moment en tête, avec le défaut d'aplomb (5.2 (9))"$, avec: $"20 mm : excentricité minimale (6.1 (4))"$, lab: "eq-db-pot-m", ou: (($l_0$, [longueur de flambement ; hauteur du poteau s'il est articulé aux deux bouts et le bâtiment contreventé], [m]),))

#formule($lambda$, $l_0 sqrt(12) / a <= lambda_"lim" = (20 A B C) / sqrt(n)$, donne: $"élancement : en dessous de la limite, pas de flambement à calculer (expression 5.13N)"$, avec: $n = N_"Ed" / (A_c f_"cd")$, lab: "eq-db-pot-l", ou: (($a$, [côté du poteau carré], [m]), ($A B C$, [fluage, aciers, forme du diagramme des moments], none),))

Le moment résistant $M_"Rd" (N)$ se calcule par l'équilibre de la section sous l'effort normal (6.1). Tant que $N$ reste modéré, il _augmente_ avec lui : l'effort normal referme les fissures.

#erreur-classique[Comparer la charge à la seule résistance en compression, $A_c f_"cd" + A_s f_"yd"$. On trouve un taux de 5 à 10~% et l'on conclut trop vite : le moment donné par la poutre pèse bien plus.]

#let B0 = D.B
#en-30-secondes[C'est presque toujours la poutre qui décide. Son moment résistant s'estime avec un bras de levier $z approx 0,9 d$ : $M_"Rd" approx A_s f_"yd" times 0,9 d$ = #n(B0.poutre.flex.F, d: 0) × 0,9 × #n(B0.donnees.d_poutre, d: 3) = #u(B0.poutre.flex.F * 0.9 * B0.donnees.d_poutre, "kN·m", d: 0), contre #u(B0.poutre.flex.MRd, "kN·m", d: 0) par le calcul complet (la table est si large que $z$ = #n(B0.poutre.flex.z, d: 3) m). L'estimation est un peu prudente ; si elle suffit déjà, inutile d'aller plus loin pour la flexion.]

== État présent : ce que le plancher porte aujourd'hui <ch-db-fil-rouge>

#nature("fil-rouge")

#projet[La mezzanine en dalle sur poutres] <fr-dalle>

=== Données relevées

#donnees(
  [Dalle : épaisseur $h$, chape], [#u(b.h * 100, "cm", d: 0), #u(b.chape * 100, "cm", d: 0)], [relevé (fictif)],
  [Poutres : $b_w times h_p$, entraxe, portée], [#u(b.bw * 100, "cm", d: 0) × #u(b.hp * 100, "cm", d: 0), #u(b.entraxe, "m"), #u(b.Lp, "m")], [relevé (fictif)],
  [Aciers inférieurs de la dalle], [#b.desc_dalle ($A_s$ = #u(b.As_dalle * 1e4, "cm²/m"), $d$ = #u(b.d_dalle * 100, "cm", d: 0))], [plan d'exécution (fictif)],
  [Aciers de répartition], [#b.desc_rep ($d$ = #u(b.d_rep * 100, "cm", d: 0))], [plan d'exécution (fictif)],
  [Aciers de la poutre], [#b.desc_poutre ($A_s$ = #u(b.As_poutre * 1e4, "cm²"), $d$ = #u(b.d_poutre * 100, "cm", d: 1)) ; #b.desc_cadres], [plan d'exécution (fictif)],
  [Béton, acier], [C#n(b.fck, d: 0)/30, B#n(b.fyk, d: 0)], [carottes ; époque de construction],
  [Charge actuelle], [stockage de cartons, #u(MZ.q_present, "kN/m²", d: 1)], [pesée sur place (fictive)],
  [Charges permanentes de surface], [dalle #u(b.h * 25, "kN/m²", d: 1) + chape et revêtement #u(b.g_rev, "kN/m²", d: 1) = #u(B.g_dalle, "kN/m²", d: 1)], [EN 1991-1-1 : béton armé 25 kN/m³],
)

#calcul-developpe($f_"cd"$, $alpha_"cc" f_"ck" / gamma_c$, $1 times #n(b.fck, d: 0) / (1,5)$, $#u(be.fcd, "MPa", d: 2)$)

#calcul-developpe($f_"yd"$, $f_"yk" / gamma_s$, $#n(b.fyk, d: 0) / (1,15)$, $#u(B.acier.fyd, "MPa", d: 1)$)

=== La dalle

#calcul-developpe($L$, $l_n + 2 a_i$, $#n(B.ln) + 2 times #n(B.ai)$, $#u(B.L, "m", d: 2)$)

#let fd = B.dalle.flex
#calcul-developpe($x$, $(A_s f_"yd") / (0,8 b f_"cd")$, $(#n(b.As_dalle * 1e4) times 10^(-4) times #n(B.acier.fyd * 1000, d: 0)) / (0,8 times 1 times #n(be.fcd * 1000, d: 0))$, $#u(fd.x * 1000, "mm", d: 1)$)

#calcul-developpe($M_"Rd"$, $A_s f_"yd" (d - 0,4 x)$, $#n(fd.F, d: 1) times (#n(b.d_dalle, d: 3) - 0,4 times #n(fd.x, d: 4))$, $#u(fd.MRd, "kN·m/m", d: 2)$)

#let vd = B.dalle.vt
#calcul-developpe($V_"Rd,c"$, $0,12 k (100 rho_l f_"ck")^(1 slash 3) b d$, $0,12 times #n(vd.k, d: 0) times (100 times #n(vd.rho, d: 4) times #n(b.fck, d: 0))^(1 slash 3) times 1 times #n(b.d_dalle, d: 3)$, $#u(vd.VRdc, "kN/m", d: 1)$)

#calcul-developpe($q_"adm"^"dalle"$, $(8 M_"Rd" slash L^2 - 1,35 g) / (1,5)$, $(8 times #n(fd.MRd) slash #n(B.L)^2 - 1,35 times #n(B.g_dalle, d: 1)) / (1,5)$, $#u(B.dalle.q_adm_M, "kN/m²", d: 2)$)

L'effort tranchant donnerait #u(B.dalle.q_adm_V, "kN/m²", d: 1) : la flexion gouverne.

=== La poutre en té

#let lp = B.poutre.beff
#let p0 = lp.parts.at(0)
#calcul-developpe($b_("eff",i)$, $min(0,2 b_i + 0,1 l_0 ; 0,2 l_0 ; b_i)$, $min(0,2 times #n(p0.bi, d: 3) + 0,1 times #n(lp.l0) ; 0,2 times #n(lp.l0) ; #n(p0.bi, d: 3))$, $#u(p0.beff_i, "m", d: 3)$)

#calcul-developpe($b_"eff"$, $b_w + 2 b_("eff",i)$, $#n(b.bw) + 2 times #n(p0.beff_i, d: 3)$, $#u(lp.beff, "m", d: 2)$)

#let fp = B.poutre.flex
#calcul-developpe($x$, $(A_s f_"yd") / (0,8 b_"eff" f_"cd")$, $#n(fp.F, d: 1) / (0,8 times #n(lp.beff) times #n(be.fcd * 1000, d: 0))$, $#u(fp.x * 1000, "mm", d: 1)$)

$0,8 x$ = #u(0.8 * fp.x * 1000, "mm", d: 1) $<= h_f$ = #u(b.h * 1000, "mm", d: 0) : l'axe neutre est dans la table.

#calcul-developpe($M_"Rd"$, $A_s f_"yd" (d - 0,4 x)$, $#n(fp.F, d: 1) times #n(fp.z, d: 3)$, $#u(fp.MRd, "kN·m", d: 1)$)

#let vp = B.poutre.vt
#calcul-developpe($V_"Rd"$, $min(A_"sw" / s z f_"ywd" cot theta ; V_"Rd,max")$, $min(#n(b.Asw * 1e4, d: 2) times 10^(-4) / #n(b.s) times #n(vp.z, d: 3) times #n(B.acier.fyd * 1000, d: 0) times 2,5 ; #n(vp.VRdmax, d: 1))$, $#u(vp.VRd, "kN", d: 1)$)

Charge permanente par mètre de poutre : $g_p$ = #n(B.g_dalle, d: 1) × #n(b.entraxe) + retombée #n(B.g_retombee, d: 2) = #u(B.g_poutre, "kN/m", d: 2).

#calcul-developpe($q_"adm"^"poutre"$, $(8 M_"Rd" slash L_p^2 - 1,35 g_p) / (1,5 e)$, $(8 times #n(fp.MRd, d: 1) slash #n(b.Lp)^2 - 1,35 times #n(B.g_poutre)) / (1,5 times #n(b.entraxe))$, $#u(B.poutre.q_adm_M, "kN/m²", d: 2)$, lab: "eq-db-qadm-fr")

#en-clair[La dalle admettrait #u(B.dalle.q_adm_M, "kN/m²", d: 1), mais la poutre n'admet que #u(B.q_adm, "kN/m²", d: 2) sur toute la surface qu'elle porte (#n(b.entraxe) m × #n(b.Lp) m). C'est la poutre qui fixe la charge admissible répartie de la mezzanine. Une charge répartie sur une surface réduite est moins sévère pour la poutre : c'est le cas de l'îlot de stockage, vérifié plus loin.]

=== Charge concentrée isolée admissible (milieu de dalle)

#let lc = B.conc.larg
#calcul-developpe($b_m$, $b_p + 2 (h_c + h_f)$, $#n(M.platine) + 2 times (#n(b.h) + #n(b.chape))$, $#u(lc.bm, "m", d: 2)$)

#calcul-developpe($b_"em,max"$, $b_m + 2 L_p (1 - L_p / L)$, $#n(lc.bm) + 2 times #n(B.L / 2, d: 3) times (1 - 0,5)$, $#u(lc.bem, "m", d: 3)$)

#let ct = B.conc.transv
Les aciers de répartition (#b.desc_rep, $d$ = #u(b.d_rep * 100, "cm", d: 0)) donnent $M_"Rd,t"$ = #u(ct.MRt, "kN·m/m", d: 2). Avec $a_m = b_m$ (platine carrée), les deux sens arrivent ensemble à leur limite pour $b_"em"$ = #u(ct.bem, "m", d: 3) :

#calcul-developpe($Q_"adm"$, $((M_"Rd" - M_G) b_"em") / (1,5 times L slash 4)$, $((#n(fd.MRd) - #n(B.conc.MG)) times #n(ct.bem, d: 3)) / (1,5 times #n(B.L) slash 4)$, $#u(B.conc.Q_adm_flex, "kN", d: 1)$, lab: "eq-db-Qadm")

Dans l'autre sens : $8 a_m M_"Rd,t" slash (1,5 (b_"em" - b_m))$ = #u(8 * ct.am * ct.MRt / 1.5 / (ct.bem - lc.bm), "kN", d: 1), la même valeur. Compter toute la largeur $b_"em,max"$ sans regarder les aciers de répartition aurait donné #u(ct.Q_adm_max, "kN", d: 1), soit #n((ct.Q_adm_max / ct.Q_adm - 1) * 100, d: 0) % de trop.

Le poinçonnement admettrait #u(B.conc.Q_adm_poinc, "kN", d: 0) ($d$ = #u(B.conc.d_moy * 100, "cm", d: 1), $u_1$ = #u(B.conc.poinc.u1, "m", d: 2), $v_"Rd,c"$ = $v_"min"$ = #u(B.conc.poinc.vRdc, "MPa", d: 3)) : la flexion gouverne.

=== La charge actuelle

#texte("fr-dalle")

#calcul-developpe($M_"Ed"$, $(1,35 g_p + 1,5 q e) L_p^2 / 8$, $(1,35 times #n(B.g_poutre) + 1,5 times #n(MZ.q_present, d: 1) times #n(b.entraxe, d: 0)) times #n(b.Lp)^2 / 8$, $#u(Z.present.MEd, "kN·m", d: 1)$, lab: "eq-db-present")

#verdict([état présent, flexion de la poutre], Z.present.taux)

#verdict([état présent, effort tranchant de la poutre], Z.present.taux_V)

#verdict([état présent, flexion de la dalle], Zd.present.taux)

#verdict([état présent, effort tranchant de la dalle], Kd.present.taux_V)

#en-clair[Le plancher est sain et déjà bien employé : #n(Z.present.taux * 100, d: 0)~% de la résistance de la poutre sert tous les jours, dont #n(1.35 * B.g_poutre * b.Lp * b.Lp / 8 / Z.MRd * 100, d: 0)~% pour son propre poids. La marge n'est que de #u(B.q_adm - MZ.q_present, "kN/m²", d: 1).]

*En service*, avec l'inertie fissurée $I_"II"$ = #n(Z.inst.I2 * 1e8, d: 0) cm⁴ ($n$ = #n(Z.inst.n, d: 1)) :

#let ep = Z.present.els
#calcul-developpe($sigma_s$, $M_k / (A_s z)$, $#n(ep.Mk, d: 1) / (#n(b.As_poutre * 1e4) times 10^(-4) times #n(Z.inst.z, d: 3))$, $#u(ep.sigma_s, "MPa", d: 0)$)

La flèche de longue durée calculée est de #u(ep.w, "mm", d: 0) ($L slash$#n(ep.rapport, d: 0)), les fissures de #u(ep.wk, "mm", d: 2) au plus. *Ce sont ces deux nombres que l'on va contrôler sur place*, au niveau et au fissuromètre : s'ils sont très dépassés, un acier manque, la nuance est plus faible ou la charge est plus forte qu'annoncé.

#verdict([état présent, flèche totale de la poutre (limite $L slash 250$)], Kp.present.taux)

#verdict([état présent, flèche totale de la dalle (limite $L slash 250$)], Kd.present.f.taux)

#specialiste[Module effectif #u(Z.Eceff, "MPa", d: 0) ($phi(infinity, 28)$ = #n(Z.phi), $h_0$ = #u(Z.h0, "mm", d: 0), RH = 50~%). $M_"cr"$ = #u(Z.Mcr, "kN·m", d: 0), dépassé sous les seules charges permanentes : la poutre est fissurée depuis le décoffrage ($zeta$ = #n(ep.zeta, d: 2)). Pour une charge appliquée à 25 ans, $phi$ tombe à #n(MZ.phi_ancien, d: 2) : les flèches ajoutées sont donc surestimées ici. Le retrait (#formule-de(<eq-db-retrait>)) est compris ; il est déjà pris presque en entier. L'EN 1991-1-1 recommande 7,5 kN/m² au moins pour un local de stockage (tableau 6.4, catégorie E1) : ce plancher ne les porte pas, et l'usage actuel n'est admissible qu'avec une charge affichée et contrôlée.]

== État projeté : la presse, puis l'îlot <ch-db-projete>

#nature("fil-rouge")

=== La presse

La presse est posée entre deux poutres, son grand côté (#u(M.entraxe_long, "m")) parallèle aux poutres, à mi-portée. Pour la dalle, ses pieds forment deux files de deux pieds, à #u(M.entraxe_court, "m") l'une de l'autre dans le sens de la portée ; en flexion, les largeurs mobilisées des deux pieds d'une même file se rejoignent, on les traite comme une seule charge de largeur $b_p$ = #n(M.entraxe_long) + #n(M.platine) = #u(B.machine_dalle.bp_file, "m").

#let md = B.machine_dalle
#calcul-developpe($b_"em,max"$, $b_m + 2 a_1 (1 - a_1 / L)$, $#n(md.larg.bm) + 2 times #n(md.a1, d: 3) times (1 - #n(md.a1, d: 3) / #n(B.L))$, $#u(md.larg.bem, "m", d: 2)$)

Avec cette largeur, les aciers de répartition seraient dépassés (taux #taux(md.taux_t_max)). On la réduit à $b_"em"$ = #u(md.bem, "m", d: 2), qui égalise les deux sens :

#calcul-developpe($M_"Ed,t"$, $(2 times 1,5 Q (b_"em" - b_m)) / (8 a_m)$, $(#n(3 * M.Q, d: 0) times (#n(md.bem, d: 3) - #n(md.larg.bm))) / (8 times #n(md.am))$, $#u(md.MEt, "kN·m/m", d: 2)$)

#calcul-developpe($P$, $(2 times 1,5 Q) / b_"em"$, $(2 times 1,5 times #n(M.Q, d: 0)) / #n(md.bem, d: 3)$, $#u(md.P_file, "kN/m", d: 2)$)

#calcul-developpe($M_"Ed"$, $1,35 g L^2 / 8 + P a_1$, $#n(B.conc.MG, d: 2) + #n(md.P_file) times #n(md.a1, d: 3)$, $#u(md.MEd, "kN·m/m", d: 2)$)

#verdict([presse, flexion de la dalle, aciers porteurs ($M_"Ed" slash M_"Rd"$)], md.taux)

#verdict([presse, flexion de la dalle, aciers de répartition ($M_"Ed,t" slash M_"Rd,t"$)], md.taux_t)

À l'effort tranchant, un pied seul mobilise moins de largeur que les #u(M.entraxe_long, "m") qui séparent les deux pieds d'une file. On le vérifie donc seul :

#let bev1 = M.platine + 2 * (b.h + b.chape) + md.a1 * (1 - md.a1 / B.L)
#calcul-developpe($b_"ev"$, $b_m + a_1 (1 - a_1 / L)$, $#n(M.platine + 2 * (b.h + b.chape)) + #n(md.a1, d: 3) times (1 - #n(md.a1, d: 3) / #n(B.L))$, $#u(bev1, "m", d: 2)$)

#calcul-developpe($V_"Ed"$, $1,35 g L / 2 + (1,5 Q) / b_"ev"$, $1,35 times #n(B.g_dalle) times #n(B.L) / 2 + #n(1.5 * M.Q, d: 0) / #n(bev1, d: 3)$, $#u(1.35 * B.g_dalle * B.L / 2 + 1.5 * M.Q / bev1, "kN/m", d: 1)$)

#verdict([presse, effort tranchant de la dalle ($V_"Ed" slash V_"Rd,c"$, avec $V_"Rd,c"$ = #u(B.dalle.vt.VRdc, "kN/m", d: 1))], Kd.presse.taux_V)

#verdict([presse, poinçonnement sous un pied ($v_"Ed" slash v_"Rd,c"$)], B.machine_poinc.taux)

Chaque poutre reçoit la moitié de la presse : deux charges de $1,5 times #n(M.Q, d: 0) = #u(B.machine_poutre.P, "kN", d: 0)$ à ± #n(M.entraxe_long / 2) m de mi-portée.

#let mp = B.machine_poutre
#calcul-developpe($M_"Ed"$, $1,35 g_p L_p^2 / 8 + P (L_p / 2 - #n(M.entraxe_long / 2))$, $1,35 times #n(B.g_poutre) times #n(b.Lp)^2 / 8 + #n(mp.P, d: 0) times #n(b.Lp / 2 - M.entraxe_long / 2)$, $#u(mp.MEd, "kN·m", d: 1)$)

#verdict([presse, flexion de la poutre], mp.taux)

#verdict([presse, effort tranchant de la poutre], mp.taux_V)

=== La presse avec le stockage autour

Le calcul précédent suppose la mezzanine vide autour de la machine. Si le stockage actuel (#u(MZ.q_present, "kN/m²", d: 1)) reste en place partout ailleurs :

#verdict([presse et stockage actuel, flexion de la poutre], Z.presse_autour.taux)

En cherchant la charge qui amène le taux à 1, le programme trouve *#u(MZ.q_autour, "kN/m²", d: 1)* au plus autour de la presse. Consigne retenue : *1,0 kN/m²* (circulation, petit matériel), soit un taux de #n(MZ.presse_1.taux).

#attention[En résistance, la presse passe, le stockage actuel passe, *les deux ensemble ne passent pas*. La zone à dégager est la bande de 6 m portée par les deux poutres qui reçoivent la presse, sur toute leur longueur.]

=== Où poser la presse sur la mezzanine

#let EM = INV.B
#let ml = EM.meilleurs.long
#let mt = EM.meilleurs.travers
Cette recherche porte sur la résistance seule (flexion et tranchant) ; la flèche est vérifiée ensuite. Le programme déplace la presse par pas de 10 cm sur toute une travée intérieure, dans les deux orientations, et garde à chaque fois le plus grand des taux (flexion dans les deux sens et effort tranchant de la dalle, flexion et effort tranchant de la poutre).

#tableau(colonnes: (1.7fr, 1fr, 1fr),
  entete: ([Position du centre de la presse], [Grand côté parallèle aux poutres], [Grand côté en travers]),
  [Meilleure position], [#taux(ml.maxi)], [#taux(mt.maxi)],
  [Milieu de travée de dalle, à mi-portée des poutres], [#taux(EM.milieu.long.maxi)], [#taux(EM.milieu.travers.maxi)],
  [Centrée sur une poutre, à mi-portée], [#taux(EM.sur_poutre.long.maxi)], [#taux(EM.sur_poutre.travers.maxi)],
  [Part des positions admises], [#n(EM.cartes.long.part_ok * 100, d: 0)~%], [#n(EM.cartes.travers.part_ok * 100, d: 0)~%],
)

#croquis("m_mezzanine", [Où poser la presse sur la mezzanine, grand côté parallèle aux poutres. En rose, les positions du centre de la machine qui dépassent un taux de 1 en flexion ou en tranchant. La flèche n'y figure pas : au milieu du panneau, elle impose un châssis.])

#texte("ch-db-projete")

=== L'îlot de big-bags

L'îlot (#n(D.stockage.ilot.at(0)) m dans le sens de la portée de la dalle, #n(D.stockage.ilot.at(1)) m le long des poutres) est centré entre deux poutres.

#let sd = B.stock_dalle
#calcul-developpe($M_"Ed"^"dalle"$, $1,35 g L^2 / 8 + 1,5 q a (L / 2 - a / 4) / 2$, $a = #n(D.stockage.ilot.at(0)) "m centré sur" L = #n(B.L) "m"$, $#u(sd.MEd, "kN·m/m", d: 2)$)

#verdict([îlot, flexion de la dalle], sd.taux)

#let sp = B.stock_poutre
#calcul-developpe($M_"Ed"^"poutre"$, $1,35 g_p L_p^2 / 8 + p c (L_p / 2 - c / 4) / 2$, $p = 1,5 q a / 2 = #u(sp.p, "kN/m", d: 1) "sur" c = #n(D.stockage.ilot.at(1)) "m"$, $#u(sp.MEd, "kN·m", d: 1)$)

#verdict([îlot, flexion de la poutre], sp.taux)

=== La flèche sous les charges projetées

#let ligne-fl(nom, f) = ([#nom], [#n(f.w, d: 1)], [#taux(f.taux)], [#n(f.ajout, d: 1)], [#taux(f.taux500)])
#tableau(colonnes: (2fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Situation], [Flèche totale (mm)], [Taux ($L slash 250$)], [Flèche ajoutée (mm)], [Taux ($L slash 500$)]),
  [*Dalle*, portée #n(B.L) m], [limite #n(Kd.present.f.lim250, d: 1)], [], [limite #n(Kd.present.f.lim500, d: 1)], [],
  ..ligne-fl([Présent], Kd.present.f), ..ligne-fl([Presse], Kd.presse.f), ..ligne-fl([Îlot, deux niveaux], Kd.ilot.f),
  [*Poutre*, portée #n(b.Lp) m], [limite #n(Kp.present.lim250, d: 1)], [], [limite #n(Kp.present.lim500, d: 1)], [],
  ..ligne-fl([Présent], Kp.present), ..ligne-fl([Presse, plancher vide autour], Kp.presse), ..ligne-fl([Presse, 1,0 kN/m² autour], Kp.presse_1), ..ligne-fl([Îlot et stockage actuel], Kp.ilot_autour),
)

#verdict([presse, flèche totale de la dalle ($L slash 250$)], Kd.presse.f.taux)

#verdict([presse, flèche ajoutée de la dalle ($L slash 500$)], Kd.presse.f.taux500)

#attention[C'est le résultat le plus important de l'état projeté : *sous la presse, c'est la flèche de la dalle qui décide*, pas sa résistance. La dalle ne casserait pas (flexion #n(Kd.presse.taux), tranchant #n(Kd.presse.taux_V)), mais elle descendrait trop. La presse n'est donc pas admise posée ainsi, au milieu d'un panneau.]

#en-clair[Pourquoi la flèche saute de #n(Kd.present.f.w, d: 0) à #n(Kd.presse.f.w, d: 0) mm : sous le stockage actuel, la dalle n'est pas fissurée et reste très raide. Sous la presse, le moment (#u(Zd.presse.els.Mqp, "kN·m/m", d: 0)) dépasse celui qui ouvre la première fissure (#u(MZ.dalle.Mcr, "kN·m/m", d: 0)) : la dalle perd d'un coup l'essentiel de sa raideur.]

*Ce que ressent la machine.* Au milieu du panneau, la dalle descend _avec_ les poutres qui la portent. Les deux flèches ajoutées se cumulent : #n(Kd.presse.f.ajout, d: 1) + #n(Kp.presse_1.ajout, d: 1) = *#u(K.cumul.presse_1, "mm", d: 0)* par rapport aux poteaux, avec 1,0 kN/m² autour. C'est ce nombre qu'il faut donner au constructeur pour les raccordements (tuyaux, convoyeurs). Centrée dans le panneau, la presse descend d'un bloc, ses quatre pieds ensemble ; décentrée, elle s'incline.

#texte("ch-db-projete-2")

#tableau(colonnes: (1.9fr, 1fr, 1fr),
  entete: ([Poutre (limites)], [$sigma_s$ (400 MPa)], [$w_k$ (0,4 mm)]),
  ..(("Présent", Z.present), ("Presse et stockage actuel", Z.presse_autour), ("Îlot et stockage actuel", Z.ilot_autour)).map(((nom, c)) => ([#nom], [#n(c.els.sigma_s, d: 0)], [#n(c.els.wk)])).flatten(),
)

#specialiste[Les flèches de la dalle sont prudentes : travée isostatique (continuité négligée) et fluage complet d'un béton jeune. Avec le fluage d'un béton de 25 ans, la flèche totale sous la presse tombe à #u(MZ.w_ancien, "mm", d: 1), encore au-dessus de $L slash 250$ (#u(Kd.presse.f.lim250, "mm", d: 1)), et la flèche ajoutée reste de #u(Kd.presse.f.ajout_vieux, "mm", d: 1) (taux #n(Kd.presse.f.taux500_vieux)) : la conclusion ne change pas. L'essentiel arrive le jour de la pose et se rattrape en recalant les pieds ; il reste ensuite environ #u(Kd.presse.f.apres_calage + Kp.presse_1.apres_calage, "mm", d: 1) de fluage, dalle et poutres, plus les mouvements dus au stockage voisin. Le recalage protège la machine, pas les cloisons ni les revêtements. Le retrait est compris : déjà pris, il compte peu dans la flèche ajoutée d'une poutre fissurée, mais davantage quand la charge fissure une dalle intacte.]

=== Jusqu'où descend la charge

#texte("ch-db-projete-3")

#tableau(colonnes: (1.8fr, 1fr, 1fr, 1fr),
  entete: ([Situation], [Réaction en service (kN)], [Réaction à l'ELU (kN)], [Écart avec aujourd'hui (service)]),
  ..(("Présent", Z.present), ("Presse seule", Z.presse), ("Presse et stockage actuel", Z.presse_autour), ("Îlot et stockage actuel", Z.ilot_autour)).map(((nom, c)) => ([#nom], [#n(c.Rk, d: 0)], [#n(c.VEd, d: 0)], [#(if c.Rk > Z.present.Rk { "+\u{202F}" } else if c.Rk < Z.present.Rk { "−\u{202F}" } else { "" })#n(calc.abs(c.Rk / Z.present.Rk - 1) * 100, d: 0)~%])).flatten(),
)

#en-clair[Tant que l'état projeté ne charge pas plus les appuis que l'état présent, un poteau et une semelle sains n'ont rien de nouveau à prouver. Dès qu'ils reçoivent davantage, il faut les relever (section, aciers, fondation) et les vérifier. C'est un critère de tri, pas une démonstration : les dix poteaux et leurs semelles sont vérifiés un par un à la section #numero-de(<ch-db-poteaux>).]

== État renforcé : choisir, calculer, mettre en œuvre <ch-db-renforts>

#nature("renfort")

=== La presse : ne plus charger le milieu de la dalle

#texte("ch-db-renforts")

*P1, déplacer.* La presse à cheval sur une poutre, contre les poteaux (centre à #u(K.P1.y, "m", d: 1) de l'axe des poteaux), pieds à #u(M.entraxe_court / 2, "m") de part et d'autre de la poutre.

*P2, un châssis de poutre à poutre.* La presse reste au milieu du panneau, mais sur deux profilés #K.P2.nom de #u(K.P2.L, "m") qui prennent appui au droit des poutres. La dalle ne porte plus la machine. Chaque profilé reçoit deux pieds, à $a$ = #u((K.P2.L - M.entraxe_court) / 2, "m") de ses appuis :

#calcul-developpe($w$, $(Q a (3 e^2 - 4 a^2)) / (24 E I)$, $(#n(M.Q, d: 0) times 1,00 times (3 times 3,00^2 - 4 times 1,00^2)) / (24 times 210 times 10^6 times #n(K.P2.Iy * 1e8, d: 0) times 10^(-8))$, $#u(K.P2.w, "mm", d: 1)$, lab: "eq-db-chassis")

La limite $L slash 500$ vaut #u(K.P2.lim500, "mm", d: 0) : il faut au moins #n(K.P2.I_min * 1e8, d: 0) cm⁴. La flèche commande ici aussi, puisqu'en flexion le profilé n'est qu'à #n(K.P2.taux).

#let trio(a, b, c) = ([#taux(a)], [#taux(b)], [#taux(c)])
#tableau(colonnes: (2.2fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Solution], [Flexion], [Tranchant], [Flèche $L slash 250$], [Flèche $L slash 500$]),
  [P1, dalle], ..trio(K.P1.dalle.taux, K.P1.dalle.taux_V, K.P1.dalle.f.taux), [#taux(K.P1.dalle.f.taux500)],
  [P1, poutre], ..trio(K.P1.poutre.taux, K.P1.poutre.taux_V, K.P1.poutre.f.taux), [#taux(K.P1.poutre.f.taux500)],
  [P2, dalle], ..trio(K.P2.dalle.taux, K.P2.dalle.taux_V, K.P2.dalle.f.taux), [#taux(K.P2.dalle.f.taux500)],
  [P2, poutre], ..trio(K.P2.taux_poutre, MZ.presse_1.taux_V, Kp.presse_1.taux), [#taux(Kp.presse_1.taux500)],
  [P2, profilé du châssis], [#taux(K.P2.taux)], [#taux(K.P2.taux_V)], [#taux(K.P2.w / (K.P2.L * 4))], [#taux(K.P2.w / K.P2.lim500)],
)

*P2 est retenue.* P1 ne coûte rien, mais elle charge un seul poteau : la réaction de la poutre passe de #u(Z.present.Rk, "kN", d: 0) à #u(K.P1.poutre.Rk, "kN", d: 0) en service. Le poteau le supporterait, sa semelle tasserait (section #numero-de(<ch-db-poteaux>)). Elle incline aussi la machine d'environ #n(K.P1.pente, d: 1) mm par mètre avant recalage. Avec P2, la réaction reste celle d'aujourd'hui (#u(MZ.presse_1.Rk, "kN", d: 0)), et la presse ne descend plus que de #u(K.cumul.chassis, "mm", d: 0) au lieu de #u(K.cumul.presse_1, "mm", d: 0).

#specialiste[Détails de P2 à traiter : laisser sous les profilés un jour de 10 mm au moins, pour qu'ils ne reposent jamais sur la dalle ; appuis sur platines centrées sur les poutres ; déversement et compression locale à vérifier (le poids du châssis est compté dans la flexion de la poutre) ; surélévation de #n(K.P2.h * 100, d: 0) cm à faire accepter ; vibrations à examiner, la presse n'étant plus posée sur une masse de béton. Inertie : catalogue ArcelorMittal.]

=== L'îlot : les solutions possibles

L'îlot de deux niveaux ne passe ni dans la dalle (#n(sd.taux)) ni dans la poutre (#n(sp.taux)).

#tableau(colonnes: (1.5fr, 1.6fr, auto),
  entete: ([Solution], [Ce que dit le calcul], [Taux]),
  [R1 : un seul niveau de big-bags], [charge divisée par 2, plancher vide autour ; flèche totale de la dalle : #taux(K.un_niveau.taux), ajoutée : #taux(K.un_niveau.taux500)], [dalle #taux(B.renfort.un_niveau.taux_dalle) ; poutre #taux(B.renfort.un_niveau.taux_poutre)],
  [R2 : carbone collé sous la dalle et sous les deux poutres], [effort à reprendre, plus bas], [selon Avis Technique],
  [R3 : îlot déplacé à cheval sur une poutre, sans autres travaux], [la dalle est soulagée, la poutre surchargée], [dalle #taux(Zd.ilot_axe.taux) ; poutre #taux(Z.ilot_axe.taux)],
  [*R4 : îlot à cheval et deux étais sous cette poutre*], [une seule poutre à aider, rien à coller], [dalle #taux(Zd.ilot_axe.taux) ; poutre #taux(E.retenu.taux)],
)

=== L'idée de R4 : déplacer d'abord, étayer ensuite

Au milieu d'une travée, l'îlot fatigue la dalle _et_ deux poutres. À cheval sur une poutre, il pose ses charges près de l'appui de la dalle : elle passe (#n(Zd.ilot_axe.taux)) sans renfort. Il ne reste qu'une poutre à aider, avec deux étais. Le stockage actuel peut rester autour ; les deux poutres voisines sont à #n(MZ.voisine.taux).

#croquis("b_etai", [Renfort R4, vu dans l'axe de la poutre : deux étais métalliques, chacun sur un massif indépendant du dallage, fondé sous la couche de forme ; un arceau protège chacun, le passage reste libre entre eux.], largeur: 80%)

=== Pourquoi deux étais

#let U = E.un
#let lu(nom, a, b) = ([#nom], a, b)
#tableau(colonnes: (2.4fr, 1fr, 1fr),
  entete: ([Même îlot, mêmes massifs], [Un étai à mi-portée], [Deux étais à #u(E.ecart, "m", d: 2)]),
  ..lu([Flexion de la poutre], [#taux(U.retenu.taux)], [#taux(E.retenu.taux)]),
  ..lu([Flexion, limon deux fois plus mou], [#taux(U.ret_mou.taux)], [#taux(E.ret_mou.taux)]),
  ..lu([Plus grand tranchant de la poutre, à ses appuis (kN)], [#n(U.retenu.Va, d: 0)], [#n(E.retenu.Va, d: 0)]),
  ..lu([Tranchant au droit d'un étai (kN)], [#n(U.retenu.V_etai, d: 0)], [#n(E.retenu.V_etai, d: 0)]),
  ..lu([Effort dans un étai (kN, ELU)], [#n(U.NEd, d: 0)], [#n(E.NEd, d: 0)]),
  ..lu([*Un étai disparaît*, charge reprise en douceur], [#taux(U.accident.stat)], [#taux(E.accident.stat)]),
  ..lu([*Un étai disparaît*, d'un coup], [#taux(U.accident.dyn)], [#taux(E.accident.dyn)]),
)

*C'est la robustesse qui décide.* Étai unique arraché par un choc : la poutre dépasse sa résistance (#n(U.accident.dyn)). Avec deux étais, elle tient (#n(E.accident.dyn)), et l'étai restant monte à #u(E.accident.R_dyn, "kN", d: 0), très en dessous de ce qu'il peut porter.

#en-clair[Sur le tranchant, le gain est réel mais limité : #n((1 - E.retenu.Va / U.retenu.Va) * 100, d: 0)~% de moins aux appuis de la poutre. Au droit des étais, il _augmente_ (#n(E.retenu.V_etai, d: 0) kN contre #n(U.retenu.V_etai, d: 0)) : l'îlot, large de #u(D.stockage.ilot.at(1), "m", d: 0) le long de la poutre, pèse presque tout entier entre les deux étais, et chacun en reçoit la moitié. Il reste loin de la résistance (#u(Z.VRd, "kN", d: 0)). Sur des appuis fixes et sous une charge uniforme, l'étai central serait bien le point le plus cisaillé ; le sol mou change la donne, car il laisse descendre l'étai.]

#specialiste[Combinaison accidentelle $G + psi_1 Q$ avec $psi_1$ = #n(E.feu.psi1, d: 1) (stockage), $gamma_c$ = 1,2 et $gamma_s$ = 1,0 (NF EN 1992-1-1, 2.4.2.4) : $M_"Rd"$ = #u(E.MRacc, "kN·m", d: 0). « D'un coup » : l'écart entre avant et après est compté deux fois, majorant classique d'une charge appliquée brutalement à un système élastique. La perte simultanée des deux étais ramène au cas de l'étai unique. ]

#texte("ch-db-renforts-2")

#tableau(colonnes: (2.2fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Entraxe des étais, calés sans vérin], ..E.ecarts.map(r => [#u(r.ecart, "m", d: 2)])),
  [Flexion, limon mesuré], ..E.ecarts.map(r => [#taux(r.taux)]),
  [Flexion, limon deux fois plus mou], ..E.ecarts.map(r => [#taux(r.mou, d: 3)]),
)

L'entraxe retenu est *#u(E.ecart, "m", d: 2)*, pour laisser passer les engins : #u(E.passage, "m", d: 2) libres entre les arceaux de protection. La hauteur libre sous la poutre, #u(E.hea.L, "m", d: 2), reste à comparer à celle de l'engin.

=== Sur quoi poser les étais

#calcul-developpe($R_k$, $R_0 + w_Q / (f + s)$, $#n(E.R0, d: 0) + #n(E.sans.wq / 1.5, d: 1) / (#n(E.f2 * 1000, d: 3) + #n(E.s2 * 1000, d: 3)) "(mm, mm/kN)"$, $#u(E.Nk, "kN", d: 0)$)

*Pas sur le dallage.* Au centre d'un panneau, il admet #u(E.Q_centre, "kN", d: 0) (partie #numero-de(<p-dallage>), même sol supposé sous la mezzanine). Les deux étais le chargeraient à #n(E.taux_dallage), sans compter le stockage voisin, et à #n(E.taux_dallage_acc) si l'un d'eux disparaissait. On ouvre le dallage et on coule, sous chaque étai, un massif de #n(E.cote) × #n(E.cote) m, descendu sous la couche de forme, à #u(E.h, "m", d: 2). Le limon mou est dessous : sa souplesse entre dans le calcul (@eq-db-massif).

#calcul-developpe($s$, $(1 - nu_s^2) D / A [(1 - I) / E_"limon" + I / E_"marne"]$, $(1 - 0,35^2) times #n(E.D) / #n(E.cote * E.cote) times [(1 - #n(E.I, d: 2)) / #n(D.A.forages.find(f => f.nom == D.A.pire).couches.at(1).Es * 1000, d: 0) + #n(E.I, d: 2) / #n(D.A.substratum.Es * 1000, d: 0)]$, $#u(E.s * 1e5, "mm pour 100 kN", d: 1)$)

La poutre, elle, remonterait de #u(E.f2 * 1e5, "mm", d: 1) si chaque étai poussait 100 kN. Le sol n'est donc pas un appui fixe : *les étais ne reprennent que #n(E.sol.Rq / E.sans.Rq * 100, d: 0)~% de ce qu'ils prendraient sur du rocher.*

#tableau(colonnes: (2fr, 1fr, 1fr),
  entete: ([Hypothèse sur l'appui (calé sans vérin)], [Effort par étai (kN, ELU)], [Taux de la poutre]),
  [Appui qui ne bouge pas (calcul naïf)], [#n(E.sans.R, d: 0)], [#taux(E.sans.taux)],
  [Massif sur le limon mesuré], [#n(E.sol.R, d: 0)], [#taux(E.sol.taux)],
  [Limon deux fois plus mou que mesuré], [#n(E.mou.R, d: 0)], [#taux(E.mou.taux)],
)

=== Le vérin : ni trop peu, ni trop

#texte("ch-db-renforts-3")

#calcul-developpe($R_(0,"max")$, $(g_p (L_p - x_1)) / (2 times 1,2)$, $(#n(B.g_poutre) times (#n(b.Lp) - #n(E.x1))) / (2 times 1,2)$, $#u(E.R0_max, "kN", d: 0)$)

#courbe("mezz_verin", [Taux de la poutre selon l'effort du vérin. À gauche de la fenêtre, un limon deux fois plus mou que mesuré ferait dépasser la limite. À droite de la fenêtre, le dessus de la poutre se tendrait à vide. On vise le milieu : #u(E.R0, "kN", d: 0) par étai.])

#verdict([état renforcé, flexion de la poutre (vérins à #u(E.R0, "kN", d: 0), effort réel supposé 1,2 fois plus faible)], E.retenu.taux)

#verdict([état renforcé, même calcul sur un limon deux fois plus mou], E.ret_mou.taux)

#verdict([état renforcé, effort tranchant de la poutre], E.retenu.taux_V)

#verdict([état renforcé, flèche ajoutée de la poutre ($L slash 500$)], Kp.renforce.taux500)

#verdict([étai #E.hea.nom, S235, flambement sur #u(E.hea.L, "m", d: 2) ($N_"Ed"$ = #u(E.NEd, "kN", d: 0))], E.hea.taux)

#courbe("mezz_moments", [Moments, tranchants et déformée de la poutre dans les trois états, îlot à cheval et stockage actuel autour. Les moments sont tracés du côté tendu : ils restent vers le bas, donc les aciers existants suffisent. Déformée : flèche totale sous charges de longue durée.])

Plancher vide et vérin 1,2 fois trop fort, il reste #u(E.vide.Mappui, "kN·m", d: 0) au droit des étais, du même signe : le dessus n'est jamais tendu. Les appuis d'extrémité reçoivent #u(E.Rk_appui, "kN", d: 0) en service, contre #u(Z.present.Rk, "kN", d: 0) aujourd'hui : *les poteaux existants ne sont pas plus chargés*.

#specialiste[Poutre calculée avec $E_"cm" I_"II"$ = #n(E.EI, d: 0) kN·m² : c'est la raideur instantanée ; le fluage l'assouplit et charge un peu plus les étais. Influence d'un massif sur l'autre comptée (Boussinesq, #u(E.s_vois * 1e5, "mm", d: 1) pour 100 kN). Massif assimilé à un disque souple, tassement au centre : un massif rigide tasse moins. Tassement total #u(E.tassement, "mm", d: 0), dont #u(E.tassement_apres, "mm", d: 0) après calage ; pression moyenne #u(E.pression, "kPa", d: 0), massif compris. La portance du limon et sa consolidation à long terme relèvent d'une mission géotechnique : elles ne sont pas vérifiées ici. Le facteur 1,2, en plus ou en moins, sur l'effort du vérin est une hypothèse de ce guide. Si les vérins perdent tout leur effort avec le temps, on retombe sur la ligne « limon mesuré » : #n(E.sol.taux). Flambement : NF EN 1993-1-1 @ec3, 6.3.1.2, articulé aux deux bouts, axe faible, courbe c ($alpha$ = 0,49), $macron(lambda)$ = #n(E.hea.lam), $chi$ = #n(E.hea.chi) ; sans excentricité.]

=== Quelle section, et combien de temps au feu ?

#tableau(colonnes: (1.9fr, 1fr, 1fr, 1fr),
  entete: ([Étai de #u(E.hea.L, "m", d: 2), S235], ..E.sections.map(s => [#s.nom])),
  [Raccourcissement sous 100 kN (mm)], ..E.sections.map(s => [#n(s.racc)]),
  [Part de l'étai dans la souplesse de l'appui], ..E.sections.map(s => [#n(s.part_etai * 100, d: 0)~%]),
  [Flambement, usage normal], ..E.sections.map(s => [#taux(s.taux)]),
  [Flambement, l'autre étai arraché], ..E.sections.map(s => [#taux(s.taux_acc)]),
  [Choc direct d'un petit chariot], ..E.sections.map(s => [#taux(s.choc)]),
  [Température critique (°C)], ..E.sections.map(s => [#n(s.Tc, d: 0)]),
  [Durée au feu ISO, acier nu (min)], ..E.sections.map(s => [#n(s.t_nu, d: 0)]),
  [Protection pour #E.feu.duree min : $lambda_p slash d_p$ au plus (W/m²K)], ..E.sections.map(s => [#n(s.kp, d: 0)]),
)

*La raideur de l'étai ne compte presque pas* : c'est le sol qui s'enfonce, pas l'acier qui se raccourcit. La résistance non plus ne décide pas. Ce guide retient le *#E.hea.nom* pour sa durée au feu et pour poser une platine large sous la poutre.

#attention[Aucune de ces sections n'est faite pour encaisser un chariot. Le plus petit chariot de l'Eurocode (#u(E.choc.W, "kN", d: 0) en charge) compte pour #u(E.choc.F, "kN", d: 0) à 0,75 m du sol (NF EN 1991-1-7 @ec1-7, 4.4 : cinq fois son poids). On ne grossit pas l'étai : on *l'empêche d'être touché* (un arceau par étai, ancré dans le dallage, sans contact avec lui), et on vérifie que la poutre survit s'il l'est quand même.]

#en-clair[Nu, l'étai lâche en une demi-heure environ, et les deux chauffent ensemble : le feu fait perdre les deux d'un coup. La protection n'est donc pas un détail. Avec une plaque de conductivité 0,20 W/(m·K), il faut #u(E.hea.dp, "mm", d: 0) en caisson pour une heure ; en pratique, prendre l'épaisseur du procès-verbal d'essai du produit.]

#specialiste[Feu : NF EN 1993-1-2 @ec3-feu, 4.2.3.2 (flambement à chaud, longueur entière, articulé), 4.2.5.1 et 4.2.5.2 (échauffement ; chaleur stockée par la protection négligée), courbe ISO de la NF EN 1991-1-2 @ec1-feu, 3.2.1. Effort #u(E.feu.N, "kN", d: 0) sous $G + psi_1 Q$, vérin fort compris. La dilatation empêchée de l'étai n'est pas comptée : elle augmente l'effort, donc réduit la durée. La durée de #E.feu.duree min est une hypothèse : la réglementation applicable au bâtiment la fixe. Textes lus en anglais, annexes nationales non consultées. Choc : moment sur l'étai articulé comparé à $W_"pl,y" f_y$, axe fort. La poutre et la dalle au feu ne sont pas vérifiées.]

#erreur-classique[Oublier les cadres. À mi-portée, l'effort tranchant d'une poutre sur deux appuis est presque nul, et les cadres y sont souvent espacés. Au droit des étais, il vaut #u(E.fort.V_etai, "kN", d: 0). Le relevé donne ici un cadre tous les #u(b.s * 100, "cm", d: 0) partout ; sur un vrai chantier, le vérifier au scanner _avant_ de choisir cette solution.]

=== Mettre en œuvre, phase par phase

#tableau(colonnes: (auto, 1fr),
  entete: ([Phase], [Quoi faire]),
  [*1. Vérifier*], [Scanner de la poutre au droit des deux étais : cadres, aciers du haut. Sondage du sol au droit des massifs. Réseaux sous le dallage.],
  [*2. Décharger*], [Enlever le stockage de la bande de 6 m. Relever le niveau de la poutre à mi-portée : c'est le zéro.],
  [*3. Fonder*], [Scier le dallage, terrasser sous la couche de forme, réceptionner le fond, couler les deux massifs avec un joint d'isolement. Attendre la résistance du béton.],
  [*4. Poser*], [Étais d'aplomb, platine basse scellée, platine haute calée au mortier sous toute la largeur de la poutre, fixée contre le renversement.],
  [*5. Mettre en charge*], [Deux vérins, montés ensemble par paliers jusqu'à #u(E.R0, "kN", d: 0) chacun, en lisant la pression et le niveau de la poutre. Arrêter si une fissure s'ouvre sur le dessus.],
  [*6. Attendre et caler*], [Maintenir l'effort jusqu'à ce que les massifs ne descendent plus, le réajuster, puis bloquer les cales et retirer les vérins.],
  [*7. Charger et suivre*], [Poser l'îlot niveau par niveau. Relever les niveaux de la poutre et des massifs le jour même, puis à un mois et à un an.],
  [*8. Protéger*], [Un arceau de protection par étai, ancré sans contact avec lui, passage marqué au sol ; protection au feu en caisson ; plaque de charge et contour de l'îlot peints au sol.],
)

=== L'autre voie : le carbone (R2)

#texte("ch-db-renforts-4")

#calcul-developpe($F_"renfort"^"dalle"$, $(M_"Ed" - M_"Rd") / (h - 0,4 x)$, $(#n(sd.MEd) - #n(fd.MRd)) / #n(B.renfort.z_dalle, d: 3)$, $#u(B.renfort.F_dalle, "kN/m", d: 1)$)

#calcul-developpe($F_"renfort"^"poutre"$, $(M_"Ed" - M_"Rd") / (h_p - 0,4 x)$, $(#n(B.renfort.MEd, d: 1) - #n(fp.MRd, d: 1)) / #n(B.renfort.z, d: 3)$, $#u(B.renfort.F, "kN", d: 1)$)

#attention[Ces efforts sont un ordre de grandeur. Un renfort collé se dimensionne selon l'Avis Technique du procédé (déformation limite du composite, ancrage, décollement, vérification à l'état limite de service et en situation accidentelle d'incendie sans renfort), et suppose une sous-face saine. Le calcul complet n'est pas fait ici ; la page Poutre du site en donne un calcul d'orientation, d'après deux avis techniques (section #numero-de(<an-site>)).]

#specialiste[Le collage ne reprend que les charges posées après lui, et il ne compte pas en cas d'incendie : la structure non renforcée doit alors tenir seule sous la combinaison accidentelle. La poutre dépasse aussi de peu sa limite : avec le stockage actuel autour, son taux passerait de #n(sp.taux) à #n(Z.ilot_autour.taux) et l'effort à reprendre augmenterait d'autant.]

=== Une voie sans collage : deux U de part et d'autre de la poutre

#texte("ch-db-moises")

== Poteaux et semelles : descendre jusqu'au sol <ch-db-poteaux>

#nature("fil-rouge")

La mezzanine repose sur dix poteaux, cinq par file. Ils ne portent pas la même chose : un poteau de rive reçoit une demi-travée de dalle, un poteau intermédiaire en reçoit deux. L'aménagement complet est vérifié ici : presse sur châssis entre les axes 1 et 2 avec #u(Hp.q_machine, "kN/m²", d: 1) au plus dans les deux premières travées, îlot à cheval sur l'axe 4 avec ses deux étais, stockage actuel ailleurs.

#donnees(
  [Poteaux], [#n(Hp.cote * 100, d: 0) × #u(Hp.cote * 100, "cm", d: 0), hauteur #u(Hp.H, "m", d: 2)], [section : maquette ; hauteur jusqu'à la semelle (fictive)],
  [Aciers des poteaux], [#Hp.barres HA16 ($A_s$ = #u(Hp.As * 1e4, "cm²", d: 2)), cadres HA6, enrobage 25 mm], [scanner (fictif)],
  [Semelles], [#n(Hp.semelle, d: 2) × #n(Hp.semelle, d: 2) × #u(Hp.ep, "m", d: 2), posées sur le limon], [fouille de reconnaissance (fictive)],
  [Toiture de la zone B], [portée par les murs, pas par les poteaux], [relevé (fictif)],
  [Stabilité horizontale], [assurée par les murs], [relevé (fictif)],
)

#croquis("b_poteaux", [Charge en pied de poteau, en service : aujourd'hui > état renforcé. En rouge, les poteaux dont la charge augmente de plus de 5~%.])

=== Le poteau

Exemple développé : l'axe 2, le plus sollicité (poutre à #n(K.P2.taux_poutre)).

#let p2 = pot("projete", 2)
#calcul-developpe($M_"Ed"$, $0,15 M_"travée" + N_"Ed" l_0 / 400$, $0,15 times #n(p2.M1 / Hp.chapeau, d: 1) + #n(p2.NEd, d: 1) times #n(Hp.H, d: 2) / 400$, $#u(p2.MEd, "kN·m", d: 1)$)

L'élancement vaut #n(Hp.lam, d: 0), pour une limite de #n(p2.lam_lim, d: 0) : pas de flambement à craindre. Sous $N_"Ed"$ = #u(p2.NEd, "kN", d: 0), l'équilibre de la section donne $M_"Rd"$ = #u(p2.MRd, "kN·m", d: 1).

#let ligne-pot(nom, c) = ([#nom], [#n(c.NEd, d: 0)], [#taux(c.taux_N)], [#taux(c.taux)], [#taux(c.taux_V)])
#tableau(colonnes: (2.3fr, 1fr, 1fr, 1.2fr, 1fr),
  entete: ([Poteau], [$N_"Ed"$ (kN)], [Compression seule], [Flexion composée], [Tranchant]),
  ..ligne-pot([Présent, axes 2 à 4], pot("present", 2)),
  ..ligne-pot([Présent, rive (axes 1 et 5)], pot("present", 1)),
  ..ligne-pot([Renforcé, axe 1], pot("projete", 1)),
  ..ligne-pot([*Renforcé, axe 2*], p2),
  ..ligne-pot([Renforcé, axe 3], pot("projete", 3)),
  ..ligne-pot([Renforcé, axe 4 (poutre étayée)], pot("projete", 4)),
  ..ligne-pot([Renforcé, axe 5], pot("projete", 5)),
  ..ligne-pot([Variante P1 : presse contre le poteau 2 sud], pot("presse_poteaux", 2)),
)

#en-clair[Sans charge ponctuelle, les poteaux de rive sont bien les moins chargés : #u(pot("present", 1).Nk, "kN", d: 0) en pied, contre #u(pot("present", 2).Nk, "kN", d: 0) pour les autres. Ils ne tombent pas à la moitié, car la poutre pèse autant partout et la dalle déborde un peu. Attention au renfort : le poteau de rive proche de la presse reste moins chargé que son voisin, mais c'est lui dont la charge augmente le plus.]

#en-clair[Les poteaux passent tous. Mais regardez les deux colonnes de taux : en compression seule, #n(p2.taux_N * 100, d: 0)~% ; avec le moment de la poutre, #n(p2.taux * 100, d: 0)~%. Et la variante P1, qui charge le poteau de #n((pot("presse_poteaux", 2).NEd / pot("present", 2).NEd - 1) * 100, d: 0)~% de plus à l'ELU, donne un taux plus _faible_ : l'effort normal aide la section à résister au moment.]

=== La semelle et le sol

#texte("ch-db-poteaux")

#calcul-developpe($Delta w$, $Delta N times s$, $#n(pot("presse_poteaux", 2).dN, d: 1) times #n(Hp.s * 1000, d: 4)$, $#u(pot("presse_poteaux", 2).dw, "mm", d: 1)$)

(ici la variante P1, avec la souplesse $s$ de @eq-db-massif, même massif de #n(Hp.semelle, d: 2) m que pour les étais.)

#let ligne-sol(nom, c, c0) = ([#nom], [#n(c0.Nk, d: 0)], [#n(c.Nk, d: 0)], [#hausse(c.rapport)], [#n(c.p, d: 0)], [#(if c.dw > 0.05 { "+\u{202F}" } else { "" })#n(c.dw, d: 1)])
#tableau(colonnes: (2.2fr, 1fr, 1fr, 1fr, 1fr, 1.1fr),
  entete: ([Semelle], [Présent (kN)], [Futur (kN)], [Écart], [Pression (kPa)], [Tassement ajouté (mm)]),
  ..range(1, 6).map(i => ligne-sol([Renforcé, axe #i], pot("projete", i), pot("present", i))).flatten(),
  ..ligne-sol([Variante P1, axe 2 sud], pot("presse_poteaux", 2), pot("present", 2)),
)

#let dr = Bp.projete.diff
#let d1 = Bp.presse_poteaux.diff
*Tassement différentiel.* Dans l'état renforcé, l'écart ajouté entre deux poteaux voisins ne dépasse pas #u(dr.dw, "mm", d: 1) sur #u(dr.dist, "m", d: 0), soit 1/#n(calc.round(dr.inverse / 100) * 100, d: 0). Avec la variante P1, il atteint #u(d1.dw, "mm", d: 1), soit 1/#n(calc.round(d1.inverse / 100) * 100, d: 0). Le repère usuel est 1/500 (NF EN 1997-1, annexe H) #a-verifier.

=== Le sol peut-il céder sous les semelles ?

Même calcul qu'à la section #numero-de(<ch-dal-portance>), avec la pression limite la plus faible (#u(PO.hyp.pl, "MPa", d: 2), forage #PO.hyp.forage).

#let sm = PO.semelles
#let a2 = sm.projete.at(1)
#calcul-developpe($V_d / A - q_0$, $N_k / A + p_0 - q_0$, $#n(pot("projete", 2).Nk, d: 1) / #n(calc.pow(Hp.semelle, 2)) + #n(Hp.p0, d: 1) - #n(PO.hyp.q0, d: 1)$, $#u(a2.nets.ELS, "kPa", d: 0)$)

#let lp(nom, c) = ([#nom], [#n(c.nets.ELS, d: 0)], [#taux(c.retenu.taux)], [#taux(c.encastre.taux)], [#n(haut(c.qd_min), d: 1)])
#tableau(colonnes: (2.3fr, 1.1fr, 1fr, 1.1fr, 1.2fr),
  entete: ([Semelle ou massif], [Pression ajoutée (kPa)], [Portance, retenu], [Avec encastrement], [$q_d$ minimal (MPa)]),
  ..lp([Présent, axes 1 et 5], sm.present.at(0)), ..lp([Présent, axes 2 à 4], sm.present.at(1)),
  ..range(5).map(i => lp([Renforcé, axe #(i + 1)], sm.projete.at(i))).flatten(),
  ..lp([Massif d'un étai (perte de l'autre comprise)], sm.etai),
  ..lp([Variante P1, axe 2 sud], sm.P1),
)

*Dans l'état renforcé, le sol tient partout*, avec #n(a2.retenu.taux) au plus, à l'axe 2. *La variante P1, déjà écartée, ne passe pas* : #n(sm.P1.retenu.taux), sauf à compter l'encastrement.

#en-30-secondes[La dernière colonne sert sur place : c'est la résistance que le Panda ou le DPL doit trouver sous _cette_ semelle, dans le limon, pour que le taux ne dépasse pas 1. Axe 2 : *#u(haut(a2.qd_min), "MPa", d: 1)*, soit #n(calc.ceil(a2.qd_min / PO.pen.k.at(1)), d: 0) coups pour 10 cm au DPL avec deux tiges. Moins que cela : on arrête et on appelle le géotechnicien.]

#specialiste[« Retenu » : encastrement négligé, $k_p$ = 0,8, car une fouille ou un caniveau peut le supprimer. « Avec encastrement » : $D_e$ = #u(PO.hyp.D, "m"), $k_p$ = #n(a2.encastre.kp) (courbe Q2). Charges centrées : poteau articulé en pied. $q_d$ minimal obtenu avec le calage #PO.hyp.ref ($beta$ = #n(PO.hyp.beta, d: 1)) ; il ne vaut que pour l'appareil qui a servi au calage. Effet de groupe entre massifs et semelles voisines non compté.]

#attention[*Le poteau qui prend le plus n'est pas le plus chargé.* Dans l'état renforcé, l'augmentation la plus forte est pour la rive, axe 1 : #hausse(pot("projete", 1).rapport). Son poteau et sa semelle ont pu être dimensionnés plus petits que les autres. C'est donc lui qu'il faut ouvrir et mesurer en premier, pas un poteau central « représentatif ».]

#specialiste[Le nœud monolithique peut transmettre plus que 15~% du moment de travée si les chapeaux réels sont plus forts : les relever, puis refaire le calcul avec leur moment résistant comme plafond. Flexion étudiée dans le seul plan des poutres ; en rive, la dalle ajoute un moment dans l'autre sens (5.8.9, flexion déviée), non calculé. $lambda_"lim"$ avec $A$ = 0,7 et $C$ = 1,7 (moment nul en pied). $M_"Rd"$ : diagramme rectangulaire, béton à 3,5 ‰, deux nappes. Armature minimale (9.5.2, valeur recommandée, 0,2~% de $A_c$) : #u(Hp.As_min * 1e4, "cm²", d: 1), respectée. Semelles supposées isolées et souples, sans interaction entre elles ni avec le massif de l'étai ; pression comptée avec #u(Hp.p0, "kPa", d: 0) de terres et de béton au-dessus de l'assise. *Non vérifiés* : béton et aciers des semelles, poinçonnement de la semelle, choc de chariot sur un poteau.]

== Bilan : la note de synthèse <ch-db-bilan>

#nature("fil-rouge")

#texte("ch-db-bilan")

*Objet.* Installer une presse de #u(M.poids, "kN", d: 0) et un îlot de big-bags (#u(D.stockage.q, "kN/m²", d: 1)) sur la mezzanine, stockage actuel de #u(MZ.q_present, "kN/m²", d: 1).

*Hypothèses.* Béton C#n(b.fck, d: 0)/30, acier B#n(b.fyk, d: 0), aciers et dimensions relevés ; dalle et poutres isostatiques (la dalle peut se fissurer au-dessus des poutres, ses aciers du haut n'étant pas relevés) ; NF EN 1990, 1992-1-1 et 1993-1-1 ; sol du forage #D.A.pire.

*Critères.* Flexion et tranchant à l'ELU ; flèche totale limitée à $L slash 250$ (usage courant) ; flèche ajoutée limitée à $L slash 500$ (usage sensible à la déformation). Un taux supérieur à 1 suffit pour refuser.

#let rang(nom, m, v, f) = ([#nom], [#taux(m)], [#taux(v)], [#taux(f.taux)], [#taux(f.taux500)])
#tableau(colonnes: (2.4fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Dalle], [Flexion], [Tranchant], [Flèche $L slash 250$], [Flèche $L slash 500$]),
  ..rang([*Présent* : stockage actuel], Kd.present.taux, Kd.present.taux_V, Kd.present.f),
  ..rang([*Projeté* : presse posée sur la dalle], Kd.presse.taux, Kd.presse.taux_V, Kd.presse.f),
  ..rang([*Projeté* : îlot], Kd.ilot.taux, Kd.ilot.taux_V, Kd.ilot.f),
  ..rang([*Renforcé* : presse sur châssis (P2)], K.P2.dalle.taux, K.P2.dalle.taux_V, K.P2.dalle.f),
  ..rang([*Renforcé* : îlot à cheval (R4)], Kd.ilot_axe.taux, Kd.ilot_axe.taux_V, Kd.ilot_axe.f),
)

#block(breakable: false)[
#tableau(colonnes: (2.4fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Poutre], [Flexion], [Tranchant], [Flèche $L slash 250$], [Flèche $L slash 500$]),
  ..rang([*Présent* : stockage actuel], Z.present.taux, Z.present.taux_V, Kp.present),
  ..rang([*Projeté* : presse et stockage actuel], Z.presse_autour.taux, Z.presse_autour.taux_V, Kp.presse_autour),
  ..rang([*Projeté* : îlot et stockage actuel], Z.ilot_autour.taux, Z.ilot_autour.taux_V, Kp.ilot_autour),
  ..rang([*Renforcé* : presse sur châssis, 1,0 kN/m² autour (P2)], K.P2.taux_poutre, MZ.presse_1.taux_V, Kp.presse_1),
  ..rang([*Renforcé* : îlot à cheval et deux étais (R4)], E.retenu.taux, E.retenu.taux_V, Kp.renforce),
)
]

#tableau(colonnes: (2.1fr, 1fr, 2fr),
  entete: ([Situation], [Appuis (kN, service)], [Conclusion]),
  [*Présent*], [#n(Z.present.Rk, d: 0)], [admis, charge à afficher],
  [Presse posée sur la dalle, stockage actuel autour], [#n(Z.presse_autour.Rk, d: 0)], [refusé : flexion de la poutre, flèche de la dalle],
  [Presse posée sur la dalle, 1,0 kN/m² autour], [#n(MZ.presse_1.Rk, d: 0)], [refusé : flèche de la dalle],
  [*Presse sur châssis, 1,0 kN/m² autour*], [#n(MZ.presse_1.Rk, d: 0)], [admis, si le constructeur accepte #u(K.cumul.chassis, "mm", d: 0) de descente],
  [Îlot et stockage actuel], [#n(Z.ilot_autour.Rk, d: 0)], [refusé : flexion et flèche],
  [*Îlot à cheval et deux étais*], [#n(E.Rk_appui, d: 0)], [admis],
)

#let ps(c) = ([#taux(c.taux)], [#taux(c.taux_V)], [#hausse(c.rapport)], [#n(c.dw, d: 1)])
#tableau(colonnes: (2.4fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Poteaux et semelles], [Flexion composée], [Tranchant], [Charge au sol], [Tassement ajouté (mm)]),
  [*Présent*, le plus sollicité], ..ps(Bp.present.pire_taux),
  [*Renforcé* : le plus sollicité (axe #Bp.projete.pire_taux.axe)], ..ps(Bp.projete.pire_taux),
  [*Renforcé* : la plus forte hausse (axe #Bp.projete.pire_dN.axe)], ..ps(Bp.projete.pire_dN),
)

#texte("ch-db-bilan-2")

=== Ce qui peut faire mentir le calcul

#courbe("mezz_incertitudes", [Taux de la poutre sous la presse seule quand une donnée varie. La nuance de l'acier compte plus que toutes les autres réunies ; la résistance du béton ne compte presque pas.], largeur: 60%)

Tout pris du mauvais côté à la fois (aciers 1 cm plus haut, béton de 20 MPa, 10~% de poids en plus, portée de 7,30 m), le taux monte à #n(MZ.incertitudes.cumul) : la poutre résiste encore. Si l'acier n'est que du Fe E 400, elle ne passe plus (#n(MZ.incertitudes.lignes.at(0).t1)). *Avant de dépenser en carottes, s'assurer de la nuance* (fiche #numero-de(<f-nuances>)).

=== Contre-vérifications

#tableau(colonnes: (1.5fr, 1.6fr, 1fr, 1fr),
  entete: ([Résultat], [Autre méthode], [Guide], [Contrôle]),
  [Un des deux étais, appuis fixes (kN)], [éléments finis de poutre], [#n(MZ.contre.R, d: 1)], [#n(MZ.contre.R_ef, d: 1)],
  [Un des deux étais, sur massifs (kN)], [éléments finis, appui à ressort], [#n(MZ.contre.R_sol, d: 1)], [#n(MZ.contre.R_ef_sol, d: 1)],
  [Flèche présente (mm)], [interpolation globale, 7.4.3 (7)], [#n(Z.present.els.w, d: 1)], [#n(Z.present.els.w_interp, d: 1)],
  [Résistance de la poutre (kN·m)], [à la main : $0,9 d A_s f_"yd"$], [#n(Z.MRd, d: 0)], [#n(B.poutre.flex.F * 0.9 * b.d_poutre, d: 0)],
)

=== Réserves : quand il faut aller plus loin

#tableau(colonnes: (auto, 1fr),
  entete: ([Sujet], [Ce qui n'est pas vérifié ici, et ce qui doit alerter]),
  [Semelles, sol], [Portance calculée avec une pression limite et des semelles fictives : fouille et pénétromètre à chaque semelle dont la charge augmente, pressiomètre de calage. Aciers et poinçonnement des semelles non vérifiés.],
  [Ancrage des barres], [Barres du bas comptées à mi-portée seulement : à compter aussi près du poteau (fiche #numero-de(<f-db-ancrage>)).],
  [Chariots, pieds inégaux], [Sections #numero-de(<ch-comp-chariots>) et #numero-de(<ch-comp-pieds>).],
  [Vibrations], [Machine à chocs, à balourd ou tournante : demander efforts et fréquences au constructeur, et les comparer à la fréquence propre du plancher.],
  [Incendie], [Enrobage et épaisseur à comparer à la durée de résistance exigée ; carbone à protéger ; étais traités à la section #numero-de(<ch-db-renforts>). NF EN 1992-1-2 non consultée.],
  [Séisme], [En zone sismique, une masse ajoutée en étage et un appui ajouté changent le comportement du bâtiment : avis d'un ingénieur structure.],
)

#let ex = EX.dalle
#testez-vous(
  [#etoiles(1) *#ex.at(0).titre.* La dalle de la mezzanine est armée de #ex.at(0).donnees.desc ($A_s$ = #u(ex.at(0).donnees.As_cm2, "cm²/m", d: 2), $d$ = #u(ex.at(0).donnees.d * 100, "cm", d: 0)). Moment résistant d'une bande de 1 m, d'abord en 30 secondes, puis exactement.],
  [#etoiles(2) *#ex.at(1).titre.* Les poutres ne portent que sur #u(ex.at(1).donnees.Lp, "m", d: 2) au lieu de #u(ex.at(1).donnees.Lp_fr, "m", d: 2). Charge répartie admissible en flexion ?],
  [#etoiles(3) *#ex.at(2).titre.* La chape fait #u(ex.at(2).donnees.hc * 100, "cm", d: 0) au lieu de #u(ex.at(2).donnees.hc_fr * 100, "cm", d: 0). Charge isolée admissible au milieu de la dalle ? Gagne-t-on quelque chose ?],
  [#etoiles(2) *Les étais sur le dallage.* Pour gagner du temps, on propose de poser les deux étais du renfort R4 au centre d'un panneau de dallage, sans massif. Chacun transmet #u(E.Nk, "kN", d: 0) en service. Votre réponse ?],
  [#etoiles(3) *Le vérin trop généreux.* L'équipe a mis 40 kN à chaque vérin au lieu de #u(E.R0, "kN", d: 0). Que se passe-t-il au droit des étais quand le plancher est vide, si l'effort réel est 20~% plus fort que lu ?],
)
