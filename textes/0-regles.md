---
# Table des règles : ce que suit chaque ligne de calcul, et ce qui a été lu. Une seule source pour la page « Méthode et validation », pour les références de la note PDF et pour les contrôles.
# id : ancre stable, à ne jamais renommer (les notes déjà remises y mènent). lignes : page: "clés des lignes de calcul", telles que sous « calcul » dans le texte de la page. Une ligne sans règle arrête « npm run controle ».
titre: "Règles suivies, et textes lus"
chapeau: "Chaque ligne de calcul renvoie à l'une de ces règles. L'état dit ce qui a vraiment été lu : aucun texte n'a été lu dans son édition française avec son annexe nationale. Écrire donc « d'après l'Eurocode », pas « selon »."
colonnes: { regle: "Règle", texte: "Texte et article", etat: "Lecture", pages: "Pages" }
date: "27 décembre 2026"
etats:
  anglais: "lu en anglais"
  ancien: "édition ancienne lue"
  second: "source secondaire"
  fabricant: "document du fabricant"
  memoire: "non lu"
  site: "statique ou choix du site"
etats_aide:
  anglais: "Article lu dans l'édition anglaise de l'Eurocode, avec ses valeurs conseillées. L'annexe nationale française n'a pas été lue."
  ancien: "Lu dans une édition remplacée depuis."
  second: "Lu dans un guide ou une note qui cite le texte, pas dans le texte."
  fabricant: "Valeur donnée par le fabricant dans son document."
  memoire: "Écrit sans avoir pu lire le texte : à confronter."
  site: "Équilibre, géométrie ou choix du site : aucune norme n'est invoquée."
ecarts_titre: "Écarts volontaires avec les textes"
regles_titre: "Chaque règle, et ce qui a été lu"
titre_page: "Méthode et validation"
chapeau_page: "Ce que suivent les calculs, comment ils sont contrôlés, et ce que personne n'a encore vérifié."
regles:
  # ---- Charges
  - { id: "poids-volumiques", nom: "Poids volumiques : béton armé 25 kN/m³, acier 77 kN/m³", texte: "EN 1991-1-1:2002, annexe A, tableaux A.1 et A.4", etat: anglais, lignes: { poutre: "poids", plancher: "poids_de_la_dalle poids_porte_par_la_poutre", poteau: "poids", semelle: "semelle", filante: "semelle", profile: "poids", longrine: "poids", descente: "planchers poutres dessus" } }
  - { id: "combinaisons", nom: "Charges majorées : 1,35 G + 1,5 Q", texte: "EN 1990:2002+A1:2005, 6.4.3.2, expression (6.10), tableau A1.2(B)", etat: anglais, lignes: { linteau: "moment tranchant", mur: "poutre_n", poutre: "moment tranchant", plancher: "charge_repartie_a_l_elu file_charge", poutrelles: "moment_demande", poteau: "effort", semelle: "elu", filante: "elu", portance: "majoree", profile: "moment tranchant", solive: "moment" } }
  - { id: "chariots", nom: "Chariots élévateurs : essieu, écart des roues, coefficient dynamique", texte: "EN 1991-1-1:2002, 6.3.2.3, tableaux 6.5 et 6.6", etat: anglais, note: "Sur un dallage : majorations du DTU 13.3, édition de 2005.", lignes: { commun: "calcul_usage.roue" } }
  - { id: "charge-ponctuelle", nom: "Charge ponctuelle de l'usage, seule, en tout point", texte: "EN 1991-1-1:2002, 6.3.1.2, tableau 6.2", etat: anglais, lignes: { commun: "calcul_usage.qk calcul_usage.verif" } }
  - { id: "statique", nom: "Efforts et charges, par l'équilibre", texte: "Statique", etat: site, lignes: { linteau: "permanent", poutre: "permanent", plancher: "part_de_la_charge_sur part_de_l_ilot_sur", poutrelles: "poids_permanent poids_par_metre_de_poutrelle charge_etalee_recue charge_concentree_recue", semelle: "terre pression", filante: "terre pression ajout", portance: "reelle", longrine: "equilibre", solive: "poids permanente", descente: "aire largeur mur toit total_g etalee neige posee total_q", poteau: "decalage" } }
  - { id: "murs-diffusion", nom: "Charge concentrée étalée dans un mur", texte: "EN 1996-1-1:2005, 6.1.3 (maçonnerie) ; DTU 23.1, 4.2.2.4 (béton sans armatures)", etat: second, note: "L'EN 1996-1-1 a été lue en anglais ; le DTU 23.1 dans un résumé de l'édition de 1993.", ecart: "Maçonnerie : la diffusion s'arrête à mi-hauteur du mur ; en dessous, le site ne compte rien de plus.", renvoi: "ch-pp-murs", lignes: { filante: "diffusion" } }
  # ---- Béton armé
  - { id: "ec2-materiaux", nom: "Résistances de calcul du béton et de l'acier", texte: "EN 1992-1-1:2004, 3.1.6 et 3.2.7, tableau 2.1N", etat: anglais, note: "αcc = 1,0, valeur conseillée.", renvoi: "ch-db-methode", lignes: { linteau: "resistances", poutre: "resistances", plancher: "resistances_de_calcul", poteau: "resistances" } }
  - { id: "ec2-flexion", nom: "Flexion : sections planes, diagramme rectangulaire du béton", texte: "EN 1992-1-1:2004, 3.1.7 (3) et 6.1", etat: anglais, renvoi: "ch-db-methode", lignes: { linteau: "axe mrd flexion", poutre: "axe sigma bras mrd flexion requise", plancher: "sigma moment_resistant moment_resistant_2 flexion requise plaque_m", filante: "flexion" } }
  - { id: "ec2-continuite", nom: "Moment repris par les aciers du haut", texte: "EN 1992-1-1:2004, 5.6.2 (2)", etat: anglais, ecart: "Le moment repris est limité à la moitié du moment sans continuité, et les charges de la travée voisine ne sont pas connues.", lignes: { poutre: "chapeaux", plancher: "chapeaux" } }
  - { id: "ec2-portee", nom: "Portée de calcul et largeur de dalle associée à la poutre", texte: "EN 1992-1-1:2004, 5.3.2.1 et 5.3.2.2", etat: anglais, renvoi: "ch-db-methode", lignes: { linteau: "portee", plancher: "portee_de_calcul_de_la largeur_de_dalle_qui_aide" } }
  - { id: "ec2-plaque", nom: "Dalle portée sur quatre côtés", texte: "Plaque élastique de Navier, coefficient de Poisson nul", etat: site, note: "Comparée aux valeurs publiées par la validation de code_aster (cas SSLS118).", lignes: { plancher: "plaque plaque_choix" } }
  - { id: "ec4-largeur", nom: "Largeur de dalle sous une charge concentrée, aciers de répartition", texte: "EN 1994-1-1:2004, 9.4.3", etat: anglais, ecart: "Règle écrite pour les dalles mixtes, étendue ici aux dalles en béton armé.", renvoi: "f-db-conc", lignes: { plancher: "file_appui file_bande aciers_de_repartition" } }
  - { id: "ec2-tranchant-sans", nom: "Effort tranchant, béton sans cadres", texte: "EN 1992-1-1:2004, 6.2.2", etat: anglais, note: "vmin : valeur conseillée. L'annexe française, citée par un guide du Sétra, en donne une plus élevée pour certaines dalles.", lignes: { linteau: "sans", plancher: "tranchant_resistant tranchant", filante: "tranchant" } }
  - { id: "ec2-tranchant-cadres", nom: "Effort tranchant, avec cadres verticaux", texte: "EN 1992-1-1:2004, 6.2.3 (3), expressions (6.8) et (6.9)", etat: anglais, note: "Inclinaison des bielles : cot θ = 2,5, la plus favorable permise.", lignes: { linteau: "cadres effort_tranchant", poutre: "cadres bielles effort_tranchant cadres_requis", plancher: "tranchant_resistant_2" } }
  - { id: "ec2-ancrage", nom: "Ancrage des barres sur l'appui", texte: "EN 1992-1-1:2004, 8.4.2 à 8.4.4 et 9.2.1.4", etat: anglais, ecart: "Adhérence médiocre comptée d'office (η1 = 0,7), faute de connaître le coulage.", renvoi: "f-db-ancrage", lignes: { linteau: "ancrer longueur", poutre: "ancrer longueur" } }
  - { id: "ec2-poinconnement", nom: "Poinçonnement", texte: "EN 1992-1-1:2004, 6.4.2 et 6.4.4", etat: anglais, lignes: { plancher: "poinconnement", poutrelles: "contour_qui_resiste poinconnement_de_la_dalle", semelle: "contour reduit resistance poinconnement" } }
  - { id: "ec2-fleches", nom: "Flèches, section fissurée et fluage compris", texte: "EN 1992-1-1:2004, 7.4.1 (4) et (5), 7.4.3, annexe B", etat: anglais, note: "Fluage de l'annexe B lu dans un guide du Sétra. Les limites L/250 et L/500 sont celles de l'Eurocode.", renvoi: "f-db-els", lignes: { linteau: "module fissuration totale ajoutee", poutre: "module fissuration totale ajoutee", plancher: "module_du_beton_de_longue fleche_totale fleche_ajoutee" } }
  - { id: "ec2-minimum", nom: "Armatures minimales et espacements", texte: "EN 1992-1-1:2004, 9.2.1.1, 9.2.2 et 9.5.2", etat: anglais, lignes: { poutre: "minimum", plancher: "minimum", poteau: "minimum", semelle: "minimum", filante: "minimum" } }
  - { id: "barres-commerce", nom: "Aires des barres et des treillis, choix du commerce", texte: "Géométrie ; treillis : catalogue ADETS", etat: site, lignes: { linteau: "section", poutre: "section commerce", plancher: "section_d_acier_relevee commerce treillis", poteau: "section commerce requise" } }
  - { id: "ec2-poteau-compression", nom: "Poteau : compression simple", texte: "EN 1992-1-1:2004, 6.1 et 3.1.7", etat: anglais, note: "Acier comprimé limité à 400 MPa : raccourcissement de 2 ‰ du béton.", renvoi: "f-db-poteau", lignes: { poteau: "centre compression composee" } }
  - { id: "ec2-poteau-elancement", nom: "Poteau : élancement et élancement limite", texte: "EN 1992-1-1:2004, 5.8.3.1 et 5.8.3.2", etat: anglais, lignes: { poteau: "elancement limite" } }
  - { id: "ec2-poteau-excentricites", nom: "Poteau : défaut d'aplomb et excentricité minimale", texte: "EN 1992-1-1:2004, 5.2 (7) et 6.1 (4)", etat: anglais, ecart: "Le site additionne l'excentricité minimale et le défaut d'aplomb ; le texte ne le demande pas. C'est prudent.", lignes: { poteau: "defaut premier" } }
  - { id: "ec2-poteau-second-ordre", nom: "Poteau : second ordre, par la courbure nominale", texte: "EN 1992-1-1:2004, 5.8.8", etat: anglais, lignes: { poteau: "second total" } }
  - { id: "poteau-second-avis", nom: "Poteau : second avis, formule simplifiée", texte: "Règles professionnelles, reprises dans un classeur d'Henry Thonier (EGF)", etat: second, note: "Second avis seulement : ne décide pas du verdict.", lignes: { poteau: "rp rp_taux" } }
  - { id: "ec2-encastrement", nom: "Moment apporté au poteau par la poutre", texte: "EN 1992-1-1:2004, 9.2.1.2 (1)", etat: anglais, lignes: { descente: "moment" } }
  - { id: "ec2-semelle-bielles", nom: "Semelle armée : méthode des bielles", texte: "Pratique française, reprise du DTU 13.12", etat: second, note: "L'EN 1992-1-1, 9.8.2.2, demande un équilibre du même type, mais n'écrit pas cette formule. Le DTU 13.12 n'a pas été lu.", lignes: { semelle: "rigide traction aciers requis", filante: "rigide traction aciers requise" } }
  - { id: "ec2-semelle-sans-acier", nom: "Semelle sans armatures", texte: "EN 1992-1-1:2004, 12.9.3, expression (12.13)", etat: anglais, lignes: { semelle: "nue", filante: "nue" } }
  - { id: "poutrelles-fabricant", nom: "Résistances d'un plancher à poutrelles", texte: "Document technique d'application du fabricant", etat: fabricant, lignes: { poutrelles: "flexion tranchant_resistant effort_tranchant charge_entiere longue_duree", longrine: "moment tranchant entiere longue sans" } }
  - { id: "poutrelles-fleche", nom: "Flèche d'une poutrelle, section non fissurée", texte: "EN 1992-1-1:2004, 7.4.1 (5) et 7.4.3 (5)", etat: anglais, lignes: { poutrelles: "rigidite_de_longue_duree fleche_ajoutee", longrine: "fleche" } }
  - { id: "linteau-charge", nom: "Part du mur portée par un linteau", texte: "Triangle à 60° sur la portée de calcul, ou toute la hauteur du mur", etat: site, note: "Pratique courante. La BS 5977-1, connue par des citations seulement, retient un triangle à 45°, plus léger.", ecart: "Les charges posées au-dessus du triangle sont comptées en entier.", lignes: { linteau: "triangle maconnerie" } }
  - { id: "ancrage-lisses", nom: "Ancrage des barres lisses", texte: "BAEL 91 révisé 99, A.6.1,221 et A.6.1,253", etat: ancien, note: "50 diamètres pour les nuances Fe E 215 et Fe E 235. Avec un crochet, le BAEL admet 0,6 fois cette longueur ; le site retient 0,7.", lignes: { linteau: "longueur_lisse" } }
  - { id: "carbonatation", nom: "Avance de la carbonatation", texte: "Profondeur proportionnelle à la racine carrée du temps", etat: second, note: "Lue dans la fiche D1-1 du cahier interactif sur l'auscultation des ouvrages d'art (2017).", lignes: { linteau: "carbonatation" } }
  # ---- Sol et dallage
  - { id: "sol-portance", nom: "Portance d'une semelle, méthode du pressiomètre", texte: "NF P94-261", etat: second, note: "Lue dans le guide du Cerema de décembre 2015, qui en détaille la méthode.", lignes: { commun: "portance.facteur portance.resistance portance.au_dessus portance.taux_els portance.taux_elu portance.calage", portance: "largeur", semelle: "necessaires", filante: "necessaire" } }
  - { id: "sol-excentre", nom: "Semelle décalée sous un mur", texte: "NF P94-261, tableau 9 et article 9.5", etat: second, note: "Lue dans le guide du Cerema.", lignes: { commun: "portance.decalage", filante: "excentre" } }
  - { id: "sol-tassement", nom: "Tassement, méthode de Ménard", texte: "NF P94-261, annexe H", etat: second, note: "Lue dans le guide du Cerema.", lignes: { commun: "portance.enfoncement" } }
  - { id: "dallage-modules", nom: "Dallage : modules du sol d'après les essais", texte: "NF P 11-213-1 (DTU 13.3), édition de 2005", etat: ancien, note: "L'édition de décembre 2021 n'a pas été lue. Corrélations du pénétromètre : voir le guide 2.", renvoi: "f-calage", lignes: { dallage: "module_de" } }
  - { id: "dallage-calcul", nom: "Dallage : flexion, joints, soulèvement des angles", texte: "NF P 11-213-1 (DTU 13.3), édition de 2005, annexe C", etat: ancien, note: "L'édition de décembre 2021 n'a pas été lue.", renvoi: "ch-dal-methode", lignes: { dallage: "beton deq part limite moment seul ensemble contrainte tassement souleve bord angle loin" } }
  # ---- Acier
  - { id: "ec3-classes", nom: "Classe de la section", texte: "EN 1993-1-1:2005, 5.5, tableaux 3.1 et 5.2", etat: anglais, lignes: { profile: "epsilon semelle ame" } }
  - { id: "ec3-flexion", nom: "Flexion d'un profilé", texte: "EN 1993-1-1:2005, 6.2.5 et 6.2.8", etat: anglais, lignes: { profile: "flexion_resistante flexion", solive: "renfort_flexion", poutre: "u_profil" } }
  - { id: "ec3-tranchant", nom: "Effort tranchant d'un profilé", texte: "EN 1993-1-1:2005, 6.2.6", etat: anglais, lignes: { profile: "tranchant_resistant effort_tranchant", longrine: "cisaillement", solive: "renfort_tranchant plat_tranchant", poutre: "u_tranchant" } }
  - { id: "ec3-deversement", nom: "Déversement", texte: "EN 1993-1-1:2005, 6.3.2.2, expression (6.56)", etat: anglais, note: "Moment critique : méthode de l'énergie, comparée à la note NCCI SN003b.", lignes: { profile: "tenue critique elancement reduction deversement", longrine: "flexion" } }
  - { id: "ec3-ame", nom: "Âme sous une charge concentrée", texte: "EN 1993-1-5:2006, 6 et 7.2", etat: anglais, lignes: { profile: "appui pied interaction", longrine: "ame" } }
  - { id: "ec3-fleches", nom: "Flèches d'un profilé", texte: "EN 1993-1-1:2005, 7.2.1", etat: anglais, note: "L'Eurocode ne fixe pas de limite : elle est à choisir pour l'ouvrage.", lignes: { profile: "rigidite totale ajoutee" } }
  - { id: "longrine-ressorts", nom: "Longrine sur des poutrelles qui fléchissent", texte: "Poutre sur appuis élastiques", etat: site, lignes: { longrine: "raideur rigidite reaction" } }
  # ---- Pierre et brique
  - { id: "ec6-resistance", nom: "Résistance d'une maçonnerie en compression", texte: "EN 1996-1-1:2005, 3.6.1.2, expression (3.2), tableau 3.3 ; 2.4.3 ; 6.1.2.1 (3)", etat: anglais, note: "γM = 3,0 au départ : la valeur conseillée la plus sévère pour des blocs ordinaires.", lignes: { linteau: "fk fk_connue fd", mur: "fk fk_connue fd" } }
  - { id: "ec6-hauteur", nom: "Hauteur de flambement et élancement d'un mur", texte: "EN 1996-1-1:2005, 5.5.1.1, 5.5.1.2 et 5.5.1.4", etat: anglais, ecart: "Les murs de refend ne sont pas comptés : c'est prudent.", lignes: { mur: "hauteur elancement einit" } }
  - { id: "mur-ecart", nom: "Place de la charge du plancher sur le mur", texte: "Appui triangulaire : charge au tiers de la profondeur", etat: site, note: "L'EN 1996-1-1, annexe C, propose une autre méthode, écrite pour des planchers en béton.", lignes: { mur: "ef" } }
  - { id: "ec6-compression", nom: "Mur comprimé, en tête, à mi-hauteur et au pied", texte: "EN 1996-1-1:2005, 6.1.2, expressions (6.2) à (6.8), et annexe G", etat: anglais, ecart: "Moment supposé nul au pied, donc moitié moindre à mi-hauteur. Les charges permanentes sont aussi essayées à 1,0.", lignes: { mur: "tete_e tete_phi tete milieu_n milieu_e milieu_phi milieu pied" } }
  - { id: "ec6-concentree", nom: "Charge concentrée sur un mur", texte: "EN 1996-1-1:2005, 6.1.3, expressions (6.9) à (6.11)", etat: anglais, ecart: "Aucune majoration pour des moellons ou une maçonnerie de résistance saisie.", lignes: { linteau: "appui", mur: "diffusion beta axe appui" } }
  # ---- Carbone collé
  - { id: "moise-partage", nom: "Partage de la charge entre une poutre en béton et deux U", texte: "Même flèche des trois pièces", etat: site, note: "Boulons supposés libres de glisser le long de la poutre. Le gain d'un collage est affiché, jamais compté.", lignes: { poutre: "u_acier u_beton u_part u_moment u_flexion u_bout u_colle" } }
  - { id: "moise-boulons", nom: "Boulon traversant une poutre en béton", texte: "EN 1992-1-1:2004, 6.7, et EN 1993-1-8:2005, tableaux 3.1, 3.3 et 3.4", etat: anglais, ecart: "L'Eurocode ne donne pas de formule pour un boulon qui plie dans le béton. Le site écrit l'équilibre plastique du boulon (modèle de Rasmussen, exposé dans la thèse EPFL 10391, 5.1.1), avec la pression de l'article 6.7 limitée à √3 fcd.", note: "Trous à 2 cm au moins au-dessus des barres : choix du site.", lignes: { poutre: "u_trous u_pression u_goujon u_boulon u_courant u_bouts" } }
  - { id: "moise-suspentes", nom: "Cadres qui remontent une charge appliquée en bas de la poutre", texte: "EN 1992-1-1:2004, 6.2.1 (9) et 9.2.5", etat: anglais, ecart: "Longueur des cadres comptés : entre les boulons extrêmes, plus une diffusion à 45° entre les boulons et les barres du bas (choix du site).", lignes: { poutre: "u_suspentes" } }
  - { id: "carbone-flexion", nom: "Plats de carbone collés sous une poutre", texte: "Avis technique 3.3/20-1021_V3 (Sika CarboDur), 2.3.5 et 2.3.7, d'après le TR55", etat: fabricant, ecart: "Poutre seule vérifiée sous G + Q dans tous les cas, sans la dispense de l'avis. Courbe des moments décalée comme pour des barres (EN 1992-1-1, 9.2.1.3). Flèche : le carbone, en section d'acier équivalente, ne compte que pour les charges ajoutées après collage. Contrainte du béton en service : charges permanentes au module de longue durée, charges ajoutées au module de courte durée.", note: "Le TR55 lui-même n'a pas été lu.", lignes: { poutre: "c_section c_initial c_deformation c_traction c_mrd c_flexion c_decollement c_longueur c_ancrage c_service c_sans" } }
  - { id: "carbone-tranchant", nom: "Bandes de carbone en U, effort tranchant", texte: "Avis technique 3.3/19-1005_V3 (SikaWrap), 2.6.5", etat: fabricant, note: "Bandes comptées à 45°, comme dans l'avis ; cadres à cot θ = 2,5. Le glissement des bandes, qui dépend d'essais sur place, n'est pas calculé.", lignes: { poutre: "c_bandes c_vrd c_tranchant" } }
  # ---- Bois et assemblages
  - { id: "ec5-durees", nom: "Durée de la charge, humidité, fluage du bois", texte: "EN 1995-1-1:2004+A1:2008, 2.3.2.2, tableaux 2.3, 3.1 et 3.2", etat: anglais, lignes: { solive: "kmod part_fin" } }
  - { id: "ec5-resistance", nom: "Bois : flexion, cisaillement, appui", texte: "EN 1995-1-1:2004+A1:2008, 3.2, 6.1.5, 6.1.6 et 6.1.7", etat: anglais, note: "Classes C18, C24 et D24 lues dans un guide du Codifab, pas dans la NF EN 338.", lignes: { solive: "flexion cisaillement appui" } }
  - { id: "mixte-partage", nom: "Partage de la charge entre le bois et son renfort", texte: "Même flèche des deux pièces", etat: site, lignes: { solive: "rigidite_bois rigidite_renfort part_debut module" } }
  - { id: "ec5-boulons", nom: "Boulons entre bois et acier, fendage, distances", texte: "EN 1995-1-1:2004+A1:2008, 8.1.4, 8.2.3 et 8.5.1", etat: anglais, note: "Boulons entre bois et Kerto (8.6 et 8.7) : formules écrites de mémoire, copie peu lisible.", lignes: { solive: "boulon_resistance boulon bouts fendage distances" } }
  - { id: "ec3-boulons", nom: "Éclisse : boulons d'acier, section nette, glissement", texte: "EN 1993-1-8:2005, 3.6 et 3.9 ; EN 1993-1-1:2005, 6.2.5", etat: anglais, lignes: { solive: "moment_eclisse section_plats plat effort_aile boulon_eclisse moment_groupe boulon_ame section_nette glissement masse", poutre: "u_perce moment_eclisse effort_aile plat boulon_eclisse boulon_ame section_nette" } }
  - { id: "ec5-fleches", nom: "Flèches du bois", texte: "EN 1995-1-1:2004+A1:2008, 2.2.3 et 7.2", etat: anglais, lignes: { solive: "fleche_debut fleche_finale" } }
---

## Ce que vaut un résultat de ce site

C'est une estimation préliminaire, d'après les Eurocodes et leurs valeurs conseillées. Les annexes nationales françaises n'ont pas été lues : elles peuvent changer des charges, des coefficients et des limites. Un résultat du site ne vaut pas justification réglementaire.

## Comment les calculs sont contrôlés

- **Valeurs de référence** : des exemples résolus, avec leur source, dont des cas publiés par la validation du logiciel code_aster, d'EDF.
- **Ce qui doit toujours rester vrai** : une charge plus forte ne baisse jamais un taux, plus d'acier ne diminue jamais une résistance. Ces règles sont essayées sur des cas tirés au hasard et sur des cas limites.
- **Lignes affichées** : un programme relit les formules écrites à l'écran, refait l'opération et compare au résultat affiché.
- **Pendant votre calcul** : la page contrôle aussi son propre résultat, par exemple l'équilibre d'une section. Si un contrôle échoue, la note n'est pas produite.
- **Second programme** : sur le poste de l'auteur, les calculs sont comparés à ceux des guides, écrits à part en Python.

Une faute dans les contrôles du dépôt arrête la publication. Les défauts trouvés, corrigés ou non, sont listés dans le fichier [DEFAUTS.md](https://github.com/titwoa/calcdiag/blob/main/DEFAUTS.md).

## Ce que ces contrôles ne prouvent pas

Le site et les programmes de comparaison ont été écrits par la même intelligence artificielle, d'après les mêmes lectures. Une règle mal comprise peut donc se retrouver des deux côtés. Seules la relecture d'un ingénieur et la comparaison à des cas réels peuvent lever ce doute.
