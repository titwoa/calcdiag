## p-logiciels

Le guide et le classeur Excel ont le même auteur : leur accord ne prouve pas que la méthode est bonne. Cette partie présente les logiciels qui permettent de les contrôler, une fiche par logiciel, puis refait les calculs du fil rouge avec plusieurs d'entre eux. Aucun logiciel ne *certifie* un calcul : seul un ingénieur qui signe engage sa responsabilité.

## ch-log-choisir

**RDM 7 est à l'arrêt, selon toute apparence.** Sa dernière version, la 7.04, date du 5 mars 2020 et vise Windows 7 à 10 {source:rdm7}. Le site n'annonce pas la fin du développement ; il ne propose simplement plus rien depuis. Il reste utile pour apprendre, pas pour bâtir une méthode de travail. Tous les autres logiciels datés ont reçu une version en 2026 : code_aster 18.2.1 et CalculiX 2.24 le 18 décembre (date du fichier à télécharger, pour CalculiX), Pynite 3.3.0 le 12 décembre, FreeCAD 26.3 le 3 décembre, PrePoMax 3.0.0 le 2 novembre {source:prepomax}, les classeurs Thonier le 30 septembre {source:egf-thonier}, Arche 2027 le 20 juillet {source:arche-2027}. Pour Alizé2, la date est celle du guide de la version 2.2.2, le 25 mars {source:alize2-guide}. CALDALA et AMOCER n'affichent pas de date. FreeCAD installe CalculiX 2.23, une version de retard, sans conséquence ici.

## f-log-pynite

**Exemple à recopier** : la poutre de la mezzanine sous la presse, à l'ELU.

## ch-log-comparaison

Chaque grandeur est calculée quatre fois : **le guide** (formules, puis nombres), **le classeur** Excel, **Pynite** (barres, plaques) et **CalculiX** (volumes). Le classeur reprend les formules du guide : il contrôle le calcul, pas la méthode. Pynite et CalculiX contrôlent la méthode.

## ch-log-comparaison-2

Un tiret : la grandeur n'est pas calculée par cet outil. **Non comparés par éléments finis** : les murs, les poteaux, la portance du sol et le feu. Ce sont des règles de norme, pas des calculs d'efforts ; seuls le guide et le classeur les traitent, et ils s'accordent à 0,4 % près.

## ch-log-comparaison-3

**3. Pied près d'un bord : le guide est le moins sévère.** Le bord n'est tenu que d'un côté, il descend et se plie davantage. Pynite dépasse la limite, CalculiX l'atteint presque. L'écart entre les deux vient du sol.

## ch-log-comparaison-4

**Le plancher entier** : la question est de savoir si les voisines aident.

## ch-log-cartes

Tout le dallage du hall est calculé avec Pynite, joints compris : un joint scié transmet l'effort au panneau voisin, comme une charnière ; un arrêt de coulage lisse et les murs ne transmettent rien. Le dallage est supposé à plat. On promène ensuite la charge partout.
