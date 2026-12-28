---
onglet: "Linteau"
titre: "Linteau en béton armé"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; Eurocode 6 (EN 1996-1-1)"
chapeau: "Le linteau d'une porte ou d'une fenêtre porte-t-il le mur et le plancher qui sont au-dessus ?"
groupes: { ouverture: "Ouverture et linteau", aciers: "Aciers relevés", materiaux: "Béton et acier", mur: "Le mur au-dessus", maconnerie: "Le mur sous l'appui", etat: "État relevé", charge: "Charge à étudier" }
modes: { repartie: "Mur et plancher", ponctuelle: "Avec une poutre" }
unites: { repartie: "kN/m", ponctuelle: "kN" }
champs:
  L0: "Largeur de l'ouverture"
  b: "Largeur du linteau, dans l'épaisseur du mur"
  h: "Hauteur du linteau"
  a: "Appui de chaque côté"
  n: "Barres du bas"
  o: "Barres : Ø"
  d: "Hauteur utile d"
  oc: "Cadres : Ø, ou 0 sans cadres"
  ec: "Cadres : espacement"
  br: "Cadres : brins"
  la: "Longueur ancrée, depuis le bord de l'ouverture"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  tm: "Épaisseur du mur porté"
  hm: "Hauteur de mur au-dessus du linteau"
  gm: "Poids du mur"
  fb: "Résistance des briques ou des pierres fb"
  fm: "Résistance du mortier fm"
  fk: "Résistance de la maçonnerie fk"
  gM: "Coefficient de sécurité γM"
  Lt: "Largeur de mur à côté de l'ouverture"
  Hp: "Hauteur de mur sous le linteau"
  r: "Barres du bas rouillées : Ø restant"
  rc: "Cadres rouillés : Ø restant"
  wf: "Fissure la plus ouverte"
  fl: "Flèche mesurée"
  dc: "Profondeur carbonatée mesurée"
  c: "Enrobage des cadres, ou des barres"
  age: "Âge du béton"
  g: "Plancher : charge permanente"
  q: "Plancher : charge d'exploitation"
  PG: "Poutre : réaction permanente"
  PQ: "Poutre : réaction d'exploitation"
  x: "Poutre : distance au bord de l'ouverture"
  psi2: "Part de longue durée ψ₂"
aides:
  aciers: "d : du dessus du béton au centre des barres du bas. Si le béton a éclaté en bas, h et d se mesurent sur ce qui reste."
  mur: "Triangle : seulement si le mur est sain au-dessus et de chaque côté, sans ouverture ni fissure en escalier."
  maconnerie: "La maçonnerie que le linteau écrase, à côté de l'ouverture."
  etat: "Ø restant : mesurer la barre la plus rongée, au pied à coulisse, après brossage. Saisir 0 si elle est saine. Profondeur carbonatée : à la phénolphtaléine, sur une cassure fraîche."
  charge: "Par mètre de linteau, sans majoration. Un plancher posé au-dessus du triangle se saisit aussi, sauf avis d'un ingénieur : le site ne compte pas que le mur le détourne."
listes:
  decharge: { titre: "Part du mur portée par le linteau", v_triangle: "Un triangle : mur sain au-dessus et à côté", v_hauteur: "Tout le mur : fissuré, percé, ou état inconnu" }
  bout: { titre: "Bout des barres du bas", v_0: "Droit, ou inconnu", v_1: "Crosse" }
  matiere: { titre: "Maçonnerie", v_brique: "Briques pleines", v_pierre: "Pierres de taille, à lits réguliers", v_connue: "Moellons, ou résistance connue par un essai" }
  joint: { titre: "Joint de mortier dans l'épaisseur", v_oui: "Oui : plusieurs briques ou pierres dans l'épaisseur", v_non: "Non : une seule brique ou pierre" }
vues:
  elev:
    titre: "Ce que porte le linteau"
    texte: "Vu de face. Charges non majorées. Avec une poutre, faites glisser la flèche."
    plancher: "plancher : {g} + {q} kN/m"
    portee: "portée de calcul L = {L} m"
    triangle: "maçonnerie portée : un triangle à 60°"
    tout: "maçonnerie portée : toute la hauteur du mur"
    mur: "{h} m de mur au-dessus"
    mur_coupe: "{h} m de mur au-dessus, dessin coupé"
    exemple: "blocs et joints : dimensions d'exemple"
  coupe:
    titre: "Coupe"
    texte: "Au milieu de l'ouverture. Cotes en cm."
    barres: "{n} Ø {o} en bas, {a} cm² restants"
    cadres: "cadres Ø {o} tous les {s} cm"
    sans_cadres: "sans cadres"
    comprime: "béton comprimé, 0,8 x = {x} cm"
    neutre: "axe neutre, x = {x} cm"
    carbonate: "béton carbonaté sur {d} mm"
  efforts:
    titre: "Ce que subit le linteau"
    texte: "Moments et tranchants majorés (ELU) ; déformée de longue durée."
    portee: "Portée de calcul {L} m"
  rouille:
    titre: "Et si la rouille avance ?"
    texte: "Taux le plus élevé en flexion, effort tranchant et ancrage, si barres et cadres perdent encore du diamètre."
    perte: "Perte de Ø"
    reste: "Barres"
    acier: "Acier restant"
    taux: "Taux"
    cause: "Ce qui décide"
    aujourdhui: "aujourd'hui"
    limite: "Limite atteinte pour <b>{p} mm</b> de diamètre en moins : {c}."
    jamais: "La limite n'est pas atteinte, même avec presque toute la section perdue."
    deja: "La limite est déjà dépassée aujourd'hui."
    carbo_reste: "Carbonatation : {d} mm en {a} ans. Elle atteindrait les {c} mm d'enrobage dans environ {n} ans, si elle continue au même rythme (K = {k} mm/√an)."
    carbo_faite: "Carbonatation : {d} mm en {a} ans, pour {c} mm d'enrobage. L'acier n'est plus protégé, depuis environ {n} ans ; il rouille si le béton est humide."
    note: "L'éclatement du béton et la perte d'adhérence, dus à la rouille, ne sont pas comptés."
  grandeurs:
    titre: "Efforts et grandeurs de calcul"
    texte: "Efforts majorés (ELU), sauf les poids."
    efforts: "Efforts"
    resistances: "Résistances"
    W: "Maçonnerie portée, non majorée"
    pp: "Poids du linteau, non majoré"
    MEd: "Moment maximal"
    VEd: "Effort tranchant maximal"
    F: "Traction à ancrer sur l'appui"
    MRd: "Moment résistant"
    VRdc: "Tranchant repris par le béton seul"
    VRds: "Tranchant repris par les cadres"
    non_comptes: "non comptés"
    lbd: "Longueur d'ancrage nécessaire"
    NRd: "Résistance du mur sous l'appui"
resume:
  mur: "Maçonnerie portée"
  moment: "MEd / MRd"
  tranchant: "VEd / VRd"
  ancrage: "Ancrage : nécessaire / relevé"
  appui: "Appui, NEdc / NRdc"
verifs:
  M: "Flexion | 6.1"
  V: "Effort tranchant | 6.2"
  K: "Ancrage des barres du bas | 8.4.4 et 9.2.1.4"
  C: "Mur sous l'appui | EC6, 6.1.3"
  F: "Flèche totale | 7.4.1 (4), L/250"
  A: "Flèche ajoutée | 7.4.1 (5), L/500"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  d: "La hauteur utile d doit être inférieure à la hauteur du linteau."
  trumeau: "L'appui est plus long que le mur à côté de l'ouverture."
  ancrage_long: "Les barres ne peuvent pas dépasser de plus de 50 cm le bout du linteau."
  ramenee: "La poutre sort de l'ouverture : elle est ramenée au bord."
  mur_bas: "Mur trop bas pour le triangle : {h} m, pour {t} m au moins. Toute sa hauteur est comptée."
  poussee: "Triangle de décharge : le reste du mur pousse sur les côtés de l'ouverture. Ce n'est vrai que s'ils sont assez larges et sains. Près d'un angle ou d'une autre ouverture, choisir « tout le mur »."
  large: "Le linteau est plus large que le mur : seule l'épaisseur du mur est comptée à l'appui."
  petit: "Pas assez de cadres pour les compter. L'Eurocode 2 l'admet pour un linteau secondaire de 2 m au plus, si le béton suffit seul (6.2.1 (4))."
  trop_acier: "Trop d'acier pour ce béton : il s'écraserait, sans prévenir, avant que l'acier n'atteigne sa limite. L'acier n'y travaille qu'à {s} MPa."
  peu_armee: "Linteau peu armé : {a} cm², sous le minimum de l'Eurocode 2 ({m}, article 9.2.1.1). La rupture peut suivre de près la première fissure."
  barre_douteuse: "Barres dites à reliefs, mais acier de moins de 300 MPa : c'est plutôt la nuance des barres lisses. Vérifiez sur place."
  ancrage_appui: "Longueur ancrée plus grande que l'appui : à confirmer par un sondage."
  moellons: "Résistance du mur saisie à la main : elle doit venir d'un essai sur place ou d'un ingénieur."
  carbonate: "La carbonatation a atteint l'acier : il n'est plus protégé de la rouille."
calcul_note: "Entre parenthèses, l'article de l'EN 1992-1-1. Charges permanentes majorées par 1,35, charges variables par 1,5."
calcul:
  t1: "1. Ce que porte le linteau (5.3.2.2)"
  portee: "Portée de calcul"
  triangle: "Hauteur du triangle"
  maconnerie: "Maçonnerie portée"
  permanent: "Poids du linteau et plancher"
  moment: "Moment maximal"
  tranchant: "Tranchant maximal"
  point_m: "Maximum le long de la portée, avec la poutre"
  point_v: "La plus forte des deux réactions, avec la poutre"
  t2: "2. Flexion (6.1)"
  resistances: "Résistances de calcul"
  section: "Section d'acier restante"
  axe: "Axe neutre et bras de levier"
  mrd: "Moment résistant"
  flexion: "Flexion"
  t3: "3. Effort tranchant (6.2)"
  sans: "Résistance du béton seul"
  cadres: "Résistance avec les cadres"
  non_comptes: "non comptés (9.2.2)"
  effort_tranchant: "Effort tranchant"
  t4: "4. Ancrage sur l'appui (8.4.4 et 9.2.1.4)"
  ancrer: "Traction à ancrer"
  longueur: "Longueur d'ancrage"
  longueur_lisse: "Longueur d'ancrage, barres lisses"
  scel: "50 Ø à pleine contrainte, réduits comme la contrainte (BAEL 91)"
  scel_inconnue: "la plus longue des deux règles, à reliefs et lisses"
  t5: "5. Mur sous l'appui (EN 1996-1-1, 6.1.3)"
  fk: "Résistance de la maçonnerie"
  fk_connue: "Résistance saisie"
  fd: "Résistance de calcul"
  appui: "Mur sous l'appui"
  t6: "6. Flèches, fluage et retrait compris (7.4.3)"
  module: "Module du béton de longue durée"
  fissuration: "Moment de fissuration"
  retrait: "Retrait final du béton (3.1.4)"
  courbure: "Courbure due au retrait (7.4.3 (6))"
  courbure_etats: "section non fissurée, puis fissurée"
  totale: "Flèche totale"
  ajoutee: "Flèche ajoutée par la charge"
  t7: "7. Carbonatation"
  carbonatation: "Vitesse de carbonatation"
guide:
  - "{renvoi:ch-db-methode} : la méthode complète"
  - "{renvoi:f-db-ancrage} : l'ancrage des barres"
  - "{renvoi:ch-db-renforts} : les renforts"
---

Un linteau est une petite poutre qui ferme le haut d'une ouverture. La question n'est pas seulement ce qu'il peut porter, mais ce qu'il porte vraiment : souvent un triangle de mur, parfois le mur entier.

La page calcule un linteau en béton armé déjà en place, d'après ses aciers relevés et leur rouille.

## Le calcul, pas à pas

Les nombres sont ceux de l'exemple affiché à l'ouverture : un linteau de 40 × 25 cm au-dessus d'une ouverture de 1,80 m. Les vôtres sont dans « Note de calcul ».

### 1. Quelle part du mur porte-t-il ?

Au-dessus d'une ouverture, un mur sain forme un arc. Il dévie son poids vers les côtés, et le linteau ne porte que le triangle qui reste dessous.

[formule] Portée de calcul | L = L<sub>0</sub> + 2 × la plus petite valeur entre h / 2 et a / 2

[formule] Hauteur du triangle | h<sub>t</sub> = (L / 2) tan 60°

[formule] Maçonnerie portée | W = ½ L h<sub>t</sub> t γ, ou L h<sub>mur</sub> t γ pour le mur entier

[exemple] L = {exemple:li_L} m ; h<sub>t</sub> = {exemple:li_ht} m ; W = **{exemple:li_W} kN**. Avec tout le mur : {exemple:li_W2} kN.

Une fissure en escalier, une fenêtre au-dessus, un angle tout proche : l'arc ne se forme plus. Choisissez alors « Tout le mur ».

### 2. Plie-t-il trop ?

[formule] Moment maximal | M<sub>Ed</sub> = 1,35 (W L / 6 + g<sub>r</sub> L² / 8) + 1,5 q L² / 8, avec L / 8 au lieu de L / 6 pour le mur entier

[formule] Moment résistant | M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z

[exemple] M<sub>Ed</sub> = {exemple:li_M} kN·m ; M<sub>Rd</sub> = {exemple:li_MR} kN·m. Taux : **{exemple:li_tM}**.

### 3. Le béton se coupe-t-il près de l'appui ?

Deux résistances sont possibles : le béton seul, ou les cadres. La plus forte compte. Des cadres trop rares ou trop espacés ne sont pas comptés.

[formule] Effort tranchant | V<sub>Ed</sub> / max(V<sub>Rd,c</sub> ; V<sub>Rd,s</sub>)

[exemple] V<sub>Ed</sub> = {exemple:li_V} kN ; béton seul : {exemple:li_Vc} kN. Taux : **{exemple:li_tV}**.

### 4. Les barres tiennent-elles dans l'appui ?

Un linteau a peu de longueur pour ancrer ses barres : seulement celle de son appui.

[formule] Traction à ancrer | F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2, ou V<sub>Ed</sub> / 0,9 sans cadres comptés

[exemple] Longueur nécessaire : {exemple:li_lb} cm, pour 22 relevés. Taux : **{exemple:li_tK}**.

Pour des barres lisses, la page prend les 50 diamètres du BAEL 91. Le résultat reste « non vérifié » : leur tenue dépend surtout de leurs crochets.

### 5. Le mur s'écrase-t-il sous l'appui ?

[formule] Mur sous l'appui | V<sub>Ed</sub> / (β A<sub>b</sub> f<sub>d</sub>)

[exemple] Taux : **{exemple:li_tC}**. Le calcul est celui de la page Mur.

## Cas particuliers

### Un linteau rouillé

Saisissez le diamètre restant. Le tableau « Et si la rouille avance ? » montre combien de millimètres peuvent encore partir. Dans l'exemple : **{exemple:li_p} mm**.

### Un linteau très haut pour sa portée

Si la portée fait moins de trois fois la hauteur, l'Eurocode 2 (5.3.1) ne parle plus de poutre. Le résultat est « non vérifié ».

### Une poutre posée sur le linteau

Choisissez « Avec une poutre ». Sa charge est comptée en entier : le mur ne la détourne pas.

## Ce qu'il faut relever avec soin

- **Le mur au-dessus** : fissures en escalier, ouvertures, chaînages, planchers.
- **Les aciers** : nombre, diamètre, crantés ou lisses, crochets.
- **L'appui** : sa longueur de chaque côté, et l'état de la maçonnerie dessous.
- **La rouille** : diamètre restant, béton éclaté, profondeur carbonatée.
- **La flèche et les fissures** du linteau.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

Étayer d'abord, si le linteau est fissuré ou très rouillé.

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Flexion | Moins de charge ; profilés d'acier de chaque côté ; linteau neuf |
| Effort tranchant ou ancrage | Réduire l'ouverture ; poteaux sous les bouts du linteau ; linteau neuf |
| Mur sous l'appui | Appui plus long ; sommier ; poteau |
| Rouille | Dégager et traiter l'acier, réparer le béton, couper l'arrivée d'eau |

## Ce que cette page ne vérifie pas

- La poussée de l'arc sur les côtés de l'ouverture, ni leur stabilité.
- Le mur à côté de l'ouverture, sous toute sa charge : voir la page Mur.
- Les linteaux en bois, en acier, en pierre ou en brique, et les linteaux précontraints.
- L'adhérence perdue par la rouille, la torsion, le feu et le séisme.
- L'étaiement et les phases de travaux.

Hypothèses : appuis simples ; triangle à 60° sur la portée de calcul ; charges du plancher et de la poutre comptées en entier. L'angle de 60° est une pratique courante, pas une règle de l'Eurocode. La norme britannique BS 5977-1, connue par des citations seulement, retient un triangle plus plat, à 45°, donc plus léger.

Sources : EN 1992-1-1:2004 et EN 1996-1-1:2005, lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Barres lisses : BAEL 91 révisé 99, A.6.1,221. Carbonatation en racine du temps : fiche D1-1 archivée avec le guide.

## Comment ce calcul est contrôlé

{exemple:n_linteau} résultats sont comparés à un second programme, écrit à part. L'écart le plus grand est de {exemple:e_linteau} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi ne pas toujours compter tout le mur ?

C'est plus sûr, mais trop sévère pour un mur haut et sain. Essayez les deux : si le linteau tient avec tout le mur, la question ne se pose plus.

### Le linteau est fissuré au milieu. Est-ce grave ?

Une fissure fine est normale dans le béton armé. Au-delà de 0,3 mm, ou si elle est en biais près d'un appui, il faut en chercher la cause.
