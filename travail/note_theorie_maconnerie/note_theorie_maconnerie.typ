// Note théorique, famille maçonnerie. Nombres : donnees/*_calcules.json (just calculs). Compilation : just rapport.
#import "../assets/templates/note_technique_mdl.typ": *

#let R = json("donnees/resultats_calcules.json")
#let S = json("donnees/site_calcules.json")
#let L = json("donnees/exemples_livre.json")
#let G = json("../croquis_theorie/ancres.json")
#let croquis(nom, legende) = _fig-large(image("images/croquis_" + nom + ".svg", width: 100%), legende, inset: 5pt)
#let n(x, d: 2) = {
  let s = str(calc.round(float(x), digits: d)).replace("-", "−")
  let p = s.split("."); let ent = p.at(0); let dec = if p.len() > 1 { p.at(1) } else { "" }
  dec = dec + "0" * (d - dec.len())
  let neg = ent.starts-with("−"); let c = ent.replace("−", "").clusters().rev(); let g = ()
  for (i, x) in c.enumerate() { if i > 0 and calc.rem(i, 3) == 0 { g.push("\u{202F}") }; g.push(x) }
  (if neg { "−" } else { "" }) + g.rev().join() + (if d > 0 { "," + dec } else { "" })
}
#let pct(x, d: 0) = [#n(100 * x, d: d)\u{00A0}%]
#let u(x, unite, d: 2) = box[#n(x, d: d)\u{00A0}#unite]
#let M = S.mur
#let A = S.arc

#let auteur = "OLT"
#let versions = (
  (version: "A", date: "01-01-2027", auteur: auteur, modifications: "Première édition, note pilote de la série théorique. Recalage de la page Mur sur les exemples 5.1, 5.2, 5.4 et 5.5 du guide d'application de l'Eurocode 6. Pas encore relue par un ingénieur extérieur."),
  (version: "B", date: "01-01-2027", auteur: auteur, modifications: "Chapitre 6 : « Quand l'arête de l'appui s'écrase », le plancher qui tourne sur son appui, calculé et comparé à l'annexe C de l'Eurocode 6."),
  (version: "C", date: "01-01-2027", auteur: auteur, modifications: "Huit croquis modélisés aux cotes réelles dans Rhino, avec cotes, charges et schémas. Exemple du mur calculé pas à pas, majoration du moment par la flèche, équilibre de la voûte à trois rotules, effet d'un vide au bord. Corrigé : un vide de quelques millimètres n'annule pas l'effet de voûte. La page Mur du site propose désormais le plancher fléchi."),
  (version: "D", date: "01-01-2027", auteur: auteur, modifications: "Trois chapitres nouveaux : le mur de soutènement (8), la cheminée industrielle de 37 m (9), les fissures et les forces qui les créent (10). Cinq croquis Rhino, six murs calculés par éléments finis. Les anciens chapitres 9 à 11 deviennent 11 à 13."),
  (version: "E", date: "01-01-2027", auteur: auteur, modifications: "Chapitre 11, l'appareillage : appareils de brique, boutisses et parpaings, harpage des angles, avec calculs, trois croquis Rhino et méthode pour recoudre un mur. Les chapitres 11 à 13 deviennent 12 à 14."),
  (version: "F", date: "01-01-2027", auteur: auteur, modifications: "Chapitre 9 : les fissures en X au pied d'une cheminée, avec le calcul du cisaillement et de la chaleur, un croquis Rhino et un tableau pour trouver la cause."),
  (version: "G", date: "01-01-2027", auteur: auteur, modifications: "Chapitre 9 : la peau qui travaille seule (9.6). Le vent aplatit un anneau décollé et fend ses flancs ; dix photos d'une cheminée réelle, sa coupe de principe et son calcul (9.7), un croquis Rhino, et pourquoi ne pas injecter d'abord. Le tassement d'un côté et le vent qui s'y ajoute (9.8)."),
)

#show: doc => note_technique_mdl(
  titre: "Théorie de la maçonnerie",
  sous-titre: "Mur, appui, arc, mur de soutènement, cheminée : d'où viennent les formules, et ce que disent les fissures",
  axe: "Maçonnerie", ref: "CD-T-01", revision: versions.last().version, date: versions.last().date, auteur: auteur,
  mots-cles: ("maçonnerie", "sans traction", "Heyman", "ligne de poussée", "flambement", "voûte", "soutènement", "cheminée industrielle", "fissures", "boutisse", "harpage", "Eurocode 6"),
  keywords: ("masonry", "no-tension", "thrust line", "buckling", "arching", "retaining wall", "industrial chimney", "cracks", "through-stone", "quoin", "Eurocode 6"),
  resume: [
    Une maçonnerie ne tire pas : ses joints s'ouvrent. Presque toute la théorie tient dans cette phrase. Cette note en déduit, calcul à l'appui, les formules que les guides et le site CalcDiag emploient : le coefficient *Φ* d'un mur chargé hors de son axe, sa chute avec la hauteur, la majoration sous un appui, la *ligne de poussée* d'un arc, l'*effet de voûte* d'un mur poussé par le vent, l'équilibre d'un *mur de soutènement* et d'une *cheminée industrielle* de 37 m. Un chapitre relie chaque *fissure* à la force qui la crée. Chaque formule est démontrée ou recalculée par une autre voie, puis comparée à l'Eurocode 6. Un autre calcule ce qu'apportent les *boutisses* et le *harpage* des angles. Le chapitre 13 confronte le site à *quatre exemples publiés*, écarts compris.
  ],
  abstract: [Masonry cannot pull: its joints open. This note derives from that single fact the formulas used for walls, bearings, arches, lateral arching, gravity retaining walls and a 37 m industrial chimney, links each crack pattern to the force behind it, quantifies through-stones and interlocked corners, checks them by independent calculation, compares them with Eurocode 6, and tests the CalcDiag site against four published examples.],
  hypotheses: [
    - Maçonnerie *non armée*, blocs pleins, joints remplis. Ni séisme, ni feu.
    - Écarts et contraintes dans *un seul plan* : pas de flexion dans deux directions.
    - Eurocode 6 lu dans sa version anglaise de 2005 ; *annexe nationale française non lue*.
  ],
  notations: (
    ([$t$, $h$], [épaisseur et hauteur du mur ; $h_"ef"$, hauteur de flambement]),
    ([$e$], [écart de la charge à l'axe du mur (excentricité)]),
    ([$N$, $H$], [effort vertical ; poussée horizontale]),
    ([$f_b$, $f_m$], [résistance du bloc et du mortier]),
    ([$f_k$, $f_d$], [résistance de la maçonnerie, caractéristique puis de calcul : $f_d = f_k slash gamma_M$]),
    ([$E$], [module : raideur de la maçonnerie]),
    ([$Phi$], [part de l'épaisseur qui travaille]),
    ([$beta$], [majoration sous une charge concentrée]),
    ([$K_a$, $phi$], [part du poids des terres qui pousse de côté ; frottement du sol]),
    ([$alpha$, $Delta T$], [dilatation ; écart de température]),
  ),
  definitions: [
    - *Joint ouvert* : partie du joint décollée, qui ne porte rien.
    - *Ligne de poussée* : chemin que suit la résultante des efforts d'un joint au suivant.
    - *Rotule* : point où la ligne de poussée touche le bord ; les blocs y pivotent.
    - *Élancement* : $h_"ef" slash t$. Plus il est grand, plus le mur flambe.
    - *Tiers central* : zone où la charge peut passer sans ouvrir le joint, à $t slash 6$ de l'axe au plus.
  ],
  versions: versions,
  doc,
)

#show table: block.with(breakable: false)

#_points-cles[
  - Un mur tient par sa *géométrie* avant de tenir par sa résistance : ce qui compte est l'endroit où passe la charge.
  - À la rupture, seule la largeur $t - 2e$ travaille. D'où $Phi = 1 - 2 e slash t$.
  - Un arc tient si l'on trouve *une* ligne de poussée dans son épaisseur. Inutile de connaître la vraie.
  - Une fissure s'ouvre en travers de ce qui tire : sa forme donne la cause.
  - Une fissure n'est pas toujours une perte de résistance : souvent, l'ouvrage s'est adapté.
  - Une dalle qui fléchit porte sur l'arête du mur, pas au tiers de son appui. Un mur mince peut y perdre plus du quart de sa résistance.
  - Ce qui tue : l'appui qui s'écarte, le mur qui se dédouble, l'eau derrière un mur, la charge posée au bord.
]

= Deux façons de tomber

#_lettrine[U][n poteau d'acier périt parce que sa matière cède.] Un mur de pierre, presque jamais : sous son propre poids, une pierre de taille de 20 kN/m³ dont la maçonnerie résiste à 3 MPa pourrait monter à *150 m* avant de s'écraser à la base ($3000 slash 20$). Aucun mur n'approche cette hauteur.

Il tombe autrement : la charge sort de son épaisseur, il bascule. Il y a donc deux questions, à ne pas mélanger.

#croquis("chutes", [La même pile de 50 cm sur 2,50 m. À gauche, elle perd l'équilibre, sans rien casser. À droite, la matière cède. Les blocs fendus sont écartés pour être vus.]) <fig-chutes>

*Basculer* ne demande que de la géométrie. La pile tourne autour de son arête. Elle tombe quand son poids passe à l'aplomb de cette arête, donc quand la tête s'est déplacée d'une épaisseur entière : 50 cm sur 2,50 m, soit une pente de $t slash h$ = 20~%. Ni le poids ni la résistance n'entrent dans ce rapport. Une pile deux fois plus grande tombe sous la même pente.

Un vrai mur n'attend pas jusque-là. Une poussée horizontale $F$ à mi-hauteur suffit, si $F h slash 2$ dépasse $P t slash 2$. Et l'arête, qui reçoit alors tout le poids, s'écrase un peu : le point de rotation recule vers l'intérieur.

*Écraser* demande de la charge. C'est une affaire de surface et de matière, et la rupture commence par des fentes debout.

#_tab(([Question], [Stabilité], [Résistance]), cols: (1fr, 1.3fr, 1.3fr),
  [Ce qui décide], [la forme, le poids, le chemin de la charge], [la matière, la surface chargée],
  [Agrandir l'ouvrage deux fois], [ne change rien], [double les contraintes],
  [Où elle domine], [arcs, voûtes, murs minces, contreforts], [appuis de poutres, piles, trumeaux],
  [Chapitres], [5, 7, 8, 9, 11], [2, 3, 6],
)

Le chapitre 4 traite le cas mixte : le mur assez haut pour plier, dont la charge s'éloigne de l'axe *parce qu'*il plie.

= Le matériau

== Plus fort que son mortier

Empilons des blocs durs et un mortier mou. Le mortier, serré, veut s'étaler sur les côtés. Les blocs l'en empêchent : ils le *serrent*, et lui les *tire*. Le mortier serré de tous côtés supporte plus que sa résistance d'éprouvette. Le bloc, tiré en travers, se fend debout, bien avant sa résistance à l'écrasement. C'est l'explication de Hilsdorf, publiée en 1969 @benedetti.

#_fig(image("images/confinement.svg", width: 100%), [Sous une charge verticale, le joint veut s'étaler et le bloc le retient.], inset: 5pt) <fig-conf>

Écrivons que bloc et joint s'allongent autant l'un que l'autre en travers. Avec $m$ le rapport des modules (bloc sur mortier), $r$ celui des hauteurs (joint sur bloc), $nu_b$ et $nu_m$ les coefficients de Poisson, la traction dans le bloc vaut :

$ sigma_t / sigma = r (m nu_m - nu_b) / (m (1 - nu_m) + r (1 - nu_b)) $ <eq-conf>

Exemple : joint de 1 cm pour un bloc de 5 cm ($r = 0,2$), bloc huit fois plus raide, $nu_b = 0,15$.

- Mortier encore élastique, $nu_m = 0,2$ : $sigma_t slash sigma$ = #pct(R.confinement.elastique, d: 1).
- Mortier qui s'écrase et gonfle, $nu_m = 0,5$ : #pct(R.confinement.plastique, d: 1), quatre fois plus.

Trois leçons pour le diagnostic. Un joint *épais* affaiblit le mur ($r$ grandit). Des *fissures verticales à travers les blocs*, sans mouvement du sol, annoncent un écrasement. Un mortier très faible n'interdit pas de porter.

== La formule de l'Eurocode

L'Eurocode ne fait pas ce calcul. Il ajuste une formule sur des essais de murets (3.6.1.2) @ec6 :

$ f_k = K f_b^(0,7) f_m^(0,3) $ <eq-fk>

Les exposants se lisent ainsi. Doubler la résistance du bloc multiplie $f_k$ par $2^(0,7) = 1,62$. Doubler celle du mortier, par $2^(0,3) = 1,23$ seulement. *Se tromper d'un facteur deux sur le mortier change le résultat de 23~%* ; sur le bloc, de 62~%. C'est donc le bloc qu'il faut mesurer d'abord.

#note[Mur de briques du site : $f_b$ = 12 MPa, $f_m$ = 2 MPa, $K = 0,55 times 0,8$. On trouve $f_k$ = #u(M.fk, "MPa") et, avec $gamma_M = 3$, $f_d$ = #u(M.fd, "MPa", d: 3).]

La formule a été réglée sur des blocs et des mortiers d'usine. Elle ne vaut ni pour des moellons, ni pour un mur à remplissage.

== Raideur et raccourcissement

La maçonnerie se raccourcit de moins en moins proportionnellement à la charge. L'Eurocode la décrit par une parabole suivie d'un palier (figure 3.2) et recommande $E = 1000 f_k$. Les deux se rejoignent : une parabole qui culmine à un raccourcissement de 2 mm/m part avec la pente $2 f_k slash 0,002 = 1000 f_k$.

Elle bouge aussi sans charge. L'Eurocode donne ces fourchettes (3.7.4) :

#_tab(([Blocs], [Fluage final], [Gonflement (+) ou retrait (−), mm/m], [Dilatation, 10⁻⁶/K]), cols: (1.3fr, .9fr, 1.3fr, 1fr),
  [Terre cuite], [0,5 à 1,5], [−0,2 à +1,0], [4 à 8],
  [Silico-calcaire], [1,0 à 2,0], [−0,4 à −0,1], [7 à 11],
  [Béton courant], [1,0 à 2,0], [−0,6 à −0,1], [6 à 12],
)

Une façade de 20 m en terre cuite qui gagne 40 °C s'allonge de $20 times 6 dot 10^(-6) times 40 = 4,8$ mm. Retenue, elle pousse ; libre, elle ouvre une fissure aux angles, qui *respire* avec les saisons. Une telle fissure ne dit rien sur la résistance.

= Une section qui ne tire pas

== Où passe la charge

Une charge $N$ placée à l'écart $e$ de l'axe appuie sur un joint d'épaisseur $t$, pour un mètre de mur.

#_fig-large(image("images/sections.svg", width: 100%), [Pression sous une même charge, de plus en plus près du bord. À droite, les deux façons d'équilibrer la même charge : élastique, puis à l'écrasement.], inset: 6pt) <fig-sec>

*Tant que $e <= t slash 6$*, tout le joint est serré. La pression au bord vaut $N slash t dot (1 + 6 e slash t)$. À $e = t slash 6$ elle a doublé, et l'autre bord ne porte plus rien.

*Au-delà*, le joint s'ouvre. La pression devient un triangle. Son centre est au tiers, et doit se trouver sous la charge, à $t slash 2 - e$ du bord. Sa longueur est donc trois fois cette distance :

$ l_c = 3 (t / 2 - e) quad "et" quad sigma_max = (2 N) / l_c $ <eq-tri>

*À l'écrasement*, la matière cède au bord et la pression s'égalise. Un rectangle de pression $f_d$, centré sous la charge, a pour largeur $2 (t slash 2 - e) = t - 2 e$. D'où la formule 6.4 de l'Eurocode, sans rien d'empirique :

$ N_"Rd" = (t - 2 e) f_d = Phi t f_d, quad Phi = 1 - (2 e) / t $ <eq-phi>

#_a-retenir[Déplacer la charge vers l'axe vaut autant que renforcer le mur. Dans un mur de 50 cm, ramener l'écart de 15 à 5 cm fait passer $Phi$ de 0,40 à 0,80 : la résistance *double*.]

== Effort et moment ensemble

Avec $M = N e$, la @eq-phi donne le plus grand moment que porte la section :

$ M = (N t) / 2 (1 - N / (t f)) $ <eq-mn>

#_fig(image("images/interaction.svg", width: 100%), [Ce que porte une section rectangulaire sans traction. À gauche du trait pointillé, le joint reste entièrement serré.], inset: 5pt) <fig-mn>

Le moment est nul sans effort, passe par un maximum quand $N = t f slash 2$, puis retombe. *Ajouter du poids aide un mur peu chargé* et condamne un mur très chargé. C'est pourquoi le site essaie toujours la charge permanente avec 1,35 *et* avec 1,0.

== L'écart réel

La théorie est simple ; c'est $e$ que l'on connaît mal. Le site place la réaction du plancher au tiers de son appui, côté vide : $e_f = t slash 2 - a slash 3$. Il ajoute le défaut de pose, $h_"ef" slash 450$ ou le faux aplomb mesuré, et garde au moins $0,05 t$ (6.1.2.2).

#croquis("appui", [Mur d'exemple du site, à l'échelle. L'axe est en trait mixte. La charge du dessus passe dans l'axe, celle du plancher à #n(100 * M.ef, d: 1) cm.]) <fig-appui>

=== Exemple, pas à pas

Mur du site : brique de 50 cm, plancher en bois posé sur 20 cm.

+ *Charges majorées.* Du dessus : $1,35 times 40 + 1,5 times 5$ = 61,5 kN/m. Du plancher : $R$ = #u(R.arete.R, "kN/m", d: 1). Total : $N$ = #u(M.tete.NEd, "kN/m", d: 1).
+ *Point d'appui.* Au tiers de 20 cm, soit 6,7 cm du bord. Le bord est à 25 cm de l'axe : $e_f = 25 - 6,7$ = #u(100 * M.ef, "cm", d: 1).
+ *Moment.* $M = R e_f$ = #n(R.arete.R, d: 1) × #n(M.ef, d: 3) = #u(R.arete.R * M.ef, "kN·m/m").
+ *Écart moyen.* $M slash N$ = #u(100 * R.arete.R * M.ef / M.tete.NEd, "cm", d: 1). La charge du dessus, quatre fois sur cinq du total, ramène tout vers l'axe.
+ *Défaut de pose.* On ajoute $h_"ef" slash 450$ = #u(100 * M.einit, "cm", d: 1). Écart total : #u(100 * M.tete.e, "cm", d: 1).
+ *Résistance.* $Phi = 1 - 2 times #n(100 * M.tete.e, d: 1) slash 50$ = #n(M.tete.phi), et $N_"Rd"$ = #u(M.tete.NRd, "kN/m", d: 0).

#_a-retenir[Le même plancher au dernier étage, sans rien au-dessus, garde tout son écart : #n(100 * M.ef, d: 1) cm au lieu de #n(100 * R.arete.R * M.ef / M.tete.NEd, d: 1). $Phi$ tombe vers 0,2. *C'est en haut que les murs penchent et que les planchers se décrochent.*]

= Le mur qui plie

== Euler, sans traction

Un mur parfaitement droit et élastique flambe sous la charge d'Euler :

$ P_E = (pi^2 E t^3) / (12 h^2) $ <eq-euler>

Cette formule se lit : épaisseur au *cube*, hauteur au *carré*. Un mur deux fois plus mince flambe sous une charge huit fois plus faible.

#croquis("flambe", [Mur de 22 cm, haut de 2,80 m, chargé près du bord. Flèche dessinée : 9 cm, très exagérée. Le schéma, la déformée et le moment sont alignés en hauteur sur le mur.]) <fig-flambe>

*Pourquoi il plie davantage que prévu.* Posée à l'écart $e$, la charge crée d'abord un moment $N e$, le même sur toute la hauteur. Le mur se courbe de $w$. La charge se trouve alors à $e + w$ de l'axe, et le moment devient :

$ M = N (e + w) $ <eq-second>

Ce moment plus grand courbe encore le mur, et ainsi de suite. Pour un mur qui resterait élastique et sans joint ouvert, la suite converge ; à mi-hauteur, le moment vaut $N e$ multiplié par :

$ k = 1 / cos(pi / 2 sqrt(N slash P_E)) $ <eq-ampli>

#_tab(([$N slash P_E$], [0,10], [0,25], [0,50], [1]), cols: (1.2fr, 1fr, 1fr, 1fr, 1fr), align-corps: center,
  [Moment × ], [#n(R.amplification.at("0.1"))], [#n(R.amplification.at("0.25"))], [#n(R.amplification.at("0.5"))], [infini])

À la moitié de la charge d'Euler, le moment a déjà plus que doublé. C'est le sens d'un *ventre* dans un mur : il n'est pas seulement un signe, il *fabrique* du moment.

Dans une maçonnerie, c'est pire. Si la charge est décalée, le joint s'ouvre, et la partie ouverte ne raidit plus rien. Soit $w$ la distance de la charge au bord serré. Le triangle a pour base $3w$, et le mur se courbe de $sigma_max slash (3 w E)$ :

$ (dif^2 w) / (dif x^2) = (2 N) / (9 E w^2) $ <eq-yokel>

Quand le mur plie, $w$ diminue, donc la courbure augmente, donc $w$ diminue encore. En intégrant deux fois et en cherchant la plus grande charge possible, on trouve :

$ N_"cr" = #n(R.yokel.c) (1 - (2 e) / t)^3 P_E $ <eq-ncr>

Cette charge est atteinte quand, à mi-hauteur, $w$ est tombé à #pct(R.yokel.s) de sa valeur en tête. Yokel a publié la même solution en 1970 @yokel. Écrite avec ses notations, sa constante est 0,64 ; la nôtre donne #n(R.yokel.c * 2 / 3).

Le cube change tout. À $e = t slash 4$, il ne reste que *un huitième* de la charge d'Euler. Et la rupture est brutale : rien n'avertit, sauf un ventre qui grandit.

== La formule de l'annexe G

Un vrai mur s'écrase un peu et flambe un peu. L'Eurocode propose une courbe en cloche :

$ Phi_m = (1 - (2 e) / t) exp(-u^2 / 2) $ <eq-g>

$ u = (lambda - 0,063) / (0,73 - 1,17 e slash t), quad lambda = h_"ef" / t sqrt(f_k / E) $ <eq-u>

Le premier facteur est la @eq-phi ; le second fait baisser $Phi$ avec la hauteur. Sous un élancement de 2 environ, $u = 0$ : le mur ne fait que s'écraser.

Nous l'avons comparée à un calcul direct. Le mur est articulé en haut et en bas, avec le même écart aux deux bouts. Il suit la parabole-rectangle de l'Eurocode, sans traction. L'équation de sa déformée est intégrée numériquement.

#_fig(image("images/phi.svg", width: 100%), [Réduction à mi-hauteur selon l'élancement, pour trois écarts.], inset: 5pt) <fig-phi>

#_tab(([$e slash t$], [$h_"ef" slash t$], [Annexe G], [Calcul direct], [Écart]), align-corps: center, cols: (1fr,) * 5,
  ..R.ecarts.map(x => ([#n(x.e)], [#x.el], [#n(x.annexe)], [#n(x.direct)], [#if x.ecart > 0 [+]#n(100 * x.ecart, d: 0)~%])).flatten())

L'accord est bon pour une charge peu décalée. *Pour $e = t slash 4$, la formule est plus optimiste que notre calcul*, de 12~% environ entre 10 et 20 d'élancement. Le coefficient $gamma_M$ couvre largement cet écart, mais un mur ancien, mince et chargé au bord, mérite mieux qu'un taux de 0,95.

== Ce qui raccourcit la hauteur

$h_"ef"$ est la hauteur entre deux points où le mur ne plie pas. Un plancher en béton qui prend les deux tiers du mur le tient : $h_"ef" = 0,75 h$. Un plancher en bois *non attaché* ne tient rien : le mur de deux étages devient un seul mur deux fois plus haut, et $P_E$ est divisée par quatre. Voilà pourquoi l'on cherche les ancres de façade avant de calculer.

= Le mur poussé de côté

== Dans son épaisseur : l'effet de voûte

Un mur coincé entre deux appuis solides ne peut pas plier sans s'allonger. Il se cale : une voûte plate se forme *dans* son épaisseur.

#croquis("voute", [Un mètre de mur de 22 cm, vu d'en haut, calé entre deux poteaux. La poussée passe d'un poteau à l'autre par une voûte cachée, en rouge. Cercles : rotules. Flèche dessinée : 6 cm, exagérée.]) <fig-voute>

*Ce que l'on voit.* Poussé du bas vers le haut de l'image, le mur se casse au milieu en deux moitiés. Chacune tourne. Aux poteaux, elle s'appuie par son bord arrière ; au milieu, par son bord avant. La ligne qui joint ces trois points est une voûte tournée *contre* la poussée.

L'Eurocode suppose trois rotules, avec une zone serrée de $0,1 t$ à chacune (6.3.2). La flèche de la voûte est alors $r = 0,9 t$. La pression admise dans la zone serrée est $1,5 f_d$, d'où la poussée $N = 1,5 f_d t slash 10$. Coupons au milieu et prenons les moments d'une moitié autour de la rotule centrale. Le poteau retient $q l slash 2$, à la distance $l slash 2$ ; la charge de la moitié, $q l slash 2$, agit à $l slash 4$ ; la poussée $N$ agit avec le bras $r$. Il reste $q l^2 slash 8 = N r$, d'où :

$ q = (8 times 0,15 times 0,9) f_d (t / l)^2 = 1,08 f_d (t / l)^2 $ <eq-voute>

L'Eurocode arrondit à $q = f_d (t slash l)^2$.

#note[Mur de 22 cm entre deux poteaux espacés de 2,80 m, $f_d$ = 1 MPa : $q$ = #u(R.voute.q, "kN/m²", d: 1), et une poussée de #u(R.voute.Nad, "kN", d: 0) par mètre de hauteur. C'est plusieurs fois un vent courant. Mais les poteaux doivent reprendre la poussée.]

*Et s'il y a un vide au bord ?* Le mur doit d'abord se casser et tourner pour se caler. Si les deux moitiés restent rigides, la géométrie donne sa flèche, qui se retranche de $r$ :

#let j = R.voute.jeu
#_tab(([Vide total], [Flèche avant de se caler], [Résistance restante]), cols: (.8fr, 1.2fr, 1fr), align-corps: center,
  ..("5", "10", "20").map(k => ([#k mm], [#n(1000 * j.at(k).w, d: 0) mm], [#pct(j.at(k).reste)])).flatten())

Au-delà de #n(R.voute.jeu_max, d: 0) mm de vide, ce mur passe entre ses appuis sans jamais se caler. Un vide de quelques millimètres coûte donc peu de résistance finale, mais il laisse le mur *se fissurer et bouger d'un coup*. L'Eurocode demande un joint rempli ; sur l'existant, glisser une lame dans le joint le long du poteau dit tout de suite s'il l'est.

Trois conditions de l'Eurocode : des appuis capables de porter la poussée, une contrainte verticale d'au moins 0,1 MPa, un élancement de 20 au plus. Le site ne fait pas ce calcul.

== Dans sa longueur : le contreventement

Poussé dans son plan, un mur peut basculer, glisser ou se fissurer en escalier.

#croquis("contrevent", [Mur de l'exemple 5.5 @hurez, épais de 20 cm. Les cotes et la zone serrée sont à l'échelle ; l'ouverture des joints, de 2,5 cm, est exagérée.]) <fig-cv>

*Où passe la charge au pied.* La poussée $V$, en tête, veut faire tourner le mur autour de son pied droit. Le moment des forces autour du pied gauche, divisé par la charge verticale, place la réaction à $e_a$ de ce pied. Elle n'est plus qu'à $l - e_a$ du bord droit. Le pied serré s'étend d'autant de chaque côté de la réaction ; plus à gauche, le joint est ouvert.

*Pourquoi un escalier.* La charge descend en biais, du point poussé vers le pied opposé. En travers de ce biais, la maçonnerie est tirée. Elle s'ouvre par les joints, plus faibles que les blocs : une fissure qui descend en marches *dans le sens de la poussée*. Le dessin de l'escalier dit donc de quel côté le mur a été poussé.

Le glissement suit une loi de frottement, dite de Mohr-Coulomb (3.6.2) :

$ f_"vk" = f_"vk0" + 0,4 sigma_d <= 0,065 f_b $ <eq-vk>

$f_"vk0"$ est l'adhérence du mortier ; 0,4 est le frottement ; $0,065 f_b$ signale que les blocs se fendent avant que les joints ne glissent. Seule la longueur serrée compte.

#let x = R.ex55
#note[Exemple 5.5 : $V$ = 16 kN, $N$ = 60 kN, mur de 3 m. La charge se place à #u(x.ea, "m") du bord, la longueur comprimée vaut #u(x.lc, "m"), $sigma_d$ = #u(x.sd, "MPa", d: 3), $f_"vk"$ = #u(x.fvk, "MPa"). Le mur résiste à #u(x.VRd / 1000, "kN", d: 1).

Le livre prend une pression uniforme sur $2 (l - e_a)$. Avec le triangle de la @eq-tri, la longueur serait $3 (l - e_a)$, soit #u(x.lc_tri, "m"), et la pression moyenne plus faible.]

= La charge concentrée

Une poutre pose quelques dizaines de kilonewtons sur un carré de 20 cm. Juste dessous, la maçonnerie devrait éclater. La matière voisine, non chargée, la *serre*, comme les blocs serrent le mortier. L'Eurocode le compte par un coefficient $beta$ (6.1.3) :

$ beta = (1 + 0,3 a_1 / h_c) (1,5 - 1,1 A_b / A_"ef") $ <eq-beta>

avec $1 <= beta <= min(1,25 + a_1 slash (2 h_c) ; 1,5)$.

#_fig(image("images/charge.svg", width: 92%), [Diffusion à 60° jusqu'à mi-hauteur : elle donne la longueur $l_"efm"$ et l'aire $A_"ef" = l_"efm" t$.], inset: 5pt) <fig-ch>

Chaque terme a un sens. $A_b slash A_"ef"$ mesure la place qui reste autour de l'appui : plus elle est grande, plus le serrage est fort. $a_1$ est la distance au bout du mur : *au ras d'une ouverture, rien ne serre de ce côté*. Le plafond de 1,5 correspond à des blocs pleins ; pour des blocs creux, $beta = 1$.

Deux limites. La charge doit rester à $t slash 4$ de l'axe au plus. Et le même mur doit encore passer à mi-hauteur, où la charge s'ajoute au reste.

#note[Page Mur : poutre de 58,5 kN posée sur 20 × 25 cm. $beta$ = #n(M.appui.beta), résistance #u(M.appui.NRd, "kN", d: 1).]

#let q = R.arete
== Quand l'arête de l'appui s'écrase

Un plancher qui fléchit *tourne* sur son appui. L'arrière se soulève, l'arête du mur prend tout. Le site, lui, place la réaction au tiers de l'appui.

#croquis("arete", [Dalle de 16 cm posée sur 20 cm. La largeur écrasée est à l'échelle : 2 cm à peine. Seule la rotation de la dalle est exagérée, douze fois.]) <fig-arete3d>

#_fig(image("images/arete.svg", width: 100%), [Coupe du bord du mur ; le vide est à gauche. En rouge, la pression et la réaction.], inset: 5pt) <fig-arete>

*Combien tourne-t-il ?* Une travée simple, chargée uniformément et fléchie de $f$, tourne aux appuis de $theta = 3,2 f slash L$. Pour $f = L slash 300$, c'est 11 mm/m. Or l'arrière de la dalle de notre exemple décolle dès #n(q.dalle.colle, d: 1) mm/m. *La règle du tiers ne décrit donc pas une dalle qui a fléchi.*

*Jusqu'où va la réaction ?* À la limite, l'arête s'écrase partout à $f_d$. Pour une réaction $R$ par mètre d'appui, il faut une profondeur $x_c$ :

$ x_c = R / f_d, quad e_f = t / 2 - x_c / 2 $ <eq-arete>

C'est le bloc plastique de l'Eurocode (annexe C, paragraphe 5 et figure C.2). Il limite $x_c$ à $0,1 t$, et prévient que la rotation peut alors *fissurer la face opposée* du mur.

Entre les deux, le calcul suit la parabole-rectangle sous un plancher incliné.

#_fig(image("images/rotation.svg", width: 100%), [Où passe la réaction, pour un appui de 20 cm et #n(q.R, d: 0) kN/m. Traits gris : flèches de L/500 et L/300.], inset: 5pt) <fig-rot>

#let lig(nom, c) = ([#nom], [#n(c.tiers.phi)], [#n(c.fleche.at("300").phi)], [#n(c.bord.phi)], [−#n(100 * (1 - c.fleche.at("300").phi / c.tiers.phi), d: 0)~%])
#_tab(([$Phi$ en tête], [Tiers], [L/300], [Arête écrasée], [Perte à L/300]), cols: (1.7fr, .7fr, .7fr, .95fr, .95fr), align-corps: center,
  ..lig("Mur de 50 cm, solives", q.solives), ..lig("Mur de 50 cm, dalle", q.dalle), ..lig("Mur de 22 cm, dalle", q.mince))

- *Sous des solives*, l'effet est faible. Le bois s'écrase en travers, bien plus souple que le mur : il répartit. La réaction est aussi plus concentrée, donc la zone écrasée plus profonde.
- *Sous une dalle*, la réaction passe à #n(100 * q.dalle.fleche.at("300").d, d: 1) cm de l'arête, non à 6,7.
- *Sur un mur mince peu chargé au-dessus*, la perte est lourde. Rien ne ramène la charge vers l'axe : c'est le cas du *dernier étage*.

#note[Hypothèses. Solives de 7,5 cm tous les 50 cm, $beta = 1,5$, bois C18 ($E_90$ = 300 MPa, 10 cm écrasés). Mur de 22 cm : appui de 10 cm, 10 kN/m au-dessus, hauteur de 2,50 m. Sous l'appui, la maçonnerie se raccourcit sur une hauteur égale à sa profondeur. Diviser ou multiplier cette hauteur par deux déplace la réaction de 0,3 cm au plus pour la dalle, de 1,2 cm pour les solives.]

*Faut-il craindre l'écrasement lui-même ?* Pas toujours. L'arête s'épaufre, la réaction recule un peu, et le mouvement s'arrête. Mais la maçonnerie est peu ductile : l'Eurocode arrête son raccourcissement à 3,5 mm/m pour des blocs pleins, 2 pour des blocs creux (6.6.1). Il ne faut pas compter sur une redistribution libre, comme dans l'acier. Le vrai danger est l'écart $e$, qui fait plier le mur.

*Sur place, chercher :*
- des éclats ou un joint broyé sous l'arête, côté pièce ;
- un jour à l'arrière de l'appui, à l'endoscope ;
- une fissure horizontale dehors, au niveau du plancher ;
- une flèche de plancher forte, ou un appui très court.

*Pour y remédier :* réduire la flèche ; ou reculer la réaction, avec une bande souple de 2 à 3 cm le long de l'arête ou une semelle centrée. Vérifier alors la pression sur la longueur restante.

#_a-retenir(titre: "Avec la page Mur du site")[Elle place la réaction au tiers de l'appui. Pour une dalle fléchie, ou un mur de moins de 30 cm, choisir « plancher fléchi » : la page applique alors la @eq-arete, et vérifie que l'arête peut porter la réaction.]

= L'arc

== Les trois hypothèses de Heyman

En 1966, Jacques Heyman applique à la pierre la théorie des ruptures mise au point pour l'acier @heyman. Il pose trois hypothèses :

+ la maçonnerie *ne résiste pas à la traction* ;
+ elle résiste à toute compression ;
+ les blocs *ne glissent pas* les uns sur les autres.

La première est prudente. La deuxième est presque vraie, puisque les contraintes sont faibles ; le site la corrige en gardant assez de matière serrée. La troisième se vérifie, et tombe parfois : arc très plat, joint gras, blocs mal taillés. Une relecture récente détaille les cas où il faut les corriger @boothby.

== Deux théorèmes, et ce qu'ils permettent

*Théorème statique.* Si l'on trouve une ligne de poussée en équilibre avec les charges, et partout dans l'épaisseur, l'arc tient. Peu importe que ce soit la vraie : l'ouvrage en trouvera une au moins aussi bonne.

*Théorème cinématique.* Si l'on trouve un mouvement, avec assez de rotules, où les charges fournissent plus de travail qu'elles n'en consomment, l'arc tombe.

Le premier donne une charge sûre, le second une charge trop grande. Quand les deux se rejoignent, on a la charge de ruine.

#_a-retenir[On ne cherche pas l'état *réel* de la voûte. Il change avec chaque saison et chaque tassement. On cherche si un état d'équilibre *existe*. C'est ce qui rend le calcul possible sur un ouvrage dont on ignore l'histoire.]

== Tracer la ligne

Coupons l'arc à un joint. La partie entre la clé et ce joint porte le poids $W$, dont la résultante passe à la distance $x_W$ de l'axe. La poussée $H$ entre à la clé, à la hauteur $y_0$. L'équilibre des moments donne le point de passage, à la distance $rho$ du centre, sur le joint incliné de $theta$ :

$ rho = (H y_0 + W x_W) / (H cos theta + W sin theta) $ <eq-rho>

Il reste deux inconnues, $H$ et $y_0$ : d'où une infinité de lignes. L'arc tient si l'une d'elles reste partout entre l'intrados et l'extrados.

*Ordre de grandeur, à la main.* Pour une charge à peu près uniforme $q$ sur une portée $l$ et une flèche $f$ :

$ H = (q l^2) / (8 f) $ <eq-h>

#let p = R.parabole
#note[Arc du site, 3 m d'ouverture, 90 cm sous clé, 33 cm d'épaisseur. Poids et charges majorés : #u(p.q, "kN/m", d: 1). Flèche prise à mi-épaisseur : #u(p.fleche, "m"). La @eq-h donne *#u(p.H, "kN", d: 1)*. Le site, qui cherche la vraie ligne joint par joint, trouve *#u(A.Hmax, "kN", d: 1)*.]

Deux conséquences. *Un arc surbaissé pousse plus* : diviser la flèche par deux double la poussée. Et il pousse *toujours*, même sans charge.

== Entre deux poussées

#let an = R.anneau
#_fig-large(image("images/arc.svg", width: 92%), [Plein cintre sous son poids, épaisseur de 15 % du rayon. Les deux lignes extrêmes qui tiennent dans l'épaisseur. Cercles : rotules ; aux naissances, la ligne touche aussi le bord.], inset: 6pt) <fig-arc>

Un arc peut pousser plus ou moins, selon le mouvement de ses appuis. Pour le plein cintre de la @fig-arc, la poussée va de #pct(an.mini.H_sur_poids) à #pct(an.maxi.H_sur_poids) du poids total.

#croquis("arc", [Arc de 4 m de diamètre moyen, dont chaque appui recule de 10 cm. Les claveaux sont rigides : la descente de la clé est calculée, pas dessinée au jugé.]) <fig-arc3d>

*Si les appuis s'écartent*, même peu, l'arc s'ouvre et prend sa poussée la plus faible. Une fissure apparaît *dessous à la clé*, et *dessus aux reins*, à #n(an.mini.rotule, d: 0)° de la verticale. Trois rotules : l'arc est stable, et l'on sait enfin où passe la ligne. Un arc fissuré ainsi est *mieux connu* qu'un arc intact.

*Combien descend la clé ?* La géométrie suffit. Les bas de l'arc suivent leur appui. Chaque morceau du haut, rigide, tourne entre la rotule du rein et celle de la clé. Pour 20 cm d'écartement en tout, la clé de la @fig-arc3d descend de *#u(100 * G.arc.ancres._dcle, "cm", d: 0)*. Mesurer les deux sur place, et comparer, dit si l'arc bouge bien ainsi.

Si l'écartement continue, la clé descend, la flèche diminue et la poussée remonte : l'appui cède davantage @ochsendorf. C'est un pronostic à part entière ; la vitesse d'écartement compte plus que l'ouverture de la fissure.

== L'épaisseur minimale

Amincissons l'anneau : les deux lignes extrêmes se rapprochent, puis se confondent. Il n'existe alors plus qu'une ligne, qui touche les bords en cinq points. Notre calcul donne une épaisseur de *#n(an.tmin, d: 4) fois le rayon moyen*, la valeur de Milankovitch, que le site retrouve aussi. La question est encore étudiée @cocchetti.

Le *coefficient géométrique* est le rapport de l'épaisseur réelle à l'épaisseur nécessaire. Pour l'arc du site, le taux de #n(A.taux) correspond à un coefficient de #n(1 / A.taux, d: 1).

= Le mur qui retient des terres

#let Z = S.soutenement
#let T = R.soutenement
#let z0 = Z.cas.at(0)

Un mur de soutènement en pierre n'a qu'une arme : son poids. Il tient comme l'arc, par une ligne de poussée qui doit rester dans son épaisseur.

== Ce que poussent les terres

Un sol sans cohésion ne tient pas debout tout seul. Si le mur cède un peu, un *coin* de terre se détache et glisse derrière lui. Coulomb cherche le coin qui pousse le plus. Pour un plan de glissement incliné de $theta$, un mur lisse et un terrain plat, l'équilibre du coin donne :

$ P = (gamma h^2) / 2 dot tan(theta - phi) / (tan theta) $ <eq-coin>

$phi$ est l'angle de frottement du sol, $gamma$ son poids, $h$ la hauteur retenue.

#_fig(image("images/coulomb.svg", width: 100%), [Poussée selon la pente du plan de glissement, pour $phi$ = 30°.], inset: 5pt) <fig-coulomb>

La poussée est la plus forte pour $theta = 45° + phi slash 2$. Elle vaut alors $K_a gamma h^2 slash 2$, avec :

$ K_a = (1 - sin phi) / (1 + sin phi) $ <eq-ka>

Rankine trouve la même valeur par un autre chemin. Pour $phi$ = 30°, $K_a = 1 slash 3$ : à chaque profondeur, la terre pousse de côté avec *le tiers de son poids*. La pression grandit avec la profondeur, c'est un triangle, et sa résultante passe au tiers de la hauteur. Une charge $q$ posée en surface ajoute $K_a q$ sur toute la hauteur.

#note[Cette poussée suppose que le mur a bougé un peu. Un mur bloqué, comme une cave tenue par son plancher, reçoit davantage : environ $1 - sin phi$, soit la moitié du poids au lieu du tiers.]

== Ce que le mur répond

Le poids descend, la terre pousse de côté. Leur résultante s'incline et s'approche de l'arête avant à mesure que l'on descend : c'est la ligne de poussée de la @fig-poids.

#croquis("poids", [Mur de l'exemple du site, à l'échelle, pour un mètre de long. Poids, poussée et pressions sont les valeurs réelles, non majorées. En rouge, la ligne de poussée calculée joint par joint.]) <fig-poids>

=== Exemple, pas à pas

+ *Poids.* Section : $0,60 times 2,20 + 0,90 times 2,20 slash 2$ = 2,31 m². À 22 kN/m³ : #u(z0.N, "kN", d: 1).
+ *Poussée.* $(19 times 2,2^2 slash 2 + 2,5 times 2,2) slash 3$ = #u(z0.P, "kN", d: 1), à #u(T.hP, "m") du pied.
+ *Point de passage au pied.* Les moments autour de l'arête avant donnent $(#n(z0.N, d: 1) times #n(T.xN) - #n(z0.P, d: 1) times #n(T.hP)) slash #n(z0.N, d: 1)$ = #u(T.ligne.last().x, "m") de cette arête.
+ *Écart à l'axe.* $1,50 slash 2 - #n(T.ligne.last().x)$ = #u(100 * z0.e, "cm", d: 1). Le tiers central va jusqu'à 25 cm : le joint reste serré.
+ *Glissement.* Le pied frotte et s'oppose à la poussée. Avec les coefficients de l'Eurocode, le site trouve un taux de *#n(z0.G)*. C'est le contrôle le plus serré.

Un mur poids a donc trois façons de céder : *glisser* sur sa base, *basculer* autour de son arête avant, *poinçonner* le sol sous cette arête. Il peut aussi s'ouvrir à un joint plus haut, d'où le calcul joint par joint.

== L'eau, d'abord

#_tab(([Mur de l'exemple], [Poussée, kN], [$e$, cm], [Taux, glissement], [Taux, sol]), cols: (1.9fr, 1fr, .7fr, 1.1fr, .8fr), align-corps: center,
  ..Z.cas.map(c => ([#c.nom], [#n(c.P, d: 1)], [#n(100 * c.e, d: 0)], [#n(c.G)], [#if c.sol > 10 [> 10] else [#n(c.sol)]])).flatten())

L'eau pousse trois fois plus que la terre à poids égal, puisque rien ne la retient : son « $K_a$ » vaut 1. Elle soulève aussi le mur et l'allège. *Avec de l'eau jusqu'en haut, la poussée double* et la réaction passe à #n(75 - 100 * Z.cas.last().e, d: 0) cm de l'arête : ce mur, correct à sec, ne tient plus. Avec de l'eau à mi-hauteur, il ne vérifie déjà plus ni le glissement ni le sol.

#_a-retenir[Une barbacane bouchée change plus le résultat que toutes les autres erreurs de calcul. Avant de renforcer un mur, chercher par où sort l'eau.]

Un mur de *pierre sèche* se draine tout seul. Le rejointoyer au ciment lui ôte cette qualité, et peut le faire tomber.

== Ce que l'on voit sur un mur qui cède

- *Un ventre, souvent au tiers bas* : c'est là que passe la résultante de la poussée. Le mur se dédouble, ou un joint glisse.
- *Un fruit qui s'inverse* : le mur tourne autour de son arête avant. Le sol cède sous elle.
- *Une fissure verticale entre deux parties du mur, avec un décalage* : l'une avance, l'autre est tenue, par un angle ou par un sol meilleur.
- *Une fissure dans le sol, parallèle au mur, en haut* : c'est la trace du coin. Sa distance au mur donne une idée de la pente du plan de glissement.
- *Des coulures, du calcaire, une végétation sur une ligne* : l'eau traverse, ou s'arrête là.

Le guide « Sol et fondations » et la page Soutènement du site donnent les vérifications complètes. Les désordres sont classés et photographiés par le Cerema @cerema.

#let C = json("donnees/cheminee_calcules.json")
#let CD = json("donnees/cheminee.json")
#let cj = C.joints
#let cm = C.majore
= La cheminée industrielle

Une cheminée d'usine est un cas pur : un seul élément, debout, sans rien qui le tienne. Elle réunit tous les chapitres précédents, et en ajoute deux : le vent qui la *fait vibrer*, la chaleur qui la *fend*.

#warn[*Deux cheminées dans ce chapitre.* L'*exemple*, de 37 m, sert à expliquer. Ses proportions viennent d'une cheminée portugaise étudiée en détail @mundet : fruit de 5~%, paroi de 84 cm en bas et 24 cm en haut, réduite de 12 cm à chaque palier. Et une *cheminée réelle*, de 36 m, photographiée (@fig-tour) et mesurée sur photo : 3,6 m de diamètre au socle, 1,65 m en tête. Elle est calculée au 9.7. L'épaisseur de ses parois reste *supposée*, et rien ici ne remplace son diagnostic.]

#let _vu(f, l) = [#image("images/photos/vue_" + f + ".jpg", width: 100%) #text(size: 7.5pt)[#l]]
#_fig-large(grid(columns: (1fr, 1fr, 1fr), gutter: 7pt,
  _vu("ensemble", [*a.* De loin : l'axe, le fruit, les changements de brique.]),
  _vu("tete", [*b.* La tête : chapeau ajouté, cerclages plus serrés.]),
  _vu("couronne", [*c.* La couronne du socle, cassée : des briques peuvent tomber.]),
  _vu("entree", [*d.* L'entrée murée : paroi plus mince.]),
  _vu("conduit", [*e.* Au pied, un conduit ouvert : du vide.]),
  _vu("boulons", [*f.* Ici, le cerclage ne touche plus.]),
), [La cheminée réelle de ce chapitre, du plus loin au plus près. Photos : O. Turlier.], inset: 5pt) <fig-tour>

#croquis("cheminee", [Cheminée d'exemple, à l'échelle, paroi coupée à droite. Vent caractéristique, effets des rafales compris. En vert, la zone où le joint reste entièrement serré. Les cerclages sont dessinés, pas comptés.]) <fig-cheminee>

== Poids et vent

*Le poids* se calcule par tronçons : #u(C.W, "kN", d: 0) en tout, soit environ #n(C.W / 9.81, d: 0) tonnes. Le centre de gravité est à #u(C.zG, "m", d: 1) du sol, au tiers de la hauteur environ : le fruit et les paliers servent à cela.

*Le vent* suit l'Eurocode 1 @ec1. Sur un mètre de hauteur, la force est :

$ w = c_s c_d dot c_f dot q_p (z) dot D(z) $ <eq-vent>

- $q_p$, pression de pointe : #u(C.qp_10, "kN/m²") à 10 m, #u(C.qp_haut, "kN/m²") en tête, pour un vent de base de #CD.vent.vb m/s en terrain dégagé. Cette vitesse est *supposée* : elle se lit sur la carte de l'annexe nationale.
- $c_f$ = #n(C.cf), forme ronde : le vent la contourne. Une tour carrée recevrait bien plus.
- $c_s c_d$ = #n(C.cscd) : la cheminée, souple, amplifie les rafales.

La largeur diminue vers le haut quand la pression augmente. Les deux se compensent, et $w$ reste proche de 3 kN/m. Le moment à la base vaut #u(cj.at(0).M, "kN·m", d: 0).

== Un anneau qui ne tire pas

La section est un anneau, de rayons $R$ dehors et $r$ dedans. Le raisonnement du chapitre 3 se refait à l'identique. Le joint reste serré tant que :

$ e = M / N <= (R^2 + r^2) / (4 R) $ <eq-noyau>

Pour un disque plein, c'est $R slash 4$. Pour un anneau mince, $R slash 2$ : *le double*. À matière égale, creuser la section la rend plus stable. C'est l'une des raisons de la forme.

#_tab(([Hauteur, m], [$N$, kN], [$e$, m], [Limite, m], [Pression, MPa], [Taux à la rupture]), titre: [Vent caractéristique ; dernière colonne : vent × 1,5 et $f_d$ = 1 MPa], align-corps: center, cols: (.9fr, .9fr, .7fr, .9fr, 1fr, 1fr),
  ..cj.zip(cm).map(((a, b)) => ([#n(a.z, d: 1)], [#n(a.N, d: 0)], [#n(a.e)], [#n(a.noyau)], [#n(a.sig)], [#n(b.N / b.NRd)])).flatten())

Trois lectures.

- *Sous la tempête de calcul, aucun joint ne s'ouvre*, mais de peu : il suffit de multiplier le vent par #n(C.ouvre).
- *Joint ouvert ne veut pas dire ruine.* Avec le vent × 1,5, #pct(1 - C.serre_base) du diamètre de la base décolle, et la pression ne dépasse pas #u(cm.at(0).sig, "MPa").
- *La ruine* vient pour un vent multiplié par *#n(C.ruine, d: 1)*. Le côté serré s'écrase alors. Avec un mortier délavé, cette marge fond.

Au-delà de la limite, la pression n'a plus de formule simple. Le programme `python/cheminee.py` coupe l'anneau en 6 000 bandes et cherche la position du joint ouvert.

*Au pied*, la semelle supposée de #n(CD.semelle.B, d: 1) m de côté reçoit la charge à #u(C.sol.e, "m") de son axe. Le sol subit #u(C.sol.pmax, "kPa", d: 0) au plus, contre #n(C.sol.pmoy, d: 0) en moyenne.

== Elle se balance

Une cheminée est un diapason planté par le pied. Sa fréquence propre se calcule en équilibrant raideur et masse, tronçon par tronçon :

#_tab(([Module $E$, MPa], [1 500], [3 000], [5 000]), cols: (1.4fr, 1fr, 1fr, 1fr), align-corps: center,
  [Fréquence, Hz], [#n(C.f_souple)], [#n(C.f1)], [#n(C.f_raide)])

Elle fait donc un aller et retour par seconde environ. *Mesurer cette fréquence* avec un capteur posé en tête est un contrôle précieux : elle donne le module réel $E$, que nul essai de surface ne donne. Une fréquence qui baisse d'une année à l'autre signale une perte de raideur : fissures, joints vidés, pied qui cède.

*Le vent faible peut être le pire.* Derrière un cylindre, l'air se détache d'un côté puis de l'autre. Quand ce rythme tombe sur la fréquence propre, la cheminée oscille *en travers* du vent. La vitesse critique est :

$ v_"crit" = (D f_1) / (0","18) = #u(C.vcrit, "m/s", d: 0) $ <eq-vcrit>

C'est #n(3.6 * C.vcrit, d: 0) km/h, un vent ordinaire. Il n'est pas permis de négliger l'effet, sauf si $v_"crit"$ dépasse 1,25 fois le vent moyen en tête, ici #u(C.vm_haut, "m/s", d: 0).

Avec l'annexe E et un amortissement supposé de #pct(CD.vent.delta) (décrément), la tête se déplace de #u(1000 * C.tourbillons.y, "mm", d: 0) de part et d'autre. Le moment à la base atteint #u(C.tourbillons.M, "kN·m", d: 0), soit *#pct(C.tourbillons.M / cj.at(0).M) de celui de la tempête*. Et il se répète des milliers de fois.

== La chaleur la fend

#let ch = C.chaleur
#croquis("anneau", [Un mètre de fût, à 20 m de haut, à l'échelle. Seule l'ouverture des fissures est exagérée. À droite, les contraintes dans la paroi avant qu'elle ne se fende.]) <fig-anneau>

Les fumées chauffent la face intérieure. Elle veut s'allonger, l'extérieur froid l'en empêche. Pour un écart $Delta T$ entre les deux faces :

$ sigma = (E alpha Delta T) / (2 (1 - nu)) $ <eq-chaud>

Pour #CD.dT °C, ce serait #u(ch.sig, "MPa") de traction dehors. Or un joint en supporte environ #u(CD.ft, "MPa", d: 1). *La paroi se fend dès #n(ch.seuil, d: 0) °C d'écart.* Une cheminée qui a servi est donc, sauf exception, fissurée debout à l'extérieur. C'est une conséquence du service, pas un signe de ruine.

*De combien s'ouvrent-elles ?* Une fois fendue, la paroi se détend. Additionnées sur tout le tour, les ouvertures valent :

$ Sigma w = 2 pi R_m alpha Delta T $ <eq-ouv>

À 20 m de haut, #u(ch.ouverture.at(1).total, "mm", d: 1) à chaud, à partager entre toutes les fissures. *Des fissures dont la somme dépasse nettement cette valeur ont une autre cause*, ou ne se referment plus : du mortier est tombé dedans.

*À quoi servent les cerclages ?* Ils ne s'opposent pas à la fissure, ils la limitent. Ils gardent à l'anneau sa forme quand il est coupé en plusieurs morceaux. Fendu en morceaux qui glissent, un anneau perd sa raideur, comme le mur dédoublé. Un cerclage rompu se remplace donc.

Une cheminée arrêtée ne chauffe plus. Restent le soleil sur une face, le gel, et l'eau qui entre par le haut.

== Des fissures en X au pied

#let cx = C.croix
Un X, ce sont *deux fissures, donc deux tractions de sens différents*. Chaque branche se lit seule, perpendiculaire à ce qui la tirait. Reste à savoir si les deux ont agi l'une après l'autre, ou ensemble.

#croquis("croix", [Socle carré de 4 m de côté, à l'échelle, briques regroupées en blocs. Ouvertures exagérées : 6 cm. À gauche, deux poussées successives. À droite, une face tirée dans les deux sens à la fois.]) <fig-croix>

*L'une après l'autre : une poussée qui change de sens.* Poussé vers la droite, le socle se fend le long de la diagonale qui descend à droite. Poussé vers la gauche, le long de l'autre. C'est la signature d'un séisme, sur les faces *parallèles* à la poussée. Le vent peut-il en faire autant ? Dans l'anneau, il cisaille au plus de $tau = 2 V slash A$ :

#_tab(([Au pied du fût rond de l'exemple], [MPa]), cols: (2.6fr, 1fr), align-corps: center,
  [Pression due au poids], [#n(cx.s)],
  [Cisaillement de la tempête], [#n(cx.tau, d: 3)],
  [Traction en biais (@eq-mohr)], [#n(cx.s1, d: 3)],
  [Traction que supporte le joint], [#n(CD.ft)])

*Non, et de loin.* Le poids serre trop. Il faudrait une poussée de #u(cx.V, "kN", d: 0), #n(cx.fois, d: 0) fois la tempête, soit #pct(cx.part) du poids de la cheminée. Seul un fort séisme approche cette valeur. Les branches seraient alors raides, à #n(cx.pente, d: 0)° environ, et non à 45°. Les dommages des séismes se concentrent justement près de la base et dans le tiers supérieur @mundet.

*Ensemble : une peau tirée de tous les côtés.* L'écart de température tend la face extérieure autour du fût, *et aussi dans la hauteur*. Pour #CD.dT °C, c'est #u(cx.tour, "MPa") dans les deux sens. Dans la hauteur, le poids en retire une part : il reste #u(cx.debout, "MPa"), encore trois fois ce que le joint supporte. Dès #n(cx.dT, d: 0) °C d'écart, la face est tirée partout. Elle n'a plus de direction privilégiée, et se fend *par les joints*, en marches qui se croisent. Un mortier qui gonfle sous l'effet des sulfates agit de même.

*Le pied cumule.* Les fumées y entrent, donc il y fait le plus chaud. La fondation, froide, l'empêche de s'allonger. Et l'ouverture des fumées y concentre les efforts à ses coins, comme une fenêtre.

#_tab(([Ce que l'on relève], [Cause probable]), cols: (1.5fr, 1.2fr),
  [Un grand X par face, sur deux faces opposées, joints décalés], [Poussée qui change de sens : séisme],
  [Petits X ou losanges, sur toutes les faces, peu profonds], [Chaleur, mortier qui gonfle, ou peau mal liée (9.6)],
  [Branches qui partent des coins d'une ouverture], [Concentration d'efforts, trou mal renforcé],
  [Une branche bien plus large que l'autre], [Deux causes : souvent un tassement en plus],
)

#_a-retenir[Sonder la *profondeur*. Une fissure de peau se surveille. Un X qui traverse la paroi découpe le pied en quatre coins, et les deux de côté peuvent sortir : c'est là que passe tout le poids. Il faut alors éloigner les personnes, ceinturer le socle et appeler un bureau d'études.]

== La peau qui travaille seule

#let pe = C.peau
#let pm = C.peau_mince
#let _ph(f, l) = [#image("images/photos/peau_" + f + ".jpg", width: 100%) #text(size: 7.5pt)[#l]]
#_fig-large(grid(columns: (1fr, 1fr), gutter: 8pt,
  _ph("ligne-brisee", [*a.* Au pied : une ligne brisée suit les joints, rouverte à côté du mortier de réparation.]),
  _ph("losanges", [*b.* Plus haut : des joints refaits dessinent des losanges entre les cerclages.]),
  _ph("cerclage", [*c.* La fissure descend derrière le cerclage du bas.]),
  _ph("trou", [*d.* Un trou au pied : derrière la peau, un joint plat, sans brique cassée.]),
), [Une cheminée réelle, arrêtée, en pays de vent fort. Photos : O. Turlier.], inset: 5pt) <fig-peau-photos>

Cette cheminée n'a que des *boutisses* en façade. C'était l'usage : en 1897, Lefèvre les demande sur les deux parements, dehors et dedans. Le meilleur briquetier monte les parements, un autre remplit entre les deux @lefevre. De là à bâtir trois anneaux qui se touchent sans se tenir, il n'y a qu'un pas.

*Une façade en boutisses ne prouve donc pas que la paroi est liée.* Le lien n'existe que si la brique suivante chevauche le joint (@fig-coupe, à droite). Une étude portugaise décrit justement des briques en travers, placées pour relier les rangs @guedes.

#_fig-large(image("images/coupe.svg", width: 100%), [À gauche, coupe de principe de la même cheminée. Dehors : mesuré sur photo, à 10~% près, pour une hauteur totale de 36 m. Dedans : supposé, une demi-brique de moins à chaque ressaut. À droite, trois façons de bâtir une paroi de 45 cm, que rien ne distingue du dehors pour les deux premières. En rouge, le joint continu.], inset: 5pt) <fig-coupe>

*Le vent aplatit l'anneau.* Il pousse en face et aspire sur les côtés @ec1. Les flancs se courbent davantage : leur face extérieure est tirée, et s'ouvre *debout*. Ce n'est pas la flexion de la cheminée, qui ouvrirait des joints horizontaux. Par mètre de hauteur, sur un anneau de rayon moyen $R$ et d'épaisseur $t$ :

$ M = #n(pe.k) thin q R^2 quad "et" quad sigma = (6 M) / t^2 $ <eq-ovale>

#croquis("peau", [Tranche de 60 cm de la cheminée d'exemple, à 10 m de haut, peau de 22 cm. Vide et fissure exagérés : 9 et 5 cm.]) <fig-peau>

Diviser $t$ par deux multiplie $sigma$ par quatre. Tout dépend donc de ce qui est lié. À 10 m de haut sur l'exemple du chapitre, sous la tempête :

#_tab(([Ce qui résiste], [Traction, MPa]), cols: (2.4fr, 1fr), align-corps: center,
  [Paroi entière de #n(100 * pe.e, d: 0) cm, bien liée], [#n(pe.plein, d: 3)],
  [Peau de 22 cm, décollée], [#n(pe.seule)],
  [Peau de 11 cm, décollée], [#n(pm.seule)],
  [*Le joint supporte*, mortier sain], [*#n(pe.joint)*],
  [*Le joint supporte*, mortier mort], [*#n(pe.sec)*])

Le joint résiste par l'adhérence du mortier et par le frottement, sur la longueur où deux briques se chevauchent @ec6. Entre boutisses, c'est #n(5.75, d: 1) cm, *la moitié* de ce que donnent des panneresses.

Trois lectures.

- *Paroi liée* : le vent ne peut pas la fendre ainsi. Il s'en faut d'un facteur #n(pe.joint / pe.plein, d: 0).
- *Peau de 22 cm* : elle tient tant que le mortier est sain, et atteint sa limite quand il est mort.
- *Peau de 11 cm* : une seule tempête suffit.

Et un vide très mince suffit à la laisser seule : sous ce vent, elle ne bouge que de #u(pe.w, "mm", d: 1) pour 22 cm, de #u(pm.w, "mm", d: 0) pour 11 cm.

#note[*Ce que ce calcul n'explique pas.* Des fissures ouvertes de plusieurs millimètres, quand la peau ne bouge que de quelques dixièmes. Il faut alors qu'elles s'ouvrent peu à peu, des grains tombés dedans les empêchant de se refermer, ou qu'une autre cause pousse : eau, mortier qui gonfle, rouille, chaleur d'autrefois. Il ne dit pas non plus ce qui a décollé la peau.]

*Vent ou chaleur ?* Les études de cheminées attribuent souvent les fissures debout ou en zigzag à la chaleur @mundet. Les deux causes s'ajoutent volontiers. Trois indices les séparent.

#_tab(([Indice], [Vent sur une peau décollée], [Chaleur des fumées]), cols: (1fr, 1.3fr, 1.3fr),
  [Où], [Surtout les deux flancs, à angle droit du vent dominant], [Tout le tour],
  [Profondeur], [La peau seule], [Part de dehors, peut aller plus loin],
  [Aujourd'hui], [Bouge avec les rafales], [Ne bouge plus : la cheminée est froide],
)

*Ce qu'il faut faire.*

+ *Frapper la peau au marteau*, tout autour. Un son creux dit le vide.
+ *Carotter* sur une fissure et à côté : nombre de couches, longueur des boutisses, joint continu ou non.
+ *Suivre* l'ouverture avec le vent et la température, heure par heure.
+ *Calculer sans la peau* tant que son lien n'est pas prouvé : ni son épaisseur, ni sa raideur.

#_a-retenir[*Ne pas injecter d'abord.* Un coulis liquide pousse la peau vers le dehors. Une colonne de #u(pe.coulis_sec, "m", d: 1) suffit à ouvrir une peau de 22 cm au mortier mort, et #u(pm.coulis_sec, "m", d: 1) une peau de 11 cm. Épingler la peau au cœur, garder les cerclages serrés, puis injecter par petites hauteurs.]

== La cheminée des photos, calculée

#let PH = json("donnees/photo_calcules.json")
#let PE = json("donnees/photo_epaisse_calcules.json")
Le même programme, avec les cotes de la @fig-coupe. Le chapeau prend le vent, son poids est négligé. Pour mesurer ce que vaut l'hypothèse sur les parois, on la calcule aussi avec une demi-brique de plus partout.

#_tab(([], [Exemple, 37 m], [Photos, parois supposées], [Photos, + 11 cm]), cols: (1.25fr, .9fr, 1fr, .9fr), align-corps: center,
  [Poids, kN], ..(C, PH, PE).map(x => [#n(x.W, d: 0)]),
  [Moment au pied, kN·m], ..(C, PH, PE).map(x => [#n(x.joints.at(0).M, d: 0)]),
  [Fréquence, Hz], ..(C, PH, PE).map(x => [#n(x.f1)]),
  [Joint ouvert, × tempête], ..(C, PH, PE).map(x => [#n(x.ouvre)]),
  [*Ruine*, × tempête], ..(C, PH, PE).map(x => [*#n(x.ruine)*]))

*Plus mince et plus légère, elle a bien moins de marge.* Avec les parois supposées, un joint s'ouvre dès #pct(PH.ouvre) de la force de la tempête, et la ruine vient à #n(PH.ruine) fois cette force. Il faudrait 1,5. Une demi-brique de plus suffit à passer de l'autre côté : #n(PE.ruine).

#warn[*Ce n'est pas un verdict.* Les parois, le mortier, la fondation et la vitesse du vent sont supposés. Le résultat dit une seule chose : *11 cm de paroi décident de la réponse*. L'épaisseur se mesure donc avant de calculer, et avec elle ce qui est vraiment lié.]

== Le sol cède d'un côté, elle penche

Un ouvrage élancé pose un gros poids sur une petite surface. Que le sol soit un peu plus mou d'un côté, ou plus mouillé, et la cheminée penche. Un centimètre de tassement de plus d'un bord à l'autre, par mètre de largeur de fondation, la fait pencher de 1~%.

*Son poids travaille alors de travers, tous les jours.* Un côté est serré en permanence, l'autre desserré. Le grand vent vient *par-dessus* (@fig-penche).

#let ts = PH.tassement
#_fig-large(image("images/penche.svg", width: 100%), [Pression au pied de la cheminée des photos, parois supposées, si elle penchait de 2~%. Inclinaison dessinée : 5°. À droite, la tempête souffle vers le côté qui est descendu.], inset: 5pt) <fig-penche>

#_tab(([Penche de], [Serré, MPa], [Desserré, MPa], [Joint ouvert], [Ruine]), titre: [Cheminée des photos. Deux dernières colonnes : × tempête], cols: (.9fr, 1fr, 1.15fr, 1fr, .8fr), align-corps: center,
  ..ts.map(x => ([#n(100 * x.p, d: 1)~%], [#n(x.serre)], [#n(x.desserre)], [#n(x.ouvre)], [#n(x.ruine)])).flatten())

Trois lectures.

- *Le côté desserré n'est pas encore tiré.* Sans vent, il ne le serait qu'au-delà de #pct(PH.pente_seule, d: 1) d'inclinaison. Mais il a perdu sa réserve : à 2~%, #pct(1 - ts.at(3).desserre / ts.at(0).desserre) de sa pression.
- *Un vent plus faible suffit donc*, et il revient plus souvent. Le joint s'ouvre et se referme, le mortier s'use.
- *Le frottement baisse avec la pression.* De ce côté, la peau du 9.6 se fend plus facilement.

Une cheminée espagnole le montre : elle penche vers le nord-ouest, et ses fissures *en losanges* sont sur la face opposée, au sud-est @aspe. Là, pourtant, la fondation n'a pas tourné.

*Le mal s'entretient.* Le côté qui descend reçoit plus de charge, donc tasse davantage. Le vent dominant pousse toujours dans le même sens. Et si la fondation elle-même se fend au lieu de tourner d'un bloc, le socle s'ouvre avec elle, cette fois sans attendre le vent.

*Sol ou maçonnerie ?* La forme tranche. Le pied a tourné : la cheminée penche, mais reste *droite*. Elle est *courbe* : un côté s'est allongé, souvent par les *sulfates* des fumées ou de la pluie, qui font gonfler le mortier. Il faut un relevé de l'axe tous les 3 m, un nivellement du socle répété sur un an au moins, et un sondage de sol de chaque côté.

== Ce qu'il faut regarder


+ *La couronne*. La paroi y est mince, peu chargée, lavée des deux côtés. À Montijo, le mortier est d'autant plus érodé que l'on monte, et la couronne est à moitié tombée @mundet. C'est le premier danger pour les passants.
+ *Les fissures* : debout ou en zigzag, la chaleur ou une peau décollée ; *horizontales*, le joint qui s'ouvre, le gonflement, ou un choc.
+ *L'axe*, au théodolite ou au scanner, depuis deux directions.
+ *La profondeur des joints vidés*. Deux centimètres de chaque côté d'une paroi de 24 cm en ôtent 17~%.
+ *Le pied* : entrée des fumées, portes percées, qui suppriment une part de l'anneau là où l'effort est le plus grand.
+ *Les fers* : cerclages, échelons, paratonnerre. En rouillant, ils fendent la brique.

*Réparer* : refaire les joints à la chaux et la couronne d'abord, remplacer les cerclages ensuite. À Gérardmer, une cheminée de 38 m a été renforcée par un treillis de carbone dans un enduit minéral @gerardmer.

#note[*Ce que ce calcul ne dit pas.* Ni séisme, ni effet de la flèche sur le moment, ni ouverture au pied. L'annexe nationale du vent n'est pas lue. La résistance de la maçonnerie, 3 MPa, est supposée. Pour une vraie cheminée : relevé, carottes, fréquence mesurée, puis bureau d'études.]

#let F = json("donnees/fissures_calcules.json")
= Les fissures et les forces qui les créent

Une fissure est une flèche dessinée par le mur. Elle dit dans quel sens il était tiré, donc ce qui l'a tiré.

== La règle : perpendiculaire à la traction

En chaque point d'un mur, on peut trouver une direction où la matière est le plus tirée. La fissure s'ouvre *en travers* de cette direction. Pour un mur serré debout par une pression $sigma$ et cisaillé par $tau$ :

$ sigma_1 = -sigma / 2 + sqrt(sigma^2 / 4 + tau^2), quad tan 2 alpha = (2 tau) / sigma $ <eq-mohr>

$sigma_1$ est la traction, $alpha$ son angle avec l'horizontale. La fissure fait donc $90° - alpha$ avec l'horizontale.

#_tab(([Pression $sigma$, MPa], [Cisaillement $tau$, MPa], [Traction $sigma_1$, MPa], [Pente de la fissure]), cols: (1fr, 1.1fr, 1.1fr, 1fr), align-corps: center,
  ..F.mohr.map(m => ([#n(m.s / 1000)], [#n(m.t / 1000)], [#n(m.s1 / 1000)], [#n(m.pente, d: 0)°])).flatten())

*Plus le mur est chargé, moins il fissure, et plus sa fissure se redresse.* La même poussée laisse un escalier à 45° au dernier étage et une fente presque droite au rez-de-chaussée.

La maçonnerie ajoute sa règle : elle suit les *joints* tant qu'ils sont plus faibles que les blocs. Une fissure en biais devient un escalier. Si elle traverse les blocs, c'est que le mortier est trop dur, ou l'effort très fort.

#let chp = F.champs
#_fig-large(image("images/tractions.svg", width: 100%), [Mur de 12 × 6 m, épais de 40 cm, calculé par éléments finis avant toute fissure. Chaque trait montre le sens où la fissure s'ouvrirait, d'autant plus foncé que la traction est forte. L'échelle change d'un mur à l'autre. Le tassement du sol est dessiné très exagéré.], inset: 5pt) <fig-tractions>

La @fig-tractions montre six causes. Le calcul suppose un mur élastique de module 3 000 MPa, qui peut se décoller du sol. Il dit *où commence* la fissure, non où elle finit.

#_tab(([Cause], [Traction la plus forte, MPa], [Endroit]), cols: (1.5fr, 1fr, 1.5fr),
  [a. Un bout s'enfonce de 5 mm], [#n(chp.bout.max)], [en haut, au-dessus du point où le sol commence à céder],
  [b. Le milieu s'enfonce de 5 mm], [#n(chp.milieu.max)], [en bas, au milieu],
  [c. Comme a, avec fenêtres], [#n(chp.fenetres.max)], [aux coins des fenêtres],
  [d. Froid de 20 °C, pied tenu], [#n(chp.froid.max)], [au pied, aux deux bouts],
  [e. Poussée en tête, 200 kN], [#n(chp.plan.max)], [en haut, à droite],
  [f. Charge de 400 kN], [#n(chp.charge.max)], [sous la charge, à #u(F.H - chp.charge.y, "m", d: 1) de profondeur],
)

Le joint cède vers #u(F.ft, "MPa", d: 1). Deux leçons : *une fenêtre triple la traction* (#n(chp.fenetres.max / chp.bout.max, d: 1) fois ici), voilà pourquoi les fissures partent des coins ; et *20 °C font plus de dégâts que 5 mm de tassement*, si le mur est tenu. Aux angles vifs, la valeur exacte dépend de la finesse du calcul : retenir l'ordre de grandeur et l'endroit.

== Le sol cède

#croquis("tassement", [Mur de 8 × 4 m dont le coin droit s'enfonce. Les deux morceaux sont rigides ; celui de droite tourne autour du point blanc, de 1,7°, très exagéré.]) <fig-tassement>

*Quelle forme ?* Si le bout descend, le haut du mur s'étire : la fissure est *plus large en haut*. Si le milieu descend, c'est le bas : elle est *plus large en bas*. Elle monte vers la partie qui s'enfonce.

*De combien le sol est-il descendu ?* Une fois le mur coupé, chaque morceau tourne d'un bloc. L'ouverture $w$ en haut et la descente $s$ du coin viennent du même angle :

$ w / H = s / l $ <eq-bascule>

#let b = F.bascule
#note[Fissure de #b.w mm en haut d'un mur de #b.H m, fermée au pied, à #b.l m de l'angle. L'angle a tourné de #n(1000 * b.angle, d: 1) mm/m, et le coin est descendu de *#u(b.tasse, "mm", d: 1)*. Un niveau posé sur une assise doit le confirmer. Sinon, la cause est ailleurs.]

*Combien le mur supporte-t-il ?* L'usage est de le remplacer par une poutre et de limiter son allongement. Le tableau suit Burland, et Boscardin et Cording, cités par @oxford :

#_tab(([Allongement], [Dommage], [Fissures, ordre de grandeur]), cols: (1fr, 1fr, 1.3fr),
  [moins de 0,05~%], [négligeable], [moins de 0,1 mm],
  [0,05 à 0,075~%], [très léger], [jusqu'à 1 mm],
  [0,075 à 0,15~%], [léger], [jusqu'à 5 mm],
  [0,15 à 0,3~%], [modéré], [5 à 15 mm],
  [plus de 0,3~%], [sévère à très sévère], [15 mm et plus],
)

#let bu = F.burland
Avec cette poutre, voici la flèche $Delta$ du sol, mesurée sous la corde, qui amène le mur de 6 m de haut à 0,05~% :

#_tab(([Longueur du mur], [6 m], [12 m], [24 m]), cols: (1.5fr, 1fr, 1fr, 1fr), align-corps: center,
  [Le milieu descend], ..("6", "12", "24").map(k => [#n(bu.at("creux_" + k).d5, d: 1) mm]),
  [Les bouts descendent], ..("6", "12", "24").map(k => [#n(bu.at("bosse_" + k).d5, d: 1) mm]))

*Quelques millimètres suffisent.* Ce qui compte n'est pas la descente totale, mais la *différence* : une maison qui descend de 5 cm d'un bloc n'a pas une fissure.

La méthode classe un dommage ; elle ne le localise pas. L'essai d'Oxford, sur une façade tassée volontairement, note que les fissures ne sont pas toujours là où la poutre les annonce @oxford.

== Le froid et le retrait

#let fr = F.froid
Un mur de #F.L m libre, refroidi de #fr.dT °C, raccourcit de #u(fr.libre, "mm", d: 1). Rien ne casse. *Tenu au pied*, il ne peut pas. La traction vaudrait :

$ sigma = E alpha Delta T = #u(fr.sig, "MPa") $ <eq-froid>

Le joint, à 0,1 MPa, cède dès #n(fr.seuil, d: 1) °C. Le retrait d'un bloc de béton agit de même, une seule fois : 0,2 mm/m valent plus de 30 °C de froid pour une brique.

*Tous les combien ?* De part et d'autre d'une fissure, le pied frotte et retend peu à peu le mur. Il faut une longueur $x = f_t slash (mu gamma)$ pour remonter à la résistance du joint. Les fissures sont donc espacées de $x$ à $2 x$, soit #n(fr.pas / 2, d: 0) à #n(fr.pas, d: 0) m pour un frottement de 0,7. Chacune s'ouvre alors de #u(fr.ouverture, "mm", d: 1) au plus. C'est l'explication des *joints de dilatation*.

*La reconnaître* : verticale, d'ouverture presque constante, nulle au pied, plus large l'hiver. Elle suit le soleil : la façade sud bouge plus. Aux angles, un long mur qui s'allonge pousse le retour : fente verticale, à une longueur de brique de l'angle.

== La façade poussée au vide

#let fa = F.facade
#croquis("facade", [Façade de 40 cm, haute de 4 m, décollée d'un mur de refend. Inclinaison dessinée : 9 cm par mètre, très exagérée.]) <fig-facade>

Un toit sans entrait, une voûte, un plancher qui a perdu ses ancres : la façade est poussée dehors. Elle tourne autour de son arête extérieure. Seul son poids la retient :

$ F h = P t / 2 $ <eq-facade>

#note[Façade de #n(fa.t * 100, d: 0) cm, haute de #fa.h m, sans plancher attaché : $P$ = #u(fa.P, "kN/m", d: 0). Il suffit de *$F$ = #u(fa.F, "kN/m")* en tête pour la renverser, l'ordre de grandeur de la poussée d'un toit léger sans entrait. Le même mur, tenu par un plancher à mi-hauteur, devient deux murs courts.]

*La reconnaître* : fissure verticale entre la façade et le refend, *ouverte en haut, fermée en bas*. Au plancher, un jour le long du mur. La géométrie donne l'aplomb perdu : l'ouverture en haut est le déplacement de la tête. C'est l'une des fissures les plus graves, car rien ne l'arrête.

== La charge qui fend

Une poutre pose sa charge sur une petite largeur $a$. En descendant, l'effort s'étale sur une largeur $b$. Pour s'étaler, les lignes de force s'écartent, et cet écart *tire* le mur en travers, un peu sous l'appui :

$ T = F / 4 (1 - a / b) $ <eq-fendage>

#let fe = F.fendage
#note[Poutre de #n(fe.F, d: 1) kN sur #n(100 * fe.a, d: 0) cm, étalée sur #n(fe.b, d: 1) m : $T$ = #u(fe.T, "kN", d: 1). Dans un mur de 50 cm, la traction est de #u(fe.sig / 1000, "MPa") : il ne fend pas. Il fendrait sous une charge cinq fois plus forte.]

*La reconnaître* : une fente debout, sous la poutre, qui commence *plus bas que l'appui* et traverse les blocs. Juste sous l'appui, la maçonnerie est serrée de partout et reste intacte.

== Le plancher qui tourne, le mur qui plie

Ces deux causes laissent des fissures *horizontales*, faciles à manquer derrière un enduit.

Les deux se calculent, et la profondeur du joint ouvert se mesure sur place.

- *Le plancher qui tourne* ouvre un joint dehors, à son niveau, et écrase l'arête dedans (chapitre 6).
- *Le mur qui plie* ouvre les joints du côté bombé, à mi-hauteur (chapitre 4). Dès que l'écart dépasse $t slash 6$, le joint s'ouvre, sur une profondeur $t - l_c$ donnée par la @eq-tri.

#note[Mur de 50 cm, charge à 12 cm de l'axe : $l_c = 3 times (25 - 12)$ = 39 cm. Le joint est ouvert sur 11 cm. Une lame fine glissée dans la fissure mesure cette profondeur ; on en déduit l'écart $e$, donc $Phi$.]

*Une fissure horizontale avec un ventre est urgente* : le mur fabrique son propre moment.

== La poussée dans le plan du mur

Vent, séisme, voûte en bout de file : le mur devient un parallélogramme. Il s'ouvre en escalier, dans le sens de la poussée (chapitre 5). Si la poussée change de sens, comme dans un séisme, les deux escaliers se croisent en X. Mais un X a aussi d'autres causes : voir la @fig-croix.

== Lire une fissure

#_tab(([Ce que l'on mesure], [Ce que cela dit]), cols: (1fr, 1.7fr),
  [Où est-elle la plus large ?], [Le sens de la rotation. La pointe fine est du côté du pivot.],
  [Les deux lèvres se sont-elles décalées ?], [Dans la hauteur : tassement. Vers l'avant : poussée hors du plan. Sans décalage : retrait ou froid.],
  [Ouverture sur un an, avec la température], [Un aller et retour : thermique. Une dérive : la cause agit encore.],
  [Bords vifs ou ronds, poussière, peinture dedans], [Récente ou ancienne.],
  [Joints ou blocs traversés], [Traction modérée, ou écrasement et mortier trop dur.],
  [Visible des deux côtés du mur], [Elle traverse. Sinon : flexion, enduit, ou mur dédoublé.],
)

Trois pièges. *L'enduit* a ses propres fissures, fines et en réseau. *Deux causes s'additionnent* : le tassement ouvre, le froid fait respirer. Et *reboucher une fissure qui vit* la déplace : la cause d'abord, le coulis ensuite.

#_a-retenir[Une fissure ne dit pas combien le mur résiste encore. Elle dit ce qui lui est arrivé. L'ouverture compte moins que sa *vitesse*, et que la question : si elle continue, qu'est-ce qui ne tient plus ?]

== Le tableau de départ

Relier la forme d'une fissure à un mécanisme évite de sonder au hasard.

#_tab(([Ce que l'on voit], [Mécanisme], [À vérifier]), cols: (1.25fr, 1.25fr, 1fr),
  [Verticales, à travers les blocs, sous un appui], [Écrasement : le bloc tiré en travers (ch. 2, 6)], [Charge, aire d'appui, $f_b$],
  [Éclats sous l'arête d'un plancher, fissure horizontale en face], [Plancher qui tourne sur son appui (ch. 6)], [Flèche, profondeur d'appui],
  [Escalier, dans les joints], [Tassement d'un côté, ou poussée dans le plan (ch. 5)], [Sol, réseaux enterrés, mesure de niveau],
  [Horizontale, en tête ou à mi-hauteur], [Joint ouvert : écart de la charge (ch. 3, 4)], [Aplomb, appui du plancher],
  [Entre façade et refend, plus large en haut], [Façade poussée au vide, angle mal harpé (ch. 11)], [Aplomb, ancres, entraits],
  [Aux coins des fenêtres], [Tassement ou froid, concentrés par l'ouverture], [Niveau, relevés sur un an],
  [Ventre au tiers bas d'un mur de soutènement], [Poussée des terres ou de l'eau (ch. 8)], [Barbacanes, aplomb],
  [Debout sur un fût de cheminée], [Chaleur des fumées (ch. 9)], [Cerclages, somme des ouvertures],
  [En X, ou en losanges], [Poussée qui change de sens, ou peau tirée des deux côtés (ch. 9)], [Profondeur, nombre de faces],
  [Verticale dans l'épaisseur, parement qui sonne creux], [Mur dédoublé, sans boutisses : chaque face travaille seule (ch. 11)], [Percement, endoscope],
  [Sous la clé et sur les reins], [Appuis qui s'écartent (ch. 7)], [Écartement, tirants, vitesse],
  [Sur la clé et sous les reins], [Appuis qui se rapprochent (ch. 7)], [Poussée des terres, voûte voisine],
  [Verticale aux angles, qui s'ouvre l'hiver], [Température (ch. 2)], [Relevés sur un an],
)

== Le mur dédoublé

#_fig(image("images/croquis_double.svg", width: 100%), [Mur à deux faces et remplissage, cotes en cm. Ventre exagéré : 10 cm.], inset: 4pt) <fig-double>

Deux faces de 20 cm qui se séparent ont chacune $(20 slash 50)^3$, soit 6~%, de la raideur d'un mur plein de 50 cm. Ensemble, elles gardent 13~% de sa charge d'Euler. Aucune formule du site ne le voit : c'est le percement qui le dit.

Le remplissage aggrave les choses. Il se tasse, descend, et pousse les faces comme un silo. L'eau emporte les fines et ouvre la place pour un nouveau tassement. Un ventre qui grandit sans charge nouvelle raconte souvent cette histoire. Relier les deux faces, par des pierres traversantes ou des tirants scellés, rend au mur son épaisseur, et le *cube* joue alors en sa faveur. Le chapitre suivant dit combien il en faut.

#let AP = json("donnees/appareil_calcules.json")
= L'appareillage : ce qui relie le mur

Le mur dédoublé et la façade qui se détache ont la même cause : il manque un lien. Avant l'acier, ce lien était une pierre bien placée. *L'appareillage* est l'art de la placer.

#_tab(([Mot], [Sens]), cols: (.8fr, 2fr),
  [Panneresse], [Posée en long : on voit son grand côté.],
  [Boutisse], [Posée en travers : on voit son bout, sa longueur est dans le mur.],
  [Parpaing], [Pierre qui traverse tout le mur et se voit des deux côtés. Rien à voir avec le bloc de béton.],
  [Harpage], [Assises de deux murs qui se croisent, une sur deux, comme les doigts de deux mains.],
  [Coup de sabre], [Joint vertical continu : deux maçonneries posées l'une contre l'autre, sans lien.],
)

== Les appareils de brique

#croquis("appareils", [Quatre murs de 22 cm en briques de 22 × 10,5 × 6,5 cm, à l'échelle. Les boutisses sont en foncé. Vus de face, les deux premiers se ressemblent sur plusieurs assises.]) <fig-appareils>

Un mur de 22 cm en panneresses seules n'est pas un mur : ce sont *deux murs de 10,5 cm* collés par du mortier. Les autres appareils glissent des boutisses en travers.

En compensation, les panneresses se recouvrent davantage dans la longueur. Pour ouvrir un escalier, il faut faire glisser chaque brique sur celle du dessous, sur la longueur de recouvrement $u$. Avec des assises de hauteur $a$ et une pression verticale $sigma$, le frottement seul donne au mur une traction horizontale :

$ f_h = mu sigma u / a $ <eq-appareil>

#_tab(([Appareil], [Boutisses, par m²], [Part de la face], [Recouvrement, cm], [$f_h slash sigma$]), cols: (1.3fr, 1fr, .9fr, 1.15fr, .7fr), align-corps: center,
  ..AP.appareils.map(x => ([#x.nom], [#n(x.nb, d: 0)], [#pct(x.part)], [#n(100 * x.u, d: 1)], [#n(x.long)])).flatten())

Calcul avec $mu$ = 0,4, sans adhérence du mortier. *Aucun appareil n'est le meilleur partout* : les panneresses tiennent la longueur, les boutisses tiennent l'épaisseur. L'anglais et le flamand font les deux. Pour des moellons de 20 cm de haut qui ne se recouvrent que de 8 cm, $f_h slash sigma$ tombe à #n(AP.moellon) : le mur se fend à la première traction.

L'Eurocode demande un recouvrement d'au moins 0,4 fois la hauteur du bloc, et 4 cm au moins (8.1.4.1) @ec6. Un quart de brique, 5 cm environ, y satisfait.

== La boutisse, couture de l'épaisseur

#croquis("boutisses", [Mur de moellons de 50 cm, cotes en cm, à l'échelle. À gauche, deux faces et un remplissage. À droite, les mêmes, cousues.]) <fig-boutisses>

*Ce que l'on y gagne.* Prenons un mur fait de deux moitiés qui glissent l'une sur l'autre. Chacune a une raideur de $(1 slash 2)^3$, soit un huitième. À deux, elles n'ont que le *quart* de la raideur du mur entier, donc le quart de sa charge de flambement. Et il suffit de la *moitié* de la poussée pour les renverser, car chacune tourne sur sa propre arête.

Un essai le confirme. Des murets de pierre à deux faces non liées ont cédé à #n(AP.essai.sans, d: 1) kN. Avec des connecteurs d'acier scellés en travers, à #n(AP.essai.avec, d: 1) kN, *le double* @corradi. La rupture a changé de nature : les faces ne se séparent plus, la pierre s'écrase.

=== Combien en faut-il ?

*Une par mètre carré au moins* dans un mur de pierre, longue de 0,6 à 0,7 fois l'épaisseur, à un mètre l'une de l'autre au plus dans les deux sens (Eurocode 6, 8.1.4.2 ; repris par @hurez). Pour deux faces reliées par des attaches, l'Eurocode recommande deux attaches par mètre carré (8.5.2.3).

La règle est ancienne. En Moselle, au #smallcaps[xix]#super[e] siècle, les cahiers des charges des écoles et des presbytères demandent « au moins un parpaing par mètre carré », parfois une pierre sur cinq ou six @chauvet.

Et il faut les croiser. Une boutisse de 0,65 $t$ n'atteint guère l'autre face : dans notre mur, elle n'y entre que de 2 à 3 cm. Il en faut *une de chaque côté, l'une sur l'autre*. Elles se recouvrent alors de #n(100 * AP.boutisse.croise, d: 0) cm, et c'est ce recouvrement qui relie.

=== Ce qui la retient

#let bt = AP.boutisse
Une boutisse n'est pas collée : elle est *pincée* entre les pierres du dessus et du dessous. Prise sur une largeur $b$ et une profondeur $c$ dans une face, à la profondeur $z$ sous le haut du mur :

$ F = 2 mu gamma z b c $ <eq-pince>

#_tab(([Profondeur], [1 m], [2 m], [4 m]), cols: (1.5fr, 1fr, 1fr, 1fr), align-corps: center,
  [Elle retient], ..("1", "2", "4").map(k => [#n(bt.tient.at(k), d: 1) kN]))

Ce tableau vaut pour une pierre de 20 cm de large, prise sur 20 cm, dans un mur qui ne porte que lui-même. En face, le remplissage pousse comme le grain dans un silo : #u(bt.p, "kN/m²", d: 1) au plus, pour 10 cm de large. Avec une boutisse par mètre carré, il faut donc être à *#u(bt.z, "m", d: 1)* sous le haut du mur pour que le frottement suffise.

#_a-retenir[Une boutisse tient par le poids posé dessus. *En haut du mur, elle ne tient presque rien.* C'est là que les faces se séparent d'abord, et là qu'il faut un autre lien : couronnement, chaînage, ou charge du toit sur les deux faces.]

Si l'eau remplit le cœur du mur, elle pousse sept fois plus à un mètre de profondeur. Une boutisse par m² n’y suffit jamais.

#note[*Et au cisaillement ?* Un vent de 1 kN/m² sur 3,50 m de haut demande aux deux moitiés de ne pas glisser : #u(bt.tau, "kN/m²") entre elles au pied. Une boutisse de 20 × 20 cm par mètre carré subit #u(bt.sig, "MPa"). C'est peu pour une pierre.]

== Le harpage, couture des angles

#croquis("harpage", [Angle de deux murs de 50 cm, assises de 25 cm, à l'échelle. À gauche, l'inclinaison de la façade est exagérée : 7 cm par mètre.]) <fig-harpage>

#let an2 = AP.angle
Poussée au vide, une façade sans harpage n'a que son poids pour résister (@eq-facade). Harpée, elle doit en plus *arracher* ses pierres d'angle. Une assise sur deux entre dans le refend, serrée par tout ce qui pèse dessus. Sur chaque joint de l'angle, à la profondeur $z$, le frottement vaut $mu gamma z t^2$.

*Exemple.* Façade de #n(an2.H, d: 0) m de haut, épaisse de 50 cm, entre deux refends distants de #n(an2.L, d: 0) m. Poussée en tête qui la renverse :

#_tab(([], [Poussée, kN]), cols: (2.2fr, 1fr), align-corps: center,
  [Façade seule, sans lien], [#n(an2.seule, d: 1)],
  [Apport d'un angle harpé, au plus], [#n(an2.un, d: 0)],
  [Façade harpée aux deux bouts, au plus], [#n(an2.seule + 2 * an2.un, d: 0)])

*Jusqu'à #n(an2.fois, d: 0) fois la poussée d'une façade sans lien.* Ce nombre est une borne haute. Il suppose que tous les joints glissent ensemble. En réalité, l'angle s'ouvre du haut vers le bas, des pierres cassent, ou un morceau du refend part avec la façade. Compter la moitié reste un gain considérable.

*Le haut, encore.* Le premier mètre ne fournit que #pct(an2.haut) du frottement total. Une fissure d'angle commence donc en tête. Un harpage ne remplace pas un tirant ou un chaînage au niveau du plancher haut : les deux se complètent. À titre de comparaison, un tirant en acier de 16 mm tient #u(AP.tirant, "kN", d: 0), autant que l'apport d'un bon angle entier, *si sa plaque d'ancrage trouve un mur qui le supporte*.

=== Un bon angle

- *Les plus grosses pierres*, alternées, longues dans un mur puis dans l'autre. Un devis mosellan de 1853 demande 40 cm de long, 35 de large et 22 d'épaisseur au moins @chauvet.
- *Un recouvrement* au moins égal à l'épaisseur du bloc, d'après l'Eurocode (8.1.4.1).
- *Les deux murs montés ensemble* (8.5.2.1). Un mur ajouté plus tard tasse à son tour et casse les pierres qui le relient à l'ancien.

Les mêmes règles valent pour les encadrements de portes et de fenêtres : une pierre d'encadrement sur deux doit entrer dans le mur. Et pour le croisement d'une façade et d'un refend, souvent oublié parce qu'il ne se voit pas dehors.

== Reconnaître le lien, ou son absence

#_tab(([Ce que l'on voit], [Ce que cela dit]), cols: (1.15fr, 1.5fr),
  [Petites faces régulières dans le parement], [Boutisses probables, *à sonder* : une brique coupée en deux donne le même dessin.],
  [La même pierre des deux côtés du mur], [Parpaing certain. Comparer les positions par une ouverture.],
  [Son creux par plaques], [Faces séparées entre les boutisses, ou sans boutisse.],
  [Joint vertical continu à l'angle ou en plein mur], [Coup de sabre : deux époques, aucun lien.],
  [Fissure d'angle en dents, dans les joints], [Le harpage glisse. Il existait, il lâche.],
  [Fissure d'angle qui casse les pierres], [Le harpage tenait : la poussée, ou le tassement, est fort.],
  [Pierres d'angle toutes courtes], [Faux harpage : pas de recouvrement.],
)

*Le contrôle qui tranche* est un percement à l'endoscope, ou la dépose de deux ou trois pierres. Compter les boutisses sur un carré de 2 m de côté, à trois endroits, et *en haut du mur aussi*.

== Recoudre un mur

+ *D'abord la cause.* Arrêter l'eau, la poussée ou le tassement. Étayer si le ventre est marqué.
+ *Relier l'épaisseur.* Remettre des pierres traversantes, une à une et en quinconce ; ou percer et sceller des connecteurs. Dans l'essai cité, le connecteur est une tige d'inox dans une chaussette de tissu, gonflée au coulis : elle épouse les vides sans noyer le mur @corradi. Compter au moins deux attaches par mètre carré, davantage en haut.
+ *Remplir le cœur*, si des vides sont trouvés : coulis de chaux à faible pression, par petites hauteurs, du bas vers le haut. Le coulis frais pousse comme de l'eau : les faces doivent *déjà* être reliées.
+ *Recoudre l'angle.* Remplacer les pierres cassées par des pierres longues, en alternance, par petites passes, jamais deux voisines à la fois. Ou percer en biais et sceller des tiges d'un mur à l'autre.
+ *Ceinturer le haut.* Tirants avec plaques, ou chaînage. C'est le lien que ni les boutisses ni le harpage ne donnent.

#warn[*Ce qu'un connecteur ne fait pas.* Il ne rend pas sa force à une face déjà fissurée : dans l'essai, le mur réparé est resté en dessous du mur renforcé avant dommage, +87~% contre +108~%. Il ne redresse pas non plus un ventre. Relier un mur neuf à un mur ancien par un harpage rigide est une erreur s'ils ne tassent pas ensemble : préférer un joint, avec des attaches qui coulissent vers le bas.]

= Le mur du site, relu

Brique pleine de 50 cm, haute de 3,50 m, qui porte #u(1.35 * 40 + 1.5 * 5, "kN/m", d: 1) venus du dessus et un plancher en bois.

#_tab(([Niveau], [$N$], [$e$, cm], [$Phi$], [Résistance], [Taux], ), titre: [Efforts et résistances en kN par mètre de mur], align-corps: center, cols: (1.1fr, .9fr, .9fr, .9fr, 1.3fr, .8fr),
  ..(("Tête", M.tete), ("Milieu", M.milieu), ("Pied", M.pied)).map(((k, v)) => ([#k], [#n(v.NEd, d: 1)], [#n(100 * v.e, d: 1)], [#n(v.phi, d: 3)], [#n(v.NRd, d: 0)], [#n(v.NEd / v.NRd)])).flatten())

Ce que la théorie y ajoute :

- *La tête* a le plus grand écart et la plus petite charge. Le pied, l'inverse. C'est lui qui décide ici, de peu.
- *Le flambement ne joue presque pas* : l'élancement est de #n(M.el, d: 0), $u$ = #n(M.milieu.u), et le facteur de la @eq-g vaut #n(calc.exp(-calc.pow(M.milieu.u, 2) / 2)).
- Le taux de #n(M.pied.NEd / M.pied.NRd) laisse une marge de résistance. *Il ne protège pas* d'un plancher qui se décroche, ni d'un mur dédoublé.

= Le site face à un livre

Le guide d'application de l'Eurocode 6 @hurez publie des exemples chiffrés. Nous avons repris leurs données dans les programmes du site, ou dans ceux de cette note quand le site ne fait pas le calcul.

== Exemple 5.2 : trois murs superposés

Mur de 20 cm, $f_d$ = 1,22 MPa. L'écart $e$ est celui du livre ; le site calcule $Phi$ et la résistance.

#_tab(([Mur], [Niveau], [$Phi$ livre], [$Phi$ site], [Résistance livre, kN], [Site, kN], [Écart]), cols: (.7fr, .9fr, .8fr, .8fr, 1.15fr, .9fr, .9fr), align-corps: center,
  ..L.ex52.murs.zip(S.ex52).enumerate().map(((i, (l, s))) => (
    [#(i + 1)], [tête], [#n(l.tete.phi)], [#n(s.tete)], [#n(l.tete.NRd / 1000, d: 1)], [#n(s.NRdT / 1000, d: 1)], [#n(100 * (s.NRdT / l.tete.NRd - 1), d: 1)~%],
    [#(i + 1)], [milieu], [#n(l.milieu.phi)], [#n(s.milieu)], [#n(l.milieu.NRd / 1000, d: 1)], [#n(s.NRdM / 1000, d: 1)], [#n(100 * (s.NRdM / l.milieu.NRd - 1), d: 1)~%])).flatten())

*Retrouvé*, à l'arrondi des écarts près. L'écart $e$ lui-même n'est pas comparable : le livre suit une règle forfaitaire pour planchers en béton, le site place la charge au tiers de l'appui.

== Exemple 5.4 : appuis d'un linteau

#_tab(([Appui], [$A_"ef"$ livre], [Site], [$beta$ livre], [Site], [Résist. livre, kN], [Site, kN]), cols: (1.2fr, .8fr, .7fr, .8fr, .7fr, 1.1fr, .8fr), align-corps: center,
  ..L.ex54.appuis.zip(S.ex54).map(((l, s)) => ([#l.nom], [#n(l.Aef)], [#n(s.Aef)], [#n(l.beta)], [#n(s.beta)], [#n(l.NRd / 1000, d: 1)], [#n(s.NRd / 1000, d: 1)])).flatten())

*Aire et majoration retrouvées, résistance non.* Le livre annonce $f_d$ = 1,19 MPa, mais ses résistances supposent #u(69300 / 1.25 / 0.036 / 1e6, "MPa"). Avec la valeur annoncée, $1,25 times 0,036 times 1190 = 53,6$ kN. Son tableau semble aussi inverser les deux murs : l'aire de 0,16 m² ne tient pas dans un mur de 50 cm de long, qui en offre 0,10 au plus. Nous l'avons remis dans l'ordre.

== Exemples 5.1 et 5.5, hors du site

*5.5, contreventement* : #u(R.ex55.VRd, "N", d: 0) ici, #u(L.ex55.VRd, "N", d: 0) dans le livre. *Retrouvé.*

*5.1, moment en tête d'un mur* entre deux planchers de 5 et 2 m. La méthode forfaitaire est retrouvée : #u(R.ex51.forfait, "N·m", d: 0). Elle compte pourtant toute la charge de chaque plancher sur ce mur ; avec la moitié, qui est la réaction d'une travée simple, on aurait #n(R.ex51.forfait_demi, d: 0). La méthode des rigidités *n'est pas retrouvée* : sa propre formule donne #u(R.ex51.avec, "N·m", d: 0), le livre imprime #n(L.ex51.M_rigidites, d: 0). Nous n'avons pas trouvé pourquoi.

L'exemple 5.3 applique une méthode simplifiée, réservée aux bâtiments neufs courants. Le site ne l'emploie pas.

#_a-retenir(titre: "Ce que vaut ce contrôle")[Il montre que le site applique bien les formules de $Phi$ et de $beta$. Il ne dit rien de la position de la charge, qui compte davantage, ni des murs anciens, que le livre ne traite pas.]

= Limites sur l'existant

- *Le coefficient $gamma_M$* de 2 à 3 couvre la dispersion d'une maçonnerie neuve. Il ne couvre pas un vide, un remplissage ou une pierre gelée.
- *La résistance mesurée* vaut mieux que la @eq-fk : vérin plat pour la contrainte en place, carottes ou briques prélevées pour $f_b$.
- *L'eau* fait perdre de la résistance à beaucoup de calcaires et de briques. Un essai à sec ment sur un mur humide.
- *Le calcul par éléments finis* peut expliquer l'état fissuré d'aujourd'hui, pas à pas, ce que la théorie de la rupture ne fait pas @domede. Il demande des données que l'on a rarement.
- *« Il tient depuis trois siècles »* prouve que l'équilibre existait sous les charges passées. Une charge nouvelle, un tirant coupé, une fouille au pied : la preuve ne vaut plus.

== Pour calculer

Le guide « Maçonnerie » donne la marche à suivre ; le site #link("https://regrain.fr/calcdiag/")[regrain.fr/calcdiag], les pages Mur, Linteau, Arc et Soutènement. Pour reconnaître les matériaux : la note « Diagnostic des bâtiments anciens ».

= Annexe : deux démonstrations

== La charge critique sans traction

Reprenons la @eq-yokel, avec $w_0$ la valeur de $w$ à mi-hauteur, où la pente est nulle, et $w_1$ sa valeur en tête. Multiplions par $w'$ et intégrons une fois :

$ (w'^2) / 2 = (2 N) / (9 E) (1 / w_0 - 1 / w) $

Une seconde intégration, de la mi-hauteur à la tête, donne $h slash 2$. Posons $s = w_0 slash w_1$ :

$ h / 2 = 3 / 2 sqrt((E w_1^3) / N) g(s) $

$ g(s) = sqrt(s) integral_s^1 (dif v) / sqrt(1 - s slash v) $

À hauteur donnée, $N = 9 E w_1^3 g^2 slash h^2$ : la charge est la plus grande quand $g$ l'est. Numériquement, $g$ culmine à #n(R.yokel.g, d: 4) pour $s$ = #n(R.yokel.s, d: 3). Comme $w_1 = (t slash 2) (1 - 2 e slash t)$, on retombe sur la @eq-ncr, avec la constante :

$ (9 g^2) / 8 times 12 / pi^2 = #n(R.yokel.c, d: 3) $

La solution suppose le joint déjà ouvert en tête, donc $e >= t slash 6$. Sinon, la charge critique est plus grande.

== L'arc comme problème d'optimisation

Dans la @eq-rho, $rho$ n'est pas proportionnel aux inconnues. Mais la condition « rester entre les rayons $R_i$ et $R_e$ » le devient si l'on prend pour inconnues $H$ et le produit $C = H y_0$. À chaque joint, il faut alors :

$ R_i (H cos theta + W sin theta) <= C + W x_W $

$ C + W x_W <= R_e (H cos theta + W sin theta) $

Deux lignes par joint, deux inconnues : c'est un *programme linéaire*. On demande le plus petit $H$, puis le plus grand : ce sont les deux lignes de la @fig-arc. S'il n'existe aucune solution, l'arc est trop mince ; on cherche par dichotomie l'épaisseur où elle disparaît. Tout le calcul tient en trente lignes, dans `python/calculs.py`.

Cette écriture a une vertu : *elle ne peut pas rater une solution*. Un tracé à la main qui échoue ne prouve rien ; un programme linéaire sans solution prouve que l'arc, sous ces hypothèses, ne tient pas.

#heading(numbering: none)[Références]

#set text(size: 8pt)
#set par(first-line-indent: 0pt)
#bibliography("references.yml", style: "francais.csl", title: none)

#metadata((
  titre: "Théorie de la maçonnerie", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2027 Olivier Turlier, sous licence EUPL 1.2", version: versions.last().version,
  sujet: "D'où viennent les formules du mur, de l'appui, de l'arc, du soutènement et de la cheminée ; les fissures et leurs causes.", mots_cles: ("maçonnerie", "Heyman", "Eurocode 6", "flambement", "ligne de poussée"),
)) <pdfmeta>
