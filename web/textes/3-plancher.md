---
onglet: "Plancher dalle pleine"
titre: "Plancher : dalle pleine sur poutres"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; Eurocode 4 (EN 1994-1-1, 9.4.3), par analogie, pour les charges concentrées"
chapeau: "Une dalle qui franchit le vide, portée sur deux ou quatre côtés (posée sur le sol, c'est un dallage). La page vérifie la dalle et la poutre en même temps."
groupes: { geometrie: "Géométrie", aciers: "Aciers relevés", materiaux: "Matériaux", appuis: "Aciers du haut, sur les appuis", etat: "État relevé", charge: "Charge à étudier" }
modes: { repartie: "Répartie", machine: "Machine à 4 pieds", pied: "Un pied", ilot: "Îlot de sacs" }
unites: { repartie: "kN/m²", machine: "kN par pied", pied: "kN", ilot: "kN/m²" }
parties: { dalle: "Dalle", poutre: "Poutre" }
champs:
  e: "Entraxe des poutres"
  Lp: "Portée des poutres"
  h: "Épaisseur de la dalle"
  chape: "Chape"
  bw: "Largeur de poutre"
  hp: "Hauteur totale"
  grev: "Poids du revêtement et de la chape"
  o1: "Porteurs : Ø"
  e1: "Porteurs : espacement"
  d: "Porteurs : hauteur d"
  anc: "Porteurs allant jusqu'aux poutres"
  o2: "Répartition : Ø"
  e2: "Répartition : espacement"
  dr: "Répartition : hauteur d"
  np: "Poutre : barres"
  op: "Poutre : Ø"
  dp: "Poutre : hauteur d"
  oc: "Cadres : Ø, 2 brins"
  ec: "Cadres : espacement"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  o3: "Dalle, chapeaux : Ø"
  e3: "Dalle, chapeaux : espacement"
  d3: "Dalle, chapeaux : hauteur d"
  nh: "Poutre, barres du haut"
  oh: "Poutre, barres du haut : Ø"
  dh: "Poutre, barres du haut : hauteur d"
  r1: "Porteurs rouillés : Ø restant"
  rp: "Poutre rouillée : Ø restant"
  rc: "Cadres rouillés : Ø restant"
  wf: "Fissure la plus ouverte"
  fm: "Flèche mesurée"
  q: "Charge répartie"
  q_autour: "Stockage autour"
  Q: "Charge par pied"
  plat: "Côté de la platine"
  a: "Pieds, sens de la dalle"
  c: "Pieds, sens des poutres"
  qs: "Charge de l'îlot"
  lx: "Îlot, sens de la dalle"
  ly: "Îlot, sens des poutres"
  x: "Centre de la charge, depuis la poutre"
  y: "Centre de la charge, le long des poutres"
  psi2: "Part de longue durée ψ₂"
aides:
  appuis: "Chapeaux de dalle inconnus ou absents : Ø 0. d : du dessous du béton au centre des barres du haut."
  etat: "Ø restant : mesurer la barre la plus rongée, au pied à coulisse, après brossage. Saisir 0 si elle est saine."
  aciers: "Liste : panneaux de treillis de l'ADETS, grands fils dans le sens porteur ; si le panneau est posé en travers, échanger les deux sens. d : du dessus du béton au centre de l'acier. Relevé au Ferroscan ou au radar, vérifié par un sondage ({renvoi:t-db-mesurer})."
vues:
  plan:
    titre: "Vue en plan"
    glisser: "Faites glisser la charge pour essayer un autre emplacement."
    partout: "La charge couvre tout le plancher."
  coupe:
    titre: "Coupe A-A, en travers des poutres"
    texte: "Hauteurs dessinées deux fois plus grandes que les longueurs. Cotes en cm. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche à cet endroit."
  bande:
    titre: "Coupe de la dalle, 1 m au milieu de la portée"
    texte: "Coupe parallèle aux poutres, à l'échelle. Cotes en cm."
    porteurs: "porteurs Ø {o} tous les {e} cm : {a} cm²/m pour {r} requis"
    repartition: "répartition Ø {o} tous les {e} cm : {a} cm²/m pour {r} requis"
    comprime: "béton comprimé, 0,8 x = {x} cm"
    neutre: "axe neutre, x = {x} cm"
    enrobage: "enrobage des porteurs : {c} mm, déduit de h et de d"
  grandeurs:
    titre: "Efforts et grandeurs de calcul"
    texte: "Efforts pondérés (ELU), à l'endroit le plus chargé."
    dalle: "Dalle, par mètre"
    poutre: "Poutre"
    pu: "Charge répartie pondérée"
    Mx: "Moment dans le sens des porteurs"
    My: "Moment dans l'autre sens"
    MEd: "Moment maximal"
    Mt: "Moment dans l'autre sens"
    VEd: "Effort tranchant maximal"
    d: "Hauteur utile"
    z: "Bras de levier"
    x: "Hauteur de l'axe neutre"
    pas1: "Espacement des porteurs"
    pas2: "Espacement de la répartition"
    gp: "Poids porté par la poutre"
    beff: "Largeur de dalle associée"
  armatures:
    titre: "Armatures nécessaires dans la dalle, barres et treillis du commerce"
    texte: "Pour la charge étudiée, avec la même épaisseur et la même nuance d'acier. À comparer aux aciers relevés."
    porteurs: "Porteurs"
    repartition: "Répartition"
    section: "A<sub>s</sub>"
    flexion: "Nécessaire en flexion"
    sans: "pas de moment dans ce sens"
    minimum: "Minimum de l'Eurocode 2"
    vingt: "20 % des porteurs (9.3.1.1)"
    releve: "Relevé"
    choix: "Barres qui conviennent"
    proche: "au plus proche"
    ecart: "Écart"
    pas: "HA {o} tous les {s} cm"
    treillis: "Treillis ADETS qui conviennent"
    sans_treillis: "Aucun panneau de la liste ADETS ne suffit en une seule nappe."
    impossible: "Dalle trop mince pour cette charge : aucune quantité d'acier tendu ne suffit."
    hypotheses: "Même enrobage que le relevé ; grands fils du treillis dans le sens porteur. Écart compté par rapport à la section nécessaire. L'effort tranchant, le poinçonnement et la flèche se vérifient à part. Pour la poutre, voir l'onglet Poutre, section en té."
    angles: "Les moments sont ceux du milieu de la dalle ; les angles demandent leurs propres aciers, en haut et en bas (9.3.1.3)."
  elev:
    titre: "Élévation de la poutre la plus chargée"
    texte: "Charges non pondérées, hors poids du plancher. Nombre de cadres : d'après l'espacement saisi, supposé constant. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche à cet endroit."
  efforts:
    titre: "Ce que subissent la dalle et la poutre"
    texte: "Moments et tranchants pondérés (ELU) ; déformées de longue durée."
    dalle: "Dalle, bande de 1 m (portée {L} m)"
    poutre: "Poutre la plus chargée (portée {L} m)"
legende:
  poutre: "poutre"
  survol: "Survolez un lit dans la légende pour le repérer sur le plan et sur la coupe de la dalle."
  porteurs: "aciers porteurs Ø {o} tous les {e} cm"
  repartition: "répartition Ø {o} tous les {e} cm"
  bande: "bande de dalle qui porte : {b} m"
  chapeaux: "chapeaux Ø {o} tous les {e} cm, sur {l} m au moins{ly}"
  chapeaux_non: "zone où chercher des chapeaux : {l} m depuis l'appui{ly}"
  chapeaux_y: ", {l} m sur les petits côtés"
resume:
  elancement: "Dalle, portée / épaisseur"
  requis1: "Porteurs nécessaires"
  releve1: "Porteurs relevés"
  requis2: "Répartition nécessaire"
  releve2: "Répartition relevée"
  moment: "Dalle, MEd / MRd"
  poutre: "Poutre, MEd / MRd"
# Après la barre | : l'article ou la limite, affiché entre parenthèses
verifs:
  dM: "Flexion | 6.1"
  dT: "Aciers de répartition | EN 1994-1-1, 9.4.3 (6)"
  dV: "Effort tranchant | 6.2.2"
  dP: "Poinçonnement | 6.4"
  dF: "Flèche totale | 7.4.1 (4), L/250"
  dA: "Flèche ajoutée | 7.4.1 (5), L/500"
  pM: "Flexion | 6.1"
  pV: "Effort tranchant | 6.2.3"
  pF: "Flèche totale | 7.4.1 (4), L/250"
  pA: "Flèche ajoutée | 7.4.1 (5), L/500"
alertes:
  chapeaux: "Aciers du haut comptés : les appuis reprennent une partie du moment, au plus la moitié. À vérifier sur place : ces barres dépassent dans la travée voisine, et vont assez loin (environ un quart de portée). La flèche reste calculée sans cette aide."
  chapeaux_trop: "Aciers du haut non comptés : trop d'acier sur l'appui pour que le moment se répartisse sans rupture brutale (5.6.2)."
  chapeaux_quatre: "Dalle portée sur quatre côtés : ses chapeaux ne sont pas comptés, c'est prudent."
  quatre_cotes: "Sur quatre côtés : les deux appuis d'extrémité (poutre ou mur) ne sont pas vérifiés, et leurs aciers d'angle non plus. La poutre est comptée comme si la dalle portait sur deux côtés : c'est prudent."
  allongee: "Panneau plus de 2,5 fois plus long que large : les petits côtés n'aident presque pas."
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  d_dalle: "La hauteur utile d d'un acier de dalle doit être inférieure à l'épaisseur de la dalle."
  h_poutre: "La hauteur de la poutre comprend la dalle : elle doit dépasser l'épaisseur de la dalle et la hauteur utile d."
  bw: "La poutre est plus large que l'entraxe."
  trop_longue: "La charge est plus longue que la poutre."
  trop_large: "La charge est plus large que l'entraxe des poutres : cas non traité."
  ramenee: "La position saisie sort du plancher : la charge est ramenée au bord."
  trop_acier: "Trop d'acier pour ce béton : il s'écraserait, sans prévenir, avant que l'acier n'atteigne sa limite. Le moment résistant en tient compte : l'acier n'y travaille qu'à {s} MPa."
  dalle_peu_armee: "Dalle peu armée : {a} cm²/m, sous le minimum de l'Eurocode 2 ({m}, article 9.2.1.1). La rupture peut suivre de près la première fissure."
  poutre_peu_armee: "Poutre peu armée : {a} cm², sous le minimum de l'Eurocode 2 ({m}, article 9.2.1.1)."
  peu_cadres: "Trop peu de cadres dans la poutre : {a} % de la section de béton, pour {m} % au moins (article 9.2.2)."
  cadres_espaces: "Cadres trop espacés : {a} cm, pour {m} cm au plus (article 9.2.2)."
  ancrage: "Tranchant de la poutre : verdict valable seulement si les barres du bas sont bien ancrées sur les poteaux. Comptez-les près de l'appui ({renvoi:f-db-ancrage})."
  porteurs_espaces: "Porteurs trop espacés sous une charge concentrée : {a} cm, pour {m} cm au plus (article 9.3.1.1)."
  porteurs_ecartes: "Porteurs trop espacés : {a} cm, pour {m} cm au plus (article 9.3.1.1)."
  barre_douteuse: "Barres dites à reliefs, mais acier de moins de 300 MPa : c'est plutôt la nuance des barres lisses. Vérifiez sur place."
  pieds_ecartes: "Pieds écartés : la dalle est vérifiée pied par pied là où leurs zones d'appui ne se rejoignent pas."
listes:
  cotes: { titre: "Appuis de la dalle", v_2: "Dalle portée sur 2 côtés (les poutres)", v_4: "Dalle portée sur 4 côtés" }
  cont: { titre: "Continuité au-dessus des appuis", v_0: "Non comptée", v_1: "Aciers du haut sur un appui", v_2: "Aciers du haut sur les deux appuis" }
calcul_note: "Méthode : {renvoi:ch-db-methode}. Charge concentrée : {renvoi:f-db-conc}. Flèches : {renvoi:f-db-els}. Coefficients 1,35 et 1,5 : Eurocode 0. Entre parenthèses, l'article de l'Eurocode 2."
calcul:
  charges_permanentes_et_portees: "1. Charges permanentes et portées"
  poids_de_la_dalle: "Poids de la dalle"
  poids_porte_par_la_poutre: "Poids porté par la poutre"
  portee_de_calcul_de_la: "Portée de calcul de la dalle (5.3.2.2)"
  ce_que_la_dalle_peut: "2. Ce que la dalle peut reprendre"
  resistances_de_calcul: "Résistances de calcul"
  section_d_acier_relevee: "Section d'acier relevée"
  sigma: "Contrainte de l'acier"
  moment_resistant: "Moment résistant (6.1)"
  tranchant_resistant: "Tranchant résistant (6.2.2)"
  ce_que_la_charge_demande: "3. Ce que la charge demande à la dalle"
  charge_repartie_a_l_elu: "Charge répartie à l'ELU"
  chapeaux: "Moment repris par les appuis"
  flexion: "Flexion"
  aciers_de_repartition: "Aciers de répartition"
  tranchant: "Tranchant"
  poinconnement: "Poinçonnement (6.4)"
  plaque: "Point le plus chargé"
  plaque_m: "Moments à cet endroit"
  plaque_choix: "Calcul retenu"
  plaque_oui: "plaque sur quatre côtés"
  plaque_non: "bande entre les deux poutres, moins pénalisante ici"
  petit_cote: "contre un petit côté"
  la_poutre: "4. La poutre"
  largeur_de_dalle_qui_aide: "Largeur de dalle qui aide la poutre (5.3.2.1)"
  moment_resistant_2: "Moment résistant"
  tranchant_resistant_2: "Tranchant résistant (6.2.3)"
  part_de_la_charge_sur: "Part de la charge sur cette poutre"
  part_de_l_ilot_sur: "Part de l'îlot sur cette poutre"
  les_fleches_fluage_compris: "5. Les flèches, fluage et retrait compris"
  module_du_beton_de_longue: "Module du béton de longue durée"
  t6: "6. Armatures nécessaires dans la dalle pour cette charge"
  requise: "Section d'acier nécessaire"
  minimum: "Section minimale"
  commerce: "Barres du commerce, au plus proche"
  treillis: "Treillis ADETS, au plus proche"
  file_appui: "File {n} : largeur d'appui"
  file_bande: "File {n} : bande qui porte"
  file_charge: "File {n} : charge par mètre"
  retrait: "{ou} : retrait final du béton (3.1.4)"
  courbure: "{ou} : courbure due au retrait (7.4.3 (6))"
  courbure_etats: "section non fissurée, puis fissurée"
  fleche_totale: "{ou} : flèche totale"
  fleche_ajoutee: "{ou} : flèche ajoutée par la charge"
guide:
  - "{renvoi:ch-db-methode} : la méthode complète"
  - "{renvoi:f-db-conc} : la charge concentrée"
  - "{renvoi:f-db-els} : les flèches"
  - "{renvoi:t-db-mesurer} : les mesures sur place"
  - "{renvoi:ch-db-renforts} : les renforts"
---

La dalle porte la charge jusqu'aux poutres, puis les poutres la portent jusqu'aux poteaux. Il suffit qu'un seul des deux cède. La page les vérifie donc ensemble, d'après les aciers relevés.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ». L'exemple est une dalle posée sur des poutres parallèles, avec une charge répartie de 2,5 kN/m². On calcule une bande de dalle de 1 m de large, puis la poutre.

### 1. Ce que le plancher pèse

[formule] Poids de la dalle | g = 25 h + revêtement

[formule] Poids porté par la poutre | g<sub>p</sub> = g e + 25 b (h<sub>p</sub> − h), e étant l'écart entre poutres et h<sub>p</sub> leur hauteur

[formule] Portée de calcul de la dalle (5.3.2.2) | L = l<sub>n</sub> + 2 × le plus petit de h / 2 et b / 2, l<sub>n</sub> étant le vide entre poutres

[exemple] g = 25 × 0,16 + 1 = {exemple:dr_g} kN/m² ; g<sub>p</sub> = {exemple:dr_gp} kN/m ; L = **{exemple:dr_L} m**.

### 2. Ce que la charge demande à la dalle

On majore les charges, par sécurité (ELU). Le moment est le plus fort au milieu, l'effort tranchant près des poutres.

[formule] Charge répartie à l'ELU | p = 1,35 g + 1,5 q

[formule] Flexion | M<sub>Ed</sub> = p L² / 8

[formule] Effort tranchant | V<sub>Ed</sub> = p L / 2

[exemple] p = 1,35 × {exemple:dr_g} + 1,5 × 2,5 = {exemple:dr_p} kN/m² ; M<sub>Ed</sub> = **{exemple:dr_M} kN·m/m** ; V<sub>Ed</sub> = **{exemple:dr_V} kN/m**.

[voir] Au centre : « Ce que subissent la dalle et la poutre ».

### 3. Ce que la dalle peut reprendre

[formule] Résistances de calcul | f<sub>cd</sub> = f<sub>ck</sub> / 1,5 &nbsp;&nbsp; f<sub>yd</sub> = f<sub>yk</sub> / 1,15

[exemple] f<sub>cd</sub> = 25 / 1,5 = 16,7 MPa ; f<sub>yd</sub> = 500 / 1,15 = 435 MPa.

[formule] Section d'acier relevée | A<sub>s</sub> = (π Ø² / 4) / espacement

Le béton comprimé en haut équilibre les aciers tendus en bas, à la distance z.

[formule] Moment résistant (6.1) | M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z, avec z = d − 0,4 x et x = A<sub>s</sub> σ<sub>s</sub> / (0,8 f<sub>cd</sub>) par mètre

[formule] Contrainte de l'acier | σ<sub>s</sub> = le plus petit de f<sub>yd</sub> et de 0,0035 × 200 000 × (d − x) / x, en MPa (3.1.7 et 6.1)

En général, l'acier travaille à sa limite f<sub>yd</sub>. S'il y en a trop pour le béton, le béton s'écrase avant : x augmente, l'acier s'allonge moins et σ<sub>s</sub> reste sous f<sub>yd</sub>. La page cherche alors x tel que les deux forces s'équilibrent.

[exemple] A<sub>s</sub> = {exemple:dr_As} cm²/m ; z = {exemple:dr_z} m ; M<sub>Rd</sub> = {exemple:da_MRd} kN·m/m. Taux : {exemple:dr_M} / {exemple:da_MRd} = **{exemple:dr_tM}**.

Une dalle n'a en général pas de cadres : le béton résiste seul à l'effort tranchant.

[formule] Tranchant résistant (6.2.2) | V<sub>Rd,c</sub> = d × le plus grand de 0,12 k (100 ρ f<sub>ck</sub>)<sup>1/3</sup> et v<sub>min</sub>

- k = 1 + √(0,20 / d), au plus 2, avec d en mètres.
- ρ = A<sub>s</sub> / d par mètre : la proportion d'acier ancré sur la poutre, au plus 0,02.
- v<sub>min</sub> = 0,035 k<sup>1,5</sup> √f<sub>ck</sub> : la résistance du béton, même avec peu d'acier.

[exemple] V<sub>Rd,c</sub> = {exemple:dr_VR} kN/m. Taux : {exemple:dr_V} / {exemple:dr_VR} = **{exemple:dr_tV}**.

La page cherche aussi l'inverse : la section d'acier qui donnerait un moment résistant égal au moment maximal, puis les barres et les treillis du commerce juste au-dessus.

[formule] Section d'acier nécessaire | A<sub>s</sub> telle que M<sub>Rd</sub>(A<sub>s</sub>) = M<sub>Ed</sub>, sans descendre sous le minimum de l'Eurocode 2

[voir] Au centre : « Coupe de la dalle, 1 m au milieu de la portée » et « Armatures nécessaires dans la dalle, barres et treillis du commerce ».

### 4. La poutre suit-elle ?

La poutre reçoit la moitié de chaque travée voisine. La dalle coulée avec elle l'aide, sur une largeur limitée.

[formule] Largeur de dalle qui aide la poutre (5.3.2.1) | b<sub>eff</sub> = b + 2 × le plus petit de 0,2 b<sub>i</sub> + 0,1 L<sub>p</sub>, de 0,2 L<sub>p</sub> et de b<sub>i</sub>, avec b<sub>i</sub> = l<sub>n</sub> / 2

[formule] Moment résistant | M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z, comparé à M<sub>Ed</sub> = (1,35 g<sub>p</sub> + 1,5 q e) L<sub>p</sub>² / 8

[formule] Tranchant résistant (6.2.3) | V<sub>Rd</sub> = le plus petit de V<sub>Rd,s</sub> (les cadres) et V<sub>Rd,max</sub> (le béton entre les fissures)

[exemple] Flexion : {exemple:dr_pM} / {exemple:dr_pR} = **{exemple:dr_ptM}** ; effort tranchant : {exemple:dr_pV} / {exemple:dr_pVR} = **{exemple:dr_ptV}**.

L'onglet Poutre détaille ces deux formules.

### 5. Le plancher plie-t-il trop ?

On prend les charges réelles. Le béton chargé se raccourcit avec le temps : on réduit donc sa rigidité.

[formule] Module du béton de longue durée | E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)

Le béton se raccourcit aussi en séchant, même sans charge : c'est le retrait, ε<sub>cs</sub>. Les aciers du bas le retiennent, pas le haut : la pièce se courbe vers le bas.

[formule] Dalle ou poutre : courbure due au retrait (7.4.3 (6)) | 1 / r<sub>cs</sub> = ε<sub>cs</sub> (E<sub>s</sub> / E<sub>c,eff</sub>) A<sub>s</sub> (d − x) / I

[formule] Flèche totale | au plus L / 250

[formule] Flèche ajoutée | au plus L / 500, pour protéger cloisons et carrelage

[exemple] Dalle : {exemple:dr_f} mm pour {exemple:dr_f250}, dont {exemple:dr_a} mm ajoutés pour {exemple:dr_a500}. Poutre : {exemple:dr_pf} mm pour {exemple:dr_pf250}, dont {exemple:dr_pa} mm ajoutés pour {exemple:dr_pa500}.

### 6. Le verdict

On garde le taux le plus élevé, dalle et poutre confondues.

[exemple] Le taux le plus élevé est de **{exemple:dr_t}**. Le plancher accepterait **{exemple:dr_adm} kN/m²** au lieu de 2,5.

## Cas particuliers

### Une machine à quatre pieds

Choisissez « Machine à 4 pieds ». Un pied charge une petite surface, mais la dalle voisine l'aide. Trois étapes s'ajoutent.

**La largeur qui porte.** Plus le pied est loin des poutres, plus la dalle aide autour. Les aciers de répartition limitent cette largeur.

[formule] File 1 : largeur d'appui | b<sub>m</sub> = largeur de la charge + 2 (h + chape)

[formule] File 1 : bande qui porte | b<sub>em</sub> au plus égale à b<sub>m</sub> + 2 a (1 − a / L), a étant la distance à l'appui

[formule] File 1 : charge par mètre | P = 1,5 Q / b<sub>em</sub>

[exemple] Machine de 20 kN par pied : b<sub>em</sub> = {exemple:da_bem} m et P = {exemple:da_P} kN/m. Flexion de la dalle : {exemple:da_MEd} / {exemple:da_MRd} = **{exemple:da_tM}**.

**Le poinçonnement.** Une petite platine peut traverser la dalle.

[formule] Poinçonnement (6.4) | v<sub>Ed</sub> = 1,5 Q / (u<sub>1</sub> d), u<sub>1</sub> étant le contour situé à 2 d de la platine

[exemple] Taux : **{exemple:da_tP}**.

**La poutre.** Chaque pied se partage entre les deux poutres voisines, selon sa distance.

[exemple] Flexion de la poutre : {exemple:da_pM} / {exemple:da_pR} = **{exemple:da_ptM}**. La flèche ajoutée à la dalle décide : {exemple:da_a} mm pour {exemple:da_a500}. La page accepte {exemple:da_adm} kN par pied au lieu de 20.

Faites glisser la charge vers une poutre : la flexion et la flèche de la dalle diminuent, mais la poutre reçoit davantage. Le meilleur endroit est celui où le taux le plus élevé est le plus bas. Cela dépend de leur écartement. Si les largeurs de dalle qui les portent se rejoignent, la page compte deux pieds ensemble. Sinon, elle vérifie chaque pied seul, car la dalle entre les deux n'aide pas.

### Un îlot de sacs

La charge étalée n'est comptée que sur l'emprise de l'îlot. Autour, la page garde le « Stockage autour ».

### Une dalle portée sur quatre côtés

| Ce que vous voyez dessous | Choix |
|---|---|
| Des poutres dans un seul sens, rien entre elles | 2 côtés |
| Un cadre fermé de poutres ou de murs autour de chaque panneau, moins de 2,5 fois plus long que large | 4 côtés |
| Un cadre fermé, mais très allongé | 2 côtés : les petits côtés n'aident presque pas |
| Un doute | 2 côtés : c'est le choix prudent |

Porter sur quatre côtés ne suffit pas : il faut aussi de vrais aciers dans les deux sens. La page les compare tous les deux à ce qui leur est demandé. La « portée des poutres » doit alors être la longueur du panneau, d'un appui d'extrémité à l'autre.

### Des aciers en haut, sur les poutres

Si la dalle ou la poutre continue au-delà de l'appui et que vous avez relevé des aciers en haut, saisissez-les : ils soulagent le milieu. La page plafonne cette aide à la moitié du moment.

## Ce qu'il faut relever avec soin

- L'épaisseur de la dalle, sans la chape.
- Le diamètre, l'espacement et la profondeur des aciers, dans les deux sens.
- La résistance du béton, sur carottes.
- La hauteur utile d compte le plus : sur une dalle de 16 cm, un acier 1 cm trop haut enlève environ 8 % de résistance en flexion.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Dalle, flexion ou flèche | Déplacer la charge vers une poutre ; poser un châssis de poutre à poutre |
| Dalle, poinçonnement | Agrandir la platine sous le pied |
| Poutre | Alléger ou étaler le stockage ; déplacer la charge ; étayer avec deux étais |

Le détail des renforts est dans le {renvoi:ch-db-renforts}.

## Ce que cette page ne vérifie pas

- Dalles et poutres sont calculées sur deux appuis simples. Si elles sont continues, les aciers supérieurs sur appuis et le tranchant à ces appuis restent à vérifier.
- Poteaux, semelles et sol : la charge doit être suivie jusqu'en bas ({renvoi:ch-db-bilan}).
- Trémies, bords libres, charge près d'une ouverture, porte-à-faux.
- Ancrage des barres, liaison entre dalle et poutre, ouverture des fissures, feu, chocs, vibrations, freinage des chariots.
- Corrosion et fissures existantes : elles diminuent la résistance calculée ici.

Hypothèses : coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; humidité 50 %, chargement à 28 jours ; charge d'une machine considérée comme permanente pour les flèches ; bande de dalle sous charge concentrée par analogie avec l'EN 1994-1-1, 9.4.3 ; v<sub>min</sub> à sa valeur recommandée, annexe nationale française à vérifier. Avec un fck supérieur à 27 MPa, le fluage est un peu surestimé, donc les flèches aussi. Retrait final de l'Eurocode 2 (3.1.4, annexe B, ciment de classe N) : un plancher jeune n'en a pris qu'une partie. Autour d'une machine, le stockage saisi est compté partout, même sous la machine.

Dalle sur quatre côtés : plaque élastique simplement appuyée, coefficient de Poisson nul. Sans aciers en haut dans les angles, la dalle s'y fissure et se soulève un peu ; la torsion est donc comptée sur les aciers du bas. La flèche est celle de la bande entre poutres, réduite dans le rapport des flèches élastiques : c'est une approximation. La part du retrait est réduite à part, car une plaque carrée en garde 59 %. Sous une charge étalée, les moments retrouvent la table du livre de l'ADETS (« Le treillis soudé », page 96).

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_plancher} résultats sont comparés à ceux des programmes du guide, dont une centaine de planchers et de positions de machine tirés au hasard. L'écart le plus grand est de {exemple:e_plancher} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Comment est défini le taux de travail ?

C'est le rapport entre l'effet de calcul des actions et la résistance de calcul correspondante, E<sub>d</sub> / R<sub>d</sub>. La vérification est satisfaite si ce rapport est inférieur ou égal à 1. Pour une flèche, c'est la valeur calculée divisée par la valeur limite. Entre 0,85 et 1, la page signale une marge faible : ce seuil est propre à cette page, l'Eurocode n'en fixe pas.

### Pourquoi vérifier la poutre en même temps que la dalle ?

Dans l'exemple, sous un stockage réparti, la dalle seule accepterait {exemple:dalle_seule} kN/m², mais la poutre n'en accepte que {exemple:dalle_poutre}.

### Pourquoi demander si les aciers vont jusqu'aux poutres ?

Près de l'appui, l'effort tranchant n'est repris qu'avec l'aide des barres qui y sont ancrées. Si une barre sur deux s'arrête avant la poutre, saisissez 50 %. L'effet reste limité, car le béton garde une résistance minimale (v<sub>min</sub>).

### Pourquoi l'inclinaison des bielles compte-t-elle ?

Dans une poutre fissurée, le béton pousse en biais entre les cadres : ce sont les bielles. L'Eurocode 2 (6.2.3) laisse choisir leur angle, entre 22° et 45°. À 22°, chaque fissure traverse plus de cadres et la poutre reprend 2,5 fois plus d'effort tranchant, mais les barres du bas doivent être mieux ancrées sur l'appui. La page retient 22°, comme le guide, et prévient quand le calcul à 45° ne suffirait pas.
