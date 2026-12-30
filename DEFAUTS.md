# Défauts connus

Ce qui a donné, ou peut encore donner, un résultat trompeur. Une note en PDF porte la version du programme : elle permet de savoir si un défaut la concerne. Les notes faites avant le 27 décembre 2026 n'en portent pas.

## Encore ouverts

- **Annexes nationales françaises non appliquées.** Les pages suivent les valeurs recommandées des Eurocodes. Les annexes n'ont pas été lues, sauf quelques valeurs citées par un guide du Sétra ; elles sont égales à celles du site ou moins sévères. Les autres : elles peuvent changer des charges, des coefficients et des limites de flèche.
- **Diffusion dans les murs.** Les pentes viennent d'un résumé du DTU 23.1 (béton) et d'une fiche de lecture de l'EN 1996-1-1 (maçonnerie), pas des textes officiels français.
- **Second programme de contrôle.** Il est écrit à part, mais par le même auteur et souvent avec les mêmes hypothèses : il ne voit pas une hypothèse fausse. La flexion est aussi contrôlée par une autre méthode, l'équilibre par tranches de béton. Des valeurs publiées par la validation de code_aster (EDF R&D) complètent ce contrôle, de l'extérieur : flexion, tranchant, section de poteau, dalle posée sur quatre côtés. Elles ne couvrent ni les appuis, ni les fondations, ni l'acier, ni le bois.
- **Section de poteau : béton en diagramme rectangulaire.** L'Eurocode 2 permet cette simplification. Elle admet 1 à 2,5 % d'effort de plus que le diagramme parabole-rectangle dans les deux cas publiés comparés.
- **Aucune relecture par un ingénieur.** Huit dossiers de relecture sont prêts : Poutre, Plancher, Dallage, et les cinq pages du 30 décembre 2026 (`just relecture`).
- **Un seul cas réel, partiel.** Un rapport géotechnique, rendu anonyme, donne pour une semelle filante sur marnes une pression limite nette de 1 150 kPa, puis 420 kPa à l'ELS et 680 kPa à l'ELU. La page Portance trouve 417 et 685 : mêmes coefficients de sécurité. Le rapport ne donne pas l'essai de sol : la pression limite elle-même n'est pas contrôlée. Aucun cas réel de plancher ni de poutre.

- **Charges non comptées.** Chaque page en donne la liste (« Charges comptées et non comptées ») : freinage des chariots, vent, séisme, incendie, chocs, fatigue, poussées ; et, sauf pour la poutre en acier continue, travées chargées une sur deux.
- **Chariots sur dallage.** Les majorations de trafic (1,2 ou 1,4) et de roulage (1,15) viennent du DTU 13.3 de 2005. L'édition de 2021, lue en partie sur une copie non officielle, garde 1,15 ; son tableau des majorations de trafic n'a pas pu être lu. L'essieu est vérifié seul, sans stockage voisin.

- **Cinq pages récentes** (30 décembre 2026) : Plancher complet, Tenue au feu, Poutre continue, Assemblages, Arc et voûte. Elles sont comparées au second programme et à quelques valeurs faites à la main, mais à aucun logiciel ni cas réel. Les guides PDF ne les expliquent pas encore.
- **Mur de soutènement** (30 décembre 2026). Réglé sur les exemples du guide du Cerema de 2017 ; le texte de la norme NF P94-281 n'a pas été lu.

## Corrigés le 30 décembre 2026

Page Assemblages, bout de poutre sur un plat soudé, comparée au guide britannique SCI-BCSA P358 :

| Ce qui était faux | Sens de l'erreur |
|---|---|
| Pression dans les trous : seule la plus forte des deux directions était comptée, au lieu des deux ensemble. Dans l'exemple, le taux passe de 0,71 à 0,75 | Dangereux |
| Le bord de l'âme était pris à la même distance que celui du plat ; il dépend du jeu au bout de la poutre | Dangereux si le jeu est grand |
| L'âme de la poutre coupée et le déversement d'un plat long n'étaient pas vérifiés | Dangereux |
| Rien ne disait si l'attache peut tourner sans casser : épaisseurs, bords, hauteur du plat, soudure | Dangereux, sans avertissement |
| La perspective montrait une platine d'about et une poutre raboutée, que la page ne calcule pas | Trompeur |

Le coefficient 1,27, écrit de mémoire, est confirmé par ce guide.

## Corrigés le 28 décembre 2026

| Ce qui était faux | Pages | Sens de l'erreur |
|---|---|---|
| Le retrait du béton n'était pas compté dans les flèches, et les pages ne le disaient pas. Dans l'exemple de la page Plancher, la flèche totale de la poutre passe de 57 à 79 % de sa limite ; la flèche ajoutée change peu, sauf si la charge fissure une dalle qui ne l'était pas | Plancher, poutre, linteau, classeur de la poutre, guides | Dangereux pour les flèches ; aucun effet sur la résistance |
| Chêne D24 : valeurs d'une ancienne édition de la norme, 7,8 MPa à l'appui et 4,0 MPa au cisaillement. L'EN 338:2016 donne 4,9 et 3,7 | Bois | Dangereux : taux à l'appui multiplié par 1,6, au cisaillement par 1,08 |

Planchers à poutrelles (pages Poutrelles et Longrine) : le retrait encore à venir de la dalle coulée est maintenant compté dans la flèche ajoutée. Il compte pour un plancher récent, presque pas après quelques années. La flèche totale reste à mesurer : la contre-flèche de fabrication est inconnue.

## Corrigés le 27 décembre 2026

Trouvés par une revue du site du même jour. Les exemples affichés à l'ouverture des pages n'ont pas changé.

| Repère | Ce qui était faux | Pages | Sens de l'erreur |
|---|---|---|---|
| A1 | Dans une section très armée ou en béton faible, l'acier était supposé à sa limite alors que le béton s'écrase avant. Exemple : 246 kN·m au lieu de 205 | Poutre, plancher, semelle filante mince | Dangereux |
| A2 | « Oui, malgré les doutes » s'affichait même si la charge ne passait pas avec toutes les valeurs défavorables | Toutes celles qui ont des doutes | Dangereux |
| A3 | Les barres étaient tenues pour lisses seulement si f<sub>yk</sub> était sous 300 MPa ; l'ancrage de barres lisses recevait quand même un « OK » | Poutre, plancher, semelles | Dangereux |
| A4 | La charge posée sur un mur s'étalait toujours à 30° dans la descente de charges, même sans armatures, et sans limite au bout du mur | Descente de charges | Dangereux pour un mur sans armatures ou en maçonnerie |
| A5 | Une alerte sur la résistance (béton trop faible, trop d'acier, cadres trop espacés) laissait le verdict à « OK » | Poutre, plancher, poteau, semelles | Dangereux |

Trouvés le même jour, en cherchant les charges que le site ne comptait pas :

| Ce qui manquait | Pages | Sens de l'erreur |
|---|---|---|
| Poids compté à 1,0 au lieu de 1,35 quand il aide. Un poteau peu chargé avec un moment, ou une semelle décalée sous un mur, peut être plus sollicité ainsi | Poteau, semelle filante | Dangereux dans ces deux cas |
| Chariot élévateur qui roule, et charge ponctuelle de l'usage (Qk) : à demander dans « Circulation et charge ponctuelle » | Dallage (chariot), planchers, poutre, profilé, solive (Qk) | Dangereux si la charge existe et n'était pas saisie |
| Réduction ψ₀ quand planchers et toiture sont chargés ensemble : au choix, le défaut reste « tout en entier » | Descente de charges | Prudent |

Trouvé le même jour par le nouveau contrôle des lignes affichées (`controles/affichage.mjs`) :

| Ce qui était faux | Page | Sens de l'erreur |
|---|---|---|
| La page s'arrêtait, sans verdict, dès que des barres du haut étaient saisies sur une poutre continue | Poutre | Aucun résultat affiché |
| La formule écrite pour la charge d'exploitation et la neige oubliait la majoration de continuité, pourtant bien comptée dans le résultat | Descente de charges | Aucun : le résultat était juste |
