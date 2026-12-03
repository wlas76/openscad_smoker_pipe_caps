# Add current model radii to the existing XZ section image.
param([string]$OutputPath = "$PSScriptRoot\smoker_pipe_cap_radii.png")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$scad = Get-Content -Raw (Join-Path $PSScriptRoot 'smoker_pipe_cap.scad')
function Parameter([string]$name) {
    $match = [regex]::Match($scad, '(?m)^\s*' + [regex]::Escape($name) + '\s*=\s*([0-9.]+)\s*;')
    if (-not $match.Success) { throw "Missing numeric parameter: $name" }
    return [double]::Parse($match.Groups[1].Value, [System.Globalization.CultureInfo]::InvariantCulture)
}
$pipe = Parameter 'pipe_inner_diameter'
$clearance = Parameter 'pipe_clearance_radial'
$wall = Parameter 'cap_wall'
$flange = $pipe + 12.0
$seal = $pipe + 2 * (Parameter 'seal_radial_interference')
$beamHeight = Parameter 'seal_beam_height'
$depth = Parameter 'seal_beam_depth'
$overlap = Parameter 'pocket_interlock_overlap'
$outer = $pipe / 2 - $clearance
$sagitta = $seal / 2 - $outer
$bead = (($beamHeight / 2) * ($beamHeight / 2) + $sagitta * $sagitta) / (2 * $sagitta)
$inner = $outer - $wall
$pocket = $outer - $depth
$insert = $pocket - $overlap

$source = [System.Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'smoker_pipe_cap_vertical_section.png'))
$bitmap = [System.Drawing.Bitmap]::new(1600, 1440)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.Clear([System.Drawing.Color]::White)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.DrawImage($source, 0, 0, 1600, 1050)
$title = [System.Drawing.Font]::new('Arial', 21, [System.Drawing.FontStyle]::Bold)
$font = [System.Drawing.Font]::new('Arial', 17)
$small = [System.Drawing.Font]::new('Arial', 14)
$brush = [System.Drawing.Brushes]::Black
$g.DrawString('RADII FROM THE CAP CENTER AXIS (mm)', $title, $brush, 70, 1070)
$items = @(
    ('Flange outer radius: R {0:F1}' -f ($flange / 2)),
    ('TPU seal outer radius: R {0:F1}' -f ($seal / 2)),
    ('Pipe inner radius (reference): R {0:F1}' -f ($pipe / 2)),
    ('PETG skirt outer radius: R {0:F1}' -f $outer),
    ('Pocket back radius: R {0:F1}' -f $pocket),
    ('TPU insert inner radius: R {0:F1}' -f $insert),
    ('PETG skirt bore radius: R {0:F1}' -f $inner),
    ('Seal bead profile radius: R {0:F3}' -f $bead)
)
for ($i = 0; $i -lt $items.Count; $i++) {
    $column = [int]($i -ge 4)
    $row = $i % 4
    $g.DrawString($items[$i], $font, $brush, (70 + $column * 750), (1125 + $row * 47))
}
$g.DrawString('The bead profile radius is measured from the bead center, not from the cap axis.', $small, [System.Drawing.Brushes]::DimGray, 70, 1345)
$g.DrawString('Radii are nominal CAD values; the XZ section above shows the corresponding diameters.', $small, [System.Drawing.Brushes]::DimGray, 70, 1380)
$source.Dispose()
$bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bitmap.Dispose()
Write-Output "Wrote $OutputPath"
