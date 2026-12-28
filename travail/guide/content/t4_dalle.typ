#import "communs.typ": *
#let texte = lire-textes(read("../textes/t4_dalle.md"))

#nouveau-chapitre()

= Dalle sur poutres : la presse et l'îlot à l'étage <t-dalle>

#let B = D.B
#let M = D.machine
#let b = B.donnees
#let car = INV.carottes
#let V = DO.verifs.filter(r => r.zone == "B")

#vous-etes-ici(<t-dalle>)

#en-une-phrase[La dalle porte jusqu'aux poutres, les poutres jusqu'aux poteaux : vérifier l'une et oublier l'autre est l'erreur la plus fréquente.]

== Regarder <t-db-regarder>

#nature("comprendre")

#croquis("b_coupe", [La mezzanine en coupe : dalle de 16 cm, poutres tous les 3,00 m.])

#croquis("b_mecanisme", [La poutre et la dalle travaillent ensemble, en té : le haut est comprimé, les aciers du bas sont tendus.], largeur: 88%)

#texte("t-db-regarder")

== Mesurer <t-db-mesurer>

#nature("methode")

#texte("t-db-mesurer")

#croquis("i_plan_dalle", [Plan d'investigation de la mezzanine, vue de dessus ; poutres en tiretés.], largeur: 82%)

#texte("t-db-mesurer-2")

#let o = DO.origine
#donnees(
  [Portée et entraxe des poutres], [#u(b.Lp, "m") ; #u(b.entraxe, "m")], [mètre laser],
  [Aciers de la dalle], [#b.desc_dalle], [#o.at("B.As_d")],
  [Aciers de la poutre], [#b.desc_poutre, à #u(b.d_poutre * 100, "cm", d: 1) du dessus], [#o.at("B.As_p"), B-D2],
  [Cadres], [#b.desc_cadres], [#o.at("B.Asw"), B-D4],
  [Béton], [C#n(b.fck, d: 0)], [#o.at("B.fck")],
  [Nuance de l'acier], [#u(b.fyk, "MPa", d: 0), *non prouvée*], [#o.at("B.fyk")],
)

== Calculer à la main <t-db-calculer>

#nature("methode")

Prenons la poutre sous la presse : elle en porte la moitié, soit deux charges de #u(M.Q, "kN", d: 0).

*1. Ce qu'elle porte déjà* : son poids et celui de la dalle, $g$ = #u(B.g_poutre, "kN/m", d: 1).

*2. Le moment appliqué*, charges majorées ($1,35$ pour le poids, $1,5$ pour la presse) ; $a$ est la distance de l'appui au premier pied :

#let am = (b.Lp - M.entraxe_long) / 2
#calcul-developpe($M_"Ed"$, $1,35 (g L^2) / 8 + 1,5 Q a$, $1,35 times (#n(B.g_poutre, d: 1) times #n(b.Lp, d: 1)^2) / 8 + 1,5 times #n(M.Q, d: 0) times #n(am, d: 1)$, $#u(B.machine_poutre.MEd, "kN·m", d: 0)$)

*3. Le moment résistant*, en trente secondes : la section d'acier, sa résistance $f_"yd" = f_"yk" slash 1,15$, et un bras de levier de $0,9 d$ :

#let est = 0.9 * b.d_poutre * b.As_poutre * b.fyk / 1.15 * 1000
#calcul-developpe($M_"Rd"$, $0,9 d A_s f_"yd"$, $0,9 times #n(b.d_poutre, d: 3) times #n(b.As_poutre * 1e4, d: 2) times 10^(-4) times #n(b.fyk / 1.15 * 1000, d: 0)$, $#u(est, "kN·m", d: 0)$)

#verdict([estimation à la main, poutre sous la presse], B.machine_poutre.MEd / est)

Le classeur, plus précis, trouve #u(B.poutre.flex.MRd, "kN·m", d: 0) et un taux de #taux(B.machine_poutre.taux) (démonstration : fiche #numero-de(<f-mrd>), formule #formule-de(<eq-mrd>)). *Un écart de plus de 15~% entre la main et le classeur signale une erreur de saisie.*

#texte("t-db-calculer")

== Décider <t-db-decider>

#nature("fil-rouge")

#fourchettes(V)

#a-mesurer(V)

#texte("t-db-decider")

Ces taux supposent le plancher *vidé autour* de la presse ou de l'îlot. Avec le stockage actuel autour, la poutre atteint #taux(MZ.poutre.presse_autour.taux) sous la presse.

#croquis("m_mezzanine", [Où poser la presse : en rose, les positions refusées.], largeur: 88%)

*Trois rappels.*

- Aucun chariot élévateur ici : le plus petit, chargé de 10 kN, met déjà la poutre à #taux(CP.chariots.at(0).poutre_charge) avec le stockage actuel (section #numero-de(<ch-comp-chariots>)).
- Si la presse boite sur deux pieds, la dalle passe à #taux(CP.pieds.diagonale.dalle) : régler et contrôler chaque pied (section #numero-de(<ch-comp-pieds>)).
- L'EN 1991-1-1 recommande au moins 7,5 kN/m² pour un local de stockage neuf ; ce plancher en admet #u(B.q_adm, "kN/m²", d: 1). *Afficher la charge admise.*

== Si ça ne passe pas <t-db-renforcer>

#nature("renfort")

#let K = MZ.criteres
#tableau(colonnes: (1.7fr, auto, auto, 1.4fr),
  entete: ([Solution], [Dalle], [Poutre], [Remarque]),
  [*Presse sur un châssis, de poutre à poutre*], [#taux(K.P2.dalle.taux)], [#taux(K.P2.taux_poutre)], [1,0 kN/m² au plus autour],
  [Îlot réduit à un niveau], [#taux(B.renfort.un_niveau.taux_dalle)], [#taux(B.renfort.un_niveau.taux_poutre)], [plancher vide autour],
  [*Îlot à cheval sur une poutre, avec deux étais*], [#taux(MZ.dalle.ilot_axe.taux)], [#taux(MZ.etai.retenu.taux)], [jamais un seul étai à mi-portée],
)

#croquis("b_etai", [Deux étais, chacun sur son massif, protégés par un arceau ; le passage reste libre entre eux.], largeur: 74%)

#texte("t-db-renforcer")

== À emporter <t-db-fiche>

#reflexe([Dalle en béton armé sur poutres],
  [- Épaisseur de dalle, section et entraxe des poutres, portées entre nus.
   - Armatures : plans d'exécution, ou scanner et une découverte par famille (Ø au pied à coulisse).
   - Nuance : 400 avant 1985 environ, 500 ensuite ; sans date, essai de traction.
   - Béton : 8 carottes Ø 80, 80 à 160 mm de long, entre les aciers.
   - Chape et revêtements (charge permanente).],
  [+ Dalle (bande de 1 m) : $M_"Rd"$ (#formule-de(<eq-mrd>)), $V_"Rd,c"$ (#formule-de(<eq-vrdc>)).
   + Poutre en té : $b_"eff"$, $M_"Rd"$, $V_"Rd"$ avec cadres.
   + $q_"adm"$ : la plus petite des valeurs dalle et poutre.
   + Charge concentrée : largeur $b_"em"$ (#formule-de(<eq-bem>)), aciers de répartition (#formule-de(<eq-db-met>)), poinçonnement.
   + Trois états : présent, projeté (avec le stockage qui reste), renforcé.
   + Trois critères, dalle et poutre : flexion, tranchant, flèche (#formule-de(<eq-db-courbure>), #formule-de(<eq-db-retrait>), #formule-de(<eq-db-ajout>)) ; puis fissures (#formule-de(<eq-db-wk>)).
   + Descendre : poteau (#formule-de(<eq-db-pot-m>)), semelle, sol ; sinon renforts.],
  [- $q_"adm"$ ≈ #u(B.q_adm, "kN/m²", d: 1), fixé par la poutre ; la dalle seule admet #u(B.dalle.q_adm_M, "kN/m²", d: 0).
   - Charge isolée ≈ #u(B.conc.Q_adm, "kN", d: 0) au milieu de la dalle.],
  [- Oublier la poutre : la dalle passe souvent, pas elle.
   - Vérifier la machine seule et oublier le stockage autour.
   - S'arrêter à la résistance : la dalle peut tenir et fléchir trop.
   - Croire qu'un étai ne s'enfonce pas, ou n'en mettre qu'un.
   - Compter les barres à mi-portée et oublier l'appui.
   - S'arrêter à la poutre, ou ne vérifier que le poteau le plus chargé.
   - Compter toute la largeur de dalle pour une charge concentrée.
   - Supposer la continuité sans avoir vu les chapeaux.])

#suite(<t-poutrelles>)[le plancher qui a le moins de réserve.]
