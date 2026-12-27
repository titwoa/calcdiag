// Guide_1_terrain.typ — guide 1 de la collection « Contre-calcul des planchers » : charge admissible et vérification des charges
// d'exploitation de trois familles de planchers (dallage sur terre-plein, dalle sur poutres, poutrelles-hourdis),
// sur un cas fil rouge commun (l'atelier de conditionnement de la Combe, fictif), avec les renforts.
// Modèle : manuel_mdl (guide informatique du SGM). Publication : just guide (depuis guide-planchers/).
//
// CE FICHIER NE CONTIENT QUE L'ASSEMBLAGE : le texte s'écrit dans content/, un fichier par partie ;
// réglages et macros dans content/communs.typ (aide-mémoire en tête). Chiffres : travail/outils/fil_rouge.py ;
// croquis : travail/outils/croquis.py ; références : references.yml (Hayagriva) et francais-numerique.csl.

#let meta = (
  titre: "Contre-calcul des planchers 1 : Terrain",
  sous_titre: "Charge admissible et vérification des charges d'exploitation : dallage sur terre-plein, dalle sur poutres, plancher poutrelles-hourdis ; renforts",
  auteurs: ("Olivier",),
  editeur: "Bridget",
  mots_cles: ("dallage", "DTU 13.3", "Eurocode 2", "poutrelles", "hourdis", "charge admissible", "renfort", "Panda"),
  langue: "fr-FR",
  droits: "Tous droits réservés",
  date: "2026-12-27",
  version: "B5",
)
#metadata(meta) <pdfmeta>

#import "content/communs.typ": *
#import "@preview/equate:0.3.4": equate

#show: manuel.with(
  titre:      [Terrain],
  sous-titre: [Peut-on poser cette charge sur ce plancher ? Regarder, mesurer, calculer à la main, décider. Trois planchers, un même parcours, une page à emporter pour chacun.],
  entete:     "Contre-calcul des planchers 1 : Terrain",
  surtitre:   "Contre-calcul des planchers · guide 1",
  credit:     "Guide de travail. L'atelier de la Combe est un bâtiment imaginaire ; ses données sont fictives. Les formules du DTU 13.3 sont celles de l'édition de 2005 : voir l'avertissement.",
  version:    [Version B5 du 27 décembre 2026],
  illustration: image("images/vues3d/ecorche.png", width: 82%),
  parties:    true,
  recto:      false,
)

#show: equate.with(breakable: true, number-mode: "label", sub-numbering: false)
#show math.equation: set text(font: "Lete Sans Math")   // formules : sans empattement, accordée à Satoshi (OFL 1.1, travail/assets/fonts)
#show math.equation: it => { show ",": math.class("normal", ","); it }   // virgule décimale : « 1,35 » sans espace après la virgule
#set math.equation(numbering: "(1)", supplement: none)
#show table: set par(justify: false)
#show figure.caption: set text(fill: luma(105))   // légendes des figures en gris

#include "content/t1_avant.typ"
#include "content/t2_visite.typ"
#include "content/t3_dallage.typ"
#include "content/t4_dalle.typ"
#include "content/t5_poutrelles.typ"
#include "content/t6_note.typ"

// Étiquettes de ce volume, pour les renvois de l'autre (travail/outils/renvois.py)
#publier-renvois()

