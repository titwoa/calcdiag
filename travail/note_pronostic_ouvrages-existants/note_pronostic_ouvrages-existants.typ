#import "../note_normes_diagnostic-structure/report-theme.typ": *

#let meta = (
  title: "Calculer un pronostic",
  subtitle: "De l'ouvrage seul au parc d'ouvrages",
  document-id: "CalcDiag-NOTE-PRONOSTIC",
  version: "2.2",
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
  sujet: meta.subtitle + ". Probabilité, échéance, capteurs, détection d'anomalies, comparaison des méthodes, tableau de bord. " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("pronostic", "indice de risque prévisionnel", "ouvrages d'art", "capteur de fissure", "tableau de bord", "forêt d'isolement", "seuil d'alerte", "IQOA", "VSC", "calibration", "bâtiment", "pont", "mur de soutènement"),
)) <pdfmeta>
#let meta-date = meta.issue-date.display("[day].[month].[year]")

// ---- Données (donnees/exemple.json) et résultats de python/calculs.py (donnees/resultats.json) --------------------------------
#let e = json("donnees/exemple.json")
#let r = json("donnees/resultats.json")
#let cap = r.capteur
#let rc = json("donnees/resultats_capteurs.json")
#let re-c = e.reseau
#let ev = re-c.evenements
#let fg = re-c.cas.fige
#let pq = re-c.parc_equipe
#let K = re-c.effets.len()
#let met(i) = rc.methodes.at(i)
#let pt = e.pont
#let pa = r.parc
#let s = e.seuils

#let proba(d, h) = {
  let (a, b, c) = d
  if h <= a { 0.1 * h / a } else if h <= b { 0.1 + 0.4 * (h - a) / (b - a) } else if h <= c { 0.5 + 0.4 * (h - b) / (c - b) } else { calc.min(1, 0.9 + 0.4 * (h - c) / (c - b)) }
}
#let crue(t, h) = 1 - calc.pow(1 - 1 / t, h)
#let irp(l) = 1 - l.map(p => 1 - p).product()
#let pc(v, d: 1) = [#n(100 * v, d: d)\u{00A0}%]
#let delais-txt(d) = d.map(v => n(v, d: 1)).join(" / ")

#let f = pt.fissure
#let marge = f.seuil_mm - cap.ouverture_2ans
#let d-fis = r.delais_fissure
#let sc = f.sans_capteur
#let d-sans = (marge / (sc.vitesse * sc.facteur), marge / sc.vitesse, marge * sc.facteur / sc.vitesse)
#let T = pt.affouillement.retour
#let nb = pt.moellons.nombre
#let p-moellon(h) = 1 - calc.pow(1 - proba(pt.moellons.delais, h), nb)
#let cas = (
  (nom: "Fissure de la culée", consequence: "Importante", seuil: s.importante, p: h => proba(d-fis, h)),
  (nom: "Crue qui déchausse la pile", consequence: "Majeure", seuil: s.majeure, p: h => crue(T, h)),
  (nom: "Moellons descellés", consequence: "Modérée", seuil: s.moderee, p: p-moellon),
)
#let echeance(c) = if (c.p)(1) >= c.seuil { "Court" } else if (c.p)(5) >= c.seuil { "Moyen" } else if (c.p)(10) >= c.seuil { "Long" } else { "Surveiller" }
#let fonds = (e.fond,) * pt.fond_scenarios
#let irp-avant = irp((proba(d-fis, 1), crue(T, 1)) + fonds)
#let irp-apres = irp((proba(pt.apres.fissure, 1), crue(pt.apres.retour, 1)) + fonds)
#let irp-nom(v) = if v < 0.02 { "faible" } else if v < 0.10 { "modéré" } else if v < 0.25 { "élevé" } else { "critique" }

// Un an plus tard : la crue a ouvert la fissure, la marge a diminué
#let marge3 = f.seuil_mm - r.alertes.ouverture_3ans
#let d-fis3 = d-fis.map(d => d * marge3 / marge)

// ---- Immeuble ancien, bâtiment récent, mur de soutènement -----------------------------------------------------------------------
#let fd = e.doute
#let trois(ans, note) = (ans / fd.at(note), ans, ans * fd.at(note))
#let an = e.ancien
#let v-poutre = (an.poutre.sain_2022_cm - an.poutre.sain_2026_cm) / 4
#let d-poutre = trois((an.poutre.sain_2026_cm - an.poutre.minimum_cm) / v-poutre, "B")
#let fa = an.facade
#let ep-utile = fa.epaisseur_cm - 2 * fa.joints_vides_cm
#let aplomb-max = 10 * ep-utile / 3
#let v-facade = (fa.aplomb_2026_mm - fa.aplomb_1998_mm) / 28
#let d-facade = trois((aplomb-max - fa.aplomb_2026_mm) / v-facade, "B")
#let plusieurs(o, h) = 1 - calc.pow(1 - proba(o.delais, h), o.nombre)
#let cas-ancien = (
  (nom: "Corniche, deux pierres", consequence: "Modérée", seuil: s.moderee, p: h => plusieurs(an.corniche, h)),
  (nom: "About de la poutre", consequence: "Importante", seuil: s.importante, p: h => proba(d-poutre, h)),
  (nom: "Façade qui penche", consequence: "Majeure", seuil: s.majeure, p: h => proba(d-facade, h)),
)
#let irp-ancien = irp((proba(d-poutre, 1), proba(d-facade, 1), e.fond))
#let irp-ancien2 = irp((proba(an.apres.poutre, 1), proba(d-facade, 1), e.fond))

#let re = e.recent
#let ca = re.carbonatation
#let age = 2026 - re.annee
#let reste(front) = age * calc.pow(ca.enrobage_mm / front, 2) - age
#let d-carbo = (reste(ca.front_max_mm), reste(ca.front_mm), reste(ca.front_min_mm))
#let po = re.poteau
#let d-limite = po.diametre_mm * calc.sqrt(1 - po.perte_section)
#let v-poteau = 2 * po.vitesse_rayon_um / 1000
#let d-poteau = trois((po.mesure_mm - d-limite) / v-poteau, "B")
#let cas-recent = (
  (nom: "Éclats au-dessus de l'entrée", consequence: "Modérée", seuil: s.moderee, p: h => plusieurs(re.eclats, h)),
  (nom: "Poteau du parking", consequence: "Importante", seuil: s.importante, p: h => proba(d-poteau, h)),
  (nom: "Aciers de façade sans protection", consequence: "Modérée", seuil: s.moderee, p: h => proba(d-carbo, h)),
)
#let irp-recent = irp((proba(d-poteau, 1),) + (e.fond,) * 2)
#let irp-recent2 = irp((proba(re.apres.poteau, 1),) + (e.fond,) * 2)
#let ba = re.balcon
#let ba-M = 1.35 * ((25 * ba.epaisseur_cm / 100 + ba.chape) * calc.pow(ba.portee, 2) / 2 + ba.garde_corps * ba.portee) + 1.5 * ba.q * calc.pow(ba.portee, 2) / 2
#let ba-As = calc.pi * calc.pow(ba.barre_mm / 10, 2) / 4 * 100 / ba.espacement_cm
#let ba-R(axe) = ba-As / 10 * ba.fyk / 1.15 * 0.9 * (ba.epaisseur_cm - axe) / 100
#let (ba-plan, ba-reel) = (ba-M / ba-R(ba.axe_plan_cm), ba-M / ba-R(ba.axe_mesure_cm))

#let mu = e.mur
#let v-devers = (mu.devers.mm_2026 - mu.devers.mm_2020) / 6
#let devers-max = 10 * mu.H
#let d-devers = trois((devers-max - mu.devers.mm_2026) / v-devers, "B")
#let cas-mur = (
  (nom: "Glissement, terres pleines d'eau", consequence: "Majeure", seuil: s.majeure, p: h => crue(mu.retour, h)),
  (nom: "Dévers qui atteint la classe 3U", consequence: "Importante", seuil: s.importante, p: h => proba(d-devers, h)),
)
#let irp-mur = irp((crue(mu.retour, 1), proba(d-devers, 1), e.fond))
#let irp-mur2 = irp((crue(mu.apres.retour, 1), proba(mu.apres.devers, 1), e.fond))
#assert(cas-ancien.map(echeance) == ("Court", "Moyen", "Surveiller"), message: "immeuble ancien : une échéance a changé, relire le chapitre 6")
#assert(cas-recent.map(echeance) == ("Court", "Moyen", "Surveiller") and ba-plan <= 1 and ba-reel > 1, message: "bâtiment récent : une conclusion a changé, relire le chapitre 7")
#assert(cas-mur.map(echeance) == ("Moyen", "Long") and r.mur.eau_critique < 1.2, message: "mur : une conclusion a changé, relire le chapitre 9")
#assert((irp-ancien, irp-recent, irp-mur).map(irp-nom) == ("modéré",) * 3 and (irp-ancien2, irp-recent2, irp-mur2).map(irp-nom) == ("faible",) * 3, message: "un niveau d'IRP a changé, relire les chapitres 6, 7, 9 et 10")

// Les trois ponts du chapitre 11
#let icr(c) = (c.robustesse + c.etat + c.contexte.sum() / c.contexte.len()) / 3
#let icr-classe(v) = if v < 0.625 { "C4" } else if v < 0.75 { "C3" } else if v < 0.875 { "C2" } else { "C1" }
#let gpc(c) = c.gpc.product()
#let gpc-nom(v) = if v >= 36 { "action immédiate" } else if v >= 24 { "à programmer" } else if v >= 12 { "surveillance rapprochée" } else { "entretien courant" }
#let (cA, cB, cC) = (e.comparaison.A, e.comparaison.B, e.comparaison.C)
#let irp3 = (irp((e.fond,) * 4), irp-avant, irp((e.fond,) * 3 + (crue(T, 1),)))

// Le texte suppose ces résultats : s'ils changent, la compilation s'arrête et le chapitre est à relire
#assert(cas.map(echeance) == ("Moyen", "Moyen", "Court"), message: "pont : une échéance a changé, relire le chapitre 8")
#assert(irp-nom(irp-avant) == "modéré" and irp-nom(irp-apres) == "faible", message: "pont : le niveau de l'IRP a changé, relire le chapitre 8")
#assert((cA, cB, cC).map(c => icr-classe(icr(c))) == ("C2", "C2", "C2") and (cA, cB, cC).map(gpc) == (9, 27, 27), message: "comparaison : relire le chapitre 11")
#assert(r.alertes.corrige_faux == 0 and r.alertes.brut_faux > 20, message: "capteur : les alertes ont changé, relire le chapitre 4")
#assert(r.priorites.at(3).tous > r.priorites.at(0).tous and r.priorites.at(3).vital > r.priorites.at(2).vital and r.priorites.at(1).vital > r.priorites.at(3).vital, message: "parc : l'ordre des méthodes a changé, relire le chapitre 12")
#assert(r.vieillissement.at(2).depense < r.vieillissement.at(1).depense, message: "vieillissement : relire le chapitre 14")

#assert(rc.methodes.all(m => m.faux < 1) and met(2).saut.vus < 0.3 and met(3).saut.vus > 0.85 and met(0).ensemble.vus < 0.85 and met(1).ensemble.vus >= 0.9 and met(1).lien.vus < 0.5 and calc.min(..rc.methodes.map(m => m.derive.delai)) == met(5).derive.delai, message: "réseau de capteurs : l'ordre des méthodes a changé, relire le chapitre 5")
#assert(rc.regimes.at("Ellipse").vus < 0.1 and rc.regimes.at("Forêt, les deux capteurs du joint").vus > 0.7 and rc.adapte < 0.6 and rc.cas.retard.Ellipse < rc.cas.retard.at("Un seuil par capteur") and rc.durees.at(2).faux > 2 * met(1).faux, message: "réseau de capteurs : une conclusion a changé, relire le chapitre 5")
#assert(rc.parc.trouves.all(v => v > 0.85), message: "parc équipé : relire le chapitre 12")

#let courbe(nom, legende, larg: 13.4cm, large: false) = { let g = figure(image("images/" + nom + ".svg", width: if large { 100% } else { larg }), caption: legende, supplement: [Figure])
  block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, if large { pad(left: -retrait, g) } else { g }) }
// Croquis avant / après, écrits par python/croquis.py
#let croquis(nom, legende) = courbe("croquis_" + nom, legende, large: true)
// Probabilités d'un ouvrage : seuil atteint en rouge
#let pronostic(l) = tableau((2fr, 1.1fr, 0.7fr, 0.75fr, 0.75fr, 0.75fr, 1fr), ([Désordre], [Conséquence], [Seuil], [1 an], [5 ans], [10 ans], [Terme]), alignement: (left, left, right, right, right, right, right), large: true,
  ..l.map(c => (c.nom, c.consequence, pc(c.seuil, d: 0), ..(1, 5, 10).map(h => { let v = (c.p)(h); if v >= c.seuil { text(weight: "bold", fill: report-non, pc(v)) } else { pc(v) } }), echeance(c))).flatten())
// Cent ouvrages identiques, ceux qui connaissent le désordre en rouge
#let cent(nb, legende) = align(center, { grid(columns: (0.22cm,) * 10, rows: 0.22cm, gutter: 0.06cm, ..range(100).map(i => rect(width: 100%, height: 100%, radius: 1pt, fill: if i < nb { report-non } else { report-line })))
  v(0.1cm); text(size: 8.6pt, legende) })
#let credits = json("images/photos/credits.json")
#let _numero = counter("photo")
#let planche(..l) = block(above: 1.1em, below: 1.5em, width: 100%, pad(left: -retrait, grid(columns: (1fr,) * 3, column-gutter: 0.35cm,
  ..l.pos().map(((nom, legende)) => block(width: 100%, breakable: false, {
    _numero.step()
    [#metadata(nom) <photo>]
    block(radius: 3pt, clip: true, below: 0.45em, image("images/photos/" + nom + ".jpg", width: 100%, height: 3.6cm, fit: "cover"))
    set text(size: 8.6pt); set par(leading: 0.5em)
    [#text(weight: "bold", fill: report-accent, context _numero.display()) #legende]
  })))))
#let source(c) = text(size: 8.5pt, fill: report-muted, c)

#show: report-theme.with(title: meta.title, author: meta.author, footer-label: [#meta.document-id · v#meta.version])
#show table: it => block(breakable: false, it)

// ---- Couverture : motif commun des notes, sur la couleur « fond » du justfile (just couverture) -----------------------------
#page(margin: 0pt, footer: none, background: image("images/couverture.svg", width: 100%, height: 100%))[
  #set text(fill: white)
  #place(top + left, dx: 1.7cm, dy: 1.6cm, image("../assets/logo/logo_calcdiag_blanc.svg", width: 4.8cm, alt: meta.organization))
  #place(bottom + left, dx: 1.7cm, dy: -5.1cm, block(width: 16cm, {
    set par(leading: 0.28em)
    text(size: 47pt, weight: "bold", hyphenate: false, meta.title)
  }))
  #place(bottom + left, dx: 1.7cm, dy: -3.9cm, text(size: 15pt, fill: rgb("#D9CDF2"), meta.subtitle))
  #place(bottom + left, dx: 1.7cm, dy: -1.6cm, text(size: 9.5pt)[#meta.author, #meta-date])
  #place(bottom + right, dx: -1.7cm, dy: -1.6cm, text(size: 9.5pt)[version #meta.version, #lower(meta.status)])
]

#counter(page).update(1)

#heading(numbering: none, outlined: false, bookmarked: true)[Le document en une page]

#repere([Objet], [Dire ce qui risque d'arriver à un ouvrage *si l'on ne fait rien*, avec quelle probabilité et avant quelle date. Puis s'en servir pour cent ou mille ouvrages.])

#repere([Six règles], [
  + *Un évènement à la fois.* On chiffre « la culée s'ouvre de 12 mm », pas « le pont est en mauvais état ».
  + *Un délai vaut une marge divisée par une vitesse.* Sans vitesse, on mesure d'abord.
  + *Trois délais, jamais un seul.*
  + *La gravité fixe le seuil d'action.* Elle ne multiplie pas la probabilité.
  + *Un capteur mesure aussi la température.* On la retire avant de conclure.
  + *Un pronostic se vérifie.* On compare, chaque année, ce qui était annoncé et ce qui est arrivé.
])

#repere([Quatre exemples], [Imaginaires, calculés de bout en bout. Le risque est celui d'un désordre important ou majeur dans l'année.])
#tableau((1.25fr, 2.1fr, 0.95fr, 0.95fr, 0.55fr), ([Ouvrage], [Ce qui commande], [Sans travaux], [Après travaux], [Page]), alignement: (left, left, right, right, right),
  [Immeuble ancien], [Un about de poutre caché dans le mur], pc(irp-ancien), pc(irp-ancien2), context counter(page).at(<c-ancien>).first(),
  [Bâtiment récent], [Un poteau rongé par le sel ; un balcon à étayer], pc(irp-recent), pc(irp-recent2), context counter(page).at(<c-recent>).first(),
  [Pont], [Une culée qui s'ouvre, une pile en crue], pc(irp-avant), pc(irp-apres), context counter(page).at(<c-pont>).first(),
  [Mur de soutènement], [L'eau, derrière des barbacanes bouchées], pc(irp-mur), pc(irp-mur2), context counter(page).at(<c-mur>).first(),
)

#repere([Capteurs], [Un programme apprend les jours ordinaires, puis signale les autres. Une *ellipse* suffit souvent ; la *forêt d'isolement* demande des indicateurs bien choisis. La consigne s'écrit avant l'alerte.])

#repere([Parc], [Sur mille ponts simulés, #pa.caches ponts bien cotés portent un risque qui n'est pas faible, et #pa.calmes ponts mal cotés un risque faible. La cote d'état seule ne les montre pas.])

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

#repere([Limites], [Note non relue par un ingénieur extérieur. Ouvrages, capteur et parc sont *imaginaires* : les résultats montrent comment calculer, pas ce que vaut un ouvrage réel. La sécurité immédiate des personnes ne se calcule pas : elle se traite le jour même.])

#pagebreak()
= Comprendre un pronostic

Un diagnostic dit ce qui est. Un pronostic dit ce qui peut arriver, et avant quand. Personne ne connaît l'avenir d'un ouvrage : on donne donc une *chance*, pas une certitude.

== Trois façons de céder

Tout le reste de la note découle de cette question : comment l'ouvrage peut-il céder ?

#tableau((1fr, 1.5fr, 1.7fr, 1.7fr), ([Façon], [Dans la vie courante], [Sur un ouvrage], [Ce qu'on calcule]), large: true,
  [Il s'use], [Un pneu. On mesure la gomme qui reste, on connaît l'usure par an.], [Acier qui rouille, bois qui pourrit, fissure qui s'ouvre], [Un délai : ce qui reste, divisé par ce qui part chaque année],
  [Il attend], [Un arbre malade. Il tient jusqu'au prochain grand vent.], [Pile dans une rivière, mur dont les terres se gorgent d'eau], [La fréquence de l'évènement qui suffit],
  [Il casse sans prévenir], [Une corde usée. Rien ne bouge, puis elle lâche.], [Câble, balcon, acier fissuré], [*Rien.* On protège, puis on vérifie],
)

#croquis("facons", [Trois façons de céder, avant et après.])

== Ce que veut dire « 10 % »

Imaginons cent ouvrages identiques au vôtre, dans le même état, laissés sans travaux. « 10 % à cinq ans » veut dire : dans cinq ans, une dizaine auront connu le désordre. On ne sait pas lesquels.

#block(above: 1.3em, below: 1.3em, breakable: false, grid(columns: (1fr,) * 4, column-gutter: 0.5cm, cent(2, [2 % : deux sur cent]), cent(10, [10 % : un sur dix]), cent(37, [37 % : plus d'un sur trois]), cent(50, [50 % : pile ou face])))

#repere([Deux erreurs], [« 10 %, donc il ne se passera rien » : si, une fois sur dix. « 50 %, donc il va céder » : une fois sur deux, non. Le pourcentage ne prédit pas ; il aide à *choisir par quoi commencer*.])

== Un premier calcul

Une bougie mesure 12 cm. Elle brûle de 2 cm par heure. Combien de temps reste-t-il ?

#calcul(
  ([Marge], [la cire qui reste], u(12, "cm", d: 0)),
  ([Vitesse], [la cire brûlée en une heure], u(2, "cm/h", d: 0)),
  ([Délai], $"marge" / "vitesse" = 12 / 2$, u(6, "heures", d: 0)),
)

#croquis("bougie", [La même bougie, deux vitesses. C'est la vitesse qui décide, et c'est elle qu'on connaît le moins.])

Pour un ouvrage, le calcul est le même. Deux choses changent. La fin n'est pas la ruine, mais une limite que l'on choisit avant : ici, disons, un centimètre de cire. Et la vitesse est mal connue : un courant d'air, et la bougie brûle deux fois plus vite. *C'est pourquoi on donne trois délais, et pas un.*

== Les mots

#tableau((0.95fr, 3.6fr), ([Mot], [Sens dans cette note]),
  [Désordre], [Un évènement précis, que l'on pourra constater : « l'appui passe sous 5 cm »],
  [Marge], [Ce qui reste avant la limite : des millimètres, des centimètres, une part d'acier],
  [Vitesse], [Ce que l'on perd de marge par an],
  [P10, P50, P90], [Les trois délais : une chance sur dix, une sur deux, neuf sur dix que le désordre soit arrivé avant],
  [Période de retour], [Une crue « de cinquante ans » a une chance sur cinquante, chaque année],
  [Seuil d'action], [La probabilité à partir de laquelle on ne veut plus attendre],
  [IRP], [Indice de risque prévisionnel : la chance qu'au moins un désordre important ou majeur arrive dans l'année],
)

= Ce que disent les méthodes existantes

Aucune n'est à jeter. Chacune répond à une question ; peu répondent à « quand ? ».

#tableau((1.05fr, 1.7fr, 1.55fr, 1.75fr), ([Méthode], [Ce qu'elle donne], [Ce qu'elle fait bien], [Ce qu'elle ne dit pas]), large: true,
  [IQOA @ref_iqoa], [Une classe d'état : 1, 2, 2E, 3 ou 3U. Mention S si la sécurité des usagers est en jeu.], [Même langage pour tous. Image du parc chaque année.], [Aucun délai chiffré. L'étendue du désordre et l'enjeu n'entrent pas dans la classe.],
  [VSC @ref_vsc], [Un indice d'état, de 1 (le pire) à 4, le plus faible de l'état mécanique et de l'usage. Croisé avec un indice stratégique.], [Des signes à chercher, type d'ouvrage par type d'ouvrage. Une action pour chaque niveau.], [Pas de probabilité.],
  [Indicateur de criticité, IMGC @ref_imgc], [Une moyenne de trois notes : robustesse, état, contexte. De 0,5 (très critique) à 1.], [Trie un parc avec ce que l'on a déjà. Compte l'âge et le type.], [Une moyenne peut cacher une note très basse. Pas de délai.],
  [Matrice gravité × probabilité], [Un produit de rangs, une couleur.], [Rapide, compris de tous.], [« Probable » n'y vaut aucun pourcentage. Deux risques très différents tombent dans la même case.],
  [IRP @ref_irp], [Une probabilité à 1, 5 et 10 ans, et une échéance par désordre.], [Se compare à ce qui arrive ensuite. Chiffre l'effet des travaux.], [Vaut ce que valent les délais estimés. Demande une vitesse.],
)
#source[IRP : indice de risque prévisionnel, proposé par l'auteur de cette note. Les autres méthodes sont publiques.]

#repere([Statut de l'IRP], [*Une proposition, pas encore appliquée ni validée.* Elle part de méthodes existantes et cherche à les améliorer. Ses seuils sont des choix de l'auteur. Tout est écrit, sources comprises, dans la note « Deux méthodes en projet » @ref_irp.], couleur: report-non)

#repere([Obligation], [Pour les ouvrages de l'État, l'instruction technique demande une cote au moins tous les trois ans @ref_itseoa (p. 17). Le pronostic s'ajoute à la cote. Il ne la remplace pas.])

#repere([Multiplier des rangs], [Un rang 4 n'est pas deux fois un rang 2. Quand les évènements graves sont aussi les plus rares, ce qui est courant, une matrice peut classer *moins bien que le hasard* : résultat de L. A. Cox (2008), repris et testé sur des données de santé par @ref_vatanpour.], couleur: report-non)

= Calculer, pour un ouvrage

#etapes(
  ([Nommer], [Écrire l'évènement redouté, avec un seuil mesurable : « la fissure atteint 12 mm ».]),
  ([Dire s'il bouge], [Actif, inactif, ou inconnu. « Inconnu » appelle une mesure, pas un zéro.]),
  ([Choisir le calcul], [L'évènement avance peu à peu, ou il attend un déclencheur : crue, choc, gel.]),
  ([Chiffrer], [Probabilité à 1, 5 et 10 ans.]),
  ([Dater], [Le premier terme où la probabilité atteint le seuil d'action.]),
  ([Réunir], [La probabilité qu'au moins un désordre grave survienne dans l'année : c'est l'IRP.]),
  ([Refaire après travaux], [Même calcul, ouvrage réparé. L'écart est ce que l'on achète.]),
)

== Ce qui avance peu à peu

#calcul(
  ([Délai], $t = "marge" / "vitesse"$, [en années]),
  ([Trois délais], [court, probable, long], [P10, P50, P90]),
  ([Probabilité], [10 % à P10, 50 % à P50, 90 % à P90, droites entre les points], [lue à 1, 5, 10 ans]),
  ([Pour $m$ éléments], $1 - (1 - p)^m$, [au moins un]),
)

#repere([En clair], [P10 : une chance sur dix que ce soit encore plus tôt. P50 : une chance sur deux. P90 : neuf chances sur dix que ce soit arrivé.])

== Le doute raccourcit le délai court

La vitesse vient parfois d'une mesure, parfois d'une impression. On le dit par une note, et la note écarte les trois délais.

#tableau((0.5fr, 2.5fr, 1.3fr, 1.4fr, 0.8fr, 0.8fr), ([Note], [D'où vient la vitesse], [Écart], [Délais si le probable est 6 ans], [À 1 an], [À 5 ans]), alignement: (left, left, left, left, right, right), large: true,
  ..(("A", [Mesurée en continu, un an au moins, température retirée]), ("B", [Deux mesures datées, même méthode, même saison]), ("C", [Avis de l'ingénieur, comparaison avec d'autres ouvrages])).map(((k, t)) => { let d = trois(6, k); (k, t, [÷ et × #n(fd.at(k), d: if calc.fract(fd.at(k)) == 0 { 0 } else { 1 })], [#d.map(v => n(v, d: 0)).join(" / ") ans], pc(proba(d, 1)), pc(proba(d, 5), d: 0)) }).flatten(),
)
#source[Écarts proposés par l'auteur, à corriger avec l'expérience (chapitre 13). Quand la mesure donne elle-même une fourchette, on prend la sienne.]

#repere([À lire], [Moins on en sait, plus le risque *de cette année* monte, à délai probable égal. Une mesure ne répare rien, mais elle peut enlever une urgence, ou en montrer une.])

== Ce qui attend un déclencheur

#calcul(
  ([Chaque année], $c / T$, [même risque tous les ans]),
  ([En $h$ années], $1 - (1 - c / T)^h$, [au moins une fois]),
)

$T$ est la période de retour de l'évènement qui suffit, en années. $c$ est la part des fois où il provoque vraiment le désordre ; 1 par défaut.

#repere([Piège], [Une crue « de cinquante ans » n'attend pas cinquante ans. Elle a une chance sur cinquante chaque année, y compris l'année qui suit la précédente.])

#courbe("probabilite", [Les deux désordres du pont du chapitre 8. Le premier part de presque rien et s'accélère ; le second monte d'un pas régulier.], larg: 13.4cm)

== Le seuil d'action

#tableau((1fr, 2.6fr, 1fr), ([Conséquence], [Pour l'ouvrage], [On agit dès]), alignement: (left, left, right),
  [Majeure], [Ruine, même partielle ; reconstruction], pc(s.majeure, d: 0),
  [Importante], [Usage limité, réparation lourde], pc(s.importante, d: 0),
  [Modérée], [Réparation locale, usage inchangé], pc(s.moderee, d: 0),
)
#source[Seuils de la méthode @ref_irp. Ils disent quel risque on accepte : *le maître d'ouvrage les fixe*, l'ingénieur les propose.]

#repere([Échéance], [Seuil atteint à 1 an : court terme. À 5 ans : moyen terme. À 10 ans : long terme. Jamais : on surveille.])

== L'IRP

#calcul(
  ([IRP], $1 - (1 - p_1) (1 - p_2) (1 - p_3) dots.c$, [à 1 an]),
)

On y met les désordres de conséquence importante ou majeure. Un scénario examiné et jugé inactif garde #pc(e.fond) par an : rien n'est jamais nul.

#tableau((1fr, 1fr, 3fr), ([IRP], [Niveau], [Réponse]),
  [moins de 2 %], [Faible], [Visites habituelles],
  [2 à 10 %], [Modéré], [Visite dans l'année, travaux à programmer],
  [10 à 25 %], [Élevé], [Étude sans attendre, usage à limiter si besoin],
  [plus de 25 %], [Critique], [Mise en sécurité],
)
#source[Bornes de la méthode @ref_irp ; la colonne « Réponse » en est un résumé.]

#repere([Limite], [Le calcul suppose les désordres indépendants. Si une même eau en nourrit deux, l'IRP est un peu trop haut : l'erreur va du côté prudent. Et un grand ouvrage, qui a plus de scénarios, a un IRP plus fort.])

= Mesurer la vitesse : le capteur de fissure

La vitesse est le chiffre qui manque le plus. Un capteur la donne, à condition de savoir ce qu'il mesure.

== Ce qu'il voit

#tableau((1.25fr, 2.1fr, 1.3fr), ([Mouvement], [D'où il vient], [Dans l'exemple]),
  [Respiration du jour], [Le mur chauffe le jour, refroidit la nuit], [#n(cap.journalier) mm par jour],
  [Respiration de l'année], [Été, hiver ; sols argileux secs ou mouillés], [#n(cap.saison) mm par an],
  [Dérive], [Le désordre lui-même. Elle ne revient jamais en arrière.], [#n(cap.vitesse) mm par an],
  [Saut], [Crue, fuite, choc, travaux], [Voir « Alerter »],
)
#source[Capteur simulé, une mesure par heure pendant deux ans ; vraie dérive : #n(e.capteur.vitesse_mm_an, d: 1) mm par an. Un mur de 3 m se dilate d'environ 0,03 mm par degré ($10^(-5) times 3 "m"$).]

== Retirer la température

On cherche, par les moindres carrés, les trois nombres qui reproduisent le mieux les mesures :

#calcul(
  ([Ouverture], $w = w_0 + v t + b theta$, [$theta$ : température]),
  ([Part thermique], [$b = #n(cap.thermique, d: 3)$ mm par degré : la fissure se ferme quand il fait chaud], [retirée]),
  ([Dérive], [$v$, de #n(cap.lente) à #n(cap.rapide) (huit chances sur dix)], u(cap.vitesse, "mm/an")),
)

#courbe("capteur", [Deux ans de mesures simulées. En haut, on croit voir la fissure s'arrêter de janvier à juillet. En bas, elle avance sans pause.], large: true)

#repere([Le tableur suffit], [La fonction DROITEREG d'Excel fait ce calcul, avec deux colonnes : le temps et la température.])

== Combien de temps ?

#tableau((1.2fr, 1fr, 1fr), ([Durée de mesure], [Mesure brute], [Température retirée]), alignement: (left, right, right),
  ..r.duree.map(l => ([#l.mois mois], [± #n(l.brut) mm/an], [± #n(l.corrige) mm/an])).flatten(),
)
#source[Erreur sur la vitesse, non dépassée neuf fois sur dix. 300 capteurs simulés, tous à #n(e.capteur.vitesse_mm_an, d: 1) mm par an.]

#decide[Pas de vitesse avant six mois, et une vitesse sûre après un an. À trois mois, l'erreur sur la mesure brute dépasse la vitesse cherchée.]

Sans correction, les trois mois de printemps de la figure donneraient #n(cap.brut_printemps) mm par an, au lieu de #n(e.capteur.vitesse_mm_an, d: 1).

== Alerter

La troisième année, une crue ouvre la fissure de #n(e.capteur.evenement.saut_mm, d: 1) mm en #e.capteur.evenement.duree_jours jours. Deux règles, sur les mêmes mesures :

#tableau((2.4fr, 1fr, 1.5fr), ([Règle d'alerte], [Fausses alertes], [La crue]), alignement: (left, right, left),
  [Mesure brute : plus de #n(e.capteur.seuil_brut_24h, d: 1) mm en 24 heures], [#r.alertes.brut_faux jours], [Vue, mais noyée dans les fausses],
  [Mesure corrigée : plus de #n(e.capteur.seuil_corrige_7j, d: 1) mm en 7 jours, hors tendance], [#r.alertes.corrige_faux], [Vue #if r.alertes.corrige_retard == 1 [le lendemain] else [en #r.alertes.corrige_retard jours]],
)

#courbe("alertes", [Troisième année. Points rouges : alertes. Trait pointillé : seuil. La correction a été réglée sur les deux premières années seulement.], large: true)

#repere([Une alerte], [Elle dit « allez voir », pas « danger ». On contrôle d'abord le capteur, puis on se déplace. Une alerte sans personne pour la lire ne protège de rien.])

== Ralentit-elle ?

La vitesse change. On compare celle des six derniers mois à la précédente, *température retirée*.

#tableau((1fr, 2fr, 2.2fr), ([La fissure], [Lecture], [Pronostic]),
  [Ralentit], [Le sol se tasse et se stabilise, ou la cause a disparu], [Garder l'ancienne vitesse encore un an, par prudence],
  [Avance d'un pas régulier], [La cause est toujours là], [Marge ÷ vitesse],
  [Accélère], [La rupture peut approcher], [Le calcul ne s'applique plus : *mettre en sécurité*, puis suivre l'inverse de la vitesse],
)

#repere([L'inverse de la vitesse], [Avant certaines ruptures, $1 "/" v$ descend presque en ligne droite vers zéro. On prolonge la droite. Exemple : 2 mm par jour, puis 4 mm par jour dix jours après. $1 "/" v$ passe de 0,50 à 0,25 ; il atteindrait zéro *dix jours plus tard*. Méthode née pour les glissements de terrain ; elle a aussi été testée, après coup, sur l'effondrement d'un mur d'enceinte ancien. Elle ne vaut que pour un mouvement qui accélère, sur des mesures lissées, et pas pour une rupture brusque @ref_carla.])

= Plusieurs capteurs, beaucoup de mesures <c-reseau>

Dix capteurs, une mesure par heure, trois ans : #n(rc.cas.mesures, d: 0) nombres. Personne ne les lira. Un programme peut le faire, s'il sait à quoi ressemble un jour ordinaire. Ce chapitre suit un pont imaginaire : #K capteurs sur la structure, plus la température et le niveau de l'eau.

#etapes(
  ([Trier], [Écarter ce qui n'est pas une mesure : choc, parasite, capteur figé.]),
  ([Corriger], [Retirer la température et l'eau, comme au chapitre 4.]),
  ([Apprendre], [Un an pour connaître les jours ordinaires.]),
  ([Régler], [Six mois pour fixer le seuil, sur des jours que le programme n'a pas appris.]),
  ([Surveiller], [Noter chaque jour. Une alerte ouvre une consigne déjà écrite.]),
)

#croquis("capteurs", [Le pont suivi dans ce chapitre. L'enfoncement est très grossi : en vrai, un dixième de millimètre.])

== Retirer le bruit

#tableau((1.35fr, 2.1fr, 2.3fr), ([Ce qui trompe], [À quoi on le reconnaît], [Le remède]),
  [Choc, parasite], [Un point seul, très loin de ses voisins], [Le remplacer par la valeur du milieu sur cinq heures (médiane)],
  [Tremblement de la mesure], [Un peu plus, un peu moins, sans suite], [La moyenne du jour],
  [Capteur figé], [*Plus aucun* tremblement], [L'écarter, et envoyer quelqu'un. Un seuil ne le voit jamais.],
  [Silence], [Rien ne parvient plus], [Une alerte à part : *le silence n'est pas le calme*],
  [Saison, crue], [Tout revient au même point], [La correction par la température et l'eau],
  [Même saut partout], [Tous les ouvrages le même jour], [Chercher le logiciel ou la météo, pas la structure],
)

#courbe("chaine", [Cinq des huit capteurs, dans la même unité. En gris, leur *fuseau* : du plus bas au plus haut. Trait épais : leur moyenne. Le programme a écarté #rc.cas.impulsions des #rc.cas.impulsions_vraies parasites ajoutés aux capteurs. La crue se perd dans la saison, puis saute aux yeux une fois la saison retirée.], large: true)

#repere([L'écart type, σ], [Une fissure se mesure en millimètres, une inclinaison en millimètres par mètre. On compte donc tout en σ : l'ampleur habituelle des jours ordinaires. À 1 σ, rien de spécial. À 4 σ, presque jamais vu. Cette unité commune permet de *tracer cinq capteurs ensemble*.])

#repere([Lire un fuseau], [Large, mais plat : les capteurs bougent chacun de leur côté, c'est du bruit. *La moyenne monte* : plusieurs racontent la même chose, l'ouvrage a bougé. Une seule courbe s'écarte et la moyenne reste plate : regarder d'abord ce capteur.])

== Cinq façons de repérer l'inhabituel

#tableau((1.25fr, 2.6fr, 2.2fr), ([Méthode], [L'idée], [Son point faible]), large: true,
  [Un seuil par capteur], [Chaque capteur a sa limite], [Ne voit pas quatre petits écarts en même temps],
  [Somme cumulée], [Les petits écarts du même côté s'additionnent, jour après jour], [Lente pour un saut],
  [Ellipse], [Les jours ordinaires forment un nuage. On mesure la distance à ce nuage, *tous capteurs ensemble*. Nom savant : distance de Mahalanobis.], [Croit qu'il n'y a qu'un nuage],
  [Forêt d'isolement], [Un jour rare est facile à séparer des autres], [Se perd quand on lui donne trop de capteurs],
  [Réseau de neurones], [Il apprend à recopier les jours ordinaires. Ce qu'il recopie mal est inhabituel. Nom savant : auto-encodeur.], [Difficile à expliquer ; demande beaucoup de données],
)

#repere([Le point commun], [Aucune n'a besoin d'exemples de ruine. Elles apprennent *l'ordinaire*, puis signalent le reste. C'est la seule voie possible : les ruines sont rares, heureusement.])

== La forêt d'isolement

On coupe le nuage au hasard : un capteur tiré au sort, une valeur tirée au sort. On garde le côté du jour étudié, et l'on recommence jusqu'à ce qu'il soit seul. Un jour rare est seul très vite. Un arbre est une suite de coupes ; une forêt en fait la moyenne sur #re-c.arbres arbres @ref_liu.

#courbe("foret_principe", [Le point rouge est isolé en #n(rc.cas.coupes.at(0), d: 0) coupes en moyenne à gauche, en #n(rc.cas.coupes.at(1), d: 0) à droite. Nuage inventé, deux capteurs.], large: true)

#repere([Du deep learning ?], [Non. La forêt d'isolement est de l'*apprentissage automatique*, mais sans neurones : que des coupes au hasard. Le _deep learning_, ou apprentissage profond, empile des couches de neurones. L'auto-encodeur en est un exemple ; le nôtre est tout petit, avec trois couches.])

== Qui voit quoi ?

Même pont, #re-c.ouvrages_simules tirages, quatre évènements ajoutés après l'apprentissage. En gros, la part des évènements vus ; à côté, le délai médian.

#let vu(x) = [#text(weight: if x.vus >= 0.9 { "bold" } else { "regular" }, fill: if x.vus < 0.5 { report-non } else { report-ink }, pc(x.vus, d: 0)) #if x.delai != none and x.vus >= 0.1 [#text(size: 7.8pt, fill: report-muted)[#n(x.delai, d: 0) j]]]
#tableau((1.75fr, 1fr, 1fr, 1.15fr, 1fr, 1fr), ([Méthode], [Fausses alertes par an], [Saut d'un capteur], [Petits écarts, quatre capteurs], [Lien rompu], [Dérive lente]), alignement: (left, right, right, right, right, right), large: true,
  ..rc.methodes.map(m => (m.nom, n(m.faux, d: 1), vu(m.saut), vu(m.ensemble), vu(m.lien), vu(m.derive))).flatten(),
)
#source[Saut : #n(ev.saut.sigma, d: 1) σ. Petits écarts : #n(ev.ensemble.sigma, d: 0) σ chacun. Lien rompu : un capteur garde la même ampleur, mais bouge à l'inverse des autres. Dérive : #ev.derive.sigma_an σ par an, cherchée pendant un an ; #re-c.fenetre_jours jours pour les autres. Une alerte demande #re-c.persistance_jours jours de suite au-dessus du seuil. Gras : 90 % et plus. Rouge : moins de la moitié.]

#repere([Ce qu'on voit], [
  - *L'ellipse suffit souvent.* C'est la plus simple des méthodes d'ensemble, et le petit réseau de neurones ne fait pas mieux ici.
  - *La forêt ne marche pas toute seule.* Nourrie des #K capteurs, elle voit #pc(met(2).saut.vus, d: 0) des sauts. Nourrie de trois indicateurs choisis, #pc(met(3).saut.vus, d: 0). Ce ne sont pas les données qui manquaient, c'est la question.
  - *La dérive lente reste lente* : trois à six mois avant l'alerte. La somme cumulée est la plus rapide.
])

#repere([Trois indicateurs], [Le pire écart d'un capteur, la distance à l'ellipse, et la plus forte variation en sept jours. L'ingénieur les choisit : c'est là qu'il met sa connaissance de l'ouvrage.])

== Quand la forêt devient utile

Certains ouvrages ont *deux* comportements normaux. Un joint ouvert l'hiver, fermé l'été : deux nuages. S'il se bloque à mi-course, il tombe entre les deux. Chaque valeur, seule, est banale.

#tableau((2.6fr, 1.2fr, 1.2fr), ([Le joint se bloque à mi-course], [Vu], [Fausses alertes par an]), alignement: (left, right, right),
  ..("Un seuil par capteur", "Ellipse", "Forêt d'isolement", "Forêt, les deux capteurs du joint", "Réseau de neurones").map(m => { let x = rc.regimes.at(m); (if m == "Forêt d'isolement" [Forêt, les #K capteurs] else [#m], if x.vus >= 0.5 { strong(pc(x.vus, d: 0)) } else { pc(x.vus, d: 0) }, n(x.faux, d: 1)) }).flatten(),
)

L'ellipse place son centre entre les deux nuages : le joint bloqué lui paraît *parfaitement normal*. La forêt et le réseau de neurones le voient.

#repere([Fouiller des archives], [Autre usage : trois ans de mesures, personne ne sait ce qui s'y cache, aucune période calme pour apprendre. On demande à chaque méthode les #re-c.archives.liste jours les plus étranges. Un évènement de #re-c.archives.jours jours y figure dans #pc(rc.archives.at("Forêt d'isolement"), d: 0) des cas avec la forêt, #pc(rc.archives.at("Ellipse"), d: 0) avec l'ellipse. *Dix jours à relire au lieu de mille.*])

#repere([Avec dix capteurs ou mille], [Une dizaine : seuils, somme cumulée, ellipse. Des centaines, ou des images : le réseau de neurones prend l'avantage, avec les données et la personne qu'il lui faut. *Commencer simple, et ne compliquer que si l'on mesure un gain.*])

== Apprendre assez longtemps

#tableau((1.6fr, 1fr), ([Durée d'apprentissage], [Fausses alertes, l'année suivante]), alignement: (left, right),
  ..rc.durees.map(l => ([#l.mois mois], n(l.faux, d: 1))).flatten(),
  [12 mois, *puis 6 mois de réglage du seuil*], strong(n(met(1).faux, d: 1)),
)
#source[Ellipse. Sans réglage à part, le seuil est fixé sur les jours mêmes qui ont servi à apprendre : il est trop bas.]

Avant un an, le programme n'a pas vu toutes les saisons : l'hiver qui vient lui paraît étrange. L'instruction de l'État dit la même chose. Elle demande un an au moins pour corriger les saisons, et une « période d'apprentissage » pour valider les seuils provisoires @ref_itseoa_3 (p. 17 et 22).

#repere([Pendant ce temps], [L'ouvrage n'attend pas. Le premier jour, on pose des seuils provisoires, larges, tirés du calcul. On garde les visites. *Un ouvrage dont on craint la ruine ne s'observe pas un an : on le protège.*])

== Régler le seuil

+ Noter chaque jour des six mois de réglage.
+ Placer le seuil au-dessus de presque toutes ces notes. Ici, #n(100 * re-c.quantile, d: 1) %.
+ Exiger #re-c.persistance_jours jours de suite : un jour bizarre ne réveille personne.
+ Compter les fausses alertes. Moins d'une par an : on s'en occupe encore. Une par semaine : plus personne ne regarde.

#repere([Le seuil qui s'habitue], [Certains logiciels recalent leur seuil sur les derniers mois. Une dérive lente devient alors la nouvelle normale. Dans nos essais, un seuil recalé sur 90 jours voit #pc(rc.adapte, d: 0) des dérives, un seuil fixe #pc(met(0).derive.vus, d: 0). *On réapprend après des travaux, sur décision écrite, jamais tout seul.*], couleur: report-non)

#repere([Ne pas apprendre un désordre], [Si l'ouvrage bouge déjà pendant l'apprentissage, le programme le trouvera normal. On cherche d'abord une dérive dans la période apprise.])

== Deux seuils, deux questions

#tableau((1.1fr, 2.2fr, 2.2fr), ([], [Seuil appris], [Seuil de danger]),
  [Question], [Est-ce inhabituel ?], [Est-ce dangereux ?],
  [D'où il vient], [Des mesures passées], [Du calcul de la structure, par l'ingénieur],
  [Unité], [σ], [mm, mm/m],
  [Il change ?], [Après des travaux], [Seulement si le calcul est refait],
  [Il déclenche], [Une vérification], [Une mise en sécurité],
)

Le premier alerte tôt, pour des écarts minuscules. Le second protège. *L'un ne remplace jamais l'autre.*

== Écrire la conduite à tenir avant

Pour un ouvrage sous haute surveillance, l'instruction demande des consignes « écrites établies à l'avance », connues de tous, avec le rôle de chacun @ref_itseoa_3 (p. 23). Le principe vaut pour tout ouvrage équipé.

#tableau((1.05fr, 1.75fr, 2.4fr, 1.25fr), ([Niveau], [Ce qui le déclenche], [Ce qu'on fait], [Qui, quand]), large: true,
  [Suivre], [Rien ne dépasse], [Relire une fois par mois ; vérifier que tous les capteurs parlent], [Technicien],
  [#text(fill: rgb("#5B6B79"))[Réparer la mesure]], [Capteur figé, muet, ou seul à bouger], [Mesurer à la main, remplacer], [Technicien, une semaine],
  [#text(fill: rgb("#8A5A00"))[Vérifier]], [Seuil appris dépassé #re-c.persistance_jours jours], [Météo, crue, travaux, autres capteurs : chercher une cause banale], [Technicien, 2 jours],
  [#text(fill: rgb("#8A5A00"))[Aller voir]], [Plusieurs capteurs d'accord, ou dérive confirmée], [Visite ciblée, mesure de contrôle, pronostic refait], [Ingénieur, 48 heures],
  [#text(fill: report-non)[Protéger]], [Seuil de danger atteint, ou mouvement qui *accélère*], [Limiter ou fermer, prévenir, étayer. On discute après.], [Astreinte, tout de suite],
)
#source[Niveaux et délais proposés par l'auteur, à fixer pour chaque ouvrage selon la vitesse possible de la rupture.]

#repere([La fiche d'une consigne], [Le seuil et son unité. Le nom de celui qui reçoit, et de son remplaçant. Le délai. Le geste. Qui peut lever l'alerte. *Un essai par an*, avec une fausse alerte.])

#repere([Dans le doute], [Si l'on ne peut pas conclure dans le délai prévu, on applique la mesure de l'hypothèse la plus défavorable @ref_itseoa_3 (p. 23).])

#repere([La rupture sans prévenir], [Câble, acier fragile, fonte : rien ne bouge avant. La surveillance par capteurs y est « généralement inopérante » @ref_itseoa_3 (p. 21). On protège d'abord.], couleur: report-non)

== Le pont aux dix capteurs

#courbe("notes_reseau", [La note de chaque jour. Pointillé : seuil réglé pendant la zone ocre. Points rouges : alertes. Tirage choisi pour être lisible ; les résultats moyens sont dans le tableau « Qui voit quoi ? ».], large: true)

#etapes(
  ([Jour #fg.jour], [Le capteur #fg.capteur se fige. Le tremblement disparaît : il est écarté dès le premier jour, remplacé #fg.jours jours après. Niveau : réparer la mesure.]),
  ([Jour #re-c.cas.crue.jour], [Une crue. La pile s'enfonce un peu, s'incline, et deux fissures s'ouvrent.]),
  ([Jour #(re-c.cas.crue.jour + rc.cas.retard.Ellipse - 1)], [L'ellipse alerte. Aucun capteur n'est encore hors de son propre seuil ; le premier le sera #(rc.cas.retard.at("Un seuil par capteur") - rc.cas.retard.Ellipse) jours plus tard.]),
  ([Jour #rc.cas.jour], [Quatre capteurs bougent ensemble, dont trois sur la pile. Niveau : *aller voir*, et sonder le lit.]),
)

#repere([Alerte, pas danger], [Ce jour-là, le capteur le plus avancé est à #pc(calc.max(..rc.cas.part_danger), d: 0) de son seuil de danger. *On a le temps d'aller voir, et c'est tout l'intérêt.*])

#repere([Une alerte s'explique], [« Note de 8 » ne dit rien à un maire. « La pile s'est enfoncée de #n(rc.cas.saut.at(6), d: 1) mm depuis la crue, et trois autres capteurs le confirment », si. Le programme donne toujours les capteurs qui ont fait monter la note.])

#repere([Limites], [Mesures simulées, avec un bruit plus sage que le vrai. Un ouvrage réel a des trous, des capteurs remplacés, des travaux. Les pourcentages classent les méthodes sur ce cas ; *ils ne se transposent pas*.], couleur: report-non)

= Exemple : un immeuble ancien <c-ancien>

Un immeuble de ville, vers 1880. Murs en moellons de #fa.epaisseur_cm cm, planchers sur poutres de chêne. Une salle de bains a fui pendant des années contre la façade.

#planche(
  ("bois_cubes", [*Bois qui se casse en cubes* : une pourriture. Il ne porte plus.]),
  ("mur_baie", [*Fissure à côté d'une fenêtre* : le mur bouge, ou a bougé.]),
  ("pierre_balustre", [*Pierre ouverte en hauteur*, au-dessus du passage.]),
)

== Ce qu'on sait

#tableau((1.1fr, 2.2fr, 0.5fr, 2.1fr), ([Désordre], [Mesures], [Note], [Limite, et pourquoi]), large: true,
  [Corniche], [#an.corniche.nombre pierres bougent à la main], [C], [La chute. Une pierre qui bouge ne tient plus que par frottement : #n(an.corniche.delais.at(0), d: 1) / #an.corniche.delais.at(1) / #an.corniche.delais.at(2) ans @ref_irp],
  [About de la poutre], [Bois sain sur l'appui, à la tarière : #an.poutre.sain_2022_cm cm en 2022, #an.poutre.sain_2026_cm cm en 2026], [B], [#an.poutre.minimum_cm cm. Hypothèse : en dessous, le bois s'écrase ou la poutre glisse. À calculer avec la vraie charge],
  [Façade qui penche], [Tête du mur en avant de #fa.aplomb_1998_mm mm en 1998, #fa.aplomb_2026_mm mm en 2026], [B], [#n(aplomb-max, d: 0) mm : au-delà, le pied du mur commence à s'ouvrir du côté intérieur],
)
#source[Mesures imaginaires. Sur un vrai chantier : même outil, même point, même saison.]

#croquis("poutre", [L'appui de la poutre, vu en coupe.])

#croquis("facade", [La façade, vue en coupe. Penchement et épaisseur du mur sont à la même échelle ; la hauteur est raccourcie.])

== Le calcul

#calcul(
  ([Poutre, vitesse], [(#an.poutre.sain_2022_cm − #an.poutre.sain_2026_cm) ÷ 4 ans], u(v-poutre, "cm/an", d: 1)),
  ([Poutre, délai], [(#an.poutre.sain_2026_cm − #an.poutre.minimum_cm) ÷ #n(v-poutre, d: 1)], u(d-poutre.at(1), "ans", d: 0)),
  ([Trois délais], [note B : ÷ 2 et × 2], [#d-poutre.map(v => n(v, d: 0)).join(" / ") ans]),
  ([Façade, limite], [épaisseur utile ÷ 3 : (#fa.epaisseur_cm − 2 × #fa.joints_vides_cm) ÷ 3], u(aplomb-max, "mm", d: 0)),
  ([Façade, vitesse], [(#fa.aplomb_2026_mm − #fa.aplomb_1998_mm) ÷ 28 ans], u(v-facade, "mm/an", d: 1)),
  ([Façade, délai], [(#n(aplomb-max, d: 0) − #fa.aplomb_2026_mm) ÷ #n(v-facade, d: 1)], u(d-facade.at(1), "ans", d: 0)),
)

#repere([D'où vient « ÷ 3 » ?], [Un mur penché de $d$ en tête a son poids décalé de $d "/" 2$ au pied. Tant que ce décalage reste sous le sixième de l'épaisseur, toute la base est serrée. Donc $d$ ne doit pas dépasser le tiers. Les joints vides ne portent pas : on les retire. Calcul simplifié : poids du mur seul, sans la poussée des planchers ni le vent.])

== Le pronostic

#pronostic(cas-ancien)
#donnees((pc(irp-ancien), [IRP, #irp-nom(irp-ancien)]), (pc(irp-ancien2), [après réparation de la poutre, #irp-nom(irp-ancien2)]))
#source[IRP : poutre, façade, et #pc(e.fond) pour les fondations, examinées sans signe. Poutre réparée : #an.apres.poutre.map(str).join(" / ") ans, hypothèse. Le gain de la façade remise d'aplomb n'est pas compté : le risque après travaux sera plus faible encore.]

#tableau((0.9fr, 3.4fr, 2.1fr), ([Terme], [Préconisation], [Pourquoi]), large: true,
  [Très court], [Barrer le trottoir sous la corniche. Arrêter la fuite.], [Des gens passent. L'eau est la cause],
  [Court], [Resceller ou déposer les deux pierres.], [#pc((cas-ancien.at(0).p)(1), d: 0) à 1 an, seuil #pc(s.moderee, d: 0)],
  [Moyen], [Étayer les planchers, couper le bois pourri, refaire l'appui. Sonder les poutres voisines.], [#pc((cas-ancien.at(1).p)(5), d: 0) à 5 ans, seuil #pc(s.importante, d: 0)],
  [Moyen, même chantier], [*Remettre la façade d'aplomb* : la redresser par des tirants de façade à façade, ou la reconstruire. D'ici là, mesurer l'aplomb tous les six mois.], [Les planchers sont déjà étayés : un seul chantier suffit],
)

#repere([Ce qui trompe], [La façade penchée inquiète tout le monde ; elle avance d'un demi-millimètre par an. La poutre, cachée par un plafond, passe avant elle. Attention : *cette poutre retient aussi la façade.* Si son appui cède, la vitesse de la façade ne vaut plus rien. On refait alors le calcul.])

#repere([Le calcul ne décide pas seul], [La façade n'a que #pc((cas-ancien.at(2).p)(10)) de risque à 10 ans, sous le seuil. *On la remet d'aplomb quand même* : on ne laisse pas un mur penché au-dessus de la rue. Le pronostic dit seulement qu'on a le temps de préparer ce chantier.])

#tableau((1fr, 2.4fr, 2.4fr), ([Solution], [Quand la choisir], [Ce qu'il faut vérifier]), large: true,
  [1. Redresser], [Le mur est sain : pierres liées, mortier qui tient, parements solidaires], [La façade arrière peut supporter la traction. La façade avant est libre de bouger : murs de refend et planchers désolidarisés, étayés. Les plaques ne poinçonnent pas le mur],
  [2. Reconstruire], [Le mur est décousu : joints vides en profondeur, ventre, parements séparés. Il ne se redresserait pas d'un bloc], [Les planchers tiennent sur leurs étais. La fondation est bonne pour le mur neuf],
)
#source[Ici, les joints sont vides sur #fa.joints_vides_cm cm de chaque côté : un sondage dans l'épaisseur décide. Les tirants se serrent par étapes, en mesurant l'aplomb à chacune. L'effort et les ancrages se calculent.]

#repere([À dire au propriétaire], [« Deux pierres peuvent tomber cet hiver : on barre le trottoir aujourd'hui. La poutre sous la salle de bains a plus d'une chance sur trois de perdre son appui avant #(2026 + 5) : prévoyez les travaux d'ici là. La façade penche lentement, mais elle ne se redressera pas seule : dans le même chantier, on la tire d'aplomb avec des tirants, ou on la reconstruit si le mur est trop abîmé. »])

#pagebreak(weak: true)
= Exemple : un bâtiment récent <c-recent>

Des logements de #re.annee, en béton armé, avec balcons et parking en sous-sol. En hiver, les voitures y apportent le sel de la route.

#planche(
  ("beton_eclat", [*Éclat de béton*, acier rouillé au fond.]),
  ("beton_barre", [*Barre à nu* : l'enrobage a disparu.]),
  ("beton_aciers", [*Aciers trop près du bord*, qui font sauter le béton.]),
)
#source[Photos prises sur des ponts : le béton s'y abîme de la même façon.]

== D'abord le balcon, sans pourcentage

Les aciers d'un balcon sont en *haut* de la dalle, là où elle s'étire. Sur le chantier, on marche dessus et ils descendent. Rien ne se voit de dessous. L'Agence qualité construction relève une dizaine de chutes de balcons par an, dit le guide de Socotec @ref_socotec.

#calcul(
  ([Ce que la charge demande], [portée #n(ba.portee, d: 1) m, dalle de #ba.epaisseur_cm cm, #n(ba.q, d: 1) kN/m² de personnes], u(ba-M, "kN·m/m", d: 1)),
  ([Aciers], [Ø #ba.barre_mm tous les #ba.espacement_cm cm, 400 MPa], u(ba-As, "cm²/m")),
  ([Ce que tient le plan], [aciers à #n(ba.axe_plan_cm, d: 1) cm du dessus], u(ba-R(ba.axe_plan_cm), "kN·m/m", d: 1)),
  ([Ce que tient le balcon réel], [aciers mesurés à #n(ba.axe_mesure_cm, d: 1) cm du dessus], u(ba-R(ba.axe_mesure_cm), "kN·m/m", d: 1)),
  ([Taux de travail], [demandé ÷ tenu : #n(ba-plan) sur le plan], [#taux(ba-reel) en vrai]),
)
#source[Chape #n(ba.chape, d: 1) kN/m², garde-corps #n(ba.garde_corps, d: 1) kN/m en bout ; poids × 1,35, personnes × 1,5, acier ÷ 1,15, bras de levier 0,9 $d$. 3,5 kN/m² : valeur courante pour un balcon, à confirmer dans l'annexe nationale. 400 MPa : acier Fe E 40, courant en #re.annee, à confirmer par un essai. Position des aciers : pachomètre et un sondage.]

#decide[On interdit les balcons et on les étaie. Un balcon casse d'un coup : aucune vitesse à mesurer, donc aucun pronostic à attendre.]

#croquis("balcon", [Le balcon, vu en coupe. Les épaisseurs sont grossies. Deux centimètres d'écart sur l'acier suffisent.])

== Ensuite la façade : le temps n'avance pas droit

L'air pénètre dans le béton et lui retire ce qui protège l'acier : c'est la *carbonatation*. On la mesure en pulvérisant un produit qui vire au rose sur le béton sain. Trois carottes donnent #ca.front_mm mm, de #ca.front_min_mm à #ca.front_max_mm. Les aciers courants sont à #ca.enrobage_mm mm.

#calcul(
  ([En ligne droite, faux], [(#ca.enrobage_mm − #ca.front_mm) ÷ (#ca.front_mm ÷ #age)], u((ca.enrobage_mm - ca.front_mm) / (ca.front_mm / age), "ans", d: 0)),
  ([Loi physique], $"front" = k sqrt("âge")$, [ralentit]),
  ([Âge où l'acier est atteint], $#age times (#ca.enrobage_mm "/" #ca.front_mm)^2$, u(age + reste(ca.front_mm), "ans", d: 0)),
  ([Délai probable], [#n(age + reste(ca.front_mm), d: 0) − #age], u(reste(ca.front_mm), "ans", d: 0)),
  ([Trois délais], [avec #ca.front_max_mm, #ca.front_mm et #ca.front_min_mm mm], [#d-carbo.map(v => n(v, d: 0)).join(" / ") ans]),
)

#croquis("carbonatation", [La peau de la façade, agrandie. L'air entre par la gauche.])

#courbe("carbonatation", [Le même point mesuré, deux façons de le prolonger. Bande : les trois carottes. La droite ferait refaire la façade bien trop tôt.])

#repere([Racine du temps], [Plus le front s'enfonce, plus l'air a de chemin à faire. Pour doubler la profondeur, il faut *quatre fois* plus de temps @ref_carbo. Et le front n'est pas la rouille : il dit seulement que l'acier n'est plus protégé. S'il reste au sec, il rouille peu.])

== Enfin le poteau du parking

#calcul(
  ([Limite], [10 % d'acier perdu : #po.diametre_mm × √0,90], u(d-limite, "mm")),
  ([Marge], [#n(po.mesure_mm, d: 1) mm mesurés − #n(d-limite)], u(po.mesure_mm - d-limite, "mm")),
  ([Vitesse], [#po.vitesse_rayon_um µm par an sur le rayon, donc × 2 sur le diamètre], u(v-poteau, "mm/an")),
  ([Trois délais], [note B : ÷ 2 et × 2], [#d-poteau.map(v => n(v, d: 1)).join(" / ") ans]),
)
#source[Limite : au-delà de 10 % de section perdue, il convient de renforcer @ref_afgc (p. 32 du fichier). Vitesse : supposée mesurée au corrosimètre deux hivers de suite, au milieu de la plage « modérée » du manuel @ref_irp, de 5 à 50 µm par an. Diamètre : au pied à coulisse, après brossage, sur la barre la plus rongée.]

#croquis("poteau", [Le pied du poteau, vu en coupe.])

== Le pronostic

#pronostic(cas-recent)
#donnees((pc(irp-recent), [IRP, #irp-nom(irp-recent), *balcons étayés*]), (pc(irp-recent2), [après réparation du poteau, #irp-nom(irp-recent2)]))
#source[Éclats : #re.eclats.nombre morceaux qui sonnent creux, délais estimés comme pour une pierre qui bouge, note C. IRP : poteau, et #pc(e.fond) pour chacun des deux scénarios examinés sans signe, fondations et planchers. Poteau réparé : #re.apres.poteau.map(str).join(" / ") ans, hypothèse.]

#tableau((0.9fr, 3.4fr, 2.1fr), ([Terme], [Préconisation], [Pourquoi]), large: true,
  [Très court], [Interdire et étayer les balcons. Faire tomber les éclats au marteau, sous protection.], [Rupture sans prévenir ; des gens passent],
  [Court], [Renforcer ou refaire les balcons. Réparer les éclats.], [Un étai n'est pas une réparation],
  [Moyen], [Poteau : enlever le béton chargé de sel, compléter les aciers, protéger le pied.], [#pc((cas-recent.at(1).p)(5), d: 0) à 5 ans, seuil #pc(s.importante, d: 0)],
  [Long], [Façade : reprendre la mesure dans dix ans ; peinture qui freine l'air au prochain ravalement.], [#pc((cas-recent.at(2).p)(10), d: 0) à 10 ans, sous le seuil],
)

#repere([À dire au syndic], [« Les balcons sont fermés dès aujourd'hui : le calcul montre qu'ils ne tiennent pas la charge qu'on leur demande. Le poteau du parking a une chance sur quatre de devoir être renforcé avant #(2026 + 5) : votez les travaux maintenant, ils coûteront moins cher. La façade peut attendre le prochain ravalement. »])

= Exemple : un pont en maçonnerie <c-pont>

Un pont routier en pierre d'avant 1900, une pile dans l'eau. Trois désordres, et deux scénarios examinés sans signe : la voûte et les murs de tête.

#planche(
  ("mac_vegetation", [*Végétation* : les racines ouvrent les joints, et cachent la voûte.]),
  ("mac_arche", [*Arches perdues* : il reste une pile et une voûte sur le Tarn.]),
  ("appui_fosse", [*Appui déchaussé* par le courant : la berge est partie.]),
)

== Les données

#tableau((1.15fr, 1.6fr, 2.6fr), ([Désordre], [Ce qu'on sait], [D'où vient le chiffre]), large: true,
  [Fissure de la culée], [#n(cap.ouverture_2ans, d: 1) mm aujourd'hui, #n(cap.vitesse) mm par an. Seuil : #f.seuil_mm mm.], [Capteur du chapitre 4. Le seuil est une hypothèse : au-delà, les pierres des deux bords ne s'emboîtent plus. L'ingénieur le fixe sur place.],
  [Crue qui déchausse la pile], [Semelle peu profonde. Une crue de #T ans creuserait jusqu'à sa base (de #pt.affouillement.retour_court à #pt.affouillement.retour_long ans).], [Étude hydraulique et relevé du lit, ici supposés],
  [Moellons descellés], [#nb pierres bougent à la main au-dessus de la rivière. Délais : #n(pt.moellons.delais.at(0), d: 1) / #pt.moellons.delais.at(1) / #pt.moellons.delais.at(2) ans.], [Estimation : quelques hivers @ref_irp],
)

#croquis("pont", [Le pont de côté. L'enfoncement de la pile est grossi.])

== Le délai de la fissure

#calcul(
  ([Marge], [#f.seuil_mm − #n(cap.ouverture_2ans)], u(marge, "mm")),
  ([Probable], [#n(marge) ÷ #n(cap.vitesse)], u(d-fis.at(1), "ans", d: 1)),
  ([Court], [#n(marge) ÷ (#n(cap.rapide) × #n(f.facteur_avenir, d: 1))], u(d-fis.at(0), "ans", d: 1)),
  ([Long], [#n(marge) ÷ (#n(cap.lente) ÷ #n(f.facteur_avenir, d: 1))], u(d-fis.at(2), "ans", d: 1)),
)

#repere([Pourquoi 1,5 ?], [Le capteur connaît bien le passé : à #n(100 * (cap.rapide - cap.vitesse) / cap.vitesse, d: 0) % près. Il ne sait rien de l'hiver prochain. Le facteur #n(f.facteur_avenir, d: 1) couvre l'avenir ; il est choisi, pas calculé. Sans capteur, on prendrait #sc.facteur : #delais-txt(d-sans) ans au lieu de #delais-txt(d-fis).])

== Probabilités et échéances

#tableau((1.75fr, 1.1fr, 0.7fr, 0.75fr, 0.75fr, 0.75fr, 0.9fr), ([Désordre], [Conséquence], [Seuil], [1 an], [5 ans], [10 ans], [Terme]), alignement: (left, left, right, right, right, right, right), large: true,
  ..cas.map(c => (c.nom, c.consequence, pc(c.seuil, d: 0), ..(1, 5, 10).map(h => { let v = (c.p)(h); if v >= c.seuil { text(weight: "bold", fill: report-non, pc(v)) } else { pc(v) } }), echeance(c))).flatten(),
)
#source[En rouge : seuil atteint. Crue, à un an : de #pc(crue(pt.affouillement.retour_long, 1), d: 0) à #pc(crue(pt.affouillement.retour_court, 1), d: 0) selon la période de retour ; à cinq ans : de #pc(crue(pt.affouillement.retour_long, 5), d: 0) à #pc(crue(pt.affouillement.retour_court, 5), d: 0).]

#calcul(
  ([Sans travaux], [$1 - (1 - #n(proba(d-fis, 1), d: 3)) (1 - #n(crue(T, 1), d: 3)) (1 - #n(e.fond, d: 3))^#pt.fond_scenarios$], pc(irp-avant)),
  ([Après travaux], [$1 - (1 - #n(proba(pt.apres.fissure, 1), d: 4)) (1 - #n(crue(pt.apres.retour, 1), d: 4)) (1 - #n(e.fond, d: 3))^#pt.fond_scenarios$], pc(irp-apres)),
)
#source[Les moellons, de conséquence modérée, ont leur échéance mais n'entrent pas dans l'IRP. Après travaux, hypothèses : fissure à #pt.apres.fissure.map(str).join(" / ") ans, enrochements portant la crue dangereuse à #pt.apres.retour ans.]

#tableau((0.9fr, 3.1fr, 2.2fr), ([Terme], [Préconisation], [Pourquoi à ce terme]), large: true,
  [Très court], [Purger ou caler les pierres qui bougent, si quelqu'un passe dessous.], [Les personnes d'abord, sans calcul],
  [Court], [Resceller les moellons. Étudier le sol de la culée. Relever le lit après chaque crue.], [Moellons : #pc(p-moellon(1), d: 0) à 1 an, seuil #pc(s.moderee, d: 0)],
  [Moyen], [Protéger la pile par des enrochements. Traiter la cause de la fissure, puis la refermer.], [Fissure : #pc(proba(d-fis, 5), d: 0) à 5 ans. Crue : #pc(crue(T, 5)), seuil #pc(s.majeure, d: 0)],
  [Long], [Garder le capteur. Refaire le calcul chaque année.], [La vitesse peut changer],
)

== Un an après

La crue du chapitre 4 est passée. La fissure est à #n(r.alertes.ouverture_3ans, d: 1) mm ; il reste #n(marge3, d: 1) mm de marge au lieu de #n(marge, d: 1).

#donnees((delais-txt(d-fis3), [délais de la fissure, ans]), (pc(proba(d-fis3, 1)), [à 1 an, au lieu de #pc(proba(d-fis, 1))]), (pc(proba(d-fis3, 5), d: 0), [à 5 ans, au lieu de #pc(proba(d-fis, 5), d: 0)]))

#decide[Les travaux de la culée passent avant ceux de la pile. Un pronostic porte une date : après un évènement, il se refait.]

#repere([À dire au maire], [« Des pierres bougent : on les rescelle cette année. La culée s'ouvre un peu plus chaque année : une chance sur deux qu'il faille la reprendre avant #(2026 + 5). Et une forte crue peut toucher la pile dès cet hiver : une chance sur cinquante, chaque année. »])

= Exemple : un mur de soutènement <c-mur>

Un mur en moellons de #n(mu.H, d: 0) m de haut, au bord d'une route. Il a #n(mu.tete, d: 1) m d'épaisseur en tête, #n(mu.base, d: 1) m à la base. Il tient les terres par son seul poids. Ses *barbacanes*, les trous qui laissent sortir l'eau, sont bouchées ; le pied du mur est humide.

== Ce que l'eau change

Une terre pleine d'eau pousse beaucoup plus. L'eau pousse elle-même, et soulève le mur par-dessous : il pèse moins sur le sol, donc il glisse plus facilement. On compare ce qui retient le mur à ce qui le pousse. En dessous de 1, il part.

#croquis("mur", [Le mur, vu en coupe. Les barbacanes sont les trous qui le traversent.])

#tableau((2fr, ..(1fr,) * r.mur.niveaux.len()), ([Eau derrière le mur], ..r.mur.niveaux.map(l => [#n(l.eau, d: 1) m])), alignement: (left,) + (right,) * r.mur.niveaux.len(), large: true,
  [Il bascule], ..r.mur.niveaux.map(l => if l.renversement < 1 { text(weight: "bold", fill: report-non, n(l.renversement)) } else { n(l.renversement) }),
  [Il glisse], ..r.mur.niveaux.map(l => if l.glissement < 1 { text(weight: "bold", fill: report-non, n(l.glissement)) } else { n(l.glissement) }),
)
#source[Mur #mu.gamma_mur kN/m³ ; terres #mu.gamma_terre kN/m³, #mu.gamma_sature sous l'eau ; frottement #mu.phi° dans les terres et sous la base ; véhicules #n(mu.q, d: 1) kN/m². Valeurs supposées, à remplacer par une étude de sol. Poussée de Rankine, sans coefficient de sécurité, terre devant le mur non comptée. Résultats retrouvés avec le calculateur de CalcDiag. Vérifier un mur selon les normes demande d'autres marges.]

#courbe("mur", [Le même mur, de sec à gorgé d'eau. Il glisse avant de basculer.])

#decide[Sec, le mur tient. Il part quand l'eau dépasse #n(r.mur.eau_critique, d: 2) m, le tiers de sa hauteur. Le désordre redouté n'est donc pas « le mur est vieux », mais « l'eau monte d'un mètre ».]

== Ce qu'on sait

#tableau((1.2fr, 2.2fr, 0.5fr, 2.1fr), ([Désordre], [Mesures], [Note], [Limite, et pourquoi]), large: true,
  [Glissement], [Barbacanes bouchées, pied humide. Aucune mesure du niveau de l'eau], [C], [#n(r.mur.eau_critique, d: 1) m d'eau : une fois tous les #mu.retour ans, entre #mu.retour_court et #mu.retour_long. Avis : une fonte rapide, avec de la pluie. Le manuel @ref_irp prend 25 ans pour un mur voisin et 1,6 m d'eau ; un mètre peut venir plus souvent],
  [Dévers], [Tête en avant de #mu.devers.mm_2020 mm en 2020, #mu.devers.mm_2026 mm en 2026], [B], [#n(devers-max, d: 0) mm, soit H ÷ 100 : au-delà, le catalogue IQOA passe de 2E à 3U @ref_iqoa_murs (p. 64 du fichier)],
)

#calcul(
  ([Eau, chaque année], [1 ÷ #mu.retour], pc(crue(mu.retour, 1), d: 0)),
  ([Eau, en cinq ans], $1 - (1 - 1 "/" #mu.retour)^5$, pc(crue(mu.retour, 5), d: 0)),
  ([Dévers, vitesse], [(#mu.devers.mm_2026 − #mu.devers.mm_2020) ÷ 6 ans], u(v-devers, "mm/an")),
  ([Dévers, délais], [(#n(devers-max, d: 0) − #mu.devers.mm_2026) ÷ #n(v-devers), puis note B], [#d-devers.map(v => n(v, d: 0)).join(" / ") ans]),
)

== Le pronostic

#pronostic(cas-mur)
#donnees((pc(irp-mur), [IRP, #irp-nom(irp-mur)]), (pc(irp-mur2), [barbacanes débouchées, #irp-nom(irp-mur2)]))
#source[IRP : glissement, dévers, et #pc(e.fond) pour le sol de fondation, examiné sans signe. Après travaux, hypothèses : l'eau ne monte à cette hauteur qu'une fois tous les #mu.apres.retour ans ; dévers à #mu.apres.devers.map(str).join(" / ") ans.]

#repere([La fourchette], [À cinq ans : de #pc(crue(mu.retour_long, 5), d: 0) à #pc(crue(mu.retour_court, 5), d: 0). Elle est large, parce que personne n'a mesuré l'eau. Un tube percé posé derrière le mur, un *piézomètre*, la resserre en un ou deux hivers. S'il montre déjà 80 cm après une pluie ordinaire, on n'attend plus rien : on débouche le jour même.])

#tableau((0.9fr, 3.4fr, 2.1fr), ([Terme], [Préconisation], [Pourquoi]), large: true,
  [Très court], [Déboucher les barbacanes. Écarter les véhicules lourds de la tête du mur.], [Travail simple, qui supprime la cause],
  [Court], [Poser un piézomètre et des repères de dévers.], [Remplacer un avis par une mesure],
  [Moyen], [Si l'eau monte encore : drain derrière le mur, fossé en tête.], [#pc((cas-mur.at(0).p)(5), d: 0) à 5 ans, seuil #pc(s.majeure, d: 0)],
  [Long], [Remesurer le dévers tous les deux ans.], [#pc((cas-mur.at(1).p)(10), d: 0) à 10 ans, seuil #pc(s.importante, d: 0)],
)

#repere([Ce que l'exemple apprend], [L'échéance calculée est à cinq ans. On débouche pourtant tout de suite. *Le calcul donne la date limite ; il n'interdit pas d'agir avant*, surtout quand c'est facile.])

#repere([À dire au gestionnaire], [« Le mur est solide quand il est sec. Ses trous sont bouchés : s'il pleut assez pour que l'eau monte d'un mètre derrière lui, il part. C'est une chance sur vingt-cinq chaque année. Une journée de travail la rend très faible. »])

= Les quatre ouvrages côte à côte

Faut-il un pronostic différent pour chaque type d'ouvrage ? *Non : un seul calcul, mais des entrées propres à chacun.* Avec quatre indices, on ne pourrait plus comparer une école, un pont et un mur dans le même budget.

#tableau((1fr, 1.55fr, 1.55fr, 1.6fr), ([Ouvrage], [Ce qui s'use], [Ce qui attend], [Ce qui casse sans prévenir]), large: true,
  [Bâtiment ancien], [Bois mouillé, joints, aplomb], [Fuite, gel, travaux chez le voisin], [Colonne en fonte, plancher surchargé],
  [Bâtiment récent], [Aciers, enrobage, étanchéité], [Sécheresse sur sol argileux, choc], [Balcon, précontrainte, poinçonnement],
  [Pont], [Fissures, aciers, appuis], [Crue, choc de camion], [Câble, acier fissuré],
  [Mur de soutènement], [Dévers, joints], [Pluie, fonte, surcharge en tête], [Tirant rouillé],
)

#courbe("types", [Le désordre qui commande, dans chaque exemple. Trait rouge : seuil d'action. Point : le jour où il est atteint. La courbe de l'eau part tout de suite ; les autres prennent leur temps.], large: true)

== Dans quel ordre ?

#let cote = (([Pont, fissure], cas.at(0)), ([Immeuble, poutre], cas-ancien.at(1)), ([Mur, eau], cas-mur.at(0)), ([Bâtiment récent, poteau], cas-recent.at(1)), ([Pont, crue], cas.at(1)))
#let date-seuil(c) = { let h = 0.0; while (c.p)(h) < c.seuil { h += 0.05 }; h }
#tableau((1.7fr, 1fr, 1fr, 1.2fr, 1.6fr), ([Désordre], [À 5 ans], [Seuil], [Seuil atteint dans], [Attendre cinq ans coûte plus si l'accident coûte]), alignement: (left, right, right, right, right), large: true,
  ..cote.sorted(key: ((t, c)) => date-seuil(c)).map(((t, c)) => (t, pc((c.p)(5), d: 0), pc(c.seuil, d: 0), u(date-seuil(c), "ans", d: 1), [plus de #n(1 / (c.p)(5), d: 0) fois les travaux])).flatten(),
)

#repere([Le coût d'attendre], [Multiplier la probabilité par le coût de l'accident donne ce qu'on perd en moyenne. Pour la poutre, #pc((cas-ancien.at(1).p)(5), d: 0) à cinq ans : attendre est un mauvais calcul dès que l'accident coûte #n(1 / (cas-ancien.at(1).p)(5), d: 0) fois la réparation. *C'est au maître d'ouvrage de dire si c'est le cas.* Compter aussi la route coupée et les locaux vides. Les blessés ne se comptent pas en argent : ils imposent la mise en sécurité.])

#repere([Rendre le chiffre plus sûr], [
  - *Noter chaque donnée* A, B ou C, et le dire dans le rapport.
  - *Mesurer d'abord ce qui est noté C* : ici, l'eau derrière le mur.
  - *Donner la fourchette* avec le chiffre, jamais le chiffre seul.
  - *Revenir voir*, et compter ce qui est arrivé (chapitre 13).
])

= Le même pont, vu par chaque méthode

Trois ponts en pierre d'avant 1900, tous cotés *3* : « structure altérée, réparation sans urgence ».

- *Pont A* : même fissure, mais immobile depuis vingt ans. Aucun appui dans l'eau.
- *Pont B* : le pont du chapitre 8.
- *Pont C* : fissure immobile, mais la pile déchaussée du pont B.

#let ligne(nom, g) = (nom, ..(cA, cB, cC).map(g))
#tableau((1.75fr, 1.3fr, 1.3fr, 1.3fr), ([Méthode], [Pont A], [Pont B], [Pont C]), large: true,
  ..ligne([IQOA], c => [#c.classe]),
  ..ligne([VSC, indice mécanique], c => [#c.vsc]),
  ..ligne([Indicateur de criticité], c => [#n(icr(c)), #icr-classe(icr(c))]),
  ..ligne([Gravité × probabilité × enjeu], c => [#gpc(c), #gpc-nom(gpc(c))]),
  [IRP à 1 an], ..irp3.map(v => [#pc(v), #irp-nom(v)]),
  [Échéance du calcul], [Surveillance], [Moyen terme : fissure et crue], [Moyen terme : crue],
)
#source[Notre lecture de chaque barème, sur un cas imaginaire ; une autre personne pourrait coter autrement. Moellons laissés de côté.]

#tableau((1.35fr, 4fr), ([Méthode], [Comment on arrive au chiffre]), large: true,
  [VSC @ref_vsc], [3 : dégradation « sans gravité » ; 2 : désordre grave « sans risque de ruine immédiate ».],
  [Criticité @ref_imgc], [Moyenne de la robustesse (0,80 : pierre, avant 1900), de l'état (0,70 : classe 3) et du contexte. Contexte de A : #n(cA.contexte.sum() / 4) (sel peu fréquent). De B et C : #n(cB.contexte.sum() / 4) (appui dans l'eau, semelle superficielle). C2 : « peu critique », de 0,75 à 0,875.],
  [Produit de trois notes], [De 1 à 4 chacune, 64 au plus. Gravité 3 ; probabilité 1 si stable sur deux visites, 3 si le désordre évolue ; enjeu 3 : desserte d'un hameau. Barème essayé par l'auteur sur un parc simulé, non publié.],
)

== Ce qu'on en tire

- L'IQOA ne sépare pas les trois ponts. Ce n'est pas son rôle : elle décrit l'état.
- L'indicateur de criticité voit la rivière, pas la fissure qui bouge : A et B diffèrent de #n(icr(cA) - icr(cB)), *à cause de l'eau seule*.
- Le produit de trois notes sépare A des deux autres, parce qu'il compte la vitesse. Il met B et C à égalité.
- L'IRP les range tous les trois, et dit pourquoi. Il a demandé un capteur et une étude hydraulique ; les autres, une visite.

#decide[La cote pour tous les ouvrages. Le tri par produit ou par criticité pour choisir où regarder. Le pronostic chiffré pour ceux où la décision en dépend.]

= Du pont au parc : le tableau de bord

Un tableau de bord ne décrit pas un patrimoine. Il répond à des questions, dans l'ordre où le service se les pose. Ici, #n(e.parc.ponts, d: 0) ponts *simulés*, sans rapport avec un parc réel.

#donnees(
  ([#pa.cote3], [ponts cotés 3 ou 3U]),
  ([#pa.retard], [cotes de plus de trois ans]),
  ([#pa.inconnue], [ponts dont on ignore s'ils bougent]),
  ([#n(pa.attendus, d: 0)], [désordres graves attendus en un an]),
)

#repere([Additionner], [L'IRP d'un pont dit « au moins un désordre ». Pour un parc, cette question n'a plus d'intérêt : la réponse est toujours proche de 100 %. On *additionne* les IRP, et l'on obtient le nombre de désordres graves à attendre dans l'année.])

== Les questions

#tableau((0.95fr, 2.2fr, 2.3fr), ([Question], [Ce qu'on affiche], [Ce qu'on en fait]),
  [Dans quel état ?], [Nombre par classe ; mentions S ; jamais évalués], [Traiter les S d'abord : la classe ne les montre pas],
  [Que sait-on ?], [Cotes trop vieilles, cotes recopiées, vitesses inconnues], [Visiter : c'est la dépense la plus utile],
  [Où ?], [Une carte, filtrée], [Repérer un versant, une vallée, une route],
  [Qui d'abord ?], [Une liste triée], [Lancer les études, dans cet ordre],
  [Quelles visites ?], [Celles de l'année, par équipe], [Voir ce qui dépasse les moyens],
  [Quoi grouper ?], [Ouvrages proches, mêmes travaux], [Partager un chantier et ses accès],
  [Combien d'années ?], [Besoin total ÷ budget annuel], [Le chiffre que chacun comprend en réunion],
)

#repere([Deux principes], [*Chaque nombre ouvre sa liste* : « #pa.inconnue ponts » donne les #pa.inconnue noms, sinon c'est un argument d'autorité. *La couleur ne parle jamais seule* : tout reste lisible en noir et blanc.])

#repere([Un export suffit], [Le tableau de bord lit une copie datée de la base du service. Il n'y écrit rien. Un champ absent de la base ne s'invente pas : c'est souvent l'enjeu, qui manque.])

== À quoi il ressemble

#let mini(nom) = block(stroke: 0.6pt + report-line, radius: 3pt, clip: true, width: 100%, height: 7.6cm, place(top + left, box(width: 100%, height: 30cm, align(top, image("images/tableau_" + nom + ".png", width: 100%)))))
#block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, pad(left: -retrait, figure(grid(columns: (1fr, 1fr), column-gutter: 0.4cm, mini("parc"), mini("ouvrage")), caption: [À gauche, un parc de mille ponts. À droite, un seul pont et ses capteurs. Les écrans entiers sont en annexe, page #context counter(page).at(<annexe>).first().], supplement: [Figure])))

== Les capteurs d'un parc

Sur un parc, on ne compare plus un pont à son passé, mais *à ses semblables*. Quatre nombres par pont : la vitesse de la fissure, sa réponse à la température, son plus grand saut, et le bruit du capteur. La forêt d'isolement cherche les ponts à part.

#tableau((2.4fr, 1.2fr, 1.4fr), ([Défaut caché dans #pq.ponts ponts], [Forêt], [Tri par le pire des quatre nombres]), alignement: (left, right, right),
  ..("Fissure qui accélère", "Appui ou joint qui se bloque", "Saut de " + str(pq.saut_mm).replace(".", ",") + " mm", "Capteur qui s'abîme").zip(rc.parc.trouves, rc.parc.simple).map(((a, b, c)) => (a, pc(b, d: 0), pc(c, d: 0))).flatten(),
)
#source[Part des cas où le pont touché est parmi les #pq.liste premiers de la liste. #pq.essais parcs tirés au sort, quatre défauts dans chacun.]

#repere([Lecture], [Le tri simple fait presque aussi bien. Il a un avantage : tout le monde le comprend. La liste désigne toujours #pq.liste ponts, même si tout va bien : *être premier n'est pas être malade*.])

== Le tableau d'un seul ouvrage

Il montre le pont du chapitre 5, #re-c.cas.jours_apres jours après la crue. En haut, la note d'ensemble dépasse le seuil appris, alors qu'aucun capteur ne dépasse le sien. Au milieu, un schéma dit où ça bouge. En bas, la consigne écrite à l'avance.

== Mêmes questions, deux échelles

#tableau((1.15fr, 2.2fr, 2.2fr), ([Question], [Un parc], [Un seul ouvrage]), large: true,
  [On compare à quoi ?], [Aux autres ponts], [À son propre passé],
  [Une ligne, c'est…], [Un pont], [Un capteur],
  [Rythme], [Une fois par semaine ou par mois], [Chaque jour ; chaque heure en haute surveillance],
  [Ce qui sort du lot], [Un pont qui bouge plus que ses semblables], [Des capteurs qui bougent ensemble],
  [Fausse piste], [Tous sautent le même jour : le logiciel], [Un seul bouge : le capteur],
  [Ce qu'on décide], [Où envoyer l'équipe], [Vérifier, aller voir, protéger],
  [Qui lit], [Le responsable du parc], [L'ingénieur de l'ouvrage, puis l'astreinte],
)

#repere([Pour commencer], [
  + Un tableur ou un fichier par ouvrage : date, capteur, valeur. *Garder toujours la mesure brute.*
  + Un programme qui trie, corrige et note, chaque nuit.
  + Une page qui affiche l'alerte, sa cause probable et la consigne.
  + Un message si le programme lui-même s'arrête.
  + Un journal : chaque alerte, ce qu'on a trouvé, qui l'a levée. C'est lui qui dira si le seuil est bon.
])

== Coter mieux, sans mesurer plus

#tableau((1.3fr, 3.4fr), ([À noter en visite], [Ce que cela permet]),
  [L'étendue], [Séparer un éclat de 15 cm d'un mur à reprendre sur 35 m, tous deux en 3],
  [Vu ou recopié], [Ne plus prendre pour stable une cote que personne n'a vérifiée],
  [L'évolution], [Stable, évolutif, rapide : comparé au dernier procès-verbal, emporté sur place],
  [L'enjeu], [Détour, secours, école. Rempli une fois, pas à chaque visite.],
  [Le non-vu], [Ce qui n'a pas été vu, pourquoi, et quand on y retourne],
  [Un nom par désordre], [Suivre *le même* désordre de visite en visite],
)
#source[Propositions de l'auteur. Aucune ne remplace la cotation officielle.]

== La cote et le risque

#let niv = ("faible", "modéré", "élevé", "critique")
#tableau((1.3fr, 1fr, 1fr, 1fr, 1fr), ([Cote], ..niv.map(v => [IRP #v])), alignement: (left, right, right, right, right),
  ..e.parc.classes.zip(pa.niveau_classe).enumerate().map(((i, (c, l))) => (c, ..l.enumerate().map(((k, v)) => if v == 0 { text(fill: report-muted)[–] } else if (i <= 2 and k >= 1) or (i >= 3 and k == 0) { text(weight: "bold", fill: report-non)[#v] } else { [#v] }))).flatten(),
)
#source[Nombre de ponts du parc simulé. En rouge : la cote et le risque se contredisent.]

#repere([À lire], [#pa.caches ponts cotés 1, 2 ou 2E ont un risque modéré ou plus : leur structure n'est pas altérée, mais ils sont exposés ; #pa.caches_riviere sur #pa.caches sont menacés par une rivière. #pa.calmes ponts cotés 3 ou 3U ont un risque faible : abîmés, mais #pa.calmes_stables d'entre eux au moins ne bougent plus.])

== Qui d'abord ?

Avec les moyens de traiter #e.parc.moyens ponts par an, quelle part des désordres graves évite-t-on, selon la liste suivie ?

#tableau((1.7fr, 1fr, 1.4fr), ([On trie par], [Tout le parc], [Ponts à fort enjeu]), alignement: (left, right, right),
  ..r.priorites.map(l => (l.nom, pc(l.tous, d: 0), pc(l.vital, d: 0))).flatten(),
  [Au hasard], pc(e.parc.moyens / e.parc.ponts, d: 0), pc(e.parc.moyens / e.parc.ponts, d: 0),
)
#source[Fort enjeu : desserte unique ou vitale, #n(100 * (e.parc.enjeu.at(2) + e.parc.enjeu.at(3)), d: 0) % des ponts. IRP ÷ seuil : le seuil baisse quand l'enjeu monte, de #pc(e.parc.seuil_enjeu.at(0), d: 0) à #pc(e.parc.seuil_enjeu.at(3)) ; valeurs choisies pour l'exemple. On suppose qu'un pont traité ne connaît pas le désordre.]

#courbe("priorites", [Désordres graves évités, selon le nombre de ponts traités. Plus la courbe monte vite, meilleur est le tri.])

#repere([Ce qu'on voit], [L'IRP seul trouve le plus de désordres, mais il ignore l'enjeu. Le produit de trois notes protège le mieux les ponts vitaux, et laisse passer beaucoup du reste. *Diviser l'IRP par un seuil fixé selon l'enjeu* tient les deux.])

#repere([Prudence], [Ce parc est inventé, et l'IRP y connaît la vitesse et la rivière, qui y fabriquent les désordres. Il part donc favori. Le tableau montre *comment* comparer des listes ; seul l'historique d'un vrai parc dirait laquelle est la meilleure.], couleur: report-non)

= Vérifier ses pronostics

Un pourcentage annoncé se contrôle, comme la météo. Sur cent jours annoncés « 30~% de pluie », il doit pleuvoir une trentaine de fois.

== La table

Le parc simulé, suivi #e.parc.campagnes ans. On range les ponts par niveau annoncé, et l'on compte.

#let v = r.verification
#tableau((1fr, 1fr, 1.1fr, 1.1fr, 1.4fr), ([Niveau], [Ponts-années], [Annoncés], [Arrivés], [Annonce doublée]), alignement: (left, right, right, right, right),
  ..v.map(l => (l.niveau, n(l.ponts, d: 0), n(l.annonce, d: 0), [#l.observe], n(l.double, d: 0))).flatten(),
  [Total], n(v.map(l => l.ponts).sum(), d: 0), n(v.map(l => l.annonce).sum(), d: 0), [#v.map(l => l.observe).sum()], n(v.map(l => l.double).sum(), d: 0),
)
#source[Un pont suivi trois ans compte pour trois ponts-années.]

#let (ann, obs) = (v.map(l => l.annonce).sum(), v.map(l => l.observe).sum())
#repere([Lecture], [#n(ann, d: 0) désordres annoncés, #obs arrivés. L'écart, #n(ann - obs, d: 0), reste dans ce que le hasard explique : jusqu'à deux fois la racine de #n(ann, d: 0), soit #n(2 * calc.sqrt(ann), d: 0) environ. L'annonce est plutôt prudente ; on la garde et on la surveille. L'annonce doublée, elle, est fausse : #n(v.map(l => l.double).sum(), d: 0) pour #obs. Pourtant elle *trie* les ponts dans le même ordre.])

== En un nombre

Le score de Brier est la moyenne des écarts au carré entre l'annonce et ce qui arrive (1 ou 0). Le plus petit gagne.

#donnees((n(r.brier.irp, d: 4), [IRP]), (n(r.brier.sans, d: 4), [même risque pour tous]), (n(r.brier.double, d: 4), [annonce doublée]))

L'annonce doublée fait *pire* que pas de méthode du tout.

== Avec peu d'ouvrages

Un bureau d'études n'a pas mille ponts. Il a ses anciens rapports.

#etapes(
  ([Écrire], [Dans chaque rapport : l'évènement, son seuil, les trois délais, la date.]),
  ([Retrouver], [Quelques années après : est-ce arrivé ? Les travaux ont-ils été faits ? Ouvrages réparés à part.]),
  ([Compter], [La moitié environ des évènements doit être arrivée au délai probable.]),
  ([Corriger], [Plutôt un sur dix : délais trop courts, on les allonge. Presque tous : trop longs.]),
)

#repere([Rétro-test], [Un gestionnaire peut essayer tout de suite : trier son parc avec les seules données d'il y a six ans, puis regarder ce qui s'est passé depuis. Cela ne coûte aucune visite.])

= Faire vieillir un parc

Pour un budget, la question n'est plus « quel pont ? » mais « combien, et quand ? ».

== Le calcul

Tous les #e.vieillissement.periode ans, une part des ponts de chaque classe passe dans la suivante. On répète sur trente ans. C'est une chaîne de Markov.

#tableau((2fr, 1fr, 1fr, 1fr, 1fr), ([], ..e.parc.classes.slice(0, 4).map(c => [#c])), alignement: (left, right, right, right, right),
  [Passent dans la classe suivante], ..e.vieillissement.rester.map(v => pc(1 - v, d: 0)),
  [Durée moyenne dans la classe], ..r.sejour.map(v => u(v, "ans", d: 0)),
)
#source[Valeurs d'exemple. Sur un vrai parc, on les compte entre deux visites, ouvrages sans travaux, *cotes réellement observées*. Les cotes recopiées feraient croire à un parc qui ne vieillit pas. Durée : #e.vieillissement.periode ans divisés par la part qui passe.]

== Trois politiques

#tableau((1.5fr, 2.5fr, 1fr, 1fr), ([Politique], [Tous les #e.vieillissement.periode ans], [3 et 3U, dans 30 ans], [Dépense]), alignement: (left, left, right, right), large: true,
  ..r.vieillissement.zip(([Rien], [Tous les 3U et la moitié des 3 sont réparés], [En plus, un entretien spécialisé sur un quart des 2E])).map(((l, t)) => (l.nom, t, pc(l.fin, d: 0), n(l.depense, d: 0))).flatten(),
)
#source[Aujourd'hui : #pc(r.vieillissement.at(0).debut, d: 0) en 3 ou 3U. Dépense en nombre d'entretiens de 2E : réparer un 3 coûte #e.vieillissement.cout.at("3") fois un entretien, un 3U #e.vieillissement.cout.at("3U") fois. Rapports supposés. Un pont traité revient en classe 2.]

#courbe("vieillissement", [Trois politiques sur trente ans, parc simulé.], large: true)

#let (rep, ent) = (r.vieillissement.at(1), r.vieillissement.at(2))
#repere([Résultat], [Entretenir les 2E coûte plus au début. Au bout de trente ans, on a dépensé #n(100 * (1 - ent.depense / rep.depense), d: 0) % de moins, avec moitié moins de ponts abîmés.])

#repere([Ce qui le ferait mentir], [Si réparer un 3 coûtait moins de #n(r.cout_egal, d: 1) fois un entretien, l'avantage disparaîtrait. *Chercher ce rapport dans ses propres marchés* avant de présenter la courbe.])

#repere([Limite], [La chaîne ne se souvient de rien : un pont qui vient de se dégrader y vieillit comme les autres. Elle compare des politiques ; elle ne prédit pas un ouvrage.])

= Dire le chiffre

Celui qui décide n'a pas à refaire le calcul. Il a besoin de quatre lignes, dans cet ordre.

#etapes(
  ([Le danger], [Quelqu'un risque-t-il quelque chose aujourd'hui ? Si oui, ce qui est déjà fait.]),
  ([Le fait], [Ce qui peut arriver, en mots simples : « la poutre peut perdre son appui ».]),
  ([La date], [Avant quand agir, et pourquoi pas plus tard.]),
  ([Le choix], [Les travaux, leur prix, et ce qu'on risque à attendre.]),
)

Le pourcentage vient après, avec sa fourchette. Le détail du calcul va en annexe.

#tableau((1fr, 1fr), ([À éviter], [À écrire]),
  [Le risque est de #n(100 * irp-avant, d: 2) %.], [Environ #n(100 * irp-avant, d: 0) chances sur 100 qu'un désordre grave survienne dans l'année, si rien n'est fait.],
  [La culée cédera en #(2026 + 5).], [Une chance sur deux que la fissure atteigne #f.seuil_mm mm d'ici #calc.floor(d-fis.at(1)) à #calc.ceil(d-fis.at(1)) ans ; une sur dix d'ici #n(d-fis.at(0), d: 0) ans.],
  [Risque faible, donc aucun danger.], [Risque faible, au vu de ce qui a été visité. Non vu : les fondations.],
  [Travaux urgents.], [Avant #(2026 + 5) : le seuil fixé avec vous, 5 %, est dépassé à cinq ans.],
)

#repere([Dans le rapport], [
  - Le constat et les photos d'abord ; le chiffre ensuite.
  - Pour chaque désordre : seuil, vitesse, trois délais, *et d'où ils viennent* : mesure, calcul, ou avis de l'ingénieur.
  - Les scénarios examinés et jugés inactifs, avec la raison.
  - Le risque avant et après travaux, à côté du prix.
  - La date de validité, et ce qui oblige à refaire le calcul : crue, choc, travaux voisins, alerte.
])

#repere([Quelle mesure ajouter ?], [Celle qui déplace le plus la probabilité. Si aucun résultat possible ne change la décision, on s'en passe.])

#repere([Ne jamais chiffrer], [Une pierre qui bouge au-dessus d'un passage, un bruit nouveau, une porte qui se bloque, une fissure qui accélère. *On protège, on évacue s'il le faut, on calcule après.*], couleur: report-non)

#repere([Voir aussi], [Pour les bâtiments, les faciès d'altération et huit scénarios sont dans la note « Diagnostic des bâtiments anciens » @ref_note_ancien ; pour les ponts, dans la note « Diagnostic des ponts » @ref_note_ponts.])

#pagebreak(weak: true)
#heading(numbering: none)[Annexe : les écrans] <annexe>

Deux tableaux de bord, écrits par le programme de la note à partir de ses simulations. Aucun pont montré n'existe.

#let ecran(nom, legende, larg: 100%) = block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, pad(left: -retrait, figure(block(stroke: 0.6pt + report-line, radius: 3pt, clip: true, width: larg, image("images/tableau_" + nom + ".png", width: 100%)), caption: legende, supplement: [Figure])))

#ecran("parc", larg: 94%, [Le parc simulé, vu par son tableau de bord. Présentation reprise d'un tableau de bord de l'auteur ; carte et numéros inventés.])

#ecran("parc_capteurs", [La suite : la liste triée, puis les soixante ponts équipés. Chaque ligne dit *ce qui* est inhabituel, et *quoi faire*.])

#heading(level: 2, numbering: none)[Un seul pont]

#ecran("ouvrage", larg: 86%, [Le pont du chapitre 5, #re-c.cas.jours_apres jours après la crue. La note dépasse le seuil appris, et aucun capteur ne dépasse le sien.])

#ecran("ouvrage_capteurs", [La suite : chaque capteur, puis la consigne écrite à l'avance.])

#heading(numbering: none)[Références]

#set text(size: 8.4pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)

#repere([Simulations], [Le capteur, la stabilité du mur, le parc et son vieillissement sont calculés par `python/calculs.py` ; le réseau de capteurs par `python/capteurs.py`, avec la bibliothèque scikit-learn ; les croquis et les tableaux de bord par `python/croquis.py` et `python/tableaux.py`. Tout part de `donnees/exemple.json`, dans le dépôt public de CalcDiag. Tirages fixés : le programme redonne les mêmes chiffres.])

#heading(numbering: none)[Crédits des photos]

#set text(size: 8pt)
Photos de Wikimedia Commons, recadrées et réduites. Celles sous licence Creative Commons gardent leur licence ; la licence de la note ne s'y applique pas. Textes des licences : #link("https://creativecommons.org/licenses/")[creativecommons.org/licenses]. Elles illustrent un aspect, pas l'état actuel des ouvrages montrés, ni ceux des exemples.

#context pad(left: -retrait, { set par(leading: 0.45em, spacing: 0.6em)
  let l = query(<photo>).enumerate().map(((i, m)) => { let c = credits.at(m.value)
    [*#(i + 1)* #c.auteur, #c.licence#if c.page != "" [, #link(c.page)[page]].] })
  grid(columns: (1fr,) * 3, column-gutter: 0.5cm, ..l.chunks(calc.ceil(l.len() / 3)).map(c => c.join(parbreak())))
})

#set text(size: 9pt)
#repere([Versions], [*2.2* du 31/12/2026 : façade redressée ou reconstruite, statut de l'IRP. *2.1* du 31/12/2026 : plusieurs capteurs, seuils appris, conduites à tenir ; croquis avant / après ; tableaux de bord d'un parc et d'un ouvrage, en annexe. *2.0* du 31/12/2026 : chapitre pour débuter, quatre exemples complets par type d'ouvrage, note de qualité des données, coût d'attendre. *1.0* du 31/12/2026 : première édition.])
#repere([Colophon])[
  *Olivier Turlier* : choix du sujet et de la forme, méthode IRP, essais de tableaux de bord et de capteurs. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : rédaction, calculs et mise en page, à la demande de l'auteur.
]
#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources consultées en décembre 2026.]
