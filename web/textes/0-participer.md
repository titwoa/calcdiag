---
# Accueil : ce qu'il reste à faire, et comment participer. Une ligne faite se retire d'ici ; elle reste dans l'historique de Git.
# Le lien vers GitHub s'affiche quand « avis: ouvert » vaut true dans 0-site.md. Les limites de chaque page sont reprises toutes seules de « Ce que cette page ne vérifie pas ».
titre: "Ce qu'il reste à faire, et comment participer"
chapeau: "Ce qui n'est pas vérifié, ce qui manque, et comment aider."
texte: "Ce site est un travail en cours. Voici ce qui n'est pas encore vérifié, les questions qui restent ouvertes et ce qui manque. Un ingénieur, un artisan ou un curieux peut faire avancer chacune de ces lignes."
lien: "Voir le projet sur GitHub"
suivre: "Voir les questions déjà posées"
attente: "Le projet n'est pas encore sur GitHub : le lien s'affichera ici à la mise en ligne."
groupes:
  - nom: "À préciser"
    chapeau: "Des règles employées ici, mais pas encore lues dans le texte officiel."
    points:
      - "**Annexes nationales françaises** des Eurocodes : elles peuvent changer les charges d'usage, les limites de flèche et des coefficients de sécurité."
      - "**Mur sous charge concentrée** (DTU 23.1, article 4.2.2.4) : la pente de diffusion vient d'un résumé en ligne de l'édition de 1993."
      - "**Boulons entre bois et Kerto** (Eurocode 5, 8.6 et 8.7) : formules écrites de mémoire, à confronter au texte."
      - "**Dallages** (DTU 13.3) : l'édition de décembre 2021 n'a été lue qu'en partie, sur une copie non officielle, sans ses formules."
      - "**Carottes de béton** : NF EN 13791/CN et NF EN 12504-1 restent à lire."
      - "**Murs de soutènement** (NF P94-281) : la norme est connue par le guide du Cerema de 2017, pas par son texte."
      - "**Classes de boulons et d'écrous** (ISO 898-2) et **normes de dessin** (ISO 128, 129, 5457 et 7200) : restent à lire."
  - nom: "Questions à lever"
    chapeau: "Il faut l'avis d'un spécialiste, ou un cas réel."
    points:
      - "**Relecture par un ingénieur structure** : aucun n'a encore relu les calculs."
      - "**Un cas réel** : comparer le verdict à une note de calcul faite par un bureau d'études, ou à un essai de chargement. Un seul est fait, et en partie : les coefficients de sécurité du sol, avec un rapport géotechnique."
      - "**Renfort d'une poutre en bois** : a-t-on la place de passer la clé dans le creux du U ? Les têtes des boulons d'âme gênent-elles contre le bois ?"
      - "**Limites de flèche** : lesquelles retenir pour un ouvrage ancien qui a déjà fléchi ?"
      - "**Mur en maçonnerie** : quelle diffusion retenir sous une charge concentrée ? Les pages comptent 30° sur la moitié haute du mur, d'après l'Eurocode 6 (6.1.3), et rien de plus en dessous."
  - nom: "À améliorer"
    chapeau: "Ce que le site ne sait pas encore faire."
    points:
      - "**Arcs et voûtes** : les arcs brisés, les voûtes d'arêtes, et un appui qui s'écarte."
      - "**Poteau métallique**, portique et stabilité d'ensemble d'une charpente ; colonnes en fonte."
      - "**Charpentes en bois** : poteau, panne en biais, assemblages traditionnels."
      - "**Vent, neige et séisme** : la page demande les charges, elle ne les calcule pas."
      - "**Mur de soutènement** : la charge concentrée proche, le séisme, la stabilité de la pente entière, les gabions."
      - "**Pieux et micropieux** ; planchers mixtes acier-béton."
      - "**Semelle décalée** : la rotation, et la poussée sur le mur."
      - "**Mur en béton armé** : sa résistance, ses armatures, plusieurs charges concentrées proches."
      - "**Tenue au feu** de l'acier, de la maçonnerie et des planchers à poutrelles."
      - "**Assemblages** : les platines qui reprennent un moment, les chevilles dans le béton."
      - "**Photos de vrais chantiers**, à la place des photos d'illustration."
limites_titre: "Les limites de chaque page"
limites_texte: "Chaque page dit, à la fin de ses explications, ce qu'elle ne vérifie pas."
participer_titre: "Comment participer"
participer:
  - nom: "Poser une question, signaler une erreur"
    mot: "une « Issue »"
    texte: "Le plus simple, sans rien connaître à la programmation. Sous chaque page, « Une question, un commentaire ? » prépare le message, avec vos valeurs si vous le voulez. Il faut un compte GitHub gratuit. Le message est public. Les défauts déjà connus sont listés dans le fichier DEFAUTS.md."
  - nom: "Relire une page, si vous êtes ingénieur structure"
    mot: "la fiche de relecture"
    texte: "Une page à la fois suffit. La fiche à copier est sur la page Méthode. Votre nom n'est publié qu'avec votre accord écrit."
  - nom: "Corriger un texte"
    mot: "une « Pull Request »"
    texte: "Tous les textes sont dans le dossier « textes », un fichier par page. Sur GitHub, ouvrez le fichier, cliquez sur le crayon, corrigez, puis proposez la modification. Rien ne change sur le site avant relecture."
  - nom: "Modifier un calcul"
    mot: "une « Issue », puis une « Pull Request »"
    texte: "Parlons-en d'abord. Donnez l'article de la norme et un exemple résolu, avec ses nombres. Chaque calcul est refait par un second programme, écrit à part, et GitHub relance des cas de référence : la modification n'est acceptée que si tout concorde."
regle: "Ne joignez ni nom, ni adresse, ni plan d'un client, ni copie d'une norme : tout est public, et les normes sont protégées par le droit d'auteur. Citez l'article et reformulez."
---

## Reprendre le projet sur votre ordinateur

### Le site

Il faut [Git](https://git-scm.com/) et [Node.js](https://nodejs.org/) 26. Ces commandes copient le projet et lancent le site ; l'adresse à ouvrir s'affiche dans le terminal. Un texte corrigé s'y voit aussitôt.

```sh
git clone https://github.com/titwoa/calcdiag.git
cd calcdiag/web
npm ci
npm run dev
```

Les textes sont dans [web/textes](https://github.com/titwoa/calcdiag/tree/main/web/textes), les calculs dans [web/src/calcul](https://github.com/titwoa/calcdiag/tree/main/web/src/calcul).

### Les guides et les notes

Leurs sources sont dans [travail](https://github.com/titwoa/calcdiag/tree/main/travail), en Typst. Les outils à installer et la marche à suivre sont dans le [mode d'emploi](https://github.com/titwoa/calcdiag/blob/main/livrables/HOWTO.pdf), les règles à respecter dans [CONTRIBUTING.md](https://github.com/titwoa/calcdiag/blob/main/CONTRIBUTING.md).

## Les documents à se procurer soi-même

Les documents protégés ne sont pas dans la copie : son dossier `DE/` est vide. La page [À propos](lien:colophon) dit pourquoi.

Pour construire le site : rien. Pour refaire une partie du reste :

- **[Programme de vente ArcelorMittal V2026-3](https://constructalia.arcelormittal.com/files/V2026_3_Sales%20programme_FR_EN_DE--123b7234b68e0b1b5576b03bb791a537.pdf)**, pour relire les cotes des profilés. À placer dans `DE/catalogues/arcelormittal/`, sous le nom `ArcelorMittal_Programme_de_vente_2026-3.pdf`. Sans lui, les cotes déjà relevées servent.
- **[Avis technique KP1 3.1/18-957_V4](https://www.batipedia.com/atecstream/pdfDoc/UQOC-4.pdf)**, page 24, pour vérifier les résistances des poutrelles. Sans lui, les valeurs déjà relevées servent.
- **[Police Satoshi](https://www.fontshare.com/fonts/satoshi)**, à placer dans `travail/assets/fonts/`, pour refaire les guides à l'identique. Sans elle, leur mise en page change.

Les autres documents ne servent qu'à vérifier une règle. Chacun est cité, avec son édition et son adresse quand elle existe, dans la bibliographie des guides ; ce qui a été lu, et ce qui ne l'a pas été, est sur la page [Méthode](lien:methode).
