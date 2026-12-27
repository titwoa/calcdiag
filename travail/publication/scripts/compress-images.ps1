# Compresse les images d'un dossier avec ImageMagick.
#  - les originaux sont déplacés dans <ImagesDir>\img-orig\
#  - les versions compressées sont écrites dans <ImagesDir>\ avec le suffixe _c
#  - idempotent : une image n'est recompressée que si l'original est plus récent
param(
    [string]$ImagesDir = 'images',
    [int]$MaxPx = 2000,     # plus grand côté, en pixels (jamais agrandi)
    [int]$Quality = 80      # qualité JPEG / WebP
)
$ErrorActionPreference = 'Stop'
$exts = '.jpg', '.jpeg', '.png', '.webp'
$origDir = Join-Path $ImagesDir 'img-orig'
New-Item -ItemType Directory -Force $origDir | Out-Null

# 1. Ranger les nouveaux originaux
Get-ChildItem -LiteralPath $ImagesDir -File |
    Where-Object { $_.Extension.ToLower() -in $exts -and $_.BaseName -notlike '*_c' } |
    ForEach-Object { Move-Item -LiteralPath $_.FullName -Destination $origDir -Force }

# 2. Compresser
$avant = 0; $apres = 0; $faits = 0
foreach ($src in Get-ChildItem -LiteralPath $origDir -File | Where-Object { $_.Extension.ToLower() -in $exts }) {
    $dst = Join-Path $ImagesDir ($src.BaseName + '_c' + $src.Extension)
    if (-not (Test-Path -LiteralPath $dst) -or (Get-Item -LiteralPath $dst).LastWriteTime -lt $src.LastWriteTime) {
        $opts = @('-auto-orient', '-resize', "${MaxPx}x${MaxPx}>", '-strip')
        switch ($src.Extension.ToLower()) {
            { $_ -in '.jpg', '.jpeg' } { $opts += '-sampling-factor', '4:2:0', '-interlace', 'JPEG', '-quality', $Quality }
            '.webp' { $opts += '-quality', $Quality }
            '.png'  { $opts += '-define', 'png:compression-level=9' }
        }
        & magick $src.FullName @opts $dst
        if ($LASTEXITCODE) { throw "magick a échoué sur $($src.Name)" }
        $faits++
    }
    $avant += $src.Length; $apres += (Get-Item -LiteralPath $dst).Length
}
"Images : {0} compressée(s) ; originaux {1:N1} Mo -> compressées {2:N1} Mo" -f $faits, ($avant / 1MB), ($apres / 1MB)
