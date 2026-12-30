---
onglet: "Tenue au feu"
titre: "Tenue au feu, béton armé et bois"
normes: "Eurocode 2 (EN 1992-1-2) ; Eurocode 5 (EN 1995-1-2)"
chapeau: "Combien de temps une dalle, une poutre ou un poteau tient-il dans un incendie normalisé ?"
groupes: { charge: "Pièce étudiée et durée", section: "Dimensions", aciers: "Aciers", poteau: "Le poteau dans le feu", bois: "Poutre en bois" }
modes: { dalle: "Dalle", poutre: "Poutre", poteau: "Poteau", bois: "Poutre en bois" }
unites: { dalle: "", poutre: "", poteau: "", bois: "kN/m" }
resume_plus: "240 min ou plus"
resume_moins: "moins de 30 min"
champs:
  tf: "Taux de flexion à froid, sur la page Poutre ou Plancher"
  eta: "Part de la charge présente pendant le feu ηfi"
  Lb: "Portée"
  g: "Charge permanente, hors poids de la poutre"
  q: "Charge d'exploitation"
  psi: "Part de l'exploitation présente pendant le feu ψfi"
  hd: "Épaisseur de la dalle"
  b: "Largeur b"
  h: "Hauteur h"
  a: "De l'axe des barres à la face la plus proche a"
  al: "De l'axe des barres d'angle au côté"
  n: "Nombre de barres"
  rho: "Aciers, en part de la section"
  lo: "Longueur de flambement pendant le feu"
  ex: "Écart de la charge à l'axe du poteau"
  mu: "Taux de charge du poteau pendant le feu μfi"
  bb: "Largeur b"
  hb: "Hauteur h"
  gb: "Poids du bois"
aides:
  charge: "La durée exigée vient du règlement de sécurité du bâtiment, pas de cette page. ηfi = 0,7 est la valeur conseillée faute de mieux ; 0,6 pour le bois."
  aciers: "a : enrobage, plus le cadre, plus la moitié de la barre. C'est la mesure qui décide de tout : la relever au détecteur, puis la vérifier par un sondage."
  poteau: "Longueur de flambement : la moitié de la hauteur d'étage pour un étage courant, 0,7 fois pour le dernier, si le feu dure plus de 30 minutes. μfi : effort pendant le feu, divisé par la résistance à froid."
  bois: "Faces : un plancher posé dessus protège la face du haut, s'il tient lui-même au feu."
listes:
  duree: { titre: "Durée exigée", v_30: "30 minutes", v_60: "1 heure", v_90: "1 heure 30", v_120: "2 heures", v_180: "3 heures", v_240: "4 heures" }
  role: { titre: "Rôle de la dalle", v_rei: "Porter et séparer deux étages (REI)", v_r: "Porter seulement (R)" }
  sens: { titre: "La dalle porte", v_0: "Dans un seul sens", v_1: "Dans deux sens, côtés proches (rapport 1,5 au plus)", v_2: "Dans deux sens, rapport de 1,5 à 2" }
  appuis: { titre: "Continuité", v_simple: "Sur deux appuis", v_continue: "Continue, avec aciers du haut sur les appuis" }
  cote: { titre: "Faces du poteau exposées", v_plusieurs: "Plusieurs", v_une: "Une seule" }
  essence: { titre: "Bois", v_C24: "C24, résineux massif", v_C18: "C18, résineux massif", v_D24: "D24, chêne massif", v_GL24: "GL24h, lamellé-collé" }
  faces: { titre: "Faces exposées", v_3: "Trois : plancher au-dessus", v_4: "Quatre" }
vues:
  coupe:
    titre: "La section dans le feu"
    texte: "À l'échelle. Béton : la distance des barres à la face chauffée. Bois : ce qui brûle, et ce qui reste."
    demande: "demandé : {a} mm"
    distance: "distance demandée pour les barres"
    charbon: "brûlé : {d} mm"
    chaude: "chauffé, compté sans résistance : {d} mm"
    reste: "reste {b} × {h} mm"
  durees:
    titre: "Durée par durée"
    texte: "La même pièce, pour chaque durée du tableau. En gras, la durée exigée."
    duree: "Durée"
    epaisseur: "Épaisseur demandée"
    largeur: "Largeur demandée"
    axe: "Distance demandée"
    perdu: "Perdu par face"
    reste: "Section qui reste"
    cause: "Ce qui décide"
    taux: "Taux"
resume:
  exigee: "Durée exigée"
  tenue: "Durée tenue"
  demandee: "Distance demandée, axe des barres"
  restante: "Section qui reste"
verifs:
  dH: "Épaisseur, pour séparer | EC2-1-2, tableau 5.8"
  dA: "Distance des barres | EC2-1-2, tableau 5.8"
  pB: "Largeur de la poutre | EC2-1-2, tableaux 5.5 et 5.6"
  pA: "Distance des barres, dessous | EC2-1-2, tableaux 5.5 et 5.6"
  pL: "Distance des barres, sur le côté | EC2-1-2, 5.6.1 (8)"
  cM: "Taux de charge couvert par le tableau | EC2-1-2, tableau 5.2a"
  cB: "Plus petit côté du poteau | EC2-1-2, tableau 5.2a"
  cA: "Distance des barres | EC2-1-2, tableau 5.2a"
  cL: "Longueur de flambement, 3 m au plus | EC2-1-2, 5.3.2 (2)"
  cE: "Décentrement, 0,15 h au plus | EC2-1-2, 5.3.2 (2)"
  cR: "Aciers, moins de 4 % | EC2-1-2, 5.3.2 (2)"
  cN: "Huit barres au moins | EC2-1-2, tableau 5.2a"
  bF: "Flexion de la section qui reste | EC5-1-2, 4.2.2"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  axe: "La distance des barres dépasse ce que permet la section."
  cote: "La distance des barres au côté dépasse la moitié de la largeur."
  redistribution: "Poutre continue : le tableau ne vaut que si le calcul à froid n'a pas déplacé plus de 15 % des moments. Sinon, la vérifier comme une poutre sur deux appuis."
  chapeaux: "À partir de R 90, les aciers du haut doivent aller plus loin que d'ordinaire dans la travée (5.6.3 (3)). Cette page ne le vérifie pas."
  eclat: "Distance de 70 mm ou plus : le béton d'enrobage peut tomber. L'Eurocode (4.5.2 et 5.2) demande un treillis de peau ou un essai."
  mu: "Poteau trop chargé pour le tableau : il ne couvre pas ce taux à cette durée."
  assemblages: "Seule la poutre est vérifiée. Les sabots et les plaques d'acier apparents cèdent souvent avant elle, en 15 à 20 minutes."
  mince: "Il reste moins de 4 cm de bois : le calcul n'a plus guère de sens pratique."
  taux_froid: "Taux de flexion inférieur à 1 : les aciers sont moins tendus, ils peuvent chauffer davantage. Vérifiez que ce taux vient bien d'un calcul à froid."
  etat: "Béton éclaté, enrobage tombé ou bois fendu : mesurer ce qui reste, et non ce que donne le plan."
calcul_note: "Incendie normalisé : la courbe ISO 834, celle des essais. Un vrai feu peut être plus doux ou plus dur. Les tableaux sont ceux de l'EN 1992-1-2 ; entre deux valeurs, la page interpole."
calcul:
  t1: "1. Ce que le feu enlève (EN 1995-1-2, 4.2.2)"
  carbone: "Épaisseur brûlée"
  efficace: "Épaisseur perdue pour le calcul"
  restante: "Section qui reste"
  t2: "2. Flexion pendant le feu"
  charge_feu: "Charge pendant le feu"
  moment: "Moment"
  resistance_bois: "Résistance du bois"
  flexion_feu: "Flexion"
  plus_rien: "toute la section a brûlé"
  t3: "1. Température que les aciers supportent (EN 1992-1-2, 5.2)"
  contrainte: "Contrainte des aciers pendant le feu"
  critique: "Température critique"
  correction: "Correction de la distance"
  t4: "Lecture du tableau"
  lu_dalle: "tableau 5.8"
  lu_simple: "tableau 5.5"
  lu_continue: "tableau 5.6"
  lu_poteau: "tableau 5.2a"
  epaisseur: "Épaisseur demandée"
  largeur: "Largeur demandée"
  distance: "Distance demandée"
  distance_cote: "Distance demandée sur le côté"
  domaine: "Domaine du tableau"
guide:
  - "{renvoi:ch-db-methode} : le calcul à froid d'une poutre en béton"
  - "{renvoi:ch-bois-renforts} : les renforts d'une poutre en bois"
---

Dans un incendie, le béton protège ses aciers et le bois se protège par son propre charbon. Tout dépend donc d'une épaisseur : celle du béton autour des barres, ou celle du bois qui brûlera.

La page répond pour un feu normalisé, celui des essais. Elle ne dit pas quelle durée le règlement exige pour votre bâtiment.

## Le calcul, pas à pas

### 1. Une dalle ou une poutre en béton

Un acier chauffé perd sa résistance : l'Eurocode ne compte plus que 60 % à 500 °C, dans ses tableaux. L'Eurocode donne, pour chaque durée, la distance qui garde les barres sous cette température.

[formule] Distance demandée | celle du tableau, plus Δa = 0,1 (500 − θ<sub>cr</sub>)

Des barres peu tendues supportent plus de 500 °C : la distance diminue, pour une poutre. Pour une dalle, la page ne prend pas cet avantage.

[exemple] Dalle de 15 cm, barres à 30 mm, pour 1 heure : {exemple:fe_da} mm demandés. Taux : **{exemple:fe_dt}**.

### 2. Un poteau

Le tableau croise la charge et la durée. Il ne vaut que dans un bâtiment contreventé, pour un poteau court et peu décentré.

[exemple] Poteau de 25 × 40 cm, chargé à moitié, pour 1 heure : {exemple:fe_ca} mm demandés. Taux : **{exemple:fe_ct}**.

### 3. Une poutre en bois

Le bois brûle à vitesse connue. Sous le charbon, une couche chaude ne porte plus rien : on retire 7 mm de plus.

[formule] Épaisseur perdue pour le calcul | d<sub>ef</sub> = β<sub>n</sub> t + 7 mm

[formule] Flexion | M<sub>fi</sub> / W<sub>ef</sub> ≤ k<sub>fi</sub> f<sub>m,k</sub>

[exemple] Poutre de 20 × 30 cm, 1 heure : {exemple:fe_bd} mm perdus par face, taux **{exemple:fe_bt}**. Elle tient {exemple:fe_bm} minutes.

## Cas particuliers

### Une distance trop petite

C'est fréquent dans les bâtiments anciens, où les barres sont à 15 ou 20 mm. Un plafond coupe-feu ou un enduit projeté peut remplacer le béton manquant. Son épaisseur vient du fabricant.

### Un plancher à poutrelles

Les poutrelles précontraintes chauffent mal : l'Eurocode demande 10 à 15 mm de plus. Voir le document du fabricant.

## Ce qu'il faut relever avec soin

- **La distance des barres**, au détecteur puis par un sondage, à plusieurs endroits.
- **L'enrobage tombé** ou fissuré.
- **Pour le bois**, la section réelle, les fentes et les faces exposées.
- **Les protections** : plafond, plâtre, peinture, et leur procès-verbal d'essai.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Distance des barres | Calcul plus fin par un spécialiste ; plafond coupe-feu ; mortier ou plâtre projeté |
| Épaisseur de la dalle | Chape en béton ajoutée, si la dalle peut la porter ; plafond coupe-feu |
| Poteau trop petit | Encoffrement ; chemisage en béton |
| Poutre en bois | Habillage en plaques ; moins de charge ; section plus grande |

## Ce que cette page ne vérifie pas

- La durée exigée : elle vient du règlement de sécurité, selon l'usage et la hauteur du bâtiment.
- La stabilité du bâtiment entier, et les pièces qui se dilatent et poussent.
- L'effort tranchant, les nœuds, les aciers du haut des poutres continues.
- L'éclatement du béton sous l'effet de la chaleur et de l'humidité.
- Les assemblages du bois, le cisaillement, le flambement et le déversement.
- Les pièces en acier, en maçonnerie, les poutrelles précontraintes et les planchers mixtes.
- Les protections rapportées, et la réparation après un incendie.

Hypothèses : feu normalisé (ISO 834) ; aciers non précontraints ; béton à granulats siliceux ; bâtiment contreventé pour les poteaux ; bois non protégé, vitesse de combustion constante. Poutre en béton : âme de largeur constante, aciers comptés sur une seule nappe.

Sources : EN 1992-1-2:2004, tableaux 5.2a, 5.5, 5.6 et 5.8 ; EN 1995-1-2:2004, tableaux 2.1 et 3.1, 4.2.2. Lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues.

## Comment ce calcul est contrôlé

{exemple:n_feu} résultats sont comparés à un second programme, écrit à part, avec sa propre copie des tableaux. L'écart le plus grand est de {exemple:e_feu} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Que veulent dire R et REI ?

R : la pièce porte pendant cette durée. E : elle arrête les flammes. I : elle arrête la chaleur. Une dalle entre deux logements doit souvent faire les trois.

### Le bois est-il pire que l'acier dans un feu ?

Pas forcément. Une grosse poutre en bois brûle lentement et garde un cœur sain. Un profilé en acier nu perd sa résistance en un quart d'heure environ.
