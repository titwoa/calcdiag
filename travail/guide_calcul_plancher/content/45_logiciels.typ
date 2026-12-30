#import "communs.typ": *
#let texte = lire-textes(read("../textes/45_logiciels.md"))

#nouveau-chapitre()

#let CL = json("../donnees/comparaison_logiciels.json")   // comparaison_logiciels.py
#let CD = json("../donnees/cartes_dallage.json")          // cartes_dallage.py
#let CT = json("../donnees/comparaison.json")             // classeur.py : guide, classeur, Pynite, CalculiX
#let PL = json("../donnees/comparaison_planchers.json")   // comparaison_planchers.py
#let VP = json("../donnees/validation_pynite.json")       // validation_pynite.py
#let AD = D.A
#let etapes(..p) = tableau(colonnes: (auto, 1fr), entete: ([Étape], [Quoi faire]), ..p.pos().map(((a, b)) => ([*#a*], b)).flatten())
#let ecart(a, b) = { let e = (a / b - 1) * 100; [#signe(e)#n(calc.abs(e), d: 0)~%] }

= Les logiciels de calcul <p-logiciels>

#vous-etes-ici(<p-logiciels>)

#en-une-phrase[Un calcul devient crédible quand un autre programme, écrit par quelqu'un d'autre, donne le même résultat, ou quand on sait expliquer pourquoi il ne le donne pas.]

#texte("p-logiciels")

== Choisir son logiciel <ch-log-choisir>

#nature("reference")

#tableau(colonnes: (1.1fr, 1.5fr, 0.8fr, 1.2fr), entete: ([Logiciel], [Fait pour], [Accès], [Dans ce guide]),
  [*Pynite*], [poutres, portiques, plaques], [libre], [employé],
  [*CalculiX*], [volumes : dallage et couches de sol], [libre], [employé],
  [*Classeurs Thonier*], [béton armé et dallages, selon les règlements], [gratuit], [n° 107 et 153 lus],
  [*RDM 7*], [poutres et portiques, pour apprendre], [gratuit], [non essayé],
  [*Arche Dallage*], [dallages au DTU 13.3], [payant], [non essayé],
  [*code_aster*], [calculs avancés : fissuration, chaleur, séisme], [libre], [non essayé],
  [*Alizé2*], [chaussées en couches], [licence], [non essayé],
)

#courbe("log_versions", [Date de la dernière version de chaque logiciel, d'après le site de son éditeur. Gris : temps écoulé depuis ; orange : plus d'un an.])

#texte("ch-log-choisir")

#en-clair[Il y a deux familles. Les uns calculent des *efforts* (Pynite, CalculiX, RDM 7, code_aster) : ils ne savent pas si le béton tient. Les autres appliquent un *règlement* (Thonier, Arche Dallage) : ils disent « admis » ou « refusé ». Il faut un de chaque.]

#pagebreak(weak: true)

#fiche[Pynite] <f-log-pynite>

#tableau(colonnes: (auto, 1fr), entete: ([Pynite 3.3.0], [Caractéristiques @pynite]),
  [Nature], [bibliothèque Python libre (licence MIT) ; pas de fenêtre : on écrit le modèle dans un petit programme],
  [Sait faire], [barres, poutres, portiques ; plaques ; appuis élastiques qui ne travaillent que dans un sens],
  [Ne sait pas], [vérifier un règlement ; calculer des aciers ; modéliser un sol en volume],
  [Installation], [`just installer`, ou `pip install PyNiteFEA`],
  [Dans ce guide], [dallage, dalle et poutre de la mezzanine, étais, poutrelles, profilés],
)

#courbe("log_pynite", [Ce que l'on tire de Pynite : la poutre de la mezzanine sous la presse, à l'ELU. Le logiciel n'a pas de fenêtre ; il rend des nombres, tracés ici avec matplotlib.])

#etapes(
  ([1. Décrire], [Matériau, section, nœuds, barres ou plaques. Garder les mêmes unités partout : ici kN et mètres.]),
  ([2. Appuyer], [Bloquer ce qui l'est vraiment. Un sol se remplace par un ressort sous chaque nœud.]),
  ([3. Charger], [Une charge vers le bas est négative.]),
  ([4. Calculer], [`analyze()`, puis lire moments, tranchants et flèches.]),
  ([5. Contrôler], [La somme des réactions égale la somme des charges. Refaire avec des mailles deux fois plus petites : le résultat ne doit presque pas bouger.]),
)

#texte("f-log-pynite")

```python
from Pynite import FEModel3D
m = FEModel3D()
# E = 1 : on met directement EI (54 134 kN·m²) dans la section
m.add_material("mat", 1.0, 0.4, 0.2, 0.0)
m.add_section("sec", 1e6, 54134, 54134, 1e6)
m.add_node("A", 0, 0, 0)
m.add_node("B", 7.2, 0, 0)
m.def_support("A", True, True, True, True)
m.def_support("B", False, True, True)
m.add_member("poutre", "A", "B", "mat", "sec")
# poids propre pondéré (kN/m), puis les deux files de pieds pondérées (kN)
m.add_member_dist_load("poutre", "FZ", -23.54, -23.54)
m.add_member_pt_load("poutre", "FZ", -30, 2.8)
m.add_member_pt_load("poutre", "FZ", -30, 4.4)
m.analyze()
p = m.members["poutre"]
print(p.min_moment("My"), p.max_moment("My"), p.max_shear("Fz"))
# réponse : -236,5 kN·m, 0 et 114,7 kN
```

#pagebreak(weak: true)

#fiche[CalculiX, avec FreeCAD ou PrePoMax] <f-log-calculix>

#tableau(colonnes: (auto, 1fr), entete: ([CalculiX 2.23], [Caractéristiques @calculix]),
  [Nature], [logiciel libre d'éléments finis en trois dimensions ; déjà installé avec FreeCAD 26.3],
  [Sait faire], [volumes, coques, contact, plusieurs matériaux ; fichiers proches de ceux d'Abaqus],
  [Ne sait pas], [vérifier un règlement ; dire où mettre des aciers],
  [Fenêtre], [atelier FEM de FreeCAD, ou PrePoMax @prepomax, plus simple pour débuter],
  [Dans ce guide], [dallage et couches de sol, dalle, poutre en té, poutrelles, profilé],
)

#photo("log_freecad_c.png", [La poutre en té de la mezzanine, calculée par CalculiX et ouverte dans l'atelier FEM de FreeCAD. Couleurs : déplacement en mètres, 0,026 au rouge.], [capture faite sur ce poste], largeur: 58%)

#photo("log_prepomax_c.png", [PrePoMax : à gauche l'arbre du modèle, au centre le résultat, à droite un tutoriel intégré.], [site de PrePoMax @prepomax], largeur: 48%)

#etapes(
  ([1. Dessiner], [La pièce et le sol autour. Ici, le sol déborde de 5 m et descend à 8 m.]),
  ([2. Donner les matériaux], [Module et coefficient de Poisson de chaque couche. Attention aux unités : FreeCAD travaille en millimètres.]),
  ([3. Relier], [Ici, dallage et sol descendent ensemble mais glissent librement : c'est l'effet du film polyéthylène.]),
  ([4. Mailler], [Petites mailles sous la charge et près des bords, grandes ailleurs. Préférer les mailles à 20 nœuds (C3D20R) pour un élément qui fléchit.]),
  ([5. Bloquer et charger], [Le fond du sol ne descend pas, ses côtés ne s'écartent pas. Charge en pression sur la platine, jamais sur un seul point : la contrainte y serait infinie.]),
  ([6. Lire], [La contrainte principale maximale, sur les deux faces. Comparer d'abord le tassement à une formule simple.]),
)

#erreur-classique[« L'image est belle, donc le calcul est juste. » Un modèle faux donne d'aussi belles couleurs qu'un modèle juste. Toujours commencer par un cas dont on connaît la réponse.]

#pagebreak(weak: true)

#fiche[Classeurs d'Henry Thonier (EGF)] <f-log-thonier>

#tableau(colonnes: (auto, 1fr), entete: ([Classeurs Excel], [Caractéristiques @egf-thonier]),
  [Nature], [environ 150 classeurs `.xls` gratuits avec macros, diffusés par le syndicat EGF pour « apporter une aide aux ingénieurs »],
  [*À télécharger ici*], [#link("https://www.egfbtp.com/programmes-de-calcul/")[www.egfbtp.com/programmes-de-calcul], classés par numéro et par thème],
  [Sait faire], [Eurocode 2, BAEL, DTU 13.3 : poutres, dalles, poteaux, semelles, dallages, feu],
  [Ne sait pas], [les poutrelles précontraintes du commerce, qui relèvent de l'avis technique du fabricant],
  [Il faut], [Excel : sans leurs macros, les cellules affichent `#NOM?`. LibreOffice et Google Sheets ne conviennent pas],
  [Dans ce guide], [122 classeurs rangés dans `DE/sources/thonier/`],
)

#photo("log_thonier_c.png", [Classeur n° 107, dallages. Vert : à saisir ; jaune : résultats. Les `###` marquent les cases que seules les macros remplissent.], [H. Thonier, EGF @egf-thonier ; ouvert sans macros dans LibreOffice], largeur: 62%)

#tableau(colonnes: (auto, 1fr, auto, 1fr), entete: ([N°], [Sujet], [N°], [Sujet]),
  [*107*], [dallage, DTU 13.3 annexe C], [*111*], [poteaux, plusieurs méthodes],
  [*186*], [dallage sur sol de Boussinesq], [*170*], [descente de charges d'un poteau],
  [*153*], [poutre ou dalle : contraintes, fissures, flèche], [*142*], [portance d'une semelle],
  [*104*], [poinçonnement], [*194*], [carottes, NF EN 13791/CN],
  [*234*], [poutre continue en té], [*219, 221*], [poteaux au feu],
)

#etapes(
  ([1. Copier], [Travailler sur une copie. Clic droit, Propriétés, cocher _Débloquer_ si la case existe.]),
  ([2. Ouvrir], [Dans Excel, cliquer sur _Activer le contenu_. Ne le faire que pour un fichier venu du site d'EGF.]),
  ([3. Choisir l'édition], [Dans le n° 107, cellule C4 : *1* (décembre 2006). C'est la version dont les formules sont celles de ce guide.]),
  ([4. Saisir], [Une épaisseur pour chaque couche de sol, même la dernière. Unités indiquées à droite de chaque cellule.]),
  ([5. Calculer], [Touche `F9`. Noter les résultats à côté de ceux du guide, avec l'écart en pour cent.]),
)

#pagebreak(weak: true)

#fiche[RDM 7] <f-log-rdm>

#tableau(colonnes: (auto, 1fr), entete: ([RDM 7.04], [Caractéristiques @rdm7]),
  [Nature], [logiciel d'enseignement d'Yves Debard, IUT du Mans ; en français, avec fenêtres],
  [Sait faire], [flexion des poutres droites, ossatures planes et spatiales, plaques],
  [Ne sait pas], [le béton armé : ni aciers, ni fissuration, ni Eurocode 2. Il donne $M$, $V$ et la flèche d'un matériau élastique],
  [Dernière version], [5 mars 2020 ; développement à l'arrêt, selon toute apparence],
  [Installation], [absent de `winget` ; à télécharger sur le site de l'IUT ; droits d'administrateur ; annoncé pour Windows 7 à 10, donc à essayer sous Windows 11],
  [Dans ce guide], [non essayé],
)

#photo("log_rdm_c.png", [Dessin du manuel : une poutre encastrée, une charge répartie, une force. Aucune capture de la fenêtre n'a été trouvée.], [Y. Debard, IUT du Mans @rdm-flexion], largeur: 62%)

#etapes(
  ([1. Ouvrir], [Le module Flexion pour une poutre, Ossatures pour un portique.]),
  ([2. Décrire], [Longueur, appuis, puis module et inertie. Pour du béton armé fissuré, entrer l'inertie *fissurée* : sinon la flèche est très sous-estimée.]),
  ([3. Charger], [Poids propre réparti, puis charges des pieds.]),
  ([4. Comparer], [Aux valeurs attendues ci-dessous.]),
  ([5. Finir à la main], [Avec le $M$ et le $V$ obtenus, vérifier la section selon l'Eurocode 2, ou avec le classeur Thonier n° 153.]),
)

#let po = CL.poutre
*Premier essai conseillé* : la poutre de la mezzanine sous la presse. Portée #u(po.L, "m", d: 1), $E I$ = #u(po.EI, "kN·m²", d: 0), charge répartie #u(po.g, "kN/m"), deux charges de #u(po.P, "kN", d: 0) à #u(po.a, "m", d: 1) de chaque appui. Trouver $M$ = #u(po.guide.M, "kN·m", d: 1), $V$ = #u(po.guide.V, "kN", d: 1) et une flèche de #u(po.guide.w, "mm", d: 1).

#pagebreak(weak: true)

#fiche[Arche Dallage, et les autres logiciels de dallage] <f-log-arche>

#tableau(colonnes: (auto, 1fr), entete: ([Arche Dallage (Graitec)], [Caractéristiques]),
  [Nature], [logiciel commercial, courant dans les bureaux d'études français],
  [Sait faire], [dallages sur sol homogène ou en couches, selon le DTU 13.3 @arche-dallage],
  [À vérifier], [l'édition du DTU appliquée par la version employée : 2005, 2006 ou décembre 2021],
  [Dernière version], [Arche 2027, 20 juillet 2026 @arche-2027],
  [Prix], [non trouvé],
  [Dans ce guide], [non essayé],
)

#photo("log_arche_c.png", [Un module voisin, Arche Poutre, version de 2009 : les travées en haut, les commandes en bas. Aucune capture récente d'Arche Dallage n'a été trouvée.], [É. Nicole, Éduscol @arche-eduscol], largeur: 70%)

#tableau(colonnes: (auto, 1fr, auto), entete: ([Autre logiciel], [Ce qu'annonce son éditeur], [Prix annoncé]),
  [CALDALA (XLBTP) @caldala], [Excel ; dallage armé ou non ; zone courante, bords, angles ; sols en couches ; calepinage des joints], [150 €],
  [AMOCER IDF @amocer], [en ligne ; NF DTU 13.3 P1-1-1, éditions de 2006 et de décembre 2021 ; béton armé, non armé, fibres], [non trouvé],
)

#etapes(
  ([1. Demander], [À un bureau d'études équipé, un contre-calcul du dallage.]),
  ([2. Fournir], [Épaisseur mesurée, classe de béton, couches de sol et modules, plan des joints *et* des arrêts de coulage, plan des charges.]),
  ([3. Exiger], [L'édition du DTU, le diamètre équivalent $D_"eq"$, la contrainte au centre, en bord et en angle, et la contrainte limite.]),
  ([4. Comparer], [D'abord $D_"eq"$ : s'il diffère, le sol ou le béton n'ont pas été entrés de la même façon. Ici, $D_"eq"$ = #u(AD.Deq, "m").]),
)

#pagebreak(weak: true)

#fiche[code_aster] <f-log-aster>

#tableau(colonnes: (auto, 1fr), entete: ([code_aster et Salome-Meca], [Caractéristiques @code-aster]),
  [Nature], [logiciel libre d'éléments finis, développé par EDF],
  [Sait faire], [mécanique, thermique, dynamique ; matériaux qui se fissurent ou fluent],
  [Ne sait pas], [donner vite une réponse simple : la prise en main est longue],
  [Quand s'en servir], [fissuration réelle d'une dalle, incendie, vibrations ; jamais pour un pied de machine sur un dallage],
  [Dans ce guide], [non essayé],
)

#photo("log_salome_c.png", [Image produite avec SALOME, l'environnement de Salome-Meca : un même résultat sur trois maillages. Plus les mailles sont petites, plus les couleurs se fondent.], [SALOME @salome], largeur: 80%)

#etapes(
  ([1. Se former], [Suivre d'abord un exemple fourni avec le logiciel, sans rien changer.]),
  ([2. Dessiner et mailler], [Dans Salome-Meca, qui réunit dessin, maillage, calcul et images.]),
  ([3. Commencer simple], [Béton élastique : retrouver les résultats de CalculiX, à quelques pour cent.]),
  ([4. Compliquer ensuite], [Un seul effet à la fois : fissuration, puis fluage, puis température.]),
  ([5. Faire relire], [Un calcul de ce niveau ne vaut que relu par quelqu'un qui connaît le logiciel.]),
)

#pagebreak(weak: true)

#fiche[Alizé2] <f-log-alize>

#tableau(colonnes: (auto, 1fr), entete: ([Alizé2], [Caractéristiques @alize2]),
  [Nature], [logiciel de l'Université Gustave Eiffel, distribué sous licence par itech-soft],
  [Sait faire], [chaussées routières selon la NF P98-086 : contraintes dans des couches superposées (modèle de Burmister)],
  [Ne sait pas], [les bords, les angles et les joints : ses couches sont supposées infinies],
  [Quand s'en servir], [contrôler la contrainte *au centre* d'un panneau, ou une voirie lourde autour du bâtiment],
  [Dans ce guide], [non essayé],
)

#photo("log_alize_c.png", [Alizé2, onglet Charge : à droite la roue et les couches de chaussée, en bas les étapes. Les repères rouges sont ceux du manuel.], [Université Gustave Eiffel @alize2-guide], largeur: 62%)

#etapes(
  ([1. Décrire les couches], [Dallage, couche de forme, limon, marne : épaisseur, module, coefficient de Poisson.]),
  ([2. Choisir le contact], [Glissant sous le dallage, à cause du film ; collé entre les couches de sol.]),
  ([3. Charger], [Un disque de même surface que la platine : rayon de 11,3 cm pour 20 × 20 cm.]),
  ([4. Lire], [La traction à la base du dallage. Ordre de grandeur attendu : #u(CL.calculix.centre.sigma, "MPa", d: 1), trouvé par CalculiX avec les mêmes couches.]),
)

#pagebreak(weak: true)

== Mêmes cas, plusieurs calculs <ch-log-comparaison>

#nature("fil-rouge")

=== Vue d'ensemble

#texte("ch-log-comparaison")

#courbe("log_ecarts", [Résultats de Pynite et de CalculiX rapportés à ceux du guide. Bande grise : écart de 10~% au plus. À gauche, le guide est plus sévère que les éléments finis ; à droite, il l'est moins.])

#en-clair[Pour une poutre, tout le monde trouve pareil. Pour une plaque ou un plancher entier, la charge s'étale mieux que ne le dit le guide : il est prudent. Seul endroit où il ne l'est pas : un petit pied sur le dallage, au centre ou près d'un bord.]

#courbe("log_causes", [Les quatre causes d'écart, en images (schéma de principe).], largeur: 84%)

#let c4(v) = if v == none { [–] } else { n(v, d: if calc.abs(v) >= 20 { 1 } else { 2 }) }
#for g in CT.lignes.map(l => l.groupe).dedup() {
  tableau(colonnes: (2.5fr, 0.75fr, 0.8fr, 0.8fr, 0.8fr, 0.8fr), entete: ([#g], [Unité], [Guide], [Classeur], [Pynite], [CalculiX]),
    ..CT.lignes.filter(l => l.groupe == g).map(l => ([#l.nom], [#l.unite], c4(l.guide), c4(l.classeur), c4(l.pynite), c4(l.calculix))).flatten())
}

#texte("ch-log-comparaison-2")

=== Le dallage

#let T1 = CL.thonier
#let ligne(nom, cle, guide) = (nom, n(guide), n(T1.at(cle)), n(CL.pynite.at(cle).sigma), n(CL.calculix.at(cle).sigma))

Plus forte traction dans le béton, en MPa ; la limite est de #u(AD.beton.sigma_lim, "MPa"). Panneau de 5 m, forage #AD.pire, pied de #u(D.machine.Q, "kN", d: 0) sur une platine de 20 × 20 cm.

#tableau(colonnes: (2fr, 1fr, 1fr, 1fr, 1fr), entete: ([Cas], [Guide (DTU)], [Thonier 107], [Pynite], [CalculiX]),
  ..ligne([Pied au centre du panneau], "centre", CD.dtu_centre),
  ..ligne([Pied à 15 cm d'un bord libre], "bord", AD.m3_un.at("non conjugué").sigma_max),
  ..ligne([Pied à 15 cm des deux bords d'un angle libre], "angle", AD.m2.aucun.sigma),
  ..ligne([Îlot de big-bags au centre], "ilot", AD.stock.sigma),
)

#attention[La colonne Thonier vient des formules et du code du classeur n° 107, lus puis recopiés dans un programme. Les macros elles-mêmes n'ont pas été lancées : reste à saisir le cas dans Excel.]

=== Pourquoi ces écarts ?

*1. Guide et Thonier : même méthode, même résultat.* Les deux appliquent le DTU. Le seul écart (#ecart(T1.ilot, AD.stock.sigma) sur l'îlot) vient du diamètre équivalent : le guide lit le coefficient $I(0, z)$ dans le tableau du DTU, le programme de comparaison l'intègre par la formule de Boussinesq, présente dans le classeur ($D_"eq"$ = #u(T1.Deq, "m") au lieu de #u(AD.Deq, "m")). Thonier prend aussi un béton différé un peu plus raide (#u(CL.thonier_beton.Ebv, "MPa", d: 0) au lieu de #u(AD.beton.Ebv, "MPa", d: 0)) : l'angle monte alors à #u(CL.thonier_beton.angle, "MPa").

*2. Pied au centre : le DTU donne la moitié des éléments finis.* Juste sous une petite platine, le béton se plie brusquement : la contrainte y fait une pointe. La formule du DTU, $M = Q slash 8$, ne dépend ni de la taille de la platine ni du sol : c'est une valeur _conventionnelle_ (C.4.1.4), qui ignore cette pointe. Pynite, CalculiX et la formule de Westergaard (#u(CD.westergaard, "MPa")) la voient, et s'accordent à moins de 10~%. Le DTU compense en partie par une contrainte limite basse : elle ne vaut que 0,6 fois la résistance caractéristique en flexion (6.1.5).

#texte("ch-log-comparaison-3")

#courbe("logiciels_bord", [Tassement sous un pied posé près d'un bord libre. Avec des ressorts, le sol s'arrête au bord : rien n'aide le dallage. Dans la réalité, comme dans CalculiX, le sol voisin participe et le bord descend moins.])

*4. Pied dans un angle : le guide est le plus sévère.* Le DTU suppose l'angle soulevé par le retrait : le béton travaille en porte-à-faux, sans aide du sol. Pynite et CalculiX le supposent posé. Avec un angle bombé, Pynite remonte à #u(VP.at("bombe eps/H, un pied").charges.sigma, "MPa"). Et comme au bord, le sol continu de CalculiX soulage encore le béton.

*5. Îlot : tout le monde est d'accord*, à #n(calc.abs(CL.calculix.ilot.sigma / AD.stock.sigma - 1) * 100, d: 0)~% près. Une charge étalée ne fait pas de pointe. Le DTU retient la largeur de charge la plus défavorable, d'où sa valeur un peu plus forte.

#en-clair[Un écart n'est pas une erreur, à condition de savoir le nommer. Ici, trois causes suffisent : la pointe sous la platine, le sol qui s'arrête ou non au bord, l'angle soulevé ou posé.]

*Ce que l'on en retient.* La solution retenue ne change pas : la presse au centre d'un panneau. En revanche, la presse *le long d'un arrêt de coulage lisse* (M3), que le DTU admet encore (taux #n(AD.m3.at("non conjugué").taux)), est à éviter : un seul de ses pieds, à 15 cm du bord, donne déjà un taux de #n(CL.pynite.bord.sigma / AD.beton.sigma_lim) avec Pynite et de #n(CL.calculix.bord.sigma / AD.beton.sigma_lim) avec CalculiX. Deux précautions s'ajoutent donc. Garder l'axe des pieds à plus de #u(calc.ceil(CD.bande * 20) * 5, "cm", d: 0) d'un mur ou d'un arrêt lisse. Et pour un pied plus lourd que ceux de la presse, ne pas s'appuyer sur les #u(AD.adm.Q_centre, "kN", d: 0) admis au centre par la formule du DTU : le calcul par éléments finis s'arrête à #u(CD.centre.Q_adm, "kN", d: 0) sur une platine de 20 × 20 cm. Une platine plus large réduit la pointe.

=== La poutre en béton armé

#let ba = CL.ba
La poutre de la mezzanine sous la presse, calculée en deux temps : les efforts, puis la section. Pour la section, le contrôle se fait _par tranches_ : un programme découpe le té en 2 000 couches et cherche l'équilibre, sans aucune des formules du guide.

#tableau(colonnes: (2.2fr, 1fr, 1fr, 1.3fr), entete: ([Grandeur], [Guide], [Contrôle], [Avec quoi]),
  [Moment $M_"Ed"$], [#u(po.guide.M, "kN·m", d: 1)], [#u(po.pynite.M, "kN·m", d: 1)], [Pynite],
  [Tranchant $V_"Ed"$], [#u(po.guide.V, "kN", d: 1)], [#u(po.pynite.V, "kN", d: 1)], [Pynite],
  [Moment résistant $M_"Rd"$], [#u(ba.guide.MRd, "kN·m", d: 1)], [#u(ba.MRd, "kN·m", d: 1)], [tranches],
  [Contrainte de l'acier en service], [#u(ba.guide.sigma_s, "MPa", d: 0)], [#u(ba.sigma_s, "MPa", d: 0)], [tranches],
  [Contrainte du béton en service], [#u(ba.guide.sigma_c, "MPa", d: 1)], [#u(ba.sigma_c, "MPa", d: 1)], [tranches],
  [Moment de fissuration], [#u(ba.guide.Mcr, "kN·m", d: 1)], [#u(ba.Mcr, "kN·m", d: 1)], [tranches],
  [Flèche totale, poutre fissurée], [#u(ba.guide.w, "mm", d: 1)], [#u(ba.w, "mm", d: 1)], [tranches],
  [Même flèche, règle du classeur Thonier 153], [#u(ba.guide.w, "mm", d: 1)], [#u(ba.w_thonier, "mm", d: 1)], [formule recopiée],
)

*Pourquoi si peu d'écart ?* Une poutre sur deux appuis a une solution exacte pour $M$ et $V$ : tout programme juste la retrouve. Pour la section, l'Eurocode 2 fixe les lois du béton et de l'acier : il ne reste que la façon de calculer. Le moment de fissuration diffère de #n(calc.abs(ba.Mcr / ba.guide.Mcr - 1) * 100, d: 0)~%, car le contrôle garde le béton que remplacent les barres. La règle de Thonier interpole les flèches, le guide interpole les courbures en chaque point : l'Eurocode 2 (7.4.3) préfère la seconde et admet la première. Le retrait est contrôlé de la même façon : les tranches se raccourcissent, et l'équilibre avec les aciers donne la courbure.

#specialiste[Dallage. Pynite : plaques DKMQ, mailles de 10 cm (5 cm donne #u(CD.centre.sigma_fin, "MPa") au centre), ressorts $K_"Deq"$, module $E_"bv"$, $nu$ = 0,2. CalculiX : C3D20R, deux mailles dans l'épaisseur, sol à trois couches, même tassement au contact et glissement libre, module du sol pris dans le tableau du fil rouge. Aucun des deux ne compte le poids propre dans la contrainte, ni le retrait gêné. Limites : ressorts indépendants, que le DTU écarte en principe (C.4.1.4, note préliminaire) ; contact du sol supposé partout dans CalculiX. Appliquer la limite de 6.1.5 à une pointe locale est prudent. Poutre : parabole-rectangle, palier horizontal de l'acier, $E_"c,eff"$ et retrait du guide, $beta$ = 0,5.]

*La flèche.* CalculiX trouve #n((PL.poutre_presse.calculix.w / PL.poutre_presse.guide.w - 1) * 100, d: 0)~% de plus (#u(PL.poutre_presse.calculix.w, "mm", d: 1) au lieu de #u(PL.poutre_presse.guide.w, "mm", d: 1), béton fissuré, court terme). Il compte en plus la déformation d'effort tranchant et l'écrasement local aux appuis, que le calcul de poutre néglige. Le bord de la table, lui, descend de #u(PL.poutre_presse.calculix.w_bord, "mm", d: 1) : il se plie en porte-à-faux. Sur place, mesurer donc la flèche sous la poutre, pas au bord de la dalle.

=== La dalle de la mezzanine

Le guide calcule une bande de dalle isolée. Pynite et CalculiX calculent la dalle entière : le béton voisin aide davantage, et le moment baisse de #n((1 - PL.dalle_presse.calculix.M / PL.dalle_presse.guide.M) * 100, d: 0)~% sous la presse et de #n((1 - PL.dalle_ilot.calculix.M / PL.dalle_ilot.guide.M) * 100, d: 0)~% sous l'îlot (CalculiX). Pour l'îlot, cela changerait le verdict : #u(PL.dalle_ilot.calculix.M, "kN·m/m", d: 1) pour #u(PL.dalle_ilot.MRd, "kN·m/m", d: 1) admis, au lieu de #u(PL.dalle_ilot.guide.M, "kN·m/m", d: 1). Le guide garde son refus : la poutre, elle, reste surchargée, et le calcul élastique suppose une dalle non fissurée, sans autre stockage autour.

=== Les poutrelles

*Une poutrelle seule* : les quatre calculs donnent le même moment, à #n(calc.abs(PL.nervure_ilot.calculix.M / PL.nervure_ilot.guide.M - 1) * 100, d: 1)~% près.

#texte("ch-log-comparaison-4")

#courbe("log_partage", [La presse sur le plancher à poutrelles, une file de pieds sur la poutrelle 4, l'autre entre les poutrelles 6 et 7. Moment dans chaque poutrelle, à l'ELU. Pointillés : le guide.])

Oui, elles aident beaucoup : la poutrelle chargée ne garde que #n(PL.plancher.calculix.part * 100, d: 0) à #n(PL.plancher.pynite.part * 100, d: 0)~% de sa file de pieds. *Et pourtant, la presse reste refusée* : le taux de la poutrelle vaut encore #n(PL.plancher.calculix.M / PL.plancher.MRd, d: 1) à #n(PL.plancher.pynite.M / PL.plancher.MRd, d: 1). De plus, ce partage suppose une table de 4 cm jamais fissurée, alors que le pied la poinçonne (taux #n(D.C.machine_table.taux)). Le guide n'en tient donc pas compte.

*Le #D.C.renfort.heb.profil.nom* : même moment et même tranchant partout, que le profilé réparte sur les poutrelles ou porte de mur à mur. Sa flèche est plus forte de #n((PL.heb_mur.calculix.w / PL.heb_mur.guide.w - 1) * 100, d: 0)~% dans CalculiX, soit #u(PL.heb_mur.calculix.w - PL.heb_mur.guide.w, "mm", d: 1) : le modèle en volume n'a pas les congés du profilé (4~% d'inertie en moins) et compte l'effort tranchant.

#specialiste[Matériaux élastiques, avec la raideur du guide, pour ne comparer que la méthode. Pynite : barres, plaques de 12 × 16 cm environ. CalculiX : C3D20R, moment obtenu en intégrant les contraintes de la section ; équilibre des réactions contrôlé à 0,2~% sur chaque cas. Poutrelle modélisée par un té de même inertie que celle du DTA, donc une âme fictive. Plancher : 11 poutrelles, poids propre compris. Étais : ressorts du guide.]

== Où poser une charge ? <ch-log-cartes>

#nature("fil-rouge")

#texte("ch-log-cartes")

#courbe("carte_pied", [Charge admissible sur un pied, selon sa position. Le plan retient la valeur la plus faible des deux méthodes ; les coupes A-A et B-B montrent les deux. En orange, un pied de la presse (#u(D.machine.Q, "kN", d: 0)) dépasse la limite. Carrés blancs : la presse à sa place prévue. Chaque pied est jugé seul.])

#en-clair[Plus le bleu est foncé, plus on peut charger. Les pieds restent hors des bandes orange, le long des murs et des arrêts de coulage. Les joints sciés ne gênent presque pas.]

#courbe("carte_ilot", [Charge admissible d'un îlot de big-bags, selon la position de son centre. Partout, elle dépasse les #u(D.stockage.q, "kN/m²", d: 1) prévus. La formule du DTU (#u(CD.ilot.q_dtu, "kN/m²", d: 1)) coïncide avec la position la plus défavorable du calcul par éléments finis (#u(CD.ilot.q_min, "kN/m²", d: 1)).])

#courbe("carte_presse", [La presse dans l'angle de deux arrêts de coulage : traction sur le dessus du dallage en plan, sur les deux faces dans les coupes. Le béton est le plus tendu sur le dessus, entre les pieds.])

*Dallage à plat ou bombé ?* Sur les dallages industriels visités par #auteurs, aucun soulèvement d'angle n'a été observé. Le DTU admet que ce soulèvement peut être très atténué, puis s'annuler lentement (C.3.2.2.5, note). Le guide garde pourtant sa règle, plus sévère en angle. Pour retenir « à plat », le constater sur place : règle de 2 m, sondage au marteau, joint qui ne bat pas au passage d'un chariot.
