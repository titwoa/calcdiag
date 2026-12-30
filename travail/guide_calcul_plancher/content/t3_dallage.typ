#import "communs.typ": *
#let texte = lire-textes(read("../textes/t3_dallage.md"))

#nouveau-chapitre()

= Dallage : la presse et l'îlot sur le sol <t-dallage>

#let A = D.A
#let car = INV.carottes
#let V = DO.verifs.filter(r => r.zone == "A")

#vous-etes-ici(<t-dallage>)

#en-une-phrase[Un dallage porte beaucoup au milieu d'un panneau et peu près d'un joint : la question n'est pas « combien ? » mais « où ? ».]

== Regarder <t-dal-regarder>

#nature("comprendre")

#croquis("a_joints", [Trois joints en coupe. Le joint scié transmet la charge au panneau voisin ; l'arrêt de coulage lisse ne transmet rien.], largeur: 58%)

#texte("t-dal-regarder")

#croquis("a_mecanisme", [Le dessus sèche plus que le dessous : le panneau se bombe, ses bords et ses angles se soulèvent.], largeur: 88%)

== Mesurer <t-dal-mesurer>

#nature("methode")

#texte("t-dal-mesurer")

#croquis("i_plan_dallage", [Plan d'investigation d'un dallage de 35 m × 15 m.], largeur: 88%)

- *F1 à F3* : carotte Ø 80, épaisseur, puis pénétromètre dans le trou (fiche #numero-de(<f-carottes>)) ; les pointes du Panda, de 16 à 36 mm de diamètre, y passent. Au moins un point près d'un mur et un au centre.
- *C1 à C7* : carottes Ø 80, avec les trois premières : 10 valeurs pour $f_"ck"$, toutes avec le même $K_1$. Passer à Ø 100 si le plus gros granulat dépasse #u(car.dmax3, "mm", d: 0) (fiche #numero-de(<f-carottes-nombre>)).
- *J1 à J3* : carotte à cheval sur un joint. On y lit la profondeur du trait de scie, la fissure, le treillis ou son absence, une face lisse ou engrenée.
- *S1 à S3* : scanner à cheval sur les joints : goujons (barres lisses, régulières, perpendiculaires au joint) et treillis.
- *R1 à R5* : profils radar croisés, calés sur les carottes : épaisseur continue, vides sous les bords et les angles.
- *P1* : essai de référence du sol naturel, *dehors*, au plus près d'un forage : sondage destructif d'environ 10 m avec un essai pressiométrique par mètre, après DICT (fiches #numero-de(<f-mat-sondage>) et #numero-de(<f-mat-pressiometre>)), et pénétromètre à côté, pour le calage (fiche #numero-de(<f-calage>)). Demander $E_M$ *et* la pression limite $p_l^*$, sans laquelle la portance reste inconnue. Inutile si l'étude de sol d'origine est retrouvée. Pas d'essai à la plaque dans le bâtiment : il demande un camion (fiche #numero-de(<f-mat-plaque>)).
- *P2*, seulement si des fissures restent inexpliquées : sondage carotté à quelques mètres de P1, pour les analyses de sol (argiles gonflantes, sulfates ; fiche #numero-de(<f-mat-sol-labo>)).

#donnees(
  [Épaisseur, au point le plus faible], [#u(A.H * 100, "cm", d: 1)], [A-#A.pire],
  [Béton], [C#n(A.beton.at("fck", default: DO.entrees.at("A.fck").valeur), d: 0)], [#DO.origine.at("A.fck")],
  [Limon, module], [#u(A.forages.find(f => f.nom == A.pire).couches.find(c => c.nom == "limon").Es, "MPa", d: 1)], [A-#A.pire, Panda calé en A-F1],
  [Arrêts de coulage], [lisses], [A-J1, A-J3],
)

== Calculer à la main <t-dal-calculer>

#nature("methode")

*1. Ce que le béton supporte en flexion.*

#calcul-developpe($sigma_"lim"$, $0,21 f_"ck"^(2 slash 3)$, $0,21 times 25^(2 slash 3)$, $#u(A.beton.sigma_lim, "MPa")$)

*2. Un pied au milieu d'un panneau.* Le moment vaut $Q slash 8$, et la contrainte $6 M slash H^2$ :

#calcul-developpe($sigma$, $(6 Q) / (8 H^2)$, $(6 times 0,020) / (8 times #n(A.H, d: 3)^2)$, $#u(6 * 0.020 / 8 / A.H / A.H, "MPa")$)

Les trois autres pieds ajoutent un peu : le taux de la presse atteint #taux(A.m1.taux).

#attention[Cette formule est optimiste sous une petite platine : sur 20 × 20 cm, un calcul plus fin trouve jusqu'à #n(CP.pic, d: 1) fois plus, soit #taux(CP.pieds.egaux.centre_ef) pour la presse. *Doubler le taux trouvé à la main* ; si le résultat dépasse 1, élargir la platine ou demander un calcul aux éléments finis.]

*3. Un stockage loin des joints.* $D_"eq"$, le diamètre sur lequel le dallage étale la charge, vaut ici #u(A.Deq, "m") (calcul : fiche #numero-de(<f-deq>)) :

#calcul-developpe($sigma$, $(6 times 0,035 q D_"eq"^2) / H^2$, $(6 times 0,035 times #n(D.stockage.q / 1000, d: 4) times #n(A.Deq)^2) / #n(A.H, d: 3)^2$, $#u(A.stock.sigma, "MPa")$)

#texte("t-dal-calculer")

#en-30-secondes[Rester à plus de #u(A.s.Lsa, "m", d: 1) de tout joint lisse. À cette distance, une charge est « au milieu ».]

== Décider <t-dal-decider>

#nature("fil-rouge")

#fourchettes(V)

#a-mesurer(V)

#texte("t-dal-decider")

#croquis("m_dallage", [Où poser la presse : au centre d'un panneau, les quatre pieds loin de tout joint.], largeur: 88%)

== Si ça ne passe pas <t-dal-renforcer>

#nature("renfort")

#let ca = ET.A.cas
#tableau(colonnes: (1.6fr, auto, auto, 1.4fr),
  entete: ([Solution], [Taux, presse seule], [Avec #u(ET.A.q, "kN/m²", d: 0) autour], [Remarque]),
  [*Déplacer la presse au centre d'un panneau*], [#taux(ca.m1)], [#taux(ca.m1_hall)], [ne coûte rien : la retenir],
  [Goujonner un arrêt de coulage], [#taux(ca.angles.at("1 angle").seul)], [#taux(ca.angles.at("1 angle").hall)], [ne suffit pas avec du stockage],
  [Goujonner les deux arrêts], [#taux(ca.angles.at("3 angles").seul)], [#taux(ca.angles.at("3 angles").hall)], [si la presse doit rester dans l'angle],
  [Massif indépendant sous la presse], [—], [—], [machine à chocs, ou très lourde],
)

#texte("t-dal-renforcer")

== À emporter <t-dal-fiche>

#reflexe([Dallage sur terre-plein],
  [- Plan des joints : sciés, arrêts de coulage (désaffleur, ligne sans trait de scie), isolement.
   - Conjugaison : goujons ou clavetage visibles aux arrêts ? treillis continu ?
   - Points de reconnaissance (3 au moins, +1 par 2 000 m²) : $H$ et sol ; 8 carottes au moins pour $f_"c28"$.
   - Pénétromètre dans chaque trou : couches et $q_d$.
   - Un essai de référence par couche pour caler $alpha$.],
  [+ Modules : $E_s = alpha q_d$, couche par couche.
   + Forage le plus défavorable : $D_"eq"$ et $K_(D_"eq")$ par itération (#formule-de(<eq-kdeq>), #formule-de(<eq-deq>)).
   + $sigma_"lim" = 0,21 f_"c28"^(2 slash 3)$ ; soulèvements $L_"sa"$, $Q_s$.
   + Charge par charge : centre ($Q slash 8$), bord ou angle selon $omega$.
   + $sigma = 6 M slash H^2 <= sigma_"lim"$ ; sinon renforts.],
  [- $q_"adm"$ ≈ #u(A.adm.q_adm, "kN/m²", d: 0) ; $Q_"adm"$ ≈ #u(A.adm.Q_centre / CP.pic, "kN", d: 0) au centre sur une platine de 20 cm (#u(A.adm.Q_centre, "kN", d: 0) selon la formule du DTU).
   - Angle d'arrêts lisses : #u(A.adm.angles.aucun, "kN", d: 0), à peine un pied de la presse.
   - Roue d'un chariot FL 2, majorée : #u(CP.chariots.at(1).roue_dallage, "kN", d: 0).
   - $L_"sa"$ ≈ #u(A.s.Lsa, "m", d: 2) : au-delà, une charge est « en partie courante ».],
  [- Prendre un arrêt de coulage pour un joint scié.
   - Déduire un module du pénétromètre sans calage.
   - Oublier le chariot, ou un vide sous le dallage.
   - Calculer au centre une machine dont un pied tombe dans un angle.
   - Croire qu'un dallage plus épais compense un sol mou.])

#suite(<t-dalle>)[la même démarche à l'étage, où la charge descend par les poutres.]
