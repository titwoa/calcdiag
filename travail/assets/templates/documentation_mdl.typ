// documentation_mdl.typ — Template documentation / notes techniques Re·grain
//
// Template à parties numérotées, table des matières, en-têtes/pieds avec logo,
// bannière tabler-icons en page de titre. Style Re·grain (bleu/rouge/vert).
//
// Usage dans main.typ :
//   #import "assets/templates/documentation_mdl.typ": *
//   #show: doc => documentation_mdl(titre: "...", sous-titre: "...", doc)
//
// Tableaux : le style (filets, fond alterné, corps 10 pt) est posé par des règles
// set/show, un #table() nu en hérite. Le fichier enfant ne donne que columns, et
// peut surcharger tout le reste — #table(columns: (1fr, 2fr), inset: 4pt, …).
//
// Suivi des versions (la courante en tête du tableau) : version-history reçoit les versions ANTÉRIEURES,
//   ((version: "1.0", date: "15-09-2026", description: "…"), …)
//
// Document court (une ou deux pages) : court: true supprime la page de titre.
// la version courante vient de version / version-date / version-description,
// jamais ressaisie dans le tableau. `auteur` par entrée est facultatif.
//
// Dépendances (dans le même dossier assets/templates/) :
//   - title-banner.typ
//   - icon-list.typ
//
// Note sur les chemins d'images :
//   Les chemins sont résolus depuis le dossier de CE fichier (assets/templates/).
//   Le logo par défaut pointe vers assets/images/logo/ depuis la racine.
//   Passer logo: "..." explicitement depuis main.typ si nécessaire.

#import "@preview/tableau-icons:0.334.1": ti-icon
#import "title-banner.typ": title-banner
#import "icon-list.typ": icon-list

// ─── Codly (blocs de code colorés) ───────────────────────────────────────────
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
#show: codly-init.with()
#codly(languages: codly-languages)

// ── Hiérarchie des titres ────────────────────────────────────────────────────
// Corps à 12 pt ; titres à 20 / 16 / 14 pt, soit 1,67 / 1,33 / 1,17 fois le corps.
// Les valeurs antérieures — 15 / 12 / 11 — donnaient un titre de niveau 2 à la
// taille exacte du texte courant et un niveau 3 plus petit que lui : la hiérarchie
// ne tenait plus qu'à la couleur, donc disparaissait en noir et blanc.
// Modifié le 22/09/2026.

// ── Couleurs ──────────────────────────────────────────────────────────────────
#let couleur-titre1 = rgb("#0180ff")   // bleu  — h1
#let couleur-titre2 = rgb("#860000")   // rouge — h2
#let couleur-titre3 = rgb("#1caa00")   // vert  — h3
#let couleur-titre4 = rgb("#6c3483")   // violet — h4, non numéroté
#let couleur-gris   = rgb("#959595")
#let couleur-partie = rgb("#1e3a5f")   // bleu marine — parties (TDM + header)
#let couleur-filet        = rgb("#c0c0c0")                 // filets des tableaux
#let couleur-fond-alterne = rgb("#f4f4f4")                 // lignes impaires des tableaux
#let couleur-entete       = rgb("#1a5276")                 // texte de la ligne d'en-tête des tableaux
#let couleur-version      = yellow.lighten(85%)           // version courante, suivi des versions

// ── Boîtes intégrées ──────────────────────────────────────────────────────────
#let note(body, fill: rgb("#fff7d2"), stroke: 1pt + rgb("#fcbd01")) = block(
  fill: fill, stroke: stroke,
  inset: 9pt, radius: 3pt, width: 100%,
  text(size: 9pt, body))

#let warn(body) = block(
  fill: rgb("#fdecea"), stroke: 1pt + rgb("#e74c3c"),
  inset: 9pt, radius: 3pt, width: 100%,
  text(size: 9pt, body))

#let tip(body) = block(
  fill: rgb("#d5f5e3"), stroke: 1pt + rgb("#27ae60"),
  inset: 9pt, radius: 3pt, width: 100%,
  text(size: 9pt, body))

// ── States internes ───────────────────────────────────────────────────────────
// _apres-titre : passe à true après la page de titre (active header/footer)
#let _apres-titre = state("apres-titre", false)

// _partie-courante : label affiché dans le header (mis à jour par le document)
// Exemple : _partie-courante.update("Partie I — Introduction")
#let _partie-courante = state("partie-courante", "Préambule")

// _part-prefix : préfixe de numérotation de la partie courante ("I", "II", "A"…)
// Mis à jour par la macro _partie() du document. Exporté pour que les règles
// show outline.entry du template puissent l'utiliser (l'outline est rendu ici).
#let _part-prefix = state("part-prefix", "")

// Le pied de page ne tient qu'une ligne : une description de version, qui cumule
// les retouches du jour, y est coupée à douze mots ; le suivi des versions la garde entière.
#let _resume-version(description, mots: 12) = {
  let liste = description.split(" ").filter(m => m != "")
  if liste.len() <= mots { return description }
  liste.slice(0, mots).join(" ").trim(regex("[\s,;:.—–-]+$"), at: end) + " …"
}

// ── Gabarit principal ─────────────────────────────────────────────────────────
#let documentation_mdl(
  titre:               "Note technique",
  sous-titre:          "",
  societe:             "BET Regrain",
  slogan:              "Diagnostics structure du bâti existant",
  auteur:              "OLT",
  version:             "0.1",
  version-date:        "",
  version-description: "",
  version-history:     (),
  mots-cles:           (),
  doc-description:     "",
  // Chemin du logo, résolu depuis assets/templates/ — adapter si besoin
  logo:                "../images_fix/logos/canopee_logo.jpg",
  tdm-profondeur:      none,
  tdm-image:           none,
  // court: true — document d'une ou deux pages (facture, fiche) : ni page de titre,
  // ni suivi des versions, ni sommaire ; en-tête et pied dès la première page.
  court:               false,
  body,
) = {

  // Un « \n » dans le titre ou le sous-titre coupe la ligne du bandeau de titre seulement :
  // le pied de page et les métadonnées du PDF les lisent sur une ligne.
  let titre-ligne = if type(titre) == str { titre.replace("\n", " ") } else { titre }
  let sous-titre-ligne = if type(sous-titre) == str { sous-titre.replace("\n", " ") } else { sous-titre }

  set document(
    title:       titre-ligne,
    author:      auteur,
    keywords:    mots-cles,
    description: doc-description,
  )

  // ── Mise en page ─────────────────────────────────────────────────────────
  set page(
    paper: "a4",
    margin: (inside: 28mm, outside: 20mm, top: 26mm, bottom: 30mm),
    numbering: "1 / 1",
    number-align: right,

    header: context {
      if court or _apres-titre.at(here()) [
        #set text(9pt, font: "Atkinson Hyperlegible", fill: couleur-gris)
        #let partie-label = _partie-courante.at(here())
        #grid(
          columns: (auto, 1fr),
          align: (left + horizon, right + horizon),
          box(baseline: 10pt)[
            #image(logo, height: 1cm)
            #v(-1em)
            #h(4pt)
            #text(8pt, style: "italic")[#societe]
          ],
          align(right,
            stack(dir: ttb, spacing: 8pt,
              text(9pt)[#slogan],
              text(7.5pt, weight: "bold", fill: couleur-partie)[#partie-label],
            )
          ),
        )
        #line(length: 100%, stroke: 0.25pt + couleur-gris)
      ]
    },

    footer: context {
      let p     = counter(page).get().first()
      let total = counter(page).final().first()
      let phys  = here().page()
      if court or _apres-titre.at(here()) [
        #set text(8pt, font: "Atkinson Hyperlegible", fill: couleur-gris)
        #line(length: 100%, stroke: 0.25pt + couleur-gris)
        #v(0pt)
        #if calc.odd(phys) [
          #grid(columns: (1fr, auto), align: (left, right),
            [
              #text(weight: "bold")[#titre-ligne] \
              #text(style: "italic")[
                Version #version | #version-date#if version-description != "" [ | #_resume-version(version-description)]
              ]
            ],
            [#p / #total],
          )
        ] else [
          #grid(columns: (auto, 1fr), align: (left, right),
            [#p / #total],
            [#align(right)[#text(weight: "light")[#sous-titre-ligne]]],
          )
        ]
      ]
    },
  )

  // ── Texte ─────────────────────────────────────────────────────────────────
  set text(font: "Atkinson Hyperlegible", size: 12pt, lang: "fr")
  set par(justify: true, leading: 0.65em)

  // ── Tableaux ──────────────────────────────────────────────────────────────
  // Style repris de SENS-POLITIQUE_cabinet-261003.typ (03/10/2026) : filets gris,
  // en-tête bleu pâle en gras, lignes zébrées, 9 pt au fer à gauche.
  set table(
    inset:  6pt,
    stroke: 0.4pt + couleur-filet,
    fill:   (_, row) => if row == 0 { couleur-entete.lighten(85%) } else if calc.odd(row) { couleur-fond-alterne } else { white },
  )
  show table: set text(size: 9pt)
  show table: set par(justify: false)
  show table.cell.where(y: 0): set text(weight: "bold", fill: couleur-entete)

  // ── Figures ───────────────────────────────────────────────────────────────
  // Image à coins arrondis ; légende de la largeur de l'image, 10 pt, italique (03/10/2026).
  show figure.where(kind: image): it => layout(zone => {
    let corps = block(radius: 6pt, clip: true, it.body)
    let largeur = measure(corps, width: zone.width).width
    align(center, block(width: largeur, breakable: false, {
      corps
      v(-0.45em)
      set text(size: 10pt, style: "italic")
      set par(justify: false)
      it.caption
    }))
  })

  // ── Titres numérotés, numéro dans la marge gauche ─────────────────────────
  show outline: set heading(numbering: none)
  set heading(numbering: "1.1.")

  show heading.where(level: 1): it => {
    set text(20pt, fill: couleur-titre1, weight: "bold")
    v(1em)
    block(breakable: false)[
      #context [
        #if it.numbering != none {
          place(left, dx: -22mm,
            box(width: 19mm, align(right,
              text(20pt, fill: couleur-titre1, weight: "bold")[#counter(heading).display()]
            ))
          )
        }
        #grid(columns: (auto, 1fr), column-gutter: 0.5em, align: horizon,
          it.body,
          line(length: 100%, stroke: 1.5pt + couleur-titre1),
        )
      ]
      #v(0.5em)
    ]
  }

  show heading.where(level: 2): it => {
    set text(16pt, fill: couleur-titre2, weight: "bold")
    v(0.8em)
    block(breakable: false)[
      #context [
        #if it.numbering != none {
          place(left, dx: -22mm,
            box(width: 19mm, align(right,
              text(16pt, fill: couleur-titre2, weight: "bold")[#counter(heading).display()]
            ))
          )
        }
        #it.body
      ]
      #v(0.35em)
    ]
  }

  show heading.where(level: 3): it => {
    set text(14pt, fill: couleur-titre3, weight: "bold")
    v(0.6em)
    block(breakable: false)[
      #context [
        #if it.numbering != none {
          place(left, dx: -22mm,
            box(width: 19mm, align(right,
              text(14pt, fill: couleur-titre3, weight: "bold")[#counter(heading).display()]
            ))
          )
        }
        #it.body
      ]
      #v(0.25em)
    ]
  }

  // Niveau 4 : sans numéro, en couleur (03/10/2026).
  show heading.where(level: 4): it => {
    set text(12pt, fill: couleur-titre4, weight: "bold")
    v(0.5em)
    // Carré dans la marge, de la couleur du titre : il suit couleur-titre4.
    block(breakable: false, below: 0.6em, {
      place(left + horizon, dx: -3mm - 0.55em, square(size: 0.55em, fill: couleur-titre4))
      it.body
    })
    v(0.5em)
  }

  // ── Table des matières ─────────────────────────────────────────────────────
  // Les règles suivantes reconstruisent le numéro via _part-prefix.at(loc) et
  // counter(heading).at(loc) — c'est nécessaire car l'outline() est rendu ici
  // (scope du template), où _part-prefix.get() dans la fonction de numérotation
  // du document renverrait le préfixe de la position TDM (vide) et non celui
  // de chaque titre.
  show outline.entry.where(level: 1): it => {
    if it.element.numbering == none {
      // Bannières de partie — rendu par défaut, style marine
      v(0.9em, weak: true)
      set text(fill: couleur-partie, weight: "bold", size: 10.5pt)
      it
    } else {
      context {
        let loc = it.element.location()
        let p   = _part-prefix.at(loc)
        let n   = str(counter(heading).at(loc).first())
        let num = if p == "" { n + "." } else { p + "." + n }
        let pg  = str(counter(page).at(loc).first())
        set text(fill: couleur-titre1, weight: "bold")
        pad(left: 1.5em, grid(
          columns: (auto, 1fr, auto),
          align: (left + horizon, bottom, right + horizon),
          link(loc)[#num#h(0.5em)#it.element.body],
          it.fill,
          link(loc)[#pg],
        ))
      }
    }
  }
  show outline.entry.where(level: 2): it => context {
    let loc  = it.element.location()
    let p    = _part-prefix.at(loc)
    let nums = counter(heading).at(loc).map(str).join(".")
    let num  = if p == "" { nums + "." } else { p + "." + nums }
    let pg   = str(counter(page).at(loc).first())
    set text(fill: couleur-titre2)
    pad(left: 2.5em, grid(
      columns: (auto, 1fr, auto),
      align: (left + horizon, bottom, right + horizon),
      link(loc)[#num#h(0.5em)#it.element.body],
      it.fill,
      link(loc)[#pg],
    ))
  }
  show outline.entry.where(level: 3): it => context {
    let loc  = it.element.location()
    let p    = _part-prefix.at(loc)
    let nums = counter(heading).at(loc).map(str).join(".")
    let num  = if p == "" { nums + "." } else { p + "." + nums }
    let pg   = str(counter(page).at(loc).first())
    set text(fill: couleur-titre3, size: 9pt)
    pad(left: 3.5em, grid(
      columns: (auto, 1fr, auto),
      align: (left + horizon, bottom, right + horizon),
      link(loc)[#num#h(0.5em)#it.element.body],
      it.fill,
      link(loc)[#pg],
    ))
  }

  // ── Liens ─────────────────────────────────────────────────────────────────
  show link: it => {
    if type(it.dest) == str and (
      it.dest.starts-with("https://") or it.dest.starts-with("http://")
    ) {
      // Lien URL externe : bleu souligné
      set text(fill: couleur-titre1)
      underline(it)
    } else if type(it.dest) == location {
      // Lien par position (link(loc, ...)) — utilisé dans la TDM.
      // Rendu transparent : la couleur héritée du show outline.entry s'applique.
      it
    } else {
      // Renvoi interne par label (#link(<label>)[...]) : pointillé discret
      underline(stroke: (paint: black, dash: "dashed"), text(fill: black, it))
    }
  }

  if not court {
    // ══════════════════════════════════════════════════════════════════════════
    // PAGE DE TITRE
    // ══════════════════════════════════════════════════════════════════════════
    title-banner(
      title:         titre,
      subtitle:      if sous-titre != "" { sous-titre } else { none },
      bg-icons:      icon-list,
      icon-function: ti-icon,
      bg-color:      couleur-titre1.lighten(75%),
      accent-color:  couleur-titre1,
      bg-rotation:   -19deg,
      icon-size:     1cm,
      bg-repeat:     (cols: 35, rows: 15),
      height:        6.5cm,
      clip-inset:    (x: -10mm, y: -5mm),
      title-size:    3em,
      subtitle-size: 1.5em,
      v-space:       (top: -10mm, bottom: 1em),
    )

    // Suivi des versions : la courante en tête, surlignée, puis les antérieures (de la plus récente à la plus
    // ancienne, dans l'ordre de version-history). Le tableau se coupe d'une page à l'autre, en-tête répété : insécable,
    // un historique long débordait sur le pied de page (catalogue IRP, 01/11/2026).
    block(sticky: true, below: 0.6em, text(11pt, weight: "bold", fill: couleur-titre1)[Suivi des versions])
    {
      set text(size: 9pt)
      set par(justify: false)
      table(
        columns: (auto, auto, auto, 1fr),
        align:   (center + horizon, center + horizon, center + horizon, left),
        inset:   (x: 6pt, y: 4pt),
        table.header([*Version*], [*Date*], [*Auteur*], [*Modifications*]),
        ..([*#version*], [*#version-date*], [*#auteur*], [#version-description])
          .map(c => table.cell(fill: couleur-version, c)),
        ..version-history.map(v => (
          [#v.version], [#v.date], [#v.at("auteur", default: auteur)], [#v.description],
        )).flatten(),
      )
    }
    v(0.8em)
  }

  _apres-titre.update(true)

  if not court {
    if tdm-image != none {
      align(center)[#tdm-image]
      v(1em)
    }
    outline(title: "Sommaire", indent: auto, depth: tdm-profondeur)
    pagebreak()

    counter(page).update(1)
  }
  body
}
