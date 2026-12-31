## ch-inv-ordre

Un contre-calcul ne vaut que par ses données. Toutes ne pèsent pas le même poids : le tableau ci-dessous refait les calculs du fil rouge avec une donnée fausse à la fois. Sur une dalle ou une poutre fléchie, c'est l'acier qui commande (section, nuance, hauteur utile) ; la résistance du béton y compte peu. Sur un dallage non armé, et à l'effort tranchant, c'est l'inverse.

## ch-inv-ordre-2

Ordre des opérations, le même pour les trois planchers :

1. **Dossier.** Plans d'exécution, date de construction, document technique des poutrelles, travaux ultérieurs. Un plan d'armatures retrouvé remplace la recherche ; il reste à le contrôler sur place en quelques points.
2. **Visite** (section {numero:t-visite}) : fissures, flèches, corrosion, humidité, joints, usages.
3. **Détection** : scanner d'armatures ou radar, sur les zones utiles au calcul (fiche {numero:f-detecter}).
4. **Découverte d'étalonnage** : ouvrir le béton jusqu'à l'acier, mesurer, corriger toutes les lectures (fiche {numero:f-etalonner}).
5. **Tracé** des armatures à la craie sur le béton, au droit de chaque carotte (fiche {numero:f-implanter}).
6. **Carottage** entre les barres, essais, exploitation statistique (fiches {numero:f-carottes-nombre} et {numero:f-carottes-exploiter}).
7. **Rebouchage** des carottages et des découvertes au mortier de réparation à retrait compensé, classe R4 (fiche {numero:f-mat-carotteuse}) {source:cerema-a11} ; restituer l'enrobage des aciers découverts.

## f-detecter

Le **scanner d'armatures** (Ferroscan de Hilti, Profometer de Screening Eagle) crée un champ magnétique que l'acier perturbe. Il ne voit que l'acier ; il donne la position, l'enrobage et une estimation du diamètre de la nappe la plus proche. Le **radar géophysique** envoie une onde électromagnétique que réfléchit tout changement de matériau : armatures, gaines en plastique, vides, sous-face de la dalle. Il porte plus loin et voit plusieurs nappes, mais il mesure un *temps* : la profondeur dépend de la vitesse de l'onde dans ce béton-là.

## f-detecter-2

Les deux se complètent : le scanner sur la nappe proche, le radar au-delà. On parle couramment de radar « à 2,4 GHz » ; les antennes à béton trouvées au catalogue de GSSI sont à 2,6 et 2,7 GHz {source:gssi-antennes}.

**Où mesurer.** Les aciers se cherchent là où ils travaillent {source:cerema-e21} : aciers longitudinaux à mi-portée, en sous-face ; cadres dans l'âme, près des appuis ; chapeaux par le dessus, sur les appuis, si l'on veut compter sur la continuité.

## f-appareils

**Birdsview** change la donne sur un point : la fiche Cerema de 2018 {source:cerema-e21} écrit que le radar ne donne pas le diamètre ; c'était vrai du traitement classique, l'inversion complète du signal le calcule. L'enrobage annoncé, au millimètre ou deux près, suffit largement au calcul. Deux réserves : ces chiffres sont ceux du fabricant, aucune validation indépendante n'a été trouvée ; et sur le diamètre, ± 1 mm sépare un HA10 d'un HA8 ou d'un HA12, ± 3 mm ne les sépare plus. Une découverte par famille d'armatures reste donc demandée, même avec cet appareil : elle coûte peu et porte sur la donnée qui pèse le plus.

## f-etalonner

La nappe dont on a mesuré l'enrobage n'est pas toujours la nappe porteuse : si la barre découverte est la barre de répartition, on retire aussi son diamètre.

## f-diametres

Les diamètres 5, 7 et 9 mm n'existent pas en barres : ils signalent un treillis soudé ou un fil dressé ; 4,5 et 5,5 mm, un treillis de surface. Avant 1940, à peu près tous les diamètres étaient fabriqués, y compris 11, 13, 15 ou 17 mm ; la série normalisée (5, 6, 7, 8, 10, 12, 14, 16, 20, 25, 32 et 40 mm) s'impose à partir de cette date {source:cerema-aciers}.

## f-nuances

Aujourd'hui, l'acier courant est à 500 MPa ; avant lui, le 400. La bascule date de 1985 environ : le Cerema rappelle l'erreur d'un recalcul où des étriers des années 1970 avaient été pris en classe 500 {source:cerema-aciers}. Les limites d'élasticité anciennes, en kgf/mm², sont converties ici à 9,81 MPa.

## f-nuances-2

Sources : Cerema {source:cerema-aciers} jusqu'en 1995, Cimbéton {source:cimbeton-t46} ensuite. La lettre désigne la **ductilité** : allongement sous charge maximale de 2,5 % au moins pour la classe A, 5,0 % pour la classe B, 7,5 % pour la classe C (B450C) {source:cimbeton-t46}.

## f-treillis

**Gamme actuelle** (ADETS, fiche technique n° 23, février 2021 {source:adets-fiche23} ; mêmes panneaux au catalogue du site {source:adets-gamme}). Treillis de surface (PAF), puis de structure (ST) :

## f-treillis-2

Lettre C : même section dans les deux sens. Les PAF R, C et V sont en acier B600A (NF A 35-024) ; le PAF 10 est en B500A ; les ST en B500A ou B500B (NF A 35-080-2) {source:adets-fiche23}. Le PAF V a 80 cm sans fil transversal à une extrémité, pour le recouvrement.

**Panneaux des gammes antérieures**, absents de la gamme de 2021 ou modifiés depuis (ADETS, édition mise à jour en 2007 {source:adets-livre}) :

## f-treillis-3

Le nom ne suffit donc pas : le ST 60 de 2007 n'a pas la même maille que celui de 2021. Encore avant, il existait des treillis à fils lisses, sortis depuis de la gamme {source:adets-livre}.

**Reconnaître le panneau.** La maille se lit au scanner ou au radar sans ambiguïté ; elle désigne une petite famille, que seul le diamètre départage :

## f-treillis-4

Un millimètre sépare deux panneaux voisins : c'est, au mieux, la limite de précision du meilleur appareil (diamètre à ± 1 à 3 mm annoncés par Birdsview). **Un treillis demande toujours une découverte**, avec un pied à coulisse. Mesurer en dehors des recouvrements : deux nappes superposées y font croire à une maille deux fois plus serrée. Vérifier aussi le *sens* : un ST 25 posé à l'envers n'offre dans le sens porteur que la moitié de sa section ; et la position en hauteur, un treillis souple descendant souvent sous les pieds au coulage.

## f-implanter

Le scanner sert deux fois : il renseigne le calcul, puis il place les carottes. Une carotte qui coupe une armature affaiblit l'ouvrage, et elle est perdue pour l'essai : l'acier fausse l'écrasement. Si une barre s'y trouve quand même, on scie la carotte pour l'écarter, à condition de garder l'élancement voulu ; sinon on en prélève une autre {source:ladotd-tr228}.

## f-implanter-2

Une maille de 100 mm (ST 35 à ST 65 C) ne laisse que 1 cm de chaque côté d'une couronne Ø 80, épaisseur de coupe non comprise : l'implantation doit être exacte au centimètre, ou la carotte plus petite.

## f-carottes-nombre

Les règles viennent de la NF EN 13791/CN, lue à travers la fiche D1-7 de l'Université Gustave Eiffel et du Cerema {source:cerema-d17}.

## f-carottes-nombre-2

Une zone d'essai est un béton d'une même époque et d'une même composition : un plancher et ses poteaux, deux coulages différents, font deux zones.

## f-carottes-exploiter

**Exemple : la mezzanine, 8 carottes Ø 80 (série fictive).**

## ch-inv-autres

La plupart ne changent pas le calcul de résistance ; elles disent si l'ouvrage est sain, ce que le calcul suppose.

## ch-inv-autres-2

L'arrachement est à proscrire pour estimer la résistance {source:cerema-d17}. Avant toute découverte ou carotte dans un bâtiment ancien, vérifier le repérage de l'amiante et la présence de réseaux noyés.

Pierre, bois ancien, fer, ou bâtiment protégé au titre des monuments historiques : la démarche change, et les sondages se préparent avec la DRAC. Voir la note de CalcDiag « Diagnostic des bâtiments anciens ».
