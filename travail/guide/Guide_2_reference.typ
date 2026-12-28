// Guide_2_reference.typ — guide 2 de la collection « Contre-calcul des planchers » : charge admissible et vérification des charges
// d'exploitation de trois familles de planchers (dallage sur terre-plein, dalle sur poutres, poutrelles-hourdis),
// sur un cas fil rouge commun (l'atelier de conditionnement de la Combe, fictif), avec les renforts.
// Modèle : manuel_mdl (guide informatique du SGM). Publication : just guide (depuis guide-planchers/).
//
// CE FICHIER NE CONTIENT QUE L'ASSEMBLAGE : le texte s'écrit dans content/, un fichier par partie ;
// réglages et macros dans content/communs.typ (aide-mémoire en tête). Chiffres : travail/outils/fil_rouge.py ;
// croquis : travail/outils/croquis.py ; références : references.yml (Hayagriva) et francais-numerique.csl.

#let meta = (
  titre: "Contre-calcul des planchers 2 : Référence",
  sous_titre: "Charge admissible et vérification des charges d'exploitation : dallage sur terre-plein, dalle sur poutres, plancher poutrelles-hourdis ; renforts",
  auteurs: ("Olivier",),
  editeur: "Bridget",
  mots_cles: ("dallage", "DTU 13.3", "Eurocode 2", "poutrelles", "hourdis", "charge admissible", "renfort", "Panda"),
  langue: "fr-FR",
  droits: "Tous droits réservés",
  date: "2026-12-28",
  version: "B6",
)
#metadata(meta) <pdfmeta>

#import "content/communs.typ": *
#import "@preview/equate:0.3.4": equate

#show: manuel.with(
  titre:      [Référence],
  sous-titre: [D'où viennent les formules, comment les vérifier, que valent les appareils et les logiciels. Les démonstrations, le matériel, les normes et les calculs comparés.],
  entete:     "Contre-calcul des planchers 2 : Référence",
  surtitre:   "Contre-calcul des planchers · guide 2",
  credit:     "Guide de travail. L'atelier de la Combe est un bâtiment imaginaire ; ses données sont fictives. Les formules du DTU 13.3 sont celles de l'édition de 2005 : voir l'avertissement.",
  version:    [Version B6 du 28 décembre 2026],
  illustration: image("images/vues3d/interieur.png", width: 82%),
  parties:    true,
  recto:      false,
)

#show: equate.with(breakable: true, number-mode: "label", sub-numbering: false)
#show math.equation: set text(font: "Lete Sans Math")   // formules : sans empattement, accordée à Satoshi (OFL 1.1, travail/assets/fonts)
#show math.equation: it => { show ",": math.class("normal", ","); it }   // virgule décimale : « 1,35 » sans espace après la virgule
#set math.equation(numbering: "(1)", supplement: none)
#show table: set par(justify: false)
#show figure.caption: set text(fill: luma(105))   // légendes des figures en gris

#counter(heading).update(6)   // numérotation à la suite du guide 1 (parties 1 à 6)
#include "content/00_avant-propos.typ"
#include "content/10_comparaison.typ"
#include "content/15_investigations.typ"
#include "content/16_releves.typ"
#include "content/17_materiel.typ"
#include "content/20_dallage.typ"
#include "content/30_dalle-poutres.typ"
#include "content/40_poutrelles.typ"
#include "content/42_bois.typ"
#include "content/45_logiciels.typ"
#include "content/annexes.typ"

// Étiquettes de ce volume, pour les renvois de l'autre (travail/outils/renvois.py)
#publier-renvois()

// Numéros des formules étiquetées, pour les classeurs Excel : typst query … "<numeros-formules>" --field value
#context [#metadata(query(figure).filter(e => e.has("label") and str(e.label).starts-with("eq-")).map(e => (str(e.label), e.counter.at(e.location()).first()))) <numeros-formules>]
