---
onglet: "Plancher poutrelles-hourdis"
titre: "Plancher à poutrelles et hourdis"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; résistances données par le fabricant des poutrelles"
chapeau: "Les poutrelles portent tout, chacune pour sa bande de plancher. Leurs résistances se lisent dans le document du fabricant."
groupes: { plancher: "Plancher", fabricant: "Valeurs du fabricant, par poutrelle", treillis: "Treillis de la dalle de compression", etat: "État relevé", charge: "Charge à étudier" }
modes: { repartie: "Répartie", machine: "Machine à 4 pieds", pied: "Un pied", ilot: "Îlot de sacs" }
unites: { repartie: "kN/m²", machine: "kN par pied", pied: "kN", ilot: "kN/m²" }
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
  oL: "Fils, sens long : Ø"
  eL: "Sens long : espacement"
  oT: "Fils en travers : Ø"
  eT: "En travers : espacement"
  dt: "Hauteur utile d"
  wf: "Fissure la plus ouverte, sous une poutrelle"
  fm: "Flèche mesurée"
  q: "Charge répartie"
  q_autour: "Stockage autour"
  Q: "Charge par pied"
  plat: "Côté de la platine"
  a: "Pieds, sens des poutrelles"
  c: "Pieds, en travers"
  qs: "Charge de l'îlot"
  lx: "Îlot, sens des poutrelles"
  ly: "Îlot, en travers"
  y: "Centre de la charge, depuis le mur gauche"
  psi2: "Part de longue durée ψ₂"
aides:
  etat: "Regarder le dessous de chaque talon. Une fissure ou une trace de rouille sur une poutrelle précontrainte est un signe grave : un fil fin rongé peut casser d'un coup."
  treillis: "Liste : panneaux de l'ADETS. Le nom du panneau figure parfois sur les plans ; sinon, mesurer la maille au scanner et le fil au pied à coulisse."
  fabricant: "Liste : DTA KP1 n° 3.1/18-957_V4, tableau 3, page 24, entrevous béton. Pour une autre poutrelle, lire le document valable à la date de construction ({renvoi:f-identifier})."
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
    glisser: "Faites glisser la charge le long des poutrelles. En travers, elle est toujours supposée au plus mauvais endroit."
    partout: "La charge couvre tout le plancher."
  coupe:
    titre: "Coupe A-A, en travers des poutrelles"
    texte: "Cotes en cm. Forme des poutrelles et des entrevous : schéma, à relever sur place."
  elev:
    titre: "Élévation de la poutrelle la plus chargée"
    texte: "Charges non pondérées, hors poids du plancher. Survolez ce croquis ou les graphiques : une règle donne M, V et la flèche à cet endroit."
  efforts:
    titre: "Ce que subit cette poutrelle"
    texte: "Moment et tranchant pondérés (ELU) ; déformée ajoutée par la charge, fluage compris."
    poutrelle: "Une poutrelle (portée {L} m)"
    partage: "Et si plusieurs poutrelles se partageaient la charge ?"
    sans_objet: "Sans objet ici : une charge étalée charge déjà toutes les poutrelles situées dessous. Choisissez « Machine à 4 pieds » ou « Un pied »."
    axe: "nombre de poutrelles qui se partagent la charge"
    taux: "Taux de la poutrelle"
    une: "Une seule poutrelle suffit."
    plusieurs: "Il faudrait {n} poutrelles, soit {m} m de plancher, avec un répartiteur parfaitement rigide."
    aucune: "Même 60 poutrelles ne suffiraient pas."
    profile: "Un vrai profilé est moins efficace, et son poids s'ajoute ({renvoi:ch-pp-renforts}). Hors flèche."
legende: { mur: "mur porteur", poutrelle: "poutrelle", bande: "bande de plancher des poutrelles chargées" }
resume:
  elancement: "Portée / hauteur"
  portee: "Portée"
  moment: "Flexion, MEd / MRd"
  tranchant: "Tranchant, VEd / VRd"
  service: "En service, M / Mfi,c"
  fleche: "Flèche / limite"
verifs:
  M: "Flexion | MRd,u du fabricant"
  V: "Effort tranchant | plus petit de Vwu, Vcu, Vpu"
  S: "Traction en service, charge entière | Mfi,c du fabricant"
  P: "Traction en service, longue durée | Mfi,qp du fabricant"
  T: "Pied entre deux poutrelles | poinçonnement de la dalle, 6.4"
  F: "Flèche ajoutée | L/500"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  treillis: "La hauteur utile du treillis doit être inférieure à l'épaisseur de la dalle de compression."
  hauteur: "La hauteur totale comprend la dalle de compression : elle doit la dépasser."
  trop_longue: "La charge est plus longue que la portée."
  ramenee: "La position saisie sort du plancher : la charge est ramenée au bord."
  fissure: "La traction dépasse la limite du fabricant : la poutrelle peut se fissurer, et la vraie flèche dépasser la valeur affichée."
  files_proches: "Les deux files de pieds sont plus proches que deux poutrelles voisines : elles sont comptées sur la même."
  une_poutrelle: "Chaque file de pieds est comptée entière sur une seule poutrelle : la dalle de compression, trop mince, ne partage presque rien."
  ilot_etroit: "L'îlot est plus étroit que l'entraxe : il est compté entier sur une seule poutrelle."
calcul_note: "Méthode : {renvoi:ch-pp-methode}. Coefficients 1,35 et 1,5 : Eurocode 0. Résistances et inertie : document du fabricant, par poutrelle."
calcul:
  ce_que_porte_une_poutrelle: "1. Ce que porte une poutrelle"
  poids_permanent: "Poids permanent"
  poids_par_metre_de_poutrelle: "Poids par mètre de poutrelle"
  charge_concentree_recue: "Charge concentrée reçue"
  charge_etalee_recue: "Charge étalée reçue"
  securite_charges_ponderees: "2. Sécurité : charges pondérées (ELU)"
  moment_demande: "Moment demandé"
  flexion: "Flexion"
  tranchant_resistant: "Tranchant résistant"
  effort_tranchant: "Effort tranchant"
  service_traction_dans_le_bas: "3. Service : traction dans le bas de la poutrelle"
  charge_entiere: "Charge entière (combinaison caractéristique)"
  longue_duree: "Longue durée (combinaison quasi permanente)"
  un_pied_pose_entre_deux: "4. Un pied posé entre deux poutrelles"
  contour_qui_resiste: "Contour qui résiste (6.4)"
  poinconnement_de_la_dalle: "Poinçonnement de la dalle"
  rigidite_de_longue_duree: "Rigidité de longue durée"
  retrait: "Retrait à venir de la dalle"
  fleche_ajoutee: "Flèche ajoutée"
  titre_fleche: "{n}. Flèche ajoutée, fluage et retrait compris"
guide:
  - "{renvoi:ch-pp-methode} : la méthode complète"
  - "{renvoi:f-identifier} : reconnaître la poutrelle"
  - "{renvoi:f-inconnue} : poutrelle inconnue"
  - "{renvoi:f-valeurs} : lire les valeurs du fabricant"
  - "{renvoi:ch-pp-renforts} : les renforts"
---

Ce plancher ne se calcule pas comme une dalle pleine. Les poutrelles sortent d'usine, et leur résistance ne se devine pas : elle se lit dans le document du fabricant. La page compare ce document à votre charge.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ». L'exemple est une charge répartie de 2,5 kN/m². Chaque poutrelle porte sa propre bande de plancher, de mur à mur : on en calcule une seule.

### 1. Ce que porte une poutrelle

La bande est large comme l'entraxe χ, la distance entre deux poutrelles.

[formule] Poids permanent | g = P<sub>m</sub> + revêtement, P<sub>m</sub> étant le poids du plancher donné par le fabricant

[formule] Poids par mètre de poutrelle | g χ

[formule] Charge étalée reçue | q χ

[exemple] {exemple:pp_g} × 0,595 = {exemple:pp_gl} kN/m de poids ; 2,5 × 0,595 = {exemple:pr_q} kN/m de charge.

### 2. Ce que cela lui demande

On majore les charges, par sécurité (ELU).

[formule] Moment demandé | M<sub>Ed</sub> = (1,35 g + 1,5 q) χ L² / 8

[formule] Effort tranchant | V<sub>Ed</sub> = (1,35 g + 1,5 q) χ L / 2

[exemple] M<sub>Ed</sub> = **{exemple:pr_M} kN·m** ; V<sub>Ed</sub> = **{exemple:pr_V} kN**.

[voir] Au centre : « Ce que subit cette poutrelle ».

### 3. Va-t-elle casser ?

Les résistances ne se calculent pas : elles se lisent dans le document du fabricant, sécurité comprise.

[formule] Flexion | M<sub>Ed</sub> / M<sub>Rd,u</sub>

[formule] Tranchant résistant | V<sub>Rd</sub> = le plus petit de V<sub>wu</sub>, V<sub>cu</sub> et V<sub>pu</sub>

[exemple] Flexion : {exemple:pr_M} / {exemple:pp_MRd} = **{exemple:pr_tM}** ; effort tranchant : {exemple:pr_V} / {exemple:pp_VRd} = **{exemple:pr_tV}**.

| Symbole | Sens |
|---|---|
| MRd,u | Moment maximal avant rupture, sécurité comprise |
| Mfi,c | Moment à ne pas dépasser en service, toute la charge en place |
| Mfi,qp | Le même, pour la part de charge qui reste longtemps |
| Vwu, Vcu, Vpu | Efforts tranchants admis à l'interface, dans le béton coulé et dans la poutrelle ; la page garde le plus petit |
| I | Rigidité de la section non fissurée |

Le détail est dans le {renvoi:f-valeurs}. Le tableau donne souvent des daN et des daN·m : diviser par 100 pour les saisir ici.

### 4. Va-t-elle se fissurer ?

Les fils tendus gardent la poutrelle comprimée. Sous les charges réelles, le moment ne doit pas dépasser deux limites du fabricant : l'une pour toute la charge, l'autre pour la part qui reste longtemps, soit ψ<sub>2</sub> q.

[formule] Traction en service, charge entière | M<sub>ser</sub> / M<sub>fi,c</sub>, avec g + q

[formule] Traction en service, longue durée | M<sub>qp</sub> / M<sub>fi,qp</sub>, avec g + ψ<sub>2</sub> q

[exemple] Charge entière : {exemple:pr_Ms} / {exemple:pp_Mc} = **{exemple:pr_tS}** ; longue durée, avec ψ<sub>2</sub> = 0,3 : {exemple:pr_Mq} / {exemple:pp_Mqp} = **{exemple:pr_tP}**.

### 5. Va-t-elle trop plier ?

[formule] Rigidité de longue durée | E<sub>cm</sub> I / (1 + φ), I étant donné par le fabricant et φ le fluage

[formule] Flèche ajoutée | au plus L / 500 ; sous charge répartie : 5 ψ<sub>2</sub> q χ L⁴ / (384 × rigidité)

La dalle coulée sur place sèche et se raccourcit. La poutrelle, plus ancienne, l'en empêche : le plancher se courbe vers le bas. Seul le retrait encore à venir compte ici. Il dépend de l'âge du béton : presque rien après quelques années.

[formule] Retrait à venir de la dalle | courbure ε<sub>reste</sub> χ h<sub>f</sub> e / I, puis flèche = courbure × L² / 8 ; e va du milieu de la dalle au centre de la section

[exemple] À 25 ans, le retrait ajoute {exemple:pr_ret} mm. S'il s'agissait d'un plancher de six mois : {exemple:pr_ret6} mm.

[exemple] **{exemple:pr_f} mm** pour {exemple:pp_f500}.

### 6. Le verdict

On garde le taux le plus élevé.

[exemple] Le taux le plus élevé est de **{exemple:pr_t}**. Le plancher accepterait **{exemple:poutrelles_bureaux} kN/m²** au lieu de 2,5.

## Cas particuliers

### Une machine à quatre pieds

La dalle de compression, de 4 à 5 cm, est trop mince pour partager une charge lourde. Un pied charge donc une seule poutrelle, et une machine compte entière dans la charge de longue durée.

[formule] Charge concentrée reçue | un pied entier par rangée, ou deux si les pieds sont plus proches que l'entraxe

[exemple] Machine de 20 kN par pied : flexion {exemple:pp_MEd} / {exemple:pp_MRd} = **{exemple:pp_tM}**. Elle est très loin de passer : la page accepte {exemple:pp_adm} kN par pied.

Un pied posé entre deux poutrelles peut aussi traverser la dalle mince.

[formule] Poinçonnement de la dalle | v<sub>Ed</sub> = 1,5 Q / (u<sub>1</sub> d), u<sub>1</sub> étant le contour situé à 2 d de la platine

Parce qu'un pied charge une seule poutrelle. Dans l'exemple, le plancher accepte {exemple:poutrelles_bureaux} kN/m² bien étalés, mais seulement {exemple:poutrelles_pied} kN sur un pied isolé posé à mi-portée. Rarement. Une plaque souple plie et la charge reste sur la même poutrelle. Il faut des profilés rigides, posés en travers. Le graphique « Et si plusieurs poutrelles se partageaient la charge ? » montre combien il en faudrait.

### Un îlot de sacs

La charge n'est comptée que sur l'emprise de l'îlot. Autour, la page garde le « Stockage autour ».

### Une poutrelle de modèle inconnu

On ne peut pas en choisir une au hasard dans la liste. À hauteur égale (16+4), le moment résistant de la liste va de {exemple:dta_mini} à {exemple:dta_maxi} kN·m : deviner n'est pas possible. La marche à suivre est dans le {renvoi:f-inconnue}.

## Ce qu'il faut relever avec soin

- **Le modèle de la poutrelle** : marque, forme, dimensions du talon, année de construction. Chercher les plans et les factures.
- **L'entraxe** des poutrelles, d'axe en axe, et la portée entre murs.
- **L'épaisseur de la dalle de compression**, par un petit sondage.
- **Le treillis de cette dalle** : un panneau connu se choisit dans la liste, sinon saisir le diamètre et l'espacement des fils.
- **La contre-flèche ou la flèche actuelle**, au niveau, plancher vide.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Charge | Pistes, de la plus simple à la plus lourde |
|---|---|
| Stockage | Limiter et afficher la charge ; étaler ; stocker ailleurs |
| Machine légère | Répartir sur plusieurs poutrelles avec des profilés posés en travers |
| Machine lourde | Poutres de mur à mur, au-dessus ou au-dessous, sans contact avec les poutrelles |

Les renforts sont calculés dans le {renvoi:ch-pp-renforts}. Un renfort de mur à mur charge davantage les murs : les vérifier aussi ({renvoi:ch-pp-murs}).

## Ce que cette page ne vérifie pas

- Les poutrelles sont calculées sur deux appuis simples. Les planchers continus et leurs aciers supérieurs restent à vérifier.
- La flèche totale : la contre-flèche de fabrication est inconnue. La mesurer au niveau, plancher vide.
- La flexion de la dalle de compression et la résistance des entrevous sous une charge posée entre deux poutrelles.
- L'appui des poutrelles sur le mur, les murs, les fondations.
- Trémies, poutrelles jumelées, bords, feu, séisme, chocs, vibrations, corrosion et dégâts existants.

Hypothèses : charges × 1,35 et 1,5 ; humidité 50 % ; fluage et retrait selon l'âge saisi ; pour le retrait, section en T de même inertie que celle du fabricant ; charge d'une machine considérée comme permanente ; v<sub>min</sub> à sa valeur recommandée. Mfi,qp est défini par le document KP1 (p. 13), qui s'en sert pour fixer ses portées limites.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_poutrelles} résultats sont comparés à ceux des programmes du guide. L'écart le plus grand est de {exemple:e_poutrelles} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Comment est défini le taux de travail ?

C'est le rapport entre l'effet de calcul des actions et la résistance de calcul correspondante, E<sub>d</sub> / R<sub>d</sub>. La vérification est satisfaite si ce rapport est inférieur ou égal à 1. Pour une flèche, c'est la valeur calculée divisée par la valeur limite. Entre 0,85 et 1, la page signale une marge faible : ce seuil est propre à cette page, l'Eurocode n'en fixe pas.

### Peut-on faire un essai de chargement ?

Non, pas pour décider. Une poutrelle précontrainte n'a en général pas de cadres. Si elle casse près de l'appui, elle casse d'un coup, sans grande flèche pour prévenir.
