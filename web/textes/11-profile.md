---
onglet: "Poutre en profilé"
titre: "Poutre en profilé d'acier"
normes: "Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5)"
chapeau: "Un profilé IPE ou HE sur deux appuis simples : poutre existante, ou renfort posé de mur à mur."
groupes: { geometrie: "Profilé", appuis: "Appuis et maintien", etat: "État relevé", charge: "Charge à étudier", fleches: "Limites de flèche" }
modes: { repartie: "Répartie", pied: "Un pied", machine: "Deux pieds" }
unites: { repartie: "kN/m", pied: "kN", machine: "kN par pied" }
champs:
  L: "Portée"
  h: "Hauteur h"
  b: "Largeur b"
  tw: "Âme tw"
  tf: "Semelle tf"
  r: "Congé r"
  fy: "Limite d'élasticité fy"
  Lc: "Écart entre points tenus"
  la: "Longueur d'appui sur le mur"
  pe: "Épaisseur perdue par la rouille, par face"
  fm: "Flèche mesurée"
  g: "Charge permanente, hors poids du profilé"
  q: "Charge répartie"
  q_autour: "Charge répartie autour"
  Q: "Charge par pied"
  plat: "Longueur de la platine, le long du profilé"
  x: "Du pied de gauche à l'appui gauche"
  c: "Écart entre les deux pieds"
  lT: "Flèche totale : portée divisée par"
  lA: "Flèche ajoutée : portée divisée par"
aides:
  geometrie: "Choisir le profilé remplit ses cotes. Sur place, mesurer h, b et l'épaisseur de la semelle au pied à coulisse : un profilé ancien peut ne pas figurer au catalogue."
  appuis: "Un point tenu empêche la semelle comprimée de partir sur le côté : solive fixée, contreventement, dalle attachée. Un simple contact ne suffit pas."
  etat: "Rouille : épaisseur perdue sur chaque face, écailles enlevées. 0 si l'acier est sain."
  fleches: "L'Eurocode 3 laisse ces limites au projet (7.2.1). 250 et 500 sont celles des onglets de béton armé, reprises ici par cohérence. L'annexe nationale française n'a pas été lue."
listes:
  tenue: { titre: "Semelle comprimée tenue sur le côté", v_libre: "Aux appuis seulement", v_points: "Aux appuis et en quelques points", v_continue: "Sur toute la longueur" }
vues:
  ouvrage:
    titre: "L'ouvrage étudié"
    texte: "Vérifiez que ces coupes ressemblent à ce que vous avez relevé."
    note: "Le plancher porté est dessiné sans préciser son type : dalle, voûtains, bois ou bac acier."
  elev:
    titre: "Élévation"
    texte: "Charges non pondérées, hors charge permanente. En charge concentrée, faites glisser la flèche. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche à cet endroit."
  coupe:
    titre: "Section"
    texte: "Cotes en mm, rouille déduite."
    nom: "{n} ; fy = {f} MPa ; {m} kg/m"
  efforts:
    titre: "Ce que subit le profilé"
    texte: "Moments et tranchants pondérés (ELU) ; déformée sous charges réelles. Moment résistant : déversement compris."
    poutre: "Portée {L} m"
  grandeurs:
    titre: "Propriétés de la section"
    texte: "Calculées d'après les cotes, avec les formules du catalogue ArcelorMittal V2026-3 (pages 176 et 177)."
    section: "Flexion dans le plan de l'âme"
    stabilite: "Stabilité"
    A: "Aire"
    Iy: "Moment d'inertie de flexion"
    Wel: "Module de résistance élastique"
    Wpl: "Module de résistance plastique"
    Av: "Aire de cisaillement"
    classe: "Classe de la section"
    Iz: "Moment d'inertie faible"
    It: "Moment d'inertie de torsion"
    Iw: "Moment d'inertie de gauchissement"
    chi: "Réduction pour déversement"
  choix:
    titre: "Profilés qui conviennent"
    texte: "Le plus léger de chaque série qui passe toutes les vérifications, flèches comprises, à charge, appuis et nuance identiques."
    serie: "Série"
    profil: "Profilé"
    masse: "Masse"
    taux: "Taux"
    releve: "Étudié"
    aucun: "aucun ne suffit"
    note: "Profilés neufs, sans rouille. Un IPE est plus léger, un HE moins haut et plus stable sur le côté."
legende:
  libre: "croix : semelle comprimée tenue sur le côté, aux appuis"
  points: "croix : semelle comprimée tenue sur le côté"
  continue: "semelle comprimée tenue sur toute la longueur"
resume:
  elancement: "Portée / hauteur"
  profil: "Profilé"
  moment: "Flexion, MEd / Mb,Rd"
  tranchant: "Tranchant, VEd / VRd"
  fleche: "Flèche / limite"
verifs:
  M: "Flexion | 6.2.5 et 6.2.8"
  V: "Effort tranchant | 6.2.6"
  D: "Déversement | 6.3.2.2"
  W: "Âme sous un pied | EN 1993-1-5, 6"
  I: "Âme et flexion ensemble | EN 1993-1-5, 7.2"
  R: "Âme sur l'appui | EN 1993-1-5, 6"
  F: "Flèche totale | 7.2.1"
  A: "Flèche ajoutée | 7.2.1"
chercher:
  page: "Essaie de tenir la semelle comprimée, puis tout le catalogue IPE et HE, dans la même nuance."
  page_rien: "Il faut moins de charge, une portée plus courte ou un appui de plus."
  tenue: "semelle comprimée à tenir sur toute la longueur"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  cotes: "Ces cotes ne forment pas un profilé : vérifier h, b, les épaisseurs, le congé et la rouille."
  ecart: "Les deux pieds sont plus écartés que la portée."
  ramenee: "Avec la position saisie, un pied sort de la portée. Le calcul le ramène sur l'appui : voir les cotes du croquis."
  classe4: "Section de classe 4 : elle se voile avant d'atteindre sa limite élastique. Cette page ne sait pas la vérifier."
  classe3: "Section de classe 3 : elle se voile avant de se plastifier. Le calcul s'arrête à la limite élastique."
  deverse: "Le déversement retire {p} % du moment résistant. Tenir la semelle comprimée entre les appuis serait le renfort le plus simple."
  tenue: "Déversement écarté : à condition que la semelle comprimée soit réellement attachée sur toute la longueur."
  rouille: "Rouille : {p} mm retirés sur chaque face. C'est compté partout de la même façon ; mesurer à l'endroit le plus rongé."
  raidisseur: "L'âme est trop mince sous une charge locale : souder des raidisseurs, ou allonger l'appui ou la platine."
calcul_note: "Charges pondérées par 1,35 et 1,5 (Eurocode 0). γM0 = γM1 = 1,0. Entre parenthèses, l'article de l'EN 1993-1-1."
calcul:
  t1: "1. Charges et efforts"
  poids: "Poids du profilé par mètre"
  moment: "Moment demandé"
  tranchant: "Tranchant demandé"
  t2: "2. Classe de la section (tableau 5.2)"
  epsilon: "Coefficient de nuance"
  semelle: "Semelle comprimée"
  ame: "Âme fléchie"
  classe: "classe"
  t3: "3. Résistance de la section"
  flexion_resistante: "Moment résistant de la section"
  flexion: "Flexion"
  tranchant_resistant: "Tranchant résistant"
  effort_tranchant: "Effort tranchant"
  t4: "4. Déversement (6.3.2.2)"
  tenue: "Semelle tenue en continu"
  critique: "Moment critique élastique"
  elancement: "Élancement réduit"
  reduction: "Coefficient de réduction"
  deversement: "Déversement"
  t5: "5. Âme sous charge locale (EN 1993-1-5)"
  appui: "Âme sur l'appui"
  pied: "Âme sous un pied"
  interaction: "Âme et flexion ensemble"
  t6: "6. Flèches, charges réelles"
  rigidite: "Rigidité"
  totale: "Flèche totale"
  ajoutee: "Flèche ajoutée"
guide:
  - "{renvoi:ch-pp-renforts} : renforcer un plancher à poutrelles"
  - "{renvoi:ch-comp-renforts} : comparer les renforts"
---

Un profilé d'acier porte beaucoup pour son poids. Il sert de poutre, ou de renfort : posé de mur à mur au-dessus d'un plancher fragile, sans le toucher, il lui évite toute charge. La page vérifie un profilé IPE ou HE posé sur deux appuis simples.

L'acier plie avant de rompre, mais une poutre mince a deux faiblesses : partir sur le côté, et s'écraser là où l'on appuie.

## Le calcul, pas à pas

Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture : un HE 300 B de 7,20 m, avec les charges de l'exemple de la poutre en béton armé. Les vôtres sont dans « Note de calcul ».

### 1. Les efforts

[formule] Charge permanente, hors poids du profilé | g = e h γ<sub>béton</sub>, e étant la largeur de plancher portée et h l'épaisseur de la dalle

[formule] Charge répartie | q = e × charge d'exploitation du plancher, en kN/m²

[formule] Poids du profilé par mètre | g<sub>profilé</sub> = γ A, avec γ = 77 kN/m³, le poids volumique de l'acier

[formule] Moment demandé | M<sub>Ed</sub> = (1,35 g + 1,5 q) L² / 8

[formule] Tranchant demandé | V<sub>Ed</sub> = (1,35 g + 1,5 q) L / 2

[exemple] Les charges sont celles d'une mezzanine, poutres tous les 3 m. Dalle nue de 16 cm : g = 3 × 0,16 × 25 = **12 kN/m**. Cartons stockés, pesés à 2,5 kN/m² : q = 3 × 2,5 = **7,5 kN/m**. Chape et revêtement ne sont pas comptés ici : ajoutez les vôtres à g. Le profilé pèse {exemple:ac_g} kN/m. M<sub>Ed</sub> = **{exemple:ac_M} kN·m** ; V<sub>Ed</sub> = **{exemple:ac_V} kN**.

### 2. La section peut-elle se plastifier ?

Une plaque mince et comprimée se voile. L'Eurocode 3 range les sections en quatre classes, d'après la minceur c/t de la semelle et de l'âme. En classe 1 ou 2, toute la section travaille à sa limite ; en classe 3, le calcul s'arrête quand le bord atteint cette limite.

[formule] Coefficient de nuance | ε = √(235 / f<sub>y</sub>)

[formule] Semelle comprimée | c / t<sub>f</sub> comparé à 9 ε, 10 ε et 14 ε

[formule] Âme fléchie | c / t<sub>w</sub> comparé à 72 ε, 83 ε et 124 ε

[exemple] Semelle : {exemple:ac_cs} ; âme : {exemple:ac_ca}. Section de **classe {exemple:ac_cl}**.

### 3. La section résiste-t-elle ?

[formule] Moment résistant de la section | M<sub>c,Rd</sub> = W<sub>pl,y</sub> f<sub>y</sub> en classe 1 ou 2, W<sub>el,y</sub> f<sub>y</sub> en classe 3

[formule] Tranchant résistant | V<sub>pl,Rd</sub> = A<sub>v</sub> f<sub>y</sub> / √3

[exemple] Flexion : {exemple:ac_M} / {exemple:ac_Mc} = **{exemple:ac_tM}**. Tranchant : {exemple:ac_V} / {exemple:ac_Vpl} = **{exemple:ac_tV}**.

Si le tranchant dépasse la moitié de sa résistance, le moment résistant est réduit (6.2.8).

### 4. Part-elle sur le côté ?

La semelle comprimée peut fuir latéralement en tournant : c'est le déversement. Le risque croît avec la distance entre points tenus. Il est plus fort quand la charge est posée sur le dessus, ce que la page suppose toujours.

[formule] Moment critique élastique | M<sub>cr</sub>, moment qui ferait déverser une poutre parfaite, d'après I<sub>z</sub>, I<sub>t</sub>, I<sub>w</sub> et la longueur libre

[formule] Élancement réduit | λ<sub>LT</sub> = √(W<sub>y</sub> f<sub>y</sub> / M<sub>cr</sub>)

[formule] Coefficient de réduction | χ<sub>LT</sub> = 1 / (Φ + √(Φ² − λ<sub>LT</sub>²)), avec Φ = 0,5 (1 + α<sub>LT</sub> (λ<sub>LT</sub> − 0,2) + λ<sub>LT</sub>²)

[formule] Déversement | M<sub>Ed</sub> / (χ<sub>LT</sub> M<sub>c,Rd</sub>)

[exemple] M<sub>cr</sub> = {exemple:ac_Mcr} kN·m ; λ<sub>LT</sub> = {exemple:ac_la} ; χ<sub>LT</sub> = {exemple:ac_chi}. Taux : **{exemple:ac_tD}**.

Entre deux points tenus, la page prend un moment uniforme, ce qui est prudent.

### 5. L'âme s'écrase-t-elle ?

Sous un pied et sur les appuis, la charge passe dans l'âme sur une courte longueur. Elle peut s'y écraser ou s'y voiler.

[formule] Âme sur l'appui | F<sub>Ed</sub> / (χ<sub>F</sub> l<sub>y</sub> t<sub>w</sub> f<sub>y</sub>), l<sub>y</sub> étant la longueur d'âme qui travaille

[formule] Âme et flexion ensemble | η<sub>2</sub> + 0,8 η<sub>1</sub> ≤ 1,4, sous un pied

[exemple] Sur l'appui : {exemple:ac_V} / {exemple:ac_R} = **{exemple:ac_tR}**.

### 6. Plie-t-elle trop ?

[formule] Flèche totale | 5 (g + q) L⁴ / (384 E I<sub>y</sub>), au plus L / 250

[formule] Flèche ajoutée | la même, sous q seule, au plus L / 500

[exemple] Totale : {exemple:ac_f} mm pour {exemple:ac_f250}. Ajoutée : {exemple:ac_a} mm pour {exemple:ac_a500}.

### 7. Le verdict

On garde le taux le plus élevé.

[exemple] HE 300 B de 7,20 m : **taux de travail de {exemple:ac_tp} %** ({exemple:ac_t}), par le déversement ; le profilé accepterait **{exemple:ac_adm} kN/m** au lieu de 7,5.

[voir] Au centre : « Profilés qui conviennent ».

## Cas particuliers

### Un renfort de mur à mur

Deux profilés, un sous chaque file de pieds, portent la machine sans charger le plancher. Il faut les caler sur les murs et garder un vide sous eux, plus grand que leur flèche. Choisissez « Deux pieds » pour vérifier l'un d'eux. Le mur doit supporter la réaction : la page ne le vérifie pas.

### Un profilé posé sur le plancher

S'il s'appuie sur les poutrelles, il ne travaille plus de la même façon : voir l'onglet Longrine de répartition.

### Un acier ancien

La nuance ne se lit pas à l'œil. Sans document ni essai, choisissez « Autre » et saisissez une valeur prudente, puis faites essayer un prélèvement. Un acier ancien peut aussi mal se souder.

## Ce qu'il faut relever avec soin

- **Les cotes** : hauteur, largeur, épaisseurs de la semelle et de l'âme, au pied à coulisse, écailles de rouille enlevées.
- **Les appuis** : longueur posée sur le mur, état de la maçonnerie dessous.
- **Ce qui tient la semelle du haut** : solives, attaches, contreventement.
- **La rouille**, surtout dans les murs humides et sur les appuis.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Déversement | Tenir la semelle comprimée entre les appuis |
| Âme sous charge locale | Platine plus longue ; raidisseurs soudés |
| Flexion ou flèche | Alléger ; second profilé à côté ; appui intermédiaire |

## Ce que cette page ne vérifie pas

- Une poutre continue : voir la page [{onglet:continue}](lien:continue). Une poutre encastrée, un porte-à-faux, un effort normal, la torsion.
- Les assemblages, les soudures et les trous de boulons : voir la page [{onglet:assemblage}](lien:assemblage).
- Le mur sous l'appui.
- La fatigue, les vibrations, l'incendie.

Hypothèses : appuis simples, qui empêchent le profilé de se coucher ; charges appliquées sur la semelle du haut et dans l'axe de l'âme ; E = 210 000 MPa, G = 81 000 MPa ; γ<sub>M0</sub> = γ<sub>M1</sub> = 1,0, valeurs recommandées par l'Eurocode. L'annexe nationale française n'a pas été lue en entier : elle peut les modifier.

Sources : EN 1993-1-1:2005 ; EN 1993-1-5:2006 ; catalogue ArcelorMittal V2026-3.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_acier} résultats sont comparés : propriétés des 90 profilés aux valeurs imprimées du catalogue, moment critique au document NCCI SN003b et à un calcul par différences finies, vérifications à un second programme. L'écart le plus grand est de {exemple:e_acier} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### HEB 300 ou HE 300 B ?

C'est le même profilé. HE 300 B est la désignation du catalogue ; HEB 300 est l'usage courant.

### IPE ou HE ?

À poids égal, un IPE est plus haut, donc plus raide. Un HE est plus large : il tient mieux sur le côté et sous les charges locales, et passe là où la hauteur manque.

### Pourquoi la flèche limite-t-elle souvent ?

L'acier est très résistant, mais une pièce élancée plie avant d'atteindre sa résistance. Prendre un acier S355 au lieu de S235 augmente la résistance, pas la raideur.
