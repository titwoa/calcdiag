// 16_releves.typ — relevés codés de l'atelier de la Combe. Aucun résultat n'est tapé ici : tout vient du classeur
// releves/Releves_Combe.xlsx, exporté en CSV par « just releves » (travail/outils/releves.py).
#import "communs.typ": *
#let texte = lire-textes(read("../textes/16_releves.md"))

#let STAT = releves("statistiques")
#let CAR = releves("carottes")
#let DET = releves("detection")
#let DEC = releves("decouvertes")
#let AUT = releves("autres")
#let PEN = releves("penetrometre")
#let IMP = releves("implantation")
#let nu(s, d: 0) = if s == "" [–] else { n(float(s), d: d) }
#let de(table, zone, types) = table.filter(l => l.code.starts-with(zone + "-") and l.code.at(2) in types)
#let stat(zone) = STAT.find(l => l.zone == zone)
#let code(c) = text(weight: "semibold", c)

// carottes d'une zone
#let t-carottes(zone) = tableau(colonnes: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Code], [Ø (mm)], [Épaisseur (mm)], [Longueur (mm)], [Élancement], [$f_c$ brute (MPa)], [$f_"c,is"$ (MPa)]),
  ..de(CAR, zone, "FC").map(l => (code(l.code), nu(l.phi), nu(l.epaisseur), nu(l.l), nu(l.e, d: 2), nu(l.fc, d: 1),
    if float(l.fcis) == 0 [écartée] else { nu(l.fcis, d: 1) })).flatten())
// détection d'une zone
#let t-detection(zone) = tableau(colonnes: (auto, auto, 1.9fr, 0.8fr, 1.1fr, 0.8fr, 1fr, 1fr, 1fr),
  entete: ([Code], [Sens], [Élément], [Ø (mm)], [Espacement (cm)], [$c$ lu (mm)], [Calage], [$c$ corrigé (mm)], [$A_s$ (cm²/m)]),
  ..de(DET, zone, "SR").map(l => (code(l.code), l.sens, l.element, if l.phi == "" [–] else { nu(l.phi, d: if calc.fract(float(l.phi)) == 0 { 0 } else { 1 }) },
    if l.esp == "" [–] else { nu(l.esp, d: if calc.fract(float(l.esp)) == 0 { 0 } else { 1 }) }, nu(l.clu), if l.calage == "" [–] else { l.calage }, nu(l.c), nu(l.As, d: 2))).flatten())
// autres mesures d'une zone
#let t-autres(zone) = tableau(colonnes: (auto, 1.3fr, auto, 1.7fr), entete: ([Code], [Grandeur], [Valeur], [Observation]),
  ..de(AUT, zone, "FCJSRDPEN").map(l => (code(l.code), l.grandeur, if l.valeur == "" [–] else { u(float(l.valeur), l.unite, d: 0) }, l.obs)).flatten())

== Le relevé codé de l'atelier de la Combe <ch-inv-releves>

#nature("fil-rouge")

Chaque investigation porte un code unique, le même sur le plan, sur la photo, sur l'étiquette de la carotte, dans le classeur et dans ce guide : #code("B-S3") est la troisième zone de scanner de la mezzanine. Les plans n'écrivent que la fin du code, la zone étant dans leur titre. Les mesures sont fictives.

#tableau(colonnes: (auto, 1.4fr, auto, 1.4fr), entete: ([Lettre], [Investigation], [Lettre], [Investigation]),
  code("F"), [carotte Ø 80, puis pénétromètre], code("D"), [découverte],
  code("C"), [carotte de résistance Ø 80], code("P"), [pressiomètre, dehors],
  code("J"), [carotte à cheval sur un joint], code("E"), [perçage],
  code("S"), [zone de scanner d'armatures (ferroscan)], code("N"), [nivellement, flèche en place],
  code("R"), [zone de radar], [], [],
)

Une zone de scanner ou de radar se dessine par son emprise et par une flèche dans chaque sens de balayage, X et Y. Un appareil ne voit bien que les barres qu'il croise : le balayage en X donne les barres parallèles à Y, et inversement. Une zone balayée dans un seul sens ne porte qu'une flèche, et l'on sait alors quelles barres n'ont pas été cherchées : #code("B-S6"), sur la joue d'une poutre, est balayée dans la longueur de la poutre et ne donne que les cadres. Dans les tableaux, « sens » est celui des barres trouvées.

#fiche[Du classeur au guide] <f-releves>

+ *Implanter* : une ligne par investigation dans l'onglet Implantation de `releves/Releves_Combe.xlsx`, avec son code et sa position en mètres depuis l'angle intérieur sud-ouest du hall (x vers l'est, y vers le nord). Pour une zone, le centre et les deux largeurs.
+ *Reporter les mesures* dans l'onglet du type, sous le même code : cases jaunes seulement. Les cases vertes calculent les coefficients des carottes, l'enrobage corrigé par la découverte de calage, les sections et $f_"ck"$.
+ *Enregistrer, puis lancer* `just releves` : le classeur est contrôlé (code mal formé, en double, absent du plan, zone sans dimensions), exporté en CSV, et les plans sont redessinés.
+ *Publier* : `just publier`. Les tableaux ci-dessous lisent les CSV.

#attention[Les relevés n'alimentent pas seuls les calculs des parties suivantes, qui gardent les valeurs choisies par l'ingénieur. Si un forage du classeur s'écarte de celui du calcul, `just releves` le signale.]

=== Zone A : dallage du hall

#croquis("v_dallage", [Zone A, plan des investigations.], largeur: 100%)

#t-carottes("A")

#tableau(colonnes: (auto, 1.5fr, 1fr, 1fr), entete: ([Code], [Couche], [Épaisseur (cm)], [$q_d$ (MPa)]),
  ..PEN.map(l => (code(l.code), l.couche, nu(l.ep), nu(l.qd, d: 1))).flatten())

#t-detection("A")

#t-autres("A")

=== Zone B : mezzanine

#croquis("v_mezzanine", [Zone B, plan des investigations ; poutres en tiretés.], largeur: 92%)

#t-carottes("B")

#t-detection("B")

#tableau(colonnes: (auto, 1.6fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  entete: ([Code], [Élément découvert], [Ø (mm)], [$c$ mesuré (mm)], [Écart du scanner (mm)], [Facteur du radar], [$epsilon_r$ calée]),
  ..de(DEC, "B", "D").map(l => (code(l.code), l.element, nu(l.phi), nu(l.c), nu(l.ecart), nu(l.facteur, d: 3), nu(l.eps, d: 2))).flatten())

#texte("f-releves")

#t-autres("B")

=== Zone C : bureaux

#croquis("v_bureaux", [Zone C, plan des investigations ; poutrelles en tiretés.], largeur: 86%)

#t-carottes("C")

#t-detection("C")

#tableau(colonnes: (auto, 1fr, 1.3fr), entete: ([Code], [Élément découvert], [Constat]),
  ..de(DEC, "C", "D").sorted(key: l => l.code).map(l => (code(l.code), l.element, l.etat)).flatten())

#t-autres("C")

=== Ce que les relevés donnent au calcul

#tableau(colonnes: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1.7fr),
  entete: ([Zone], [Carottes], [Moyenne (MPa)], [$s$ retenu (MPa)], [$f_"ck,is"$ (MPa)], [$f_"ck"$ (MPa)], [Calcul (MPa)], [Statut]),
  ..STAT.map(l => (code(l.zone), l.n, nu(l.fm, d: 1), nu(l.s, d: 2), nu(l.fckis, d: 1), nu(l.fck, d: 1), n(D.at(l.zone).beton.fck, d: 0), l.statut)).flatten())

La colonne « calcul » est la valeur retenue dans les parties suivantes, à comparer à $f_"ck"$ : elle ne doit pas la dépasser. La méthode statistique est celle du chapitre #numero-de(<ch-inv-carottes>).

#let b1 = DET.find(l => l.code == "B-S1" and l.sens == "X")
#let f2 = CAR.find(l => l.code == "A-F2")
- *Zone A* : épaisseur la plus faible aux forages, #u(float(f2.epaisseur) / 10, "cm", d: 1) en #code("A-F2") ; arrêts de coulage lisses et sans goujons (#code("A-J1"), #code("A-J3"), #code("A-S1"), #code("A-S3")) : une charge au bord d'un arrêt se vérifie comme au bord libre.
- *Zone B* : en #code("B-S1"), $A_s$ = #u(float(b1.As), "cm²/m") et $d$ = #u(float(b1.d) / 10, "cm", d: 1) ; le calcul prend #u(D.B.donnees.As_dalle * 10000, "cm²/m") et #u(D.B.donnees.d_dalle * 100, "cm", d: 1).
- *Zone C* : le marquage #D.C.catalogue.poutrelle, lu en #code("C-D1"), renvoie au document technique du fabricant : c'est lui, et non les carottes, qui donne la résistance.
