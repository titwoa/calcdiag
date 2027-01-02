set windows-shell := ["pwsh", "-NoLogo", "-NoProfile", "-Command"]

# CalcDiag : site de calcul, six guides et sept notes en PDF, classeurs Excel. Mode d'emploi : livrables/HOWTO.pdf (just howto).
# Guides : nom, fichier, couverture, version et parties sont dans travail/guides_calcul/donnees/guides.json. Clés : investigations, sol, beton, maconnerie, bois, metal
sources  := "travail/guides_calcul"
liste    := "travail/guides_calcul/donnees/guides.json"
notes    := "note_normes_diagnostic-structure.pdf,note_diagnostic_bati-ancien.pdf,note_pronostic_ouvrages-existants.pdf,note_diagnostic_ponts.pdf,note_methodes_irp-iqoa-plus.pdf,note_theorie_maconnerie.pdf,note_calcul-structure_python.pdf"
images   := "travail/guides_calcul/images"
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
pdf: publier note-diagnostic note-ancien note-pronostic note-ponts note-methodes note-maconnerie note-python dossier relecture web-notes howto etat-pdf

# Tous les contrôles rapides : second programme, cas de référence, accord du site et des guides (environ 2 min)
[group("1. Chaque jour")]
controle: controle-web correspondance
    npm --prefix web run controle

# Le site complet et sa version hors ligne, livrables/calcdiag.html, après contrôle
[group("1. Chaque jour")]
web: controle-web guides-site captures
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

# Les six guides : images, chapitres tirés du site, renvois, Typst, compression, liens entre eux, protection ; puis leur copie dans le site
[group("2. PDF")]
publier: _images renvois && guides-site
    $n = (Get-Content {{liste}} -Raw | ConvertFrom-Json).guides.PSObject.Properties.Value.fichier; New-Item -ItemType Directory -Force livrables | Out-Null; $e = @($n | ForEach-Object -ThrottleLimit 3 -Parallel { just --quiet _un $_ | Out-Host; if ($LASTEXITCODE) { $_ } }); if ($e) { "Guides en échec : $e"; exit 1 }; exit 0
    & '{{python}}' travail/outils/etat_pdf.py --fait guides

# Note « Normes applicables au diagnostic structurel », et son mode d'emploi (ses dessins : travail/note_normes_diagnostic-structure, just dessins)
[group("2. PDF")]
note-diagnostic:
    just --justfile travail/note_normes_diagnostic-structure/justfile --working-directory travail/note_normes_diagnostic-structure calculs rapport howto
    Copy-Item travail/note_normes_diagnostic-structure/note_normes_diagnostic-structure.pdf livrables/note_normes_diagnostic-structure.pdf; Copy-Item travail/note_normes_diagnostic-structure/note_normes_diagnostic-structure.pdf web/public/guides/note_normes_diagnostic-structure.pdf; Copy-Item travail/note_normes_diagnostic-structure/HOWTO.pdf livrables/HOWTO_note-diagnostic.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_diagnostic howto_diagnostic

# Note « Diagnostic des bâtiments anciens », et son mode d'emploi
[group("2. PDF")]
note-ancien:
    just --justfile travail/note_diagnostic_bati-ancien/justfile --working-directory travail/note_diagnostic_bati-ancien rapport howto
    Copy-Item travail/note_diagnostic_bati-ancien/note_diagnostic_bati-ancien.pdf livrables/; Copy-Item travail/note_diagnostic_bati-ancien/note_diagnostic_bati-ancien.pdf web/public/guides/; Copy-Item travail/note_diagnostic_bati-ancien/HOWTO.pdf livrables/HOWTO_note-ancien.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_ancien howto_ancien

# Note « Calculer un pronostic », et son mode d'emploi
[group("2. PDF")]
note-pronostic:
    just --justfile travail/note_pronostic_ouvrages-existants/justfile --working-directory travail/note_pronostic_ouvrages-existants calculs rapport howto
    Copy-Item travail/note_pronostic_ouvrages-existants/note_pronostic_ouvrages-existants.pdf livrables/; Copy-Item travail/note_pronostic_ouvrages-existants/note_pronostic_ouvrages-existants.pdf web/public/guides/; Copy-Item travail/note_pronostic_ouvrages-existants/HOWTO.pdf livrables/HOWTO_note-pronostic.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_pronostic howto_pronostic

# Note « Diagnostic des ponts », et son mode d'emploi
[group("2. PDF")]
note-ponts:
    just --justfile travail/note_diagnostic_ponts/justfile --working-directory travail/note_diagnostic_ponts illustrations rapport howto
    Copy-Item travail/note_diagnostic_ponts/note_diagnostic_ponts.pdf livrables/; Copy-Item travail/note_diagnostic_ponts/note_diagnostic_ponts.pdf web/public/guides/; Copy-Item travail/note_diagnostic_ponts/HOWTO.pdf livrables/HOWTO_note-ponts.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_ponts howto_ponts

# Note « Deux méthodes en projet : IRP et IQOA+ », et son mode d'emploi
[group("2. PDF")]
note-methodes:
    just --justfile travail/note_methodes_irp-iqoa-plus/justfile --working-directory travail/note_methodes_irp-iqoa-plus rapport howto
    Copy-Item travail/note_methodes_irp-iqoa-plus/note_methodes_irp-iqoa-plus.pdf livrables/; Copy-Item travail/note_methodes_irp-iqoa-plus/note_methodes_irp-iqoa-plus.pdf web/public/guides/; Copy-Item travail/note_methodes_irp-iqoa-plus/HOWTO.pdf livrables/HOWTO_note-methodes.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_methodes howto_methodes

# Note « Théorie de la maçonnerie », et son mode d'emploi ; la copie allégée est publiée
[group("2. PDF")]
note-maconnerie:
    just --justfile travail/note_theorie_maconnerie/justfile --working-directory travail/note_theorie_maconnerie all
    foreach ($d in 'livrables', 'web/public/guides') { Copy-Item travail/note_theorie_maconnerie/note_theorie_maconnerie_c.pdf "$d/note_theorie_maconnerie.pdf" }; Copy-Item travail/note_theorie_maconnerie/HOWTO.pdf livrables/HOWTO_note-maconnerie.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_maconnerie howto_maconnerie

# Note « Calculer une structure avec Python », et son mode d'emploi
[group("2. PDF")]
note-python:
    just --justfile travail/note_calcul-structure_python/justfile --working-directory travail/note_calcul-structure_python all
    Copy-Item travail/note_calcul-structure_python/note_calcul-structure_python.pdf livrables/; Copy-Item travail/note_calcul-structure_python/note_calcul-structure_python.pdf web/public/guides/; Copy-Item travail/note_calcul-structure_python/HOWTO.pdf livrables/HOWTO_note-python.pdf
    & '{{python}}' travail/outils/etat_pdf.py --fait note_python howto_python

# Un bâtiment, du relevé à la note : releves/Releves_<nom>.xlsx -> livrables/dossiers/<nom>/ (classeur rempli et note de 2 pages)
[group("2. PDF")]
dossier nom="Combe":
    if (-not (Test-Path '{{soffice}}')) { 'Dossier : sauté, LibreOffice est absent.'; exit 0 }; & '{{python}}' travail/outils/dossier.py {{nom}}; if ($LASTEXITCODE) { exit 1 }; typst compile --root {{racine}} --font-path {{polices}} --input dossier={{nom}} travail/note/Note.typ 'livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'; if ($LASTEXITCODE) { exit 1 }; if ('{{nom}}' -eq 'Combe') { typst compile --root {{racine}} --font-path {{polices}} --ppi 110 travail/note/Note.typ 'travail/guides_calcul/images/note/note_{p}.png'; & '{{python}}' travail/outils/etat_pdf.py --fait note }; 'Note : livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'

# Dossiers à remettre à un ingénieur relecteur, un par page du site -> livrables/relecture/ (ex. : just relecture plancherbois feu)
[group("2. PDF")]
relecture *pages:
    & '{{python}}' travail/outils/relecture.py {{pages}}; if ($LASTEXITCODE) { exit 1 }; if (-not '{{pages}}') { & '{{python}}' travail/outils/etat_pdf.py --fait relecture }

# Notes de calcul du site, sur l'exemple de chaque page -> livrables/exemples-notes, et l'exemple montré sur l'accueil (après web ; relancer web ensuite)
[group("2. PDF")]
web-notes:
    if (-not (Test-Path web/dist)) { 'Notes d''exemple : sautées, lancer d''abord « just web ».'; exit 0 }; $d = Join-Path ([IO.Path]::GetTempPath()) 'essai-calcdiag'; node travail/outils/essai_site.mjs $d; if ($LASTEXITCODE) { exit 1 }; New-Item -ItemType Directory -Force livrables/exemples-notes | Out-Null; Copy-Item "$d/calcdiag_exemple-*.pdf" livrables/exemples-notes/; Copy-Item "$d/calcdiag_exemple-solive.pdf" web/public/exemples/; $n = [int](& '{{python}}' -c 'import pymupdf, sys; print(len(pymupdf.open(sys.argv[1])) - 1)' "$d/calcdiag_exemple-solive.pdf"); foreach ($x in @(1, 0), @(2, $n)) { magick -density 100 "$d/calcdiag_exemple-solive.pdf[$($x[1])]" -background white -alpha remove -resize 800x -quality 82 "web/src/images/note-$($x[0]).webp" }; & '{{python}}' travail/outils/etat_pdf.py --fait notes

# Mode d'emploi du projet -> livrables/HOWTO.pdf, et présentation des dépôts -> livrables/ARCHITECTURE.pdf
[group("2. PDF")]
howto:
    typst compile --root {{racine}} --font-path {{polices}} travail/HOWTO.typ livrables/HOWTO.pdf; if ($LASTEXITCODE) { exit 1 }; typst compile --root {{racine}} --font-path {{polices}} travail/ARCHITECTURE.typ livrables/ARCHITECTURE.pdf; if ($LASTEXITCODE) { exit 1 }; & '{{python}}' travail/outils/etat_pdf.py --fait howto architecture

# Guides sans compression ni protection, pour relire vite ; tous, ou un seul : just compiler metal
[group("2. PDF")]
compiler guide="": _images-absentes renvois
    $g = (Get-Content {{liste}} -Raw | ConvertFrom-Json).guides; $c = if ('{{guide}}') { '{{guide}}' } else { $g.PSObject.Properties.Name }; foreach ($k in $c) { $n = $g.$k.fichier; if (-not $n) { "Guide inconnu : $k"; exit 1 }; typst compile --root {{racine}} --font-path {{polices}} "{{sources}}/$n.typ" "livrables/$n.pdf"; if ($LASTEXITCODE) { exit 1 }; "livrables/$n.pdf" }

# Compile un guide en continu pendant la rédaction ; ex. : just surveiller beton
[group("2. PDF")]
surveiller guide:
    $n = (Get-Content {{liste}} -Raw | ConvertFrom-Json).guides.'{{guide}}'.fichier; typst watch --root {{racine}} --font-path {{polices}} "{{sources}}/$n.typ" "livrables/$n.pdf"

# Image d'une page ; ex. : just apercu beton 12 -> livrables/apercu-beton-12.png
[group("2. PDF")]
apercu guide page="1":
    $n = (Get-Content {{liste}} -Raw | ConvertFrom-Json).guides.'{{guide}}'.fichier; magick -density 100 "livrables/$n.pdf[$([int]{{page}} - 1)]" -background white -flatten livrables/apercu-{{guide}}-{{page}}.png; "livrables/apercu-{{guide}}-{{page}}.png"

# Ouvre le site construit dans le navigateur, avec les notes en PDF (Ctrl+C pour arrêter ; après web)
[group("3. Site")]
web-voir:
    npm --prefix web run preview -- --open

# Essai du site construit, dans Edge sans fenêtre : toutes les listes, les doutes, le relevé, les notes en PDF
[group("3. Site")]
web-essai:
    node travail/outils/essai_site.mjs

# Classeurs Excel du site : écrits, corrigés, puis contrôlés par un second calcul (LibreOffice, 1 min 30 ; puis web)
[group("3. Site")]
classeurs-site:
    & '{{python}}' travail/outils/classeurs_site.py; if ($LASTEXITCODE) { exit 1 }; & '{{python}}' travail/outils/classeur_contre_calcul.py

# Images de la page Livrables, pour les PDF et les classeurs changés depuis (25 s si tous le sont)
[group("3. Site")]
captures:
    & '{{python}}' travail/outils/captures_livrables.py

# Copie les guides et la note dans le site ; ses renvois ouvrent les guides à la bonne page
[group("3. Site")]
guides-site:
    $l = @((Get-Content {{liste}} -Raw | ConvertFrom-Json).guides.PSObject.Properties.Value.fichier | ForEach-Object { "$_.pdf" }) + ('{{notes}}' -split ','); New-Item -ItemType Directory -Force web/public/guides | Out-Null; if ($l | Where-Object { -not (Test-Path "livrables/$_") }) { Copy-Item web/public/guides/*.pdf livrables/ }; foreach ($f in $l) { Copy-Item "livrables/$f" web/public/guides/ }
    & '{{python}}' travail/outils/renvois_site.py; if ($LASTEXITCODE) { exit 1 }
    & '{{python}}' travail/outils/correspondance.py; if ($LASTEXITCODE) { exit 1 }

# Calculs des guides, dans l'ordre (travail/guides_calcul/donnees/*.json) ; quelques-uns seulement : just calculs mezzanine poteaux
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
    if (-not (Test-Path '{{rhino}}')) { 'Maquette : sautée, Rhino 9 est absent ; les vues versionnées restent.'; exit 0 }; & '{{python}}' travail/outils/atelier.py; $env:PROJET = '{{justfile_directory()}}' -replace '\\', '/'; $j = 'travail/guides_calcul/images/vues3d/journal.txt'; if (Test-Path $j) { Clear-Content $j }; $p = Start-Process '{{rhino}}' -ArgumentList '/nosplash', '/notemplate', "/runscript=`"_-ScriptEditor _Run $env:PROJET/travail/outils/atelier_3d.py _Enter`"" -PassThru; if (-not $p.WaitForExit(180000)) { $p.Kill(); 'Rhino : délai dépassé'; exit 1 }; Get-Content $j; if ((Get-Content $j -Raw) -notmatch '^OK') { exit 1 }; foreach ($v in 'exterieur', 'interieur', 'ecorche') { magick "travail/guides_calcul/images/vues3d/$v.png" -background white -alpha remove -trim +repage -define png:color-type=2 "travail/guides_calcul/images/vues3d/$v.png" }

# Perspectives des ouvrages étudiés, une par page du site ; tout, ou « just ouvrages "mur arc" ». Rhino s'ouvre une minute puis se ferme
[group("4. Calculs et dessins des guides")]
ouvrages vues="":
    if (-not (Test-Path '{{rhino}}')) { 'Perspectives : sautées, Rhino 9 est absent ; les vues versionnées restent.'; exit 0 }; $env:PROJET = '{{justfile_directory()}}' -replace '\\', '/'; $env:VUES = '{{vues}}'; $b = 'travail/ouvrages_3d/brut'; $j = "$b/journal.txt"; if (Test-Path $j) { Clear-Content $j }; $p = Start-Process '{{rhino}}' -ArgumentList '/nosplash', '/notemplate', "/runscript=`"_-ScriptEditor _Run $env:PROJET/travail/outils/ouvrages_3d.py _Enter`"" -PassThru; if (-not $p.WaitForExit(180000)) { $p.Kill(); 'Rhino : délai dépassé'; exit 1 }; Get-Content $j; if ((Get-Content $j -Raw) -notmatch '^OK') { exit 1 }; foreach ($f in Get-ChildItem "$b/*.png") { magick $f.FullName -trim +repage -resize '1400x1000>' -colors 256 "travail/ouvrages_3d/$($f.Name)"; magick $f.FullName -trim +repage -resize '900x640>' -quality 82 "web/src/images/vue-$($f.BaseName).webp" }; Remove-Item -Recurse $b

# Croquis des notes théoriques : ouvrages à l'échelle dans Rhino, puis cotes, charges et diagrammes ; tout, ou « just croquis-theorie "arc poutre" ». Rhino s'ouvre une minute puis se ferme
[group("4. Calculs et dessins des guides")]
croquis-theorie vues="":
    if (Test-Path '{{rhino}}') { $env:PROJET = '{{justfile_directory()}}' -replace '\\', '/'; $env:VUES = '{{vues}}'; $j = 'travail/croquis_theorie/journal.txt'; if (Test-Path $j) { Clear-Content $j }; $p = Start-Process '{{rhino}}' -ArgumentList '/nosplash', '/notemplate', "/runscript=`"_-ScriptEditor _Run $env:PROJET/travail/outils/croquis_theorie.py _Enter`"" -PassThru; if (-not $p.WaitForExit(180000)) { $p.Kill(); 'Rhino : délai dépassé'; exit 1 }; $t = Get-Content $j; Remove-Item $j; $t; if (($t -join ' ') -notmatch '^OK') { exit 1 } } else { 'Rhino 9 est absent : les vues versionnées restent, seules les cotes sont refaites.' }
    & '{{python}}' travail/outils/cotes_theorie.py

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

# Le site et les guides disent-ils la même chose ? Table : travail/guides_calcul/donnees/correspondance.yml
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
    if (-not (Test-Path DE/README.md)) { 'Documents de référence (DE/) absents : dépôt privé, tout le reste fonctionne. Avec un accès : just documents.' }

# Documents de référence, dans le dépôt privé calcdiag-documents (il faut y être invité) ; ensuite git pull les suit
[group("6. Installation")]
documents:
    git submodule update --init DE; if ($LASTEXITCODE) { exit 1 }; git config submodule.recurse true; git config push.recurseSubmodules check; 'Documents de référence : ' + (Get-ChildItem DE -Recurse -File).Count + ' fichiers dans DE/.'

# Chapitres tirés du site (travail/guides_calcul/content/site/), puis numéros et pages de chaque étiquette, pour les renvois d'un guide à l'autre (donnees/renvois.json)
[private]
renvois:
    if (-not (Test-Path web/node_modules)) { npm --prefix web ci }; node travail/outils/chapitres_site.mjs
    & '{{python}}' travail/outils/renvois.py

# Photos compressées (originaux dans images/img-orig, suffixe _c), et image grise à la place de celles qui manquent
[private]
_images: && _images-absentes
    & '{{scripts}}/compress-images.ps1' -ImagesDir {{images}}

[private]
_images-absentes:
    & '{{python}}' travail/outils/images_absentes.py

# Un guide : Typst, compression au-delà de seuil_mo (le nom ne change pas : les autres guides y renvoient), liens entre les PDF, métadonnées et protection
[private]
_un nom:
    typst compile --root {{racine}} --font-path {{polices}} {{sources}}/{{nom}}.typ livrables/{{nom}}.pdf
    & '{{scripts}}/compress-pdf.ps1' -Pdf livrables/{{nom}}.pdf -SeuilMo {{seuil_mo}} -Preset {{preset}} 2>&1 | Select-String -NotMatch 'ColorConversion|DeviceIndependent|Managed'
    if (Test-Path livrables/{{nom}}_c.pdf) { Move-Item -Force livrables/{{nom}}_c.pdf livrables/{{nom}}.pdf }
    & '{{python}}' travail/outils/liens.py livrables/{{nom}}.pdf
    & '{{python}}' '{{scripts}}/pdf_meta.py' {{sources}}/{{nom}}.typ livrables/{{nom}}.pdf --root {{racine}} --font-path {{polices}} {{ if proteger == "oui" { "" } else { "--sans-protection" } }}
