---
titre: "CalcDiag"
auteur: 'Publié sur <a href="https://regrain.fr/">regrain.fr</a>.'
sous_titre: "Que peut porter cet ouvrage existant ? Sol, bois, béton armé, acier : vérification d'après les mesures faites sur place."
# Onglets du haut, dans l'ordre. elements : menu de gauche, noms des fichiers de textes sans leur numéro ; voir : éléments d'une autre famille rappelés sous ce menu. Une famille sans élément est annoncée, en grisé.
familles:
  - { id: ouvrage, nom: "Relevé", elements: [ouvrage, descente] }
  - { id: sol, nom: "Sol", elements: [portance], voir: [dallage, semelle, filante, soutenement] }
  - { id: pierre, nom: "Pierre, brique", elements: [mur, arc, soutenement], voir: [linteau, filante, descente] }
  - { id: bois, nom: "Bois", elements: [solive, plancherbois], voir: [profile, feu] }
  - { id: beton, nom: "Béton armé", elements: [dallage, plancher, poutrelles, poutre, poteau, semelle, filante, linteau, feu], voir: [portance, longrine, soutenement] }
  - { id: acier, nom: "Acier", elements: [profile, continue, assemblage, longrine], voir: [poutrelles, solive] }
menu_familles: "Matériaux"
menu_voir: "Voir aussi"
menu_avenir: "À venir"
pied: "Aide à la vérification : ne remplace pas la note d'un ingénieur structure. Méthodes et sources : page Méthode et guides en PDF."
# Photos : src/images/photo-<nom>_c.webp, originaux dans src/images/img-orig/ ; auteurs et licences affichés sous l'image et au colophon
photos_titre: "Les photos"
photos_texte: "Elles viennent de Wikimedia Commons, ou de visites faites par Regrain, sans indication de lieu. Elles illustrent un matériau ou un geste, pas un cas calculé ici. Elles sont réduites et recadrées."
photos_licences: { "CC0": "https://creativecommons.org/publicdomain/zero/1.0/deed.fr", "CC BY 2.0": "https://creativecommons.org/licenses/by/2.0/deed.fr", "CC BY-SA 4.0": "https://creativecommons.org/licenses/by-sa/4.0/deed.fr" }
photos_pages: { ouvrage: fissure, solive: pannes, profile: voutains, plancher: plafond, poutrelles: hourdis, poutre: poutre, mur: moellons, linteau: linteau, poteau: poteau, dallage: dallage, portance: portance, longrine: poutrelles }      # les autres pages prennent la photo de leur matériau
photos:
  # Photos de visites, tirées de regrain/ : copies sans métadonnées (les originaux portent la position du chantier), originaux hors du dépôt
  hourdis: { alt: "Plancher vu de dessous : poutrelles en béton et entrevous en béton léger", titre: "Plancher à poutrelles et entrevous, vu de dessous", auteur: "Regrain", licence: "tous droits réservés" }
  pannes: { alt: "Grosses poutres en bois sous une couverture de tuiles, scellées dans des murs anciens", titre: "Poutres en bois scellées dans les murs", auteur: "Regrain", licence: "tous droits réservés" }
  voutains: { alt: "Balcon vu de dessous : profilés d'acier et briques entre les profilés, béton fissuré au bord", titre: "Balcon en profilés d'acier et briques, fissuré au bord", auteur: "Regrain", licence: "tous droits réservés" }
  poutre: { alt: "Poutre en béton fissurée, dont un morceau s'est détaché et laisse voir l'acier rouillé", titre: "Poutre en béton éclatée par la rouille de ses aciers", auteur: "Regrain", licence: "tous droits réservés" }
  moellons: { alt: "Mur en moellons aux joints dégarnis, à côté de pierres taillées", titre: "Moellons et pierres de taille, joints dégarnis", auteur: "Regrain", licence: "tous droits réservés" }
  pierre: { alt: "Vieux mur en moellons, avec un câble électrique", titre: "Mur ancien en moellons", auteur: "Regrain", licence: "tous droits réservés" }
  fissure: { alt: "Jauge collée en travers d'une fissure de façade", titre: "Jauge posée sur une fissure", auteur: "Regrain", licence: "tous droits réservés" }
  poutrelles: { alt: "Poutrelle d'acier rouillée au bord d'un plancher de briques", titre: "Poutrelles d'acier rouillées et briques", auteur: "Regrain", licence: "tous droits réservés" }
  linteau: { alt: "Dessous d'un linteau de fenêtre peint, fissuré au droit de l'appui", titre: "Linteau fissuré près de son appui", auteur: "Regrain", licence: "tous droits réservés" }
  plafond: { alt: "Sous-face d'une dalle de béton, avec des traces blanches", titre: "Traces blanches sous une dalle de béton", auteur: "Regrain", licence: "tous droits réservés" }
  ouvrage: { alt: "Pièce d'une maison ancienne en travaux : mur de brique, plafond à poutres", titre: "Rez-de-chaussée en travaux, Leyde (Pays-Bas)", auteur: "Sergé Technau, RCE", licence: "CC BY-SA 4.0", page: "https://commons.wikimedia.org/wiki/File:Interieur_begane_grond,_overzicht_van_de_voorkamer_tijdens_verbouwing_-_Leiden_-_20410931_-_RCE.jpg" }
  sol: { alt: "Anciennes fondations de brique dégagées, avec un ouvrier", titre: "Anciennes fondations sous la gare centrale d'Amsterdam", auteur: "Fons Heijnsbroek", licence: "CC0", page: "https://commons.wikimedia.org/wiki/File:2012.08_-_%27Old_%26_new_foundation_constructions_under_Central_Station_Amsterdam%27,_urban_photo_of_construction_activities,_Fons_Heijnsbroek_(12101321055).jpg" }
  bois: { alt: "Charpente et poutres apparentes en bois", titre: "Poutres apparentes", auteur: "Michael Browning", licence: "CC0", page: "https://commons.wikimedia.org/wiki/File:Rustic_house_ceiling_(Unsplash).jpg" }
  beton: { alt: "Quai couvert par une dalle de béton portée par des poteaux évasés", titre: "Quais couverts de la gare d'Austerlitz, Paris", auteur: "Fred Romero", licence: "CC BY 2.0", page: "https://commons.wikimedia.org/wiki/File:Paris_-_Gare_d%27Austerlitz_(23246658931).jpg" }
  acier: { alt: "Deux profilés en I posés au sol, vus en bout", titre: "Profilés en I avant montage", auteur: "W.carter", licence: "CC0", page: "https://commons.wikimedia.org/wiki/File:I-beam_raw_material_at_WP_Welding_3.jpg" }
  poteau: { alt: "Rangées de hauts poteaux ronds en béton, avec des bateaux au pied", titre: "Poteaux en béton sous la piste de l'aéroport de Madère", auteur: "TeWeBs", licence: "CC BY-SA 4.0", page: "https://commons.wikimedia.org/wiki/File:FNC_LPMA_Runway-Extension_underneath.JPG" }
  dallage: { alt: "Deux personnes coulent du béton sur un treillis d'acier", titre: "Coulage d'un sol en béton armé, New York", auteur: "MTA Capital Construction Mega Projects", licence: "CC BY 2.0", page: "https://commons.wikimedia.org/wiki/File:Pouring_the_concrete_floor_slab_along_the_back_of_house_area_of_the_future_LIRR_passenger_concourse._(CM014B,_12-12-2018)_(45591918364).jpg" }
  portance: { alt: "Engin rouge sur chenilles, avec un mât vertical", titre: "Pénétromètre sur chenilles, pour mesurer la résistance du sol", auteur: "Classiccardinal", licence: "CC BY-SA 4.0", page: "https://commons.wikimedia.org/wiki/File:Penetrometre_03.jpg" }
  carottage: { alt: "Carottage d'un ouvrage : la carotteuse est fixée sur la paroi", titre: "Prélèvement d'une carotte de béton", auteur: "USAID Vietnam, CDM Smith", licence: "domaine public", page: "https://commons.wikimedia.org/wiki/File:Collecting_a_concrete_core_sample_of_the_containment_structure_to_analyze_the_insulating_value_after_Phase_1_treatment._(26783265476).jpg" }
  releve: { alt: "Personne casquée agenouillée devant d'anciennes fondations de béton et de brique", titre: "Béton et brique sous la gare centrale d'Amsterdam", auteur: "Fons Heijnsbroek", licence: "CC0", page: "https://commons.wikimedia.org/wiki/File:2012.08_-_%27Concrete_%26_old_brick_foundation_under_Central_Station_Amsterdam%27,_urban_photo_of_construction_activities,_Fons_Heijnsbroek_(12101703396).jpg" }
# Page d'accueil ; la suite du texte est après l'en-tête, le colophon dans 0-colophon.md
accueil:
  titre: "Vérifier un ouvrage existant"
  texte: "Saisissez ce que vous avez mesuré sur place : la page calcule la charge admissible, montre ce qui limite et indique ce qu'il faut encore mesurer."
  commencer: "Commencer par le relevé"
  voir_note: "Voir une note de calcul"
  participer: "Participer"
  dessin: "Coupe d'un bâtiment en béton armé : planchers, poutre, poteaux, mur, semelles, dallage et sol. Chaque étiquette ouvre un onglet."
  legende: "Bâtiment imaginaire. Chaque étiquette ouvre la page de l'élément."
  etiquettes: { plancher: "Dalle pleine", poutrelles: "Poutrelles-hourdis" }
  releve: ["béton", "acier", "sol", "charges"]
  elements_titre: "Que voulez-vous vérifier ?"
  etapes_titre: "Saisir, vérifier, justifier"
  etapes:
    - nom: "Saisir"
      textes: ["Choisissez un matériau en haut, puis un élément dessous. Les valeurs de la page Relevé servent ensuite partout.", "Le bouton ± note vos doutes : une valeur au plus bas, une au plus haut."]
    - nom: "Vérifier"
      textes: ["Le verdict donne le taux de travail et la charge admissible. Avec des doutes, la réponse est oui, non, « à confirmer » ou « mesurez d'abord ».", "La descente de charges suit la charge jusqu'au sol et désigne l'élément le plus faible."]
    - nom: "Justifier"
      textes: ["La note de calcul reprend vos données, les formules et les schémas.", "Le relevé s'enregistre dans un fichier, à garder ou à transmettre."]
  note_titre: "Une note de calcul pour chaque élément"
  note_texte: "Elle s'écrit d'un clic, sans rien envoyer. L'exemple montré est celui d'une poutre en bois renforcée."
  note_points: ["Le verdict et chaque vérification, avec l'article de l'Eurocode", "Vos données, et leurs doutes si vous en avez saisi", "Les formules, avec vos valeurs", "Les efforts et les déformées", "Les dessins cotés, au trait, sur une feuille A3"]
  note_lien: "Ouvrir l'exemple en PDF"
  note_image: "Première page de la note de calcul d'une poutre en bois, et le plan de son renfort sur une feuille A3."
  # Bas de l'accueil : le détail est dans 0-colophon.md. {depot} : l'adresse du dépôt, dans « avis » plus bas
  colophon_titre: "Comment ce site est fait"
  colophon_textes:
    - "Le site est servi gratuitement par GitHub, qui le contrôle et le reconstruit à chaque modification. Tout ce qui le fabrique est dans un dépôt public : les textes, les calculs, les guides et leurs programmes."
    - "Les normes, les livres et les catalogues consultés sont à part, dans un dépôt privé : leurs auteurs n'autorisent pas à les rediffuser. Ils ne servent ni à lire le site, ni à le reconstruire ; leurs références sont dans les guides."
    - "Vous pouvez faire une remarque ou corriger un texte sans rien installer, avec un compte GitHub gratuit, ou copier tout le projet pour le modifier."
  colophon_liens:
    - { nom: "Corriger ou reprendre le site", page: "participer" }
    - { nom: "Pourquoi deux dépôts", page: "colophon" }
    - { nom: "Faire une remarque", adresse: "{depot}/issues" }
    - { nom: "Les deux dépôts expliqués (PDF)", adresse: "{depot}/blob/main/livrables/ARCHITECTURE.pdf" }
# Pages autour des calculs, dans l'ordre des menus : nom court ; leurs textes sont dans 0-<page>.md (« methode » : 0-regles.md)
pages:
  diagnostic: { nom: "Diagnostic" }
  mesurer: { nom: "Mesurer" }
  aide: { nom: "Aide" }
  methode: { nom: "Méthode" }
  livrables: { nom: "Livrables" }
  participer: { nom: "Participer" }
  colophon: { nom: "À propos" }
accueil_lien: "Accueil"
documents_titre: "Documents compagnons"
documents_texte: "Six guides, un par famille, expliquent les méthodes et leurs sources ; une note présente les normes du diagnostic, une autre les bâtiments anciens et les monuments historiques, une troisième le calcul d'un pronostic, une quatrième les ponts, une cinquième deux méthodes encore en projet ; deux notes théoriques démontrent les formules de la maçonnerie et montrent comment calculer avec Python. Les renvois marqués PDF ouvrent le guide à la bonne page."
# fichier : nom du PDF, copié par « just guides-site » dans web/public/guides ; pages : pages du site dont l'encadré « Dans les guides » le cite
documents:
  - { guide: "investigations", fichier: "guide_investigations_ouvrages-existants.pdf", titre: "Guide Investigations", texte: "Que relever, avec quel appareil, et comment lire la réponse.", pages: "ouvrage dallage plancher poutrelles poutre portance" }
  - { guide: "sol", fichier: "guide_calcul_sol-fondations.pdf", titre: "Guide Sol et fondations", texte: "Dallage, portance, semelles, descente de charges, mur de soutènement.", pages: "dallage portance semelle filante descente soutenement" }
  - { guide: "beton", fichier: "guide_calcul_beton-arme.pdf", titre: "Guide Béton armé", texte: "Dalle sur poutres, poutrelles, poteau, tenue au feu.", pages: "plancher poutrelles poutre poteau feu descente" }
  - { guide: "maconnerie", fichier: "guide_calcul_maconnerie.pdf", titre: "Guide Maçonnerie", texte: "Mur, appui de poutre, linteau, arc et voûte.", pages: "mur linteau arc soutenement" }
  - { guide: "bois", fichier: "guide_calcul_bois.pdf", titre: "Guide Bois", texte: "Solive, poutre, plancher complet, renforts.", pages: "solive plancherbois feu" }
  - { guide: "metal", fichier: "guide_calcul_metal.pdf", titre: "Guide Métal", texte: "Poutre, poutre continue, assemblages, longrine.", pages: "profile continue assemblage longrine" }
  - { guide: "diagnostic", fichier: "note_normes_diagnostic-structure.pdf", titre: "Note, les normes du diagnostic", texte: "Quels textes suivre pour un bâtiment existant, et un exemple jusqu'aux travaux." }
  - { guide: "ancien", fichier: "note_diagnostic_bati-ancien.pdf", titre: "Note, les bâtiments anciens", texte: "Bâti ancien et monuments historiques : démarches, altérations en photos, sondages, pronostic." }
  - { guide: "pronostic", fichier: "note_pronostic_ouvrages-existants.pdf", titre: "Note, calculer un pronostic", texte: "Quatre exemples : immeuble ancien, bâtiment récent, pont, mur de soutènement. Capteurs et seuils d'alerte, méthodes comparées, tableaux de bord." }
  - { guide: "ponts", fichier: "note_diagnostic_ponts.pdf", titre: "Note, les ponts", texte: "Ponts, ponceaux et buses : désordres en photos, IQOA, VSC et IQOA+ comparées, tableau de bord, affouillement, pronostic." }
  - { guide: "methodes", fichier: "note_methodes_irp-iqoa-plus.pdf", titre: "Note, IRP et IQOA+", texte: "Deux méthodes proposées, pas encore appliquées : d'où elles viennent, comment les refaire, ce qu'il reste à prouver." }
  - { guide: "theorie", fichier: "note_theorie_maconnerie.pdf", titre: "Note, théorie de la maçonnerie", texte: "Mur, appui, arc, soutènement, cheminée : d'où viennent les formules, et quelle force crée chaque fissure." }
  - { guide: "python", fichier: "note_calcul-structure_python.pdf", titre: "Note, calculer avec Python", texte: "Chercher une portée, une section ou un renfort par essais successifs, sans être informaticien." }
# Questions et commentaires des internautes, publiés dans les « issues » du dépôt GitHub. ouvert: true seulement quand le dépôt existe et est public.
avis:
  ouvert: true
  depot: "titwoa/calcdiag"
  titre: "Une question, un commentaire ?"
  texte: "Dites ce qui n'est pas clair, ce qui manque, ou ce qui vous semble faux. La réponse servira aussi aux autres lecteurs."
  genre: "C'est"
  genres: ["Une question", "Un commentaire", "Une erreur dans un calcul"]
  message: "Votre message"
  joindre: "Joindre mes valeurs saisies et le verdict"
  public: "Votre message sera public : n'y mettez ni nom, ni adresse, ni téléphone. Rien ne part avant que vous ayez validé sur GitHub, avec un compte gratuit."
  attente: "L'envoi en ligne ouvrira avec la publication du site. En attendant, copiez votre message et transmettez-le à la personne qui vous a donné cette page."
  envoyer: "Continuer sur GitHub"
  copier: "Copier le message"
  copie: "Message copié."
  echec: "La copie a échoué : sélectionnez le texte et copiez-le à la main."
  vide: "Écrivez d'abord votre message."
  lire: "Lire les questions déjà posées"
  page: "Page"
  revision: "Révision"
  valeurs: "Valeurs saisies"
  verdict: "Taux affiché"
commun:
  vue3d:
    titre: "En perspective"
    texte: "En orange : la pièce que cette page calcule. Dessin de principe, qui ne suit pas vos données."
    pages:
      dallage: "Dalle posée sur le sol, coupée par des joints en quatre panneaux ; une machine sur quatre pieds occupe le panneau étudié"
      plancher: "Dalle en béton portée par des poutres et des poteaux ; la dalle et une poutre sont étudiées"
      poutrelles: "Plancher en cours de montage : poutrelles, entrevous, puis béton coulé par-dessus"
      poutre: "Poutre en béton entre deux poteaux, sous le bord d'une dalle"
      poteau: "Poteau d'un rez-de-chaussée, sous une dalle, avec le poteau de l'étage au-dessus"
      semelle: "Fouille ouverte sur la semelle carrée d'un poteau, sous le sol du bâtiment"
      filante: "Fouille ouverte au pied d'un mur : la semelle court sous toute sa longueur"
      portance: "Terrain coupé en trois couches : une semelle appuie sur le sol, une sonde le mesure à côté"
      profile: "Poutre en acier entre deux murs, sous les solives d'un plancher"
      longrine: "Deux profilés en acier posés sur un plancher ancien, sous une machine"
      solive: "Poutre en bois entre deux murs, renforcée par deux profilés en acier vissés sur ses côtés"
      descente: "Bâtiment de trois étages : un poteau et sa semelle reçoivent une part de chaque plancher"
      mur: "Mur en maçonnerie sur deux étages, qui porte les solives d'un plancher"
      linteau: "Linteau au-dessus d'une porte, dans un mur de brique"
      plancherbois: "Plancher en bois complet : solives et poutre maîtresse, sur deux murs et un pilier"
      feu: "Pièce où brûle un feu : la dalle et la poutre au-dessus sont étudiées"
      assemblage: "Bout de poutre boulonné sur un plat soudé au poteau, et tirant plat boulonné sur un gousset"
      arc: "Arc en pierre entre deux massifs, avec les terres qu'il porte"
      soutenement: "Deux murs de soutènement coupés : un mur en pierre épais, et un mur mince en béton armé sur une semelle large"
      continue: "Poutre en acier d'un seul tenant sur deux murs et deux poteaux"
  boutons:
    croquis: "Vue schéma"
    calcul: "Note de calcul"
    imprimer: "Imprimer la fiche"
    imprimer_pdf: "Note en PDF"
    explications: "Explications"
    raz: "Revenir à l'exemple"
    raz_sur: "Effacer les valeurs de cet onglet et revenir à l'exemple ?"
  treillis:
    titre: "Panneau de treillis soudé"
    releve: "Aciers relevés sur place"
  # Version du programme, au pied des pages et dans la note ; {c} : commit, {j} : date
  version:
    texte: "Version du {j}, commit {c}"
    modifie: "avec des modifications non enregistrées"
    inconnue: "Version inconnue"
    # Révision d'une page : {n} modifications de son texte ou de son calcul, la dernière le {j}, commit {c}
    revision: "révision {n} du {j}, commit {c}"
    page: "Cette page"
    regle: "Règle suivie et texte lu"
    annexe: "Joindre le détail des règles suivies à la note PDF"
  note:
    portee: "Ce que vaut cette note"
    p_programme: "Programme"
    p_referentiel: "Textes suivis"
    p_revision: "Page"
    p_relecture: "Relecture"
    p_controles: "Contrôles"
    p_controles_texte: "Avant chaque mise en ligne, le programme est comparé à des valeurs de référence et à des cas tirés au hasard ; une faute arrête la publication. Ces contrôles ne remplacent pas une relecture."
    p_ecarts: "Écarts volontaires avec les textes"
    p_empreinte: "Empreinte des données"
    p_empreinte_texte: "SHA-256 des noms et valeurs du tableau « Données relevées » : {h}"
    annexe: "Règles suivies et textes lus"
    p_statut: "Estimation préliminaire selon les principes des Eurocodes, valeurs recommandées, hors annexes nationales ; ne vaut pas justification réglementaire."
    p_verifie: "Vérifié"
    p_non_verifie: "Non vérifié ou hors domaine, dans ce calcul"
    p_jamais: "Jamais vérifié par cette page"
    p_cas_s: "Charges à ajouter soi-même aux valeurs saisies"
    p_cas_n: "Charges non comptées"
    p_origines: "Origine des valeurs saisies"
    p_sans_origine: "Non précisée"
    p_rien: "rien"
    attente: "Préparation…"
    site: "CalcDiag"
    # Adresse du lien « CalcDiag » quand la note est faite sur le poste ; en ligne, le site met la sienne
    adresse: "https://regrain.fr/calcdiag/"
    page: "page"
    ouvrage: "Ouvrage :"
    releve: "Relevé du :"
    donnees: "Données relevées"
    croquis: "Plans et coupes"
    graphes: "Sollicitations et graphiques"
    sous_site: "site web de vérification des structures existantes"
    fiche: "Fiche résumée d'une vérification par calcul"
    suivant: "Suivant :"
    avis_site: "Document produit par le site web CalcDiag. Ce n'est pas un calcul issu d'un logiciel professionnel, et il ne remplace pas la note d'un ingénieur structure."
    feuille: "Feuille"
    format: "Format"
    echelles: "Échelles"
    echelles_plan: "Sous chaque titre"
    date: "Édité le"
    cotes_plan: "Cotes en mm"
    notes: "Notes"
    nomenclature: "Nomenclature"
    avis_plan: "Plan produit par le site web CalcDiag, et non par un logiciel professionnel. À faire valider par un ingénieur structure avant fabrication ou travaux."
    sans_echelle: "Sans échelle"
    plan_note: "Croquis cotés tirés de la page. Vérifier les cotes sur place."
    cas: "Cas de charge"
    doutes: "Doutes"
    comparer: "Avant et après renfort"
    origine: "Doute et origine"
  # Doutes : une valeur au plus bas et au plus haut, un verdict à cinq réponses
  doutes:
    proposer: "± Proposer des doutes"
    effacer: "Effacer"
    bouton: "Doute et origine de cette valeur"
    bas: "Au plus bas"
    haut: "Au plus haut"
    origine: "D'où vient la valeur ?"
    aucun: "Aucun doute saisi : le verdict suppose toutes les valeurs exactes. Le bouton ± règle une valeur, « Proposer des doutes » les remplit toutes."
    passe: "Oui, malgré les doutes"
    probable: "Oui, probablement : à confirmer par une mesure"
    improbable: "Non, probablement : à confirmer par une mesure"
    sans: "Pas de réponse : le calcul ne couvre pas tous les cas"
    refus: "Non, même dans le cas favorable"
    mesurez: "Mesurez d'abord"
    court_passe: "oui"
    court_refus: "non"
    court_sans: "pas de réponse"
    court_probable: "oui, à confirmer"
    court_improbable: "non, à confirmer"
    court_doute: "à mesurer"
    plage: "Taux de {b} à {h} ({v})."
    extreme_probable: "Si toutes les valeurs sont défavorables en même temps : {t}. La charge ne passerait alors pas."
    extreme_improbable: "Si toutes les valeurs sont favorables en même temps : {t}. La charge passerait alors."
    extreme_sans: "Avec les valeurs saisies ou avec leurs doutes, une vérification sort du domaine du calcul ou n'est pas faite : aucune conclusion n'est possible sans mesure ou sans ingénieur."
    impossible: "calcul impossible"
    deja_non: "Avec les valeurs saisies, la réponse est déjà non : la mesure peut la confirmer ou l'inverser."
    suffit: "Si la mesure confirme la valeur saisie, les autres doutes ne changent plus la réponse."
    insuffisant: "Cette mesure seule ne suffira pas : il faudra lever aussi les suivantes."
    effets: "Effet de chaque doute, pris seul, sur le taux"
    exclus: "Doute trop large, non compté : {n}."
    de_a: "avec les doutes : {b} à {h}"
  origines:
    aucune: "non précisée"
    mesure: "Mesuré sur place"
    plan: "Lu sur un plan"
    document: "Lu dans un document"
    descente: "Descente de charges"
    suppose: "Supposé"
  mesures:
    d: "Ouvrir l'enrobage en un point et mesurer la hauteur au réglet."
    treillis: "Ouvrir l'enrobage en un point et mesurer la hauteur au réglet."
    beton: "Prélever des carottes et les faire écraser."
    acier: "Dégager une barre : lisse ou à reliefs ? Si besoin, en faire essayer un morceau."
    portee: "Mesurer la portée au télémètre, entre appuis."
    portee_courte: "Mesurer la portée au télémètre, entre appuis."
    revetement: "Percer le revêtement et mesurer chaque couche."
    leger: "Percer le revêtement et mesurer chaque couche."
    charge: "Peser la charge, ou lire la fiche de la machine."
    module: "Demander un essai pressiométrique, ou une plaque."
    portance: "Demander un essai de sol au pied de la fondation."
    epaisseur: "Percer ou carotter, puis mesurer l'épaisseur."
    fouille: "Faire une fouille au pied et mesurer."
    fouille_cm: "Faire une fouille au pied et mesurer."
    moment: "Préciser la liaison entre la poutre et le poteau."
    bloc: "Prélever quelques briques ou pierres et les faire écraser."
    mortier: "Faire mesurer le mortier sur place, au pénétromètre, ou en prélever."
    maconnerie: "Demander un essai sur place, par exemple avec des vérins plats."
    terres: "Prélever les terres et le sol, et demander leur angle de frottement en laboratoire."
    appui_mur: "Ouvrir un empochement et mesurer la profondeur de l'appui."
    autre: "Mesurer cette valeur sur place."
  # Valeurs communes à tous les onglets
  communs:
    lie: "valeur commune"
    relier: "reprendre la valeur commune ({v})"
    refus: "{n} : la valeur commune sort des limites de cet onglet, elle n'est pas reprise."
  # Sous les graphiques M, V et déformée, quand la vérification dépassée ne s'y lit pas
  hors_graphe: "Dépassement qui ne se lit pas sur ces graphiques : {n}. Ils montrent la flexion, l'effort tranchant et la flèche des pièces, pas leurs assemblages, leurs appuis ni les efforts locaux. Voir le détail dans la colonne des vérifications."
  plis: { rempli: "rempli", vide: "facultatif" }
  # Portée / hauteur, comparée à l'usage : un repère, sans effet sur le verdict
  reperes: { elance: "élancé", trapu: "trapu", courant: "courant", plage: "usage : {a} à {b}", maxi: "usage : {b} au plus" }
  # Bouton « Chercher un renfort qui convient » ; chaque page ajoute « chercher: page » et « page_rien » dans son fichier
  chercher:
    bouton: "Chercher un renfort qui convient"
    attente: "Recherche en cours…"
    titre: "Renforts qui conviennent"
    poser: "Essayer"
    pose: "En place"
    ouvrir: "Ouvrir"
    remplacer: "La page Poutre en profilé est déjà remplie. Remplacer sa saisie par ce renfort ?"
    rien: "Aucun renfort essayé ne suffit."
    mieux: "Le meilleur essai, {n}, arrive à un taux de {t}. Ce qui bloque : {c}."
    note: "Du plus léger au plus lourd, d'après les calculs de cette page. « Essayer » remplit la saisie et garde le résultat précédent comme « avant »."
    doutes: "Vos doutes ne sont pas comptés dans cette recherche : ils le sont dans le verdict, une fois le renfort essayé."
    masses: "{m} kg/m, {t} kg par profilé"
    meme_profile: "Même profilé"
    meme_longueur: "Même longueur"
  comparer:
    titre: "Avant et après renfort"
    aide: "Gardez le résultat actuel, puis changez les données (renfort, charge) : les deux s'affichent côte à côte."
    avant: "Avant"
    apres: "Maintenant"
    taux: "Taux"
    garder: "Garder comme « avant »"
    refaire: "Remplacer « avant »"
    oublier: "Oublier"
  etat:
    rouille: "Barres rouillées : Ø {a} réduit à {b} mm, soit {p} % d'acier en moins. C'est compté. La rouille peut aussi décoller le béton et l'ancrage : cela n'est pas compté."
    fissure: "Fissure de {w} mm : au-delà de 0,3 mm, ouverture que l'Eurocode 2 conseille de ne pas dépasser dans une pièce neuve (0,4 mm au sec, tableau 7.1N). Chercher la cause avant d'ajouter une charge."
    fleche: "Flèche mesurée ({m} mm) plus forte que la flèche calculée ({c} mm) : une donnée est fausse, ou la pièce est abîmée. Le verdict n'est pas sûr."
  profils:
    titre: "Profilé (catalogue ArcelorMittal V2026-3)"
    autre: "Autre : saisir ses cotes"
    autre_court: "Profilé relevé"
  # État d'une vérification qui n'est ni « vérifié » ni « dépassé »
  # Charges prises en compte, page par page : une lettre par page, dans l'ordre de « pages ». C : calculée ; S : à ajouter soi-même ; N : non comptée ; - : sans objet
  cas_charges:
    titre: "Charges comptées et non comptées"
    chapeau: "Une charge non comptée n'est pas une charge nulle : si elle existe chez vous, le résultat de cette page ne suffit pas."
    colonnes: ["Charge", "Cette page", "Précision"]
    etats: { C: "Calculée", S: "À ajouter vous-même", N: "Non comptée", "-": "Sans objet" }
    pages: "dallage plancher poutrelles poutre poteau semelle filante portance profile longrine solive descente mur linteau plancherbois feu continue assemblage arc soutenement"
    lignes:
      - ["Poids propre de l'élément étudié", "-CSCCCCSCSCCCCCCC-CC", ""]
      - ["Revêtements, chapes, cloisons fixes", "-SSSSSSSSSSSSSSSSSSS", ""]
      - ["Cloisons mobiles", "SSSSSSSSSSSSSSSSSSSS", "de 0,5 à 1,2 kN/m² à ajouter à la charge répartie, selon leur poids (EN 1991-1-1, 6.3.1.2 (8))"]
      - ["Exploitation répartie : personnes, meubles, stockage", "CCCCSSSSCCCCSCCCCSCC", ""]
      - ["Charge ponctuelle de l'usage, Qk, seule", "SCCC----CNC-SSNNNSCN", "dallage : cas « Un pied »"]
      - ["Machine, palettier ou poteau posé", "CCCCSSCSCCCCSCNNNSCN", ""]
      - ["Chariot élévateur qui roule", "CCCCSSSSCNNNSSNNNSNN", "classes FL 1 à FL 6, effet dynamique compris"]
      - ["Freinage du chariot", "NNNNNNNNNNNNNNNNNNNN", "30 % de l'essieu, à l'horizontale (EN 1991-1-1, 6.3.2.3 (6))"]
      - ["Neige et entretien de la toiture", "-SSSSSSSS-SCSSSSSSSS", ""]
      - ["Charges variables réduites par ψ₀ quand elles se cumulent", "-NNNSSSSNNNCNNNNNNN-", "sans réduction, tout est ajouté en entier : c'est prudent"]
      - ["Poids favorable, compté à 1,0 au lieu de 1,35", "----C-CN---NCN--CNCC", "poteau avec un moment, semelle filante décalée"]
      - ["Travées chargées une sur deux", "-NNNS---NNNSNNNNCN--", "poteau : par le moment saisi ; descente : par la majoration de continuité"]
      - ["Vent, stabilité d'ensemble", "-NNNNNNNNNNNNNNNNNNN", ""]
      - ["Poussée des terres et de l'eau", "N---NNNN---NNN----NC", ""]
      - ["Température et retrait empêchés", "NNNNNNNNNNNNNNNNNNNN", ""]
      - ["Chocs et vibrations", "NNNNNNNNNNNNNNCNNNNN", "plancher en bois : vibrations sous les pas seulement"]
      - ["Fatigue", "NNNNNNNNNNNNNNNNNNNN", "sauf les coefficients de trafic du dallage"]
      - ["Incendie", "NNNNNNNNNNNNNNNCNNNN", "feu normalisé, sur une dalle, une poutre ou un poteau en béton armé, ou une poutre en bois"]
      - ["Séisme", "NNNNNNNNNNNNNNNNNNNN", ""]
      - ["Ponts, réservoirs, silos, parois enterrées", "NNNNNNNNNNNNNNNNNNNN", "génie civil : hors du site"]
  # Contrôles faits par la page à chaque calcul (src/calcul/moteur-interne.js)
  interne:
    oui: "Contrôles internes : {n} faits, aucun en échec."
    echec: "Contrôle interne en échec : {n}. Faute probable du programme : ne vous fiez pas à ce résultat, et signalez-le. La note est bloquée."
    nombres: "un taux n'est pas un nombre"
    equilibre: "le béton comprimé n'équilibre pas l'acier"
    axe: "l'axe neutre sort de la section"
    appui: "le moment n'est pas nul sur l'appui"
    sol: "la pression du sol n'équilibre pas la charge"
    reactions: "les réactions n'équilibrent pas les charges"
    croissance: "plus de charge donne un taux plus faible"
  etats:
    hors: "hors domaine"
    nonv: "non vérifié"
    sans_charge: "Pas de charge admissible : une vérification de résistance manque ou sort du domaine du calcul."
    cause_hors: "Hors du domaine du calcul"
    cause_nonv: "Non vérifié"
    motifs:
      soulevement: "Un appui se soulève : le calcul suppose que la poutre y est attachée vers le bas. À vérifier, ou à faire."
      soutenement_abime: "Mur bombé, penché, fissuré ou déplacé : le calcul suppose un mur droit et immobile. En chercher la cause d'abord."
      soutenement_fragile: "Moins d'acier que le minimum de l'Eurocode 2 (9.2.1.1) : le béton pourrait rompre d'un coup, dès sa première fissure."
      arc_abime: "Arc déformé, fissuré ou d'état inconnu : le calcul suppose un arc régulier et des joints pleins. En chercher la cause d'abord."
      mur_abime: "Mur fissuré, bombé, creux, ou d'état inconnu : le calcul suppose un mur sain. En chercher la cause d'abord."
      linteau_haut: "Linteau trop haut pour sa portée : sous trois fois la hauteur, l'Eurocode 2 (5.3.1 (3)) ne parle plus de poutre, et ces formules ne sont plus sûres."
      linteau_cadres: "Cadres absents, trop rares ou trop espacés (9.2.2). L'Eurocode 2 ne l'admet que pour un linteau secondaire de 2 m au plus, dont le béton suffit seul (6.2.1 (4))."
      linteau_lisse: "Barres lisses : ancrage estimé d'après le BAEL 91 (50 Ø). Il dépend surtout des crochets, à voir par un sondage. À faire juger par un ingénieur."
      linteau_inconnue: "Type de barre inconnu : la page retient la plus longue des deux longueurs d'ancrage, à reliefs ou lisse. Dégager une barre pour le savoir."
      mur_axe: "La charge de la poutre tombe à plus d'un quart de l'épaisseur de l'axe : la règle de l'Eurocode 6 (6.1.3 (4)) ne s'applique plus. Allonger l'appui dans l'épaisseur du mur."
      moise_continu: "U moisés sur une poutre continue : le partage de la charge est calculé pour une travée simple. À faire juger par un ingénieur."
      carbone_beton: "Béton faible pour du carbone collé : sa traction estimée est sous 1,5 MPa, le minimum demandé pour coller. Seuls des essais d'arrachement sur place peuvent lever ce doute."
      beton: "Béton plus faible que la plus basse classe de l'Eurocode 2 (C12/15) : les formules ne s'appliquent plus."
      lisse: "Barres lisses : l'ancrage calculé vaut pour des barres à reliefs. Des barres lisses tiennent moins bien, et souvent par leurs crosses seulement. À faire juger par un ingénieur."
      inconnue: "Type de barre inconnu : elles sont peut-être lisses, et l'ancrage calculé vaut pour des barres à reliefs. Dégager une barre pour le savoir."
  groupes: { usage: "Circulation et charge ponctuelle" }
  aides:
    usage: "Chaque charge est essayée à plusieurs places, et la plus sévère est gardée. Chariot : l'essieu chargé, majoré pour le roulage, avec la charge répartie autour. Charge ponctuelle : seule, sans la charge répartie ; 0 : non vérifiée."
  verifs_usage:
    h: "Chariot élévateur | EN 1991-1-1, 6.3.2.3"
    k: "Charge ponctuelle de l'usage | EN 1991-1-1, 6.2.1 (3)"
  calcul_usage:
    titre: "Charges mobiles, à leur place la plus défavorable"
    roue: "Charge d'une roue, roulage compris"
    qk: "Charge ponctuelle de l'usage, à l'ELU"
  listes:
    chariot: { titre: "Chariot élévateur", v_non: "Aucun", v_FL1: "FL 1 : 21 kN à vide, 10 kN levés", v_FL2: "FL 2 : 31 kN à vide, 15 kN levés", v_FL3: "FL 3 : 44 kN à vide, 25 kN levés", v_FL4: "FL 4 : 60 kN à vide, 40 kN levés", v_FL5: "FL 5 : 90 kN à vide, 60 kN levés", v_FL6: "FL 6 : 110 kN à vide, 80 kN levés", v_autre: "Autre : saisir l'essieu" }
    pneus: { titre: "Roues du chariot", v_pneus: "Pneus gonflés (× 1,4)", v_pleins: "Bandages pleins (× 2)" }
    trafic: { titre: "Passages du chariot", v_courant: "Courants (× 1,2)", v_intense: "Intenses (× 1,4)" }
    barre: { titre: "Surface des barres", v_relief: "À reliefs (crantées, nervurées)", v_lisse: "Lisses", v_inconnue: "Inconnue" }
    nuance: { titre: "Nuance d'acier", v_S235: "S235", v_S275: "S275", v_S355: "S355", v_autre: "Autre : saisir fy" }
    methode: { titre: "Ce que l'on sait du sol", v_pressio: "Essai au pressiomètre", v_penetro: "Pénétromètre, calé sur un pressiomètre", v_etude: "Pression admissible d'une étude de sol" }
    nature: { titre: "Nature du sol", v_argile: "Argile ou limon", v_sable: "Sable ou grave", v_craie: "Craie", v_marne: "Marne ou roche altérée" }
    encastre: { titre: "Terre autour de la semelle", v_0: "peut être enlevée, ou a été remuée", v_1: "restera en place, jamais remuée" }
  champs:
    Qk: "Charge ponctuelle de l'usage, Qk"
    essieu: "Essieu avant, chariot chargé"
    voie: "Écart entre les roues avant"
    qadm: "Pression admissible (ELS), poids compris"
    pl: "Pression limite pl*"
    qd: "Résistance de pointe qd"
    rb: "Rapport β = qd / pl*, calé sur place"
    EM: "Module EM"
    al: "Coefficient α"
  portance:
    titre: "2. Le sol : de l'essai à la pression admissible"
    essai: "Résistance mesurée, pl*"
    net: "Rupture sous la semelle"
    securite: "Après sécurité (÷ 2,76)"
    terres: "Pression admissible, avec le poids des terres"
    admise: "Pression admissible"
    reelle: "Pression réelle sous la semelle"
    lecture: "La semelle appuie à <b>{p} kPa</b> ; le sol en admet <b>{a}</b>."
    minimum_pl: "Pour que le sol tienne, il faut une pression limite pl* d'au moins <b>{v} MPa</b>."
    minimum_qd: "Pour que le sol tienne, il faut une résistance de pointe qd d'au moins <b>{v} MPa</b>."
    tassement: "Enfoncement calculé, à long terme : environ <b>{w} mm</b>."
    tassement_plus: "Il en reste {w} mm à venir, au-delà de la charge déjà portée."
    calage: "Du pénétromètre au pressiomètre"
    facteur: "Facteur de portance (tableau 11)"
    resistance: "Pression de rupture"
    au_dessus: "Poids des terres à côté de la semelle"
    decalage: "Réduction pour charge décalée"
    taux_els: "Sol, charges réelles (ELS)"
    taux_elu: "Sol, charges majorées (ELU)"
    enfoncement: "Enfoncement (Ménard, annexe H)"
    al_calage: "Un pénétromètre seul ne donne pas la portance : β doit venir d'un pressiomètre fait à côté. Sans ce calage, le verdict sur le sol n'est qu'un ordre de grandeur."
    al_faible: "Sol très mou : la méthode sort de son domaine courant. Il faut une étude particulière."
    al_encastre: "La terre autour de la semelle est comptée : toute tranchée ou fouille à côté retirerait cette aide."
    al_etude: "Vérifiez dans l'étude que la pression donnée est bien à l'ELS et comprend le poids de la semelle et des terres. L'enfoncement n'est pas calculé ici."
    al_tassement: "Enfoncement calculé de {w} mm : au-delà de 10 mm, à faire juger par un géotechnicien."
    al_hausse: "La charge dépasse de {h} % celle déjà portée sans désordre."
    al_moins: "La charge reste inférieure de {h} % à celle déjà portée sans désordre. C'est rassurant, mais ce n'est pas une preuve."
  # Coupes de l'ouvrage étudié, pages bois et acier (src/calcul/coupes.js)
  ouvrage:
    long: "Coupe le long de la pièce"
    travers: "Coupe A-A, en travers"
    decor: "La pièce, ses appuis et leurs écarts sont à l'échelle. La hauteur d'étage, l'épaisseur des murs et le personnage ne sont là que pour situer."
  aide_ouvrir: "Aide pour ces valeurs"
  sommaire: "Sur cette page"
  dans_guide: "Dans les guides"
  autres: "Autres éléments"
  calcul_titre: "Note de calcul"
  verdict:
    titre: "Verdict"
    taux: "taux de travail"
    ok: "Vérifié"
    juste: "Marge faible"
    non_resistance: "Dépassé : résistance"
    non_fleche: "Dépassé : flèche"
    hors: "Non vérifié : hors du domaine du calcul"
    nonv: "Non vérifié"
    non_deux: "Dépassé : résistance et flèche"
    # Au bout de chaque ligne
    ligne_ok: "vérifié"
    ligne_non: "dépassé"
    bloque: "Ce qui bloque"
    limite_mot: "Ce qui limite"
    limite: "Limite"
    admissible: "Charge admissible"
    admissible_ici: "Charge admissible à cet endroit"
    sans_fleche: "Sans tenir compte des flèches"
    detail: "Vérifications"
    pour: "pour"
    corriger: "Données à corriger"
    corriger_vue: "Corrigez les données pour afficher le résultat."
    inconnu_vue: "Choisissez une poutrelle, ou saisissez ses valeurs, pour afficher le résultat."
    mise_en_garde: "Aide à la vérification : ne remplace pas la note d'un ingénieur structure."
---
