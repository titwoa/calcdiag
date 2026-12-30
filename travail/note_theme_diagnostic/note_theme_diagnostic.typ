#import "report-theme.typ": *

#let meta = (
  title: "Normes applicables au diagnostic structurel",
  subtitle: "Évaluation des structures existantes en France",
  document-id: "CalcDiag-NOTE-DIAGNOSTIC",
  version: "1.3",
  version-date: "30/12/2026",
  status: "Document de travail",
  author: "Olivier Turlier",
  organization: "CalcDiag",
  editor: "CalcDiag",
  issue-date: datetime(year: 2026, month: 12, day: 28),
  copyright: "© 2026 Olivier Turlier, sous licence EUPL 1.2",
)
#metadata((
  titre: meta.title, auteur: meta.author, editeur: meta.editor, droits: meta.copyright, version: meta.version,
  sujet: meta.subtitle + ". Exemple mené de l'état des lieux aux préconisations. " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("diagnostic structurel", "structures existantes", "Eurocodes", "NF EN 1990-2", "XP CEN/TS 17440", "béton armé", "pronostic", "renforcement"),
)) <pdfmeta>
#let meta-date = meta.issue-date.display("[day].[month].[year]")

// Données de l'exemple, et résultats calculés par scripts/calculs.mjs (just calculs)
#let e = json("donnees/entrees.json")
#let x = json("donnees/exemples.json")
#let (logement, bureau, stockage) = x.usages
#let t(v) = v.taux
#let ver(nom, v, d: 1) = (nom, u(v.a, v.u, d: d), u(v.b, v.u, d: d), v.taux)

#show: report-theme.with(title: meta.title, author: meta.author, footer-label: [#meta.document-id · v#meta.version])

// ---- Couverture : lignes de niveau calculées par scripts/couverture.mjs (just couverture) ---------------------------------
#page(margin: 0pt, footer: none, background: image("images/couverture.svg", width: 100%, height: 100%))[
  #set text(fill: white)
  #place(top + left, dx: 1.7cm, dy: 1.6cm, image("../assets/logo/logo_calcdiag_blanc.svg", width: 4.8cm, alt: meta.organization))
  #place(bottom + left, dx: 1.7cm, dy: -5.1cm, block(width: 16cm, {
    set par(leading: 0.28em)
    text(size: 47pt, weight: "bold", hyphenate: false)[Normes applicables au diagnostic structurel]
  }))
  #place(bottom + left, dx: 1.7cm, dy: -3.9cm, text(size: 15pt, fill: rgb("#A9E4E8"), meta.subtitle))
  #place(bottom + left, dx: 1.7cm, dy: -1.6cm, text(size: 9.5pt)[#meta.author, #meta-date])
  #place(bottom + right, dx: -1.7cm, dy: -1.6cm, text(size: 9.5pt)[version #meta.version, #lower(meta.status)])
]

#counter(page).update(1)

#heading(numbering: none, outlined: false, bookmarked: true)[Le document en une page]

#repere([Textes], [Deux textes traitent de l'existant : la XP CEN/TS 17440 @ref_afnor_xp_cen_ts_17440 avec son annexe nationale @ref_afnor_xp_cen_ts_17440_na, et la NF EN 1990-2 @ref_afnor_en_1990_2. Les Eurocodes de matériau, le sol et le séisme s'y ajoutent selon l'ouvrage.])
#repere([Exemple], [Un bâtiment de deux niveaux, trame de 5 × 5 m, suivi en quatre temps.])
#fil(0)

#let note(v, g) = score(rang(v) * g)
#tableau((2.1fr, 0.6fr, 0.7fr, 3.4fr), ([Cas], [Taux], [Score], [Suite donnée]),
  [Usage actuel, dalle], taux(t(logement.V.dM)), note(t(logement.V.dM), 4), [Accepté. Flèche : #u(e.fleche_mesuree, "mm", d: 0) mesurés, #u(logement.V.dF.b, "mm", d: 1) admis.],
  [Machine sur la dalle], taux(t(x.machine.V.dM)), note(t(x.machine.V.dM), 4), [Interdite en l'état. Acceptée sur un #x.renfort.nom.],
  [Stockage à 7,5 kN/m²], taux(t(stockage.V.dM)), note(t(stockage.V.dM), 4), [Interdit en l'état, #u(x.capacite.dM, "kN/m²", d: 1) au plus. Accepté avec un #x.renfort.nom par travée.],
  [Chariot, angle du dallage], taux(x.dallage.places.at(4).taux), note(x.dallage.places.at(4).taux, 2), [Roues à #x.recul.cm cm des bords, puis joints goujonnés.],
  [Autre cas : plancher-dalle], taux(x.poinconnement.taux), note(x.poinconnement.taux, 5), [Étais, puis goujons ou platine de #n(x.remede.platine.ep * 1000, d: 0) mm.],
)

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

#repere([Versions], [*#meta.version* du #meta.version-date. Textes applicables, exemple mené de l'état des lieux aux préconisations, contrôle, armatures du commerce. Plan, coupes, élévation et perspectives tirés de la maquette Rhino.])

#repere([Limites], [La NF EN 1990-2 et la NF P 06-111-2 n'ont pas été lues, seulement citées de seconde main. Guide non relu par un ingénieur extérieur ; il ne remplace pas sa note.])

#repere([Colophon])[
  #set text(size: 9pt)
  *Olivier Turlier* : édition d'origine, choix du sujet et de la forme, demandes de reprise, relectures et corrections. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : reprise du texte et de la mise en page, scripts de calcul et de dessin, contrôles, à la demande de l'auteur.

  *Origine* : document de travail de Regrain et de Canopée, repris avec leur accord.

  *Publication* : écriture dans Visual Studio Code et Claude Code ; calculs par CalcDiag et Node.js 26 ; maquette et dessins dans Rhino 9, par scripts Python ; images nettoyées par Python 3.13, NumPy et Pillow, allégées par ImageMagick 7.1 ; composition par Typst 0.15, en Atkinson Hyperlegible Next, ISOCPEUR pour les dessins ; PDF allégé par Ghostscript 10.08 s'il dépasse 2,5 Mo ; signets et métadonnées par pikepdf ; contrôle des titres par PyMuPDF. L'outil just 1.59 enchaîne les étapes.
]

#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources au 28.12.2026.]

#pagebreak()
= Les textes

== Existant

#tableau((1.7fr, 0.75fr, 2.4fr, 2.1fr), ([Texte], [Date], [Contenu], [Ne traite pas]),
  [XP CEN/TS 17440 @ref_afnor_xp_cen_ts_17440], [09.2020], [Niveau de connaissance, mise à jour des données, vérification, parties conservées.], [Calcul propre à chaque matériau.],
  [XP CEN/TS 17440/NA @ref_afnor_xp_cen_ts_17440_na], [10.2023], [Choix français. Documents d'époque utilisables, 4.4 (2). Règles d'époque, 6.3 (2).], [Se lit avec le texte de 2020.],
  [NF EN 1990-2 @ref_afnor_en_1990_2], [04.2026], [Bâtiments, ponts, ouvrages géotechniques. Coefficients partiels, fiabilité, risque, évaluation qualitative, interventions.], [Matériaux, parties neuves, séisme, moment où déclencher l'évaluation.],
  [Décret n° 2025-814 @ref_legifrance_decret_2025_814], [08.2025], [Diagnostic des immeubles collectifs d'habitation, dans les secteurs délimités par la commune.], [Méthode de calcul.],
)

#repere([Règles d'époque], [L'annexe nationale, 6.3 (2), les admet pour les ouvrages hors du domaine des Eurocodes, à trois conditions, rapportées par le guide Codifab, p. 20 @ref_codifab_guide_bois :
- accord entre les parties ;
- pas de signe important de détérioration ;
- contraintes admissibles complétées par une vérification à l'ELU.])

== Matériaux, sol, séisme

#tableau((1.2fr, 1.2fr, 3fr), ([Texte], [Ouvrage], [Sert à]),
  [NF EN 1992], [Béton], [Flexion, tranchant, poinçonnement, ancrage, flèche],
  [NF EN 1993], [Acier], [Sections, stabilité, assemblages],
  [NF EN 1995], [Bois], [Sections, appuis, assemblages, fluage],
  [NF EN 1996], [Maçonnerie], [Murs, charges concentrées],
  [NF EN 1997], [Sol], [Portance, tassement, stabilité],
  [NF EN 1998-3], [Séisme], [Évaluation et renforcement],
  [NF EN 13791], [Béton en place], [Résistance tirée des carottes],
  [NF DTU 13.3 @ref_nf_dtu_13_3_2021], [Dallage], [Charges, joints, support],
)

== Calendrier

#let dates = (("2002", [EN 1990 à 1999]), ("2020", [CEN/TS 17440]), ("2023", [Annexe nationale]), ("2025", [Décret\ 2025-814]), ("2026", [NF EN 1990-2]), ("2028", [Retrait des normes contraires, 30 mars @ref_jrc_timeline]))
#block(width: 100%, height: 2.6cm, above: 1em, {
  place(dy: 0.16cm, line(length: 100%, stroke: 1.2pt + report-accent))
  grid(columns: (1fr,) * dates.len(), column-gutter: 0.2cm, ..dates.map(((a, b)) => [#box(circle(radius: 0.16cm, fill: if a == "2028" { white } else { report-accent }, stroke: 1.2pt + report-accent))\ #v(-0.1cm)#text(size: 13pt, weight: "bold", fill: report-navy, a)\ #text(size: 8.3pt, b)]))
})

= Quel texte pour quelle mission

#tableau((1.5fr, 2fr, 2.5fr, 2fr), ([Mission], [Texte], [À examiner], [À rendre]), large: true,
  [Fissures, flèches], [Mission écrite, normes du matériau], [Causes, évolution, éléments et appuis touchés], [Gravité, mesures conservatoires, investigations],
  [Capacité portante], [NF EN 1990-2 ou XP CEN/TS 17440, Eurocode du matériau], [Géométrie, aciers, matériaux, appuis], [Charge admissible],
  [Mur ouvert], [NF EN 1990-2, Eurocodes], [Report des charges, poutre, appuis, stabilité], [Renfort dimensionné],
  [Changement d'usage], [NF EN 1990-2, NF EN 1991-1-1], [Planchers, poutres, poteaux, fondations], [Charge admise par zone],
  [Surélévation], [NF EN 1990-2, NF EN 1997, Eurocodes pour le neuf], [Structure conservée, sol, liaison neuf et ancien], [Faisabilité, données pour le projet],
  [Après sinistre], [NF EN 1990-2], [Éléments touchés, stabilité d'ensemble], [Sécuriser, réparer ou déposer],
  [Immeuble collectif], [Décret n° 2025-814], [Dedans et dehors, éléments porteurs, travaux passés], [Rapport réglementaire],
  [Séisme], [NF EN 1998-3], [Contreventement, liaisons, masses], [Niveau atteint, renforts],
)

#repere([Avec calcul], [Charges modifiées, porteur modifié, perte de section, fissure active, fondation en cause, public exposé.])
#repere([Sans calcul], [État stable, aucun changement d'usage, aucun signe de perte de capacité. Le rapport écrit alors « pas de désordre visible », jamais « capacité vérifiée ».])

= Déroulement d'une mission

#etapes(
  ([Cadrer], [Ouvrage, partie examinée, usage actuel et futur, durée visée, décision attendue.]),
  ([Rassembler], [Plans, notes de calcul, travaux, sinistres, photos. Chaque plan est comparé au relevé.]),
  ([Constater], [Fissures, flèches, aplombs, humidité, corrosion. Zones non vues, listées.]),
  ([Sonder], [Une question par essai : aciers, enrobage, béton, sol.]),
  ([Calculer l'existant], [Charges réelles, sections restantes, ELU puis ELS. On obtient la réserve de l'ouvrage.]),
  ([Ajouter le projet], [Charges nouvelles, porteur modifié. Mêmes vérifications, sans travaux.]),
  ([Coter], [Probabilité et gravité de chaque cas, existant puis projet.]),
  ([Préconiser], [Protéger tout de suite, renforcer à court terme, suivre à moyen et long terme.]),
)

== Deux parcours

#tableau((1.1fr, 2.4fr, 2.4fr), ([Étape], [Immeuble d'habitation vers 1950], [Mur de soutènement de 4 m sur parking]),
  [Danger immédiat], [Étais, évacuation de la pièce], [Balisage, parking fermé, charges retirées en tête],
  [Structure], [Murs, planchers, poutres, ouvertures créées], [Voile, semelle, drains, terres retenues],
  [Ruptures à craindre], [Appuis, flexion, corrosion, tassement], [Glissement, renversement, sol, flexion du voile, eau],
  [Sondages], [Ferroscan, carottes, fouille au pied des murs], [Ferroscan, fouille de la semelle, pressiomètre, niveau d'eau],
  [Textes], [NF EN 1990-2, 1992 ou 1996, 1997], [NF EN 1990-2, 1992, 1997],
  [Suivi], [Jauges de fissures, nivellement], [Inclinaison, cibles, débit des drains],
)

= Ce que l'on vérifie

#tableau((1.25fr, 2.6fr, 2.4fr), ([Élément], [ELU : rupture], [ELS : usage]),
  [Dalle portée], [Flexion, tranchant, poinçonnement, ancrage], [Flèche totale, flèche après cloisons, fissures],
  [Poutre en béton], [Flexion, tranchant, ancrage, aciers corrodés], [Flèche, ouverture des fissures],
  [Poteau], [Compression, flambement, excentricité], [],
  [Plancher en bois], [Flexion, tranchant, appuis, assemblages], [Flèche avec fluage, vibrations],
  [Semelle], [Portance, bielles, poinçonnement], [Pression, tassement, tassement différentiel],
  [Mur de soutènement], [Glissement, renversement, portance, stabilité d'ensemble, voile], [Déplacement, fissures, drainage],
  [Dallage sur sol], [Flexion au milieu, au bord, dans l'angle], [Tassement, décalage aux joints, planéité],
)

== Combinaisons

#calcul(
  ([ELU], $E_"d" = 1.35 G_"k" + 1.5 Q_"k,1" + sum 1.5 psi_"0,i" Q_"k,i"$, [résistance]),
  ([Caractéristique], $E_"d" = G_"k" + Q_"k,1" + sum psi_"0,i" Q_"k,i"$, [sol]),
  ([Fréquente], $E_"d" = G_"k" + psi_"1,1" Q_"k,1" + sum psi_"2,i" Q_"k,i"$, [vibrations]),
  ([Quasi permanente], $E_"d" = G_"k" + sum psi_"2,i" Q_"k,i"$, [flèche]),
)

== Charges d'usage

#tableau((1.3fr, 1fr, 1.1fr, 1.1fr, 0.8fr), ([Usage], [$q_"k"$ retenu], [$q_"k"$, EN], [$Q_"k"$, EN], [$psi_2$]),
  ..x.usages.zip((([1,5 à 2,0], [2,0 à 3,0]), ([2,0 à 3,0], [1,5 à 4,5]), ([7,5], [7,0]))).map(((v, (q, Q))) => ([#v.nom (#v.categorie)], u(v.q, "kN/m²", d: 1), q, Q, n(v.psi2, d: 1))).flatten())

Fourchettes en kN/m² et kN, EN 1991-1-1, tableaux 6.2 et 6.4 @ref_en_1991_1_1_loads. L'annexe française NF P 06-111-2 fixe la valeur à prendre ; elle n'a pas été relue ici @ref_nf_p06_111_2_na. $Q_"k"$ se vérifie seule, à la pire place.

= État des lieux : un bâtiment de deux niveaux

#fil(1)
#vue("bat_existant", [Le bâtiment tel qu'il est, imaginaire. La dalle haute et le terrain sont coupés à l'avant.], larg: 15.5cm)

#repere([Principe], [On regarde, on mesure, puis on calcule l'ouvrage tel qu'il est, sous son usage actuel. Aucun projet n'entre dans ce chapitre.])
#repere([Usage actuel], [Logement, #u(logement.q, "kN/m²", d: 1), sur les deux planchers.])

#repere([Matériaux], donnees(([C30/37], [béton]), ([B500], [acier]), ([20 MPa], [$f_"cd" = f_"ck" slash 1.5$]), ([435 MPa], [$f_"yd" = f_"yk" slash 1.15$])))
#repere([Calcul], [Les taux viennent des programmes de CalcDiag. Dix valeurs sont refaites à la main dans `scripts/calculs.mjs`. Éléments isostatiques, Eurocodes de première génération.])

== Plan et élévation

#dessin("plan", [Plan du rez-de-chaussée, coupé à 1,20 m. Tirets : poutres au-dessus, semelles au-dessous.])
#dessin("elevation", [Élévation ouest.])

== Ce que l'on voit

#tableau((1.1fr, 2.2fr, 2.3fr), ([Élément], [Vu sur place], [Mesuré ou sondé]),
  [Dalle], [Pas de fissure ouverte, pas d'éclat de béton], [Flèche de #u(e.fleche_mesuree, "mm", d: 0). Aciers relevés au ferroscan],
  [Poutres], [Pas de fissure inclinée près des appuis], [4 HA 20, cadres tous les 20 cm],
  [Poteaux, semelles], [D'aplomb, pas de tassement visible], [Fouille : semelle de 1,50 m],
  [Dallage], [Joints ouverts, angles épaufrés], [15 cm, non armé, joints sans goujons],
)
#repere([Portée], [Un élément sain, qui a longtemps tenu sous les mêmes charges, a fait ses preuves. Le calcul qui suit donne sa réserve, utile dès que l'usage change.])

== Dalle

#vue("vue_poutre", [Dalle et poutre, béton retiré à l'avant.], larg: 17.6cm)
#dessin("section_poutre", [Coupe de la dalle et de la poutre. Barres de montage supposées.])

#let d = e.dalle
#let dt = x.detail
#repere([Données], donnees(([18 cm], [épaisseur]), ([#n(x.dalle.L) m], [portée de calcul]), ([#d.treillis], [#n(d.As) cm²/m, $d$ = 15 cm]), ([#n(x.dalle.g, d: 1) kN/m²], [poids, dont 2,0 de sol fini])))
#repere([Efforts], calcul(
  ([Charge ELU], $q_"d" = 1.35 times #n(x.dalle.g, d: 1) + 1.5 times #n(logement.q, d: 1)$, u(1.35 * x.dalle.g + 1.5 * logement.q, "kN/m²", d: 2)),
  ([Moment], $M_"Ed" = (q_"d" L^2) / 8 = #n(1.35 * x.dalle.g + 1.5 * logement.q) times #n(x.dalle.L)^2 / 8$, u(logement.V.dM.a, "kN·m/m", d: 1)),
  ([Tranchant], $V_"Ed" = (q_"d" L) / 2$, u(logement.V.dV.a, "kN/m", d: 1)),
))
#repere([Résiste à], calcul(
  ([Béton comprimé], $x = (A_"s" f_"yd") / (0.8 b f_"cd") = #n(d.As) times 435 / (0.8 times 100 times 20)$, u(dt.x * 100, "cm")),
  ([Moment], $M_"Rd" = A_"s" f_"yd" (d - 0.4 x) = #n(d.As * 500 / 1.15 / 10, d: 0) "kN" times #n(dt.z, d: 3)$, u(x.dalle.MRd, "kN·m/m", d: 1)),
  ([Tranchant], $V_"Rd,c" = 0.12 k (100 rho f_"ck")^(1 slash 3) d$, u(logement.V.dV.b, "kN/m", d: 1)),
))
#repere([Flèche], calcul(
  ([Fluage], $E_"eff" = E_"cm" / (1 + phi) = #n(dt.Ecm, d: 0) / (1 + #n(dt.phi))$, u(dt.Eeff, "MPa", d: 0)),
  ([Fissuration], $M_"qp" = #n(dt.Mqp, d: 1) > M_"cr" = #n(dt.Mcr, d: 1) "kN·m/m"$, [fissurée]),
  ([Inerties], [non fissurée #n(dt.I1, d: 2), fissurée #n(dt.I2, d: 2)], [10⁻⁴ m⁴/m]),
  ([Flèche finale], [courbures intégrées, retrait compris, 7.4.3], u(dt.w, "mm", d: 1)),
))
#repere([Taux], verifs(
  ver([Flexion], logement.V.dM), ver([Tranchant], logement.V.dV), ver([Flèche totale], logement.V.dF), ver([Flèche ajoutée], logement.V.dA)))
#repere([Limites], [Flèche totale L/250. Flèche ajoutée après cloisons L/500. NF EN 1992-1-1, 7.4.1 @ref_nf_en_1992_1_1.])
#repere([Admissible], donnees(([#n(x.capacite.dM, d: 1) kN/m²], [en flexion]), ([#n(x.capacite.dA, d: 1) kN/m²], [flèche ajoutée, avec $psi_2 = 0.3$])))
#repere([Mesuré], [#u(e.fleche_mesuree, "mm", d: 0), contre #u(dt.w, "mm", d: 0) calculés et #u(logement.V.dF.b, "mm", d: 1) admis. La dalle est plus raide que le calcul, qui suppose un béton fissuré et tout le fluage pris.])
#decide([Usage actuel accepté. La dalle peut recevoir #u(x.capacite.dM, "kN/m²", d: 1), pas davantage.])

== Poutre

#let p = e.poutre
#repere([Données], donnees(([30 × 50 cm], [section]), ([4 HA 20], [#n(x.poutre.As) cm², $d$ = 45 cm]), ([HA 8 / 20 cm], [cadres, 2 brins]), ([#n(x.poutre.g, d: 1) kN/m], [poids, dalle comprise])))
#let pd = 1.35 * x.poutre.g + 1.5 * logement.q * e.trame
#repere([Efforts], calcul(
  ([Charge ELU], $p_"d" = 1.35 times #n(x.poutre.g, d: 1) + 1.5 times #n(logement.q * e.trame, d: 1)$, u(pd, "kN/m", d: 1)),
  ([Moment], $M_"Ed" = (p_"d" L^2) / 8 = #n(pd, d: 1) times 5^2 / 8$, u(logement.V.pM.a, "kN·m", d: 1)),
  ([Tranchant], $V_"Ed" = (p_"d" L) / 2 = #n(pd, d: 1) times 5 / 2$, u(logement.V.pV.a, "kN", d: 1)),
))
#repere([Résiste à], calcul(
  ([Largeur de table], [section en té, 5.3.2.1], u(x.dalle.beff, "m")),
  ([Moment], $M_"Rd" = #n(x.poutre.As) "cm²" times 435 "MPa" times #n(dt.zp, d: 3) "m"$, u(x.poutre.MRd, "kN·m", d: 1)),
  ([Cadres], $V_"Rd,s" = A_"sw" / s z f_"yd" cot theta = #n(2 * calc.pi * 16 / 100) / 20 times #n(dt.zc, d: 3) times 435 times 2.5$, u(dt.VRds, "kN", d: 1)),
  ([Bielles], $V_"Rd,max" = (b z nu f_"cd") / (cot theta + tan theta)$, u(dt.VRdmax, "kN", d: 1)),
))
#repere([Taux], verifs(ver([Flexion], logement.V.pM), ver([Tranchant], logement.V.pV), ver([Flèche totale], logement.V.pF)))
#repere([Admissible], donnees(([#n(x.capacite.pM, d: 1) kN/m²], [en flexion]), ([#n(x.capacite.pV, d: 1) kN/m²], [au tranchant])))
#decide([Usage actuel accepté. La dalle limite avant la poutre : #u(x.capacite.dM, "kN/m²", d: 1) contre #n(x.capacite.pM, d: 1).])

== Poteau et semelle

#paire("semelle_coupe", "semelle_plan", [Semelle isolée, coupe et plan des aciers. Échelle 1/25, cotes en mm.])
#vue("vue_semelle", [Semelle isolée, un quart du béton retiré. Le calcul porte sur le poteau du milieu, le plus chargé.], larg: 9cm)

#let a = x.appuis
#repere([Données], donnees(([30 × 30 cm], [poteau, 4 HA 16]), ([3,00 m], [hauteur, $l_0 = H$]), ([1,50 × 1,50 m], [semelle, 40 cm d'épaisseur]), ([250 kPa], [sol admis à l'ELS])))
#repere([Efforts], calcul(
  ([Poids], $G = 2 times 5 times #n(x.poutre.g, d: 1) + "poteau"$, u(a.at(0).NG, "kN", d: 0)),
  ([Usage, logement], $Q = 2 times 25 "m²" times 1.5$, u(a.at(0).NQ, "kN", d: 0)),
  ([ELU], $N_"Ed" = 1.35 G + 1.5 Q$, u(a.at(0).NEd, "kN", d: 0)),
  ([Élancement], $lambda = (l_0 sqrt(12)) / h = #n(a.at(0).lam, d: 1) > lambda_"lim" = #n(a.at(0).lim, d: 1)$, [second ordre]),
  ([Pression], $p = (G + Q + "semelle" + "terres") / 2.25 "m²"$, u(a.at(0).p, "kPa", d: 0)),
))
#repere([Taux], verifs(
  ver([Poteau], a.at(0).poteau.X), ver([Sol], a.at(0).semelle.S),
  ([Sol, avec moment], u(a.at(0).pe, "kPa", d: 1), u(250, "kPa", d: 1), a.at(0).pe / 250),
  ver([Semelle, bielles], a.at(0).semelle.X), ver([Semelle, poinçonnement], a.at(0).semelle.P, d: 2)))
#repere([Moment], [#e.semelle.moment kN·m à l'ELS : pression sur la largeur utile $B - 2 e$.])
#decide([Usage actuel accepté. Le sol a peu de réserve : #u(250 - a.at(0).p, "kPa", d: 0).])

== Semelle filante

#paire("filante_coupe", ("vue_filante", 8.7cm), [Semelle filante sous un mur : coupe à l'échelle 1/20, cotes en mm ; perspective, béton retiré à l'avant.])

#let f = e.filante
#repere([Données], donnees(([80 × 30 cm], [largeur, épaisseur]), ([160 kN/m], [charge du mur à l'ELS]), ([3 cm], [décalage du mur])))
#repere([Taux], verifs(ver([Sol], x.filante.V.S), ver([Aciers en travers], x.filante.V.X)))
#decide([Conservée. Tassement à comparer à celui des semelles isolées.])

== Bilan de l'existant

#tableau((0.7fr, 1.7fr, 2.6fr, 0.7fr), ([Repère], [Élément], [Constat], [Taux]),
  code("EX1"), [Dalle], [Saine. #u(e.fleche_mesuree, "mm", d: 0) de flèche pour #u(logement.V.dF.b, "mm", d: 1) admis], taux(t(logement.V.dM)),
  code("EX2"), [Poutre], [Saine], taux(t(logement.V.pM)),
  code("EX3"), [Poteau et semelle], [Pas de tassement visible], taux(t(a.at(0).semelle.S)),
  code("EX4"), [Joints du dallage], [Ouverts, épaufrés. Défaut vu, sans calcul], [],
)
#decide([L'ouvrage convient à son usage actuel. Seuls les joints du dallage sont à reprendre.])

#pagebreak(weak: true)
= Cas projeté : une machine et du stockage

#fil(2)
#vue("bat_projet", [Le même bâtiment, avec les charges du projet en rouge.], larg: 17.6cm)

#repere([Principe], [L'ouvrage ne change pas, les charges changent. On refait les mêmes vérifications, sans travaux.])
#tableau((1.5fr, 1.3fr, 2.2fr), ([Charge], [Aujourd'hui], [Projet]),
  [Plancher], [#u(logement.q, "kN/m²", d: 1)], [Stockage, #u(stockage.q, "kN/m²", d: 1)],
  [Machine à l'étage], [Aucune], [#u(e.machine.roue, "kN", d: 0) sur un pied, soit #n(x.machine.F, d: 0) avec l'effet dynamique],
  [Rez-de-chaussée], [À pied], [Chariot, #u(e.dallage.roue, "kN", d: 0) par roue],
)

== Machine sur la dalle

#let mv = x.machine.V
#repere([Données], donnees(([50 kN], [sur un pied, platine de 20 cm]), ([× 1,30], [effet dynamique supposé]), ([#n(x.machine.F, d: 0) kN], [charge retenue, au milieu])))
#repere([Taux], verifs(max: 2.5, ver([Dalle, flexion], mv.dM), ver([Dalle, aciers de répartition], mv.dT), ver([Dalle, tranchant], mv.dV), ver([Dalle, poinçonnement], mv.dP, d: 2), ver([Poutre, flexion], mv.pM)))
#repere([Admissible], [#u(x.Fadm, "kN", d: 0) par pied, effet dynamique compris, soit une machine de #u(x.Fadm / 1.3, "kN", d: 0) par pied.])
#decide([Refusée en l'état : la dalle porte moins de la moitié de l'effort.])

== Stockage à 7,5 kN/m²

#repere([Taux], verifs(max: 2.5,
  ver([Dalle, flexion], stockage.V.dM), ver([Dalle, tranchant], stockage.V.dV), ver([Dalle, flèche ajoutée], stockage.V.dA),
  ver([Poutre, flexion], stockage.V.pM), ver([Poutre, tranchant], stockage.V.pV), ver([Poteau], a.at(2).poteau.X),
  ver([Sol], a.at(2).semelle.S), ver([Semelle, bielles], a.at(2).semelle.X), ver([Semelle, poinçonnement], a.at(2).semelle.P, d: 2)))
#repere([Il faudrait], donnees(([#n(x.besoin.AsDalle, d: 1) cm²/m], [aciers de dalle, contre #n(d.As)]), ([#n(x.besoin.AsPoutre, d: 1) cm²], [aciers de poutre, contre #n(x.poutre.As)]), ([#n(x.besoin.pasCadres * 100, d: 0) cm], [écart des cadres, contre 20]), ([#n(x.coteSansRenfort) m], [côté de semelle, contre 1,50])))
#repere([Variante], [Bureau à #u(bureau.q, "kN/m²", d: 1) : accepté sans travaux, taux #taux(t(bureau.V.dM)) sur la dalle et #taux(t(a.at(1).semelle.S)) sur le sol.])
#decide([Refusé en l'état : dalle, poutre et sol dépassent ensemble.])

== Chariot sur le dallage

#let da = x.dallage
#repere([Données], donnees(([15 cm], [béton non armé]), ([5 × 5 m], [panneau]), ([30 kN], [roue, 10 cm du joint]), ([50 / 15 / 60], [modules du sol en MPa, de haut en bas])))
#repere([Places], figure(box(width: 100%, height: 6.4cm, {
  let c = 5.6cm
  let point(px, py, v, dx, dy) = {
    place(dx: px - 0.13cm, dy: py - 0.13cm, circle(radius: 0.13cm, fill: if v.taux <= 1 { report-accent } else { report-non }))
    place(dx: px + dx, dy: py + dy, [#taux(v.taux, taille: 12pt)\ #text(size: 8.3pt)[#n(v.Qadm, d: 0) kN admis]])
  }
  place(dx: 3.2cm, dy: 0.3cm, rect(width: c, height: c, fill: report-pale, stroke: none))
  place(dx: 3.2cm, dy: 0.3cm, line(length: c, stroke: (paint: report-navy, thickness: 1.2pt, dash: "dashed")))
  place(dx: 3.2cm + c, dy: 0.3cm, line(angle: 90deg, length: c, stroke: (paint: report-navy, thickness: 1.2pt, dash: "dashed")))
  place(dx: 3.2cm, dy: 0.3cm, line(angle: 90deg, length: c, stroke: 2pt + report-navy))
  place(dx: 3.2cm, dy: 0.3cm + c, line(length: c, stroke: 2pt + report-navy))
  point(3.2cm + c / 2, 0.3cm + c / 2, da.places.at(0), 0.3cm, -0.3cm)
  point(3.05cm + c, 0.3cm + c / 2, da.places.at(1), 0.45cm, -0.3cm)
  point(3.05cm + c, 0.45cm, da.places.at(3), 0.45cm, -0.3cm)
  point(3.35cm, 0.3cm + c / 2, da.places.at(2), -2.3cm, -0.3cm)
  point(3.35cm, 0.15cm + c, da.places.at(4), -2.3cm, -0.6cm)
}), caption: [Taux selon la place de la roue. Trait plein : joint libre. Tirets : joint relié.], supplement: [Figure]))
#repere([Limite], [Traction admise du béton : $0.21 f_"ck"^(2 slash 3)$ = #u(da.sl, "MPa"). Formules du DTU 13.3, annexe C, édition de 2005.])
#decide([Refusé près des bords et des angles libres. Accepté au milieu des panneaux.])

== Bilan du projet

#let tous = (
  ([*État des lieux*], none), ([Dalle, flexion], t(logement.V.dM)), ([Poutre, flexion], t(logement.V.pM)), ([Poteau], t(a.at(0).poteau.X)), ([Semelle isolée, sol], t(a.at(0).semelle.S)), ([Semelle filante, sol], t(x.filante.V.S)),
  ([*Cas projeté*], none), ([Machine, dalle], t(x.machine.V.dM)), ([Stockage, dalle], t(stockage.V.dM)), ([Stockage, poutre], t(stockage.V.pM)), ([Stockage, poteau], t(a.at(2).poteau.X)), ([Stockage, semelle isolée], t(a.at(2).semelle.S)),
  ([Chariot, milieu de panneau], da.places.at(0).taux), ([Chariot, bord libre], da.places.at(2).taux), ([Chariot, angle libre], da.places.at(4).taux),
)
#block(breakable: false)[#figure({
  let w = 13.4cm
  let zero = 7.4cm
  let ech = 4.3cm
  let pas = 0.55cm
  box(width: w, height: pas * tous.len() + 0.9cm, {
  for (i, (nom, v)) in tous.enumerate() {
    let y = 0.8cm + i * pas
    if v == none { place(dy: y, box(height: 0.36cm, align(horizon, text(size: 9.5pt, fill: report-accent, nom)))); continue }
    let l = calc.abs(v - 1) * ech
    let l = calc.min(l, w - zero - 1.1cm)
    if v > 1 {
      place(dx: zero, dy: y, rect(width: l, height: 0.36cm, fill: report-non))
      place(dx: zero + l + 0.15cm, dy: y, box(height: 0.36cm, align(horizon, taux(v))))
    } else {
      place(dx: zero - l, dy: y, rect(width: l, height: 0.36cm, fill: report-accent.lighten(35%)))
      place(dx: zero + 0.15cm, dy: y, box(height: 0.36cm, align(horizon, taux(v))))
    }
    place(dy: y, box(height: 0.36cm, align(horizon, text(size: 9pt, nom))))
  }
  place(dx: zero, dy: 0.55cm, line(angle: 90deg, length: pas * tous.len() + 0.2cm, stroke: 1.4pt + report-navy))
  place(dx: zero - 3cm, box(width: 6cm, align(center, text(size: 9.5pt, weight: "bold", fill: report-navy)[limite 1])))
})
}, caption: [Les mêmes éléments, avant et avec le projet. À gauche du trait, ce qui passe.], supplement: [Figure])]


#decide([Le projet dépasse la dalle, la poutre, le sol et le dallage. Le pronostic classe ces cas.])

#pagebreak(weak: true)
= Pronostic

#fil(3)

#repere([Principe], [Chaque ligne des deux bilans reçoit une note : #code("EX") pour l'existant, #code("PR") pour le projet installé sans travaux. La note classe les urgences. Elle ne remplace pas le calcul.])

#let rangs = (
  ("EX1", [Usage actuel : la dalle cède en flexion], t(logement.V.dM), rang(t(logement.V.dM)), 4),
  ("EX2", [Usage actuel : la poutre cède en flexion], t(logement.V.pM), rang(t(logement.V.pM)), 4),
  ("EX3", [Usage actuel : la semelle s'enfonce], t(a.at(0).semelle.S), rang(t(a.at(0).semelle.S)), 3),
  ("EX4", [Usage actuel : les joints du dallage s'abîment], none, 3, 2),
  ("PR1", [Machine : la dalle cède sous le pied], t(x.machine.V.dM), rang(t(x.machine.V.dM)), 4),
  ("PR2", [Stockage : la dalle cède en flexion], t(stockage.V.dM), rang(t(stockage.V.dM)), 4),
  ("PR3", [Stockage : la poutre cède en flexion], t(stockage.V.pM), rang(t(stockage.V.pM)), 4),
  ("PR4", [Stockage : la semelle s'enfonce], t(a.at(2).semelle.S), rang(t(a.at(2).semelle.S)), 3),
  ("PR5", [Chariot : l'angle du dallage casse], da.places.at(4).taux, rang(da.places.at(4).taux), 2),
)
#let cote(c) = { let l = rangs.find(l => l.at(0) == c); l.at(3) * l.at(4) }
#let lignes(debut) = rangs.filter(l => l.at(0).starts-with(debut)).map(((c, nom, v, p, g)) => (code(c), nom, if v == none { [vu] } else { taux(v) }, [#p], [#g], score(p * g), niveau(p * g))).flatten()
#let cotation(debut) = tableau((0.75fr, 3.6fr, 0.7fr, 0.4fr, 0.4fr, 0.75fr, 1.1fr), ([Repère], [Ce qui peut arriver], [Taux], [P], [G], [Score], [Niveau]), ..lignes(debut))

== Échelle

#align(center, $ R = P times G $)

#tableau((0.6fr, 2.6fr, 2.8fr), ([Note], [P : probabilité, d'après le taux], [G : gravité, personnes exposées comprises]),
  [1], [Jusqu'à 0,85], [Gêne],
  [2], [Jusqu'à 1,00], [Usage perturbé, réparation simple],
  [3], [Jusqu'à 1,20, ou défaut vu qui progresse], [Dégât local, tassement],
  [4], [Jusqu'à 1,50], [Chute d'une travée de plancher],
  [5], [Au-delà de 1,50], [Effondrement étendu],
)
#repere([Origine], [Échelle propre à ce rapport, à accorder avec le maître d'ouvrage. Aucune norme ne la fixe.])

== L'existant

#cotation("EX")

== Le projet, sans travaux

#cotation("PR")

== Lecture

#figure(grid(columns: (1.6cm,) + (1fr,) * 5, rows: (auto,) + (1.05cm,) * 5, gutter: 3pt, align: center + horizon,
  [], ..range(1, 6).map(g => text(size: 8.5pt, weight: "bold")[G = #g]),
  ..range(5, 0, step: -1).map(p => (text(size: 8.5pt, weight: "bold")[P = #p],) + range(1, 6).map(g => {
    let ici = rangs.filter(l => l.at(3) == p and l.at(4) == g).map(l => l.at(0))
    let encre = if p * g >= 15 { white } else { report-navy }
    grid.cell(fill: teinte(p * g), if ici.len() > 0 { text(size: 9.5pt, weight: "bold", fill: encre, ici.join(", ")) } else { text(size: 8.5pt, fill: encre.transparentize(35%), str(p * g)) })
  })).flatten(),
), caption: [Place de chaque cas. Le projet fait passer la dalle, la poutre et le sol du bas vers le haut.], supplement: [Figure])

#tableau((0.8fr, 1fr, 1.3fr, 3fr), ([Score], [Niveau], [Délai], [Suite]),
  [1 à 4], [Faible], [Long terme], [Entretien, visite périodique],
  [5 à 9], [Modéré], [Moyen terme], [Suivi, investigation ciblée, travaux planifiés],
  [10 à 14], [Important], [Court terme], [Charge limitée, travaux avant la mise en service],
  [15 à 25], [Critique], [Tout de suite], [Interdire, étayer, fermer ou évacuer, puis travaux],
)
#repere([Confiance], [Moyenne : aciers relevés au ferroscan, béton non carotté. *Forte* : tout est vérifié sur place. *Faible* : sonder avant de conclure.])
#repere([Danger visible], [La mesure de sécurité passe avant le score.])
#decide([L'usage actuel continue. Le projet ne s'installe pas avant travaux.])

#pagebreak(weak: true)
= Préconisations

#fil(4)

#repere([Principe], [Le score donne le délai, le bilan donne le remède. On protège d'abord, on renforce ensuite, on suit enfin.])

#tableau((1.35fr, 0.9fr, 3.6fr), ([Quand], [Repères], [Quoi]),
  [Tout de suite], [#code("PR1"), #code("PR2"), #code("PR3"), #code("PR4"), #code("PR5")], [Machine et stockage interdits, #n(calc.floor(x.capacite.dM), d: 0) kN/m² affichés, roues loin des bords],
  [Court terme, avant la mise en service], [#code("PR1"), #code("PR5")], [Renfort sous la machine, joints du dallage goujonnés],
  [Moyen terme, dans les deux ans], [#code("PR2"), #code("PR3"), #code("PR4"), #code("EX4")], [Même renfort sous chaque travée à stocker, joints repris, flèches suivies],
  [Long terme, tous les cinq ans], [#code("EX1"), #code("EX2"), #code("EX3")], [Visite, entretien, charges réelles comparées aux charges affichées],
)

== Tout de suite : protéger

#etapes(
  ([Interdire], [Ni machine ni stockage à l'étage. #n(calc.floor(x.capacite.dM), d: 0) kN/m² au plus, affichés à l'entrée de chaque plancher.]),
  ([Si déjà en place], [Zone fermée dessus et dessous, machine arrêtée et déchargée. Étais sous la dalle si elle ne peut pas être retirée, posés sur des madriers. Appui des étais sur le dallage à vérifier.]),
  ([Tenir les roues], [Chariot à #x.recul.cm cm au moins des bords libres du dallage : taux #taux(x.recul.taux). Marquage au sol.]),
  ([Surveiller], [Flèche de la dalle relevée avant et après le déchargement.]),
)
#repere([Rôle], [Ces mesures sont conservatoires. Elles tiennent jusqu'aux travaux et ne les remplacent pas.])

== Court terme : renforcer sous la machine

#vue("bat_travaux", [Après travaux. En turquoise, le renfort : la machine repose sur la dalle, au droit du profilé.], larg: 12.5cm)
#dessin("plan_travaux", [Plan du rez-de-chaussée après travaux, coupé à 1,20 m.])
#dessin("coupe_AA", [Coupe A-A, sur la portée de la dalle.])
#dessin("coupe_BB", [Coupe B-B, le long du renfort.])
#paire("section_renfort", ("vue_renfort", 8.6cm), [Le renfort : coupe du profilé à l'échelle 1/10, cotes en mm ; vue de dessous au rez-de-chaussée.])


#let r = x.renfort
#repere([Solution], [Un #r.nom en S235 sous la dalle, à mi-portée, à chaque niveau. Il repose sur deux poteaux #r.potNeuf.nom et deux semelles neuves de #n(r.neuve.cote * 100, d: 0) cm. Portée de la dalle : 5,00 m devient 2,50 m.])
#repere([#r.nom], calcul(
  ([Moment résistant], $W_"pl" f_"y" = #n(r.Wpl, d: 0) "cm³" times 235 "MPa"$, u(r.MRd, "kN·m", d: 1)),
  ([Stockage], $M_"Ed" = #n(r.stockage.p, d: 1) times 5^2 / 8$, u(r.stockage.M, "kN·m", d: 1)),
  ([Machine], $M_"Ed" = (p L^2) / 8 + 1.5 times 65 times 5 / 4$, u(r.machine.M, "kN·m", d: 1)),
  ([Poteau neuf], $N_"Rd" = chi A f_"y" = #n(r.potNeuf.chi) times #n(e.renfort.poteau.A, d: 1) "cm²" times 235 "MPa"$, u(r.potNeuf.NRd, "kN", d: 0)),
  ([Flèche], [stockage #n(r.stockage.w, d: 1) mm, machine #n(r.machine.w, d: 1) mm], [L/300 = #n(r.wlim, d: 1) mm]),
))
#repere([Taux après travaux], verifs(
  ([#r.nom, machine], u(r.machine.M, "kN·m", d: 1), u(r.MRd, "kN·m", d: 1), r.machine.M / r.MRd),
  ([#r.nom, stockage], u(r.stockage.M, "kN·m", d: 1), u(r.MRd, "kN·m", d: 1), r.stockage.M / r.MRd),
  ([Poteau neuf #r.potNeuf.nom], u(r.potNeuf.N, "kN", d: 0), u(r.potNeuf.NRd, "kN", d: 0), r.potNeuf.N / r.potNeuf.NRd),
  ver([Dalle, flexion], r.apres.dM), ver([Poutre, flexion], r.apres.pM), ver([Poutre, tranchant], r.apres.pV), ver([Semelle existante], r.semelle.S),
  ([Semelle neuve de #n(r.neuve.cote * 100, d: 0) cm], u(r.neuve.p, "kPa", d: 1), u(e.semelle.sol, "kPa", d: 1), r.neuve.p / e.semelle.sol)))
#repere([Limites], [Autour de la machine : #n(r.autour, d: 0) kN/m² au plus. Machine et stockage sur la même travée : refusés, taux #taux(r.cumul.taux) sur le profilé. Le calcul compte un seul pied lourd, posé sur le profilé. Ailleurs sur la dalle renforcée, un pied porte #u(calc.floor(r.Fpied), "kN", d: 0) au plus, effet dynamique compris.])

#etapes(
  ([Sonder], [Carottes dans la dalle, fouille aux deux semelles neuves. Charge de chaque pied et fréquences demandées au fabricant @ref_en_1991_3_cranes.]),
  ([Étudier], [Plans d'exécution, assemblages, tenue latérale du profilé, effort des vérins, protection au feu.]),
  ([Fonder], [Dalle étayée, dallage scié, deux semelles de #n(r.neuve.cote * 100, d: 0) cm coulées.]),
  ([Poser], [Poteaux #r.potNeuf.nom à l'aplomb l'un de l'autre, puis #r.nom sous la dalle.]),
  ([Mettre en charge], [Vérins sous le profilé, puis calage au mortier. Sans cela, le profilé ne prend pas sa part du poids de la dalle, comptée dans le calcul.]),
  ([Contrôler], [Étais retirés, flèche relevée à vide puis machine en place. L'interdiction est levée après ce contrôle.]),
)
#decide([Machine acceptée après travaux.])

== Court terme : relier les joints du dallage

#vue("vue_dallage", [Roue au bord d'un panneau. Le panneau voisin est coupé pour montrer les goujons et les couches du sol.])
#dessin("dallage_coupe", [Coupe sur un joint goujonné.])


#repere([Solutions], [Joints reliés par goujons : angle à #taux(da.places.at(3).taux). Dallage neuf non relié : #n(x.Hreq * 100, d: 0) cm d'épaisseur. Roue limitée : #u(da.places.at(4).Qadm, "kN", d: 0) dans l'angle.])
#repere([Si dallage armé], [0,4 % dans chaque direction : #u(da.Asmin, "cm²/m", d: 1). ST 65 C (6,36 dans les deux sens) ou HA 10 tous les 12,5 cm (6,28). Le ST 60 ne convient pas : 2,54 cm²/m en travers.])
#decide([Joints goujonnés sur le trajet du chariot, avant sa mise en service.])

== Moyen et long terme

#tableau((1.5fr, 4fr), ([Quand], [Quoi]),
  [La première année], [Flèche du profilé et niveau des semelles neuves relevés trois fois. Dalle inspectée au-dessus du renfort, où elle peut se fissurer.],
  [Dans les deux ans], [Stockage : le même renfort sous chaque travée à charger, puis charge affichée à #n(stockage.q, d: 1) kN/m². Joints du dallage repris hors du trajet du chariot.],
  [Tous les cinq ans], [Visite : fissures, corrosion, flèches, protection au feu, charges réelles.],
  [À chaque projet], [Toute charge nouvelle repart de l'état des lieux.],
)

== Avant et après travaux

#let apres = (
  ("PR1", [#r.nom sous le pied], r.machine.M / r.MRd, 4),
  ("PR2", [Portée de dalle réduite à 2,50 m], r.apres.dM.taux, 4),
  ("PR3", [Poutre soulagée], calc.max(r.apres.pM.taux, r.apres.pV.taux), 4),
  ("PR4", [Semelle existante soulagée], r.semelle.S.taux, 3),
  ("PR5", [Joints goujonnés], da.places.at(3).taux, 2),
)
#tableau((0.75fr, 2.6fr, 1fr, 1fr, 1fr, 1fr), ([Repère], [Remède], [Taux avant], [Score avant], [Taux après], [Score après]),
  ..apres.map(((c, nom, v, g)) => (code(c), nom, taux(rangs.find(l => l.at(0) == c).at(2)), score(cote(c)), taux(v), score(rang(v) * g))).flatten())
#repere([Reste à suivre], [Le profilé sous la machine, à #taux(r.machine.M / r.MRd), et les semelles neuves, à #taux(r.neuve.p / e.semelle.sol) : acceptés, avec peu de réserve.])

= Autre cas : poinçonnement d'un plancher-dalle

Un autre bâtiment, sans poutre : ici, l'état des lieux suffit à déclencher l'urgence.

#paire("goujons_plan", ("vue_goujons", 8.7cm), [Solution 1, goujons : plan à l'échelle 1/20, cotes en mm ; perspective, un quart de la dalle retiré.])
#dessin("goujons_coupe", [Coupe sur les goujons.])
#paire("platine_coupe", ("vue_platine", 8.7cm), [Solution 2, platine : coupe à l'échelle 1/20, cotes en mm ; vue de dessous.])

#let po = x.poinconnement
#let rm = x.remede
#repere([Données], donnees(([22 cm], [dalle, $d$ = 19 cm]), ([30 × 30 cm], [poteau intérieur]), ([450 kN], [charge à l'ELU]), ([0,5 %], [aciers du haut])))
#repere([Calcul], calcul(
  ([Contour], $u_1 = 4 c + 4 pi d = 4 times 0.30 + 4 pi times 0.19$, u(po.u1, "m")),
  ([Agit], $v_"Ed" = (beta V_"Ed") / (u_1 d) = 1.15 times 450 / (#n(po.u1) times 0.19)$, u(po.vEd, "MPa")),
  ([Béton seul], $v_"Rd,c" = 0.12 times 2 times (100 times 0.005 times 30)^(1 slash 3)$, u(po.vRd, "MPa")),
  ([Au nu du poteau], $v_"Ed,0" = #n(po.v0) <= v_"Rd,max" = 0.4 nu f_"cd"$, u(po.vmax, "MPa")),
))
#repere([Solution 1], calcul(
  ([Goujons par contour], $A_"sw" = ((v_"Ed" - 0.75 v_"Rd,c") u_1 s_"r") / (1.5 f_"ywd,ef")$, u(rm.Asw, "mm²", d: 0)),
  ([Écart permis], $s_"t" <= 1.5 d$, u(rm.stmax * 100, "cm", d: 1)),
  ([Pose], [#rm.nb Ø 8 par contour, #rm.contours contours, à #n(rm.premier * 100, d: 0) cm du poteau puis tous les #n(rm.sr * 100, d: 1) cm], u(rm.nb * calc.pi * 16, "mm²", d: 0)),
  ([Dernier contour utile], $u_"out" = (beta V_"Ed") / (v_"Rd,c" d)$, u(rm.uout, "m")),
))
#let pt = rm.platine
#repere([Solution 2], calcul(
  ([Platine], [#n(rm.coteP * 100, d: 0) × #n(rm.coteP * 100, d: 0) cm, débord $a$ = #n(pt.a * 100, d: 0) cm, acier S235], [#n(pt.masse, d: 0) kg]),
  ([Pression uniforme], $t >= a sqrt((3 p) / f_"y") = 150 sqrt((3 times #n(pt.p / 1000)) / 235)$, u(pt.tUni * 1000, "mm", d: 1)),
  ([Charge au bord], $q = (beta V_"Ed") / (4 B) = 517.5 / (4 times 0.60)$, u(pt.q, "kN/m", d: 0)),
  ([Moment au nu], $M_"Ed" = q B a + q a^2$, u(pt.M, "kN·m", d: 1)),
  ([Épaisseur], $t >= sqrt((4 M_"Ed") / (c f_"y"))$, u(pt.tBord * 1000, "mm", d: 1)),
  ([Retenu], [flèche du bord à l'ELU : #n(pt.w, d: 1) mm], u(pt.ep * 1000, "mm", d: 0)),
))
#repere([Hypothèse], [La dalle fléchit et appuie sur le bord de la platine : toute la charge y est placée. Seule la largeur du poteau, $c$ = 30 cm, résiste.])
#repere([Pose], [Dalle étayée, tête du poteau sciée sur 5 cm, platine de #n(pt.ep * 1000, d: 0) mm et mortier de #n(pt.joint * 1000, d: 0) mm. Si le poteau ne peut pas être coupé : collier ou chapiteau autour du poteau, à calculer à part.])
#repere([Taux], verifs(
  ([Existant], u(po.vEd, "MPa"), u(po.vRd, "MPa"), po.taux), ([Avec goujons], u(po.vEd, "MPa"), u(rm.vcs, "MPa"), rm.taux), ([Avec platine], [], [], rm.tauxP), ([Platine, flexion], u(pt.M, "kN·m", d: 1), u(pt.MRd, "kN·m", d: 1), pt.taux)))
#decide([Charge limitée à #u(rm.Vadm, "kN", d: 0) par poteau jusqu'aux travaux. Étais sans attendre si une fissure entoure le poteau.])
#let scorepo = rang(po.taux) * 5
#repere([Pronostic], [P = #rang(po.taux), G = 5, l'effondrement pouvant gagner les poteaux voisins. Score #score(scorepo), #lower(niveau(scorepo)).])
#repere([Préconisation], [Tout de suite : charge limitée, étais. Court terme : goujons, ou platine si le poteau peut être coupé en tête.])

= Planchers en bois anciens

#tableau((1.3fr, 3.6fr), ([Point], [Ce que l'on fait]),
  [Relevé], [Essence, humidité, section saine, appuis, assemblages, attaques d'insectes et de champignons (NF P 03-200).],
  [Vérifications], [Flexion, tranchant, écrasement aux appuis, flèche avec fluage.],
  [Flèche], [Le fluage est déjà pris : la limite du neuf ne s'applique pas toujours. On regarde le déchargement, la déformée actuelle, les charges futures.],
  [Dépassement], [Client informé. Analyse de risque, ou avis d'un spécialiste du bois.],
)
#text(size: 8.5pt, fill: report-muted)[Guide Codifab, 2025, p. 28 et 29 @ref_codifab_guide_bois.]


= Chute de blocs au-dessus d'une route

Les Eurocodes vérifient l'ouvrage de protection. L'aléa du versant relève de la géologie et du guide C2ROP @ref_cerema_risques_rocheux.

#tableau((1fr, 2.6fr, 2.2fr), ([Objet], [Étude], [Résultat]),
  [Versant], [Géologie, blocs instables, volumes, eau, trajectoires], [Probabilité d'atteindre la route],
  [Route], [Trafic, arrêts, visibilité, déviation possible], [Gravité],
  [Protection], [Filet, écran, merlon, ancrages : énergie, hauteur, fondations], [Ouvrage dimensionné ou conservé],
)

== À qui rendre compte

#tableau((1.6fr, 3fr), ([Route ou situation], [Destinataire]),
  [Nationale], [Service de l'État gestionnaire],
  [Départementale], [Département],
  [Communale], [Commune ou intercommunalité],
  [Concédée], [Concessionnaire],
  [Danger pour le public], [Maire, pour la police municipale ; préfet, selon ses compétences],
)

#repere([« Étude de dangers »], [Terme réservé à certains ouvrages, dont les barrages et les digues : Code de l'environnement, R. 214-115 à R. 214-117 @ref_legifrance_code_environnement. Une étude de chute de blocs n'en est pas une d'office.])

= Contrôle et responsabilité

#tableau((1.7fr, 2fr, 2.4fr), ([Contexte], [Qui contrôle], [Quoi]),
  [Mission privée], [Maître d'ouvrage, maître d'œuvre, expert, assureur], [Contrat, compétence, méthode, conclusions],
  [Travaux contrôlés], [Contrôleur technique agréé], [Solidité et sécurité, dans sa mission],
  [Immeuble collectif], [Commune destinataire], [Compétence, assurance, indépendance, contenu],
  [Infrastructure publique], [Gestionnaire], [Risque, priorités, travaux, suivi],
  [Étude de dangers], [Préfet et services], [Contenu réglementaire],
)

#repere([Norme non citée], [Le rapport reste valable. Les normes sont volontaires, sauf si un règlement ou le contrat les impose @ref_afnor_faq_normes. Il faut alors écrire la méthode, les critères, les hypothèses et les limites.])

== Immeubles collectifs

#tableau((1.2fr, 3.6fr), ([Décret 2025-814], [Contenu]),
  [Où], [Secteurs délimités par délibération de la commune],
  [Qui commande], [Propriétaire ou syndicat des copropriétaires],
  [Qui intervient], [Compétence en structures, fondations, sol, matériaux, pathologies ; assurance professionnelle ; attestation d'indépendance],
  [Rapport], [Bâtiment, construction, éléments examinés, désordres, effet des travaux passés],
  [Suites], [Investigations, mise en sécurité, travaux classés par priorité],
)

#pagebreak()
#include "annexe-armatures.typ"

#heading(numbering: none)[Références]

#set text(size: 8.4pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)
