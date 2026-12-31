---
onglet: "Mur de soutènement"
titre: "Mur de soutènement"
normes: "Eurocode 0 (EN 1990) ; NF P94-281 ; NF P94-261 ; Eurocode 6 (EN 1996-1-1) ; Eurocode 2 (EN 1992-1-1)"
chapeau: "Un mur poids en pierre, ou un mur en béton armé avec semelle et talon : tient-il les terres, et quelle charge peut-on poser derrière lui ?"
groupes: { charge: "Type de mur et charge derrière lui", mur: "Dimensions", terres: "Terres et eau", maconnerie: "Maçonnerie", beton: "Béton et acier", aciers: "Aciers côté tendu", sol: "Sol sous la base" }
modes: { poids: "Mur poids en pierre", console: "Béton armé, avec talon" }
unites: { q: "kN/m² derrière le mur" }
champs:
  q: "Charge sur les terres"
  psi2: "Part de longue durée ψ₂"
  H: "Hauteur, du dessous de la base à la tête"
  et: "Épaisseur en tête"
  B: "Largeur à la base"
  ev: "Épaisseur du voile"
  hs: "Épaisseur de la semelle"
  lp: "Patin, devant le voile"
  lt: "Talon, sous les terres"
  phi: "Angle de frottement des terres φ"
  gt: "Poids des terres"
  beta: "Pente du terrain au-dessus"
  D: "Hauteur de terre devant le mur"
  hw: "Eau derrière le mur, au-dessus de la base"
  gsat: "Poids des terres sous l'eau"
  gm: "Poids de la maçonnerie"
  fb: "Résistance des pierres fb"
  fm: "Résistance du mortier fm"
  fk: "Résistance de la maçonnerie fk"
  gM: "Coefficient de sécurité γM"
  fv0: "Adhérence du mortier fvk0"
  fck: "Béton fck"
  fyk: "Acier fyk"
  c: "Du parement à l'axe des barres"
  ov: "Voile, face aux terres : Ø"
  sv: "Voile : tous les"
  ot: "Talon, dessus : Ø"
  st: "Talon : tous les"
  op: "Patin, dessous : Ø"
  sp: "Patin : tous les"
  phf: "Frottement du sol sous la base"
aides:
  charge: "Charge réelle, non majorée : 2,5 kN/m² pour des piétons ou un jardin. Une voiture, un camion ou un bâtiment près du mur demandent une étude."
  mur: "Tout se mesure par une fouille au pied, et par un trou à travers le mur pour l'épaisseur. Un mur en pierre est souvent bien plus mince qu'il n'en a l'air."
  terres: "Angle de frottement : il vient d'une étude de sol. 30° est une valeur d'exemple. Devant le mur, ne compter que la terre qui restera toujours en place."
  maconnerie: "Mur en pierres sèches, ou mortier disparu : adhérence 0. Adhérence de 0,10 MPa : pierres taillées et mortier faible."
  beton: "Du parement à l'axe des barres : l'enrobage, plus un demi-diamètre."
  aciers: "Ces barres sont du côté des terres dans le voile, sur le dessus dans le talon, dessous dans le patin."
  sol: "Frottement sous la base : l'angle de frottement du sol pour une base coulée en place ; les deux tiers pour un élément préfabriqué lisse. L'adhérence du sol n'est pas comptée."
listes:
  fruit: { titre: "Face inclinée", v_aval: "Devant ; l'arrière est vertical", v_amont: "Derrière ; le devant est vertical" }
  sain: { titre: "État du mur", v_oui: "Droit, sans ventre ni fissure ouverte", v_non: "Bombé, penché, fissuré ou déplacé" }
  matiere: { titre: "Maçonnerie", v_pierre: "Pierres de taille", v_brique: "Briques pleines", v_connue: "Moellons, ou résistance connue par un essai" }
cas:
  lourd: "poids × 1,35"
  leger: "poids × 1,0"
  sans: "sans charge"
  derriere: "charge derrière le mur seulement"
  partout: "charge partout"
vues:
  coupe:
    titre: "Le mur, les terres et l'eau"
    texte: "À l'échelle. À droite, la pression qui pousse le mur ; dessous, ce que le sol renvoie sous les charges réelles les plus défavorables pour lui."
    terres: "poussée des terres"
    charge: "poussée due à la charge"
    eau: "poussée de l'eau"
    sol: "réaction du sol"
    plan: "plan où la poussée est calculée"
  base:
    titre: "Où passe la charge sous la base"
    texte: "La poussée décale la charge vers l'avant. Elle doit rester dans la zone verte."
    RQ: "Longue durée"
    RC: "Charge complète"
    RU: "Charges majorées"
    avant: "avant"
    arriere: "côté terres"
  dedans:
    titre: "À l'intérieur du mur"
    texte: "Mur poids : la charge doit rester dans l'épaisseur à chaque hauteur. Béton armé : chaque pièce est encastrée dans les deux autres, et ses aciers sont du côté tendu."
    ligne: "passage de la charge, joint par joint"
    pire: "joint le plus chargé : à {t} m sous la tête, taux {v}"
    piece: "Pièce"
    moment: "Moment majoré"
    faut: "Aciers nécessaires"
    place: "Aciers en place"
    p_v: "Voile"
    p_t: "Talon"
    p_p: "Patin"
    o_v: "face aux terres"
    o_t: "sur le dessus"
    o_p: "en dessous"
    mini: "minimum de l'Eurocode 2"
    mince: "pièce trop mince"
  sol:
    titre: "Ce que le sol peut porter"
    texte: "La pression réelle est agrandie pour tenir compte de la charge décalée et inclinée."
resume:
  poussee: "Poussée horizontale réelle"
  pression: "Pression / admissible"
  largeur: "Largeur de base"
  utile: "Largeur nécessaire"
verifs:
  G: "Glissement sur le sol | NF P94-281, 9.3"
  RU: "Bascule, charges majorées | NF P94-281, 9.2"
  RC: "Décollement de la base, charge complète | NF P94-281, 12.3"
  RQ: "Décollement de la base, longue durée | NF P94-281, 12.3"
  S: "Portance du sol, charges réelles | ELS, NF P94-281, 12.2"
  U: "Portance du sol, charges majorées | ELU, NF P94-281, 9.2"
  M: "Joint du mur : écrasement et bascule | EC6, 6.1.2"
  J: "Joint du mur : glissement | EC6, 6.2 et 3.6.2"
  vM: "Voile, flexion | EC2, 6.1"
  vV: "Voile, effort tranchant | EC2, 6.2.2"
  tM: "Talon, flexion | EC2, 6.1"
  tV: "Talon, effort tranchant | EC2, 6.2.2"
  pM: "Patin, flexion | EC2, 6.1"
  pV: "Patin, effort tranchant | EC2, 6.2.2"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  pente: "La pente du terrain dépasse l'angle de frottement des terres : le talus ne tient pas seul, et ce calcul ne s'applique plus."
  eau: "Le niveau de l'eau dépasse la tête du mur."
  tete: "Le mur est plus épais en tête qu'à la base : la page ne traite pas cette forme."
  semelle: "La semelle est trop épaisse pour la hauteur du mur."
  enrobage: "Les barres seraient au milieu de l'épaisseur ou au-delà : vérifiez leur distance au parement."
  drain: "Aucune eau n'est comptée. Ce n'est vrai que si le mur est drainé et que ses trous d'évacuation coulent. Essayez avec de l'eau : c'est la première cause d'accident."
  ensemble: "Le glissement général du terrain, sous le mur et avec lui, n'est pas vérifié."
  devant: "La terre devant le mur compte dans la portance : une tranchée au pied retirerait cette aide. Elle n'est pas comptée contre le glissement."
  tolerance: "Charge très décalée : la largeur doit être mesurée avec soin, à 10 cm près au plus défavorable."
  moellons: "Résistance de la maçonnerie saisie à la main : elle doit venir d'un essai ou d'un ingénieur."
  attentes: "L'ancrage et le recouvrement des barres entre le voile et la semelle ne sont pas vérifiés."
  etude: "Vérifiez dans l'étude que la pression donnée est à l'ELS, pour une charge centrée et verticale : la page la réduit pour la charge décalée et inclinée."
calcul_note: "Tout est compté par mètre de mur. Combinaisons : poids × 1,35 ou × 1,0 ; poussée × 1,35 ; charge × 1,5. Entre parenthèses, les articles suivis."
calcul:
  t1: "1. Poussée et poids"
  ka: "Coefficient de poussée (Rankine)"
  hauteur: "Hauteur poussée"
  hauteur_methode: "du dessous de la base au terrain, à l'arrière de la base"
  poussee_terres: "Poussée des terres"
  poussee_nappe: "terres sèches au-dessus de l'eau, allégées en dessous"
  poussee_charge: "Poussée due à la charge"
  poussee_eau: "Poussée de l'eau"
  poids_mur: "Poids du mur et des terres qu'il porte"
  poids_methode: "chaque partie, non majorée"
  t2: "2. Glissement"
  combinaison: "Cas le plus défavorable"
  pire: "le taux le plus élevé de tous les cas"
  effort_h: "Effort horizontal majoré"
  h_methode: "poussée des terres, de la charge et de l'eau"
  effort_v: "Effort vertical"
  v_methode: "poids, moins la pression de l'eau sous la base"
  glissement: "Glissement"
  t3: "3. Place de la charge sous la base"
  ecart_qp: "Longue durée"
  ecart_car: "Charge complète"
  ecart_elu: "Charges majorées"
  t4: "4. Portance du sol"
  pression: "Pression moyenne"
  reduction: "Réduction, charge décalée et inclinée"
  t5: "5. Dans le mur"
  fk: "Résistance de la maçonnerie"
  fk_connue: "Résistance saisie"
  fd: "Résistance de calcul"
  a_profondeur: "à"
  joint: "Joint le plus chargé"
  cisaillement: "Glissement d'un joint"
  t6: "5. Béton armé"
  moment_v: "Moment au pied du voile"
  moment_v_methode: "poussée au-dessus de la semelle, majorée"
  moment_t: "Moment dans le talon"
  moment_t_methode: "terres et charge au-dessus, moins la réaction du sol"
  moment_p: "Moment dans le patin"
  moment_p_methode: "réaction du sol, moins le poids du béton"
  resistant: "Moment résistant : {s}"
  tranchant: "Effort tranchant : {s}"
guide:
  - "{renvoi:ch-dal-portance} : la portance du sol"
---

Un mur de soutènement ne lutte pas contre un poids, mais contre une poussée. Les terres poussent à l'horizontale ; l'eau pousse encore plus fort. Le mur résiste par son poids, ou par celui des terres posées sur son talon.

## Le calcul, pas à pas

Les nombres sont ceux des exemples affichés à l'ouverture. Les vôtres sont dans « Note de calcul ».

### 1. La poussée

Les terres poussent d'autant plus qu'on descend. La pression dépend de leur angle de frottement : à 30°, elle vaut un tiers du poids des terres situées au-dessus.

[formule] Coefficient de poussée (Rankine) | terrain plat : K<sub>a</sub> = (1 − sin φ) / (1 + sin φ)

[formule] Poussée des terres | P = K<sub>a</sub> γ h² / 2 + K<sub>a</sub> q h

Avec un mur deux fois plus haut, la poussée est quatre fois plus forte.

[exemple] Mur en pierre de {exemple:mp_H} m : **{exemple:mp_P} kN par mètre**, charge comprise.

### 2. Le glissement

[formule] Glissement | H<sub>d</sub> ≤ V<sub>d</sub> tan δ / (1,1 × 0,9)

Le poids est compté sans majoration : ici, il aide. La terre devant le mur n'est pas comptée, car on peut la creuser un jour.

[exemple] Mur en pierre : taux **{exemple:mp_G}**. Mur en béton armé : **{exemple:ml_G}**.

### 3. La bascule

La poussée décale la charge vers l'avant de la base. La page vérifie que cette charge reste assez loin du bord.

[formule] Charges majorées | 1 − 2 e / B ≥ 1/15

[formule] Charge complète | 1 − 2 e / B ≥ 1/2

[exemple] Mur en pierre, charge complète : taux {exemple:mp_RC}.

### 4. Le sol

Une charge décalée et inclinée réduit beaucoup ce que le sol peut porter. La page multiplie les deux réductions.

[exemple] Mur en pierre : taux {exemple:mp_S} avec les charges réelles, {exemple:mp_U} avec les charges majorées.

### 5. Le mur lui-même

Un mur en pierre ne résiste pas à la traction. À chaque hauteur, la charge doit rester dans l'épaisseur, avec assez de pierre comprimée autour d'elle.

[exemple] Joint le plus chargé : taux {exemple:mp_M} ; glissement d'un joint : {exemple:mp_J}.

Un mur en béton armé travaille comme trois consoles : le voile, le talon et le patin. Les aciers sont du côté tendu.

[exemple] Au pied du voile : {exemple:ml_M} kN·m par mètre, taux **{exemple:ml_vM}**. Talon : {exemple:ml_tM}. Patin : {exemple:ml_pM}.

## Cas particuliers

### De l'eau derrière le mur

Sans drain, l'eau monte derrière le mur. Elle pousse, et elle allège le mur par-dessous. Saisissez une hauteur d'eau pour voir : beaucoup de murs qui « tiennent » ne tiennent plus.

### Un terrain en pente

La poussée augmente avec la pente, et elle devient parallèle au terrain. La pente ne peut pas dépasser l'angle de frottement.

### Un bâtiment ou une route tout près

Une charge concentrée près du mur le pousse plus fort qu'une charge étalée. La page ne la traite pas.

### Un mur en pierres sèches

Mettez l'adhérence à zéro. Avec γ<sub>M</sub> = 3, la page est alors sévère sur le glissement des joints : ces murs relèvent de règles propres, non lues ici.

## Ce qu'il faut relever avec soin

- **L'épaisseur**, en tête et au pied, par un trou à travers le mur : c'est elle qui décide.
- **La profondeur et la largeur de la base**, par une fouille courte, jamais sur toute la longueur.
- **Les trous d'évacuation** : coulent-ils après la pluie ? Des traces d'eau sur le mur montrent un drain bouché.
- **L'aplomb**, mesuré à plusieurs dates : un mur qui bouge encore est une urgence. Voir plus bas les repères.
- **Les aciers**, au radar, du côté des terres : ils ne se voient pas de l'autre face si le mur est épais.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Le mur penche : quand s'inquiéter ?

Un mur qui retient des terres bouge toujours un peu : c'est ce petit mouvement qui réduit la poussée à la valeur calculée ici. Il se fait surtout au début, puis il s'arrête. Ce qui inquiète est un mur qui penche trop, ou qui continue.

### Mesurer l'inclinaison

1. Posez une règle en tête du mur, qui dépasse du côté libre, et pendez-y un fil à plomb.
2. Mesurez la distance du fil au mur, en haut puis en bas, et la hauteur H entre les deux points. W est la distance du bas moins celle du haut : si W est positif, la tête surplombe le pied.
3. Recommencez tous les 2 ou 3 mètres, et dans une partie saine du même mur.

**Ne pas confondre avec le fruit.** Beaucoup de murs en pierre ont été bâtis penchés vers les terres. Un tel mur peut avoir basculé sans que sa tête surplombe le pied. Comparez-le à sa partie saine : c'est l'écart entre les deux qui compte.

### Les repères

| Déplacement en tête, vers le vide | Pour 2 m | Pour 3 m | Pour 4 m | Lecture |
|---|---|---|---|---|
| Jusqu'à H / 500 | 4 mm | 6 mm | 8 mm | Mouvement normal, terres bien tassées |
| Jusqu'à H / 200 | 10 mm | 15 mm | 20 mm | Encore normal, terres lâches |
| Plus de H / 100 | 20 mm | 30 mm | 40 mm | Stabilité peut-être menacée : travaux urgents |

Les deux premières lignes viennent de l'Eurocode 7 : c'est le mouvement qui met la poussée en jeu, quand le mur tourne autour de son pied. La dernière est le seuil du Cerema pour les murs de routes, en maçonnerie comme en béton armé. Entre les deux, ou si rien n'explique l'inclinaison, le Cerema demande déjà un entretien urgent. Ce sont des repères de visite, pas des limites de calcul.

### Ce qui aggrave, même sous H / 100

- **Le mouvement continue.** C'est le signe le plus grave, quelle que soit l'inclinaison.
- **Une longue fissure dans le terrain, derrière le mur**, parallèle à lui, surtout si un bord est plus bas que l'autre.
- **Un ventre**, des joints vidés, des pierres tombées, ou une fracture horizontale dont les bords sont décalés.
- **Un mur mouillé**, dont les trous d'évacuation ne coulent pas.
- **Le pied qui se dérobe** : terrain affaissé ou creusé par l'eau.
- **Un mur qui penche vers les terres** alors qu'il a été bâti droit : le terrain glisse peut-être avec le mur entier. Le Cerema le classe toujours en travaux de réparation, urgents si le terrain est fissuré ou gonflé.

### Savoir si le mur bouge encore

Posez des repères fixes en tête et au pied, et une jauge sur chaque fissure. Mesurez toujours aux mêmes points, en notant la date, la température et la pluie récente. Suivez le mur sur une année au moins : il bouge aussi avec les saisons.

Un suivi ne protège personne. Un mur en béton armé peut rompre d'un coup, sans que la mesure prévienne. Si la stabilité est en doute, éloignez d'abord les personnes et les charges.

### Dans le calcul

La page ne prend pas de mur penché, et l'effet direct est faible : à H / 100, le poids d'un mur de 2 m se décale de 1 cm environ. L'inclinaison est surtout un symptôme. Choisissez « Bombé, penché, fissuré ou déplacé », puis cherchez la cause : essayez de l'eau derrière le mur, une base moins large, un sol moins bon.

## Les investigations complémentaires

Chaque essai doit répondre à une question. S'il ne peut pas changer le conseil, il est inutile. Commencez par ce qui ne coûte rien : regarder après la pluie, mesurer l'aplomb, chercher les plans.

Sur un mur qui bouge, pas de fouille ni de perçage sans l'avis d'un ingénieur : creuser au pied retire un appui.

### Sur place

| Essai | Ce qu'il donne | Case de la page |
|---|---|---|
| **Fil à plomb, relevé de géomètre** | Inclinaison, ventre, mouvement entre deux dates | État du mur |
| **Jauge de fissure** | L'ouverture, et si elle évolue | État du mur |
| **Carottage à travers le mur** | Épaisseur, vides, état du mortier ; des échantillons pour le laboratoire | Épaisseur en tête, largeur à la base |
| **Fouille étroite au pied**, perpendiculaire au mur | Profondeur et largeur de la base, patin, sol au contact | Largeur à la base, patin, terre devant le mur |
| **Radar, détecteur d'aciers** | Aciers et épaisseur du voile. Mesure depuis la face libre : dans un voile épais ou très armé, les aciers côté terres peuvent échapper | Aciers, épaisseur du voile |
| **Ouverture locale du béton** | Diamètre réel, rouille : cale le radar | Aciers |
| **Piézomètre** : tube crépiné dans le terrain, derrière le mur | Le niveau de l'eau, à suivre sur plusieurs saisons | Eau derrière le mur |
| **Pénétromètre, pressiomètre** | Résistance du sol sous la base | Sol sous la base |
| **Inclinomètre** : tube vertical dans le terrain | La profondeur à laquelle le terrain glisse | Aucune : la page ne calcule pas ce glissement |

### Au laboratoire

| Prélèvement | Essai | Ce qu'il donne |
|---|---|---|
| **Terres** derrière le mur, sol sous la base | Identification : grains, argile, teneur en eau | La nature du sol ; s'il draine ou s'il gonfle |
| **Terres**, échantillon intact | Cisaillement à la boîte, ou essai triaxial | L'angle de frottement φ et la cohésion : la donnée qui pèse le plus sur la poussée |
| **Pierres ou briques** | Écrasement | La résistance f<sub>b</sub> |
| **Mortier** | Analyse chimique, microscope | Le liant, son dosage, son altération, les sels |
| **Béton** | Écrasement, carbonatation, chlorures | La résistance f<sub>ck</sub> ; le risque de rouille |
| **Acier** | Traction | La limite f<sub>yk</sub> |
| **Eau** du terrain | Analyse chimique | Si elle attaque le mortier, le béton ou l'acier |

Les terres d'un remblai sans cohésion se prélèvent rarement intactes. L'angle φ est alors estimé par un géotechnicien, d'après l'identification et les essais sur place.

### Combiner selon ce que l'on voit

Un essai seul prouve rarement une cause. Chaque ligne réunit ceux qui, ensemble, permettent de trancher.

| Ce que l'on voit | Causes à départager | Investigations à combiner | Ce qu'on en déduit |
|---|---|---|---|
| **Mur qui penche vers le vide** | Poussée trop forte, eau ; sol qui cède sous l'avant de la base ; pied creusé | Suivi de l'aplomb ; niveau d'eau ; fouille au pied ; pénétromètre ou pressiomètre ; φ des terres | Eau haute : drainer d'abord. Eau absente et sol faible : la base est en cause. Ni l'un ni l'autre : mur trop mince, ou charge trop proche |
| **Ventre, joints ouverts** | Eau ; mortier disparu ; mur fait de deux parements décollés | Observation après la pluie ; carottage à travers le mur ; analyse du mortier | Vide au milieu : les deux parements ne travaillent plus ensemble, et l'épaisseur calculée est fausse |
| **Mur déplacé vers l'avant**, sans pencher | Glissement sur la base ; glissement du terrain entier | Relevé de géomètre, mur et terrain ; fouille ; niveau d'eau ; inclinomètre devant ou derrière le mur | Le terrain bouge sous la base : le mur n'est pas seul en cause, une étude de sol s'impose |
| **Fissure verticale ou en biais**, plus ouverte en haut ou en bas | Base qui s'enfonce plus d'un côté ; pied creusé par l'eau | Jauge ; relevé de niveau de la tête ; fouille aux deux bouts ; pénétromètre | Un écart de sol ou de profondeur entre les deux fouilles désigne la base |
| **Mur mouillé, traces blanches, végétation** | Drain absent ou bouché ; fuite d'une canalisation | Test des trous d'évacuation ; recherche de fuite ; piézomètre ; analyse de l'eau | L'eau suit la pluie : drain. Elle coule par temps sec : canalisation ou nappe |
| **Béton armé : voile courbé vers le vide, ou rouille**. La fissure du pied s'ouvre côté terres : elle ne se voit pas | Aciers trop faibles ou rouillés côté terres ; poussée trop forte | Radar et ouverture locale ; carbonatation, chlorures ; carotte ; niveau d'eau | Acier restant à saisir dans la page. Pour voir les aciers tendus, il faut ouvrir côté terres : déblai par petites longueurs, conduit par un ingénieur |
| **Terrain fissuré ou affaissé derrière le mur** | Mur qui avance ; terres emportées par l'eau ; glissement du terrain entier | Relevé de géomètre ; état des trous d'évacuation et des canalisations ; inclinomètre ; sondages | Boue à la sortie des trous : l'eau emporte les terres. Mouvement en profondeur : glissement du terrain |

Relevez au moins trois coupes : au plus haut, là où le mur a bougé, et dans une partie saine. La comparaison apprend souvent plus qu'un essai de plus.

## Que faire si la limite est dépassée ?

Éloigner tout de suite les charges de la tête du mur. Ne pas creuser au pied.

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| L'eau | Déboucher ou percer des évacuations ; drain derrière le mur |
| Glissement ou bascule | Remplacer des terres par un remblai plus léger ; baisser le terrain ; contreforts ; tirants |
| Portance du sol | Élargir la base ; reprise en sous-œuvre, par petites longueurs |
| Joint du mur en pierre | Rejointoyer ; épaissir le mur ; tirants |
| Voile, talon ou patin | Contreforts ; tirants ; nouveau mur devant l'ancien |

## Ce que cette page ne vérifie pas

- Le glissement général du terrain avec le mur, surtout sur une pente ou un sol mou.
- Les charges concentrées, les véhicules, les bâtiments voisins et les chocs.
- Les terres gonflantes, tassées à l'engin ou gelées, qui poussent plus fort.
- L'eau qui circule sous le mur, et le ravinement au pied.
- Le tassement du mur, et l'effet d'un mur déjà penché : la page donne des repères, pas un calcul.
- L'ancrage des barres, l'ouverture des fissures et la rouille du béton armé.
- Les murs ancrés, cloués, à contreforts, en gabions, et les parois enterrées.
- Le mur encastré dans un plancher ou tenu en tête, comme un mur de cave : il est poussé plus fort.
- Le séisme.

Hypothèses : terres sans cohésion ; mur libre de bouger un peu, ce qui suffit à réduire la poussée ; poussée de Rankine sur le plan vertical à l'arrière de la base, sans frottement contre le mur ; eau immobile, au même niveau que la base devant le mur ; pression de l'eau sous la base qui diminue de l'arrière vers l'avant ; semelle rigide ; mur long, étudié par mètre.

Sources : poussée, théorie classique de Rankine. Base du mur : règles de la NF P94-281 et de la NF P94-261, lues dans les guides du Cerema de mai 2017 et décembre 2015. La NF EN 1997-1 n'a pas été lue. Ces limites sont propres aux murs de soutènement : celles d'une semelle de bâtiment sont plus sévères. Pierre et béton armé : EN 1996-1-1 et EN 1992-1-1, lues en anglais avec leurs valeurs conseillées. Annexes nationales non lues.

Inclinaison et désordres : [catalogue IQOA des murs poids en maçonnerie](https://piles.cerema.fr/IMG/pdf/iqoa_catalogue_desordres_et_pv_de_visite_murs_poids_maconnerie_types1et2_avril2018_cle74acf4.pdf), Cerema, 2018 (défauts 4110 et 4111) ; [analyse des risques des murs en béton armé sur semelle](https://piles.cerema.fr/IMG/pdf/cerema_guide_methodologique_analyse_des_risques_appliquee_aux_murs_en_beton_arme_sur_semelle_juin_2018__cle0f57ea.pdf), Cerema, 2018 (5.2.1, tableaux 15 et 16). Mouvement normal : NF EN 1997-1, tableau C.1, lu dans le guide du Cerema de 2017. Essais sur la maçonnerie : [présentation du Cerema](https://piles.cerema.fr/IMG/pdf/rroa_2022_analyse_risques_murs_de_soutenement_en_maconnerie_methodologie_cle7c9954.pdf) du 14 avril 2022. Ces documents visent les murs de routes. La comparaison à une partie saine, la durée du suivi, le nombre de coupes et le tableau qui combine les essais sont des avis de métier, pas des règles ; ils ne sont pas encore relus par un ingénieur.

## Comment ce calcul est contrôlé

{exemple:n_soutenement} résultats sont comparés à un second programme, qui découpe les terres, l'eau et le mur en tranches fines au lieu d'employer des formules. L'écart le plus grand est de {exemple:e_soutenement} %. Le poids, la poussée, la réduction d'inclinaison et le glissement sont aussi comparés aux exemples 2 et 4 du guide du Cerema. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Mon mur tient depuis cent ans : pourquoi le calcul dit-il non ?

Trois raisons courantes : les terres ont un peu d'adhérence, que le calcul ignore ; la terre devant le mur l'aide ; il n'a jamais connu le cas défavorable, par exemple une nappe haute. Il tient, mais avec moins de marge qu'un mur neuf.

### À quoi sert le talon ?

Les terres posées dessus pèsent sur la semelle et empêchent le mur de glisser et de basculer. Un talon plus long coûte moins cher qu'un voile plus épais.
