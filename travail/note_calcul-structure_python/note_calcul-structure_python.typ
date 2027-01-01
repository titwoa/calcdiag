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
// Un fichier d'exemples/, légendé par son nom ; extrait : les lignes à garder
#let fichier(nom, legende, extrait: l => l) = {
  let l = extrait(read(if nom.starts-with("donnees/") { nom } else { "exemples/" + nom }).replace("\r", "").trim().split("\n"))
  figure({ show raw: set text(font: "Victor Mono", size: 6.1pt); set align(left); block(breakable: false, width: 100%, raw(l.join("\n"), lang: if nom.ends-with(".toml") { "toml" } else if nom.ends-with(".md") { "md" }, block: true)) }, kind: image, caption: [Fichier #text(style: "normal", raw(nom.split("/").last())) : #legende])
}
#let _sans-objet(l) = l.slice(0, 1) + l.slice(l.position(x => x == "") + 1)   // la partie [objet], montrée une fois au 6.1
#let croquis(nom, legende) = _fig-large(image("images/croquis_" + nom + ".svg", width: 100%), legende, inset: 5pt)
#let ecran(nom, legende) = _fig(image("images/captures/" + nom + ".png", width: 100%), legende, inset: 0pt)

#let auteur = "OLT"
#let versions = (
  (version: "A", date: "01-01-2027", auteur: auteur, modifications: "Première édition. Chercher une portée, une section, des barres ou un renfort par essais successifs : principe, cinq exemples avec leurs croquis Rhino, dossier de calcul type (fiches, catalogues, programmes, fiches de calcul à imprimer), contrôles, puis passage au site CalcDiag. Programmes lancés et captures prises avec Python 3.13, pytest 9, CalculiX 2.21 et le site CalcDiag."),
)

#show: doc => note_technique_mdl(
  titre: "Calculer une structure avec Python",
  sous-titre: "Chercher une portée, une section ou un renfort par essais successifs, sans être informaticien ; puis passer à CalcDiag",
  axe: "Calcul et programmes", ref: "CD-T-02", revision: versions.last().version, date: versions.last().date, auteur: auteur,
  mots-cles: ("Python", "ligne de commande", "recherche par itération", "prédimensionnement", "renfort", "béton armé", "bois"),
  keywords: ("Python", "command line", "iterative search", "preliminary sizing", "strengthening", "reinforced concrete", "timber"),
  resume: [
    Quelle section pour cette solive ? Quel profilé sous cette poutre ? Souvent, aucune formule ne répond : on essaie, on vérifie, on recommence. *C'est ce qu'un petit programme fait le mieux.* Cette note montre comment l'écrire avec Python, pour des lecteurs qui n'ont jamais programmé. Elle part des grands logiciels, qui se commandent eux aussi par écrit, puis donne cinq exemples, un dossier de calcul prêt à copier et les contrôles à faire. Les programmes restent courts : des vérifications simples et rapides. *L'étape suivante est le site CalcDiag*, qui vérifie aussi les appuis, les boulons et l'éclisse, et s'ouvre sur un téléphone.
  ],
  abstract: [Which joist, which steel section under this beam? There is often no direct formula: try, check, start again. This note shows readers who have never programmed how short Python programs carry out such iterative searches, with five examples, a ready-made calculation folder and the checks to run. The next step is the CalcDiag website, which also checks supports, bolts and splices. Every screenshot comes from an actual run.],
  hypotheses: [
    - Éléments simples : *deux appuis*, charge répartie.
    - Unités : *kN, m, kPa* partout. 1 MPa = 1 000 kPa.
    - Programmes d'apprentissage : ils *ne remplacent pas* une vérification complète à l'Eurocode.
  ],
  notations: (
    ([$E I$], [raideur en flexion, kN·m²]),
    ([$M$, $A_s$], [moment ; section d'acier tendu]),
    ([$d$], [hauteur utile : du haut aux aciers]),
    ([taux], [effort divisé par résistance : 1,00 est la limite]),
  ),
  definitions: [
    - *Terminal* : fenêtre où l'on tape des commandes.
    - *Programme* : fichier texte que Python lit de haut en bas.
    - *Itération*, ou boucle : calcul que le programme recommence, en changeant une valeur.
  ],
  versions: versions,
  doc,
)
#codly(number-format: none, display-name: false, display-icon: false, zebra-fill: none, inset: (x: 4pt, y: 1.6pt), radius: 2pt, breakable: true)
#show table: block.with(breakable: false)

#_points-cles[
  - Python sert ici à *chercher une dimension* : il essaie, vérifie, recommence.
  - Une fiche par élément (TOML), un tableau pour une liste (CSV). Chaque calcul donne une *fiche à imprimer*.
  - Un programme vaut par ses *contrôles*, pas par sa longueur.
  - Dès qu'il y a des boulons, des appuis ou un doute, *passer à CalcDiag*.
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
  [*Cette note*], [`poutre.toml`], [`python verifier.py poutre.toml`],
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

#fichier("fiches/poutre.inp", extrait: l => l.slice(l.position(x => x.starts-with("*MATERIAL"))), [la poutre décrite pour CalculiX, fin du fichier. Les lignes qui commencent par `*` sont des ordres, les autres des valeurs.])

Le bois, la section, les appuis, la charge : tout se reconnaît, même sans connaître le logiciel. Une ligne lance le calcul.

#ecran("calculix", [CalculiX calcule la poutre en moins d'un dixième de seconde. Le milieu de sa réponse est coupé.])

#ecran("calculix_resultat", [Le déplacement du point 5, au milieu : 1,51E-02, soit 15,1 mm.])

À la main, la formule de la flèche donne #n(5 * 4.5 * calc.pow(4.5, 4) / 384 / (9e6 * 0.2 * calc.pow(0.22, 3) / 12) * 1000, d: 1) mm. L'écart vient d'une petite déformation que la formule néglige. *La démarche ne sera jamais plus compliquée que cela* : écrire, lancer, lire, comparer.

== La même chose, en petit

*Python* est un langage de programmation gratuit, très enseigné @python. Un programme Python est un fichier texte, que Python lit de haut en bas.

Cette note fournit une petite *boîte à outils* : des fiches de données, des catalogues, et des programmes courts pour une poutre, une dalle, un renfort. Ils n'emploient que Python, sans rien d'autre à installer. Chacun peut les lire en entier, et les corriger.

= Ce que font ces programmes

== Vérifier, ou chercher

*Vérifier*, c'est partir d'une poutre connue et demander : tient-elle ? Un seul calcul suffit. Le résultat est un *taux* : effort divisé par résistance. Sous 1, cela passe.

*Chercher*, c'est partir de la réponse voulue et demander : quelle portée, quelle barre, quel profilé ? Il n'y a pas toujours de formule directe. On essaie une valeur, on regarde, on en essaie une autre.

*Un exemple.* Une poutre en bois de 4,50 m plie trop. Jusqu'où faut-il réduire sa portée ? On recommence le même calcul :

#_tab(([Essai], [Portée, m], [Taux de flèche], [Décision]), cols: (.7fr, 1fr, 1.1fr, 1.3fr), align-corps: center,
  ..R.portees.enumerate().map(((i, x)) => ([#(i + 1)], [#n(x.L)], [#n(x.t, d: 3)], if x.t > 1 [trop : on réduit] else [*passe : on s'arrête*])).flatten())

À la main, quatre essais lassent. Un programme en fait cent, au centimètre près, sans se tromper.

#note[*Le mot juste.* Recommencer un calcul jusqu'au bon résultat s'appelle une _itération_. Pour un câble ou une voûte, les ingénieurs cherchent ainsi une forme entière ; ils disent _form finding_. Ici, la même démarche sert à trouver *une dimension* : une portée, une section, un profilé.]

== Ce qui est calculé, et ce qui ne l'est pas

*La flèche*, c'est-à-dire de combien l'élément plie, n'est pas calculée partout. Pour le bois, elle l'est : c'est souvent elle qui décide. Pour le béton armé, non : il se fissure, sa raideur change le long de la poutre, et le calcul devient long. Pour la poutre, le programme affiche un repère, portée / $d$.

#_tab(([Élément], [Résistance], [Flèche]), titre: [Ce que les programmes calculent], cols: (1fr, 1.25fr, 1.15fr),
  [Poutre en bois], [Flexion, cisaillement], [*Oui*, avec le fluage],
  [Poutre ou dalle en béton], [Flexion seule], [*Non*],
  [Poutre en bois renforcée], [Flexion du bois et de l'acier, cisaillement du bois], [*Oui*, avec le fluage],
)

Ne sont jamais calculés : les assemblages, les appuis, l'effort tranchant du béton, le déversement de l'acier, le feu, le séisme. *Un taux sous 1 ne vaut que pour ce qui est écrit sur sa ligne.*

== Ce que cela permet, concrètement

- *Choisir* : la section de bois la plus économe, le profilé le plus léger, les barres qui tiennent dans la largeur.
- *Trier* : calculer toutes les poutres d'un relevé, et garder les sondages pour celles qui ne passent pas.
- *Essayer* : et si la portée tombait à 4 m ?
- *Contrôler* un logiciel, avec un second calcul qui n'en dépend pas.

= Cinq exemples, du plus simple au plus difficile

Aucun programme dans ce chapitre : seulement la question, le croquis, et ce que l'on ferait à la main. Les formules sont au chapitre 13.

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

== Quelle section pour une solive ?

*Données* : une portée de 4 m, une solive tous les 50 cm, un plancher de logement. *On cherche la section.*

*À la main* : trois vérifications par section, flexion, cisaillement et flèche. Et trente-huit sections dans le commerce.

*Résultat* : 50 × 200 mm, en C24. C'est celle qui passe avec le moins de bois.

*Difficulté* : moyenne. Chaque essai est facile ; c'est leur nombre qui lasse.

== Quel profilé pour soulager une poutre ?

*Données* : la même poutre en bois, mais sur 5,50 m. Elle plie deux fois trop (#n(R.renfort.seule.at("Flèche, L/250"))) et ne résiste plus (#n(R.renfort.seule.Flexion)). On glisse dessous un profilé en acier, d'un appui à l'autre. Il reste 15 cm de passage.

#croquis("renfort", [Exemple 5. Élévation à l'échelle ; la coupe est cinq fois plus grande.]) <fig-renfort>

*L'idée.* Bois et acier plient ensemble. Chacun porte donc selon sa raideur $E I$ : le plus raide prend le plus. Et cela change avec le temps. Le bois flue, il s'assouplit, et il *se décharge sur l'acier* : de #pct(R.renfort.part_acier), la part de l'acier passe à #pct(R.renfort.part_acier_fluage).

*À la main* : pour chaque profilé du catalogue, quatre vérifications. Et chacun a son poids, qui s'ajoute à la charge.

*Résultat* : un *#R.renfort.choisi.nom*, au #(R.renfort.essayes)#super[e] essai. L'IPE 160, plus léger, suffirait aussi (#n(R.renfort.ipe160.at("Flèche, L/250"))), mais il est trop haut d'un centimètre.

#warn[*C'est une première approche, à affiner.* Le programme choisit un profilé, rien de plus. Une barre de 5,50 m entre rarement d'un seul tenant : il faut alors une *éclisse*, avec ses boulons. Si l'on préfère des *moises*, deux profilés serrés de part et d'autre, s'ajoutent les boulons qui traversent le bois, et l'affaiblissement de leurs trous. Ces fixations décident souvent du projet, plus que le profilé. Restent aussi les appuis dans le mur, le déversement, le feu, et l'*étaiement* : sans lui, l'acier ne reprend que les charges ajoutées après sa pose.]

*Difficulté* : forte. Une recherche dans une table, avec plusieurs critères à la fois.

= Lesquels confier à un programme ?

Écrire un programme prend du temps, et le contrôler aussi. Reprenons les cinq exemples.

#_tab(([Exemple], [Ce qui est difficile], [Mieux vaut]), cols: (1.05fr, 1.3fr, 1fr),
  [1. Une poutre], [Rien], [le *papier*, ou le site CalcDiag],
  [2. Vingt poutres, portée à trouver], [Répéter, puis *chercher*], [un *programme*],
  [3. Aciers], [*Chercher* dans une table de barres], [un *programme*, même sur téléphone],
  [4. Section de solive], [*Essayer* chaque section du commerce], [un *programme*],
  [5. Renfort], [*Chercher* dans un catalogue, avec quatre critères], [un *programme* pour dégrossir, puis CalcDiag],
)

*À réserver aux programmes* : les calculs où l'on *cherche par essais*. Une boucle qui avance pas à pas (la portée, 2), ou un choix dans une table (les barres, 3 ; la section, 4 ; le profilé, 5).

Ces programmes restent des *vérifications simples et rapides* : une poutre, une question, une réponse. Pour le reste, autre chose convient mieux :

#_tab(([Cas], [Mieux vaut]), cols: (1.3fr, 1fr),
  [Un tableau que l'autre modifiera], [un tableur],
  [Un bâtiment entier, le séisme, des plans], [un logiciel du commerce, contrôlé par un programme],
  [Un assemblage, une éclisse, un poteau, une poutre continue], [le site *CalcDiag* (chapitre 10)],
  [Une section ou un matériau inconnu], [une mesure : aucun calcul ne la remplace],
  [Personne pour relire], [un outil déjà contrôlé],
)

#_a-retenir(titre: "Trois questions pour trancher")[Vais-je refaire ce calcul au moins trois fois ? Est-ce que je *cherche* une valeur, plutôt que d'en vérifier une ? Ai-je besoin d'un second avis ? Un seul « oui » suffit. Trois « non » : prendre un papier.]

= Installer

== Sur un ordinateur

Le *terminal* est la fenêtre où l'on tape des commandes. Sous Windows : clic droit dans le dossier, « Ouvrir dans le terminal ».

+ Installer Python depuis #link("https://www.python.org")[python.org]. Cocher « Add python.exe to PATH ».
+ Copier le dossier `exemples` de la note, et y ouvrir un terminal.
+ Vérifier que Python répond :

#ecran("installation", [Contrôle de l'installation. Le signe `>` attend une commande ; la ligne suivante est la réponse.])

Puis lancer le premier calcul, celui de l'exemple 1 :

#ecran("poutre", [On tape trois mots : le langage, le programme, la fiche de données.])

Rien d'autre à installer. Seuls les tests du 9.2 demandent un outil de plus : `pip install pytest`.

== Sur un téléphone

*Sur place, le site CalcDiag est plus commode* (chapitre 10) : il s'ouvre dans le navigateur, sans rien installer ni taper de commande. Python garde un intérêt *sans réseau*, ou avec ses propres fiches. Les programmes de la note n'ont pas encore été essayés sur un vrai téléphone.

+ Installer une application : Pydroid~3 sur Android @pydroid, a-Shell sur iPhone @ashell. Il faut Python 3.11 ou plus récent.
+ Copier le dossier `exemples` entier dans le téléphone.
+ Ouvrir la fiche, changer les valeurs.
+ Dans le terminal de l'application, aller dans ce dossier et lancer, par exemple, `python choisir_armatures_poutre.py fiches/poutre_ba.toml`.

= Écrire les données

*Une règle, pour toute la note :*

#_tab(([Ce que l'on décrit], [Format], [Fichiers]), cols: (1.25fr, .95fr, 1.3fr),
  [*Un* élément : sa fiche], [TOML], [`poutre_bois.toml`, `dalle_ba.toml`…],
  [*Une liste* d'éléments semblables, un catalogue], [CSV, un tableau], [`poutres.csv`, `barres_ha.csv`…],
)

Les deux sont des fichiers texte. Un CSV s'ouvre aussi dans Excel, pratique pour saisir un relevé. Une fiche TOML accepte des remarques, pratique pour dire *d'où vient* chaque valeur.

== La fiche d'un élément

#fichier("fiches/poutre_bois.toml", [la poutre en bois, exemple 1.])

- Entre crochets, *un titre*, qui range les valeurs. `[objet]` dit de quelle pièce il s'agit ; les fiches suivantes sont montrées sans lui.
- Après `#`, *une remarque*, que le programme ignore : mesuré, ou supposé ?
- La virgule décimale est un *point*. Les `_` aident à lire les grands nombres.
- *Tout est en m, kN et kPa.* Un bois C18 résiste à 18 MPa : on écrit `18_000`.

Une valeur oubliée ou mal orthographiée *arrête* le calcul, avec son nom dans le message. Mieux vaut un arrêt qu'un zéro silencieux.

== Le tableau d'une liste

Première ligne : les titres. Ensuite, une ligne par poutre, les valeurs séparées par des virgules.

#fichier("fiches/poutres.csv", [un relevé, une ligne par poutre : repère, portée, largeur, hauteur, charge permanente, charge d'exploitation.])

Le catalogue a la même forme. Il garde les unités des fabricants, écrites dans les titres ; le programme les convertit, une seule fois, en le lisant.

#fichier("catalogues/profiles_acier.csv", extrait: l => l.slice(0, 5) + ("...",), [le début du catalogue. Une ligne par profilé : hauteur, poids, inertie, module de flexion.])

== Le dossier de calcul

Le dossier `exemples` fourni avec la note est un dossier prêt à l'emploi : des fiches, des catalogues, des résultats, et de petits programmes *nommés d'après ce que l'on cherche*.

#let _arbre(..l) = {
  show raw: set text(font: "Victor Mono", size: 6.3pt)
  set text(size: 7.2pt)
  set par(justify: false, first-line-indent: 0pt)
  block(breakable: false, width: 100%, stroke: .5pt + luma(200), radius: 2pt, inset: 6pt, align(left, grid(columns: (auto, 1fr), column-gutter: 7pt, row-gutter: 4.6pt, ..l.pos().map(x => (raw(x.at(0)), x.at(1))).flatten())))
}
#let _bleu(x) = text(rgb("#1171b0"), x)
#let _rouge(x) = text(rgb("#b5502e"), x)
#figure(_arbre(
  ("exemples/", [*le dossier de calcul*]),
  ("├── projet.toml", _bleu[nom, lieu, auteur]),
  ("├── fiches/", _bleu[*à remplir, une par élément*]),
  ("│   ├── poutre_bois.toml", _bleu[poutre en bois]),
  ("│   ├── solive_bois.toml", _bleu[solive à choisir]),
  ("│   ├── plancher.toml", _bleu[couches d'un plancher]),
  ("│   ├── renfort.toml", _bleu[poutre en bois à soulager]),
  ("│   ├── poutre_ba.toml", _bleu[poutre en béton armé]),
  ("│   ├── dalle_ba.toml", _bleu[dalle, bande de 1 m]),
  ("│   ├── poutre.inp", _bleu[poutre en bois, pour CalculiX]),
  ("│   └── poutres.csv", _bleu[relevé de plusieurs poutres]),
  ("├── catalogues/", _bleu[*les produits du commerce*]),
  ("│   ├── poids_volumiques.csv", _bleu[poids des matériaux]),
  ("│   ├── profiles_acier.csv", _bleu[IPE, HEA et HEB]),
  ("│   ├── barres_ha.csv", _bleu[barres HA, de 8 à 25 mm]),
  ("│   ├── treillis_soudes.csv", _bleu[panneaux de treillis soudés]),
  ("│   └── sections_bois.csv", _bleu[bois scié]),
  ("├── resultats/", _rouge[*fiches de calcul à imprimer*]),
  ("│   └── <date>_poutre_P1_….md", _rouge[une par calcul]),
  ("├── verifier.py", [*un élément tient-il ?*]),
  ("├── calculer_charges_plancher.py", [charges au m²]),
  ("├── trouver_portee_bois.py", [portée qui respecte la flèche]),
  ("├── choisir_section_bois.py", [section de bois]),
  ("├── choisir_renfort_bois.py", [profilé sous une poutre]),
  ("├── choisir_armatures_poutre.py", [barres HA d'une poutre]),
  ("├── choisir_treillis_dalle.py", [treillis ou barres d'une dalle]),
  ("└── donnees.py, poutre.py…", [outils communs, et tests]),
), kind: image, caption: [Le dossier de calcul. En bleu, les données ; en rouge, les résultats ; en noir, les programmes.]) <fig-dossier>

Pour une affaire :

+ Copier tout le dossier, et lui donner le nom de l'affaire. Remplir `projet.toml`, une seule fois.
+ Dans `fiches`, copier la fiche type, par exemple `poutre_ba.toml`, sous le nom de la poutre : `poutre_P1.toml`. Y écrire le repère et les valeurs relevées.
+ Ouvrir un terminal dans le dossier, et lancer `python choisir_armatures_poutre.py fiches/poutre_P1.toml`. La fiche de calcul s'écrit dans `resultats` (7.5).
+ Ajouter un dossier `releve` avec les photos, les croquis et les mesures : ils disent d'où viennent les valeurs.

*Une poutre de plus, une fiche de plus ; un diamètre de plus, une ligne du catalogue.* Les programmes ne changent pas. Python ajoute parfois un dossier `__pycache__` : on peut l'effacer.

#colbreak(weak: true)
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

`verifier.py` fait le lien : il lit la fiche, regarde le type de l'élément, et appelle la bonne vérification.

#ecran("calcul", [Un autre élément, une autre fiche, le même programme. Il n'affiche que ce qu'il vérifie (2.2).])

#fichier("fiches/poutre_ba.toml", extrait: _sans-objet, [la poutre en béton armé, exemple 3.])

== Additionner les charges d'un plancher

Avant de vérifier une poutre, il faut ses charges. La fiche donne *l'épaisseur de chaque couche* ; un catalogue donne *le poids de chaque matériau*.

#fichier("fiches/plancher.toml", extrait: _sans-objet, [les couches relevées au sondage, les solives, l'usage.])

#fichier("catalogues/poids_volumiques.csv", extrait: l => l.slice(0, 5) + ("...",), [poids volumiques en kN/m³, avec leur source @ec1.])

Le calcul est une multiplication par couche, puis une somme :

#code("calculer_charges_plancher.py", "def charges", "if __name__")

#ecran("charges", [Le poids de chaque couche, puis les deux charges à recopier dans la fiche de la solive.])

Le catalogue garde la valeur *la plus lourde* de la norme : c'est prudent pour une poutre, pas pour un poids qui stabilise. Les cloisons déplaçables comptent avec l'exploitation. Le carrelage, la plaque de plâtre et la laine ne viennent pas de la norme : prendre la valeur du fabricant. Et une épaisseur se mesure, par un sondage.

== Garder le résultat

Un résultat affiché disparaît avec la fenêtre. Chaque programme écrit donc aussi une *fiche de calcul*, à imprimer ou à joindre au rapport. Elle rappelle le projet, l'objet, les données, les résultats, et *ce qui n'est pas vérifié*.

#fichier("donnees/fiche_poutre_bois.md", [la fiche de calcul de l'exemple 1, telle que le programme l'écrit.])

Le format `.md`, ou Markdown, est du texte : il s'ouvre et s'imprime avec le Bloc-notes. Les signes `#`, `*` et `|` deviennent des titres, du gras et des tableaux dans un éditeur comme VS Code. Et `pandoc` le convertit pour Word.

La colonne « Origine » reprend les remarques de la fiche de données : *mesuré ou supposé*, le relecteur le voit.

Un relevé donne en plus un CSV complété, pour trier dans Excel.

#warn[Le nom du fichier porte la *date*. Refait un autre jour, le calcul ne touche pas à la fiche déjà transmise ; le même jour, il la remplace. Ne jamais corriger un résultat à la main : corriger les données, puis relancer.]

= Écrire les recherches

C'est le cœur de la note, et c'est ici que les programmes se remboursent. Cinq recherches, de la plus simple à la plus complète.

== Pas à pas : la portée

Réduire la portée d'un centimètre, *tant que* la poutre ne passe pas. Toute la recherche tient dans deux lignes :

#code("trouver_portee_bois.py", "def portee_maximale", "if __name__")

Le reste du programme lit `poutres.csv` et trie les poutres, de la pire à la meilleure.

#ecran("lot", [Exemple 2. La cause, et la portée à viser.])

== Dans une table : les barres

L'acier nécessaire se calcule directement. $mu$ dit si le béton est assez gros, $z$ est le bras de levier, $A_s$ la section d'acier @ec2 :

$ mu = M / (b d^2 f_"cd") quad z = d / 2 (1 + sqrt(1 - 2 mu)) quad A_s = M / (z f_"yd") $ <eq-as>

Les barres viennent d'un catalogue :

#fichier("catalogues/barres_ha.csv", [les barres HA : diamètre, et section d'une barre.])

Le programme essaie *chaque ligne*, et garde les barres qui tiennent dans la largeur.

#code("choisir_armatures_poutre.py", "def section_acier", "if __name__")

#ecran("aciers", [Exemple 3. Quatre façons de ferrailler la même poutre.])

*Sur l'existant, le résultat se lit à l'envers.* Il faut #n(1e4 * R.aciers.As) cm², et la poutre a trois HA20, soit 9,42 cm². En flexion, elle supporte donc que la rouille ramène ses barres de 20 à #n(1000 * R.aciers.phi, d: 1) mm. Un pied à coulisse sur une barre dégagée donne la réponse sur place.

#warn[*La flexion seule ne fait pas un ferraillage.* Restent les cadres, l'ancrage aux appuis, l'enrobage, la fissuration, et la flèche. Le programme affiche un repère, portée / $d$ de 14 au plus pour une poutre simple très chargée ; au-delà, il faut la calculer.]

== Une dalle : la même poutre, large de 1 m

Une dalle qui porte dans un sens se calcule comme une poutre. On en découpe, par la pensée, *une bande de 1 m*. Les charges en kN/m² deviennent des kN/m, sans rien convertir. La fiche dit `b = 1.00`, et le calcul d'acier est celui du 8.2. Seul le catalogue change : des treillis soudés, dont la section est donnée par mètre.

#ecran("dalle", [Une dalle de 15 cm, portée de 3,60 m. Les trois treillis les plus légers qui suffisent, puis trois façons de poser des barres.])

Le treillis se pose *fils porteurs dans le sens de la portée*. Les treillis et les barres se placent en bas de la dalle. Comme pour la poutre, la flexion seule est calculée : ni la flèche, ni les appuis.

== À l'envers : quelle section de bois ?

Au 8.1, on connaît la poutre et l'on cherche la portée. Ici, c'est l'inverse : on connaît *la portée, l'entraxe et les charges*, et l'on cherche la section.

#fichier("fiches/solive_bois.toml", extrait: _sans-objet, [ce que l'on connaît. Ni largeur ni hauteur.])

Il n'y a pas de formule directe, car trois vérifications se disputent la réponse. On essaie donc chaque section du commerce :

#code("choisir_section_bois.py", "def convenables", "if __name__")

+ *La charge d'une solive* : la charge au m², multipliée par l'entraxe.
+ *La vérification* : la même recette `verifier` qu'au 7.3, pour chaque section de la liste.
+ *Le tri* : la liste va de celle qui a le moins de bois à celle qui en a le plus. La première qui passe est la plus économe.

#ecran("section_bois", [Exemple 4. Portée 4 m, entraxe 50 cm. Les trois premières sections qui passent, leur taux, et la vérification qui décide.])

La flèche décide. Une section haute et mince gagne, mais elle peut se coucher sur le côté : il faut la tenir, par le plancher ou des entretoises. Les vibrations ne sont pas vérifiées ; dans un logement, elles demandent souvent plus.

== Dans un catalogue, avec plusieurs critères : le renfort

La fiche dit ce que l'on veut soulager, et la place dont on dispose :

#fichier("fiches/renfort.toml", extrait: _sans-objet, [la poutre à soulager, et la place disponible dessous, exemple 5.])

Une première recette partage la charge entre le bois et l'acier, et rend quatre taux :

#code("choisir_renfort_bois.py", "def partager", "def chercher")

Une seconde parcourt le catalogue, *du plus léger au plus lourd*. Trop haut : au suivant. Dès que le pire des quatre taux passe sous 1, elle s'arrête.

#code("choisir_renfort_bois.py", "def chercher", "if __name__")

#ecran("renfort", [Exemple 5. Le premier qui passe est le plus léger possible. À chaque essai, la cause du refus.])

*Ce que la liste apprend.* C'est toujours la flèche qui refuse, jamais la résistance de l'acier. Un acier plus résistant ne changerait donc rien : il faut de la *raideur*. Avec le HE 120 A, il ne manque que 2~% : en parler avant de commander plus lourd.

Pour un autre catalogue, on ajoute des lignes au fichier CSV. Le programme ne change pas.

= Contrôler

Un programme qui tourne n'est pas un programme juste. Quatre contrôles, du plus rapide au plus lent.

+ *L'ordre de grandeur*, à la main, avant de lancer.
+ *Le sens* : une portée plus longue doit donner un taux plus grand.
+ *Un cas connu* : sans acier, le programme de renfort doit redonner la poutre en bois seule.
+ *Un second chemin* : une autre méthode, un logiciel, ou CalcDiag.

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

#code("test_poutres.py", "def test_renfort_sans", "def test_renfort_choisi")

#ecran("tests", [Un point par test réussi.])

Changeons un seul signe dans `choisir_renfort_bois.py` : le bois vieilli devient `bois * 1.6`, au lieu de `bois / 1.6`.

#ecran("tests_erreur", [Un seul test tombe : celui du cas connu.])

*Le programme faux tourne sans rien dire*, et propose un profilé plausible, un *IPE 120*, au lieu du HE 140 A. Seul le cas connu l'a dénoncé.

#_a-retenir[Écrire le test *avant* de faire confiance au programme. Le jour où l'on change une ligne, il dit si l'on a cassé autre chose.]

= L'étape suivante : CalcDiag

Le programme a trouvé *une dimension*. Il ne dit rien des boulons, de l'éclisse, ni des appuis. Le site #link("https://regrain.fr/calcdiag/solive/")[regrain.fr/calcdiag] prend la suite. On y remplit des cases, sans rien écrire (@fig-calcdiag).

#let _tel(f, l) = [#block(stroke: .5pt + luma(190), radius: 5pt, clip: true, image("images/captures/calcdiag_" + f + ".png", width: 100%)) #text(size: 7.5pt)[#l]]
#_fig-large(grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 7pt,
  _tel("saisie", [*a.* La poutre de l'exemple 1, saisie.]),
  _tel("verdict", [*b.* Elle plie trop : 1,10, comme avec Python.]),
  _tel("renfort", [*c.* Sur 5,50 m, avec un U de chaque côté.]),
  _tel("boulons", [*d.* Ce que Python ne calculait pas : boulons, éclisse.]),
), [La page « Poutre ou solive en bois » de CalcDiag, affichée à la largeur d'un téléphone.], inset: 5pt) <fig-calcdiag>

== D'abord, retrouver le même résultat

La poutre de l'exemple 1, dans les deux outils :

#_tab(([Vérification], [Python], [CalcDiag]), cols: (1.4fr, 1fr, 1fr), align-corps: center,
  [Flexion], [#n(R.bois.taux.Flexion)], [0,92],
  [Cisaillement], [#n(R.bois.taux.Cisaillement)], [0,36],
  [Flèche finale], [#n(R.bois.taux.at("Flèche, L/250"))], [1,10],
)

Les deux codes sont distincts, mais suivent les mêmes formules. L'accord écarte donc une faute de frappe ou de saisie, *pas une mauvaise hypothèse*. CalcDiag vérifie en plus l'appui sur le mur, et la flèche au début.

CalcDiag ajoute lui-même le poids de la poutre. On lui donne donc 0,67 kN/m² de plancher, sur 2 m de large, pour retrouver les 1,5 kN/m de la fiche.

== Ensuite, calculer ce qui manquait

Sur 5,50 m, Python a proposé un profilé *sous* la poutre (3.5). CalcDiag étudie les *moises* : deux U boulonnés sur les côtés, ici des UPE 160, coupés en morceaux de 33 kg pour passer par l'escalier.

Le résultat change de nature. La flèche ne décide plus (0,58). *Ce sont les boulons*, ici ceux que le site propose en exemple : 0,80, pour leur distance au bord du bois. Puis la place des boulons dans l'éclisse, 0,72. C'est ce que l'encadré du 3.5 annonçait : les fixations décident souvent plus que le profilé.

#_a-retenir(titre: "Trois temps")[*Python* pour chercher, sur un ou cent éléments. *CalcDiag* pour vérifier l'élément choisi, avec ses fixations. *Un ingénieur structure* pour décider : aucun des deux ne remplace sa note.]

== Et au-delà

- *Poteaux, poutres continues, murs, arcs, fondations* : chacun a sa page sur CalcDiag.
- *Un bâtiment entier* : un logiciel du commerce, que l'on contrôle comme au 9.1.
- *Garder une trace* : avec la note de calcul, conserver la fiche de calcul, le programme, ses tests, et la note PDF que donne CalcDiag.

= Du calcul au rapport

Recopier un résultat à la main, c'est se tromper un jour. Mieux vaut *joindre la fiche de calcul* (7.5) en annexe, et ne citer dans le texte que le taux qui décide.

On peut aller plus loin : le rapport lit lui-même les résultats. Cette note est faite ainsi, avec Typst, un logiciel de mise en page qui se commande aussi par écrit. Les extraits de programme et presque tous les nombres viennent des fichiers.

= Erreurs courantes

#_tab(([Symptôme], [Cause], [Remède]), cols: (1fr, 1.1fr, 1.2fr),
  [Résultat mille fois trop grand], [MPa et kPa mélangés], [Une seule unité, écrite à côté de chaque donnée],
  [`TOMLDecodeError`], [Souvent, une virgule décimale], [Écrire `4.50`],
  [`has no attribute 'portee'`], [Valeur oubliée ou mal écrite dans la fiche], [Corriger le nom],
  [« No module named… »], [Bibliothèque absente], [`pip install`, puis son nom],
  [`KeyError`], [Nom absent du catalogue], [Ajouter la ligne, ou corriger le nom],
)

= Pour aller plus loin : les formules

Ce chapitre explique ce que les programmes ont dans le ventre. On peut s'en servir sans l'avoir lu ; pas les modifier.

== La poutre : trois formules

*La charge de calcul.* Les charges permanentes sont majorées de 35~%, les charges d'exploitation de 50~% : $p = 1,35 times 1,5 + 1,5 times 3$ = 6,53 kN/m.

*L'effort tranchant.* Chaque appui reçoit la moitié de la charge, $p L slash 2$ = 14,7 kN. En s'éloignant de l'appui, l'effort tranchant baisse de $p$ à chaque mètre. Il est nul au milieu.

*Le moment* additionne l'effort tranchant depuis l'appui : c'est l'aire du triangle bleu de la @fig-poutre.

$ M = 1/2 times L / 2 times (p L) / 2 = (p L^2) / 8 $ <eq-m>

*La flèche* additionne deux fois les courbures $M slash (E I)$. Il en sort la portée à la puissance quatre :

$ f = 5 / 384 (p L^4) / (E I) $ <eq-f>

Elle se calcule avec les charges *réelles*, non majorées : elle gêne, elle ne fait pas tomber. Le fluage l'augmente ensuite de 60~% sous la charge permanente.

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
sujet: "Chercher une portée, une section ou un renfort par essais successifs, puis passer à CalcDiag.", mots_cles: ("Python", "calcul de structure", "itération", "prédimensionnement", "CalcDiag"),
)) <pdfmeta>
