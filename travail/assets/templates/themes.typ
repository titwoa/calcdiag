// themes.typ — couleurs et polices des documents du cours, regroupées par thème.
// Le thème appliqué à tous les documents se choisit en bas de ce fichier.

#let canopee = (
  accent:       rgb("#1e3a5f"),   // bleu marine : bandeau, rubriques, en-têtes de tableau
  texte:        black,
  discret:      luma(110),        // pied de page, crédits
  filet:        luma(200),        // traits sous les rubriques, pied de page
  fond-alterne: luma(245),        // lignes paires des tableaux
  fond-encadre: luma(245),        // encadré pédagogique
  lien:         rgb("#1565c0"),   // liens Internet : bleu, nettement plus clair que le texte
  police-texte:  "Atkinson Hyperlegible",
  police-titres: "Atkinson Hyperlegible",
  graisse-titres: "bold",
  police-mono:   "DejaVu Sans Mono",
  police-signes: "DejaVu Sans",   // ✗ ✓ →, absents des polices de texte
)

// Relevés dans RSSA_S01E03_Guide_20260701_en.pdf et RSS_Brand_Layer-Standard-Sheet.pdf
#let mcneel = (
  accent:       rgb("#bb0000"),   // rouge : bandeau, rubriques, en-têtes de tableau
  texte:        rgb("#1a1a1a"),
  discret:      rgb("#888888"),
  filet:        rgb("#e2e2e2"),
  fond-alterne: rgb("#f9f0f0"),   // rose chaud des lignes paires
  fond-encadre: rgb("#f4f4f4"),
  lien:         rgb("#1565c0"),   // liens Internet : bleu, distinct du rouge par la teinte et souligné
  police-texte:  "Roboto",
  police-titres: "Lato",          // en graisse Heavy (800), installée à part de Lato Google
  graisse-titres: 800,
  police-mono:   ("Roboto Mono", "DejaVu Sans Mono"),   // repli sans serif si Roboto Mono manque
  police-signes: "DejaVu Sans",   // ✗ ✓ →, absents de Roboto
)

// Relevé dans la feuille de style de panoply.so (version claire, data-theme=light), 12/10/2026. Utilisé par
// kit_panoply_mdl.typ (brief DUO) et par les manuels (theme-manuels ci-dessous). `style: "panoply"` active, dans
// manuel_mdl.typ, les formes du site : titres resserrés, étiquettes en capitales mono, cartes arrondies.
#let panoply = (
  accent:       rgb("#0d756a"),   // vert sarcelle foncé : en-têtes de tableau, pastilles, puces
  style:        "panoply",
  accent-encre: rgb("#04352f"),   // le même, presque noir : surtitre, intertitres, étiquettes
  accent-fonce: rgb("#0a4a43"),   // tuiles de l'architecture 3D (dos de couverture du manuel AIC)
  fond-entete:  rgb("#0d756a").transparentize(85%),   // en-têtes de tableau : accent très transparent (OLT, 13/10/2026)
  encre-entete: rgb("#04352f"),   // texte des en-têtes de tableau : vert presque noir, lisible sur le fond clair
  fil-rouge:    rgb("#b4532a"),   // guides du projet (fil rouge) : orange brûlé, titre, carré, sommaire, pastilles (OLT)
  texte:        rgb("#0a0a0a"),
  gris-titre:   rgb("#999999"),   // première moitié des titres en deux tons
  discret:      rgb("#666666"),
  filet:        rgb("#e6e5e0"),
  fond-alterne: rgb("#f5f5f4"),
  fond-encadre: rgb("#f5f5f4"),   // cartes : encadrés, tableaux
  fond-pastille: rgb("#e8e7e2"),
  lien:         rgb("#1565c0"),
  rayon:        10pt,             // coins des cartes (14 px sur le site)
  rayon-petit:  6pt,              // photos, pastilles carrées (8 px)
  police-texte:  "Satoshi",
  police-titres: "Satoshi",
  graisse-titres: "bold",
  police-courante: "Atkinson Hyperlegible", // guide planchers : corps de texte (demande du 21/12/2026) ; "Victor Mono" dans le modèle SGM
  police-mono:   "Victor Mono",   // surtitre, en-tête, pied de page, commandes et calques
  police-signes: "DejaVu Sans",
)

// ---- Thème appliqué ------------------------------------------------------
#let theme = mcneel
// thème des manuels (manuel_mdl.typ : manuel AIC, guide Grasshopper, manuels RH6, mini-manuel) : panoply depuis le
// 12/10/2026 (demande OLT) ; mcneel pour revenir au style d'avant
#let theme-manuels = panoply
