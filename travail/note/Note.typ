// Note.typ — note de calcul de deux pages, produite depuis donnees/dossier_<nom>.json (travail/outils/dossier.py).
//   just dossier Combe        ou : typst compile --root travail --input dossier=Combe travail/note/Note.typ note.pdf
// Rien ne se tape ici : pour changer un chiffre, changer le relevé.
#let nom = sys.inputs.at("dossier", default: "Combe")
#let J = json("../guide_calcul_plancher/donnees/dossier_" + nom + ".json")
#let meta = (titre: "Note de calcul : " + J.batiment, sous_titre: "Vérification des planchers sous une machine et un stockage", auteurs: ("Olivier",), editeur: "Bridget",
  mots_cles: ("note de calcul", "planchers"), langue: "fr-FR", droits: "Tous droits réservés", date: "2026-12-22", version: "B1")
#metadata(meta) <pdfmeta>
#import "../guide_calcul_plancher/content/communs.typ": theme, n, u, coupe-atelier, fourchettes, lire-barre, COUL

#set document(title: meta.titre)
#set page(paper: "a4", margin: (x: 1.7cm, top: 1.6cm, bottom: 1.5cm), footer: context text(size: 7pt, fill: luma(110))[#J.batiment · relevé #raw("Releves_" + nom + ".xlsx") · classeur #raw("Verification_" + nom + ".xlsx") #h(1fr) #counter(page).display() / #counter(page).final().first()])
#set text(font: "Atkinson Hyperlegible", size: 9pt, lang: "fr")
#show raw: set text(font: theme.police-mono, size: 1em)
#set par(leading: 0.55em, spacing: 0.8em)
#show heading.where(level: 1): it => text(font: theme.police-titres, size: 17pt, it.body)
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.6em, text(font: theme.police-titres, size: 11.5pt, fill: theme.accent, it.body))
#let E = J.entrees
#let Ca = J.calculees
#let R = J.resultats
#let o = J.origine
#let V(z) = J.verifs.filter(r => r.zone == z)
#let ou(c) = { let t = o.at(c, default: ""); if t == "" [—] else { t } }

= Vérification des planchers
#v(-0.4em)
#text(size: 10.5pt, fill: luma(90), J.batiment)

#grid(columns: (1fr, auto), column-gutter: 14pt, align: horizon,
  [*Question.* Peut-on installer une #E.machine.valeur (quatre pieds de #u(E.Q.valeur, "kN", d: 0), platines de #u(E.platine.valeur * 100, "cm", d: 0), entraxes #u(E.ecart_b.valeur, "m") × #u(E.ecart_a.valeur, "m")) et un #E.stockage.valeur (#u(Ca.q_stock, "kN/m²", d: 1) sur #u(E.ilot_x.valeur, "m") × #u(E.ilot_y.valeur, "m")) ? Sur lequel des trois planchers ?

  *Méthode.* DTU 13.3 (formules de 2005) pour le dallage, Eurocodes 0, 2 et 3, notice du fabricant pour les poutrelles. Un taux est un effort divisé par une résistance ; la limite est 1.],
  coupe-atelier("ABC", l: 165pt))

== 1. Réponse

#let bilan(vs) = if vs.any(r => r.verdict == "refus") { "refus" } else if vs.any(r => r.verdict == "doute") { if vs.any(r => r.t > 1) { "sursis" } else { "doute" } } else { "passe" }
#let rep(v) = table.cell(fill: (passe: COUL.passe, doute: COUL.doute, sursis: COUL.doute, refus: COUL.refus).at(v).lighten(80%), align: center + horizon,
  text(weight: "bold", (passe: [oui], doute: [à confirmer], sursis: [non en l'état], refus: [non]).at(v)))
#let par-objet(z, ob) = V(z).filter(r => r.objet == ob)
#table(columns: (1.5fr, 1fr, 1fr, 1fr), inset: 5pt, stroke: 0.5pt + luma(200), align: left + horizon,
  table.header([], [*A · dallage*], [*B · dalle sur poutres*], [*C · poutrelles*]),
  [Charge d'aujourd'hui], [non calculée ici], rep(bilan(par-objet("B", "present"))), rep(bilan(par-objet("C", "present"))),
  [Machine], ..("A1",).map(i => { let v = J.verifs.find(r => r.id == i).verdict; table.cell(fill: COUL.at(v).lighten(80%), align: center + horizon)[*#(if v == "passe" and J.verifs.find(r => r.id == i).pire > 1 { "oui, probablement" } else { (passe: "oui", doute: "à confirmer", refus: "non").at(v) })*, au centre d'un panneau] }), rep(bilan(par-objet("B", "machine"))), rep(bilan(par-objet("C", "machine"))),
  [Stockage], ..("A4",).map(i => { let v = J.verifs.find(r => r.id == i).verdict; table.cell(fill: COUL.at(v).lighten(80%), align: center + horizon)[*#(if v == "passe" and J.verifs.find(r => r.id == i).pire > 1 { "oui, probablement" } else { (passe: "oui", doute: "à confirmer", refus: "non").at(v) })*, loin des joints] }), rep(bilan(par-objet("B", "stockage"))), rep(bilan(par-objet("C", "stockage"))),
)

*Conditions.* Pieds et stockage à plus de #u(R.Lsb, "m", d: 1) des joints lisses. Sur B et C, les taux supposent le plancher vidé autour de l'objet.

== 2. Données retenues

#let l(g, v, c) = (g, v, text(size: 0.9em, fill: luma(90), c))
#set table(stroke: (x, y) => (bottom: 0.4pt + luma(215)), inset: (x: 4pt, y: 3pt))
#table(columns: (1.35fr, 1.05fr, 2fr), table.header([*Grandeur*], [*Valeur*], [*Origine : code de la mesure ou document*]),
  ..l([*A* · épaisseur, point le plus faible], u(J.forage.H * 100, "cm", d: 1), [A-#J.forage.nom]),
  ..l([A · béton, fck], u(E.at("A.fck").valeur, "MPa", d: 0), ou("A.fck")),
  ..l([A · diamètre équivalent], u(R.Deq, "m"), [calculé : sol au pénétromètre, calé en #E.at("A.calage").valeur]),
  ..l([*B* · portée ; entraxe des poutres], [#u(E.at("B.Lp").valeur, "m") ; #u(E.at("B.entraxe").valeur, "m")], ou("B.Lp")),
  ..l([B · dalle ; poutre], [#u(E.at("B.h").valeur * 100, "cm", d: 0) ; #n(E.at("B.bw").valeur * 100, d: 0) × #u(E.at("B.hp").valeur * 100, "cm", d: 0)], ou("B.h")),
  ..l([B · aciers de la dalle], Ca.at("B.desc_d"), ou("B.As_d")),
  ..l([B · aciers de la poutre ; hauteur utile], [#Ca.at("B.desc_p") ; #u(Ca.at("B.d_p") * 100, "cm", d: 1)], ou("B.As_p")),
  ..l([B · cadres], Ca.at("B.desc_cadres"), ou("B.Asw")),
  ..l([B · béton ; nuance de l'acier], [#u(E.at("B.fck").valeur, "MPa", d: 0) ; #u(E.at("B.fyk").valeur, "MPa", d: 0)], [#ou("B.fck") ; #ou("B.fyk")]),
  ..l([*C* · montage], E.at("C.montage").valeur, ou("C.montage")),
  ..l([C · portée ; entraxe], [#u(E.at("C.L").valeur, "m") ; #u(E.at("C.chi").valeur, "m", d: 3)], [#ou("C.L") ; #ou("C.chi")]),
  ..l([C · moment ; tranchant résistants], [#u(E.at("C.MRdu").valeur, "kN·m") ; #u(calc.min(..("Vwu", "Vcu", "Vpu").map(k => E.at("C." + k).valeur)), "kN")], [DTA, par nervure]),
)

== 3. Résistances et charges admissibles

#table(columns: (1.6fr, 1fr, 1.6fr, 1fr),
  [A · contrainte limite du béton], u(R.slim, "MPa"), [B · charge répartie admissible], u(R.B_qadm, "kN/m²", d: 1),
  [A · charge répartie admissible], u(R.qadm, "kN/m²", d: 1), [B · moment résistant, dalle], u(R.B_MRd_d, "kN·m/m", d: 1),
  [A · pied isolé, au centre], u(R.Qc, "kN", d: 1), [B · moment ; tranchant résistants, poutre], [#u(R.B_MRd_p, "kN·m", d: 0) ; #u(R.B_VRdp, "kN", d: 0)],
  [C · charge répartie admissible], u(R.C_qadm, "kN/m²", d: 1), [C · charge isolée, une poutrelle], u(R.C_Qadm, "kN", d: 1),
)

== 4. Vérifications et fourchettes

#text(size: 0.9em, fill: luma(80), lire-barre)

#for (z, t) in (("A", [A · dallage]), ("B", [B · dalle sur poutres]), ("C", [C · poutrelles])) {
  block(sticky: true, below: 0.3em, text(weight: "bold", fill: theme.accent-encre, t))
  set text(size: 0.93em)
  fourchettes(V(z), reperes: true, noms: (machine: [Machine], stockage: [Stockage], present: [Aujourd'hui], profil: [Machine sur profilés]))
}

== 5. À mesurer avant de conclure

#let d = J.verifs.filter(r => r.verdict == "doute")
#let vus = d.map(r => r.decisif.nom).dedup()
#if d.len() == 0 [Aucune mesure de plus ne changerait les réponses.] else {
  table(columns: (1.1fr, auto, 2fr), table.header([*Ce qui fait douter*], [*Vérifications*], [*Ce qui lève le doute*]),
    ..vus.map(k => { let s = d.filter(r => r.decisif.nom == k); (s.first().decisif.nom, s.map(r => r.id).join(", "), s.first().decisif.mesure) }).flatten())
}

#grid(columns: (1.5fr, 1fr), column-gutter: 14pt, [
== 6. Réserves

- Le renfort, les poteaux, les murs, les semelles et la portance du sol ne sont pas vérifiés dans cette note.
- Pieds supposés également chargés et machine immobile. Chariots, vibrations, incendie, séisme : non traités.
- Dallage supposé sans vide ni remblai mou ; barres du bas de la poutre supposées ancrées sur l'appui.
- Les étendues des doutes sont des hypothèses, à remplacer par des mesures.
- Les écarts de méthode viennent d'un cas type : un ordre de grandeur.
], [
== 7. Contrôle

#set text(size: 0.95em)
Calcul à la main : ☐ A #h(0.6em) ☐ B #h(0.6em) ☐ C

Relu par : #box(width: 1fr, stroke: (bottom: 0.4pt + luma(120)))

Date : #box(width: 1fr, stroke: (bottom: 0.4pt + luma(120)))
])
