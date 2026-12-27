---
# Page « Classeurs » : les fichiers Excel de public/classeurs, écrits par « just classeurs-site ». Une correction faite au classeur s'ajoute ici, sous « corrections ».
titre: "Classeurs Excel"
chapeau: "Des feuilles de calcul à télécharger, à remplir et à garder avec votre dossier. Chacune s'ouvre sur un exemple inventé."
telecharger: "Télécharger le classeur"
pour_titre: "Ce qu'il calcule"
corrections_titre: "Corrigé pour cette version"
limites_titre: "Ce qu'il ne fait pas"
version: "Version du 27/12/2026, {poids}. Pas encore relu par un ingénieur extérieur."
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
      - "Portée, largeur d'appui, longueur de la zone d'appui et poids du béton ne se changent plus que dans la colonne « théorique » : dans l'autre, ils étaient ignorés sans avertissement."
    limites:
      - "Une seule travée, sur deux appuis, et une section rectangulaire : ni poutre continue, ni table de compression."
      - "La rouille réduit la section des barres, pas leur adhérence au béton."
      - "La résistance des carottes y suit l'ancienne norme de 2007, remplacée en 2019."
---

## Bien s'en servir

1. **Ne remplissez que les cases jaunes.** Les autres contiennent les formules. Dans la poutre, les cases grises de l'état actuel reprennent l'état d'origine : changez-les si vous avez mesuré autre chose.
2. **Remplacez tout l'exemple.** Une valeur oubliée fausse le résultat sans prévenir.
3. **Lisez la synthèse**, puis les alertes de chaque feuille.

## Passer des carottes à la poutre

Le classeur des carottes suit la norme de 2019, plus récente que celle de la poutre. Pour l'utiliser dans la poutre, laissez vides les cases des carottes et entrez la résistance f<sub>ck</sub> trouvée dans la colonne « résiduel », à la ligne « fck théorique ».

## Classeur ou page du site ?

La page [{onglet:poutre}](lien:poutre) répond plus vite, accepte les doutes et fait une note en PDF. Le classeur montre toutes ses formules, compare l'état d'origine à l'état actuel, et calcule aussi les fissures. La page [{onglet:ouvrage}](lien:ouvrage) traite aussi les carottes, sans le fendage.

## Comment ils sont contrôlés

Pour chaque classeur, 40 cas tirés au hasard ont été recalculés par un second programme, écrit à part. Les carottes donnent les mêmes résultats. Pour la poutre, l'écart reste sous 1,2 %, car la flèche et les moments y sont calculés avec un autre découpage. Cela montre que les formules sont bien appliquées, pas que la méthode convient à votre ouvrage.

## Droits

Ces classeurs suivent la licence du site, EUPL 1.2 : vous pouvez les utiliser, les modifier et les diffuser sous la même licence. L'avis reste celui de l'ingénieur qui signe.
