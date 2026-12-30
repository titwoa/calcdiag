---
onglet: "Plancher complet"
titre: "Plancher en bois : solives, poutre et appuis"
normes: "Eurocode 0 (EN 1990) ; Eurocode 5 (EN 1995-1-1) ; Eurocode 6 (EN 1996-1-1)"
chapeau: "Un plancher en bois tient-il de bout en bout : les solives, la poutre qui les porte, leurs appuis, et le mur ?"
groupes: { solives: "Solives", poutre: "Poutre qui porte les solives", appui: "Mur sous la poutre", charge: "Charge à étudier", souplesse: "Vibrations sous les pas", etat: "État relevé", fleches: "Limites de flèche" }
unites: { repartie: "kN/m²" }
parties: { solive: "Solives", poutre: "Poutre", mur: "Mur", vibrations: "Vibrations" }
champs:
  Ls: "Portée des solives"
  es: "Écart entre solives, d'axe en axe"
  bs: "Largeur des solives"
  hs: "Hauteur des solives"
  las: "Appui des solives sur le mur"
  hent: "Solives entaillées à l'appui : hauteur gardée, ou 0"
  xent: "De l'appui au bord de l'entaille"
  Lp: "Portée de la poutre"
  bp: "Largeur de la poutre"
  hp: "Hauteur de la poutre"
  lap: "Appui de la poutre sur le mur"
  fk: "Résistance de la maçonnerie fk"
  gM: "Coefficient de sécurité γM"
  g: "Charge permanente, hors poids du bois porteur"
  q: "Charge d'exploitation"
  psi2: "Part de longue durée ψ₂"
  ep: "Épaisseur des planches ou du panneau"
  Ep: "Module E des planches, en travers des solives"
  B: "Largeur du plancher"
  aw: "Souplesse admise a"
  pa: "Bois attaqué, par face"
  lI: "Flèche instantanée : portée divisée par"
  lF: "Flèche finale : portée divisée par"
aides:
  solives: "Mesurer plusieurs solives, et garder la plus faible et la plus écartée. Entaille : la solive est coupée en bas, au droit de son appui."
  poutre: "Sans poutre, les solives vont de mur à mur. Filantes : d'un seul tenant sur la poutre. Coupées : deux solives bout à bout, ou côte à côte."
  appui: "La résistance fk se calcule dans la page Mur. La valeur affichée au départ n'est qu'un exemple ; un mur en moellons peut être bien plus faible."
  charge: "Permanente : planches, chape, plafond, cloisons. Le poids des solives et de la poutre est ajouté par le calcul."
  souplesse: "a : flèche sous 1 kN posé au milieu. Petite, le plancher est raide. L'Eurocode 5 laisse le choix entre 0,5 et 4 mm par kN. Si les planches ne sont pas clouées sur chaque solive, saisir le module le plus bas."
  etat: "Épaisseur de bois mou ou mangé, sur chaque face, sondée au poinçon."
  fleches: "L'Eurocode 5 conseille L/300 à L/500 pour la flèche instantanée, et L/150 à L/300 pour la flèche finale (tableau 7.2)."
listes:
  complet: { titre: "Une poutre porte-t-elle les solives ?", v_oui: "Oui", v_non: "Non : solives de mur à mur" }
  cotes: { titre: "Solives posées sur la poutre", v_2: "Des deux côtés", v_1: "D'un seul côté" }
  pose: { titre: "Solives au-dessus de la poutre", v_coupees: "Coupées : deux pièces", v_filantes: "Filantes : une seule pièce" }
  boisS: { titre: "Bois des solives", v_C18: "C18, résineux courant", v_C24: "C24, bon résineux", v_D24: "D24, chêne courant" }
  boisP: { titre: "Bois de la poutre", v_C18: "C18, résineux courant", v_C24: "C24, bon résineux", v_D24: "D24, chêne courant" }
  service: { titre: "Milieu", v_1: "Local chauffé (classe 1)", v_2: "Abri non chauffé (classe 2)", v_3: "Bois exposé à l'eau (classe 3)" }
  duree: { titre: "Usage du plancher", v_moyen: "Logement, bureau (moyen terme)", v_court: "Charge brève (court terme)", v_long: "Stockage (long terme)" }
  sous: { titre: "Appui de la poutre", v_mur: "Un mur en maçonnerie", v_autre: "Un poteau ou autre : non vérifié ici" }
  vib: { titre: "Vérifier les vibrations", v_oui: "Oui : logement ou bureau", v_non: "Non : grenier, réserve" }
vues:
  ouvrage:
    titre: "L'ouvrage étudié"
    texte: "Vérifiez que ces coupes ressemblent à ce que vous avez relevé."
  dessus:
    titre: "Le plancher vu de dessus"
    texte: "À l'échelle. En bleu, la bande de plancher que porte la poutre."
    solive: "solives {b} × {h} cm, tous les {e} cm"
    poutre: "poutre {b} × {h} cm"
    bande: "bande portée : {b} m"
    mur: "murs"
  coupe:
    titre: "L'appui des solives"
    texte: "Coupe à l'échelle. Cotes en cm."
    reaction: "{r} kN par solive (ELU)"
    entaille: "Solives entaillées : cisaillement réduit par kv = {k}"
    pleine: "Solives sans entaille à l'appui"
  efforts:
    titre: "Ce que subit la pièce principale"
    texte: "Moments et tranchants majorés (ELU) ; flèche finale."
    poutre: "Poutre, portée {L} m"
    solive: "Solive, portée {L} m"
resume:
  solive: "Solives, taux"
  poutre: "Poutre, taux"
  vibrations: "Fréquence ; souplesse"
  elancement: "Portée / hauteur"
verifs:
  sM: "Flexion | 6.1.6"
  sV: "Cisaillement | 6.1.7"
  sR: "Appui sur le mur | 6.1.5"
  sN: "Cisaillement dans l'entaille | 6.5.2"
  sP: "Appui sur la poutre | 6.1.5"
  sI: "Flèche instantanée | 7.2"
  sF: "Flèche finale | 7.2"
  pM: "Flexion | 6.1.6"
  pV: "Cisaillement | 6.1.7"
  pR: "Appui sur le mur | 6.1.5"
  pC: "Écrasement sous les solives | 6.1.5"
  pI: "Flèche instantanée | 7.2"
  pF: "Flèche finale | 7.2"
  mA: "Mur sous la poutre | EC6, 6.1.3"
  vF: "Fréquence, au moins 8 Hz | 7.3.3 (1)"
  vW: "Souplesse sous 1 kN | 7.3.3 (2)"
  vV: "Vitesse après un choc | 7.3.3 (2)"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  entaille: "La hauteur gardée à l'entaille doit être plus petite que celle de la solive."
  entraxe: "L'écart entre solives doit dépasser leur largeur."
  rongee: "Il ne reste presque plus de bois sain : la pièce n'est pas calculable."
  lent: "Plancher à moins de 8 Hz : l'Eurocode 5 (7.3.3 (1)) demande une étude particulière. Les deux autres critères de vibration ne suffisent pas."
  filante: "Solives filantes : la poutre reçoit 25 % de plus que la moitié de chaque travée. La flèche des solives est comptée comme sur deux appuis : c'est prudent."
  rares: "Moins de cinq solives sur la poutre : la charge n'est plus vraiment répartie. Vérifier la poutre avec la page Poutre, solive, en charges concentrées."
  deverse: "Poutre haute et étroite : elle peut basculer sur le côté si les solives ne la tiennent pas. Le déversement n'est pas calculé."
  attaque: "Bois attaqué : l'épaisseur saisie est retirée sur les quatre faces. Chercher la cause, l'eau le plus souvent."
  humide: "Bois exposé à l'eau : l'Eurocode réduit sa résistance, mais la pourriture n'est pas calculée."
  entaille_note: "Entaille : elle peut faire fendre la solive dans sa longueur. Chercher une fissure horizontale à l'angle de l'entaille."
  etroit: "Plancher plus étroit que la portée des solives : la formule de la vitesse est écrite pour des planchers portés sur quatre côtés. À lire avec prudence."
calcul_note: "Entre parenthèses, l'article de l'EN 1995-1-1. Charges permanentes majorées par 1,35, charge d'exploitation par 1,5."
calcul:
  t1: "1. Une solive (6.1)"
  kmod: "Durée de la charge et milieu"
  part: "Charge permanente, poids propre compris"
  charge: "Charge majorée"
  moment: "Moment maximal"
  flexion: "Flexion"
  cisaillement: "Cisaillement"
  appui: "Appui sur le mur"
  fleches: "Flèches"
  entaille: "Cisaillement dans l'entaille"
  t2: "2. La poutre"
  bande: "Largeur de plancher portée"
  part_poutre: "Charge permanente de la poutre"
  t3: "3. Les contacts et le mur"
  contact_solive: "Solive écrasée sur la poutre"
  contact_poutre: "Poutre écrasée sous la solive"
  mur: "Mur sous la poutre"
  t4: "4. Les vibrations (7.3.3)"
  masse: "Masse du plancher vide"
  raideurs: "Raideurs, le long et en travers des solives"
  frequence: "Première fréquence"
  fleche_kn: "Flèche sous 1 kN"
  fleche_kn_methode: "plaque raide dans les deux sens, sans dépasser une solive seule"
  modes: "Nombre de modes sous 40 Hz"
  vitesse: "Vitesse après un choc"
  vitesse_limite: "Vitesse admise"
guide:
  - "{renvoi:ch-bois-renforts} : les renforts d'une poutre en bois"
  - "{renvoi:f-bois-resistance} : les résistances du bois"
---

Un plancher ancien cède rarement où on l'attend. Une solive peut être assez forte et son appui trop court. Une poutre peut porter les solives, mais écraser le mur.

La page suit la charge de haut en bas : les solives, la poutre, leurs contacts, puis le mur. Elle vérifie aussi que le plancher ne tremble pas trop sous les pas.

## Le calcul, pas à pas

Les nombres sont ceux de l'exemple affiché à l'ouverture. Les vôtres sont dans « Note de calcul ».

### 1. Les solives

Chaque solive porte la bande de plancher qui l'entoure.

[formule] Moment maximal | M<sub>Ed</sub> = (1,35 g + 1,5 q) L² / 8

[exemple] M<sub>Ed</sub> = {exemple:pb_M} kN·m. Taux en flexion : **{exemple:pb_sM}** ; flèche finale : {exemple:pb_sF}.

### 2. Une solive entaillée

Pour loger une solive, on la coupe parfois en bas, au bout. Le bois travaille alors en traction en travers des fibres, et se fend.

[formule] Cisaillement dans l'entaille | τ<sub>d</sub> ≤ k<sub>v</sub> f<sub>v,d</sub>, avec k<sub>v</sub> = 5 / (√h (√(α (1 − α)) + 0,8 (x / h) √(1 / α − α²))) et α = h<sub>ef</sub> / h

[exemple] En gardant 14 cm sur 20 : k<sub>v</sub> = {exemple:pb_kv}. Le taux de cisaillement passe de {exemple:pb_sV} à **{exemple:pb_sN}**.

### 3. La poutre

[formule] Largeur de plancher portée | la moitié de la portée des solives, de chaque côté

[exemple] Bande de {exemple:pb_B} m. Taux en flexion : **{exemple:pb_pM}** ; flèche finale : {exemple:pb_pF}.

Des solives d'un seul tenant chargent plus la poutre : 25 % de plus, à cause de leur continuité.

### 4. Les contacts et le mur

Le bois est tendre en travers de ses fibres. On vérifie les deux pièces : la solive qui s'écrase sur la poutre, et la poutre qui s'écrase sous la solive.

[formule] Mur sous la poutre | V<sub>Ed</sub> / (b<sub>p</sub> a<sub>p</sub>) ≤ f<sub>k</sub> / γ<sub>M</sub>

[exemple] Mur : taux **{exemple:pb_mA}**.

### 5. Les vibrations

Un plancher assez solide peut rester désagréable. L'Eurocode 5 demande trois choses, plancher vide : une fréquence de plus de 8 Hz, une petite flèche sous 1 kN, et une vitesse limitée après un choc.

[formule] Première fréquence | f<sub>1</sub> = π / (2 L²) √((EI)<sub>ℓ</sub> / m)

[exemple] f<sub>1</sub> = {exemple:pb_f1} Hz ; flèche sous 1 kN : {exemple:pb_w} mm, pour 2 admis.

## Cas particuliers

### Pas de poutre

Choisissez « Non : solives de mur à mur ». Seules les solives, et leurs vibrations, sont vérifiées.

### Des solives sur une poutre en acier

Vérifiez les solives ici, sans poutre. Puis reportez leur charge dans la page Poutre en profilé.

### Moins de 8 Hz

L'Eurocode renvoie à une étude particulière. La page le signale comme un dépassement, car elle ne sait pas la faire.

## Ce qu'il faut relever avec soin

- **Les bouts des solives et de la poutre**, dans le mur : c'est là que le bois pourrit.
- **Les entailles** : hauteur gardée, fissure horizontale à l'angle.
- **L'écart entre les solives**, et leur plus petite section.
- **Les solives filantes ou coupées** au-dessus de la poutre.
- **Le mur sous la poutre** : pierre d'appui, fissures, vide derrière l'enduit.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Solives, flexion ou flèche | Moins de charge ; solives ajoutées entre les anciennes ; solives doublées |
| Entaille | Étrier ou sabot qui reprend toute la hauteur ; vis de renfort en travers, à calculer |
| Appui trop court | Lambourde ou sabot contre le mur |
| Poutre | Poteau intermédiaire ; poutre moisée, voir la page [{onglet:solive}](lien:solive) |
| Mur sous la poutre | Pierre ou plaque d'appui plus large ; voir la page [{onglet:mur}](lien:mur) |
| Vibrations | Planches vissées sur chaque solive ; entretoises ; panneau ajouté ; portée réduite |

## Ce que cette page ne vérifie pas

- Le déversement de la poutre, si les solives ne la tiennent pas.
- Les charges concentrées : poêle, baignoire, cloison lourde posée sur une solive.
- Les sabots, étriers, tenons et mortaises, clous et vis.
- Le mur sous toute sa charge : seul l'écrasement local sous la poutre est vérifié.
- L'attaque du bois par les insectes et les champignons, autrement que par l'épaisseur saisie.
- Le plancher comme contreventement du bâtiment, le feu et le séisme.

Hypothèses : pièces sur appuis simples ; solives assez nombreuses pour charger la poutre comme une charge répartie ; bois sec à la pose ; amortissement de 1 % pour les vibrations. La flèche sous 1 kN n'a pas de formule dans l'Eurocode 5 : la page prend une plaque raide dans les deux sens, sans dépasser la flèche d'une solive seule. C'est un choix du site.

Sources : EN 1995-1-1:2004+A1:2008, lue en anglais avec ses valeurs conseillées, figure 7.2 comprise ; annexe nationale non lue. Elle peut changer les limites de flèche et de vibration.

## Comment ce calcul est contrôlé

{exemple:n_plancherbois} résultats sont comparés à un second programme, écrit à part. L'écart le plus grand est de {exemple:e_plancherbois} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Pourquoi mon plancher tremble-t-il, alors qu'il tient ?

La solidité et le confort sont deux questions. Des solives longues et souples peuvent porter la charge et vibrer à chaque pas. Regardez la ligne « Souplesse sous 1 kN ».

### Quelle valeur choisir pour la souplesse a ?

2 mm par kN est une valeur moyenne. Prenez 1 pour un plancher de qualité, et jusqu'à 4 si l'usage accepte un plancher souple.
