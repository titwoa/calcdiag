---
onglet: "Assemblages"
titre: "Assemblages d'acier, boulons et soudures"
normes: "Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-8 et EN 1993-1-1) ; guide SCI-BCSA P358"
chapeau: "Des plats boulonnés qu'on tire, l'attache d'une poutre par un plat soudé, un cordon de soudure : qu'est-ce qui lâche en premier ?"
groupes: { charge: "Effort à passer", boulons: "Boulons", plats: "Plats et âme", soudure: "Soudure" }
modes: { traction: "Plats tendus", about: "Bout de poutre", soudure: "Soudure seule" }
unites: { traction: "kN", about: "kN", soudure: "kN" }
champs:
  G: "Effort permanent"
  Q: "Effort d'exploitation"
  n1: "Boulons dans le sens de l'effort"
  n2: "Files de boulons, 1 ou 2"
  e1: "Du bord au premier trou, dans le sens de l'effort e₁"
  p1: "Entre trous, dans le sens de l'effort p₁"
  e2: "Du bord au trou, en travers e₂"
  p2: "Entre files p₂"
  bl: "Largeur des plats"
  t1: "Épaisseur du plat"
  t2: "Épaisseur de l'autre plat, ou des deux couvre-joints ensemble"
  hp: "Hauteur du plat"
  tp: "Épaisseur du plat"
  tw: "Épaisseur de l'âme de la poutre"
  hb: "Hauteur de la poutre"
  jeu: "Jeu entre le bout de la poutre et son support"
  z: "De la soudure au centre des boulons"
  a: "Gorge de la soudure a"
  l: "Longueur d'un cordon"
  nc: "Nombre de cordons"
aides:
  charge: "Pour un bout de poutre : la réaction d'appui, donnée par la page de la poutre. Sans majoration."
  boulons: "La classe est marquée sur la tête du boulon : 4.6, 8.8, 10.9. Sans marque, prendre 4.6. Filetage supposé dans la partie coupée."
  plats: "Les deux pièces ont la même nuance d'acier."
  soudure: "Gorge a : la hauteur du triangle de soudure, soit 0,7 fois son côté. À mesurer avec un calibre."
listes:
  nuance: { titre: "Acier des plats", v_S235: "S235", v_S275: "S275", v_S355: "S355" }
  vis: { titre: "Diamètre", v_14: "M14", v_16: "M16", v_18: "M18", v_20: "M20" }
  clb: { titre: "Classe", v_c46: "4.6", v_c56: "5.6", v_c68: "6.8", v_c88: "8.8", v_c109: "10.9" }
  plans: { titre: "Le boulon est coupé", v_1: "Une fois : deux plats l'un sur l'autre", v_2: "Deux fois : un plat entre deux couvre-joints" }
vues:
  elev:
    titre: "L'assemblage"
    texte: "À l'échelle. Cotes en mm, effort majoré."
    traction: "de face, puis vu de côté, épaisseurs agrandies"
    about: "gris : la pièce qui porte ; bleu : le plat soudé ; clair : l'âme de la poutre ; orange : la soudure"
    soudure: "{n} cordons, gorge {a} mm"
  ruine:
    titre: "Ce qui lâche en premier"
    texte: "Chaque façon de rompre, de la plus proche de sa limite à la plus éloignée. Tirets : la limite."
resume:
  effort: "Effort majoré"
  boulons: "Boulons"
  boulon: "Boulon le plus chargé"
  cordon: "Résistance des cordons"
  decide: "Ce qui décide"
verifs:
  F: "Boulons coupés | EC3-1-8, tableau 3.4"
  P: "Trous ovalisés | EC3-1-8, tableau 3.4 ; P358"
  A: "Plat étiré | EC3-1-1, 6.2.3"
  N: "Plat rompu au droit des trous | EC3-1-1, 6.2.3"
  K: "Bloc arraché | EC3-1-8, 3.10.2"
  G: "Distances entre trous et aux bords | EC3-1-8, tableau 3.3"
  Vg: "Plat coupé | EC3-1-1, 6.2.6"
  Vn: "Plat coupé au droit des trous | EC3-1-8, 3.10.2"
  Vb: "Âme de la poutre coupée | EC3-1-1, 6.2.6"
  Mp: "Plat plié ou déversé | EC3-1-1, 6.2.5 ; P358"
  S: "Soudure | EC3-1-8, 4.5.3.3"
  L: "Longueur du cordon | EC3-1-8, 4.5.1 (2)"
  Z: "Gorge, 3 mm au moins | EC3-1-8, 4.5.2 (2)"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  entier: "Le nombre de boulons ou de cordons doit être entier."
  large: "Les trous et leurs distances aux bords ne tiennent pas dans la largeur du plat."
  haut: "Les trous et leurs distances aux bords ne tiennent pas dans la hauteur du plat."
  plat_haut: "Le plat est plus haut que la poutre."
  rot_epais: "Plat et âme trop épais pour ces boulons : l'attache ne peut pas tourner sans risquer de couper un boulon. L'un des deux doit faire au plus 0,5 fois le diamètre, ou 0,42 en S355."
  rot_bords: "Un trou est à moins de deux diamètres d'un bord : la rotation de l'attache n'est pas démontrée par les essais."
  rot_haut: "Le plat fait moins de 0,6 fois la hauteur de la poutre : il ne l'empêche pas de se tordre sur son appui."
  rot_gorge: "La soudure est moins forte que le plat : elle casserait en premier, sans prévenir. Il faudrait une gorge de 0,5 fois l'épaisseur du plat, 0,6 en S355."
  rot_classe: "Les essais de ces attaches ont été faits avec des boulons 8.8 seulement."
  plat_long: "Plat long : il peut se déverser, c'est compté. Ne pas l'employer si rien ne tient la poutre sur le côté."
  deux: "Il faut au moins deux boulons l'un au-dessus de l'autre : un seul laisserait tourner la poutre."
  bras: "La première file de boulons serait dans la soudure : augmentez la distance de la soudure aux boulons."
  fragile: "Le plat casse au droit des trous avant de s'étirer : rupture sans prévenir. L'Eurocode 3 l'évite en zone sismique."
  haute_resistance: "Boulons 10.9 : le filetage dans la partie coupée réduit leur résistance. C'est compté."
  porteur: "La pièce qui porte le plat, âme de poutre ou poteau, n'est pas vérifiée. Si elle est mince, elle peut se plier."
  longue: "Cordon de plus de 150 fois sa gorge : ses bouts se fatiguent avant son milieu (4.11). Cette réduction n'est pas comptée."
  tourne: "Un seul boulon et deux plats l'un sur l'autre : l'effort est décalé et le plat se soulève. La résistance des trous est réduite, avec des rondelles sous la tête et sous l'écrou."
  releve: "Boulons rouillés, desserrés ou soudures fissurées : ce calcul ne les voit pas. Une soudure ancienne se contrôle par ressuage ou ultrasons."
calcul_note: "Tableaux et articles de l'EN 1993-1-8. γM2 = 1,25 et γM0 = 1,0, valeurs conseillées. Trous courants : 2 mm de plus que le boulon, 1 mm pour un M14."
calcul:
  t1: "1. Effort et boulon"
  effort: "Effort majoré"
  boulon: "Résistance d'un boulon coupé"
  un_plan: "un plan de coupe, filetage compris"
  t2: "2. Les boulons (tableau 3.4)"
  cisaillement: "Boulon le plus chargé"
  pression: "Pression dans les trous"
  trous_plat: "plat"
  trous_ame: "âme"
  excentre: "Moment dû au décalage"
  plus_charge: "Effort du boulon le plus chargé"
  t3: "3. Les plats"
  brute: "Section entière"
  nette: "Section au droit des trous"
  bloc: "Bloc arraché (3.10.2)"
  brute_v: "Plat coupé, section entière"
  nette_v: "Plat coupé, au droit des trous"
  deverse: "Déversement du plat"
  flexion_plat: "Plat plié"
  ame_v: "Âme de la poutre coupée"
  t4: "4. La soudure (4.5.3.3)"
  gorge: "Résistance de la gorge"
  cordon: "Cordons"
  cordon_about: "Cordons du plat"
guide:
  - "{renvoi:ch-db-renforts} : les renforts par profilés"
---

Un assemblage peut céder de plusieurs façons : les boulons se coupent, les trous s'ovalisent, le plat se déchire, un morceau s'arrache. La plus faible décide. La page les essaie toutes.

## Le calcul, pas à pas

### 1. Des plats qu'on tire

[formule] Résistance d'un boulon coupé | F<sub>v,Rd</sub> = α<sub>v</sub> f<sub>ub</sub> A<sub>s</sub> / 1,25

[formule] Pression dans les trous | F<sub>b,Rd</sub> = k<sub>1</sub> α<sub>b</sub> f<sub>u</sub> d t / 1,25

[exemple] Trois boulons M16 de classe 8.8, 100 kN environ : boulon à {exemple:as_tF}, trou à {exemple:as_tP}, plat au droit des trous à **{exemple:as_tN}**.

### 2. Le bout d'une poutre

Un plat est soudé sur la pièce qui porte. L'âme de la poutre y est boulonnée. L'effort est décalé de la soudure : les boulons ne portent pas tous autant.

[formule] Boulon le plus chargé | F = √(F<sub>x</sub>² + (V / n + F<sub>z</sub>)²)

[formule] Pression dans les trous | √((F<sub>x</sub> / F<sub>b,x</sub>)² + (F<sub>z</sub> / F<sub>b,z</sub>)²) ≤ 1

Les deux directions se combinent. Le plat et l'âme de la poutre sont vérifiés tous les deux.

[exemple] Avec un décalage de 60 mm, le boulon le plus chargé reçoit {exemple:as_F} kN, au lieu de {exemple:as_F0} kN sans décalage. Trous : **{exemple:as_Pb}**.

Cette attache doit pouvoir tourner un peu, sinon les boulons ou la soudure cassent. La page prévient quand elle s'écarte des proportions essayées : plat ou âme mince, trous loin des bords, plat assez haut, soudure plus forte que le plat.

### 3. Un cordon de soudure

La page prend la méthode simple de l'Eurocode : la même résistance dans toutes les directions. Elle est prudente.

[formule] Résistance de la gorge | f<sub>vw,d</sub> = f<sub>u</sub> / (√3 β<sub>w</sub> × 1,25)

[exemple] Acier S235 : {exemple:as_fw} MPa sur la gorge.

## Cas particuliers

### Une platine soudée au bout de la poutre

C'est un autre assemblage. La platine est soudée à la poutre, puis boulonnée au poteau. Si elle dépasse les semelles ou si elle est épaisse, elle reprend un moment : les boulons du haut sont tirés. La page ne la calcule pas.

### Des cornières boulonnées

Deux cornières de part et d'autre de l'âme, fréquentes dans l'ancien. Chaque aile a ses propres boulons. La page ne les calcule pas.

### Deux poutres mises bout à bout

Des plats boulonnés sur les semelles et sur l'âme rétablissent la poutre. La page calcule un plat tendu de semelle, pas l'ensemble.

### Un rivet ancien

La page ne connaît que les boulons. Pour des rivets, faire essayer l'acier, et confier le calcul à un ingénieur.

### Un fer ou un acier d'avant 1900

Il se soude mal, ou pas du tout. Faire analyser l'acier avant toute soudure.

## Ce qu'il faut relever avec soin

- **Les marques** sur la tête des boulons, et leur nombre.
- **Les distances** entre trous et aux bords.
- **Les épaisseurs**, rouille enlevée.
- **La gorge des soudures**, leur longueur, leurs fissures.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Boulons | Classe supérieure, à diamètre égal ; boulons ajoutés |
| Trous ou bloc arraché | Plat plus épais ; boulons plus éloignés du bord |
| Plat au droit des trous | Plat plus large ; boulons sur une seule file |
| Soudure | Cordon plus long, puis gorge plus forte |

## Ce que cette page ne vérifie pas

- Les platines d'about et les assemblages qui reprennent un moment.
- La pièce qui porte le plat : âme de poutre, poteau, mur, chevilles.
- Les doubles cornières, et la reconstitution complète d'une poutre coupée.
- Une poutre dont la semelle est grugée au droit de l'assemblage.
- La traction dans les boulons, l'effet de levier et le serrage contrôlé.
- Les rivets, les soudures en bouchon et les soudures à pleine pénétration.
- La fatigue, la rupture fragile par le froid, le feu et le séisme.

Hypothèses : trous ronds normaux ; efforts partagés de façon élastique ; plat du bout de poutre encastré dans la soudure ; soudures en cordons d'angle, sur toute la hauteur du plat et des deux côtés ; bouts de cordon déduits. L'âme de la poutre est comptée sans ses semelles. La réduction du plat coupé (1,27) tient compte du moment dans le plat.

Sources : EN 1993-1-8:2005, tableaux 3.1, 3.3, 3.4 et 4.1, articles 3.6 à 3.12 et 4.5 ; EN 1993-1-1:2005. Lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Bout de poutre : SCI-BCSA, *Joints in steel construction, simple joints to Eurocode 3*, publication P358, édition de 2014, chapitre 5, lu en anglais. Ses exemples résolus sont retrouvés. Il suit l'annexe nationale britannique ; la page garde γM2 = 1,25 partout, ce qui est plus prudent.

## Comment ce calcul est contrôlé

{exemple:n_assemblage} résultats sont comparés à un second programme, écrit à part. L'écart le plus grand est de {exemple:e_assemblage} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Plus de boulons, est-ce toujours mieux ?

Non. Chaque trou en travers affaiblit le plat. Mieux vaut les mettre à la suite, dans le sens de l'effort.

### Peut-on additionner boulons et soudures ?

Non, sauf cas très particulier. La soudure est plus raide : elle prend tout l'effort en premier.
