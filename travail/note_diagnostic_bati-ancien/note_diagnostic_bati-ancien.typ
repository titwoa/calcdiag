#import "../note_normes_diagnostic-structure/report-theme.typ": *

#let meta = (
  title: "Diagnostic des bâtiments anciens",
  subtitle: "Bâti ancien et monuments historiques",
  document-id: "CalcDiag-NOTE-BATI-ANCIEN",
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
  sujet: meta.subtitle + ". Démarches, matériaux, altérations, sondages, pronostic, et un exemple calculé. " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("diagnostic structurel", "bâti ancien", "monument historique", "maçonnerie", "plancher bois", "plancher fer", "sondages", "faciès d'altération", "pronostic"),
)) <pdfmeta>
#let meta-date = meta.issue-date.display("[day].[month].[year]")

// ---- Exemple : données de donnees/exemple.json, calculs ici, en kN et m ---------------------------------------------------
#let e = json("donnees/exemple.json")
#let pl = e.plancher
#let g-plancher = 0.1 * (5 + pl.remplissage_cm) + pl.plafond
#let solive(b, h) = {
  let (L, i, w) = (pl.portee, b * calc.pow(h, 3) / 12, b * h * h / 6)
  let par-m2(p) = p / pl.entraxe - g-plancher
  let fleche = par-m2(8 * 9.6 * e.chene.E * 1000 * i / (e.limite_fleche * calc.pow(L, 3)))
  let flexion = par-m2(8 * e.chene.flexion * 1000 * w / (L * L))
  let tranchant = par-m2(4 * e.chene.cisaillement * 1000 * b * h / (3 * L))
  (fleche: fleche, flexion: flexion, tranchant: tranchant, q: calc.min(fleche, flexion, tranchant))
}
#let classe(q) = if q < e.q { "Trop faible" } else if q <= 1.25 * e.q { "Juste" } else { "Large" }
#let solives = e.solives.map(s => s + solive(s.b, s.h))
#let (sA, sB, sC) = solives
#let b-sain = sB.b - 2 * e.sondage_B.chaque_flanc
#let h-sain = sB.h - e.sondage_B.sous_face
#let sB2 = solive(b-sain, h-sain)

#let tr = e.trumeau
#let aire = tr.entraxe * pl.portee / 2
#let volume = (tr.entraxe * tr.hauteur_niveau - tr.baie.largeur * tr.baie.hauteur) * tr.niveaux * tr.epaisseur
#let N-mur = volume * tr.poids_volumique
#let N-g = tr.niveaux * aire * g-plancher
#let N-q = tr.niveaux * aire * e.q
#let N-toit = aire * (tr.couverture + tr.neige)
#let N = N-mur + N-g + N-q + N-toit
#let contrainte(ep) = N / (tr.largeur * ep) / 1000
#let admise(j) = 0.4 * tr.mortier_rupture / calc.clamp(j, 1, 4)
#let mesnager = 15 * (tr.poids_volumique / 10 - 0.83) / (2.82 - tr.poids_volumique / 10)
#let s1 = contrainte(tr.epaisseur)
#let ep-degarni = tr.epaisseur - 0.10
#let s2 = contrainte(ep-degarni)

// Le texte de l'exemple suppose ces résultats : s'ils changent, la compilation s'arrête et le chapitre 9 est à relire
#assert(solives.map(s => classe(s.q)) == ("Trop faible", "Juste", "Large"), message: "exemple : le classement des solives a changé, relire le chapitre 9")
#assert(sB2.q < e.q and sA.flexion > 1.25 * e.q and sB2.flexion > 1.25 * e.q, message: "exemple : la conclusion sur les solives a changé, relire le chapitre 9")
#assert(admise(tr.joint_cm) < mesnager / 10, message: "exemple : la pierre limite le trumeau, relire le chapitre 9")
#assert(s2 < admise(4) + 0.1 and s2 > admise(4) and s1 < admise(4), message: "exemple : la conclusion sur le trumeau a changé, relire le chapitre 9")

// ---- Pronostic de l'exemple : méthode IRP, délais = marge ÷ vitesse, probabilité linéaire par morceaux ------------------------
#let pr = e.pronostic
#let proba(d, h) = {
  let (a, b, c) = d
  if h <= a { 0.1 * h / a } else if h <= b { 0.1 + 0.4 * (h - a) / (b - a) } else if h <= c { 0.5 + 0.4 * (h - b) / (c - b) } else { calc.min(1, 0.9 + 0.4 * (h - c) / (c - b)) }
}
#let delais(ans) = (ans / 2, ans, ans * 2)
// Perte par flanc qui amène la solive B à la contrainte admise ; la sous-face perd deux fois plus, comme au sondage
#let x-critique = { let (bas, haut) = (0.0, sB.b / 2)
  for _ in range(40) { let m = (bas + haut) / 2; if solive(sB.b - 2 * m, sB.h - 2 * m).flexion > e.q { bas = m } else { haut = m } }
  bas }
#let creux-critique = (tr.epaisseur - N / 1000 / (tr.largeur * admise(4))) / 2
#let d-corniche = pr.corniche.delais
#let d-appui = delais((pr.appui.sain_cm - pr.appui.minimum_cm) / pr.appui.vitesse_cm)
#let d-section = delais((x-critique - e.sondage_B.chaque_flanc) * 1000 / pr.section.vitesse_mm)
#let d-joints = delais((creux-critique * 1000 - pr.joints.creux_mm) / pr.joints.vitesse_mm)
#let cas = (
  (nom: "Corniche", consequence: "Modérée", seuil: 0.25, p: h => 1 - calc.pow(1 - proba(d-corniche, h), pr.corniche.nombre)),
  (nom: "Appui d'une solive", consequence: "Importante", seuil: 0.10, p: h => proba(d-appui, h)),
  (nom: "Section de la solive B", consequence: "Importante", seuil: 0.10, p: h => proba(d-section, h)),
  (nom: "Joints du trumeau", consequence: "Importante", seuil: 0.10, p: h => proba(d-joints, h)),
)
#let echeance(c) = if (c.p)(1) >= c.seuil { "Court" } else if (c.p)(5) >= c.seuil { "Moyen" } else if (c.p)(10) >= c.seuil { "Long" } else { "Surveiller" }
#let irp(l) = 1 - l.map(p => 1 - p).product()
#let irp-avant = irp(cas.slice(1).map(c => (c.p)(1)) + (pr.fond_facade,))
#let irp-apres = irp((proba(pr.apres.bois, 1), proba(pr.apres.bois, 1), proba(pr.apres.joints, 1), pr.fond_facade))
#let pc(v, d: 1) = [#n(100 * v, d: d)\u{00A0}%]
#let delais-txt(d) = d.map(v => n(v, d: if v < 1 { 1 } else { 0 })).join(" / ")
#assert(cas.map(echeance) == ("Court", "Moyen", "Long", "Long"), message: "exemple : une échéance a changé, relire le chapitre 9")
#assert(irp-avant >= 0.02 and irp-avant < 0.1 and irp-apres < 0.02, message: "exemple : le niveau de l'IRP a changé, relire le chapitre 9")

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
  #place(bottom + left, dx: 1.7cm, dy: -3.9cm, text(size: 15pt, fill: rgb("#F0CDB4"), meta.subtitle))
  #place(bottom + left, dx: 1.7cm, dy: -1.6cm, text(size: 9.5pt)[#meta.author, #meta-date])
  #place(bottom + right, dx: -1.7cm, dy: -1.6cm, text(size: 9.5pt)[version #meta.version, #lower(meta.status)])
]

#counter(page).update(1)

#heading(numbering: none, outlined: false, bookmarked: true)[Le document en une page]

#repere([Objet], [Un bâtiment d'avant le béton armé : murs en pierre ou en brique, planchers en bois ou en fer, mortier de chaux. Protégé ou non.])

#repere([Six règles], [
  + *Demander d'abord si le bâtiment est protégé.* La réponse change qui décide, et les délais.
  + *Chercher l'eau* avant de chercher la charge.
  + *Relever, calculer, puis sonder.* Le calcul désigne les pièces à ouvrir.
  + *Un sondage n'a de valeur que s'il change une décision.*
  + *Dater chaque préconisation* : très court, court, moyen ou long terme.
  + *Garder ce qui travaille.* Une pièce qui dépasse la limite de flèche du neuf n'est pas une pièce qui casse.
])

#repere([Exemple], [Un immeuble imaginaire, vers 1880. Charge d'usage demandée : #u(e.q, "kN/m²", d: 1).])
#tableau((1.7fr, 1.2fr, 1.1fr, 3fr), ([Pièce], [Admis], [Tri], [Suite donnée]),
  ..solives.map(s => ([#s.nom, #n(s.b * 100, d: 0) × #n(s.h * 100, d: 0) cm], u(s.q, "kN/m²", d: 1), classe(s.q))).zip(([Pas de sondage : à renforcer, ou flèche acceptée par écrit.], [Sondée. Bois sain réduit : #u(sB2.q, "kN/m²", d: 1).], [Conservée, sans sondage.])).map(((a, b)) => (..a, b)).flatten(),
  [Trumeau en moellon], [#u(admise(tr.joint_cm), "MPa")], [Large], [#u(s1, "MPa") demandé. Conservé, joints à regarnir.],
)
#repere([Pronostic], [Risque à un an, sans travaux : #pc(irp-avant). Après travaux : #pc(irp-apres). La corniche se purge tout de suite ; l'appui pourri s'étaie, puis se répare avant 5 ans.])

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

#repere([Limites], [Note non relue par un ingénieur extérieur ; elle ne remplace pas son étude. Le Code du patrimoine est cité d'après les pages du ministère de la Culture. Ni séisme, ni feu. Les textes de calcul sont dans la note « Normes applicables au diagnostic structurel » @ref_note_normes.])

#pagebreak()
= Ce qui change avec l'ancien

#tableau((1.1fr, 2fr, 2.6fr), ([Sujet], [Bâtiment récent], [Bâtiment ancien]),
  [Plans], [Souvent disponibles], [Rares ou faux. Le relevé les remplace.],
  [Matériau], [Une classe, une norme], [Pierre, bois et métal variables d'une pièce à l'autre.],
  [Mur], [Rigide, chaîné], [Moellons dans un mortier de chaux : il se déforme sans rompre. Tenu par les planchers et les tirants.],
  [Plancher], [Flèche limitée], [Souple dès l'origine, jusqu'à L/150 @ref_fredet_laurent (§ 15.5).],
  [Eau], [Arrêtée par des barrières], [Entre et ressort. Un enduit au ciment la bloque.],
  [Histoire], [Courte], [Murs percés, étages ajoutés, planchers rechargés.],
)

#repere([Conséquence], [Vérifier l'ancien comme du neuf conduit à des renforts excessifs. La charte ICOMOS l'admet : une analyse propre au bâtiment peut justifier une autre approche de la sécurité (principe 2.8) @ref_icomos_structures. Cette approche s'écrit, avec ses raisons, dans le rapport.])

#repere([Règles d'époque], [L'annexe nationale de la XP CEN/TS 17440 les admet à trois conditions : accord entre les parties, pas de signe important de détérioration, vérification complémentaire à l'ELU. Rapporté par le guide Codifab, p. 20 @ref_codifab_guide_bois.])

= Le bâtiment est-il protégé ?

À vérifier avant la première visite : base Mérimée, Atlas des patrimoines, mairie, unité départementale de l'architecture et du patrimoine (UDAP).

#tableau((0.95fr, 1.9fr, 1.7fr, 1.5fr), ([Situation], [Démarche pour des travaux], [Délai], [Interlocuteur]), large: true,
  [Classé], [Autorisation du préfet de région (L. 621-9). Programme transmis avec un diagnostic (R. 621-22). Maîtrise d'œuvre confiée à un architecte qualifié, pour restaurer ou réparer.], [6 mois après l'enregistrement d'un dossier complet ; 12 si le ministre se saisit du dossier.], [DRAC, conservation des monuments historiques (CRMH)],
  [Inscrit], [Permis de construire ou déclaration préalable, avec l'accord du préfet de région. Autres travaux : déclaration à la DRAC (L. 621-27).], [Déclaration 4 mois avant les travaux.], [Mairie, puis DRAC],
  [Abords], [Autorisation pour ce qui change l'aspect extérieur. Périmètre délimité ; à défaut, 500 m en vue du monument.], [Celui de l'autorisation demandée.], [Mairie, architecte des Bâtiments de France],
  [Non protégé], [Droit commun de l'urbanisme.], [Celui de l'autorisation demandée.], [Mairie],
)
#text(size: 8.5pt, fill: report-muted)[Ministère de la Culture @ref_mc_classe @ref_mc_inscrit @ref_mc_guide_classes ; Service-Public @ref_sp_mh. Une protection peut ne porter que sur une façade, un escalier ou une pièce : lire l'arrêté.]

#repere([Sans autorisation], [L'entretien : maintenir en état, sans changer l'aspect ni les matériaux.])

#repere([Étais], [Sur un immeuble classé, un étaiement ou une couverture provisoire demande aussi une autorisation, sauf péril immédiat @ref_sp_mh. En cas de danger : étayer, photographier, prévenir la DRAC le jour même.])

#repere([Sondages], [Le contrôle de l'État commence dès les études préparatoires (R. 621-20) @ref_mc_classe. Nous n'avons pas trouvé de règle propre aux sondages. Avant tout prélèvement, même petit : *envoyer à la DRAC le plan des sondages et attendre sa réponse écrite.*])

== Le diagnostic attendu

Pour un immeuble classé, le guide du ministère en fixe le contenu @ref_mc_guide_classes (p. 6) :

- relevés et état des lieux de la partie à restaurer ;
- nature et *causes* de toutes les altérations ;
- synthèse des études historiques et techniques ;
- hypothèses de restauration, avec une estimation sommaire ;
- études complémentaires nécessaires.

= La démarche

La charte ICOMOS la compare à la médecine : l'histoire du patient, le diagnostic, le traitement, le contrôle. Et l'on recommence tant qu'un doute subsiste (principe 1.6) @ref_icomos_structures.

#etapes(
  ([Mettre à l'abri], [Étais, périmètre fermé, parcours sûr pour le public. Bâche ou réparation de toiture : l'eau d'abord.]),
  ([Lire l'histoire], [Archives, cartes postales, permis, actes, plan des carrières, carte géologique. Dater chaque partie : l'âge donne le métal et le type de plancher.]),
  ([Relever], [Du faîtage aux fondations : ce qui porte, ce qui est porté. Faux aplombs, flèches, affaissements. Un relevé 3D les donne en une visite.]),
  ([Suivre l'eau], [Toiture, descentes, réseaux enterrés, pied des murs. Passage caméra dans les évacuations avant toute fouille.]),
  ([Calculer], [Chaque pièce supposée saine. On trie : trop faible, juste, large.]),
  ([Sonder], [Les pièces justes, les points humides, les appuis cachés.]),
  ([Conclure], [Cause, gravité, évolution. Puis remède, délai et suivi.]),
)

== Trier avant de sonder

Méthode de Fredet et Laurent @ref_fredet_laurent (§ 15.4 et 28.4). On compare la charge admise par la pièce saine à la charge demandée.

#tableau((1.1fr, 1.6fr, 3fr), ([Tri], [Charge admise]  , [Suite]),
  [Trop faible], [Moins que demandé], [Pas de sondage : la pièce sera de toute façon renforcée, soulagée ou remplacée.],
  [Juste], [De 0 à 25 % de plus], [Sondage obligatoire : la moindre perte de bois ou de métal la fait passer sous la limite.],
  [Large], [Plus de 25 % de plus], [Examen à l'œil. Sondage s'il y a un signe d'altération ou une zone humide.],
)

#repere([Toujours sonder], [Les pièces dont la chute entraîne le reste : poutres maîtresses, poitrails, poteaux, trumeaux chargés @ref_fredet_laurent (§ 28.5).])

== Phaser

#tableau((1.2fr, 2.7fr, 2fr), ([Phase], [Contenu], [On passe à la suite si]),
  [0. Sécuriser], [Étais, accès, mise hors d'eau], [Personne n'est exposé],
  [1. Mesurer], [Relevé, archives, réseaux, jauges sur les fissures], [Une cause reste à prouver],
  [2. Sonder l'utile], [Sondages qui changent une décision], [Le doute porte sur la sécurité ou le coût],
  [3. Sonder encore], [Fouilles, carottes, essais de sol complémentaires], [Le projet en dépend],
  [Surveiller], [Mêmes points, même saison : à 1 an, 3 ans, puis tous les 5 ans], [Un seuil est dépassé],
)
#text(size: 8.5pt, fill: report-muted)[Phasage et rythme tirés de nos missions ; aucun texte ne les impose. Fissures : 6 à 12 mois de suivi, pour voir passer les saisons.]

= Reconnaître les matériaux

== Poids

#tableau((2fr, 1fr, 2.4fr, 1fr), ([Matériau], [kN/m³], [Ouvrage], [kN/m²]),
  [Calcaire dur, grès], [25], [Parquet sur solives], [0,5],
  [Calcaire tendre], [18], [Parquet, solives et faux plafond], [0,75],
  [Granit], [27], [Plancher rempli de $x$ cm de plâtras], [$0.1 (5 + x)$],
  [Brique pleine], [20], [Voûtains en brique de 11 cm], [2,7],
  [Mortier de chaux], [17], [Pan de bois hourdé au plâtre, 12 cm], [1,5],
  [Plâtre], [10 à 13], [Carreaux de grès, par cm], [0,22],
  [Chêne], [6,5 à 12], [Toiture en tuile mécanique], [1,3],
  [Résineux], [5 à 6,5], [Toiture en ardoise ; en tuile creuse], [1,2 ; 1,7],
)
#text(size: 8.5pt, fill: report-muted)[@ref_fredet_laurent (annexe A.1), charpente comprise pour les toitures. 1 daN/m² vaut 0,01 kN/m².]

#repere([Piège], [Un vieux plancher creusé a souvent été remis de niveau par-dessus. On trouve jusqu'à 30 cm et plus de charges ajoutées @ref_fredet_laurent (§ 24.1). *Ouvrir le sol et mesurer l'épaisseur, au milieu et au bord.*])

== Maçonnerie

Le mortier est presque toujours plus faible que la pierre, et un joint mince le retient. La contrainte admise dépend donc du joint. Formule de Tourtay @ref_fredet_laurent (§ 9.6) :

#calcul(
  ([Contrainte admise], $sigma_"a" = (4 sigma_"r") / (10 e)$, [$e$ en cm, de 1 à 4]),
  ([Mortier ancien], $sigma_"r" = #n(tr.mortier_rupture, d: 1) "MPa"$, [sans essai]),
  ([Plafond], [un dixième de la résistance de la pierre ou de la brique], [toujours]),
)

#donnees(..(1, 2, 3, 4).map(j => (u(admise(j), "MPa"), [joint de #j cm#if j == 1 [ ou moins] else if j == 4 [ ou plus]])))

#repere([Au-delà], [Des murs en pierre de taille bien appareillés travaillent à 2 MPa et plus. S'ils sont intacts, on les garde. S'il faut les charger davantage, on essaie le mortier et la pierre, ou l'on mesure au vérin plat.])

== Bois

#tableau((1.8fr, 1fr, 1fr), ([Contrainte admise, MPa], [Chêne], [Résineux]), alignement: (left, right, right),
  [Flexion], [11,5], [10],
  [Compression le long du fil], [10], [9,5],
  [Compression en travers, aux appuis], [4], [2],
  [Cisaillement], [1,5], [1,2],
  [Module en flexion], [10 000], [9 500],
)
#text(size: 8.5pt, fill: report-muted)[@ref_fredet_laurent (tab. 15.1), d'après les règles CB 71. Coefficient 3 sur la rupture déjà compris : ne pas le mélanger avec les coefficients de l'Eurocode 5.]

#repere([Repères], [Bois équarri à la hache : avant le milieu du #smallcaps[xix]#super[e] siècle. Trait de scie régulier : après. Au-dessous de 22 % d'humidité, les champignons ne se développent pas.])

== Fer, fonte, acier

#let dates = ([Avant 1891], [1891 à 1903], [1903 à 1915], [1915 à 1927], [1927 à 1933], [1933 à 1946], [1946 à 1956], [Après 1956])
#tableau((1.4fr, 1fr, 1fr), ([Construction], [Fer, MPa], [Acier, MPa]), alignement: (left, right, right),
  ..dates.zip(([60], [65], [65], [–], [–], [–], [–], [–]), ([–], [85], [100], [120], [130], [140], [144], [160])).flatten(),
)
#text(size: 8.5pt, fill: report-muted)[Contraintes admises en traction et en flexion, @ref_fredet_laurent (§ 16.2). Module : 190 000 MPa pour le fer, 210 000 pour l'acier.]

#repere([Fer ou acier ?], [Avant 1890, presque toujours du fer. Après 1915, de l'acier. Entre les deux, prélever un échantillon.])
#repere([Ne pas souder], [Le fer puddlé est fait de fibres et de scories : il se boulonne. Pour un acier ancien, analyse chimique d'abord : au-delà de 0,40 % de carbone équivalent, la soudure risque de fissurer @ref_canopee_essais.], couleur: report-non)
#repere([La fonte], [Bonne en compression, faible en traction (50 et 10 MPa admis en 1869, @ref_fredet_laurent, § 16.2), elle casse sans prévenir. Une colonne se garde ; elle ne se perce pas et ne se charge pas de côté sans étude.])

= Reconnaître les altérations

Un *faciès* est l'aspect que prend un matériau quand il s'altère. Il oriente vers une cause ; il ne la prouve pas. La colonne « Ce qui tranche » dit comment la vérifier, la dernière renvoie au scénario du chapitre 8.

== Pierre

#planche(
  ("pierre_alveoles", [*Alvéoles* dans un grès, ici sur un rocher : même aspect en façade.]),
  ("pierre_delitage", [*Délitage* : le soubassement d'une église s'ouvre en feuillets.]),
  ("pierre_plaque", [*Plaque* : la peau de la pierre se fend et se décolle.]),
  ("pierre_croix", [*Désagrégation* : le fût a perdu sa surface, grain après grain.]),
  ("pierre_relief", [*Relief effacé*, dépôts sombres sous la corniche.]),
  ("pierre_balustre", [*Éclats et arêtes perdues* sur un appui mouluré.]),
)

#tableau((1.1fr, 2fr, 1.9fr, 1.9fr, 0.95fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Scénario]), large: true, pas: 5pt,
  [Alvéoles], [Trous arrondis, souvent reliés], [Sels et vent, pierre peu homogène], [Dosage des sels, provenance de l'eau], [Pierre],
  [Délitage], [Feuillets qui suivent les lits de la pierre], [Pierre posée en délit, gel, eau], [Sens des lits, comparé à la charge], [Pierre, chute],
  [Desquamation], [Écailles ou plaques parallèles à la surface, sans lien avec les lits], [Sels ou gel sous la surface, joint au ciment], [Sonner au marteau, mesurer l'épaisseur], [Pierre, chute],
  [Désagrégation], [Sable ou poudre sous le doigt], [Sels, gel, pollution], [Profondeur atteinte, humidité], [Pierre],
  [Croûte noire], [Dépôt dur et sombre, à l'abri de la pluie], [Pollution, gypse], [Sonner : la pierre est parfois en poudre dessous], [Pierre, chute],
  [Efflorescence], [Voile ou duvet blanc en surface], [Eau qui s'évapore en laissant ses sels], [Nature des sels, chemin de l'eau], [Mur],
  [Éclat], [Morceau détaché, souvent près d'une agrafe], [Fer qui gonfle en rouillant, choc, surcharge], [Détecteur de métaux, trace de rouille], [Chute],
  [Fissure de la pierre], [Trait qui traverse le bloc], [Charge concentrée, appui dur, tassement], [Traverse-t-elle aussi les joints ?], [Mur],
)
#text(size: 8.5pt, fill: report-muted)[Définitions d'après le glossaire de l'ICOMOS @ref_iscs. Causes et vérifications : glossaire, @ref_mc_pierre et @ref_fredet_laurent.]

#repere([Le plus trompeur], [Les sels qui cristallisent *sous* la surface ne se voient pas. La pierre sonne creux, puis part en plaque. Une façade sans trace blanche n'est donc pas une façade sans sels.])

== Mur, joint, enduit

#planche(
  ("mur_lezarde", [*Lézarde* : elle suit les joints et passe par l'ouverture.]),
  ("mur_baie", [*Fissure à l'angle d'une baie*, point faible du mur.]),
  ("mur_porche", [*Fissures en escalier* de part et d'autre d'un oculus, au-dessus d'un arc.]),
  ("mur_cheminee", [*Fissure ouverte* au-dessus d'une cheminée, sur toute la hauteur.]),
  ("mur_brique", [*Brique éclatée* : le mortier, plus dur, reste en saillie.]),
  ("mur_depots", [*Coulures blanches* : l'eau traverse le mur et dépose ce qu'elle a dissous.]),
  ("mur_enduit", [*Enduit décollé* : il cloque, se fend, puis tombe.]),
  ("mur_enduit2", [*Enduit par plaques* autour d'une descente rouillée.]),
  ("mur_infiltration", [*Infiltration* en tête de mur : auréoles et plâtre qui tombe.]),
)

#tableau((1.1fr, 2fr, 1.9fr, 1.9fr, 0.95fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Scénario]), large: true, pas: 5pt,
  [Joint creusé], [Mortier en retrait, sable au pied], [Eau qui ruisselle ou circule dans le mur], [Profondeur à la tige, sur les deux faces], [Mur],
  [Ventre], [Parement bombé, sonne creux], [Parements décousus, eau dans le remplissage], [Fil à plomb, endoscope], [Mur],
  [Lézarde], [Fissure large qui traverse le mur], [Tassement, poussée, façade qui s'écarte], [Jauges, faux aplomb, sol au pied], [Façade],
  [Brique éclatée], [Face perdue, cœur tendre visible], [Gel, sels, joint au ciment], [Dureté du mortier, humidité], [Mur],
  [Coulure blanche], [Dépôt dur, parfois en petites stalactites], [Eau qui lessive la chaux ou le ciment], [Source de l'eau, joints vidés], [Mur, voûte],
  [Enduit qui cloque], [Son creux, fissures en carte, plaques], [Eau derrière l'enduit, support trop tendre], [Sonner toute la surface], [Chute],
  [Plâtre taché], [Auréole brune, plâtre mou], [Fuite de toiture ou de réseau], [Humidimètre, *bois caché à l'aplomb*], [Appui de bois],
)

== Bois

#planche(
  ("bois_cubes", [*Pourriture cubique* : le bois brunit et se casse en petits cubes.]),
  ("bois_seuil", [*Pièce de seuil pourrie* sous un assemblage : la peinture cachait la perte.]),
  ("bois_plancher", [*Plancher détruit par la mérule*.]),
  ("bois_merule", [*Mérule* : centre brun rouille, bord blanc cotonneux.]),
  ("bois_vrillette", [*Petite vrillette* à la sortie de son trou. L'insecte a 1,5 mm de diamètre.]),
  ("bois_capricorne", [*Capricorne des maisons* : la femelle pond dans une fente du bois.]),
  ("bois_gerces", [*Fentes de séchage* en bout de poutre : elles partent du cœur.]),
  ("bois_pan", [*Pan de bois* : le remplissage s'est décollé des pièces.]),
  ("bois_sabliere", [*Sablière altérée* : le poteau et les briques ne sont plus calés.]),
)

#tableau((1.1fr, 2fr, 1.9fr, 1.9fr, 0.95fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Scénario]), large: true, pas: 5pt,
  [Fente de séchage], [Fente dans le sens du fil], [Bois qui a séché en place], [Profondeur ; en biais ou aux appuis, la prendre au sérieux], [Aucun, sauf aux appuis],
  [Pourriture cubique], [Bois brun, cassé en cubes, sans résistance], [Champignon ; bois resté humide], [Poinçon, humidité, source d'eau], [Appui de bois],
  [Pourriture fibreuse], [Bois clair, mou, en lamelles ou en fibres], [Champignon ; bois très humide], [Poinçon, humidité], [Appui de bois],
  [Mérule], [Filaments, voile blanc, masse brun rouille ; traverse les murs], [Humidité et air confiné], [Laboratoire ; ouvrir au-delà de la zone visible], [Appui de bois],
  [Capricorne], [Trous ovales, résineux surtout], [Larves dans l'aubier], [Vermoulure fraîche, poinçon], [Insectes],
  [Vrillette], [Petits trous ronds, poudre], [Bois ancien, souvent humide], [Vermoulure fraîche, poinçon], [Insectes],
  [Lyctus], [Petits trous ronds, aubier de chêne], [Bois feuillu mis en œuvre récemment], [Le cœur est-il intact ?], [Insectes],
  [Termites], [*Ni trou ni poudre.* Cordonnets de terre, bois feuilleté], [Sol humide, bois au contact], [Poinçon ; diagnostic termites], [Insectes],
)
#text(size: 8.5pt, fill: report-muted)[Fredet et Laurent @ref_fredet_laurent (§ 20.2 et annexe sur les insectes).]

#repere([Humidité], [Au-delà de 25 %, fort danger de pourriture ; de 20 à 25 %, à suivre dans le temps @ref_lcpc_bois (§ 5.2). La mesure se fait aux appuis et en pied de poteau, pas au milieu de la pièce.])

== Fer, fonte, acier

#planche(
  ("metal_voutains", [*Voûtains en cave* : poutrelle feuilletée, brique tachée par l'eau.]),
  ("metal_poutrelle", [*Rouille par points* sous la peinture : l'aile inférieure est atteinte.]),
  ("metal_balcon", [*Balcon* : l'eau entre par le dessus, les fers rouillent dans la dalle.]),
)

#tableau((1.1fr, 2fr, 1.9fr, 1.9fr, 0.95fr), ([Faciès], [Ce que l'on voit], [Cause fréquente], [Ce qui tranche], [Scénario]), large: true, pas: 5pt,
  [Points de rouille], [Peinture cloquée, taches], [Peinture usée, air humide], [Gratter : le métal est-il creusé ?], [Fer],
  [Rouille feuilletée], [Lamelles qui se détachent, profil gonflé], [Eau durable, plâtre au contact], [Épaisseur restante, après décapage], [Fer],
  [Fer noyé], [Plâtre, brique ou pierre fendus le long du fer], [Fer qui gonfle dans son logement], [Ouvrir au droit de la fente], [Fer, chute],
  [Voûtain fissuré], [Fissure en clé, brique qui tombe], [Poutrelle rouillée ou qui s'écarte], [Entretoises, ailes, appuis], [Fer],
  [Fonte fendue], [Trait net, sans déformation], [Choc, gel de l'eau dans une colonne creuse, charge de côté], [Examen de près, ressuage], [Fer : *étayer*],
)
#text(size: 8.5pt, fill: report-muted)[Fredet et Laurent @ref_fredet_laurent (§ 20.3 et 24.4). Sous un plancher en fer, les zones à ouvrir d'abord : cuisines, sanitaires, paliers, cave mal ventilée.]

= Lire les désordres de l'ouvrage

#tableau((1.35fr, 1.9fr, 2.2fr), ([Ce que l'on voit], [Cause fréquente], [À vérifier]), large: true, pas: 5.5pt,
  [Fissure verticale entre façade et mur intérieur], [Façade qui s'écarte, ou qui s'est tassée autrement que le mur], [Tirants et ancres, faux aplomb, sol et réseaux au pied],
  [Fissure de plafond le long de la façade, plus large au milieu], [Façade sans attache aux planchers, qui bombe], [Ancrage des solives et des poutres, élancement du mur],
  [Fissures en biais dans les cloisons], [Plancher qui fléchit sous elles], [Section et entraxe des solives, charges ajoutées],
  [Plancher en pente vers le mur intérieur], [Mur intérieur plus chargé, souvent en pan de bois, qui s'est tassé], [Longueur d'appui des solives : risque de déboîtement],
  [Plancher affaissé au centre], [Recharges successives, bois attaqué, poutre coupée], [Épaisseur du sol, bois aux appuis],
  [Linteau fissuré, baie déformée], [Ouverture élargie, bois ou fer altéré, tassement], [Nature du linteau, arc de décharge, appuis],
  [Voûte de cave fissurée en tête, joints dégarnis], [Fuite d'eaux usées ou pluviales, poussée, charge excessive au-dessus, portance du sol], [Réseaux, forme de l'arc, murs qui le butent, sols],
  [Voûtains entre fers rouillés, en cave], [Humidité et remplissage en plâtras], [Épaisseur de l'âme en bas du profilé, là où il rouille le plus],
  [Pierre qui s'écaille, sels blancs, croûte noire], [Remontée d'eau, sels, gel, pollution], [Humidité et sels, enduit ou joints au ciment],
  [Chute d'enduit ou d'éclats], [Eau derrière l'enduit, fer rouillé, corniche fendue], [Sonner au marteau, purger, protéger le passage],
)
#text(size: 8.5pt, fill: report-muted)[@ref_fredet_laurent (chap. 21 à 26) et désordres relevés dans nos diagnostics d'immeubles anciens, rendus anonymes.]

#repere([Urgence], [Solives qui quittent leur appui : *étayer aussitôt* @ref_fredet_laurent (§ 24.1). De même pour une pierre de voûte descendue, un poitrail écrasé, un mur dont le bombement augmente.], couleur: report-non)

== Pans de bois

Le guide Codifab demande de regarder @ref_codifab_guide_bois (p. 80) :

- les pièces supprimées pour ouvrir une pièce : montants, écharpes, et la sablière qui casse au-dessus ;
- les chapes au ciment ajoutées pour refaire le niveau ;
- l'enduit extérieur au ciment, qui fait pourrir le bois par derrière ;
- les cloisons dites « non porteuses », qui portent en fait ;
- les assemblages et les appuis, souvent cachés.

#repere([Insectes, mérule], [État parasitaire selon la NF P 03-200. La mérule se déclare en mairie (Code de la construction, L. 133-7 à L. 133-9), rappelle le guide Codifab, p. 110.])

= Investiguer utilement

Pour chaque investigation autre qu'un constat visuel, évaluer la méthode envisagée, ce que l'investigation apporte comme réponse, et si cette donnée influe sur la poursuite du diagnostic. Dans le cas contraire, on n'investigue pas.

#tableau((1.75fr, 2.3fr, 1.9fr, 0.95fr), ([Moyen], [Question], [Limite], [Trace]), large: true, pas: 5.5pt,
  [Relevé 3D, théodolite, fil à plomb], [Le mur penche-t-il, le plancher est-il creux ?], [Ne voit que la surface], [Aucune],
  [Détecteur de métaux], [Y a-t-il des fers, des tirants, à quel entraxe ?], [Ne donne pas la section], [Aucune],
  [Caméra thermique], [Où sont les pans de bois, les baies bouchées, l'eau ?], [Demande un écart de température], [Aucune],
  [Jauge, fissuromètre], [La fissure bouge-t-elle ?], [6 à 12 mois], [Deux points de fixation],
  [Poinçon, tournevis], [Combien de bois sain, sur quatre faces ?], [Bois accessible], [Piqûres],
  [Résistographe], [Le cœur ou l'appui caché est-il creux ?], [Un point à la fois], [Trou fin],
  [Endoscope], [Comment est fait l'intérieur ?], [Prouve un défaut absent là où l'on regarde, pas ailleurs], [Petit trou],
  [Ouverture au burin], [Quelle pièce, quel appui, quelle section ?], [Trois par poutre : milieu et deux bouts], [À reprendre],
  [Vitesse du son], [Où la pierre est-elle altérée ?], [Comparer à une zone saine], [Aucune],
  [Tube de Karsten], [Le parement boit-il l'eau ?], [Surface seulement], [Mastic],
  [Vérin plat, simple], [Quelle contrainte dans le mur ?], [Joint assez régulier], [Joint à refaire],
  [Vérin plat, double], [Quelle raideur a le mur ?], [Même limite], [Deux joints],
  [Analyse du mortier], [Chaux ou ciment, quel dosage ?], [Sert à refaire un mortier compatible], [Poudre, fragment],
  [Fouille au pied du mur], [Quelle fondation, quel sol ?], [1 m² environ ; pas sous un mur fissuré sans étude], [À reboucher],
)
#text(size: 8.5pt, fill: report-muted)[Fredet et Laurent @ref_fredet_laurent (§ 11.4, 16.5 et 28.5), guide Codifab @ref_codifab_guide_bois (p. 77), Canopée @ref_canopee_essais. Le guide Investigations de CalcDiag décrit les appareils.]

#repere([Avant d'ouvrir], [Repérage de l'amiante, plomb dans les vieilles peintures, réseaux noyés, et l'accord de la DRAC si le bâtiment est protégé.])

#repere([Dans un décor], [Passer par le parquet, un placard, un joint ou une reprise récente. Jamais par une peinture murale, un stuc ou une pierre sculptée. Garder l'échantillon, noter le lieu, photographier avant et après.])

#repere([Ne pas savoir], [Écrire dans le rapport ce que l'on n'a pas vu, ce que l'on suppose à la place, et ce qui ferait rouvrir la question.])

= Pronostic : quoi, et quand

Le diagnostic dit ce qui est. Le pronostic dit ce qui arrivera *si l'on ne fait rien*. La méthode est celle de l'indice de risque prévisionnel (IRP), dont voici l'essentiel.

#repere([Statut de l'IRP], [*Une proposition, pas encore appliquée ni validée.* Elle part de méthodes existantes et cherche à les améliorer. Ses seuils sont des choix de l'auteur. Tout est écrit, sources comprises, dans la note « Deux méthodes en projet » @ref_irp.], couleur: report-non)

#etapes(
  ([Nommer], [Relier chaque faciès à un *scénario* : un évènement redouté, écrit en une phrase.]),
  ([Dire s'il bouge], [Mort, saisonnier, évolutif ou inconnu. Sans mesure, on écrit « inconnu » et l'on pose des jauges.]),
  ([Estimer le délai], [Ce qui reste avant le seuil, divisé par la vitesse. Trois valeurs : pessimiste, probable, optimiste.]),
  ([Lire la probabilité], [10 % au délai pessimiste, 50 % au probable, 90 % à l'optimiste ; une droite entre deux.]),
  ([En tirer l'échéance], [Le premier terme où la probabilité atteint le seuil d'action.]),
)

#tableau((1fr, 2.6fr, 1fr), ([Conséquence], [Exemples], [Seuil d'action]), alignement: (left, left, right),
  [Majeure], [Plancher, voûte, façade ou pan de bois qui tombe], [5 %],
  [Importante], [Solive ou poutrelle perdue, mur décousu], [10 %],
  [Modérée], [Éclat, enduit, pierre isolée], [25 %],
)

#tableau((1.2fr, 1.1fr, 3.2fr), ([Terme], [Délai], [Ce qu'on y met]),
  [Très court], [Moins de 3 mois], [Ce qui protège les personnes : fermer, purger, étayer, couper l'eau],
  [Court], [Moins d'un an], [Mesures, sondages, et travaux dont le seuil est atteint à 1 an],
  [Moyen], [1 à 5 ans], [Réparations durables, une fois la cause supprimée],
  [Long], [5 à 10 ans], [Entretien, contrôle, travaux que l'on peut regrouper],
)

#repere([Les personnes d'abord], [Le très court terme ne se calcule pas. *Une pierre qui bouge au-dessus d'un trottoir se purge aujourd'hui*, même si le calcul lui donne deux ans.], couleur: report-non)

== Huit scénarios

Les vitesses changent d'un bâtiment à l'autre. Ces tableaux donnent l'ordre des choses pour un désordre *actif* ; la mesure sur place les corrige.

#matrice([Pierre qui se désagrège], [Modérée], 
  ([Poudre et éclats au pied], [Écailles à chaque hiver], [Moulures et arêtes perdues], [Section du mur réduite]),
  ([Purger ce qui bouge, protéger le passage], [Trouver l'eau et les sels ; ôter les joints au ciment], [Dessaler, remplacer les pierres perdues, rejointoyer à la chaux], [Contrôle après chaque hiver rude]))
#matrice([Chute d'enduit, de corniche ou de pierre], [Modérée, mais des personnes dessous],
  ([Chute possible à tout moment], [Autres éléments décollés par le gel], [Zones voisines atteintes], [Façade à refaire]),
  ([Sonner, purger, fermer le pied], [Réparer gouttières et bandeaux], [Refixer ou refaire, à la chaux], [Sonner de nouveau tous les 5 ans]))
#matrice([Mur qui se décout], [Importante],
  ([Peu de changement visible], [Joints qui se vident là où l'eau passe], [Ventre, pierres déplacées], [Parement qui se sépare et tombe]),
  ([Étayer si le ventre progresse], [Couper l'eau, sonder l'intérieur du mur], [Regarnir les joints, couler à la chaux, relier les parements], [Contrôle d'aplomb ; désherber]))
#matrice([Façade qui s'écarte], [Importante à majeure],
  ([Fissure à la jonction des murs], [Elle s'ouvre un peu plus chaque année], [Solives qui sortent de leur appui], [Façade qui bascule]),
  ([Étayer si une solive a perdu son appui], [Jauges et aplomb pendant un an ; sol et réseaux], [Mur sain : le redresser par des tirants de façade à façade. Mur décousu : le reconstruire. Reprise du sol si le tassement est prouvé], [Aplomb à 1 an, 3 ans, puis tous les 5 ans]))
#matrice([Appui de solive ou de poutre pourri], [Importante],
  ([Plancher souple au bord], [Le bois mou gagne tant que l'eau arrive], [Appui insuffisant : affaissement], [Plancher local perdu, autres pièces atteintes]),
  ([Étayer, couper la fuite], [Ouvrir les appuis voisins, mesurer l'humidité], [Prothèse, sabot ou pièce jumelée ; appui ventilé], [Humidité contrôlée chaque année]))
#matrice([Insectes dans le bois], [Importante],
  ([Peu de changement visible], [Vermoulure fraîche chaque printemps], [Aubier perdu, section réduite], [Pièces secondaires, puis assemblages perdus]),
  ([Étayer si le poinçon traverse], [Identifier l'insecte, mesurer le bois sain], [Traiter, renforcer ce qui est trop réduit], [Chercher la vermoulure ; garder le bois sec]))
#matrice([Poutrelle en fer rouillée, voûtain], [Importante],
  ([Éclats de plâtre ou de brique], [Rouille qui se feuillette], [Aile inférieure amincie, brique décousue], [Poutrelle sous la charge demandée]),
  ([Étayer un voûtain fissuré, purger], [Couper l'eau, ventiler, mesurer l'épaisseur], [Décaper, protéger ; plats *boulonnés* si la section manque], [Retouches de peinture, nouvelle mesure]))
#matrice([Voûte de cave ou pan de bois déformé], [Majeure],
  ([Pierre qui descend, porte qui coince], [Forme qui change peu à peu], [Voûte aplatie, panneaux de travers], [Effondrement]),
  ([Cintrer ou étayer ; aucune charge dessus], [Relevé de forme, repères, réseaux enterrés], [Voûte : joints et coulis à la chaux. Pan de bois : pièces pourries et écharpes remises], [Même relevé, tous les 5 ans]))

#text(size: 8.5pt, fill: report-muted)[Scénarios et remèdes tirés du catalogue de la méthode @ref_irp, qui cite notamment Fredet et Laurent (chap. 21 à 27). L'ordre dans le temps est notre lecture ; aucun texte ne le fixe.]

#repere([Limites], [Une probabilité tirée de trois délais estimés vaut ce que valent ces délais. Elle sert à *classer* et à fixer une date, pas à prédire.])

#pagebreak(weak: true)
= Exemple : un immeuble vers 1880

Un immeuble imaginaire de trois niveaux : murs en moellon de calcaire tendre, planchers en chêne remplis de plâtras. On veut y garder des logements.

== Les données

#tableau((1.6fr, 1.1fr, 3fr), ([Donnée], [Valeur], [D'où elle vient]),
  [Charge d'usage], u(e.q, "kN/m²", d: 1), [Logement],
  [Remplissage], [#pl.remplissage_cm cm], [Mesuré dans un sol ouvert],
  [Poids du plancher], u(g-plancher, "kN/m²"), [$0.1 (5 + #pl.remplissage_cm) + #n(pl.plafond, d: 1)$ de plafond en plâtre sur lattis],
  [Portée, entraxe], [#n(pl.portee) et #u(pl.entraxe, "m")], [Relevés],
  [Chêne], [#n(e.chene.flexion, d: 1) ; #n(e.chene.cisaillement, d: 1) ; #n(e.chene.E, d: 0) MPa], [Flexion, cisaillement, module : chapitre 4],
  [Flèche], [L/#e.limite_fleche = #u(pl.portee / e.limite_fleche * 1000, "mm", d: 0)], [Limite sans cloison fragile @ref_fredet_laurent (§ 15.4)],
)

== Trier les solives

#calcul(
  ([Par la flèche], $q = (76.8 E I) / (300 L^3 e) - g$, u(sA.fleche, "kN/m²")),
  ([Par la flexion], $q = (8 sigma_"f" W) / (L^2 e) - g$, u(sA.flexion, "kN/m²")),
  ([Par le tranchant], $q = (4 tau b h) / (3 L e) - g$, u(sA.tranchant, "kN/m²")),
)
#text(size: 8.5pt, fill: report-muted)[Résultats de la solive A. $e$ : entraxe ; $g$ : poids du plancher ; $q$ : charge d'usage admise.]

#tableau((1fr, 1fr, 1fr, 1fr, 1.1fr), ([Solive], [Section], [Flèche], [Flexion], [Tri]), alignement: (left, left, right, right, left),
  ..solives.map(s => ([#s.nom], [#n(s.b * 100, d: 0) × #n(s.h * 100, d: 0) cm], u(s.fleche, "kN/m²"), u(s.flexion, "kN/m²"), classe(s.q))).flatten(),
)

#{
  let (larg, haut, maxi) = (13.4cm, 1.75cm, 4.0)
  let x(q) = larg * q / maxi
  let zone(a, b, teinte, nom) = place(dx: x(a), dy: 0.7cm, rect(width: x(b - a), height: 0.5cm, fill: teinte, inset: 0pt, align(center + horizon, text(size: 8.3pt, fill: report-navy, nom))))
  figure(caption: [Charge d'usage admise, en kN/m². La limite « large » est à 1,25 fois la charge demandée.], supplement: [Figure], block(width: larg, height: haut, {
    zone(0, e.q, rgb("#F3D3CF"), [trop faible])
    zone(e.q, 1.25 * e.q, rgb("#F6E7B8"), [juste])
    zone(1.25 * e.q, maxi, rgb("#D5E8E9"), [large])
    for s in solives { place(dx: x(s.q) - 1cm, dy: 0cm, box(width: 2cm, align(center, text(size: 8.5pt, weight: "bold", fill: report-navy, s.nom.split(" ").last())))); place(dx: x(s.q), dy: 0.4cm, line(angle: 90deg, length: 0.8cm, stroke: 1.2pt + report-navy)) }
    place(dx: x(sB2.q) - 1.2cm, dy: 0cm, box(width: 2.4cm, align(center, text(size: 8.5pt, fill: report-non, [B sondée]))))
    place(dx: x(sB2.q), dy: 0.4cm, line(angle: 90deg, length: 0.8cm, stroke: (paint: report-non, thickness: 1.2pt, dash: "densely-dashed")))
    for q in (0, 1, e.q, 1.25 * e.q, 3, 4) { place(dx: x(q) - 0.6cm, dy: 1.32cm, box(width: 1.2cm, align(center, text(size: 8pt, fill: report-muted, n(q, d: if q == 1.25 * e.q { 2 } else if q == e.q { 1 } else { 0 }))))) }
  }))
}

#repere([À retenir], [Un centimètre de hauteur fait passer de « trop faible » à « juste ». *La section se mesure sur chaque pièce*, jamais sur une seule pour tout l'étage.])

== Sonder la solive B

Le poinçon s'enfonce de #n(e.sondage_B.sous_face * 1000, d: 0) mm en sous-face et de #n(e.sondage_B.chaque_flanc * 1000, d: 0) mm sur chaque flanc. Il reste #n(b-sain * 100, d: 0) × #n(h-sain * 100, d: 0) cm de bois sain.

#donnees((u(sB.q, "kN/m²"), [admis, bois supposé sain]), (u(sB2.q, "kN/m²"), [admis, bois restant]), (u(sB2.flexion, "kN/m²"), [admis par la flexion seule]), (u(e.q, "kN/m²"), [demandé]))

#decide[Les solives A et B dépassent la limite de flèche, pas la résistance : elles tiennent #u(sA.flexion, "kN/m²", d: 1) et #u(sB2.flexion, "kN/m²", d: 1) en flexion. Deux choix : les renforcer, ou garder la souplesse d'origine avec l'accord écrit du maître d'ouvrage, sans cloison fragile dessus.]

Dans les deux cas, on traite d'abord la cause de l'attaque du bois, on contrôle les appuis, puis on vérifie à l'ELU : c'est la page « Solive » du site.

== Vérifier le trumeau

Le trumeau du rez-de-chaussée porte trois niveaux de façade, trois planchers et la toiture.

#calcul(
  ([Mur], [(#n(tr.entraxe, d: 1) × #n(tr.hauteur_niveau, d: 1) − #n(tr.baie.largeur, d: 1) × #n(tr.baie.hauteur, d: 1)) × #tr.niveaux × #n(tr.epaisseur, d: 1) m, à #tr.poids_volumique kN/m³], u(N-mur, "kN", d: 0)),
  ([Planchers], [#tr.niveaux × #n(aire, d: 1) m² × (#n(g-plancher, d: 1) + #n(e.q, d: 1)) kN/m²], u(N-g + N-q, "kN", d: 0)),
  ([Toiture], [#n(aire, d: 1) m² × (#n(tr.couverture, d: 1) + #n(tr.neige)) kN/m²], u(N-toit, "kN", d: 0)),
  ([Contrainte], [#n(N, d: 0) kN sur #n(tr.largeur) × #n(tr.epaisseur) m], u(s1, "MPa")),
  ([Admise], [joint de #tr.joint_cm cm, mortier à #n(tr.mortier_rupture, d: 1) MPa], u(admise(tr.joint_cm), "MPa")),
)
#text(size: 8.5pt, fill: report-muted)[#n(aire, d: 1) m² : entraxe des trumeaux, #n(tr.entraxe, d: 1) m, par la moitié de la portée. Toiture : tuile mécanique, charpente comprise. Neige : 0,8 × 0,45 kN/m², région A1 en plaine. Façade sans décalage de charge ni vent : un mur qui penche se calcule à part. Plafond de la pierre : un dixième de #n(mesnager, d: 1) MPa, formule de Mesnager pour une densité de #n(tr.poids_volumique / 10, d: 1) ; il n'est pas atteint.]

#tableau((2.6fr, 1fr, 1fr, 0.7fr), ([État du trumeau], [Demandé], [Admis], [Taux]), alignement: (left, right, right, right),
  [Joints de #tr.joint_cm cm, pleins], u(s1, "MPa"), u(admise(tr.joint_cm), "MPa"), taux(s1 / admise(tr.joint_cm)),
  [Joints de 4 cm, pleins], u(s1, "MPa"), u(admise(4), "MPa"), taux(s1 / admise(4)),
  [Joints de 4 cm, vides sur 5 cm par face], u(s2, "MPa"), u(admise(4), "MPa"), taux(s2 / admise(4)),
)

#decide[Le trumeau est conservé. Les joints se regarnissent à la chaux : les laisser se vider coûte plus cher au mur que la charge d'usage.]

La charge d'usage ne pèse que #u(N-q, "kN", d: 0) sur #n(N, d: 0), soit #n(100 * N-q / N, d: 0) %. Dans un mur ancien, c'est le plus souvent le poids propre qui commande.

== Pronostic et échéances

Quatre désordres de l'immeuble, avec la méthode du chapitre 8. Pessimiste : l'altération va deux fois plus vite. Optimiste : deux fois moins vite.

#tableau((1.35fr, 1.75fr, 1.75fr, 1.15fr), ([Désordre], [Ce qui reste], [Vitesse supposée], [Délais, ans]), large: true, alignement: (left, left, left, right),
  [Corniche], [#pr.corniche.nombre pierres bougent à la main], [Quelques hivers], delais-txt(d-corniche),
  [Appui d'une solive], [#n(pr.appui.sain_cm, d: 0) cm de bois sain, #n(pr.appui.minimum_cm, d: 0) au moins], [#n(pr.appui.vitesse_cm, d: 1) cm par an, bois humide], delais-txt(d-appui),
  [Section de la solive B], [#n((x-critique - e.sondage_B.chaque_flanc) * 1000, d: 1) mm par flanc avant la contrainte admise], [#n(pr.section.vitesse_mm, d: 1) mm par an], delais-txt(d-section),
  [Joints du trumeau], [Creusés de #n(pr.joints.creux_mm, d: 0) mm par face, #n(creux-critique * 1000, d: 0) au plus], [#n(pr.joints.vitesse_mm, d: 1) mm par an], delais-txt(d-joints),
)
#text(size: 8.5pt, fill: report-muted)[Mesures et vitesses imaginaires, à remplacer par celles du chantier. Appui minimal de #n(pr.appui.minimum_cm, d: 0) cm : hypothèse de l'exemple. Section : la sous-face perd deux fois plus que chaque flanc, comme au sondage. Joints : largeur de 4 cm, cas le plus défavorable. On date l'atteinte de la contrainte *admise*, pas la rupture : le résultat est prudent.]

#tableau((1.5fr, 1.1fr, 0.6fr, 0.6fr, 0.65fr, 0.7fr, 1fr), ([Désordre], [Conséquence], [Seuil], [1 an], [5 ans], [10 ans], [Échéance]), alignement: (left, left, right, right, right, right, right), large: true,
  ..cas.map(c => (c.nom, c.consequence, pc(c.seuil, d: 0), ..(1, 5, 10).map(h => { let v = (c.p)(h); if v >= c.seuil { text(weight: "bold", fill: report-non, pc(v)) } else { pc(v) } }), echeance(c))).flatten(),
)

#repere([Calcul], [Corniche à 1 an : une pierre, $10 + 40 times (1 - #n(d-corniche.at(0), d: 1)) / (#n(d-corniche.at(1), d: 0) - #n(d-corniche.at(0), d: 1)) = #n(100 * proba(d-corniche, 1), d: 0)$ %. Pour #pr.corniche.nombre pierres : $1 - (1 - #n(proba(d-corniche, 1)))^#pr.corniche.nombre$, soit #pc((cas.at(0).p)(1), d: 0).])

#donnees((pc(irp-avant), [IRP à 1 an, sans travaux : modéré]), (pc(irp-apres), [IRP à 1 an, après travaux : faible]))
#text(size: 8.5pt, fill: report-muted)[IRP : probabilité qu'au moins un scénario de conséquence importante ou majeure survienne dans l'année. Façade comprise : elle ne bouge pas, on lui garde 0,1 % par an. Après travaux : 40, 60 et 100 ans pour le bois mis au sec, 15, 30 et 50 ans pour les joints refaits @ref_irp. Faible au-dessous de 2 %, modéré jusqu'à 10 %, élevé jusqu'à 25 %.]

#tableau((1.05fr, 3.2fr, 2fr), ([Terme], [Préconisation], [Pourquoi à ce terme]), large: true,
  [Très court], [Purger les pierres de corniche, fermer le trottoir. Étayer la solive dont l'appui est pourri, couper l'eau.], [Des personnes passent dessous],
  [Court], [Remettre la corniche en état. Ouvrir les appuis voisins. Mesurer l'humidité du bois.], [Corniche : #pc((cas.at(0).p)(1), d: 0) à 1 an, pour un seuil de 25 %],
  [Moyen], [Réparer l'appui, puis renforcer A et B, ou accepter leur souplesse par écrit.], [Appui : #pc((cas.at(1).p)(5), d: 0) à 5 ans, pour un seuil de 10 %],
  [Long], [Regarnir les joints du trumeau à la chaux. Contrôler le bois et les aplombs.], [Joints : #pc((cas.at(3).p)(10), d: 0) à 10 ans, pour un seuil de 10 %],
)

#decide[Rien ne presse pour le trumeau, mais l'échafaudage de la corniche le dessert : on regarnit ses joints en même temps.]

= Réparer et surveiller

== Principes

Tirés de la charte ICOMOS @ref_icomos_structures :

- traiter la cause, pas le symptôme (3.1) ;
- ne rien faire sans montrer que c'est indispensable (3.4) ;
- rester au minimum qui assure la sécurité (3.5) ;
- préférer ce qui se démonte (3.9) ;
- connaître les effets à long terme des matériaux neufs sur les anciens (3.10) ;
- réparer plutôt que remplacer (3.15) ;
- ne rien prescrire que l'on ne puisse contrôler (3.20).

== Remèdes courants

#tableau((1.3fr, 2.3fr, 2.3fr), ([Remède], [Pour], [Attention]),
  [Réparer l'eau], [Tous les désordres d'humidité], [À faire en premier, puis laisser sécher],
  [Tirants et ancres], [Façade qui s'écarte], [Surface d'ancre calculée, plancher capable de transmettre],
  [Regarnir les joints], [Mortier vidé], [Chaux, proche du mortier d'origine. Le ciment enferme l'eau.],
  [Injecter un coulis], [Mur creux ou décousu], [Étude préalable. Apport d'eau, points durs, peintures murales en danger @ref_mc_pierre (p. 51).],
  [Recoudre une fissure], [Fissure stable], [Inutile si le mouvement continue],
  [Renforcer un bois], [Section réduite, flèche], [Prothèse, pièce jumelée ou profilé ; garder l'air autour des appuis],
  [Alléger], [Plancher rechargé], [Souvent le premier remède : retirer les chapes],
  [Reprendre sous un mur], [Tassement prouvé et actif], [Par petites passes, après étude de sol],
)

== Surveiller

#tableau((1.3fr, 2.2fr, 2.2fr), ([Mesure], [Quand], [Alerte]),
  [Fissures], [Chaque mois pendant un an], [Ouverture qui ne se referme pas à la saison suivante],
  [Aplombs, flèches], [À 1 an, 3 ans, puis tous les 5 ans], [Écart plus grand que l'erreur de mesure],
  [Humidité du bois], [Après réparation, jusqu'au séchage], [Plus de 22 %],
  [Toiture, descentes], [Chaque année, et après une tempête], [Toute fuite],
)

#repere([Le rapport], [État protégé ou non, zones vues et non vues, relevé, tri des pièces, sondages et ce qu'ils ont changé, causes, urgence, remèdes, suivi. La charte demande que tout cela reste avec le bâtiment (3.22).])

#heading(numbering: none)[Références]

#set text(size: 8.4pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)

#heading(numbering: none)[Crédits des photos]

#set text(size: 8pt)
Photos recadrées et réduites. Celles sous licence Creative Commons gardent leur licence ; la licence de la note ne s'y applique pas. Textes des licences : #link("https://creativecommons.org/licenses/")[creativecommons.org/licenses]. Elles illustrent un aspect, pas l'état actuel des bâtiments montrés.

#context pad(left: -retrait, { set par(leading: 0.45em, spacing: 0.6em)
  let l = query(<photo>).enumerate().map(((i, m)) => { let c = credits.at(m.value)
    [*#(i + 1)* #c.auteur, #c.licence#if c.page != "" [, #link(c.page)[Wikimedia Commons]].] })
  let moitie = calc.ceil(l.len() / 2)
  grid(columns: (1fr, 1fr), column-gutter: 0.6cm, l.slice(0, moitie).join(parbreak()), l.slice(moitie).join(parbreak()))
})

#set text(size: 9pt)
#repere([Versions], [*#meta.version* du #meta.version-date : façade à remettre d'aplomb, statut de l'IRP. *1.2* du 31/12/2026 : scénarios numérotés. *1.1* du 31/12/2026 : faciès d'altération par matériau avec photos, scénarios, pronostic et préconisations à quatre termes. *1.0* du 31/12/2026 : première édition.])
#repere([Colophon])[
  *Olivier Turlier* : choix du sujet et de la forme, méthode IRP, photos de l'auteur et expérience de missions de diagnostic, rendues anonymes. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : rédaction, calculs et mise en page, à la demande de l'auteur.
]
#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources consultées en décembre 2026.]
