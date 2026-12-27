---
onglet: "Descente de charges"
titre: "Descente de charges"
normes: "cumul de charges non pondérées ; chaque élément suit les normes de son propre onglet"
chapeau: "La charge descend du plancher au sol. Cette page la suit, additionne, et montre l'élément le plus faible."
groupes: { niveaux: "Chemin de la charge", toiture: "Ce qui s'ajoute", mur: "Le mur" }
champs:
  n: "Planchers portés, tous semblables"
  cont: "Majoration de continuité"
  gt: "Toiture : poids"
  qt: "Toiture : neige ou entretien"
  plus: "Autre charge permanente sur le poteau"
  plusm: "Autre charge permanente sur le mur"
  p0q: "ψ₀ des planchers"
  p0n: "ψ₀ de la toiture"
  hm: "Hauteur du mur, par étage"
  gm: "Poids du mur, par m² de face"
  cb: "De la charge au bout du mur"
aides:
  niveaux: "Le plancher et sa charge viennent de l'onglet Plancher dalle pleine ou Poutrelles-hourdis. Majoration : 1 si les poutres sont coupées sur le poteau ; 1,25 pour une poutre continue à deux travées égales, sur l'appui du milieu."
  toiture: "0 si le poteau ou le mur ne porte pas la toiture. ψ₀ (EN 1990, tableau A1.1) : 0,7 pour l'habitation, les bureaux, le public et les commerces, 1 pour le stockage ; neige : 0,5 jusqu'à 1 000 m d'altitude, 0,7 au-dessus ; entretien seul : 0."
  mur: "Ordre de grandeur, à recalculer d'après votre mur : l'épaisseur en m, multipliée par le poids du matériau en kN/m³ (béton armé : 25)."
listes:
  cumul: { titre: "Planchers et toiture chargés en même temps", v_entier: "Tout en entier (prudent)", v_psi0: "Une charge entière, l'autre réduite par ψ₀" }
  chaine: { titre: "Par où descend la charge ?", v_poteau: "Dalle, poutre, poteau, semelle isolée", v_mur: "Poutrelles, mur, semelle filante" }
  place: { titre: "Place du poteau", v_interieur: "À l'intérieur", v_rive_dalle: "En rive, au bout de la dalle", v_rive_poutre: "En rive, au bout de la poutre", v_angle: "Dans un angle" }
  noeud: { titre: "Moment transmis par la poutre au poteau", v_rive: "Seulement en rive de poutre ou dans un angle", v_toujours: "Toujours (prudent, comme dans le guide)", v_jamais: "Aucun : poutre simplement posée" }
  cotes: { titre: "Le mur porte le plancher", v_2: "des deux côtés", v_1: "d'un seul côté" }
  mur: { titre: "Nature du mur", v_maconnerie: "Maçonnerie (pierre, brique, blocs)", v_seul: "Béton sans armatures", v_arme: "Béton armé" }
vues:
  chaine:
    titre: "Du plancher au sol"
    texte: "Chaque case reprend un onglet, avec sa charge et son taux. Le cadre épais désigne l'élément le plus faible."
    passe: "{g} {u} permanents, {q} {u} d'exploitation"
    non_calcule: "non vérifié ici"
    faible: "le plus faible"
  niveaux:
    titre: "Cumul, niveau par niveau"
    texte: "Du haut vers le bas ; la dernière ligne est la charge transmise à la semelle ou au poteau étudié."
    niveau: "Niveau"
    G: "G du niveau"
    Q: "Q du niveau"
    cG: "G cumulé"
    cQ: "Q cumulé"
    ELS: "N, ELS"
    ELU: "N<sub>Ed</sub>, ELU"
    toit: "Toiture"
    plancher: "Plancher {i}"
    pied: "pied"
    note: "En {u}. ELS : G + Q. ELU : 1,35 G + 1,5 Q. Les planchers sont supposés identiques ; la charge posée est comptée au plancher le plus bas, et le poids de chaque poteau au niveau qu'il porte. Le poteau étudié n'est pas compris."
  apports:
    titre: "D'où vient la charge"
    texte: "Valeurs réelles, non majorées."
    planchers: "Planchers"
    poutres: "Poutres, sous la dalle"
    mur: "Mur"
    toit: "Toiture"
    dessus: "Poteaux des étages au-dessus"
    etalee: "Charge répartie des planchers"
    neige: "Neige ou entretien"
    posee: "Machine, pied ou îlot"
    permanent: "permanent"
    exploitation: "exploitation"
reporter:
  bouton: "Reporter ces charges dans les onglets"
  fait: "C'est fait : les onglets du bas de la chaîne ont reçu ces charges."
noms: { plancher: "Plancher dalle pleine", poutrelles: "Plancher poutrelles-hourdis", poteau: "Poteau", semelle: "Semelle isolée", filante: "Semelle filante", mur: "Mur et appui de poutre" }
resume:
  ELU: "NEd (ELU)"
  ELS: "N (ELS)"
  G: "G cumulé"
  Q: "Q cumulé"
  surface: "Surface ou largeur portée"
verifs:
  dalle: "Dalle"
  poutre: "Poutre du plancher"
  poteau: "Poteau"
  semelle: "Semelle, béton et aciers"
  sol: "Sol sous la semelle"
  poutrelle: "Poutrelle"
  mur: "Mur porteur"
  filante: "Semelle filante, béton et aciers"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  impossible: "Le plancher ne peut pas être calculé : ouvrez son onglet et corrigez ses données."
  exemples: "Encore l'exemple imaginaire, pas votre ouvrage : {l}."
  incomplet: "Un élément de la chaîne a des données impossibles : ouvrez son onglet."
  mur: "Un mur en béton n'est pas vérifié ici : ni sa résistance, ni ses ouvertures."
  mur_onglet: "Mur calculé à son étage le plus bas, avec l'épaisseur, la hauteur et la maçonnerie de l'onglet Mur : vérifiez qu'elles s'accordent avec le poids et la hauteur saisis ici."
  etages: "Tous les planchers sont comptés chargés en même temps, sans réduction : c'est prudent. La machine n'est comptée qu'une fois."
calcul_note: "Valeurs réelles, non majorées : chaque onglet applique ensuite ses coefficients 1,35 et 1,5."
calcul:
  surface: "1. La part portée"
  aire: "Surface de plancher portée"
  largeur: "Largeur de plancher portée"
  permanent: "2. Les charges permanentes"
  planchers: "Planchers"
  poutres: "Poutres, sous la dalle"
  mur: "Mur"
  toit: "Toiture"
  dessus: "Poteaux au-dessus"
  total_g: "Total permanent, autres charges comprises"
  exploitation: "3. Les charges d'exploitation"
  etalee: "Charge répartie"
  neige: "Neige ou entretien"
  posee: "Machine, pied ou îlot"
  total_q: "Total d'exploitation"
  moment: "Moment transmis au poteau"
guide:
  - "{renvoi:ch-db-poteaux} : un exemple complet"
  - "{renvoi:ch-db-bilan} : la note de synthèse"
---

Une charge posée sur un plancher ne s'arrête pas au plancher. Elle passe par la poutre, le poteau, la semelle, et finit dans le sol. Si un seul maillon est trop faible, toute la chaîne l'est.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ». L'exemple est un poteau au milieu du bâtiment, sous un seul plancher à dalle pleine.

### 1. La part portée

Chaque poteau porte la moitié de la travée, de chaque côté : un rectangle entier au milieu du bâtiment, la moitié en rive, le quart dans un angle.

[formule] Surface de plancher portée | S = part × e × L<sub>p</sub>, e étant l'écart entre poutres et L<sub>p</sub> leur portée

[exemple] S = 1 × 3 × 7,2 = **{exemple:de_S} m²**.

### 2. Les charges permanentes

Ce sont les charges qui pèsent toujours. On les additionne sur les n planchers portés, sans les majorer.

[formule] Planchers | n × g × S

[formule] Poutres, sous la dalle | n × 25 b (h<sub>p</sub> − h) × L<sub>p</sub>

[formule] Total permanent, autres charges comprises | N<sub>G</sub> = planchers + poutres + toiture + poteaux au-dessus + autres charges

[exemple] Planchers {exemple:de_pl} kN, poutres {exemple:de_po} kN : N<sub>G</sub> = **{exemple:de_G} kN**.

### 3. Les charges d'exploitation

Ce sont celles qui viennent et repartent : personnes, stockage, neige.

[formule] Charge répartie | n × q × S

[formule] Total d'exploitation | N<sub>Q</sub> = charge répartie + neige ou entretien + machine

[exemple] N<sub>Q</sub> = 1 × 2,5 × {exemple:de_S} = **{exemple:de_Q} kN**.

[voir] Au centre : « D'où vient la charge ».

### 4. Du poteau à la semelle

Le poteau reçoit N<sub>G</sub> et N<sub>Q</sub>. La semelle reçoit les mêmes, plus le poids du poteau. Chaque onglet fait ensuite ses propres vérifications et majore lui-même les charges.

### 5. Le maillon le plus faible

La page compare les taux de tous les éléments, du plancher au sol. Le plus élevé décide pour toute la chaîne.

[voir] Au centre : « Du plancher au sol ». Le cadre épais désigne l'élément le plus faible.

## Comment se servir de cette page ?

1. Remplissez d'abord les onglets de votre bâtiment : le plancher, puis le poteau et sa semelle, ou le mur et sa semelle filante.
2. Choisissez ici le chemin de la charge et la place du poteau ou du mur.
3. Lisez le schéma : l'élément au cadre épais décide pour tous les autres.
4. Cliquez sur « Reporter » : les onglets Poteau et Semelle, ou Mur et Semelle filante, reçoivent les charges, marquées « descente de charges ». Vous n'avez rien à recopier.

## Cas particuliers

### Une poutre continue

Une poutre continue sur plusieurs appuis charge davantage l'appui du milieu : 25 % de plus pour deux travées égales. C'est le rôle de la majoration, qui multiplie les planchers, les poutres et la charge répartie.

### Une machine

Une machine se répartit entre les quatre poteaux voisins, selon sa distance à chacun. La page prend le poteau le plus chargé, avec la machine là où vous l'avez placée dans l'onglet du plancher. Au pire, elle est posée juste au-dessus d'un poteau, qui prend alors presque tout.

### Un poteau de rive ou d'angle

En bâtiment, un poteau intérieur est compté chargé au milieu : la page ne lui donne aucun moment. En rive de poutre ou dans un angle, la poutre coulée avec le poteau le pousse d'un seul côté : la page compte 15 % du moment au milieu de la poutre. C'est un ordre de grandeur. Le guide applique ces 15 % à tous les poteaux, par prudence : choisissez « Toujours » pour faire de même, surtout si une machine lourde charge une seule travée.

[formule] Moment transmis au poteau | M = 0,15 × moment au milieu de la poutre

### Un mur au lieu d'un poteau

Un mur porte la moitié de la portée des poutrelles, d'un côté ou des deux. Le calcul se fait par mètre de mur.

[formule] Largeur de plancher portée | portée / 2, de chaque côté qui s'appuie

[formule] Mur | n × hauteur × poids du mur au m²

Un mur en pierre ou en brique est vérifié à son étage le plus bas, avec les dimensions de l'onglet Mur. S'il porte des planchers des deux côtés, la page place la charge d'un seul côté hors de l'axe du mur, et l'autre au milieu : c'est prudent.

Une machine ou un îlot appuie sur un bout de mur seulement. La charge s'étale en descendant, comme dans l'onglet Semelle filante : à 30° de la verticale dans un mur en béton armé, à 1 de côté pour 3 de hauteur sans armatures. En maçonnerie, les 30° ne sont comptés que sur la moitié haute du mur : c'est la hauteur pour laquelle l'Eurocode 6 (6.1.3) les donne. Près d'un bout de mur, la longueur est limitée à deux fois la distance au bout.

## Ce que cette page ne fait pas

- Elle suppose tous les étages identiques. Sinon, ajoutez la différence dans « Autre charge permanente ».
- Elle ne vérifie pas un mur en béton.
- Elle ne vérifie pas l'écrasement de la maçonnerie sous une poutrelle : une charge posée est comptée déjà étalée.
- Elle ne compte ni le vent, ni le séisme.
- Elle ne reprend pas les doutes des autres onglets : chacun garde les siens, réunis dans le tableau de la page Relevé.

## Questions fréquentes

### Mon plancher passe, mais pas la semelle. Que faire ?

La charge admise est celle de la semelle. Allégez, déplacez la charge vers un autre appui, ou faites étudier un renfort de la fondation.
