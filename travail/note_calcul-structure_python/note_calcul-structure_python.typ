// Note « Calculer une structure avec Python ». Programmes : exemples/ (lus tels quels ici). Captures et courbes : just calculs. Compilation : just rapport.
#import "../assets/templates/note_technique_mdl.typ": *

#let R = json("donnees/resultats_calcules.json")
#let n(x, d: 2) = {
  let p = str(calc.round(calc.abs(float(x)), digits: d)).split("."); let dec = if p.len() > 1 { p.at(1) } else { "" }
  let c = p.at(0); if c.len() > 3 { c = c.slice(0, -3) + "\u{202F}" + c.slice(-3) }
  (if x < 0 { "−" } else { "" }) + c + (if d > 0 { "," + dec + "0" * (d - dec.len()) } else { "" })
}
#let u10(x) = n(100 * x, d: 1)
#let pct(x, d: 0) = [#n(100 * x, d: d)\u{00A0}%]
// Un morceau du vrai fichier : de la ligne qui commence par « de » à celle qui précède « a »
#let code(fichier, de, a) = {
  let l = read("exemples/" + fichier).replace("\r", "").split("\n")
  let i = l.position(x => x.trim(at: start).starts-with(de)); assert(i != none, message: fichier + " : « " + de + " » introuvable")
  let reste = l.slice(i); let j = if a == none { none } else { reste.slice(1).position(x => x.trim(at: start).starts-with(a)) }
  assert(a == none or j != none, message: fichier + " : « " + a + " » introuvable")
  let bloc = (if j == none { reste } else { reste.slice(0, j + 1) }).join("\n").trim(at: end)
  { show raw: set text(font: "Victor Mono", size: 6.1pt); block(breakable: bloc.split("\n").len() > 26, width: 100%, raw(bloc, lang: "python", block: true)) }
}
#let fichier(nom) = { show raw: set text(font: "Victor Mono", size: 6.1pt); block(breakable: false, width: 100%, raw(read("exemples/" + nom).replace("\r", "").trim(), lang: "toml", block: true)) }
#let croquis(nom, legende) = _fig-large(image("images/croquis_" + nom + ".svg", width: 100%), legende, inset: 5pt)
#let ecran(nom, legende) = _fig(image("images/captures/" + nom + ".png", width: 100%), legende, inset: 0pt)

#let auteur = "OLT"
#let versions = (
  (version: "A", date: "01-01-2027", auteur: auteur, modifications: "Première édition. Du principe à la pratique : faire calculer une machine par écrit, ce que font ces programmes, sept exemples de difficulté croissante avec leurs croquis Rhino, lesquels confier à un programme, puis l'installation, les données, les calculs, les recherches et les contrôles. Programmes lancés et captures prises avec Python 3.13, numpy 2.5.5, scipy 1.18.1, Pynite 3.3.0, pytest 9 et CalculiX 2.21."),
)

#show: doc => note_technique_mdl(
  titre: "Calculer une structure avec Python",
  sous-titre: "Commander un calcul par écrit : à quoi cela sert, sept exemples, puis la pratique pas à pas, sans être informaticien",
  axe: "Calcul et programmes", ref: "CD-T-02", revision: versions.last().version, date: versions.last().date, auteur: auteur,
  mots-cles: ("Python", "ligne de commande", "recherche par itération", "renfort", "béton armé", "flambement", "tests"),
  keywords: ("Python", "command line", "iterative search", "strengthening", "reinforced concrete", "buckling", "testing"),
  resume: [
    Les grands logiciels de structure se commandent par écrit : un fichier de données, une ligne de commande, un résultat. Cette note reprend le même principe en petit, avec Python, *pour des lecteurs qui n'ont jamais programmé*. Elle explique d'abord à quoi cela sert, puis montre sept exemples, du plus simple au plus difficile : une poutre en bois, vingt poutres, les aciers d'une poutre en béton, une poutre continue, un poteau rouillé, le choix d'un profilé de renfort, un calcul avec des doutes. Elle dit *lesquels méritent un programme*, et lesquels non. L'installation, les fichiers et les programmes ne viennent qu'ensuite. Tout est dans le dossier `exemples/`.
  ],
  abstract: [Major structural software is driven by text files and a command line. This note applies the same principle on a small scale with Python, for readers who have never programmed: what it is good for, seven worked examples of increasing difficulty, which ones deserve a program, and then the practical steps. Every screenshot comes from an actual run.],
  hypotheses: [
    - Calcul *élastique*, petits déplacements, sauf les sections en béton armé.
    - Unités : *kN, m, kPa* partout. 1 MPa = 1 000 kPa.
    - Programmes d'apprentissage : ils *ne remplacent pas* une vérification complète à l'Eurocode.
  ],
  notations: (
    ([$E I$], [raideur en flexion, kN·m²]),
    ([$K$, $u$, $F$], [raideurs, déplacements et charges de toute la structure]),
    ([$G$], [raideur que retire un effort de compression]),
    ([taux], [effort divisé par résistance : 1,00 est la limite]),
  ),
  definitions: [
    - *Terminal* : fenêtre où l'on tape des commandes.
    - *Programme* : fichier texte que Python lit de haut en bas.
    - *Bibliothèque* : programmes écrits par d'autres, que l'on appelle depuis les siens.
    - *Boucle* : calcul que le programme recommence, en changeant une valeur.
  ],
  versions: versions,
  doc,
)
#codly(number-format: none, display-name: false, display-icon: false, zebra-fill: none, inset: (x: 4pt, y: 1.6pt), radius: 2pt, breakable: true)
#show table: block.with(breakable: false)

#_points-cles[
  - Commander un calcul *par écrit* n'a rien d'exotique : les grands logiciels de structure le font depuis toujours.
  - Deux usages : *vérifier* une valeur connue, ou *chercher* celle qui convient. C'est pour chercher qu'un programme fait gagner du temps.
  - Une fiche par élément (TOML), un tableau pour une liste (CSV). Les formules sont ailleurs.
  - Un programme vaut par ses *contrôles*, pas par sa longueur.
]

= Faire calculer une machine

== Toujours les trois mêmes étapes

#_lettrine[Q][uel que soit le logiciel, un calcul suit le même chemin.] On donne des *données* : une portée, une section, des charges. Un *programme* leur applique des formules. Il rend un *résultat*, que l'on compare à une limite.

Dans un tableur, les trois sont mélangés dans la même feuille. Dans un logiciel à fenêtres, le programme est caché, et les données se saisissent à la souris. Ici, *chaque étape est un fichier que l'on peut lire* (@fig-schema).

#_fig-large(image("images/schema.svg", width: 100%), [Le principe de toute la note. En pointillé, ce qu'un programme fait bien mieux qu'une personne : recommencer.], inset: 5pt) <fig-schema>

== Les grands logiciels se commandent par écrit

Derrière leurs fenêtres, les logiciels de calcul lisent un *fichier texte*. On peut l'écrire soi-même, puis lancer le calcul d'une ligne, dans un terminal. Les informaticiens appellent cela une CLI, pour _command-line interface_ : une interface en lignes de commande.

#_tab(([Logiciel], [Fichier texte], [Commande, pour l'essentiel]), cols: (.95fr, 1fr, 1.45fr),
  [Code_aster @aster], [`etude.comm`], [`run_aster etude.export`],
  [SOFiSTiK @sofistik], [`etude.dat`], [`sps etude.dat`],
  [Nastran], [`etude.bdf`], [`nastran etude.bdf`],
  [Abaqus @abaqus], [`etude.inp`], [`abaqus job=etude`],
  [MATLAB @matlab], [`etude.m`], [`matlab -batch etude`],
  [*Cette note*], [`poutre_bois.toml`], [`python calcul.py poutre_bois.toml`],
)

Le fichier de Code_aster est même écrit *en Python*. Et Nastran, né à la NASA, appelle encore « cartes » les lignes de ses fichiers : à ses débuts, chaque ligne était une carte en carton (@fig-photos). Le carton a disparu, l'écrit est resté.

#let _vu(f, l) = [#image("images/photos/" + f + ".jpg", width: 100%) #text(size: 7.5pt)[#l]]
#_fig-large(grid(columns: (1fr, 1fr, 1fr), gutter: 7pt,
  _vu("cartes", [*a.* Années 1950 : on tape les données, une carte par ligne. Photo : Cushing Memorial Library, Texas A&M, CC BY 2.0, recadrée.]),
  _vu("nastran", [*b.* Une carrosserie lue dans un fichier texte de Nastran. Image : maillage AVL, domaine public.]),
  _vu("nasa", [*c.* 2026, centre spatial Kennedy : une pièce calculée par éléments finis. Photo : NASA, C. Rougelot, domaine public.]),
), [On écrit les données, la machine calcule : rien de nouveau. Images : Wikimedia Commons.], inset: 5pt) <fig-photos>

Pourquoi garder ce vieil usage, quand il existe des fenêtres ? Pour quatre raisons, qui valent aussi pour une simple poutre :

- *Refaire* : le même fichier redonne le même résultat, dans cinq ans ou chez un collègue.
- *Relire* : tout ce qui a été saisi tient dans un texte.
- *Comparer* : d'une version à l'autre, on voit quelle ligne a changé.
- *Répéter* : cent calculs ne demandent pas cent saisies.

== Essayons avec un vrai logiciel

CalculiX est gratuit, et ses fichiers ressemblent à ceux d'Abaqus @calculix. Décrivons-lui une poutre en bois de 4,50 m, sous 4,5 kN/m. Voici la fin du fichier :

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); let l = read("exemples/poutre.inp").replace("\r", "").trim().split("\n"); block(breakable: false, width: 100%, raw(l.slice(l.position(x => x.starts-with("*MATERIAL"))).join("\n"), block: true)) }

Le bois, la section, les appuis, la charge : tout se reconnaît, même sans connaître le logiciel. Une ligne lance le calcul.

#ecran("calculix", [CalculiX calcule la poutre en moins d'un dixième de seconde. Le milieu de sa réponse est coupé.])

#ecran("calculix_resultat", [Le déplacement du point 5, au milieu : 1,51E-02, soit 15,1 mm.])

À la main, la formule de la flèche donne #n(5 * 4.5 * calc.pow(4.5, 4) / 384 / (9e6 * 0.2 * calc.pow(0.22, 3) / 12) * 1000, d: 1) mm. L'écart vient d'une petite déformation que la formule néglige. *La démarche ne sera jamais plus compliquée que cela* : écrire, lancer, lire, comparer.

== La même chose, en petit

*Python* est un langage de programmation gratuit, très enseigné @python. Un programme Python est un fichier texte, que Python lit de haut en bas.

Une *bibliothèque* est un ensemble de programmes déjà écrits, que l'on appelle depuis les siens. `numpy` sait additionner des tableaux de nombres, `scipy` sait chercher une inconnue @scipy. Comme un catalogue de profilés : on ne le refait pas, on s'en sert.

Cette note fournit une petite *boîte à outils* : des fiches de données, et des programmes courts pour une poutre, une section en béton, un poteau, un renfort. Ce n'est pas un logiciel du commerce. Chacun peut la lire en entier, et la corriger.

= Ce que font ces programmes

== Vérifier, ou chercher

*Vérifier*, c'est partir d'une poutre connue et demander : tient-elle ? Un seul calcul suffit. Le résultat est un *taux* : effort divisé par résistance. Sous 1, cela passe.

*Chercher*, c'est partir de la réponse voulue et demander : quelle portée, quelle barre, quel profilé ? Il n'y a pas toujours de formule directe. On essaie une valeur, on regarde, on en essaie une autre.

*Un exemple.* Une poutre en bois de 4,50 m plie trop. Jusqu'où faut-il réduire sa portée ? On recommence le même calcul :

#_tab(([Essai], [Portée, m], [Taux de flèche], [Décision]), cols: (.7fr, 1fr, 1.1fr, 1.3fr), align-corps: center,
  ..R.portees.enumerate().map(((i, x)) => ([#(i + 1)], [#n(x.L)], [#n(x.t, d: 3)], if x.t > 1 [trop : on réduit] else [*passe : on s'arrête*])).flatten())

À la main, quatre essais lassent. Un programme en fait cent, au centimètre près, sans se tromper.

#note[*Trois mots à ne pas confondre.* Recommencer un calcul jusqu'au bon résultat s'appelle une _itération_, ou une boucle. Un calcul _récursif_ est une forme particulière de boucle : un programme qui s'appelle lui-même ; nous n'en avons pas besoin. Une _régression_ cherche la courbe qui passe au plus près de mesures, par exemple l'ouverture d'une fissure relevée chaque mois ; c'est l'affaire de la note « Calculer un pronostic ».]

== Ce qui est calculé, et ce qui ne l'est pas

*La flèche*, c'est-à-dire de combien l'élément plie, n'est pas calculée partout. Pour le bois, elle l'est : c'est souvent elle qui décide. Pour le béton armé, non : il se fissure, sa raideur change le long de la poutre, et le calcul devient long. Le programme n'affiche qu'un repère.

#_tab(([Élément], [Résistance], [Flèche]), titre: [Ce que les programmes calculent], cols: (1fr, 1.25fr, 1.15fr),
  [Poutre en bois], [Flexion, cisaillement], [*Oui*, avec le fluage],
  [Poutre en béton], [Flexion seule], [*Non* : un repère, portée / $d$],
  [Poutrelle continue], [Flexion seule], [*Non*],
  [Poteau], [Charge de flambement], [Sans objet],
  [Poutre en bois renforcée], [Flexion du bois et de l'acier, cisaillement du bois], [*Oui*, avec le fluage],
)

Ne sont jamais calculés : les assemblages, les appuis, l'effort tranchant du béton, le déversement de l'acier, le feu, le séisme. *Un taux sous 1 ne vaut que pour ce qui est écrit sur sa ligne.*

== Ce que cela permet, concrètement

- *Trier* : calculer toutes les poutres d'un relevé, et garder les sondages pour les deux ou trois qui ne passent pas.
- *Choisir* : le profilé le plus léger, les barres qui tiennent dans la largeur.
- *Contrôler* un logiciel, avec un second calcul qui n'en dépend pas.
- *Essayer* sur place : et si la portée tombait à 4 m ?
- *Mesurer un doute* : que devient le taux si le bois est moins bon que prévu ?

= Sept exemples, du plus simple au plus difficile

Aucun programme dans ce chapitre : seulement la question, le croquis, et ce que l'on ferait à la main. Les méthodes sont au chapitre 13.

== Une poutre en bois tient-elle ?

*Données* : une poutre C18 de 20 × 22 cm, 4,50 m de portée. Elle porte 1,5 kN/m en permanence et 3 kN/m d'exploitation.

#croquis("poutre", [Exemple 1. La poutre, à l'échelle, et ses efforts sous les charges majorées. Le moment est tracé du côté tendu.]) <fig-poutre>

*À la main* : trois formules, dix minutes. Le moment vaut $p L^2 slash 8$ = #n(R.bois.M, d: 1) kN·m.

*Résultat* : la résistance suffit (#n(R.bois.taux.Flexion)), mais la poutre *plie trop* (#n(R.bois.taux.at("Flèche, L/250"))). C'est courant en bois.

*Difficulté* : faible. Le papier suffit.

== Vingt poutres, et jusqu'où réduire ?

*Données* : le tableau d'un relevé, une ligne par poutre. *Deux questions* : lesquelles ne passent pas ? À quelle portée faudrait-il les ramener, par exemple avec une jambe de force ?

*À la main* : vingt fois l'exemple 1, puis les essais du 2.1 pour chaque poutre qui ne passe pas.

*Résultat* : pour notre poutre, *4,35 m*. Quinze centimètres se gagnent avec un corbeau ; cinquante, avec un poteau.

*Difficulté* : aucune, mais c'est long, et l'on se trompe en recopiant.

== Combien d'acier dans une poutre en béton ?

*Données* : une poutre de 30 × 50 cm, 5 m de portée. *La question est posée à l'envers* : on connaît le moment, on cherche l'acier.

#croquis("ferraille", [Exemple 3. Béton coupé pour montrer les aciers. À droite, ce que la section subit à la rupture, à la même hauteur pour les deux schémas.]) <fig-ferraille>

*À la main* : trois formules, puis un tableau de barres, puis vérifier qu'elles tiennent dans la largeur.

*Résultat* : il faut #n(1e4 * R.aciers.As) cm². Quatre choix de barres conviennent, de cinq HA14 à deux HA25.

*Difficulté* : moyenne. Le choix des barres est une recherche dans une table.

== Une poutre sur quatre appuis

*Données* : trois travées de 4, 5 et 4 m, 10 kN/m. Les travées s'aident : aucune formule simple ne donne les moments.

#croquis("continue", [Exemple 4. Chaque réaction est le saut de l'effort tranchant à l'appui.]) <fig-continue>

*À la main* : plusieurs équations à résoudre ensemble. Une heure, avec l'habitude.

*Résultat* : 20,5 kN·m sur les appuis, 10,7 au milieu de la travée centrale.

*Ce qu'il dit en diagnostic.* Sur les appuis, le *dessus* est tendu. Si les aciers du haut manquent, la poutre s'y fissure et se comporte comme trois poutres séparées : le moment au milieu passe de 10,7 à 31,3 kN·m.

*Difficulté* : forte à la main, nulle pour une machine.

== Un poteau rouillé au milieu

*Données* : un poteau de 3 m, articulé aux deux bouts. La rouille a divisé sa raideur par quatre, sur 30 cm. Sous quelle charge flambe-t-il ?

#_fig(image("images/croquis_poteau.svg", width: 100%), [Exemple 5. Droit, puis flambé. Flèche exagérée : 20 cm.], inset: 4pt) <fig-poteau>

*À la main* : la formule d'Euler ne connaît que les poteaux réguliers. Celui-ci n'en est pas un.

*Résultat* : une zone d'un dixième de la hauteur fait perdre #pct(1 - R.flambement.at(1) / R.flambement.at(0)) de la charge critique. Au milieu, c'est le pire endroit.

*Difficulté* : hors de portée à la main.

== Quel profilé pour soulager une poutre ?

*Données* : la même poutre en bois, mais sur 5,50 m. Elle plie deux fois trop (#n(R.renfort.seule.at("Flèche, L/250"))) et ne résiste plus (#n(R.renfort.seule.Flexion)). On glisse dessous un profilé en acier, d'un appui à l'autre. Il reste 15 cm de passage.

#croquis("renfort", [Exemple 6. Élévation à l'échelle ; la coupe est cinq fois plus grande.]) <fig-renfort>

*L'idée.* Bois et acier plient ensemble. Chacun porte donc selon sa raideur $E I$ : le plus raide prend le plus. Et cela change avec le temps. Le bois flue, il s'assouplit, et il *se décharge sur l'acier* : de #pct(R.renfort.part_acier), la part de l'acier passe à #pct(R.renfort.part_acier_fluage).

*À la main* : pour chaque profilé du catalogue, quatre vérifications. Et chacun a son poids, qui s'ajoute à la charge.

*Résultat* : un *#R.renfort.choisi.nom*, au #(R.renfort.essayes)#super[e] essai. L'IPE 160, plus léger, suffirait aussi (#n(R.renfort.ipe160.at("Flèche, L/250"))), mais il est trop haut d'un centimètre.

#warn[*C'est une première approche, à affiner.* Le programme choisit un profilé, rien de plus. Une barre de 5,50 m entre rarement d'un seul tenant : il faut alors une *éclisse*, avec ses boulons. Si l'on préfère des *moises*, deux profilés serrés de part et d'autre, s'ajoutent les boulons qui traversent le bois, et l'affaiblissement de leurs trous. Ces fixations décident souvent du projet, plus que le profilé. Restent aussi les appuis dans le mur, le déversement, le feu, et l'*étaiement* : sans lui, l'acier ne reprend que les charges ajoutées après sa pose.]

*Difficulté* : forte. Une recherche dans une table, avec plusieurs critères à la fois.

== Et si l'on connaît mal le bois ?

*Données* : une poutre de 4,20 m, mais sa hauteur, sa charge et sa résistance ne sont connues qu'à peu près. On tire *vingt mille* poutres possibles, et l'on compte celles qui ne passent pas.

#_fig(image("images/histogramme.svg", width: 100%), [Exemple 7. Taux de travail des vingt mille tirages.], inset: 5pt) <fig-histo>

*À la main* : impossible.

*Résultat* : avec les valeurs moyennes, le taux est de #n(R.doutes.moyen). Mais #pct(R.doutes.trop) des tirages dépassent 1. Et la hauteur, *que l'on croyait bien connue*, explique à elle seule #pct(R.doutes.r2.h) de l'écart. Le prochain geste utile n'est pas un essai de bois : c'est un mètre, en dix points.

#warn[Ces #pct(R.doutes.trop) *ne sont pas une probabilité de ruine*. Les charges sont déjà majorées et les résistances réduites. Les écarts choisis sont des hypothèses : 5 mm sur la hauteur, 10~% sur la charge, 15~% sur la résistance.]

= Lesquels confier à un programme ?

Écrire un programme prend du temps, et le contrôler aussi. Reprenons les sept exemples.

#_tab(([Exemple], [Ce qui est difficile], [Mieux vaut]), cols: (1.05fr, 1.3fr, 1fr),
  [1. Une poutre], [Rien], [le *papier*, ou le site CalcDiag],
  [2. Vingt poutres, portée à trouver], [Répéter, puis *chercher*], [un *programme*],
  [3. Aciers], [*Chercher* dans une table de barres], [un *programme*, même sur téléphone],
  [4. Quatre appuis], [Résoudre des équations], [un *programme*, ou un logiciel],
  [5. Poteau rouillé], [Aucune formule], [un *programme*],
  [6. Renfort], [*Chercher* dans un catalogue, avec quatre critères], [un *programme*, pour dégrossir],
  [7. Doutes], [Vingt mille calculs], [un *programme*],
)

*À réserver aux programmes* : les calculs où l'on *cherche*. Une boucle qui avance pas à pas (la portée, 2), un choix dans une table (les barres, 3 ; le profilé, 6), une inconnue à l'intérieur d'une équation (le béton, 13.2).

*À ne pas leur confier :*

#_tab(([Cas], [Mieux vaut]), cols: (1.3fr, 1fr),
  [Un tableau que l'autre modifiera], [un tableur],
  [Un bâtiment entier, le séisme, des plans], [un logiciel du commerce, contrôlé par un programme],
  [Un assemblage, une éclisse], [la norme ou un logiciel spécialisé : trop de cas],
  [Une section ou un matériau inconnu], [une mesure : aucun calcul ne la remplace],
  [Personne pour relire], [un outil déjà contrôlé],
)

#_a-retenir(titre: "Trois questions pour trancher")[Vais-je refaire ce calcul au moins trois fois ? Est-ce que je *cherche* une valeur, plutôt que d'en vérifier une ? Ai-je besoin d'un second avis ? Un seul « oui » suffit. Trois « non » : prendre un papier.]

= Installer

== Sur un ordinateur

Le *terminal* est la fenêtre où l'on tape des commandes. Sous Windows : clic droit dans le dossier, « Ouvrir dans le terminal ».

+ Installer Python depuis #link("https://www.python.org")[python.org]. Cocher « Add python.exe to PATH ».
+ Copier le dossier `exemples` de la note, et y ouvrir un terminal.
+ Installer les bibliothèques : `pip install numpy scipy pytest`.
+ Vérifier :

#ecran("installation", [Contrôle de l'installation. Le signe `>` attend une commande ; la ligne suivante est la réponse.])

Puis lancer le premier calcul, celui de l'exemple 1 :

#ecran("poutre", [On tape trois mots : le langage, le programme, la fiche de données.])

#note[Pour une affaire, noter les versions des bibliothèques (`pip freeze > versions.txt`). Elles changent ; le calcul doit pouvoir être refait dans cinq ans.]

== Sur un téléphone

Deux programmes n'emploient que Python lui-même, sans bibliothèque : `aciers.py` et `renfort.py`. Ils sont faits pour un téléphone, *sans réseau* une fois l'application installée.

+ Installer une application : Pydroid~3 sur Android @pydroid, a-Shell sur iPhone @ashell. Il faut Python 3.11 ou plus récent.
+ Copier dans un même dossier le programme, `donnees.py`, sa fiche, et `catalogue_acier.csv` pour le renfort.
+ Ouvrir la fiche, changer les valeurs.
+ Dans le terminal de l'application, aller dans ce dossier et lancer, par exemple, `python aciers.py poutre_ba.toml`.

L'avantage sur un tableur, debout devant la poutre : on change un nombre dans un texte au lieu de viser des cases au doigt, et l'on n'écrase pas une formule sans le voir.

= Écrire les données

*Une règle, pour toute la note :*

#_tab(([Ce que l'on décrit], [Format], [Fichiers]), cols: (1.25fr, .95fr, 1.3fr),
  [*Un* élément : sa fiche], [TOML], [`poutre_bois.toml`, `poutre_ba.toml`, `continue.toml`, `renfort.toml`],
  [*Une liste* d'éléments semblables, un catalogue], [CSV, un tableau], [`poutres.csv`, `catalogue_acier.csv`],
)

Les deux sont des fichiers texte. Un CSV s'ouvre aussi dans Excel, pratique pour saisir un relevé. Une fiche TOML accepte des remarques, pratique pour dire *d'où vient* chaque valeur.

== La fiche d'un élément

#fichier("poutre_bois.toml")

- Entre crochets, *un titre*, qui range les valeurs.
- Après `#`, *une remarque*, que le programme ignore : mesuré, ou supposé ?
- La virgule décimale est un *point*. Les `_` aident à lire les grands nombres.
- *Tout est en m, kN et kPa.* Un bois C18 résiste à 18 MPa : on écrit `18_000`.

Une valeur oubliée ou mal orthographiée *arrête* le calcul, avec son nom dans le message. Mieux vaut un arrêt qu'un zéro silencieux.

== Le tableau d'une liste

Première ligne : les titres. Ensuite, une ligne par poutre, les valeurs séparées par des virgules.

#fichier("poutres.csv")

Le catalogue a la même forme. Il garde les unités des fabricants, écrites dans les titres ; le programme les convertit, une seule fois, en le lisant.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); block(breakable: false, width: 100%, raw(read("exemples/catalogue_acier.csv").replace("\r", "").split("\n").slice(0, 5).join("\n") + "\n...", block: true)) }

= Écrire les calculs

== Lire un programme, sans être programmeur

Il suffit de reconnaître huit signes.

#_tab(([On lit], [Cela veut dire]), cols: (1fr, 1.7fr),
  [`M = p * L**2 / 8`], [Calculer, et ranger le résultat sous le nom M. `*` multiplie, `**2` met au carré],
  [`# bras de levier`], [Une remarque, pour le lecteur],
  [`def verifier(p):`], [Début d'une recette nommée « verifier », qui a besoin de p],
  [`return taux`], [La recette rend ce résultat],
  [`if t > 1:`], [Si t dépasse 1, faire ce qui est décalé en dessous],
  [`for p in profils:`], [Pour chaque profilé de la liste, faire ce qui est décalé],
  [`while t > 1:`], [Tant que t dépasse 1, recommencer],
  [`from x import y`], [Aller chercher l'outil y dans le fichier x],
)

Le *décalage* vers la droite compte : il montre ce qui appartient à la recette, au « si » ou au « pour chaque ».

== Taper un calcul, ligne par ligne

Le plus simple, pour commencer : charger la fiche, et taper les formules. L'option `-i` laisse Python ouvert.

#ecran("session", [Les données viennent de la fiche, les calculs sont tapés. Après `>>>`, ce que l'on tape ; en dessous, la réponse.])

On retrouve l'exemple 1 : #n(R.bois.M) kN·m, et un taux de #n(R.bois.taux.Flexion). `quit()` referme Python.

*Et si ?* On change une valeur, et l'on redemande. La fiche, elle, ne bouge pas.

#ecran("essais", [La portée ramenée à 4,35 m, puis la portée d'origine avec 1 cm de hauteur en plus : les deux suffisent.])

Un centimètre de hauteur vaut ici quinze centimètres de portée : la hauteur entre au cube dans la raideur. Une raison de plus de bien la mesurer.

== Garder le calcul dans un programme

La ligne de commande *ne laisse pas de trace*. Un calcul à garder s'écrit dans un fichier. Voici celui de la poutre en bois, avec les vérifications de l'Eurocode 5 @ec5 :

#code("poutre.py", "def verifier", none)

Chaque ligne se relit à voix haute : le moment vaut charge × portée² / 8 ; la contrainte, moment sur module de flexion.

`calcul.py` fait le lien : il lit la fiche, regarde le type de l'élément, et appelle la bonne vérification.

#ecran("calcul", [Trois éléments, trois fiches, un seul programme. Chacun n'affiche que ce qu'il vérifie (2.2).])

#fichier("poutre_ba.toml")

#fichier("continue.toml")

= Écrire les recherches

C'est ici que les programmes se remboursent. Trois recherches, de la plus simple à la plus complète.

== Pas à pas : la portée

Réduire la portée d'un centimètre, *tant que* la poutre ne passe pas. Toute la recherche tient dans deux lignes :

#code("lot.py", "def portee_maximale", "if __name__")

Le reste du programme lit `poutres.csv` et trie les poutres, de la pire à la meilleure.

#ecran("lot", [Exemple 2. La cause, et la portée à laquelle il faudrait ramener la poutre.])

== Dans une table : les barres

L'acier nécessaire se calcule directement. $mu$ dit si le béton est assez gros, $z$ est le bras de levier, $A_s$ la section d'acier @ec2 :

$ mu = M / (b d^2 f_"cd") quad z = d / 2 (1 + sqrt(1 - 2 mu)) quad A_s = M / (z f_"yd") $ <eq-as>

Puis le programme essaie *chaque diamètre*, et garde ceux qui tiennent dans la largeur.

#code("aciers.py", "def section_acier", "if __name__")

#ecran("aciers", [Exemple 3. Quatre façons de ferrailler la même poutre.])

*Sur l'existant, le résultat se lit à l'envers.* Il faut #n(1e4 * R.aciers.As) cm², et la poutre a trois HA20, soit 9,42 cm². En flexion, elle supporte donc que la rouille ramène ses barres de 20 à #n(1000 * R.aciers.phi, d: 1) mm. Un pied à coulisse sur une barre dégagée donne la réponse sur place.

#warn[*La flexion seule ne fait pas un ferraillage.* Restent les cadres, l'ancrage aux appuis, l'enrobage, la fissuration, et la flèche. Le programme affiche un repère, portée / $d$ de 14 au plus pour une poutre simple très chargée ; au-delà, il faut la calculer.]

== Dans un catalogue, avec plusieurs critères : le renfort

La fiche dit ce que l'on veut soulager, et la place dont on dispose :

#fichier("renfort.toml")

Une première recette partage la charge entre le bois et l'acier, et rend quatre taux :

#code("renfort.py", "def partager", "def chercher")

Une seconde parcourt le catalogue, *du plus léger au plus lourd*. Trop haut : au suivant. Dès que le pire des quatre taux passe sous 1, elle s'arrête.

#code("renfort.py", "def chercher", "if __name__")

#ecran("renfort", [Exemple 6. Le premier qui passe est le plus léger possible. À chaque essai, la cause du refus.])

*Ce que la liste apprend.* C'est toujours la flèche qui refuse, jamais la résistance de l'acier. Un acier plus résistant ne changerait donc rien : il faut de la *raideur*. À l'avant-dernier essai, il ne manque que 2~% : en parler avant de commander plus lourd.

Pour un autre catalogue, on ajoute des lignes au fichier CSV. Le programme ne change pas.

= Contrôler

Un programme qui tourne n'est pas un programme juste. Quatre contrôles, du plus rapide au plus lent.

+ *L'ordre de grandeur*, à la main, avant de lancer.
+ *L'équilibre* : la somme des réactions égale les charges.
+ *Un cas connu* : sans acier, le programme de renfort doit redonner la poutre en bois seule.
+ *Un second chemin* : une autre méthode, un autre logiciel.

== Contrôler un logiciel en une minute

Le second chemin marche dans les deux sens. Un logiciel rend des dizaines de pages : on y prend *un* moment, et on le refait à part. Supposons qu'il annonce 24,8 kN·m pour la poutre de l'exemple 1.

#ecran("rapide", [Le moment du logiciel, divisé par le nôtre. Une ligne, sans fichier.])

Le rapport n'est pas quelconque, et c'est lui qui renseigne :

#_tab(([Logiciel / à la main], [À chercher d'abord]), cols: (.75fr, 1.6fr),
  [1,00], [Rien : les deux calculs se confirment],
  [1,35 à 1,5], [Charges majorées deux fois],
  [0,67 à 0,74], [Charges non majorées, ou bouts encastrés ($p L^2 slash 12$)],
  [0,5 ou 2], [Largeur de plancher portée : un seul côté, ou les deux],
  [4], [Console au lieu de deux appuis ($p L^2 slash 2$)],
  [1 000], [Unités : N et kN, kPa et MPa],
)

Si les deux calculs s'accordent, *les données restent à vérifier* : une portée fausse donne deux fois le même résultat faux.

== Faire contrôler les programmes par un programme

Un *test* compare un résultat à une valeur connue autrement. Avec pytest @pytest, les tests se relancent en une seconde.

#code("test_poutres.py", "def test_deux", "def test_raideur")

#ecran("tests", [Un point par test réussi.])

Changeons un seul signe dans `continue_.py` : le dernier `-L / 6` de la ligne des charges devient #box[`L / 6`].

#ecran("tests_erreur", [Deux tests tombent : ceux qui comparent un moment à un cas connu. Les autres, équilibre compris, ne voient rien.])

*L'équilibre reste parfait alors que le moment sur appui est faux* : nul, au lieu de −31,25 kN·m. Seuls les cas connus l'ont montré.

#_a-retenir[Écrire le test *avant* de faire confiance au programme. Le jour où l'on change une ligne, il dit si l'on a cassé autre chose.]

= Du calcul au rapport

Recopier un résultat à la main, c'est se tromper un jour. Le programme écrit ses résultats dans un fichier, et le document les lit. Cette note est faite ainsi : les extraits de programme et presque tous les résultats viennent des fichiers.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); set block(breakable: false); raw("# ecrire.py\nimport json\nfrom calcul import taux\nfrom donnees import charger\nt = taux(charger(\"poutre_bois.toml\"))\nwith open(\"resultats.json\", \"w\", encoding=\"utf-8\") as f:\n    json.dump(t, f, ensure_ascii=False)", lang: "python", block: true); raw("// rapport.typ\n#let r = json(\"resultats.json\")\nTaux en flexion : #calc.round(r.Flexion, digits: 2)", lang: "typst", block: true) }

= Erreurs courantes

#_tab(([Symptôme], [Cause], [Remède]), cols: (1fr, 1.1fr, 1.2fr),
  [Résultat mille fois trop grand], [MPa et kPa mélangés], [Une seule unité, écrite à côté de chaque donnée],
  [`TOMLDecodeError`], [Souvent, une virgule décimale], [Écrire `4.50`],
  [`has no attribute 'portee'`], [Valeur oubliée ou mal écrite dans la fiche], [Corriger le nom],
  [« No module named… »], [Bibliothèque absente], [`pip install`, puis son nom],
  [`Singular matrix`], [Structure mal tenue], [Compter les appuis],
  [Résultat qui change avec le découpage], [Trop peu de tronçons (13.4)], [Doubler jusqu'à ce qu'il se stabilise],
)

= Et après

- *Portiques, plaques* : la bibliothèque Pynite @pynite, gratuite, calcule en trois dimensions. L'essayer d'abord sur un cas connu : le signe de ses moments est l'inverse du nôtre. `avec_pynite.py` refait l'exemple 4 et trouve les mêmes valeurs.
- *Arcs, voûtes, cheminées* : la note « Théorie de la maçonnerie », dont les calculs sont aussi en Python.
- *Signer* : un programme n'a pas de responsabilité. Garder avec la note de calcul le programme, ses données, ses tests et les versions.

= Pour aller plus loin : les méthodes

Ce chapitre explique ce que les programmes ont dans le ventre. On peut s'en servir sans l'avoir lu ; pas les modifier.

== La poutre : trois formules

*La charge de calcul.* Les charges permanentes sont majorées de 35~%, les charges d'exploitation de 50~% : $p = 1,35 times 1,5 + 1,5 times 3$ = 6,53 kN/m.

*L'effort tranchant.* Chaque appui reçoit la moitié de la charge, $p L slash 2$ = 14,7 kN. En s'éloignant de l'appui, l'effort tranchant baisse de $p$ à chaque mètre. Il est nul au milieu.

*Le moment* additionne l'effort tranchant depuis l'appui : c'est l'aire du triangle bleu de la @fig-poutre.

$ M = 1/2 times L / 2 times (p L) / 2 = (p L^2) / 8 $ <eq-m>

*La flèche* additionne deux fois les courbures $M slash (E I)$. Il en sort la portée à la puissance quatre :

$ f = 5 / 384 (p L^4) / (E I) $ <eq-f>

Elle se calcule avec les charges *réelles*, non majorées : elle gêne, elle ne fait pas tomber. Le fluage l'augmente ensuite de 60~% sous la charge permanente.

== Le béton : couper en tranches

Les formules du 8.2 supposent une section rectangulaire. Couper la section en tranches évite cette supposition.

*L'idée tient en trois phrases.* Une section plane reste plane : les déformations varient en ligne droite. Chaque matériau répond à sa déformation par une contrainte. La compression du béton et la traction de l'acier doivent se valoir.

+ Supposer la hauteur comprimée $x$.
+ En déduire le raccourcissement de chaque tranche, puis sa contrainte.
+ Additionner. Si la somme n'est pas nulle, changer $x$ : c'est encore une *recherche*. La fonction `brentq` de scipy s'en charge, si on lui donne deux valeurs qui encadrent la solution.

#code("section_ba.py", "def moment_resistant", "if __name__")

#_fig(image("images/section.svg", width: 100%), [Poutre de 30 × 50 cm, 9,42 cm² d'acier. Ici 25 tranches ; 400 dans le calcul.], inset: 5pt) <fig-section>

#ecran("section", [Comparaison avec la formule directe : 0,3~% d'écart.])

Ici, $x$ = #u10(R.section.x) cm. L'acier s'allonge cinq fois plus qu'il n'en faut pour plastifier : il s'étire, et la poutre se fissure *avant* que le béton n'éclate. C'est la rupture que l'on cherche, celle qui prévient. Pour une section en T ou un acier rouillé d'un côté, *on change une ligne*, pas de théorie.

== La poutre continue : découper, assembler

C'est la méthode de tous les logiciels de structure.

+ *Découper* en tronçons. Chaque bout a une flèche et une rotation.
+ *Écrire la raideur* de chaque tronçon : quels efforts pour déplacer un bout de 1 ?
+ *Assembler* : là où deux tronçons se touchent, leurs raideurs s'ajoutent.
+ *Appuyer* : aux appuis, la flèche est nulle ; on retire ces lignes.
+ *Résoudre* $K u = F$, puis revenir aux efforts.

#_fig(image("images/croquis_troncon.svg", width: 100%), [Un tronçon et ses quatre déplacements. Exagérés.], inset: 5pt) <fig-troncon>

Un tableau de 4 × 4 nombres relie les quatre déplacements aux quatre efforts, la *matrice de raideur* :

$ K = (E I) / L^3 mat(12, 6 L, -12, 6 L; 6 L, 4 L^2, -6 L, 2 L^2; -12, -6 L, 12, -6 L; 6 L, 2 L^2, -6 L, 4 L^2) $ <eq-k>

*Comment la lire.* Une colonne donne les efforts à appliquer pour déplacer *un seul* bout de 1, les autres étant bloqués. Trois contrôles à l'œil : la matrice est symétrique ; les lignes 1 et 3 s'annulent, car le tronçon est en équilibre ; lever les deux bouts d'autant ne demande aucun effort.

#code("continue_.py", "def element", "if __name__")

#ecran("continue", [Exemple 4. La dernière ligne contrôle l'équilibre.])

== Le poteau : une raideur qui s'en va

La compression *retire* de la raideur. Le poteau flambe quand il n'en reste plus : on cherche le plus petit $P$ pour lequel $K - P G$ ne résiste plus à une certaine forme. C'est un problème de valeurs propres, que scipy résout en une ligne.

#ecran("flambement", [Exemple 5. Poteau sain, selon le nombre de tronçons, puis rouillé.])

*Le découpage compte.* Avec un seul tronçon, on se trompe de 22~%, et du mauvais côté : le poteau paraît plus fort. Avec quatre, l'erreur tombe à 0,05~%. La règle vaut partout : *doubler le nombre de tronçons, et vérifier que le résultat ne bouge plus*.

#_fig(image("images/modes.svg", width: 100%), [Forme du flambement. La rouille divise la raideur par quatre sur 30 cm.], inset: 5pt) <fig-modes>

#note[La charge critique n'est pas la résistance. Un vrai poteau n'est pas droit : il faut encore la courbe de flambement de l'Eurocode, comme sur les pages Poteau du site.]

== Le renfort : partager selon la raideur

Deux poutres l'une contre l'autre ont la même flèche. D'après l'équation de la flèche (13.1), chacune porte donc une charge proportionnelle à son $E I$ :

$ p_"acier" / p = (E I)_"acier" / ((E I)_"acier" + (E I)_"bois") $ <eq-part>

Avec le temps, le bois se comporte comme s'il était 1,6 fois plus souple : $(E I)_"bois"$ est divisé par 1,6. On vérifie donc *le bois au début*, quand il porte le plus, et *l'acier à la fin*. La flèche additionne les deux périodes : charge durable avec le bois assoupli, charge passagère avec le bois raide.

Le calcul suppose que les deux se touchent partout, sans être liés : ils plient ensemble, mais *glissent* l'un sur l'autre. Liés par des boulons qui empêcheraient ce glissement, ils seraient plus raides ; ces boulons se calculent alors, et le bois autour d'eux.

#heading(numbering: none)[Références]

#set text(size: 8pt)
#set par(first-line-indent: 0pt)
#bibliography("references.yml", style: "francais.csl", title: none)

#metadata((
  titre: "Calculer une structure avec Python", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: versions.last().version,
sujet: "Commander un calcul par écrit : à quoi cela sert, sept exemples, puis la pratique pas à pas.", mots_cles: ("Python", "calcul de structure", "Pynite", "flambement", "tests"),
)) <pdfmeta>
