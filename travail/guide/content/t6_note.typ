#import "communs.typ": *
#let texte = lire-textes(read("../textes/t6_note.md"))

#nouveau-chapitre()

= Du relevé à la note <t-note>

#vous-etes-ici(<t-note>)

#en-une-phrase[On saisit les mesures une seule fois ; le classeur, les fourchettes et la note de deux pages en sortent.]

== La chaîne <t-chaine>

#nature("methode")

#figure(kind: image, supplement: [Fig.], caption: [Une seule saisie, en jaune. Le reste est produit.],
  cadre-croquis(100%, align(center, text(size: 8.5pt, diagram(
    spacing: (1.7em, 1.4em), node-stroke: 0.7pt + luma(90), node-corner-radius: 4pt, node-inset: 7pt,
    node((0, 0), [*Relevé*\ `Releves_<nom>.xlsx`\ mesures, projet, doutes], fill: rgb("#fff2cc")), edge("-|>"),
    node((1, 0), [*Classeur*\ `Verification_<nom>.xlsx`\ tous les calculs], fill: rgb("#eef6f4")), edge("-|>"),
    node((2, 0), [*Fourchettes*\ #DO.n_calculs recalculs\ du classeur], fill: rgb("#eef6f4")), edge("-|>"),
    node((3, 0), [*Note*\ `Note_<nom>.pdf`\ deux pages], fill: theme.accent.lighten(70%)),
  )))))

== Pour un autre bâtiment <t-autre>

#nature("methode")

#texte("t-autre")

#block(inset: 8pt, radius: 4pt, fill: luma(245), width: 100%, raw("just dossier Dupont"))

#texte("t-autre-2")

#attention[Garder les codes de zone : A dallage, B dalle sur poutres, C poutrelles. Si un plancher n'existe pas, laisser les valeurs de l'exemple et *ne pas lire sa partie dans la note*. Les étais, poteaux, murs et portance ne sont pas repris du relevé : les remplir à la main dans le classeur.]

== Remplir les doutes <t-doutes>

#nature("methode")

#let lignes = DO.entrees.values().filter(e => e.bas != none and e.haut != none and e.cle != "A.H")
#tableau(colonnes: (1.5fr, auto, auto, 1.6fr), entete: ([Grandeur], [Au plus bas], [Au plus haut], [Pourquoi]),
  ..lignes.map(e => { let d = if calc.abs(e.haut) < 0.1 { 3 } else if calc.abs(e.haut) < 10 { 2 } else { 0 }; ([#e.grandeur], [#n(e.bas, d: d) #e.unite], [#n(e.haut, d: d) #e.unite], [#e.doute]) }).flatten())

#texte("t-doutes")

== La note <t-la-note>

#nature("fil-rouge")

#grid(columns: (1fr, 1fr), column-gutter: 10pt, ..(1, 2).map(p => box(stroke: 0.5pt + luma(180), image("../images/note/note_" + str(p) + ".png", width: 100%))))

#align(center, text(size: 0.85em, style: "italic", fill: luma(105))[La note de l'atelier de la Combe, telle qu'elle sort de la chaîne.])

#texte("t-la-note")

== Et maintenant, le guide 2 <t-suite>

#nature("reference")

#texte("t-suite")

#tableau(colonnes: (1.7fr, 1.3fr), entete: ([La question qui reste], [Où aller dans le guide 2]),
  [Pourquoi cette fourchette, et que valent les formules ?], [partie #numero-de(<p-avant>), Les bases],
  [Pourquoi le dallage porte-t-il tellement plus que les poutrelles ?], [partie #numero-de(<p-comparaison>), Comparaison],
  [Quel appareil prendre, et comment le régler ?], [partie #numero-de(<p-investigations>), Investigations],
  [D'où vient ce taux ? Le calcul, ligne à ligne], [parties #numero-de(<p-dallage>) Dallage, #numero-de(<p-dalle>) Dalle sur poutres, #numero-de(<p-poutrelles>) Poutrelles],
  [Et si ça ne passe pas ? Goujons, étais, profilés, murs], [sections #numero-de(<ch-dal-renforts>), #numero-de(<ch-db-renforts>) et #numero-de(<ch-pp-murs>)],
  [Un logiciel trouve-t-il la même chose ?], [partie #numero-de(<p-logiciels>), Logiciels],
)

#block(width: 100%, breakable: false, above: 1.2em, inset: 11pt, radius: rayon, fill: theme.accent, align(center, {
  show link: set text(fill: white)
  link(GUIDES.at("2").fichier, text(fill: white, weight: "bold", size: 1.1em)[Ouvrir le guide 2 · Référence ↗])
}))
