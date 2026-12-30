// manuel_mdl.typ — manuel de formation long, imprimé recto-verso : couverture, sommaire, chapitres numérotés
// ouverts en page de droite, en-têtes (partie courante à gauche, chapitre courant à droite), folios « n / total »
// côté intérieur ; exercices, procédures pas à pas, captures numérotées, tableaux à en-tête de couleur.
// Couleurs et polices : themes.typ, à côté (thème des manuels : theme-manuels, en bas de ce fichier).
// Copie de travail du cours Rhino (CAN-26090101), rapatriée le 13/10/2026 de Canopee/documentation/assets/templates/,
// qui garde la version de référence : une version validée ici s'y recopie (copies plus anciennes : guide MJIE,
// Perso/Lucie/261010_psychologue-MJIE_ADSEA77/fichiers_source/typst/assets/modeles/).
//
//   #import "assets/templates/manuel_mdl.typ": *
//   #show: manuel.with(titre: [Manuel …], sous-titre: […], entete: "Manuel …", surtitre: "…", credit: "…")


#import "themes.typ": theme-manuels as theme   // le thème des manuels, choisi en bas de themes.typ

// style « panoply » (thème panoply de themes.typ) : titres resserrés, étiquettes en capitales mono, cartes à coins
// arrondis, texte courant en mono ; les autres thèmes gardent le style d'origine
#let panoply = theme.at("style", default: none) == "panoply"
#let rayon   = theme.at("rayon", default: 2pt)   // coins des cartes (objectifs, ateliers, tableaux)

// ---- Réglages -------------------------------------------------------------
#let corps          = if panoply { 9.5pt } else { 10.5pt }   // la mono est plus large : un corps plus petit
#let interligne     = 0.75em
#let entre-items    = 0.9em
#let marges         = (inside: 1.8cm, outside: 2.4cm, top: 2.2cm, bottom: 2cm)   // reliure à gauche des pages impaires ; marge extérieure plus large, pour feuilleter à la main et porter les pastilles de mode (verticales) (OLT, 17/10/2026)
#let chapitre-recto = true      // valeur par défaut du paramètre recto de manuel() : true, chaque chapitre commence sur une page de droite (impaire) ; false pour une lecture à l'écran (pas de page blanche)
#let tdm-profondeur = 2         // sommaire : chapitres et sections
#let taille-tableau = 0.9em
#let pt-par-pixel   = 0.75pt    // taille d'affichage d'un pixel de capture, plafonnée à la largeur disponible
#let largeur-images = 34%       // colonne des captures dans un tableau d'étapes (toujours à droite)
#let air-etapes     = 5pt       // marge intérieure des cases d'un tableau d'étapes
#let garde-titre    = 12em      // hauteur libre exigée sous un titre (le titre et ≈ 5 lignes de texte), sinon il passe page suivante (just controle)
#let barre          = 2.5pt       // épaisseur d'une barre de progression de l'en-tête
#let largeur-barres = 60%       // largeur du bloc des barres, côté extérieur de l'en-tête
#let largeur-folio  = 25mm      // colonne du folio en pied de page (« 106 / 106 » et l'écart à la mention)

// ---- Éléments -------------------------------------------------------------
#let titres(body) = text(font: theme.police-titres, weight: theme.graisse-titres, tracking: if panoply { -0.02em } else { 0em }, body)

// intitulé en capitales espacées, police mono (style panoply) : en-têtes de tableau, exercices, ateliers, étapes
#let etiquette(body, encre: theme.at("accent-encre", default: theme.accent), approche: 0.08em) = text(font: theme.police-mono,
  size: 0.85em, weight: "semibold", tracking: approche, fill: encre, upper(body))
// étiquette dans une pilule grise : surtitre de la couverture, « Étape 3 » en tête de partie
// panoply : filet en deux traits, court et épais à l'accent puis fin jusqu'à la marge (titres d'étape, couverture)
#let filet-double(epais: 4pt) = grid(columns: (3.5cm, 1fr), align: bottom,
  rect(width: 100%, height: epais, fill: theme.accent, stroke: none),
  rect(width: 100%, height: 0.6pt, fill: theme.texte, stroke: none))

#let pilule(body) = box(fill: theme.at("fond-pastille", default: theme.fond-encadre), radius: 50%,
  inset: (x: 0.8em, y: 0.35em), etiquette(body))

// tableau de données : `entete` = cellules de l'en-tête de couleur (une ou plusieurs lignes, fusions par
// table.cell(colspan: …)[…]), lignes alternées ; `..sous-entete([Jour 2], [Sujet])` pour une ligne intermédiaire
#let tableau(colonnes: (auto, 1fr), entete: (), ..cellules) = {
  let fond-entete = theme.at("fond-entete", default: theme.accent)
  let en-tete(c) = {
    // panoply : lettres peu espacées, Victor Mono étant large ; le gras ajouterait des lignes aux en-têtes étroits
    let style(x) = if panoply { etiquette(x, encre: theme.at("encre-entete", default: white), approche: 0.02em) } else { text(font: theme.police-titres, weight: "bold", fill: white, x) }
    if type(c) == content and c.func() == table.cell {
      let f = c.fields()
      table.cell(colspan: f.at("colspan", default: 1), rowspan: f.at("rowspan", default: 1),
        fill: fond-entete, style(c.body))
    } else { table.cell(fill: fond-entete, style(c)) }
  }
  // panoply : le tableau dans une carte arrondie, filets horizontaux seulement
  block(above: 1em, below: 1.2em, radius: if panoply { rayon } else { 0pt }, clip: panoply,
    stroke: if panoply { 0.6pt + theme.filet }, text(taille-tableau, table(
    columns: colonnes,
    align: left,
    stroke: if panoply { (x: none, y: 0.5pt + theme.filet) } else { 0.5pt + theme.filet },
    inset: (x: 6pt, y: 5pt),
    fill: (_, y) => if calc.even(y) { theme.fond-alterne },
    ..if entete.len() > 0 { (table.header(..entete.map(en-tete)),) },
    ..cellules,
  )))
}

#let sous-entete(..cellules) = cellules.pos().map(c => table.cell(fill: theme.filet, text(weight: "bold", c)))

// rangée de libellés en cases (ex. les champs de la barre d'état), qui passe à la ligne au besoin
#let etiquettes(..libelles) = block(above: 1em, below: 1em, text(taille-tableau,
  libelles.pos().map(l => box(fill: theme.fond-encadre, stroke: 0.5pt + theme.filet, radius: if panoply { 4pt } else { 0pt }, inset: (x: 5pt, y: 3pt), l)).join(h(3pt))))

// planche : images et légendes juxtaposées, sans filets (tableaux de mise en page de la source)
#let planche(colonnes: (1fr, 1fr), ..cases) = block(above: 1em, below: 1em, width: 100%,
  text(taille-tableau, grid(columns: colonnes, column-gutter: 1em, row-gutter: 0.4em, align: left + top, ..cases)))

// capture d'écran numérotée : l'image entière (`originale`), ou à défaut un cadre pointillé à la taille de
// l'original (largeur × hauteur en pixels) ; numéro et légende en 7 pt SOUS l'image, jamais posés sur son pied
// (une bande masquait les petites captures). Sans légende, le nom du fichier d'origine en tient lieu. Une icône
// (≤ 48 px) reste dans le fil du texte, sans numéro.
#let compteur-capture = counter(figure.where(kind: image))   // une seule suite « Fig. n » avec les figures du texte

#let capture(nom, largeur, hauteur, originale: none, legende: none) = {
  if calc.max(largeur, hauteur) <= 48 {
    if originale != none { box(height: 1.3em, baseline: 0.25em, originale) }
    else { box(width: 1.3em, height: 1.3em, baseline: 0.25em, stroke: (paint: theme.discret, thickness: 0.5pt, dash: "dotted")) }
  } else {
    compteur-capture.step()
    layout(dispo => {
      let l = calc.min(largeur * pt-par-pixel, dispo.width)
      let fond = if originale != none { box(width: 100%, height: 100%, originale) } else {
        box(width: 100%, height: 100%, fill: theme.fond-encadre,
          align(center + horizon, text(7pt, fill: theme.discret)[capture à refaire]))
      }
      let bord = if originale != none { 0.5pt + theme.filet } else { (paint: theme.discret, thickness: 0.6pt, dash: "dashed") }
      block(above: 0.6em, below: 0.6em, breakable: false, width: l, stack(spacing: 3pt,
        block(width: l, height: l * hauteur / largeur, clip: true, radius: 3pt, stroke: bord, fond),
        context text(7pt, fill: theme.texte)[*Fig. #compteur-capture.get().first()* — #if legende != none { legende } else { text(fill: theme.discret, raw(nom)) }],
      ))
    })
  }
}

// exercice : bandeau, pas un titre (absent du sommaire) ; numéroté « partie.rang » (ou « chapitre.rang »),
// le rang repartant à 1 à chaque titre de niveau 1
#let compteur-exercice = counter("exercice")
#let exercice(titre) = {
  compteur-exercice.step()
  context {
    let numero = str(counter(heading).get().first()) + "." + str(compteur-exercice.get().first())
    block(width: 100%, above: 1.8em, below: 0.9em, sticky: true,
      stroke: (top: 1.5pt + theme.accent), inset: (top: 5pt),
      titres[#if panoply { etiquette([Exercice #numero], encre: theme.accent) } else { text(0.8em, fill: theme.accent, tracking: 0.12em, upper[Exercice #numero]) }#h(0.8em)#text(1.1em, titre)])
  }
}

// saisie dans la ligne de commande de Rhino (commande, option, coordonnée, lettre) : encadré dans le texte,
// police mono demi-gras ; s'écrit #cmd(`_Circle`), #cmd(`r5,5`), #cmd(`Type=Lisse`)
#let cmd(code) = box(
  stroke: 0.5pt + theme.discret, fill: theme.fond-encadre, radius: if panoply { 3pt } else { 1.5pt },
  inset: (x: 2.5pt, y: 0pt), outset: (y: 2pt),
  text(weight: 600, code))

// réserve garde-titre de hauteur : s'il ne reste pas cette place en bas de page, le titre qui suit passe à la page
// suivante (un bloc vide insécable, aussitôt annulé par un espace négatif)
#let garde(hauteur: garde-titre) = { block(above: 0pt, below: 0pt, height: hauteur, breakable: false); v(-hauteur) }

// intitulé d'un passage, sans valeur de titre
#let intertitre(body) = { garde(hauteur: 0.7 * garde-titre); block(above: 1.2em, below: 0.6em, sticky: true, titres(body)) }

// fiche méthode : titre de niveau 3 numéroté « partie.chapitre.rang » (4.1.3), listé dans le suivi de fin de manuel ;
// s'écrit #fiche[Titre] <etiquette>
#let fiche = heading.with(level: 3, numbering: "1.1.1", supplement: [Fiche])

// Manuel suivant un projet, une étape par partie : les tutoriels (Tuto_01… sur tout le manuel), puis les guides
// du projet (Guide-Duo_E4.1…, en rouge, au sommaire comme dans la page), chaque tutoriel avant le guide qui s'en sert ;
// Comprendre et Référence sont des volets non numérotés, sur deux colonnes.
// fiche d'étape (tutoriel) : une seule suite sur tout le manuel, Tuto_01, Tuto_02… (rang de la fiche parmi toutes les fiches
// d'étape) ; le titre reste non numéroté pour Typst, le numéro s'affiche dans la page, le sommaire, l'en-tête,
// les renvois, l'index et le suivi
#let fiche-etape = heading.with(level: 2, numbering: none, supplement: [Fiche])
// tâche du projet (guide) : sa propre suite par étape, « Guide-Duo_E2.1 », écrite dans le titre (sommaire, signets,
// en-tête) ; titre non numéroté pour Typst. Noms Diátaxis voulus par OLT le 11/10/2026, à rebours des termes
// d'origine : fiche méthode = tutoriel, tâche du projet = guide
#let compteur-projet = counter("projet")
// prefixe : « Guide-Duo_E » (manuel AIC), « Léa  » (guide MJIE) ; numero: false pour un fil rouge présenté hors des
// parties (préambule) : le titre ne porte alors que le préfixe
#let supplement-projet = [Fil rouge]
#let fil-rouge = theme.at("fil-rouge", default: theme.accent)   // couleur des guides du projet ; accent si le thème n'en a pas
#let projet(titre, prefixe: "Guide-Duo_E", numero: true) = {
  compteur-projet.step()
  context heading(level: 2, numbering: none, supplement: supplement-projet,
    if numero [#(prefixe + str(counter(heading).get().first()) + "." + str(compteur-projet.get().first()) + "\u{2002}")#titre] else [#prefixe#titre])   // espace demi-cadratin, gardée par les signets
}
#let est-fiche(h) = h.supplement == [Fiche]
#let volet(titre, body) = {
  heading(level: 2, numbering: none, supplement: [Volet], titre)
  // Typst remplit une colonne avant la suivante : on fixe la hauteur du bloc à la moitié du texte (mesuré sur une
  // colonne), plus une marge, pour que les deux colonnes s'équilibrent ; au-delà d'une page, le texte suit son cours.
  // Hauteur fixe seulement si le bloc tient dans ce qui reste de la page : coupé, il reportait sa hauteur réservée
  // sur la page suivante, laissée blanche (p. 70 du manuel AIC, 13/10/2026)
  layout(dispo => context {
    let ecart = 1.6em.to-absolute()
    let h = measure(block(width: (dispo.width - ecart) / 2, body)).height
    let hauteur = (h / 2 + 3em).to-absolute()
    let reste = page.height - marges.bottom - here().position().y - 0.8em.to-absolute()
    block(width: 100%, above: 0.8em, below: 1.2em, height: if h < 1.6 * dispo.height and hauteur <= reste { hauteur } else { auto },
      columns(2, gutter: ecart, body))
  })
}

// titre d'une annexe, sous un titre « Annexes » de niveau 1 non numéroté : un « == » y prendrait le numéro de la
// dernière partie (16.3) ; s'écrit #annexe[Titre] <etiquette>
#let annexe = heading.with(level: 2, numbering: none)

// numéro d'un titre (vide s'il n'est pas numéroté, ou si sa numérotation ne donne rien à ce niveau)
#let numero-fiche(h) = {
  let rang = query(heading.where(level: 2)).filter(f => f.supplement == [Fiche]).position(f => f.location() == h.location()) + 1
  "Tuto_" + (if rang < 10 { "0" } else { "" }) + str(rang)
}
#let numero-titre(h) = if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) } else if h.level == 2 and h.supplement == [Fiche] { numero-fiche(h) }

// renvoi interne : « → [numéro] texte, p. n », le texte en lien pointillé vers l'étiquette (titre, ou ancre #metadata)
#let voir(cible, texte) = context {
  let cibles = query(cible)
  if cibles.len() == 0 { text(fill: red)[→ #texte (renvoi introuvable)] }
  else {
    let c = cibles.first()
    let n = if c.func() == heading and est-fiche(c) { numero-titre(c) }
    [→ #if n not in (none, "", []) [#n~]#link(cible, texte), p.~#counter(page).at(c.location()).first()]
  }
}

// remontée de 0,2 em pour que son centre tombe au milieu de la première ligne de l'étape
#let pastille(n, couleur: theme.accent) = move(dy: -0.2em, box(width: 1.5em, height: 1.5em, radius: 50%, fill: couleur,
  align(center + horizon, text(0.85em, weight: "bold", fill: white, str(n)))))

// repère numéroté d'une capture (zones de l'interface) : pastille posée sur la ligne du titre qu'elle précède ;
// la ligne de base de la boîte est celle de son chiffre, déjà alignée sur celle du titre : pas de décalage
#let repere(n) = box(width: 1.35em, height: 1.35em, radius: 50%, fill: theme.accent,
  align(center + horizon, text(0.75em, weight: "bold", fill: white, str(n))))

// ---- Calculs développés ----------------------------------------------------
// Un calcul se lit de gauche à droite : la grandeur cherchée (départ, soulignée), la formule, les valeurs, le résultat
// (arrivée, en pastille à coins arrondis), puis la conclusion de la vérification, au bout de la ligne, à droite. Pas
// de gras : bold() mettrait les chiffres en gras mathématique, absent de la police du texte.
#let calcul-rouge = rgb("#bb0000")          // ce qui ne passe pas (pas theme.accent, vert sarcelle en Panoply)
#let calcul-espace-apres = 1.8em            // espace après une vérification, avant l'étape de calcul suivante
#let pastille-calcul(corps, couleur: theme.accent) = box(inset: (x: 0.35em, y: 0.3em), outset: (y: 0.05em),
  radius: 0.45em, stroke: 0.7pt + couleur, corps)
#let souligne-calcul(corps, couleur: theme.accent) = box(inset: (bottom: 0.2em), stroke: (bottom: 0.7pt + couleur), corps)
// grandeur, formule, valeurs, résultat : contenus mathématiques (eval(…, mode: "math") ou $…$), alignés sur « = ».
// lab : étiquette posée sur la ligne du résultat, seule numérotée (equate, number-mode: "label") ; @lab la cite.
#let calcul-developpe(grandeur, formule, valeurs, resultat, lab: none) = {
  let numero = if lab != none { label(lab) }
  math.equation(block: true,
    ($#souligne-calcul(grandeur) &= #formule \ &= #valeurs \ &= #pastille-calcul(resultat) #numero$).body)
}
// conclusion d'une vérification : texte, taux (déjà écrit, « 0,16 »), vrai si le taux ne dépasse pas la limite
#let verdict-calcul(texte, taux, ok, limite: [1]) = block(width: 100%, above: 0.5em, below: calcul-espace-apres,
  align(right)[→ #texte : #if ok { pastille-calcul[taux #taux ≤ #limite, vérifié] } else {
    pastille-calcul(couleur: calcul-rouge, text(fill: calcul-rouge)[taux #taux > #limite, non vérifié]) }])

// procédure pas à pas : une ligne par étape, numéro et texte à gauche, captures dans une colonne à droite.
// Chaque étape est [texte], ou ([texte], [captures]) ; un troisième élément (ancien format des captures
// larges) rejoint la colonne de droite. Une capture peut résumer plusieurs étapes : elle occupe aussi la
// hauteur des étapes sans capture qui la précèdent (et, pour la dernière, de celles qui la suivent).
// Une procédure d'une seule étape n'est pas numérotée. couleur : titre et pastilles (fil-rouge pour « Sur le projet »).
#let etapes(titre: none, debut: 1, couleur: theme.accent, ..liste) = {
  let liste = liste.pos().map(e => if type(e) == array { e } else { (e,) }).map(e => {
    let images = e.slice(1).filter(x => x != [])
    (e.at(0), if images.len() > 0 { images.join(v(0.4em)) })
  })
  let numerote = liste.len() > 1
  let illustree(e) = e.at(1) != none
  let avec-images = liste.any(illustree)
  let colonnes = (if numerote { (auto,) } else { () }) + (1fr,) + (if avec-images { (largeur-images,) } else { () })
  // groupes : première étape du groupe → (nombre d'étapes, étape qui porte la capture)
  let groupes = (:)
  let libre = 0
  let dernier = none
  for (k, e) in liste.enumerate() {
    if illustree(e) { groupes.insert(str(libre), (k - libre + 1, k)); dernier = libre; libre = k + 1 }
  }
  if dernier != none and libre < liste.len() {
    let (n, k) = groupes.at(str(dernier))
    groupes.insert(str(dernier), (liste.len() - dernier, k))
  }
  let cases = ()
  let couvert = 0
  for (k, e) in liste.enumerate() {
    if numerote { cases.push(pastille(debut + k, couleur: couleur)) }
    cases.push(e.at(0))
    if avec-images {
      if str(k) in groupes {
        let (n, i) = groupes.at(str(k))
        cases.push(grid.cell(rowspan: n, liste.at(i).at(1)))
        couvert = n - 1
      } else if couvert > 0 {
        couvert -= 1
      } else {
        cases.push([])
      }
    }
  }
  block(above: 1em, below: 1.2em, width: 100%, grid(
    columns: colonnes,
    inset: air-etapes,
    ..if titre != none {
      (grid.header(grid.cell(colspan: colonnes.len(), inset: (x: 0pt, top: 0pt, bottom: 3pt),
        titres(text(fill: couleur, titre)))),)
    },
    ..cases,
  ))
}

// paragraphe et capture côte à côte, hors procédure
#let cote(texte, image) = block(above: 1em, below: 1em, width: 100%,
  grid(columns: (1fr, largeur-images), column-gutter: 1.2em, texte, image))

#let case-a-cocher = box(width: 0.8em, height: 0.8em, stroke: 0.6pt + theme.texte, baseline: 0.05em)
#let dossier-duo = "Projet_DUO"

// objectifs pédagogiques d'une partie : puces carrées pleines, sur une à trois colonnes de trois ou quatre
// objectifs, lues de haut en bas puis de gauche à droite
#let puce-objectif = box(width: 0.5em, height: 0.5em, fill: theme.accent, baseline: -0.05em)
#let objectifs(titre: [À la fin de cette partie, je sais :], ..taches) = {
  let t = taches.pos()
  let n = t.len()
  let ncol = if n <= 4 { 1 } else { calc.min(3, calc.ceil(n / 4)) }
  let nlig = calc.ceil(n / ncol)
  let cases = ()
  for r in range(nlig) {
    for c in range(ncol) {
      let i = c * nlig + r
      cases.push(if i < n { grid(columns: (auto, 1fr), column-gutter: 0.5em, puce-objectif, t.at(i)) } else { [] })
    }
  }
  block(width: 100%, above: 1em, below: 1.4em, fill: theme.fond-encadre, radius: rayon, inset: (x: 10pt, y: 9pt), {
    titres(titre)
    v(0.2em)
    grid(columns: (1fr,) * ncol, column-gutter: 1.4em, row-gutter: 0.6em, ..cases)
  })
}

// atelier DUO : en tête de partie, le travail sur le projet fil rouge (brief et progression du projet DUO).
// pourquoi : une phrase qui dit à quoi sert l'étape, avec un renvoi vers la section Comprendre.
// numero : rang de l'étape (= numéro de la partie) ; seances : séances de la progression couvertes ;
// methode : la méthode pas à pas, au format de etapes() ; controle : points à cocher ;
// pdf : imprimer l'état du projet en PDF ; onglet : ajouter une mise en page par étape (une fois la partie
// « Annoter et mettre en plan » vue). Il figure au sommaire et dans les signets : un titre de niveau 2,
// non numéroté, masqué dans la page.
#let atelier-duo(numero, seances, titre: [], objectif: [], pourquoi: none, methode: (), controle: (), pdf: true, onglet: false) = {
  let n = if numero < 10 { "0" + str(numero) } else { str(numero) }
  {
    show heading: none
    heading(level: 2, numbering: none, outlined: true, bookmarked: true, supplement: [Atelier])[Atelier DUO #n — #titre]
  }
  block(width: 100%, above: 2em, below: 1em,
    fill: theme.fond-encadre, radius: if panoply { rayon } else { 0pt }, stroke: if not panoply { (left: 4pt + theme.accent) },
    inset: (x: 12pt, y: 10pt), {
      titres[#if panoply { etiquette([Atelier DUO · étape #n], encre: theme.accent) } else { text(0.85em, fill: theme.accent, tracking: 0.12em, upper[Atelier DUO · étape #n]) }#h(0.8em)#text(0.85em, fill: theme.discret, seances)]
      v(0.1em)
      titres(text(1.3 * corps, titre))
      v(0.4em)
      [*Objectif.* #objectif]
      if pourquoi != none { v(0.2em); [*Pourquoi.* #pourquoi] }
      if methode.len() > 0 {
        v(0.4em)
        titres[Méthode pas à pas]
        etapes(..methode)
      }
      if controle.len() > 0 {
        titres[Contrôle de qualité]
        v(0.2em)
        for c in controle { block(above: 0.5em, below: 0.5em, grid(columns: (auto, 1fr), column-gutter: 0.6em, case-a-cocher, c)) }
      }
      if pdf or onglet {
        v(0.4em)
        titres[Enregistrer l'étape]
        v(0.2em)
        list(
          [Enregistrer `DUO.3dm` dans le dossier #raw(dossier-duo) : un seul fichier source, toujours sous le même nom, qui grandit d'étape en étape.],
          ..if pdf { ([Imprimer l'état du projet en PDF sous #raw(dossier-duo + "/DUO_etape-" + n + ".pdf") : le PDF garde la trace de chaque étape.],) },
          ..if onglet { ([Ajouter au fichier une mise en page (onglet) nommée « Étape #n », dont les vues de détail n'affichent que les calques de cette étape.],) },
        )
      }
    })
}

// ---- Barres de progression ------------------------------------------------
// Le projet support se découpe en étapes ; chaque étape concerne un ou plusieurs aspects (architecture 2D,
// ingénierie, démarches…). Une barre par aspect, des segments alignés par étape : passée en gris moyen,
// courante en rouge, à venir en gris clair ; vide quand l'étape ne concerne pas l'aspect.
// Dans l'en-tête, un clic sur les barres mène à la carte détaillée (carte-etapes, étiquette <carte-etapes>).
//   progression = (aspects: (("2d", [Archi 2D]), …), etapes: ((titre: [Les façades], court: [Façades], aspects: ("2d",)), …))
#let teinte-etape(num, courante) = if courante == none or num > courante { luma(222) } else if num == courante { theme.accent } else { luma(165) }

// noms : rangs de noms courts au-dessus des colonnes (0 = aucun), décalés d'un rang à l'autre ; un pointillé
// relie chaque nom à sa colonne.
// dessous : rangs de descriptions courtes sous les barres (0 = aucun), lues dans le champ `bas` de l'étape
// (ingénierie, démarches, construction : bas: [Permis (PCMI)]) ; une étape sans `bas` n'affiche rien
#let barres-progression(progression, courante, taille: 5pt, epaisseur: barre, interligne: 1.2pt, numeros: false, noms: 0, dessous: 0) = {
  let n = progression.etapes.len()
  let cases = ()
  let haut-nom = 1.6 * taille
  let pointille = (paint: theme.discret, thickness: 0.5pt, dash: "dotted")
  for r in range(noms) {
    cases.push([])
    for (k, e) in progression.etapes.enumerate() {
      let rang = calc.rem(k, noms)
      cases.push(if rang == r {
        box(width: 100%, height: haut-nom, place(center + bottom, dy: -1pt,
          box(width: 3.5cm, align(center, text(taille, fill: theme.texte, e.at("court", default: e.titre))))))
      } else if rang < r {
        align(center, line(angle: 90deg, length: haut-nom, stroke: pointille))
      })
    }
  }
  if numeros {
    cases.push([])
    for k in range(n) { cases.push(align(center, text(taille, fill: theme.discret, str(k + 1)))) }
  }
  for (cle, libelle) in progression.aspects {
    cases.push(align(right + horizon, text(taille, fill: theme.discret, libelle)))
    for (k, e) in progression.etapes.enumerate() {
      cases.push(if cle in e.aspects {
        align(horizon, box(width: 100%, height: epaisseur, radius: 0.4pt, fill: teinte-etape(k + 1, courante)))
      })
    }
  }
  // sous les barres, même présentation que les noms du dessus, en miroir : le rang le plus proche des barres
  // d'abord, le pointillé remonte du second rang vers sa colonne
  for r in range(dessous) {
    cases.push([])
    for (k, e) in progression.etapes.enumerate() {
      let rang = calc.rem(k, dessous)
      cases.push(if "bas" not in e { none } else if rang == r {
        box(width: 100%, height: haut-nom, place(center + top, dy: 1pt,
          box(width: 3.5cm, align(center, text(taille, fill: theme.texte, e.bas)))))
      } else if rang > r {
        align(center, line(angle: 90deg, length: haut-nom, stroke: pointille))
      })
    }
  }
  grid(columns: (auto,) + (1fr,) * n, column-gutter: 1.2pt, row-gutter: interligne, inset: (x: 0pt, y: 0pt), ..cases)
}

// carte des étapes du projet : les barres en grand, sous le nom court de chaque étape, puis une ligne par étape
// avec ses aspects. Cible des clics sur les barres de l'en-tête.
#let carte-etapes(progression, rangs-noms: 2, dessous: 2) = {
  [#metadata("carte des étapes") <carte-etapes>]
  block(width: 100%, above: 1em, below: 1em, breakable: false,
    barres-progression(progression, none, taille: 7pt, epaisseur: 4pt, interligne: 4pt, numeros: true, noms: rangs-noms, dessous: dessous))
  let lignes = ()
  for (k, e) in progression.etapes.enumerate() {
    lignes.push(text(weight: "bold", fill: theme.accent, str(k + 1)))
    lignes.push(e.titre)
    lignes.push(text(fill: theme.discret, progression.aspects.filter(a => a.at(0) in e.aspects).map(a => a.at(1)).join([ · ])))
  }
  block(above: 1em, below: 1.2em, text(taille-tableau, table(
    columns: (auto, 1fr, auto), align: (right, left, left), inset: (x: 6pt, y: 4pt),
    stroke: none, fill: (_, y) => if calc.odd(y) { theme.fond-alterne },
    table.header(..([N°], [Étape], [Aspects]).map(c => text(weight: "bold", c))),
    ..lignes)))
}

// ---- Index des fiches à facettes ------------------------------------------
// Chaque fiche se classe, juste après son titre, par #classer(approche: "archi", objets: ("plan",),
// actions: ("dessiner",)). L'index donne un tableau par approche : objets en lignes, actions en colonnes ;
// chaque case liste les numéros des fiches (liens), sur un fond d'autant plus soutenu qu'elles sont nombreuses.
#let classer(approche: none, objets: (), actions: ()) = [#metadata((approche: approche, objets: objets, actions: actions)) <facette>]

// niveau : 1 (partie à part entière) ou 2 (sous un titre « Annexes » de niveau 1)
#let index-fiches(approches: (), actions: (), niveau: 1, titre: [Index des fiches méthode]) = {
  [#heading(level: niveau, numbering: none)[#titre] <index-fiches>]   // cible des renvois : #link(<index-fiches>)[…]
  [Chaque tableau croise, pour une approche de la modélisation, l'objet travaillé (en ligne) et l'action (en colonne).
  Une case donne les numéros des fiches qui y répondent ; plus son fond est soutenu, plus elles sont nombreuses.
  Une case vide signale une fiche qui reste à écrire, ou une action sans objet pour cette approche.]
  context {
    let classements = query(<facette>).map(m => {
      let fiches = query(selector(heading).before(m.location())).filter(est-fiche)
      (fiche: if fiches.len() > 0 { fiches.last() }, ..m.value)
    }).filter(c => c.fiche != none)
    for (cle, titre, objets) in approches {
      let cases = ()
      for (o, libelle-objet) in objets {
        cases.push(text(weight: "bold", libelle-objet))
        for (a, _) in actions {
          let ici = classements.filter(c => c.approche == cle and o in c.objets and a in c.actions)
          let vues = ()
          for c in ici { if c.fiche.location() not in vues.map(f => f.location()) { vues.push(c.fiche) } }
          let k = vues.len()
          cases.push(table.cell(
            fill: if k > 0 { theme.accent.transparentize(calc.max(45%, 90% - k * 9%)) } else { luma(247) },
            text(6.5pt, vues.map(f => link(f.location(), numero-titre(f))).join([ ]))))
        }
      }
      block(breakable: false, above: 1.6em, below: 0.6em, {
        titres(text(1.15 * corps, titre))
        v(0.3em)
        text(taille-tableau, table(
          columns: (auto,) + (1fr,) * actions.len(),
          align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
          inset: (x: 4pt, y: 5pt), stroke: 0.5pt + white,
          table.header([], ..actions.map(a => text(weight: "bold", a.at(1)))),
          ..cases))
      })
    }
  }
}

// ---- Mise en page ---------------------------------------------------------
// à placer avant chaque chapitre (un saut de page n'est pas permis dans la règle d'affichage d'un titre)
#let recto-etat = state("chapitre-recto", chapitre-recto)   // fixé par le paramètre recto de manuel()
#let nouveau-chapitre() = context pagebreak(weak: true, to: if recto-etat.get() { "odd" })
#let nouvelle-partie = nouveau-chapitre

// suivi de progression : toutes les fiches méthode du manuel, par partie, avec leur page et deux cases à cocher
// suivi des versions : tableau lu dans un fichier JSON, la version la plus récente en tête. Chaque version est un
// dictionnaire ; `cles` dit où lire chaque colonne (none : colonne absente). Deux formats :
//   la liste `versions` d'un parametres_<slug>.json : version, date, auteur, modifications (clés par défaut) ;
//   les versions d'un livrable de gestion/affaire.json : cles: cles-affaire, ordre-chronologique: true (A0 d'abord).
// Une date ISO (2026-10-05) s'imprime à la française. Crée son propre titre (niveau 2 par défaut, sous « Annexes »).
#let cles-affaire = (version: "version", date: "ouverte_le", auteur: "verifie_par", modifications: "objet")
#let suivi-versions(versions, titre: [Suivi des versions], niveau: 2, ordre-chronologique: false,
  cles: (version: "version", date: "date", auteur: "auteur", modifications: "modifications")) = {
  let date-fr(d) = if type(d) == str and d.len() == 10 and d.at(4) == "-" { d.slice(8) + "/" + d.slice(5, 7) + "/" + d.slice(0, 4) } else { d }
  let colonnes = (("version", [Version], auto), ("date", [Date], auto), ("auteur", [Auteur], auto), ("modifications", [Modifications], 1fr))
    .filter(c => cles.at(c.first(), default: none) != none)
  let liste = if ordre-chronologique { versions.rev() } else { versions }
  heading(level: niveau, numbering: none, titre)
  tableau(colonnes: colonnes.map(c => c.at(2)), entete: colonnes.map(c => c.at(1)),
    ..liste.map(v => colonnes.map(((cle, _, _)) => {
      let x = v.at(cles.at(cle), default: "")
      if cle == "version" [*#x*] else if cle == "date" [#date-fr(x)] else [#x]
    })).flatten())
}

#let suivi-fiches(nom: "Partie", niveau: 1, titre: [Suivi des fiches méthode], colonne: [Fiche]) = {
  [#heading(level: niveau, numbering: none)[#titre] <suivi-fiches>]
  [Cochez *Lue* quand vous avez lu la fiche, *Faite* quand vous savez refaire la méthode sans elle. Les objectifs en tête de chaque partie complètent ce suivi.]
  context {
    let fiches = query(heading).filter(est-fiche)
    let parties = query(heading.where(level: 1)).filter(p => p.numbering != none)
    let lignes = ()
    for p in parties {
      let n = counter(heading).at(p.location()).first()
      let siennes = fiches.filter(f => counter(heading).at(f.location()).first() == n)
      if siennes.len() == 0 { continue }
      lignes.push(table.cell(colspan: 5, fill: theme.filet, text(weight: "bold")[#nom #n · #p.body]))
      for f in siennes {
        lignes += (numero-titre(f), link(f.location(), f.body), str(counter(page).at(f.location()).first()), case-a-cocher, case-a-cocher)
      }
    }
    block(above: 1em, text(taille-tableau, table(
      columns: (auto, 1fr, auto, auto, auto),
      align: (left, left, right, center, center),
      inset: 5pt, stroke: (x, y) => (bottom: 0.5pt + theme.filet),
      table.header(..([N°], colonne, [Page], [Lue], [Faite]).map(c => text(weight: "bold", c))),
      ..lignes,
    )))
  }
}

#let corps-du-manuel = state("corps-du-manuel", false)   // faux sur la couverture et le sommaire

// parties : true → niveau 1 = partie, niveau 2 = chapitre numéroté (4.1), niveaux 3 et 4 = sections ;
// false → niveau 1 = chapitre, niveaux 2 et 3 = sections
// progression : barres de l'en-tête (voir « Barres de progression ») ; l'étape courante est le numéro de la
// dernière partie ouverte. nom-niveau1 : « Partie », « Étape »…
// illustration : image (ou cadre « à produire ») posée sur la couverture, sous le sous-titre ; none : rien
// verso-couverture : contenu de la page au dos de la couverture, posé sans marges (il fait les siennes) ;
// none : page blanche
// entete-pair : "partie" (défaut), la page de gauche (voir page-de-gauche) porte la partie courante (« Partie 3 ·
// Titre ») et la page de droite le chapitre courant, en-têtes et folios côté intérieur ;
// "titre", disposition d'avant le 15/10/2026 : titre du manuel (`entete`) à gauche, folios côté extérieur, côtés
// lus sur la page physique
// recto : true, chaque chapitre (et le sommaire) s'ouvre sur une page de droite, pour l'impression recto-verso ;
// false, pour une lecture à l'écran
// page de gauche = page PHYSIQUE paire (couverture seule, puis doubles pages 2-3, 4-5… : /TwoPageRight, ce que montre
// la visionneuse d'OLT ; impaire avant le 18/10/2026, tout apparaissait inversé),
// et non le folio : le décalage entre folio et page physique change avec les pages liminaires, et sa parité avec
// lui (folio 1 en page 4, puis en page 5 : tout s'inversait). Seule définition des côtés : en-têtes, pieds, marges
// (binding: left) et just controle (controle_entetes.py) la suivent. OLT, 17/10/2026 et 18/10/2026
#let page-de-gauche(physique) = calc.even(physique)

// jauges d'avancement du pied de page : une par partie suivie, remplie au prorata des pages lues de cette partie
// (de la page de `debut` à celle qui précède `fin`) ; jauges : ((nom: "Excel", debut: <p-excel>, fin: <p-word>), …)
// Paliers : si la partie porte des marques `[#metadata((n: 2, total: 3, nom: [Méthode])) <palier>]`, le palier où
// en est le lecteur s'inscrit au-dessus de la jauge (le premier avant la première marque, le dernier après la partie)
#let largeur-jauge = 22mm
#let palier-pied(d, f, ici) = {
  let marques = query(<palier>).filter(m => { let p = m.location().page(); p >= d and p < f })
  if marques.len() == 0 { return none }
  let avant = marques.filter(m => m.location().page() <= ici)
  let m = if avant.len() > 0 { avant.last().value } else { marques.first().value }
  [Palier #m.n/#m.total · #m.nom]
}
#let jauges-pied(jauges, ici) = {
  let paliers = ()
  let cases = ()
  for j in jauges {
    let d = query(j.debut).first().location().page()
    let f = query(j.fin).first().location().page()
    let part = calc.clamp((ici - d + 1) / calc.max(f - d, 1), 0, 1)
    let courante = ici >= d and ici < f
    let encre = if courante { theme.accent } else { theme.discret }
    let p = palier-pied(d, f, ici)
    paliers.push(grid.cell(colspan: 3, align: center, if p != none { text(6.5pt, fill: encre, tracking: 0.03em, upper(p)) }))
    cases.push(text(7pt, fill: encre, weight: if courante { "bold" } else { "regular" }, j.nom))
    cases.push(box(width: largeur-jauge, height: 3pt, radius: 1.5pt, fill: luma(225), clip: true,
      if part > 0 { box(width: part * 100%, height: 100%, fill: if courante { theme.accent } else { luma(165) }) }))
    cases.push(text(7pt, fill: encre, str(calc.round(part * 100)) + " %"))
  }
  let lignes = if paliers.any(c => c.body != none) { paliers + cases } else { cases }
  grid(columns: jauges.len() * (auto, auto, auto), column-gutter: (4pt, 4pt, 12pt) * jauges.len(), row-gutter: 2pt, align: horizon, ..lignes)
}

#let manuel(titre: [], sous-titre: [], entete: "", surtitre: "", credit: "", version: none, parties: false,
  nom-niveau1: none, progression: none, jauges: (), illustration: none, photo-couverture: none, credit-photo: none, verso-couverture: none, couverture: none, recto: chapitre-recto, entete-pair: "partie", body) = {
  recto-etat.update(recto)
  let nom-niveau1 = if nom-niveau1 != none { nom-niveau1 } else if parties { "Partie" } else { "Chapitre" }
  set document(title: entete)
  // binding: left : Typst met la reliure des pages physiques impaires à gauche, celles-ci étant des pages de droite
  // (page-de-gauche)
  set page(paper: "a4", binding: left, margin: if progression != none { marges + (top: marges.top + 0.6cm) } else { marges },
    header: context if corps-du-manuel.get() {
      let ici = here().page()
      let ouvertures = query(heading.where(level: 1)).filter(h => h.location().page() <= ici)
      // pas d'en-tête sur la page d'ouverture d'une partie (ou d'un chapitre)
      if ouvertures.len() > 0 and ouvertures.last().location().page() != ici {
        set text(8pt, fill: theme.discret)
        set text(7pt, font: theme.police-mono) if panoply
        // impaire : page de droite (voir page-de-gauche)
        let impaire = not page-de-gauche(ici)
        let libelle = if impaire {
          let ouverte = ouvertures.last()
          // partie non numérotée (introduction, index) : son seul titre
          if ouverte.numbering == none { ouverte.body } else {
            let courants = query(heading.where(level: if parties { 2 } else { 1 })).filter(h => h.location().page() <= ici and (h.numbering != none or h.supplement in (supplement-projet, [Fiche])) and h.location().page() >= ouverte.location().page())
            let h = if courants.len() > 0 { courants.last() } else { ouverte }
            let n = counter(heading).at(h.location())
            // un guide du projet porte déjà son numéro (Guide-Duo_E2.1) dans son titre ; un tutoriel, le sien (Tuto_07)
            if h.supplement == supplement-projet { h.body } else if h.level == 2 and h.numbering == none and h.supplement == [Fiche] [#numero-fiche(h) · #h.body] else {
              let numero = if parties and h.level == 2 { n.slice(0, 2).map(str).join(".") } else { nom-niveau1 + " " + str(n.first()) }
              [#numero · #h.body]
            }
          }
        } else if entete-pair == "partie" {
          let o = ouvertures.last()
          if o.numbering == none { o.body } else [#nom-niveau1 #counter(heading).at(o.location()).first() · #o.body]
        } else { entete }
        let ouverte = ouvertures.last()
        if progression != none and ouverte.numbering != none {
          let courante = counter(heading).at(ouverte.location()).first()
          let barres = barres-progression(progression, courante)
          let carte = query(<carte-etapes>)
          // destination = un emplacement, pas une étiquette : le lien reste sans soulignement
          if carte.len() > 0 { barres = link(carte.first().location(), barres) }
          // texte côté reliure, barres côté extérieur
          if impaire { grid(columns: (1fr, largeur-barres), column-gutter: 1.5em, align: (left + bottom, right + bottom), libelle, barres) }
          else { grid(columns: (largeur-barres, 1fr), column-gutter: 1.5em, align: (left + bottom, right + bottom), barres, libelle) }
        } else {
          // côté intérieur, comme le folio : partie à droite de la page de gauche, chapitre à gauche de la page de droite
          align(if impaire == (entete-pair == "partie") { left } else { right }, libelle)
        }
      }
    },
    footer: context if corps-du-manuel.get() {
      let n = counter(page).get().first()
      let folio = text(8pt, weight: "bold", fill: theme.discret)[#n / #counter(page).final().first()]
      let mention = text(7pt, fill: theme.discret, credit)
      // folio côté intérieur, au centre de la double page (à droite sur une page de gauche). Colonne du folio de
      // largeur fixe : la mention garde sa largeur quand le folio passe à 3 chiffres
      let gauche = page-de-gauche(here().page())
      // jauges côté intérieur, au-dessus du folio
      if jauges.len() > 0 { align(if gauche { right } else { left }, jauges-pied(jauges, here().page())); v(-0.4em) }
      if gauche {
        grid(columns: (1fr, largeur-folio), align: (left, right), mention, folio)
      } else {
        grid(columns: (largeur-folio, 1fr), align: (left, right), folio, mention)
      }
    })
  set text(font: theme.at("police-courante", default: theme.police-texte), size: corps, fill: theme.texte, lang: "fr")
  show raw: set text(font: theme.police-mono, size: if panoply { 1.25em } else { 1.1em })   // raw est réduit à 0,8 em par Typst : 1,25 em le ramène au corps du texte mono
  show regex("[✗✓→]"): set text(font: theme.police-signes)
  // liens Internet : soulignés en couleur, suivis de ↗ ; liens internes (vers une étiquette) : pointillés.
  // Les renvois du sommaire (vers un emplacement) restent sans marque, comme une image cliquable (bloc ou image).
  show link: it => {
    if type(it.dest) == str and it.body.func() in (block, image, box) { it }
    else if type(it.dest) == str {
      underline(stroke: 0.6pt + theme.lien, offset: 2pt, text(fill: theme.lien, it))
      text(font: theme.police-signes, size: 0.75em, fill: theme.lien, sym.arrow.tr)
    } else if type(it.dest) == label {
      underline(stroke: (paint: theme.texte, thickness: 0.6pt, dash: "dotted"), offset: 2.5pt, it)
    } else { it }
  }
  set par(leading: interligne, spacing: 1.2em, justify: false)
  set figure.caption(separator: [ — ])
  show figure.caption: set text(size: 0.85em, style: "italic")   // légendes : plus petites que le texte courant et en italique
  set list(marker: if panoply { box(baseline: -0.12em, square(size: 0.4em, fill: theme.accent)) } else { [•] }, spacing: entre-items, indent: 0.4em)
  set enum(spacing: entre-items, numbering: n => text(weight: "bold", [#n.]))

  // niveau 1 numéroté ; avec parties, chapitres numérotés « 4.1 » ; sections non numérotées
  set heading(numbering: (..n) => {
    let p = n.pos()
    if p.len() == 1 { str(p.first()) } else if parties and p.len() == 2 { p.map(str).join(".") }
  })
  show outline: set heading(numbering: none)
  let section(titre) = { garde(); block(above: 1.8em, below: 0.8em, sticky: true, titres(text(1.35 * corps, context {
    let n = numero-titre(titre)
    if n not in (none, "", []) { text(fill: theme.accent, n); h(0.5em) }
    titre.body
  })))}
  let sous-section(h) = { garde(hauteur: 0.8 * garde-titre); block(above: 1.4em, below: 0.6em, sticky: true, titres(text(1.1 * corps, h.body))) }
  show heading.where(level: 1): h => {
    compteur-exercice.update(0)
    compteur-projet.update(0)
    v(1.2cm)
    if h.numbering != none {
      if panoply { block(sticky: true, below: 0.6em, pilule[#nom-niveau1 #counter(heading).display()]) }   // étiquette collée au titre de partie
      else {
        titres(text(0.9 * corps, fill: theme.accent, tracking: 0.2em, upper[#nom-niveau1 #counter(heading).display()]))
        v(-0.3em)
      }
    }
    block(below: 0.5em, titres(text(if panoply { 2.6 * corps } else { 2.2 * corps }, { set par(leading: 0.25em) if panoply; h.body })))
    if panoply { filet-double() } else { line(length: 100%, stroke: 2pt + theme.accent) }
    v(1.2em)
  }
  show heading.where(level: 2): it => if parties {
    let tache = it.supplement == supplement-projet
    let volet = it.supplement == [Volet]
    garde(hauteur: 2 * garde-titre)
    block(width: 100%, above: 2.4em, below: 1em, sticky: true, {
      // guide du projet (fil rouge) : carré de sa couleur dans la marge de gauche, à hauteur du titre, sur toutes les
      // pages, surmonté de la mention « fil rouge » ; numéro (« Guide-Duo_E5.1 », terminé par l'espace demi-cadratin)
      // souligné. Repris du guide MJIE (Perso/Lucie/261010_psychologue-MJIE_ADSEA77) le 11/10/2026
      if tache {
        place(left, dx: -1.47cm, dy: -0.12cm, box(width: 1.26cm, align(center, text(6.5pt, fill: theme.discret, font: theme.police-texte, weight: "regular")[fil rouge])))
        place(left, dx: -1.05cm, dy: 0.18cm, square(size: 0.42cm, fill: fil-rouge))
      }
      show regex("[^\u{2002}]+\u{2002}"): it => if tache [#underline(offset: 3pt, it.text.replace("\u{2002}", ""))#"\u{2002}"] else { it }
      titres(text(if volet { 1.45 * corps } else { 1.75 * corps }, fill: if tache { fil-rouge } else if volet { theme.discret } else { theme.texte },
        [#if it.numbering != none [#text(fill: theme.accent, counter(heading).display())#h(0.6em)] else if it.supplement == [Fiche] [#text(fill: theme.accent, context numero-fiche(it))#h(0.6em)]#it.body]))
    })
  } else { section(it) }
  show heading.where(level: 3): h => if parties { section(h) } else { sous-section(h) }
  show heading.where(level: 4): sous-section

  show outline.entry.where(level: 1): it => { v(0.9em, weak: true); titres(it) }
  // ateliers DUO en rouge (les autres titres de niveau 2 non numérotés, comme les annexes, restent noirs)
  // volets Comprendre et Référence en gris
  show outline.entry.where(level: 2): it => if it.element.supplement == supplement-projet { text(fill: fil-rouge, it) } else if it.element.supplement == [Atelier] { text(fill: theme.accent, it) } else if it.element.supplement == [Volet] { text(fill: theme.discret, it) } else if it.element.supplement == [Fiche] and it.element.numbering == none { it.indented(numero-fiche(it.element), it.inner()) } else { it }

  // couverture ; paramètre couverture : page entière dessinée par le document, posée sans marges
  if couverture != none { page(header: none, footer: none, margin: 0pt, couverture) } else { page(header: none, footer: none, {
    // photo-couverture : image pleine largeur en haut de page, fondue vers le bas (canal alpha préparé par ImageMagick),
    // sous le titre ; credit-photo : mention de l'auteur et de la licence, en bas de la couverture (ajout risques_rocheux, 29/11/2026)
    if photo-couverture != none {
      place(top + left, dx: -marges.inside, dy: -marges.top, block(width: 21cm, {
        set image(width: 21cm)
        photo-couverture
      }))
    }
    v(if photo-couverture != none { 11.5cm } else { 5cm })
    if panoply {
      pilule(surtitre)
      block(above: 1.2em, below: 1.1em, titres(text(3.6 * corps, { set par(leading: 0.2em); titre })))
      filet-double(epais: 4pt)
      v(0.8em)
      text(1.2 * corps, fill: theme.discret, sous-titre)
    } else {
      titres(text(9pt, fill: theme.discret, tracking: 0.2em, upper(surtitre)))
      v(0.2em)
      titres(text(3 * corps, titre))
      v(0.2em)
      text(1.1 * corps, style: "italic", fill: theme.discret, sous-titre)
      v(0.4em)
      line(length: 100%, stroke: 3pt + theme.accent)
    }
    if illustration != none { v(1.5em); illustration }
    v(1fr)
    // if panoply { line(length: 100%, stroke: 0.6pt + theme.texte); v(0.4em) }
    if version != none { text(9pt, fill: theme.discret, version); v(0.5em) }
    text(8pt, fill: theme.discret, credit)
    if credit-photo != none { v(0.3em); text(7pt, fill: theme.discret, credit-photo) }
  }) }
  if verso-couverture != none { page(header: none, footer: none, margin: 0pt, verso-couverture) }

  pagebreak(weak: true, to: if recto { "odd" })
  { set par(leading: 0.55em); set outline.entry(fill: repeat[.]); show outline.entry: set block(above: 0.57em); outline(title: [Sommaire], depth: tdm-profondeur, indent: 1.5em) }

  pagebreak(to: if recto { "odd" })
  // pas de remise à 1 du compteur : le numéro imprimé est celui que montrent les lecteurs de PDF et les renvois du site
  corps-du-manuel.update(true)
  body
}
