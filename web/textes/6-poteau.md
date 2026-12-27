---
onglet: "Poteau"
titre: "Poteau"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1)"
chapeau: "Un poteau rectangulaire, chargé au milieu comme presque toujours en bâtiment. Un décalage de la charge peut être ajouté."
groupes: { geometrie: "Dimensions", charge: "Charges en haut du poteau", aciers: "Barres relevées", materiaux: "Matériaux", decalage: "Cas rare : charge pas au milieu", reglages: "Réglage du fluage", etat: "État relevé", renfort: "Renfort : béton ajouté autour" }
unites: { poteau: "kN d'exploitation" }
champs:
  NG: "Poids permanent : planchers, poutres, toiture"
  NQ: "Ce qui vient et repart : personnes, stockage, machines"
  ex: "De combien la charge est décalée"
  b: "Côté b"
  h: "Côté h"
  H: "Hauteur libre, du sol au dessous de la poutre"
  nx: "Barres en haut de la coupe"
  ny: "Barres sur un côté de la coupe"
  o: "Barres : Ø"
  c: "De la face au centre des barres"
  oc: "Cadres : Ø"
  ec: "Cadres : espacement"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  M: "Moment apporté par la poutre, déjà majoré"
  phief: "Fluage effectif φef"
  r: "Barres rouillées : Ø restant"
  ep: "Éclats : béton perdu par face"
  wf: "Fissure la plus ouverte"
  ej: "Béton ajouté sur chaque face"
  jx: "Barres neuves en haut de la coupe"
  jy: "Barres neuves sur un côté de la coupe"
  oj: "Barres neuves : Ø"
  cj: "Barres neuves : de la face à leur centre"
aides:
  geometrie: "Appuis : rotules en cas de doute, c'est prudent si des murs ou des croix tiennent le bâtiment ; sinon, tête déplaçable. Sur la coupe, b est le côté horizontal et h le côté vertical."
  decalage: "Laisser 0 dans le cas courant. Sinon, la charge se décale vers le haut de la coupe : on peut aussi y faire glisser la croix bleue. Le moment sert pour un poteau de rive ou d'angle coulé avec la poutre ; il pousse dans le même sens."
  charge: "Vous ne les connaissez pas ? L'onglet Descente de charges les calcule à partir du plancher et les reporte ici. Ne pas compter le poids du poteau : la page l'ajoute."
  aciers: "Les barres d'angle comptent deux fois : un poteau à 4 barres se saisit 2 et 2."
  reglages: "φef = 2 : valeur courante si l'on ne sait rien. La réduire suppose un calcul (5.8.4)."
  etat: "Ø restant : mesurer la barre la plus rongée, au pied à coulisse, après brossage. Saisir 0 si elle est saine. Éclats : supposés sur les quatre faces, c'est prudent."
  renfort: "Béton coulé tout autour, avec des barres neuves ; même béton et même acier que l'ancien, supposés parfaitement liés. À faire étudier par un ingénieur."
listes:
  appuis: { titre: "Appuis du poteau", v_rr: "Rotule en pied et en tête (β = 1)", v_er: "Encastré en pied, rotule en tête (β = 0,7)", v_ee: "Encastré en pied et en tête (β = 0,5)", v_ed: "Bi-encastré déplaçable (β = 1)", v_el: "Encastré en pied, libre en tête (β = 2)" }
vues:
  elev:
    titre: "Élévation et flambement"
    texte: "À gauche, le poteau et ses barres. À droite, le schéma de calcul : forces, appuis et forme du flambement, très exagérée."
    barres: "Ferraillage"
    schema: "Schéma de calcul"
    decalage: "décalée de {e} cm"
    petit: "flèche réelle : moins de 1 mm"
    pli: "flèche réelle : environ {w} mm"
    fissure: "flèche réelle : non estimé"
    l_barres: "{n} Ø {o}, cadres Ø {c} tous les {e} cm"
    l_zone: "sur {z} cm en pied et en tête, cadres plus serrés (9.5.3) ; e : écart maximal pour un poteau neuf"
    l_charge: "charge majorée (ELU)"
    l_reaction: "réaction de la semelle"
    l_nul: "moment nul : le poteau peut y tourner"
    rr: "Rotules en pied et en tête : le poteau se courbe d'un seul ventre sur toute sa hauteur. l0 = H. C'est le choix prudent en bâtiment."
    er: "Pied encastré, rotule en tête : le pied retient la courbure. l0 = 0,7 H, valeur d'un encastrement parfait."
    ee: "Encastré aux deux bouts : seule la moitié du milieu plie comme un poteau articulé. l0 = 0,5 H, valeur d'un encastrement parfait."
    ed: "Encastré aux deux bouts, mais la tête se déplace sur le côté : rien ne contrevente le bâtiment. Le moment est nul à mi-hauteur. l0 = H, valeur d'un encastrement parfait."
    deplace: "déplacement en tête : dépend du bâtiment"
    el: "Libre en tête : rien ne retient le haut, le poteau balance comme un mât. l0 = 2 H."
  coupe:
    titre: "Coupe A-A"
    texte: "Cotes en cm. Faites glisser la croix bleue vers le haut pour décaler la charge."
    barres: "{n} Ø {o}, {a} cm²"
    requis: " pour {r} requis"
    cadres: "cadre Ø {o}, enrobage {c} mm"
    libre: "Distance libre entre barres : {l} mm, pour {m} mm au moins (8.2 ; granulat de 20 mm)."
    charge: "la charge, telle que saisie"
    ecart: "e : écart fictif, ajouté par sécurité même si la charge est au milieu"
  ordre:
    titre: "Second ordre"
    texte: "Le poteau est-il assez mince pour que le flambement compte ?"
    elancement: "Élancement (hauteur / épaisseur)"
    limite: "limite"
    ecarts: "Écarts cumulés"
    decale: "décalage saisi"
    poutre: "poussée de la poutre"
    minimum: "excentricité minimale e0"
    aplomb: "imperfection ei = l0 / 400"
    pli: "flambement, à la rupture"
    compte: "λ dépasse la limite : le flambement est compté."
    neglige: "λ est sous la limite : le flambement est négligé."
    oui: "la section tient."
    non: "la section ne tient pas."
  armatures:
    titre: "Armatures nécessaires et barres du commerce"
    texte: "Pour la charge étudiée, avec la même section de béton et la même nuance d'acier. À comparer aux barres relevées."
    barres: "Barres du poteau"
    calcul: "Nécessaire en compression et flambement"
    beton_seul: "le béton seul suffit"
    minimum: "Minimum de l'Eurocode 2"
    releve: "Relevé"
    choix: "Barres qui conviennent"
    proche: "au plus proche"
    ecart: "Écart"
    cadres: "Cadres"
    faces: "{x} en haut et en bas, {y} sur les côtés"
    avis_non: "second avis : {p}, refusé"
    avis_oui: "second avis : {p}, admis"
    avis_hors: "second avis : ne s'applique pas"
    pas: "HA {o}, {s} cm"
    impossible: "Section de béton trop petite : même avec 4 % d'acier, le maximum, le poteau ne tient pas."
    hypotheses: "Un seul diamètre par solution, 2,5 cm libres au moins entre barres, même enrobage que le relevé. Chaque solution est recalculée en entier, flambement compris. Barres d'angle comptées dans les deux sens. Cadres : écart en partie courante, à multiplier par 0,6 près des planchers et des poutres (9.5.3). Second avis : la formule française simplifiée, plus sévère, valable pour deux lits de barres ; préférer une solution admise par les deux."
    chemise: "Poteau chemisé : le verdict compte déjà les barres ajoutées. Modifiez-les sous « Renfort » pour trouver ce qui suffit."
  grandeurs:
    titre: "Grandeurs de calcul"
    texte: "Les nombres derrière le verdict, dans le sens le plus chargé."
    charge: "Charge majorée"
    l0: "Longueur de flambement"
    lam: "Élancement"
    lim: "Élancement limite"
    e1: "Écart dû au moment saisi"
    e0: "Écart minimal"
    ei: "Défaut d'aplomb"
    base: "Écart hors flambement"
    requis: "Section d'acier nécessaire"
    e2: "Écart dû au flambement"
    etot: "Écart total"
    MEd: "Moment à reprendre"
    MRd: "Moment que la section reprend"
    NRd: "Résistance en compression seule"
    rp_oui: "Second avis : la formule française simplifiée donne {n} kN, soit un taux de <b>{p}</b>. Elle tient aussi."
    rp_non: "Second avis : la formule française simplifiée donne {n} kN, soit un taux de <b>{p}</b>. Elle ne tient pas."
    rp_hors: "Second avis : la formule française simplifiée ne s'applique pas à ce poteau."
  pratique:
    titre: "Règles de construction"
    texte: "Le relevé comparé aux règles d'un poteau neuf (article 9.5). Un ouvrage ancien peut s'en écarter."
    regle: "Règle"
    releve: "Relevé"
    limite: "Neuf"
    etat: "État"
    mini: "Acier, au moins"
    maxi: "Acier, au plus"
    barres: "Diamètre des barres"
    cadres: "Diamètre des cadres"
    courant: "Écart entre cadres"
    bouts: "Écart entre cadres, sur {z} cm près des planchers et des poutres"
    ok: "OK"
    nok: "hors règle"
    voir: "à relever"
resume:
  requis: "Acier nécessaire"
  releve: "Relevé"
  cadres: "Cadres"
  moment: "MEd / MRd"
  effort: "NEd / NRd"
verifs:
  X: "Compression et flambement, vers le haut de la coupe | 6.1 et 5.8.8"
  Y: "Compression et flambement, vers le côté de la coupe | 6.1 et 5.8.8"
  N: "Compression seule | 6.1"
chercher:
  page: "Essaie du béton ajouté sur chaque face, de 8 à 30 cm, avec des barres neuves HA 12 à HA 25."
  page_rien: "Il faut moins de charge, un appui de plus, ou l'étude d'un autre renfort."
  epaisseur: "{e} cm par face"
  chemise: "{e} cm de béton par face, {n} HA {o}"
  coupe: "poteau de {b} × {h} cm, {a} cm² de barres neuves"
alertes:
  favorable: "Le cas le plus sévère est celui du poteau peu chargé : le poids seul, compté à 1,0 (N = {n} kN), avec le même moment. Peu comprimé, un poteau résiste moins bien à la flexion."
  recoupe: "Les deux méthodes ne sont pas d'accord : la formule française simplifiée donne un taux de {p}. Ne pas s'appuyer sur ce verdict sans l'avis d'un ingénieur."
  encastre: "Un encastrement parfait n'existe pas : le vrai β est plus grand que celui du schéma. À ne garder que si la semelle ou les poutres bloquent vraiment la rotation ; sinon, choisir des rotules."
  deplacable: "Tête déplaçable : avec β = 1, les poutres et la semelle sont supposées bloquer parfaitement la rotation. Dans un vrai portique, β est plus grand : 1,22 au moins avec la souplesse minimale conseillée par l'Eurocode 2 (5.8.3.2). Cette page ne compte pas les forces horizontales (vent, chocs) : à faire étudier par un ingénieur."
  libre: "Poteau libre en tête : le bâtiment n'est pas tenu par ses murs. Cette page ne compte pas les forces horizontales (vent, chocs) : à faire étudier par un ingénieur."
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  c: "Les barres se croisent, ou sortent du béton : vérifiez la distance de la face au centre des barres."
  eclats: "Les éclats ont emporté plus de la moitié du poteau : décharger et étayer sans attendre."
  effort: "Saisissez une charge : sans elle, il n'y a rien à vérifier."
  elance: "Poteau élancé (λ = {l}, pour {m} sans effet notable) : le calcul ajoute une réserve pour le flambement."
  peu_acier: "Trop peu de barres : {a} cm², pour {m} cm² au moins (article 9.5.2)."
  trop_acier: "Plus de 4 % d'acier : vérifiez la saisie (article 9.5.2)."
  cadres: "Cadres trop espacés : {a} cm, pour {m} cm au plus (article 9.5.3). Les barres peuvent se tordre entre deux cadres."
  cadres_fins: "Cadres trop fins : 6 mm au moins, et le quart du diamètre des barres (article 9.5.3)."
  voile: "Un côté dépasse quatre fois l'autre : c'est un voile, avec d'autres règles (article 9.6)."
  autre_sens: "La charge est décalée vers le haut de la coupe, mais c'est l'autre sens, plus mince, qui décide : les schémas montrent celui-là."
  eclat: "Béton éclaté sur {e} cm par face : retiré du calcul. Un poteau éclaté peut perdre ses cadres : à montrer à un ingénieur."
  chemise: "Renfort compté comme s'il portait dès le départ. En réalité, il ne reprend que les charges ajoutées après sa pose, sauf si le poteau est déchargé pendant les travaux."
calcul_note: "Sections 5.8.3 et 5.8.8 (flambement) et 6.1 (effort et moment ensemble) de l'Eurocode 2. Coefficients 1,35 et 1,5 : Eurocode 0."
calcul:
  t5: "{n}. Armatures nécessaires pour cette charge"
  requise: "Section d'acier nécessaire"
  minimum: "Section minimale"
  commerce: "Barres du commerce, au plus proche"
  commerce_taux: "taux le plus élevé : {p}"
  t4: "4. Second avis : formule des Recommandations professionnelles françaises"
  rp: "Charge que le poteau peut porter"
  rp_taux: "Taux, hors verdict"
  t1: "1. L'effort"
  poids: "Poids du poteau"
  resistances: "Résistances de calcul"
  section: "Section d'acier relevée"
  effort: "Effort de calcul, en pied"
  centre: "Résistance sans aucun moment"
  compression: "Compression seule"
  tX: "{n}. Dans le sens de h"
  tY: "{n}. Dans le sens de b"
  elancement: "Élancement"
  limite: "Élancement limite"
  defaut: "Défauts à compter d'office"
  decalage: "Moment dû au décalage et à la poutre"
  premier: "Moment sans le flambement"
  second: "Écart dû au flambement"
  neglige: "effet du flambement négligeable"
  total: "Moment de calcul"
  composee: "Effort et moment ensemble"
guide:
  - "{renvoi:f-db-poteau} : vérifier un poteau"
  - "{renvoi:ch-db-poteaux} : un exemple complet"
---

Un poteau descend la charge des planchers et des poutres jusqu'à la semelle. Il peut céder de deux façons : le béton s'écrase sous la compression, ou le poteau se courbe sur le côté, ce qu'on appelle le flambement. On vérifie les deux.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ».

### 1. La charge en pied du poteau

On ajoute le poids du poteau, puis on majore les charges, par sécurité : 1,35 pour ce qui pèse toujours, 1,5 pour ce qui vient et repart.

[formule] Poids du poteau | 25 × b × h × H

[formule] Effort de calcul, en pied | N<sub>Ed</sub> = 1,35 (N<sub>G</sub> + poids) + 1,5 N<sub>Q</sub>

[exemple] Poids : 25 × 0,30 × 0,30 × 2,94 = {exemple:pt_pp} kN. N<sub>Ed</sub> = 1,35 × (300 + {exemple:pt_pp}) + 1,5 × 150 = **{exemple:pt_N} kN**.

### 2. Ce que valent le béton et l'acier

On ne calcule jamais avec la résistance mesurée : on la divise par un coefficient de sécurité.

[formule] Résistances de calcul | f<sub>cd</sub> = f<sub>ck</sub> / 1,5 &nbsp;&nbsp; f<sub>yd</sub> = f<sub>yk</sub> / 1,15

[exemple] f<sub>cd</sub> = 25 / 1,5 = 16,7 MPa ; f<sub>yd</sub> = 500 / 1,15 = 435 MPa.

[formule] Section d'acier relevée | A<sub>s</sub> = nombre de barres × π Ø² / 4

[exemple] 4 barres de 16 mm : A<sub>s</sub> = **{exemple:pt_As} cm²**.

### 3. Le poteau peut-il s'écraser ?

Le béton et les barres portent ensemble. L'acier est limité à 400 MPa : il se raccourcit comme le béton, qui s'écrase avant que l'acier donne toute sa force.

[formule] Résistance en compression seule | N<sub>Rd</sub> = A<sub>c</sub> f<sub>cd</sub> + A<sub>s</sub> × 400 MPa (ou f<sub>yd</sub>, s'il est plus petit)

[exemple] N<sub>Rd</sub> = {exemple:pt_NR} kN. Taux : {exemple:pt_N} / {exemple:pt_NR} = **{exemple:pt_t0}**.

[voir] À droite : « Compression seule ».

### 4. Le poteau est-il assez mince pour flamber ?

On cherche d'abord la longueur de flambement l<sub>0</sub>, la distance entre deux points où le poteau peut tourner. Avec une rotule à chaque bout, choix prudent en bâtiment, β = 1.

[formule] Longueur de flambement | l<sub>0</sub> = β H

L'élancement λ compare cette longueur à l'épaisseur du poteau.

[formule] Élancement | λ = l<sub>0</sub> √12 / h

[formule] Élancement limite | λ<sub>lim</sub> = 20 A B C / √n

- n = N<sub>Ed</sub> / (A<sub>c</sub> f<sub>cd</sub>) : la part de la résistance du béton déjà utilisée.
- A = 1 / (1 + 0,2 φ<sub>ef</sub>) : l'effet du fluage, soit 0,71 pour φ<sub>ef</sub> = 2.
- B = √(1 + 2 ω), avec ω = A<sub>s</sub> f<sub>yd</sub> / (A<sub>c</sub> f<sub>cd</sub>) : l'aide des barres.
- C = 0,7 : valeur prudente.

Si λ reste sous la limite, on néglige le flambement. Sinon, on le compte à l'étape 5.

[exemple] λ = 2,94 × 3,464 / 0,30 = {exemple:pt_lam}. Avec n = {exemple:pt_n} et ω = {exemple:pt_om}, λ<sub>lim</sub> = {exemple:pt_lim}. Le flambement est donc compté.

[voir] Au centre : « Second ordre ».

### 5. De combien le calcul écarte-t-il la charge ?

Même si la charge est au milieu, la page compte un petit écart, car aucun poteau n'est parfait. Il a deux parts, additionnées.

[formule] Écart minimal | e<sub>0</sub> = le plus grand de h / 30 et 20 mm (6.1). Si le moment ou le décalage saisi donne davantage, c'est lui qui compte

[formule] Défaut d'aplomb | e<sub>i</sub> = l<sub>0</sub> / 400 (5.2)

[formule] Écart hors flambement | e<sub>0</sub> + e<sub>i</sub>

[exemple] {exemple:pt_emin} + {exemple:pt_ei} = {exemple:pt_e0} mm.

Si le poteau est élancé, on ajoute ce dont il se courberait juste avant la rupture.

[formule] Écart dû au flambement | e<sub>2</sub> = K<sub>r</sub> K<sub>φ</sub> × (f<sub>yd</sub> / E<sub>s</sub>) / (0,45 d) × l<sub>0</sub>² / 10

- K<sub>r</sub> = (1 + ω − n) / (0,6 + ω), au plus 1 : un poteau très chargé se courbe moins avant de céder.
- K<sub>φ</sub> = 1 + (0,35 + f<sub>ck</sub> / 200 − λ / 150) φ<sub>ef</sub>, au moins 1 : le fluage augmente la courbure.
- d : distance entre le bord comprimé et les barres tendues ; E<sub>s</sub> = 200 000 MPa.

[formule] Écart total | e = écart hors flambement + e<sub>2</sub>

[exemple] K<sub>r</sub> = {exemple:pt_Kr}, K<sub>φ</sub> = {exemple:pt_Kp}, d = {exemple:pt_d} mm : e<sub>2</sub> = {exemple:pt_e2mm} mm. e = {exemple:pt_e0} + {exemple:pt_e2mm} = **{exemple:pt_et} mm**.

[voir] Au centre : « Écarts cumulés », et la croix bleue de la « Coupe A-A ».

### 6. Le poteau tient-il, charge et flambement ensemble ?

Une charge écartée de l'axe crée un moment. On le compare à celui que la section peut reprendre sous la même charge.

[formule] Moment à reprendre | M<sub>Ed</sub> = N<sub>Ed</sub> × e

[formule] Moment que la section reprend | M<sub>Rd</sub>(N<sub>Ed</sub>) : équilibre du béton comprimé et des barres, avec 3,5 ‰ de raccourcissement au plus sur le bord

[exemple] M<sub>Ed</sub> = {exemple:pt_N} × {exemple:pt_etm} = {exemple:pt_M} kN·m, pour M<sub>Rd</sub> = {exemple:pt_MR} kN·m. Taux : **{exemple:pt_t}**.

Le calcul est refait dans l'autre sens, avec l'autre côté du poteau.

[voir] À droite : « Compression et flambement, vers le haut de la coupe » et « Compression et flambement, vers le côté de la coupe ».

La page cherche aussi l'inverse : la section d'acier qui ramène tous les taux à 1, puis les barres du commerce juste au-dessus.

[formule] Section d'acier nécessaire | la plus petite A<sub>s</sub> telle que M<sub>Ed</sub> ≤ M<sub>Rd</sub> dans les deux sens et N<sub>Ed</sub> ≤ N<sub>Rd</sub>, sans descendre sous le minimum

[voir] Au centre : « Armatures nécessaires et barres du commerce ».

### 7. Le verdict

On garde le taux le plus élevé. Sous 1, le poteau tient. La page cherche aussi la plus grande charge d'exploitation qui garde tous les taux sous 1.

[exemple] Compression seule : {exemple:pt_t0}. Compression et flambement : {exemple:pt_t}. Le poteau accepterait **{exemple:pt_adm} kN** d'exploitation au lieu de 150, si la semelle et le sol suivent.

### 8. Un second avis

Les Recommandations professionnelles françaises donnent une formule plus rapide. Elle vaut pour un poteau articulé, chargé au milieu, avec deux lits de barres et λ ≤ 120.

[formule] Charge que le poteau peut porter | N<sub>Rd</sub> = k<sub>h</sub> k<sub>s</sub> α (A<sub>c</sub> f<sub>cd</sub> + A<sub>s</sub> f<sub>yd</sub>)

- α = 0,86 / (1 + (λ / 62)²) jusqu'à λ = 60, puis (32 / λ)<sup>1,3</sup> : l'effet du flambement.
- k<sub>h</sub> = (0,75 + 0,5 h) (1 − 6 ρ δ) si h est sous 0,50 m, avec ρ = A<sub>s</sub> / A<sub>c</sub> et δ la distance du bord aux barres divisée par h. Sinon 1.
- k<sub>s</sub> = 1 jusqu'à f<sub>yk</sub> = 500 MPa.

[exemple] N<sub>Rd</sub> = {exemple:pt_rp} kN, soit un taux de **{exemple:pt_trp}**.

Elle est plus sévère que l'Eurocode, surtout pour les petites sections. Elle ne change pas le verdict, mais la page vous avertit si elle le contredit.

### 9. Les règles de construction

Des barres trop fines ou des cadres trop espacés laissent les barres se tordre, même si le calcul passe.

[formule] Acier, au moins | le plus grand de 0,10 N<sub>Ed</sub> / f<sub>yd</sub> et 0,002 A<sub>c</sub>

[formule] Écart entre cadres | au plus 20 Ø, le petit côté du poteau, ou 40 cm ; multiplié par 0,6 près des planchers et des poutres

[voir] Au centre : « Règles de construction ».

## Cas particuliers

### La charge n'est pas au milieu

C'est rare en bâtiment : une poutre posée sur un corbeau, ou un poteau décalé de celui du dessus. Ouvrez « Cas rare : charge pas au milieu » et saisissez le décalage en cm, ou faites glisser la croix bleue sur la coupe. Il s'ajoute alors à l'écart de l'étape 5.

[formule] Moment dû au décalage et à la poutre | M<sub>1</sub> = M + N<sub>Ed</sub> × décalage

[exemple] Un décalage de 5 cm porterait l'écart total à {exemple:pt_dec} mm, et le taux de {exemple:pt_t} à {exemple:pt_dect}.

### Le poteau est en rive ou dans un angle

Le plus souvent, 0. Un poteau intérieur, avec des travées voisines semblables et des charges comparables, reçoit peu de moment. Un poteau de rive ou d'angle coulé avec la poutre en reçoit davantage : la descente de charges propose alors 15 % du moment au milieu de la poutre. C'est un ordre de grandeur ; un calcul de portique donne la vraie valeur.

### Le poteau n'a pas une rotule à chaque bout

| Appuis | β | Longueur de flambement |
|---|---|---|
| Rotule en pied et en tête | 1 | H |
| Encastré en pied, rotule en tête | 0,7 | 0,7 H |
| Encastré en pied et en tête | 0,5 | 0,5 H |
| Encastré en pied et en tête, tête déplaçable | 1 | H |
| Encastré en pied, libre en tête | 2 | 2 H |

Les encastrements réduisent l0, donc le flambement, mais ils supposent un appui qui ne tourne pas du tout : une petite semelle sur un sol moyen ne l'assure pas. Les valeurs de β sont celles de la figure 5.7 de l'Eurocode 2.

La tête est « déplaçable » quand aucun mur, noyau ou croix de contreventement ne retient le bâtiment sur le côté : le portique seul résiste. Choisissez-la en cas de doute sur ce point, car β = 0,5 ne vaut que pour une tête tenue. Le résultat reste une limite basse : si les poutres sont souples, β dépasse 1, et peut dépasser 2.

### Le poteau est abîmé ou renforcé

Une barre rouillée compte avec le diamètre qui reste. Le béton éclaté est retiré sur les quatre faces. Un renfort de béton et de barres tout autour est compté comme s'il portait dès le départ : c'est vrai seulement si le poteau est déchargé pendant les travaux.

## Ce qu'il faut relever avec soin

- **La charge.** C'est la donnée la plus souvent oubliée. L'onglet Descente de charges la calcule depuis le plancher.
- **Les deux côtés et la hauteur libre**, du sol au dessous de la poutre.
- **Ce qui tient le poteau** en haut et en bas : plancher, poutres dans les deux sens, murs.
- **Les barres** : nombre, diamètre, distance à la face. Un poteau ancien en a parfois très peu.
- **Les cadres** : trop espacés, ils laissent les barres se tordre. Mesurez aussi leur écart près des planchers et des poutres, où ils doivent être plus serrés.
- **Les dégâts** : éclats en pied, rouille, choc de chariot.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Charge trop forte | Alléger les planchers portés ; ajouter un appui voisin |
| Flambement | Le tenir à mi-hauteur, dans les deux sens |
| Section trop faible | Ajouter du béton et des barres tout autour ; l'étude revient à un ingénieur |

## Ce que cette page ne vérifie pas

- Les poteaux d'un bâtiment sans murs pour le tenir, et les moments dans les deux sens à la fois.
- L'effort tranchant, les nœuds entre poutre et poteau, les recouvrements de barres.
- La liaison entre l'ancien poteau et le béton ajouté.
- Le feu, le séisme et le choc d'un chariot.

Hypothèses : coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; C = 0,7 dans l'élancement limite, valeur prudente ; courbure nominale avec c = 10 ; acier limité à 400 MPa en compression sans moment. Béton comprimé : diagramme rectangulaire de l'Eurocode 2 (3.1.7). Pour un poteau très chargé, il donne un moment résistant un peu plus fort que le diagramme parabole-rectangle : 4 % de plus sur un exemple publié par CalculPro.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_poteau} résultats sont comparés à ceux des programmes du guide et à un exemple publié par CalculPro. L'écart le plus grand est de {exemple:e_poteau} %. Il vient de la façon de décrire le béton comprimé. En cas de désaccord plus fort, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Compression, flambement : que veulent dire ces deux vérifications ?

**Compression seule.** L'effort normal est supposé centré : N<sub>Ed</sub> ≤ N<sub>Rd</sub>. À l'état limite ultime, la déformation du béton est limitée à 2 ‰, d'où une contrainte d'acier de 400 MPa au plus. Ce n'est plus la vérification en contrainte admissible des anciens règlements : les actions sont pondérées, et les résistances divisées par des coefficients partiels.

**Compression et flambement.** C'est la vérification en flexion composée : M<sub>Ed</sub> ≤ M<sub>Rd</sub>(N<sub>Ed</sub>). Le moment M<sub>Ed</sub> = N<sub>Ed</sub> × e comprend l'excentricité du premier ordre et l'excentricité du second ordre e<sub>2</sub>, due au flambement. La déformation du béton est limitée à 3,5 ‰ sur la fibre la plus comprimée.

L'amplitude du flambement est donc l'excentricité e<sub>2</sub>, en mm ; le taux affiché est M<sub>Ed</sub> / M<sub>Rd</sub>.

### Pourquoi compter un écart si la charge est au milieu ?

Parce qu'un vrai poteau n'est jamais parfait. Il est coulé avec un léger défaut d'aplomb, et la poutre n'appuie jamais exactement sur l'axe. L'Eurocode 2 demande donc de vérifier le poteau comme si la charge était décalée d'au moins 20 mm ; la page y ajoute le défaut d'aplomb, l<sub>0</sub> / 400. Si le poteau est mince, on ajoute ce qu'il se courberait juste avant la rupture : {exemple:pt_e2mm} mm dans l'exemple. Votre charge reste au milieu : cet écart est une précaution de calcul, pas une mesure.

### Le poteau se déforme-t-il vraiment autant ?

Non. La réserve pour le flambement ({exemple:pt_e2mm} mm dans l'exemple) décrit le poteau juste avant la rupture. Sous la charge réelle, la flèche estimée est de {exemple:pt_w} mm : on ne la voit pas. L'estimation suppose un béton non fissuré et tient compte du fluage. Si vous mesurez une courbure visible, arrêtez de charger et faites venir un ingénieur.

### Mon poteau dépasse l'élancement limite. Est-il dangereux ?

Non, pas forcément. Dépasser cette limite n'est pas un défaut : il faut seulement compter le flambement, et la page le fait.

### Pourquoi le poteau supporte-t-il parfois mieux une charge moyenne qu'une charge faible ?

Une charge moyenne serre le béton et retarde la traction des barres : le poteau résiste mieux au moment. Trop forte, elle ne laisse plus de réserve.

### Pourquoi un autre outil donne-t-il un moment plus faible ?

L'Eurocode 2 donne un écart minimal de 20 mm (6.1) et un défaut d'aplomb de l<sub>0</sub> / 400 (5.2). Cette page les additionne : c'est le choix le plus sévère. D'autres calculs gardent seulement le plus grand des deux.
