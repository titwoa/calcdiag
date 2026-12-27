#import "communs.typ": *
#let texte = lire-textes(read("../textes/10_comparaison.md"))

#nouveau-chapitre()

= Trois planchers comparés <p-comparaison>

#vous-etes-ici(<p-comparaison>)

#let A = D.A
#let B = D.B
#let C = D.C

== Trois façons de porter une charge <ch-comp-fonctionnement>

#nature("comprendre")

#en-une-phrase[Un dallage s'appuie partout sur le sol et ne craint que ses bords ; une dalle sur poutres porte par flexion d'un appui à l'autre et a des réserves ; un plancher à poutrelles est un produit calculé au plus juste pour un usage précis, et n'a presque pas de marge.]

#texte("ch-comp-fonctionnement")

#croquis("a_plan_calepinage", [Atelier de la Combe, zone A : panneaux de dallage de 5 m, joints sciés (tiretés) et arrêts de coulage (traits forts) ; positions étudiées de la presse (M1 au centre d'un panneau, M2' dans un angle de joints sciés, M2 dans un angle d'arrêts de coulage, M3 le long d'un arrêt) et de l'îlot de big-bags.])

== Ce que portent les trois planchers de l'atelier <ch-comp-chiffres>

#nature("fil-rouge")

#texte("ch-comp-chiffres")

#let pire-machine-A = calc.max(..A.m2.values().map(r => r.taux))
#tableau(colonnes: (1.1fr, 1fr, 1fr, 1.2fr),
  entete: ([Grandeur], [A : dallage], [B : dalle sur poutres], [C : poutrelles-hourdis]),
  [Épaisseur totale], [#u(A.H * 100, "cm", d: 1)], [#u(B.donnees.h * 100, "cm", d: 0) (poutres #u(B.donnees.hp * 100, "cm", d: 0))], [#u(C.catalogue.Ht * 100, "cm", d: 0) (16 + 4)],
  [Charge répartie admissible (sur tout le plancher)], [#u(A.adm.q_adm, "kN/m²", d: 1)], [#u(B.q_adm, "kN/m²", d: 1) (poutre)], [#u(C.q_adm, "kN/m²", d: 1)],
  [Charge isolée admissible, en partie courante], [#u(A.adm.Q_centre, "kN", d: 1) (DTU) ; #u(A.adm.Q_centre / CP.pic, "kN", d: 0) sous une platine de 20 cm (éléments finis)], [#u(B.conc.Q_adm, "kN", d: 1)], [#u(C.Q_adm, "kN", d: 1) (sur une poutrelle) ; #u(C.table.Q_adm, "kN", d: 1) (entre deux)],
  [Charge isolée admissible, angle de joints sciés conjugués], [#u(A.adm.angles.at("3 angles"), "kN", d: 1)], [sans objet], [sans objet],
  [Charge isolée admissible, angle d'arrêts de coulage], [#u(A.adm.angles.aucun, "kN", d: 1)], [sans objet], [sans objet],
  [Taux de travail : presse, meilleure position], [#taux(A.m1.taux) (centre)], [#taux(calc.max(B.machine_dalle.taux_max, B.machine_poutre.taux))], [#taux(C.machine.taux)],
  [Taux de travail : presse, pire position], [#taux(pire-machine-A) (angle d'arrêts)], [—], [#taux(C.machine_table.taux) (pied sur la table)],
  [Taux de travail : îlot de big-bags (2 niveaux)], [#taux(A.stock.taux)], [#taux(calc.max(B.stock_dalle.taux, B.stock_poutre.taux))], [#taux(C.stock.taux)],
)

Trois enseignements :

+ Le *dallage* est, de loin, le plancher le plus capable en charge répartie (#u(A.adm.q_adm, "kN/m²", d: 0) admissibles, contre #u(B.q_adm, "kN/m²", d: 0) et #u(C.q_adm, "kN/m²", d: 1)), parce que le sol est sous la charge. Mais sa capacité en charge isolée tombe de #u(A.adm.Q_centre, "kN", d: 0) au centre d'un panneau à #u(A.adm.angles.aucun, "kN", d: 0) dans un angle d'arrêts de coulage, soit un rapport de #n(A.adm.Q_centre / A.adm.angles.aucun, d: 1) : la position de la charge par rapport aux joints compte plus que l'épaisseur du dallage.
+ La *dalle sur poutres* résiste à la presse si l'on dégage le stockage actuel autour d'elle, mais elle fléchit trop au milieu d'un panneau : il faut poser la machine sur un châssis de poutre à poutre (sections #numero-de(<ch-db-projete>) et #numero-de(<ch-db-renforts>)). Elle ne porte pas deux niveaux de big-bags ; c'est la poutre qui limite la charge répartie, la dalle seule admettant #u(B.dalle.q_adm_M, "kN/m²", d: 1). Un niveau de big-bags passe (partie #numero-de(<p-dalle>)).
+ Le *plancher à poutrelles* ne porte ni la presse (taux #n(C.machine.taux, d: 1)) ni l'îlot (taux #n(C.stock.taux, d: 1)). Sa charge admissible de #u(C.q_adm, "kN/m²", d: 1) est celle d'un plancher de logement ou de bureau : il a été conçu pour cela et n'a pas de réserve. Le contourner par des profilés de mur à mur reporte la presse sur les murs et leurs semelles (section #numero-de(<ch-pp-murs>)). Le doute exprimé au départ est confirmé par le calcul.

== Avantages et inconvénients <ch-comp-avantages>

#nature("comprendre")

#tableau(colonnes: (0.75fr, 1fr, 1fr, 1fr),
  entete: ([Critère], [A : dallage sur terre-plein], [B : dalle BA sur poutres], [C : poutrelles-hourdis]),
  [Capacité en charge répartie], [Très grande, limitée surtout par le sol (tassements) ; indépendante de l'épaisseur en partie courante (DTU 13.3, C.4.1.6, note).], [Moyenne à grande ; se lit sur les armatures ; les poutres limitent souvent.], [Faible : calée sur l'usage d'origine (habitation, bureaux).],
  [Capacité en charge concentrée], [Bonne au centre des panneaux, faible aux bords, très faible aux angles et le long des arrêts de coulage.], [Bonne : la charge se diffuse dans la dalle ; poinçonnement à vérifier.], [Très faible : dalle de compression mince, poutrelles indépendantes ; répartiteur indispensable.],
  [Marge pour une surcharge], [Large si les charges évitent les joints ; nulle dans les angles non conjugués.], [Réelle : continuité, redistribution, ductilité.], [Presque nulle : produit optimisé, poutrelle la plus légère qui passe.],
  [Comportement à la rupture], [Fissuration de flexion, tassement, épaufrures et « pianotage » des joints ; rarement dangereux pour les personnes, coûteux pour l'exploitation.], [Ductile si les aciers plastifient : grandes flèches avant rupture.], [Moins prévisible : poinçonnement de la table, rupture d'une poutrelle seule.],
  [Données nécessaires au contre-calcul], [Épaisseur et béton (carottes), sol couche par couche (pénétromètre et essai de référence), plan des joints et des arrêts de coulage.], [Armatures (plans d'exécution, détecteur, sondages), béton (carottes), portées.], [Identification du système (marquage, archives, sondage) et document technique du fabricant de l'époque.],
  [Facilité de renfort], [Bonne : goujonnage des joints, déplacement des charges, massif indépendant.], [Bonne : renforts collés, profilés, répartiteurs, appuis intermédiaires.], [Difficile : structure secondaire en acier, répartiteurs larges, ou reprise de la charge jusqu'au sol.],
)

#en-clair[Ce qui fait le coût de réalisation, à surface égale : pour le dallage, le terrassement, la couche de forme et son compactage, le béton et le traitement de surface ; pour la dalle sur poutres, le coffrage et l'étaiement, les armatures et le béton coulé en place, plus la structure porteuse (poteaux, fondations) ; pour le plancher à poutrelles, des éléments préfabriqués posés sans coffrage, avec peu d'étais et un béton limité à la dalle de compression. Ce guide ne donne pas de prix : une comparaison chiffrée demande des sources de prix datées (bordereaux, bases de prix, retours d'appels d'offres), qui n'ont pas été réunies pour cette version. #a-verifier]

== Les renforts, famille par famille <ch-comp-renforts>

#nature("renfort")

#tableau(colonnes: (auto, 1.3fr, 1fr),
  entete: ([Plancher], [Renfort], [Effet sur le calcul]),
  [A], [Éloigner les charges des joints, au-delà de la longueur soulevée $L_"sa"$ ; tourner la machine pour qu'aucun pied ne tombe dans un angle.], [La charge redevient « en partie courante » : moment $Q slash 8$ au lieu de $Q_e slash 2$.],
  [A], [Goujonner après coup les arrêts de coulage (goujons lisses scellés en saignées, DTU 13.3, C.5.2).], [Le joint devient conjugué : coefficient $omega$ de transmission de 0 à 0,15, 0,30 ou 0,50.],
  [A], [Massif de fondation indépendant sous la machine, désolidarisé du dallage.], [La charge ne passe plus par le dallage.],
  [A], [Limiter le gerbage, ou étaler l'îlot.], [La contrainte varie comme la charge répartie.],
  [B], [Répartiteur métallique sous les pieds (longrines).], [Charge plus large, moins de moment par mètre de dalle.],
  [B], [Lamelles ou tissus de fibres de carbone collés en sous-face, ou plats d'acier collés, sous Avis Technique.], [Supplément d'effort de traction : calculé ici, à dimensionner selon l'Avis Technique du procédé.],
  [B], [Appuis intermédiaires sous la poutre : deux étais, jamais un seul.], [Les étais prennent une part des charges ajoutées, selon la souplesse du sol sous eux ; calculé à la section #numero-de(<ch-db-renforts>).],
  [C], [Répartiteur sur un grand nombre de poutrelles.], [Chaque poutrelle ne porte qu'une fraction de la charge.],
  [C], [Poutres métalliques sous le plancher, de mur à mur, au droit des pieds.], [Les poutrelles ne portent plus la machine.],
  [C], [Déplacer l'usage vers un plancher adapté (ici : le dallage).], [Pas de travaux de structure.],
)

#texte("ch-comp-renforts")

== Suivre la charge jusqu'au sol <ch-comp-descente>

#nature("methode")

#en-une-phrase[Une charge ajoutée ne s'arrête pas à l'élément qui la reçoit : on vérifie chaque maillon, dans l'ordre où la charge descend, jusqu'au sol.]

#tableau(colonnes: (1.3fr, 2.4fr),
  entete: ([Charge ajoutée], [Maillons à vérifier, dans l'ordre]),
  [Machine sur le dallage], [dalle → couche de forme → sol (partie #numero-de(<p-dallage>))],
  [Machine ou stockage sur la mezzanine], [dalle → poutre → *poteau → semelle → sol* (section #numero-de(<ch-db-poteaux>))],
  [Charge sur le plancher à poutrelles], [table et entrevous → poutrelle → mur porteur ou poutre → fondation → sol],
  [Panneaux solaires en toiture], [couverture et fixations → pannes → fermes ou portiques → *murs gouttereaux* ou poteaux → fondations → sol],
)

#texte("ch-comp-descente")

=== Exemple : des panneaux solaires sur le toit

#let so = PT.solaire
Une installation posée sur la couverture ajoute de l'ordre de 15 à 20 kg/m² @pv-info ; prenons #u(so.pv, "kN/m²", d: 2). Le bâtiment de l'exemple est fictif : fermes de #u(so.B, "m", d: 0) de portée posées sur deux murs gouttereaux, toiture légère de #u(so.toit, "kN/m²", d: 2), neige de #u(so.neige, "kN/m²", d: 2), murs de #u(so.h, "m", d: 0) de haut pesant #u(so.mur, "kN/m²", d: 1). Chaque mur reprend la moitié de la toiture, soit une bande de #u(so.bande, "m", d: 0).

#tableau(colonnes: (2.4fr, 1fr, 1fr, 1fr),
  entete: ([Maillon (ELU, $1,35 G + 1,5 S$)], [Avant (kN/m)], [Après (kN/m)], [Hausse]),
  ..so.niveaux.map(v => ([#v.nom], [#n(v.avant, d: 1)], [#n(v.apres, d: 1)], [#("+\u{202F}")#n(v.hausse * 100, d: 0)~%])).flatten(),
)

#en-clair[La même charge pèse #n(so.niveaux.at(0).hausse * 100, d: 0)~% de plus pour une charpente légère, et seulement #n(so.niveaux.at(1).hausse * 100, d: 0)~% au pied d'un mur lourd. *Plus l'élément est léger, plus il est sensible* : c'est la charpente qui décide presque toujours, mais il faut descendre la charge pour pouvoir l'écrire.]

#specialiste[À compléter pour un vrai projet : accumulation de neige contre les panneaux, vent (dépression sous les panneaux, soulèvement des fixations et des ancrages de la charpente), pannes en flexion déviée et leur flèche, assemblages des fermes, poussée horizontale en tête de mur, flambement du mur et charge concentrée sous chaque ferme, séisme (masse ajoutée en tête). Les charges de neige et de vent dépendent du lieu : NF EN 1991-1-3 et 1991-1-4 avec leurs annexes nationales, non consultées ici.]

== Le chariot qui apporte la charge <ch-comp-chariots>

#nature("methode")

#en-une-phrase[Un sac posé sur un plancher y est venu par un chariot : l'essieu du chariot charge souvent plus que le sac.]

#texte("ch-comp-chariots")

#tableau(colonnes: (auto, 1fr, 1fr, 1fr, 1fr), entete: ([Classe], [Poids à vide], [Charge levée], [Essieu chargé], [Par roue]),
  ..CP.chariots.map(c => ([#c.nom], [#u(c.vide, "kN", d: 0)], [#u(c.levee, "kN", d: 0)], [#u(c.essieu, "kN", d: 0)], [#u(c.roue, "kN", d: 1)])).flatten())

*On majore, parce que ça roule.* Sur un plancher, l'Eurocode multiplie l'essieu par #n(CP.phi, d: 1) pour des pneumatiques, par 2 pour des bandages pleins. Sur un dallage, le DTU 13.3 (édition de 2005, 6.2.1 et 6.2.2) multiplie par #n(CP.Ct, d: 1) pour un trafic courant de stockage (1,4 s'il est intense) et par #n(CP.dyn_dtu, d: 2) pour l'effet dynamique.

#tableau(colonnes: (2.4fr, 1fr, 1fr, 1fr), entete: ([Taux sous le chariot seul], ..CP.chariots.map(c => [#c.nom])),
  ..(("centre_ef", [Dallage, centre d'un panneau (éléments finis)]), ("bord_scie", [Dallage, une roue au bord d'un joint scié]), ("bord_lisse", [Dallage, au bord d'un arrêt lisse]), ("angle_lisse", [Dallage, dans un angle d'arrêts lisses]), ("dalle", [Mezzanine, dalle]), ("poutre", [Mezzanine, poutre, plancher vide]), ("poutre_charge", [Mezzanine, poutre, stockage actuel autour]), ("poutrelle", [Poutrelles, essieu en travers : une roue par poutrelle]), ("poutrelle_sens", [Poutrelles, essieu dans leur sens : deux roues sur la même])).map(((k, t)) => (t, ..CP.chariots.map(c => [#taux(c.at(k))]))).flatten())

#courbe("chariot_dallage", [Une roue de chariot comparée à un pied de la presse, et à ce que le dallage admet. Majorations comprises, un chariot de classe FL 2 charge plus que la presse ; et il passe partout, y compris sur les joints.], largeur: 92%)

#texte("ch-comp-chariots-2")

#attention[Demander à l'exploitant *quel engin* apporte la charge, son poids à vide, sa charge d'essieu et ses roues : la plaque du constructeur prime sur la classe. Un big-bag de 10 kN et sa palette dépassent déjà la charge levée d'un FL 1.]

#texte("ch-comp-chariots-3")

#specialiste[Roue de 20 × 20 cm (figure 6.1), au ras du joint. Sur les planchers, $1,5 phi.alt Q_k$, essieu à mi-portée ; charge concentrée répartie comme à la partie #numero-de(<p-dalle>). L'essieu se combine avec la charge répartie de stockage (6.3.2.2 (7)). Force horizontale de freinage : 30~% de l'essieu, non vérifiée ici. Le site vérifie aussi l'essieu dans les deux sens et près des appuis, et ajoute la charge ponctuelle de l'usage, $Q_k$ (tableau 6.2), seule et en tout point (6.3.1.2). Le DTU pondère en service, d'où deux majorations différentes : ne pas les cumuler.]

== Quatre pieds, mais pas quatre charges égales <ch-comp-pieds>

#nature("methode")

#en-une-phrase[Une table à quatre pieds boite : sur un sol imparfait, un châssis raide peut ne reposer que sur deux pieds en diagonale.]

#texte("ch-comp-pieds")

#tableau(colonnes: (1.9fr, 1.2fr, 1fr, 1fr, 1fr), entete: ([Répartition], [Pieds (kN)], [Dallage (éléments finis)], [Dalle], [Poutre]),
  ..(("egaux", [Quatre pieds égaux]), ("demi", [Une diagonale chargée trois fois plus que l'autre]), ("diagonale", [Deux pieds en diagonale portent tout])).map(((k, t)) => { let r = CP.pieds.at(k); (t, [#r.pieds.map(q => n(q, d: 0)).join(" · ")], [#taux(r.centre_ef)], [#taux(r.dalle)], [#taux(r.poutre)]) }).flatten())

#texte("ch-comp-pieds-2")

#astuce[*Avant de charger* : régler les pieds, glisser une cale ou un mortier de calage sous chacun, puis mesurer la charge par pied (vérin ou peson).]

*Et si la machine bouge ?* La presse est comptée immobile. En multipliant tout son poids par un même coefficient, la limite est atteinte à #n(CP.dyn.dalle, d: 2) pour la dalle, #n(CP.dyn.centre_ef, d: 2) pour le dallage (éléments finis) et #n(CP.dyn.poutre, d: 2) pour la poutre. La marge de la dalle est donc trop faible pour une machine à chocs : demander au constructeur ses *efforts dynamiques*, pas seulement son poids. La feuille *Complements* du classeur calcule une autre machine, pied par pied, avec sa majoration.
