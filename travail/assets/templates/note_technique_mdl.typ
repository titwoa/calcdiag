// note_technique_mdl.typ — modèle « note technique » de CalcDiag : page d'ouverture, corps en double colonne, suivi des versions en dernière page.
// Adapté du modèle du même nom de l'association Canopée (version de la note NT-P1-05) : logo et couleurs de CalcDiag, polices libres (Source Sans 3 au lieu de Myriad Pro).
//
// Usage : #import "../assets/templates/note_technique_mdl.typ": *
//         #show: doc => note_technique_mdl(titre: "…", axe: "Maçonnerie", ref: "CD-T-01", …, doc)
//
// Macros : _fig(corps, legende) · _fig-large(corps, legende) · _fig-duo(g, d, legende) ·
//          _image-a3h(corps, legende: none)  → image A3 paysage, à l'échelle des marges
//          _plan-a3h(chemin, pages: …)       → plan PDF A3 paysage, plein bord, 1:1
//          _points-cles(body) · _notations(..lignes) · _a-retenir(body) ·
//          _tab(en-tete, ..lignes) · _colophon(versions) · _lettrine(lettre, suite) ·
//          note/_explication · warn · tip · definition

#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
#import "@preview/equate:0.3.2": equate

// ── Couleur par famille, celle des guides (donnees/guides.json) ─────────────────────────────────────────────────────────
#let _axe-config = (
  "Maçonnerie":          (couleur: rgb("#9a4a34")),
  "Béton armé":          (couleur: rgb("#46545f")),
  "Métal":               (couleur: rgb("#1f4e79")),
  "Bois":                (couleur: rgb("#a5641f")),
  "Sol et fondations":   (couleur: rgb("#5c5a2b")),
  "Calcul et programmes": (couleur: rgb("#00747f")),
)
#let _axe-defaut = (couleur: rgb("#3d5a73"))

// ── Couleur d'accent neutre (filets, légendes) ──────────────────────────────────
#let couleur-gris = rgb("#959595")

// ── États internes ──────────────────────────────────────────────────────────────
#let _nt-couleur = state("nt-couleur", rgb("#1a5c3a"))
#let _nt-axe     = state("nt-axe", "")
#let _nt-ref     = state("nt-ref", "")
#let _nt-date    = state("nt-date", "")
#let _nt-corps   = state("nt-corps", false)   // vrai une fois dans le corps double-colonne

// ── Boîtes utilitaires ──────────────────────────────────────────────────────────
// Encadré « explication » sans titre — fond bleu (couleur d'axe) très léger, sans bordure
#let note(body) = context block(
  fill: _nt-couleur.get().lighten(89%), stroke: none,
  inset: (x: 10pt, y: 8pt), radius: 2pt, width: 100%, text(size: 8.5pt, body))
#let _explication = note

#let warn(body) = block(
  fill: rgb("#fdecea"), stroke: 1pt + rgb("#e74c3c"),
  inset: 8pt, radius: 3pt, width: 100%, text(size: 8.5pt, body))

#let tip(body) = block(
  fill: rgb("#d5f5e3"), stroke: 1pt + rgb("#27ae60"),
  inset: 8pt, radius: 3pt, width: 100%, text(size: 8.5pt, body))

#let definition(body) = context block(
  fill: _nt-couleur.get().lighten(92%),
  stroke: (left: 4pt + _nt-couleur.get()),
  inset: (x: 10pt, y: 8pt), radius: (right: 4pt), width: 100%,
  text(size: 8.5pt, body))

// ── Encadré « Points clés » ──────────────────────────────────────────
#let _points-cles(body, titre: "Points clés") = context block(
  width: 100%, breakable: false,
  fill: _nt-couleur.get().lighten(94%),
  stroke: 1pt + _nt-couleur.get().lighten(40%),
  radius: 4pt, inset: (x: 12pt, y: 10pt),
)[
  #align(center, text(11pt, weight: "bold", fill: _nt-couleur.get())[#titre])
  #v(4pt)
  #set text(8.5pt)
  #body
]

// ── Encadré « À retenir » — bande de titre (fond bleu, texte centré H+V) + corps blanc ──
#let _a-retenir(body, titre: "À retenir") = context {
  let c = _nt-couleur.get()
  block(width: 100%, breakable: false, clip: true, radius: 3pt, stroke: 0.8pt + c)[
    #set block(spacing: 0pt)
    // Bande de titre : fond bleu léger, filet de clôture en bas (épouse la hauteur),
    // texte centré horizontalement ET verticalement
    #block(width: 100%, height: 3em, fill: c.lighten(82%), stroke: (bottom: 0.8pt + c),
      align(center + horizon, text(10pt, weight: "bold", fill: black)[#titre]))
    // Corps : fond blanc
    #block(width: 100%, fill: white, inset: (x: 12pt, y: 9pt))[
      #set text(8.5pt)
      #body
    ]
  ]
}

// ── Bloc « Notations » (nomenclature en tête) ───────────────────────────────────
// Usage : _notations(("R", [rayon de l'hélice (m)]), ("Ω", [vitesse de rotation (rad·s⁻¹)]))
#let _notations(..lignes) = context block(
  width: 100%, breakable: false,
  fill: rgb("#f7f7f7"), stroke: 0.5pt + couleur-gris,
  radius: 4pt, inset: (x: 12pt, y: 10pt),
)[
  #text(10pt, weight: "bold", fill: _nt-couleur.get())[Notations]
  #v(4pt)
  #set text(8.5pt)
  #table(
    columns: (auto, 1fr),
    column-gutter: 8pt, row-gutter: 1pt, stroke: none,
    align: (right + top, left + top),
    ..lignes.pos().map(((sym, desc)) => (text(weight: "bold")[#sym], desc)).flatten()
  )
]

// ── Tableau à en-tête coloré (façon Tripalium) ──────────────────────────────────
// Usage : _tab(([Ø], [valeur]), titre: "...", ..lignes)
// L'en-tête (titre + ligne de colonnes) est dans table.header(repeat: true) : il se
// RÉPÈTE à chaque saut de colonne/page (sinon les tableaux scindés perdent leur en-tête).
// Largeurs : `auto` par défaut pour chaque colonne (passer `cols:` pour forcer, ex. 1fr
// si une colonne de texte long doit s'enrouler).
#let _tab(entete, ..lignes, cols: auto, titre: none, align-corps: left) = context {
  set text(8.5pt)
  set par(justify: false)   // pas de justification dans les cellules (lisibilité)
  let col = _nt-couleur.get()
  let ncol = entete.len()
  let hh = if titre != none { 2 } else { 1 }   // nombre de lignes d'en-tête répétées
  table(
    columns: if cols == auto { (auto,) * ncol } else { cols },
    inset: (x: 6pt, y: 4pt),
    align: align-corps + horizon,
    stroke: 0.4pt + couleur-gris,
    fill: (_, row) => if row < hh { col.lighten(75%) }
                      else if calc.odd(row - hh) { col.lighten(96%) } else { white },
    table.header(
      repeat: true,
      ..if titre != none {
        (table.cell(colspan: ncol, fill: col, align: left)[
          #text(white, weight: "bold")[#titre]
        ],)
      } else { () },
      ..entete.map(c => table.cell[#text(weight: "bold")[#c]]),
    ),
    ..lignes.pos().flatten(),
  )
}

// ── Colophon « Suivi des versions » (fin de document, pleine largeur) ───────────
// Piloté par le front matter (paramètre `versions:` de la note). La DERNIÈRE entrée de `versions` est la *version
// courante* (surlignée en jaune) ; les précédentes constituent l'*historique*.
// Pour appender une révision : ajouter une ligne au paramètre `versions:` — pas de
// #_colophon manuel à maintenir en fin de document.
// Usage (rétrocompatible, appel direct possible) : #_colophon(((version:"A",
//   date:"05-06-2026", auteur:"OLT", modifications:"Création."),))
#let _colophon(versions) = context place(bottom, scope: "parent", float: true, {
  let c = _nt-couleur.get()
  let courante = versions.len()        // index de la dernière ligne de données (version courante)
  line(length: 100%, stroke: 0.5pt + couleur-gris)
  v(3pt)
  text(9pt, weight: "bold", fill: c)[Suivi des versions]
  v(2pt)
  set text(8pt)
  table(
    columns: (auto, auto, auto, 1fr),
    inset: (x: 5pt, y: 3pt),
    align: (center + horizon, center + horizon, center + horizon, left + horizon),
    stroke: 0.4pt + rgb("#cccccc"),
    fill: (_, row) => if row == 0 { c.lighten(85%) }
                      else if row == courante { yellow.lighten(85%) }   // version courante
                      else if calc.odd(row) { c.lighten(96%) } else { white },
    table.header([*Version*], [*Date*], [*Auteur*], [*Modifications*]),
    ..versions.map(v => ([#v.version], [#v.date], [#v.auteur], [#v.modifications])).flatten(),
  )
})

// ── Figures ─────────────────────────────────────────────────────────────────────
// _cadre : encadrement systématique de TOUT visuel (photo, schéma cetz, graphe
// Python/R…) — filet fin, occupe 100 % de la largeur disponible.
// inset ajustable (x/y) : 0 pour une photo (le filet épouse l'image), une marge
// pour un schéma/diagramme afin d'éviter qu'il colle au filet.
#let _cadre(corps, inset: 0pt) = block(
  width: 100%, clip: true, radius: 1pt, stroke: 0.6pt + luma(150), inset: inset, corps)
// _fig : figure dans la colonne courante
#let _fig(corps, legende, inset: 0pt) = figure(_cadre(corps, inset: inset), caption: legende)
// _fig-large : figure pleine largeur (100 % des 2 colonnes), à cheval
#let _fig-large(corps, legende, inset: 0pt) = figure(
  _cadre(corps, inset: inset), caption: legende, placement: top, scope: "parent",
)
// _fig-duo : deux visuels côte à côte en figure pleine largeur (1 légende).
// RÈGLE : ne jamais mettre une grille 2 colonnes DANS une seule colonne (illisible) ;
// deux images côte à côte doivent passer en float pleine largeur.
#let _fig-duo(gauche, droite, legende, gutter: 10pt, inset: 0pt) = figure(
  grid(columns: (1fr, 1fr), column-gutter: gutter, align: bottom,
       _cadre(gauche, inset: inset), _cadre(droite, inset: inset)),
  caption: legende, placement: top, scope: "parent",
)

// ── Image A3 paysage (mise à l'échelle, marges + en-tête/pied CONSERVÉS) ─────────
// Pour insérer un visuel (image, schéma) en pleine page A3 paysage, ajusté aux marges.
#let _image-a3h(corps, legende: none) = {
  pagebreak(weak: true)
  set page(paper: "a3", flipped: true, columns: 1)
  if legende != none {
    figure(corps, caption: legende)
  } else {
    align(center + horizon, corps)
  }
  pagebreak(weak: true)
}

// ── Plan PDF A3 paysage (pleine page, SANS marge, SANS mise à l'échelle) ─────────
// Insère des pages d'un PDF déjà au format A3 paysage à leur échelle d'origine
// (impression 1:1). Le chemin est RELATIF, comme pour image() : depuis une note de
// content/notes/, utiliser "../../images/plan.pdf" (template et note sont tous deux
// à 2 niveaux sous documentation/, donc le même chemin relatif fonctionne).
// `pages` : entier, "3-4", tableau (3, 4) ou none (toutes).
// La pagination (n / total) est ajoutée en surimpression (pas d'en-tête/pied ici).
#let _plan-a3h(chemin, pages: none) = {
  let liste = if pages == none { (none,) }
    else if type(pages) == int { (pages,) }
    else if type(pages) == str {
      let p = pages.split("-")
      if p.len() == 2 { range(int(p.at(0)), int(p.at(1)) + 1) } else { (int(pages),) }
    } else { pages }
  pagebreak(weak: true)
  set page(paper: "a3", flipped: true, margin: 0pt, header: none, footer: none, columns: 1)
  for (i, n) in liste.enumerate() {
    if i > 0 { pagebreak() }
    // Plan à l'échelle 1:1 : page A3 = 420×297 mm, fit "contain" sur PDF A3 = aucune mise à l'échelle
    place(top + left, dx: 0pt, dy: 0pt,
      if n == none { image(chemin, width: 420mm, height: 297mm, fit: "contain") }
      else { image(chemin, page: n, width: 420mm, height: 297mm, fit: "contain") })
    v(297mm)
    // Pagination en surimpression (coin bas-droit)
    place(bottom + right, dx: -10mm, dy: -7mm, context box(
      fill: rgb("#eeeeee"), stroke: 0.4pt + couleur-gris, inset: (x: 7pt, y: 4pt), radius: 3pt,
      text(9pt, weight: "bold", fill: black)[
        Page #counter(page).display() / #counter(page).final().first()
      ]))
  }
  pagebreak(weak: true)
}

// ── Lettrine (drop cap) ─────────────────────────────────────────────────────────
#let _lettrine(lettre, suite) = context {
  let col = _nt-couleur.get()
  box(height: 1.1em, move(dy: 0.18em,
    text(2.6em, weight: "bold", fill: col, lettre)))
  h(0.05em)
  suite
}

// ════════════════════════════════════════════════════════════════════════════════
// TEMPLATE PRINCIPAL
// ════════════════════════════════════════════════════════════════════════════════
#let note_technique_mdl(
  titre:        "Note technique",
  sous-titre:   "",
  axe:          "",                       // clé de _axe-config
  ref:          "CD-T-00",                  // référence unique courte (situe le contexte)
  revision:     "A",                      // indice de révision courant (en-tête/pied)
  date:         "",
  auteur:       "OLT",
  affiliation:  "CalcDiag",
  logo:         auto,                     // auto = logo CalcDiag ; sinon un contenu
  mots-cles:    (),
  keywords:     (),
  resume:       [],
  abstract:     [],
  hypotheses:   [],                       // hypothèses de travail (liste) — front matter
  notations:    (),                       // array de (symbole, description) — front matter
  definitions:  [],                       // définitions principales (encadré) — front matter
  sommaire:     true,                      // afficher le mini-sommaire (TdM) de la note
  versions:     (),                        // historique des versions (front matter) → colophon auto.
                                           //   array de (version, date, auteur, modifications) ;
                                           //   ajouter une ligne = appender une révision.
  court:        false,                     // document d'une ou deux pages : une seule colonne, sans
                                           //   saut de page après l'ouverture ni alinéa
  body,
) = {
  let cfg = _axe-config.at(axe, default: _axe-defaut)
  let col = cfg.couleur
  _nt-couleur.update(col)
  _nt-axe.update(axe)
  _nt-ref.update(ref)
  _nt-date.update(date)

  set document(title: titre, author: auteur, keywords: mots-cles)

  // ── Source Sans 3 (corps), Patua One (titres), Lete Sans Math (formules) ──
  set text(font: "Source Sans 3", size: 9.5pt, lang: "fr")
  set par(justify: true, leading: 0.6em)
  show math.equation: set text(font: "Lete Sans Math")
  show math.equation: it => { show ",": math.class("normal", ","); it }      // virgule décimale, sans espace après

  show: codly-init.with()
  codly(languages: codly-languages)
  show raw.where(block: true): set text(size: 8pt)
  // Code en ligne : taille réduite + opportunités de césure (espace de largeur nulle après
  // les séparateurs) pour qu'un identifiant long s'enroule en fin de colonne au lieu de déborder.
  show raw.where(block: false): it => {
    let t = it.text
    for s in ("_", "/", "\\", ".", "-", ":") { t = t.replace(s, s + "\u{200B}") }
    text(font: "Victor Mono", size: 7.5pt, fill: rgb("#333333"), t)
  }
  show: equate.with(breakable: true, number-mode: "label", sub-numbering: false)
  set math.equation(numbering: "[1]", supplement: [formule])

  // ── Figures : « Figure 1 – … » sous l'image, 8 pt italique ─────────────────────
  set figure(supplement: [Figure])
  show figure.caption: it => text(size: 8pt, style: "italic")[#it]

  // ── Titres : numérotation décimale ─────────────────────────────────────────────
  // H1 : couleur d'axe, aligné à gauche, sans filet. H2 : noir. H3 : noir italique.
  set heading(numbering: "1.1")
  show heading.where(level: 1): it => {
    set text(15pt, fill: col, font: "Patua One")
    v(0.7em)
    block(breakable: false, align(left)[#if it.numbering != none [#counter(heading).display() #h(0.4em) ]#it.body])
    v(0.25em)
  }
  show heading.where(level: 2): it => {
    set text(11pt, weight: "bold", fill: black)
    v(0.4em)
    block(breakable: false)[#if it.numbering != none [#counter(heading).display() #h(0.3em) ]#it.body]
    v(0.1em)
  }
  show heading.where(level: 3): it => {
    set text(10pt, weight: "bold", style: "italic", fill: black)
    v(0.3em)
    block(breakable: false)[#it.body]
  }
  show heading.where(level: 4): it => {
    set text(9.5pt, weight: "bold", fill: col.darken(8%))
    v(0.25em)
    block(breakable: false)[#it.body]
  }

  // ── Liens ──────────────────────────────────────────────────────────────────────
  show link: it => {
    if type(it.dest) == str and (it.dest.starts-with("http")) {
      set text(fill: col.darken(5%)); underline(it)
    } else { it }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // MISE EN PAGE DU CORPS — double colonne dès la 1re page
  // Pas de couverture ni de page de titre : on arrive directement sur l'article,
  // comme la 1re page d'un article de revue technique (gros titre
  // coloré + résumé pleine largeur, puis corps double colonne en dessous).
  // ════════════════════════════════════════════════════════════════════════════
  set page(
    paper: "a4", columns: 1,
    margin: (inside: 20mm, outside: 16mm, top: 24mm, bottom: 22mm),
    numbering: "1",
    header: context {
      // En-tête courant (titre de l'article prolongé d'une ligne bleue) dès la p.2
      if here().page() > 1 {
        let phys = here().page()
        set text(8pt, weight: "bold", fill: rgb("#333333"))
        let lbl  = box(upper(titre))
        // Le titre est simplement prolongé par une ligne bleue (pas de soulignement)
        let rule = line(length: 100%, stroke: 1pt + col)
        if calc.even(phys) {
          grid(columns: (auto, 1fr), column-gutter: 8pt,
               align: (left + horizon, horizon), lbl, rule)
        } else {
          grid(columns: (1fr, auto), column-gutter: 8pt,
               align: (horizon, right + horizon), rule, lbl)
        }
      }
    },
    footer: context {
      let p     = counter(page).get().first()
      let total = counter(page).final().first()
      set text(8pt, font: "Source Sans 3", fill: couleur-gris)
      line(length: 100%, stroke: 0.5pt + couleur-gris)
      v(1pt)
      grid(columns: (1fr, 1fr, 1.2fr),
        align: (left + horizon, center + horizon, right + horizon),
        // Référence unique (situe le contexte) + page n/total
        text(weight: "bold", fill: col)[#ref — page #p / #total],
        align(center, if logo == auto { image("../logo/logo_calcdiag.svg", height: 0.55cm) } else { logo }),
        [#titre · rév. #revision],
      )
    },
  )
  _nt-corps.update(true)

  // ── FRONT MATTER (pleine largeur) — ouverture d'article ───────────────
  // Ordre : titre · auteurs · sommaire · résumé (+ hypothèses) · notations · définitions
  block(width: 100%)[
    #grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      text(9pt, weight: "bold", tracking: 1.5pt, fill: col)[NOTE TECHNIQUE · #upper(axe)],
      text(9pt, fill: couleur-gris)[Réf. #ref · rév. #revision · #date],
    )
    #v(2pt)
    #line(length: 100%, stroke: 1.2pt + col)
  ]
  v(12pt)
  text(30pt, fill: col, font: "Patua One")[#titre]
  if sous-titre != "" {
    v(3pt)
    text(13pt, style: "italic", fill: rgb("#444444"))[#sous-titre]
  }
  v(7pt)
  text(10pt)[par #text(weight: "bold")[#auteur] — #text(style: "italic")[#affiliation]]
  v(12pt)

  // Sommaire (TdM) de la note
  if sommaire {
    block(width: 100%, breakable: false,
          stroke: 0.7pt + col.lighten(35%), radius: 4pt, inset: (x: 12pt, y: 9pt))[
      #text(10pt, weight: "bold", fill: col)[Sommaire]
      #v(2pt)
      #set text(9pt)
      #outline(title: none, depth: 1, indent: 1.2em)
    ]
    v(10pt)
  }

  // Résumé (+ abstract, hypothèses, mots-clés) — encadré bleu léger
  if resume != [] {
    block(width: 100%, fill: col.lighten(95%), stroke: (left: 3pt + col),
          inset: (x: 12pt, y: 10pt), radius: (right: 3pt))[
      #set text(9.5pt)
      #text(weight: "bold")[Résumé. ] #resume
      #if abstract != [] [
        #v(5pt)
        #set text(style: "italic", size: 9pt)
        #text(weight: "bold", style: "normal")[Abstract. ] #abstract
      ]
      #if hypotheses != [] [
        #v(7pt)
        #text(9.5pt, weight: "bold", fill: col)[Hypothèses]
        #v(2pt)
        #set text(9.5pt)
        #hypotheses
      ]
      #if mots-cles.len() > 0 [
        #v(7pt)
        #text(9pt)[#text(weight: "bold")[Mots-clés — ] #mots-cles.join(" · ")]
      ]
      #if keywords.len() > 0 [
        #v(2pt)
        #text(9pt, style: "italic")[#text(weight: "bold", style: "normal")[Keywords — ] #keywords.join(" · ")]
      ]
    ]
    v(10pt)
  }

  // ── CORPS — double colonne ─────────────────────────────────────────────────────
  // Notations et définitions ouvrent le corps (2 colonnes) : la page de titre reste
  // pleine et le corps enchaîne sans page creuse.
  // `set page` ouvre une nouvelle page : en mode court, on ne le pose pas du tout.
  show: if court { it => it } else { it => {
    set page(columns: 2)
    set par(first-line-indent: (amount: 1em, all: true))
    it
  } }

  if notations.len() > 0 {
    _notations(..notations)
    v(8pt)
  }
  if definitions != [] {
    _points-cles(definitions, titre: "Définitions principales")
    v(8pt)
  }

  body

  // Colophon « Suivi des versions » piloté par le front matter : la dernière entrée
  // de `versions` est la version courante, les précédentes l'historique. Ajouter une
  // révision = appender une ligne au paramètre `versions:` de la note (pas de
  // #_colophon manuel à maintenir en fin de document).
  if versions.len() > 0 {
    _colophon(versions)
  }
}
