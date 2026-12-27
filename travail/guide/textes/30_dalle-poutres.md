## ch-db-comprendre

La charge suit un chemin simple : la dalle la porte par flexion jusqu'aux poutres (portée courte, entre poutres), les poutres la portent jusqu'aux poteaux ou aux murs (portée longue). On vérifie donc deux éléments, avec la même charge : la **dalle** (bande de 1 m de large) et la **poutre** (section en té). Dans chacun, deux résistances : la flexion (les aciers tendus en partie basse, le béton comprimé en partie haute) et l'effort tranchant (près des appuis).

## ch-db-comprendre-2

Une charge concentrée posée sur la dalle ne charge pas qu'une bande de 1 m : elle se diffuse dans l'épaisseur, puis dans la largeur de la dalle, d'autant plus qu'elle est loin des appuis. L'Eurocode 2 ne donne pas de règle simple pour cette largeur ; ce guide emprunte celle de l'Eurocode 4 pour les dalles mixtes (NF EN 1994-1-1 {source:ec4}, 9.4.3), qui vaut pour une dalle portant dans un sens. C'est une analogie : ce guide l'applique à une dalle pleine, ce que l'article ne prévoit pas ; à valider par l'ingénieur pour chaque cas.

## ch-db-comprendre-3

**Trois états, dans cet ordre.** Un contre-calcul compare trois photographies du même plancher. L'*état présent* : ce qu'il porte aujourd'hui, et la marge qui reste ; c'est aussi le contrôle du modèle, puisqu'un plancher calculé « en ruine » et qui se porte bien signale une erreur de relevé ou d'hypothèse. L'*état projeté* : les charges nouvelles, **plus celles qui restent**. L'*état renforcé* : la structure modifiée, recalculée en entier, jusqu'au sol.

## f-releve

Il faut, pour la dalle et pour les poutres : l'épaisseur et les dimensions (relevé), les armatures (plans d'exécution d'origine, ou détecteur d'armatures et sondages destructifs ponctuels pour lire le diamètre et l'enrobage), la résistance du béton (carottes, NF EN 13791 {source:en13791}), et les portées entre nus d'appuis. Sans plan, on retient la nuance d'acier de l'époque de construction (fiche {numero:f-nuances}) ; ici, on suppose des barres HA en B500. La démarche complète (détection, étalonnage, carottes) est à la partie {numero:p-investigations}, le plan à la section {numero:t-db-mesurer}.

## f-table-te

**Les aciers parallèles à la poutre ne comptent pas.** Dans la table, c'est le béton qui travaille, en compression : il n'a pas besoin de barres dans sa longueur. Leur absence n'interdit donc pas le té. Ce sont les barres **en travers** qu'il faut chercher.

## f-vrd

Sans armatures d'effort tranchant (dalle), NF EN 1992-1-1, 6.2.2(1) :

## f-db-conc

La première expression vaut pour une travée isostatique ou de rive, hypothèse de ce guide ; pour une travée intérieure calculée en continuité, 1,33 remplace 2 (expression 9.3).

## f-db-els

Le **taux de flèche** est le rapport de la flèche calculée à sa limite ; il se lit comme un taux de résistance. La flèche ajoutée se compte à partir du plancher vide, déjà descendu sous son propre poids :

## f-db-ancrage

L'Eurocode demande aussi qu'un quart au moins des aciers de travée aillent jusqu'à l'appui de rive (9.2.1.4 (1), valeur recommandée).

## f-db-etai

**Deux étais, jamais un seul au milieu.** Un étai unique concentre tout sur un point : si un chariot le heurte ou si son pied cède, la poutre perd d'un coup son seul secours, alors qu'elle est chargée. Avec deux étais symétriques, le second reste en place.

Un étai ne porte que ce qu'on ajoute *après* l'avoir calé, sauf si un vérin le met en charge avant. Et il s'appuie sur un sol qui s'enfonce : s'il descend, la poutre reprend la charge. On écrit que la poutre et les étais ont le même déplacement :

## f-db-poteau

Un poteau courant de bâtiment est rarement écrasé : il travaille en **flexion composée**, effort normal et moment ensemble. Le moment vient de la poutre. Même calculée « sur deux appuis », elle est coulée avec le poteau et le fait fléchir quand elle s'incurve. La NF EN 1992-1-1, 9.2.1.2 (1), demande de prévoir à cet appui au moins 15 % du moment en travée ; c'est la valeur que ce guide transmet au poteau.

## fr-dalle

La mezzanine sert aujourd'hui de stockage léger, sur toute sa surface. Pour une poutre :

## ch-db-projete

Le réflexe de poser la machine « sur la poutre, c'est plus solide » est faux ici : au-dessus d'une poutre et à mi-portée, elle la charge seule, et ne passe pas. **L'idéal est près des appuis des poutres**, contre la file de poteaux, là où le moment est faible ; en milieu de travée, la charge se partage entre deux poutres et la résistance suffit encore.

## ch-db-projete-2

**Contraintes et fissures de la poutre**, les deux autres contrôles de service :

## ch-db-projete-3

La charge ne s'arrête pas à la poutre : chaque extrémité la transmet à un poteau ou à un mur, puis au sol.

## ch-db-renforts

La résistance suffit, la flèche de la dalle non. Deux solutions, avec 1,0 kN/m² au plus autour :

## ch-db-renforts-2

**Quel écart ?** Plus les étais sont proches, mieux la poutre travaille ; plus ils sont écartés, mieux on circule.

## ch-db-renforts-3

Pour ne pas dépendre d'un limon mal connu, on met les étais en charge au vérin, ensemble, avant de les caler : les massifs s'enfoncent *avant* l'arrivée des big-bags. Mais trop pousser soulève la poutre : le jour où le plancher est vide, son dessus se tend, sans aciers prévus pour cela.

## ch-db-renforts-4

L'îlot reste alors centré entre deux poutres, plancher vide autour. Le moment manquant est repris par un renfort collé en sous-face, avec le même bras de levier que les aciers existants, ramené à la sous-face :

## ch-db-moises

Deux profilés en U (UPE ou UPN) se boulonnent contre les joues de la poutre. Ils plient avec elle et prennent leur part de la charge, au prorata de leur raideur. Ce renfort n'est pas chiffré pour la mezzanine ; la page Poutre du site le calcule pour vos dimensions.

- **Les placer en bas de la poutre**, avec les trous au-dessus des barres existantes. On évite ainsi de percer un acier.
- **Repérer barres et cadres avant de percer**, et déplacer un trou plutôt que de couper un acier.
- **Vérifier les attaches, pas seulement les profilés** : le béton écrasé sous le boulon, l'acier du boulon, l'âme du U, et les cadres qui remontent la charge près des bouts.
- **Découper un U trop lourd à porter**, puis le raccorder par une éclisse, loin du milieu.
- **L'effort tranchant de la poutre n'est pas soulagé** si les U s'arrêtent avant les murs.

Un collage structural raidirait l'ensemble. Il n'est jamais compté, car il dépend de la préparation du béton et ne tient pas au feu sans protection.

## ch-db-poteaux

La semelle du poteau transmet la charge au limon mou. Deux questions : de combien la pression augmente, et **les poteaux descendent-ils ensemble ?**

## ch-db-bilan

Cette section a la forme d'une note de calcul courte, à reprendre telle quelle pour un autre plancher en changeant les données.

## ch-db-bilan-2

La presse et l'îlot ne doivent pas charger la même poutre : l'implantation du plan de la section {numero:ch-db-poteaux} respecte cette règle.
