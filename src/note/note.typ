// Modèle de la note de calcul. La page web écrit d'abord #let d = (…), puis ce fichier : toute la mise en forme est ici.
#let vert = rgb("#17382b")
#let gris = rgb("#5f6b65")
#let trait = 0.5pt + rgb("#d5dbd8")
#let teinte = (ok: rgb("#2e7d5b"), juste: rgb("#9a6200"), non: rgb("#b52a2a"))
#set document(title: d.titre, keywords: ("structure existante", "vérification"))
#set text(font: ("Atkinson Hyperlegible", "Noto Sans"), size: 9.5pt, lang: "fr", region: "FR")
#set par(leading: 0.6em)
#set page(paper: "a4", margin: (x: 18mm, top: 20mm, bottom: 18mm),
  header: text(8pt, gris)[#d.site #h(1fr) #d.titre],
  footer: context text(8pt, gris)[#d.date #h(1fr) #d.page #counter(page).display("1 / 1", both: true)])
#show heading: set text(font: "Jost", weight: 600, fill: vert)
#show heading.where(level: 1): set text(13pt)
#show heading.where(level: 1): it => block(above: 1.5em, below: 0.8em, sticky: true, it)
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.7em, sticky: true, it)

#text(font: "Jost", weight: 600, size: 20pt, fill: vert, d.titre)

#let blanc(texte, largeur) = if texte == "" { box(width: largeur, line(length: 100%, stroke: trait)) } else { box(width: largeur, strong(texte)) }
#block(width: 100%, stroke: trait, radius: 3pt, inset: 8pt)[#d.cadre.at(0) #blanc(d.nom, 1fr) #h(1em) #d.cadre.at(1) #blanc(d.jour, 3.2cm)#if d.auteur != "" [ \ #text(gris, d.auteur)]]

= #d.t_verdict
#grid(columns: (auto, 1fr), column-gutter: 16pt, align: horizon,
  text(font: "Jost", weight: 600, size: 34pt, fill: teinte.at(d.classe), d.taux),
  [#text(weight: "bold", fill: teinte.at(d.classe), d.mot) \ #d.cause #if d.adm.len() > 0 [ \ ] #d.adm.join(linebreak())])

#if d.doute != none {
  let c = (passe: teinte.ok, refus: teinte.non, doute: teinte.juste).at(d.doute.issue)
  block(width: 100%, stroke: (left: 3pt + c), fill: rgb("#f5f7f6"), inset: 9pt)[#text(gris, d.doute.titre) \ #text(weight: "bold", size: 11pt, fill: c, d.doute.mot) \ #d.doute.texte.join(linebreak())
    #if d.doute.effets.len() > 0 { table(columns: (1fr, auto), stroke: (x: none, y: trait), inset: (x: 2pt, y: 3pt), align: (left, right), ..d.doute.effets.flatten()) }]
}
#if d.comparer != none [
  == #d.comparer.titre
  #table(columns: (auto, 1fr, 1fr), stroke: (x: none, y: trait), inset: (x: 5pt, y: 4.5pt), ..d.comparer.lignes.enumerate().map(((i, l)) => l.map(x => if i == 0 { strong(x) } else { x })).flatten())
]

#table(columns: (1fr, auto, auto, auto), stroke: (x: none, y: trait), inset: (x: 5pt, y: 4.5pt), align: (left, left, right, right),
  ..d.verifs.map(v => if v.len() == 1 { (table.cell(colspan: 4, text(font: "Jost", weight: 600, fill: vert, v.at(0))),) } else { (v.at(0), text(gris, v.at(1)), text(weight: "bold", fill: teinte.at(v.at(3)), v.at(2)), text(fill: teinte.at(v.at(3)), if v.at(3) == "non" [NOK] else [OK])) }).flatten())

#for a in d.avis { block(width: 100%, fill: rgb("#fdf1dc"), radius: 3pt, inset: 7pt, below: 6pt, a) }

#text(8.5pt, gris, d.pied)

= #d.t_donnees
#for g in d.donnees [
  == #g.titre
  #table(columns: (1fr, auto, 1fr, auto), column-gutter: (0pt, 14pt, 0pt), stroke: (x: none, y: trait), inset: (x: 3pt, y: 4pt), align: (left, right, left, right), ..g.lignes.map(l => (text(gris, l.at(0)), [#l.at(1)#if l.at(2) != "" [ \ #text(7.5pt, gris, l.at(2))]])).flatten())
]

= #d.t_calcul
#text(gris, d.calcul_note)
#for g in d.calcul [
  == #g.titre
  #table(columns: (4.6cm, 1fr, auto), stroke: (x: none, y: trait), inset: (x: 3pt, y: 5pt), align: (left, left, right),
    ..g.lignes.map(l => (l.at(0), [#l.at(1)#if l.at(2) != none [ \ #text(gris, l.at(2))]], strong(l.at(3)))).flatten())
]

= #d.t_croquis
#for c in d.croquis { block(breakable: false, below: 1.4em)[== #c.titre
  #if c.images.len() == 1 { align(center, layout(t => { let f = c.images.at(0); if measure(image(f, width: 0.88 * t.width)).height > 8.5cm { image(f, height: 8.5cm) } else { image(f, width: 88%) } })) } else { grid(columns: c.images.len(), column-gutter: 10pt, ..c.images.map(i => image(i, width: 100%))) }
  #if c.texte != none { text(8.5pt, gris, c.texte.map(x => box(x)).join(h(1.4em, weak: true))) }] }
