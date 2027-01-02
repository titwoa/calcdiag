---
# Page « Livrables » : les guides PDF de public/guides (« just guides-site ») et les fichiers Excel de public/classeurs, écrits par « just classeurs-site ». Une correction faite au classeur s'ajoute ici, sous « corrections ».
titre: "Livrables"
chapeau: "Six guides et sept notes à lire, et sept classeurs Excel à remplir. Tout se télécharge et s'utilise sans connexion. Cliquez sur une image : elle mène à la description du document et à son téléchargement."
# {version} : lue dans le document par « just captures »
mention: "{poids}, {version}"
detail_titre: "Le détail de chaque document"
retour: "Retour aux images"
image: "Une page du document : {titre}"
guides_titre: "Les guides et les notes, en PDF"
guides_texte: "Un guide par famille. Les pages du site y renvoient, à la bonne page."
guides_pour_titre: "Ce qu'on y trouve"
guides_limites_titre: "Ce qu'il ne fait pas"
ouvrir: "Ouvrir le document"
telecharger_pdf: "Télécharger"
guides_version: "PDF, {poids}, {version}. Pas encore relu par un ingénieur extérieur."
# Un bloc par guide, dans l'ordre de « documents » (0-site.md), qui donne le fichier, le titre et la phrase d'introduction
guides:
  investigations:
    pour:
      - "Dans quel ordre mesurer, avec quel appareil, et une fiche de relevé à photocopier."
      - "Armatures, carottes, sol, et le mode d'emploi du matériel."
      - "Passer du relevé à la note de calcul, et lire un verdict avec ses doutes."
      - "Les bases communes : Eurocodes, notations, exercices, sources, vocabulaire."
    limites:
      - "Il ne calcule pas l'ouvrage : les cinq guides de calcul s'en chargent."
  sol:
    pour:
      - "Le dallage, sur le terrain puis en détail, avec un exemple avant et après renfort."
      - "La portance du sol, les semelles isolées et filantes, la descente de charges."
      - "Le mur de soutènement, en pierre ou en béton armé : glissement, bascule, sol."
    limites:
      - "Ni pieux, ni stabilité des pentes, ni sols gonflants, ni séisme."
  beton:
    pour:
      - "La dalle sur poutres et le plancher à poutrelles, sur le terrain puis en détail."
      - "Un même bâtiment d'exemple, calculé avant travaux, avec une machine, puis renforcé."
      - "Le poteau, et la tenue au feu."
    limites:
      - "Ni séisme, ni machines à chocs, ni dalles alvéolaires, ni béton précontraint hors poutrelles."
  maconnerie:
    pour:
      - "Le mur porteur et l'appui d'une poutre, en pierre ou en brique."
      - "Le linteau en béton armé et la charge qui lui revient."
      - "L'arc et la voûte, avec leur poussée."
    limites:
      - "Ni vent, ni séisme. Le mur de soutènement est dans le guide Sol et fondations."
  bois:
    pour:
      - "Une poutre ou une solive : résistance, flèche après des années, appuis."
      - "Son renfort par des profilés ou du bois lamellé."
      - "Un plancher complet, vibrations comprises."
    limites:
      - "Ni charpente de toit, ni assemblages traditionnels, ni ossature."
  metal:
    pour:
      - "Une poutre en profilé : flexion, déversement, âme sous charge locale, flèche."
      - "La poutre continue et les assemblages boulonnés ou soudés."
      - "La longrine qui répartit une charge sur un plancher."
    limites:
      - "Ni poteau métallique, ni portique, ni stabilité d'ensemble."
  diagnostic:
    pour:
      - "Quel texte suivre pour évaluer un bâtiment existant, et dans quel ordre."
      - "Un bâtiment de deux niveaux, de l'état des lieux au pronostic, puis aux travaux."
      - "Le poinçonnement d'un plancher-dalle, les planchers en bois anciens, les chutes de blocs."
      - "Les sections des treillis et des barres du commerce."
    limites:
      - "Il résume les normes sans les remplacer : le texte officiel fait foi."
  ancien:
    pour:
      - "Bâtiment classé, inscrit ou aux abords d'un monument : qui décide, et en combien de temps."
      - "Poids et résistances de la pierre, du chêne, du fer et de la fonte, selon l'époque."
      - "Les altérations de la pierre, du mur, du bois et du fer, en 27 photos : cause, vérification, scénario."
      - "Ce qui arrive sans travaux et ce qu'il faut faire : moins de 3 mois, 1 an, 5 ans, 10 ans."
      - "Lire les désordres, puis choisir les seuls sondages qui changent une décision."
      - "Un immeuble vers 1880 : trois solives et un trumeau calculés, un pronostic chiffré."
    limites:
      - "Il ne traite ni le séisme, ni le feu. Pour un bâtiment protégé, l'avis de la DRAC passe avant."
  pronostic:
    pour:
      - "Pour débuter, sans calcul : ce que veut dire « 10 % », et les trois façons de céder."
      - "Quatre exemples complets, avec croquis avant et après : immeuble ancien, bâtiment récent, pont, mur."
      - "Chiffrer ce qui risque d'arriver sans travaux : trois délais, une probabilité, une échéance."
      - "Tirer une vitesse d'un capteur de fissure, sans se laisser tromper par la température."
      - "Plusieurs capteurs : retirer le bruit, apprendre un an, régler le seuil, écrire la conduite à tenir."
      - "Six méthodes de détection comparées, dont la forêt d'isolement et un réseau de neurones."
      - "Le même pont coté par l'IQOA, la méthode VSC, l'indicateur de criticité et l'IRP."
      - "Les tableaux de bord d'un parc et d'un seul ouvrage, en annexe."
      - "Vérifier ses pronostics, et comparer trois politiques d'entretien sur trente ans."
    limites:
      - "Les ouvrages, les capteurs et le parc sont imaginaires. Il montre comment calculer ; il ne donne pas de vitesse à reprendre telle quelle."
  ponts:
    pour:
      - "Le point faible de chaque famille : voûte, dalle, poutres précontraintes, acier, buse."
      - "Reconnaître les désordres en 27 photos : cause, vérification, classe IQOA."
      - "IQOA, VSC et IQOA+ comparées, question par question, et ce que chacune fait gagner."
      - "De la fiche de visite au tableau de bord : huit ponts rangés en quatre files d'action."
      - "Le même pont noté sur trois fiches remplies, et des croquis avant et après travaux."
      - "Calculer l'affouillement d'une pile, et dire si sa semelle tient encore."
      - "Limiter, fermer ou étayer, puis dater les travaux : moins de 3 mois, 1 an, 5 ans, 10 ans."
      - "Un pont-dalle de 1962 : trois désordres cotés, calculés et classés par échéance."
    limites:
      - "Il ne traite ni le séisme, ni les ponts à câbles, ni les murs de soutènement. Il ne remplace pas une inspection détaillée."
  methodes:
    pour:
      - "L'IRP : la chance qu'un désordre grave arrive dans l'année. Ses formules, ses seuils, et un exemple à refaire à la main."
      - "IQOA+ : huit champs de plus sur la fiche de visite d'un pont, et ce qui existait déjà pour chacun."
      - "Les méthodes publiées dont elles partent, avec les liens pour les lire."
      - "Une fiche vierge de chaque, à imprimer."
    limites:
      - "Ce sont des propositions : elles ne sont pas encore appliquées, et personne ne les a validées. Les essais à faire y sont décrits."
  theorie:
    pour:
      - "Pourquoi un mur tombe ou s'écrase, et pourquoi tout part d'un joint qui s'ouvre."
      - "Les formules du mur, de l'appui, de l'arc et du soutènement, démontrées puis comparées à l'Eurocode 6."
      - "Relier une fissure à la force qui la crée : tassement, froid, poussée du toit, charge locale."
      - "Ce qu'apportent les boutisses, et le harpage des angles."
      - "Une cheminée industrielle de 37 m : poids, vent, chaleur, tassement, avec des photos."
      - "Les pages du site face à quatre exemples publiés, écarts compris."
    limites:
      - "Ni séisme, ni feu, ni maçonnerie armée. Elle explique les formules ; pour calculer un mur, prenez le guide Maçonnerie ou la page Mur."
  python:
    pour:
      - "Comprendre ce que fait un programme de calcul, sans avoir jamais programmé."
      - "Cinq recherches par essais : portée, aciers d'une poutre ou d'une dalle, section de bois, profilé de renfort."
      - "Les charges d'un plancher, couche par couche."
      - "Écrire une fiche de calcul à imprimer : données, résultats, ce qui n'est pas vérifié."
      - "Contrôler un logiciel en une minute, et la même poutre calculée avec CalcDiag."
    limites:
      - "Des vérifications simples, sur deux appuis : ni assemblages, ni éclisse, ni bâtiment entier."
      - "Les programmes ne sont pas dans le PDF. Ils se trouvent dans le dépôt GitHub du projet, dossier travail/note_calcul-structure_python/exemples."
classeurs_titre: "Les classeurs Excel"
classeurs_texte: "Des feuilles de calcul à remplir et à garder avec votre dossier. Chacune s'ouvre sur un exemple inventé."
telecharger: "Télécharger le classeur"
pour_titre: "Ce qu'il calcule"
corrections_titre: "Corrigé pour cette version"
limites_titre: "Ce qu'il ne fait pas"
version: "Excel, {poids}, {version}. Pas encore relu par un ingénieur extérieur."
classeurs:
  - fichier: "calcdiag_classeur-carottes.xlsx"
    titre: "Carottes de béton"
    texte: "Tirer d'une série de carottes la résistance du béton en place."
    pour:
      - "8 carottes ou plus : la règle statistique de la norme EN 13791 de 2019."
      - "3 à 7 carottes : la plus faible valeur, si les résultats sont assez groupés."
      - "Essais de fendage : la résistance en traction, et une estimation de la compression."
      - "Un test signale la carotte qui s'écarte trop des autres."
    corrections:
      - "Si aucune méthode n'était applicable, la synthèse concluait quand même que le béton était au niveau requis. Elle dit maintenant qu'il n'y a pas de conclusion."
    limites:
      - "Il ne combine pas les carottes avec le scléromètre ou les ultrasons."
      - "Ses coefficients viennent de deux documents publics, cités dans le classeur, et non du texte de la norme."
  - fichier: "calcdiag_classeur-poutre-beton.xlsx"
    titre: "Poutre en béton armé existante"
    texte: "Comparer ce que la poutre portait à l'origine et ce qu'elle porte encore, avec ses aciers rouillés et son béton mesuré."
    pour:
      - "Flexion, effort tranchant près de l'appui et en travée, ancrage des barres."
      - "Contraintes en service, ouverture des fissures et flèche."
      - "La part des charges d'exploitation que la poutre peut encore recevoir."
    corrections:
      - "Quand la carbonatation atteignait les barres principales, le classeur ne parlait que des cadres. Il cite maintenant les deux."
      - "Quand les barres du haut étaient très tendues, la résistance en flexion était surestimée, de 5 à 8 % dans nos essais. C'est corrigé."
      - "La flèche ne comptait pas le retrait du béton, et le disait. Elle le compte maintenant (feuille Calculs, partie 12)."
      - "Portée, largeur d'appui, longueur de la zone d'appui et poids du béton ne se changent plus que dans la colonne « théorique » : dans l'autre, ils étaient ignorés sans avertissement."
    limites:
      - "Une seule travée, sur deux appuis, et une section rectangulaire : ni poutre continue, ni table de compression."
      - "La rouille réduit la section des barres, pas leur adhérence au béton."
      - "La résistance des carottes y suit l'ancienne norme de 2007, remplacée en 2019."
  - fichier: "calcdiag_classeur-linteau-beton.xlsx"
    titre: "Linteau en béton armé"
    texte: "Dire si un linteau ancien, aux aciers rouillés, porte encore le mur au-dessus."
    pour:
      - "Flexion, effort tranchant, ancrage des barres et appui sur la maçonnerie."
      - "Le diamètre de barre restant au-dessous duquel la flexion ne passe plus."
      - "L'avancée de la carbonatation dans l'enrobage."
    corrections:
      - "Des cadres trop rares étaient comptés dans la résistance. Ils ne le sont plus, et une ligne les signale."
      - "Avec beaucoup d'acier, le moment résistant était surestimé, ou même négatif. Il est maintenant limité par le béton."
      - "La maçonnerie sous l'appui est comptée plus prudemment : pas de majoration au bord d'une ouverture, et coefficient partiel de 3,0."
    limites:
      - "La flèche n'est pas calculée."
      - "La charge en triangle à 60° est un usage : elle demande un mur sain, sans fissure en escalier."
      - "L'adhérence des barres lisses reste à vérifier dans le texte d'origine."
  - fichier: "calcdiag_classeur-mur-maconnerie.xlsx"
    titre: "Mur porteur en brique"
    texte: "Dire si une poutre peut s'appuyer sur la brique, et si le mur porte le plancher."
    pour:
      - "La charge d'une poutre posée sur le mur, et l'aire d'appui qu'il lui faudrait."
      - "La compression du mur sous un plancher, en tête et à mi-hauteur."
    corrections:
      - "Avec une charge très décalée, la résistance devenait négative et le classeur affichait « OK ». Il affiche maintenant « NOK »."
      - "Une poutre trop près de la face du mur est signalée."
      - "Près d'un bord, la charge ne s'étale plus au-delà du mur."
      - "La maçonnerie est comptée comme dans la page du site : réduction de 20 % pour les murs de plusieurs briques d'épaisseur, et coefficient partiel de 3,0."
    limites:
      - "Il s'arrête à un élancement de 15, car il néglige le fluage. La norme va jusqu'à 27."
      - "Ni vent, ni poussée de charpente, ni faux aplomb."
      - "La poutre et le plancher sont vérifiés à part, sans être additionnés."
  - fichier: "calcdiag_classeur-poteau-semelle.xlsx"
    titre: "Poteau en béton armé et sa semelle"
    texte: "Suivre la charge du poteau jusqu'au sol, avec des aciers rouillés."
    pour:
      - "Compression et flambement du poteau, écartement des cadres."
      - "Pression sur le sol, à partir d'un essai au pressiomètre."
      - "Semelle armée ou non armée, et côté de semelle qu'il faudrait."
    corrections:
      - "En service, le sol paraissait 20 % trop résistant : un coefficient de 1,2 manquait."
      - "Pour un poteau rectangulaire, le débord de la semelle et le flambement suivent maintenant le petit côté."
      - "Le côté de semelle nécessaire tient aussi compte du calcul en service."
    limites:
      - "Charge centrée seulement, sur une semelle carrée. Ni tassement, ni poinçonnement."
      - "La formule du poteau vient des Recommandations professionnelles françaises, que nous n'avons pas pu relire dans le texte. La semelle est supposée du même béton que le poteau."
  - fichier: "calcdiag_classeur-semelle-filante.xlsx"
    titre: "Semelle filante sous un mur"
    texte: "Dire si la fondation d'un mur ancien porte le mur et les charges ajoutées."
    pour:
      - "La pression sur le sol, à partir d'un essai au pressiomètre."
      - "La semelle en béton non armé ou en moellons."
      - "La largeur qu'il faudrait."
    corrections:
      - "En service, le sol paraissait 20 % trop résistant : un coefficient de 1,2 manquait."
      - "La largeur nécessaire tient aussi compte du calcul en service."
    limites:
      - "Charge centrée seulement, sans calcul du tassement."
      - "Dans les moellons, l'étalement de la charge à 30° est une règle de l'art, à confirmer."
  - fichier: "calcdiag_classeur-contre-calcul.xlsx"
    titre: "Contre-calcul d'une poutre"
    texte: "Refaire en une minute le résultat d'un logiciel, et voir d'où vient l'écart."
    pour:
      - "Quatre feuilles : poutre en bois, poutre en acier, poutre en béton armé, charges d'un plancher."
      - "Le moment, l'effort tranchant, la flèche et le taux, avec la formule à côté de chaque résultat."
      - "Le rapport entre la valeur annoncée et la valeur recalculée, et la cause la plus courante d'un tel rapport : unité, charges majorées deux fois, console, largeur portée."
    limites:
      - "Poutres sur deux appuis, charge répartie. Ni assemblages, ni déversement, ni feu."
      - "Un accord écarte une faute de saisie ou d'unité, pas une mauvaise hypothèse : une portée mal mesurée donne deux fois le même résultat faux."
      - "La cause affichée est une piste, pas une preuve."
---

## Bien se servir des classeurs

1. **Ne remplissez que les cases jaunes.** Les autres contiennent les formules. Dans la poutre, les cases grises de l'état actuel reprennent l'état d'origine : changez-les si vous avez mesuré autre chose.
2. **Remplacez tout l'exemple.** Une valeur de l'exemple laissée en place fausse le résultat sans prévenir. Dans les classeurs du linteau, du mur, du poteau, de la semelle et du contre-calcul, une case de nombre vide bloque la conclusion.
3. **Lisez la synthèse**, puis les alertes de chaque feuille.
4. **Cherchez le signe ⚠.** Il marque une valeur que nous n'avons pas pu relire dans le texte officiel : confirmez-la avant de vous y fier.

## Passer des carottes à la poutre

Le classeur des carottes suit la norme de 2019, plus récente que celle de la poutre. Pour l'utiliser dans la poutre, laissez vides les cases des carottes et entrez la résistance f<sub>ck</sub> trouvée dans la colonne « résiduel », à la ligne « fck théorique ».

## Classeur ou page du site ?

La page [{onglet:poutre}](lien:poutre) répond plus vite, accepte les doutes et fait une note en PDF. Le classeur de la poutre montre toutes ses formules, compare l'état d'origine à l'état actuel, et calcule aussi les fissures. La page [{onglet:ouvrage}](lien:ouvrage) traite aussi les carottes, sans le fendage. Les autres classeurs ont aussi leur page : [{onglet:linteau}](lien:linteau), [{onglet:mur}](lien:mur), [{onglet:poteau}](lien:poteau) et [{onglet:filante}](lien:filante). Leurs hypothèses ne sont pas toujours les mêmes : deux résultats différents ne veulent pas forcément dire une erreur.

## Comment les classeurs sont contrôlés

Pour chaque classeur, 40 cas tirés au hasard ont été recalculés par un second programme, écrit à part. Les résultats sont les mêmes, sauf pour la poutre, où l'écart reste sous 1,5 %, car la flèche et les moments y sont calculés avec un autre découpage. Pour le contre-calcul, 24 cas portent sur ses quatre feuilles, avec des erreurs glissées exprès : le classeur a chaque fois affiché la cause prévue. Cela montre que les formules sont bien appliquées, pas que la méthode convient à votre ouvrage.

## Droits

Les classeurs et les sept notes suivent la licence du site, EUPL 1.2 : vous pouvez les utiliser, les modifier et les diffuser sous la même licence. L'avis reste celui de l'ingénieur qui signe.
