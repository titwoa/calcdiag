#import "../note_normes_diagnostic-structure/report-theme.typ": *

#let meta = (
  title: "Calculer un pronostic",
  subtitle: "De l'ouvrage seul au parc d'ouvrages",
  document-id: "CalcDiag-NOTE-PRONOSTIC",
  version: "1.0",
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
  sujet: meta.subtitle + ". Probabilité, échéance, capteur de fissure, comparaison des méthodes, tableau de bord. " + meta.document-id + ", " + lower(meta.status) + ".",
  mots_cles: ("pronostic", "indice de risque prévisionnel", "ouvrages d'art", "capteur de fissure", "tableau de bord", "IQOA", "VSC", "calibration"),
)) <pdfmeta>
#let meta-date = meta.issue-date.display("[day].[month].[year]")

// ---- Données (donnees/exemple.json) et résultats de python/calculs.py (donnees/resultats.json) --------------------------------
#let e = json("donnees/exemple.json")
#let r = json("donnees/resultats.json")
#let cap = r.capteur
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

// Les trois ponts du chapitre 5
#let icr(c) = (c.robustesse + c.etat + c.contexte.sum() / c.contexte.len()) / 3
#let icr-classe(v) = if v < 0.625 { "C4" } else if v < 0.75 { "C3" } else if v < 0.875 { "C2" } else { "C1" }
#let gpc(c) = c.gpc.product()
#let gpc-nom(v) = if v >= 36 { "action immédiate" } else if v >= 24 { "à programmer" } else if v >= 12 { "surveillance rapprochée" } else { "entretien courant" }
#let (cA, cB, cC) = (e.comparaison.A, e.comparaison.B, e.comparaison.C)
#let irp3 = (irp((e.fond,) * 4), irp-avant, irp((e.fond,) * 3 + (crue(T, 1),)))

// Le texte suppose ces résultats : s'ils changent, la compilation s'arrête et le chapitre est à relire
#assert(cas.map(echeance) == ("Moyen", "Moyen", "Court"), message: "pont : une échéance a changé, relire le chapitre 4")
#assert(irp-nom(irp-avant) == "modéré" and irp-nom(irp-apres) == "faible", message: "pont : le niveau de l'IRP a changé, relire le chapitre 4")
#assert((cA, cB, cC).map(c => icr-classe(icr(c))) == ("C2", "C2", "C2") and (cA, cB, cC).map(gpc) == (9, 27, 27), message: "comparaison : relire le chapitre 5")
#assert(r.alertes.corrige_faux == 0 and r.alertes.brut_faux > 20, message: "capteur : les alertes ont changé, relire le chapitre 3")
#assert(r.priorites.at(3).tous > r.priorites.at(0).tous and r.priorites.at(3).vital > r.priorites.at(2).vital and r.priorites.at(1).vital > r.priorites.at(3).vital, message: "parc : l'ordre des méthodes a changé, relire le chapitre 6")
#assert(r.vieillissement.at(2).depense < r.vieillissement.at(1).depense, message: "vieillissement : relire le chapitre 8")

#let courbe(nom, legende, larg: 13.4cm, large: false) = { let g = figure(image("images/" + nom + ".svg", width: if large { 100% } else { larg }), caption: legende, supplement: [Figure])
  block(width: 100%, breakable: false, above: 1.2em, below: 1.5em, if large { pad(left: -retrait, g) } else { g }) }
#let source(c) = text(size: 8.5pt, fill: report-muted, c)

#show: report-theme.with(title: meta.title, author: meta.author, footer-label: [#meta.document-id · v#meta.version])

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

#repere([Exemple], [Un pont en maçonnerie imaginaire. Risque de désordre grave à un an, sans travaux : #pc(irp-avant). Après travaux : #pc(irp-apres).])
#tableau((1.8fr, 1.2fr, 0.8fr, 0.8fr, 1.1fr), ([Désordre], [Conséquence], [À 1 an], [À 5 ans], [Échéance]), alignement: (left, left, right, right, left),
  ..cas.map(c => (c.nom, c.consequence, pc((c.p)(1), d: 0), pc((c.p)(5), d: 0), [#echeance(c) terme])).flatten(),
)

#repere([Parc], [Sur mille ponts simulés, #pa.caches ponts bien cotés portent un risque qui n'est pas faible, et #pa.calmes ponts mal cotés un risque faible. La cote d'état seule ne les montre pas.])

#repere([Sommaire], { set text(size: 9.3pt); set par(leading: 0.5em); outline(depth: 1, title: none) })

#repere([Limites], [Note non relue par un ingénieur extérieur. Pont, capteur et parc sont *imaginaires* : les résultats montrent comment calculer, pas ce que vaut un ouvrage réel. La sécurité immédiate des personnes ne se calcule pas : elle se traite le jour même.])

#pagebreak()
= Ce que disent les méthodes existantes

Aucune n'est à jeter. Chacune répond à une question ; peu répondent à « quand ? ».

#tableau((1.05fr, 1.7fr, 1.55fr, 1.75fr), ([Méthode], [Ce qu'elle donne], [Ce qu'elle fait bien], [Ce qu'elle ne dit pas]), large: true,
  [IQOA @ref_iqoa], [Une classe d'état : 1, 2, 2E, 3 ou 3U. Mention S si la sécurité des usagers est en jeu.], [Même langage pour tous. Image du parc chaque année.], [Aucun délai chiffré. L'étendue du désordre et l'enjeu n'entrent pas dans la classe.],
  [VSC @ref_vsc], [Un indice d'état, de 1 (le pire) à 4, le plus faible de l'état mécanique et de l'usage. Croisé avec un indice stratégique.], [Des signes à chercher, type d'ouvrage par type d'ouvrage. Une action pour chaque niveau.], [Pas de probabilité.],
  [Indicateur de criticité, IMGC @ref_imgc], [Une moyenne de trois notes : robustesse, état, contexte. De 0,5 (très critique) à 1.], [Trie un parc avec ce que l'on a déjà. Compte l'âge et le type.], [Une moyenne peut cacher une note très basse. Pas de délai.],
  [Matrice gravité × probabilité], [Un produit de rangs, une couleur.], [Rapide, compris de tous.], [« Probable » n'y vaut aucun pourcentage. Deux risques très différents tombent dans la même case.],
  [IRP @ref_irp], [Une probabilité à 1, 5 et 10 ans, et une échéance par désordre.], [Se compare à ce qui arrive ensuite. Chiffre l'effet des travaux.], [Vaut ce que valent les délais estimés. Demande une vitesse.],
)
#source[IRP : indice de risque prévisionnel, méthode du bureau d'études Regrain. L'auteur de cette note l'a conçue ; les autres méthodes sont publiques.]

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

== Ce qui attend un déclencheur

#calcul(
  ([Chaque année], $c / T$, [même risque tous les ans]),
  ([En $h$ années], $1 - (1 - c / T)^h$, [au moins une fois]),
)

$T$ est la période de retour de l'évènement qui suffit, en années. $c$ est la part des fois où il provoque vraiment le désordre ; 1 par défaut.

#repere([Piège], [Une crue « de cinquante ans » n'attend pas cinquante ans. Elle a une chance sur cinquante chaque année, y compris l'année qui suit la précédente.])

#courbe("probabilite", [Les deux désordres du pont du chapitre 4. Le premier part de presque rien et s'accélère ; le second monte d'un pas régulier.], larg: 13.4cm)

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

#pagebreak(weak: true)
= Exemple : un pont en maçonnerie

Un pont routier en pierre d'avant 1900, une pile dans l'eau. Trois désordres, et deux scénarios examinés sans signe : la voûte et les murs de tête.

== Les données

#tableau((1.15fr, 1.6fr, 2.6fr), ([Désordre], [Ce qu'on sait], [D'où vient le chiffre]), large: true,
  [Fissure de la culée], [#n(cap.ouverture_2ans, d: 1) mm aujourd'hui, #n(cap.vitesse) mm par an. Seuil : #f.seuil_mm mm.], [Capteur du chapitre 3. Le seuil est une hypothèse : au-delà, les pierres des deux bords ne s'emboîtent plus. L'ingénieur le fixe sur place.],
  [Crue qui déchausse la pile], [Semelle peu profonde. Une crue de #T ans creuserait jusqu'à sa base (de #pt.affouillement.retour_court à #pt.affouillement.retour_long ans).], [Étude hydraulique et relevé du lit, ici supposés],
  [Moellons descellés], [#nb pierres bougent à la main au-dessus de la rivière. Délais : #n(pt.moellons.delais.at(0), d: 1) / #pt.moellons.delais.at(1) / #pt.moellons.delais.at(2) ans.], [Estimation : quelques hivers @ref_irp],
)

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

La crue du chapitre 3 est passée. La fissure est à #n(r.alertes.ouverture_3ans, d: 1) mm ; il reste #n(marge3, d: 1) mm de marge au lieu de #n(marge, d: 1).

#donnees((delais-txt(d-fis3), [délais de la fissure, ans]), (pc(proba(d-fis3, 1)), [à 1 an, au lieu de #pc(proba(d-fis, 1))]), (pc(proba(d-fis3, 5), d: 0), [à 5 ans, au lieu de #pc(proba(d-fis, 5), d: 0)]))

#decide[Les travaux de la culée passent avant ceux de la pile. Un pronostic porte une date : après un évènement, il se refait.]

= Le même pont, vu par chaque méthode

Trois ponts en pierre d'avant 1900, tous cotés *3* : « structure altérée, réparation sans urgence ».

- *Pont A* : même fissure, mais immobile depuis vingt ans. Aucun appui dans l'eau.
- *Pont B* : le pont du chapitre 4.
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

#repere([Voir aussi], [Pour les bâtiments, les faciès d'altération et huit scénarios sont dans la note « Diagnostic des bâtiments anciens » @ref_note_ancien.])

#heading(numbering: none)[Références]

#set text(size: 8.4pt)
#bibliography("references.yml", style: "francais.csl", title: none, full: true)

#repere([Simulations], [Les mesures du capteur, le parc et son vieillissement sont produits par `python/calculs.py`, à partir de `donnees/exemple.json`, dans le dépôt public de CalcDiag. Tirages fixés : le programme redonne les mêmes chiffres.])

#set text(size: 9pt)
#repere([Colophon])[
  *Olivier Turlier* : choix du sujet et de la forme, méthode IRP, essais de tableaux de bord et de capteurs. Pour toute suggestion de modification : #link("mailto:contact@regrain.fr")[contact\@regrain.fr].

  *Claude Opus 5.6* (Anthropic), dans Claude Code : rédaction, calculs et mise en page, à la demande de l'auteur.
]
#text(size: 8pt, fill: report-muted)[#meta.document-id, édité par #link("https://regrain.fr/calcdiag/")[#meta.editor]. #meta.copyright. Sources consultées en décembre 2026.]
