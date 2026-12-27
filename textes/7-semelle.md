---
onglet: "Semelle isolée"
titre: "Semelle isolée"
normes: "Eurocode 0 (EN 1990) ; Eurocode 2 (EN 1992-1-1) ; NF P94-261 pour le sol"
chapeau: "Une semelle rectangulaire, centrée sous un poteau, sans moment en pied."
groupes: { geometrie: "Géométrie", aciers: "Aciers relevés", materiaux: "Matériaux", sol: "Portance du sol", etat: "État et passé", charge: "Charge à étudier" }
unites: { semelle: "kN d'exploitation" }
champs:
  A: "Longueur A"
  B: "Largeur B"
  h: "Épaisseur"
  a: "Poteau, sens de A"
  b: "Poteau, sens de B"
  ht: "Terre au-dessus"
  oA: "Sens de A : Ø"
  eA: "Sens de A : espacement"
  dA: "Sens de A : hauteur d"
  oB: "Sens de B : Ø"
  eB: "Sens de B : espacement"
  dB: "Sens de B : hauteur d"
  fck: "Béton, fck"
  fyk: "Acier, fyk"
  rA: "Aciers rouillés, sens de A : Ø restant"
  rB: "Aciers rouillés, sens de B : Ø restant"
  N0: "Charge déjà portée sans désordre, en pied de poteau"
  NG: "Effort permanent"
  NQ: "Effort d'exploitation"
  psi2: "Part de longue durée ψ₂, pour l'enfoncement"
aides:
  aciers: "d : du dessus de la semelle au centre de l'acier. Souvent inconnus : un sondage au pied du poteau est nécessaire."
  sol: "Une valeur par défaut n'a aucun sens pour un vrai sol : remplacez-la par un essai. Voir « La portance du sol, en détail », plus bas."
  etat: "Ø restant : 0 si l'acier est sain. Charge déjà portée : la plus forte que l'ouvrage a connue pendant des années, sans fissure ni enfoncement ; 0 si on l'ignore."
listes:
  arme: { titre: "Aciers de la semelle", v_1: "Relevés sur place", v_0: "Aucun, ou inconnus" }
vues:
  plan:
    titre: "Plan de ferraillage"
    texte: "Vue de dessus. Barres supposées réparties d'un bord à l'autre, à 4 cm des bords."
    lit1: "{n} Ø {o}, sens de {s}, lit du bas, au plus près du sol"
    lit2: "{n} Ø {o}, sens de {s}, lit posé dessus"
    poteau: "poteau {a} × {b} cm"
    axe: "coupe X-X"
    survol: "Survolez un lit dans la légende pour le repérer sur le plan et sur la coupe."
  coupe:
    titre: "Coupe X-X"
    texte: "Dans l'axe du poteau, cotes en cm. En ocre : les bielles de béton comprimé, du poteau vers les bords de la semelle. Hauteur du poteau hors échelle."
    long: "lit {i}, vu en long : {n} Ø {o}, {a} cm²/m"
    coupe: "lit {i}, coupé : {n} Ø {o}, {a} cm²/m"
    requis: " pour {r} requis"
    bielle: "bielle extrême : θ = {t}° ; semelle rigide dès 26,6°, soit d ≥ (A − a) / 4"
    chemin: "diffusion de la charge dans le béton"
    sol: "réaction du sol, supposée uniforme : {p} kPa, pour {a} admissibles"
    enrobage: "enrobage sous le lit 1 : {c} mm, déduit de h et de d"
  armatures:
    titre: "Armatures nécessaires et barres du commerce"
    texte: "Pour la charge étudiée, avec la même épaisseur et la même nuance d'acier. À comparer aux aciers relevés."
    sens: "Sens de {s}"
    calcul: "Nécessaire, méthode des bielles"
    minimum: "Minimum de l'Eurocode 2"
    releve: "Relevé"
    choix: "Barres qui conviennent"
    proche: "au plus proche"
    ecart: "Écart"
    pas: "{n} HA {o} tous les {s} cm"
    impossible: "Aucune nappe courante ne suffit (HA 25 tous les 10 cm au plus) : il faut une semelle plus épaisse."
    poinc_oui: "Poinçonnement avec les deux nappes les plus proches : {p}, admis."
    poinc_non: "Poinçonnement avec les deux nappes les plus proches : {p}, refusé ; il faut une semelle plus épaisse ou une nappe plus forte."
    hypotheses: "Même hauteur utile que le relevé, espacement de 25 cm au plus. Minimum : règle de non-fragilité des poutres (9.2.1.1), appliquée par analogie ; une semelle ancienne peut s'en écarter. L'ancrage des barres se vérifie à part."
    mince: "Semelle trop mince : la méthode des bielles ne s'applique pas, aucune nappe n'est proposée. L'épaisseur nécessaire est donnée dans « Dimensionnement »."
    nue: "Semelle calculée sans aciers : aucune nappe n'est proposée. Choisir « Relevés sur place » pour en étudier une."
  grandeurs:
    titre: "Dimensionnement"
    texte: "La semelle que demanderaient la charge étudiée et ce sol, à mêmes proportions."
    surface: "Surface nécessaire"
    poids_compris: "poids de la semelle et des terres compris"
    trop_faible: "sol trop faible pour cette charge"
    cotes: "Côtés A × B calculés"
    proportions: "même rapport A / B que le relevé"
    arrondi: "Côtés arrondis aux 5 cm supérieurs"
    cinq: "A × B"
    releve: "Côtés relevés"
    pression: "Pression sur le sol"
    sur_admissible: "réelle / admissible"
    NEd: "Charge majorée"
    d: "Hauteurs utiles"
    theta: "Inclinaison des bielles extrêmes"
    deux_sens: "sens de A ; sens de B"
    T: "Traction dans les aciers, sens de A ; sens de B"
    w: "Tassement calculé"
    menard: "formule de Ménard"
  pratique:
    titre: "Règles de construction"
    texte: "Le relevé comparé aux règles d'une semelle neuve. Un ouvrage ancien peut s'en écarter."
    regle: "Règle"
    releve: "Relevé"
    limite: "Neuf"
    etat: "État"
    rigideA: "Semelle rigide, sens de A : hauteur utile"
    rigideB: "Semelle rigide, sens de B : hauteur utile"
    miniA: "Acier minimal, sens de A"
    miniB: "Acier minimal, sens de B"
    barres: "Diamètre des barres (9.8.2.1)"
    pas: "Espacement des barres (9.3.1.1)"
    enrobage: "Enrobage sur béton de propreté (4.4.1.3) ; 65 mm contre la terre"
    homothetie: "Semelle et poteau de mêmes proportions"
    ok: "OK"
    nok: "hors règle"
    nue: "Ces règles portent sur les aciers : sans objet pour une semelle sans acier."
  sol:
    titre: "Ce que le sol peut porter"
    texte: "De l'essai à la pression admissible, puis la pression réelle, à la même échelle."
legende:
  contour: "contour de poinçonnement le plus défavorable"
resume:
  dims: "A × B"
  h: "Épaisseur"
  lit1: "Lit 1"
  lit2: "Lit 2"
  nue: "Aciers"
  sans: "aucun"
  pression: "Pression / admissible"
  utile: "Dimensions nécessaires"
verifs:
  S: "Portance du sol, charges réelles | ELS, NF P94-261"
  U: "Portance du sol, charges majorées | ELU, NF P94-261"
  C: "Béton sans acier | 12.9.3"
  X: "Aciers, sens de A | méthode des bielles"
  Y: "Aciers, sens de B | méthode des bielles"
  P: "Poinçonnement | 6.4.4"
alertes:
  hors_limites: "Une valeur saisie est hors des limites : la dernière valeur correcte est utilisée."
  d: "La hauteur utile d doit être inférieure à l'épaisseur de la semelle."
  poteau: "Le poteau est plus large que la semelle."
  nue: "Semelle calculée sans aciers : le béton seul doit résister à la traction. Il casse alors sans prévenir."
  souple: "Semelle trop mince pour la méthode des bielles : d doit valoir au moins le quart de A − a et de B − b. Les taux des aciers ne sont pas fiables."
  homothetie: "La semelle et le poteau n'ont pas les mêmes proportions : la méthode des bielles sort de son domaine d'origine."
calcul_note: "Pression : charges réelles, puis majorées. Aciers et poinçonnement : charges majorées. Entre parenthèses, l'article de l'Eurocode 2 ; pour le sol, le tableau de la NF P94-261."
calcul:
  t1: "1. La pression sous la semelle"
  semelle: "Poids de la semelle"
  terre: "Poids des terres"
  pression: "Pression moyenne"
  t_nue: "3. Le béton sans acier (12.9.3)"
  nue: "Traction du béton sous le débord"
  t2: "3. Les aciers du bas, méthode des bielles"
  elu: "Effort pondéré"
  rigide: "Semelle assez épaisse"
  oui: "oui"
  non: "non"
  traction: "Traction dans le sens de {s}"
  aciers: "Aciers dans le sens de {s}"
  t3: "4. Le poinçonnement (6.4.4)"
  contour: "Contour le plus défavorable"
  reduit: "Contrainte sur ce contour"
  resistance: "Résistance à cette distance"
  poinconnement: "Poinçonnement"
  trapue: "le poteau couvre toute la semelle : sans objet"
  t4: "5. Le dimensionnement"
  t4_nue: "4. Le dimensionnement"
  necessaires: "Dimensions nécessaires pour le sol"
  minimum: "Section minimale, sens de A ; sens de B"
  requis: "Section d'acier nécessaire, sens de {s}"
guide:
  - "{renvoi:ch-dal-portance} : la portance, avec un exemple"
  - "{renvoi:f-calage} : caler un pénétromètre"
  - "{renvoi:f-mat-pressiometre} : le pressiomètre"
  - "{renvoi:ch-db-poteaux} : du poteau au sol"
---

La semelle est la dernière étape : tout ce que porte le bâtiment finit dans le sol. Elle est cachée, donc souvent oubliée. La page vérifie une semelle existante, carrée ou rectangulaire, centrée sous un poteau.

Elle étale la charge du poteau pour que le sol la supporte. On vérifie trois choses : le sol, les aciers du bas, et le poinçonnement, c'est-à-dire le poteau qui traverserait la semelle.

## Le calcul, pas à pas

Voici le calcul dans le cas le plus courant. Chaque formule porte le nom affiché plus haut, dans les schémas, la note de calcul ou les vérifications. Les nombres sont ceux de l'exemple affiché à l'ouverture ; les vôtres sont dans « Note de calcul ».

### 1. La pression sous la semelle

Pour le sol, on prend les charges réelles, avec le poids de la semelle et de la terre posée dessus.

[formule] Poids de la semelle | 25 × A × B × h

[formule] Poids des terres | 18 × (A B − a b) × h<sub>t</sub>, h<sub>t</sub> étant la hauteur de terre

[formule] Pression moyenne | p = (N<sub>G</sub> + N<sub>Q</sub> + poids) / (A B)

[exemple] p = (97 + {exemple:se_pp} + {exemple:se_te}) / {exemple:se_S} = **{exemple:se_p} kPa**.

### 2. Le sol tient-il ?

La portance se déduit d'un essai fait sur place, jamais d'un tableau par nature de sol. Ici, un pressiomètre a donné la pression limite pl*, dans un limon. On la multiplie par le facteur de portance k<sub>p</sub>, puis on divise par une sécurité, et on ajoute le poids de la terre que le sol portait déjà.

[formule] Rupture sous la semelle | k<sub>p</sub> × pl*

[formule] Après sécurité (÷ 2,76) | k<sub>p</sub> × pl* / 2,76, soit 1,2 × 2,3

[formule] Pression admissible, avec le poids des terres | k<sub>p</sub> × pl* / 2,76 + 18 × profondeur

k<sub>p</sub> vaut 0,8 pour une argile ou un limon et 1 pour un sable, en surface. Il augmente si la semelle est enterrée dans un sol qui restera en place.

[exemple] Rupture : {exemple:se_kp} × 300 = {exemple:se_qn} kPa. Admissible : {exemple:se_qn} / 2,76 + {exemple:se_q0} = **{exemple:se_ad} kPa**. Taux, hors poids des terres : ({exemple:se_p} − {exemple:se_q0}) / ({exemple:se_qn} / 2,76) = **{exemple:se_tS}**.

La page refait la vérification avec les charges majorées et une sécurité de 1,68.

[voir] Au centre : « Ce que le sol peut porter ». À droite : « Portance du sol, charges réelles » et « Portance du sol, charges majorées ».

### 3. La semelle s'enfonce-t-elle trop ?

Un sol peut tenir sans rompre et s'enfoncer trop. Le module E<sub>M</sub>, mesuré par le pressiomètre, donne l'enfoncement à long terme (formule de Ménard). Le coefficient α dépend du sol : 2/3 dans une argile ordinaire, 1/2 dans un limon, 1/3 dans un sable, 1/4 dans une grave. La page signale plus de 10 mm. C'est un repère : ce qui casse un bâtiment, c'est surtout la différence entre deux appuis voisins.

[exemple] Enfoncement calculé : **{exemple:se_w} mm**.

### 4. Les aciers du bas suffisent-ils ?

La charge descend en biais du poteau vers les bords, comme les pieds écartés d'un tabouret. Les aciers du bas empêchent ces pieds de glisser : c'est la méthode des bielles. Elle demande une semelle assez épaisse. Pour le béton et l'acier, on majore les charges.

[formule] Effort pondéré | N<sub>Ed</sub> = 1,35 N<sub>G</sub> + 1,5 N<sub>Q</sub>

[formule] Semelle assez épaisse | d ≥ (A − a) / 4 et d ≥ (B − b) / 4

[formule] Traction dans le sens de A | T = N<sub>Ed</sub> (A − a) / (8 d)

[formule] Aciers dans le sens de A | T / (A<sub>s</sub> f<sub>yd</sub>)

[exemple] N<sub>Ed</sub> = {exemple:se_N} kN ; T = {exemple:se_N} × 0,90 / (8 × 0,30) = {exemple:se_T} kN, pour {exemple:se_R} kN admis. Taux : **{exemple:se_tX}**.

Le calcul est refait dans l'autre sens, avec B, b et la hauteur utile des autres aciers.

[voir] À droite : « Aciers, sens de A » et « Aciers, sens de B ».

### 5. Le poteau peut-il traverser la semelle ?

La page essaie tous les contours autour du poteau, à une distance x allant jusqu'à 2 d, et garde le plus défavorable.

[formule] Contour le plus défavorable | u = 2 (a + b) + 2 π x

[formule] Contrainte sur ce contour | v<sub>Ed</sub> = (N<sub>Ed</sub> − pression sous le contour) / (u d)

[formule] Résistance à cette distance | v<sub>Rd</sub> = v<sub>Rd,c</sub> × 2 d / x

[exemple] x = {exemple:se_x} cm ; v<sub>Ed</sub> = {exemple:se_vE} MPa, pour {exemple:se_vR}. Taux : **{exemple:se_tP}**.

[voir] À droite : « Poinçonnement ». Au centre : le contour, sur la « Plan de ferraillage ».

### 6. Quelle semelle faudrait-il ?

La page cherche aussi l'inverse : les côtés que demanderait le sol sous la charge étudiée, à mêmes proportions, puis les aciers.

[formule] Dimensions nécessaires pour le sol | les plus petits A et B tels que la pression, poids de la semelle et des terres compris, reste admissible ; arrondis aux 5 cm supérieurs

[formule] Section minimale, sens de A ; sens de B | max(0,26 f<sub>ctm</sub> / f<sub>yk</sub> ; 0,0013) × d

[formule] Section d'acier nécessaire, sens de A | le plus grand de T / f<sub>yd</sub>, par mètre de largeur, et du minimum

[exemple] Côtés nécessaires : {exemple:se_A0} m, arrondis à **{exemple:se_A} m**. Aciers dans le sens de A : {exemple:se_rA} cm²/m au moins, pour {exemple:se_aA} relevés.

[voir] Au centre : « Dimensionnement », « Armatures nécessaires et barres du commerce » et « Règles de construction ».

### 7. Le verdict

On garde le taux le plus élevé.

[exemple] Le sol limite, avec un taux de {exemple:se_tS}. La semelle accepterait **{exemple:se_adm} kN** d'exploitation au lieu de 27.

## Cas particuliers

### Une semelle sans acier

Choisissez « Aucun, ou inconnus » : la page vérifie le béton seul, avec la règle des semelles non armées. Une semelle épaisse et peu débordante peut suffire. Une semelle mince et large sera refusée.

[formule] Traction du béton sous le débord | 3 σ<sub>gd</sub> (débord / 0,85 h)² ≤ f<sub>ctd,pl</sub>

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

### Un poteau décalé

La pression devient plus forte d'un côté, et la méthode de cette page ne vaut plus. C'est fréquent en limite de propriété.

## Ce qu'il faut relever avec soin

- **Les dimensions et l'épaisseur**, par une fouille au pied du poteau. Un ingénieur doit dire où et jusqu'où creuser : une fouille mal placée affaiblit l'appui.
- **Les aciers**, s'il y en a. Beaucoup de semelles anciennes n'en ont pas.
- **Le sol**, par un essai au pied de la fondation.
- **Les signes d'enfoncement** : fissures en escalier, sol creusé autour du poteau.

## Que faire si la limite est dépassée ?

| Ce qui bloque | Pistes, de la plus simple à la plus lourde |
|---|---|
| Sol | Alléger le poteau ; élargir la semelle ; reprise en sous-œuvre |
| Aciers ou poinçonnement | Alléger le poteau ; épaissir la semelle par le dessus |

Toute reprise de fondation demande un ingénieur et une étude de sol.

## Ce que cette page ne vérifie pas

- Les semelles excentrées, ou avec un moment en pied. Sous un mur : voir l'onglet Semelle filante.
- La différence d'enfoncement entre deux appuis, plusieurs couches de sol, une pente voisine.
- La nappe d'eau, le gel et le retrait-gonflement des argiles.
- L'ancrage des aciers et des barres du poteau.

Hypothèses : béton armé à 25 kN/m³, terres à 18 kN/m³ ; coefficients 1,35 et 1,5 ; béton 1,5 ; acier 1,15 ; pression uniforme sous la semelle. Le poinçonnement est cherché sur tous les contours jusqu'à 2 d du poteau.

## Comment ce calcul est contrôlé

À chaque génération de la page, {exemple:n_semelle} résultats sont comparés à ceux des programmes du guide et à un exemple publié par CalculPro. L'écart le plus grand est de {exemple:e_semelle} %. En cas de désaccord, la page n'est pas produite. Aucun ingénieur structure n'a encore relu ces calculs.

## Questions fréquentes

### Je n'ai aucun essai de sol. Que puis-je faire ?

Lisez la valeur minimale de pl* affichée sous le schéma du sol : c'est ce que l'essai devra trouver. Comparez aussi avec la charge déjà portée. Mais n'ajoutez pas de charge sur cette seule base.

### Pourquoi deux sortes de charges ?

Pour le sol, on prend les charges réelles, car on cherche à limiter le tassement. Pour le béton et l'acier, on les majore, car on cherche à éviter la rupture.

### Que se passe-t-il sous la semelle ?

Le sol se comprime d'abord : la semelle s'enfonce un peu. Si l'on charge trop, un coin de terre se forme dessous, pousse sur les côtés et soulève le sol voisin : c'est la rupture. La terre posée autour de la semelle s'oppose à ce soulèvement. Voilà pourquoi creuser une tranchée au pied d'une fondation est dangereux.
