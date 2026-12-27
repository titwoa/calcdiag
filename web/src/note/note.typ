// Modèle de la note de calcul. La page web écrit d'abord #let d = (…), puis ce fichier : toute la mise en forme est ici.
// Pages A4 : fiche, données, calcul, sollicitations. Puis feuilles A3 en paysage : dessins au trait, nomenclature et cartouche.
#let bleu = rgb("#1f4e79")
#let gris = rgb("#4a5662")
#let trait = 0.4pt + rgb("#c5cdc9")
#let cadre = 0.9pt + bleu
#let teinte = (ok: rgb("#1c6b45"), juste: rgb("#7a4100"), non: rgb("#a32020"))
#let jost(taille, corps, ..o) = text(font: "Jost", weight: 600, size: taille, ..o, corps)
#let blanc(texte, largeur) = if texte == "" { box(width: largeur, line(length: 100%, stroke: 0.4pt + gris)) } else { box(width: largeur, strong(texte)) }
#set document(title: d.site + " : " + d.titre, author: d.site, keywords: ("structure existante", "vérification"))
#set text(font: ("Atkinson Hyperlegible", "Noto Sans"), size: 8.5pt, lang: "fr", region: "FR")
#set par(leading: 0.5em, spacing: 0.7em)
#set page(paper: "a4", margin: (x: 14mm, top: 14mm, bottom: 13mm),
  header: context if counter(page).get().first() > 1 { text(7pt, gris)[#link(d.adresse, underline(offset: 1.5pt, strong(d.site))) · #d.titre #h(1fr) #d.fiche] },
  footer: context text(7pt, gris)[#d.date #h(1fr) #d.page #counter(page).display("1 / 1", both: true)])
#show heading.where(level: 1): it => block(above: 1.1em, below: 0.5em, sticky: true, width: 100%, stroke: (bottom: 0.9pt + bleu), inset: (bottom: 2.5pt), jost(11pt, it.body, fill: bleu))
#show heading.where(level: 2): it => block(above: 0.9em, below: 0.4em, sticky: true, jost(9pt, it.body, fill: bleu))
#let serre = (x: 3pt, y: 1.35pt)

// ---- En-tête encadré
#block(width: 100%, stroke: 1.4pt + bleu, below: 0.9em)[
  #set block(spacing: 0pt)
  #grid(columns: (46mm, 1fr), stroke: cadre, inset: 8pt, align: horizon,
    grid.cell(fill: bleu)[#set text(white); #link(d.adresse, jost(23pt, d.site)) #v(5pt) #text(8pt, d.sous_site)],
    [#text(8.5pt, gris, d.fiche) #v(5pt) #jost(17pt, d.titre, fill: bleu) #v(6pt) #strong(d.suivant) #d.normes])
  #grid(columns: (1fr, auto), stroke: (top: cadre), inset: 6pt, [#d.cadre.at(0) #blanc(d.nom, 1fr)], [#d.cadre.at(1) #blanc(d.jour, 2.6cm)],
    ..if d.auteur != "" { (grid.cell(colspan: 2, stroke: none, inset: (top: 0pt), d.auteur),) })
  #block(width: 100%, stroke: (top: cadre), inset: 6pt, text(8.5pt, weight: "bold", d.origine))
]

= #d.t_verdict
#grid(columns: (auto, 1fr), column-gutter: 12pt, align: horizon, jost(28pt, d.taux, fill: teinte.at(d.classe)),
  [#text(weight: "bold", fill: teinte.at(d.classe), d.mot) #sym.dash.en #d.cause #if d.adm.len() > 0 [ \ ] #d.adm.join(" · ")])
#for a in d.avis { block(width: 100%, stroke: (left: 2pt + teinte.juste), inset: (left: 6pt, y: 1.5pt), above: 4pt, below: 4pt, a) }

#if d.doute != none {
  let c = (passe: teinte.ok, refus: teinte.non, improbable: teinte.non, probable: teinte.juste, sans: teinte.juste, doute: teinte.juste).at(d.doute.issue)
  block(width: 100%, stroke: (left: 2pt + c), inset: (left: 6pt, y: 2pt))[#text(gris, d.doute.titre + " : ") #text(weight: "bold", fill: c, d.doute.mot) \ #d.doute.texte.join(" ")
    #if d.doute.effets.len() > 0 { table(columns: (1fr, auto), stroke: (x: none, y: trait), inset: serre, align: (left, right), ..d.doute.effets.flatten()) }]
}
#if d.comparer != none [
  == #d.comparer.titre
  #table(columns: (auto, 1fr, 1fr), stroke: (x: none, y: trait), inset: serre, ..d.comparer.lignes.enumerate().map(((i, l)) => l.map(x => if i == 0 { strong(x) } else { x })).flatten())
]

#table(columns: (1fr, auto, auto, auto), stroke: (x: none, y: trait), inset: serre, align: (left, left, right, right),
  ..d.verifs.map(v => if v.len() == 1 { (table.cell(colspan: 4, inset: (x: 3pt, top: 3pt, bottom: 1.5pt), jost(8.5pt, v.at(0), fill: bleu)),) } else { (v.at(0), text(gris, v.at(1)), text(weight: "bold", fill: teinte.at(v.at(3)), v.at(2)), text(fill: teinte.at(v.at(3)), v.at(4))) }).flatten())

= #d.t_donnees
#let groupe(g, colonnes, aligne, lignes, inset: serre) = block(above: 0pt, below: 0pt, width: 100%, table(columns: colonnes, stroke: (x: none, y: trait), align: aligne, inset: inset,
  table.header(repeat: false, table.cell(colspan: 4, inset: (x: 3pt, top: 3pt, bottom: 1.5pt), jost(8.5pt, g.titre, fill: bleu))), ..lignes)) // en-tête : le titre ne reste jamais seul en bas de page
#for g in d.donnees.filter(g => g.lignes.len() > 0) {
  groupe(g, (1fr, 1.12fr, 1fr, 1.12fr), (left, right, left, right), g.lignes.map(l => (text(gris, l.at(0)), [#l.at(1)#if l.at(2) != "" [ #text(7pt, gris)[(#l.at(2))]]])).flatten() + if calc.odd(g.lignes.len()) { ([], []) } else { () },
    inset: (x, y) => (left: if x == 2 { 10pt } else { 3pt }, right: 3pt, y: 1.35pt))
}

= #d.t_calcul
#block(below: 4pt, text(gris, d.calcul_note))
#for g in d.calcul {
  groupe(g, (39mm, 1fr, 1.15fr, 24mm), (left, left, left, right), g.lignes.map(l => { let c(x) = if l.at(4) == none { x } else { table.cell(stroke: (bottom: none), x) }
    (c(l.at(0)), c(l.at(1)), c(text(gris, if l.at(2) == none [] else { l.at(2) })), c(strong(l.at(3)))) + if l.at(4) != none { (table.cell(colspan: 4, stroke: (top: none), inset: (x: 3pt, top: 1pt, bottom: 2.2pt), link(l.at(4).lien, text(6.5pt, gris, l.at(4).mot))),) } }).flatten())
}

#if d.graphes.len() > 0 [
  = #d.t_graphes
  #let vue(f) = layout(t => if measure(image(f, width: t.width)).height > 70mm { align(center, image(f, height: 70mm)) } else { image(f, width: 100%) })
  #let cases = ()
  #let col = 0
  #for g in d.graphes.sorted(key: g => g.large) {
    for (i, f) in g.images.enumerate() {
      let n = if g.large { 2 } else { 1 }
      if col + n > 3 { cases += ([],) * (3 - col); col = 0 }
      cases.push(grid.cell(colspan: n, block(breakable: false, width: 100%)[#jost(8.5pt, if g.noms.len() > i { g.noms.at(i) } else { g.titre }, fill: bleu) #v(1mm, weak: true) #vue(f)]))
      col = calc.rem(col + n, 3)
    }
  }
  #grid(columns: (1fr, 1fr, 1fr), column-gutter: 6mm, row-gutter: 3mm, ..cases)
]

#block(breakable: false, width: 100%)[
  = #d.t_portee
  #table(columns: (39mm, 1fr), stroke: (x: none, y: trait), inset: serre, ..d.portee.map(l => (text(gris, l.at(0)), l.at(1))).flatten())
]

#if d.annexe.len() > 0 [
  = #d.t_annexe
  #for (nom, texte, lu, note, lien) in d.annexe { block(breakable: false, above: 6pt, below: 6pt)[#link(lien, strong(nom)) \ #texte #text(gris)[(#lu)]#if note != "" [ \ #text(8pt, note)]] }
]

// ---- Feuilles A3 : cadre, dessins, nomenclature, notes et cartouche
#let fort = 0.7mm + black
#let fin = 0.18mm + black
#let feuille(i, f) = page(paper: "a3", flipped: true, margin: 0mm, header: none, footer: none)[
  #set text(fill: black, size: 8pt)
  #place(dx: 20mm, dy: 10mm, rect(width: 390mm, height: 277mm, stroke: fort))
  #for (x, y, a, b) in ((215mm, 5mm, 0mm, 5mm), (215mm, 287mm, 0mm, 5mm), (12mm, 148.5mm, 8mm, 0mm), (410mm, 148.5mm, 5mm, 0mm)) { place(dx: x, dy: y, line(end: (a, b), stroke: 0.35mm)) }
  #place(dx: 24mm, dy: 14mm, image(f, width: 382mm))
  #place(dx: 20mm, dy: 229mm, box(width: 390mm, height: 58mm, stroke: fort, grid(columns: (if d.plan.lignes.len() > 0 { 168mm } else { 0mm }, 1fr, 136mm), rows: 58mm, stroke: (x, y) => if x > 0 { (left: fort) },
    if d.plan.lignes.len() > 0 { block(inset: 2mm)[#set text(7.4pt); #strong(d.mots.nomenclature) #v(1mm, weak: true)
      #table(columns: (8mm, 1fr, 10mm, auto, 15mm), stroke: fin, inset: (x: 1.2mm, y: 0.85mm), align: (center, left, center, left, right), ..d.plan.entete.map(strong), ..d.plan.lignes.flatten())] },
    block(inset: 2.5mm)[#set text(7.4pt); #set par(leading: 0.45em, spacing: 0.55em); #strong(d.mots.notes) #for n in d.plan.notes { par(n) }],
    grid(columns: (46mm, 1fr, 28mm), rows: (17mm, 13mm, 10mm, 1fr), stroke: fin, inset: 2mm, align: horizon,
      [#link(d.adresse, jost(16pt, d.site)) #v(5pt, weak: true) #par(leading: 0.35em, text(6.5pt, d.sous_site))], grid.cell(colspan: 2)[#jost(12pt, d.plan.titre) \ #text(7.5pt, d.titre)],
      grid.cell(colspan: 2)[#d.cadre.at(0) #strong(d.nom) \ #d.auteur], [#d.cadre.at(1) \ #strong(d.jour)],
      [#text(6.5pt, d.mots.echelles) \ #strong(if d.echelle { d.mots.echelles_plan } else { d.plan.notes.at(0) })], [#text(6.5pt, d.mots.date) \ #d.date #h(1fr) #if d.echelle { d.mots.cotes_plan }], [#text(6.5pt, d.mots.format + " A3") \ #strong[#d.mots.feuille #(i + 1) / #d.planches.len()]],
      grid.cell(colspan: 3, text(7.2pt)[#d.mots.avis_plan])))))
]
#for (i, f) in d.planches.enumerate() { feuille(i, f) }
