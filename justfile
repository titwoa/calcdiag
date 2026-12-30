set windows-shell := ["pwsh", "-NoLogo", "-NoProfile", "-Command"]

# CalcDiag : site de calcul, deux guides et une note en PDF, classeurs Excel. Mode d'emploi : livrables/HOWTO.pdf (just howto).
# Les noms des PDF des guides 1 et 2 servent aux liens entre eux : ne pas les changer sans changer GUIDES dans travail/guide_calcul_plancher/content/communs.typ
guide1   := "travail/guide_calcul_plancher/Guide_1_terrain.typ"
guide2   := "travail/guide_calcul_plancher/Guide_2_reference.typ"
pdf1     := "livrables/guide-planchers-1-terrain.pdf"
pdf2     := "livrables/guide-planchers-2-reference.pdf"
pdf3     := "livrables/note-theme-diagnostic.pdf"
images   := "travail/guide_calcul_plancher/images"
racine   := "travail"                         # --root de Typst (les guides importent travail/assets)
polices  := "travail/assets/fonts"
seuil_mo := "2.5"                             # au-delà, le PDF est compressé avec Ghostscript
preset   := "ebook"                           # screen | ebook | printer | prepress
proteger := "oui"                             # « non » : PDF sans protection (relecture, copier-coller)
python   := justfile_directory() / ".venv/Scripts/python.exe"
scripts  := justfile_directory() / "travail/publication/scripts"
rhino    := "C:/Program Files/Rhino 9/System/Rhino.exe"
soffice  := "C:/Program Files/LibreOffice/program/soffice.exe"
# Dossiers d'ImageMagick et de Ghostscript, que leurs installeurs n'ajoutent pas toujours au PATH ; les scripts de publication les appellent par leur nom court
export PATH := env("PATH") + ";C:/Program Files/ImageMagick-7.1.1-Q16-HDRI;C:/Program Files/gs/gs10.08.1/bin"
export PYTHONUTF8 := "1"
export ASTRO_TELEMETRY_DISABLED := "1"

# Sans argument : affiche la liste des recettes
[private]
default:
    @just --list --unsorted

# Ce qui manque sur cet ordinateur : programmes, polices, bibliothèques, et à quoi chacun sert
[group("1. Chaque jour")]
outils:
    @if (Test-Path '{{python}}') { & '{{python}}' travail/outils/outils.py } else { py -3.13 travail/outils/outils.py }

# Aperçu du site pendant la rédaction, mis à jour à chaque enregistrement (Ctrl+C pour arrêter)
[group("1. Chaque jour")]
web-dev: controle-web guides-site
    npm --prefix web run dev

# Tous les PDF, puis leur état : présent, à jour, nombre de pages (environ 5 min)
[group("1. Chaque jour")]
pdf: publier note-diagnostic dossier relecture web-notes howto etat-pdf

# Tous les contrôles rapides : second programme, cas de référence, accord du site et des guides (environ 2 min)
[group("1. Chaque jour")]
controle: controle-web correspondance
    npm --prefix web run controle

# Le site complet et sa version hors ligne, livrables/calcdiag.html, après contrôle
[group("1. Chaque jour")]
web: controle-web guides-site
    if (-not (Test-Path web/node_modules)) { npm --prefix web ci }
    npm --prefix web run build; if ($LASTEXITCODE) { exit 1 }
    $env:SEUL = '1'; npm --prefix web run build; if ($LASTEXITCODE) { exit 1 }
    if ((Get-ChildItem web/dist-seul -Recurse -File).Count -ne 1) { 'La version hors ligne ne tient pas dans un seul fichier : voir web/dist-seul'; exit 1 }
    Copy-Item web/dist-seul/index.html livrables/calcdiag.html; New-Item -ItemType Directory -Force livrables/classeurs | Out-Null; Copy-Item web/public/classeurs/*.xlsx livrables/classeurs/; 'livrables/calcdiag.html : {0:N0} ko' -f ((Get-Item livrables/calcdiag.html).Length / 1000)

# TOUT refaire, dans l'ordre : calculs, dessins, contrôles, site, PDF. Une étape dont le programme manque est sautée, et le dit
[group("1. Chaque jour")]
all: installer calculs releves maquette croquis valider comparer classeur web pdf

# État de chaque PDF, sans rien refaire
[group("2. PDF")]
etat-pdf:
    @& '{{python}}' travail/outils/etat_pdf.py

# Guides 1 et 2 : images, renvois, Typst, compression, liens entre les deux, protection ; puis leur copie dans le site
[group("2. PDF")]
publier: _images renvois (_un guide1 pdf1) (_un guide2 pdf2) && guides-site
    & '{{python}}' travail/outils/etat_pdf.py --fait guide1 guide2

# Note « Normes applicables au diagnostic structurel », et son mode d'emploi (ses dessins : travail/note_theme_diagnostic, just dessins)
[group("2. PDF")]
note-diagnostic:
    just --justfile travail/note_theme_diagnostic/justfile --working-directory travail/note_theme_diagnostic calculs rapport howto
    Copy-Item travail/note_theme_diagnostic/note_theme_diagnostic.pdf livrables/note-theme-diagnostic.pdf; Copy-Item travail/note_theme_diagnostic/note_theme_diagnostic.pdf web/public/guides/note-theme-diagnostic.pdf; Copy-Item travail/note_theme_diagnostic/HOWTO.pdf livrables/HOWTO_note-diagnostic.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_diagnostic howto_diagnostic

# Un bâtiment, du relevé à la note : releves/Releves_<nom>.xlsx -> livrables/dossiers/<nom>/ (classeur rempli et note de 2 pages)
[group("2. PDF")]
dossier nom="Combe":
    if (-not (Test-Path '{{soffice}}')) { 'Dossier : sauté, LibreOffice est absent.'; exit 0 }; & '{{python}}' travail/outils/dossier.py {{nom}}; if ($LASTEXITCODE) { exit 1 }; typst compile --root {{racine}} --font-path {{polices}} --input dossier={{nom}} travail/note/Note.typ 'livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'; if ($LASTEXITCODE) { exit 1 }; if ('{{nom}}' -eq 'Combe') { typst compile --root {{racine}} --font-path {{polices}} --ppi 110 travail/note/Note.typ 'travail/guide_calcul_plancher/images/note/note_{p}.png'; & '{{python}}' travail/outils/etat_pdf.py --fait note }; 'Note : livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'

# Dossiers à remettre à un ingénieur relecteur, un par page du site -> livrables/relecture/ (ex. : just relecture plancherbois feu)
[group("2. PDF")]
relecture *pages:
    & '{{python}}' travail/outils/relecture.py {{pages}}; if ($LASTEXITCODE) { exit 1 }; if (-not '{{pages}}') { & '{{python}}' travail/outils/etat_pdf.py --fait relecture }

# Notes de calcul du site, sur l'exemple de chaque page -> livrables/exemples-notes, et l'exemple montré sur l'accueil (après web ; relancer web ensuite)
[group("2. PDF")]
web-notes:
    if (-not (Test-Path web/dist)) { 'Notes d''exemple : sautées, lancer d''abord « just web ».'; exit 0 }; $d = Join-Path ([IO.Path]::GetTempPath()) 'essai-calcdiag'; node travail/outils/essai_site.mjs $d; if ($LASTEXITCODE) { exit 1 }; New-Item -ItemType Directory -Force livrables/exemples-notes | Out-Null; Copy-Item "$d/calcdiag_exemple-*.pdf" livrables/exemples-notes/; Copy-Item "$d/calcdiag_exemple-solive.pdf" web/public/exemples/; $n = [int](& '{{python}}' -c 'import pymupdf, sys; print(len(pymupdf.open(sys.argv[1])) - 1)' "$d/calcdiag_exemple-solive.pdf"); foreach ($x in @(1, 0), @(2, $n)) { magick -density 100 "$d/calcdiag_exemple-solive.pdf[$($x[1])]" -background white -alpha remove -resize 800x -quality 82 "web/src/images/note-$($x[0]).webp" }; & '{{python}}' travail/outils/etat_pdf.py --fait notes

# Mode d'emploi du projet -> livrables/HOWTO.pdf
[group("2. PDF")]
howto:
    typst compile --root {{racine}} --font-path {{polices}} travail/HOWTO.typ livrables/HOWTO.pdf; if ($LASTEXITCODE) { exit 1 }; & '{{python}}' travail/outils/etat_pdf.py --fait howto

# Guides 1 et 2 sans compression ni protection, pour relire vite
[group("2. PDF")]
compiler: _images-absentes renvois
    typst compile --root {{racine}} --font-path {{polices}} {{guide1}} {{pdf1}}
    typst compile --root {{racine}} --font-path {{polices}} {{guide2}} {{pdf2}}

# Compile un guide en continu pendant la rédaction ; ex. : just surveiller 2
[group("2. PDF")]
surveiller n="1":
    typst watch --root {{racine}} --font-path {{polices}} {{ if n == "1" { guide1 } else { guide2 } }} {{ if n == "1" { pdf1 } else { pdf2 } }}

# Image d'une page ; ex. : just apercu 12 2 pour la page 12 du guide 2 -> livrables/apercu-2-12.png
[group("2. PDF")]
apercu page="1" n="1":
    magick -density 100 "{{ if n == "1" { pdf1 } else { pdf2 } }}[$([int]{{page}} - 1)]" -background white -flatten livrables/apercu-{{n}}-{{page}}.png; "livrables/apercu-{{n}}-{{page}}.png"

# Ouvre le site construit dans le navigateur, avec les notes en PDF (Ctrl+C pour arrêter ; après web)
[group("3. Site")]
web-voir:
    npm --prefix web run preview -- --open

# Essai du site construit, dans Edge sans fenêtre : toutes les listes, les doutes, le relevé, les notes en PDF
[group("3. Site")]
web-essai:
    node travail/outils/essai_site.mjs

# Classeurs Excel du site : écrits, corrigés, puis contrôlés par un second calcul (LibreOffice, 45 s ; puis web)
[group("3. Site")]
classeurs-site:
    & '{{python}}' travail/outils/classeurs_site.py

# Copie les deux guides et la note dans le site ; ses renvois ouvrent les guides 1 et 2 à la bonne page
[group("3. Site")]
guides-site:
    if (-not (Test-Path {{pdf1}}) -or -not (Test-Path {{pdf2}}) -or -not (Test-Path {{pdf3}})) { Copy-Item web/public/guides/*.pdf livrables/ }
    New-Item -ItemType Directory -Force web/public/guides | Out-Null; Copy-Item {{pdf1}}, {{pdf2}}, {{pdf3}} web/public/guides/
    & '{{python}}' travail/outils/renvois_site.py; if ($LASTEXITCODE) { exit 1 }
    & '{{python}}' travail/outils/correspondance.py; if ($LASTEXITCODE) { exit 1 }

# Calculs des guides, dans l'ordre (travail/guide_calcul_plancher/donnees/*.json) ; quelques-uns seulement : just calculs mezzanine poteaux
[group("4. Calculs et dessins des guides")]
calculs *noms="profils fil_rouge mezzanine poteaux etats_ac portance bois investigations exercices atelier":
    foreach ($n in '{{noms}}' -split ' ') { "— $n"; & '{{python}}' "travail/outils/$n.py"; if ($LASTEXITCODE) { exit 1 } }

# Relevé de l'atelier d'exemple : contrôle les codes de releves/Releves_Combe.xlsx, l'exporte, redessine les plans codés
[group("4. Calculs et dessins des guides")]
releves:
    if (-not (Test-Path '{{soffice}}')) { 'Relevés : sautés, LibreOffice est absent.'; exit 0 }; foreach ($a in 'creer', 'exporter') { & '{{python}}' travail/outils/releves.py $a; if ($LASTEXITCODE) { exit 1 } }; & '{{python}}' travail/outils/croquis_atelier.py

# Croquis (DXF et SVG) et courbes des guides
[group("4. Calculs et dessins des guides")]
croquis:
    foreach ($n in 'croquis', 'croquis_investigations', 'croquis_atelier', 'courbes') { & '{{python}}' "travail/outils/$n.py"; if ($LASTEXITCODE) { exit 1 } }

# Maquette 3D de l'atelier (livrables/Atelier_Combe.3dm et .step) et ses vues ; Rhino s'ouvre une demi-minute puis se ferme
[group("4. Calculs et dessins des guides")]
maquette:
    if (-not (Test-Path '{{rhino}}')) { 'Maquette : sautée, Rhino 9 est absent ; les vues versionnées restent.'; exit 0 }; & '{{python}}' travail/outils/atelier.py; $env:PROJET = '{{justfile_directory()}}' -replace '\\', '/'; $j = 'travail/guide_calcul_plancher/images/vues3d/journal.txt'; if (Test-Path $j) { Clear-Content $j }; $p = Start-Process '{{rhino}}' -ArgumentList '/nosplash', '/notemplate', "/runscript=`"_-ScriptEditor _Run $env:PROJET/travail/outils/atelier_3d.py _Enter`"" -PassThru; if (-not $p.WaitForExit(180000)) { $p.Kill(); 'Rhino : délai dépassé'; exit 1 }; Get-Content $j; if ((Get-Content $j -Raw) -notmatch '^OK') { exit 1 }; foreach ($v in 'exterieur', 'interieur', 'ecorche') { magick "travail/guide_calcul_plancher/images/vues3d/$v.png" -background white -alpha remove -trim +repage -define png:color-type=2 "travail/guide_calcul_plancher/images/vues3d/$v.png" }

# Classeur Excel des guides, figures des logiciels et carte interactive des joints (après compiler : il lit les numéros des formules)
[group("4. Calculs et dessins des guides")]
classeur:
    if (-not (Test-Path '{{soffice}}')) { 'Classeur : sauté, LibreOffice est absent.'; exit 0 }; foreach ($n in 'classeur', 'figures_logiciels', 'explorateur') { & '{{python}}' "travail/outils/$n.py"; if ($LASTEXITCODE) { exit 1 } }

# Logo, pour fonds clairs et noirs, et sa copie dans le bandeau du site
[group("4. Calculs et dessins des guides")]
logo:
    & '{{python}}' travail/outils/logo.py
    foreach ($n in 'logo_calcdiag', 'logo_calcdiag_blanc') { magick -background none -density 400 "travail/assets/logo/$n.svg" -resize 2000x "travail/assets/logo/$n.png" }
    Copy-Item travail/assets/logo/logo_calcdiag.svg web/src/images/logo.svg

# Profilés du site, relus dans le catalogue ArcelorMittal ; seulement si le catalogue change
[group("4. Calculs et dessins des guides")]
profils-site:
    & '{{python}}' travail/outils/profils_web.py; if ($LASTEXITCODE) { exit 1 }; & '{{python}}' travail/outils/profils_u.py

# Les calculs du site contre un second programme, en Python, et la présence de chaque texte
[group("5. Contrôles")]
controle-web:
    & '{{python}}' travail/outils/controle_web.py

# Le site et les guides disent-ils la même chose ? Table : travail/guide_calcul_plancher/donnees/correspondance.yml
[group("5. Contrôles")]
correspondance:
    & '{{python}}' travail/outils/correspondance.py

# Après avoir relu les deux côtés : figer l'état, pour tout ou pour les règles et pages nommées (ex. : just correspondance-revue ec2-fleches)
[group("5. Contrôles")]
correspondance-revue *noms:
    & '{{python}}' travail/outils/correspondance.py --revue {{noms}}

# Dallage par éléments finis (Pynite) et cartes des charges admissibles (environ 1 min 30)
[group("5. Contrôles")]
valider:
    & '{{python}}' travail/outils/validation_pynite.py
    & '{{python}}' travail/outils/cartes_dallage.py

# Mêmes cas par le guide, un classeur, Pynite et CalculiX, livré avec FreeCAD (30 s)
[group("5. Contrôles")]
comparer:
    if (-not (Get-Command ccx -ErrorAction Ignore) -and -not (Get-ChildItem 'C:/Program Files/FreeCAD*/bin/ccx.exe', "$env:LOCALAPPDATA/Programs/FreeCAD*/bin/ccx.exe" -ErrorAction Ignore)) { 'Comparaison : sautée, FreeCAD (CalculiX) est absent.'; exit 0 }; foreach ($n in 'comparaison_logiciels', 'comparaison_planchers', 'complements') { & '{{python}}' "travail/outils/$n.py"; if ($LASTEXITCODE) { exit 1 } }

# Bibliothèques Python, dans .venv, si requirements.txt a changé ; bibliothèques du site
[group("6. Installation")]
installer:
    if (-not (Test-Path .venv)) { py -3.13 -m venv .venv }
    $s = '.venv/.installe-calcdiag'; if ((Test-Path $s) -and (Get-Item $s).LastWriteTime -ge (Get-Item requirements.txt).LastWriteTime) { 'Bibliothèques Python : à jour.' } else { & '{{python}}' -m pip install --upgrade pip -q; & '{{python}}' -m pip install -q -r requirements.txt; if ($LASTEXITCODE) { exit 1 }; New-Item $s -Force | Out-Null; 'Bibliothèques Python : installées.' }
    if (-not (Test-Path web/node_modules)) { npm --prefix web ci }

# Numéros et pages de chaque étiquette, pour les renvois d'un guide à l'autre (travail/guide_calcul_plancher/donnees/renvois.json)
[private]
renvois:
    & '{{python}}' travail/outils/renvois.py

# Photos compressées (originaux dans images/img-orig, suffixe _c), et image grise à la place de celles qui manquent
[private]
_images: && _images-absentes
    & '{{scripts}}/compress-images.ps1' -ImagesDir {{images}}

[private]
_images-absentes:
    & '{{python}}' travail/outils/images_absentes.py

# Un guide : Typst, compression au-delà de seuil_mo (le nom ne change pas : l'autre guide y renvoie), liens entre les deux PDF, métadonnées et protection
[private]
_un typ pdf:
    New-Item -ItemType Directory -Force livrables | Out-Null
    typst compile --root {{racine}} --font-path {{polices}} {{typ}} {{pdf}}
    & '{{scripts}}/compress-pdf.ps1' -Pdf {{pdf}} -SeuilMo {{seuil_mo}} -Preset {{preset}} 2>&1 | Select-String -NotMatch 'ColorConversion|DeviceIndependent|Managed'
    $c = '{{pdf}}' -replace '\.pdf$', '_c.pdf'; if (Test-Path $c) { Move-Item -Force $c '{{pdf}}' }
    & '{{python}}' travail/outils/liens.py {{pdf}}
    & '{{python}}' '{{scripts}}/pdf_meta.py' {{typ}} {{pdf}} --root {{racine}} --font-path {{polices}} {{ if proteger == "oui" { "" } else { "--sans-protection" } }}
