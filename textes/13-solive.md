---
onglet: "Poutre, solive"
titre: "Poutre ou solive en bois"
chapeau: "Une poutre en bois sur deux appuis, seule ou renforcée par des profilés en U ou du lamibois boulonnés sur ses côtés."
groupes: { geometrie: "Poutre en bois", bois: "Qualité du bois", etat: "Flèche mesurée sur place", charge: "Charge à étudier", renfort: "Renfort moisé", liaison: "Boulons à travers le bois", eclisse: "Éclisse du U", fleches: "Limites de flèche" }
modes: { repartie: "Répartie", ponctuelle: "Et une charge concentrée" }
unites: { repartie: "kN/m²", ponctuelle: "kN" }
parties: { bois: "Bois", renfort: "Un renfort", liaison: "Boulons bois-renfort", eclisse: "Éclisse", fleches: "Flèche" }
champs:
  L: "Portée, entre appuis"
  e: "Largeur de plancher portée"
  b: "Largeur b"
  h: "Hauteur h"
  la: "Longueur d'appui sur le mur"
  pa: "Bois abîmé, par face"
  fmk: "Résistance en flexion fm,k"
  Eb: "Module moyen E"
  fm: "Flèche mesurée"
  qm: "Charge présente ce jour-là"
  g: "Plancher, hors poids de la poutre"
  q: "Charge répartie"
  q_autour: "Charge répartie"
  Q: "Charge concentrée"
  x: "De la charge à l'appui gauche"
  psi2: "Part durable de q, ψ2"
  tk: "Épaisseur du Kerto"
  hk: "Hauteur du Kerto"
  sb: "Espacement des boulons"
  nbout: "Boulons à chaque bout, par renfort"
  pmax: "Poids maximal d'une pièce"
  pos: "Place de l'éclisse, en part de la portée"
  tp: "Épaisseur des plats"
  p1: "Écart entre boulons, en long"
  lI: "Au début : portée divisée par"
  lF: "Finale : portée divisée par"
aides:
  geometrie: "Mesurer la section à plusieurs endroits, et le bois sain seulement : sonder au poinçon près des murs, où l'humidité et les insectes l'attaquent d'abord."
  bois: "Sans classement par un spécialiste, C18 est prudent pour un résineux. La durée est celle de la charge q."
  etat: "Tendre un fil d'un appui à l'autre, sous la poutre, et mesurer l'écart au milieu. 0 si la flèche n'est pas mesurée. Charge : meubles et personnes ce jour-là, hors plancher."
  renfort: "Le renfort va d'un mur à l'autre, centré sur la hauteur de la poutre."
  liaison: "Boulons traversants de classe 8.8, avec de larges rondelles, au milieu de la hauteur."
  eclisse: "Compter de quoi monter chaque pièce à la main par l'escalier. Boulons de classe 8.8 ; plats de la même nuance que le U."
  fleches: "L'Eurocode 5 propose L/300 à L/500 au début et L/250 à L/350 à la fin (tableau 7.2). L'annexe nationale française n'a pas été lue."
listes:
  essence: { titre: "Classe du bois", v_C18: "C18, résineux courant", v_C24: "C24, bon résineux", v_D24: "D24, chêne courant", v_autre: "Autre : saisir fm,k et E" }
  service: { titre: "Milieu", v_1: "Local chauffé (classe 1)", v_2: "Abri non chauffé (classe 2)", v_3: "Bois exposé à l'eau (classe 3)" }
  duree: { titre: "Usage du plancher", v_court: "Charge brève (court terme)", v_moyen: "Logement, bureau (moyen terme)", v_long: "Stockage (long terme)" }
  module: { titre: "Raideur du bois employée", v_classe: "Celle de la classe", v_mesure: "Celle que donne la flèche mesurée" }
  nature: { titre: "Renfort", v_aucun: "Aucun", v_U: "Profilé en U, acier", v_K: "Lamibois Kerto-S" }
  profilU: { titre: "Profilé (catalogue ArcelorMittal V2026-3)" }
  cotes: { titre: "Côtés", v_1: "Un seul", v_2: "Les deux" }
  nuanceR: { titre: "Nuance", v_S235: "S235", v_S275: "S275", v_S355: "S355" }
  pose: { titre: "Pose du renfort", v_soulagee: "Poutre soulagée par des étais", v_charge: "Poutre laissée en charge" }
  appuiR: { titre: "Bouts du renfort", v_mur: "Posés sur les murs, comme la poutre", v_poutre: "Arrêtés au bord des murs" }
  vis: { titre: "Diamètre", v_12: "M12", v_14: "M14", v_16: "M16" }
  coupe: { titre: "Couper le U en plusieurs pièces", v_auto: "Si une pièce est trop lourde", v_oui: "Toujours", v_non: "Jamais" }
  forme: { titre: "Forme de l'éclisse", v_semelles: "Un plat sur chaque aile et un sur l'âme", v_ame: "Un seul plat, sur l'âme" }
  nb: { titre: "Boulons par côté", v_4: "4", v_6: "6", v_8: "8" }
  diam: { titre: "Diamètre", v_12: "M12", v_16: "M16", v_20: "M20" }
  serrage: { titre: "Trous et serrage", v_ajuste: "Trous percés ensemble, sans jeu", v_precontraint: "Boulons précontraints, contact brossé", v_jeu: "Trous courants, avec jeu" }
vues:
  elev:
    titre: "Élévation"
    texte: "Charge q non pondérée, hors poids du plancher. Faites glisser la flèche rouge d'une charge concentrée. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche."
  coupe:
    titre: "Coupe"
    texte: "Cotes en mm. En pointillé rouge, le bois sain."
    nom: "{n}, {m} kg par mètre de poutre"
    nu: "Bois seul"
  partage:
    titre: "Qui porte la charge ?"
    texte: "Boulonnés ensemble, le bois et le renfort plient autant : le plus raide porte le plus."
    debut: "Au début"
    fin: "Après des années"
    bois: "bois"
    renfort: "renfort"
    acier: "Le bois flue, pas l'acier : avec le temps, l'acier prend davantage. Chaque pièce est vérifiée au moment où elle porte le plus."
    kerto: "Les deux bois fluent de la même façon : le partage ne change pas."
    nu: "Sans renfort, le bois porte tout."
  mesure:
    titre: "La flèche mesurée est-elle normale ?"
    texte: "Bois seul, sous le poids du plancher et la charge présente le jour de la mesure."
    debut: "Calculée, poutre neuve"
    long: "Calculée, après fluage"
    mesuree: "Mesurée sur place"
    renforcee: "Finale, avec le renfort"
    vide: "Saisissez la flèche mesurée pour la comparer. Une poutre saine devrait se trouver entre {a} mm (neuve) et {b} mm (après des années)."
    raide: "{m} mm : moins que prévu, même pour une poutre neuve ({a} mm). Le bois est meilleur que sa classe, ou un appui, une cloison ou le plancher l'aide. Vérifier avant d'en profiter."
    normal: "{m} mm : normal. Une poutre saine se trouve entre {a} mm et {b} mm. La mesure correspond à un module de {e} MPa, tout le fluage étant fait."
    anormal: "{m} mm : plus que le calcul ne l'explique ({b} mm). Chercher un bois abîmé, une ancienne surcharge, un appui qui descend ou une poutre posée déjà courbe. Module correspondant : {e} MPa."
  efforts:
    titre: "Ce que subit chaque pièce"
    texte: "Moments et tranchants pondérés (ELU) ; déformée finale."
    bois: "La poutre en bois"
    bois_renforce: "La poutre en bois, avec sa part"
    partage: "Un renfort, avec sa part"
  joint:
    titre: "L'éclisse"
    texte: "Vue de côté, cotes en mm. Elle rend au U la continuité perdue à la coupe."
    sans: "Pas de renfort, donc pas d'éclisse."
    kerto: "Le Kerto est léger : la page le suppose d'une seule pièce ({p} kg, pour {m} au plus)."
    entier: "Le U reste d'une seule pièce : {p} kg, pour {m} au plus."
    effort_semelles: "À {z} m d'un appui : M = {m} kN·m, soit {n} kN dans chaque plat d'aile ; V = {v} kN dans l'âme"
    effort_ame: "À {z} m d'un appui : M = {m} kN·m et V = {v} kN, tout par l'âme"
    legende_semelles: "De chaque côté de la coupe, {nb} boulons M{d} : {nf} par aile et 2 dans l'âme. Trous de {d0} mm. Plats d'aile {b} × {tp}, longs de {l} mm ; plat d'âme {hp} × {tp}, long de {a} mm."
    legende_ame: "De chaque côté de la coupe, {nb} boulons M{d}. Trous de {d0} mm. Plat {hp} × {tp}, long de {l} mm."
  places:
    titre: "Où couper, et avec combien de boulons ?"
    texte: "Taux de l'éclisse seule, pour le même U et la même charge."
    place: "Place"
    part: "Moment à transmettre"
    boulons: "boulons"
    p5: "au cinquième"
    p4: "au quart"
    p3: "au tiers"
    p2: "au milieu"
    note: "Nombre de boulons de chaque côté de la coupe. Avec une charge répartie, le moment au tiers vaut encore 89 % du plus grand ; au quart, 75 %. Le tableau le prend au bord de l'éclisse, un peu plus haut."
    note2: "Nombre de boulons de chaque côté de la coupe. Croiser les coupes : l'une à gauche, l'autre à droite, pour ne jamais affaiblir les deux U au même endroit. Le moment est pris au bord de l'éclisse."
    sans: "Ce tableau concerne les profilés en U."
  choix:
    titre: "Renforts qui conviennent"
    texte: "Le plus léger de chaque série qui passe toutes les vérifications, sans dépasser la hauteur du bois."
    serie: "Série"
    renfort: "Renfort"
    masse: "Masse"
    pieces: "À monter"
    boulons: "Boulons"
    taux: "Taux"
    releve: "Étudié"
    un: "un côté"
    deux: "deux côtés"
    aucun: "aucun ne suffit"
    note: "Boulons : nombre par côté d'éclisse. Kerto : de la hauteur du bois, en épaisseurs de 27 à 75 mm ; hauteur débitée à la demande."
legende:
  bois: "bois"
  eclisse: "éclisse"
  autre: "éclisse du U de l'autre côté"
resume:
  renfort: "Renfort"
  nu: "Taux du bois seul"
  renforce: "Taux avec ce renfort"
  fleche: "Flèche finale / limite"
  pieces: "Pièces à monter"
verifs:
  bM: "Flexion du bois | EN 1995-1-1, 6.1.6"
  bV: "Cisaillement du bois | 6.1.7"
  bR: "Appui du bois sur le mur | 6.1.5"
  rM: "Flexion du renfort"
  rV: "Effort tranchant du renfort"
  lB: "Boulons courants | 8.2 et 8.5.1"
  lE: "Boulons des bouts | 8.2 et 8.5.1"
  lF: "Fendage du bois | 8.1.4"
  xB: "Boulon le plus chargé | EN 1993-1-8, 3.6"
  xW: "Boulons de l'âme | EN 1993-1-8, 3.6"
  xP: "Plat d'âme en flexion | EN 1993-1-1, 6.2.5"
  xQ: "Plats des ailes | EN 1993-1-1, 6.2.3"
  xN: "U percé, à l'éclisse | trous déduits"
  xS: "Glissement en service | EN 1993-1-8, 3.9"
  xG: "Place pour les boulons | EN 1993-1-8, tableau 3.3"
  wI: "Flèche au début | 7.2"
  wF: "Flèche finale | 7.2"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  cotes: "Il ne reste plus de bois sain : vérifier les dimensions et l'épaisseur abîmée."
  haut: "Le renfort est plus haut que la poutre : en choisir un moins haut."
  ramenee: "La position saisie sort de la portée : la charge est ramenée à l'appui."
  abime: "{p} mm de bois retirés sur chaque face. Traiter la cause (fuite, insectes) avant de renforcer."
  fleche_anormale: "Flèche mesurée de {m} mm, pour {b} mm au plus attendus : en trouver la cause avant de renforcer."
  module_haut: "Le module tiré de la mesure dépasse celui de la classe. La flèche seule ne prouve pas la résistance du bois."
  humide: "Bois exposé à l'eau : il flue beaucoup et pourrit. L'acier doit être galvanisé."
  un_cote: "Renfort d'un seul côté : la poutre est chargée de travers et tend à tourner. Ce calcul n'en tient pas compte ; préférer deux côtés."
  sans_etai: "Sans étais, le poids du plancher reste sur le bois : le renfort ne porte que la charge ajoutée ensuite. Soulager la poutre avant de serrer les boulons."
  bouts: "Le renfort n'atteint pas les murs : ses bouts rendent leur charge au bois, qui garde tout l'effort tranchant et tout l'appui."
  lourd: "Une pièce pèse {p} kg, plus que les {m} kg voulus : la prévoir à plusieurs, avec un treuil, ou choisir un renfort plus léger."
  jeu: "Avec {d} mm de jeu, les trous laissent l'éclisse tourner avant de travailler : jusqu'à {w} mm de flèche en plus. Percer les pièces ensemble, ou précontraindre les boulons."
  precontrainte: "Boulons précontraints : il faut des boulons prévus pour cela (EN 14399), une clé dynamométrique et des surfaces brossées, sans peinture. Frottement supposé : 0,3."
  ame_seule: "Un plat sur l'âme seule transmet mal la flexion, car il est bien moins haut et moins large que le U. Ajouter un plat sur chaque aile."
  delai: "Profilé livré sur accord préalable pour les plus grands U : vérifier le délai auprès du fournisseur."
calcul_note: "Charges pondérées par 1,35 et 1,5 (Eurocode 0). γM = 1,3 pour le bois et ses assemblages, 1,2 pour le Kerto, 1,0 pour l'acier et 1,25 pour ses boulons. Entre parenthèses, l'article de l'EN 1995-1-1."
calcul:
  t1: "1. Charges et moment"
  poids: "Poids de la poutre"
  permanente: "Charge permanente"
  moment: "Moment demandé"
  t2: "2. Rigidités et partage"
  kmod: "Coefficient de durée et d'humidité"
  rigidite_bois: "Rigidité du bois"
  rigidite_renfort: "Rigidité des renforts"
  part_debut: "Part du renfort, au début"
  part_fin: "Part du renfort, après fluage"
  t3: "3. Bois"
  flexion: "Flexion du bois"
  cisaillement: "Cisaillement du bois"
  appui: "Appui du bois sur le mur"
  t4: "4. Un renfort"
  t4b: "4. Flèches"
  renfort_flexion: "Flexion du renfort"
  renfort_tranchant: "Effort tranchant du renfort"
  t5: "5. Boulons à travers le bois"
  boulon_resistance: "Résistance d'un boulon"
  boulon: "Boulons courants"
  bouts: "Boulons des bouts"
  fendage: "Fendage du bois"
  t6: "6. Découpe et éclisse"
  masse: "Pièces à monter, par renfort"
  moment_eclisse: "Moment à l'éclisse"
  effort_aile: "Effort dans chaque plat d'aile"
  boulon_eclisse: "Boulon le plus chargé"
  boulon_ame: "Boulons de l'âme"
  moment_groupe: "Moment sur le groupe de boulons"
  plat: "Plats de l'éclisse"
  section_nette: "U percé, à l'éclisse"
  glissement: "Glissement en service"
  t7: "7. Flèches"
  fleche_debut: "Flèche au début"
  fleche_finale: "Flèche finale"
  module: "Module que donne la mesure"
guide:
  - "{renvoi:ch-comp-renforts} : comparer les renforts"
---

Une vieille poutre en bois plie souvent trop avant de manquer de résistance. On la renforce en boulonnant sur ses côtés des pièces plus raides : c'est le moisage. Deux profilés en U la serrent, ou deux planches épaisses de lamibois.

Dans un immeuble sans ascenseur, le poids décide autant que le calcul. Un U trop lourd se coupe en deux et se raccorde sur place par une éclisse. La page vérifie la poutre, le renfort, les boulons et l'éclisse.

## Le calcul, pas à pas

Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture : une poutre de 20 × 22 cm et de 5 m, dans un logement, avec deux UPE 160. Les vôtres sont dans « Note de calcul ».

### 1. Le bois seul suffit-il ?

[formule] Moment demandé | M<sub>Ed</sub> = (1,35 g + 1,5 q) L² / 8

[formule] Flexion du bois | M / W ≤ k<sub>mod</sub> k<sub>h</sub> f<sub>m,k</sub> / 1,3

[formule] Cisaillement du bois | 1,5 V / (0,67 b h) ≤ k<sub>mod</sub> f<sub>v,k</sub> / 1,3

Le bois supporte mieux une charge brève qu'une charge durable : c'est le rôle de k<sub>mod</sub>. Le nombre 0,67 tient compte des fentes de séchage.

[exemple] M<sub>Ed</sub> = {exemple:so_M0} kN·m, soit {exemple:so_s0} MPa pour {exemple:so_f} admis : taux de **{exemple:so_t0M}**. La flèche finale serait de {exemple:so_w0} mm pour {exemple:so_lF} : taux de **{exemple:so_t0}**. Il faut renforcer.

### 2. La flèche mesurée est-elle normale ?

Le bois flue : sous une charge permanente, sa flèche continue de croître pendant des années. En local chauffé, elle augmente de 60 %.

[exemple] Sans meubles, cette poutre fléchirait de {exemple:so_d} mm neuve, et de {exemple:so_l} mm après des années. Une mesure entre les deux est normale ; au-delà, il y a autre chose à chercher.

[voir] Au centre : « La flèche mesurée est-elle normale ? ».

### 3. Qui porte quoi ?

Les pièces boulonnées plient ensemble. Chacune prend donc une part égale à sa part de rigidité.

[formule] Part du renfort, au début | E<sub>r</sub> I<sub>r</sub> / (E I + E<sub>r</sub> I<sub>r</sub>)

[formule] Part du renfort, après fluage | la même, le module du bois étant divisé par 1 + k<sub>def</sub>

[exemple] Les deux U prennent {exemple:so_ri} % de la charge au début, puis {exemple:so_rf} %. Le bois descend à un taux de **{exemple:so_tM}**, et chaque U travaille à **{exemple:so_tR}**.

### 4. Les boulons passent-ils la charge ?

La charge arrive sur le bois ; les boulons la transmettent aux renforts. Le bois peut s'écraser sous le boulon, le boulon plier, ou le bois se fendre.

[formule] Boulons courants | charge transmise au mètre × espacement ≤ k<sub>mod</sub> F<sub>v,Rk</sub> / 1,3

[formule] Fendage du bois | 14 b √(h<sub>e</sub> / (1 − h<sub>e</sub> / h)), h<sub>e</sub> étant la distance du boulon au bord chargé

[exemple] Un M12 tous les 40 cm transmet {exemple:so_FB} kN de chaque côté, pour {exemple:so_FR} : taux de **{exemple:so_tB}**.

### 5. Faut-il couper le U ?

[exemple] Un UPE 160 de {exemple:so_lr} m pèse {exemple:so_P} kg. Coupé au tiers, sa plus longue pièce pèse {exemple:so_p} kg.

Si la plus longue pièce reste trop lourde, la page prévoit deux coupes, donc trois pièces.

### 6. L'éclisse tient-elle ?

Au tiers, le moment est encore proche de son maximum. L'éclisse doit le transmettre presque entier. Les ailes du U portent l'essentiel de la flexion : ce sont elles qu'il faut raccorder d'abord.

[formule] Effort dans chaque plat d'aile | N = M / h

[formule] Boulon le plus chargé | N divisé par le nombre de boulons d'une aile

[exemple] M = {exemple:so_xM} kN·m, soit {exemple:so_xN} kN par aile. Avec 6 boulons par côté, 2 par aile et 2 dans l'âme, le taux de l'éclisse est de **{exemple:so_x6}**. Avec 4 boulons, un seul par aile, il monte à **{exemple:so_x4}** : refusé.

Avec un seul plat sur l'âme, même avec 6 boulons, le taux serait de {exemple:so_xa} : le plat plie avant les boulons.

[voir] Au centre : « Où couper, et avec combien de boulons ? ».

### 7. Plie-t-elle encore trop ?

[formule] Flèche finale | charges durables avec le bois flué, puis le reste de q avec le bois non flué

[exemple] La flèche finale tombe de {exemple:so_w0} mm à **{exemple:so_w} mm**, pour {exemple:so_lF}. Taux le plus élevé, tout compris : **{exemple:so_t}**.

[voir] Au centre : « Renforts qui conviennent ».

## Cas particuliers

### Kerto ou acier ?

Le Kerto-S est un lamibois : des feuilles d'épicéa collées dans le même sens. Deux pièces se montent à la main, se coupent à la scie et se passent d'éclisse. Mais il est quinze fois moins raide que l'acier : il aide une poutre un peu faible, rarement une poutre très insuffisante. Comparez les deux dans « Renforts qui conviennent ».

### Les boulons de l'âme, contre le bois

Le dos du U est plaqué contre le bois : les têtes des boulons d'âme n'ont pas de place. Creuser le bois à cet endroit l'affaiblit. Mieux vaut des boulons qui traversent aussi la poutre, ou des têtes fraisées, à calculer à part.

### Le renfort ne va pas jusqu'aux murs

Choisissez « Arrêtés au bord des murs ». Les bouts du renfort s'accrochent alors au bois, qui garde tout l'effort tranchant et tout l'appui. Cela ne convient pas si les bouts de la poutre sont abîmés.

### Pourquoi pas des UAP ?

Les profilés UAP ne figurent plus au catalogue employé ici. Les UPE, à ailes parallèles eux aussi, les remplacent ; l'écrou y porte à plat. Les ailes des UPN sont en pente : il faut des rondelles biaises.

## Ce qu'il faut relever avec soin

- **La section du bois**, au milieu et près des murs.
- **L'état des bouts**, dans les murs : c'est là que le bois pourrit. Percer ou sonder.
- **La flèche**, avec un fil tendu, et ce que porte le plancher ce jour-là.
- **Les entailles et les gros nœuds**, surtout en bas, au milieu.
- **Le chemin d'accès** : escalier, paliers, longueur qui peut tourner.

## Que faire si le verdict est NOK ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Flèche | Soulager la poutre avant la pose ; renfort plus haut |
| Boulon d'éclisse | Passer de 4 à 6 boulons ; couper au quart ; diamètre plus grand |
| Boulons courants | Les rapprocher ; un diamètre au-dessus |
| Appui du bois | Poser les renforts sur les murs ; sabot ou corbeau |
| Pièce trop lourde | Kerto ; deux coupes ; U plus petit de chaque côté |

## Ce que cette page ne vérifie pas

- La torsion due à un renfort d'un seul côté, et le déversement : le plancher et les boulons sont supposés tenir le haut de la poutre et du renfort.
- Les entailles, les vibrations du plancher, l'incendie. L'acier apparent perd vite sa résistance au feu.
- Le mur sous les appuis, et l'âme du U à cet endroit.
- Le glissement des boulons dans le bois et la flèche d'effort tranchant, qui ajoutent un peu de flèche.
- La place des boulons près des bords du bois (EN 1995-1-1, tableau 8.4).

- Les boulons entre le bois et le Kerto : leurs formules (EN 1995-1-1, 8.6 et 8.7) restent à confronter au texte de la norme.

Hypothèses : appuis simples ; boulons 8.8, filetage dans le plan de cisaillement ; effet de corde négligé ; valeurs recommandées par les Eurocodes. Les annexes nationales françaises n'ont pas été lues : elles peuvent modifier ces valeurs.

Sources : EN 1995-1-1:2004 et A1:2008 ; EN 1993-1-1:2005 ; EN 1993-1-8:2005 ; classes de bois : extrait de la NF EN 338 dans le guide d'initiation à la charpente du Codifab ; Kerto-S : déclaration de performances de Metsä Wood du 10 juillet 2023 ; profilés : catalogue ArcelorMittal V2026-3, pages 104 à 109.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_bois} résultats sont comparés à un second programme, écrit séparément : poutres, renforts et éclisses tirés au hasard, et inertie des U recalculée d'après leurs cotes. L'écart le plus grand est de {exemple:e_bois} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi 6 boulons valent-ils mieux que 4 ?

Deux boulons dans l'âme sont nécessaires pour l'effort tranchant. Avec 4 boulons, il n'en reste qu'un par aile, qui prend tout l'effort de flexion. Avec 6, il y en a deux : chacun en prend la moitié.

### Pourquoi couper au tiers plutôt qu'au milieu ?

Le moment y est un peu plus faible, et l'on évite le point de plus grande flèche. Le gain reste modeste : au quart, il est bien plus net, mais la grande pièce est plus lourde.

### Peut-on souder sur place ?

Une soudure bien faite évite l'éclisse boulonnée. Contre du bois sec et un plancher ancien, le risque d'incendie est sérieux : à réserver à une entreprise équipée.

### Faut-il redresser la poutre ?

Pas forcément. Les étais servent à la décharger, pour que le renfort porte aussi le poids du plancher. Remonter d'un coup une poutre déformée depuis longtemps peut la fendre, et fissurer les cloisons.
