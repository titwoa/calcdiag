---
onglet: "Portance"
titre: "Portance du sol"
normes: "NF P94-261"
chapeau: "Ce que le sol peut porter sous une semelle, d'après un essai fait sur place."
groupes: { geometrie: "Surface d'appui", sol: "Essai de sol", charge: "Charge sur le sol" }
unites: { rect: "kN d'exploitation", filante: "kN/m d'exploitation" }
champs:
  B: "Largeur B"
  L: "Longueur L"
  D: "Profondeur sous le sol fini"
  NG: "Effort permanent, semelle et terres comprises"
  NQ: "Effort d'exploitation"
  psi2: "Part de longue durée ψ₂, pour l'enfoncement"
aides:
  geometrie: "Profondeur : du sol le plus bas autour de la semelle jusqu'à son dessous. Le plus petit des deux côtés compte comme largeur."
  sol: "Une valeur par défaut n'a aucun sens pour un vrai sol : remplacez-la par un essai."
  charge: "Charges réelles, non majorées. Sous un mur : par mètre de mur."
listes:
  forme: { titre: "Forme", v_rect: "Semelle isolée, carrée ou rectangulaire", v_filante: "Semelle filante, sous un mur" }
vues:
  coupe:
    titre: "Coupe"
    texte: "En ocre : le sol que la semelle sollicite le plus, jusqu'à environ une fois et demie sa largeur. L'essai doit descendre au moins jusque-là."
  sol:
    titre: "Ce que le sol peut porter"
    texte: "De l'essai à la pression admissible, puis la pression réelle, à la même échelle."
  largeurs:
    titre: "Et avec une autre largeur ?"
    texte: "Même charge, même sol, mêmes proportions. Le poids d'une semelle plus grande n'est pas ajouté."
    B: "Largeur B"
    p: "Pression réelle"
    adm: "Admissible"
    taux: "Taux"
    w: "Tassement"
    releve: "relevée"
    mini: "la plus petite qui convient"
    note: "Une semelle plus large baisse la pression, mais sollicite le sol plus profondément."
    aucune: "Même une semelle de 20 m de large ne suffirait pas : le sol ou la charge sont à revoir."
reporter:
  bouton: "Utiliser ce sol dans tous les onglets"
  fait: "C'est fait : les onglets Dallage, Semelle isolée et Semelle filante reprennent ces valeurs, sauf celles que vous y avez changées vous-même."
resume:
  dims: "Surface d'appui"
  pression: "Pression / admissible"
  tassement: "Tassement"
  utile: "Largeur nécessaire"
verifs:
  S: "Portance du sol, charges réelles | ELS, NF P94-261"
  U: "Portance du sol, charges majorées | ELU, NF P94-261"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
calcul_note: "Semelle rigide, horizontale, charge centrée. Entre parenthèses, le tableau ou l'annexe de la NF P94-261."
calcul:
  t1: "1. La pression sous la semelle"
  reelle: "Pression réelle"
  majoree: "Pression majorée"
  t3: "3. Largeur nécessaire"
  largeur: "Largeur minimale"
  impossible: "aucune largeur ne convient"
guide:
  - "{renvoi:ch-dal-portance} : la portance, pas à pas"
  - "{renvoi:f-mat-report} : reporter un essai"
---

Tout ce que porte un bâtiment finit dans le sol. La portance est la pression que le sol accepte sous une semelle, sans rompre et sans trop s'enfoncer. Elle ne se devine pas : elle se déduit d'un essai fait sur place, et elle dépend aussi de la largeur et de la profondeur de la semelle.

Cette page étudie le sol seul. Le béton et les aciers se vérifient dans les onglets Semelle isolée et Semelle filante, qui peuvent reprendre le sol saisi ici.

## Le calcul, pas à pas

Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ».

### 1. La pression sous la semelle

La charge se répartit sur toute la surface. On la calcule deux fois : telle qu'elle est (ELS), puis majorée (ELU).

[formule] Pression réelle | p = (N<sub>G</sub> + N<sub>Q</sub>) / (B L)

[formule] Pression majorée | p<sub>u</sub> = (1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>) / (B L)

[exemple] p = (87 + 27) / (1,20 × 1,20) = **{exemple:sl_p} kPa** ; p<sub>u</sub> = {exemple:sl_pu} kPa.

### 2. Ce que le sol accepte

Le pressiomètre gonfle une sonde dans un forage et donne la pression limite pl*. On en déduit la pression qui ferait rompre le sol sous la semelle, puis on applique une sécurité.

[formule] Facteur de portance (tableau 11) | k<sub>p</sub>, selon la nature du sol, la forme de la semelle et sa profondeur

[formule] Pression de rupture | q<sub>net</sub> = k<sub>p</sub> × pl*

[formule] Poids des terres à côté de la semelle | q<sub>0</sub> = 18 × profondeur

[formule] Pression admissible, avec le poids des terres | q<sub>net</sub> / (1,2 × 2,3) + q<sub>0</sub>

[exemple] q<sub>net</sub> = {exemple:sl_kp} × 300 = {exemple:sl_qn} kPa ; pression admissible : {exemple:sl_qn} / 2,76 + {exemple:sl_q0} = **{exemple:sl_ad} kPa**.

[formule] Sol, charges réelles (ELS) | (p − q<sub>0</sub>) / (q<sub>net</sub> / 2,76)

[formule] Sol, charges majorées (ELU) | (p<sub>u</sub> − q<sub>0</sub>) / (q<sub>net</sub> / 1,68)

[exemple] Taux de **{exemple:sl_tS}** sous charges réelles et de **{exemple:sl_tU}** sous charges majorées.

[voir] Au centre : « Ce que le sol peut porter ».

### 3. De combien s'enfonce-t-il ?

Un sol peut tenir sans rompre et s'enfoncer trop. Seule compte ici la charge qui reste longtemps. La formule de Ménard emploie le module E<sub>M</sub>, mesuré par le même essai, et un coefficient α : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave.

[formule] Enfoncement (Ménard, annexe H) | s = α λ<sub>c</sub> B q / (9 E<sub>M</sub>) + 2 B<sub>0</sub> q (λ<sub>d</sub> B / B<sub>0</sub>)<sup>α</sup> / (9 E<sub>M</sub>), avec q = (N<sub>G</sub> + ψ<sub>2</sub> N<sub>Q</sub>) / (B L) − q<sub>0</sub> et B<sub>0</sub> = 0,60 m

[exemple] Enfoncement calculé : **{exemple:sl_w} mm**, à long terme.

La page signale plus de 10 mm. C'est un repère : ce qui casse un bâtiment, c'est surtout la différence entre deux appuis voisins.

### 4. Quelle largeur faudrait-il ?

[formule] Largeur minimale | la plus petite largeur B, à mêmes proportions, dont les deux taux restent sous 1

[exemple] {exemple:sl_B} m suffiraient, pour 1,20 m relevés.

[voir] Au centre : « Et avec une autre largeur ? ».

## Cas particuliers

### Quel essai utiliser ?

| Ce que l'on a | Ce que vaut le verdict |
|---|---|
| Essai au pressiomètre | Bon, si l'essai est proche et à la bonne profondeur |
| Pénétromètre (Panda, DPL), calé sur un pressiomètre : pl* = qd / β | Moyen : tout dépend du calage β |
| Pression admissible écrite dans une étude de sol | Bon, si l'étude concerne cet ouvrage et cette largeur |

### Quand demander un essai

Entrez avec ± la valeur la plus basse, puis la plus haute que le sol peut avoir, d'après une ancienne étude, un forage voisin ([InfoTerre](https://infoterre.brgm.fr), sans frais) ou une fouille. Si la réponse est la même aux deux bouts, un essai de plus n'y changerait rien. Si elle bascule, demandez l'essai au pied de cet appui, et pas une campagne générale. Cette fourchette aide à décider d'un essai ; elle ne le remplace pas pour une charge nouvelle.

### La terre autour de la semelle

Une semelle enterrée porte mieux, car la terre voisine s'oppose au soulèvement. La page ne compte cette aide que si vous choisissez « restera en place, jamais remuée ». Une tranchée la supprime.

### Un dallage

Un dallage ne se juge pas avec cette page : il répartit la charge sur le sol par sa raideur. Voir l'onglet Dallage, qui reprend le module E<sub>M</sub>.

## Ce qu'il faut relever avec soin

- **La largeur et la profondeur** de la semelle, par une fouille. Un ingénieur doit dire où et jusqu'où creuser : une fouille mal placée affaiblit l'appui.
- **L'essai**, au pied de l'appui étudié, jusqu'à une fois et demie la largeur sous la semelle.
- **L'eau** : son niveau, et la saison du relevé.

La page [Mesurer](lien:mesurer) dit à quoi sert chaque essai, et quand il est inutile.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Sol connu par un seul essai, ou mal calé | Compléter la reconnaissance du sol |
| Pression trop forte | Alléger l'appui ; élargir la semelle ; reprise en sous-œuvre |
| Enfoncement trop fort | Avis d'un géotechnicien |

## Ce que cette page ne vérifie pas

- Une charge inclinée ou décalée, le glissement, le voisinage d'une pente ou d'une fouille.
- Plusieurs couches de sol différentes : la page suppose un sol homogène.
- La nappe d'eau, le gel, le retrait-gonflement des argiles.
- La différence d'enfoncement entre deux appuis.

Hypothèses : terres à 18 kN/m³ ; sécurités de 1,2 × 2,3 (ELS) et 1,2 × 1,4 (ELU). Source : NF P94-261, lue dans le guide du Cerema sur les fondations superficielles (décembre 2015).

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_portance} résultats sont comparés à ceux des onglets de semelles et du programme du guide. L'écart le plus grand est de {exemple:e_portance} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Je n'ai aucun essai de sol. Que puis-je faire ?

Lisez la valeur minimale de pl* affichée sous le schéma : c'est ce que l'essai devra trouver. La page ne peut pas conclure sans essai.

### Pourquoi une valeur « par nature de sol » ne suffit-elle pas ?

Deux argiles de même aspect peuvent avoir des résistances très différentes, selon leur teneur en eau et leur histoire. La nature du sol sert ici à choisir le facteur de portance, jamais à deviner la résistance.
