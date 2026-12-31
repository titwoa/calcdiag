#import "assets/templates/documentation_mdl.typ": *

#_partie-courante.update("Les deux dépôts")

#show: doc => documentation_mdl(
  titre:       "Comment CalcDiag est rangé",
  sous-titre:  "Un dépôt public, un dépôt privé : à lire sans rien savoir de l'informatique",
  societe:     "CalcDiag",
  slogan:      "Présentation",
  auteur:      "OLT",
  version:     "1.0",
  version-date: "31/12/2026",
  version-description: "première version",
  logo:        "../logo/logo_calcdiag.svg",
  tdm-profondeur: 1,
  doc,
)

#show table: set par(justify: false)

#let vert = rgb("#0F6B78")
#let rouge = rgb("#A5322B")
#let boite(titre, qui, couleur, corps) = block(width: 100%, stroke: 1.2pt + couleur, radius: 5pt, clip: true, {
  set par(justify: false)
  block(width: 100%, fill: couleur, inset: 8pt, above: 0pt, below: 0pt, text(fill: white)[*#titre* #if qui != [] [#h(1fr) #qui]])
  block(width: 100%, inset: 9pt, above: 0pt, below: 0pt, corps)
})
#let puce(c, t) = box(fill: c.lighten(85%), radius: 3pt, inset: (x: 6pt, y: 4pt), text(size: 9pt, t))
#let orange = rgb("#B86E00")
// Graphe de branches : une ligne par branche, un point par étape ; positions en cm
#let trait(x1, y1, x2, y2, c, tirets: false) = place(line(start: (x1 * 1cm, y1 * 1cm), end: (x2 * 1cm, y2 * 1cm), stroke: (paint: c, thickness: if tirets { 1pt } else { 2.6pt }, dash: if tirets { "dashed" } else { none }, cap: "round")))
#let virage(x1, y1, x2, y2, c) = place(curve(stroke: (paint: c, thickness: 2.6pt, cap: "round"), curve.move((x1 * 1cm, y1 * 1cm)), curve.cubic(((x1 + x2) / 2 * 1cm, y1 * 1cm), ((x1 + x2) / 2 * 1cm, y2 * 1cm), (x2 * 1cm, y2 * 1cm))))
#let etape(x, y, c, plein: true) = place(dx: (x - 0.17) * 1cm, dy: (y - 0.17) * 1cm, circle(radius: 0.17cm, fill: if plein { c } else { white }, stroke: 2pt + c))
#let mot(x, y, corps, larg: 2.6, c: luma(50), cote: center) = place(dx: (x - if cote == center { larg / 2 } else { 0 }) * 1cm, dy: y * 1cm, box(width: larg * 1cm, align(cote, { set par(justify: false, leading: 0.4em); text(size: 8.3pt, fill: c, corps) })))
#let graphe(h, legende, corps) = figure(kind: image, supplement: [Figure], caption: legende, block(width: 100%, height: h * 1cm, breakable: false, stroke: 0.6pt + luma(200), radius: 4pt, align(left + top, corps)))

= L'idée en une image

Un *dépôt* est un dossier rangé sur internet, chez GitHub, qui garde aussi toutes ses versions passées. CalcDiag en a deux.

#figure(kind: image, supplement: [Figure], caption: [Les deux dépôts. Le privé se loge dans le public, à la place du dossier `DE/`.],
  align(left, boite([calcdiag], [public : tout le monde peut lire], vert, {
    [Ce que CalcDiag produit, et ce qui sert à le fabriquer.]
    v(0.2em)
    [#puce(vert)[le site] #puce(vert)[les guides et les notes] #puce(vert)[les classeurs Excel] #puce(vert)[les programmes]]
    v(0.4em)
    pad(x: 0.4cm, boite([calcdiag-documents], [privé : sur invitation], rouge, [Ce que l'on a consulté : normes, DTU, catalogues, guides. *On n'a pas le droit de les rediffuser.* \ Sur l'ordinateur, c'est le dossier `DE/`. Pour un visiteur, ce dossier est vide.]))
  })))

*Une comparaison.* Le dépôt public est la vitrine et l'atelier d'un artisan : on entre, on regarde, on peut même copier ses outils. Le dépôt privé est sa bibliothèque, fermée à clé : elle contient des livres achetés, que l'artisan consulte mais ne photocopie pas pour ses clients.

= Pourquoi deux dépôts

Une norme se vend. L'avoir trouvée sur internet, ou l'avoir reçue d'un employeur, ne donne pas le droit de la redonner. Mettre ces documents dans un dépôt public reviendrait à les distribuer.

CalcDiag garde donc dans le public seulement ce qu'il a le droit de montrer : ses textes, ses calculs, et la *référence* de chaque document consulté.

#pagebreak(weak: true)
= Ce qu'il y a dans le dépôt public

#table(columns: (3.6cm, 1fr, 1fr),
  table.header([*Dossier*], [*Ce qu'on y trouve*], [*Qui l'ouvre*]),
  [`livrables/`], [Les documents finis : guides, notes, classeurs, le site en un seul fichier], [Tout le monde. *C'est le seul dossier utile pour lire*],
  [`web/`], [Le site de calcul. Ses textes sont dans `web/textes/`], [Qui corrige le site],
  [`travail/`], [Les textes d'origine des guides et des notes, les dessins, les programmes], [Qui écrit ou calcule],
  [`releves/`], [Le relevé d'un bâtiment inventé, pour l'exemple], [Qui essaie un calcul],
  [`DE/`], [L'emplacement du dépôt privé (« données d'entrée »)], [Les personnes invitées],
)

= Du texte au site

On travaille par étapes. Chaque étape enregistrée est un *point*. Les points se suivent sur une *branche*, comme les stations d'une ligne de métro. La branche principale s'appelle `main` : ce qui y arrive est mis en ligne.

#graphe(6.6, [Une ligne par branche, un point par étape. Le temps va de gauche à droite.], {
  mot(0.2, 0.75, [*proposition* \ d'un relecteur], larg: 2.5, c: orange, cote: left)
  mot(0.2, 2.65, [*main* \ dépôt public], larg: 2.5, c: vert, cote: left)
  mot(0.2, 5.0, [*main* \ dépôt privé], larg: 2.5, c: rouge, cote: left)
  trait(2.9, 3, 15.6, 3, vert)
  virage(5.6, 3, 7.4, 1.1, orange); trait(7.4, 1.1, 9.2, 1.1, orange); virage(9.2, 1.1, 11, 3, orange)
  trait(2.9, 5.3, 13.2, 5.3, rouge)
  trait(3.6, 5.1, 3.6, 3.2, luma(120), tirets: true); trait(13.2, 5.1, 13.2, 3.2, luma(120), tirets: true)
  for x in (3.6, 5.6, 8.3, 11, 13.2, 15.2) { etape(x, 3, vert) }
  for x in (7.4, 9.2) { etape(x, 1.1, orange) }
  for x in (3.6, 13.2) { etape(x, 5.3, rouge) }
  mot(5.6, 3.35, [un guide corrigé]); mot(8.3, 3.35, [une note ajoutée]); mot(11, 3.35, [correction acceptée]); mot(15.2, 3.35, [en ligne], larg: 1.4)
  mot(8.3, 0.35, [« cette formule est fausse »], larg: 4.5, c: orange)
  mot(3.6, 5.65, [les normes]); mot(13.2, 5.65, [un DTU de plus])
  mot(8.4, 4.35, [pointillés : le public note *quelle version* du privé il utilise, jamais son contenu], larg: 7.4)
})

- *Le trait vert* ne s'arrête jamais : c'est le projet.
- *Le trait orange* est un détour. Un relecteur propose, sans rien casser. Si l'idée est bonne, son trait rejoint le vert ; sinon il s'arrête là.
- *Le trait rouge* vit sa vie à côté. Il n'avance que si l'on ajoute une norme ou un catalogue.

Avant chaque mise en ligne, GitHub refait les contrôles. S'ils échouent, l'ancienne version du site reste en place.

Rien ne s'efface : chaque envoi garde sa date, son auteur et la version d'avant. C'est pratique pour revenir en arrière. C'est aussi un piège : *un document envoyé par erreur dans le public y reste, même supprimé ensuite.*

= Qui voit quoi

#table(columns: (1fr, 2.2cm, 2.2cm, 3.6cm),
  table.header([*Personne*], [*Lit le public*], [*Lit le privé*], [*Modifie*]),
  [Un visiteur], [oui], [non], [propose seulement],
  [Un relecteur], [oui], [non], [propose seulement],
  [Une personne invitée au dépôt privé], [oui], [oui], [le privé],
  [Olivier], [oui], [oui], [les deux],
)

Un relecteur n'a pas besoin du dépôt privé : on lui envoie un PDF.

*Inviter quelqu'un au dépôt privé ?* GitHub le permet. Mais c'est lui transmettre les documents, et confier une norme à un ami reste une diffusion. Mieux vaut lui donner la référence ou l'adresse officielle. Autre point : une personne invitée peut aussi modifier et supprimer.

= Installer CalcDiag sur un autre ordinateur

Pour lire, il n'y a rien à installer : ouvrir #link("https://regrain.fr/calcdiag/")[regrain.fr/calcdiag].

Pour continuer l'édition, une seule commande rapporte les deux dépôts, une fois connecté à GitHub :

```sh
git clone --recurse-submodules https://github.com/titwoa/calcdiag.git
```

Ensuite, les deux ordinateurs se tiennent à jour en passant par GitHub :

#graphe(5.1, [Deux ordinateurs, une seule histoire. On tire avant de travailler, on pousse après.], {
  mot(0.2, 0.62, [*ordinateur 1*], larg: 2.6, cote: left); mot(0.2, 2.32, [*GitHub*], larg: 2.6, c: vert, cote: left); mot(0.2, 4.02, [*ordinateur 2*], larg: 2.6, cote: left)
  trait(2.9, 0.8, 15.6, 0.8, luma(150)); trait(2.9, 2.5, 15.6, 2.5, vert); trait(2.9, 4.2, 15.6, 4.2, luma(150))
  virage(4.6, 0.8, 6.4, 2.5, vert); virage(6.4, 2.5, 8.2, 4.2, vert); virage(10, 4.2, 11.8, 2.5, vert); virage(11.8, 2.5, 13.6, 0.8, vert)
  etape(4.6, 0.8, luma(90)); etape(6.4, 2.5, vert); etape(8.2, 4.2, luma(90), plein: false); etape(10, 4.2, luma(90)); etape(11.8, 2.5, vert); etape(13.6, 0.8, luma(90), plein: false)
  mot(4.6, 0.25, [on écrit]); mot(6.9, 1.35, [pousser], larg: 1.6, c: vert); mot(8.6, 3.05, [tirer], larg: 1.6, c: vert); mot(10, 4.5, [on écrit]); mot(10.1, 3.05, [pousser], larg: 1.6, c: vert); mot(11.9, 1.35, [tirer], larg: 1.6, c: vert); mot(8.2, 4.5, [à jour], larg: 1.6); mot(13.6, 0.25, [à jour], larg: 1.6)
})

Sans invitation au dépôt privé, le public arrive quand même ; seul `DE/` reste vide. La suite est dans `livrables/HOWTO.pdf`, « Travailler sur un autre ordinateur ».

= Où mettre un nouveau document

#table(columns: (1fr, 1fr),
  table.header([*C'est…*], [*Il va dans…*]),
  [une norme, un DTU, un livre, un cours], [`DE/`, dépôt privé],
  [un catalogue ou un guide trouvé en ligne, en cas de doute], [`DE/`, dépôt privé],
  [un texte, un croquis ou un calcul fait pour CalcDiag], [`travail/`, dépôt public],
  [le rapport ou le relevé d'un client], [*aucun des deux*],
  [un document que l'employeur interdit de copier], [*aucun des deux*],
)

= Les mots à connaître

#table(columns: (3.6cm, 1fr),
  table.header([*Mot*], [*En clair*]),
  [dépôt], [un dossier et toute son histoire],
  [GitHub], [le site qui héberge les dépôts],
  [cloner], [télécharger un dépôt entier sur son ordinateur],
  [branche], [une suite d'étapes ; la principale s'appelle `main`],
  [commit], [une étape enregistrée, avec sa date et son explication],
  [pousser (_push_)], [envoyer ses étapes sur GitHub],
  [demande de fusion (_pull request_)], [proposer que sa branche rejoigne `main`],
  [tirer (_pull_)], [recevoir les étapes faites ailleurs],
  [sous-module], [un dépôt logé dans un autre : ici, `DE/`],
)

#metadata((
  titre: "Comment CalcDiag est rangé", auteur: "Olivier Turlier", editeur: "CalcDiag", droits: "© 2026 Olivier Turlier, sous licence EUPL 1.2", version: "1.0",
  sujet: "Le dépôt public et le dépôt privé, expliqués sans informatique.", mots_cles: ("CalcDiag", "dépôt", "GitHub", "architecture"),
)) <pdfmeta>
