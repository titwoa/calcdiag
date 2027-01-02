#import "assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Mode d'emploi")

#show: doc => documentation_mdl(
  titre:       "Mode d'emploi",
  sous-titre:  "CalcDiag : le site, les guides et les classeurs",
  societe:     "CalcDiag",
  slogan:      "HOWTO",
  auteur:      "OLT",
  version:     "1.0",
  version-date: "30/12/2026",
  version-description: "première version",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

#show table: set par(justify: false)

Les commandes se lancent dans un terminal ouvert dans le dossier `calcdiag`. `just` seul en donne la liste.

= Lire ce qui existe déjà

*Objectif* : trouver un document ou un calcul, sans rien installer.

*Résultat attendu* : un PDF, un classeur ou le site ouvert.

+ Ouvrir le dossier `livrables/`.
+ Double-cliquer sur `calcdiag.html` : c'est le site entier, sans connexion.
+ Les six guides sont les PDF dont le nom commence par `guide_` : un pour les investigations, un par famille de calcul ; les sept notes sont `note_normes_diagnostic-structure.pdf`, `note_diagnostic_bati-ancien.pdf`, `note_pronostic_ouvrages-existants.pdf`, `note_diagnostic_ponts.pdf`, `note_methodes_irp-iqoa-plus.pdf`, `note_theorie_maconnerie.pdf` et `note_calcul-structure_python.pdf`.
+ Les sept classeurs Excel sont dans `livrables/classeurs/`.

*Contrôle* : `just etat-pdf` dit quels PDF sont présents, et lesquels sont à refaire.

= Travailler sur un autre ordinateur

*Objectif* : retrouver le même dossier, puis pouvoir tout refaire.

*Résultat attendu* : le dossier `calcdiag`, avec ses documents de référence (`DE/`), qui viennent du dépôt privé.

+ `gh auth login` : se connecter à GitHub avec le compte `titwoa`, ou un compte invité au dépôt privé.
+ `git clone --recurse-submodules https://github.com/titwoa/calcdiag.git`, puis `cd calcdiag`.
+ `just documents` : règle la mise à jour de `DE/`, ou le télécharge s'il est vide.
+ `just outils` : la liste des programmes, et à quoi sert chacun. Installer ceux qui manquent et dont vous avez besoin.
+ `just installer` : les bibliothèques.
+ Au retour sur un ordinateur déjà prêt : `git pull`. `DE/` suit.

*Contrôle* : `just outils` ne signale plus de manque utile, puis `just controle` se termine sans erreur.

= Modifier un texte du site

*Objectif* : corriger une phrase, une aide ou une alerte.

*Résultat attendu* : la page corrigée, à l'écran.

+ `just web-dev`, puis ouvrir l'adresse affichée.
+ Ouvrir le fichier de la page dans `web/textes/`, par exemple `web/textes/5-poutre.md`. Le mode d'emploi des textes est dans `web/textes/0-LISEZMOI.md`.
+ Enregistrer : la page se met à jour seule. `Ctrl+C` arrête l'aperçu.
+ `just web` : le site complet, et `livrables/calcdiag.html`.

*Contrôle* : `just web` s'arrête si un texte manque ou si un calcul change.

= Modifier un calcul du site

*Objectif* : corriger une formule ou une règle.

*Résultat attendu* : le site et le second programme donnent le même nombre.

+ Modifier le moteur, par exemple `web/src/calcul/moteur-poutre.js`.
+ Modifier aussi le second programme, dans `travail/outils/controle_*.py`, sans recopier la formule.
+ Corriger la règle dans `web/textes/0-regles.md`, et le guide s'il la donne.
+ `just controle`.
+ Si le changement est voulu, réécrire les témoins : `node web/controles/lancer.mjs --figer`. Le dire dans le message du commit.

*Contrôle* : `just controle` affiche « Contrôle réussi », « Lignes affichées : contrôle réussi » et la ligne « correspondance site et guides ».

Si la correspondance s'arrête sur une règle, relire l'autre côté. Puis figer, par exemple : `just correspondance-revue ec2-fleches`.

= Modifier un guide

*Objectif* : corriger une page d'un guide.

*Résultat attendu* : le PDF dans `livrables/`, et sa copie dans le site.

+ Modifier le texte dans `travail/guides_calcul/textes/`, ou la mise en page dans `travail/guides_calcul/content/`. Les chapitres de `content/site/` sont tirés du site : corriger la page dans `web/textes/`.
+ `just compiler beton`, puis `just apercu beton 12` pour voir la page 12 du guide Béton armé.
+ Titre, couverture, version et parties d'un guide : `travail/guides_calcul/donnees/guides.json`.
+ `just publier`.
+ `just web`, si des pages ont bougé : les renvois du site suivent.

*Contrôle* : `just etat-pdf` affiche les guides à jour.

La note sur le pronostic se refait par `just note-pronostic`, simulations comprises ; son mode d'emploi est `livrables/HOWTO_note-pronostic.pdf`. La note du diagnostic a son propre mode d'emploi, `livrables/HOWTO_note-diagnostic.pdf`. Elle se refait par `just note-diagnostic`. Celle des bâtiments anciens se refait par `just note-ancien` ; son mode d'emploi, `livrables/HOWTO_note-ancien.pdf`, explique aussi comment faire une autre note avec la même couverture. Celle des ponts se refait par `just note-ponts` ; son mode d'emploi est `livrables/HOWTO_note-ponts.pdf`.

= Faire la note d'un bâtiment

*Objectif* : passer d'un relevé Excel à une note de deux pages.

*Résultat attendu* : `livrables/dossiers/Combe/`, avec le classeur rempli et la note en PDF.

+ Copier `releves/Releves_Combe.xlsx`, l'atelier d'exemple, sous un nouveau nom dans le même dossier, et le remplir.
+ `just dossier Combe` refait l'exemple. Pour votre fichier, mettre son nom à la place de `Combe`.

*Contrôle* : comparer trois valeurs de la note au relevé : une portée, une épaisseur, une charge.

Le dépôt est public : ne jamais y envoyer le relevé d'un client.

= Faire relire un calcul

*Objectif* : remettre à un ingénieur de quoi juger une page.

*Résultat attendu* : un PDF par page, dans `livrables/relecture/`.

+ `just relecture feu arc` pour deux pages, ou `just relecture` pour toutes.
+ Envoyer le PDF. L'ingénieur refait un cas sur trois avant de lire les résultats.
+ Reporter son avis dans `web/textes/0-relectures.md` : la page du site n'affiche plus « pas encore relu ».

*Contrôle* : ouvrir le PDF, vérifier les trois cas et la fiche à rendre.

= Tout refaire, puis publier le site

*Objectif* : mettre en ligne une version contrôlée.

*Résultat attendu* : la nouvelle version sur `regrain.fr/calcdiag`.

+ `just pdf` : tous les PDF, puis leur état.
+ `just web`, puis `just web-essai` : le site est ouvert et manœuvré sans fenêtre.
+ Vérifier qu'aucun fichier ne contient de donnée de client ni de mot de passe : tout est public.
+ Envoyer la branche `main` sur GitHub. La mise en ligne est automatique, après un nouveau contrôle.

*Contrôle* : le pied de page du site porte la date et le commit du jour.
