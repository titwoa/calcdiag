set windows-shell := ["pwsh", "-NoLogo", "-NoProfile", "-Command"]

# Guide de contre-calcul des planchers : recettes de calcul et de publication.
# Chaîne de publication commune à Documents\Travail (scripts dans ..\publication\scripts) :
#   a) images : ImageMagick, originaux rangés dans images/img-orig/, versions compressées <nom>_c.<ext>
#   b) compilation Typst
#   c) si le PDF dépasse seuil_mo : Ghostscript /preset -> <doc>_c.pdf, PDF d'origine supprimé
#   d) pikepdf : métadonnées du bloc <pdfmeta>, affichage livre (2 pages), signets, protection contre la copie

# Deux guides reliés : travail/guide/Guide_1_terrain.typ et Guide_2_reference.typ -> livrables/guide-planchers-*.pdf
# (ces noms servent aux liens entre les deux PDF : ne pas les changer sans changer GUIDES dans content/communs.typ)
guide1   := "travail/guide/Guide_1_terrain.typ"
guide2   := "travail/guide/Guide_2_reference.typ"
pdf1     := "livrables/guide-planchers-1-terrain.pdf"
pdf2     := "livrables/guide-planchers-2-reference.pdf"
images   := "travail/guide/images"
racine   := "travail"                         # --root de Typst (le guide importe travail/assets)
polices  := "travail/assets/fonts"
seuil_mo := "2.5"                             # au-delà, le PDF est compressé avec Ghostscript
preset   := "ebook"                           # screen | ebook | printer | prepress
proteger := "oui"                             # « non » : PDF sans protection (relecture, copier-coller)
# Bibliothèques Python : le venv commun de Documents\Travail s'il existe, sinon .venv dans le projet
commun   := if path_exists(justfile_directory() / "publication") == "true" { justfile_directory() } else { justfile_directory() / ".." }
venv     := if path_exists(commun / ".venv") == "true" { commun / ".venv" } else { justfile_directory() / ".venv" }
# Scripts communs : Travail/publication, ou Travail/regrain/publication ; ailleurs que sur le poste de l'auteur, leur copie dans travail/publication
scripts  := if path_exists(commun / "publication") == "true" { commun / "publication/scripts" } else if path_exists(commun / "regrain/publication") == "true" { commun / "regrain/publication/scripts" } else { copie }
copie    := justfile_directory() / "travail/publication/scripts"
rhino    := "C:/Program Files/Rhino 9/System/Rhino.exe"       # maquette 3D (recette « maquette »)
# Dossiers d'ImageMagick et de Ghostscript, que leurs installeurs n'ajoutent pas toujours au PATH ; les scripts de publication les appellent par leur nom court
export PATH := env("PATH") + ";C:/Program Files/ImageMagick-7.1.1-Q16-HDRI;C:/Program Files/gs/gs10.08.1/bin"
python   := venv / "Scripts" / "python.exe"

# Sans argument : affiche la liste des recettes
[private]
default:
    @just --list --unsorted

# Relance TOUT : bibliothèques si besoin -> calculs du fil rouge -> croquis -> publication du guide -> fiche d'analyse
all: installer profils calculs mezzanine poteaux etats-ac portance bois investigations exercices geometrie releves maquette croquis courbes valider comparer complements classeur figures-logiciels (dossier "Combe") publier explorateur web fiche

# Publie les deux guides : images -> renvois -> Typst -> compression si besoin -> liens entre PDF -> métadonnées, protection
publier: _copie-scripts compresser-images images-absentes renvois (_un guide1 pdf1) (_un guide2 pdf2) && guides-site

# Copie les deux guides publiés dans le site (web/public/guides) : ses renvois les ouvrent à la bonne page
guides-site:
    if (-not (Test-Path {{pdf1}}) -or -not (Test-Path {{pdf2}})) { Copy-Item web/public/guides/*.pdf livrables/ }
    New-Item -ItemType Directory -Force web/public/guides | Out-Null; Copy-Item {{pdf1}}, {{pdf2}} web/public/guides/
    & '{{python}}' travail/outils/renvois_site.py; if ($LASTEXITCODE) { exit 1 }
    & '{{python}}' travail/outils/correspondance.py; if ($LASTEXITCODE) { exit 1 }

# Le site et les guides disent-ils la même chose ? Règles, constantes, exemples et limites (table : travail/guide/donnees/correspondance.yml)
correspondance:
    & '{{python}}' travail/outils/correspondance.py

# Dossiers à remettre à un ingénieur relecteur : Poutre, Plancher, Dallage → livrables/relecture/
relecture:
    & '{{python}}' travail/outils/relecture.py

# Après avoir relu les deux côtés : figer l'état, pour tout ou pour les règles et pages nommées (ex. : just correspondance-revue ec2-fleches)
correspondance-revue *noms:
    & '{{python}}' travail/outils/correspondance.py --revue {{noms}}

# Un bâtiment, du relevé à la note : releves/Releves_<nom>.xlsx -> livrables/dossiers/<nom>/ (classeur rempli et note de 2 pages)
dossier nom="Combe":
    & '{{python}}' travail/outils/dossier.py {{nom}}
    typst compile --root {{racine}} --font-path {{polices}} --input dossier={{nom}} travail/note/Note.typ 'livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'
    if ('{{nom}}' -eq 'Combe') { typst compile --root {{racine}} --font-path {{polices}} --ppi 110 travail/note/Note.typ 'travail/guide/images/note/note_{p}.png' }
    'Note : livrables/dossiers/{{nom}}/Note_{{nom}}.pdf'

# Numéros et pages de chaque étiquette, pour les renvois d'un guide à l'autre (donnees/renvois.json)
renvois:
    & '{{python}}' travail/outils/renvois.py

# Installe les bibliothèques Python du projet dans le venv commun, si requirements.txt a changé
installer:
    if (-not (Test-Path '{{venv}}')) { py -3.13 -m venv '{{venv}}' }
    $stamp = Join-Path '{{venv}}' ".installe-$(Split-Path '{{justfile_directory()}}' -Leaf)"; if ((Test-Path $stamp) -and (Get-Item $stamp).LastWriteTime -ge (Get-Item requirements.txt).LastWriteTime) { 'Bibliothèques : à jour.' } else { & '{{python}}' -m pip install --upgrade pip -q; & '{{python}}' -m pip install -q -r requirements.txt; if ($LASTEXITCODE) { exit 1 }; New-Item $stamp -Force | Out-Null; 'Bibliothèques : installées.' }

# Profilés HE lus dans le catalogue ArcelorMittal archivé (donnees/profils.json)
profils:
    & '{{python}}' travail/outils/profils.py

# Profilés du site (web/src/profils.json et profils-u.json), lus dans le catalogue ArcelorMittal ; seulement si le catalogue change
profils-site:
    & '{{python}}' travail/outils/profils_web.py; if ($LASTEXITCODE) { exit 1 }; & '{{python}}' travail/outils/profils_u.py

# Relance les calculs du fil rouge (travail/outils/fil_rouge.py -> travail/guide/donnees/fil_rouge.json)
calculs:
    & '{{python}}' travail/outils/fil_rouge.py

# Mezzanine en trois états : présent, projeté, renforcé (travail/guide/donnees/mezzanine.json ; après calculs)
mezzanine:
    & '{{python}}' travail/outils/mezzanine.py

# Descente de charges : poteaux et semelles de la mezzanine, exemple des panneaux solaires (poteaux.json ; après mezzanine)
poteaux:
    & '{{python}}' travail/outils/poteaux.py

# Poutrelles et dallage en trois états, murs et sol (etats_ac.json ; après calculs)
etats-ac:
    & '{{python}}' travail/outils/etats_ac.py

# Chariots, pieds inégaux, ancrage des barres, remblai mou (complements.json et deux figures ; après calculs, mezzanine et comparer)
complements:
    & '{{python}}' travail/outils/complements.py

# Poutre en bois de la partie « Planchers en bois » du guide 2 (bois.json)
bois:
    & '{{python}}' travail/outils/bois.py

# Portance du sol sous semelles, massifs, murs et dallage (portance.json ; après mezzanine, poteaux et etats-ac)
portance:
    & '{{python}}' travail/outils/portance.py

# Carottes, étalonnage, aciers et treillis, emplacements des machines (travail/guide/donnees/investigations.json ; après calculs)
investigations:
    & '{{python}}' travail/outils/investigations.py

# Contre-calcul du dallage par éléments finis, avec Pynite, et cartes des charges admissibles (environ 1 min 30 ; après calculs et geometrie)
valider:
    & '{{python}}' travail/outils/validation_pynite.py
    & '{{python}}' travail/outils/cartes_dallage.py

# Mêmes cas calculés par le guide, les formules du classeur Thonier 107, Pynite et CalculiX (30 s ; après calculs, mezzanine et etats-ac)
comparer:
    & '{{python}}' travail/outils/comparaison_logiciels.py
    & '{{python}}' travail/outils/comparaison_planchers.py

# Figures de la partie logiciels (après comparer et classeur)
figures-logiciels:
    & '{{python}}' travail/outils/figures_logiciels.py

# Recalcule les exercices et leurs corrigés (travail/guide/donnees/exercices.json)
exercices:
    & '{{python}}' travail/outils/exercices.py

# Écrit le classeur Excel (livrables/Verification_planchers.xlsx), le recalcule avec LibreOffice et le contrôle
# contre le programme du guide (à lancer après une compilation : il lit les numéros des formules du guide)
classeur:
    & '{{python}}' travail/outils/classeur.py

# Écrit l'explorateur interactif de la carte des joints (livrables/Carte_joints.html)
explorateur:
    & '{{python}}' travail/outils/explorateur.py

# Classeurs Excel proposés sur le site : écrits par travail/classeurs, corrigés, résultats enregistrés, contrôlées par un second calcul (LibreOffice, 45 s ; puis web)
classeurs-site:
    & '{{python}}' travail/outils/classeurs_site.py

# Essai du site construit, dans Edge sans fenêtre : toutes les listes, les doutes, le relevé, les notes en PDF
web-essai:
    node travail/outils/essai_site.mjs

# Site « CalcDiag » (web/, textes dans web/textes/*.md) : contrôle, puis site multipage dans web/dist et livrables/calcdiag.html, version hors ligne en un seul fichier (Node.js ; après calculs et renvois)
web: controle-web guides-site
    if (-not (Test-Path web/node_modules)) { npm --prefix web ci }
    $env:ASTRO_TELEMETRY_DISABLED = '1'; npm --prefix web run build; if ($LASTEXITCODE) { exit 1 }
    $env:ASTRO_TELEMETRY_DISABLED = '1'; $env:SEUL = '1'; npm --prefix web run build; if ($LASTEXITCODE) { exit 1 }
    if ((Get-ChildItem web/dist-seul -Recurse -File).Count -ne 1) { 'La version hors ligne ne tient pas dans un seul fichier : voir web/dist-seul'; exit 1 }
    Copy-Item web/dist-seul/index.html livrables/calcdiag.html; New-Item -ItemType Directory -Force livrables/classeurs | Out-Null; Copy-Item web/public/classeurs/*.xlsx livrables/classeurs/; 'livrables/calcdiag.html : {0:N0} ko' -f ((Get-Item livrables/calcdiag.html).Length / 1000)

# Notes de calcul en PDF (Typst) de chaque onglet, sur l'exemple affiché à l'ouverture : livrables/exemples-notes, et l'exemple montré sur l'accueil (après web ; relancer web ensuite)
web-notes:
    $d = Join-Path ([IO.Path]::GetTempPath()) 'essai-calcdiag'; node travail/outils/essai_site.mjs $d; if ($LASTEXITCODE) { exit 1 }; New-Item -ItemType Directory -Force livrables/exemples-notes | Out-Null; Copy-Item "$d/calcdiag_exemple-*.pdf" livrables/exemples-notes/; Copy-Item "$d/calcdiag_exemple-solive.pdf" web/public/exemples/; magick -density 100 "$d/calcdiag_exemple-solive.pdf[0]" -background white -alpha remove -resize 800x -quality 82 web/src/images/note-1.webp; $n = [int](& '{{python}}' -c 'import pymupdf, sys; print(len(pymupdf.open(sys.argv[1])) - 1)' "$d/calcdiag_exemple-solive.pdf"); magick -density 100 "$d/calcdiag_exemple-solive.pdf[$n]" -background white -alpha remove -resize 800x -quality 82 web/src/images/note-2.webp

# Ouvre le site complet dans le navigateur, avec les notes en PDF par Typst (Ctrl+C pour arrêter ; après web)
web-voir:
    $env:ASTRO_TELEMETRY_DISABLED = '1'; npm --prefix web run preview -- --open

# Aperçu du site pendant la rédaction, mis à jour à chaque enregistrement (serveur local, Ctrl+C pour arrêter)
web-dev: controle-web guides-site
    $env:ASTRO_TELEMETRY_DISABLED = '1'; npm --prefix web run dev

# Contrôle les moteurs du site contre les programmes du guide, et la présence de chaque texte
controle-web:
    & '{{python}}' travail/outils/controle_web.py

# Géométrie de l'atelier, commune aux plans et à la maquette (travail/guide/donnees/atelier.json ; après calculs)
geometrie:
    & '{{python}}' travail/outils/atelier.py

# Crée releves/Releves_Combe.xlsx s'il n'existe pas (un classeur existant n'est jamais remplacé)
creer-releves:
    & '{{python}}' travail/outils/releves.py creer

# Après une saisie dans releves/Releves_Combe.xlsx : contrôle les codes, exporte en CSV et redessine les plans codés
releves:
    & '{{python}}' travail/outils/releves.py exporter
    & '{{python}}' travail/outils/croquis_atelier.py

# Reconstruit la maquette 3D (livrables/Atelier_Combe.3dm et .step) et ses vues ; Rhino s'ouvre une demi-minute puis se ferme
maquette: geometrie
    $env:PROJET = '{{justfile_directory()}}' -replace '\\', '/'; $j = 'travail/guide/images/vues3d/journal.txt'; New-Item -ItemType Directory -Force livrables | Out-Null; if (Test-Path $j) { Clear-Content $j }; $p = Start-Process '{{rhino}}' -ArgumentList '/nosplash', '/notemplate', "/runscript=`"_-ScriptEditor _Run $env:PROJET/travail/outils/atelier_3d.py _Enter`"" -PassThru; if (-not $p.WaitForExit(180000)) { $p.Kill(); 'Rhino : délai dépassé'; exit 1 }; Get-Content $j; if ((Get-Content $j -Raw) -notmatch '^OK') { exit 1 }
    foreach ($v in 'exterieur', 'interieur', 'ecorche') { magick "travail/guide/images/vues3d/$v.png" -background white -alpha remove -trim +repage -define png:color-type=2 "travail/guide/images/vues3d/$v.png" }

# Redessine les croquis ezdxf (DXF + SVG dans travail/guide/images/croquis)
croquis:
    & '{{python}}' travail/outils/croquis.py
    & '{{python}}' travail/outils/croquis_investigations.py
    & '{{python}}' travail/outils/croquis_atelier.py

# Redessine le logo, pour fonds clairs et noirs (SVG et PNG transparents dans travail/assets/logo), et le copie dans le bandeau du site
logo:
    & '{{python}}' travail/outils/logo.py
    foreach ($n in 'logo_calcdiag', 'logo_calcdiag_blanc') { magick -background none -density 400 "travail/assets/logo/$n.svg" -resize 2000x "travail/assets/logo/$n.png" }
    Copy-Item travail/assets/logo/logo_calcdiag.svg web/src/images/logo.svg

# Retrace les courbes de sensibilité matplotlib (SVG dans travail/guide/images/courbes)
courbes:
    & '{{python}}' travail/outils/courbes.py

# a) Compresse les photos et images (originaux -> images/img-orig, suffixe _c)
compresser-images:
    & '{{scripts}}/compress-images.ps1' -ImagesDir {{images}}

# Photos et captures de tiers absentes du dépôt public : une image grise de même taille à leur place
images-absentes:
    & '{{python}}' travail/outils/images_absentes.py

# Garde à jour la copie des trois scripts de publication versionnée avec le projet
[private]
_copie-scripts:
    if ('{{scripts}}' -ne '{{copie}}') { foreach ($f in 'compress-images.ps1', 'compress-pdf.ps1', 'pdf_meta.py') { Copy-Item "{{scripts}}/$f" '{{copie}}/' } }

# b) à d) pour un guide : Typst, compression au-delà de seuil_mo (le nom ne change pas : l'autre guide y renvoie),
# liens entre les deux PDF, puis métadonnées, mode livre et protection
[private]
_un typ pdf:
    New-Item -ItemType Directory -Force livrables | Out-Null
    typst compile --root {{racine}} --font-path {{polices}} {{typ}} {{pdf}}
    & '{{scripts}}/compress-pdf.ps1' -Pdf {{pdf}} -SeuilMo {{seuil_mo}} -Preset {{preset}} 2>&1 | Select-String -NotMatch 'ColorConversion|DeviceIndependent|Managed'
    $c = '{{pdf}}' -replace '\.pdf$', '_c.pdf'; if (Test-Path $c) { Move-Item -Force $c '{{pdf}}' }
    & '{{python}}' travail/outils/liens.py {{pdf}}
    & '{{python}}' '{{scripts}}/pdf_meta.py' {{typ}} {{pdf}} --root {{racine}} --font-path {{polices}} {{ if proteger == "oui" { "" } else { "--sans-protection" } }}

# Compile les deux guides sans compression ni protection, pour relire vite
compiler: images-absentes renvois
    typst compile --root {{racine}} --font-path {{polices}} {{guide1}} {{pdf1}}
    typst compile --root {{racine}} --font-path {{polices}} {{guide2}} {{pdf2}}

# Compile en continu pendant la rédaction (sans compression ni protection) ; ex. : just surveiller 2
surveiller n="1":
    typst watch --root {{racine}} --font-path {{polices}} {{ if n == "1" { guide1 } else { guide2 } }} {{ if n == "1" { pdf1 } else { pdf2 } }}

# Image PNG d'une page pour relecture (ex. : just apercu 12 2 pour la page 12 du guide 2) -> livrables/apercu-<n>-<page>.png
apercu page="1" n="1":
    magick -density 100 "{{ if n == "1" { pdf1 } else { pdf2 } }}[$([int]{{page}} - 1)]" -background white -flatten livrables/apercu-{{n}}-{{page}}.png; "livrables/apercu-{{n}}-{{page}}.png"

# Fiche d'analyse : livrables, textes, images, format, encre, logiciels -> travail/fiche-analyse.html (réglages : travail/suivi.yml)
# Un seul document : just fiche travail/note/Note.typ livrables/dossiers/Combe/Note_Combe.pdf -> travail/note/Note_analyse.html
fiche typ="" pdf="":
    if (-not (Test-Path '{{scripts}}/fiche.py')) { 'Fiche d''analyse : non refaite, fiche.py ne se trouve que dans le dossier de publication commun.'; exit 0 }; & '{{python}}' -X utf8 '{{scripts}}/fiche.py' '{{typ}}' '{{pdf}}' --ouvrir; if ($LASTEXITCODE) { exit 1 }

# Contrôle des adresses web citées dans les textes (interroge les sites), puis fiche d'analyse
liens: && fiche
    if (-not (Test-Path '{{scripts}}/liens-web.py')) { 'liens-web.py ne se trouve que dans le dossier de publication commun, absent ici.'; exit 1 }; & '{{python}}' -X utf8 '{{scripts}}/liens-web.py'; if ($LASTEXITCODE) { exit 1 }

# Copie autonome du projet, à emporter sur un autre ordinateur (ex. : just exporter E:/) ; mode d'emploi dans INSTALLER.md
exporter destination="../a-emporter":
    if (-not (Test-Path '{{scripts}}/exporter-projet.ps1')) { 'exporter-projet.ps1 ne se trouve que dans le dossier de publication commun, absent ici.'; exit 1 }; & '{{scripts}}/exporter-projet.ps1' -Projet '{{justfile_directory()}}' -Destination '{{destination}}' -Historique '*guide-planchers*'
