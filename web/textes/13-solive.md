---
onglet: "Poutre, solive"
titre: "Poutre ou solive en bois"
normes: "Eurocode 0 (EN 1990) ; Eurocode 5 (EN 1995-1-1) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-8) ; NF EN 338 pour les classes de bois"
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
  ta: "Épaisseur du plat d'âme"
  tp: "Épaisseur des plats d'aile"
  p1: "Écart entre boulons d'aile"
  lI: "Au début : portée divisée par"
  lF: "Finale : portée divisée par"
aides:
  geometrie: "Mesurer la section à plusieurs endroits, et le bois sain seulement : sonder au poinçon près des murs, où l'humidité et les insectes l'attaquent d'abord. Les dimensions courantes du commerce sont dans le tableau « Et avec une section courante ? », sous la coupe."
  bois: "Sans classement par un spécialiste, C18 est prudent pour un résineux. La durée est celle de la charge q."
  etat: "Tendre un fil d'un appui à l'autre, sous la poutre, et mesurer l'écart au milieu. 0 si la flèche n'est pas mesurée. Charge : meubles et personnes ce jour-là, hors plancher."
  renfort: "Le renfort va d'un mur à l'autre."
  liaison: "Boulons traversants, avec de larges rondelles, une fois en haut, une fois en bas : un trou à mi-hauteur aggraverait les fentes, fréquentes à cet endroit. Percer le bois 1 mm de plus que le boulon, au maximum."
  eclisse: "Compter de quoi monter chaque pièce à la main par l'escalier. Le plat d'âme est aussi long que les plats d'aile. « Au besoin » : le site prend le plus petit nombre de boulons qui convient."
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
  calage: { titre: "Hauteur de pose", v_contact: "Contre le plancher", v_centre: "Au milieu de la hauteur du bois" }
  vis: { titre: "Diamètre", v_14: "M14", v_16: "M16", v_18: "M18", v_20: "M20" }
  clb: { titre: "Classe du boulon et de l'écrou", v_c46: "4.6, écrou 5", v_c56: "5.6, écrou 5", v_c68: "6.8, écrou 6", v_c88: "8.8, écrou 8", v_c109: "10.9, écrou 10" }
  coupe: { titre: "Couper le U en plusieurs pièces", v_auto: "Si une pièce est trop lourde", v_oui: "Toujours", v_non: "Jamais" }
  plats: { titre: "Plats de l'éclisse", v_bas: "Âme et aile du bas", v_deux: "Âme et deux ailes" }
  nf: { titre: "Boulons en ligne par aile, par côté", v_auto: "Au besoin", v_3: "3", v_4: "4", v_5: "5", v_6: "6" }
  nw: { titre: "Boulons d'âme, par côté", v_auto: "Au besoin", v_4: "4", v_6: "6", v_8: "8", v_10: "10", v_12: "12" }
  diam: { titre: "Diamètre", v_14: "M14", v_16: "M16", v_18: "M18", v_20: "M20" }
  cle: { titre: "Classe du boulon et de l'écrou", v_c46: "4.6, écrou 5", v_c56: "5.6, écrou 5", v_c68: "6.8, écrou 6", v_c88: "8.8, écrou 8", v_c109: "10.9, écrou 10" }
  nuanceP: { titre: "Nuance des plats", v_S235: "S235", v_S275: "S275", v_S355: "S355" }
  serrage: { titre: "Trous et serrage", v_ajuste: "Trous percés ensemble, sans jeu", v_precontraint: "Boulons précontraints, contact brossé", v_jeu: "Trous courants, avec jeu" }
vues:
  ouvrage:
    titre: "L'ouvrage étudié"
    texte: "Vérifiez que ces coupes ressemblent à ce que vous avez relevé."
    note: "L'épaisseur du plancher est dessinée à 5 cm."
  elev:
    titre: "Élévation"
    texte: "Charge q non pondérée, hors poids du plancher. Faites glisser la flèche d'une charge concentrée. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche."
  coupe:
    titre: "Coupe"
    texte: "Cotes en mm. En pointillé bleu, le bois sain."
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
  usages:
    titre: "Et avec une section courante ?"
    texte: "Bois seul, sans renfort, pour la même portée, les mêmes charges et la même classe de bois. La section relevée est comparée aux bois sciés du commerce."
    solive: "une solive"
    poutre: "une poutre maîtresse"
    rapport: "Portée / hauteur"
    rapport_elance: "Élancé : l'usage est de {a} à {b} pour {q}. La flèche est à regarder en premier."
    rapport_trapu: "Trapu : l'usage est de {a} à {b} pour {q}."
    rapport_courant: "Courant : l'usage est de {a} à {b} pour {q}."
    releve: "Section relevée"
    taux: "Taux de travail : {t}"
    taux_nom: "Taux"
    proche: "Section du commerce de résistance voisine"
    plus_forte: "La plus forte de la liste ; la vôtre l'est davantage. Taux : {t}"
    suffit: "Section du commerce la plus légère qui suffit"
    aucun: "aucune en bois scié"
    aucune: "Aucune de la liste, qui s'arrête à 100 × 300 mm. Voir le lamellé-collé, plusieurs pièces ou un renfort."
    hauteur: "Hauteur nécessaire, pour {b} cm de large"
    hauteur_note: "Bois neuf et sain, de la même classe."
    hauteur_aucune: "Même 1 m de haut ne suffirait pas : l'appui ou une autre vérification bloque."
    emax: "Largeur de plancher que la section relevée accepte"
    emax_plus: "Pour {e} m saisis : elle passe."
    emax_moins: "Pour {e} m saisis : trop. Rapprocher les bois, les renforcer ou alléger."
    emax_aucun: "Même une bande de 5 cm ne passe pas."
    entraxes: "Si les solives étaient espacées de…"
    entraxe: "Entraxe"
    liste: "Sections courantes de bois scié"
    largeur: "Largeur (mm)"
    hauteurs: "Hauteurs (mm)"
    note: "Un repère, sans effet sur le verdict. Les vibrations ne sont pas vérifiées : dans un logement, elles demandent souvent une section plus forte. Sections du commerce : document Codifab, « Initiation à la charpente » ; elles y perdent 2 % de chaque côté pour le calcul."
    sans_qk: "Aucune charge ponctuelle Qk n'est saisie : pour une solive de logement, comptez 2 kN, qui décide souvent sur une petite portée."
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
    titre: "Ce que subit la poutre, avant et après renfort"
    texte: "Moments et tranchants pondérés (ELU) ; déformée finale. Les graphiques sont à la même échelle. Une fois renforcée, la poutre partage la charge : la part du bois et celle de chaque renfort se lisent séparément. La déformée est celle de la poutre renforcée, la même dans les deux cas."
    trois: true
    bois: "Poutre en bois, sans renfort"
    origine: "AVANT : poutre d'origine, sans renfort"
    part_bois: "APRÈS : part du bois"
    part_renfort: "APRÈS : part d'un {s} ({n})"
    un: "un seul posé"
    deux: "deux posés"
  joint:
    titre: "L'éclisse"
    texte: "Vue de côté, cotes en mm. Elle rend au U la continuité perdue à la coupe."
    sans: "Pas de renfort, donc pas d'éclisse."
    kerto: "Le Kerto est léger : la page le suppose d'une seule pièce ({p} kg, pour {m} au plus)."
    entier: "Le U reste d'une seule pièce : {p} kg, pour {m} au plus."
    effort: "À {z} m d'un appui, ce U demande M = {m} kN·m et V = {v} kN"
    bas: "Plat du bas : {n} kN, que les boulons d'âme rendent ; plat d'âme : {a} kN·m et V"
    deux: "Plats d'aile : {n} kN chacun ; plat d'âme : {a} kN·m et V"
    legende: "De chaque côté de la coupe : {nf} boulons en ligne par aile et {nw} dans l'âme, M{d} classe {cl}, écrou classe {ec}. À droite, coupe au droit d'un boulon ; le bois est contre le dos du U."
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
    note: "Boulons par côté de la coupe : par aile, puis dans l'âme. Le moment est pris au bord de l'éclisse : l'allonger le rapproche du milieu."
    note2: "Boulons par côté de la coupe : par aile, puis dans l'âme. Le moment est pris au bord de l'éclisse. Si chaque U n'a qu'une coupe, les croiser : l'une à gauche, l'autre à droite, pour ne jamais affaiblir les deux U au même endroit."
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
    note: "Boulons : par aile et dans l'âme, de chaque côté de la coupe. Kerto : de la hauteur du bois, en épaisseurs de 27 à 75 mm ; hauteur débitée à la demande."
plan:
  titre: "Renfort de la poutre en bois"
  titre_nu: "Poutre en bois, état relevé"
  elevation: "ÉLÉVATION"
  elevation2: "ÉLÉVATION, identique vue de l'autre côté"
  coupe_a: "COUPE A-A, courante"
  coupe_b: "COUPE B-B, éclisse"
  eclisse: "ÉCLISSE MONTÉE"
  jeu: "jeu de 5 entre les bouts"
  plat_ame: "{r}. PLAT D'ÂME"
  plat_aile: "{r}. PLAT D'AILE"
  plat_note: "{n} pièces, ép. {ep}, {t} trous Ø {d0} pour M{d}"
  bout_ame: "BOUT DU U, ÂME"
  bout_aile: "BOUT DU U, AILE"
  bout_note: "trous Ø {d0}, à chaque aboutage"
  dos: "dos du U"
  rep: "Rep."
  designation: "Désignation"
  nombre: "Nb"
  matiere: "Matière"
  masse: "Masse, kg"
  n_u: "{nom}, longueur {l}"
  n_k: "{nom}, longueur {l}"
  n_ame: "Plat d'âme {a} × {e}, longueur {l}"
  n_aile: "Plat d'aile {a} × {e}, longueur {l}"
  n_boulon_ame: "Boulon M{d}, éclisse, âme ; épaisseur serrée {s}"
  n_boulon_aile: "Boulon M{d}, éclisse, aile ; épaisseur serrée {s}"
  n_boulon_bois: "Boulon M{d} à travers le bois ; épaisseur serrée {s}, larges rondelles"
  classe: "{c}, écrou {e}"
  note_cotes: "Cotes en mm, à vérifier sur place avant de couper."
  note_bois: "Bois percé à Ø {t}."
  note_alterne: "Boulons du bois alternés, une fois en haut, une fois en bas : ne pas percer à mi-hauteur."
  note_percer: "Percer le U et les plats ensemble, sans jeu si le calcul le suppose."
  note_tetes: "Têtes des boulons d'âme contre le bois : logement à prévoir, non calculé."
  note_site: "Calcul et hypothèses : pages précédentes."
legende:
  bois: "bois"
  eclisse: "éclisse"
  autre: "éclisse du U de l'autre côté"
  boulons: "M{d} tous les {s} cm au plus, alternés à {h} et {b} mm du dessus, bois percé à {t} mm"
  boulons_1: "M{d} tous les {s} cm au plus, à {h} mm du dessus, bois percé à {t} mm"
resume:
  elancement: "Portée / hauteur"
  usage: "Section du commerce qui suffit, sans renfort"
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
  lD: "Boulons, distance aux bords | 8.5.1, tableau 8.4"
  xB: "Boulons des ailes | EN 1993-1-8, 3.6"
  xW: "Boulons de l'âme | EN 1993-1-8, 3.6"
  xP: "Plats, contrainte la plus forte | EN 1993-1-1, 6.2.5"
  xV: "Plat d'âme, effort tranchant | EN 1993-1-1, 6.2.6"
  xN: "U percé, à l'éclisse | trous déduits"
  xS: "Glissement en service | EN 1993-1-8, 3.9"
  xG: "Place pour les boulons | EN 1993-1-8, tableau 3.3"
  wI: "Flèche au début | 7.2"
  wF: "Flèche finale | 7.2"
chercher:
  page: "Essaie des U (UPE, UPN) et du Kerto-S moisés, d'un côté ou des deux, sans dépasser la hauteur du bois. Pour un U coupé, essaie aussi d'autres places d'éclisse. Les renforts des deux côtés viennent en premier."
  page_rien: "Essayer une nuance d'acier plus forte, une poutre soulagée par des étais ou un renfort posé sur les murs. Sinon, il faut moins de charge ou un appui de plus."
  un_cote: "un côté"
  deux_cotes: "deux côtés"
  piece: "une pièce de {p} kg"
  pieces: "{n} pièces de {p} kg"
  eclisse: "éclisse à {p} % de la portée, {f} boulons par aile et {w} dans l'âme"
  plats: ", plats des deux côtés"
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
  une_file: "Pas la place pour deux files de boulons : ils sont tous à la même hauteur. Prendre un renfort plus haut, ou des boulons plus petits."
  file_axe: "Une file de boulons passe à {x} mm de l'axe du bois, là où il se fend souvent. Centrer le renfort, ou le prendre plus haut."
  plat_haut: "Renfort posé contre le plancher : le plat du haut ({e} mm) et ses têtes de boulons gênent. Entailler le plancher, ou s'en passer."
  ame_courte: "Les boulons d'âme ne vont pas jusqu'au bout du plat, car leur écart est limité par la norme : en mettre davantage."
  classe_precontrainte: "Seuls les boulons 8.8 et 10.9 peuvent être précontraints : changer de classe ou de serrage."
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
  distances: "Distance des boulons aux bords"
  t6: "6. Découpe et éclisse"
  masse: "Pièces à monter, par renfort"
  moment_eclisse: "Moment à l'éclisse"
  section_plats: "Section des plats"
  plat: "Contrainte dans les plats"
  plat_tranchant: "Tranchant du plat d'âme"
  effort_aile: "Effort dans chaque plat d'aile"
  boulon_eclisse: "Boulons des ailes"
  moment_groupe: "Moment sur les boulons d'âme"
  boulon_ame: "Boulons de l'âme"
  section_nette: "U percé, à l'éclisse"
  glissement: "Glissement en service"
  t7: "7. Flèches"
  fleche_debut: "Flèche au début"
  fleche_finale: "Flèche finale"
  module: "Module que donne la mesure"
guide:
  - "{renvoi:p-bois} : les planchers en bois"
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

Les boulons sont alternés, l'un en haut, l'autre en bas. À mi-hauteur, le bois subit le cisaillement le plus fort et il est souvent déjà fendu : y aligner des trous le couperait en deux. Les trous sont déduits du bois et du renfort.

[formule] Boulons, distance aux bords | au moins quatre fois le diamètre

[formule] Fendage du bois | 14 b √(h<sub>e</sub> / (1 − h<sub>e</sub> / h)), h<sub>e</sub> étant la distance du boulon au bord chargé

Aucun boulon ne traverse le bois au droit de l'éclisse : il en faut un de chaque côté, à 5 cm du bout des plats. Avec deux U aux coupes croisées, cela fait deux endroits. Ces boulons portent un peu plus que les autres, et le calcul en tient compte.

[exemple] Un M14 tous les 40 cm au plus transmet {exemple:so_FB} kN de chaque côté, pour {exemple:so_FR} : taux de **{exemple:so_tB}**.

### 5. Faut-il couper le U ?

[exemple] Un UPE 160 de {exemple:so_lr} m pèse {exemple:so_P} kg. Coupé au tiers, sa plus longue pièce pèse {exemple:so_p} kg.

Si la plus longue pièce reste trop lourde, la page prévoit deux coupes, donc trois pièces.

### 6. L'éclisse tient-elle ?

Au tiers, le moment est encore proche de son maximum. L'éclisse doit le transmettre presque entier, avec un plat sur l'âme et un plat sous l'aile du bas, de même longueur. Le plat du haut est facultatif : il gêne si le U est posé contre le plancher.

[formule] Contrainte dans les plats | M y / I<sub>net</sub> ≤ f<sub>y</sub>, les plats formant ensemble une seule section, trous déduits

[formule] Boulons des ailes | effort du plat d'aile / nombre de boulons d'un côté

[formule] Boulons de l'âme | la part de moment de l'âme, le tranchant et, sans plat du haut, l'effort du plat du bas en sens inverse

[exemple] M = {exemple:so_xM} kN·m. Le plat du bas prend {exemple:so_xN} kN. Avec {exemple:so_nf} boulons par aile et {exemple:so_nw} dans l'âme, des plats de 12 mm en S355 : taux de l'éclisse de **{exemple:so_x6}**. Les mêmes plats en S235 donneraient {exemple:so_x4} : refusé.

Avec un second plat sur l'aile du haut, le taux tomberait à {exemple:so_xa}. Sans lui, ce sont les plats qui limitent, pas les boulons : les épaissir ou monter en nuance sert plus qu'ajouter des boulons.

[voir] Au centre : « Plan de perçage ».

[voir] Au centre : « Où couper, et avec combien de boulons ? ».

### 7. Plie-t-elle encore trop ?

[formule] Flèche finale | charges durables avec le bois flué, puis le reste de q avec le bois non flué

[exemple] La flèche finale tombe de {exemple:so_w0} mm à **{exemple:so_w} mm**, pour {exemple:so_lF}. Taux le plus élevé, tout compris : **{exemple:so_t}**.

[voir] Au centre : « Renforts qui conviennent ».

## Cas particuliers

### Comparer aux usages

L'entraxe courant des solives est de 40 à 60 cm. Les planchers anciens ont souvent des solives plus serrées, tous les 30 à 50 cm. Au-delà de 60 cm, le plancher posé dessus travaille davantage : il se vérifie aussi.

Une solive en bois scié porte d'habitude jusqu'à 4 ou 5 m, et les bois massifs du commerce font 6 à 7 m de long. Au-delà, on passe au lamellé-collé ou au lamibois.

Une section ancienne plus forte que l'usage n'est pas une réserve certaine : le bois peut être abîmé, et sa classe est supposée. Une section plus faible n'est pas une faute : elle porte peut-être moins de plancher. C'est pourquoi la page refait le calcul au lieu de comparer des sections entre elles.

[voir] « Et avec une section courante ? », sous la coupe.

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

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Flèche | Soulager la poutre avant la pose ; renfort plus haut |
| Plats d'éclisse | Plats plus épais ou en S355 ; couper au quart ; plat sur l'aile du haut |
| Boulons d'éclisse | Laisser le site en ajouter, jusqu'à 6 par aile et par côté ; diamètre ou classe au-dessus |
| Boulons courants | Les rapprocher ; un diamètre au-dessus |
| Appui du bois | Poser les renforts sur les murs ; sabot ou corbeau |
| Pièce trop lourde | Kerto ; deux coupes ; U plus petit de chaque côté |

## Ce que cette page ne vérifie pas

- La torsion due à un renfort d'un seul côté, et le déversement : le plancher et les boulons sont supposés tenir le haut de la poutre et du renfort.
- Les entailles et les vibrations du plancher : voir la page [{onglet:plancherbois}](lien:plancherbois). L'incendie : voir la page [{onglet:feu}](lien:feu). L'acier apparent perd vite sa résistance au feu.
- Le mur sous les appuis, et l'âme du U à cet endroit.
- Le glissement des boulons dans le bois et la flèche d'effort tranchant, qui ajoutent un peu de flèche.
- La distance des boulons aux bouts de la poutre (EN 1995-1-1, tableau 8.4), et l'état des fentes existantes.

- La place de la clé et des écrous dans le creux du U, et l'écart entre les deux files de boulons d'âme des grands U.
- Les boulons entre le bois et le Kerto : leurs formules (EN 1995-1-1, 8.6 et 8.7) restent à confronter au texte de la norme.

Hypothèses : appuis simples ; filetage des boulons dans le plan de cisaillement ; effet de corde négligé ; valeurs recommandées par les Eurocodes. Les annexes nationales françaises n'ont pas été lues : elles peuvent modifier ces valeurs.

Sources : EN 1995-1-1:2004 et A1:2008 ; EN 1993-1-1:2005 ; EN 1993-1-8:2005 ; classes C18 et C24 : extrait de la NF EN 338 dans le guide d'initiation à la charpente du Codifab ; classe D24 : EN 338:2016, d'après un [cours de l'université technique de Poznań](https://zbmb.put.poznan.pl/wp-content/uploads/2020/05/5_Structural_timber_theory.pdf) ; Kerto-S : déclaration de performances de Metsä Wood du 10 juillet 2023 ; profilés : catalogue ArcelorMittal V2026-3, pages 104 à 109.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_bois} résultats sont comparés à un second programme, écrit séparément : poutres, renforts et éclisses tirés au hasard, et inertie des U recalculée d'après leurs cotes. L'écart le plus grand est de {exemple:e_bois} %. En cas de désaccord, la page n'est pas produite. Neuf cas du tableau de solives publié par le Codifab sont aussi retrouvés, à 5 daN/m près : des portées de 1,75 à 3,25 m, où la flexion décide. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi trois boulons en ligne sur les ailes ?

L'aile d'un U est étroite : elle n'a la place que d'une file de trous. Trois boulons de chaque côté se partagent l'effort du plat. S'ils ne suffisent pas, on allonge l'éclisse, jusqu'à six.

### Pourquoi un plat d'âme aussi long ?

Des boulons plus écartés résistent mieux à la rotation. Sans plat du haut, ils doivent en plus rendre tout l'effort du plat du bas.

### Pourquoi couper au tiers plutôt qu'au milieu ?

Le moment y est un peu plus faible, et l'on évite le point de plus grande flèche. Le gain reste modeste : au quart, il est bien plus net, mais la grande pièce est plus lourde.

### Peut-on souder sur place ?

Une soudure bien faite évite l'éclisse boulonnée. Contre du bois sec et un plancher ancien, le risque d'incendie est sérieux : à réserver à une entreprise équipée.

### Faut-il redresser la poutre ?

Pas forcément. Les étais servent à la décharger, pour que le renfort porte aussi le poids du plancher. Remonter d'un coup une poutre déformée depuis longtemps peut la fendre, et fissurer les cloisons.
