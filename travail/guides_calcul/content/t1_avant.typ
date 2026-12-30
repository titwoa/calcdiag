#import "communs.typ": *
#let texte = lire-textes(read("../textes/t1_avant.md"))

#nouveau-chapitre()

= Avant de partir <t-avant>

#vous-etes-ici(<t-avant>)

== Une question, six guides <t-deux>

#texte("t-deux")

#la-collection()

#texte("t-deux-2")

== Quatre temps <t-temps>

#nature("methode")

#figure(kind: image, supplement: [Fig.], caption: [Le parcours, le même pour les trois planchers. On ne revient sur place que si une mesure peut changer la réponse.],
  cadre-croquis(100%, align(center, text(size: 8.5pt, diagram(
    spacing: (1.5em, 1.6em), node-stroke: 0.7pt + luma(90), node-corner-radius: 4pt, node-inset: 6pt,
    node((0, 0), [*1 · Regarder*\ quel plancher ?], fill: rgb("#eef6f4")), edge("-|>"),
    node((1, 0), [*2 · Mesurer*\ dimensions, aciers,\ béton, sol], fill: rgb("#eef6f4")), edge("-|>"),
    node((2, 0), [*3 · Calculer*\ à la main, puis\ au classeur], fill: rgb("#eef6f4")), edge("-|>"),
    node((3, 0), [*4 · Décider*\ passe, ne passe pas,\ à confirmer], fill: theme.accent.lighten(70%)),
    edge((3, 0), (3, 0.9), (1, 0.9), (1, 0), "--|>", [un doute peut changer la réponse], label-side: center),
  )))))

== Quel plancher ? <t-arbre>

#nature("methode")

#figure(kind: image, supplement: [Fig.], caption: [Arbre de décision : du plancher existant au verdict, et aux renforts.],
  cadre-croquis(100%, align(center, text(size: 8pt, diagram(
    spacing: (0.7em, 1.5em),
    node-stroke: 0.7pt + luma(90),
    node-corner-radius: 4pt,
    node-inset: 5pt,
    node((1, 0), [Une charge à poser sur un plancher existant :\ machine sur pieds, stockage], fill: luma(240)),
    edge("-|>"),
    node((1, 1), [Le plancher\ repose-t-il\ sur le sol ?], shape: "diamond", fill: rgb("#f4f0fa")),
    edge((1, 1), (0, 2), "-|>", [oui], label-side: right),
    edge((1, 1), (2, 2), "-|>", [non], label-side: left),
    node((0, 2), [*Dallage*\ #ailleurs("t-dallage")[guide Sol]], fill: rgb("#eef6f4")),
    node((2, 2), [Poutrelles et entrevous\ au sondage en sous-face ?], shape: "diamond", fill: rgb("#f4f0fa")),
    edge((2, 2), (1.6, 3), "-|>", [oui], label-side: right),
    edge((2, 2), (2.6, 3), "-|>", [non], label-side: left),
    node((1.6, 3), [*Poutrelles-hourdis*\ #ailleurs("t-poutrelles")[guide Béton]], fill: rgb("#eef6f4")),
    node((2.6, 3), [*Dalle sur poutres*\ #ailleurs("t-dalle")[guide Béton]], fill: rgb("#eef6f4")),
    edge((0, 2), (0, 3), "-|>"),
    node((0, 3), [Carottes + pénétromètre ;\ plan des joints et des arrêts], fill: white),
    edge((1.6, 3), (1.6, 4), "-|>"),
    node((1.6, 4), [Fabricant, poutrelle ;\ lire le DTA], fill: white),
    edge((2.6, 3), (2.6, 4), "-|>"),
    node((2.6, 4), [Armatures, béton,\ portées], fill: white),
    edge((0, 3), (1, 5), "-|>"),
    edge((1.6, 4), (1, 5), "-|>"),
    edge((2.6, 4), (1, 5), "-|>"),
    node((1, 5), [Taux de travail\ ≤ 1 ?], shape: "diamond", fill: rgb("#f4f0fa")),
    edge((1, 5), (0, 6), "-|>", [oui], label-side: right),
    edge((1, 5), (2, 6), "-|>", [non], label-side: left),
    node((0, 6), [Accord, avec ses conditions :\ position, joints, gerbage], fill: rgb("#e7f3ec")),
    node((2, 6), [Renforts, puis\ nouveau calcul], fill: rgb("#fbeeee")),
    edge((2, 6), (1, 5), "--|>", bend: 40deg),
  )))))

#attention[*Aucun des trois ?* Plancher en bois : guide Bois. Voûte en maçonnerie : guide Maçonnerie. Dalle alvéolaire, prédalle, bac acier, dallage armé ou de fibres : aucun guide ne s'applique. S'arrêter là, et demander un bureau d'études (section #numero-de(<ch-objet>)).]

== Quatre oublis qui changent la réponse <t-oublis>

#nature("methode")

#tableau(colonnes: (auto, 1.6fr, auto), entete: ([Question à poser], [Pourquoi], [Détail]),
  [*Quel chariot apporte la charge ?*], [une roue de petit chariot (15 kN levés) pèse #u(CP.chariots.at(1).roue, "kN", d: 0) à l'arrêt, autant qu'un pied de la presse ; en roulant, davantage], [#numero-de(<ch-comp-chariots>)],
  [*Les pieds portent-ils pareil ?*], [un châssis raide sur un sol imparfait peut tenir sur deux pieds : chacun porte alors le double], [#numero-de(<ch-comp-pieds>)],
  [*La machine bouge-t-elle ?*], [ces calculs la supposent immobile : demander ses efforts au constructeur], [#numero-de(<ch-comp-pieds>)],
  [*Que reste-t-il autour ?*], [un plancher vide et un plancher plein n'ont pas la même marge], [#numero-de(<ch-db-projete>)],
)

#texte("t-oublis")

== Lire un verdict <t-verdict>

#nature("comprendre")

#en-une-phrase[Le *taux de travail* est l'effort appliqué divisé par la résistance : au-dessus de 1, le plancher ne passe pas.]

#texte("t-verdict")

#let ex = ("A1", "B1", "B7", "C4").map(i => DO.verifs.find(r => r.id == i))
#fourchettes(ex)

#lire-barre

#let juste = DO.verifs.find(r => r.id == "B7")
*Un taux à peine au-dessus de 1*, troisième barre : #n(juste.t) dépasse la limite, donc la réponse est non pour l'instant. Mais la barre va de #n(juste.bas) à #n(juste.haut) : le vrai taux peut être sous 1. Le doute qui pèse le plus est « #juste.decisif.nom » ; à lui seul, il fait aller le taux de #n(juste.decisif.bas) à #n(juste.decisif.haut). La mesure à faire : #juste.decisif.mesure.

#tableau(colonnes: (auto, 1fr, 1fr),
  entete: ([Verdict], [Ce que montre la barre], [Que faire]),
  [#text(fill: COUL.passe, weight: "bold")[passe]], [toute la barre et son trait fin sont à gauche de la limite], [accorder, avec les conditions écrites],
  [#text(fill: COUL.passe, weight: "bold")[passe, sauf si tout est défavorable]], [la barre est à gauche, mais son trait fin dépasse la limite], [accorder après une mesure du doute le plus fort, avec les conditions écrites],
  [#text(fill: COUL.doute, weight: "bold")[à confirmer]], [la barre traverse la limite, le point est à gauche], [faire la mesure indiquée avant d'accorder],
  [#text(fill: COUL.doute, weight: "bold")[refusé, à moins de mieux mesurer]], [la barre traverse la limite, le point est à droite], [refuser ; la mesure indiquée peut faire changer d'avis],
  [#text(fill: COUL.refus, weight: "bold")[ne passe pas]], [toute la barre est à droite], [renforcer ou déplacer : mesurer davantage n'y changera rien],
)

#texte("t-verdict-2")

== Le bâtiment d'exemple <t-exemple>

#nature("fil-rouge")

L'atelier de la Combe est imaginaire. Il a les trois planchers sous un même toit. On veut y poser une *presse* de #u(D.machine.poids, "kN", d: 0) (quatre pieds de #u(D.machine.Q, "kN", d: 0)) et un *îlot de big-bags* de #u(D.stockage.q, "kN/m²", d: 1) sur #u(D.stockage.ilot.at(0), "m", d: 2) × #u(D.stockage.ilot.at(1), "m", d: 2).

#vue3d("ecorche", [L'atelier, toitures et façade sud retirées : à gauche la presse, au fond la mezzanine, à droite l'îlot puis les bureaux.], largeur: 74%)

#block(sticky: true)[La réponse, pour six vérifications :]

#fourchettes(("A1", "A4", "B3", "B7", "C4", "C7").map(i => DO.verifs.find(r => r.id == i)))

#texte("t-exemple")

#attention[Les formules du dallage viennent de l'édition de 2005 du DTU 13.3, et une partie des articles d'Eurocode n'a pas été relue sur le texte français : voir les avertissements (#numero-de(<ch-avertissements>)) avant tout usage contractuel.]

#texte("t-exemple-2")

#suite(<t-visite>)[on sait lire une réponse ; reste à aller mesurer.]
