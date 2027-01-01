---
onglet: "Mur et appui de poutre"
titre: "Mur en pierre ou en brique"
normes: "Eurocode 0 (EN 1990) ; Eurocode 6 (EN 1996-1-1)"
chapeau: "Le mur porte-t-il le plancher qu'on veut charger ? La poutre peut-elle s'appuyer directement dessus ?"
groupes: { geometrie: "Le mur", maconnerie: "Maçonnerie", blocs: "Hauteur des blocs et des joints", dessus: "Ce qui vient d'au-dessus", charge: "Charge à étudier" }
modes: { plancher: "Plancher", poutre: "Plancher et poutre" }
unites: { plancher: "kN/m", poutre: "kN" }
champs:
  t: "Épaisseur du mur, sans l'enduit"
  h: "Hauteur entre sol et plancher"
  Lw: "Longueur du mur, ou du trumeau"
  w: "Faux aplomb ou bombement mesuré"
  fb: "Résistance des briques ou des pierres fb"
  fm: "Résistance du mortier fm"
  fk: "Résistance de la maçonnerie fk"
  gm: "Poids du mur"
  gM: "Coefficient de sécurité γM"
  hb1: "Blocs : la plus petite hauteur"
  hb2: "Blocs : la plus grande hauteur"
  jb1: "Joints : le plus mince"
  jb2: "Joints : le plus épais"
  NGs: "Charge permanente : murs, planchers, toit"
  NQs: "Charge variable : planchers, neige"
  NGf: "Plancher : charge permanente"
  NQf: "Plancher : charge d'exploitation"
  a: "Profondeur d'appui du plancher"
  PG: "Poutre : réaction permanente"
  PQ: "Poutre : réaction d'exploitation"
  lb: "Appui de la poutre, le long du mur"
  pb: "Appui de la poutre, dans l'épaisseur"
  a1: "De l'appui au bout du mur le plus proche"
  s: "Écart entre deux poutres"
aides:
  geometrie: "Un trumeau est le morceau de mur entre deux ouvertures. Sa charge comprend celle qui passe au-dessus des ouvertures voisines."
  maconnerie: "Mortier ancien : 1,4 à 2,9 MPa mesurés dans des bâtiments de Cracovie. Mortier récent à la chaux hydraulique NHL 3,5 : de 3,5 à 10 MPa en laboratoire, à 28 jours. γM : de 2,0 à 3,0 dans l'Eurocode pour des blocs ordinaires, 3,0 étant le plus prudent ; l'annexe nationale française n'a pas été lue."
  blocs: "À mesurer sur un mètre de haut, enduit ôté. Ces valeurs servent au dessin ; l'épaisseur des joints dit aussi si la formule de l'Eurocode 6 convient. À 0, le dessin prend des dimensions d'exemple."
  dessus: "Par mètre de mur, sans majoration, juste au-dessus du plancher étudié. La page Descente de charges peut les calculer et les reporter ici."
  charge: "Par mètre de mur pour le plancher, en kN pour la poutre, sans majoration. La réaction d'une poutre sur deux appuis est la moitié de sa charge, si celle-ci est répartie."
listes:
  sain: { titre: "État du mur", v_oui: "Sain : ni fissure, ni ventre, ni vide", v_non: "Fissuré, bombé, creux, ou inconnu" }
  matiere: { titre: "Maçonnerie", v_brique: "Briques pleines", v_pierre: "Pierres de taille, à lits réguliers", v_connue: "Moellons, ou résistance connue par un essai" }
  joint: { titre: "Joint de mortier dans l'épaisseur", v_oui: "Oui : plusieurs briques ou pierres dans l'épaisseur", v_non: "Non : une seule brique ou pierre" }
  plancher: { titre: "Plancher qui tient le mur", v_bois: "En bois", v_beton: "En béton" }
  pose: { titre: "Appui du plancher sur le mur", v_tiers: "À plat : charge au tiers de l'appui", v_arete: "Plancher fléchi : l'arête du mur s'écrase" }
vues:
  coupe:
    titre: "Où la charge appuie"
    texte: "Coupe dans l'épaisseur du mur. Plus une charge est loin de l'axe, plus elle fait plier le mur."
    axe: "axe du mur"
    plancher: "plancher"
    poutre: "poutre"
    dessus: "{n} kN/m, sur l'axe"
    du_plancher: "plancher : {n} kN/m, à {e} cm de l'axe"
    arete: "arête écrasée sur {x} cm"
    de_la_poutre: "poutre : {n} kN, à {e} cm de l'axe"
    tiers: "moitié centrale du mur : la charge de la poutre doit y tomber"
    elu: "charges majorées"
    blocs: "blocs, cm"
    joints: "joints, mm"
    exemple: "blocs et joints : dimensions d'exemple, à remplacer par les vôtres"
    exemple_h: "joints relevés ; hauteur des blocs d'exemple"
    exemple_j: "blocs relevés ; joints d'exemple"
    releves: "blocs et joints dessinés entre les valeurs relevées"
  elev:
    titre: "Le mur, vu de face"
    texte: "Charges majorées. La charge d'une poutre s'étale à 60° jusqu'à mi-hauteur du mur."
    lineaire: "{n} kN par mètre de mur"
    concentree: "{p} kN"
    milieu: "mi-hauteur : le mur y plie le plus"
    diffusion: "la charge de la poutre s'étale sur {l} m"
    entier: "mur entier : {L} m"
    coupe: "mur de {L} m, dessin coupé"
  niveaux:
    titre: "Le mur, à trois hauteurs"
    texte: "Effort majoré et résistance, par mètre de mur."
    ou: "Niveau"
    effort: "Effort, kN"
    ecart: "Écart à l'axe"
    phi: "Φ"
    resiste: "Résiste à, kN"
    taux: "Taux"
    T: "En tête"
    M: "À mi-hauteur"
    B: "Au pied"
    note: "Φ : part de l'épaisseur qui travaille vraiment, une fois comptés l'écart à l'axe et le risque de flambement."
  sensible:
    titre: "Et si le mortier était plus faible ?"
    texte: "Le même calcul, avec une autre résistance pour la valeur la moins connue."
    fm: "Mortier f<sub>m</sub>"
    fk: "Maçonnerie f<sub>k</sub>"
    taux: "Taux"
    note_fm: "La résistance du mur varie peu avec celle du mortier : un mortier deux fois plus résistant donne 23 % de plus."
    note_fk: "La résistance du mur suit directement cette valeur : un essai sur place vaut mieux qu'une supposition."
  appuis:
    titre: "Appui à donner à la poutre"
    texte: "Longueur nécessaire le long du mur, selon la profondeur de l'appui."
    profondeur: "Profondeur"
    longueur: "Longueur"
    releve: "relevée"
    loin: "charge trop loin de l'axe"
    aucune: "2 m ne suffisent pas"
    sans: "Choisissez « Plancher et poutre » pour étudier l'appui d'une poutre."
    note: "À obtenir par une platine d'acier ou un sommier en béton, assez raides pour répartir la charge. Leur propre résistance n'est pas vérifiée ici."
resume:
  mur: "Mur"
  fk: "Résistance, fk / fd"
  pire: "À mi-hauteur, effort / résistance"
  appui: "Appui, NEdc / NRdc"
verifs:
  T: "Mur en tête | 6.1.2"
  M: "Mur à mi-hauteur | 6.1.2 et annexe G"
  B: "Mur au pied | 6.1.2"
  E: "Élancement du mur | 5.5.1.4"
  C: "Appui de la poutre | 6.1.3"
  F: "Maçonnerie sous le plancher | 6.1.2 et annexe C"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  appui: "Le plancher ne peut pas s'appuyer sur plus que l'épaisseur du mur."
  profondeur: "La poutre ne peut pas s'appuyer sur plus que l'épaisseur du mur."
  bout: "L'appui de la poutre sort du mur : vérifier la longueur du mur, l'appui et sa distance au bout."
  ecart: "Deux poutres sont plus proches que la longueur de leur appui."
  vide: "Aucune charge n'est saisie."
  moellons: "Résistance saisie à la main. L'Eurocode 6 ne donne pas de formule pour les moellons : cette valeur doit venir d'un essai sur place ou d'un ingénieur."
  mortier: "Mortier de plus de 3 MPa : c'est possible pour une chaux hydraulique ou un mortier au ciment, rarement pour une chaux ancienne. À confirmer par un essai."
  taille: "Pierres de taille : la formule suppose des pierres régulières et des joints pleins. Un mur fait de deux parements et d'un remplissage résiste bien moins : le sonder."
  joints: "Joints en dehors de 6 à 15 mm : la formule de résistance de l'Eurocode 6 est écrite pour des joints de cette épaisseur (8.1.5). Des joints plus épais donnent un mur plus faible : choisir « résistance connue » et demander un essai."
  appui_court: "Le plancher s'appuie sur moins des deux tiers du mur : sa hauteur entière est comptée pour le flambement. Vérifier aussi qu'il est ancré au mur : sans attache, il ne le tient pas."
  excentre: "Charge très décalée : une fissure peut s'ouvrir sur la face opposée."
  dalle: "Une dalle qui a fléchi porte sur l'arête du mur, plus loin de l'axe que le tiers de l'appui. Essayer aussi « plancher fléchi », surtout pour un mur mince ou au dernier étage."
  arete: "Plancher fléchi : l'Eurocode 6 (annexe C) prévient que sa rotation peut fissurer la face opposée du mur. Chercher cette fissure, et des éclats sous l'arête."
  arete_large: "Il faudrait écraser {x} cm de maçonnerie. L'Eurocode 6 n'en admet que {l}, un dixième du mur : la page place la charge comme pour {l} cm, ce qui est prudent. Améliorer l'appui."
  petit: "Petite section, moins de 0,1 m² : la résistance est réduite (6.1.2.1 (3))."
  aplomb: "Défaut mesuré de {w} mm, ajouté à l'écart des charges. L'Eurocode compte {n} mm d'office."
  poutre_axe: "Une poutre qui fléchit appuie surtout sur le bord du mur. Une cale placée au milieu de l'appui garde la charge à l'endroit calculé."
chercher:
  page: "Essaie une platine ou un sommier sous la poutre, jusqu'à 2 m de long, et un plancher posé plus loin dans le mur."
  page_rien: "Il faut moins de charge, un poteau contre le mur, un appui de plus, ou un mur réparé."
  platine: "Platine de {l} × {p} cm"
  sommier: "Sommier de {l} × {p} cm"
  plancher: "Plancher posé sur {a} cm"
  centre: "longueur le long du mur × profondeur, poutre au milieu ; épaisseur à calculer"
  profond: "la charge se rapproche de l'axe du mur"
  sous_poutre: "Sous la poutre"
  sous_plancher: "Sous le plancher"
calcul_note: "Charges permanentes majorées par 1,35, ou prises à 1,0 si elles aident ; charges variables par 1,5, ou absentes. Chaque ligne montre le cas le plus sévère. Entre parenthèses, l'article de l'EN 1996-1-1."
calcul:
  t1: "1. Résistance de la maçonnerie (3.6.1.2)"
  fk: "Résistance de la maçonnerie"
  fk_connue: "Résistance saisie"
  fd: "Résistance de calcul"
  t2: "2. Hauteur et écarts (5.5.1)"
  hauteur: "Hauteur de flambement"
  elancement: "Élancement"
  einit: "Défaut de construction"
  ef: "Écart de la charge du plancher"
  arete: "Profondeur écrasée à l'arête (annexe C)"
  ef_arete: "Écart de la charge du plancher"
  t3: "3. En tête, sous le plancher (6.1.2)"
  tete_e: "Écart à l'axe, en tête"
  tete_phi: "Réduction en tête"
  tete: "Mur en tête"
  t4: "4. À mi-hauteur (6.1.2 et annexe G)"
  milieu_n: "Effort à mi-hauteur"
  milieu_e: "Écart à l'axe, à mi-hauteur"
  milieu_phi: "Réduction à mi-hauteur"
  milieu: "Mur à mi-hauteur"
  t5: "5. Au pied (6.1.2)"
  pied: "Mur au pied"
  t6: "6. Appui de la poutre (6.1.3)"
  poutre_n: "Charge de la poutre"
  diffusion: "Longueur de diffusion"
  beta: "Majoration sous l'appui"
  axe: "Écart de la poutre à l'axe"
  appui: "Appui de la poutre"
  t7: "Sous le plancher fléchi (6.1.2 et annexe C)"
  ecrase: "Maçonnerie sous le plancher"
guide:
  - "{renvoi:ch-pp-murs} : ce que devient la charge dans les murs"
---

Un mur ancien est souvent épais, et peu chargé pour son épaisseur. Il casse rarement parce qu'il porte trop, mais parce qu'une charge tombe au mauvais endroit : au bord, ou sur quelques centimètres carrés sous une poutre.

La page vérifie un mur plein, sans acier, tenu en haut et en bas par des planchers.

## Le calcul, pas à pas

Les nombres sont ceux de l'exemple affiché à l'ouverture : un mur de briques de 50 cm, haut de 3,50 m, qui porte un plancher en bois. Les vôtres sont dans « Note de calcul ».

### 1. Que vaut la maçonnerie ?

Un mur est plus faible que ses briques, et plus fort que son mortier.

[formule] Résistance de la maçonnerie | f<sub>k</sub> = K f<sub>b</sub><sup>0,7</sup> f<sub>m</sub><sup>0,3</sup>, avec K = 0,55 pour la brique pleine et 0,45 pour la pierre de taille

[formule] Résistance de calcul | f<sub>d</sub> = f<sub>k</sub> / γ<sub>M</sub>

[exemple] f<sub>k</sub> = {exemple:mu_fk} MPa ; f<sub>d</sub> = **{exemple:mu_fd} MPa**.

K baisse de 20 % quand un joint de mortier court dans l'épaisseur du mur : c'est le cas dès qu'il y a plus d'une brique dans l'épaisseur.

### 2. De combien les charges sont-elles décalées ?

Le plancher ne s'appuie que sur un bord du mur. La page place sa charge au tiers de l'appui, du côté du vide.

[formule] Écart de la charge du plancher | e<sub>f</sub> = t / 2 − a / 3

Un plancher qui fléchit tourne sur son appui : l'arrière se soulève, et l'arête du mur prend tout. Choisissez alors « plancher fléchi ». L'arête s'écrase sur une petite profondeur, et la charge s'éloigne de l'axe.

[formule] Profondeur écrasée à l'arête (annexe C) | x<sub>c</sub> = R / f<sub>d</sub>, au plus t / 10 ; puis e<sub>f</sub> = t / 2 − x<sub>c</sub> / 2

[formule] Défaut de construction | e<sub>init</sub> = h<sub>ef</sub> / 450, ou le défaut mesuré s'il est plus grand

[exemple] La charge du plancher tombe à **{exemple:mu_ef} cm** de l'axe du mur.

### 3. Le mur tient-il sous le plancher ?

[formule] Réduction en tête | Φ<sub>i</sub> = 1 − 2 e<sub>i</sub> / t

[formule] Mur en tête | N<sub>Ed</sub> / (Φ<sub>i</sub> t f<sub>d</sub>)

[exemple] Φ<sub>i</sub> = {exemple:mu_phiT}. Taux : **{exemple:mu_tT}**.

### 4. Et à mi-hauteur, là où il plie ?

[formule] Élancement | h<sub>ef</sub> / t, au plus 27

[formule] Réduction à mi-hauteur | Φ<sub>m</sub>, d'après l'élancement et l'écart à l'axe

[formule] Mur à mi-hauteur | N<sub>md</sub> / (Φ<sub>m</sub> t f<sub>d</sub>)

[exemple] Élancement : {exemple:mu_el}. Φ<sub>m</sub> = {exemple:mu_phiM}. Taux : **{exemple:mu_tM}**.

[formule] Mur au pied | le même calcul, avec tout le poids du mur

[exemple] Au pied : **{exemple:mu_tB}**.

### 5. La poutre écrase-t-elle son appui ?

Sous une petite surface, la maçonnerie voisine aide : l'Eurocode permet jusqu'à 50 % de plus. La page ne compte pas cette aide pour des moellons.

[formule] Appui de la poutre | N<sub>Edc</sub> / (β A<sub>b</sub> f<sub>d</sub>)

[formule] Écart de la poutre à l'axe | e<sub>c</sub> = (t − p<sub>b</sub>) / 2, au plus t / 4

[exemple] Avec une poutre qui apporte 10 kN permanents et 30 kN d'exploitation, sur 20 × 25 cm : β = {exemple:mu_beta} ; taux **{exemple:mu_tC}**.

L'appui doit donc entrer d'au moins la moitié du mur. Sinon, la règle de l'Eurocode ne s'applique plus, et la page répond « hors domaine ».

## Cas particuliers

### Un mur en moellons

L'Eurocode ne donne pas de formule pour des pierres irrégulières. Choisissez « Moellons », et saisissez une résistance mesurée, par exemple avec des vérins plats. La valeur de 1,5 MPa affichée au départ n'est qu'un exemple.

### Un mur à deux parements

Beaucoup de murs épais sont faits de deux faces en pierre et d'un remplissage. Si elles ne sont pas liées, chaque face travaille seule. La page ne sait pas le voir : percez ou sondez.

### Un plancher qui a fléchi

- **Une dalle en béton** porte presque toujours sur l'arête dès qu'elle a pris une flèche visible. Choisissez « plancher fléchi ».
- **Des solives en bois** s'écrasent en travers et répartissent mieux. Le choix « plancher fléchi » est alors prudent.
- **Un mur mince, au dernier étage,** y perd le plus : rien au-dessus ne ramène la charge vers l'axe.

Sur place, cherchez des éclats sous l'arête côté pièce, un jour à l'arrière de l'appui, et une fissure horizontale dehors, au niveau du plancher.

### Un trumeau entre deux fenêtres

Il porte aussi ce qui passe au-dessus des fenêtres. Divisez toute cette charge par la longueur du trumeau, et saisissez cette longueur.

## Ce qu'il faut relever avec soin

- **L'épaisseur**, enduits déduits, à une ouverture ou par un trou.
- **Les fissures, les ventres et les vides** : frapper le mur, tendre un fil à plomb.
- **La hauteur des blocs et l'épaisseur des joints**, les plus petites et les plus grandes, sur un mètre de haut.
- **Le mortier** : s'il se gratte à l'ongle, il est très faible.
- **Les appuis** : ouvrir un empochement pour mesurer la profondeur, et voir l'état du bois ou de l'acier.
- **Les attaches** entre plancher et mur.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

« Chercher un renfort » essaie un appui plus grand sous la poutre, et un plancher posé plus loin dans le mur. L'épaisseur de la platine ou du sommier reste à calculer.

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Appui de la poutre | Platine plus longue ; sommier en béton ; poteau contre le mur |
| Mur en tête ou à mi-hauteur | Appui plus profond du plancher ; moins de charge ; appui intermédiaire |
| Arête écrasée sous le plancher | Étayer et réduire la flèche ; reculer la charge par une semelle centrée ou une bande souple le long de l'arête |
| Élancement | Attacher les planchers au mur ; mur de refend |
| Mur abîmé | Rejointoyer, reprendre ou injecter, après l'avis d'un ingénieur |

## Ce que cette page ne vérifie pas

- Le vent, la poussée des terres, d'une voûte ou d'une charpente, et le séisme.
- Les arcs et les voûtes : voir la page [{onglet:arc}](lien:arc). Un linteau en béton armé a sa propre page, Linteau.
- Un mur libre en haut, ou un plancher qui n'est pas attaché au mur.
- Les saignées, les conduits de cheminée, les murs creux.
- L'eau, le gel et le feu.
- La fondation : voir l'onglet Semelle filante.

Hypothèses : charge d'au-dessus dans l'axe du mur ; mur tenu en haut et en bas ; moment nul au pied ; E = 1 000 f<sub>k</sub>. Les murs de refend ne sont pas comptés, ce qui est prudent.

Sources : EN 1996-1-1:2005, lue en anglais avec ses valeurs conseillées. L'annexe nationale française n'a pas été lue : elle peut changer K et γ<sub>M</sub>. Mortiers anciens : Łątka et Matysek, *Materials*, 2020 ; Matysek et Witkowski, *Materials*, 2025. Classes de chaux : EN 459-1, d'après la fiche 21 de la Mineral Products Association.

## Comment ce calcul est contrôlé

{exemple:n_mur} résultats sont comparés à un second programme, écrit à part. L'écart le plus grand est de {exemple:e_mur} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Quelle résistance prendre pour un mortier de chaux ?

Sans essai, 2 MPa, avec un doute de 1 à 4. Des mesures faites dans des bâtiments anciens de Cracovie donnent 1,4 à 2,9 MPa ; une autre étude, 6 MPa au plus dans les parties d'origine. Une valeur de 4 MPa convient plutôt à un mortier récent de chaux hydraulique : la classe NHL 3,5 donne de 3,5 à 10 MPa, mais en laboratoire.

### Le mur est fissuré. Puis-je quand même calculer ?

Le calcul s'affiche, mais la page ne dira jamais « vérifié ». Une fissure veut dire que le mur ne travaille plus comme prévu : il faut d'abord en trouver la cause.

### Pourquoi une charge plus lourde au-dessus peut-elle aider ?

Elle ramène l'effort vers l'axe du mur. C'est pourquoi la page essaie aussi le cas où cette charge est plus faible que prévu.
