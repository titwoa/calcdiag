#import "communs.typ": *
#let texte = lire-textes(read("../textes/40_poutrelles.md"))

#nouveau-chapitre()

= Le plancher à poutrelles et hourdis <p-poutrelles>

#vous-etes-ici(<p-poutrelles>)

#let C = D.C
#let K = C.catalogue
#let P = C.donnees
#let M = D.machine
#let N = ET.C.nervure
#let Mu = ET.C.mur
#let Mh = Mu.hyp

== Comprendre le plancher à poutrelles <ch-pp-comprendre>

#nature("comprendre")

#en-une-phrase[Les poutrelles portent tout, chacune pour sa bande de plancher ; leurs résistances ne se calculent pas, elles se lisent dans le document technique du fabricant, à condition d'avoir identifié le système.]

#texte("ch-pp-comprendre")

#croquis("c_coupe", [Zone C : coupe d'un montage 16+4 (entrevous béton de 16 cm, dalle de compression de 4 cm), poutrelles KP1 X114 à l'entraxe de 59,5 cm.])

#croquis("c_mecanisme", [Un pied de machine sur une poutrelle : elle fléchit presque seule, la dalle de compression de 4 cm ne répartit pas la charge sur ses voisines. Déformée exagérée.])

#photo("photo_poutrelles_c.png", [Plancher à poutrelles et entrevous avant coulage (image de synthèse) : les entrevous s'appuient sur les talons des poutrelles ; une cage d'armatures de chaînage les traverse. Ici des poutrelles à treillis ; les poutrelles précontraintes du fil rouge ont la même disposition.], [Oconq, domaine public @photo-poutrelles], notes: ((0.52, 0.82, [entrevous]), (0.30, 0.73, [poutrelle]), (0.62, 0.57, [chaînage])), largeur: 85%)

#texte("ch-pp-comprendre-2")

== Identifier le plancher et lire le catalogue <ch-pp-methode>

#nature("methode")

#fiche[Identifier le système] <f-identifier>

#texte("f-identifier")

#fiche[Quand la poutrelle reste inconnue] <f-inconnue>

#texte("f-inconnue")

#let pr = json("../donnees/etats_ac.json").C.nervure.present
*Pas d'essai de chargement.* Charger le plancher « pour voir » est à éviter. Une poutrelle précontrainte n'a en général pas de cadres : si elle casse au tranchant, près de l'appui, elle casse d'un coup, sans grande flèche pour prévenir. Sur le fil rouge, la flexion atteint sa limite la première, mais de peu : sous l'usage actuel, le taux est de #n(pr.taux) en flexion et de #n(pr.taux_V) au tranchant. Avec un produit inconnu, on ne peut pas savoir laquelle des deux ruptures viendrait d'abord ; et une charge posée près d'un mur favorise le tranchant. L'essai a deux autres défauts : il peut abîmer l'adhérence sans que cela se voie, et une seule travée ne dit rien des autres.

#attention[Ne pas prendre comme valeurs d'utilisation celles d'une poutrelle actuelle de même hauteur : rien ne garantit qu'une poutrelle ancienne ait la même précontrainte ni le même béton.]

#fiche[Les valeurs d'utilisation du DTA] <f-valeurs>

Le tableau des valeurs d'utilisation donne, par nervure (une poutrelle et sa bande de plancher de largeur $chi$, l'entraxe) :

#tableau(colonnes: (auto, 1fr),
  entete: ([Symbole], [Signification, d'après les DTA]),
  [$P_m$], [Poids mort du montage (daN/m²), entrevous et dalle de compression compris (« poids mort » dans la documentation Durandal-Alkern, où le tableau a les mêmes colonnes)],
  [$I$], [Moment d'inertie de la section non fissurée prise en compte en flexion],
  [$M_"Rd,u"$], [Moment résistant à l'état limite ultime (NF P19-205 @nfp19-205, 7.2.2.2)],
  [$M_"fi,c"$], [Moment maximal admissible sous combinaison caractéristique, vis-à-vis de la traction admissible en fibre inférieure de la poutrelle],
  [$M_"fi,qp"$], [Le même sous combinaison quasi permanente],
  [$M_"bc"$, $M_"b,qp"$], [Moments limités par la compression du béton en fibre supérieure du plancher, sous combinaisons caractéristique et quasi permanente],
  [$V_"pu"$], [Effort tranchant limité par le cisaillement admissible du béton de la poutrelle @rector-dta],
  [$V_"wu"$], [Effort tranchant limité par le cisaillement admissible à l'interface entre les deux bétons (NF P19-205, 7.3.1.2) @rector-dta],
  [$V_"cu"$], [Non défini en toutes lettres dans les DTA consultés. Le DTA KP1 (2.3.5.2) fixe trois contraintes admissibles de cisaillement : au collage (interface, $V_"wu"$), dans le béton de poutrelle ($V_"pu"$) et dans le béton coulé en œuvre ; $V_"cu"$ est donc, par élimination, la limite du béton coulé en œuvre. Ce guide retient le minimum des trois.],
)

#fiche[Charge admissible d'un plancher à poutrelles] <f-pp-qadm>

Chaque nervure est une poutre isostatique de portée $L$, chargée sur la largeur $chi$ :

#formule($q_"adm"^"ELU,M"$, $(8 M_"Rd,u" slash (chi L^2) - 1,35 g) / (1,5)$, donne: $"limite en flexion"$, avec: $g = P_m + "revêtements"$, lab: "eq-pp-qadm", ou: (($M_"Rd,u"$, [moment ultime d'une nervure, lu dans le DTA], [kN·m]), ($chi$, [entraxe des poutrelles], [m]), ($L$, [portée], [m]),))

#formule($q_"adm"^"ELU,V"$, $(2 V_"Rd" slash (chi L) - 1,35 g) / (1,5)$, donne: $"limite à l'effort tranchant"$, avec: $V_"Rd" = min(V_"wu" ; V_"cu" ; V_"pu")$)

#formule($q_"adm"^"ELS"$, $8 M_"fi,c" slash (chi L^2) - g$, donne: $"limite de service"$, avec: $"combinaison caractéristique" G + Q$)

#formule($q_"adm"^"ELS,qp"$, $(8 M_"fi,qp" slash (chi L^2) - g) / psi_2$, donne: $"limite de longue durée"$, avec: $"combinaison quasi permanente" G + psi_2 Q$, lab: "eq-pp-qp", ou: (($M_"fi,qp"$, [moment à ne pas dépasser sous la charge qui demeure, lu dans le DTA], [kN·m]), ($psi_2$, [part de la charge présente en permanence : 0,3 pour des bureaux, 0,8 pour du stockage (EN 1990, tableau A1.1), 1 pour une machine posée], none),))

La charge admissible est la plus petite des quatre. La dernière limite n'est pas un détail : dans les portées limites publiées par KP1, c'est elle qui arrête la poutrelle X92 sous des entrevous béton, en 12+4 comme en 16+4 @kp1-dta[p. 18]. Une charge concentrée posée sur une poutrelle est portée par elle seule : la dalle de compression, de 4 à 5 cm, ne répartit presque rien. Posée sur la dalle entre deux poutrelles, elle peut la poinçonner (6.4 de l'Eurocode 2, avec la hauteur utile du treillis, environ 2 cm).

#en-30-secondes[Une charge isolée à mi-portée d'une poutrelle seule, si elle reste en place : $Q_"adm" = (M_"fi,qp" - g chi L^2 slash 8) slash (L slash 4)$, à comparer à la limite ultime $(M_"Rd,u" - 1,35 g chi L^2 slash 8) slash (1,5 L slash 4)$. Pour le fil rouge, #u(D.C.Q_adm, "kN", d: 1) : un pied de machine de plus de quelques kN demande déjà un renfort. Sur un plancher à poutrelles, toute machine posée sur pieds se calcule.]

#fiche[Vérifier la flèche d'une poutrelle] <f-pp-fleche>

Le DTA limite la flèche active à $L slash 500$ et la flèche totale à $L slash 250$ (hypothèses des portées limites). La flèche totale ne se calcule pas de façon fiable ici : la précontrainte donne à la poutrelle une contre-flèche que le tableau des valeurs d'utilisation ne chiffre pas. *On la mesure*, au niveau, plancher vide. La flèche _ajoutée_ par une charge, elle, se calcule avec l'inertie du DTA :

#formule($w_"aj"$, $(1 + phi) times w_"élastique" (psi_2 Q, E_"cm" I) + w_"cs"$, donne: $"flèche ajoutée par nervure"$, avec: $"limite" L slash 500$, lab: "eq-pp-fleche")

La dalle coulée sur place se raccourcit en séchant ; la poutrelle, plus ancienne, l'en empêche, et le plancher se courbe vers le bas. Seul compte le retrait $epsilon_"reste"$ encore à venir à l'âge du béton (NF EN 1992-1-1, 3.1.4 (6)) :

#formule($w_"cs"$, $epsilon_"reste" times (chi h_f e) / I times L^2 / 8$, donne: $"flèche due au retrait à venir"$, lab: "eq-pp-retrait", ou: (($h_f$, [épaisseur de la dalle de compression], [m]), ($e$, [distance du milieu de la dalle au centre de gravité de la nervure, pris sur une section en T de même inertie $I$], [m]),))

Sur le fil rouge, à 25 ans, il reste #u(ET.C.retrait.w, "mm", d: 2) : presque rien. Le même plancher prendrait encore #u(ET.C.retrait.w_an, "mm", d: 1) à un an, et #u(ET.C.retrait.w_neuf, "mm", d: 1) depuis le coulage. Ce sont des valeurs hautes : le fluage de la dalle, qui relâche une partie de cet effort, n'est pas compté.

#attention[Cette inertie est celle de la section _non fissurée_. Si la traction en service dépasse $M_"fi,c"$ ou, sous la charge qui demeure, $M_"fi,qp"$, la poutrelle fissure et fléchit davantage : la valeur calculée n'est plus qu'un minimum.]

#fiche[Vérifier le mur porteur] <f-pp-mur>

#texte("f-pp-mur")

#formule($N_"Rd"$, $Phi t f_d$, donne: $"résistance par mètre de mur (6.1.2.1)"$, avec: $f_d = K f_b^(0,7) f_m^(0,3) / gamma_M$, lab: "eq-pp-mur", ou: (($Phi$, [réduction due à l'excentricité et à l'élancement (6.1.2.2 et annexe G)], none), ($t$, [épaisseur du mur], [m]), ($f_b, f_m$, [résistances des blocs et du mortier], [MPa]), ($K$, [coefficient du tableau 3.3], none),))

#en-clair[Un plancher ne s'appuie pas au milieu du mur, mais sur son bord : il le pousse de travers. C'est cette excentricité, plus que la charge elle-même, qui use la résistance d'un mur mince.]

== État présent : l'ancien bâtiment de bureaux <ch-pp-fil-rouge>

#nature("fil-rouge")


#projet[Le plancher à poutrelles] <fr-poutrelles>

=== Identification et lecture du DTA

Les sondages ont montré des poutrelles #K.fabricant #K.poutrelle, entrevous béton de 16 cm, dalle de compression de #u(P.hf * 100, "cm", d: 0) avec #P.desc_table, portée #u(P.L, "m", d: 2) (situation fictive, valeurs réelles du DTA).

#donnees(
  [Document], [#K.document, #K.tableau], [@kp1-dta ; archivé dans DE/catalogues/kp1],
  [Montage, poutrelle], [#K.montage, #K.poutrelle], [sondage (fictif)],
  [Entraxe $chi$, hauteur totale], [#u(K.chi * 100, "cm", d: 1), #u(K.Ht * 100, "cm", d: 0)], [DTA],
  [Poids mort $P_m$], [#u(K.Pm, "kN/m²", d: 2)], [DTA (#n(K.Pm * 100, d: 0) daN/m²)],
  [$M_"Rd,u"$ ; $M_"fi,c"$ ; $M_"fi,qp"$], [#u(K.MRdu, "kN·m", d: 2) ; #u(K.Mfic, "kN·m", d: 2) ; #u(K.Mfiqp, "kN·m", d: 2)], [DTA, par nervure],
  [$V_"wu"$ ; $V_"cu"$ ; $V_"pu"$], [#u(K.Vwu, "kN", d: 2) ; #u(K.Vcu, "kN", d: 2) ; #u(K.Vpu, "kN", d: 2)], [DTA, par nervure],
  [$M_"bc"$], [#u(K.Mbc, "kN·m", d: 2)], [DTA : supérieur à $M_"fi,c"$, ne gouverne pas],
  [Revêtements], [#u(P.g_rev, "kN/m²", d: 1)], [relevé (fictif)],
)

#calcul-developpe($g$, $P_m + g_"rev"$, $#n(K.Pm) + #n(P.g_rev, d: 1)$, $#u(C.g, "kN/m²", d: 2)$)

=== Charge admissible

#calcul-developpe($q_"adm"^"ELU,M"$, $(8 M_"Rd,u" slash (chi L^2) - 1,35 g) / (1,5)$, $(8 times #n(K.MRdu) slash (#n(K.chi, d: 3) times #n(P.L)^2) - 1,35 times #n(C.g)) / (1,5)$, $#u(C.q_adm_M, "kN/m²", d: 2)$)

#calcul-developpe($q_"adm"^"ELU,V"$, $(2 V_"Rd" slash (chi L) - 1,35 g) / (1,5)$, $(2 times #n(C.VRd) slash (#n(K.chi, d: 3) times #n(P.L)) - 1,35 times #n(C.g)) / (1,5)$, $#u(C.q_adm_V, "kN/m²", d: 2)$)

#calcul-developpe($q_"adm"^"ELS"$, $8 M_"fi,c" slash (chi L^2) - g$, $8 times #n(K.Mfic) slash (#n(K.chi, d: 3) times #n(P.L)^2) - #n(C.g)$, $#u(C.q_adm_els, "kN/m²", d: 2)$)

#calcul-developpe($q_"adm"^"ELS,qp"$, $(8 M_"fi,qp" slash (chi L^2) - g) / psi_2$, $(8 times #n(K.Mfiqp) slash (#n(K.chi, d: 3) times #n(P.L)^2) - #n(C.g)) / #n(C.psi2.bureau, d: 1)$, $#u(C.q_adm_qp, "kN/m²", d: 2)$)

#en-clair[Le plancher admet #u(C.q_adm, "kN/m²", d: 2) : à très peu près les 2,5 kN/m² des bureaux, c'est-à-dire ce pour quoi il a été choisi. La flexion à l'ELU, l'effort tranchant et la traction en service donnent trois valeurs proches (#n(C.q_adm_M), #n(C.q_adm_V), #n(C.q_adm_els)) : la poutrelle a été choisie au plus juste sur tous les critères à la fois. Il n'y a pas de réserve cachée à aller chercher. La limite de longue durée est loin (#n(C.q_adm_qp)) tant que l'usage reste celui de bureaux, où #n(C.psi2.bureau * 100, d: 0)~% de la charge seulement demeure. Avec des archives ou du stockage, comptés à #n(C.psi2.stock * 100, d: 0)~%, elle tombe à #n(C.q_adm_qp_stock) et devient la plus sévère.]

#texte("fr-poutrelles")

#calcul-developpe($Q_"adm"^"poutrelle"$, $(M_"Rd,u" - 1,35 g chi L^2 slash 8) / (1,5 L slash 4)$, $(#n(K.MRdu) - #n(C.MG)) / (1,5 times #n(P.L) slash 4)$, $#u(C.Q_adm_poutrelle, "kN", d: 2)$, lab: "eq-pp-Qadm")

#calcul-developpe($Q_"adm"^"poutrelle,qp"$, $(M_"fi,qp" - g chi L^2 slash 8) / (L slash 4)$, $(#n(K.Mfiqp) - #n(C.g * K.chi * P.L * P.L / 8)) / (#n(P.L) slash 4)$, $#u(C.Q_adm_poutrelle_qp, "kN", d: 2)$, lab: "eq-pp-Qqp")

Une machine posée se vérifie donc sur la seconde valeur, #u(C.Q_adm, "kN", d: 1).

#calcul-developpe($Q_"adm"^"table"$, $(v_"Rd,c" u_1 d) / (1,5)$, $(#n(C.table.poinc.vRdc, d: 3) times #n(C.table.poinc.u1, d: 3) times #n(P.d_table, d: 3)) / (1,5) "(MN, m)"$, $#u(C.table.Q_adm, "kN", d: 2)$)

=== L'usage actuel

Sous l'usage de bureaux (#u(ET.C.q, "kN/m²", d: 1)), une nervure travaille ainsi :

#verdict([état présent, flexion], N.present.taux, d: 3)

#verdict([état présent, effort tranchant], N.present.taux_V)

#verdict([état présent, traction en service], N.present.taux_els)

#verdict([état présent, traction de longue durée ($psi_2$ = #n(C.psi2.bureau, d: 1))], N.present.taux_qp)

#verdict([état présent, flèche ajoutée (#u(N.present.w_aj, "mm", d: 1) pour #u(N.present.lim500, "mm", d: 0))], N.present.taux_f)

#attention[Le calcul dépasse la limite de #n((N.present.taux - 1) * 100, d: 1)~% en flexion. L'écart est plus petit que l'incertitude sur les revêtements ou la portée, et ne met pas les occupants en danger ; mais il interdit d'écrire « vérifié ». Consigne : afficher *2,4 kN/m²* (taux #n(N.limite.taux)), et *ne rien ajouter* : ni cloison, ni armoire d'archives, ni chape.]

== État projeté : la presse, puis l'îlot <ch-pp-projete>

#nature("fil-rouge")

=== La presse

Une file de deux pieds (à #u(M.entraxe_court, "m") l'un de l'autre, de part et d'autre de la mi-portée) tombe sur une même poutrelle :

#let m = C.machine
#calcul-developpe($M_"Ed"$, $1,35 g chi L^2 / 8 + 1,5 Q a_1$, $#n(C.MG) + 1,5 times #n(M.Q, d: 0) times #n(P.L / 2 - M.entraxe_court / 2)$, $#u(m.MEd, "kN·m", d: 2)$)

#verdict([presse, flexion ELU de la poutrelle ($M_"Ed" slash M_"Rd,u"$)], m.taux)

#verdict([presse, effort tranchant ($V_"Ed" = #n(m.VEd, d: 1)$ kN pour $V_"Rd" = #n(C.VRd)$ kN)], m.taux_V)

#verdict([presse, traction en service ($M_"ser" = #n(m.Mser, d: 1)$ kN·m pour $M_"fi,c" = #n(K.Mfic)$ kN·m)], m.taux_els)

#verdict([presse, traction de longue durée (machine comptée entière : $M_"qp" = #n(m.Mqp, d: 1)$ kN·m pour $M_"fi,qp" = #n(K.Mfiqp)$ kN·m)], m.taux_qp)

#verdict([presse, pied posé sur la dalle entre deux poutrelles (poinçonnement de la table)], C.machine_table.taux)

#verdict([presse, flèche ajoutée (au moins #u(N.presse.w_aj, "mm", d: 0) pour #u(N.presse.lim500, "mm", d: 0))], N.presse.taux_f)

=== L'îlot de big-bags

#let s = C.stock
#calcul-developpe($M_"Ed"$, $1,35 g chi L^2 / 8 + 1,5 q chi a (L / 2 - a / 4) / 2$, $a = #n(D.stockage.ilot.at(0)) "m centré" ; q = #n(D.stockage.q)$, $#u(s.MEd, "kN·m", d: 2)$)

#verdict([îlot, flexion ELU], s.taux)

#verdict([îlot, effort tranchant], s.taux_V)

#verdict([îlot, traction en service], s.taux_els)

#verdict([îlot, traction de longue durée ($psi_2$ = #n(C.psi2.stock, d: 1))], s.taux_qp)

#verdict([îlot, flèche ajoutée (au moins #u(N.ilot.w_aj, "mm", d: 0) pour #u(N.ilot.lim500, "mm", d: 0))], N.ilot.taux_f)

== État renforcé : contourner les poutrelles <ch-pp-renforts>

#nature("renfort")

Ni la presse (taux #n(m.taux, d: 1)) ni l'îlot (taux #n(s.taux, d: 1)) ne passent. Les écarts sont trop grands pour un renfort local de poutrelle.

*R1 : répartiteur infiniment rigide (cas limite).* Deux profilés posés sur le plancher en travers des poutrelles, un au droit de chaque rangée de pieds, portent chacun deux pieds (#u(2 * M.Q, "kN", d: 0)) et les partagent également entre les mêmes $n$ nervures : chacune reçoit $2 Q slash n$ à chaque rangée.

#tableau(colonnes: (auto, 1fr, 1fr, 1fr, 1fr),
  entete: ([$n$ nervures], [Taux flexion ELU], [Taux effort tranchant], [Taux traction ELS], [Taux longue durée]),
  ..C.renfort.repartiteur.filter(r => r.n in (1, 2, 4, 8, 12, 16, 20, C.renfort.n_min)).map(r => ([#r.n], taux(r.taux), taux(r.taux_V), taux(r.taux_els), taux(r.taux_qp))).flatten(),
)

Même parfaitement rigide, le répartiteur doit toucher au moins #C.renfort.n_min nervures, soit #n(C.renfort.n_min * K.chi, d: 1) m de plancher, et c'est la traction de longue durée qui commande : toute la presse (#u(4 * M.Q, "kN", d: 0)) ne se divise qu'entre les poutrelles qu'elle charge.

#courbe("repartiteur", [Taux de travail des poutrelles selon le nombre de nervures qui se partagent la presse, avec un répartiteur infiniment rigide (partage égal).])

#let H3 = C.renfort.heb
#let hp = H3.profil
*R1 bis : poutres de répartition #hp.nom posées sur le plancher.* Un vrai profilé n'est pas infiniment rigide : on le calcule comme une poutre posée sur des ressorts, un par poutrelle. La raideur d'une poutrelle au droit d'une rangée de pieds, quand elle reçoit la même force aux deux rangées, vaut :

#formule($k$, $1 / (f(a_1, a_1) + f(a_2, a_1))$, donne: $"raideur d'une poutrelle (kN/m)"$, ou: (($f(a, x)$, [flèche en $x$ d'une poutre isostatique sous une force unité en $a$], [m/kN]), ($a_1$, [abscisses des deux rangées de pieds le long de la poutrelle], [m])))

avec $E I$ = $E_"cm" I$ = #n(H3.Ei, d: 0) MPa × #n(K.I * 1e8, d: 0) cm⁴ (inertie non fissurée du DTA, module instantané de l'Eurocode 2 : la poutrelle la plus raide possible, donc la moins bonne répartition), soit $k$ = #u(H3.k_poutrelle, "kN/m", d: 0). Le #hp.nom (S235, #u(hp.masse, "kg/m", d: 0), $I_y$ = #n(hp.Iy * 1e8, d: 0) cm⁴, $W_"pl,y"$ = #n(hp.Wply * 1e6, d: 0) cm³ @arcelormittal-he) a une raideur $E I$ = #n(H3.EI_heb, d: 0) kN·m² : face à des poutrelles aussi souples, il se comporte presque comme un répartiteur rigide. Le calcul (méthode des déplacements, poids propre du profilé compris, poutrelle qui se soulèverait retirée) donne, pour la poutrelle la plus chargée, centrage sur une poutrelle ou entre deux, le plus défavorable :

#tableau(colonnes: (auto, auto, 1fr, 1fr, 1fr, 1fr),
  entete: ([Longueur du profilé], [Poutrelles chargées], [Force par poutrelle et par rangée], [Taux de la poutrelle (le plus grand des quatre)], [Taux du profilé (flexion)], [Flèche du profilé]),
  ..H3.cas.map(c => ([#u(c.longueur, "m", d: 1)], [#c.n_poutrelles], [#u(c.R_max, "kN", d: 2)], taux(c.maxi), taux(c.taux_heb), [#u(c.fleche_mm, "mm", d: 1)])).flatten(),
)

Le taux des poutrelles ne descend pas sous #n(calc.min(..H3.cas.map(c => c.maxi)), d: 2) : au-delà d'une dizaine de mètres, allonger le profilé n'apporte plus rien, sa souplesse et son propre poids limitent le partage. *Sur ce plancher, un profilé posé en travers ne suffit pas* ; il suffirait sur un plancher plus résistant ou sous une machine plus légère, et le même calcul le dit (programme du guide).

*Poutres de répartition portées par des appuis : dans quel sens ?* Un profilé qui s'appuie sur des porteurs ne demande plus rien aux poutrelles. On le pose en priorité _perpendiculairement_ aux poutrelles, s'il existe des porteurs dans ce sens (mur de refend, poutre, voile parallèle aux poutrelles) : il franchit alors la largeur de la pièce et la machine peut se placer n'importe où le long des poutrelles. Ce cas est rare, puisque les poutrelles reposent justement sur les porteurs de l'autre sens ; à défaut, on pose les profilés _parallèlement_ aux poutrelles, de mur porteur à mur porteur, sur les mêmes appuis qu'elles. Dans les deux cas le calcul est celui d'une poutre sur deux appuis, de portée égale à la distance entre porteurs ; seule la portée change. Au fil rouge, les poutrelles portent de mur à mur sur #n(P.L) m et aucun porteur ne leur est parallèle : seule la seconde solution est possible.

*R1 ter : poutres #hp.nom de mur à mur, au-dessus du plancher.* Deux profilés posés dans le sens des poutrelles, un sous chaque file de deux pieds, calés sur les murs porteurs et sans contact avec le plancher (cales d'épaisseur aux appuis) : la presse ne charge plus du tout les poutrelles. Pour un profilé (portée #n(P.L) m, deux charges de $1,5 times #n(M.Q, d: 0)$ kN, poids propre pondéré par 1,35) :

#calcul-developpe($M_"Ed"$, $"moment maximal"$, $"programme du guide"$, $#u(H3.sur_murs.MEd, "kN·m", d: 1)$)

#calcul-developpe($M_"pl,Rd"$, $W_"pl,y" f_y slash gamma_"M0"$, $#n(hp.Wply * 1e6, d: 0) times 10^(-6) times 235 times 10^3 slash 1,0$, $#u(H3.sur_murs.MplRd, "kN·m", d: 0)$)

#verdict([profilé de mur à mur, flexion], H3.sur_murs.taux_M)

Effort tranchant : $V_"Ed"$ = #u(H3.sur_murs.VEd, "kN", d: 1) pour $V_"pl,Rd" = A_v f_y slash (sqrt(3) gamma_"M0")$ = #u(H3.sur_murs.VplRd, "kN", d: 0) (taux #n(H3.sur_murs.taux_V, d: 2) ; $A_v = A - 2 b t_f + (t_w + 2 r) t_f$, au moins $eta h_w t_w$ avec $eta$ = 1, ce qui est le cas ici ; NF EN 1993-1-1, 6.2.6(3)). Flèche sous charges non pondérées : #u(H3.sur_murs.fleche_mm, "mm", d: 1), soit $L slash$#n(H3.sur_murs.fleche_rapport, d: 0). Chaque appui transmet #u(H3.sur_murs.appui, "kN", d: 1) (non pondéré) au mur, vérifié à la section #numero-de(<ch-pp-murs>). Le #hp.nom est très surabondant en flexion : il a été retenu ici pour sa raideur et parce qu'il est courant sur les chantiers ; un profilé plus léger conviendrait, à condition de vérifier son déversement (non traité). *Solution réaliste*, au prix d'une presse surélevée de 33 cm et de deux profilés de #n(P.L) m.

#croquis("c_heb_elevation", [R1 ter : « longrine » rapportée en #hp.nom, de mur à mur, vue en élévation. Le profilé passe au-dessus du plancher sans le toucher ; raidisseurs d'âme aux appuis et sous les pieds. Longueurs en m, jeu en cm.])

#croquis("c_heb_coupe", [Coupe en travers : un profilé sous chaque file de deux pieds, reliés par une entretoise. Cotes horizontales en m et en cm.])

#croquis("m_poutrelles", [Position de la presse : aucun pied sur le plancher ; les quatre pieds sur les deux profilés, à mi-portée ou, mieux, rapprochés d'un mur.], largeur: 90%)

*Mise en œuvre.* Préparer d'abord les murs : sommier en béton sous chaque cale (section #numero-de(<ch-pp-murs>)), sauf maçonnerie pleine ou chaînage justifié. Régler le jeu (3 cm sur le croquis) au-dessus de la flèche du profilé, #u(H3.sur_murs.fleche_mm, "mm", d: 1) ici, pour qu'il ne touche jamais la table. Caler au mortier de scellement à retrait compensé, classe R4, boulonner les platines des pieds, entretoiser les deux profilés contre le renversement. Tant que les profilés ne sont pas calés sur les murs, ne rien poser dessus : pendant le montage, ils chargent le plancher de #u(hp.masse, "kg/m", d: 0) chacun.

*R2 : poutres métalliques sous le plancher*, de mur à mur, au droit de chaque file de pieds, qui reprennent toute la presse ; la presse est alors posée sur des platines qui traversent le plancher jusqu'aux poutres, ou sur un châssis porté par elles. Pour une file (deux charges de $1,5 times #n(M.Q, d: 0)$ kN, portée #n(P.L) m), en acier S235, NF EN 1993-1-1 @ec3, 6.2.5 :

#calcul-developpe($W_"pl"$, $(M_"Ed" gamma_"M0") / f_y$, $(#n(C.renfort.poutre_metal.MEd, d: 1) times 1,0) / 235$, $#u(C.renfort.poutre_metal.Wpl_cm3, "cm³", d: 0)$)

#texte("ch-pp-renforts")

== Murs et fondations : descendre jusqu'au sol <ch-pp-murs>

#nature("fil-rouge")

#texte("ch-pp-murs")

#donnees(
  [Mur porteur], [blocs de béton creux, #u(Mh.t * 100, "cm", d: 0), hauteur #u(Mh.h, "m", d: 2) sous plancher], [épaisseur : maquette ; blocs : sondage (fictif)],
  [Blocs, mortier], [$f_b$ = #u(Mh.fb, "MPa", d: 0), $f_m$ = #u(Mh.fm, "MPa", d: 0)], [choisis pour l'exemple : blocs creux et mortier courants ; à confirmer sur des prélèvements],
  [$K$, $gamma_M$], [#n(Mh.K), #n(Mh.gM, d: 1)], [EN 1996-1-1, tableau 3.3 (béton, groupe 3) ; valeur recommandée, classe 4],
  [Poids du mur, mur au-dessus], [#u(Mh.poids, "kN/m²", d: 1), #u(Mh.h_haut, "m", d: 2)], [poids : ordre de grandeur, blocs creux enduits ; hauteur : maquette],
  [Toiture, neige], [#u(Mh.toit, "kN/m²", d: 1), #u(Mh.neige, "kN/m²", d: 1)], [choisis pour l'exemple ; à calculer d'après la couverture vue sur place et la neige du lieu],
  [Fondation], [semelle filante de #u(Mh.semelle, "m", d: 2), sur le même limon que le hall], [largeur choisie pour l'exemple, à mesurer en fouille ; sol : pénétromètre du hall],
)

#croquis("c_descente", [Descente de la charge de la presse par le mur : cale et sommier, diffusion à 60° dans la maçonnerie, semelle filante.], largeur: 72%)

=== Sous la cale

#calcul-developpe($f_d$, $K f_b^(0,7) f_m^(0,3) / gamma_M$, $#n(Mh.K) times #n(Mh.fb, d: 0)^(0,7) times #n(Mh.fm, d: 0)^(0,3) / #n(Mh.gM, d: 1)$, $#u(Mh.fd, "MPa", d: 2)$)

#calcul-developpe($sigma$, $R_"Ed" / A_"cale"$, $#n(Mu.local.R_d, d: 1) / (#n(Mu.local.cale.at(0)) times #n(Mu.local.cale.at(1))) times 10^(-3)$, $#u(Mu.local.sigma, "MPa", d: 2)$)

#verdict([mur sous la cale de 30 × 20 cm, écrasement local], Mu.local.taux)

Des blocs creux n'ont droit à aucune majoration locale (6.1.3 (3)) et demandent un élément plein sous la charge (6.1.3 (6)). Un sommier en béton de #u(Mu.local.sommier.L, "m", d: 2) sur #u(Mu.local.sommier.h * 100, "cm", d: 0) de haut ramène la contrainte moyenne à un taux de #n(Mu.local.sommier.taux_moyen).

=== À mi-hauteur du mur, et au sol

La charge s'étale à 60° : à mi-hauteur, chaque appui occupe #u(Mu.etats.renforce.l_diff, "m", d: 2) de mur. Les profilés étant à #u(M.entraxe_long, "m", d: 2), leurs deux zones se recouvrent, et il faut les compter ensemble (6.1.3 (5)) : #u(Mu.etats.renforce.ajout_d, "kN/m", d: 1) de plus à l'ELU. L'article ne dit rien de la moitié basse du mur : on n'y compte pas d'étalement supplémentaire, par prudence.

#let lm(nom, e) = ([#nom], [#n(e.N_mil, d: 1)], [#taux(e.taux_tete)], [#taux(e.taux_mil)], [#n(e.pied, d: 1)], [#n(e.p, d: 0)])
#tableau(colonnes: (1.7fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Mur, par mètre], [$N_"Ed"$ à mi-hauteur (kN/m)], [Tête, excentrée], [Mi-hauteur, flambement], [Pied, service (kN/m)], [Pression au sol (kPa)]),
  ..lm([Présent], Mu.etats.present), ..lm([Renforcé, au droit de la presse], Mu.etats.renforce),
)

Le mur passe, mais sa charge en pied augmente de *#n((Mu.etats.renforce.hausse - 1) * 100, d: 0)~%* sur #u(Mu.local.l_pied, "m", d: 1) de long, et la semelle y tasse d'environ #u(Mu.dw, "mm", d: 0) de plus que le reste du mur : dans une maçonnerie, de quoi ouvrir une fissure en escalier. À surveiller par des témoins pendant la mise en charge.

=== Le sol sous le mur

#let mp = PO.murs.present
#let mr = PO.murs.renforce
#calcul-developpe($V_d / A - q_0$, $"pied, semelle et terres, moins" q_0$, $#n(mr.nets.ELS + PO.hyp.q0, d: 1) - #n(PO.hyp.q0, d: 1)$, $#u(mr.nets.ELS, "kPa", d: 0)$)

#let lw(nom, c) = ([#nom], [#n(c.nets.ELS, d: 0)], [#taux(c.retenu.taux)], [#taux(c.encastre.taux)], [#n(haut(c.qd_min), d: 1)])
#tableau(colonnes: (2fr, 1.1fr, 1fr, 1.1fr, 1.2fr),
  entete: ([Semelle filante de #u(Mh.semelle * 100, "cm", d: 0)], [Pression ajoutée (kPa)], [Portance, retenu], [Avec encastrement], [$q_d$ minimal (MPa)]),
  ..lw([Présent], mp), ..lw([Renforcé, au droit de la presse], mr),
)

#attention[*Le sol devient le maillon faible.* Le mur passait ; sa semelle, non : #n(mr.retenu.taux). Elle ne passe qu'en comptant l'encastrement (#n(mr.encastre.taux)), ou si le limon est meilleur ici qu'au forage #PO.hyp.forage. *Pas de presse sur ce mur avant un pénétromètre au pied* : il doit trouver au moins #u(haut(mr.qd_min), "MPa", d: 1) entre l'assise et #u(1.5 * Mh.semelle, "m") plus bas. Sinon, élargir la semelle ou revenir à R3.]

#specialiste[Méthode de la section #numero-de(<ch-dal-portance>). Assise supposée à #u(PO.hyp.D, "m") comme dans le hall ; largeur et profondeur sont à relever par une fouille. Charge supposée centrée au pied : un moment réduirait encore la surface utile. Encastrement : $k_p$ = #n(mr.encastre.kp) (courbe Q1), valable si la terre reste en place des deux côtés.]

#erreur-classique[« Les poutrelles ne portent plus rien, donc c'est réglé. » Le renfort a seulement déplacé le problème : un mur en blocs creux de 20 cm sur une semelle étroite est souvent le maillon suivant.]

#specialiste[Réaction du plancher supposée triangulaire sur #u(Mh.appui * 100, "cm", d: 0) d'appui, soit une excentricité de #u(Mh.e_pl * 1000, "mm", d: 0), à laquelle s'ajoute $h slash 450$ (5.5.1.1). Hauteur de flambement prise égale à la hauteur libre (élancement #n(Mh.elanc, d: 0), sous 15 : pas de fluage à compter). Profilés centrés sur le mur ; plancher présent compté entier sous la presse, ce qui est prudent. Fissure de tassement : appréciation, sans critère normatif calculé. *Non vérifiés* : linteaux et ouvertures proches des appuis, chaînages, vent sur le mur, déversement des profilés.]

== Bilan : la note de synthèse <ch-pp-bilan>

#nature("fil-rouge")

#let np(nom, e) = ([#nom], [#taux(e.taux, d: if e.taux > 1 and e.taux < 1.01 { 3 } else { 2 })], [#taux(e.taux_V)], [#taux(e.taux_els)], [#taux(e.taux_qp)], [#taux(e.taux_f)])
#tableau(colonnes: (2.2fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Une nervure], [Flexion], [Tranchant], [Traction en service], [Traction de longue durée], [Flèche ajoutée $L slash 500$]),
  ..np([*Présent* : bureaux, 2,5 kN/m²], N.present),
  ..np([*Présent*, charge affichée de 2,4 kN/m²], N.limite),
  ..np([*Projeté* : presse posée sur le plancher], N.presse),
  ..np([*Projeté* : îlot de big-bags], N.ilot),
  [*Renforcé* : profilé #hp.nom de mur à mur], [#taux(ET.C.profil.taux)], [#taux(ET.C.profil.taux_V)], [sans objet], [sans objet], [#taux(ET.C.profil.taux_f)],
)

#tableau(colonnes: (2fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Mur et sol], [Écrasement sous la cale], [Flambement], [Charge au sol], [Portance]),
  [*Présent*], [sans objet], [#taux(Mu.etats.present.taux_mil)], [référence], [#taux(PO.murs.present.retenu.taux)],
  [*Renforcé*, avec sommier], [#taux(Mu.local.sommier.taux_moyen)], [#taux(Mu.etats.renforce.taux_mil)], [#("+\u{202F}")#n((Mu.etats.renforce.hausse - 1) * 100, d: 0)~%], [#taux(PO.murs.renforce.retenu.taux)],
)

#texte("ch-pp-bilan")

#let ex = EX.poutrelles
#testez-vous(
  [#etoiles(1) *#ex.at(0).titre.* Même plancher (#K.poutrelle, montage #K.montage), portée #u(ex.at(0).donnees.L, "m", d: 2). Charge répartie admissible ?],
  [#etoiles(2) *#ex.at(1).titre.* Sur cette portée, quelle charge isolée une poutrelle seule admet-elle à mi-portée ?],
  [#etoiles(3) *#ex.at(2).titre.* Une machine à #ex.at(2).donnees.n_pieds pieds de #u(ex.at(2).donnees.Q, "kN", d: 0) (même disposition que la presse), sur le plancher du fil rouge avec un répartiteur infiniment rigide : combien de nervures faut-il charger ?],
  [#etoiles(2) *L'archiviste.* Dans les bureaux, on veut remplacer une cloison par des armoires d'archives qui portent la charge d'exploitation à 3,5 kN/m². Votre réponse, et pourquoi le fait que « le plancher tient depuis vingt-cinq ans » n'y change rien ?],
)
