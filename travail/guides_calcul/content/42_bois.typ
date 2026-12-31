#import "communs.typ": *
#let texte = lire-textes(read("../textes/42_bois.md"))

#nouveau-chapitre()

= Les planchers en bois <p-bois>

#vous-etes-ici(<p-bois>)

#let BO = json("../donnees/bois.json")   // bois.py
#let b = BO.donnees
#let x = BO.exemple
#let V = BO.variantes

#texte("p-bois")

== Comprendre un plancher en bois <ch-bois-comprendre>

#nature("comprendre")

#en-une-phrase[Une poutre en bois se vérifie en quatre fois : elle ne doit ni casser en flexion, ni se fendre près des appuis, ni s'écraser sur le mur, ni trop plier avec les années. La dernière vérification décide presque toujours.]

#texte("ch-bois-comprendre")

#croquis("d_bois", [La poutre de l'exemple, avec la bande de plancher qu'elle porte, et sa coupe.])

== Ce qu'il faut relever <ch-bois-relever>

#nature("methode")

#texte("ch-bois-relever")

#tableau(colonnes: (1fr, 1.6fr, 1.4fr),
  entete: ([Mesure], [Comment], [Ce qu'elle change]),
  [Largeur et hauteur], [au milieu et près des deux murs, au pied à coulisse ou au mètre], [la hauteur compte au carré pour la résistance, au cube pour la flèche],
  [Portée], [entre les murs, puis la longueur d'appui dans le mur], [au carré pour le moment, à la puissance quatre pour la flèche],
  [Bouts dans les murs], [percer ou sonder au poinçon : c'est là que le bois pourrit], [un bout pourri annule le calcul],
  [Bois attaqué], [enlever la partie tendre, mesurer ce qui reste], [se déduit sur chaque face],
  [Flèche], [fil tendu d'un mur à l'autre ; noter ce que porte le plancher ce jour-là], [contrôle la souplesse supposée du bois],
  [Couches du plancher], [sonder jusqu'au bois : carrelage, chape, remblai, plafond], [le poids réel ; il s'alourdit à chaque rénovation],
  [Nœuds, fentes, entailles], [surtout en bas, au milieu, et près des appuis], [peuvent abaisser la classe],
)

#fiche[Choisir la classe du bois] <f-bois-classe>

#texte("f-bois-classe")

#let cl(nom, usage) = { let c = BO.classes.at(nom); ([*#nom*], usage, [#n(c.fm, d: 0)], [#n(c.fv, d: 1)], [#n(c.fc90, d: 1)], [#n(c.E, d: 0)], [#n(c.rho, d: 0)]) }
#tableau(colonnes: (auto, 1.3fr, auto, auto, auto, auto, auto),
  entete: ([Classe], [Pour], [$f_"m,k"$ (MPa)], [$f_"v,k"$ (MPa)], [$f_"c,90,k"$ (MPa)], [$E_"mean"$ (MPa)], [$rho_"mean"$ (kg/m³)]),
  ..cl("C18", [résineux, par prudence]),
  ..cl("C24", [résineux courant du commerce]),
  ..cl("D24", [feuillu, chêne ordinaire]),
)

Valeurs de l'EN 338, lues dans des documents qui la citent : C18 et C24 dans un guide du Codifab @codifab-charpente, D24 dans un cours de l'université de Poznań @poznan-bois.

== Calculer une poutre ou une solive <ch-bois-methode>

#nature("methode")

La poutre porte une bande de largeur $e$, l'entraxe. Sa charge par mètre est $p_"Ed" = 1,35 g + 1,5 q$, poids de la pièce compris.

#fiche[Résistance de calcul du bois] <f-bois-resistance>

#formule($f_d$, $k_"mod" f_k / gamma_M$, donne: $"résistance de calcul (EN 1995-1-1, 2.4.1)"$, avec: $gamma_M = 1,3 "pour le bois massif"$, lab: "eq-bois-fd", ou: (($f_k$, [résistance de la classe, en flexion, au cisaillement ou en écrasement], [MPa]), ($k_"mod"$, [effet de la durée de la charge et de l'humidité (tableau 3.1)], none),))

#tableau(colonnes: (1.5fr, 1fr, 1fr, 1fr),
  entete: ([Durée de la charge la plus brève], [Local chauffé], [Sous abri, dehors], [Dehors]),
  [Permanente : poids seul], [0,60], [0,60], [0,50],
  [Longue : stockage], [0,70], [0,70], [0,55],
  [Moyenne : habitation, bureaux], [0,80], [0,80], [0,65],
  [Fluage $k_"def"$ (tableau 3.2)], [0,60], [0,80], [2,00],
)

Le poids seul se vérifie aussi, avec son propre $k_"mod"$ : il est plus léger, mais le bois lui résiste moins bien.

#fiche[Flexion et cisaillement] <f-bois-flexion>

#formule($sigma_m$, $(6 M_"Ed") / (b h^2) <= k_h f_"m,d"$, donne: $"contrainte de flexion (6.1.6)"$, avec: $M_"Ed" = p_"Ed" L^2 slash 8 ; k_h = min((150 slash h)^(0,2) ; 1,3) "si" h < 150 "mm, sinon" 1$, lab: "eq-bois-m")

#formule($tau$, $(3 V_"Ed") / (2 k_"cr" b h) <= f_"v,d"$, donne: $"cisaillement près des appuis (6.1.7)"$, avec: $V_"Ed" = p_"Ed" L slash 2 ; k_"cr" = 0,67 ", pour les fentes de séchage"$, lab: "eq-bois-v")

#fiche[Appui sur le mur] <f-bois-appui>

#formule($sigma_(c,90)$, $V_"Ed" / (b (l_a + 30 "mm")) <= f_"c,90,d"$, donne: $"écrasement en travers des fibres (6.1.5)"$, avec: $"30 mm au plus, et au plus" l_a$, lab: "eq-bois-c", ou: (($l_a$, [longueur d'appui dans le mur], [mm]),))

L'Eurocode permet dans certains cas de majorer cette résistance. Ni ce guide ni le site ne le font.

#fiche[Flèche après des années] <f-bois-fleche>

#formule($w_"fin"$, $w_G (1 + k_"def") + w_Q (1 + psi_2 k_"def")$, donne: $"flèche finale (2.2.3 (5))"$, avec: $w = 5 p L^4 slash (384 E_"mean" I)$, lab: "eq-bois-w", ou: (($w_G, w_Q$, [flèches au premier jour, sous le poids puis sous l'usage], [mm]), ($psi_2$, [part de l'usage présente en permanence : 0,3 en habitation], none),))

La limite se choisit avec le maître d'ouvrage. L'Eurocode propose $L slash 150$ à $L slash 300$ (tableau 7.2) ; ce guide et le site prennent $L slash 250$.

#en-30-secondes[Un résineux ordinaire, dans un local chauffé, admet environ 15 MPa en flexion : $b h^2 slash 6$ en cm³, multiplié par 0,015, donne le moment admis en kN·m. Pour une poutre de 20 × 22 cm : 1 613 cm³, soit 24 kN·m.]

== Exemple : une poutre de logement <ch-bois-exemple>

#nature("reference")

#donnees(
  ([Section], [#n(b.b * 100, d: 0) × #n(b.h * 100, d: 0) cm], [relevée]),
  ([Portée $L$, entraxe $e$], [#u(b.L, "m") ; #u(b.e, "m")], [relevés]),
  ([Appui dans le mur $l_a$], [#u(b.la * 100, "cm", d: 0)], [relevé]),
  ([Bois], [#b.classe, local chauffé], [supposé ; à confirmer par un classement]),
  ([Permanent $g$, usage $q$], [#u(b.g, "kN/m²", d: 1) ; #u(b.q, "kN/m²", d: 1)], [$g$ : plancher et cloisons, choisi pour l'exemple ; $q$ : logement, EN 1991-1-1, tableau 6.2]),
)

#calcul-developpe($M_"Ed"$, $p_"Ed" L^2 / 8$, $(#n(x.pEd) times #n(b.L)^2) / 8$, $#u(x.MEd, "kN·m", d: 1)$)
#calcul-developpe($sigma_m$, $(6 M_"Ed") / (b h^2)$, $(6 times #n(x.MEd, d: 1) times 10^(-3)) / (#n(b.b) times #n(b.h)^2)$, $#u(x.sig, "MPa", d: 1)$)
#calcul-developpe($f_"m,d"$, $k_"mod" f_"m,k" / gamma_M$, $#n(x.km) times #n(x.fm, d: 0) / #n(BO.gm, d: 1)$, $#u(x.fmd, "MPa", d: 1)$)
#calcul-developpe($w_"fin"$, $w_G (1 + k_"def") + w_Q (1 + psi_2 k_"def")$, $#n(x.wg, d: 1) times #n(1 + x.kd, d: 1) + #n(x.wq, d: 1) times #n(1 + BO.psi2 * x.kd)$, $#u(x.w, "mm", d: 1)$)

#verdict([Flexion], x.taux.flexion)
#verdict([Cisaillement], x.taux.tranchant)
#verdict([Appui], x.taux.appui)
#verdict([Flèche finale, limite #u(x.wlim, "mm", d: 0)], x.taux.fleche)

*La poutre est trop faible et beaucoup trop souple.* Son poids et celui du plancher donneraient déjà #u(x.wg * (1 + x.kd), "mm", d: 0) de flèche après des années, plus que la limite : aucune charge d'usage ne respecte le critère de flèche. Le poids seul, avec son $k_"mod"$ de 0,60, donne un taux de #n(x.seul) en flexion. Usage compris, et sans regarder la flèche, elle admettrait #u(BO.q_flexion, "kN/m²", d: 1).

*Ce que change chaque mesure.* Même poutre, une seule donnée modifiée à la fois :

#let li(nom, k) = { let r = V.at(k); (nom, [#taux(r.taux.flexion)], [#taux(r.taux.tranchant)], [#taux(r.taux.appui)], [#n(r.w, d: 0)], [#taux(r.taux.fleche)]) }
#tableau(colonnes: (2fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Cas], [Flexion], [Cisaillement], [Appui], [Flèche finale (mm)], [Flèche, taux]),
  ..li([Poutre relevée], "releve"),
  ..li([Bois C18 au lieu de C24], "c18"),
  ..li([1 cm de bois abîmé sur chaque face], "abime"),
  ..li([Portée ramenée à 4 m], "portee"),
  ..li([Entraxe divisé par deux], "entraxe"),
)

Une poutre neuve de même largeur et de même portée devrait avoir #u(BO.h_utile * 100, "cm", d: 0) de haut.

#attention[Un centimètre perdu sur chaque face augmente la flèche de #n((V.abime.w / x.w - 1) * 100, d: 0)~%. Sonder le bois avant de calculer.]

=== Et s'il tient depuis un siècle ?

#texte("ch-bois-ancien")

#norme[L'annexe nationale de la XP CEN/TS 17440 (octobre 2023, 6.3 (2)), citée par ce même guide @codifab-diagnostic[p. 20], admet les règles de l'époque de construction quand les matériaux ou les dispositions sortent du domaine des Eurocodes. Trois conditions : les parties en sont convenues ; la structure ne montre pas de signe important de détérioration ; un calcul en contraintes admissibles est complété par une vérification aux états limites ultimes. La norme elle-même n'a pas été lue.]

== Renforcer <ch-bois-renforts>

#nature("renfort")

#texte("ch-bois-renforts")

=== Réserves

#tableau(colonnes: (auto, 1fr),
  entete: ([Sujet], [Ce qui n'est pas vérifié ici]),
  [Vibrations], [Dans un logement, elles demandent souvent une section plus forte que la flèche. À vérifier à part (EN 1995-1-1, 7.3).],
  [Entailles et assemblages], [Une entaille à l'appui peut fendre la pièce ; les tenons et mortaises enlèvent du bois au plus mauvais endroit.],
  [Déversement], [Les solives ou les planches sont supposées tenir le haut de la poutre.],
  [Mur sous l'appui], [La charge arrive sur quelques centimètres : voir la page Mur du site.],
  [Incendie], [Non traité.],
  [Annexe nationale], [L'EN 1995-1-1 a été lue en anglais @ec5, avec ses valeurs conseillées. Son annexe française n'a pas été lue.],
)
