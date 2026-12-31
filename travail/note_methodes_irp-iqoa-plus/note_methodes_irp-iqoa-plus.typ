#import "../note_normes_diagnostic-structure/report-theme.typ": *

#let meta = (
  title: "Deux méthodes en projet",
  subtitle: "IRP et IQOA+ : ce qu'elles proposent, d'où elles viennent, ce qu'il reste à prouver",
  document-id: "CalcDiag-NOTE-METHODES",
  version: "1.0",
  version-date: "31/12/2026",
  status: "Proposition, non appliquée",
  author: "Olivier Turlier",
  organization: "CalcDiag",
  editor: "CalcDiag",
  issue-date: datetime(year: 2026, month: 12, day: 31),
  copyright: "© 2026 Olivier Turlier, sous licence EUPL 1.2",
)
#metadata((
  titre: meta.title + " : IRP et IQOA+", auteur: meta.author, editeur: meta.editor, droits: meta.copyright, version: meta.version,
  sujet: meta.subtitle + ". " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("IRP", "indice de risque prévisionnel", "IQOA", "IQOA+", "VSC", "pronostic", "ouvrage d'art", "bâtiment existant", "méthode proposée"),
)) <pdfmeta>

// ---- Exemple : donnees/exemple.json ------------------------------------------------------------------------------------------
#let e = json("donnees/exemple.json")
#let pc(x, d: 1) = [#n(100 * x, d: d)\u{00A0}%]
#let (p10, p50, p90) = e.voute.delais
#let proba(h) = if h <= p10 { 0.1 * h / p10 } else if h <= p50 { 0.1 + 0.4 * (h - p10) / (p50 - p10) } else { calc.min(0.9, 0.5 + 0.4 * (h - p50) / (p90 - p50)) }
#let reunir(..p) = 1 - p.pos().map(v => 1 - v).product()
#let fonds = (e.fond,) * e.examines_sans_signe
#let graves = (proba(1), e.plancher.p1, e.charpente.p1)
#let irp = reunir(..graves, ..fonds)
#let irp-sans = reunir(..graves.slice(1), ..fonds)
#let s = e.seuils
#assert(irp >= e.niveaux.at(1) and irp < e.niveaux.at(2) and irp-sans < e.niveaux.at(1), message: "exemple : le niveau de l'IRP a changé, relire le chapitre 2")
#assert(proba(1) >= s.majeure and e.plancher.p1 < s.majeure and e.charpente.p1 < s.importante and e.pierres.p1 >= s.moderee, message: "exemple : une échéance a changé, relire le chapitre 2")

#let meta-date = meta.issue-date.display("[day].[month].[year]")
#let source(c) = text(size: 8.5pt, fill: report-muted, c)
#let statut = repere([Statut], [*Proposition, pas encore appliquée.* Aucun gestionnaire ne l'emploie, aucun organisme ne l'a validée. Elle complète des méthodes existantes et n'en remplace aucune.], couleur: report-non)

#show: report-theme.with(title: meta.title, author: meta.author, footer-label: [#meta.document-id · v#meta.version · proposition])

#page(margin: 0pt, footer: none, background: image("images/couverture.svg", width: 100%, height: 100%))[
  #set text(fill: white)
  #place(top + left, dx: 1.7cm, dy: 1.6cm, image("../assets/logo/logo_calcdiag_blanc.svg", width: 4.8cm, alt: meta.organization))
  #place(bottom + left, dx: 1.7cm, dy: -5.1cm, block(width: 16cm, {
    set par(leading: 0.28em)
    text(size: 47pt, weight: "bold", hyphenate: false, meta.title)
  }))
  #place(bottom + left, dx: 1.7cm, dy: -3.9cm, text(size: 15pt, fill: rgb("#E3CDEB"))[IRP et IQOA+, propositions à discuter])
  #place(bottom + left, dx: 1.7cm, dy: -1.6cm, text(size: 9.5pt)[#meta.author, #meta-date])
  #place(bottom + right, dx: -1.7cm, dy: -1.6cm, text(size: 9.5pt)[version #meta.version, #lower(meta.status)])
]

#counter(page).update(1)

#heading(numbering: none, outlined: false, bookmarked: true)[Le document en une page]

#statut

#repere([Objet], [Les notes de CalcDiag citent deux méthodes que leur auteur a proposées. Cette note en donne tout ce qu'il faut pour les comprendre, les refaire et les critiquer.])

#tableau((1fr, 2.3fr, 2.3fr), ([], [IRP], [IQOA+]), large: true,
  [En clair], [La chance qu'un désordre grave arrive dans l'année, si l'on ne fait rien], [Huit champs de plus sur la fiche de visite IQOA],
  [Part de], [IQOA, VSC, matrices de risque], [IQOA, et sa variante pour les murs],
  [Ajoute], [Un délai et un pourcentage, que l'on pourra vérifier], [L'étendue, la vitesse, la date de ce que l'on sait vraiment],
  [Garde], [La cote d'état : l'IRP ne la remplace pas], [La classe officielle, sans rien y changer],
  [Pas encore prouvé], [Que les pourcentages annoncés tombent juste], [Que deux visiteurs la remplissent de la même façon],
)

#decide[On peut s'en servir pour réfléchir, à côté de la méthode officielle. Jamais à sa place, ni seule pour fermer, rouvrir ou vendre un ouvrage.]

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

= D'où elles partent

Rien n'est inventé de toutes pièces. Chaque méthode publiée répond bien à une question. Les deux propositions reprennent ces réponses et comblent un manque précis.

#tableau((1.2fr, 2.4fr, 2.2fr), ([Méthode publiée], [Ce que l'on reprend], [Ce qui manque pour décider d'une date]), large: true,
  [IQOA, ponts @ref_iqoa_formation], [La classe d'état 1, 2, 2E, 3, 3U ; la mention S pour la sécurité des usagers (p. 10 et 11) ; la note des parties non vues (p. 14)], [« 2E » veut dire : peut s'aggraver vite. La fiche ne dit ni la vitesse mesurée, ni l'étendue],
  [IQOA, murs @ref_iqoa_formation], [L'étendue, écrite « 3 (20 %), 2 » (p. 49)], [Cette écriture est réservée aux murs],
  [VSC @ref_vsc_lcpc @ref_vsc_principes], [Regarder l'état mécanique, l'usage et l'enjeu séparément ; une action pour chaque niveau (p. 16 du guide)], [Quatre niveaux, sans délai calculé],
  [Indicateur de criticité @ref_imgc], [Croiser l'état et l'environnement de l'ouvrage], [Une moyenne de notes peut cacher la plus mauvaise],
  [Matrice gravité × probabilité], [Penser à la gravité et à la probabilité], [Des rangs multipliés ne donnent pas un risque. Deux risques très différents tombent dans la même case @ref_vatanpour],
)

#repere([Qui propose], [Olivier Turlier, au bureau d'études Regrain, en 2026. Les autres méthodes sont publiques et appartiennent à leurs auteurs. VSC est une marque du Cerema. *« IQOA+ » n'est pas une version officielle d'IQOA* : le Cerema n'y a pas participé.])

= L'IRP, indice de risque prévisionnel

#statut

#repere([Définition], [L'IRP est la probabilité qu'*au moins un désordre grave* arrive à l'ouvrage dans les douze mois, *si l'on ne fait rien*. Grave : ruine, même partielle, usage limité ou réparation lourde.])

== La méthode

#etapes(
  ([Lister], [Tous les désordres possibles pour ce type d'ouvrage, même sans signe visible.]),
  ([Trier], [Actif : des preuves montrent qu'il avance. Sans signe : on l'a cherché, rien trouvé. Déjà compté : il découle d'un autre.]),
  ([Dater], [Pour chaque désordre actif : un délai s'il s'use, une fréquence s'il attend un évènement.]),
  ([Comparer], [La probabilité à 1, 5 et 10 ans atteint-elle le seuil d'action ? La première date où elle l'atteint donne l'échéance.]),
  ([Réunir], [Les seuls désordres graves, en une probabilité pour l'ouvrage.]),
)

== Les formules

#calcul(
  ([Il s'use], [trois délais : marge ÷ vitesse, au pire, au plus probable, au mieux], [$P_10$, $P_50$, $P_90$]),
  ([], [la probabilité vaut 10 % à $P_10$, 50 % à $P_50$, 90 % à $P_90$ ; en ligne droite entre ces points], [$p(h)$]),
  ([Il attend], $1 - (1 - c / T)^h$, [$p(h)$]),
  ([Plusieurs pareils], $1 - (1 - p_1)^n$, [$p$]),
  ([L'ouvrage], $1 - (1 - p_1) (1 - p_2) (1 - p_3) dots.c$, [IRP]),
)
#source[$h$ : nombre d'années. $T$ : période de retour de l'évènement, en années. $c$ : part des fois où il provoque le désordre, 1 par défaut. $n$ : nombre d'éléments semblables.]

== Les valeurs choisies, et pourquoi

*Ces nombres sont des choix de l'auteur.* Aucun ne vient d'une norme ni d'une statistique d'accidents. Ils sont là pour être discutés.

#tableau((1.35fr, 0.9fr, 3.2fr), ([Valeur], [Choix], [Raison]), large: true,
  [Seuil, désordre majeur], pc(s.majeure, d: 0), [Ruine : on agit tôt. Une chance sur vingt suffit],
  [Seuil, désordre important], pc(s.importante, d: 0), [Réparation lourde : une chance sur dix],
  [Seuil, désordre modéré], pc(s.moderee, d: 0), [Réparation locale : une chance sur quatre. Il n'entre pas dans l'IRP],
  [Faible, modéré, élevé, critique], [#e.niveaux.map(v => n(100 * v, d: 0)).join(", ") %], [Au-dessous de 2 %, visites habituelles ; jusqu'à 10 %, travaux à programmer ; jusqu'à 25 %, agir sous six mois ; au-delà, mettre en sécurité],
  [Désordre sans signe], [#pc(e.fond) par an], [Rien n'est jamais nul. Environ 1 % en dix ans, ordre de grandeur estimé, à corriger par l'expérience],
  [10, 50 et 90 %], [trois délais], [Forcent à écrire son doute au lieu d'une seule date],
)

#repere([Qui décide ?], [Les seuils disent quel risque on accepte. *Le maître d'ouvrage les fixe*, une fois pour tout son patrimoine. L'ingénieur les propose.])

== Un exemple à refaire à la main

Une maison imaginaire, quatre désordres actifs. Six autres, cherchés, ne montrent aucun signe.

#tableau((2.2fr, 1.1fr, 0.8fr, 0.8fr, 1.4fr), ([Désordre], [Conséquence], [Seuil], [À 1 an], [Suite]), alignement: (left, left, right, right, left), large: true,
  [Voûte de cave fendue], [Majeure], pc(s.majeure, d: 0), pc(proba(1), d: 0), [Seuil atteint : dans l'année],
  [Plancher qui fléchit], [Majeure], pc(s.majeure, d: 0), pc(e.plancher.p1, d: 0), [Plus tard],
  [Charpente qui pourrit], [Importante], pc(s.importante, d: 0), pc(e.charpente.p1, d: 0), [Plus tard],
  [Pierres qui s'effritent], [Modérée], pc(s.moderee, d: 0), pc(e.pierres.p1, d: 0), [Dans l'année ; hors IRP],
)

#calcul(
  ([Voûte], [délais de #p10, #p50 et #p90 ans ; à 1 an : 10 % × 1 ÷ #p10], pc(proba(1), d: 0)),
  ([], [à 5 ans : 10 % + 40 % × (5 − #p10) ÷ (#p50 − #p10)], pc(proba(5), d: 0)),
  ([IRP], [1 − 0,95 × 0,96 × 0,97 × #n(1 - e.fond, d: 3)#super[#e.examines_sans_signe]], pc(irp)),
  ([Sans la voûte], [1 − 0,96 × 0,97 × #n(1 - e.fond, d: 3)#super[#e.examines_sans_signe]], pc(irp-sans)),
)

#donnees((pc(irp), [IRP à 1 an : élevé]), (pc(irp-sans), [voûte réparée : modéré]))
#source[Données dans `donnees/exemple.json`. Délais et probabilités supposés, pour montrer le calcul. Quatre exemples complets, avec mesures : note « Calculer un pronostic » @ref_note_pronostic.]

== Ce que l'IRP ne sait pas faire

#tableau((1.5fr, 3.2fr), ([Limite], [Conséquence]), large: true,
  [Il dépend de l'ingénieur], [Les délais sont estimés. Deux personnes peuvent trouver deux IRP. Il faut écrire d'où vient chaque délai],
  [Il suppose les désordres séparés], [Si la même eau en nourrit deux, l'IRP est un peu trop haut],
  [Il grandit avec la taille], [Un grand ouvrage a plus de désordres possibles, donc un IRP plus fort. On ne compare que des ouvrages semblables],
  [Il ne voit que ce qui a été listé], [Un désordre oublié ne compte pas],
  [Il ne parle pas des personnes], [Une pierre qui tombe est peu pour le mur, beaucoup pour le passant. *Ce danger se juge à part, et d'abord*],
  [Il annonce mal ce qui casse d'un coup], [Un câble rompu ne prévient pas. Là, on protège sans attendre un calcul],
)

= IQOA+, huit champs de plus

#statut

L'idée tient en une phrase : *ne rien mesurer de plus, mais mieux noter ce que l'on a vu.* La classe officielle reste celle d'IQOA, donnée par ses catalogues.

#tableau((1.15fr, 2.1fr, 2.5fr), ([Champ], [Ce qu'on écrit], [Existe déjà ?]), large: true,
  [1. Étendue], [« 4 % de la sous-face »], [*Oui, pour les murs* @ref_iqoa_formation (p. 49). On l'étend aux ponts],
  [2. Vu ou reconduit], [« Vu ce jour », ou « recopié de 2017 »], [En partie : au-delà de trois ans, IQOA classe l'ouvrage « non évalué » (p. 11). On le dit ici pour chaque désordre],
  [3. Évolution], [Stable, évolutif, en aggravation, inconnue], [En partie : « 2E » dit qu'un risque existe. On note ce qui a été constaté entre deux visites],
  [4. Aspects suspects], [« Maillage régulier : gonflement interne ? »], [Non],
  [5. Enjeu], [Trafic, détour, école, secours ; une seule fois], [*Oui, dans la VSC* : c'est l'indice stratégique @ref_vsc_principes (p. 5)],
  [6. Non-vu], [Quoi, pourquoi, et *quand on y retourne*], [En partie : IQOA demande les parties non visitées (p. 14). On ajoute la date],
  [7. Points de vue], [Même photo, du même endroit], [Non],
  [8. Un nom par désordre], [« ST-02 », pour toujours], [Non],
)

== Quatre règles pour la remplir

+ *Le nom ne change jamais.* Un désordre réparé garde son nom ; il passe en classe 1.
+ *Recopier se dit.* Une ligne non revue porte la date où quelqu'un l'a vue.
+ *L'évolution se juge avec la fiche d'avant en main.* Sans elle, on écrit « inconnue ».
+ *L'étendue s'estime à l'œil.* L'ordre de grandeur suffit : 1 % ou 50 %.

#repere([Voir aussi], [Une fiche remplie, à côté des fiches IQOA et VSC du même pont : annexe de la note « Diagnostic des ponts » @ref_note_ponts.])

== Ce qu'IQOA+ ne sait pas faire

#tableau((1.5fr, 3.2fr), ([Limite], [Conséquence]), large: true,
  [Elle demande plus de temps], [On ne sait pas encore combien. C'est le premier point à mesurer],
  [L'étendue est jugée à l'œil], [Deux visiteurs peuvent différer],
  [Elle suppose un historique], [À la première visite, plusieurs champs restent « inconnue »],
  [Elle ne calcule rien], [Elle donne la vitesse. Le délai demande encore une marge, donc un calcul ou un jugement],
)

= Ce qu'il reste à prouver

Une méthode ne vaut que si elle a été essayée par d'autres que son auteur. Voici les essais proposés. Aucun n'a commencé.

#tableau((0.8fr, 2.6fr, 2.4fr), ([Méthode], [Essai], [Elle échoue si]), large: true,
  [IQOA+], [Deux visiteurs, les mêmes ponts, sans se parler], [Leurs étendues ou leurs évolutions se contredisent souvent],
  [IQOA+], [Chronométrer la visite, avec et sans les huit champs], [Le temps ajouté décourage les équipes],
  [IQOA+], [Ranger un même parc par IQOA, par VSC et par IQOA+], [La liste ne change pas : les champs ne servent à rien],
  [IRP], [Deux ingénieurs, le même dossier], [Ils ne trouvent pas le même niveau],
  [IRP], [Reprendre d'anciens diagnostics dont on connaît la suite], [Les désordres annoncés rares sont arrivés souvent, ou l'inverse],
  [IRP], [Comparer chaque année ce qui était annoncé et ce qui est arrivé], [Sur cent désordres annoncés à 5 %, on n'en voit pas environ cinq],
)

#repere([Participer], [Vous gérez des ouvrages, vous les visitez ou vous les calculez : essayez une fiche, et dites ce qui ne va pas. #link("mailto:contact@regrain.fr")[contact\@regrain.fr], ou la page #link("https://regrain.fr/calcdiag/participer/")[Participer] du site.])

#pagebreak(weak: true)
#heading(numbering: none)[Annexe : fiches à remplir]

#let ligne(larg: 100%) = box(width: larg, line(length: 100%, stroke: 0.4pt + report-muted))
#let vide(cols, tetes, lignes, h: 0.72cm) = table(columns: cols, rows: (auto,) + (h,) * lignes, inset: 4pt, stroke: 0.5pt + report-line, align: left + horizon, fill: (x, y) => if y == 0 { report-pale }, ..tetes.map(t => text(weight: "bold", size: 8pt, fill: report-navy, t)), ..([],) * (cols.len() * lignes))
#let formulaire(titre, corps) = block(width: 100%, breakable: false, above: 1.2em, below: 1.4em, pad(left: -retrait, block(width: 100%, stroke: 0.8pt + report-navy, radius: 4pt, clip: true, {
  set text(size: 8.6pt); set par(leading: 0.5em, spacing: 0.8em)
  block(width: 100%, fill: report-navy, inset: (x: 9pt, y: 7pt), above: 0pt, below: 0pt, text(fill: white, size: 10.5pt, weight: "bold")[#titre #h(1fr) #text(size: 8.6pt, weight: "regular")[proposition, sans valeur officielle]])
  block(width: 100%, inset: 9pt, above: 0pt, below: 0pt, corps)
})))
#let champs(..l) = grid(columns: (1fr,) * l.pos().len(), column-gutter: 10pt, ..l.pos().map(c => [#text(size: 7.8pt, fill: report-muted, c) #v(0.42cm) #ligne()]))

#formulaire([Fiche IQOA+], {
  champs([Ouvrage], [Date, visiteur], [Fiche précédente du], [Classe IQOA, mention S])
  champs([5. Enjeu : trafic, détour, école, secours])
  vide((1.2cm, 1fr, 1.2cm, 2.2cm, 2.4cm, 2.4cm), ([8. Nom], [Désordre], [Classe], [1. Étendue], [3. Évolution], [2. Vu ou reconduit de]), 6)
  champs([4. Aspects suspects], [7. Points de vue des photos])
  champs([6. Non vu : quoi, pourquoi], [Retour prévu le])
})

#formulaire([Fiche IRP], {
  champs([Ouvrage], [Date, auteur], [Seuils acceptés par le maître d'ouvrage])
  vide((1fr, 1.9cm, 1.2cm, 2.6cm, 1.5cm, 2.3cm, 1cm, 1cm, 1cm), ([Désordre], [Conséquence], [Seuil], [Mesures et dates], [Vitesse], [Délais, ou retour], [1 an], [5 ans], [10 ans]), 6)
  champs([Désordres cherchés, sans signe : nombre], [IRP à 1 an], [Danger pour des personnes : lequel, quelle mesure aujourd'hui])
})

#heading(numbering: none)[Sources]

Les documents publics ci-dessous suffisent pour refaire la comparaison du chapitre 1 ; ils ont été consultés aux pages citées. Les définitions, les formules et les seuils de l'IRP et d'IQOA+ sont écrits en entier dans cette note : *aucun autre document n'est nécessaire*.

#set text(size: 8pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)

#set text(size: 9pt)
#repere([Versions], [*#meta.version* du #meta.version-date : première édition.])
#repere([Colophon])[
  *Olivier Turlier* : conception de l'IRP et d'IQOA+, documents de travail repris ici. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : rédaction, calculs et mise en page, à la demande de l'auteur.
]
#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources consultées en décembre 2026.]
