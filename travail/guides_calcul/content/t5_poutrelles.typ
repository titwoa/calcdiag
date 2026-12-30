#import "communs.typ": *
#let texte = lire-textes(read("../textes/t5_poutrelles.md"))

#nouveau-chapitre()

= Poutrelles et hourdis : presque jamais de marge <t-poutrelles>

#let C = D.C
#let M = D.machine
#let K = C.catalogue
#let car = INV.carottes
#let V = DO.verifs.filter(r => r.zone == "C")

#vous-etes-ici(<t-poutrelles>)

#en-une-phrase[Un plancher à poutrelles est un produit de catalogue, choisi au plus juste : on l'identifie, on lit sa notice, on ne le recalcule pas.]

== Regarder <t-pp-regarder>

#nature("comprendre")

#croquis("c_coupe", [Les bureaux en coupe : entrevous de 16 cm, dalle de compression de 4 cm, une poutrelle tous les 59,5 cm.])

#croquis("c_mecanisme", [Un pied sur une poutrelle : elle fléchit presque seule. Déformée exagérée.], largeur: 88%)

- *Une poutrelle n'a pas de cadres* : au tranchant, elle casse d'un coup, sans prévenir.
- *La dalle de compression est mince* : un pied posé entre deux poutrelles peut la traverser.
- *Aucun chariot* : le plus petit donne un taux de #n(CP.chariots.at(0).poutrelle, d: 1) (section #numero-de(<ch-comp-chariots>)).
- *Pas d'essai de chargement* sur un plancher inconnu : la rupture serait brutale (fiche #numero-de(<f-inconnue>)).

== Mesurer <t-pp-mesurer>

#nature("methode")

#texte("t-pp-mesurer")

#croquis("i_plan_poutrelles", [Plan d'investigation du plancher à poutrelles ; poutrelles en tiretés.], largeur: 58%)

#texte("t-pp-mesurer-2")

#donnees(
  [Montage], [#K.poutrelle, #K.montage], [marquage lu en C-D1],
  [Portée ; entraxe], [#u(C.donnees.L, "m") ; #u(K.chi * 100, "cm", d: 1)], [mètre laser ; C-S1, C-R1],
  [Moment résistant ; tranchant résistant], [#u(K.MRdu, "kN·m") ; #u(K.Vpu, "kN")], [#K.document, #K.tableau],
  [Poids : montage et revêtements], [#u(K.Pm + C.donnees.g_rev, "kN/m²")], [DTA et sondage],
)

== Calculer à la main <t-pp-calculer>

#nature("methode")

#texte("t-pp-calculer")

*1. La charge d'une poutrelle* : le poids sur sa bande de #u(K.chi * 100, "cm", d: 1), et deux pieds partagés entre ses deux appuis.

#let g = (K.Pm + C.donnees.g_rev) * K.chi
#calcul-developpe($V_"Ed"$, $1,35 (g L) / 2 + 1,5 Q$, $1,35 times (#n(g, d: 2) times #n(C.donnees.L, d: 1)) / 2 + 1,5 times #n(M.Q, d: 0)$, $#u(C.machine.VEd, "kN", d: 1)$)

*2. Ce que le fabricant garantit* : #u(C.machine.VRd, "kN", d: 1), la plus petite des trois valeurs de la notice.

#verdict([poutrelle sous une file de pieds, effort tranchant], C.machine.taux_V)

*3. Un pied entre deux poutrelles* traverse la table : taux #taux(C.machine_table.taux). Calcul complet : fiche #numero-de(<f-pp-qadm>).

== Décider <t-pp-decider>

#nature("fil-rouge")

#fourchettes(V)

#a-mesurer(V)

#texte("t-pp-decider")

Pour les bureaux d'aujourd'hui, le plancher est à sa limite. Afficher une charge de #u(calc.floor(C.q_adm * 10) / 10, "kN/m²", d: 1) au plus, et refuser les archives : une charge qui demeure a une limite plus basse.

== Si l'on y tient quand même <t-pp-renforcer>

#nature("renfort")

#croquis("c_heb_elevation", [Deux profilés de mur à mur, au-dessus du plancher et sans le toucher.], largeur: 92%)

Deux #C.renfort.heb.profil.nom de mur à mur portent la presse avec un taux de #taux(ET.C.profil.taux). Mais toute la charge arrive alors sur les murs :

- *le mur* : un sommier en béton sous chaque appui ;
- *le sol sous la semelle* : taux de portance de #taux(PO.murs.renforce.retenu.taux), *non acquis* (section #numero-de(<ch-pp-murs>)).

#texte("t-pp-renforcer")

== À emporter <t-pp-fiche>

#reflexe([Plancher à poutrelles et hourdis],
  [- Fabricant et type de poutrelle : marquage, étiquette, archives.
   - Entraxe, hauteur et nature des entrevous, épaisseur de la dalle de compression.
   - Portée entre appuis ; date de construction (DTA de l'époque).],
  [+ Lire le DTA : $M_"Rd,u"$, $M_"fi,c"$, $M_"fi,qp"$, $V_"wu"$, $V_"cu"$, $V_"pu"$, $P_m$.
   + $q_"adm"$ en flexion (#formule-de(<eq-pp-qadm>)), à l'effort tranchant, en service, et sous la charge qui demeure (#formule-de(<eq-pp-qp>)).
   + Charge concentrée : une seule poutrelle la porte (#formule-de(<eq-pp-Qqp>)).
   + Pied entre deux poutrelles : poinçonnement de la table.
   + Taux ; sinon répartiteur ou structure secondaire.],
  [- $q_"adm"$ ≈ #u(C.q_adm, "kN/m²", d: 1) : un plancher de bureaux.
   - Charge isolée ≈ #u(C.Q_adm, "kN", d: 1) sur une poutrelle.
   - Les critères sont proches : aucune réserve cachée.],
  [- Recalculer la poutrelle au lieu de lire le DTA.
   - Supposer que la dalle de compression répartit une charge.
   - Poser un pied de machine directement sur la table.])

#suite(<t-note>)[mettre les mesures au propre et sortir la note.]
