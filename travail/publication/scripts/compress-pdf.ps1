# Si le PDF dépasse le seuil, le compresse avec Ghostscript -> <nom>_c.pdf
# et supprime l'original (il est conservé si la compression ne le réduit pas).
param(
    [Parameter(Mandatory)][string]$Pdf,
    [double]$SeuilMo = 2,
    [ValidateSet('screen', 'ebook', 'printer', 'prepress')]
    [string]$Preset = 'ebook'   # screen 72 dpi, ebook 150 dpi, printer 300 dpi
)
$ErrorActionPreference = 'Stop'
$in = Get-Item -LiteralPath $Pdf
$tailleMo = $in.Length / 1MB
$out = Join-Path $in.DirectoryName ($in.BaseName + '_c.pdf')
Remove-Item -LiteralPath $out -ErrorAction Ignore   # pas de version _c périmée
if ($tailleMo -le $SeuilMo) {
    "PDF : {0:N2} Mo <= {1} Mo, pas de compression." -f $tailleMo, $SeuilMo
    return
}
# Arguments en tableau : PowerShell couperait sinon « -sOutputFile=x.pdf » au niveau du point
$gsArgs = @('-sDEVICE=pdfwrite', '-dCompatibilityLevel=1.7', "-dPDFSETTINGS=/$Preset",
            '-dNOPAUSE', '-dQUIET', '-dBATCH', "-sOutputFile=$out", $in.FullName)
& gswin64c @gsArgs
if ($LASTEXITCODE) { throw 'Ghostscript a échoué' }
$outMo = (Get-Item -LiteralPath $out).Length / 1MB
if ($outMo -ge $tailleMo) {
    Remove-Item -LiteralPath $out
    "PDF : {0:N2} Mo, la compression ne le réduit pas ; original conservé." -f $tailleMo
} else {
    Remove-Item -LiteralPath $in.FullName   # seule la version compressée est conservée
    "PDF : {0:N2} Mo > {1} Mo -> {2} ({3:N2} Mo, preset /{4}) ; original supprimé" -f $tailleMo, $SeuilMo, (Split-Path $out -Leaf), $outMo, $Preset
}
