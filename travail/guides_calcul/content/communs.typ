// communs.typ — réglages et macros du « Guide de contre-calcul des planchers », partagés par le fichier maître et par
// tous les fichiers de content/ :   #import "communs.typ": *
// Modèle : manuel_mdl.typ, repris du « Guide informatique du SGM » (SGM/guide-informatique-SGM, 21/12/2026).
//
// Aide-mémoire :
//   = Titre                une partie ; == un chapitre numéroté 2.3 ; === une fiche (#fiche) ; ==== une section
//   #nature("comprendre")  étiquette de la section qui suit : "comprendre", "methode", "fil-rouge", "reference"
//   #fiche[Titre] <f-cle>  fiche méthode, numérotée 2.3.1 ; renvoi : « fiche #numero-de(<f-cle>) »
//   #projet[Titre]         le cas fil rouge de la partie (« Atelier de la Combe 2.4 »), en couleur au sommaire
//   #calcul-developpe($grandeur$, $formule$, $valeurs$, $résultat$, lab: "eq-cle")   calcul pas à pas ; seul un
//                          calcul étiqueté reçoit un numéro (equate, number-mode: "label") ; renvoi (@eq-cle)
//   #verdict-calcul([…], taux, ok)                    conclusion d'une vérification (taux de travail)
//   #n(x, d: 2)            nombre à la française (virgule, espace fine) ; #u(x, "kN", d: 1) avec son unité ;
//                          les deux rendent une chaîne, utilisable aussi dans les formules : $Q = #u(20, "kN", d: 0)$
//   #D                     les données et résultats du fil rouge (travail/guides_calcul/donnees/fil_rouge.json, écrit par
//                          travail/outils/fil_rouge.py) : aucun chiffre du fil rouge n'est tapé à la main
//   #numero-de(<p-dallage>)  renvoi, même vers un autre guide ; #vers(<p-dallage>)[texte] ; #formule-de(<eq-mrd>)
//   #vous-etes-ici(<p-dallage>)  bandeau de situation, sous le titre d'une partie ; #fourchettes(…)  barres de taux
//   #croquis("a_angle", [légende])                    croquis ezdxf (travail/outils/croquis.py), en SVG
//   #en-clair[…], #attention[…], #astuce[…], #norme[…], #a-verifier   encadrés et marque « à vérifier »

#import "../../assets/templates/manuel_mdl.typ": *
#import "@preview/fletcher:0.6.0": diagram, node, edge

#let projet = projet.with(prefixe: "Atelier de la Combe ")

// ---- Métadonnées --------------------------------------------------------------------------------------------------
// Un fichier inclus ne voit pas les variables du fichier maître : on relit le bloc #metadata(meta) <pdfmeta>.
//   #champ-meta("version")  un champ du bloc ; #auteurs  la liste des auteurs (« A, B et C »)
#let champ-meta(cle) = context query(<pdfmeta>).first().value.at(cle)
#let auteurs = context query(<pdfmeta>).first().value.auteurs.join(", ", last: " et ")

// ---- Calculs ------------------------------------------------------------------------------------------------------
// calcul-developpe (redéfini) : sur une seule ligne « grandeur = formule = valeurs = résultat » quand elle tient dans
// 85 % de la largeur du texte, sinon empilé comme dans le modèle (une étape par ligne, alignées sur « = »).
#let _calcul-modele = calcul-developpe
#let calcul-developpe(grandeur, formule, valeurs, resultat, lab: none) = layout(taille => {
  let essai = $#souligne-calcul(grandeur) = #formule = #valeurs = #pastille-calcul(resultat)$
  if measure(essai).width <= 0.85 * taille.width {
    let numero = if lab != none { label(lab) }
    math.equation(block: true, ($#souligne-calcul(grandeur) = #formule = #valeurs = #pastille-calcul(resultat) #numero$).body)
  } else {
    _calcul-modele(grandeur, formule, valeurs, resultat, lab: lab)
  }
})

// formule littérale d'une fiche méthode : « grandeur = expression », puis, en petit et en gris, ce qu'elle donne,
// la condition ou les définitions annexes (avec), et le sens et l'unité de chaque symbole (ou : ((symbole, sens, unité), …)).
#let formule(grandeur, expression, donne: none, avec: none, ou: (), lab: none) = {
  let numero = if lab != none { label(lab) }
  math.equation(block: true, ($#souligne-calcul(grandeur) = #expression #numero$).body)
  let morceaux = ()
  if donne != none { morceaux.push([*#donne*]) }
  if avec != none { morceaux.push([avec #avec]) }
  if ou.len() > 0 { morceaux.push([où ] + ou.map(((s, sens, unite)) => [#s #sens#if unite != none [ (#unite)]]).join([ ; ])) }
  if morceaux.len() > 0 {
    block(above: 0.45em, below: 1.2em, width: 100%, align(center, text(size: 0.85em, fill: luma(95), morceaux.join([. ]) + [.])))
  }
}

// ---- Données du fil rouge -------------------------------------------------------------------------------------
#let D = json("../donnees/fil_rouge.json")
#let EX = json("../donnees/exercices.json")
#let INV = json("../donnees/investigations.json")   // carottes, étalonnage, aciers, emplacements (investigations.py)
#let MZ = json("../donnees/mezzanine.json")          // la mezzanine en trois états (mezzanine.py)
#let ET = json("../donnees/etats_ac.json")           // poutrelles et dallage en trois états (etats_ac.py)
#let signe(x) = if x > 0.005 { "+\u{202F}" } else if x < -0.005 { "−\u{202F}" } else { "" }
#let PO = json("../donnees/portance.json")           // portance du sol, pénétromètres (portance.py)
#let haut(x) = calc.ceil(x * 10 - 0.0001) / 10          // seuil de qd, arrondi du côté de la sécurité
#let CP = json("../donnees/complements.json")        // chariots, pieds inégaux, ancrage, remblai (complements.py)
#let PT = json("../donnees/poteaux.json")            // poteaux, semelles, descente de charges (poteaux.py)
#let AT = json("../donnees/atelier.json")            // géométrie de l'atelier (atelier.py), commune aux plans et à la maquette
// relevés saisis dans releves/Releves_Combe.xlsx, exportés par « just releves » : une ligne = un dictionnaire de textes
#let releves(onglet) = csv("../donnees/releves/" + onglet + ".csv", row-type: dictionary)
#let etoiles(n) = text(fill: rgb("#b5651d"), "★" * n + "☆" * (3 - n))
// nombre à la française : virgule décimale, espace fine insécable entre les milliers
#let n(v, d: 2) = {
  let s = str(calc.round(calc.abs(v), digits: d))
  let (ent, dec) = if "." in s { s.split(".") } else { (s, "") }
  if d > 0 { dec = dec + "0" * (d - dec.len()) }
  let groupes = ()
  let reste = ent
  while reste.len() > 3 { groupes.insert(0, reste.slice(reste.len() - 3)); reste = reste.slice(0, reste.len() - 3) }
  groupes.insert(0, reste)
  (if v < 0 { "−" } else { "" }) + groupes.join("\u{202F}") + if d > 0 { "," + dec } else { "" }
}
#let u(v, unite, d: 2) = n(v, d: d) + "\u{202F}" + unite
// taux de travail : vert s'il ne dépasse pas 1, rouge sinon
#let taux(t, d: 2) = if t <= 1 { text(fill: rgb("#2e7d5b"), weight: "semibold", n(t, d: d)) } else { text(fill: calcul-rouge, weight: "semibold", n(t, d: d)) }
#let verdict(texte, t, d: 2) = verdict-calcul(texte, n(t, d: d), t <= 1)

// ---- Croquis -------------------------------------------------------------------------------------------------------
// cadre léger autour des croquis : il sépare les annotations du dessin de la légende. largeur : celle du dessin, sans
// changement d'échelle ; la marge intérieure s'y ajoute, dans la limite de la largeur du texte.
#let cadre-croquis(largeur, corps) = layout(taille => {
  let marge = 7pt
  let l = calc.min(float(largeur) * taille.width, taille.width - 2 * marge)
  box(stroke: 0.5pt + luma(195), radius: 3pt, inset: marge, box(width: l, corps))
})
#let croquis(nom, legende, largeur: 100%) = figure(cadre-croquis(largeur, image("../images/croquis/" + nom + ".svg", width: 100%)), caption: legende, kind: image, supplement: [Fig.])
// Vue de la maquette Rhino (travail/outils/atelier_3d.py)
#let vue3d(nom, legende, largeur: 100%) = figure(image("../images/vues3d/" + nom + ".png", width: largeur), caption: legende, kind: image, supplement: [Fig.])
// Photo d'ouvrage (Wikimedia Commons…) : version compressée images/<nom>_c.<ext>, repères optionnels
// notes : ((x, y, texte), …) en fractions de la largeur et de la hauteur de l'image ; credit : auteur, licence
// taille : largeur (part de la colonne) ou hauteur (ex. 5cm) ; elle se règle ici, jamais dans le fichier image
#let photo(fichier, legende, credit, notes: (), largeur: 100%, hauteur: auto) = figure(kind: image, supplement: [Fig.],
  caption: [#legende #text(size: 0.85em)[(#credit)]],
  box(width: if hauteur == auto { largeur } else { auto }, {
    if hauteur == auto { image("../images/" + fichier, width: 100%) } else { image("../images/" + fichier, height: hauteur) }
    for (x, y, t) in notes {
      place(top + left, dx: x * 100%, dy: y * 100%, move(dx: -4pt, dy: -4pt, {
        box(width: 8pt, height: 8pt, radius: 4pt, fill: rgb("#c0392b"), stroke: 1.2pt + white)
        h(3pt)
        box(fill: white.transparentize(10%), inset: (x: 4pt, y: 2pt), radius: 2pt, text(size: 8pt, weight: "bold", t))
      }))
    }
  }))
#let courbe(nom, legende, largeur: 100%) = figure(cadre-croquis(largeur, image("../images/courbes/" + nom + ".svg", width: 100%)), caption: legende, kind: image, supplement: [Fig.])

// ---- Nature des sections (Diátaxis) -----------------------------------------------------------------------------
#let NATURES = (
  comprendre: (nom: [Comprendre], teinte: rgb("#5e35b1")),
  methode:    (nom: [Méthode],    teinte: rgb("#0d756a")),
  fil-rouge:  (nom: [Fil rouge : atelier de la Combe], teinte: rgb("#c0392b")),
  reference:  (nom: [Référence],  teinte: rgb("#2b3440")),
  renfort:    (nom: [Renforts],   teinte: rgb("#1976d2")),
)
#let nature(cle) = {
  let m = NATURES.at(cle)
  block(above: 1.6em, below: 0.7em, sticky: true, box(fill: m.teinte, radius: 50%, inset: (x: 0.6em, y: 0.35em),
    text(font: theme.police-mono, size: 7pt, weight: "semibold", tracking: 0.06em, fill: white, upper(m.nom))))
}

// ---- Encadrés ------------------------------------------------------------------------------------------------------
#let encart(etiquette-texte, encre, fond, body) = block(width: 100%, breakable: true, above: 1em, below: 1em,
  inset: 9pt, radius: 2pt, fill: fond, stroke: (left: 3pt + encre), {
    text(font: theme.police-mono, size: 0.8em, weight: "semibold", tracking: 0.06em, fill: encre, upper(etiquette-texte))
    h(0.6em)
    body
  })
#let en-clair = encart.with([En clair], rgb("#5e35b1"), rgb("#f3effa"))
#let attention = encart.with([Attention], rgb("#b52a2a"), rgb("#fbeeee"))
#let astuce = encart.with([Astuce], rgb("#1976d2"), rgb("#edf4fc"))
#let en-30-secondes = encart.with([En 30 secondes], rgb("#2e7d5b"), rgb("#edf6f1"))
#let norme = encart.with([Ce que dit le texte], rgb("#8a6d1e"), rgb("#faf5e8"))
// lecture à deux profondeurs : l'encadré « Pour le spécialiste » peut être sauté sans perdre le fil
#let specialiste = encart.with([Pour le spécialiste], rgb("#2b3440"), rgb("#f1f3f5"))
#let erreur-classique = encart.with([Erreur classique], rgb("#b5651d"), rgb("#fdf4ec"))
#let a-verifier = text(fill: rgb("#b5651d"), size: 0.85em, weight: "semibold")[⚠ à vérifier]

// Colophon : cadre en pointillé, en fin de document
#let colophon(corps) = block(width: 100%, inset: 12pt, radius: 3pt, stroke: (paint: luma(110), thickness: 0.9pt, dash: "dotted"), corps)

#let vert = rgb("#2e7d5b")
#let rouge = rgb("#b52a2a")
#let faire-eviter(faire: (), eviter: ()) = block(width: 100%, breakable: false, above: 1em, below: 1.2em, grid(
  columns: (1fr, 1fr), column-gutter: 0.8em, inset: 8pt,
  fill: (x, y) => if x == 0 { vert.lighten(90%) } else { rouge.lighten(92%) },
  stroke: (x, y) => 0.6pt + if x == 0 { vert } else { rouge },
  {
    text(font: theme.police-mono, size: 0.8em, weight: "semibold", fill: vert)[✓ À FAIRE]
    v(0.2em)
    set list(marker: text(fill: vert, "✓"))
    list(..faire)
  },
  {
    text(font: theme.police-mono, size: 0.8em, weight: "semibold", fill: rouge)[✗ À ÉVITER]
    v(0.2em)
    set list(marker: text(fill: rouge, "✗"))
    list(..eviter)
  },
))

#let en-une-phrase(body) = block(width: 100%, breakable: false, above: 0.6em, below: 1em, inset: (x: 12pt, y: 9pt),
  radius: rayon, fill: rgb("#5e35b1").lighten(88%), stroke: 1pt + rgb("#5e35b1"), {
    text(font: theme.police-mono, size: 0.8em, weight: "semibold", tracking: 0.06em, fill: rgb("#5e35b1"))[L'IDÉE EN UNE PHRASE]
    v(0.25em)
    text(weight: "semibold", body)
  })
#let mots(..lignes) = block(width: 100%, above: 0.8em, below: 1em, {
  text(font: theme.police-mono, size: 0.8em, weight: "semibold", tracking: 0.06em, fill: rgb("#5e35b1"))[LES MOTS À RETENIR]
  v(0.2em)
  tableau(colonnes: (auto, 1fr), entete: ([Mot], [Ce qu'il veut dire]), ..lignes.pos().map(((m, d)) => ([*#m*], d)).flatten())
})

// ---- La collection ---------------------------------------------------------------------------------------------------
// Six guides, décrits dans donnees/guides.json : nom, fichier, couverture, parties. Une étiquette absente de ce guide est
// cherchée dans les autres (donnees/renvois.json, écrit par travail/outils/renvois.py) : le renvoi ouvre l'autre PDF à la bonne page.
#let COLLECTION = json("../donnees/guides.json")
#let GUIDES = COLLECTION.guides
#let RENVOIS = json("../donnees/renvois.json")
#let ailleurs(cle, corps) = {
  let e = RENVOIS.at(cle, default: none)
  if e == none { text(fill: red, weight: "bold")[??] } else { link(GUIDES.at(e.guide).fichier + ".pdf#page=" + str(e.page), if corps == auto [#e.numero (guide #GUIDES.at(e.guide).court)] else { corps }) }
}
#let numero-de(cible) = context {
  let r = query(cible)
  if r.len() == 0 { ailleurs(str(cible), auto) } else {
    let h = r.first()
    link(cible, numbering(h.numbering, ..counter(heading).at(h.location())))
  }
}
// même chose avec un texte au choix : #vers(<p-dallage>)[le dallage]
#let vers(cible, corps) = context if query(cible).len() == 0 { ailleurs(str(cible), corps) } else { link(cible, corps) }
// numéro d'une formule, de ce guide ou d'un autre : #formule-de(<eq-mrd>)
#let formule-de(cible) = context if query(cible).len() == 0 { ailleurs(str(cible), auto) } else { ref(cible) }
// à la fin de chaque guide : la liste de ses étiquettes, avec numéro et page
#let publier-renvois() = context [#metadata(
  query(heading).filter(h => h.has("label") and h.numbering != none).map(h => (str(h.label), str(numbering(h.numbering, ..counter(heading).at(h.location()))), h.location().page()))
  + query(figure).filter(e => e.has("label") and str(e.label).starts-with("eq-")).map(e => (str(e.label), "(" + str(e.counter.at(e.location()).first()) + ")", e.location().page()))
) <renvois>]

// ---- Où suis-je ? ---------------------------------------------------------------------------------------------------
// parties de chaque guide : (étiquette, nom court, planchers de l'atelier concernés), dans donnees/guides.json
#let guide-de(cible) = GUIDES.pairs().find(((k, g)) => g.parties.any(p => p.at(0) == str(cible)))
// coupe de l'atelier : A dallage, B mezzanine, C bureaux ; les planchers de la partie sont en couleur
#let coupe-atelier(actifs, l: 170pt) = box(width: l, height: l * 0.46, {
  let k = l / 170pt
  let c(z) = if z in actifs { theme.accent } else { luma(190) }
  let r(x, y, w, h, coul) = place(top + left, dx: x * k * 1pt, dy: y * k * 1pt, rect(width: w * k * 1pt, height: h * k * 1pt, fill: coul, stroke: none))
  let t(x, y, w, corps, z) = place(top + left, dx: x * k * 1pt, dy: y * k * 1pt, box(width: w * k * 1pt, align(center, text(size: 6.5pt * k, weight: if z in actifs { "bold" } else { "regular" }, fill: if z in actifs { theme.accent-encre } else { luma(130) }, corps))))
  let trait = 0.6pt + luma(150)
  place(top + left, dx: 0pt, dy: 0pt, polygon(stroke: trait, fill: luma(250), (0pt, 58pt * k), (0pt, 14pt * k), (56pt * k, 3pt * k), (112pt * k, 14pt * k), (112pt * k, 58pt * k)))
  place(top + left, polygon(stroke: trait, fill: luma(250), (112pt * k, 58pt * k), (112pt * k, 10pt * k), (170pt * k, 10pt * k), (170pt * k, 58pt * k)))
  r(0, 58, 170, 1, luma(150))
  r(1, 55, 54, 5, c("A"))                                                                 // A : dallage posé sur le sol
  for x in (62, 104) { r(x, 36, 4, 22, c("B")) }                                          // B : poteaux, poutre et dalle
  r(58, 28, 53, 4, c("B")); for x in (62, 83, 104) { r(x, 32, 4, 5, c("B")) }
  r(112, 10, 3, 48, luma(175)); r(167, 10, 3, 48, luma(175))                              // C : murs
  r(115, 28, 52, 1.6, c("C"))                                                             // table de compression
  r(115, 29.6, 52, 4.4, c("C").lighten(72%))                                              // entrevous : leur sous-face est au niveau de celle des poutrelles
  for i in range(6) { r(118.8 + i * 8.6, 29.6, 1.4, 4.4, c("C")); r(117.6 + i * 8.6, 32.9, 3.8, 1.1, c("C")) }   // poutrelles : âme, puis talon mince
  t(0, 64, 56, [dallage], "A"); t(56, 64, 56, [dalle sur poutres], "B"); t(112, 64, 58, [poutrelles], "C")
})
// bandeau d'ouverture d'une partie : les parties de ce guide, puis les autres guides ; chaque case est un lien
#let vous-etes-ici(cible) = {
  let (cle, g) = guide-de(cible)
  let coul = rgb(g.couleur)
  let ici = g.parties.find(p => p.at(0) == str(cible))
  let case(corps, plein: false, teinte: coul) = box(fill: if plein { teinte } else { teinte.lighten(86%) }, radius: 4pt, inset: (x: 4pt, y: 3pt), text(size: 6.8pt, weight: if plein { "bold" } else { "regular" }, fill: if plein { white } else { teinte.darken(35%) }, corps))
  let rang(titre, cases) = { set par(leading: 0.45em); text(font: theme.police-mono, size: 6.8pt, weight: "semibold", fill: coul.darken(35%), upper(titre)); linebreak(); cases.join(h(3pt)) }
  let dans = rang([#g.nom : vous lisez ce guide], g.parties.map(p => {
    let l = label(p.at(0))
    context { let r = query(l); let corps = case(plein: p == ici)[#if r.len() > 0 { counter(heading).at(r.first().location()).first() } #p.at(1)]; if r.len() > 0 { link(r.first().location(), corps) } else { corps } }
  }))
  let autres = rang([Les autres guides], GUIDES.pairs().filter(((k, _)) => k != cle).map(((k, a)) => link(a.fichier + ".pdf", case(teinte: rgb(a.couleur), a.court))))
  block(width: 100%, breakable: false, above: 0.6em, below: 1.2em, inset: 8pt, radius: rayon, stroke: 0.6pt + luma(205),
    if ici.at(2) == "" { stack(spacing: 7pt, dans, autres) } else { grid(columns: (auto, 1fr), column-gutter: 12pt, align: horizon, coupe-atelier(ici.at(2), l: 150pt), stack(spacing: 7pt, dans, autres)) })
}
// la collection en grand, dans l'introduction du guide d'investigations
#let la-collection() = figure(kind: image, supplement: [Fig.], caption: [Les six guides. Un clic ouvre le guide, si les PDF restent dans le même dossier, sans changer de nom.],
  grid(columns: (1fr, 1fr, 1fr), gutter: 8pt, ..GUIDES.values().map(g => link(g.fichier + ".pdf", block(width: 100%, height: 4.4cm, radius: 6pt, clip: true, stroke: 0.8pt + rgb(g.couleur), {
    block(width: 100%, fill: rgb(g.couleur), inset: 5pt, below: 0pt, text(fill: white, size: 0.85em, weight: "bold", g.nom))
    block(width: 100%, height: 1fr, inset: 5pt, above: 0pt, align(center + horizon, image("../../" + g.vue, height: 100%, fit: "contain")))
  })))))

// bandeau de fin de partie : #suite(<t-visite>)[pourquoi y aller] ; tout le bandeau est cliquable
#let suite(cible, corps) = {
  let (cle, g) = guide-de(cible)
  let p = g.parties.find(p => p.at(0) == str(cible))
  let bande(num) = block(width: 100%, breakable: false, inset: (x: 11pt, y: 8pt), radius: rayon, fill: theme.accent.lighten(86%), stroke: 0.6pt + theme.accent,
    grid(columns: (1fr, auto), column-gutter: 10pt, align: horizon,
      { set text(fill: black); text(size: 0.78em, weight: "semibold", fill: theme.accent-encre, [LA SUITE]); linebreak(); [*Partie #num · #p.at(1)* : #corps] },
      text(font: theme.police-signes, size: 1.5em, fill: theme.accent)[→]))
  v(0.6em)
  context { let r = query(cible); if r.len() > 0 { link(r.first().location(), bande(counter(heading).at(r.first().location()).first())) } else { ailleurs(str(cible), bande[#RENVOIS.at(str(cible), default: (numero: "?")).numero du guide #g.court]) } }
}

// fiche réflexe : une page à emporter, en fin de partie de terrain
#let reflexe(titre, relever, calculer, reperes, pieges) = block(breakable: false, width: 100%, above: 1.2em, below: 1.5em, {
  block(below: 0.6em, text(size: 1.25em, weight: "bold", fill: theme.accent, titre))
  grid(columns: (1fr, 1fr), column-gutter: 0.9em, row-gutter: 0.9em,
    ..((([Relever], relever), ([Calculer], calculer), ([Repères du fil rouge], reperes), ([Pièges], pieges)).map(((t, c)) =>
      block(width: 100%, inset: 8pt, radius: 4pt, fill: luma(246), stroke: 0.5pt + luma(200), {
        text(size: 0.8em, weight: "semibold", tracking: 0.06em, fill: luma(80), upper(t))
        v(0.2em)
        set text(size: 0.92em)
        c
      }))))
})

// ---- Fourchettes ----------------------------------------------------------------------------------------------------
// donnees/dossier_Combe.json, écrit par travail/outils/dossier.py : valeur retenue, fourchette probable, extrêmes
#let DO = json("../donnees/dossier_Combe.json")
#let COUL = (passe: rgb("#2e7d5b"), doute: rgb("#c77700"), refus: rgb("#b52a2a"))
#let mot-verdict(r) = text(fill: COUL.at(r.verdict), weight: "bold", if r.verdict == "passe" and r.pire > 1 [passe, sauf si\ tout est défavorable] else if r.verdict == "passe" [passe] else if r.verdict == "refus" [ne passe pas] else if r.t <= 1 [à confirmer] else [refusé, à moins\ de mieux mesurer])
#let barre-taux(r, maxi: 2.0) = box(width: 100%, height: 15pt, {
  let x(v) = calc.min(v, maxi) / maxi * 100%
  let coul = COUL.at(r.verdict)
  place(left + horizon, rect(width: x(1), height: 11pt, fill: COUL.passe.lighten(88%)))
  place(left + horizon, dx: x(1), rect(width: 100% - x(1), height: 11pt, fill: COUL.refus.lighten(90%)))
  place(left + horizon, dx: x(r.mieux), line(length: x(r.pire) - x(r.mieux), stroke: 0.7pt + coul))
  place(left + horizon, dx: x(r.bas), rect(width: calc.max(x(r.haut) - x(r.bas), 1%), height: 5pt, radius: 1.5pt, fill: coul.lighten(45%)))
  place(left + top, dx: x(1), line(angle: 90deg, length: 15pt, stroke: 1.1pt + black))
  if r.t <= maxi { place(left + horizon, dx: x(r.t) - 3pt, circle(radius: 3pt, fill: coul, stroke: 0.8pt + white)) } else { place(right + horizon, dx: 5pt, text(font: theme.police-signes, size: 7pt, fill: coul)[▶]) }
})
#let NOM-OBJET = (machine: [Presse], stockage: [Îlot], present: [Aujourd'hui], profil: [Presse sur profilés])
#let fourchettes(verifs, objets: true, noms: NOM-OBJET, reperes: false) = block(width: 100%, breakable: false, above: 0.8em, below: 0.8em, {
  set text(size: 0.86em)
  table(columns: (1.35fr, 1.5fr, 2.6em, 1.05fr), inset: (x: 5pt, y: 3.5pt), align: (left + horizon, left + horizon, right + horizon, left + horizon), stroke: (x, y) => (bottom: 0.4pt + luma(215)),
    table.header([*Vérification*], [#text(size: 0.85em, fill: luma(90))[0 #h(1fr) *1 : la limite* #h(1fr) 2]], [*Taux*], [*Verdict*]),
    ..verifs.map(r => ([#if reperes [*#r.id* · ]#if objets [#noms.at(r.objet), ]#r.nom : #r.critere], barre-taux(r), [#n(r.t)], mot-verdict(r))).flatten())
})
#let lire-barre = [Point : taux avec les valeurs retenues. Barre : là où se trouve probablement le vrai taux. Trait fin : tout du même côté à la fois. Trait noir : la limite.]
// ce qu'il faut mesurer : la grandeur dont le doute pèse le plus, pour chaque vérification douteuse
#let a-mesurer(verifs) = {
  let d = verifs.filter(r => r.verdict == "doute")
  if d.len() > 0 {
    let vus = ()
    let lignes = ()
    for r in d {
      let e = r.decisif
      if e.nom not in vus {
        vus.push(e.nom)
        let siennes = d.filter(q => q.decisif.nom == e.nom)
        lignes += ([*#upper(e.nom.first())#e.nom.slice(e.nom.first().len())*], [#siennes.map(q => [#lower(q.nom), #lower(q.critere) : #n(q.decisif.bas) à #n(q.decisif.haut)]).join([ ; ])], [#e.mesure])
      }
    }
    tableau(colonnes: (1fr, 1.5fr, 1.5fr), entete: ([Ce qui fait douter], [Effet, seul, sur le taux], [Ce qui lève le doute]), ..lignes)
  }
}

// ---- Tableau de données d'entrée : (grandeur, valeur, origine) ------------------------------------------------
#let donnees(..lignes) = tableau(colonnes: (1.3fr, auto, 1.6fr), entete: ([Grandeur], [Valeur], [Origine]), ..lignes.pos().flatten())

// « Testez-vous » : énoncés en fin de partie, corrigés en annexe (renvoi par étiquette)
#let testez-vous(..items) = block(width: 100%, above: 1.4em, below: 1.2em, inset: 10pt, radius: 4pt, stroke: 0.8pt + rgb("#2e7d5b"), fill: rgb("#f6fbf8"), {
  text(weight: "bold", fill: rgb("#2e7d5b"), tracking: 0.05em, upper[Testez-vous])
  h(0.6em)
  text(size: 0.85em, fill: luma(90))[corrigés en annexe #numero-de(<an-corriges>) ; résultats calculés par le programme du guide]
  v(0.3em)
  enum(..items.pos())
})

#import "@preview/cmarker:0.1.10"

// Textes courants, en Markdown : travail/guides_calcul/textes/<fichier>.md, un titre « ## clé » par passage (mode d'emploi : textes/LISEZMOI.md).
//   #let texte = lire-textes(read("../textes/<fichier>.md")), puis #texte("clé") à la place du passage
//   {numero:p-dallage} : numéro d'une partie, même dans un autre guide ; {source:dtu133-2005} : renvoi à la bibliographie
#let lire-textes(brut) = {
  let passages = (:)
  for p in ("\n" + brut.replace("\r\n", "\n")).split("\n## ").slice(1) {
    let i = p.position("\n")
    assert(p.slice(0, i) not in passages, message: "textes : clé en double, « " + p.slice(0, i) + " »")
    passages.insert(p.slice(0, i), p.slice(i + 1).trim())
  }
  cle => {
    assert(cle in passages, message: "textes : passage absent, « " + cle + " »")
    let t = passages.at(cle).replace(regex("\\{numero:([\\w-]+)\\}"), m => "<!--raw-typst #numero-de(<" + m.captures.at(0) + ">)-->").replace(regex("\\{source:([\\w-]+)\\}"), m => "<!--raw-typst #ref(<" + m.captures.at(0) + ">)-->")
    cmarker.render(t, scope: (numero-de: numero-de))
  }
}

// ---- Chapitres tirés du site (content/site/, écrits par travail/outils/chapitres_site.mjs) ----------------------------
#let ouverture-site(page, chapeau, titre, normes) = {
  text(size: 1.1em, weight: "semibold", chapeau)
  figure(image("../../ouvrages_3d/" + page + ".png", height: 6.4cm, fit: "contain"), caption: [En orange, la pièce étudiée. Dessin de principe.], kind: image, supplement: [Fig.])
  block(width: 100%, inset: 8pt, radius: 4pt, fill: luma(246), text(size: 0.85em)[*Textes suivis :* #normes. Ce chapitre reprend la page « #titre » du site CalcDiag, #link("https://regrain.fr/calcdiag/" + page + "/"), où l'on saisit ses propres valeurs : « la page » désigne donc cette page.])
}
#let formule-site(nom, corps) = block(width: 100%, breakable: false, above: 0.9em, below: 0.9em, inset: (x: 11pt, y: 8pt), stroke: (left: 2.5pt + theme.accent), fill: luma(248), {
  text(size: 0.85em, fill: luma(90), nom); linebreak(); corps
})
// Formule, données et application numérique côte à côte (travail/outils/donnees_formules.mjs)
#let calculs-site(lignes) = {
  set text(size: 0.88em)
  set par(justify: false)
  show table.cell.where(y: 0): strong
  table(columns: (1.2fr, 1.15fr, 1.15fr), inset: (x: 7pt, y: 6pt), align: left + top, stroke: (x, y) => (bottom: 0.4pt + luma(215), left: if x == 0 { 2.5pt + theme.accent }), fill: (x, y) => if y == 0 { theme.fond-entete } else if x == 0 { luma(248) },
    table.header([Formule], [Données], [Application numérique]),
    ..lignes.map(((nom, formule, donnees, calcul, resultat)) => (
      table.cell(breakable: false, { text(size: 0.92em, fill: luma(90), nom); linebreak(); formule }), table.cell(breakable: false, donnees), table.cell(breakable: false, { calcul; linebreak(); resultat }))).flatten())
}
#let astuce-exemple = encart.with([Exemple], rgb("#8a6d1e"), rgb("#faf5e8"))
#let dessin-site(fichier, legende) = figure(cadre-croquis(88%, layout(l => { let i = image("../images/site/" + fichier); let t = measure(i); let k = calc.min(l.width / t.width, 6.6cm / t.height); align(center, image("../images/site/" + fichier, width: t.width * k)) })), caption: legende, kind: image, supplement: [Fig.])
#let donnees-site(lignes) = {
  set text(size: 0.88em)
  tableau(colonnes: (1.4fr, 0.9fr, 2fr), entete: ([Donnée], [Valeur], [Origine]), ..lignes.flatten())
}
#let calcul-site(lignes) = {
  set text(size: 0.88em)
  table(columns: (1.2fr, 2.3fr, auto), inset: (x: 5pt, y: 5pt), stroke: (x, y) => (bottom: 0.4pt + luma(215)), align: (left, left, right),
    ..lignes.map(l => if "titre" in l { (table.cell(colspan: 3, fill: theme.fond-entete, strong(l.titre)),) } else { (l.nom, { l.formule; if l.valeurs != [] { linebreak(); text(fill: luma(95), l.valeurs) } }, strong(l.resultat)) }).flatten())
}
#let verifs-site(lignes) = tableau(colonnes: (1.5fr, 1.3fr, 1.2fr, auto), entete: ([Vérification], [Article], [Valeur et limite], [Taux]), ..lignes.map(((a, b, c, t)) => (a, b, c, taux(t))).flatten())

// ---- Couverture et réglages d'un guide ---------------------------------------------------------------------------------
#let couverture(cle) = {
  let g = GUIDES.at(cle)
  let coul = rgb(g.couleur)
  set text(font: "Satoshi")
  set par(justify: false)
  let bande = 11.2cm
  place(top + left, rect(width: 21cm, height: bande, fill: gradient.linear(coul.darken(22%), coul, angle: 25deg), stroke: none))
  // papier quadrillé, comme une feuille de calcul
  for i in range(1, 42) { place(top + left, dx: i * 0.5cm, line(angle: 90deg, length: bande, stroke: (if calc.rem(i, 4) == 0 { 0.5pt } else { 0.25pt }) + white.transparentize(78%))) }
  for i in range(1, 23) { place(top + left, dy: i * 0.5cm, line(length: 21cm, stroke: (if calc.rem(i, 4) == 0 { 0.5pt } else { 0.25pt }) + white.transparentize(78%))) }
  place(top + left, dx: 1.8cm, dy: 1.5cm, image("../../assets/logo/logo_calcdiag_blanc.svg", height: 1.05cm))
  place(top + right, dx: -1.8cm, dy: 1.75cm, text(9pt, font: theme.police-mono, fill: white)[Version #COLLECTION.version du #COLLECTION.date_texte])
  place(top + left, dx: 1.8cm, dy: 3.9cm, block(width: 17.4cm, {
    box(fill: white, radius: 3pt, inset: (x: 9pt, y: 6pt), text(12.5pt, weight: "bold", tracking: 0.14em, fill: coul.darken(15%), upper(g.genre)))
    v(0.75cm, weak: true)
    text(if g.nom.len() > 26 { 38pt } else { 50pt }, weight: "bold", fill: white, { set par(leading: 0.25em); g.nom })
    v(0.8cm, weak: true)
    block(width: 15.5cm, text(12.5pt, fill: white, { set par(leading: 0.55em); g.sous_titre }))
  }))
  place(top + center, dy: bande + 0.5cm, block(width: 17.4cm, height: 9.2cm, align(center + horizon, image("../../" + g.vue, height: 100%, width: 100%, fit: "contain"))))
  place(bottom + center, dy: -3.9cm, block(width: 17.4cm, grid(columns: g.vignettes.map(_ => 1fr), column-gutter: 8pt, ..g.vignettes.map(v => block(width: 100%, height: 3.1cm, radius: 5pt, stroke: 0.6pt + luma(205), inset: 6pt, align(center + horizon, image("../../ouvrages_3d/" + v + ".png", height: 100%, width: 100%, fit: "contain")))))))
  place(bottom + left, dx: 1.8cm, dy: -1.3cm, block(width: 17.4cm, {
    text(7.5pt, font: theme.police-mono, tracking: 0.1em, fill: luma(90))[LA COLLECTION]
    v(0.25em, weak: true)
    GUIDES.pairs().map(((k, a)) => box(fill: if k == cle { rgb(a.couleur) } else { rgb(a.couleur).lighten(84%) }, radius: 3pt, inset: (x: 7pt, y: 5pt), text(9pt, weight: if k == cle { "bold" } else { "medium" }, fill: if k == cle { white } else { rgb(a.couleur).darken(30%) }, a.court))).join(h(4pt))
    v(0.7em, weak: true)
    text(7.5pt, fill: luma(90))[Guide de travail : il ne remplace pas la note d'un ingénieur structure. Aucun ingénieur structure n'a encore relu ces calculs. regrain.fr/calcdiag]
  }))
}
#import "@preview/equate:0.3.4": equate
#let guide(cle, corps) = {
  let g = GUIDES.at(cle)
  [#metadata((titre: g.genre + " : " + g.nom, sous_titre: g.sous_titre, auteurs: ("Olivier",), editeur: "Bridget", mots_cles: g.mots_cles, langue: "fr-FR", droits: "Tous droits réservés", date: COLLECTION.date, version: COLLECTION.version)) <pdfmeta>]
  show: manuel.with(titre: g.nom, sous-titre: g.sous_titre, entete: g.genre + " : " + g.nom, surtitre: g.genre, couverture: couverture(cle), parties: true, recto: false)
  show: equate.with(breakable: true, number-mode: "label", sub-numbering: false)
  show math.equation: set text(font: "Lete Sans Math")   // formules : sans empattement, accordée à Satoshi (OFL 1.1, travail/assets/fonts)
  show math.equation: it => { show ",": math.class("normal", ","); it }   // virgule décimale : « 1,35 » sans espace après la virgule
  set math.equation(numbering: "(1)", supplement: none)
  show table: set par(justify: false)
  show figure.caption: set text(fill: luma(105))
  corps
  // étiquettes de ce guide, pour les renvois des autres (renvois.py) ; numéros des formules, pour les classeurs Excel
  publier-renvois()
  context [#metadata(query(figure).filter(e => e.has("label") and str(e.label).starts-with("eq-")).map(e => (str(e.label), e.counter.at(e.location()).first()))) <numeros-formules>]
}
