// Thème du rapport : une marge large porte les titres et les repères, le texte et les calculs occupent la colonne de droite.
// Encre bleu nuit, turquoise pour les repères, rouge réservé à ce qui dépasse la limite.

#let report-accent = rgb("#0F6B78")
#let report-navy = rgb("#17324D")
#let report-ink = rgb("#263746")
#let report-muted = rgb("#5B6B79")
#let report-pale = rgb("#EEF5F6")
#let report-line = rgb("#C3D0D6")
#let report-non = rgb("#C0322B")

#let police = "Atkinson Hyperlegible Next"
#let retrait = 4.1cm          // de la marge des repères à la colonne de texte
#let marge-page = (left: 1.7cm + retrait, right: 1.7cm, top: 2.2cm, bottom: 1.9cm)

#let lignes-sous-titre = 6      // un titre passe à la page suivante s'il ne reste pas au moins ce nombre de lignes sous lui

#let report-theme(title: none, author: none, footer-label: none, body-size: 10pt, body) = {
  set document(title: title, author: author)
  set page(
    paper: "a4",
    margin: marge-page,
    footer: context pad(left: -retrait, {
      set text(size: 8pt, fill: report-muted)
      let h = query(selector(heading.where(level: 1)).before(here()))
      grid(columns: (retrait, 1fr, auto),
        text(weight: "bold", fill: report-navy, counter(page).display("1")),
        if h.len() > 0 { h.last().body },
        footer-label)
    }),
  )
  set text(font: police, size: body-size, fill: report-ink, lang: "fr", region: "FR", number-type: "lining")
  set par(justify: false, leading: 0.62em, spacing: 0.95em)
  set heading(numbering: "1.1")
  set list(marker: text(fill: report-accent, "–"), spacing: 0.6em)
  show heading: set text(font: police, fill: report-navy, hyphenate: false)
  // Le bloc du titre réserve la place des lignes qui suivent, puis la rend : c'est ce qui le pousse à la page suivante
  let reserve = lignes-sous-titre * 1.3 * body-size
  // Titre 1 : le numéro en grand dans la marge
  show heading.where(level: 1): it => block(above: 3.2em, below: 0pt, sticky: true, breakable: false, width: 100%, {
    if it.numbering != none { place(dx: -retrait, dy: -0.28cm, text(size: 44pt, weight: "bold", fill: report-accent, counter(heading).display(it.numbering))) }
    set par(leading: 0.35em)
    block(height: auto, text(size: 23pt, weight: "bold", it.body))
    v(reserve + 1.5em)
  }) + v(-reserve)
  // Titre 2 : un filet sur toute la largeur, le titre dans la marge, le contenu en regard
  show heading.where(level: 2): it => block(above: 2.2em, below: 0pt, sticky: true, breakable: false, width: 100%, {
    place(dx: -retrait, line(length: 100% + retrait, stroke: 0.8pt + report-navy))
    let titre = box(width: retrait - 0.5cm, { set par(leading: 0.4em); text(size: 11.5pt, weight: "bold", it.body) })
    place(dx: -retrait, dy: 0.3cm, titre)
    context v(measure(titre).height + 0.12cm)
    v(reserve)
  }) + v(-reserve)
  show link: set text(fill: report-accent)
  show figure.caption: set text(size: 8.8pt, fill: report-muted)
  set table(stroke: none)
  set table.cell(breakable: false)
  show math.equation: it => { show regex("\d\.\d"): m => m.text.replace(".", ","); it }
  body
}

// ---- Composants ----------------------------------------------------------------------------------------------------

// Nombre à la française : virgule, espace fine pour les milliers
#let n(x, d: 2) = {
  let t = str(calc.round(calc.abs(x) * 1.0, digits: d)).split(".")
  let e = t.at(0)
  let f = if t.len() > 1 { t.at(1) } else { "" }
  let groupes = ()
  while e.len() > 3 { groupes.insert(0, e.slice(e.len() - 3)); e = e.slice(0, e.len() - 3) }
  groupes.insert(0, e)
  (if x < 0 { "−" } else { "" }) + groupes.join("\u{202F}") + (if d > 0 { "," + f + "0" * (d - f.len()) } else { "" })
}
#let u(x, unite, d: 2) = [#n(x, d: d)\u{00A0}#unite]

// Un taux : rouge au-delà de 1
#let taux(t, taille: 1em) = text(size: taille, weight: "bold", fill: if t <= 1 { report-navy } else { report-non }, n(t))

// Repère dans la marge, contenu en regard
#let repere(nom, corps, couleur: report-accent) = block(width: 100%, breakable: false, above: 1.15em, below: 1.15em, {
  place(dx: -retrait, dy: 0.05em, box(width: retrait - 0.5cm, align(right, text(size: 9pt, weight: "bold", fill: couleur, nom))))
  corps
})
#let decide(corps) = repere([On décide], text(size: 11pt, weight: "medium", fill: report-navy, corps), couleur: report-navy)

// Données : des valeurs en grand, leur nom dessous
#let donnees(..d) = grid(columns: (1fr,) * calc.min(4, d.pos().len()), column-gutter: 0.4cm, row-gutter: 0.42cm,
  ..d.pos().map(((v, nom)) => [#text(size: 13.5pt, weight: "bold", fill: report-navy, v)\ #text(size: 8.5pt, fill: report-muted, nom)]))

// Suite de calcul : grandeur, formule et application, résultat
#let calcul(..l) = {
  set text(size: 9.3pt)
  table(columns: (3.1cm, 1fr, auto), inset: (x: 0pt, y: 5.5pt), column-gutter: 0.35cm, align: (left + horizon, left + horizon, right + horizon),
    stroke: (x, y) => if y > 0 { (top: 0.4pt + report-line) },
    ..l.pos().map(((g, f, r)) => (g, { show math.equation: math.display; f }, text(weight: "bold", fill: report-navy, r))).flatten())
}

// Vérifications : barre à l'échelle, trait à 1 ; lignes : (nom, agit, résiste, taux)
#let verifs(..l, max: 2) = {
  set text(size: 9.3pt)
  let larg = 3.6cm
  table(columns: (1fr, auto, auto, larg, 1cm), inset: (x: 0pt, y: 5pt), column-gutter: 0.3cm, align: (left, right, right, left, right).map(a => a + horizon),
    stroke: (x, y) => if y > 0 { (top: 0.4pt + report-line) },
    table.header(..([], [agit], [limite], [], [taux]).map(t => text(size: 8.3pt, fill: report-muted, t))),
    ..l.pos().map(((nom, a, b, t)) => (nom, a, b, box(width: larg, height: 0.3cm, {
      place(rect(width: larg * calc.min(t, max) / max, height: 0.3cm, fill: if t <= 1 { report-accent.lighten(35%) } else { report-non }))
      place(dx: larg / max, dy: -0.12cm, line(angle: 90deg, length: 0.54cm, stroke: 1.1pt + report-navy))
    }), taux(t))).flatten())
}

// Tableau de lecture : en-tête discret, filets fins, première colonne en gras
#let tableau(colonnes, entete, ..cellules, taille: 9pt, pas: 6pt, large: false, alignement: left) = {
  let t = {
    set text(size: taille)
    set par(leading: 0.52em)
    show table.cell.where(x: 0): it => if it.y > 0 { text(weight: "bold", fill: report-navy, it) } else { it }
    table(columns: colonnes, inset: (x: 0pt, y: pas), column-gutter: 0.35cm,
      align: (x, y) => (if type(alignement) == array { alignement.at(x) } else { alignement }) + (if y == 0 { bottom } else { top }),
      stroke: (x, y) => if y == 1 { (top: 1.2pt + report-accent) } else if y > 1 { (top: 0.4pt + report-line) },
      table.header(..entete.map(c => text(size: 8.5pt, weight: "bold", fill: report-accent, c))), ..cellules)
  }
  block(above: 1em, below: 1.4em, width: 100%, breakable: false, if large { pad(left: -retrait, t) } else { t })
}

// Étapes : numéro et titre dans la marge
#let etapes(..l) = for (i, (titre, corps)) in l.pos().enumerate() {
  block(width: 100%, breakable: false, above: 0.95em, below: 0.95em, grid(columns: (0.8cm, 3.4cm, 1fr), column-gutter: 0.2cm,
    text(size: 15pt, weight: "bold", fill: report-accent, str(i + 1)), pad(top: 2pt, text(weight: "bold", fill: report-navy, titre)), pad(top: 2pt, corps)))
}

// ---- Dessins tirés de Rhino par « just dessins » --------------------------------------------------------------------
#let _rhino = json("images/rhino/dessins.json")

// Dessin coté à l'échelle : le fond en mode Concept, le trait et les cotes par-dessus, à 100 %
#let _dessin(nom) = { let d = _rhino.dessins.at(nom)
  box(width: d.larg * 1mm, height: d.haut * 1mm, clip: true, { place(image("images/rhino/" + nom + ".jpg", width: 100%)); place(image("images/rhino/" + nom + ".pdf", width: 100%)) }) }

// Perspective, avec ses repères
#let _vue(nom, larg) = { let v = _rhino.vues.at(nom)
  let h = larg * v.rapport
  box(width: larg, height: h, {
    place(image("images/rhino/" + nom + ".jpg", width: 100%))
    for r in v.reperes {
      let (x, y, tx, ty) = (r.x * larg, r.y * h, r.tx * larg, r.ty * h)
      place(line(start: (x, y), end: (tx, ty), stroke: 0.5pt + report-navy))
      place(dx: x - 0.5mm, dy: y - 0.5mm, circle(radius: 0.5mm, fill: report-navy))
      let t = text(font: "ISOCPEUR", size: 9pt, fill: report-navy, r.texte)
      place(dy: ty - 1.9mm, dx: if r.cote == "d" { tx + 1mm } else { tx - 1mm - 6cm }, box(width: 6cm, align(if r.cote == "d" { left } else { right }, t)))
    }
  }) }

#let _cadre(corps, legende, large) = { let f = figure(corps, caption: legende, supplement: [Figure])
  block(width: 100%, breakable: false, above: 1.3em, below: 1.5em, if large { pad(left: -retrait, f) } else { f }) }
#let dessin(nom, legende) = _cadre(_dessin(nom), [#legende Échelle 1/#_rhino.dessins.at(nom).echelle, cotes en mm.], _rhino.dessins.at(nom).larg > 140)
#let vue(nom, legende, larg: 13.5cm) = _cadre(_vue(nom, larg), legende, larg > 14cm)
// Deux figures côte à côte sur toute la largeur ; une perspective se donne par (nom, largeur)
#let paire(a, b, legende) = _cadre(grid(columns: 2, column-gutter: 2mm, align: center + horizon, ..(a, b).map(q => if type(q) == array { _vue(..q) } else { _dessin(q) })), legende, true)

// ---- Progression : les quatre temps de l'étude, et la cotation du pronostic -------------------------------------------
#let _temps = (([État des lieux], [Que vaut l'ouvrage aujourd'hui ?]), ([Cas projeté], [Que lui demande-t-on en plus ?]), ([Pronostic], [Que risque-t-on sans travaux ?]), ([Préconisations], [Que faire, et quand ?]))

// Fil de l'étude : le temps en cours est plein, les temps passés sont teintés ; 0 pour le fil complet
#let fil(actif) = block(width: 100%, above: 1.1em, below: 1.5em, breakable: false, pad(left: -retrait, grid(columns: (1fr,) * 4, column-gutter: 2pt,
  .._temps.enumerate().map(((i, (nom, question))) => {
    let plein = actif == 0 or i + 1 == actif
    let encre = if plein { white } else if i + 1 < actif { report-accent } else { report-muted }
    block(width: 100%, height: 1.35cm, inset: (x: 7pt), fill: if plein { report-accent } else if i + 1 < actif { report-accent.lighten(80%) } else { report-pale }, align(horizon, {
      set par(leading: 0.4em, spacing: 0.45em)
      text(size: 10.5pt, weight: "bold", fill: encre)[#(i + 1). #nom]
      parbreak()
      text(size: 8pt, fill: encre, question)
    }))
  }))))

// Rang de probabilité tiré du taux
#let rang(v) = if v <= 0.85 { 1 } else if v <= 1 { 2 } else if v <= 1.2 { 3 } else if v <= 1.5 { 4 } else { 5 }
#let niveau(s) = if s >= 15 { [Critique] } else if s >= 10 { [Important] } else if s >= 5 { [Modéré] } else { [Faible] }
#let teinte(v) = if v >= 15 { report-non } else if v >= 10 { rgb("#E2867F") } else if v >= 5 { rgb("#F3D3CF") } else { rgb("#D5E8E9") }
#let score(s) = box(fill: teinte(s), inset: (x: 5pt, y: 2.5pt), outset: (y: 1pt), radius: 2pt, text(weight: "bold", fill: if s >= 15 { white } else { report-navy }, [#s]))
#let code(c) = text(weight: "bold", fill: if c.starts-with("EX") { report-accent } else { report-non }, c)
