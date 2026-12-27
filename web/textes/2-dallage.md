---
onglet: "Dallage"
titre: "Dallage sur terre-plein"
normes: "DTU 13.3, annexe C, édition de 2005 ; NF P94-261 pour le sol"
chapeau: "Une dalle posée sur le sol, qui la porte partout. Portée par des poutres au-dessus d'un vide, c'est un plancher : voir les deux onglets suivants."
groupes: { geometrie: "Dallage et joints", sol: "Sol sous le dallage", etat: "État relevé", charge: "Charge à étudier" }
modes: { repartie: "Stockage étalé", machine: "Machine à 4 pieds", pied: "Un pied" }
unites: { repartie: "kN/m²", machine: "kN par pied", pied: "kN" }
champs:
  H: "Épaisseur du béton"
  fck: "Béton, fck"
  X: "Dallage, longueur x"
  Y: "Dallage, largeur y"
  sx: "Joints sciés, tous les (x)"
  sy: "Joints sciés, tous les (y)"
  fx: "Fractionnement, tous les (x)"
  fy: "Fractionnement, tous les (y)"
  e1: "Couche de forme : épaisseur"
  E1: "Forme : module E"
  q1: "Forme : résistance qd"
  i1: "Forme : enfoncement"
  k1: "Forme : rapport k = E / qd"
  e2: "Sol naturel : épaisseur"
  E2: "Sol : module E"
  EM: "Sol : module EM"
  al: "Sol : coefficient α"
  q2: "Sol : résistance qd"
  i2: "Sol : enfoncement"
  k2: "Sol : rapport k = E / qd"
  E3: "Au-dessous : module E du terrain dur"
  wf: "Fissure la plus ouverte"
  df: "Décalage entre deux panneaux"
  q: "Charge étalée"
  Q: "Charge par pied"
  plat: "Côté de la platine"
  a: "Pieds, sens x"
  c: "Pieds, sens y"
  x: "Centre, depuis la gauche"
  y: "Centre, depuis le bas"
listes:
  essai: { titre: "Essai qui donne le module du sol", v_pressio: "Pressiomètre", v_panda: "Pénétromètre Panda", v_dcp: "Pénétromètre DCP", v_module: "Module déjà connu" }
  scie: { titre: "Joints sciés", v_1: "reliés par un treillis continu", v_0: "non reliés" }
  coupe: { titre: "Joints de fractionnement", v_1: "reliés par des goujons ou un clavetage", v_0: "lisses, non reliés" }
aides_essais:
  pressio: "E = EM / α. Pour un sol ordinaire (normalement consolidé), α vaut 2/3 dans l'argile, 1/2 dans le limon, 1/3 dans le sable, 1/4 dans la grave."
  panda: "E = k × qd. Le rapport k se cale à côté d'un pressiomètre ou d'une plaque. À défaut, rester prudent : 2,4 pour un limon, 1,6 pour un sable."
  dcp: "qd ≈ 100 / enfoncement par coup, en mm. Puis E = k × qd, avec un k calé à côté d'un pressiomètre ou d'une plaque. À défaut : 2,4 pour un limon, 1,6 pour un sable."
  module: "Module de longue durée, donné par une étude de sol."
aides:
  etat: "Saisir 0 si rien n'est visible."
  usage: "L'essieu est essayé seul au milieu, au ras des joints et des bords et dans les angles de chaque panneau. Il est majoré par le trafic et par l'effet du roulage, × 1,15 (DTU 13.3 de 2005, 6.2)."
  geometrie: "Joints sciés : 6 m au plus à l'intérieur (DTU 13.3, 5.6.6). Fractionnement : le DTU ne fixe pas de distance ; 18 et 12 m sont un exemple. Sur un ouvrage existant, saisir les distances mesurées. Épaisseur : sur carotte, au point le plus mince."
  sol: "Sans terrain dur repéré, saisir au-dessous le même module que le sol naturel. Épaisseur de forme inconnue : saisir 0."
couches: { beton: "dallage en béton", forme: "couche de forme", sol: "sol naturel", fond: "terrain dur" }
vues:
  plan:
    titre: "Les joints et la charge admissible, vus de dessus"
    glisser: "La couleur donne la charge permise quand le centre de la machine, ou le pied, est à cet endroit. Faites glisser la charge pour essayer."
    partout: "La charge couvre le dallage, loin des joints libres."
  coupe:
    titre: "Coupe A-A : la charge étudiée, le béton et le sol"
    texte: "Même charge et mêmes joints que sur le plan. Pour une machine, la coupe passe par deux des quatre pieds, vers le joint le plus proche. En bleu, la zone de sol qui réagit sous chaque pied, de largeur Deq. Les lignes brisées indiquent que chaque couche continue au-delà du dessin. Une couche de plus de 3 m est dessinée raccourcie."
    scie: "joint scié"
    coupe: "fractionnement"
    bord: "bord"
  joints:
    titre: "Les deux sortes de joints, en coupe"
    texte: "Schéma de principe, sans échelle."
    scie: "Joint scié"
    scie_relie: "fissure guidée par le trait de scie ; le treillis relie"
    scie_libre: "fissure guidée par le trait de scie ; rien ne relie"
    coupe: "Joint de fractionnement"
    coupe_relie: "coupé sur toute l'épaisseur ; un goujon relie"
    coupe_libre: "coupé sur toute l'épaisseur ; rien ne relie"
  doute:
    titre: "Et si le sol était plus mou ?"
    texte: "Le module du sol naturel est la donnée la moins sûre. Le grand point est votre valeur."
    axe: "module du sol naturel (MPa)"
    taux: "Taux de travail le plus élevé"
legende:
  scie: "joint scié"
  coupe: "joint de fractionnement ou bord"
  carte: "Charge admissible, en {u} :"
  refus: "moins de {q} : refusé"
  dehors: "un pied sortirait du dallage"
resume:
  H: "Épaisseur"
  panneau: "Panneau"
  Deq: "Largeur de sol qui réagit"
  contrainte: "Contrainte / limite"
  w: "Enfoncement élastique"
# Après la barre | : l'article ou la limite, affiché entre parenthèses
verifs:
  R: "Flexion sous la charge étalée | DTU 13.3, C.4.1.6"
  C: "Flexion sous un pied | C.4.1.4"
  B: "Flexion près d'un joint | C.4.2.4"
  A: "Flexion dans un angle | C.4.2.3"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  trop_grande: "La machine est plus grande que le dallage."
  rapport: "Panneaux trop allongés (rapport {r}) : le DTU 13.3 demande un rapport de 1 à 1,5, sauf en périphérie."
  fraction: "Un joint de fractionnement tombe sur un joint de retrait : ils sont dessinés tous les {x} et {y} m."
  a_cheval: "Machine à cheval sur un joint : chaque panneau est vérifié avec ses propres pieds, sans compter sur l'aide d'un voisin déjà chargé ; puis les quatre pieds ensemble, comme sans joint."
  ramenee: "La position saisie sort du dallage : la charge est ramenée au bord."
  calage: "Un pénétromètre ne mesure pas un module : le résultat vaut ce que vaut le rapport k."
  calage_dcp: "Un pénétromètre ne mesure pas un module : le résultat vaut ce que vaut le rapport k. De plus, la conversion du DCP a été établie sur une grave."
  sol_mou: "Avec un sol deux fois plus mou, le taux passerait à {t} : à vérifier avant d'accepter la charge."
  platine: "Sous une platine de 20 cm, les calculs par éléments finis du guide trouvent au centre environ le double de cette contrainte : élargir la platine."
  poinconnement: "Plus de 80 kN par pied : le DTU 13.3 demande aussi de vérifier le poinçonnement. Non fait ici."
  stockage: "Valable à plus de {l} m d'un joint libre."
  fissure: "Une fissure traversante se comporte comme un joint libre. Pour l'étudier, placez la charge au bord, avec des joints sciés « non reliés »."
  desaffleur: "Décalage de {d} mm entre panneaux : les joints ne relient plus, ou le sol s'est creusé. Choisir « non reliés »."
  panneau: "Panneau très grand : le DTU 13.3 limite l'écart entre joints à 6 m environ sous abri. Chercher des fissures."
calcul_note: "DTU 13.3, annexe C (édition de 2005). Charges de service, non majorées : la sécurité est dans la contrainte limite."
calcul:
  t1: "1. Le module du sol"
  module_de: "Module, {s}"
  saisi: "valeur saisie"
  t2: "2. Le béton et le sol ensemble"
  beton: "Module du béton de longue durée"
  deq: "Largeur de sol qui réagit"
  part: "Part de chaque couche"
  part_f: "dans l'enfoncement sous une charge isolée"
  limite: "Contrainte limite du béton"
  t3: "3. Loin des joints"
  moment: "Moment sous la charge étalée"
  seul: "Moment sous un pied seul"
  ensemble: "Avec l'effet des autres pieds"
  ensemble_f: "somme des moments, dans la direction la plus défavorable"
  contrainte: "Contrainte"
  tassement: "Enfoncement sous un pied seul"
  t4: "4. Près des joints"
  souleve: "Bande soulevée par le retrait"
  bord: "Charge de bord équivalente, bord le plus chargé"
  angle: "Charge d'angle équivalente"
  en_l_air: "le bord reste en l'air, il faudrait {q} kN pour le plaquer"
  pose: "le bord est plaqué au sol, dès {q} kN"
  loin: "Joints"
  loin_f: "aucun pied dans la bande soulevée"
guide:
  - "{renvoi:ch-dal-methode} : la méthode complète"
  - "{renvoi:f-calage} : caler un pénétromètre"
  - "{renvoi:f-mat-panda} : le Panda"
  - "{renvoi:f-mat-dpl} : le DCP et le DPL"
  - "{renvoi:f-mat-pressiometre} : le pressiomètre"
  - "{renvoi:ch-dal-renforts} : les renforts"
---

Un dallage ne franchit rien : il est couché sur le sol, qui le porte partout. C'est ce qui le distingue d'un plancher, qui passe au-dessus du vide et s'appuie sur des poutres. Sa solidité dépend donc de deux choses : le béton, et le sol en dessous.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ». L'exemple est une machine à quatre pieds de 20 kN, au milieu d'un panneau de 6 m. Les formules sont celles du DTU 13.3, avec les charges réelles, non majorées.

### 1. Le module du sol

Le module dit combien le sol s'écrase sous une charge. Ici, il vient d'un essai au pénétromètre Panda, qui donne la résistance de pointe q<sub>d</sub>. Le rapport k se règle par une mesure au pressiomètre ou à la plaque, faite à côté.

[formule] Module, sol naturel | E<sub>s</sub> = k q<sub>d</sub>

[exemple] E<sub>s</sub> = 2,67 × 2,2 = **{exemple:dl_E} MPa**.

[voir] Au centre : « Coupe A-A : la charge étudiée, le béton et le sol ».

### 2. La raideur du béton

Sous une charge qui reste, le béton se raccourcit avec le temps : c'est le fluage, φ. On réduit son module.

[formule] Module du béton de longue durée | E<sub>bv</sub> = E<sub>cm</sub> / (1 + φ)

[exemple] φ = {exemple:dl_phi} ; E<sub>bv</sub> = **{exemple:dl_Eb} MPa**.

### 3. La largeur de sol qui réagit

Le béton étale la charge sur le sol. Plus il est épais, ou plus le sol est mou, plus cette largeur est grande. K est la raideur de toutes les couches de sol réunies. Comme K dépend de D<sub>eq</sub>, la page procède par essais successifs.

[formule] Largeur de sol qui réagit | D<sub>eq</sub> = 1,72 (E<sub>bv</sub> H³ / K)<sup>1/4</sup>, H étant l'épaisseur du béton

[exemple] K = {exemple:dl_K} kN/m³ ; D<sub>eq</sub> = **{exemple:dl_D} m**.

### 4. Ce que le béton accepte

On ne compte pas sur les aciers : le béton doit résister seul, sans fissurer.

[formule] Contrainte limite du béton | σ<sub>lim</sub> = 0,21 f<sub>ck</sub><sup>2/3</sup>

[exemple] 0,21 × 25<sup>2/3</sup> = **{exemple:dl_sl} MPa**.

### 5. Ce que la charge demande

Sous un pied, le béton se creuse et sa face du bas s'étire. Les autres pieds ajoutent leur effet, selon leur distance.

[formule] Moment sous un pied seul | M = Q / 8

[formule] Avec l'effet des autres pieds | somme des moments, dans la direction la plus défavorable

[formule] Contrainte | σ = 6 M / H²

[exemple] Q / 8 = {exemple:dl_M8} kN·m/m ; avec les autres pieds : {exemple:dl_M} kN·m/m ; σ = {exemple:dl_s} MPa. Taux : {exemple:dl_s} / {exemple:dl_sl} = **{exemple:dl_t}**.

[voir] À droite : « Flexion sous un pied ».

### 6. Le verdict

On garde le taux le plus élevé, au milieu et près des joints. La page refait ce calcul en chaque point pour tracer la carte.

[exemple] À cet endroit, la page accepte **{exemple:dl_adm} kN** par pied au lieu de 20.

[voir] Au centre : « Les joints et la charge admissible, vus de dessus ».

## Cas particuliers

### Un pied près d'un joint ou dans un angle

En séchant, le béton se relève le long des joints. Un pied posé là appuie sur un porte-à-faux. Si le joint est relié au panneau voisin, celui-ci prend une part ω de la charge.

[formule] Bande soulevée par le retrait | L<sub>s</sub> = (0,0375 ε E<sub>bv</sub> H / γ)<sup>1/2</sup>

[formule] Charge de bord équivalente, bord le plus chargé | Q<sub>e</sub> = (1 − ω) × 6 H / (L + 6 H) × Σ Q (1 − d / L<sub>s</sub>), d étant la distance au joint

[formule] Charge d'angle équivalente | Q<sub>e</sub> = (1 − ω) Σ Q (1 − d / L<sub>s</sub>)

[exemple] Le même engin poussé dans l'angle du dallage, où rien ne le relie, atteindrait un taux de **{exemple:dl_angle}**. L'emplacement compte plus que la charge.

[voir] À droite, quand un pied est près d'un joint : « Flexion près d'un joint » et « Flexion dans un angle ».

### Joint scié ou joint de fractionnement

- **Le joint scié** est une simple entaille en haut du béton, faite peu après le coulage. Le béton fissure dessous, en ligne droite. Si un treillis continu traverse la fissure, les deux panneaux restent reliés.
- **Le joint de fractionnement** coupe toute l'épaisseur. C'est souvent un arrêt de coulage, entre deux journées de travail. Sans goujon ni clavetage, chaque côté travaille seul : c'est la ligne la plus fragile du dallage.

Pour un dallage non armé, le DTU 13.3 (5.6.6) limite l'écart des joints de retrait à 6 m à l'intérieur d'un bâtiment (5 m dehors), avec des panneaux au plus une fois et demie plus longs que larges. Il demande aussi un plan des joints, sans joints en quinconce. Il ne fixe pas de distance pour les arrêts de coulage : ils tombent en général sur un joint de retrait (5.6.1).

La carte en couleur montre l'effet de ces joints. Les bandes claires ou rouges, le long des traits forts, sont les endroits à éviter.

### Un stockage étalé

Choisissez « Stockage étalé ». Le sol compte alors beaucoup plus, car la charge l'écrase en profondeur.

[formule] Moment sous la charge étalée | M = 0,035 q D<sub>eq</sub>²

### Le sol est connu par un autre essai

Le module dit combien le sol s'écrase sous une charge. Trois chemins mènent à lui.

- **Le pressiomètre** gonfle une sonde dans un forage. Il mesure un module, EM. On le divise par α, un coefficient lié à la nature du sol. C'est le chemin le plus sûr, mais il demande une entreprise spécialisée.
- **Le Panda** enfonce une tige à coups de marteau et mesure la résistance de pointe qd, en MPa. Il passe dans un trou de carotte.
- **Le DCP** compte l'enfoncement à chaque coup d'une masse. Plus la tige descend, plus le sol est mou.

Le DTU 13.3 est net : un pénétromètre dynamique repère les couches molles, mais ne donne pas leur module. Il faut donc un étalon : une mesure au pressiomètre ou à la plaque, faite à côté, qui donne le rapport k entre le module et qd. Ce même k sert ensuite partout où le sol est de même nature.

Sans étalon, la page propose des valeurs basses : 2,4 pour un limon, 1,6 pour un sable. Elles viennent d'une seule étude, sur deux sols. Il faut l'écrire dans la note.

### Le sol au juste coût

Une étude de sol complète est longue et chère. Elle n'est utile que si elle peut changer la réponse.

1. **Cherchez ce qui existe déjà** : plans et ancienne étude de sol, forages voisins et carte géologique, consultables sans frais sur [InfoTerre](https://infoterre.brgm.fr), le site du BRGM.
2. **Mesurez par les trous de carotte** : le pénétromètre donne la résistance du sol, une tarière à main ramène sa nature.
3. **Calculez deux fois**, avec le sol le plus mou possible, puis le plus raide. Le bouton ± le fait en une fois.
4. **Comparez.** Si la réponse est la même, un essai de plus n'y changerait rien : écrivez-le dans l'avis. Si elle bascule, faites mesurer la couche qui la fait basculer, et elle seule.

[exemple] Dallage de l'exemple, avec un sol deux fois plus mou, puis deux fois plus raide. Machine : taux de **{exemple:dl_mou}**, puis **{exemple:dl_raide}**. Stockage étalé : **{exemple:dl_smou}**, puis **{exemple:dl_sraide}**. La réponse ne change pas : ici, un essai de plus n'y changerait rien.

Un géotechnicien s'impose dans quatre cas : la réponse bascule et la charge est lourde ; le dallage s'est déjà enfoncé ; le sol est un remblai récent, une argile molle ou de la tourbe ; on prévoit une fondation nouvelle. Demandez alors un diagnostic limité à la question posée (mission G5 de la norme NF P94-500), avec le module E<sub>M</sub> et le coefficient α de chaque couche.

### Dallage ou plancher ?

| | Dallage | Plancher |
|---|---|---|
| Ce qui le porte | Le sol, partout | Des poutres ou des murs |
| Ce qu'il y a dessous | De la terre, des cailloux | Du vide, une cave, un étage |
| Aciers | Souvent aucun qui compte | Indispensables |
| Données à mesurer | Épaisseur, joints, sol | Aciers, épaisseur, portées |

En cas de doute, percer un petit trou. Un dallage peut aussi cacher un vide, ou reposer sur des longrines : il travaille alors comme un plancher, et cette page ne vaut plus.

## Ce qu'il faut relever avec soin

- **L'épaisseur**, sur au moins trois carottes. Elle varie souvent de plusieurs centimètres.
- **Les joints** : où ils sont, et s'ils relient les panneaux. Un joint scié sur un treillis continu relie ; un arrêt de coulage lisse, non.
- **Le sol sous chaque carotte**, au pénétromètre, jusqu'au refus. Un remblai mal tassé le long d'un mur ou d'une tranchée change tout.
- **Les vides** : un son creux au marteau demande une vérification avant toute charge.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Un angle ou un joint | Déplacer la charge vers le milieu du panneau ; relier les panneaux par des goujons |
| Un pied, au milieu | Élargir les platines ; poser un châssis qui répartit |
| Un stockage | Baisser la hauteur ; vérifier le sol ; refaire le dallage plus épais |

Le détail des renforts est dans le {renvoi:ch-dal-renforts}.

## Ce que cette page ne vérifie pas

- Les dallages armés, à fibres, précontraints ou posés sur isolant.
- La portance du sol et les tassements d'ensemble, avec leurs écarts d'un point à l'autre.
- Un chariot qui roule à côté d'un stockage ou d'une machine : l'essieu est vérifié seul. Les chocs, les vibrations, le gel dehors.
- Les vides sous le dallage, les remblais non stabilisés, les argiles qui gonflent.
- Une machine et un stockage voisins, ou deux machines proches.
- Un chargement dehors : les écarts de température y sont plus forts.

Hypothèses : dallage non armé, sous abri, humidité 50 % ; charges de longue durée ; écart de température de 20 °C par mètre d'épaisseur ; retrait de 0,4 mm par mètre ; ω = 0,5 pour un joint relié et 0 pour un joint libre, moins dans les angles ; bord du dallage libre. Les formules sont celles de l'édition de 2005 du DTU 13.3. Coefficients α : guide du Cerema pour la NF P94-261, tableau 23.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_dallage} résultats sont comparés à ceux des programmes du guide, dont une centaine de dallages tirés au hasard. L'écart le plus grand est de {exemple:e_dallage} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Le treillis soudé du dallage ne sert-il à rien ?

Il sert à garder les fissures fermées et à relier les panneaux au droit des joints sciés. La page ne compte pas sur lui pour la résistance : trop mince, ou tombé au fond pendant le coulage, il ne reprend presque rien.

### Panda ou DCP : lequel choisir ?

Le Panda mesure l'énergie de chaque coup et donne directement qd. Le DCP est plus simple, et sa conversion en qd ajoute une incertitude. Les deux demandent un étalon.

### Puis-je me contenter d'un essai au pénétromètre, sans étalon ?

Pour repérer une zone molle, oui. Pour accepter une charge proche de la limite, non. Regardez le graphique « Et si le sol était plus mou ? » : s'il passe au-dessus de 1 à gauche de votre valeur, faites faire un essai au pressiomètre.

### Pourquoi le module du sol compte-t-il si peu sous une machine ?

Loin des joints, la contrainte sous un pied dépend surtout de l'épaisseur du béton. Le sol compte beaucoup plus pour un stockage étalé, qui l'écrase en profondeur.

### Quelle est la différence avec l'essai à la plaque ?

La plaque mesure un module, mais seulement sur le premier demi-mètre. Elle juge la couche de forme, pas le sol mou caché plus bas. Et il faut un camion pour appuyer dessus.
