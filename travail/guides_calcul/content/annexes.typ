#import "communs.typ": *
#let texte = lire-textes(read("../textes/annexes.md"))

#nouveau-chapitre()

= Annexes <p-annexes>

#vous-etes-ici(<p-annexes>)

#let T = D.tables

#let A = D.A
#let B = D.B
#let C = D.C

== Coefficient d'influence I(0, z) <an-c1>

#nature("reference")

Extrait du tableau C.1 du DTU 13.3 (édition 2005) @dtu133-2005, colonne $x = 0$ (à la verticale du centre de la zone chargée), $z$ étant la profondeur en unités de $D_"eq"$. Ce sont les valeurs utilisées par le programme, qui interpole linéairement entre deux lignes.

#let lignes = T.c1_z.zip(T.c1_i0)
#let moitie = calc.ceil(lignes.len() / 2)
#grid(columns: (1fr, 1fr), column-gutter: 1em,
  tableau(colonnes: (1fr, 1fr), entete: ([$z slash D_"eq"$], [$I(0, z)$]), ..lignes.slice(0, moitie).map(((z, i)) => ([#n(z, d: 1)], [#n(i, d: 4)])).flatten()),
  tableau(colonnes: (1fr, 1fr), entete: ([$z slash D_"eq"$], [$I(0, z)$]), ..lignes.slice(moitie).map(((z, i)) => ([#n(z, d: 1)], [#n(i, d: 4)])).flatten()),
)

== Moments autour d'une charge concentrée <an-moments>

#nature("reference")

Moments tangentiel $M_t$ et radial $M_r$ à la distance $x$ d'une charge concentrée $Q$, en partie courante, en multiples de $Q slash 8$ (DTU 13.3, C.4.1.4) ; un moment négatif tend la face supérieure.

#tableau(colonnes: (auto,) + (1fr,) * T.m_x.len(),
  entete: ([$x slash D_"eq"$],) + T.m_x.map(x => [#n(x, d: 1)]),
  [$M_t$], ..T.mt.map(v => [#n(v, d: 2)]),
  [$M_r$], ..T.mr.map(v => [#n(v, d: 2)]),
)

== Notations <an-notations>

#nature("reference")

#tableau(colonnes: (auto, 1fr),
  entete: ([Symbole], [Signification]),
  [$H$], [Épaisseur du dallage],
  [$E_b$, $E_"bv"$], [Module du béton ; module différé],
  [$E_s$, $E_(s,i)$], [Module du sol ; de la couche $i$],
  [$q_d$], [Résistance de pointe dynamique (pénétromètre)],
  [$alpha_i$], [Coefficient de calage $E_s slash q_d$ de la couche $i$],
  [$D_"eq"$, $K_(D_"eq")$], [Diamètre d'impact équivalent ; module de réaction conventionnel],
  [$L_"sa"$, $L_"sb"$], [Longueurs soulevées en angle et en bord],
  [$Q_s$, $Q_e$], [Charge annulant le soulèvement ; charge équivalente d'angle ou de bord],
  [$omega$], [Coefficient de transmission des charges par un joint conjugué],
  [$sigma_"lim"$], [Contrainte de traction par flexion admissible du béton du dallage],
  [$f_"ck"$, $f_"cd"$, $f_"yd"$], [Résistances du béton (caractéristique, de calcul) et de l'acier (de calcul)],
  [$b_"eff"$], [Largeur participante d'une poutre en té],
  [$b_m$, $b_"em"$, $b_"ev"$], [Largeurs de diffusion d'une charge concentrée],
  [$M_"Rd"$, $V_"Rd"$], [Moment et effort tranchant résistants de calcul],
  [$chi$], [Entraxe des poutrelles],
  [$M_"Rd,u"$, $M_"fi,c"$, $M_"fi,qp"$, $V_"wu"$, $V_"cu"$, $V_"pu"$], [Valeurs d'utilisation d'un DTA de poutrelles (fiche #numero-de(<f-valeurs>))],
)

== Corrigés des exercices <an-corriges>

#nature("reference")

#texte("an-corriges")

=== Dallage

#let ex = EX.dallage
+ $sigma_"lim" = 0,21 f_"c28"^(2 slash 3)$ = #u(ex.at(0).sigma_lim, "MPa", d: 2) ; $Q_"adm" = 4 slash 3 thin sigma_"lim" H^2$ = #u(ex.at(0).Q_centre, "kN", d: 1). Le sol n'intervient pas au centre d'un panneau.
+ À $d$ = #u(ex.at(1).donnees.d, "m", d: 3) du sommet de l'angle : arrêts lisses ($omega$ = 0), $sigma$ = #u(ex.at(1).sigma_lisse, "MPa", d: 2), taux #n(ex.at(1).taux_lisse, d: 2) ; joints sciés ($omega$ = 0,5), $sigma$ = #u(ex.at(1).sigma_scie, "MPa", d: 2), taux #n(ex.at(1).taux_scie, d: 2). Le même pied passe dans un angle de joints sciés et ne passe pas dans un angle d'arrêts lisses : relever la nature des joints est indispensable.
+ Avec $E_s$ = #u(ex.at(2).donnees.Es, "MPa", d: 2) pour le limon, l'itération converge en #ex.at(2).iterations pas vers $D_"eq"$ = #u(ex.at(2).Deq, "m", d: 2) ($K_(D_"eq")$ = #u(ex.at(2).KDeq, "kN/m³", d: 0)) ; $q_"adm"$ = #u(ex.at(2).q_adm, "kN/m²", d: 1) au lieu de #u(ex.at(2).q_adm_fr, "kN/m²", d: 1). Un calage faux d'un facteur 2 change la charge admissible de #n((1 - ex.at(2).q_adm / ex.at(2).q_adm_fr) * 100, d: 0)~%.
+ Le taux passe de #n(ET.A.cas.angles.at("1 angle").seul) à #n(ET.A.cas.angles.at("1 angle").hall) avec le stockage. Consigne : #u(ET.A.cas.q_max.at("1 angle"), "kN/m²", d: 1) au plus autour de la presse. Travaux : goujonner l'arrêt, ce qui rend l'angle entièrement conjugué ($omega$ = 0,5) et ramène le taux à #n(ET.A.cas.angles.at("3 angles").hall).

=== Dalle sur poutres

#let ex = EX.dalle
+ En 30 secondes : $A_s f_"yd" times 0,9 d$ = #u(ex.at(0).MRd_approche, "kN·m", d: 1). Exactement : $x$ = #u(ex.at(0).x * 1000, "mm", d: 0), $z$ = #u(ex.at(0).z, "m", d: 3), $M_"Rd"$ = #u(ex.at(0).MRd, "kN·m", d: 1).
+ $M_"Rd"$ de la poutre inchangé (#u(ex.at(1).MRd, "kN·m", d: 0), largeur participante gardée, ce qui est une simplification : elle dépend de la portée) ; $g$ = #u(ex.at(1).g_poutre, "kN/m", d: 2) ; $q_"adm" = (8 M_"Rd" slash L^2 - 1,35 g) slash (1,5 e)$ = #u(ex.at(1).q_adm, "kN/m²", d: 2), contre #u(ex.at(1).q_adm_fr, "kN/m²", d: 2) : le moment varie comme le carré de la portée.
+ $b_m$ passe de #u(ex.at(2).fil_rouge.bm, "m", d: 2) à #u(ex.at(2).exercice.bm, "m", d: 2) et la largeur retenue $b_"em"$ de #u(ex.at(2).fil_rouge.bem, "m", d: 3) à #u(ex.at(2).exercice.bem, "m", d: 3), mais $M_G$ passe de #u(ex.at(2).fil_rouge.MG, "kN·m/m", d: 2) à #u(ex.at(2).exercice.MG, "kN·m/m", d: 2) (chape supplémentaire comptée à 25 kN/m³) : $Q_"adm"$ = #u(ex.at(2).exercice.Q_adm, "kN", d: 1) au lieu de #u(ex.at(2).fil_rouge.Q_adm, "kN", d: 1). On ne gagne que #n((ex.at(2).exercice.Q_adm / ex.at(2).fil_rouge.Q_adm - 1) * 100, d: 0) % : le poids de la chape mange presque tout le gain de diffusion.

+ Non. Le dallage admet #u(MZ.etai.Q_centre, "kN", d: 0) au centre d'un panneau ; les deux étais ensemble donnent un taux de #n(MZ.etai.taux_dallage), sans aucun stockage au rez-de-chaussée. Que l'un disparaisse, et l'autre porte le dallage à #n(MZ.etai.taux_dallage_acc) : la robustesse cherchée avec deux étais est perdue. Près d'un joint, ce serait pire. Il faut des massifs.
#let r40 = MZ.fenetre.find(r => r.R0 == 40)
+ Charges permanentes seules, au droit d'un étai : $g_p x_1 (L_p - x_1) slash 2$ = #u(MZ.fenetre.at(0).Mvide, "kN·m", d: 0). Les vérins en retirent $1,2 times 40 times x_1$ = #u(MZ.fenetre.at(0).Mvide - r40.Mvide, "kN·m", d: 0). Il reste #u(r40.Mvide, "kN·m", d: 0) : le signe a changé, le dessus de la poutre est tendu. Il faut redescendre l'effort sous #u(MZ.etai.R0_max, "kN", d: 0) par étai.

=== Plancher à poutrelles

#let ex = EX.poutrelles
+ Flexion #u(ex.at(0).q_M, "kN/m²", d: 2), effort tranchant #u(ex.at(0).q_V, "kN/m²", d: 2), service #u(ex.at(0).q_els, "kN/m²", d: 2), longue durée #u(ex.at(0).q_qp, "kN/m²", d: 2) même pour du stockage ($psi_2$ = #n(ex.at(0).psi2, d: 1)) : $q_"adm"$ = #u(ex.at(0).q_adm, "kN/m²", d: 2), fixé ici par l'effort tranchant.
+ $M_G$ = #u(ex.at(1).MG, "kN·m", d: 2) ; ELU : #u(ex.at(1).Q_elu, "kN", d: 2) ; service : #u(ex.at(1).Q_els, "kN", d: 2) ; longue durée : #u(ex.at(1).Q_qp, "kN", d: 2) : $Q_"adm"$ = #u(ex.at(1).Q_adm, "kN", d: 2) si la charge reste en place.
+ Il faut #ex.at(2).n_min nervures (taux #n(ex.at(2).detail.taux, d: 2)), soit #u(ex.at(2).largeur, "m", d: 2) de plancher sous le répartiteur ; la traction de longue durée commande, la machine étant comptée entière.
+ Non. Le plancher n'admet que #u(D.C.q_adm, "kN/m²", d: 2). Sa longue tenue prouve qu'il porte l'usage _passé_, réellement appliqué, qui n'a sans doute jamais atteint 2,5 kN/m² partout ; elle ne dit rien d'une charge de 40~% supérieure, permanente et concentrée le long des armoires.

== Points à vérifier <an-verifier>

#nature("reference")

#tableau(colonnes: (1fr, 0.55fr, 2.2fr),
  entete: ([Point], [État], [Ce qui a été vérifié, ce qui manque]),
  [DTU 13.3, toutes formules], [vérifié en partie], [Texte de décembre 2021 @dtu133-2021 lu en ligne, sur une copie non officielle : 5.6, 6 et annexe C. Même méthode et mêmes articles qu'en 2005, même contrainte limite (6.2.5), mêmes coefficients de transmission. Les formules y sont des images non affichées : elles restent celles de 2005. À contrôler sur un exemplaire AFNOR],
  [DTU 13.3, $delta_i$ (C.4.2.3)], [vérifié en partie], [Le comparateur est perdu dans le texte de 2005 : « si 1,64 $(d_i slash D_"eq")^(1 slash 2)$ [?] 1, prendre $delta_i$ = 1 » ; dans la copie de 2021 consultée, la formule est une image absente. Le classeur n° 107 d'Henry Thonier @egf-thonier prend la même valeur que ce guide, et zéro au-delà],
  [DTU 13.3, 5.6.6 : joints], [vérifié], [Édition de 2021 : 5 m ± 10~% aux intempéries, 6 m ± 10~% sous abri. Le guide garde 5 et 6 m, sans la tolérance],
  [$E_"bv"$ selon l'Eurocode 2], [vérifié en partie], [$E_"cm"$ (tableau 3.1) contrôlé sur l'exemple du guide Sétra ; $E_"c,eff"$ (7.4.3(5)) et $phi$ (annexe B, forme de base) lus dans le même guide @setra-ec2 ; RH = 50~% et $t_0$ = 28 jours sont des hypothèses du guide],
  [Retrait $epsilon_"cs"$ (3.1.4, annexe B.2)], [vérifié en partie], [Formules citées de mémoire (ciment de classe N), retrouvées sur cinq valeurs du tableau 3.2 à 2~% près ; courbure (expression 7.21) contrôlée par équilibre de tranches de béton],
  [Articles de l'Eurocode 2 cités], [vérifié en partie], [3.1.7(3), 5.3.2.1, 5.3.2.2, 6.2.2 (expressions 6.2a et 6.2b), 6.2.3, 6.4, 6.4.4(1) et EC0 expression 6.10 retrouvés dans le guide Sétra @setra-ec2 ; expression 5.8, contour à $2 d$ et hauteur utile moyenne (6.4.2, expression 6.32) lus dans l'EN 1992-1-1:2004 en anglais. Annexes nationales et amendements à relire],
  [$v_"min"$], [vérifié], [Annexe nationale : $0,053 slash gamma_c k^(3 slash 2) f_"ck"^(1 slash 2)$ pour les poutres et dalles sans redistribution transversale @setra-ec2[p. 76] ; amendements de l'annexe nationale postérieurs à 2008 non consultés],
  [Largeur de diffusion d'une charge concentrée], [vérifié en partie], [Expressions 9.1 à 9.4 lues dans l'EN 1994-1-1:2004 en anglais. Vérification des aciers transversaux ajoutée (9.4.3 (6), méthode du SCI @sci-ad450 @sci-ad477). Reste une analogie : l'article vise les dalles mixtes, pas les dalles pleines],
  [$V_"cu"$ des DTA de poutrelles], [déduit], [Limite du béton coulé en œuvre, par élimination (DTA KP1, 2.3.5.2)],
  [$M_"fi,qp"$ des DTA de poutrelles], [vérifié en partie], [Définition lue dans le DTA KP1 (p. 13), valeurs p. 24. $psi_2$ : EN 1990, tableau A1.1. Compter une machine entière est un choix de ce guide ; NF P19-205 non consultée],
  [Analyses du sol], [vérifié en partie], [Seuils du bleu et choix des essais lus dans le rapport ARGIC du BRGM @brgm-argic ; sulfates lus chez Cimbéton @cimbeton-2024. Échantillon remanié pour l'identification, intact pour les essais mécaniques : lu sur le site d'une entreprise de sondage @solforage-oedo. Normes d'essai non lues],
  [Pressiomètre], [vérifié en partie], [NF EN ISO 22476-4 (2021) @nfeniso22476-4 : articles 1 à 4 lus dans l'extrait public @iso22476-4-extrait ; étalonnage, paliers et dépouillement lus dans un mémoire qui cite la norme française précédente @tlemcen-pressiometre],
  [Eurocodes 0, 1 et 3 : articles de la mezzanine], [vérifié en partie], [Lus en anglais : EN 1990, tableau A1.1 (catégorie E) ; EN 1991-1-1, tableau 6.4 (7,5 kN/m² ; 7 kN) ; EN 1992-1-1, 7.2, 7.3.4, 7.4.1 et 7.4.3 ; EN 1993-1-1, 6.3.1.2. Choix de la courbe c (tableau 6.2) cité de mémoire. Annexes nationales non consultées],
  [Poteaux de la mezzanine], [vérifié en partie], [EN 1992-1-1 lue en anglais : 5.2 (9), 5.8.3.1, 6.1 (4), 9.2.1.2 (1), 9.5.2. Annexe nationale non consultée. Aciers, hauteur et semelles : fictifs],
  [Murs du plancher à poutrelles], [vérifié en partie], [EN 1996-1-1 lue en anglais @ec6 : 3.6.1.2, 5.5.1, 6.1.2, 6.1.3, annexe G. Annexe nationale non consultée. Blocs, semelle et charges de toiture : fictifs],
  [Flèche des poutrelles], [vérifié en partie], [Limites lues dans le DTA @kp1-dta ; NF P19-205, 8.5.3.3 (calcul de la flèche active) non consultée : calcul simplifié du guide],
  [Portance du sol], [vérifié en partie], [Méthode pressiométrique de la NF P94-261 lue dans le guide du Cerema @cerema-fondations ; norme elle-même non consultée. Pression limite : fictive],
  [Pénétromètre DPL], [vérifié en partie], [Projet prEN ISO 22476-2 de 2002 @pren22476-2 ; norme publiée non consultée],
  [Tassement différentiel de 1/500], [à vérifier], [NF EN 1997-1, annexe H, cité de mémoire],
  [Chariots élévateurs], [vérifié], [EN 1991-1-1:2002, 6.3.2.3, tableaux 6.5 et 6.6, lus en anglais ; DTU 13.3, 6.2.1 et 6.2.2, lus dans l'édition de 2005. Annexe nationale non consultée],
  [Ancrage des barres], [vérifié en partie], [EN 1992-1-1:2004, 8.4.2 à 8.4.4, 9.2.1.3 et 9.2.1.4, lus en anglais ; $eta_1 = eta_2 = 1$ et la crosse à 0,7 sont cités de mémoire. Annexe nationale non consultée],
  [Bâtiments existants], [à vérifier], [EN 1990-2:2026 et CEN/TS 17440 : existence et dates lues dans deux catalogues @en1990-2 @xp-17440, textes non lus ; statut en France à confirmer. Annexe nationale d'octobre 2023 : article 6.3 (2) lu dans le guide du Codifab @codifab-diagnostic[p. 20]],
  [Planchers en bois], [vérifié en partie], [EN 1995-1-1 lue en anglais @ec5 : 2.2.3, 2.4.1, 3.2, 6.1.5 à 6.1.7, 7.2. Annexe nationale non consultée. Classes de l'EN 338 lues dans des documents qui la citent],
  [Autres articles des Eurocodes 1 et 3], [à vérifier], [Cités de mémoire],
  [Calage $E_s = alpha q_d$], [méthode], [Méthode de travail, non normalisée ; un seul point de calage par couche dans le fil rouge. Relation linéaire, avec un $alpha$ par sol, retrouvée en fosse d'essai sur un sable et un limon @aluz-panda ; une seule étude],
  [NF EN 13791/CN (carottes)], [vérifié en partie], [Lue à travers la fiche D1-7 @cerema-d17 ; ni la norme ni la NF EN 12504-1 (prélèvement) n'ont été consultées],
  [Abattement sous 8 carottes], [proposition], [Hors norme : formule du fractile à 5~%, qui redonne les $k_n$ de la norme (fiche #numero-de(<f-carottes-penalite>))],
  [Précisions de Birdsview], [annoncées], [Chiffres du fabricant @birdsview, avec le radar GP8800 ; aucune validation indépendante trouvée],
  [Panneaux de treillis], [vérifié], [Fiche ADETS n° 23 @adets-fiche23 ; chaque section recalculée ($pi D^2 slash 4 E$). Gammes d'avant 2005 non trouvées],
  [NF EN 12390-13], [vérifié], [Module sécant d'élasticité en compression, éprouvettes moulées ou prélevées ; édition de 2021 @nfen12390-13],
  [Aire de cisaillement, annexe D de l'EC0], [vérifié], [NF EN 1993-1-1, 6.2.6(3) et NF EN 1990, 5.2 et annexe D (informative) lus dans les versions anglaises],
  [DTU 13.3, C.5.2 (goujons)], [vérifié], [Édition de 2021 : déviation de 5~% au plus, diamètre d'au moins $0,1 H$ et d'au plus 18 mm, 3 par mètre, 500 mm de long ; joints ouverts de 12 mm au plus],
  [Dallage, pied au centre et en bord], [expliqué], [Au centre, les éléments finis donnent environ le double de la contrainte du DTU ; en bord, ils dépassent aussi le guide. Écarts expliqués (section #numero-de(<ch-log-comparaison>)) ; à faire relire par un ingénieur. Formule de Westergaard citée de mémoire],
  [Coût de réalisation], [sans source], [Aucune source de prix réunie : comparaison qualitative seulement],
)

== Le site CalcDiag et ce guide <an-site>

#nature("reference")

#texte("an-site")

#let regles-site = yaml("../donnees/regles_site.yml")
#let correspondance = yaml("../donnees/correspondance.yml").regles   // contrôlée par travail/outils/correspondance.py
#let du-site = GUIDES.values().map(g => g.parties.map(p => p.at(0))).flatten().filter(p => p.starts-with("s-")).map(p => p.slice(2))
#let ici(r) = { let g = correspondance.at(r.id).guide; let p = r.at("lignes", default: (:)).keys().filter(k => k in du-site); if g.len() == 0 and p.len() == 0 [—] else if g.len() == 0 { p.map(k => numero-de(label("s-" + k))).join([, ]) } else { g.map(e => if e.starts-with("eq-") { formule-de(label(e)) } else { numero-de(label(e)) }).join([, ]) } }

#tableau(colonnes: (1fr, 1.4fr, 0.6fr, 0.8fr),
  entete: ([Règle], [Texte et article ; remarque], [Lecture], [Dans les guides]),
  ..regles-site.regles.map(r => ([#r.nom], [#r.texte#if "note" in r [. _#r.note.trim(".", at: end)._]#if "ecart" in r [. *Écart :* #r.ecart]], [#regles-site.etats.at(r.etat)], ici(r))).flatten())

== Relire ce guide <an-relire>

=== Protocole de test par un lecteur

#texte("an-verifier")

== Bibliographie <an-biblio>

#bibliography("../references.yml", title: none, style: "../francais-numerique.csl", full: true)

#pagebreak(weak: true)

== Colophon et suivi des versions <an-colophon>

#colophon[
  *Ce document a été édité par Claude, l'intelligence artificielle d'Anthropic, supervisé et corrigé par #auteurs.*

  Modèles : Claude Opus 5.5 pour l'indice A0, Claude Opus 5.6 à partir de l'indice A1, dans Claude Code. Versions des outils relevées sur le poste le 22 décembre 2026.

  #tableau(colonnes: (0.42fr, 1fr), entete: ([Livrable], [Outils]),
    [Guide (PDF)], [*Typst* 0.15.1 (composition), avec les paquets equate 0.3.4 (numéros des formules) et fletcher 0.6.0 (schémas) ; *ImageMagick* 7.1.2 (compression des images) ; *Ghostscript* 10.08 (compression du PDF) ; *pikepdf* 10.18.4 (métadonnées, affichage, protection)],
    [Calculs], [*Python* 3.13.17 : programmes écrits pour ce guide, résultats en JSON lus par Typst. Tous les scripts sont dans `travail/outils/`],
    [Croquis et plans (SVG et DXF)], [*ezdxf* 1.4.5, commandé par les scripts `croquis.py`, `croquis_investigations.py` et `croquis_atelier.py` : dessins de Claude],
    [Courbes et cartes (SVG)], [*matplotlib* 3.11.2],
    [Maquette 3D (3DM et STEP)], [*Rhino* 9, commandé directement par le script `atelier_3d.py` : maquette dessinée par Claude, sans intervention à la souris],
    [Chapitres tirés du site et perspectives des ouvrages], [*Node.js* : le script `chapitres_site.mjs` reprend les textes et le moteur du site ; *Rhino* 9 : `ouvrages_3d.py`],
    [Vérification des calculs initiaux (démarche du guide et classeur Excel)], [*Pynite* 3.3.0 et *CalculiX* 2.23, éléments finis : dallage, dalle, poutre, étais, poutrelles et profilés (partie #numero-de(<p-logiciels>)), scripts `validation_pynite.py`, `cartes_dallage.py`, `comparaison_logiciels.py` et `comparaison_planchers.py`. *Classeurs d'Henry Thonier* (EGF) : formules des n° 107 et 153 lues et recopiées, macros non lancées. *RDM 7.04* (IUT du Mans) : au besoin, non installé],
    [Classeurs Excel (calcul et relevés)], [*openpyxl* 3.1.5 (écriture) ; *LibreOffice* 26.8.3 (recalcul et contrôle)],
    [Carte des joints (HTML)], [Python],
    [Bibliographie], [Hayagriva, intégré à Typst ; style CSL en français],
    [Contrôle des pages], [*PyMuPDF* 2.3 (rendu en images, recherche des renvois perdus)],
    [Enchaînement], [*just* 1.59.0 et PowerShell 7],
  )

  Polices : Satoshi, Atkinson Hyperlegible, Victor Mono et Lete Sans Math ; ISOCPEUR dans les croquis.
]

=== Suivi des versions

#tableau(colonnes: (auto, auto, 1fr), entete: ([Indices], [Date], [Contenu]),
  [A0], [21 décembre 2026], [Création : comparaison des trois planchers, calculs du fil rouge, annexes, exercices, classeur Excel, chaîne de publication],
  [A1 à A3], [22 décembre 2026], [*Investigations* : armatures, aciers, carottes ; maquette 3D, plans et relevés codés ; fiches du matériel],
  [A4 à A7], [22 décembre 2026], [*Calculs en trois états* (présent, projeté, renforcé) : mezzanine, puis poutrelles et dallage ; flèches ; descente de charge jusqu'au sol ; deux étais au lieu d'un],
  [A8], [22 décembre 2026], [*Sol* : portance sous semelles, massifs, murs et dallage ; étais, poteaux et murs au classeur ; pénétromètres DPL et DCP, pressiomètre],
  [A9 à A11], [22 décembre 2026], [*Terrain* : sondage pressiométrique et DICT ; carottage et analyses du sol en cas de fissures ; carotteuse à ventouse, mortier R4 à retrait compensé],
  [A12], [22 décembre 2026], [Colophon et suivi des versions],
  [A13], [22 décembre 2026], [*Logiciels de calcul* : une fiche par logiciel ; dallage et poutre en béton armé recalculés, écarts expliqués ; cartes des charges admissibles avec coupes],
  [A14], [22 décembre 2026], [*Quatre calculs comparés* (guide, classeur, Pynite, CalculiX) pour les trois planchers ; classeur refait et renommé `Verification_planchers.xlsx`, utilisable pour un autre bâtiment ; profilés d'ArcelorMittal ; captures et figures des logiciels, dates des versions ; ELS ou ELU selon l'ouvrage ; conditions du té ; essai de chargement écarté pour les poutrelles],
  [B0], [22 décembre 2026], [*Deux guides* reliés, Terrain et Référence, avec un croquis de situation à chaque partie ; *fourchettes* et verdict à trois issues ; *une seule saisie*, du relevé au classeur et à la note de deux pages ; feuille Carottes au classeur],
  [B1], [22 décembre 2026], [*Relecture critique* : presse le long d'un arrêt lisse corrigée (un pied seul est le plus sévère), réserve sur le pied au centre ; ajouts : Eurocodes, domaine d'emploi, chariots, pieds inégaux, remblais et vides, ancrage des barres ; feuille Complements au classeur],
  [B2], [24 décembre 2026], [*Pieds écartés* : dalle sur poutres vérifiée pied par pied quand les zones qui portent ne se rejoignent pas (tranchant sous la presse : 0,50 au lieu de 0,46, verdict inchangé) ; charge près d'une poutre (6.2.2 (6)) ; pages de calcul interactives],
  [B3], [24 décembre 2026], [*Poutrelles, traction de longue durée* ($M_"fi,qp"$ du DTA) ajoutée aux calculs, au classeur, à la note et aux exercices : charge isolée admissible #u(D.C.Q_adm, "kN", d: 1) au lieu de #n(D.C.Q_adm_poutrelle, d: 1) ; répartiteur de #D.C.renfort.n_min nervures au lieu de 18 ; verdicts inchangés],
  [B4], [27 décembre 2026], [*Revue du site de calcul* : contrainte de l'acier limitée par l'écrasement du béton dans les sections très armées (chiffres du fil rouge inchangés) ; « passe, sauf si tout est défavorable » quand seul le cas extrême dépasse la limite ; mur sous les profilés : pas d'étalement compté sous la mi-hauteur, sol sous le mur plus chargé (taux de #n(json("../donnees/portance.json").murs.renforce.retenu.taux) au lieu de 1,11, déjà dépassé)],
  [B5], [27 décembre 2026], [*Mise à jour sur le site CalcDiag* : essieu de chariot dans le sens des poutrelles (deux roues sur la même) ; charge ponctuelle $Q_k$ et poids favorable compté à 1,0 ; renfort par deux U ; table des règles du site, reprise de son propre fichier],
  [B6], [28 décembre 2026], [*Retrait du béton* compté dans les flèches de la dalle et des poutres, au classeur aussi : flèche présente de la poutre de #n(MZ.poutre.present.els.w, d: 0) mm au lieu de 17 ; flèche de la dalle sous la presse : « ne passe pas » au lieu de « refusé, à moins de mieux mesurer », autres verdicts inchangés ; vues 3D refaites avec Rhino ; retrait à venir compté dans la flèche ajoutée des poutrelles ; nouvelle partie *Les planchers en bois* ; la table des règles du site renvoie aux sections de ce guide, et un programme arrête la publication quand le site et les guides se contredisent],
  [C0], [30 décembre 2026], [*Six guides par famille* au lieu de deux : investigations, sol et fondations, béton armé, maçonnerie, bois, métal ; seize chapitres nouveaux tirés du site, dont le mur de soutènement ; couvertures et perspectives des ouvrages],
)
