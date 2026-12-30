---
onglet: "Poutre continue"
titre: "Poutre en acier continue"
normes: "Eurocode 0 (EN 1990) ; Eurocode 3 (EN 1993-1-1 et EN 1993-1-5)"
chapeau: "Un profilé d'une seule pièce sur trois, quatre ou cinq appuis : le moment se partage entre les travées et les appuis."
groupes: { travees: "Travées", profil: "Profilé", appuis: "Appuis et maintien", charge: "Charge à étudier", fleches: "Limites de flèche" }
unites: { repartie: "kN/m" }
champs:
  L1: "Travée 1"
  L2: "Travée 2"
  L3: "Travée 3"
  L4: "Travée 4"
  h: "Hauteur h"
  b: "Largeur b"
  tw: "Âme tw"
  tf: "Semelle tf"
  r: "Congé r"
  fy: "Limite d'élasticité fy"
  pe: "Épaisseur perdue par la rouille, par face"
  la: "Longueur d'appui aux deux bouts"
  li: "Longueur d'appui au milieu"
  Lb: "Semelle du bas : écart entre points tenus, ou 0"
  g: "Charge permanente, hors poids du profilé"
  q: "Charge d'exploitation"
  lT: "Flèche totale : portée divisée par"
  lA: "Flèche ajoutée : portée divisée par"
aides:
  profil: "Choisir le profilé remplit ses cotes. Sur place, mesurer h, b et l'épaisseur de la semelle au pied à coulisse."
  appuis: "Près d'un appui du milieu, c'est la semelle du bas qui est comprimée : le plancher posé dessus ne la tient pas. 0 : elle n'est tenue qu'aux appuis."
  charge: "Les mêmes charges sur toutes les travées. L'exploitation est placée sur certaines travées ou sur toutes : la page essaie tout."
  fleches: "L'Eurocode 3 laisse ces limites au projet (7.2.1)."
listes:
  nt: { titre: "Nombre de travées", v_2: "Deux", v_3: "Trois", v_4: "Quatre" }
  haute: { titre: "Semelle du haut tenue sur le côté", v_oui: "Oui, par le plancher, partout", v_non: "Non, aux appuis seulement" }
vues:
  ouvrage:
    titre: "L'ouvrage étudié"
    texte: "Vérifiez que ces coupes ressemblent à ce que vous avez relevé."
    note: "Le plancher porté est dessiné sans préciser son type : dalle, voûtains, bois ou bac acier."
  elev:
    titre: "La poutre et ses appuis"
    texte: "Le cas de charge qui décide de la flexion."
    charges: "g = {g} kN/m ; q = {q} kN/m"
    chargees: "travées chargées par l'exploitation"
    critique: "section la plus sollicitée en flexion"
    reactions: "réactions maximales, majorées"
  enveloppe:
    titre: "Moments, tous cas réunis"
    texte: "En kN·m, majorés. Vers le bas : la travée ; vers le haut : les appuis."
    resist: "résistant en travée : {m}"
    resist_haut: "résistant sur appui : {m}"
    combien: "{n} combinaisons de charge essayées"
  coupe:
    titre: "Section"
    texte: "Cotes en mm, rouille déduite."
    nom: "{n} ; fy = {f} MPa ; classe {c}"
resume:
  profil: "Profilé"
  elancement: "Plus grande portée / hauteur"
  appui: "Moment sur appui / résistant"
  travee: "Moment en travée / résistant"
  fleche: "Flèche totale"
verifs:
  M: "Flexion | 6.2.5 et 6.2.8"
  V: "Effort tranchant | 6.2.6"
  D: "Déversement en travée | 6.3.2.2"
  B: "Déversement près des appuis | 6.3.2.2"
  R: "Âme sur les appuis de bout | EC3-1-5, 6"
  W: "Âme sur les appuis du milieu | EC3-1-5, 6"
  I: "Âme : réaction et moment ensemble | EC3-1-5, 7.2"
  F: "Flèche totale | 7.2.1"
  A: "Flèche ajoutée par la charge | 7.2.1"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  cotes: "Cotes de profilé impossibles : vérifiez h, b, tw, tf, r et la rouille."
  classe4: "Section de classe 4 : elle se voile avant d'atteindre sa limite. Hors du domaine de cette page."
  tenue: "Semelle du haut supposée tenue par le plancher. Un simple contact ne suffit pas : il faut des fixations, ou des solives attachées."
  deverse: "Près des appuis, la semelle du bas n'est pas tenue : la résistance baisse de {p} %. Tenir la semelle du bas près des appuis."
  souleve: "Un appui se soulève de {r} kN quand les travées voisines sont chargées : il faut une attache vers le bas. Résultat non vérifié sans elle."
  rouille: "Rouille : {p} mm retirés sur chaque face."
  raidisseur: "L'âme cède sur un appui : des raidisseurs soudés règlent souvent la question."
  continuite: "La poutre doit être d'une seule pièce au-dessus des appuis du milieu. Un joint à cet endroit change tout : la calculer alors travée par travée."
calcul_note: "Entre parenthèses, l'article de l'EN 1993-1-1. Efforts calculés dans le domaine élastique. γM0 = γM1 = 1,0, valeurs conseillées."
calcul:
  t1: "1. Efforts"
  poids: "Charge permanente"
  trois_moments: "Équation des trois moments"
  combien: "{n} combinaisons"
  maxi: "le plus grand de toutes les combinaisons"
  moment_travee: "Moment en travée"
  moment_appui: "Moment sur appui"
  reactions: "Réactions, bouts puis milieu"
  cas: "travées chargées : {t} ; permanentes × {g}"
  aucune: "aucune"
  t2: "2. Section (6.2)"
  classe: "Classe de la section"
  resistant: "Moment résistant"
  flexion: "Flexion, avec le tranchant au même endroit"
  effort_tranchant: "Effort tranchant"
  t3: "3. Déversement (6.3.2.2)"
  tenue_haute: "En travée"
  tenue: "semelle du haut tenue"
  deversement_travee: "En travée"
  deversement_appui: "Près des appuis"
  t4: "4. Âme sur les appuis (EN 1993-1-5, 6 et 7.2)"
  ame_rive: "Appuis de bout"
  ame_inter: "Appuis du milieu"
  interaction: "Réaction et moment ensemble"
  t5: "5. Flèches (7.2.1)"
  rigidite: "Raideur"
  totale: "Flèche totale"
  ajoutee: "Flèche ajoutée"
guide:
  - "{renvoi:ch-db-renforts} : les renforts par profilés"
---

Une poutre d'une seule pièce sur plusieurs appuis fléchit moins qu'une suite de poutres courtes. En échange, elle travaille à l'envers au-dessus des appuis du milieu : c'est là qu'elle casse ou se tord en premier.

## Le calcul, pas à pas

Les nombres sont ceux de l'exemple affiché à l'ouverture : deux travées de 5 m. Les vôtres sont dans « Note de calcul ».

### 1. Quelles travées charger ?

Charger tout le plancher n'est pas toujours le pire. Une travée chargée à côté d'une travée vide plie davantage. La page essaie toutes les combinaisons.

[formule] Équation des trois moments | M<sub>i−1</sub> L<sub>i</sub> + 2 M<sub>i</sub> (L<sub>i</sub> + L<sub>i+1</sub>) + M<sub>i+1</sub> L<sub>i+1</sub> = −(p<sub>i</sub> L<sub>i</sub>³ + p<sub>i+1</sub> L<sub>i+1</sub>³) / 4

[exemple] En travée : {exemple:co_pos} kN·m ; sur l'appui : **{exemple:co_neg} kN·m**.

### 2. La section résiste-t-elle ?

[formule] Flexion, avec le tranchant au même endroit | M<sub>Ed</sub> ≤ W<sub>pl</sub> f<sub>y</sub>, résistance réduite si l'effort tranchant dépasse la moitié de sa limite

[exemple] Taux : **{exemple:co_tM}**.

### 3. Se tord-elle sur le côté ?

En travée, la semelle du haut est comprimée : le plancher peut la tenir. Près d'un appui du milieu, c'est la semelle du bas, que rien ne tient d'ordinaire.

[exemple] Près des appuis : taux **{exemple:co_tB}**, pour une semelle du bas libre.

La page suppose un moment uniforme sur toute la longueur libre. C'est prudent, parfois beaucoup.

### 4. L'âme tient-elle sur les appuis ?

La réaction d'un appui du milieu est forte. Elle arrive là où le moment est déjà le plus grand.

[exemple] Âme sur l'appui du milieu : taux **{exemple:co_tW}**.

### 5. Flèches

[exemple] Flèche totale : {exemple:co_w} mm, taux {exemple:co_tF}.

## Cas particuliers

### Un appui qui descend

Un poteau ou un mur qui s'enfonce de quelques millimètres décharge son appui et surcharge les travées. La page ne le compte pas. À étudier si les appuis sont de nature différente.

### Une poutre raboutée

Si l'assemblage est au-dessus d'un appui, il doit reprendre tout le moment. Sinon, la poutre n'est pas continue.

### Un appui qui se soulève

Une travée courte à côté d'une longue peut décoller de son appui. La page le signale.

## Ce qu'il faut relever avec soin

- **La continuité** : le profilé est-il d'une seule pièce au-dessus de chaque appui ?
- **Ce qui tient les semelles**, en haut et en bas.
- **Les longueurs d'appui**, les plaques et les raidisseurs.
- **La rouille**, surtout près des murs.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Déversement près des appuis | Tenir la semelle du bas par des bracons ou des entretoises |
| Âme sur un appui | Raidisseurs soudés ; plaque d'appui plus longue |
| Flexion sur appui | Plats soudés sur les semelles près de l'appui ; moins de charge |
| Flexion ou flèche en travée | Appui intermédiaire ; profilé doublé |

## Ce que cette page ne vérifie pas

- Les charges concentrées et les charges différentes d'une travée à l'autre.
- L'enfoncement d'un appui, et les poutres en porte-à-faux.
- Les raboutages, soudés ou boulonnés : voir la page Assemblages.
- La redistribution plastique des moments, qui donnerait un peu plus de marge.
- Les poteaux et les murs qui reçoivent les réactions.
- Les sections de classe 4, la torsion, la fatigue, le feu et le séisme.

Hypothèses : section constante ; appuis simples, au même niveau ; appuis tenus contre le basculement ; efforts élastiques ; charge permanente à 1,35 ou à 1,0 sur toutes les travées à la fois ; moment uniforme pour le déversement (C<sub>1</sub> = 1).

Sources : EN 1993-1-1:2005 et EN 1993-1-5:2006, lues en anglais avec leurs valeurs conseillées ; annexes nationales non lues. Équation des trois moments : résistance des matériaux.

## Comment ce calcul est contrôlé

{exemple:n_continue} résultats sont comparés à un second programme, écrit à part, qui calcule les efforts par une autre méthode. L'écart le plus grand est de {exemple:e_continue} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Continue ou coupée sur l'appui : que choisir pour un renfort ?

Continue, la flèche est bien plus petite. Mais la réaction du milieu augmente d'un quart, et il faut tenir la semelle du bas. Coupée, elle se pose et se calcule plus simplement.

### Pourquoi le moment sur appui ne dépend-il pas du profilé ?

La section est la même partout : sa raideur se simplifie dans les équations. Un renfort local près de l'appui changerait le partage.
