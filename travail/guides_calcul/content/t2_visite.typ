#import "communs.typ": *
#let texte = lire-textes(read("../textes/t2_visite.md"))

#nouveau-chapitre()

= La visite <t-visite>

#vous-etes-ici(<t-visite>)

#en-une-phrase[On détecte sans casser, on ouvre à un ou deux endroits pour régler l'appareil, on trace les aciers, et alors seulement on carotte.]

== La visite, en une demi-journée <f-visite>

#nature("methode")

#texte("f-visite")

== Dans quel ordre mesurer <t-ordre>

#nature("methode")

#croquis("i_detection", [Scanner et radar sur la dalle de la mezzanine, vue en coupe, appareils en sous-face. Dimensions en cm.])

#tableau(colonnes: (auto, 1.2fr, 1.3fr, auto),
  entete: ([], [Geste], [Ce qu'il donne], [Détail]),
  [1], [*Détecter* au scanner ou au radar], [place des aciers, enrobage lu], [#numero-de(<f-detecter>)],
  [2], [*Découvrir* un acier par famille], [diamètre vrai, enrobage vrai : l'appareil est réglé], [#numero-de(<f-etalonner>)],
  [3], [*Tracer* les aciers au sol], [où carotter sans les couper], [#numero-de(<f-implanter>)],
  [4], [*Carotter*, Ø 80, 8 fois si possible], [épaisseur et résistance du béton], [#numero-de(<f-carottes-nombre>)],
  [5], [*Sonder le sol* dans le trou, au Panda], [couches et résistance de pointe], [#numero-de(<f-calage>)],
)

#croquis("i_maille", [Carotte Ø 80 entre les aciers de la mezzanine (HA10 tous les 15 cm, HA8 tous les 25 cm). Dimensions en cm.], largeur: 74%)

#attention[Avant de percer : repérage de l'amiante, réseaux noyés, et accord du propriétaire. Ne jamais couper le fil d'une poutrelle précontrainte.]

== Ce qui mérite d'être bien mesuré <t-priorites>

#nature("comprendre")

#texte("t-priorites")

#let effets(ids) = {
  let l = ()
  for i in ids { let r = DO.verifs.find(q => q.id == i); for e in r.effets.slice(0, calc.min(3, r.effets.len())) { l.push(([#NOM-OBJET.at(r.objet), #r.nom : #r.critere], [#e.nom], [#n(e.bas) à #n(e.haut)])) } }
  l.flatten()
}
#tableau(colonnes: (1.3fr, 1.3fr, auto), entete: ([Vérification], [Doute], [Taux]), ..effets(("A4", "B4", "C1")))

#texte("t-priorites-2")

== Combien de carottes, et qu'en faire <t-carottes>

#nature("methode")

#texte("t-carottes")

#tableau(colonnes: (auto, 1fr), entete: ([Carottes], [Ce que l'on peut en faire]),
  [moins de 3], [rien : aucun calcul],
  [3 à 7], [une idée, hors norme ; admis pour une petite zone (1 à 3 éléments, 10 m² environ) si les valeurs sont proches],
  [8 et plus], [une valeur selon la norme],
)

#texte("t-carottes-2")

== Fiche de relevé à photocopier <f-fiche-releve>

#nature("reference")

#let vide = []
#let trait(l) = box(width: l, stroke: (bottom: 0.5pt + luma(120)), height: 0.9em)
#let case = box(width: 0.75em, height: 0.75em, stroke: 0.6pt + luma(80), baseline: 0.05em)
#block(breakable: false, width: 100%, {
  [Bâtiment : #trait(5cm) #h(1fr) Zone : #trait(3.2cm) #h(1fr) Date : #trait(2.6cm)]
  parbreak()
  [Construction (année) : #trait(2cm) #h(1fr) Plancher : #case dallage #h(0.5em) #case dalle sur poutres #h(0.5em) #case poutrelles]
  parbreak()
  [Appareil : #trait(4cm) #h(1fr) Réglage après étalonnage ($epsilon_r$ ou écart) : #trait(2.6cm)]
  tableau(colonnes: (auto, 1.3fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    entete: ([Rep.], [Élément, face], [Maille ou entraxe], [$c$ lu (mm)], [$c$ mesuré (mm)], [Ø au pied à coulisse], [Lisse ou HA]),
    ..range(5).map(i => ([#v(0.9em)],) + (vide,) * 6).flatten())
  tableau(colonnes: (auto, 1.3fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    entete: ([Carotte], [Position], [Ø (mm)], [Longueur (mm)], [Épaisseur (mm)], [Acier ? (oui, non)], [$f_c$ (MPa)]),
    ..range(5).map(i => ([#v(0.9em)],) + (vide,) * 6).flatten())
  tableau(colonnes: (1fr, 1fr, 1fr), entete: ([Poutrelle : marquage, hauteur, entraxe], [Joints : sciés, arrêts, goujons], [Fissures, flèche, corrosion]),
    [#v(2.2em)], vide, vide)
})

#suite(<t-dallage>)[les mesures sont faites ; premier calcul, le plancher posé sur le sol.]
