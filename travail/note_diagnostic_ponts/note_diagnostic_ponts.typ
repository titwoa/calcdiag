#import "../note_normes_diagnostic-structure/report-theme.typ": *

#let meta = (
  title: "Diagnostic des ponts",
  subtitle: "Ponts, ponceaux et buses",
  document-id: "CalcDiag-NOTE-PONTS",
  version: "1.3",
  version-date: "31/12/2026",
  status: "Document de travail",
  author: "Olivier Turlier",
  organization: "CalcDiag",
  editor: "CalcDiag",
  issue-date: datetime(year: 2026, month: 12, day: 31),
  copyright: "© 2026 Olivier Turlier, sous licence EUPL 1.2",
)
#metadata((
  titre: meta.title, auteur: meta.author, editeur: meta.editor, droits: meta.copyright, version: meta.version,
  sujet: meta.subtitle + ". Surveillance, désordres, cotation IQOA, VSC et IQOA+ comparées, tableau de bord, affouillement, pronostic, et un exemple calculé. " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("diagnostic structurel", "pont", "ouvrage d'art", "ITSEOA", "IQOA", "affouillement", "pont-dalle", "maçonnerie", "précontrainte", "buse métallique", "pronostic"),
)) <pdfmeta>
#let meta-date = meta.issue-date.display("[day].[month].[year]")

// ---- Exemple : données de donnees/exemple.json, calculs ici, en m et m/s ------------------------------------------------------
#let e = json("donnees/exemple.json")
#let (rv, pi, se) = (e.riviere, e.pile, e.semelle)
#let d50 = rv.D50_mm / 1000
#let v-critique = 6 * calc.pow(rv.hauteur_eau, 1 / 6) * calc.pow(d50, 1 / 3)
#let debit = rv.vitesse * rv.hauteur_eau
#let p1 = if rv.vitesse > v-critique { calc.max(0, 0.73 * calc.pow(debit, 2 / 3) / calc.pow(d50, 1 / 6) - rv.hauteur_eau) } else { 0 }
#let lit-reduit = e.pont.largeur_lit - pi.nombre * pi.largeur
#let p2 = rv.hauteur_eau * (calc.pow(e.pont.largeur_lit / lit-reduit, 0.64) - 1)
#let froude = rv.vitesse / calc.sqrt(9.81 * rv.hauteur_eau)
#let k2(angle) = calc.pow(calc.cos(angle * 1deg) + calc.min(pi.longueur / pi.largeur, 12) * calc.sin(angle * 1deg), 0.65)
#let k4 = if d50 >= 0.002 { 0.4 } else { 1.0 }
#let p3(angle) = 2 * pi.K1 * k2(angle) * pi.K3 * k4 * calc.pow(pi.largeur, 0.65) * calc.pow(rv.hauteur_eau, 0.35) * calc.pow(froude, 0.43)
#let semelle(angle) = {
  let p = p1 + p2 + p3(angle)
  let creux = calc.max(0, p - se.profondeur)
  let b = se.largeur - creux
  (p: p, b: b, e: creux / 2, r: creux / 2 / b, etat: if creux / 2 <= b / 6 { "Stable" } else if creux / 2 <= b / 3 { "Moyennement stable" } else { "Instable" })
}
#let droit = semelle(0)
#let biais = semelle(rv.angle_biais)

// Le texte de l'exemple suppose ces résultats : s'ils changent, la compilation s'arrête et le chapitre 9 est à relire
#assert(droit.etat == "Moyennement stable" and biais.etat == "Instable", message: "exemple : la stabilité de la pile a changé, relire le chapitre 9")
#assert(rv.vitesse > v-critique and p1 > p3(0) and p1 > p3(rv.angle_biais), message: "exemple : la part des affouillements a changé, relire le chapitre 9")

// ---- Pronostic de l'exemple : méthode IRP -------------------------------------------------------------------------------------------
#let da = e.dalle
#let proba(d, h) = {
  let (a, b, c) = d
  if h <= a { 0.1 * h / a } else if h <= b { 0.1 + 0.4 * (h - a) / (b - a) } else if h <= c { 0.5 + 0.4 * (h - b) / (c - b) } else { calc.min(1, 0.9 + 0.4 * (h - c) / (c - b)) }
}
#let delais(ans) = (ans / 2, ans, ans * 2)
#let d-dalle = delais((da.mesure_mm - da.diametre_mm * calc.sqrt(da.taux_travail)) / da.perte_mm_an)
#let crue(retour, h) = 1 - calc.pow(1 - 1 / retour, h)
#let cas = (
  (nom: "Garde-corps", consequence: "Majeure", seuil: 0.05, p: h => proba(e.garde_corps.delais, h)),
  (nom: "Pile affouillée", consequence: "Majeure", seuil: 0.05, p: h => crue(e.crue_retour, h)),
  (nom: "Aciers de la dalle", consequence: "Importante", seuil: 0.10, p: h => proba(d-dalle, h)),
)
#let echeance(c) = if (c.p)(1) >= c.seuil { "Court" } else if (c.p)(5) >= c.seuil { "Moyen" } else if (c.p)(10) >= c.seuil { "Long" } else { "Surveiller" }
#let irp(l) = 1 - l.map(p => 1 - p).product()
#let irp-avant = irp(cas.map(c => (c.p)(1)))
#let irp-apres = irp((proba(e.apres.garde_corps, 1), crue(e.apres.crue_retour, 1), proba(e.apres.dalle, 1)))
#let pc(v, d: 1) = [#n(100 * v, d: d)\u{00A0}%]
#let delais-txt(d) = d.map(v => n(v, d: if calc.fract(v) == 0 { 0 } else { 1 })).join(" / ")
#assert(cas.map(echeance) == ("Court", "Moyen", "Long"), message: "exemple : une échéance a changé, relire le chapitre 9")
#assert(irp-avant >= 0.1 and irp-avant < 0.25 and irp-apres < 0.02, message: "exemple : le niveau de l'IRP a changé, relire le chapitre 9")

// ---- Photos : images/photos/, auteurs et licences dans credits.json, repris en fin de note --------------------------------------
#let credits = json("images/photos/credits.json")
#let _numero = counter("photo")
#let planche(..l) = block(above: 1.1em, below: 1.5em, width: 100%, pad(left: -retrait, grid(columns: (1fr,) * 3, column-gutter: 0.35cm, row-gutter: 0.45cm,
  ..l.pos().map(((nom, legende)) => block(width: 100%, breakable: false, {
    _numero.step()
    [#metadata(nom) <photo>]
    block(radius: 3pt, clip: true, below: 0.45em, image("images/photos/" + nom + ".jpg", width: 100%, height: 3.6cm, fit: "cover"))
    set text(size: 8.6pt); set par(leading: 0.5em)
    [#text(weight: "bold", fill: report-accent, context _numero.display()) #legende]
  })))))

// ---- Tableau de bord : huit ponts imaginaires (donnees/exemple.json), lus par trois approches ----------------------------------
#let bord = e.tableau_de_bord
#let ie(p) = calc.min(p.iem, p.ieu)
#let ans-vue(p) = bord.annee - p.vu
#let file(p) = if p.s or p.classe == "3U" { "Agir" } else if ans-vue(p) > bord.delai_visite or p.cache != none { "Aller voir" } else if p.evolution in ("évolutif", "en aggravation") and p.classe in ("2E", "3") { "Programmer" } else { "Suivre" }
#let files = ("Agir", "Aller voir", "Programmer", "Suivre")
#let rang-iqoa(p) = ("3U", "3", "2E", "2", "1").position(c => c == p.classe) + 1
#let rang-vsc(p) = if ie(p) == 1 { 1 } else if ie(p) * p.is <= 4 { 2 } else if ie(p) * p.is <= 8 { 3 } else { 4 }
#assert(files.map(f => bord.ponts.filter(p => file(p) == f).map(p => p.id)) == (("P1", "P6"), ("P3", "P4", "P8"), ("P7",), ("P2", "P5")), message: "tableau de bord : une file a changé, relire le chapitre 4")
#assert(bord.ponts.map(rang-vsc) == (1, 4, 2, 4, 3, 2, 2, 4), message: "tableau de bord : une priorité VSC a changé, relire le chapitre 4")

// Croquis écrits par python/illustrations.py
#let croquis(..noms, legende, larg: 100%) = block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, pad(left: -retrait, figure(stack(spacing: 0.25cm, ..noms.pos().map(nom => image("images/croquis_" + nom + ".svg", width: larg))), caption: legende, supplement: [Figure])))

// Un scénario sur quatre termes : ce qui arrive sans travaux, ce qu'il faut faire
#let _scenario = counter("scenario")
#let matrice(titre, consequence, evolution, action) = block(above: 1.6em, below: 1.8em, width: 100%, breakable: false, pad(left: -retrait, {
  _scenario.step()
  block(below: 0.6em, [#box(fill: report-accent, radius: 2pt, inset: (x: 5pt), outset: (y: 3pt), text(size: 9.5pt, weight: "bold", fill: white, context _scenario.display())) #h(0.3em) #text(size: 10pt, weight: "bold", fill: report-accent, titre) #h(0.4em) #text(size: 8.8pt, fill: report-muted)[Conséquence : #lower(consequence)]])
  set text(size: 8.8pt); set par(leading: 0.5em)
  table(columns: (1.9cm, 1fr, 1fr, 1fr, 1fr), inset: (x: 5pt, y: 5pt), align: left + top,
    fill: (x, y) => if y == 2 and x > 0 { report-pale },
    stroke: (x, y) => if y == 1 { (top: 1.2pt + report-accent) } else if y == 2 { (top: 0.4pt + report-line) },
    ..([], [Moins de 3 mois], [Moins d'un an], [1 à 5 ans], [5 à 10 ans]).map(c => text(size: 8.3pt, weight: "bold", fill: report-accent, c)),
    text(weight: "bold", fill: report-non)[Sans rien faire], ..evolution,
    text(weight: "bold", fill: report-navy)[À faire], ..action)
}))

#show: report-theme.with(title: meta.title, author: meta.author, footer-label: [#meta.document-id · v#meta.version])

// ---- Couverture : motif commun des notes, sur la couleur « fond » du justfile (just couverture) -----------------------------
#page(margin: 0pt, footer: none, background: image("images/couverture.svg", width: 100%, height: 100%))[
  #set text(fill: white)
  #place(top + left, dx: 1.7cm, dy: 1.6cm, image("../assets/logo/logo_calcdiag_blanc.svg", width: 4.8cm, alt: meta.organization))
  #place(bottom + left, dx: 1.7cm, dy: -5.1cm, block(width: 16cm, {
    set par(leading: 0.28em)
    text(size: 47pt, weight: "bold", hyphenate: false, meta.title)
  }))
  #place(bottom + left, dx: 1.7cm, dy: -3.9cm, text(size: 15pt, fill: rgb("#BFE3D2"), meta.subtitle))
  #place(bottom + left, dx: 1.7cm, dy: -1.6cm, text(size: 9.5pt)[#meta.author, #meta-date])
  #place(bottom + right, dx: -1.7cm, dy: -1.6cm, text(size: 9.5pt)[version #meta.version, #lower(meta.status)])
]

#counter(page).update(1)

#heading(numbering: none, outlined: false, bookmarked: true)[Le document en une page]

#repere([Objet], [Un pont routier, un ponceau ou une buse que l'on inspecte, que l'on cote, et pour lequel il faut décider quoi faire et quand. Les murs de soutènement auront leur propre note.])

#repere([Six règles], [
  + *Regarder l'eau deux fois* : celle qui traverse le tablier, celle qui creuse sous les appuis.
  + *Coter l'état, puis dater le risque.* Une classe IQOA ne donne ni l'étendue, ni la vitesse, ni l'enjeu.
  + *Écrire ce que l'on n'a pas vu.* Fondations, intérieur des gaines, dessus de dalle.
  + *Se méfier de ce qui casse sans prévenir* : câble, acier fissuré, fonte, pile affouillée.
  + *Limiter à 3,5 t ou fermer.* Une limite intermédiaire ne se contrôle pas.
  + *Couper l'eau avant de réparer.*
])

#repere([Exemple], [Un pont-dalle imaginaire de #e.pont.annee, deux piles en rivière, coté 2E.])
#tableau((1.35fr, 2.2fr, 0.9fr, 2fr), ([Désordre], [Ce que dit le calcul], [Échéance], [Suite donnée]), 
  [Garde-corps], [Ancrages rouillés : #pc((cas.at(0).p)(1), d: 0) à 1 an], [Aussitôt], [Barrière provisoire, puis remplacement],
  [Pile], [Affouillement de #u(biais.p, "m", d: 1) pour une semelle à #u(se.profondeur, "m", d: 1)], [Moyen], [Sonder le lit, protéger avant 5 ans],
  [Dalle], [Aciers au bout de leur marge dans #n(d-dalle.at(1), d: 0) ans environ], [Long], [Étanchéité, puis béton],
)
#repere([Pronostic], [Risque à un an, sans travaux : #pc(irp-avant, d: 0). Après travaux : #pc(irp-apres). *Le désordre qui se voit le plus, la dalle, est le moins pressé.*])

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

#repere([Limites], [Note non relue par un ingénieur extérieur ; elle ne remplace ni une inspection détaillée, ni un recalcul. Ni séisme, ni ponts à câbles, ni ponts mobiles.])

#pagebreak()
= Quel pont, quel point faible

Le type et l'âge disent où regarder d'abord.

#croquis("parties", [Un pont-dalle, coupé en long.])

#tableau((1.35fr, 2.5fr, 2.5fr), ([Famille], [Ce qui la met en danger], [À regarder d'abord]), large: true,
  [Voûte en maçonnerie], [Appui qui bouge, mortier lessivé], [Naissances, clé, joints, pied des piles],
  [Pont-dalle en béton armé], [Eau qui traverse la dalle. Sur pile, les aciers tendus sont en haut, cachés sous la chaussée.], [Sous-face, abouts, bord des trottoirs],
  [Cadre, portique], [Sol qui bouge : l'ouvrage ne peut pas se déformer librement], [Angles entre traverse et piédroits],
  [Poutres précontraintes par câbles (VIPP)], [Câbles rouillés dans des gaines mal remplies], [Talons, abouts, fissures le long des câbles],
  [Poutres précontraintes par adhérence (PRAD)], [Torons peu enrobés aux abouts], [Abouts, sous les joints de chaussée],
  [Acier, pont mixte], [Fatigue, rouille aux pièges à eau], [Soudures de la membrure basse, dessus des semelles],
  [Poutrelles enrobées], [Rouille des ailes inférieures], [Sous-face, contact entre béton et acier],
  [Buse métallique], [Rouille et abrasion du fond, remblai qui part], [Ligne d'eau, forme, extrémités],
)
#text(size: 8.5pt, fill: report-muted)[Synthèse des catalogues IQOA cités au chapitre 3, des fascicules 32 et 33 de l'instruction @ref_itseoa_32 @ref_itseoa_33 et du compendium des ouvrages d'art de Regrain @ref_compendium.]

#croquis("familles_1", "familles_2", [Le point faible de chaque famille, cerclé de rouge. Coupes de principe.])

#repere([VIPP], [Ces ponts à poutres préfabriquées, précontraintes par des câbles tendus après coulage, vieillissent mal quand ils sont anciens. Sur le réseau national, *tous ceux d'avant 1960 ont été classés en risque fort* @ref_vipp_risques (p. 9). L'instruction cite les VIPP d'avant 1967 parmi les ouvrages à surveiller de près @ref_itseoa_0.])

#repere([Petits ouvrages], [L'instruction vise les ouvrages de 2 m d'ouverture et plus @ref_itseoa_0. En dessous, ponceaux et buses échappent souvent à l'inventaire. Les recenser est le premier diagnostic utile.])

= Qui surveille, et quand

L'instruction technique pour la surveillance et l'entretien des ouvrages d'art (ITSEOA) s'impose à l'État. Les collectivités peuvent s'en inspirer ; un guide leur est destiné @ref_guide_communes. Le pont appartient en principe au propriétaire de la voie qu'il porte.

#tableau((1.5fr, 1.35fr, 3.1fr), ([Action], [Rythme], [Ce qu'elle apporte]),
  [Contrôle annuel], [Chaque année], [Voir une évolution manifeste, lancer l'entretien courant],
  [Visite d'évaluation], [Tous les 3 ans], [Coter l'ouvrage (IQOA)],
  [Inspection détaillée], [Tous les 6 ans], [Relevé complet, au contact. 9 ans pour un ouvrage robuste, 3 ans ou 1 an s'il est vulnérable],
  [Inspection des fondations dans l'eau], [6 ans par défaut], [Plongeurs ou sondage du lit],
  [Visite exceptionnelle], [Après l'évènement], [Crue, choc, séisme],
)
#text(size: 8.5pt, fill: report-muted)[ITSEOA, fascicule 0 @ref_itseoa_0.]

#repere([Trois rôles], [Le propriétaire *décide* et finance. Le gestionnaire *organise* et programme. L'équipe de terrain *constate* et alerte. Un compte rendu qui ne remonte pas ne protège personne.])

== Surveiller plus

#tableau((1.2fr, 2.3fr, 2.4fr), ([Niveau], [Pour], [Condition]),
  [Surveillance renforcée], [Un désordre à suivre, une évolution à confirmer], [Un an au moins, avec un programme écrit],
  [Haute surveillance], [Un risque de rupture que l'on accepte de suivre pour un temps], [Mode de rupture connu, grandeur mesurable, seuils fixés, évolution assez lente pour agir],
)
#text(size: 8.5pt, fill: report-muted)[ITSEOA, fascicule 3, p. 24 à 28 @ref_itseoa_3.]

#repere([Rupture fragile], [La haute surveillance n'y peut rien : l'alarme sonne quand la pièce a déjà cédé. *Pour un câble rouillé ou un acier fissuré, on décharge ou l'on ferme.*], couleur: report-non)

= Reconnaître les désordres

Un *faciès* est l'aspect que prend un désordre. Il oriente vers une cause ; il ne la prouve pas. La colonne « Ce qui tranche » dit comment la vérifier. La dernière donne la classe du catalogue IQOA de la famille, expliquée au chapitre 4.

== Maçonnerie

#planche(
  ("mac_eau", [*Coulures blanches* au pied d'un pont : l'eau a traversé la maçonnerie et dissous la chaux.]),
  ("mac_vegetation", [*Végétation* : les racines ouvrent les joints et cachent la voûte.]),
  ("mac_arche", [*Arches perdues* : il reste une pile et une voûte sur le Tarn.]),
)

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 5pt,
  [Joints vidés], [Mortier en retrait, pierre qui sonne creux], [Eau du remblai, végétation], [Profondeur à la tige], [2 localisé, 3 généralisé],
  [Pierre descellée], [Bloc sorti ou manquant], [Joints vidés, gel, racines], [Compter, situer par rapport à la clé], [2, 2E étendu, 3 généralisé],
  [Eau en voûte], [Coulures, dépôts blancs], [Chaussée ou chape perméable], [Où est l'entrée ? Joints vidés au-dessus ?], [2E],
  [Fissure en clé], [Le long de la voûte ou en travers], [Appui qui s'écarte, décintrement d'origine], [*Y a-t-il un décalage entre les bords ?*], [2E sans rejet, 3U avec],
  [Fissure aux naissances], [D'un seul côté, ou des deux], [Appui qui tourne ou tasse], [Topographie, sondage du lit], [2E des deux côtés, 3U d'un seul],
  [Bombement], [Tympan ou parement qui gonfle], [Poussée du remblai mouillé], [Fil à plomb, drainage], [2E, 3 ou 3U s'il est désorganisé],
  [Pied déchaussé], [Fondation visible, vide dessous], [Lit qui s'abaisse, crue], [Profondeur sous le niveau d'origine], [2 localisé, 3 ou 3U étendu],
)
#text(size: 8.5pt, fill: report-muted)[Catalogue des ponts en maçonnerie @ref_iqoa_maconnerie. Rejet : décalage entre les deux bords de la fissure.]

== Béton armé

#planche(
  ("beton_poutre", [*Éclat sous une poutre*, sous une trace d'eau : les aciers rouillent.]),
  ("beton_eclat", [*Éclat localisé* : la barre rouille, gonfle et chasse le béton.]),
  ("beton_barre", [*Barre à nu* : l'enrobage a disparu.]),
  ("beton_aciers", [*Étriers trop près de la surface* : ils ressortent un à un.]),
  ("beton_chevetre", [*Fissure ouverte* en bout de chevêtre, avec des traces de rouille.]),
  ("beton_fissure", [*Fissure le long d'une barre* : la rouille pousse, l'éclat viendra.]),
  ("beton_mailles", [*Maillage* d'alcali-réaction, ici sur le pilier d'un bâtiment : même aspect sur un pont.]),
  ("beton_eau", [*Stalactites* : l'eau traverse le béton et dépose ce qu'elle a dissous.]),
  ("beton_rive", [*Rive éclatée* sous la glissière, et traces d'eau en sous-face.]),
)

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 5pt,
  [Fissures de flexion], [En travers, au milieu de la travée], [Fonctionnement normal si elles sont fines], [Ouverture et espacement], [1 si fines, sèches et à 30 cm environ ; 3 à 3U à 10 cm ou plus de 0,3 mm],
  [Fissure sur pile], [En travers, près de l'appui], [Flexion sur appui, appui qui tasse], [Ancienne ou récente ? Repères datés], [3, 3U si elle est récente ou évolue],
  [Éclat avec acier rouillé], [Béton parti, barre visible], [Enrobage faible, sel de déverglaçage], [Diamètre restant, carbonatation, chlorures], [2, puis 2E à 3 si la section baisse],
  [Eau à travers la dalle], [Auréole, stalactite], [Étanchéité percée ou absente], [Point d'entrée sur la chaussée], [2 ou 2E],
  [Maillage de fissures], [Mailles régulières, gel ou calcite], [Alcali-réaction], [Carotte et laboratoire, gonflement mesuré], [2E à 3U],
  [Faïençage fin], [Peau craquelée, sans profondeur], [Séchage trop rapide], [Présent depuis l'origine ?], [1 ou 2],
  [Écaillage], [Mortier parti, cailloux visibles], [Gel et sel], [Profondeur, étendue], [2 à 3],
)
#text(size: 8.5pt, fill: report-muted)[Catalogue des ponts-dalles en béton armé @ref_iqoa_dalle.]

#repere([Le plus trompeur], [Sur pile, les aciers les plus chargés sont en haut de la dalle, sous la chaussée. Ils rouillent sans rien montrer dessous. *Une fissure en travers de l'enrobé, au droit d'une pile, se prend au sérieux.*])

== Béton précontraint

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 5pt,
  [Fissure verticale], [Part du bas de la poutre, au milieu de la travée], [Précontrainte insuffisante ou perdue], [Hauteur, cambrure, trafic], [3 à 3U, 3U au-delà des deux tiers],
  [Fissure oblique près de l'appui], [En biais dans l'âme], [Cisaillement et perte de précontrainte], [Expertise immédiate], [3U],
  [Fissure le long d'un câble], [Suit son tracé, souvent dans le talon], [Compression à la mise en tension, gaine mal remplie, eau], [Sèche ou mouillée ? Rouille ?], [1 fine et sèche, 2E à 3 mouillée, 3U avec rouille],
  [Talon fendu], [Fracture horizontale sur plusieurs mètres], [Gel de l'eau des gaines, rouille], [Ouvrir une fenêtre sur le câble], [3U],
  [Cachetage décollé], [Bouchon d'ancrage qui s'ouvre], [Retrait, eau venue du joint], [Rouille à l'ancrage], [1 sec, 2E à 3U mouillé],
)
#text(size: 8.5pt, fill: report-muted)[Catalogue des ponts à poutres précontraintes par post-tension @ref_iqoa_vipp.]

#repere([Sans signe extérieur], [Un câble peut rouiller et se fissurer dans sa gaine, même dans un coulis sain, si de l'eau s'y infiltre @ref_itseoa_32. Les aciers trempés, utilisés entre 1950 et 1972, y sont particulièrement exposés. *Un beau parement ne prouve rien sur les câbles.*], couleur: report-non)

== Acier, poutrelles enrobées

#planche(
  ("metal_about", [*About de poutre rouillé* : signe habituel d'un joint qui fuit au-dessus.]),
  ("metal_coulures", [*Rouille en haut de l'âme* : chercher l'eau entre la dalle et l'acier.]),
  ("metal_boulons", [*Rouille en piqûres* sur un assemblage : la peinture a disparu.]),
  ("metal_noeud", [*Nœud de treillis* : la tôle s'en va par feuilles.]),
  ("metal_rivets", [*Plats percés* : il ne reste que le tour des rivets.]),
  ("metal_semelle", [*Bord de dalle éclaté* au-dessus d'une poutre, sur un pont de moins de vingt ans.]),
)

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 5pt,
  [Peinture usée], [Cloques, écailles, sans rouille], [Âge, eau retenue], [Part de la surface atteinte], [1 sous 10 %, 2 jusqu'à 30 %, 2E au-delà],
  [Rouille en piqûres], [Points, puis petits cratères], [Peinture percée], [Gratter, mesurer l'épaisseur], [2],
  [Rouille généralisée], [Pièce entière, feuilles], [Joint qui fuit, piège à eau], [Épaisseur restante aux ultrasons], [2E, puis 3 à 3U si la section baisse],
  [Rivets qui s'écartent], [Tôles gonflées entre les rivets], [Rouille qui gonfle entre les tôles], [Marteau, jauge d'épaisseur], [Selon la section perdue],
  [Boulon desserré], [Peinture fendue autour de la tête], [Serrage perdu, glissement], [Marteau, clé], [2E pour un, 3U pour plusieurs],
  [*Fissure*], [Trait fin, souvent au bout d'une soudure, trace de rouille], [Fatigue], [Ressuage, magnétoscopie], [3 au minimum, 3U sur une pièce principale],
  [Choc de camion], [Membrure éraflée ou pliée], [Hauteur libre insuffisante], [Section perdue, déformation], [2, ou 3 à 3U],
)
#text(size: 8.5pt, fill: report-muted)[Catalogues des ponts mixtes @ref_iqoa_mixte et des poutrelles enrobées @ref_iqoa_enrobees, le dernier pour le choc. Rivets : fascicule 33 @ref_itseoa_33 ; le catalogue des ponts mixtes n'en parle pas.]

#repere([Fermer], [« Si une fissure est mise en évidence dans une membrure inférieure de poutre principale, il convient de fermer l'ouvrage à toute circulation en attendant les conclusions de l'expertise » @ref_iqoa_mixte (p. 13).], couleur: report-non)

#repere([Le froid], [Un acier ancien peut casser net, sans se déformer, le plus souvent à basse température @ref_itseoa_33. Entaille, fissure et choc l'y préparent.])

== Buses métalliques

#planche(
  ("buse_eau", [*Ligne d'eau* : la tôle change de couleur là où la rouille commence.]),
  ("buse_rouille", [*Rouille généralisée* : la tôle est brune sur tout le tour.]),
  ("buse_route", [*Route emportée* après une forte pluie : il ne reste que les glissières.]),
)

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 4pt,
  [Forme en poire], [Côtés qui rentrent, sommet pointu], [Remblai mal compacté sur les côtés], [Mesurer largeur et hauteur ; *les tôles glissent-elles ?*], [2 à 2E, 3 à 3U si elles glissent],
  [Aplatissement], [Sommet qui descend], [Charge, sol qui tasse], [Même mesure, comparée à l'origine], [1 à 3U],
  [Rouille], [Bande à la ligne d'eau], [Eau, sels, abrasion du zinc], [Épaisseur restante], [1 piqûres, 2 zones, 2E à 3 en feuilles, 3 à 3U percée],
  [Fond usé], [Ondes polies, puis trous], [Graviers transportés], [Vide sous la tôle ?], [2 à 2E, 2E à 3U percé],
  [Bout amont soulevé], [Extrémité qui remonte], [Pression de l'eau dessous], [Coupure étanche en tête], [2E à 3U],
)
#text(size: 8.5pt, fill: report-muted)[Catalogue des buses métalliques @ref_iqoa_buse.]

== Appuis, fondations, équipements

#planche(
  ("appui_fosse", [*Appui affouillé* : la berge est partie, les bois s'accumulent.]),
  ("appui_semelles", [*Vieilles fondations à nu*, au pied d'un pont plus récent.]),
  ("appui_crue", [*Après la crue* : la passerelle a perdu son appui.]),
  ("appui_rouleau", [*Appui à rouleaux rouillé* : s'il se bloque, le pont ne peut plus se dilater.]),
  ("appui_caoutchouc", [*Appui en caoutchouc* fretté : la réglette mesure son déplacement.]),
  ("garde_corps", [*Garde-corps rompu*, remplacé par un ruban : ce n'est pas une protection.]),
)

#tableau((1.3fr, 2fr, 1.75fr, 1.8fr, 1.15fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Classe IQOA]), large: true, pas: 5pt,
  [Fosse au pied d'une pile], [Trou, lit plus bas qu'à l'amont], [Crue, bois coincés, lit qui descend], [*Sonder à la perche* : le trou se rebouche après la crue], [2E alentour, 2E à 3U sous la semelle],
  [Appui en caoutchouc déformé], [Bloc penché], [Retrait, dilatation, freinage], [Comparer le décalage à la moitié de la hauteur], [1 en dessous, 2E à 3 au-delà],
  [Frettes rouillées], [Lignes de rouille sur la tranche], [Caoutchouc fendu, eau du joint], [État des autres appuis], [2E],
  [Rouleau en béton penché], [Incliné, fissuré], [Course dépassée], [Comparer au dixième de la hauteur], [3 ou 3U],
  [Joint de chaussée ouvert], [Bruit, eau sur l'appui], [Usure, chocs], [Regarder l'appui *dessous*], [Équipement],
  [Garde-corps descellé], [Pied rouillé, jeu à la main], [Eau dans le scellement], [Pousser, en restant attaché], [Équipement, *mention S*],
)
#text(size: 8.5pt, fill: report-muted)[Catalogue des piles en béton armé @ref_iqoa_pile. Équipements : fascicule 21 @ref_itseoa_21.]

= Coter l'ouvrage

== IQOA

#tableau((0.6fr, 3.2fr, 2.2fr), ([Classe], [État], [Suite]),
  [*1*], [Bon état apparent], [Entretien courant],
  [*2*], [Structure en bon état ou défauts mineurs], [Entretien spécialisé, sans urgence],
  [*2E*], [Comme 2, mais le défaut peut gagner la structure rapidement], [Entretien spécialisé, *urgent*],
  [*3*], [Structure altérée], [Réparation, sans urgence],
  [*3U*], [Structure gravement altérée], [Réparation *urgente*],
  [*S*], [Mention ajoutée : danger pour les usagers], [Agir tout de suite, quelle que soit la classe],
)
#text(size: 8.5pt, fill: report-muted)[Classification IQOA, 1996 @ref_iqoa_1996, résumée. Seuls les défauts de structure donnent 3 ou 3U ; les appareils d'appui et le sol de fondation en font partie. En principe, la note de l'ouvrage est la plus défavorable de ses parties.]

#croquis("iqoa", [La même travée, de 1 à 3U. Un garde-corps qui cède ajouterait la mention S à chacune.])

== VSC

Les visites simplifiées comparées du Cerema @ref_vsc notent deux choses à part : la *structure* et l'*usage*. L'indice d'état est le plus mauvais des deux.

#tableau((0.6fr, 2.5fr, 2.5fr, 1.7fr), ([Indice], [Structure], [Usage], [Action]),
  [*1*], [Désordre grave, ruine immédiate possible], [Danger immédiat pour les usagers], [Mettre en sécurité],
  [*2*], [Désordre grave, sans ruine immédiate], [Exploitation difficile], [Réparer],
  [*3*], [Matériaux dégradés, sans gravité], [Inconfort], [Entretien spécialisé],
  [*4*], [Bon état], [Bon état], [Entretien courant],
)
#text(size: 8.5pt, fill: report-muted)[Fiche n° 1, p. 11 à 16, résumée. Attention au sens : ici, 1 est le pire. En IQOA, 1 est le meilleur.]

L'état se croise ensuite avec un *indice stratégique*, de 1 (ouvrage vital) à 4, fixé par le gestionnaire. Une seule règle est imposée : un ouvrage d'indice d'état 1 est prioritaire, même s'il compte peu.

== Trois approches comparées

L'ITSEOA dit *qui visite, et quand*. L'IQOA est la note que l'on donne à la visite d'évaluation. Les deux vont ensemble. La VSC est une autre façon de faire, complète elle aussi. « IQOA+ » est une fiche proposée par l'auteur : elle garde la note officielle, et ajoute huit champs.

#repere([Statut d'IQOA+], [*Une proposition, pas encore appliquée ni validée.* Ce n'est pas une version officielle d'IQOA : le Cerema n'y a pas participé. Origine de chaque champ, fiche vierge et essais à faire : note « Deux méthodes en projet » @ref_irp.], couleur: report-non)

#tableau((1.15fr, 1.75fr, 1.75fr, 1.9fr), ([Question], [ITSEOA et IQOA], [VSC], [IQOA+]), large: true,
  [Ce que c'est], [L'instruction de l'État et sa classe], [Une méthode de gestion de parc, du Cerema], [La fiche IQOA, avec huit champs de plus],
  [Pour qui], [Obligatoire pour l'État, reprise par des collectivités], [Tout propriétaire ; aussi quais, digues, bâtiments], [Qui cote déjà en IQOA. *Proposition, sans valeur officielle*],
  [Rythme], [Évaluation tous les 3 ans], [Tous les 3 à 5 ans], [Celui de l'IQOA],
  [La note], [1, 2, 2E, 3, 3U], [État de 1 à 4, le pire des deux indices], [Celle de l'IQOA, inchangée],
  [Danger pour l'usager], [Mention S, à côté de la classe], [*Dans l'indice d'usage*], [Mention S, avec le désordre qui la cause],
  [Enjeu du pont], [Hors de la classe], [*Indice stratégique*], [Trafic, détour, secours],
  [Étendue], [Des mots : localisé, étendu], [Pas de relevé complet], [*Une part, en %*],
  [Vitesse], [E et U disent l'urgence, pas la vitesse], [En comparant les visites], [*Stable, évolutif, en aggravation, inconnue*],
  [Ce qu'on n'a pas vu], [Remarque libre], [Pas de champ dans la fiche n° 1], [*Partie, raison, date de retour*],
  [Une note recopiée], [Ne se voit pas], [Ne se voit pas], [*Se voit : « reconduit », avec la date*],
  [Pour décider], [Classe par classe], [*État croisé avec enjeu*], [Files d'action, puis pronostic daté],
  [Son prix], [Visite d'évaluation], [Visite rapide, visiteur formé], [Saisie plus longue ; l'ancien procès-verbal en main],
)
#text(size: 8.5pt, fill: report-muted)[Notre lecture des textes @ref_itseoa_0 @ref_iqoa_1996 @ref_vsc. En gras : l'approche qui répond le mieux à la question.]

#decide[Pas de guerre des méthodes. L'IQOA pour parler la même langue que les autres. La VSC pour ne pas oublier l'usage et l'enjeu. IQOA+ pour savoir ce que vaut la note, et ce qu'elle cache.]

#pagebreak(weak: true)
== Ce qu'ajoute IQOA+

Chaque champ prend une ligne sur la fiche. Chacun répond à une question que le tableau de bord ne pouvait pas poser.

#tableau((1.25fr, 2.35fr, 2.6fr), ([Champ], [Ce qu'on écrit], [Ce que le tableau de bord en fait]), large: true,
  [1. Étendue], [« Moins de 1 % du tablier »], [Sépare un éclat isolé d'un tablier entier, tous deux en 3],
  [2. Vu ou reconduit], [Observé ce jour, ou recopié de telle visite], [Compte les notes trop vieilles pour être crues],
  [3. Évolution], [Stable, évolutif, en aggravation, inconnue], [Fait passer ce qui bouge avant ce qui est ancien],
  [4. Aspects suspects], [Maillage régulier : gonflement interne ?], [Lance une analyse avant que la classe ne tombe],
  [5. Enjeu], [Trafic, détour, école, secours. *Une seule fois*], [Trie à état égal],
  [6. Non-vu], [Quoi, pourquoi, et quand on y retourne], [Remplit le programme des visites],
  [7. Points de vue], [Même photo, du même endroit], [Montre deux dates côte à côte],
  [8. Un nom par désordre], [« ST-02 », pour toujours], [Suit un désordre, et donne sa *vitesse*],
)

#repere([Reconduit], [Une cote recopiée d'une visite à l'autre finit par passer pour une observation. *Écrire « non revu depuis » coûte une ligne* et change la lecture du rapport.])

== De la fiche au tableau de bord

Le tableau de bord ne note rien. Il lit les fiches, et range les ponts en quatre files. Une règle simple décide, toujours dans cet ordre :

#etapes(
  ([Agir], [Mention S, ou classe 3U. Aujourd'hui, sans calcul.]),
  ([Aller voir], [Note de plus de #bord.delai_visite ans, ou partie vitale jamais vue. On ne programme pas sur une note que l'on ne croit pas.]),
  ([Programmer], [Classe 2E ou 3, et le désordre avance. Le pronostic du chapitre 8 donne la date.]),
  ([Suivre], [Tout le reste, y compris un 3 petit et immobile.]),
)

#let teinte-file = (report-non, rgb("#C98500"), report-accent, report-muted)
#block(above: 1.4em, below: 1.2em, breakable: false, width: 100%, pad(left: -retrait, grid(columns: (1fr,) * 4, column-gutter: 0.3cm,
  ..files.zip(teinte-file).map(((f, c)) => { let l = bord.ponts.filter(p => file(p) == f)
    block(width: 100%, height: 4.1cm, stroke: 0.6pt + report-line, radius: 3pt, clip: true, {
      block(width: 100%, fill: c, inset: (x: 7pt, y: 6pt), below: 0.6em, text(fill: white, weight: "bold")[#f #h(1fr) #l.len()])
      set text(size: 8.4pt); set par(leading: 0.45em)
      for p in l { block(inset: (x: 7pt), above: 0.55em, below: 0.55em)[*#p.id, #p.nom* \ #text(fill: report-muted)[#p.classe#if p.s [ S] · #p.raison]] }
    }) }))))
#text(size: 8.5pt, fill: report-muted)[Huit ponts imaginaires, au 31/12/#bord.annee. P1 est le pont du chapitre 9. Files calculées par la règle ci-dessus.]

#repere([En annexe], [Les trois fiches remplies pour P1, et l'écran entier, page #context counter(page).at(<annexe>).first().])

== Les mêmes ponts, trois listes

#tableau((0.45fr, 1.75fr, 0.8fr, 0.8fr, 0.75fr, 1fr, 0.75fr, 0.75fr, 1.1fr), ([], [Pont], [Classe], [Étendue], [Vu en], [Évolution], [IQOA], [VSC], [IQOA+]), large: true, alignement: (left, left, left, right, right, left, right, right, left),
  ..bord.ponts.map(p => (p.id, p.nom, [#p.classe#if p.s [ S]], [#if p.part == 0 [–] else [#p.part %]], if ans-vue(p) > bord.delai_visite { text(weight: "bold", fill: report-non)[#p.vu] } else { [#p.vu] }, p.evolution, [#rang-iqoa(p)], [#rang-vsc(p)], file(p))).flatten(),
)
#text(size: 8.5pt, fill: report-muted)[IQOA : rang de la classe, 1 pour 3U. VSC : état 1 d'abord, puis état × indice stratégique, 4 au plus en priorité 2, 8 au plus en priorité 3. Ce croisement est notre choix : la méthode le laisse au gestionnaire. Indices dans `donnees/exemple.json`.]

#repere([Ce qu'on voit], [
  - *P1* : 2E, donc au milieu de la liste IQOA. La VSC et IQOA+ le mettent en tête, à cause du garde-corps.
  - *P2* : 3, donc deuxième. Mais 1 % de la surface, et rien ne bouge : il attend.
  - *P3* : 2, donc en bas de la liste IQOA. Ses câbles n'ont jamais été vus. La VSC le remonte, parce qu'il compte beaucoup. *Seul le champ « non-vu » dit quoi aller voir.*
  - *P4* : 2E depuis #bord.ponts.at(3).vu, recopié à chaque visite. La note n'est pas fausse : elle est périmée.
])

#repere([À compter chaque mois], [Ponts en « Agir » sans mesure prise ; notes de plus de #bord.delai_visite ans ; non-vus dont la date est passée ; désordres d'évolution inconnue. *Chaque nombre ouvre sa liste de ponts.* Le tri d'un grand parc et la vérification des pronostics sont dans la note « Calculer un pronostic » @ref_note_pronostic (chapitres 12 et 13).])

#repere([Limites], [Une fiche plus riche n'aide que si elle est remplie. L'étendue et l'évolution s'estiment à l'œil : deux visiteurs peuvent différer. IQOA+ n'a pas encore été essayé en vrai sur un parc entier, et ne remplace pas la note officielle.])

= Remonter à la cause

Le désordre visible est souvent au bout d'une chaîne. On répare le premier maillon.

#tableau((1fr, 4.6fr), ([Chaîne], [Déroulement]), large: true,
  [Étanchéité], [Chape percée → eau et sel dans la dalle → aciers du haut rouillés → éclats → coulures dessous],
  [Joint], [Joint rompu ou bloqué → eau sur l'about et l'appui → appui grippé → efforts parasites et béton éclaté],
  [Drainage], [Barbacanes bouchées → eau derrière la culée → poussée → fissure, déversement],
  [Rivière], [Crue ou lit qui descend → pile affouillée → tassement → fissures sur pile → eau dans la dalle],
  [Gonflement], [Granulat réactif, ou béton trop chaud au coulage → gel ou sels qui gonflent → maillage → rien ne l'arrête, on coupe l'eau pour le ralentir],
  [Fatigue], [Détail de soudure défavorable et poids lourds → fissure lente → rupture d'une pièce],
)
#text(size: 8.5pt, fill: report-muted)[Compendium de Regrain @ref_compendium.]

Quatre questions, dans l'ordre :

#etapes(
  ([Où ?], [Milieu de travée, appui, angle, clé. L'endroit dit quel effort est en jeu.]),
  ([Par où passe l'eau ?], [La trace est plus bas que l'entrée. Remonter jusqu'à la chaussée.]),
  ([Depuis quand ?], [Photos de la réception, visites passées, date des crues et des travaux.]),
  ([Seul ou en série ?], [Dix ponts semblables avec le même désordre : la cause est dans la conception ou le béton. Un seul : elle est sur place.]),
)

= L'affouillement

L'eau enlève le sol sous un appui. Rien ne se voit du pont, et la rupture ne prévient pas. La méthode du Cerema @ref_affouillement (p. 31 à 37) additionne trois creusements.

#tableau((1.2fr, 2.1fr, 2.7fr), ([Creusement], [Cause], [Calcul]), large: true,
  [$P_1$, général], [La crue remue tout le fond du lit], [$0.73 q^(2\/3) \/ D_50^(1\/6) - y$, si la vitesse dépasse $V_"c" = 6 y^(1\/6) D_50^(1\/3)$],
  [$P_2$, rétrécissement], [Les piles réduisent la largeur], [$y [(W_1 \/ W_2)^(0.64) - 1]$],
  [$P_3$, local], [Le tourbillon au pied de la pile], [$2 K_1 K_2 K_3 K_4 a^(0.65) y^(0.35) F_"r"^(0.43)$],
)
#text(size: 8.5pt, fill: report-muted)[En m et m/s. $y$ : hauteur d'eau ; $q$ : vitesse × hauteur ; $D_50$ : taille médiane des grains ; $W_1$, $W_2$ : largeur du lit sans et avec les piles ; $a$, $L$ : largeur et longueur de la pile ; $F_"r" = V \/ sqrt(g y)$. $K_1$ : 0,9 à 1,1 selon la forme du nez. $K_2 = (cos theta + (L\/a) sin theta)^(0.65)$, $theta$ : angle du courant. $K_3$ : 1,1. $K_4$ : 1 pour un grain sous 2 mm, 0,4 au-delà.]

#croquis("creux", [Les trois creusements s'additionnent au pied de la même pile.])

#repere([Vitesse inconnue], [Le guide propose 3 m/s en rivière de pente inférieure à 1 %, 6 en rivière torrentielle, 10 en torrent. Une étude hydraulique vaut mieux.])

#repere([La semelle], [Si le creux dépasse la profondeur $h$ de la semelle, elle perd une bande de sol : $B' = B - (P - h)$, et la charge s'excentre de $e = (P - h)\/2$. Stable si $e <= B'\/6$, moyennement stable jusqu'à $B'\/3$, instable au-delà.])

#repere([Sur place], [Sonder le lit à la perche ou au sonar, *autour* de chaque appui, et noter la cote par rapport à un repère fixe. Revenir après chaque crue. Un lit plat en été ne prouve rien : le trou s'est rempli de graviers lâches.])

#repere([Aggravants], [Bois coincés contre une pile, seuil aval qui s'efface, extraction de graviers, courant qui a tourné. Le guide majore le débit de 13 ou 20 % pour le climat à venir.])

= Investiguer utilement

On ne mesure que ce qui change une décision. D'abord une méthode qui voit large, puis un prélèvement là où elle alerte.

#tableau((1.6fr, 2.4fr, 2.2fr), ([Depuis l'extérieur], [Question], [Limite]), large: true, pas: 5.5pt,
  [Archives, plans], [Quel type, quels câbles, quelle profondeur de fondation ?], [Plans souvent absents ou non conformes],
  [Marteau], [Où le béton, la pierre ou le rivet sonne-t-il creux ?], [Surface seulement],
  [Fissuromètre, repères datés], [La fissure bouge-t-elle ?], [Un an, avec la température],
  [Nivellement], [Un appui a-t-il tassé ?], [Demande un état de référence],
  [Épreuve de charge], [Le pont se comporte-t-il comme le calcul ?], [Ne dit rien d'une rupture fragile],
  [Perche, sonar, plongeurs], [Le lit a-t-il baissé, la semelle est-elle visible ?], [Un trou rempli passe inaperçu],
)

#tableau((1.6fr, 2.4fr, 2.2fr), ([Dans la matière], [Question], [Limite]), large: true, pas: 5.5pt,
  [Pachomètre, radar], [Où sont les aciers et les gaines, sous quel enrobage ?], [Ne voit pas la rouille],
  [Potentiel de corrosion], [Où les aciers rouillent-ils sans doute ?], [Une probabilité, pas une perte de section],
  [Carbonatation, chlorures], [L'air ou le sel a-t-il atteint les aciers ?], [Un point à la fois ; relever l'enrobage au même endroit],
  [Fenêtre sur l'acier], [Combien de section reste-t-il ?], [La seule réponse sûre ; à reboucher aussitôt],
  [Gammagraphie], [La gaine est-elle remplie ?], [Source radioactive, zone évacuée, épaisseur limitée],
  [Ultrasons, ressuage, magnétoscopie], [Quelle épaisseur d'acier, y a-t-il une fissure ?], [Décaper d'abord],
)
#text(size: 8.5pt, fill: report-muted)[Compendium de Regrain @ref_compendium. Gammagraphie puis fenêtres sur les câbles des VIPP : @ref_vipp_risques (p. 42). Le guide Investigations de CalcDiag décrit les appareils.]

#repere([Pas vu], [Lister les parties non visitées, la raison, et la date où elles le seront. Une pile sous l'eau non inspectée n'est pas une pile « sans désordre ».])

= Danger, pronostic, échéance

== Mettre en sécurité

#tableau((1.5fr, 2.4fr, 2.3fr), ([Mesure], [Pour], [Attention]),
  [Écarter le public], [Béton ou pierre qui tombe, garde-corps descellé], [Barrière qui résiste, pas un ruban],
  [Limiter à 3,5 t], [Résistance incertaine], [Portique : moins de 2,50 m de large, moins de 3 m de haut],
  [Fermer aux véhicules], [Rupture possible sous charge], [Obstacles physiques et déviation],
  [Fermer à tous], [Rupture possible sous le poids propre], [Dessous aussi : route, berge, rivière],
  [Étayer], [Pièce identifiée et sol portant], [Un étai mal placé crée des efforts que le pont n'a jamais eus],
)
#text(size: 8.5pt, fill: report-muted)[ITSEOA, fascicule 3 @ref_itseoa_3. Limites réellement applicables : 3,5 t, interdiction à tout véhicule, fermeture totale.]

#repere([Préparer], [Le projet d'arrêté, l'itinéraire de déviation et le numéro d'astreinte se préparent *avant*. En extrême urgence, l'équipe sur place ferme, puis rend compte.])

== Donner une date

La méthode est celle de l'indice de risque prévisionnel (IRP), *une proposition pas encore appliquée* @ref_irp, expliquée dans la note « Calculer un pronostic » @ref_note_pronostic. Le délai est ce qui reste avant le seuil, divisé par la vitesse. On retient 10 % de probabilité au délai pessimiste, 50 % au probable, 90 % à l'optimiste.

#tableau((1fr, 2.7fr, 1fr), ([Conséquence], [Exemples], [Seuil d'action]), alignement: (left, left, right),
  [Majeure], [Travée ou pile qui tombe, personne qui chute], [5 %],
  [Importante], [Poutre ou dalle perdue, pont fermé aux camions], [10 %],
  [Modérée], [Éclat, joint, enrobé], [25 %],
)

#repere([Et la crue ?], [Une pile ne s'use pas, elle attend sa crue. Si une crue de retour $T$ ans suffit, la probabilité en $h$ années est $1 - (1 - 1\/T)^h$. Une crue « cinquantennale » a #pc(crue(50, 10), d: 0) de chances d'arriver en dix ans.])

== Sept scénarios

Pour un désordre *actif*. La mesure sur place corrige l'ordre des choses.

#matrice([Pile ou culée affouillée], [Majeure],
  ([Rien de visible depuis la route], [La fosse se creuse à chaque crue], [Semelle à nu, appui qui tasse], [Perte d'une travée, un jour de crue]),
  ([Sonder le lit ; fermer en alerte de crue], [Étude hydraulique, enlever les bois], [Enrochements calculés, ou reprise de la fondation], [Sonder après chaque crue]))
#matrice([Dalle ou poutres en béton armé qui rouillent], [Importante],
  ([Éclats possibles sous le pont], [Taches et fissures nouvelles], [Barres amincies], [Limite de charge nécessaire]),
  ([Purger, protéger le dessous], [Trouver l'entrée d'eau, mesurer les aciers], [Étanchéité et joints, *puis* béton], [Potentiel de corrosion, tous les 6 ans]))
#matrice([Câbles de précontrainte atteints], [Majeure],
  ([Rupture possible sans signe], [Fils qui cassent un à un], [Fissures en travers, poutre qui descend], [Ruine d'une poutre]),
  ([Décharger ou fermer si une fissure traverse la poutre], [Gammagraphie, fenêtres, recalcul], [Précontrainte ajoutée ou remplacement ; étanchéité], [Surveillance renforcée, écoute des fils]))
#matrice([Acier fissuré], [Majeure],
  ([La fissure avance à chaque camion], [Elle quitte la soudure, gagne l'âme], [Rupture, souvent par grand froid], [Sans objet : on n'attend pas]),
  ([Fermer si c'est la membrure basse], [Expertise, mêmes détails partout ailleurs], [Réparation étudiée, trafic limité], [Contrôle des soudures, tous les 3 ans]))
#matrice([Voûte dont l'appui bouge ou dont le mortier part], [Majeure],
  ([Peu de changement visible], [Joints vidés, pierres qui descendent], [Décalage dans la voûte], [Effondrement]),
  ([Cintrer si une pierre descend], [Sonder l'appui, suivre les fissures], [Étanchéité, joints et coulis à la chaux], [Dévégétaliser, niveler tous les 6 ans]))
#matrice([Buse percée], [Majeure],
  ([Trou au fond, remblai qui part], [Creux dans la chaussée], [Tôles qui glissent], [La chaussée s'effondre, souvent en crue]),
  ([Regarder la chaussée au-dessus ; fermer si elle se creuse], [Mesurer épaisseurs et forme], [Radier en béton, tubage ou remplacement], [Forme et épaisseur, tous les 3 ans]))
#matrice([Garde-corps ou retenue descellé], [Majeure],
  ([Chute possible aujourd'hui], [Autres poteaux atteints], [Tronçon entier à refaire], [Sans objet]),
  ([Barrière provisoire], [Remplacer, reprendre les scellements], [Traiter la longrine et l'eau], [Contrôle annuel à la main]))

#text(size: 8.5pt, fill: report-muted)[L'ordre dans le temps et les rythmes de contrôle sont notre lecture ; aucun texte ne les fixe.]

= Exemple : un pont-dalle de #e.pont.annee

Un pont imaginaire en béton armé, trois travées de #e.pont.travees.map(v => str(v)).join(", ", last: " et ") m, deux piles dans une rivière à galets.

== Constats et cotation

#tableau((1.55fr, 2.3fr, 0.75fr, 2.4fr), ([Partie], [Constat], [IQOA], [Ce qu'ajoute IQOA+]), large: true,
  [Dalle], [Éclats, barres visibles peu réduites], [2], [4 % de la sous-face, travée centrale ; 2 % il y a six ans],
  [Étanchéité], [Coulures sous la dalle], [2E], [Entrée d'eau : joint de trottoir amont],
  [Pile amont], [Fosse au pied, semelle non visible], [2E], [Constat *reconduit* d'il y a neuf ans, lit non sondé depuis],
  [Garde-corps], [Trois poteaux qui bougent], [S], [Trottoir emprunté par des écoliers],
  [Ouvrage], [La plus défavorable], [*2E, S*], [Détour de 14 km],
)
#text(size: 8.5pt, fill: report-muted)[Classes : catalogues @ref_iqoa_dalle et @ref_iqoa_pile. Constats imaginaires.]

#repere([Lecture], [La cote 2E demande un entretien urgent. Elle ne dit pas *lequel des trois* passe en premier. Le calcul, si.])

== La pile en crue

#tableau((1.75fr, 1.05fr, 3.1fr), ([Donnée], [Valeur], [D'où elle vient]),
  [Vitesse en crue], u(rv.vitesse, "m/s", d: 1), [Étude hydraulique supposée, crue de retour #e.crue_retour ans. À défaut, le guide donne 3 m/s],
  [Hauteur d'eau], u(rv.hauteur_eau, "m", d: 1), [Même étude],
  [Grain médian], [#rv.D50_mm mm], [Galets et graviers, tamisés sur place],
  [Largeur du lit], u(e.pont.largeur_lit, "m", d: 1), [Relevé ; #u(lit-reduit, "m", d: 1) entre les piles],
  [Pile], [#n(pi.largeur, d: 1) × #u(pi.longueur, "m", d: 0)], [Relevé, nez arrondi : $K_1 = 1$],
  [Semelle], [#u(se.largeur, "m", d: 1) à #u(se.profondeur, "m", d: 1)], [Largeur et profondeur sous le lit : plan de #e.pont.annee],
  [Courant], [0° ou #rv.angle_biais°], [Dans l'axe de la pile au plan ; en biais aujourd'hui, un banc de galets l'a dévié],
)

#calcul(
  ([Mise en mouvement], $V_"c" = 6 y^(1\/6) D_50^(1\/3)$, [#u(v-critique, "m/s"), dépassée]),
  ([Général], $P_1 = 0.73 q^(2\/3) \/ D_50^(1\/6) - y$, u(p1, "m")),
  ([Rétrécissement], $P_2 = y [(W_1\/W_2)^(0.64) - 1]$, u(p2, "m")),
  ([Local, dans l'axe], $P_3 = 2 K_1 K_2 K_3 K_4 a^(0.65) y^(0.35) F_"r"^(0.43)$, u(p3(0), "m")),
  ([Local, à #rv.angle_biais°], [$K_2$ passe de 1 à #n(k2(rv.angle_biais))], u(p3(rv.angle_biais), "m")),
)

#tableau((1.3fr, 1fr, 1fr, 1fr, 1fr, 1.7fr), ([Courant], [Creux $P$], [Largeur $B'$], [Écart $e$], [$e\/B'$], [Semelle]), alignement: (left, right, right, right, right, left), large: true,
  [Dans l'axe], u(droit.p, "m"), u(droit.b, "m"), u(droit.e, "m"), n(droit.r), droit.etat,
  [À #rv.angle_biais°], u(biais.p, "m"), u(biais.b, "m"), u(biais.e, "m"), text(weight: "bold", fill: report-non, n(biais.r)), text(weight: "bold", fill: report-non, biais.etat),
)

#{
  // Coupe à l'échelle : lit, semelle, creux dans l'axe et en biais
  let (larg, haut, k) = (13.4cm, 5cm, 0.95cm)
  let lit = 1.35cm
  let coupe(x0, s, titre, teinte) = {
    let axe = x0 + 3.25cm
    let creux = s.p * k
    let bas = lit + se.profondeur * k
    place(dx: x0, dy: 0cm, box(width: 6.5cm, align(center, text(size: 9pt, weight: "bold", fill: report-navy, titre))))
    place(dx: x0, dy: 0.55cm, rect(width: 6.5cm, height: lit - 0.55cm, fill: rgb("#D6E9F2")))
    place(dx: x0, dy: lit, rect(width: 6.5cm, height: haut - lit, fill: rgb("#E9E1D0")))
    // Le creux part de l'amont (à gauche) et mord sous la semelle de P − h
    let bord = axe - se.largeur * k / 2
    let mord = calc.max(0, s.p - se.profondeur) * k
    place(dx: 0cm, dy: 0cm, polygon(fill: rgb("#D6E9F2"), stroke: (paint: teinte, thickness: 1pt), (x0, lit), (bord - 0.35cm, lit + creux), (bord + 0.02cm, lit + creux), (bord + mord, bas), (bord, bas), (bord, lit)))
    place(dx: axe - pi.largeur * k / 2, dy: 0.4cm, rect(width: pi.largeur * k, height: bas - 0.4cm - 0.4cm, fill: rgb("#8D99A3")))
    place(dx: bord, dy: bas - 0.4cm, rect(width: se.largeur * k, height: 0.4cm, fill: rgb("#6E7B86")))
    place(dx: axe + 0.5cm, dy: bas + 0.35cm, text(size: 8.3pt, fill: teinte)[#s.etat])
    place(dx: x0 + 0.1cm, dy: lit + creux + 0.12cm, text(size: 8.3pt, fill: teinte)[$P$ = #u(s.p, "m")])
  }
  figure(caption: [Creux calculé au pied de la pile, à l'échelle sur la verticale. La semelle est à #u(se.profondeur, "m", d: 1) sous le lit ; la forme du creux est schématique.], supplement: [Figure], block(width: larg, height: haut, {
    coupe(0cm, droit, [Courant dans l'axe], report-accent)
    coupe(6.9cm, biais, [Courant à #rv.angle_biais°], report-non)
  }))
}

#croquis("pile", larg: 90%, [La pile amont, avant et après.])

#decide[La pile ne tient plus en crue de retour #e.crue_retour ans. Le béton n'y est pour rien : *le courant a tourné*. On sonde le lit cette année, on enlève le banc de galets avec l'accord de la police de l'eau, puis on protège la semelle.]

== Les aciers de la dalle

#croquis("dalle", larg: 90%, [La dalle, vue en coupe. L'eau passe au-dessus, le béton tombe en dessous.])

#calcul(
  ([Marge], [taux de travail #n(da.taux_travail) au recalcul], [#n(100 * (1 - da.taux_travail), d: 0) % d'acier]),
  ([Diamètre limite], $#da.diametre_mm sqrt(#n(da.taux_travail))$, u(da.diametre_mm * calc.sqrt(da.taux_travail), "mm")),
  ([Délai], [(#n(da.mesure_mm, d: 1) − #n(da.diametre_mm * calc.sqrt(da.taux_travail))) / #n(da.perte_mm_an, d: 1) mm par an], u(d-dalle.at(1), "ans", d: 1)),
)
#text(size: 8.5pt, fill: report-muted)[Barres de #da.diametre_mm mm, mesurées à #n(da.mesure_mm, d: 1) après brossage. Taux de travail et vitesse : hypothèses de l'exemple, à remplacer par un recalcul et par deux mesures datées. Moment supposé proportionnel à la section d'acier.]

== Pronostic et échéances

#tableau((1.35fr, 1.05fr, 1.25fr, 0.65fr, 0.7fr, 0.7fr, 0.75fr, 0.9fr), ([Désordre], [Conséquence], [Délais, ans], [Seuil], [1 an], [5 ans], [10 ans], [Échéance]), alignement: (left, left, right, right, right, right, right, right), large: true,
  ..cas.zip((delais-txt(e.garde_corps.delais), [Crue #e.crue_retour ans], delais-txt(d-dalle))).map(((c, d)) => (c.nom, c.consequence, d, pc(c.seuil, d: 0), ..(1, 5, 10).map(h => { let v = (c.p)(h); if v >= c.seuil { text(weight: "bold", fill: report-non, pc(v)) } else { pc(v) } }), echeance(c))).flatten(),
)
#text(size: 8.5pt, fill: report-muted)[Délais du garde-corps : estimation, poteaux déjà mobiles. Dalle : pessimiste, deux fois plus vite ; optimiste, deux fois moins vite.]

#donnees((pc(irp-avant), [IRP à 1 an, sans travaux : élevé]), (pc(irp-apres), [IRP à 1 an, après travaux : faible]))
#text(size: 8.5pt, fill: report-muted)[IRP : probabilité qu'au moins un des trois scénarios survienne dans l'année. Après travaux, hypothèses : #e.apres.dalle.map(v => str(v)).join(", ", last: " et ") ans pour la dalle et le garde-corps, crue de retour #e.apres.crue_retour ans pour la pile protégée. Faible au-dessous de 2 %, modéré jusqu'à 10 %, élevé jusqu'à 25 % @ref_irp.]

#tableau((1.05fr, 3.3fr, 2fr), ([Terme], [Préconisation], [Pourquoi à ce terme]), large: true,
  [Très court], [Barrière provisoire devant le garde-corps. Purger le béton qui sonne creux. Fermer le pont en alerte de crue, tant que le lit n'est pas sondé.], [Des personnes passent],
  [Court], [Remplacer le garde-corps. Sonder le lit autour des deux piles. Déboucher les gargouilles, refaire le joint de trottoir.], [Garde-corps : #pc((cas.at(0).p)(1), d: 0) à 1 an, pour un seuil de 5 %],
  [Moyen], [Rétablir le courant, protéger la semelle amont. Refaire l'étanchéité.], [Pile : #pc((cas.at(1).p)(5)) à 5 ans, pour un seuil de 5 %],
  [Long], [Réparer le béton de la dalle, une fois l'eau coupée. Nouvelle mesure des aciers.], [Dalle : #pc((cas.at(2).p)(10), d: 0) à 10 ans, pour un seuil de 10 %],
)

= Réparer et entretenir

#etapes(
  ([Évacuer l'eau], [Gargouilles, descentes, barbacanes, fossés. Le moins cher, et le plus utile.]),
  ([Refaire l'étanchéité et les joints], [Avant de toucher au béton, à la pierre ou à l'acier.]),
  ([Réparer la structure], [Une fois l'eau coupée, la cause connue.]),
  ([Protéger], [Peinture, revêtement, enrochements. Puis noter le nouvel état de référence.]),
)

#tableau((1.35fr, 2.2fr, 2.6fr), ([Remède], [Pour], [Attention]),
  [Ragréage], [Éclats de béton], [Dégager *derrière* la barre. Avec du sel, la rouille repart autour de la reprise.],
  [Injection rigide], [Fissure stable], [Inutile si elle bouge : elle s'ouvre à côté],
  [Pontage souple], [Fissure qui respire], [Arrête l'eau, ne renforce pas],
  [Rejointoiement], [Joints de maçonnerie vidés], [Mortier proche de l'ancien, drainage d'abord],
  [Enrochements], [Pied de pile], [Taille et filtre calculés. Déversés au hasard, ils cachent la fosse],
  [Peinture], [Acier sans perte de section], [Supprimer le piège à eau ; plomb dans les peintures anciennes],
  [Remplacer un appui], [Appui bloqué ou écrasé], [Vérinage étudié, joint refait en même temps],
)
#text(size: 8.5pt, fill: report-muted)[Compendium de Regrain @ref_compendium. Entretien des petits ponts : guide des communes @ref_guide_communes_2 et dégradations mineures @ref_preventif.]

#repere([Chaque année], [Nettoyer gargouilles, joints et sommiers. Arracher les jeunes pousses. Enlever les bois coincés. Pousser le garde-corps. Une photo de chaque appui, du même endroit.])

#repere([Le rapport], [Identité et plan, parties vues et non vues, constats *sans leur cause*, cote, causes, danger immédiat, pronostic daté, préconisations, repères pour la prochaine visite.])

#pagebreak(weak: true)
#heading(numbering: none)[Annexe : trois fiches, un écran] <annexe>

La même visite, du même pont imaginaire, écrite de trois façons : c'est l'exemple du chapitre 9, le pont P1. Mises en page de l'auteur : elles montrent ce que chaque méthode demande, *pas les imprimés officiels*.

#let _fond(c) = c.lighten(90%)
#let pastille(c, t) = box(fill: c, radius: 2pt, inset: (x: 4pt), outset: (y: 2.5pt), text(fill: white, weight: "bold", size: 8pt, t))
#let teinte-iqoa = ("1": rgb("#2A7A34"), "2": rgb("#56800F"), "2E": rgb("#96700A"), "3": rgb("#B85A00"), "3U": report-non)
#let teinte-vsc = (report-non, rgb("#B85A00"), rgb("#96700A"), rgb("#2A7A34"))
#let cl(c) = pastille(teinte-iqoa.at(c), c)
#let mention-s = pastille(report-non, [S])
#let ind(i) = pastille(teinte-vsc.at(i - 1), str(i))
#let champ(i) = box(baseline: 0.12em, circle(radius: 0.55em, fill: report-accent, stroke: none, align(center + horizon, text(fill: white, weight: "bold", size: 7.4pt, str(i)))))
#let fiche(titre, droite, c, corps) = block(width: 100%, breakable: false, above: 1.2em, below: 1.2em, pad(left: -retrait, block(width: 100%, stroke: 0.8pt + c, radius: 4pt, clip: true, {
  set text(size: 8.8pt); set par(leading: 0.5em, spacing: 0.7em)
  block(width: 100%, fill: c, inset: (x: 9pt, y: 7pt), above: 0pt, below: 0pt, text(fill: white)[#text(size: 11pt, weight: "bold", titre) #h(1fr) #droite])
  block(width: 100%, inset: (x: 9pt, y: 9pt), above: 0pt, below: 0pt, corps)
})))
#let grille(cols, tetes, ..l) = table(columns: cols, inset: (x: 5pt, y: 4.5pt), align: left + horizon, stroke: 0.5pt + report-line, fill: (x, y) => if y == 0 { report-pale }, ..tetes.map(t => text(weight: "bold", fill: report-navy, t)), ..l)
#let identite(..l) = grid(columns: (1fr,) * l.pos().len(), column-gutter: 8pt, ..l.pos().map(((a, b)) => [#text(size: 7.8pt, fill: report-muted, a) \ #b]))
#let p1 = bord.ponts.at(0)

#heading(level: 2, numbering: none)[La fiche IQOA]

#fiche([IQOA · procès-verbal de visite], [Classe de l'ouvrage : *#p1.classe, S*], report-navy, {
  identite(([Ouvrage], [P1, pont-dalle de #e.pont.annee]), ([Travées], [#e.pont.travees.map(str).join(" + ") m]), ([Franchit], [une rivière]), ([Visite], [#p1.vu, évaluation]))
  grille((2.1fr, 3.4fr, 0.7fr, 0.7fr), ([Partie], [Désordre], [Classe], [S]),
    table.cell(colspan: 4, fill: report-pale)[*I · Équipements*],
    [Garde-corps], [Trois poteaux qui bougent], [], mention-s,
    table.cell(colspan: 4, fill: report-pale)[*II · Éléments de protection*],
    [Étanchéité], [Coulures sous la dalle], cl("2E"), [],
    table.cell(colspan: 4, fill: report-pale)[*III · Structure*],
    [Dalle], [Éclats, barres visibles peu réduites], cl("2"), [],
    [Fondations, lit de la rivière], [Fosse au pied de la pile amont], cl("2E"), [],
    table.cell(colspan: 2)[*L'ouvrage : la classe la plus défavorable*], cl(p1.classe), mention-s,
  )
})
#text(size: 8.5pt, fill: report-muted)[Les trois parties sont celles des procès-verbaux du Sétra @ref_iqoa_pv (p. 7). Sur l'imprimé, chaque désordre porte un numéro de catalogue et un dessin.]

#repere([Ce qu'elle dit], [Il faut un entretien urgent, et un danger existe pour les usagers. *Elle ne dit pas que la fosse n'a pas été revue depuis neuf ans*, ni que les éclats ont doublé.])

#heading(level: 2, numbering: none)[La fiche VSC]

#let objets = e.vsc_objets
#let ie-objet(o) = calc.min(o.iem, o.ieu)
#assert(calc.min(..objets.map(o => o.iem)) == p1.iem and calc.min(..objets.map(o => o.ieu)) == p1.ieu, message: "fiche VSC : les objets ne donnent plus les indices de P1, corriger donnees/exemple.json")

#fiche([VSC · visite simplifiée comparée], [Indice d'état : *#ie(p1)* · indice stratégique : *#p1.is*], rgb("#3B4A8C"), {
  identite(([Ouvrage], [P1, pont-dalle de #e.pont.annee]), ([Découpé en], [#objets.len() objets]), ([Enjeu], [écoliers, détour de 14 km]), ([Visite], [#p1.vu]))
  grille((1fr, 2.3fr, 0.75fr, 2.3fr, 0.7fr, 0.75fr), ([Objet], [Structure], [IEm], [Usage], [IEu], [IE]),
    ..objets.map(o => ([*#o.objet*], o.structure, ind(o.iem), o.usage, ind(o.ieu), ind(ie-objet(o)))).flatten(),
    table.cell(colspan: 5)[*L'ouvrage : le plus petit indice de tous*], ind(ie(p1)),
  )
  [*Action de niveau 1* : mettre en sécurité tout de suite. Puis niveau 2 pour les piles : sonder, étudier, conforter.]
})
#text(size: 8.5pt, fill: report-muted)[IEm : indice d'état mécanique. IEu : indice d'état d'usage. IE : le plus petit des deux @ref_vsc (p. 11 à 15). Ici, 1 est le pire. VSC est une marque déposée du Cerema.]

#let case-vsc(i, s) = { let l = bord.ponts.filter(p => ie(p) == i and p.is == s); let r = rang-vsc((iem: i, ieu: i, is: s))
  block(width: 100%, height: 1.25cm, fill: teinte-vsc.at(r - 1).lighten(78%), stroke: 0.6pt + white, inset: 4pt, { place(top + right, text(size: 7pt, fill: teinte-vsc.at(r - 1))[priorité #r]); align(center + bottom, text(size: 10pt, weight: "bold", fill: report-ink, l.map(p => p.id).join(" · "))) }) }
#block(breakable: false, width: 100%, above: 1.2em, below: 1.2em, figure(supplement: [Figure], caption: [Les huit ponts du chapitre 4, rangés par la VSC. Le découpage en priorités est notre choix ; seule la ligne du bas est imposée.], {
  set text(size: 8.6pt)
  grid(columns: (2.6cm,) + (2.6cm,) * 4, align: center + horizon,
    ..(4, 3, 2, 1).map(i => (align(right, pad(right: 6pt)[État #ind(i)]), ..(1, 2, 3, 4).map(s => case-vsc(i, s)))).flatten(),
    [], ..(1, 2, 3, 4).map(s => pad(top: 5pt)[Enjeu *#s*]))
}))

#repere([Ce qu'elle dit], [Le garde-corps suffit à mettre le pont en priorité 1. *Le danger d'usage pèse autant que la ruine.* En échange, on ne sait plus combien de béton est touché.])

#heading(level: 2, numbering: none)[La fiche IQOA+]

#fiche([IQOA+ · proposition, pas encore appliquée], [Classe : *#p1.classe, S* · file : *#file(p1)*], rgb("#1F5F4A"), {
  identite(([Ouvrage], [P1, pont-dalle de #e.pont.annee]), ([Visite], [#p1.vu, évaluation]), ([Enjeu #champ(5)], [écoliers, détour de 14 km]))
  grille((0.75fr, 2.2fr, 0.65fr, 1.45fr, 1.15fr, 1.35fr), ([Nom #champ(8)], [Désordre], [Classe], [Étendue #champ(1)], [Évolution #champ(3)], [Vu #champ(2)]),
    [EQ-01], [Garde-corps : poteaux qui bougent], mention-s, [3 poteaux], [évolutif], [ce jour],
    [PR-01], [Étanchéité : coulures. Entrée : joint de trottoir amont], cl("2E"), [travée centrale], [inconnue], [ce jour],
    [ST-01], [Dalle : éclats, barres peu réduites], cl("2"), [*4 % de la sous-face*, 2 % il y a six ans], [évolutif], [ce jour],
    [FO-01], [Pile amont : fosse au pied], cl("2E"), [non mesurée], [inconnue], text(fill: report-non, weight: "bold")[reconduit de #(p1.vu - 9)],
  )
  grid(columns: (1fr, 1fr), column-gutter: 10pt, row-gutter: 8pt,
    [*Non vu* #champ(6) \ Semelle et lit au pied de la pile amont : eau trop haute. *Retour aux basses eaux de #(p1.vu + 1).*],
    [*Aspects suspects* #champ(4) \ Maillage régulier, gonflement : cherchés, non trouvés.],
    [*Points de vue* #champ(7) \ V1 : sous-face, depuis la rive gauche. V2 : pile amont, depuis la berge.],
    [*Ce qui en sort* \ ST-01 gagne un tiers de point par an : (4 − 2) ÷ 6.])
})
#text(size: 8.5pt, fill: report-muted)[Les numéros renvoient aux huit champs du chapitre 4. Proposition, sans valeur officielle @ref_irp.]

#repere([Ce qu'elle dit], [Deux choses à faire, et non une. *Aujourd'hui, une barrière devant le garde-corps. Aux basses eaux, sonder la pile*, que personne n'a revue.])

#heading(level: 2, numbering: none)[L'écran]

#block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, pad(left: -retrait, figure(block(stroke: 0.6pt + report-line, radius: 3pt, clip: true, image("images/tableau_ponts.png", width: 100%)), caption: [Capture du tableau de bord des huit ponts, rempli par leurs fiches IQOA+. À ouvrir dans un navigateur : `tableaux/ponts.html`.], supplement: [Figure])))

#heading(numbering: none)[Références]

#set text(size: 8pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)

#heading(numbering: none)[Crédits des photos]

#set text(size: 8pt)
Photos de Wikimedia Commons, recadrées et réduites. Celles sous licence Creative Commons gardent leur licence ; la licence de la note ne s'y applique pas. Textes des licences : #link("https://creativecommons.org/licenses/")[creativecommons.org/licenses]. Elles illustrent un aspect, pas l'état actuel des ouvrages montrés.

#context pad(left: -retrait, { set par(leading: 0.45em, spacing: 0.6em)
  let l = query(<photo>).enumerate().map(((i, m)) => { let c = credits.at(m.value)
    [*#(i + 1)* #c.auteur, #c.licence#if c.page != "" [, #link(c.page)[page]].] })
  grid(columns: (1fr,) * 3, column-gutter: 0.5cm, ..l.chunks(calc.ceil(l.len() / 3)).map(c => c.join(parbreak())))
})

#set text(size: 9pt)
#repere([Versions], [*#meta.version* du #meta.version-date : statut d'IQOA+ et de l'IRP. *1.2* du 31/12/2026 : croquis, trois fiches remplies et écran en annexe. *1.1* du 31/12/2026 : IQOA, VSC et IQOA+ comparés, tableau de bord. *1.0* du 31/12/2026 : première édition.])
#repere([Colophon])[
  *Olivier Turlier* : choix du sujet et de la forme, fiche IQOA+, méthode IRP et compendium des ouvrages d'art. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : rédaction, calculs et mise en page, à la demande de l'auteur.
]
#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources consultées en décembre 2026.]
