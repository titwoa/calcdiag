---
onglet: "Arc, voûte"
titre: "Arc ou voûte en maçonnerie"
normes: "Eurocode 0 (EN 1990) ; Eurocode 6 (EN 1996-1-1) ; calcul à la rupture"
chapeau: "Un arc de pierre ou de brique tient tant que la poussée reste dans son épaisseur. Et ce qui le porte doit résister à cette poussée."
groupes: { arc: "L'arc", dessus: "Au-dessus", maconnerie: "Maçonnerie de l'arc", culee: "Ce qui retient la poussée", tirant: "Tirant", charge: "Charge à étudier" }
modes: { repartie: "Charge répartie", ponctuelle: "Avec une charge concentrée" }
unites: { repartie: "kN/m²", ponctuelle: "kN" }
champs:
  L0: "Ouverture"
  f0: "Hauteur sous clé, au-dessus des naissances"
  e: "Épaisseur de l'arc"
  b: "Largeur étudiée"
  hr: "Remblai au-dessus de la clé"
  gm: "Poids de la maçonnerie"
  gr: "Poids du remblai"
  fb: "Résistance des briques ou des pierres fb"
  fm: "Résistance du mortier fm"
  fk: "Résistance de la maçonnerie fk"
  gM: "Coefficient de sécurité γM"
  B: "Épaisseur du mur ou de la culée"
  Hc: "Hauteur du mur, du pied aux naissances"
  Ns: "Charge permanente posée sur le mur, dans son axe"
  fv0: "Adhérence du mortier fvk0"
  ot: "Diamètre du tirant"
  nt: "Écart entre tirants"
  fyt: "Limite d'élasticité du tirant"
  g: "Sol, revêtement"
  q: "Charge d'exploitation"
  Q: "Charge concentrée"
  xq: "De la naissance de gauche à cette charge"
aides:
  arc: "Pour une voûte longue en berceau, étudier une bande de 1 m. Pour un arc de porte, sa vraie largeur. L'épaisseur est celle de l'arc seul, sans le remblai."
  dessus: "Remblai : terre, gravats ou béton maigre, compté comme un poids. La page ne compte pas qu'il aide l'arc."
  maconnerie: "Mortier ancien : voir les mesures citées dans la page Mur ; sans essai, prendre une valeur basse. Un mortier dégarni ne compte pas."
  culee: "Charge sur le mur : ce que l'étage du dessus apporte à coup sûr. Elle aide le mur à résister : ne pas la surestimer. Adhérence : 0,10 MPa pour un mortier faible, 0 pour un mortier abîmé."
  tirant: "Fer ancien : cette limite vient d'un essai. Mesurer le plus petit diamètre, souvent près du mur."
  charge: "La charge répartie est essayée sur tout l'arc, puis sur une seule moitié : c'est souvent la moitié qui est la pire."
listes:
  sain: { titre: "État de l'arc", v_oui: "Régulier, joints pleins, sans fissure ouverte", v_non: "Déformé, fissuré, pierres descendues" }
  matiere: { titre: "Maçonnerie", v_brique: "Briques pleines", v_pierre: "Pierres de taille", v_connue: "Moellons, ou résistance connue par un essai" }
  appui: { titre: "La poussée est reprise par", v_culee: "Un mur ou une culée", v_tirant: "Un tirant en acier", v_autre: "Autre chose : non vérifié ici" }
cas:
  lourd: "poids × 1,35"
  leger: "poids × 1,0"
  sans: "sans charge"
  partout: "charge partout"
  moitie: "charge sur une moitié"
  pied: "charge concentrée"
vues:
  elev:
    titre: "La ligne de poussée"
    texte: "À l'échelle, pour le cas le plus défavorable. En charge concentrée, faites glisser la flèche."
    ligne: "ligne de poussée : le chemin des forces"
    remblai: "remblai, compté comme un poids"
    cas: "cas affiché : {c}"
  lescas:
    titre: "Tous les cas de charge"
    texte: "Épaisseur nécessaire : la bande la plus étroite qui contient la poussée et la maçonnerie écrasée autour d'elle."
    cas: "Cas"
    pousse: "Poussée"
    epaisseur: "Épaisseur nécessaire / réelle"
    taux: "Taux"
    bornes: "Cas le plus défavorable : l'arc tient en équilibre pour toute poussée entre {a} et {b}. La page retient celle qui se loge le mieux dans l'épaisseur."
resume:
  poussee: "Poussée sur chaque appui, au plus"
  epaisseur: "Épaisseur nécessaire / réelle"
  culee: "Mur : pied ; glissement"
  tirant: "Tirant : effort / résistance"
verifs:
  L: "Poussée dans l'épaisseur de l'arc | équilibre, EC6 6.1.1"
  C: "Pied du mur : écrasement et bascule | EC6, 6.1.2"
  S: "Glissement au pied du mur | EC6, 6.2 et 3.6.2"
  T: "Tirant | EC3-1-1, 6.2.3"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  fleche: "La hauteur sous clé ne peut pas dépasser la moitié de l'ouverture : la page calcule des arcs de cercle, du plein cintre à l'arc plat."
  epais: "L'arc est plus épais que la moitié de son ouverture : ce n'est plus un arc."
  poussee_libre: "Poussée de {h} kN/m sur chaque appui, majorée : rien ne vérifie ici ce qui la retient."
  tirant: "Tirant : ses ancrages et le mur derrière les plaques ne sont pas vérifiés."
  plat: "Arc très plat : sa poussée est forte, et un écartement de quelques millimètres des appuis suffit à le faire descendre."
  charge_culee: "La charge posée sur le mur l'aide à résister. Vérifiez qu'elle y sera toujours, même pendant des travaux."
  moellons: "Résistance de la maçonnerie saisie à la main : elle doit venir d'un essai ou d'un ingénieur."
  ramenee: "La charge sort de l'arc : elle est ramenée au bord."
calcul_note: "Combinaisons : poids × 1,35 ou × 1,0, charges × 1,5. L'arc est coupé en 40 morceaux ; chaque joint doit contenir l'effort qui le traverse, avec assez de maçonnerie comprimée autour."
calcul:
  t1: "1. Géométrie et poids"
  rayon: "Rayon du dessous de l'arc"
  angle: "Demi-angle"
  poids: "Poids permanent, non majoré"
  poids_methode: "arc, remblai et revêtement, morceau par morceau"
  t2: "2. Maçonnerie (EN 1996-1-1, 3.6.1.2)"
  fk: "Résistance de la maçonnerie"
  fk_connue: "Résistance saisie"
  fd: "Résistance de calcul"
  t3: "3. Ligne de poussée"
  combinaison: "Cas le plus défavorable"
  pire: "le taux le plus élevé de tous les cas"
  poussee: "Poussée horizontale"
  poussee_methode: "celle qui demande la plus petite épaisseur"
  demi: "Demi-épaisseur nécessaire"
  t4: "4. Mur ou culée"
  culee_poids: "Poids du mur"
  culee_ecart: "Écart de l'effort au pied"
  culee_base: "Pied du mur"
  glissement: "Glissement"
  t5: "4. Tirant"
  tirant: "Tirant"
guide:
  - "{renvoi:ch-pp-murs} : les charges dans un mur"
---

Un arc ne travaille pas en flexion : ses pierres se serrent les unes contre les autres. La charge suit un chemin courbe, la ligne de poussée. Tant qu'une telle ligne tient dans l'épaisseur, l'arc tient.

En échange, l'arc pousse sur ses appuis. Beaucoup de voûtes tombent parce que le mur s'est écarté, non parce que l'arc a cédé.

## Le calcul, pas à pas

Les nombres sont ceux de l'exemple affiché à l'ouverture. Les vôtres sont dans « Note de calcul ».

### 1. Le poids

L'arc porte son poids, celui du remblai et celui du sol. Un arc aime être chargé régulièrement.

[formule] Rayon du dessous de l'arc | R<sub>i</sub> = (L<sub>0</sub>² / 4 + f<sub>0</sub>²) / (2 f<sub>0</sub>)

### 2. Chercher la ligne de poussée

Il en existe une infinité. Il suffit d'en trouver une qui tient dans l'épaisseur : c'est le théorème statique du calcul à la rupture. La page cherche celle qui demande la plus petite épaisseur.

[formule] Demi-épaisseur nécessaire | |e<sub>i</sub>| + N<sub>i</sub> / (2 b f<sub>d</sub>), au joint le plus défavorable

Le second terme compte la maçonnerie qui s'écrase : la poussée ne peut pas passer juste sur le bord.

[exemple] Épaisseur nécessaire : {exemple:ar_e} cm sur 33. Taux : **{exemple:ar_tL}**.

### 3. La poussée sur les appuis

[exemple] L'arc pousse de **{exemple:ar_H} kN par mètre** sur chaque mur.

### 4. Le mur ou le tirant

La poussée cherche à faire basculer et glisser le mur. Son poids, et ce qu'il porte, le retiennent.

[formule] Glissement | H ≤ (f<sub>v0</sub> l<sub>c</sub> b + 0,4 N) / γ<sub>M</sub>

[exemple] Pied du mur : taux {exemple:ar_tC} ; glissement : **{exemple:ar_tS}**.

## Cas particuliers

### Une charge sur une moitié

Elle déplace la ligne de poussée bien plus qu'une charge partout. La page l'essaie toujours.

### Plusieurs voûtes côte à côte

Les poussées de deux voûtes égales s'annulent sur le mur du milieu, si elles sont chargées pareil. Restent les murs du bout. Si l'on démolit une voûte, l'autre pousse seule.

### Une voûte fissurée

Des fissures fines à la clé et aux reins sont normales : l'arc s'est adapté à un petit écartement. Si elles s'ouvrent encore, ou si l'arc est déformé, choisissez « Déformé » : la page ne conclut plus.

## Ce qu'il faut relever avec soin

- **L'épaisseur réelle de l'arc**, par un sondage à la clé. Un parement épais peut cacher un arc mince.
- **La forme**, par un relevé en cinq points au moins : un arc aplati à la clé est un signal.
- **Le remblai** : sa nature et sa hauteur.
- **L'aplomb des murs**, et les fissures le long des naissances.
- **Les tirants** : présence, rouille, tension.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

Étayer sur cintre avant de toucher à une voûte. Ne jamais enlever le remblai d'un seul côté.

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Épaisseur de l'arc | Répartir la charge par une dalle ; rejointoyer ; contre-arc au-dessus |
| Pied du mur ou glissement | Tirants aux naissances ; contrefort ; charge ajoutée sur le mur |
| Tirant | Tirants ajoutés ; remplacement, l'un après l'autre |

## Ce que cette page ne vérifie pas

- Les arcs brisés, en anse de panier, les voûtes d'arêtes, les coupoles et les arcs biais.
- Le glissement d'une pierre sur l'autre dans l'arc, possible près des naissances d'un plein cintre.
- L'effet d'un appui qui s'écarte ou s'enfonce.
- Le mur au-dessus de son pied, son flambement, sa fondation et le sol.
- L'ancrage des tirants, et l'arrachement du mur derrière les plaques.
- L'eau, le gel, les vibrations, la circulation de véhicules et le séisme.
- Les ponts : leurs charges et leurs règles sont différentes.

Hypothèses : arc de cercle d'épaisseur constante ; maçonnerie sans résistance à la traction ; joints dirigés vers le centre ; remblai compté comme un poids vertical, sans poussée ; charge concentrée non étalée par le remblai, ce qui est prudent ; mur vertical, en maçonnerie du même poids que l'arc. Le mur est vérifié avec la poussée qui convient le mieux à l'arc.

Sources : calcul à la rupture, théorème statique, appliqué aux arcs en maçonnerie ; EN 1996-1-1:2005 pour les résistances, lue en anglais avec ses valeurs conseillées ; annexe nationale non lue. La limite 0,065 f<sub>b</sub> du cisaillement (3.6.2) n'est pas contrôlée : elle est loin d'être atteinte dans un mur courant.

## Comment ce calcul est contrôlé

{exemple:n_arc} résultats sont comparés à un second programme, qui cherche la ligne de poussée avec une autre méthode. L'écart le plus grand est de {exemple:e_arc} %. Un plein cintre sous son seul poids redonne aussi l'épaisseur minimale publiée : 10,75 % du rayon moyen. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi un arc ancien, sans calcul, tient-il depuis des siècles ?

Parce que sa forme est bonne. La résistance de la pierre compte peu : c'est la géométrie qui décide. Tant que la forme et les appuis ne changent pas, l'arc tient.

### Peut-on supprimer un tirant qui gêne ?

Non, pas sans calcul. Il retient souvent toute la poussée. Le couper peut faire tomber la voûte en quelques secondes.
