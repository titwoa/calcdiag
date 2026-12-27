#import "communs.typ": *
#let texte = lire-textes(read("../textes/15_investigations.md"))

#nouveau-chapitre()

= Les investigations <p-investigations>

#vous-etes-ici(<p-investigations>)

#let car = INV.carottes
#let eta = INV.etalonnage
#let sen = INV.sensibilite
#let ac = INV.aciers
#let insecable(corps) = block(breakable: false, width: 100%, corps)
#let pc(v, d: 0) = n(calc.abs(v) * 100, d: d) + "~%".replace("~", "\u{202F}")

== Ce qu'il faut savoir, et dans quel ordre <ch-inv-ordre>

#nature("comprendre")

#en-une-phrase[On détecte les aciers sans rien casser, on ouvre le béton à un ou deux endroits pour étalonner l'appareil, on trace les aciers, et alors seulement on carotte, entre les barres.]

#texte("ch-inv-ordre")

#let enr(x) = sen.enrobage.find(e => e.dc == x)
#tableau(colonnes: (1.5fr, 1fr, 1.1fr),
  entete: ([Erreur sur la donnée], [Effet sur la résistance], [Ce qui l'évite]),
  [Diamètre surestimé d'un cran (HA8 pris pour du HA10, HA16 pour du HA20)], [dalle −#pc(sen.diametre.dalle) ; poutre −#pc(sen.diametre.poutre)], [découverte et pied à coulisse],
  [Nuance Fe E 400 prise pour du 500 (dalle de la mezzanine)], [dalle −#pc(ac.baisse400)], [date de construction, essai de traction],
  [Enrobage réel plus grand de 10 mm], [dalle −#pc(enr(10).dalle) ; poutre −#pc(enr(10).poutre)], [scanner ou radar étalonné],
  [Enrobage réel plus grand de 20 mm (chapeaux piétinés, treillis tombé)], [dalle −#pc(enr(20).dalle) ; poutre −#pc(enr(20).poutre)], [scanner ou radar étalonné],
  [$f_"ck"$ = 20 MPa au lieu de 25], [flexion : dalle −#pc(sen.beton.dalle, d: 1), poutre −#pc(sen.beton.poutre, d: 1) ; effort tranchant sans cadres −#pc(sen.beton.tranchant) ; dallage −#pc(sen.beton.dallage)], [carottes en nombre suffisant],
  [Dallage plus mince de 1 cm], [$H^2$ : −#pc(sen.epaisseur_dallage)], [carottes, radar calé],
)

#texte("ch-inv-ordre-2")

== Reconnaître les armatures <ch-inv-armatures>

#nature("methode")

#fiche[Détecter : scanner d'armatures ou radar] <f-detecter>

#texte("f-detecter")

#croquis("i_detection", [Les deux méthodes sur la dalle de la mezzanine, vue en coupe, appareils en sous-face. Dimensions en cm.])

#tableau(colonnes: (auto, 1fr, 1fr),
  entete: ([], [Scanner d'armatures], [Radar]),
  [Position en plan], [± 5 mm @cerema-b21], [± 10 mm @cerema-e21],
  [Enrobage], [± 1 mm jusqu'à 50 mm, ± 4 mm à 100 mm, barres seules, en laboratoire @hilti-ps300 ; ± 10~% en pratique @cerema-b21], [± 10~% après calage @cerema-e21 ; jusqu'à 20~% d'erreur avec un type de béton supposé @gssi-beton],
  [Diamètre], [à un diamètre normalisé près @cerema-b21], [non, en traitement classique @cerema-e21 ; oui, en inversion complète du signal (Birdsview, plus bas)],
  [Portée], [70 à 80 mm pour l'enrobage et le diamètre @cerema-b21, 200 mm au plus en détection @hilti-ps300], [300 à 350 mm à 2,6 GHz, 500 à 600 mm à 1,5 GHz @cerema-e21 ; environ 200 mm dans un béton jeune ou humide @cerema-c11],
  [Limites], [Une seule nappe ; barres trop serrées confondues : l'espacement doit dépasser 1,2 fois l'enrobage, et 30 mm @hilti-ps300 ; soudures et corrosion perturbent], [Maille serrée opaque : en dessous de 3,5 à 5,5 cm à 2,6 GHz, rien ne se voit derrière @gssi-beton ; eau et sels],
  [À employer pour], [Enrobage et entraxe de la nappe de surface ; tracer les aciers avant de carotter], [Nappe opposée, épaisseur, vides sous dallage, grandes surfaces],
)

#texte("f-detecter-2")

#fiche[Choisir l'appareil] <f-appareils>

#tableau(colonnes: (1.1fr, 1fr, 2fr, 1.2fr),
  entete: ([Appareil], [Type], [Annoncé par le fabricant], [Pour quoi faire]),
  [Hilti PS 300 @hilti-ps300], [scanner], [détection à 200 mm ; enrobage ± 1 mm jusqu'à 50 mm ; Ø 4 à 57 mm], [nappe de surface, traçage des carottes],
  [Profometer PM8000 @screening-eagle], [scanner], [enrobage jusqu'à 185 mm (± 1 à 4 mm) ; Ø à un cran près jusqu'à 63 mm d'enrobage ; correction des barres voisines ; export DXF], [idem, treillis serrés],
  [GSSI 2,6 et 2,7 GHz @gssi-antennes], [radar], [0 à 40 cm (antenne 2 600 MHz)], [profils dans une dalle],
  [IDS GeoRadar C-thrue (Leica) @ids-cthrue], [radar 2,0 GHz], [4 antennes en double polarisation : les deux sens d'armatures en une passe ; positionnement laser ; jusqu'à 100 cm ; export DXF], [cartographie d'une zone, dalle épaisse],
  [Proceq GP8000, GP8100, GP8800 @screening-eagle], [radar à fréquences étagées], [200 à 4 000 MHz et 150 cm ; 400 à 4 000 MHz, 6 antennes et 80 cm ; 400 à 6 000 MHz et 65 cm ; export DXF], [GP8800 : armatures ; GP8000 : profondeur],
  [Birdsview @birdsview], [radar (GP8800 ou autre), LiDAR, caméra, inversion complète du signal], [avec le GP8800 : enrobage ± 1 à 2 mm, diamètre ± 1 à 3 mm, entraxe ± 1 à 4 mm ; jusqu'à 500 m²/h ; export 3D (PLY, GLB)], [grande surface, maquette 3D des armatures],
)

#texte("f-appareils")

#fiche[Découvrir un acier pour étalonner] <f-etalonner>

Une découverte est une petite ouverture, au burin ou au perforateur léger, jusqu'à l'acier. Elle donne ce qu'aucun appareil ne remplace : le diamètre vrai au pied à coulisse, le type de surface (lisse, à verrous, à empreintes), l'état de corrosion, et l'enrobage vrai $c$, qui cale toutes les lectures. En prévoir une par famille d'armatures (aciers de dalle, chapeaux, aciers de poutre, cadres) et par appareil, dans une zone peu sollicitée de préférence.

+ Repérer la barre au scanner et au radar ; noter les deux enrobages lus.
+ Ouvrir sur une dizaine de centimètres, sans entailler l'acier ; dégager la demi-barre visible.
+ Poser une règle sur le parement ; mesurer l'enrobage $c$, puis le diamètre $phi$ entre les verrous.
+ Corriger les réglages (ci-dessous), puis relire la même barre : l'appareil doit retrouver $c$.
+ Reboucher.

#croquis("i_etalonnage", [Découverte d'étalonnage sur un HA#n(eta.phi, d: 0) de la dalle (valeurs fictives) : l'enrobage mesuré sert de référence aux deux appareils.], largeur: 85%)

*Radar.* L'onde va à la vitesse $v = c_0 slash sqrt(epsilon_r)$ : à temps mesuré constant, la profondeur affichée est proportionnelle à $1 slash sqrt(epsilon_r)$. La permittivité vraie s'en déduit :

#formule($epsilon_r$, $epsilon_(r,0) (c_"lu" / c)^2$, donne: $"permittivité calée"$, ou: (($epsilon_(r,0)$, [permittivité réglée dans l'appareil], none), ($c_"lu"$, [enrobage affiché], [mm]), ($c$, [enrobage mesuré], [mm])), lab: "eq-permittivite")

#calcul-developpe($epsilon_r$, $epsilon_(r,0) (c_"lu" slash c)^2$, $#n(eta.eps0) times (#n(eta.lu_radar, d: 0) slash #n(eta.c, d: 0))^2$, $#n(eta.eps)$)

Les profondeurs déjà relevées se corrigent par le facteur $c slash c_"lu"$ = #n(eta.facteur, d: 3) ; les lectures #eta.lectures.map(x => n(x, d: 0)).join(", ", last: " et ") mm deviennent #eta.corrigees.map(x => n(x, d: 0)).join(", ", last: " et ") mm. Sans découverte, une épaisseur connue (trou, trémie, carotte) sert au même calage.

*Scanner.* On relève l'écart entre la lecture et la mesure (ici #n(eta.lu_scan, d: 0) mm lus pour #n(eta.c, d: 0) mm : #n(eta.decal, d: 0) mm) et on l'applique aux enrobages voisins de celui de la découverte ; il ne s'extrapole pas à un autre diamètre ni à un autre espacement.

*Hauteur utile.* C'est elle qui entre dans le calcul :

#calcul-developpe($d$, $h - c - phi slash 2$, $#n(D.B.donnees.h * 1000, d: 0) - #n(eta.c, d: 0) - #n(eta.phi / 2, d: 0)$, $#u(eta.d, "mm", d: 0)$)

#texte("f-etalonner")

== Les aciers français : barres, nuances, treillis <ch-inv-aciers>

#nature("reference")

#fiche[Les diamètres] <f-diametres>

Diamètres de barres et fils à haute adhérence pratiqués en France @cimbeton-t46 : 6 à 40 mm en barres, 5 à 16 mm en couronnes. La section d'une nappe est $A_s = S slash e$, avec $S$ la section d'une barre et $e$ l'espacement.

#tableau(colonnes: (auto, auto, auto, auto, 1fr, 1fr, 1fr, 1fr),
  entete: ([Ø (mm)], [Forme], [Section (cm²)], [Masse (kg/m)], [$e$ = 10 cm (cm²/m)], [$e$ = 15 cm (cm²/m)], [$e$ = 20 cm (cm²/m)], [$e$ = 25 cm (cm²/m)]),
  ..ac.barres.map(b => ([*#b.d*], if b.barre and b.couronne [barre, couronne] else if b.barre [barre] else [couronne], [#n(b.S, d: if b.S >= 1 { 2 } else { 3 })], [#n(b.m, d: if b.m >= 1 { 2 } else { 3 })],
    ..(10, 15, 20, 25).map(e => [#n(b.S * 100 / e)]))).flatten(),
)

#texte("f-diametres")

#fiche[Les nuances, selon l'époque] <f-nuances>

#texte("f-nuances")

#let mpa(k) = n(ac.mpa.at(str(k)), d: 0)
#tableau(colonnes: (auto, 1.2fr, 1.4fr, 1fr),
  entete: ([Période], [Désignation], [Limite d'élasticité], [Reconnaître]),
  [Jusqu'à 1958 environ], [ronds lisses, acier doux (Ac 42)], [24 kgf/mm² (#mpa(24) MPa)], [surface lisse, crochets],
  [1958 à 1965], [premières barres HA : Tor, Caron, Nersid, Créloi, Breteuil, Hi-Bond ; Tentor], [39 à 45 kgf/mm² selon le diamètre et le fabricant ; Tentor 50 (#mpa(50) MPa)], [barres torsadées, verrous propres à chaque marque],
  [1966 à 1978], [lisses Fe E 22, Fe E 24 ; HA Fe E 40 A et B, Fe E 45, Fe E 50], [Fe E 40 : 42 kgf/mm² (#mpa(42) MPa) jusqu'à Ø 20, 40 (#mpa(40) MPa) au-delà], [marques de laminage],
  [1978 à 1983], [les mêmes, plus les fils Fe TE 45 et Fe TE 50 (treillis soudés compris)], [440 et 490 MPa], [fils de treillis],
  [1983 à 1995], [lisses Fe E 215, Fe E 235 ; HA Fe E 400, puis Fe E 500 ; fils Fe TE 400, Fe TE 500], [400 et 500 MPa], [le 500 remplace le 400 à partir de 1985 environ],
  [Aujourd'hui], [B500A et B500B (NF A 35-080-1 pour les barres et couronnes, NF A 35-080-2 pour les treillis)], [500 MPa], [marquage par les verrous],
)

#texte("f-nuances-2")

#attention[Sans document, ne pas supposer 500. Sur la dalle de la mezzanine, à armatures égales, passer de 500 à 400 MPa fait tomber $M_"Rd"$ de #u(ac.MRd500, "kN·m/m", d: 1) à #u(ac.MRd400, "kN·m/m", d: 1) ; la presse demande #u(ac.MEd_presse, "kN·m/m", d: 1) : elle ne passe plus (taux #taux(ac.MEd_presse / ac.MRd400) dans le sens porteur). Bâtiment d'avant 1985, ou de date inconnue : retenir 400 au plus, 235 si les barres sont lisses, ou prélever un tronçon d'acier dans une zone peu sollicitée pour un essai de traction (NF EN ISO 15630-1).]

#fiche[Les treillis soudés] <f-treillis>

Le treillis soudé est l'armature la plus courante des planchers : nappes de dalle, table de compression des poutrelles, dallages. Les panneaux de stock sont normalisés par l'ADETS ; reconnaître la maille, c'est presque lire la section dans le tableau. $S$ est la section des fils longitudinaux (sens porteur, le long du panneau), $s$ celle des fils transversaux.

#let ligne-ts(p) = ([*#p.nom*], [#n(p.S)], [#n(p.s)], [#n(p.E, d: 0) × #n(p.e, d: 0)], [#n(p.D, d: if calc.fract(p.D) > 0 { 1 } else { 0 }) / #n(p.d, d: if calc.fract(p.d) > 0 { 1 } else { 0 })], [#n(p.L) × #n(p.l)], [#n(p.m, d: 3)])
#let entete-ts = ([Panneau], [$S$ (cm²/m)], [$s$ (cm²/m)], [Maille $E times e$ (mm)], [Fils $D slash d$ (mm)], [Panneau (m)], [Masse (kg/m²)])

#texte("f-treillis")

#tableau(colonnes: (auto, 1fr, 1fr, 1.2fr, 1fr, 1.2fr, 1fr), entete: entete-ts, ..ac.panneaux.map(ligne-ts).flatten())

#texte("f-treillis-2")

#tableau(colonnes: (auto, 1fr, 1fr, 1.2fr, 1fr, 1.2fr, 1fr), entete: entete-ts, ..ac.anciens.map(ligne-ts).flatten())

#texte("f-treillis-3")

#insecable(tableau(colonnes: (auto, 1fr, 1.6fr),
  entete: ([Maille lue (mm)], [Panneaux possibles], [Pour trancher]),
  [200 × 200], [PAF C, PAF 10, ST 10, ST 15 C], [fils de 4,5, 5,5 ou 6 mm : découverte],
  [150 × 300], [ST 20, ST 25], [fils porteurs de 6 ou 7 mm : découverte ; prendre l'un pour l'autre fausse la section de #pc(ac.ecart_20_25)],
  [150 × 150], [ST 25 C, ST 25 CS], [même section],
  [100 × 300], [ST 30, ST 35, ST 50], [fils porteurs de 6, 7 ou 8 mm : découverte ; ST 35 au lieu de ST 50 : −#pc(ac.ecart_35_50)],
  [100 × 100], [ST 40 C, ST 50 C, ST 65 C], [fils de 7, 8 ou 9 mm : découverte],
  [100 × 250, 100 × 200], [ST 60 actuel, ST 60 de 2007], [fils porteurs de 9 mm dans les deux cas],
))

#texte("f-treillis-4")

*Ce que porte chaque panneau.* Moment résistant d'une dalle comme celle de la mezzanine ($h$ = #u(D.B.donnees.h * 100, "cm", d: 0), $d$ = #u(D.B.donnees.d_dalle * 100, "cm", d: 0), $f_"ck"$ = #u(D.B.donnees.fck, "MPa", d: 0), acier à 500 MPa) armée d'un seul panneau, dans le sens longitudinal :

#let st = ac.panneaux.filter(p => p.nom in ("ST 15 C", "ST 20", "ST 25", "ST 35", "ST 50", "ST 60"))
#tableau(colonnes: (auto,) + (1fr,) * st.len(),
  entete: ([],) + st.map(p => [#p.nom]),
  [$S$ (cm²/m)], ..st.map(p => [#n(p.S)]),
  [$M_"Rd"$ (kN·m/m)], ..st.map(p => [#n(p.MRd, d: 1)]),
)

La presse demande #u(ac.MEd_presse, "kN·m/m", d: 1) dans cette dalle : il faudrait au moins un #ac.presse.first(). Sur le dallage du hall, le minimum de 0,06~% qui conjugue les joints sciés (DTU 13.3, 5.6.5) vaut #u(ac.amin, "cm²/m", d: 2) par sens, soit un #ac.mini_dallage dans la gamme.

== Carotter le béton <ch-inv-carottes>

#nature("methode")

#fiche[Implanter une carotte entre les aciers] <f-implanter>

#texte("f-implanter")

+ Scanner la zone dans les deux sens, tracer chaque barre à la craie sur le béton, nappe proche et nappe opposée (radar).
+ Placer l'axe au centre d'une maille. Avec des HA10 tous les 15 cm, une carotte Ø 80 laisse #u(eta.jeu, "mm", d: 0) de part et d'autre.
+ Rester hors des zones sensibles : milieu de travée et appuis des poutres, zone de poinçonnement autour des poteaux, abouts et talons de poutrelles, câbles de précontrainte. *Ne jamais carotter une poutrelle.*
+ Fixer la carotteuse, carotter perpendiculairement au parement, repérer la carotte (numéro, face supérieure, date) @cerema-a11.
+ Mesurer l'épaisseur dans le trou, photographier la carotte, reboucher au mortier de réparation à retrait compensé, classe R4.

#croquis("i_maille", [Implanter une carotte Ø 80 dans la nappe de la mezzanine (HA10 tous les 15 cm, HA8 tous les 25 cm). Dimensions en cm.], largeur: 85%)

#texte("f-implanter-2")

#fiche[Diamètre, élancement et nombre de carottes] <f-carottes-nombre>

#texte("f-carottes-nombre")

- *Diamètre* : 75 mm au moins pour les effectifs du tableau ci-dessous ; Ø 80 convient. Il doit aussi valoir 3 fois le plus gros granulat, 5 fois de préférence : Ø 80 admet un $D_"max"$ de #u(car.dmax3, "mm", d: 0), #u(car.dmax5, "mm", d: 0) idéalement.
- *Élancement* (longueur sur diamètre, après sciage et surfaçage) : entre 1 et 2, donc *80 mm au minimum* pour Ø 80, 160 mm au mieux. Viser 120 mm quand l'épaisseur le permet. En dessous de 1, la carotte n'est pas exploitable.

#croquis("i_carottes", [Carottes Ø 80 : trois exploitables, avec leur coefficient d'élancement, et deux qui ne le sont pas. Dimensions en cm.])

#insecable(tableau(colonnes: (1.4fr, 1fr, 1.5fr),
  entete: ([Zone d'essai], [Carottes Ø ≥ 75], [Exploitation]),
  [Zone courante], [*8 au minimum, 10 conseillées*], [formule statistique ; la réserve de 2 couvre une valeur aberrante écartée],
  [Moins de 30 m², avec essais indirects (scléromètre, sonique)], [3 au minimum, 4 conseillées], [carotter les points les plus faibles repérés ; moyenne, si la dispersion est inférieure à 15~%],
  [Petite zone, de 1 à 3 éléments, 10 m² environ au plus], [3 au minimum, au moins 1 par élément], [plus faible valeur, si la dispersion ne dépasse pas 15~% de la moyenne ; sinon, compléter],
  [Ø 50 à 75 mm], [12 au lieu de 8], [la petite taille augmente la dispersion],
))

#texte("f-carottes-nombre-2")

#fiche[Exploiter les carottes : de l'écrasement à fck] <f-carottes-exploiter>

*1. Ramener à l'éprouvette de référence.* Chaque résistance mesurée est corrigée du diamètre $Phi$ et de l'élancement $E$ @cerema-d17 (formule du diamètre valable jusqu'à 40 MPa) :

#formule($f_"c,is"$, $K_1 K_2 f_c$, donne: $"résistance en place"$, avec: $K_1 = 108,748 slash (-0,0003 Phi^2 + 0,244 Phi + 78,898) ; K_2 = 0,18 E + 0,64$, lab: "eq-carotte")

Pour Ø 80, $K_1$ = #n(car.K1.at("80"), d: 3) ; $K_2$ = #n(car.K2.at("1.0")) à élancement 1 ; #n(car.K2.at("1.5")) à élancement 1,5 ; 1,00 à élancement 2.

*2. Résistance caractéristique.* Avec $n$ carottes (8 au moins), de moyenne $f_m$, d'écart type $s$ (pris au moins égal à 0,08 $f_m$) et de plus faible valeur $f_"min"$ :

#formule($f_"ck,is"$, $min(f_m - k_n s ; f_"min" + M)$, donne: $"résistance caractéristique en place"$, avec: $M = 4 "MPa si" f_"min" >= 20 ; 3 "de 16 à 20" ; 2 "de 12 à 16" ; 1 "en dessous"$, lab: "eq-fckis")

*3. Résistance de calcul.* Le béton en place est moins résistant que l'éprouvette : $f_"ck" = f_"ck,is" slash 0,85$, à entrer dans les formules de l'Eurocode 2.

#texte("f-carottes-exploiter")

#tableau(colonnes: (auto,) + (1fr,) * car.serie.len(),
  entete: ([Carotte],) + range(car.serie.len()).map(i => [C#(i + 1)]),
  [$f_c$ (MPa)], ..car.serie.map(x => [#n(x.brute, d: 1)]),
  [Longueur (mm)], ..car.serie.map(x => [#n(x.l, d: 0)]),
  [$K_2$], ..car.serie.map(x => [#n(x.K2)]),
  [$f_"c,is"$ (MPa)], ..car.serie.map(x => [#n(x.fc, d: 1)]),
)

#let cb = car.B
$f_m$ = #u(cb.moyenne, "MPa", d: 1) ; $s$ = #u(cb.s_calc, "MPa", d: 2), porté au minimum #u(cb.s, "MPa", d: 2) ; $f_"min"$ = #u(cb.mini, "MPa", d: 1).

#calcul-developpe($f_"ck,is"$, $min(f_m - k_n s ; f_"min" + M)$, $min(#n(cb.moyenne, d: 1) - #n(cb.k) times #n(cb.s) ; #n(cb.mini, d: 1) + #cb.marge)$, $#u(cb.fck_is, "MPa", d: 1)$)

#calcul-developpe($f_"ck"$, $f_"ck,is" slash 0,85$, $#n(cb.fck_is, d: 1) slash 0,85$, $#u(cb.fck, "MPa", d: 1)$)

#let ar = cb.arrondi
*Pourquoi le fil rouge retient #u(D.B.donnees.fck, "MPa", d: 0) et non #u(cb.fck, "MPa", d: 1).* C'est la classe de béton de l'Eurocode 2 immédiatement inférieure (C25/30) ; la suivante, C30/37, dépasserait la mesure (tableau 3.1, reproduit par l'AFGC @afgc-betons). Le choix est du côté de la sécurité, car toutes les résistances vérifiées ici augmentent avec $f_"ck"$ ou n'en dépendent pas. Il laisse aussi une marge sur une estimation tirée de huit essais seulement.

Cette prudence coûte peu, car l'acier commande. Avec #u(cb.fck, "MPa", d: 1), la dalle gagnerait #pc(ar.dalle, d: 1) en flexion, la poutre #pc(ar.poutre, d: 1), et la dalle #pc(ar.tranchant, d: 1) à l'effort tranchant ; la charge admissible passerait de #u(ar.q_adm0, "kN/m²") à #u(ar.q_adm, "kN/m²"). Aucune conclusion ne change : l'îlot de stockage resterait refusé, avec un taux de #taux(ar.stock_dalle) sur la dalle (au lieu de #taux(ar.stock_dalle0)) et de #taux(ar.stock_poutre, d: 3) sur la poutre (au lieu de #taux(ar.stock_poutre0, d: 3)).

#fiche[Moins de carottes que le minimum : de combien baisser le résultat] <f-carottes-penalite>

La norme ne donne *pas* de pourcentage d'abattement sous 8 carottes : elle renvoie aux autres voies du tableau précédent. Pour chiffrer malgré tout ce que coûte un effectif trop faible, ce guide prolonge son coefficient $k_n$ par la formule statistique dont il est tiré, celle du fractile à 5~% estimé sur $n$ essais :

#formule($k_n$, $t_(95,n-1) sqrt(1 + 1 / n)$, donne: $"coefficient de fractile"$, ou: (($t_(95,n-1)$, [quantile à 95~% de la loi de Student à $n - 1$ degrés de liberté], none),), lab: "eq-kn")

Elle redonne le tableau de la norme (8 à 30 carottes) à #n(car.ecart_kn, d: 3) près. La baisse est comptée par rapport au résultat qu'auraient donné 8 carottes de mêmes moyenne et dispersion $V = s slash f_m$ :

#let signe(b) = if calc.abs(b) < 0.0005 [0] else if b > 0 [−#pc(b)] else [+#pc(b)]
#insecable(tableau(colonnes: (auto, auto, 1fr, 1fr, 1fr, auto),
  entete: ([Carottes], [$k_n$], [$V$ = 8~% (béton régulier)], [$V$ = 12~%], [$V$ = 15~%], [Statut]),
  ..car.kn.filter(l => l.n <= 16).map(l => ([*#l.n*], [#n(l.k)], signe(l.baisse.at("8")), signe(l.baisse.at("12")), signe(l.baisse.at("15")), if l.norme [norme] else [hors norme])).flatten(),
))

#let ca = car.A
Lecture : 3 carottes au lieu de 8 coûtent de #pc(car.kn.at(0).baisse.at("8")) à #pc(car.kn.at(0).baisse.at("15")) de résistance ; à partir de 6, la perte devient faible ; au-delà de 10, on ne gagne presque plus rien. *Prélever 8 carottes, 10 si possible.*

*Conséquence sur le dallage du hall.* Trois carottes suffisent au DTU 13.3 pour reconnaître le sol et l'épaisseur ; elles ne suffisent pas pour $f_"ck"$. Avec la pénalité, les trois carottes du fil rouge donnent #u(ca.fck, "MPa", d: 1) au lieu des 25 MPa retenus ; la même série sur 8 carottes donnerait #u(ca.fck_8, "MPa", d: 1). La contrainte limite baisse de #pc(ca.baisse) et le taux de la presse dans l'angle d'arrêts lisses passe à #taux(ca.taux_m2). D'où les carottes C1 à C7 ajoutées sur le plan de la section suivante.

#attention[Cet abattement est une proposition de ce guide, *hors norme*. Il sert à décider s'il faut retourner carotter, pas à justifier un rapport d'expertise fondé sur 3 carottes. Il suppose une distribution normale des résistances.]

== Les autres investigations <ch-inv-autres>

#nature("reference")

#texte("ch-inv-autres")

#tableau(colonnes: (1.1fr, 1.5fr, 1.2fr),
  entete: ([Investigation], [Ce qu'elle donne], [Sert au calcul ?]),
  [Pénétromètre, dans le bâtiment ; pressiomètre, dehors], [couches du sol, modules], [*oui*, dallage : indispensable],
  [Nivellement, flèche en place], [flèche, pente, tassement], [indirectement : contrôle du calcul en service],
  [Scléromètre (médiane de 9 mesures) @cerema-b11], [dureté de surface, homogénéité], [avec des carottes seulement : étendre $f_"ck"$, choisir où carotter],
  [Ultrasons @cerema-b12], [homogénéité, fissures, vides], [idem],
  [Impact-écho @cerema-b14], [épaisseur par une seule face, délaminage], [oui pour l'épaisseur, si l'on ne peut pas percer],
  [Traction sur acier prélevé (NF EN ISO 15630-1)], [limite d'élasticité, allongement], [*oui*, si la nuance est inconnue],
  [Module du béton sur carotte (NF EN 12390-13 @nfen12390-13)], [$E_"cm"$ réel], [flèches et $D_"eq"$ du dallage],
  [Densité et épaisseur des chapes], [charges permanentes], [*oui* : $g$],
  [Carbonatation à la phénolphtaléine (NF EN 14630) @cerema-d11], [profondeur carbonatée, à comparer à l'enrobage], [non : durée de vie ; oui si les aciers ont perdu de la section],
  [Chlorures, potentiel de corrosion @cerema-d11], [risque et activité de la corrosion], [non],
  [Essai de chargement], [comportement réel sous charge connue], [dalle et poutres armées : en dernier recours, suivi par un ingénieur ; *poutrelles : à éviter*, rupture brutale (fiche #numero-de(<f-inconnue>))],
  [Gammagraphie @cerema-e21], [armatures jusqu'à 300 mm (iridium 192) ou 600 mm (cobalt 60)], [rarement : radioprotection, coût],
)

#texte("ch-inv-autres-2")
