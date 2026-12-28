---
onglet: "Longrine de répartition"
titre: "Longrine de répartition sur poutrelles"
normes: "Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5) ; résistances données par le fabricant des poutrelles"
chapeau: "Des profilés posés en travers d'un plancher à poutrelles et hourdis, sous les pieds d'une machine, pour partager la charge."
groupes: { longrine: "Longrines", plancher: "Plancher", fabricant: "Valeurs du fabricant, par poutrelle", charge: "Charge à étudier" }
modes: { machine: "Machine à 4 pieds, 2 longrines", paire: "2 pieds, 1 longrine", pied: "Un pied" }
unites: { machine: "kN par pied", paire: "kN par pied", pied: "kN" }
parties: { poutrelle: "Poutrelle la plus chargée", longrine: "Longrine" }
champs:
  L: "Portée des poutrelles"
  chi: "Entraxe des poutrelles"
  ht: "Hauteur totale"
  hf: "Dalle de compression"
  Pm: "Poids du plancher nu"
  grev: "Poids du revêtement"
  fck: "Béton coulé sur place, fck"
  age: "Âge du plancher"
  MRdu: "MRd,u"
  Mfic: "Mfi,c"
  Mfiqp: "Mfi,qp"
  I: "Inertie I"
  Vwu: "Vwu"
  Vcu: "Vcu"
  Vpu: "Vpu"
  Lr: "Longueur des longrines"
  h: "Hauteur h"
  b: "Largeur b"
  tw: "Âme tw"
  tf: "Semelle tf"
  r: "Congé r"
  fy: "Limite d'élasticité fy"
  pe: "Épaisseur perdue par la rouille, par face"
  q: "Charge répartie"
  q_autour: "Stockage autour"
  Q: "Charge par pied"
  plat: "Côté de la platine"
  a: "Écart entre les deux longrines"
  c: "Écart entre les pieds d'une longrine"
  y: "Centre de la charge, depuis le mur gauche"
  psi2: "Part de longue durée ψ₂"
aides:
  longrine: "Posées en travers des poutrelles, une sous chaque file de pieds, la machine au milieu de leur longueur."
  fabricant: "Liste : DTA KP1 n° 3.1/18-957_V4, tableau 3, page 24, entrevous béton. Pour une autre poutrelle, lire le document valable à la date de construction ({renvoi:f-identifier})."
  charge: "La machine reste en place : elle compte entière dans la charge de longue durée."
listes:
  talon: { titre: "Talon des poutrelles", v_sain: "Sain", v_abime: "Fissuré, éclaté ou rouillé" }
choix:
  titre: "Poutrelle identifiée"
  montage: "montage"
  autre: "Autre poutrelle : saisir ses valeurs"
  inconnue: "Poutrelle inconnue"
inconnue: >-
  <h2>Verdict impossible</h2><p class="alerte">Sans les valeurs du fabricant, on ne peut pas conclure. Deux poutrelles de même hauteur peuvent avoir des résistances très différentes.</p><h3>Que faire ?</h3><p>1. Relever la forme du talon, l'entraxe, les entrevous et tout marquage, puis interroger les fabricants et le CSTB.</p><p>2. Garder l'usage d'origine, sans rien ajouter.</p><p>3. Porter la charge nouvelle de mur à mur, sans toucher aux poutrelles.</p><p>Ne pas faire d'essai de chargement : la rupture peut être brutale.</p><p class="aide">Détail : {renvoi:f-inconnue}.</p>
talon_abime: >-
  <h2>Verdict impossible</h2><p class="alerte">Poutrelle abîmée : les valeurs du fabricant ne valent plus. Ne rien ajouter sur ce plancher.</p><h3>Que faire ?</h3><p>1. Décharger la zone et interdire le passage dessous si des morceaux se détachent.</p><p>2. Étayer, sur avis d'un ingénieur structure.</p><p>3. Chercher la cause : eau, choc, percement.</p>
vues:
  plan:
    titre: "Vue en plan"
    glisser: "Faites glisser les longrines le long des poutrelles. En travers, la machine est centrée sur une poutrelle ou entre deux : la page garde le plus défavorable."
    texte: ""
  coupe:
    titre: "Coupe le long d'une longrine"
    texte: "En bleu : ce que reçoit chaque poutrelle, en kN, poids de la longrine compris. Profilé, poutrelles et dalle : schéma, sans échelle en hauteur."
    partage: "{n} poutrelles travaillent. La plus chargée reçoit {r} kN par longrine, soit {p} % ; {d}."
    dessus: "machine centrée sur une poutrelle"
    entre: "machine centrée entre deux poutrelles"
  longueurs:
    titre: "Quelle longueur donner aux longrines ?"
    texte: "Taux de la poutrelle la plus chargée, flèche comprise, pour le même profilé et la même charge."
    axe: "Taux de la poutrelle"
    lignes: "longueur des longrines ; dessous, nombre de poutrelles qui travaillent"
    suffit: "À partir de {l} m environ, les poutrelles tiennent."
    aucune: "Allonger ne suffit pas : au-delà de quelques mètres, le profilé plie et les poutrelles éloignées ne reçoivent presque plus rien. Il faut un profilé plus raide, moins de charge, ou des profilés portés par les murs (onglet Poutre en profilé)."
  efforts:
    titre: "Ce que subit la poutrelle la plus chargée"
    texte: "Moment et tranchant pondérés (ELU) ; déformée ajoutée, fluage compris."
    poutrelle: "Une poutrelle (portée {L} m)"
legende: { mur: "mur porteur", poutrelle: "poutrelle, d'autant plus foncée qu'elle est chargée", longrine: "longrine" }
resume:
  longrine: "Longrines"
  reaction: "Poutrelle la plus chargée, par longrine"
  avec: "Taux de la poutrelle"
  sans: "Taux sans longrine"
  moment: "Flexion de la longrine"
verifs:
  M: "Flexion | MRd,u du fabricant"
  V: "Effort tranchant | plus petit de Vwu, Vcu, Vpu"
  S: "Traction en service, charge entière | Mfi,c du fabricant"
  P: "Traction en service, longue durée | Mfi,qp du fabricant"
  F: "Flèche ajoutée | L/500"
  H: "Flexion et déversement du profilé | EN 1993-1-1, 6.3.2.2"
  C: "Effort tranchant du profilé | EN 1993-1-1, 6.2.6"
  W: "Âme sous un pied | EN 1993-1-5, 6"
chercher:
  page: "Essaie tout le catalogue IPE et HE, et des longueurs jusqu'à 12 m. Essaie aussi de rapprocher la machine d'un mur, et de la porter par des profilés de mur à mur qui ne touchent pas le plancher."
  page_rien: "Il faut moins de charge par pied, ou un autre emplacement."
  mur: "Profilés de mur à mur"
  mur_nom: "de mur à mur"
  deplacer: "Machine centrée à {y} m du mur gauche"
  deplacer_detail: "déplacée de {d} m, longrines inchangées"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  cotes: "Ces cotes ne forment pas un profilé : vérifier h, b, les épaisseurs, le congé et la rouille."
  hauteur: "La hauteur totale comprend la dalle de compression : elle doit la dépasser."
  ecart: "Les deux longrines sont plus écartées que la portée des poutrelles."
  pieds: "Les pieds sont plus écartés que la longueur de la longrine."
  courte: "Longrine trop courte : elle doit s'appuyer sur au moins deux poutrelles, soit deux entraxes."
  classe4: "Section de classe 4 : elle se voile avant d'atteindre sa limite élastique. Cette page ne sait pas la vérifier."
  ramenee: "La position saisie sort du plancher : la charge est ramenée au bord."
  fissure: "La traction dépasse la limite du fabricant : la poutrelle peut se fissurer, et la vraie flèche dépasser la valeur affichée."
  souleve: "Le profilé ne touche que {n} poutrelles sur {m} : aux bouts, il se soulève. L'allonger encore n'apporte rien."
  mur: "La longrine partage la charge, mais pas assez. Des profilés posés de mur à mur, sans toucher le plancher, ne le chargeraient plus : voir l'onglet Poutre en profilé."
  rouille: "Rouille : {p} mm retirés sur chaque face du profilé."
  calage: "Le partage suppose un contact réel avec chaque poutrelle : poser la longrine sur un lit de mortier, au droit des poutrelles, jamais entre deux sur la dalle mince."
calcul_note: "Méthode : {renvoi:ch-pp-renforts}, étendue à une machine qui n'est pas au milieu de la portée. Résistances des poutrelles : document du fabricant. Profilé : Eurocode 3."
calcul:
  t1: "1. Raideurs"
  raideur: "Raideur d'une poutrelle, sous une longrine"
  rigidite: "Rigidité de la longrine"
  poids: "Poids de la longrine"
  t2: "2. Partage entre les poutrelles"
  equilibre: "Somme des réactions d'une longrine"
  reaction: "Réactions de la poutrelle la plus chargée"
  dessus: "le plus défavorable : machine centrée sur une poutrelle"
  entre: "le plus défavorable : machine centrée entre deux poutrelles"
  t3: "3. La poutrelle la plus chargée"
  moment: "Flexion de la poutrelle"
  tranchant: "Effort tranchant de la poutrelle"
  entiere: "Service, charge entière"
  longue: "Service, longue durée"
  retrait: "Retrait à venir de la dalle"
  fleche: "Flèche ajoutée"
  sans: "Pour comparer : sans longrine"
  t4: "4. La longrine"
  flexion: "Flexion et déversement du profilé"
  cisaillement: "Effort tranchant du profilé"
  ame: "Âme sous un pied"
guide:
  - "{renvoi:ch-pp-renforts} : les renforts d'un plancher à poutrelles"
  - "{renvoi:ch-comp-renforts} : comparer les renforts"
  - "{renvoi:f-valeurs} : lire les valeurs du fabricant"
---

Dans un plancher à poutrelles et hourdis, la dalle est trop mince pour partager une charge lourde : un pied de machine charge presque une seule poutrelle. Une longrine, c'est-à-dire un profilé raide posé en travers, répartit ce pied sur plusieurs poutrelles.

Le partage n'est jamais égal. Le profilé plie un peu, et les poutrelles du milieu reçoivent toujours plus que celles des bouts. La page calcule ce partage, puis vérifie la poutrelle la plus chargée et le profilé.

## Le calcul, pas à pas

Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture : une machine de 4 × 20 kN sur deux HE 300 B de 6,60 m. Les vôtres sont dans « Note de calcul ».

### 1. Les raideurs

Chaque poutrelle s'enfonce comme un ressort sous la longrine. Plus on est près d'un mur, plus ce ressort est raide.

[formule] Raideur d'une poutrelle, sous une longrine | k = 3 E<sub>cm</sub> I L / (y² (L − y)²)

[formule] Rigidité de la longrine | E I<sub>y</sub> du profilé

[exemple] Poutrelle : E<sub>cm</sub> I = {exemple:lo_EIp} kN·m². Longrine : E I<sub>y</sub> = {exemple:lo_EIl} kN·m², soit {exemple:lo_rap} fois plus.

La page prend la poutrelle non fissurée et sans fluage : plus raide, elle partage moins, ce qui est prudent. Avec deux longrines, elle compte aussi l'effet de l'une sur l'autre.

### 2. Le partage

La longrine est calculée comme une poutre posée sur ces ressorts, sans y être attachée. Une poutrelle dont le profilé se décolle ne compte plus.

[formule] Somme des réactions d'une longrine | pieds + poids de la longrine

[formule] Réactions de la poutrelle la plus chargée | R<sub>max</sub>, la plus grande des réactions, la machine étant centrée sur une poutrelle ou entre deux

[exemple] Une longrine porte 2 × 20 kN et son poids, {exemple:lo_g} kN. {exemple:lo_n} poutrelles travaillent ; la plus chargée reçoit **{exemple:lo_R} kN** par longrine, au lieu de 20.

[voir] Au centre : « Coupe le long d'une longrine ».

### 3. La poutrelle la plus chargée

Elle porte sa bande de plancher, le stockage autour, et une réaction sous chaque longrine. Les vérifications sont celles de l'onglet Plancher poutrelles-hourdis.

[formule] Flexion de la poutrelle | M<sub>Ed</sub> / M<sub>Rd,u</sub>, avec 1,35 g et 1,5 R

[formule] Service, longue durée | M<sub>qp</sub> / M<sub>fi,qp</sub>, la machine comptée entière

[formule] Retrait à venir de la dalle | courbure ε<sub>reste</sub> χ h<sub>f</sub> e / I, puis flèche = courbure × L² / 8

[exemple] Flexion : {exemple:lo_M} / {exemple:lo_MR} = **{exemple:lo_tM}**. Longue durée : {exemple:lo_Mq} / {exemple:lo_Mqp} = **{exemple:lo_tP}**. Sans longrine, le taux serait de {exemple:lo_nu}.

### 4. La longrine

[formule] Flexion et déversement du profilé | 1,5 M / (χ<sub>LT</sub> W f<sub>y</sub>), sur toute la longueur du profilé

[formule] Âme sous un pied | 1,5 Q / (χ<sub>F</sub> l<sub>y</sub> t<sub>w</sub> f<sub>y</sub>)

[exemple] Flexion du profilé : **{exemple:lo_tH}**. Il est choisi pour sa raideur, pas pour sa résistance.

### 5. Le verdict

On garde le taux le plus élevé, poutrelle ou longrine.

[exemple] Taux de **{exemple:lo_t}** : la charge est mieux partagée, mais le plancher ne tient pas encore. La page accepterait {exemple:lo_adm} kN par pied.

[voir] Au centre : « Quelle longueur donner aux longrines ? ».

## Cas particuliers

### Quand la longrine ne suffit pas

Allonger le profilé aide d'abord beaucoup, puis presque plus : ses bouts se soulèvent. S'il reste un dépassement, posez les profilés dans l'autre sens, de mur à mur, sans toucher le plancher. Les murs portent alors la machine : voir l'onglet Poutre en profilé.

### Plusieurs machines

Deux machines voisines chargent les mêmes poutrelles. La page n'en étudie qu'une : saisissez le reste dans « Stockage autour », ou faites calculer l'ensemble.

### Une dalle pleine

Une dalle pleine partage déjà la charge par ses aciers en travers. Voir l'onglet Plancher dalle pleine : ce calcul-ci ne lui convient pas.

## Ce qu'il faut relever avec soin

- **La poutrelle**, sa référence et son entraxe : tout repose sur les valeurs du fabricant.
- **La position des poutrelles** sous le revêtement, pour caler la longrine au bon endroit.
- **La planéité du sol** : un vide sous le profilé annule le partage.
- **Le poids et les pieds de la machine**, d'après sa fiche.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Poutrelle | Rapprocher la machine d'un mur ; profilé plus raide ; profilés de mur à mur ; étais ou poutre sous le plancher |
| Longrine | Profilé plus fort ; platine plus longue ou raidisseurs |

## Ce que cette page ne vérifie pas

- L'écrasement local du mortier et de la dalle sous le profilé, entre poutrelles.
- Les murs, les fondations, les vibrations et les chocs de la machine.
- La fixation de la machine sur les profilés et leur maintien en place.
- Une machine posée au bord du plancher, où il y a moins de poutrelles d'un côté.

Hypothèses : poutrelles identiques, sur deux appuis simples ; contact sans attache ; dalle et hourdis comptés sans effet sur le partage ; pour le déversement, moment uniforme sur toute la longueur du profilé.

Sources : méthode du guide ({renvoi:ch-pp-renforts}) ; EN 1993-1-1:2005 ; EN 1993-1-5:2006 ; catalogue ArcelorMittal V2026-3 ; DTA KP1 n° 3.1/18-957_V4.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_longrine} résultats sont comparés à ceux du programme du guide, longueur par longueur, et à un second calcul de poutre sur ressorts. L'écart le plus grand est de {exemple:e_longrine} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi ne pas diviser la charge par le nombre de poutrelles ?

Ce serait vrai avec un profilé parfaitement rigide. Un vrai profilé plie : les poutrelles sous les pieds reçoivent plus que la moyenne.

### Peut-on remplacer le HE 300 B par des madriers de bois ?

Le bois est environ vingt fois moins raide que l'acier, à section égale. Il partage donc beaucoup moins la charge. Cette page ne calcule que des profilés d'acier.
