---
onglet: "Semelle filante"
titre: "Semelle filante"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; NF P94-261 pour le sol"
chapeau: "La bande de béton qui court sous un mur porteur. Tout se compte pour 1 mètre de mur."
groupes: { geometrie: "Géométrie", aciers: "Aciers relevés, en travers du mur", materiaux: "Matériaux", sol: "Portance du sol", etat: "État et passé", charge: "Charge à étudier, par mètre de mur", ponctuelle: "Charge concentrée sur le mur" }
unites: { filante: "kN/m d'exploitation" }
champs:
  B: "Largeur B"
  h: "Épaisseur"
  t: "Épaisseur du mur"
  ht: "Terre au-dessus"
  L: "Longueur du mur"
  ex: "Décalage du mur, depuis le milieu"
  o: "Aciers en travers : Ø"
  eo: "Aciers en travers : espacement"
  d: "Hauteur utile d"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  r: "Aciers rouillés : Ø restant"
  N0: "Charge déjà portée sans désordre"
  NG: "Charge permanente"
  NQ: "Charge d'exploitation"
  PG: "Charge concentrée permanente"
  PQ: "Charge concentrée d'exploitation"
  pa: "Largeur d'appui, le long du mur"
  pH: "Hauteur, de l'appui à la semelle"
  pc: "Distance au bout de mur le plus proche"
  psi2: "Part de longue durée ψ₂, pour l'enfoncement"
aides:
  geometrie: "Mur en limite de propriété : il est souvent au bord de la semelle. Saisir alors son décalage."
  aciers: "Beaucoup de semelles filantes n'ont pas d'acier en travers, ou seulement des barres le long du mur. Celles-ci ne comptent pas ici."
  sol: "Une valeur par défaut n'a aucun sens pour un vrai sol : remplacez-la par un essai. Voir « La portance du sol, en détail », plus bas."
  ponctuelle: "Une poutre ou un poteau posé sur le mur. S'ajoute à la charge par mètre ; 0 s'il n'y en a pas. H : de l'appui à la semelle."
  etat: "Ø restant : 0 si l'acier est sain. Charge déjà portée : la plus forte que le mur a connue pendant des années, sans fissure ni enfoncement ; 0 si on l'ignore."
listes:
  arme: { titre: "Aciers en travers", v_1: "Relevés sur place", v_0: "Aucun, ou inconnus" }
  mur: { titre: "Le mur", v_arme: "Béton armé : diffusion à 30°", v_seul: "Béton sans armatures : pente 1/3, soit 18°", v_maconnerie: "Maçonnerie : 30°, sur la moitié haute" }
vues:
  long:
    titre: "Élévation, semelle coupée dans son débord"
    texte: "Le mur et la semelle sont deux ouvrages linéaires. Lignes brisées : l'ouvrage continue au-delà du dessin. Seule la semelle est coupée ; le mur est vu, en arrière. La terre au-dessus de la semelle n'est pas dessinée."
    mur: "mur"
    semelle: "semelle filante"
    metre: "le mètre de mur calculé"
    travers: "aciers en travers, vus en bout : Ø {o} tous les {e} cm"
    filants: "barres le long du mur, non relevées ici"
    coupe: "longueur du mur : {L} m"
    hors_echelle: " ; hauteur hors échelle"
    lineaire: "{n} kN/m (ELU)"
    concentree: "P = {p} kN (ELU)"
    diffusion: "la charge concentrée s'étale sur {L} m : {n} kN par mètre de semelle au total (ELU)"
    entier: "mur montré en entier : {L} m"
  coupe:
    titre: "Coupe A-A, en travers du mur"
    texte: "Le mur et la semelle se prolongent en avant et en arrière du dessin. Cotes en cm. En ocre : les bielles de béton comprimé, du mur vers les bords de la semelle. Hauteur du mur hors échelle."
    travers: "aciers en travers Ø {o} tous les {e} cm : {a} cm²/m"
    requis: " pour {r} requis"
    filants: "barres le long du mur, non relevées ici"
    bielle: "bielle extrême : θ = {t}° ; semelle rigide dès 26,6°, soit d ≥ (B − t) / 4"
    chemin: "diffusion de la charge dans le béton"
    sol: "réaction du sol, supposée uniforme : {p} kPa, pour {a} admissibles"
    enrobage: "enrobage : {c} mm, déduit de h et de d"
  armatures:
    titre: "Armatures nécessaires et barres du commerce"
    texte: "Pour la charge étudiée, avec la même épaisseur et la même nuance d'acier. À comparer aux aciers relevés."
    travers: "Aciers en travers du mur"
    calcul: "Nécessaire"
    bielles: "méthode des bielles"
    console: "flexion et tranchant du débord"
    minimum: "Minimum de l'Eurocode 2"
    releve: "Relevé"
    filants: "Barres le long du mur"
    vingt: "20 % des aciers en travers (9.3.1.1)"
    choix: "Barres qui conviennent"
    proche: "au plus proche"
    ecart: "Écart"
    pas: "HA {o} tous les {s} cm"
    impossible: "Aucune nappe courante ne suffit : il faut une semelle plus épaisse."
    hypotheses: "Même hauteur utile que le relevé, espacement de 25 cm au plus. Minimum : règle de non-fragilité des poutres (9.2.1.1), appliquée par analogie ; une semelle ancienne peut s'en écarter. L'ancrage des barres se vérifie à part."
    nue: "Semelle calculée sans aciers : aucune nappe n'est proposée. Choisir « Relevés sur place » pour en étudier une."
  grandeurs:
    titre: "Dimensionnement"
    texte: "La largeur que demanderaient la charge étudiée et ce sol."
    largeur: "Largeur calculée"
    poids_compris: "poids de la semelle et des terres compris"
    arrondi: "Largeur arrondie aux 5 cm supérieurs"
    releve: "Largeur relevée"
    pression: "Pression sur le sol"
    sur_admissible: "réelle / admissible"
    NEd: "Charge majorée"
    d: "Hauteur utile"
    T: "Traction dans les aciers"
    w: "Tassement calculé"
    menard: "formule de Ménard"
  pratique:
    titre: "Règles de construction"
    texte: "Le relevé comparé aux règles d'une semelle neuve. Un ouvrage ancien peut s'en écarter."
    regle: "Règle"
    releve: "Relevé"
    limite: "Neuf"
    etat: "État"
    rigide: "Semelle rigide : hauteur utile"
    mini: "Acier minimal en travers"
    barres: "Diamètre des barres (9.8.2.1)"
    pas: "Espacement des barres (9.3.1.1)"
    enrobage: "Enrobage sur béton de propreté (4.4.1.3) ; 65 mm contre la terre"
    ok: "OK"
    nok: "hors règle"
    nue: "Ces règles portent sur les aciers : sans objet pour une semelle sans acier."
  sol:
    titre: "Ce que le sol peut porter"
    texte: "De l'essai à la pression admissible, puis la pression réelle, à la même échelle."
resume:
  B: "Largeur B"
  h: "Épaisseur"
  travers: "Aciers en travers"
  sans: "aucun"
  pression: "Pression / admissible"
  utile: "Largeur nécessaire"
verifs:
  S: "Portance du sol, charges réelles | ELS, NF P94-261"
  U: "Portance du sol, charges majorées | ELU, NF P94-261"
  E: "Décalage de la charge | tableau 9 de la NF P94-261"
  C: "Béton sans acier | 12.9.3"
  X: "Aciers en travers | méthode des bielles"
  M: "Flexion du débord | 6.1"
  V: "Effort tranchant du débord | 6.2.2"
alertes:
  favorable: "À l'ELU, le cas le plus sévère est celui où le poids de la semelle et des terres, qui recentre la charge, est compté à 1,0 au lieu de 1,35."
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  d: "La hauteur utile d doit être inférieure à l'épaisseur de la semelle."
  mur: "Le mur est plus large que la semelle."
  ex: "Le mur sort de la semelle : réduire son décalage."
  bout: "Charge concentrée trop près du bout du mur : son appui dépasse. Vérifier la distance et la largeur d'appui."
  concentree: "Charge concentrée : la semelle est vérifiée sous la zone où elle s'étale. La résistance du mur sous l'appui et ses armatures horizontales ne sont pas vérifiées. Pas d'ouverture dans cette zone."
  nue: "Semelle calculée sans aciers : le béton seul doit résister à la traction. Il casse alors sans prévenir."
  mince: "Semelle mince et large : le débord est calculé comme une petite console."
  decalee: "Mur décalé : le sol n'est chargé que sur une partie de la largeur. La semelle tend aussi à tourner et à pousser le mur : à montrer à un ingénieur."
calcul_note: "Pour 1 m de mur. Pression : charges réelles, puis majorées. Entre parenthèses, l'article de l'Eurocode 2 ; pour le sol, le tableau de la NF P94-261."
calcul:
  t0: "0. La charge concentrée"
  diffusion: "Longueur de semelle chargée"
  ajout: "Charge ajoutée, puis total par mètre"
  t1: "1. La pression sous la semelle"
  semelle: "Poids de la semelle"
  terre: "Poids des terres"
  pression: "Pression moyenne"
  excentre: "Largeur utile, charge décalée"
  t2: "3. Le béton de la semelle"
  elu: "Charge majorée"
  nue: "Traction du béton sous le débord"
  rigide: "Semelle assez épaisse"
  oui: "oui"
  non: "non"
  traction: "Traction en travers"
  aciers: "Aciers en travers"
  flexion: "Flexion du débord"
  tranchant: "Effort tranchant du débord"
  t3: "4. Le dimensionnement"
  necessaire: "Largeur nécessaire pour le sol"
  minimum: "Section minimale"
  requise: "Section d'acier nécessaire"
guide:
  - "{renvoi:ch-dal-portance} : la portance, avec un exemple"
  - "{renvoi:f-calage} : caler un pénétromètre"
  - "{renvoi:f-mat-pressiometre} : le pressiomètre"
---

Sous un mur porteur, la fondation est une longue bande de béton. Elle travaille en travers, jamais dans sa longueur : on en étudie donc une tranche de 1 mètre.

Le mur pèse au milieu, le sol pousse sur toute la largeur. On vérifie le sol, puis les aciers en travers.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ».

### 1. La pression sous la semelle

Pour le sol, on prend les charges réelles, par mètre de mur, avec le poids de la semelle et de la terre posée dessus.

[formule] Poids de la semelle | 25 × B × h

[formule] Poids des terres | 18 × (B − t) × h<sub>t</sub>, t étant l'épaisseur du mur

[formule] Pression moyenne | p = (N<sub>G</sub> + N<sub>Q</sub> + poids) / B

[exemple] p = (40 + {exemple:fi_W}) / 0,60 = **{exemple:fi_p} kPa**.

### 2. Le sol tient-il ?

La portance se déduit d'un essai fait sur place, jamais d'un tableau par nature de sol. Ici, un pressiomètre a donné la pression limite pl*, dans un limon. On la multiplie par le facteur de portance k<sub>p</sub>, puis on divise par une sécurité, et on ajoute le poids de la terre que le sol portait déjà.

[formule] Rupture sous la semelle | k<sub>p</sub> × pl*

[formule] Après sécurité (÷ 2,76) | k<sub>p</sub> × pl* / 2,76, soit 1,2 × 2,3

[formule] Pression admissible, avec le poids des terres | k<sub>p</sub> × pl* / 2,76 + 18 × profondeur

k<sub>p</sub> vaut 0,8 pour une argile ou un limon et 1 pour un sable, en surface. Il augmente si la semelle est enterrée dans un sol qui restera en place.

[exemple] Admissible : {exemple:fi_kp} × 300 / 2,76 + {exemple:fi_q0} = **{exemple:fi_ad} kPa**. Taux, hors poids des terres : **{exemple:fi_tS}**.

La page refait la vérification avec les charges majorées et une sécurité de 1,68.

[voir] Au centre : « Ce que le sol peut porter ». À droite : « Portance du sol, charges réelles » et « Portance du sol, charges majorées ».

### 3. La semelle s'enfonce-t-elle trop ?

Un sol peut tenir sans rompre et s'enfoncer trop. Le module E<sub>M</sub>, mesuré par le pressiomètre, donne l'enfoncement à long terme (formule de Ménard). Le coefficient α dépend du sol : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave. La page signale plus de 10 mm. C'est un repère : ce qui casse un bâtiment, c'est surtout la différence entre deux appuis voisins.

[exemple] Enfoncement calculé : **{exemple:fi_w} mm**.

### 4. Les aciers en travers suffisent-ils ?

Si la semelle est assez épaisse, la charge descend en biais du mur vers les bords. Les aciers retiennent les pieds de ces bielles. Pour le béton et l'acier, on majore les charges.

[formule] Charge majorée | N<sub>Ed</sub> = 1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>

[formule] Semelle assez épaisse | d ≥ (B − t) / 4

[formule] Traction en travers | T = N<sub>Ed</sub> (B − t) / (8 d)

[formule] Aciers en travers | T / (A<sub>s</sub> f<sub>yd</sub>)

[exemple] T = {exemple:fi_N} × 0,40 / (8 × 0,20) = {exemple:fi_T} kN/m, pour {exemple:fi_R} kN/m admis. Taux : **{exemple:fi_tX}**.

### 5. Quelle semelle faudrait-il ?

La page cherche aussi l'inverse : la largeur que demanderait le sol sous la charge étudiée, puis les aciers.

[formule] Largeur nécessaire pour le sol | la plus petite largeur B telle que la pression, poids compris, reste admissible ; arrondie aux 5 cm supérieurs

[formule] Section d'acier nécessaire | le plus grand de T / f<sub>yd</sub> et de la section minimale, max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) × d

[exemple] Largeur nécessaire : {exemple:fi_B0} m, arrondie à **{exemple:fi_B} m**. Aciers en travers : {exemple:fi_rq} cm²/m au moins, pour {exemple:fi_As} relevés.

[voir] Au centre : « Dimensionnement », « Armatures nécessaires et barres du commerce » et « Règles de construction ».

### 6. Le verdict

On garde le taux le plus élevé.

[exemple] La semelle accepterait **{exemple:fi_adm} kN/m** d'exploitation au lieu de 10.

## Cas particuliers

### Une charge concentrée sur le mur

Une poutre ou un poteau posé sur le mur ne charge pas toute la semelle. Dans un mur en béton armé, sa charge s'étale en descendant, à 30° de la verticale de chaque côté. Dans un mur en béton sans armatures, elle s'étale moins : 1 de côté pour 3 de hauteur, soit environ 18°. Dans un mur en maçonnerie, elle s'étale aussi à 30° de la verticale, mais la page ne le compte que sur la moitié haute.

[formule] Longueur de semelle chargée | L<sub>d</sub> = a + 2 H tan 30° ; sans armatures, L<sub>d</sub> = a + 2 H / 3 ; en maçonnerie, L<sub>d</sub> = a + H tan 30°

[formule] Charge ajoutée, puis total par mètre | N<sub>G</sub> + P<sub>G</sub> / L<sub>d</sub> et N<sub>Q</sub> + P<sub>Q</sub> / L<sub>d</sub>

a est la largeur d'appui et H la hauteur entre l'appui et la semelle. Près d'un bout de mur, la longueur est limitée à deux fois la distance au bout, pour rester centrée sous la charge. Deux charges voisines dont les zones se recouvrent s'additionnent : la page n'en traite qu'une.

Le DTU 23.1 (NF P18-210, article 4.2.2.4) admet une pente de 2/3 pour un mur armé, soit 33,7° : les 30° retenus ici sont un peu plus prudents. Il donne 1/3 sans armatures. Cet article a été lu dans un résumé en ligne de l'édition de 1993, pas dans le texte officiel.

Pour la maçonnerie, l'Eurocode 6 (EN 1996-1-1, article 6.1.3) étale la charge à 60° de l'horizontale pour vérifier le mur à mi-hauteur. Il ne dit rien de ce qui se passe plus bas : ne plus rien compter sous la mi-hauteur est un choix prudent de cette page, pas une règle du texte. Il a été lu dans une fiche, pas dans la norme française.

### Une semelle mince et large

Si d est plus petit que (B − t) / 4, le débord plie comme une étagère. La page le calcule ainsi, à la place de l'étape 4.

[formule] Flexion du débord | M<sub>Ed</sub> = p<sub>d</sub> l² / 2, avec l = débord + 0,15 t

[formule] Effort tranchant du débord | V<sub>Ed</sub> / V<sub>Rd,c</sub>, à la distance d du mur

### Une semelle sans acier

Choisissez « Aucun, ou inconnus » : le béton résiste seul.

[formule] Traction du béton sous le débord | 3 σ<sub>gd</sub> (débord / 0,85 h)² ≤ f<sub>ctd,pl</sub>

### Un mur décalé sur la semelle

Le sol est plus chargé d'un côté. La page ne compte alors que la largeur utile, et le décalage ne doit pas la réduire de plus de moitié.

[formule] Largeur utile, charge décalée | 1 − 2 e / B ≥ 1/2, avec e = décalage × N / (N + poids)

### Le sol est connu autrement

| Ce que l'on a | Ce que vaut le verdict |
|---|---|
| Essai au pressiomètre : une sonde gonflée dans un forage donne la pression limite pl* | Bon, si l'essai est proche et à la bonne profondeur |
| Pénétromètre (Panda, DPL), calé sur un pressiomètre : pl* = qd / β | Moyen : tout dépend du calage β |
| Pression admissible écrite dans une étude de sol | Bon, si l'étude concerne cet ouvrage |

Sans aucun essai, la page ne peut pas conclure. Elle indique tout de même la valeur minimale de pl* qu'il faudrait trouver : c'est la question à poser au bureau d'études de sol.

### L'ouvrage tient depuis cinquante ans

C'est un bon indice pour les charges déjà portées, pas pour une charge plus forte. Saisissez la charge déjà portée sans désordre, sous « État et passé » : la page dit de combien vous la dépassez et quel enfoncement s'ajoute.

### Un sol qui trompe

- Un essai fait trop haut : la semelle sollicite le sol jusqu'à environ une fois et demie sa largeur.
- Un remblai, une ancienne cave, un sol remué.
- L'eau : une nappe qui monte ou une fuite ramollit une argile.
- Une argile qui gonfle et se rétracte selon les saisons.

Sources : NF P94-261, lue dans le guide du Cerema sur les fondations superficielles (décembre 2015).

## Ce qu'il faut relever avec soin

- **La largeur et l'épaisseur**, par une fouille courte. Un ingénieur doit dire où creuser : dégarnir un mur sur une grande longueur peut le faire tomber.
- **La place du mur** sur la semelle, surtout en limite de propriété.
- **La présence d'aciers en travers.** Sans certitude, choisir « Aucun, ou inconnus ».
- **Le sol**, par un essai au pied de la fondation.
- **Les fissures en escalier** du mur : elles signalent un sol qui cède.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Sol | Alléger le mur ; élargir la semelle ; reprise en sous-œuvre, par petites longueurs |
| Béton | Alléger le mur ; épaissir la semelle |

Pour étudier un élargissement, cliquez sur « Garder comme avant », puis changez la largeur. Toute reprise de fondation demande un ingénieur et une étude de sol.

## Ce que cette page ne vérifie pas

- Le mur lui-même, et la rotation d'une semelle décalée.
- La résistance du mur sous une charge concentrée, et ses armatures horizontales.
- Une ouverture dans le mur, qui concentre la charge de chaque côté.
- La différence d'enfoncement le long du mur, plusieurs couches de sol, une pente voisine.
- La nappe d'eau, le gel et le retrait-gonflement des argiles.

Hypothèses : béton à 25 kN/m³, terres à 18 kN/m³ ; coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; pression uniforme sur la largeur utile.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_filante} résultats sont comparés à ceux des programmes du guide et à un calcul refait à part. L'écart le plus grand est de {exemple:e_filante} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Comment connaître la charge du mur ?

L'onglet Descente de charges la calcule, à partir du plancher à poutrelles et de la hauteur du mur, puis la reporte ici.

### La fondation est en pierres ou en gros béton. La page convient-elle ?

Pour le sol, oui : la pression se calcule de la même façon. Pour le reste, non : la règle du béton sans acier ne vaut pas pour des pierres.

### Que se passe-t-il sous la semelle ?

Le sol se comprime d'abord : la semelle s'enfonce un peu. Si l'on charge trop, un coin de terre se forme dessous, pousse sur les côtés et soulève le sol voisin : c'est la rupture. La terre posée autour de la semelle s'oppose à ce soulèvement. Voilà pourquoi creuser une tranchée au pied d'une fondation est dangereux.
