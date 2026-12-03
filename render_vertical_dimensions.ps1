# Draw vertical dimensions from the current SCAD parameters alongside the XZ section.
param([string]$OutputPath = "$PSScriptRoot\smoker_pipe_cap_vertical_dimensions.png")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$scad = Get-Content -Raw (Join-Path $PSScriptRoot 'smoker_pipe_cap.scad')
function Parameter([string]$name) {
    $match = [regex]::Match($scad, '(?m)^\s*' + [regex]::Escape($name) + '\s*=\s*([0-9.]+)\s*;')
    if (-not $match.Success) { throw "Missing numeric parameter: $name" }
    return [double]::Parse($match.Groups[1].Value, [System.Globalization.CultureInfo]::InvariantCulture)
}
$floor = Parameter 'cap_floor_thickness'
$flange = Parameter 'flange_thickness'
$skirt = Parameter 'skirt_length'
$lower = Parameter 'seal_upper_z'
$upper = Parameter 'seal_lower_z'
$sealHeight = Parameter 'seal_beam_height'
$pocketHeight = $sealHeight + 2 * (Parameter 'pocket_axial_clearance')
$source = [System.Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'smoker_pipe_cap_vertical_section.png'))
$bitmap = [System.Drawing.Bitmap]::new(1600, 1780)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.Clear([System.Drawing.Color]::White)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.DrawImage($source, 0, 0, 1600, 1050)
$title = [System.Drawing.Font]::new('Arial', 21, [System.Drawing.FontStyle]::Bold)
$font = [System.Drawing.Font]::new('Arial', 15)
$small = [System.Drawing.Font]::new('Arial', 12)
$ink = [System.Drawing.Brushes]::Black
$blue = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(45,105,150), 2)
$thin = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(150,160,170), 1)
$edge = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(75,84,95), 2)
$body = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(190,198,208))
$g.DrawString('VERTICAL DIMENSIONS - WALL DETAIL', $title, $ink, 70, 1055)
$g.DrawString('Schematic detail | all Z values measured from the flange bottom | mm', $font, $ink, 70, 1095)
$zeroY = 1660.0
$scale = 13.0
function Y([double]$z) { return [single]($script:zeroY - $z * $script:scale) }
# Detail is not a horizontal dimension reference: only Z is to scale.
$g.FillRectangle($body, 350, (Y ($flange + $skirt)), 150, [single]($skirt * $scale))
$g.DrawRectangle($edge, 350, (Y ($flange + $skirt)), 150, [single]($skirt * $scale))
$g.FillRectangle($body, 250, (Y $flange), 350, [single]($flange * $scale))
$g.DrawRectangle($edge, 250, (Y $flange), 350, [single]($flange * $scale))
foreach ($z in @($lower, $upper)) {
    $g.FillRectangle([System.Drawing.Brushes]::Black, 468, (Y ($z + $sealHeight / 2)), 32, [single]($sealHeight * $scale))
    $g.DrawEllipse($edge, 487, (Y ($z + $sealHeight / 2)), 22, [single]($sealHeight * $scale))
}
function Dim([single]$x, [double]$z0, [double]$z1, [string]$label, [single]$labelX) {
    $y0 = Y $z0; $y1 = Y $z1
    $g.DrawLine($blue, $x, $y0, $x, $y1)
    $g.DrawLine($blue, $x-5, $y0-8, $x, $y0)
    $g.DrawLine($blue, $x+5, $y0-8, $x, $y0)
    $g.DrawLine($blue, $x-5, $y1+8, $x, $y1)
    $g.DrawLine($blue, $x+5, $y1+8, $x, $y1)
    $g.DrawLine($thin, 510, $y0, $x+7, $y0)
    $g.DrawLine($thin, 510, $y1, $x+7, $y1)
    $g.DrawString($label, $font, $ink, $labelX, [single](($y0+$y1)/2-12))
}
Dim 700 0 ($flange + $skirt) ('{0:0.#} mm total' -f ($flange+$skirt)) 715
Dim 900 $flange ($flange + $skirt) ('{0:0.#} mm skirt' -f $skirt) 915
Dim 1100 0 $lower ('{0:0.#} mm to lower seal center' -f $lower) 1115
Dim 1330 0 $upper ('{0:0.#} mm to upper seal center' -f $upper) 1345
$g.DrawString(('Bottom / flange: {0:0.#} / {1:0.#} mm' -f $floor, $flange), $font, $ink, 70, 1690)
$g.DrawString(('Each TPU insert height: {0:0.#} mm; pocket height: {1:0.#} mm' -f $sealHeight, $pocketHeight), $font, $ink, 70, 1720)
$g.DrawString(('Seal center spacing: {0:0.#} mm' -f ($upper-$lower)), $font, $ink, 70, 1750)
$source.Dispose()
$bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bitmap.Dispose()
Write-Output "Wrote $OutputPath"
