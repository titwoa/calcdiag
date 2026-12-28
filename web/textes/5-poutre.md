---
onglet: "Poutre"
titre: "Poutre"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1)"
chapeau: "Une poutre rectangulaire ou en té, simple ou continue."
groupes: { geometrie: "Géométrie", aciers: "Aciers relevés", materiaux: "Matériaux", appuis: "Appuis : ancrage et continuité", etat: "État relevé", renfort: "Renfort : aciers ajoutés", carbone: "Renfort : carbone collé", moise: "Renfort : deux U moisés", eclisse: "Éclisse des U", charge: "Charge à étudier" }
modes: { repartie: "Répartie", ponctuelle: "Concentrée" }
unites: { repartie: "kN/m", ponctuelle: "kN" }
champs:
  L: "Portée"
  b: "Largeur"
  h: "Hauteur totale"
  beff: "Largeur de dalle associée"
  hf: "Épaisseur de dalle"
  n: "Barres du bas"
  o: "Barres : Ø"
  d: "Hauteur utile d"
  oc: "Cadres : Ø"
  ec: "Cadres : espacement"
  br: "Cadres : brins"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  na: "Barres du bas arrivant sur l'appui"
  la: "Longueur ancrée, depuis le nu de l'appui"
  nh: "Barres du haut sur l'appui"
  oh: "Barres du haut : Ø"
  dh: "Barres du haut : hauteur d"
  r: "Barres du bas rouillées : Ø restant"
  rc: "Cadres rouillés : Ø restant"
  wf: "Fissure la plus ouverte"
  fm: "Flèche mesurée"
  nr: "Barres ajoutées"
  or: "Barres ajoutées : Ø"
  dr: "Barres ajoutées : hauteur d"
  np: "Plats côte à côte"
  nc: "Couches de plats"
  xp: "Bout des plats, depuis l'axe de l'appui"
  lb: "Bandes : largeur"
  sb: "Bandes : espacement, de bord à bord suivant"
  eb: "Boulons : espacement, au plus"
  nbout: "Boulons à chaque bout"
  pmax: "Poids maximal d'une pièce"
  pos: "Place de l'éclisse, en part de la portée"
  ta: "Épaisseur du plat d'âme"
  tp: "Épaisseur des plats d'aile"
  p1: "Écart entre boulons d'aile"
  g: "Charge permanente, hors poids de la poutre"
  q: "Charge d'exploitation"
  q_autour: "Exploitation répartie"
  Q: "Charge concentrée"
  x: "Position depuis l'appui"
  psi2: "Part de longue durée ψ₂"
aides:
  geometrie: "Une dalle ne se compte que si elle a été coulée avec la poutre. Son poids se compte dans la charge permanente."
  aciers: "d : du dessus du béton au centre des barres du bas. Relevé au Ferroscan ou au radar, vérifié par un sondage ({renvoi:t-db-mesurer})."
  appuis: "Ancrage : à vérifier par un sondage sur l'appui, ou sur les plans. Barres du haut : d se mesure du dessous de la poutre à leur centre. Sans certitude, laisser « non comptée »."
  etat: "Ø restant : mesurer la barre la plus rongée, au pied à coulisse, après brossage. Saisir 0 si elle est saine."
  renfort: "Barres scellées ou enrobées sous la poutre, supposées parfaitement liées et de même nuance que les anciennes. d peut dépasser la hauteur de la poutre si elles sont dessous. Leur liaison au béton se calcule à part."
  carbone: "Plats rigides collés sous la poutre, pour la flexion. Bandes de tissu souple en U près des appuis, pour l'effort tranchant : elles montent sur les deux joues et passent sous la poutre, par-dessus les plats. Les aciers ajoutés ne se comptent pas en même temps."
  moise: "Deux U boulonnés à travers la poutre, dos contre les joues, le plus bas possible. Les trous passent au-dessus des barres du bas : leur hauteur se déduit de d et de Ø. Les U s'arrêtent au bord des murs, sans s'y poser. Ils portent une part des charges posées après eux ; la poutre garde ses charges permanentes."
  eclisse: "Pour couper des U trop lourds. Compter de quoi monter chaque pièce à la main. « Au besoin » : le site prend le plus petit nombre de boulons qui convient."
listes:
  profilU: { titre: "Un U sur chaque joue (catalogue ArcelorMittal V2026-3)", v_non: "Aucun" }
  nuanceU: { titre: "Nuance des U", v_S235: "S235", v_S275: "S275", v_S355: "S355" }
  vis: { titre: "Boulons à travers la poutre", v_14: "M14", v_16: "M16", v_18: "M18", v_20: "M20" }
  clb: { titre: "Classe de ces boulons et de leur écrou", v_c46: "4.6, écrou 5", v_c56: "5.6, écrou 5", v_c68: "6.8, écrou 6", v_c88: "8.8, écrou 8", v_c109: "10.9, écrou 10" }
  coupe: { titre: "Couper chaque U en plusieurs pièces", v_auto: "Si une pièce est trop lourde", v_oui: "Toujours", v_non: "Jamais" }
  plats: { titre: "Plats de l'éclisse", v_bas: "Âme et aile du bas", v_deux: "Âme et deux ailes" }
  nf: { titre: "Boulons en ligne par aile, par côté", v_auto: "Au besoin", v_3: "3", v_4: "4", v_5: "5", v_6: "6" }
  nw: { titre: "Boulons d'âme, par côté", v_auto: "Au besoin", v_4: "4", v_6: "6", v_8: "8", v_10: "10", v_12: "12" }
  diam: { titre: "Boulons de l'éclisse", v_14: "M14", v_16: "M16", v_18: "M18", v_20: "M20" }
  cle: { titre: "Classe du boulon et de l'écrou", v_c46: "4.6, écrou 5", v_c56: "5.6, écrou 5", v_c68: "6.8, écrou 6", v_c88: "8.8, écrou 8", v_c109: "10.9, écrou 10" }
  nuanceP: { titre: "Nuance des plats", v_S235: "S235", v_S275: "S275", v_S355: "S355" }
  serrage: { titre: "Trous et serrage", v_ajuste: "Trous percés ensemble, sans jeu", v_precontraint: "Boulons précontraints, contact brossé", v_jeu: "Trous courants, avec jeu" }
  plat: { titre: "Plats sous la poutre", v_non: "Aucun", v_p50: "50 × 1,2 mm", v_p80: "80 × 1,2 mm", v_p100: "100 × 1,2 mm", v_p120: "120 × 1,4 mm", v_p150: "150 × 1,2 mm" }
  bande: { titre: "Bandes en U près des appuis", v_non: "Aucune", v_w230: "tissu de 230 g/m²", v_w300: "tissu de 300 g/m²" }
  forme: { titre: "Section", v_rect: "Rectangulaire, sans dalle", v_te: "En té, liée à une dalle" }
  cont: { titre: "Continuité", v_0: "Non comptée (appuis simples)", v_1: "Aciers du haut sur l'appui gauche", v_2: "Aciers du haut sur les deux appuis" }
  bout: { titre: "Bout des barres du bas", v_0: "Droit", v_1: "Crosse" }
vues:
  elev:
    titre: "Élévation"
    texte: "Charges non pondérées, hors charge permanente. En charge concentrée, faites glisser la flèche. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche à cet endroit."
    u: "{n}, un sur chaque joue"
    eclisse: "éclisse"
    autre: "éclisse du U de l'autre joue"
    barres: "barres du bas, derrière le U"
    boulons: "M{d} tous les {s} cm au plus et {n} à chaque bout, alternés à {h} et {b} mm du dessus"
  coupe:
    titre: "Coupe"
    texte: "Au milieu de la portée. Cotes en cm."
    barres: "{n} Ø {o} en bas, {a} cm² ; cadres Ø {oc} tous les {s} cm"
    comprime: "béton comprimé, 0,8 x = {x} cm"
    neutre: "axe neutre, x = {x} cm"
    enrobage: "enrobage des cadres : {c} mm, déduit de h et de d"
    profils: "un {n} sur chaque joue ; boulons à {h} et {b} cm du dessus, alternés"
    plats: "carbone dessous : {n} plat(s) de {l} (épaisseur grossie)"
    plats_2: "carbone dessous : {n} plat(s) de {l} de large, en deux couches (épaisseur grossie)"
    bandes: "bandes en U de {b} cm, tous les {s} cm, près des appuis"
    dalle: "dalle comptée sur {b} cm"
    dalle_coupee: "dalle comptée sur {b} cm, dessin coupé"
  efforts:
    titre: "Ce que subit la poutre"
    texte: "Moments et tranchants pondérés (ELU) ; déformées de longue durée. En bleu foncé : là où le tranchant dépasse ce que reprend le béton seul, V<sub>Rd,c</sub>. Les cadres doivent y reprendre tout l'effort (6.2.1)."
    poutre: "Portée {L} m"
  attaches:
    titre: "Les boulons à travers la poutre"
    texte: "Efforts pondérés (ELU), par boulon et par joue, sauf pour les cadres."
    demande: "Demandé"
    admis: "Admis"
    courant: "Boulon courant"
    bouts: "Boulon des bouts : il rend à la poutre l'effort des U"
    cadres: "Cadres des bouts : effort tranchant, plus l'effort rendu en bas de la poutre"
    files: "Écart en hauteur entre les deux files : au moins, puis possible"
    detail: "Un boulon M{m} classe {k}, écrou classe {e}, porte {c} kN par la pression du béton et sa propre flexion, {a} kN en cisaillement, {p} kN par la pression sur l'âme du U : on garde le plus petit. En tout, {n} boulons. Aux bouts, l'effort tranchant occupe déjà {t} % des cadres ; {l} cm de cadres aident à remonter l'effort des U."
  joint:
    titre: "L'éclisse"
    texte: "Vue de côté, cotes en mm. Elle rend au U la continuité perdue à la coupe."
    entier: "Le U reste d'une seule pièce : {p} kg, pour {m} au plus."
    effort: "À {z} m d'un appui, ce U demande M = {m} kN·m et V = {v} kN"
    bas: "Plat du bas : {n} kN, que les boulons d'âme rendent ; plat d'âme : {a} kN·m et V"
    deux: "Plats d'aile : {n} kN chacun ; plat d'âme : {a} kN·m et V"
    legende: "De chaque côté de la coupe : {nf} boulons en ligne par aile et {nw} dans l'âme, M{d} classe {cl}, écrou classe {ec}. À droite, coupe au droit d'un boulon ; la poutre est contre le dos du U."
  percage:
    titre: "Plan de perçage"
    texte: "Plats vus à plat, cotes en mm. Le trait d'axe vertical marque l'aboutage."
    ame: "Plat d'âme : {n} × {hp} × {ta}, long de {l}, {nu} ; {t} trous Ø {d0} pour M{d}"
    aile: "Plat d'aile : {n} × {b} × {tp}, long de {l}, {nu} ; {t} trous Ø {d0} pour M{d}"
    u: "Sur le U : premier trou à {x} mm du bout coupé, pour un jeu de {j} mm entre les deux bouts. Âme : files à {a} mm du dessus et du dessous. Aile : file à {e} mm du dos du U."
    total: "En tout : {t} boulons M{d} classe {cl}, écrous classe {ec}, et {m} kg de plats par éclisse. Percer U et plats ensemble."
  places:
    titre: "Où couper, et avec combien de boulons ?"
    texte: "Taux de l'éclisse seule, pour le même U et la même charge."
    place: "Place"
    part: "Moment à transmettre"
    boulons: "boulons par aile"
    p5: "au cinquième"
    p4: "au quart"
    p3: "au tiers"
    p2: "au milieu"
    note2: "Boulons par côté de la coupe : par aile, puis dans l'âme. Le moment est pris au bord de l'éclisse. Si chaque U n'a qu'une coupe, les croiser : l'une à gauche, l'autre à droite, pour ne jamais affaiblir les deux U au même endroit."
  grandeurs:
    titre: "Efforts et grandeurs de calcul"
    texte: "Efforts pondérés (ELU)."
    efforts: "Efforts et section"
    resistances: "Résistances"
    g: "Charge permanente totale, non pondérée"
    MEd: "Moment maximal"
    VEd: "Effort tranchant maximal"
    d: "Hauteur utile"
    x: "Hauteur de l'axe neutre"
    z: "Bras de levier"
    MRd: "Moment résistant"
    MRdc: "Moment résistant, avec le carbone"
    Mcr: "Moment de fissuration"
    VRdc: "Tranchant repris par le béton seul"
    VRds: "Tranchant repris par les cadres"
    VRdf: "Tranchant repris par les bandes de carbone"
    VRdmax: "Limite du béton entre les fissures"
  armatures:
    titre: "Armatures nécessaires et barres du commerce"
    texte: "Pour la charge étudiée, avec la même section de béton et la même nuance d'acier. À comparer aux aciers relevés."
    barres: "Barres du bas"
    section: "A<sub>s</sub>"
    flexion: "Nécessaire en flexion"
    minimum: "Minimum de l'Eurocode 2"
    releve: "Relevé"
    choix: "Barres qui conviennent"
    proche: "au plus proche"
    lits: "2 lits"
    ecart: "Écart"
    cadres: "Cadres"
    necessaire: "Nécessaire près de l'appui"
    mini: "minimum"
    choix_cadres: "Cadres qui conviennent, {n} brins"
    pas: "HA {o} tous les {s} cm"
    impossible: "Section de béton trop petite : aucune quantité d'acier tendu ne suffit. Il faut une poutre plus haute, ou moins de charge."
    impossible_v: "Béton trop faible entre les fissures : aucun cadre ne suffit."
    hypotheses: "Un seul diamètre par solution, 2,5 cm libres entre barres, même enrobage que le relevé. Écart compté par rapport à la section nécessaire. L'ancrage et la flèche se vérifient à part."
  pratique:
    titre: "Règles de construction"
    texte: "Le relevé comparé aux règles d'une poutre neuve. Un ouvrage ancien peut s'en écarter."
    regle: "Règle"
    releve: "Relevé"
    limite: "Neuf"
    etat: "État"
    mini: "Acier tendu, au moins (9.2.1.1)"
    maxi: "Acier tendu, au plus (9.2.1.1)"
    libre: "Distance libre entre barres, sur un lit (8.2 ; granulat de 20 mm)"
    lits: "2 lits au moins"
    cadres: "Pourcentage de cadres (9.2.2)"
    pas: "Espacement des cadres (9.2.2)"
    elancement: "Portée / hauteur, repère de prédimensionnement"
    ok: "OK"
    nok: "hors règle"
resume:
  elancement: "Portée / hauteur"
  requis: "Acier nécessaire"
  releve: "Relevé"
  cadres: "Cadres"
  moment: "MEd / MRd"
  tranchant: "VEd / VRd"
  pieces: "U à monter"
verifs:
  M: "Flexion | 6.1"
  V: "Effort tranchant | 6.2.3"
  F: "Flèche totale | 7.4.1 (4), L/250"
  A: "Flèche ajoutée | 7.4.1 (5), L/500"
  K: "Ancrage des barres du bas | 8.4.4 et 9.2.1.4"
  U: "Flexion des U | EN 1993-1-1, 6.2.5"
  W: "Effort tranchant des U | EN 1993-1-1, 6.2.6"
  lB: "Boulons courants des U | EN 1992-1-1, 6.7 ; EN 1993-1-8, 3.6"
  lE: "Boulons des bouts des U | EN 1992-1-1, 6.7 ; EN 1993-1-8, 3.6"
  lD: "Place des trous, au-dessus des barres | EN 1993-1-8, tableau 3.3"
  lS: "Cadres aux bouts des U | 6.2.1 (9) et 9.2.5"
  xB: "Éclisse : boulons des ailes | EN 1993-1-8, 3.6"
  xW: "Éclisse : boulons de l'âme | EN 1993-1-8, 3.6"
  xP: "Éclisse : plats, contrainte la plus forte | EN 1993-1-1, 6.2.5"
  xV: "Éclisse : plat d'âme, effort tranchant | EN 1993-1-1, 6.2.6"
  xN: "Éclisse : U percé | trous déduits"
  xS: "Éclisse : glissement en service | EN 1993-1-8, 3.9"
  xG: "Éclisse : place pour les boulons | EN 1993-1-8, tableau 3.3"
  D: "Carbone : décollement en travée | avis 3.3/20-1021"
  N: "Carbone : ancrage au bout des plats | avis 3.3/20-1021"
  Z: "Carbone : allongement des barres avant rupture | avis 3.3/20-1021"
  S: "Contraintes en service, carbone compris | avis 3.3/20-1021"
  R: "Poutre seule, si le carbone lâche | G + Q, avis 3.3/20-1021"
chercher:
  page: "Essaie du carbone collé (plats dessous, bandes en U près des appuis), deux U d'acier moisés, puis des barres ajoutées sous la poutre, en même nombre que les barres relevées."
  page_rien: "Les barres en bas et les U moisés aident la flexion et la flèche ; le carbone, la flexion et l'effort tranchant. Le carbone est aussi refusé si la poutre ne tient pas seule sous les charges réelles. Il faut alors un autre renfort, moins de charge ou un étai."
  barres: "{a} cm² ajoutés, à {d} cm du haut de la poutre ; à sceller et à enrober sous la poutre, plus difficile à poser"
  barres_autant: "une sous chaque barre relevée, {a} cm² ajoutés, à {d} cm du haut de la poutre ; à sceller et à enrober sous la poutre, plus difficile à poser"
  profils: "un sur chaque joue, {m} kg/m, d'une seule pièce de {t} kg ; boulons M{d}, dont {n} à chaque bout"
  profils_coupes: "un sur chaque joue, {m} kg/m, en {k} pièces de {t} kg au plus, éclissées ; boulons M{d}, dont {n} à chaque bout"
  carbone: "Carbone collé"
  plats: "{n} plat(s) de {l} dessous"
  plats_2: "{n} plat(s) de {l} dessous, en deux couches"
  page_note: "Le carbone d'abord, puis les U, puis les barres ; dans chaque famille, du moins au plus de matière. « Essayer » remplit la saisie et garde le résultat précédent comme « avant »."
  carbone_non: "Carbone collé : essayé, mais il ne suffit pas. Au mieux, taux de {t} ; ce qui bloque : {c}."
  carbone_hors: "Carbone collé : non proposé. Une donnée sort du domaine du calcul (cadres trop espacés, béton trop faible, barres lisses ou poutre trop peu armée) : voir les avertissements ci-dessous."
  raisons:
    S: "Le béton du haut, ou les aciers, sont déjà trop chargés en service : des plats dessous n'y changent presque rien. Alléger la charge ou étayer."
    D: "La colle céderait avant : il faudrait plus de plats que la largeur de la poutre n'en accepte. Alléger la charge ou étayer."
    N: "La longueur manque pour ancrer les plats avant l'appui."
    R: "Sans le carbone, la poutre ne porterait pas les charges réelles : s'il lâche, elle tombe. Il faut un renfort qui porte par lui-même, ou un étai."
    F: "La résistance peut suffire, mais la flèche reste trop forte : le carbone, très mince, ne raidit presque pas la poutre. Alléger la charge ou étayer."
    A: "La résistance peut suffire, mais la flèche ajoutée reste trop forte : le carbone, très mince, ne raidit presque pas la poutre. Alléger la charge ou étayer."
    K: "Ce sont les barres du bas qui glisseraient sur l'appui : le carbone n'y change rien. Élargir l'appui ou étayer près de lui."
  bandes: "bandes en U, {l}, de {b} cm tous les {s} cm"
alertes:
  chapeaux: "Aciers du haut comptés : les appuis reprennent une partie du moment, au plus la moitié. À vérifier sur place : ces barres dépassent dans la travée voisine, et vont assez loin (environ un quart de portée). La flèche reste calculée sans cette aide."
  chapeaux_trop: "Aciers du haut non comptés : trop d'acier sur l'appui pour que le moment se répartisse sans rupture brutale (5.6.2)."
  quart: "Moins d'un quart des barres arrive sur l'appui : c'est le minimum demandé (9.2.1.4)."
  renfort: "Renfort compté comme s'il portait dès le départ. En réalité, il ne reprend que les charges ajoutées après sa pose, sauf si la poutre est déchargée ou étayée pendant les travaux."
  carbone: "Carbone : calcul d'orientation. L'avis technique demande un dimensionnement par un bureau d'études spécialisé, et un diagnostic du béton : essais d'arrachement d'au moins 1,5 MPa, corrosion traitée d'abord. Sans protection au feu justifiée, il ne compte pas en cas d'incendie. Il ne réduit la flèche que pour les charges ajoutées après le collage."
  un_seul: "La page calcule un seul renfort à la fois : les U d'abord, sinon le carbone, sinon les barres ajoutées. Les autres saisies ne sont pas comptées."
  moise: "U moisés : l'effort tranchant de la poutre n'est pas soulagé. Repérer barres et cadres avant de percer (Ferroscan), et déplacer un trou plutôt que de couper un acier. Trous nettoyés, puis scellés sur toute la longueur : le calcul suppose le boulon en plein contact avec le béton."
  moise_colle: "Un collage structurel entre les U et la poutre, en plus des boulons, renforcerait l'assemblage : sans glissement, la rigidité passerait de {a} à {b} MN·m² (béton jeune). C'est là que la position basse compte : à mi-hauteur, elle ne serait que de {m} MN·m². Ce gain n'est pas compté : la colle demande un béton sain, des essais d'arrachement, une protection au feu et une étude à part."
  moise_haut: "Ce U n'a pas la place : {h} cm au plus sous la dalle, avec 2 cm de jeu, et deux files de trous au-dessus des barres."
  moise_remonte: "U remonté de {x} cm par rapport au dessous de la poutre : il le faut pour percer à {j} cm au moins au-dessus des barres, hors des congés du U."
  moise_cadres: "Les cadres des bouts ne peuvent pas remonter l'effort que les U rendent en bas de la poutre. Mettre plus de boulons à chaque bout, pour intéresser plus de cadres, ou poser les U sur les murs, ce que cette page ne calcule pas."
  moise_comprime: "La file du haut perce le béton comprimé : sceller ces trous avec soin, au mortier sans retrait ou à la résine."
  moise_tetes: "Éclisse : les têtes des boulons d'âme sont du côté du béton. Prévoir des têtes fraisées ou un calage derrière le U, non calculés ; un calage épais ferait plier davantage les boulons."
  lourd: "Une pièce pèse {p} kg, plus que les {m} kg voulus : la prévoir à plusieurs, avec un treuil, ou choisir un renfort plus léger."
  jeu: "Avec {d} mm de jeu, les trous laissent l'éclisse tourner avant de travailler : jusqu'à {w} mm de flèche en plus. Percer les pièces ensemble, ou précontraindre les boulons."
  precontrainte: "Boulons précontraints : il faut des boulons prévus pour cela (EN 14399), une clé dynamométrique et des surfaces brossées, sans peinture. Frottement supposé : 0,3."
  classe_precontrainte: "Seuls les boulons 8.8 et 10.9 peuvent être précontraints : changer de classe ou de serrage."
  carbone_large: "Plats trop larges pour la poutre : laisser au bord au moins l'enrobage des aciers, et 5 mm entre deux plats."
  bandes_pas: "Bandes trop espacées, ou plus larges que leur espacement : {m} cm au plus, de bord à bord suivant."
  bandes_continuite: "Bandes en U non admises près d'un appui où la poutre est continue : le haut y est tendu, et l'avis technique demande alors d'envelopper toute la poutre."
  bandes_zone: "Bandes à poser sur {g} m depuis l'appui gauche et {d} m depuis l'appui droit au moins ; au-delà, les cadres suffisent."
  bandes_inutiles: "Les cadres suffisent seuls : ces bandes ne sont pas nécessaires pour l'effort tranchant."
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  d: "La hauteur utile d doit être inférieure à la hauteur de la poutre."
  hf: "La hauteur totale comprend la dalle : elle doit la dépasser."
  ramenee: "La charge sort de la poutre : elle est ramenée sur l'appui."
  trop_acier: "Trop d'acier pour ce béton : il s'écraserait, sans prévenir, avant que l'acier n'atteigne sa limite. Le moment résistant en tient compte : l'acier n'y travaille qu'à {s} MPa."
  peu_armee: "Poutre peu armée : {a} cm², sous le minimum de l'Eurocode 2 ({m}, article 9.2.1.1). La rupture peut suivre de près la première fissure."
  peu_cadres: "Trop peu de cadres : {a} % de la section de béton, pour {m} % au moins (article 9.2.2)."
  cadres_espaces: "Cadres trop espacés : {a} cm, pour {m} cm au plus (article 9.2.2)."
  ancrage: "Tranchant : verdict valable seulement si les barres du bas sont bien ancrées sur les appuis ({renvoi:f-db-ancrage})."
  barre_douteuse: "Barres dites à reliefs, mais acier de moins de 300 MPa : c'est plutôt la nuance des barres lisses. Vérifiez sur place."
calcul_note: "Méthode : {renvoi:ch-db-methode}. Flèches : {renvoi:f-db-els}. Coefficients 1,35 et 1,5 : Eurocode 0."
calcul:
  t1: "1. Ce que la charge demande"
  poids: "Poids de la poutre"
  permanent: "Charge permanente totale"
  moment: "Moment maximal"
  tranchant: "Tranchant maximal"
  t2: "2. Flexion (6.1)"
  resistances: "Résistances de calcul"
  section: "Section d'acier relevée"
  axe: "Axe neutre"
  bras: "Bras de levier"
  sigma: "Contrainte de l'acier"
  mrd: "Moment résistant"
  chapeaux: "Moment repris par les appuis"
  flexion: "Flexion"
  t3: "3. Effort tranchant (6.2.3)"
  cadres: "Résistance des cadres"
  bielles: "Résistance du béton entre les fissures"
  effort_tranchant: "Effort tranchant"
  ancrer: "Traction à ancrer sur l'appui"
  longueur: "Longueur d'ancrage nécessaire"
  tu: "Renfort par deux U moisés"
  u_acier: "Rigidité des deux U"
  u_beton: "Rigidité de la poutre"
  u_part: "Part de la charge ajoutée prise par les U"
  u_moment: "Moment restant dans la poutre"
  u_flexion: "Flexion de la poutre, U posés"
  u_profil: "Flexion des U"
  u_tranchant: "Effort tranchant des U"
  u_bout: "Effort des boulons, à chaque bout"
  tl: "Boulons à travers la poutre"
  te: "Éclisse des U"
  u_perce: "Module d'un U, trou déduit"
  u_trous: "Hauteur des deux files de trous"
  u_pression: "Pression admise sous le boulon"
  u_goujon: "Boulon plié contre le béton"
  u_boulon: "Résistance d'un boulon, par joue"
  u_courant: "Boulon courant"
  u_bouts: "Boulon des bouts"
  u_suspentes: "Cadres aux bouts des U"
  u_colle: "Rigidité avec un collage, non comptée"
  moment_eclisse: "Moment à transmettre par une éclisse"
  effort_aile: "Effort du plat d'aile"
  plat: "Plats de l'éclisse"
  boulon_eclisse: "Boulons des ailes"
  boulon_ame: "Boulons de l'âme"
  section_nette: "U percé, à l'éclisse"
  tc: "Renfort en carbone collé (avis techniques 3.3/20-1021 et 3.3/19-1005)"
  c_section: "Section des plats"
  c_initial: "Allongement déjà pris dessous, avant collage"
  c_deformation: "Allongement du carbone à la rupture"
  c_traction: "Traction dans les plats"
  c_mrd: "Moment résistant, avec le carbone"
  c_flexion: "Flexion, avec le carbone"
  c_decollement: "Cisaillement de la colle en travée"
  c_longueur: "Longueur pour ancrer les plats"
  c_ancrage: "Ancrage au bout des plats"
  c_service: "Contraintes en service"
  c_bandes: "Résistance des bandes en U"
  c_vrd: "Tranchant résistant, avec les bandes"
  c_tranchant: "Effort tranchant, avec les bandes"
  c_sans: "Poutre seule, sans coefficients"
  t4: "4. Flèches, fluage et retrait compris (7.4.3)"
  module: "Module du béton de longue durée"
  fissuration: "Moment de fissuration"
  retrait: "Retrait final du béton (3.1.4)"
  courbure: "Courbure due au retrait (7.4.3 (6))"
  totale: "Flèche totale"
  ajoutee: "Flèche ajoutée par la charge"
  t5: "5. Armatures nécessaires pour cette charge"
  requise: "Section d'acier nécessaire"
  minimum: "Section minimale"
  commerce: "Barres du commerce, au plus proche"
  cadres_requis: "Cadres nécessaires"
  impossible: "section de béton trop petite"
  impossible_v: "béton trop faible entre les fissures"
guide:
  - "{renvoi:ch-db-methode} : la méthode complète"
  - "{renvoi:f-db-els} : les flèches"
  - "{renvoi:f-db-ancrage} : l'ancrage des barres"
  - "{renvoi:ch-db-renforts} : les renforts"
---

Votre poutre existe déjà. La question n'est donc pas « combien d'acier faut-il mettre ? », mais « que peut porter l'acier qui s'y trouve ? ». La page part des barres relevées et suit l'Eurocode 2.

Sous la charge, la poutre plie : le haut se comprime, le bas s'étire. On vérifie quatre choses : les barres du bas, les cadres, l'ancrage des barres sur l'appui, et la flèche.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ». L'exemple est une poutre rectangulaire, sans dalle, sur deux appuis, avec une charge répartie.

### 1. Ce que la poutre porte

On additionne ce qui pèse toujours, noté g, et ce qui vient et repart, noté q. La page ajoute le poids de la poutre, puis majore, par sécurité (ELU).

[formule] Poids de la poutre | 25 × b × h

[formule] Charge permanente totale | g<sub>tot</sub> = poids de la poutre + g

[exemple] g<sub>tot</sub> = {exemple:po_g} kN/m. Charge majorée : 1,35 × {exemple:po_g} + 1,5 × {exemple:c_poutre_q} = **{exemple:po_pu} kN/m**.

### 2. Ce que cela lui demande

Le moment est le plus fort au milieu, l'effort tranchant sur l'appui.

[formule] Moment maximal | M<sub>Ed</sub> = (1,35 g<sub>tot</sub> + 1,5 q) L² / 8

[formule] Tranchant maximal | V<sub>Ed</sub> = (1,35 g<sub>tot</sub> + 1,5 q) L / 2

[exemple] M<sub>Ed</sub> = {exemple:po_pu} × 7,2² / 8 = **{exemple:po_MEd} kN·m** ; V<sub>Ed</sub> = {exemple:po_pu} × 7,2 / 2 = **{exemple:po_VEd} kN**.

[voir] Au centre : « Ce que subit la poutre ».

### 3. Les barres du bas suffisent-elles ?

On divise d'abord les résistances par un coefficient de sécurité.

[formule] Résistances de calcul | f<sub>cd</sub> = f<sub>ck</sub> / 1,5 &nbsp;&nbsp; f<sub>yd</sub> = f<sub>yk</sub> / 1,15

[exemple] f<sub>cd</sub> = 25 / 1,5 = 16,7 MPa ; f<sub>yd</sub> = 500 / 1,15 = 435 MPa.

[formule] Section d'acier relevée | A<sub>s</sub> = n π Ø² / 4

Le béton comprimé en haut équilibre les barres tendues en bas. On en tire la hauteur comprimée x, puis le bras de levier z, la distance entre les deux forces.

[formule] Axe neutre | x = A<sub>s</sub> σ<sub>s</sub> / (0,8 b f<sub>cd</sub>) &nbsp;&nbsp; z = d − 0,4 x

[formule] Contrainte de l'acier | σ<sub>s</sub> = le plus petit de f<sub>yd</sub> et de 0,0035 × 200 000 × (d − x) / x, en MPa (3.1.7 et 6.1)

En général, l'acier travaille à sa limite f<sub>yd</sub>. S'il y en a trop pour le béton, le béton s'écrase avant : x augmente, l'acier s'allonge moins et σ<sub>s</sub> reste sous f<sub>yd</sub>. La page cherche alors x tel que les deux forces s'équilibrent.

[formule] Moment résistant | M<sub>Rd</sub> = A<sub>s</sub> σ<sub>s</sub> z

[exemple] A<sub>s</sub> = {exemple:po_As} cm² ; x = {exemple:po_x} cm ; z = {exemple:po_z} m ; M<sub>Rd</sub> = **{exemple:po_MRd} kN·m**. Taux : {exemple:po_MEd} / {exemple:po_MRd} = **{exemple:po_tM}**.

[voir] À droite : « Flexion ». Au centre, sur la « Coupe » : la zone verte, l'axe neutre et le bras de levier.

La page cherche aussi l'inverse : la section d'acier qui donnerait un moment résistant égal au moment maximal, puis les barres du commerce juste au-dessus.

[formule] Section d'acier nécessaire | A<sub>s</sub> telle que M<sub>Rd</sub>(A<sub>s</sub>) = M<sub>Ed</sub>

[exemple] Nécessaire : {exemple:po_Areq} cm², pour {exemple:po_As} relevés ; minimum : {exemple:po_Amin} cm². Au plus proche : **{exemple:po_choix}**, soit {exemple:po_Achoix} cm².

[voir] Au centre : « Armatures nécessaires et barres du commerce ».

### 4. Les cadres suffisent-ils ?

La poutre fissurée travaille comme un treillis. Les cadres tirent vers le haut, et le béton pousse en biais entre les fissures. On garde la plus faible des deux résistances.

[formule] Résistance des cadres | V<sub>Rd,s</sub> = (A<sub>sw</sub> / s) × 0,9 d × f<sub>yd</sub> × 2,5

[formule] Résistance du béton entre les fissures | V<sub>Rd,max</sub> = b × 0,9 d × ν<sub>1</sub> f<sub>cd</sub> / (2,5 + 0,4), avec ν<sub>1</sub> = 0,6 (1 − f<sub>ck</sub> / 250)

A<sub>sw</sub> est la section d'un cadre, toutes branches comprises, et s l'écart entre deux cadres. Le nombre 2,5 correspond à un béton qui pousse à 22° de l'horizontale.

[exemple] Cadres : {exemple:po_VRs} kN ; béton : {exemple:po_VRm} kN. Taux : {exemple:po_VEd} / {exemple:po_VRd} = **{exemple:po_tV}**.

Le béton seul, sans cadres, reprendrait V<sub>Rd,c</sub> = {exemple:po_VRc} kN. Là où le tranchant dépasse cette valeur, l'Eurocode 2 (6.2.1) demande que les cadres reprennent tout l'effort, et non le seul dépassement.

[voir] À droite : « Effort tranchant ». Au centre : la zone bleu foncé de « Ce que subit la poutre ».

### 5. Les barres tiennent-elles dans l'appui ?

Près de l'appui, les barres du bas tirent encore. Elles doivent pénétrer assez loin pour ne pas glisser.

[formule] Traction à ancrer sur l'appui | F<sub>Ed</sub> = V<sub>Ed</sub> cot θ / 2

[formule] Longueur d'ancrage nécessaire | l<sub>bd</sub> = Ø σ<sub>sd</sub> / (4 f<sub>bd</sub>), sans descendre sous un minimum

- σ<sub>sd</sub> : la contrainte dans les barres, soit F<sub>Ed</sub> divisé par leur section.
- f<sub>bd</sub> : l'adhérence entre l'acier et le béton, {exemple:po_fbd} MPa ici.
- Le minimum est le plus grand de 0,3 fois l'ancrage d'une barre utilisée à plein, 10 Ø et 10 cm.

[exemple] F<sub>Ed</sub> = {exemple:po_F} kN ; longueur nécessaire {exemple:po_lb} cm, pour {exemple:c_poutre_la} cm relevés. Taux : **{exemple:po_tK}**.

[voir] À droite : « Ancrage des barres du bas ».

### 6. De combien plie-t-elle ?

Ici, on prend les charges réelles, non majorées (ELS). Avec le temps, le béton chargé continue de se raccourcir : c'est le fluage, φ. On le compte en réduisant la rigidité du béton.

[formule] Module du béton de longue durée | E<sub>c,eff</sub> = E<sub>cm</sub> / (1 + φ)

Le béton fissure au-delà d'un certain moment. Une partie fissurée plie davantage.

[formule] Moment de fissuration | M<sub>cr</sub> = f<sub>ctm</sub> I<sub>1</sub> / (h − x<sub>1</sub>), avec I<sub>1</sub> et x<sub>1</sub> l'inertie et l'axe de la section non fissurée

Le béton se raccourcit aussi en séchant, même sans charge : c'est le retrait, ε<sub>cs</sub>. Les aciers du bas le retiennent, pas le haut : la pièce se courbe vers le bas.

[formule] Courbure due au retrait (7.4.3 (6)) | 1 / r<sub>cs</sub> = ε<sub>cs</sub> (E<sub>s</sub> / E<sub>c,eff</sub>) A<sub>s</sub> (d − x) / I

La page calcule la courbure en chaque point, entre l'état fissuré et l'état non fissuré, retrait compris, puis les additionne le long de la poutre.

[formule] Flèche totale | au plus L / 250

[formule] Flèche ajoutée par la charge | au plus L / 500

Le retrait compte surtout dans la flèche totale : il est déjà pris, ou presque, quand la charge arrive.

[exemple] φ = {exemple:po_phi} ; E<sub>c,eff</sub> = {exemple:po_E} GPa ; M<sub>cr</sub> = {exemple:po_Mcr} kN·m. Flèche totale **{exemple:po_f} mm** pour {exemple:po_f250} ; flèche ajoutée **{exemple:po_a} mm** pour {exemple:po_a500}.

### 7. Le verdict

On garde le taux le plus élevé. Sous 1, la poutre tient.

[exemple] Le taux le plus élevé est celui de la flèche totale : {exemple:po_tF}. La poutre accepterait {exemple:po_adm} kN/m de charge d'exploitation au lieu de 7,5.

## Cas particuliers

### Une charge concentrée

Choisissez « Concentrée », puis faites glisser la charge sur le schéma. Au milieu, elle fatigue surtout les barres du bas ; près d'un appui, surtout les cadres. Seule l'étape 2 change : pour une charge Q posée à la distance x d'un appui, on ajoute un moment 1,5 Q x (L − x) / L sous la charge.

### Une poutre continue sur plusieurs appuis

Sans rien savoir des aciers du haut, la page la calcule comme si elle était coupée sur chaque appui. C'est prudent au milieu. Si vous avez relevé ces aciers, ouvrez « Appuis » et saisissez-les : ils soulagent le milieu de la poutre. La page plafonne cette aide à la moitié du moment.

### Avec ou sans la dalle

Une dalle coulée avec la poutre travaille avec elle : elle élargit la zone comprimée. Choisissez alors « En té, liée à une dalle » : la largeur b des formules devient la largeur de dalle associée, et le poids de la poutre se compte sous la dalle. Cette largeur est limitée par l'Eurocode 2 (5.3.2.1). L'onglet du plancher à dalle pleine la calcule tout seul. En cas de doute sur la liaison entre dalle et poutre, garder « Rectangulaire, sans dalle » : le résultat est plus prudent. Sur la coupe, les lignes brisées indiquent que la dalle continue au-delà du dessin.

### Une poutre rouillée ou renforcée

Saisissez le diamètre de barre qui reste, sous « État relevé ». Cliquez sur « Garder comme avant », puis saisissez les barres ajoutées ou la charge réduite. Les deux résultats s'affichent côte à côte. Des étais définitifs ne se calculent pas ici : voir {renvoi:f-db-etai}.

### Une poutre renforcée au carbone

Ouvrez « Renfort : carbone collé ». Deux produits y sont proposés, car ils ne servent pas à la même chose.

- **Des plats rigides collés sous la poutre**, au milieu de la portée. Ils travaillent avec les barres du bas et augmentent le moment résistant.
- **Des bandes de tissu souple en U près des appuis.** Elles montent sur les deux joues et passent sous la poutre, par-dessus les plats. Elles aident les cadres.

Les avis techniques lus n'admettent les plats rigides qu'en flexion, et ne décrivent pas de bandes collées sur les seules joues : sans retour dessous, elles se décollent plus tôt. C'est pourquoi la page ne propose que le U.

Le carbone ne porte que ce qui arrive après le collage. La page suppose que seules les charges permanentes étaient là ce jour-là : enlevez le stockage avant les travaux. Elle calcule ensuite l'équilibre de la section, tranche par tranche.

[formule] Traction dans les plats | F<sub>f</sub> = A<sub>f</sub> E<sub>fd</sub> ε<sub>f</sub>, avec ε<sub>f</sub> limité à 8 ‰

[formule] Résistance des bandes en U | V<sub>Rd,f</sub> = 2 t<sub>f</sub> (b<sub>f</sub> / s<sub>f</sub>) z<sub>f</sub> σ<sub>f</sub>, avec ε<sub>f</sub> limité à 4 ‰

Le point faible est rarement le carbone : c'est le béton sur lequel il est collé. La page vérifie donc aussi le décollement en travée, l'ancrage au bout des plats et les contraintes en service.

Les contraintes en service bloquent parfois : le béton du haut reste limité à 60 % de sa résistance, et des plats dessous ne le soulagent presque pas. L'avis technique impose cette limite à une poutre renforcée ; la page ne la vérifie pas sans carbone. La charge admissible affichée peut donc baisser quand on ajoute des plats. Le béton est supposé avoir déjà flué sous les charges permanentes, comme dans une poutre ancienne ; la charge nouvelle, elle, s'ajoute d'un coup. Pour la flèche aussi, le carbone ne raidit la poutre que pour cette charge nouvelle.

Les plats peuvent se poser en deux couches quand la largeur manque : le calcul de la colle en tient compte.

**Le carbone peut disparaître**, par le feu, un choc ou une fuite d'eau. La poutre seule doit donc encore porter toutes les charges réelles, sans coefficients. Si cette vérification échoue, le carbone ne convient pas : il faut un renfort qui porte par lui-même.

Restent à justifier par le bureau d'études : le glissement des bandes d'après les essais d'arrachement, la protection au feu, la température (45 °C en pointe, 35 °C en continu), les vibrations et les charges répétées.

### Une poutre serrée entre deux U d'acier

Ouvrez « Renfort : deux U moisés ». Un U est boulonné contre chaque joue. Les trois pièces fléchissent ensemble : chacune prend une part de la charge selon sa rigidité.

[formule] Part de la charge ajoutée prise par les U | 2 E I<sub>U</sub> / (2 E I<sub>U</sub> + E I<sub>poutre</sub>)

On pourrait croire que des U sont trop souples pour une poutre en béton. Ce n'est pas le cas s'ils sont assez hauts : le béton fissuré, puis flué, perd beaucoup de sa raideur. En revanche, ils ne corrigent pas la flèche déjà prise sous les charges permanentes : ils ne réduisent que celle qui s'ajoute après leur pose.

La poutre est vérifiée avec la plus petite part des U (béton jeune, plus raide), les U avec la plus grande (béton flué, plus souple).

**Où placer les U ?** En bas, avec tous les trous au-dessus des barres existantes. La page place la file basse à 2 cm au moins au-dessus des barres, et remonte le U s'il le faut.

- Avec des boulons seuls, chaque U plie autour de son propre axe et glisse un peu contre le béton. Le partage de la charge ne dépend alors pas de la hauteur du U. Le bas garde deux avantages : le haut de la poutre, comprimé, est moins percé, et la dalle ne gêne pas.
- Si la liaison empêche ce glissement, les U travaillent comme des barres ajoutées en bas de la poutre, et la position basse devient bien plus efficace. **Un collage structurel, en plus des boulons, renforcerait donc l'assemblage.** La page affiche la rigidité qu'on atteindrait, sans la compter.

**Les boulons à travers la poutre.** Le boulon s'appuie sur le béton et plie. Il cède quand il se plie et que le béton s'écrase dessous.

[formule] Boulon plié contre le béton | F² / 2q + F e = M<sub>p</sub>

- q : la pression du béton sur le boulon, √3 f<sub>cd</sub> fois son diamètre (Eurocode 2, 6.7).
- e : la moitié de l'épaisseur de l'âme du U.
- M<sub>p</sub> : le moment qui plie le boulon.

L'acier du boulon et l'âme du U sont vérifiés à part (Eurocode 3, partie 1-8).

**Aux deux bouts**, les U rendent leur charge à la poutre, en poussant vers le bas. Les cadres doivent la remonter, en plus de l'effort tranchant (Eurocode 2, 6.2.1 (9) et 9.2.5). C'est souvent ce qui limite ce renfort. Mettre plus de boulons à chaque bout étale l'effort sur plus de cadres.

**Des U trop lourds** se coupent en plusieurs pièces, reliées par des éclisses : même calcul que pour une poutre en bois. La page donne le nombre de boulons, les plats et le plan de perçage.

Restent à justifier par le bureau d'études : les têtes des boulons d'âme contre le béton, la protection au feu et à la rouille, les charges répétées.

[voir] « Les boulons à travers la poutre », « L'éclisse » et « Plan de perçage », au centre.

## Ce qu'il faut relever avec soin

- **La hauteur utile d**, du dessus du béton au centre des barres du bas. C'est la mesure qui compte le plus.
- **Le nombre et le diamètre des barres.** Le Ferroscan donne la position ; seul un sondage confirme le diamètre et un éventuel second lit. S'il y a deux lits, mesurer d au centre de l'ensemble.
- **L'espacement des cadres près des appuis**, là où ils servent le plus. Il est souvent plus large au milieu.
- **L'arrivée des barres sur l'appui** : combien y vont, sur quelle longueur, avec ou sans crosse. Les 27 cm de l'exemple sont à remplacer par votre mesure.
- **La rouille.** Saisir le diamètre qui reste : 16 mm réduits à 14, c'est déjà 23 % d'acier en moins.
- **La portée.** Compter la distance entre appuis, plus de chaque côté la moitié de l'appui, sans dépasser la moitié de la hauteur de la poutre (Eurocode 2, 5.3.2.2).

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Flexion | Alléger ou déplacer la charge ; étayer avec deux étais ; coller des plats de carbone dessous ; serrer la poutre entre deux U d'acier ; ajouter des aciers dessous |
| Ancrage | Élargir l'appui ; étayer près de l'appui |
| Effort tranchant | Éloigner la charge de l'appui ; étayer près de l'appui ; coller des bandes de carbone en U |
| Flèche | Étaler la charge ; étayer avec deux étais ; serrer la poutre entre deux U d'acier |

Les renforts sont détaillés dans le {renvoi:ch-db-renforts}.

## Ce que cette page ne vérifie pas

- Les consoles, la travée voisine d'une poutre continue, et l'arrêt des chapeaux.
- Les arrêts de barres en travée, la liaison entre dalle et poutre, la tenue des aciers ajoutés.
- Le déversement d'une poutre haute et étroite.
- Les appuis, les poteaux et le sol : voir les onglets Poteau, Semelle et Descente de charges.
- Le calcul de l'ouverture des fissures, le feu, le séisme et les chocs.

Hypothèses : coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; bielles à 22° (cot θ = 2,5) ; humidité 50 %, chargement à 28 jours. Avec un fck supérieur à 27 MPa, le fluage est un peu surestimé, donc les flèches aussi. Retrait final de l'Eurocode 2 (3.1.4, annexe B, ciment de classe N) : une poutre jeune n'en a pris qu'une partie.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_poutre} résultats sont comparés à ceux des programmes du guide et à un exemple publié par CalculPro. L'écart le plus grand est de {exemple:e_poutre} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Je ne connais pas les aciers. Puis-je quand même calculer ?

Non. Deux poutres de même taille peuvent avoir des résistances très différentes. Il faut un relevé, confirmé par un sondage.

### Comment est défini le taux de travail ?

C'est le rapport entre l'effet de calcul des actions et la résistance de calcul correspondante, E<sub>d</sub> / R<sub>d</sub>. La vérification est satisfaite si ce rapport est inférieur ou égal à 1. Pour une flèche, c'est la valeur calculée divisée par la valeur limite. Entre 0,85 et 1, la page signale une marge faible : ce seuil est propre à cette page, l'Eurocode n'en fixe pas.

### Pourquoi des bielles à 22°, alors que d'autres outils prennent 45° ?

L'Eurocode 2 (6.2.3) laisse le choix entre les deux. À 22°, les cadres sont mieux utilisés, mais les barres du bas doivent être mieux ancrées. Dans l'exemple, les cadres reprennent {exemple:po_VRd} kN à 22° et {exemple:po_V45} kN à 45°. La page prévient quand le verdict dépend de ce choix.

### Où est le moment réduit μ<sub>u</sub> ?

Il sert surtout à choisir les aciers d'une poutre neuve. Ici, les aciers sont connus : on compare directement le moment demandé au moment résistant. La section nécessaire affichée au centre est cherchée avec les mêmes formules, sans passer par μ<sub>u</sub>.

### Une poutre peut-elle avoir trop d'acier ?

Oui. Le béton s'écraserait alors avant que l'acier n'atteigne sa limite, sans prévenir. Ajouter des barres n'apporte presque plus rien. Le calcul en tient compte : il réduit la contrainte de l'acier, et la page affiche une alerte.
