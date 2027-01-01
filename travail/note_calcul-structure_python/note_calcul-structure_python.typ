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
  (version: "A", date: "01-01-2027", auteur: auteur, modifications: "Première édition. Programmes lancés et captures prises avec Python 3.13, numpy 2.5.5, scipy 1.18.1, Pynite 3.3.0, pytest 9 et pyclishot 1.4.0."),
  (version: "B", date: "01-01-2027", auteur: auteur, modifications: "Cinq croquis modélisés aux cotes réelles dans Rhino, avec charges, réactions et diagrammes. Ajouts : d'où viennent les trois formules de la poutre, ce que veut dire la matrice de raideur d'un tronçon, l'équilibre de la section en béton."),
  (version: "C", date: "01-01-2027", auteur: auteur, modifications: "Quand Python vaut le coup, et quand non (1.1). Nouveau chapitre 4 : les données dans un fichier TOML, les calculs en ligne de commande, les aciers d'une poutre sur un téléphone, et le contrôle rapide d'un logiciel. Trois fichiers de données, trois programmes, quatre tests et cinq captures de plus."),
)

#show: doc => note_technique_mdl(
  titre: "Calculer une structure avec Python",
  sous-titre: "De la poutre en bois à l'analyse des doutes : dix programmes courts, et la façon de ne pas les croire sur parole",
  axe: "Calcul et programmes", ref: "CD-T-02", revision: versions.last().version, date: versions.last().date, auteur: auteur,
  mots-cles: ("Python", "numpy", "éléments finis", "Pynite", "flambement", "tests", "Monte-Carlo"),
  keywords: ("Python", "stiffness method", "finite elements", "buckling", "testing", "Monte Carlo"),
  resume: [
    Un tableur convient pour une poutre. Il fatigue dès qu'il faut dix poutres, une poutre continue, ou savoir ce que vaut le résultat quand on connaît mal le bois. Cette note montre comment passer à Python, *sans être informaticien*. Dix programmes de moins de soixante-dix lignes : une poutre, un lot de poutres, un calcul qui lit ses données dans un fichier à part, les aciers d'une poutre sur un téléphone, une poutre continue (deux fois), une section en béton armé, un poteau qui flambe, un calcul avec des doutes, et *les contrôles qui vont avec*. Les écrans reproduits viennent de *vraies exécutions*. Les fichiers sont dans le dossier `exemples/`.
  ],
  abstract: [Ten short Python programs for structural engineers: a simple beam, a batch of beams, input data kept in TOML files, rebar sizing on a phone, a continuous beam, a concrete section, a buckling column, an uncertainty analysis, and the tests that keep them honest. Every screenshot comes from an actual run.],
  hypotheses: [
    - Calcul *élastique*, petits déplacements, sauf la section en béton armé (chapitre 5).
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
    - *Programme* : fichier texte `.py` que Python lit de haut en bas.
    - *Bibliothèque* : programmes écrits par d'autres, que l'on installe puis que l'on appelle.
    - *Terminal* : fenêtre où l'on tape des commandes.
    - *Test* : petit programme qui vérifie un autre programme.
  ],
  versions: versions,
  doc,
)
#codly(number-format: none, display-name: false, display-icon: false, zebra-fill: none, inset: (x: 4pt, y: 1.6pt), radius: 2pt, breakable: true)
#show table: block.with(breakable: false)

#_points-cles[
  - Un programme vaut par ses *contrôles*, pas par sa longueur.
  - *Les données dans un fichier, les calculs dans un autre* : on contrôle ainsi un logiciel en une minute (chapitre 4).
  - Écrire une fois la méthode à la main, puis prendre une bibliothèque : on sait alors ce qu'elle fait.
  - *L'équilibre ne prouve pas tout* : le chapitre 8 montre une erreur qu'il ne voit pas.
  - Un taux de 0,90 calculé sur des valeurs moyennes dépasse 1 dans #pct(R.doutes.trop) des cas de notre exemple.
]

= Pourquoi Python

#_lettrine[U][ne feuille de calcul cache ses formules dans ses cases.] On voit les résultats ; l'erreur, elle, dort dans la cellule F47. Un programme se lit comme un texte : la formule est écrite une seule fois, on la relit, on la compare d'une version à l'autre, et on la fait vérifier par un autre programme.

Python est gratuit, et très enseigné : on trouve de l'aide partout, à commencer par son tutoriel en français @python. Son défaut : il ne prévient pas quand on mélange les unités.

== Quand cela vaut le coup

Écrire un programme prend du temps, et le contrôler aussi. Pour *une* poutre simple, le papier gagne. Python se rembourse dans six cas :

#_tab(([Cas], [Pourquoi], [Exemple, chapitre]), cols: (1fr, 1.25fr, .95fr),
  [*On répète*], [Le même calcul, d'autres valeurs], [Vingt poutres, 3.3],
  [*On cherche* une valeur], [Il faut recommencer jusqu'à ce que cela passe], [Portée, 3.3 ; aciers, 4.4],
  [*C'est long à la main*], [Trop d'inconnues, ou des tranches à additionner], [Section, 5 ; travées, 6],
  [*On connaît mal*], [Il faut essayer des milliers de valeurs], [Doutes, 9],
  [*On contrôle*], [Un second calcul, indépendant du logiciel], [Une ligne, 4.5],
  [*On est sur place*], [Un téléphone, pas de logiciel], [Barre rouillée, 4.4],
)

Et il ne vaut pas le coup dans ceux-ci :

#_tab(([Cas], [Mieux vaut]), cols: (1.3fr, 1fr),
  [Une poutre simple, une seule fois], [le papier, ou le site CalcDiag],
  [Un tableau à transmettre, que l'autre modifiera], [un tableur],
  [Un bâtiment entier, le séisme, des plans d'armatures], [un logiciel du commerce, contrôlé par Python],
  [Une section ou un matériau inconnu], [une mesure : aucun calcul ne la remplace],
  [Personne pour relire le programme], [un outil déjà contrôlé],
)

*Trois questions pour trancher.* Vais-je refaire ce calcul au moins trois fois ? Est-ce que je cherche une valeur, plutôt que d'en vérifier une ? Ai-je besoin d'un second avis ? Un seul « oui » suffit. Trois « non » : prendre un papier.

#_a-retenir(titre: "En diagnostic")[Le cas le plus rentable est le *tri*. On relève tous les éléments, on les calcule d'un coup, et l'on garde les sondages et le calcul détaillé pour les deux ou trois qui ne passent pas.]

= S'installer en dix minutes

+ Installer Python depuis #link("https://www.python.org")[python.org]. Sous Windows, cocher « Add python.exe to PATH ».
+ Ouvrir un terminal dans le dossier du projet.
+ Créer un environnement : un dossier `.venv` qui garde les bibliothèques de ce projet à part.
+ L'activer, puis installer.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); raw("python -m venv .venv\n.venv\\Scripts\\Activate.ps1\npip install numpy scipy matplotlib\npip install PyNiteFEA pytest pyclishot", lang: "powershell", block: true) }

#ecran("installation", [Contrôle de l'installation. Le signe `>` attend une commande ; la ligne suivante est la réponse.])

#_tab(([Bibliothèque], [Sert à], [Licence]), cols: (1.35fr, 1.8fr, .65fr),
  [numpy], [tableaux de nombres, systèmes d'équations], [BSD],
  [scipy], [racines, intégrales, flambement, optimisation @scipy], [BSD],
  [matplotlib], [courbes], [PSF],
  [Pynite], [portiques et plaques en 3D @pynite], [MIT],
  [sectionproperties], [aire, inertie, torsion d'une section quelconque], [MIT],
  [pytest], [lancer les tests @pytest], [MIT],
)

#note[Noter les versions dans un fichier `requirements.txt` (`pip freeze`). Une bibliothèque change ; le calcul d'une affaire doit pouvoir être refait dans cinq ans.]

= Une poutre

Une poutre en bois C18 de 20 × 22 cm porte 1,5 kN/m en permanence et 3 kN/m d'exploitation. On décrit la poutre, puis on écrit les trois vérifications de l'Eurocode 5 @ec5.

#croquis("poutre", [La poutre du programme, à l'échelle, et ses efforts sous les charges majorées. Les diagrammes sont alignés sur les appuis ; le moment est tracé du côté tendu.]) <fig-poutre>

== D'où viennent les trois formules

*La charge de calcul.* Les charges permanentes sont majorées de 35~%, les charges d'exploitation de 50~% : $p = 1,35 times 1,5 + 1,5 times 3$ = 6,53 kN/m.

*L'effort tranchant.* La poutre porte $p L$ en tout. Les deux appuis se partagent la charge : chacun reçoit $p L slash 2$ = 14,7 kN. En partant de l'appui, l'effort tranchant baisse de $p$ à chaque mètre. Il est nul au milieu.

*Le moment* additionne l'effort tranchant depuis l'appui : c'est l'aire du triangle bleu de la @fig-poutre. Sa base vaut $L slash 2$, sa hauteur $p L slash 2$ :

$ M = 1/2 times L / 2 times (p L) / 2 = (p L^2) / 8 $ <eq-m>

*La flèche* additionne deux fois les courbures $M slash (E I)$. Il en sort la portée à la puissance quatre :

$ f = 5 / 384 (p L^4) / (E I) $ <eq-f>

La flèche se calcule avec les charges *réelles*, non majorées : elle gêne, elle ne fait pas tomber.

== Le programme

#code("poutre.py", "def verifier", "if __name__")

Chaque ligne se relit à voix haute. Le moment vaut charge × portée² / 8. La contrainte, moment sur module de flexion. La fonction rend des *taux*, pas un « oui » ou « non » : on voit de combien l'on passe.

#ecran("poutre", [Le même programme, pour deux portées. Le nombre tapé après le nom du fichier est la portée.])

À 4,50 m, la résistance suffit (#n(R.poutre.at("4.5").Flexion)) mais la poutre *plie trop* (#n(R.poutre.at("4.5").at("Flèche, L/250"))). C'est courant en bois. La flèche grandit comme la portée à la puissance quatre, et le fluage l'augmente de 60~% sous la charge permanente. À 4 m, tout passe.

#_a-retenir(titre: "Ce que le programme ne sait pas")[Il ne voit ni le nœud en bas de poutre, ni l'about pourri dans le mur, ni l'entaille à l'appui. Ces trois défauts se cherchent avant de calculer.]

== Vingt poutres d'un coup

Sur le chantier, on relève les poutres dans un tableau. Enregistré au format CSV, il se lit en quelques lignes. Le calcul, lui, ne change pas : `lot.py` réutilise `verifier`.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); block(breakable: false, width: 100%, raw(read("exemples/poutres.csv").replace("\r", "").trim(), block: true)) }

#code("lot.py", "def lire", none)

#ecran("lot", [La pire en tête, la cause, et la portée à laquelle il faudrait la ramener.])

Voilà ce qu'un tableur fait mal : la dernière colonne demande de *recommencer le calcul* jusqu'à ce qu'il passe. Une portée à réduire de quelques centimètres se règle avec une jambe de force ou un corbeau ; de cinquante, avec un poteau.

= Les données d'un côté, les calculs de l'autre

Dans `poutre.py`, les dimensions sont écrites au milieu du programme. Pour une autre poutre, il faut toucher au code, et l'on finit par l'abîmer. Mieux vaut un *fichier de données* par élément : on y change les valeurs, jamais les formules.

== Le fichier de données

#fichier("solive.toml")

Ce format s'appelle TOML. Python le lit sans rien installer. Il a trois qualités :

- *des titres entre crochets*, qui rangent les valeurs ;
- *des remarques* après `#` : l'unité, et d'où vient la valeur, *mesurée* ou *supposée* ;
- *un texte simple*, que l'on remplit sur place, même sans connaître Python.

Deux règles. La virgule décimale est un *point*. Et tout est en m, kN et kPa : 75 mm s'écrit `0.075`. Les `_` ne servent qu'à lire les grands nombres.

La lecture tient en quelques lignes :

#code("donnees.py", "def charger", "if __name__")

Une valeur oubliée ou mal orthographiée *arrête* le calcul, avec son nom dans le message. C'est voulu : mieux vaut un arrêt qu'un zéro silencieux.

== Écrire seulement les calculs

L'option `-i` lance le programme, puis laisse Python ouvert. Les données sont dans `d`. Il ne reste que les formules à taper.

#ecran("session", [Les données viennent du fichier, les calculs sont tapés. Après `>>>`, ce que l'on tape ; en dessous, la réponse.])

Le moment vaut #n(R.solive.M) kN·m, et le taux en flexion #n(R.solive.taux.Flexion). On lit chaque étape : rien n'est caché. `quit()` referme Python.

*Et si ?* On change une valeur et l'on redemande le résultat. Le fichier, lui, ne bouge pas.

#ecran("essais", [La même solive, portée à 4,80 m, puis avec 2,5 cm de hauteur en plus.])

À 4,80 m, la solive plie trop. Avec 22,5 cm de haut, elle passe de nouveau. Attention : changer `d` ne refait pas un `M` déjà calculé. Il faut retaper sa ligne.

== Le même calcul pour tous les éléments

La ligne de commande sert à comprendre et à essayer. Elle *ne laisse pas de trace*. Un calcul à garder s'enregistre dans un programme. Ici, `calcul.py` lit le type de l'élément et appelle la bonne vérification.

#code("calcul.py", "def bois", "def continue_")

#ecran("calcul", [Trois éléments, trois fichiers, un seul programme.])

Les deux autres fichiers décrivent une poutre en béton armé et une poutrelle métallique sur quatre appuis. Leurs calculs sont expliqués aux chapitres 5 et 6.

#fichier("poutre_ba.toml")

#fichier("continue.toml")

#warn[*Ce que `calcul.py` ne vérifie pas.* Pour le béton : l'effort tranchant, la flèche, la fissuration. Pour la poutrelle : la flèche, le déversement, et les cas où une seule travée est chargée. Un taux sous 1 ne vaut que pour ce qui est écrit dans sa ligne.]

== Trouver les aciers, sur un téléphone

Jusqu'ici, on connaît les aciers et l'on vérifie. On peut aussi faire l'inverse : *combien d'acier faut-il* pour reprendre la flexion ? La résistance se règle seule, sans passer par la flèche. Trois lignes suffisent :

$ mu = M / (b d^2 f_"cd") quad z = d / 2 (1 + sqrt(1 - 2 mu)) quad A_s = M / (z f_"yd") $ <eq-as>

$mu$ dit si le béton est assez gros, $z$ est le bras de levier, $A_s$ la section d'acier. Le programme lit le même fichier `poutre_ba.toml`, puis cherche les barres qui tiennent dans la largeur.

#code("aciers.py", "def section_acier", "if __name__")

#ecran("aciers", [La poutre de 30 × 50 cm, 5 m de portée. Quatre façons de la ferrailler.])

*Pour l'existant, le résultat se lit à l'envers.* Il faut #n(1e4 * R.aciers.As) cm², et la poutre a trois HA20, soit 9,42 cm². En flexion, elle supporte donc que la rouille ramène ses barres de 20 à #n(1000 * R.aciers.phi, d: 1) mm. Un pied à coulisse sur une barre dégagée donne la réponse *sur place*.

*Pourquoi un téléphone suffit.* `aciers.py` n'emploie que Python lui-même, ni numpy ni scipy. Il est donc fait pour une application gratuite, comme Pydroid~3 sur Android @pydroid ou a-Shell sur iPhone @ashell, *sans réseau* une fois installée. Il faut Python 3.11 ou plus récent. On y copie trois petits fichiers : `aciers.py`, `donnees.py` et celui de la poutre.

#_tab(([Sur un téléphone], [Excel], [Python]), cols: (1fr, 1.15fr, 1.15fr), titre: [Ce qui change, debout devant la poutre],
  [Saisir], [Viser des cases au doigt], [Changer un nombre dans un texte],
  [Relire], [Une formule à la fois, case par case], [Tout le calcul sur un écran],
  [Essayer plusieurs barres], [Une ligne par cas, à préparer], [Une boucle],
  [Se tromper], [On écrase une formule sans le voir], [Données et formules séparées],
  [Transmettre un tableau], [*Mieux*], [À mettre en forme],
)

#warn[*La flexion seule ne fait pas un ferraillage.* Restent l'effort tranchant (les cadres), l'ancrage aux appuis, l'enrobage, la fissuration. Et la *flèche* : le programme n'affiche qu'un repère de l'Eurocode 2 @ec2, portée / $d$ de 14 au plus pour une poutre simple très chargée. Au-delà, il faut la calculer. Ce résultat sert à dégrossir et à contrôler, pas à commander des aciers.]

== À quoi cela sert

*Vérifier un logiciel en une minute.* C'est l'usage le plus utile. Un logiciel de calcul rend des dizaines de pages. On prend *une* poutre, *un* moment, et on le refait à part. Supposons qu'il annonce 5,73 kN·m pour notre solive :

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

Ici, 1,5 : une charge déjà majorée a sans doute été entrée comme une charge ordinaire.

Si les deux calculs s'accordent, *les données restent à vérifier* : une portée fausse donne deux fois le même résultat faux.

*Les autres avantages :*

- *Sur place* : un ordinateur portable ou un téléphone suffit, sans licence ni connexion.
- *Essayer* : une portée, une section, une charge de plus, en quelques secondes.
- *Relire* : un collègue relit vingt lignes de données et la formule. Il n'a pas à ouvrir un modèle.
- *Comparer* : d'une visite à l'autre, seules les lignes changées du fichier diffèrent.
- *Refaire* : dans cinq ans, le fichier s'ouvrira encore. Celui d'un logiciel, pas toujours.

*Et ce que cela ne remplace pas.* Le logiciel garde l'avantage pour un bâtiment entier, les combinaisons de charges, le séisme, la note complète. L'un fait le travail, l'autre le contrôle.

#_a-retenir[Un fichier par élément, l'origine de chaque valeur à côté d'elle. La ligne de commande pour essayer, un programme pour garder.]

= Une section en béton armé

Les formules toutes faites supposent une section rectangulaire, un acier qui s'étire assez, pas d'effort normal. Couper la section en tranches évite ces suppositions.

#croquis("ferraille", [Poutre de 30 × 50 cm, béton coupé pour montrer les aciers. À droite, ce que la section subit à la rupture, à la même hauteur pour les deux schémas.]) <fig-ferraille>

*L'idée tient en trois phrases.* Une section plane reste plane : les déformations varient en ligne droite. Chaque matériau répond à sa déformation par une contrainte. La compression du béton et la traction de l'acier doivent se valoir ; leur distance, le *bras de levier*, fait le moment.

Le calcul, tranche par tranche :

+ Supposer la hauteur comprimée $x$.
+ En déduire le raccourcissement de chaque tranche, puis sa contrainte.
+ Additionner. Si la somme ne vaut pas l'effort $N$, changer $x$.

Sur la @fig-ferraille, $x$ = #u10(R.section.x) cm. L'acier s'allonge de 12,1 mm/m, cinq fois plus qu'il n'en faut pour plastifier (2,2 mm/m) : il s'étire et la poutre se fissure *avant* que le béton n'éclate. C'est la rupture que l'on cherche, celle qui prévient. Avec beaucoup plus d'acier, $x$ grandirait, l'acier resterait élastique, et le béton éclaterait sans prévenir.

#code("section_ba.py", "def moment_resistant", "if __name__")

Les deux lois de matériau, `beton` et `acier`, sont celles de l'Eurocode 2 @ec2. La fonction `brentq` de scipy cherche $x$ toute seule : on lui donne deux valeurs qui encadrent la solution.

#_fig(image("images/section.svg", width: 100%), [Poutre de 30 × 50 cm, 9,42 cm² d'acier. Seules les tranches du haut travaillent ; le béton tendu ne compte pas. Ici 25 tranches ; 400 dans le calcul.], inset: 5pt) <fig-section>

#ecran("section", [Comparaison avec la formule du rectangle équivalent.])

L'écart est de 0,3~%. L'intérêt vient ensuite : pour une section en T, un acier rouillé d'un côté ou un poteau comprimé, *on change une ligne*, pas de théorie.

= Une poutre continue

== La méthode, à la main

C'est celle de tous les logiciels de structure.

#croquis("continue", [La poutre continue de l'exemple, et ce que le programme calcule. Chaque réaction est le saut de l'effort tranchant à l'appui.]) <fig-continue>

+ *Découper* en tronçons. Chacun a deux bouts ; chaque bout a une flèche et une rotation.
+ *Écrire la raideur* de chaque tronçon : quels efforts faut-il pour déplacer un bout de 1 ?
+ *Assembler* : là où deux tronçons se touchent, leurs raideurs s'ajoutent.
+ *Appuyer* : aux appuis, la flèche est nulle ; on retire ces lignes.
+ *Résoudre* $K u = F$, puis revenir aux efforts.

#_fig(image("images/croquis_troncon.svg", width: 100%), [Un tronçon et ses quatre déplacements : une flèche et une rotation à chaque bout. Exagérés.], inset: 5pt) <fig-troncon>

Un tronçon de longueur $L$ a donc quatre déplacements, et quatre efforts en face : une force et un moment à chaque bout. Un tableau de 4 × 4 nombres les relie, la *matrice de raideur* :

$ K = (E I) / L^3 mat(12, 6 L, -12, 6 L; 6 L, 4 L^2, -6 L, 2 L^2; -12, -6 L, 12, -6 L; 6 L, 2 L^2, -6 L, 4 L^2) $ <eq-k>

*Comment la lire.* Une colonne donne les efforts à appliquer pour déplacer *un seul* bout de 1, les trois autres déplacements étant bloqués. Première colonne : lever le bout gauche de 1 demande une force de $12 E I slash L^3$, autant vers le bas à droite, et un moment de $6 E I slash L^2$ à chaque bout.

*Trois contrôles à l'œil.* La matrice est symétrique. La somme des lignes 1 et 3 est nulle : le tronçon est en équilibre. Lever les deux bouts d'autant ne demande aucun effort : colonnes 1 et 3 s'annulent.

*Assembler*, c'est dire que deux tronçons voisins ont la même flèche et la même rotation au point commun. Leurs raideurs s'y ajoutent. Trois tronçons donnent quatre points et huit déplacements. Les quatre flèches aux appuis sont nulles : il reste *quatre rotations inconnues*.

#code("continue_.py", "def element", "if __name__")

#ecran("continue", [Trois travées de 4, 5 et 4 m sous 10 kN/m. La dernière ligne contrôle l'équilibre.])

#_fig(image("images/moments.svg", width: 100%), [Moments, tracés du côté tendu. En pointillé, trois poutres séparées.], inset: 5pt) <fig-moments>

*Lecture pour le diagnostic.* Sur les appuis, le dessus est tendu. Si les aciers du haut manquent ou sont rouillés, la poutre y fissure et se rapproche du pointillé : le moment de la travée centrale passe de 10,7 à 31,3 kN·m. Une fissure en haut, sur un appui, se paie en bas, au milieu.

== La même chose avec Pynite

#code("avec_pynite.py", "m = FEModel3D", "for nom in \"ABCD\"")

#ecran("pynite", [Mêmes réactions, mêmes moments, à tous les chiffres affichés.])

Deux pièges. Pynite compte *en trois dimensions* : une poutre plane doit être tenue contre la torsion, d'où les six valeurs de `def_support` (trois déplacements, trois rotations). Et le signe de ses moments est l'inverse du nôtre : le programme le retourne. *Toujours essayer une bibliothèque sur un cas connu* avant de lire ses signes.

= Un poteau qui flambe

Un effort de compression retire de la raideur. Le poteau flambe quand il n'en reste plus : on cherche le plus petit $P$ pour lequel $K - P G$ ne résiste plus à une certaine forme. C'est un problème de valeurs propres, que scipy résout en une ligne.

#code("flambement.py", "def charge_critique", "if __name__")

#ecran("flambement", [Poteau de 3 m, articulé aux deux bouts, 2 000 kN·m².])

*Le découpage compte.* Avec un seul tronçon, on se trompe de 22~%, et du mauvais côté : le poteau paraît plus fort. Avec quatre, l'erreur tombe à 0,05~%. La règle vaut partout : *doubler le nombre de tronçons, et vérifier que le résultat ne bouge plus*.

#_fig(image("images/croquis_poteau.svg", width: 100%), [Le poteau, droit puis flambé. Hauteur et zone rouillée à l'échelle ; flèche exagérée, 20 cm.], inset: 4pt) <fig-poteau>

*Pourquoi à mi-hauteur.* Le moment dans le poteau vaut $P$ fois la flèche : il est le plus grand au milieu, nul aux articulations. C'est là que la raideur sert, et là que la rouille la retire. Le poteau s'y plie en *coude*.

#_fig(image("images/modes.svg", width: 100%), [Forme du flambement. La rouille divise la raideur par quatre sur 30 cm.], inset: 5pt) <fig-modes>

Une zone rouillée de 30 cm, un dixième de la hauteur, fait perdre #pct(1 - R.flambement.at(1) / R.flambement.at(0)) de la charge critique. À mi-hauteur, c'est le pire endroit. Près d'un bout articulé, la même rouille ne coûterait presque rien en flambement, mais resterait à vérifier en écrasement.

#note[La charge critique n'est pas la résistance. Un vrai poteau n'est pas droit : il faut encore la courbe de flambement de l'Eurocode, comme sur les pages Poteau du site.]

= Ne pas se croire

Un programme qui tourne n'est pas un programme juste. Quatre contrôles, du plus rapide au plus lent.

+ *L'ordre de grandeur*, à la main, avant de lancer.
+ *L'équilibre* : la somme des réactions égale les charges.
+ *Un cas connu* : deux travées égales donnent $q l^2 slash 8$ sur l'appui.
+ *Un second chemin* : une autre méthode, une autre bibliothèque.

Avec pytest, ces contrôles s'écrivent une fois et se relancent en une seconde.

#code("test_poutres.py", "def test_deux", "def test_raideur")

#ecran("tests", [Un point par test réussi.])

Changeons maintenant un seul signe dans `continue_.py` : le dernier `-L / 6` de la ligne des charges devient #box[`L / 6`].

#ecran("tests_erreur", [Deux tests sur onze tombent : ceux qui comparent un moment à un cas connu. Les autres, équilibre compris, ne voient rien.])

*L'équilibre reste parfait alors que le moment sur appui est faux* : nul, au lieu de −31,25 kN·m. Une somme de réactions juste ne garantit donc pas des moments justes. Seuls les cas connus l'ont montré.

#_a-retenir[Écrire le test *avant* de faire confiance au programme, et le garder à côté. Le jour où l'on change une ligne, il dit si l'on a cassé autre chose.]

= Calculer avec des doutes

Sur l'existant, rien n'est connu exactement. Plutôt qu'une valeur, on donne une *fourchette*, et l'on tire au hasard.

#code("doutes.py", "tirages =", "if __name__")

#ecran("doutes", [Vingt mille poutres de 4,20 m, tirées au hasard.])

#_fig(image("images/histogramme.svg", width: 100%), [Taux de travail des vingt mille tirages.], inset: 5pt) <fig-histo>

Avec les valeurs moyennes, le taux est de #n(R.doutes.moyen) : la poutre passe. Mais #pct(R.doutes.trop) des tirages dépassent 1. Et la hauteur, *que l'on croyait bien connue*, explique à elle seule #pct(R.doutes.r2.h) de la dispersion, parce qu'elle entre au carré dans la flexion et au cube dans la flèche. Le prochain geste utile n'est pas un essai de bois : c'est un mètre, en dix points.

#warn[Ces 15~% *ne sont pas une probabilité de ruine*. Les charges sont déjà majorées et les résistances réduites, et la flèche, qui ne fait pas tomber une poutre, dépasse aussi souvent que la flexion. C'est la part des cas où la vérification ne serait pas satisfaite. Et les écarts-types de l'exemple sont des hypothèses : 5 mm sur la hauteur, 10~% sur la charge, 15~% sur la résistance.]

= Du calcul au rapport

Recopier un résultat à la main, c'est se tromper un jour. Le programme écrit ses résultats dans un fichier JSON, et le document les lit.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); raw("# ecrire.py\nimport json\nfrom poutre import Poutre, verifier\ntaux = verifier(Poutre(4.2, 0.20, 0.22, 1.5, 3))\nwith open(\"resultats.json\", \"w\", encoding=\"utf-8\") as f:\n    json.dump(taux, f, ensure_ascii=False)", lang: "python", block: true); raw("// rapport.typ\n#let r = json(\"resultats.json\")\nTaux en flexion : #calc.round(r.Flexion, digits: 2)", lang: "typst", block: true) }

Cette note est faite ainsi : les extraits de code sont lus dans les fichiers, et les valeurs du chapitre 9 dans un JSON.

== Photographier le terminal

Les écrans viennent de pyclishot @pyclishot. Il lance la commande, capte la réponse et dessine la fenêtre.

#{ show raw: set text(font: "Victor Mono", size: 6.1pt); raw("pyclishot -o poutre.png --theme powershell --light `\n  \"python poutre.py\" \"python poutre.py 4\"", lang: "powershell", block: true) }

- `-o` : le fichier à écrire ; un `.svg` est écrit à côté.
- `--light` : fond clair, pour l'impression.
- `--cols 62` : largeur de la fenêtre, en caractères.
- `--no-background` : sans décor autour.

L'intérêt sur une capture faite à la main : *elle se refait*. Quand le programme change, une commande remet toutes les images à jour. Prudence tout de même : pyclishot *exécute vraiment* ce qu'on lui donne, et l'image montre tout, y compris un mot de passe ou un nom de client. La bibliothèque est récente (décembre 2026) ; les images restent valables si elle disparaît.

= Erreurs courantes

#_tab(([Symptôme], [Cause], [Remède]), cols: (1fr, 1.1fr, 1.2fr),
  [Résultat mille fois trop grand], [MPa et kPa mélangés], [Une seule unité, écrite à côté de chaque donnée],
  [`Singular matrix`], [Structure mal tenue], [Compter les appuis ; bloquer la torsion en 3D],
  [Moment du mauvais signe], [Convention de la bibliothèque], [Essayer $q l^2 slash 8$ d'abord],
  [Résultat qui change avec le découpage], [Trop peu de tronçons], [Doubler jusqu'à ce qu'il se stabilise],
  [Accents illisibles], [Fichier lu dans un autre codage], [`encoding="utf-8"`],
  [« No module named… »], [Environnement non activé], [Relancer `Activate.ps1`],
)

= Et après

- *Portiques, plaques* : Pynite, puis OpenSeesPy pour le séisme. Lire la licence de ce dernier avant un usage commercial.
- *Arcs et voûtes* : la note « Théorie de la maçonnerie », dont les calculs sont aussi en Python.
- *Signer* : un programme n'a pas de responsabilité. Garder avec la note de calcul le fichier, ses données, ses tests et la version des bibliothèques.

#heading(numbering: none)[Références]

#set text(size: 8pt)
#set par(first-line-indent: 0pt)
#bibliography("references.yml", style: "francais.csl", title: none)

#metadata((
  titre: "Calculer une structure avec Python", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: versions.last().version,
  sujet: "Dix programmes courts pour calculer une structure, et les contrôles qui vont avec.", mots_cles: ("Python", "calcul de structure", "Pynite", "flambement", "tests"),
)) <pdfmeta>
