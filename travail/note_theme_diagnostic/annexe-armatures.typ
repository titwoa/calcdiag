#import "report-theme.typ": tableau

#counter(heading).update(0)
#set heading(numbering: "A.1")

= Armatures du commerce

Sections nominales. Treillis : fiche technique ADETS n° 23, février 2021 @ref_adets_fiche_technique. Barres : $A = pi phi^2 / 4$, divisée par l'espacement.

== Treillis de structure

$S$ : fils porteurs. $s$ : fils de répartition.

#tableau(pas: 4.2pt, (1fr, 1fr, 1fr, 2fr), ([Désignation], [$S$ cm²/m], [$s$ cm²/m], [Fils / mailles],),
  [ST 15 C], [1,42], [1,42], [Ø 6 / 200 × 200],
  [ST 20], [1,89], [1,28], [Ø 6 / 150 ; Ø 7 / 300],
  [ST 25], [2,57], [1,28], [Ø 7 / 150 ; Ø 7 / 300],
  [ST 25 C], [2,57], [2,57], [Ø 7 / 150 × 150],
  [ST 25 CS], [2,57], [2,57], [Ø 7 / 150 × 150],
  [ST 35], [3,85], [1,28], [Ø 7 / 100 ; Ø 7 / 300],
  [ST 40 C], [3,85], [3,85], [Ø 7 / 100 × 100],
  [ST 50], [5,03], [1,68], [Ø 8 / 100 ; Ø 8 / 300],
  [ST 50 C], [5,03], [5,03], [Ø 8 / 100 × 100],
  [ST 60], [6,36], [2,54], [Ø 9 / 100 ; Ø 9 / 250],
  [ST 65 C], [6,36], [6,36], [Ø 9 / 100 × 100],
)

== Treillis de surface

#tableau(pas: 4.2pt, (1fr, 1fr, 1fr, 2fr), ([Désignation], [$S$ cm²/m], [$s$ cm²/m], [Fils / mailles],),
  [PAF R], [0,80], [0,53], [Ø 4,5 / 200 × 300],
  [PAF C], [0,80], [0,80], [Ø 4,5 / 200 × 200],
  [PAF V], [0,80], [0,99], [Ø 4,5 / 200 × 160],
  [PAF 10], [1,19], [1,19], [Ø 5,5 / 200 × 200],
)

== Barres HA

#tableau(pas: 4.2pt, (1fr, 1.2fr, 1.2fr, 1.2fr, 1.2fr, 1.2fr, 1.2fr), ([$Ø$ (mm)], [$A$ barre (cm²)], [Ø / 10 cm], [Ø / 12,5 cm], [Ø / 15 cm], [Ø / 20 cm], [Ø / 25 cm],),
  [6], [0,28], [2,83], [2,26], [1,88], [1,41], [1,13],
  [8], [0,50], [5,03], [4,02], [3,35], [2,51], [2,01],
  [10], [0,79], [7,85], [6,28], [5,24], [3,93], [3,14],
  [12], [1,13], [11,31], [9,05], [7,54], [5,65], [4,52],
  [14], [1,54], [15,39], [12,32], [10,26], [7,70], [6,16],
  [16], [2,01], [20,11], [16,08], [13,40], [10,05], [8,04],
  [20], [3,14], [31,42], [25,13], [20,94], [15,71], [12,57],
  [25], [4,91], [49,09], [39,27], [32,72], [24,54], [19,63],
  [32], [8,04], [80,42], [64,34], [53,61], [40,21], [32,17],
  [40], [12,57], [125,66], [100,53], [83,78], [62,83], [50,27],
)

== Choisir

Prendre la première section au moins égale à la section calculée, *dans chaque direction*. Un ST 60 donne 6,36 cm²/m dans un sens et 2,54 dans l'autre : il ne remplace pas un ST 65 C.
