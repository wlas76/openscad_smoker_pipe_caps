# Render a dimensioned vertical XZ section of the current cap parameters.
# The generated PNG is a documentation preview, not a replacement for a final CLI render.

param(
    [string]$OutputPath = "$PSScriptRoot\smoker_pipe_cap_vertical_section.png"
)

Add-Type -AssemblyName System.Drawing

$width = 1600
$height = 1050
$bitmap = [System.Drawing.Bitmap]::new($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$background = [System.Drawing.Color]::White
$ink = [System.Drawing.Color]::FromArgb(35, 38, 42)
$muted = [System.Drawing.Color]::FromArgb(100, 108, 118)
$petg = [System.Drawing.Color]::FromArgb(190, 198, 208)
$petgEdge = [System.Drawing.Color]::FromArgb(75, 84, 95)
$tpu = [System.Drawing.Color]::FromArgb(35, 38, 42)
$tpuCore = [System.Drawing.Color]::FromArgb(35, 38, 42)
$tpuEdge = [System.Drawing.Color]::FromArgb(10, 12, 14)
$pipe = [System.Drawing.Color]::FromArgb(90, 130, 170)
$dimension = [System.Drawing.Color]::FromArgb(45, 105, 150)

$graphics.Clear($background)

# Current smoker_pipe_cap.scad parameters, in millimeters.
$pipeInnerDiameter = 101.8
$capWall = 6.0
$flangeDiameter = 113.8
$flangeThickness = 5.0
$edgeChamfer = 0.8
$skirtLength = 32.0
$skirtOuterDiameter = 101.0
$skirtInnerDiameter = 89.0
$sealOuterDiameter = 102.6
$sealBeamHeight = 6.0
$pocketInnerRadius = 48.5
$pocketOuterRadius = 50.7
$pocketHeight = 6.4
$sealBeamInnerRadius = 48.3
$sealBeamOuterRadius = 50.5
$sealBeadSagitta = $sealOuterDiameter / 2 - $sealBeamOuterRadius
$sealBeadRadius = ([Math]::Pow($sealBeamHeight / 2, 2) + [Math]::Pow($sealBeadSagitta, 2)) / (2 * $sealBeadSagitta)
$sealBeadCenterRadius = $sealOuterDiameter / 2 - $sealBeadRadius
$sealUpperZ = 16.0
$sealLowerZ = 30.0
$ribCenterHeight = 3.0
$ribWallHeight = 14.0

# Drawing transform: x is radial distance, z is vertical height.
$scale = 8.0
$originX = 790.0
$originY = 870.0
function X([double]$value) { return $script:originX + $value * $script:scale }
function Y([double]$value) { return $script:originY - $value * $script:scale }
function P([double]$x, [double]$z) { return [System.Drawing.PointF]::new((X $x), (Y $z)) }

$fontTitle = [System.Drawing.Font]::new('Arial', 24, [System.Drawing.FontStyle]::Bold)
$fontLabel = [System.Drawing.Font]::new('Arial', 15, [System.Drawing.FontStyle]::Regular)
$fontSmall = [System.Drawing.Font]::new('Arial', 12, [System.Drawing.FontStyle]::Regular)
$fontSmallBold = [System.Drawing.Font]::new('Arial', 12, [System.Drawing.FontStyle]::Bold)
$fontDimension = [System.Drawing.Font]::new('Arial', 13, [System.Drawing.FontStyle]::Bold)
$penAxis = [System.Drawing.Pen]::new($muted, 1.2)
$penEdge = [System.Drawing.Pen]::new($petgEdge, 2.0)
$penPipe = [System.Drawing.Pen]::new($pipe, 1.8)
$penDimension = [System.Drawing.Pen]::new($dimension, 1.4)
$penDimensionDash = [System.Drawing.Pen]::new($dimension, 1.2)
$penDimensionDash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$brushInk = [System.Drawing.SolidBrush]::new($ink)
$brushMuted = [System.Drawing.SolidBrush]::new($muted)
$brushBackground = [System.Drawing.SolidBrush]::new($background)
$brushPetg = [System.Drawing.SolidBrush]::new($petg)
$brushTpu = [System.Drawing.SolidBrush]::new($tpu)
$brushTpuCore = [System.Drawing.SolidBrush]::new($tpuCore)

$graphics.DrawString('Smoker pipe cap - vertical XZ section', $fontTitle, $brushInk, 70, 38)
$graphics.DrawString('Section through the center axis; dimensions in mm', $fontLabel, $brushMuted, 72, 78)

# Pipe inner wall reference. It is intentionally not a printable body.
$pipeTop = 36.0
$pipeBottom = 2.0
$graphics.DrawLine($penPipe, (P (-$pipeInnerDiameter / 2) $pipeBottom), (P (-$pipeInnerDiameter / 2) $pipeTop))
$graphics.DrawLine($penPipe, (P ($pipeInnerDiameter / 2) $pipeBottom), (P ($pipeInnerDiameter / 2) $pipeTop))

# PETG body profile, rendered as left and right cut walls plus the flange.
$flangeLeft = X (-$flangeDiameter / 2)
$flangeTop = Y $flangeThickness
$flangeWidth = $flangeDiameter * $scale
$flangeHeight = $flangeThickness * $scale
$flangeR = $flangeDiameter / 2
$flangePoints = [System.Drawing.PointF[]]@(
    (P (-$flangeR + $edgeChamfer) 0), (P ($flangeR - $edgeChamfer) 0),
    (P $flangeR $edgeChamfer), (P $flangeR ($flangeThickness - $edgeChamfer)),
    (P ($flangeR - $edgeChamfer) $flangeThickness), (P (-$flangeR + $edgeChamfer) $flangeThickness),
    (P (-$flangeR) ($flangeThickness - $edgeChamfer)), (P (-$flangeR) $edgeChamfer)
)
$graphics.FillPolygon($brushPetg, $flangePoints)
$graphics.DrawPolygon($penEdge, $flangePoints)

$outerR = $skirtOuterDiameter / 2
$innerR = $skirtInnerDiameter / 2
$bodyTop = $flangeThickness + $skirtLength

function DrawBodySide([double]$side) {
    $xOuter = X ($side * $outerR)
    $xInner = X ($side * $innerR)
    $top = Y $bodyTop
    $bottom = Y $flangeThickness
    $width = [Math]::Abs($xOuter - $xInner)
    $left = [Math]::Min($xOuter, $xInner)
    $wallPoints = [System.Drawing.PointF[]]@(
        (P ($side * $innerR) $flangeThickness), (P ($side * $outerR) $flangeThickness),
        (P ($side * $outerR) ($bodyTop - $edgeChamfer)), (P ($side * ($outerR - $edgeChamfer)) $bodyTop),
        (P ($side * ($innerR + $edgeChamfer)) $bodyTop), (P ($side * $innerR) ($bodyTop - $edgeChamfer))
    )
    $graphics.FillPolygon($brushPetg, $wallPoints)
    $graphics.DrawLines($penEdge, [System.Drawing.PointF[]]$wallPoints[1..5])
    $graphics.DrawLine($penEdge, $wallPoints[5], $wallPoints[0])
}

DrawBodySide -side -1
DrawBodySide -side 1

# Section along the X axis passes through two opposing radial ribs.
foreach ($side in @(-1, 1)) {
    $ribOutline = @(
        (P 0 $flangeThickness),
        (P ($side * $innerR) $flangeThickness),
        (P ($side * $innerR) ($flangeThickness + $ribWallHeight))
    )
    for ($i = 31; $i -ge 0; $i--) {
        $fraction = $i / 32.0
        $ribOutline += (P ($side * $innerR * $fraction) ($flangeThickness + $ribCenterHeight + ($ribWallHeight - $ribCenterHeight) * $fraction * $fraction))
    }
    $ribPoints = [System.Drawing.PointF[]]$ribOutline
    $graphics.FillPolygon($brushPetg, $ribPoints)
    $graphics.DrawLines($penEdge, [System.Drawing.PointF[]]$ribPoints[2..($ribPoints.Length - 1)])
}

# Rectangular PETG pockets are open at the outer surface and retain a back wall.
foreach ($zCenter in @($sealUpperZ, $sealLowerZ)) {
    $z0 = $zCenter - $pocketHeight / 2
    $z1 = $zCenter + $pocketHeight / 2
    foreach ($side in @(-1, 1)) {
        $xInner = X ($side * $pocketInnerRadius)
        $xOuter = X ($side * $pocketOuterRadius)
        $left = [Math]::Min($xInner, $xOuter)
        $graphics.FillRectangle($brushBackground, $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
        $graphics.DrawRectangle([System.Drawing.Pen]::new($petgEdge, 1.4), $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
    }
}

# TPU rectangular Beam Interlock inserts occupy the pockets.
foreach ($zCenter in @($sealUpperZ, $sealLowerZ)) {
    foreach ($side in @(-1, 1)) {
        $z0 = $zCenter - $sealBeamHeight / 2
        $z1 = $zCenter + $sealBeamHeight / 2
        $xInner = X ($side * $sealBeamInnerRadius)
        $xOuter = X ($side * $sealBeamOuterRadius)
        $left = [Math]::Min($xInner, $xOuter)
        $graphics.FillRectangle($brushTpu, $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
        $graphics.DrawRectangle([System.Drawing.Pen]::new($tpuEdge, 1.2), $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
    }
}

# The exposed TPU bead is spherical in this section. Revolving this circle
# around the cap axis creates the continuous annular sealing bead.
foreach ($zCenter in @($sealUpperZ, $sealLowerZ)) {
    foreach ($side in @(-1, 1)) {
        $cx = X ($side * $sealBeadCenterRadius)
        $cy = Y $zCenter
        $diameter = 2 * $sealBeadRadius * $scale
        # Show only the exposed spherical crown, matching the SCAD intersection.
        $drawingState = $graphics.Save()
        $clipLeft = if ($side -lt 0) { X (-$sealOuterDiameter / 2 - 1) } else { X ($sealBeamOuterRadius - 0.02) }
        $clipRight = if ($side -lt 0) { X (-$sealBeamOuterRadius + 0.02) } else { X ($sealOuterDiameter / 2 + 1) }
        $graphics.SetClip([System.Drawing.RectangleF]::new($clipLeft, $cy - $sealBeamHeight * $scale / 2, $clipRight - $clipLeft, $sealBeamHeight * $scale))
        $graphics.FillEllipse($brushTpu, $cx - $diameter / 2, $cy - $diameter / 2, $diameter, $diameter)
        $graphics.DrawEllipse([System.Drawing.Pen]::new($tpuEdge, 1.5), $cx - $diameter / 2, $cy - $diameter / 2, $diameter, $diameter)
        $graphics.Restore($drawingState)
    }
}

# Draw the embedded TPU cores on top of the section so the material transition
# remains visible in this explanatory cutaway.
foreach ($zCenter in @($sealUpperZ, $sealLowerZ)) {
    foreach ($side in @(-1, 1)) {
        $z0 = $zCenter - $sealBeamHeight / 2
        $z1 = $zCenter + $sealBeamHeight / 2
        $xInner = X ($side * $sealBeamInnerRadius)
        $xOuter = X ($side * $sealBeamOuterRadius)
        $left = [Math]::Min($xInner, $xOuter)
        $graphics.FillRectangle($brushTpuCore, $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
        $graphics.DrawRectangle([System.Drawing.Pen]::new($tpuEdge, 1.2), $left, (Y $z1), [Math]::Abs($xOuter - $xInner), ($z1 - $z0) * $scale)
    }
}

# Center axis.
$graphics.DrawLine($penAxis, (P 0 -3), (P 0 39))
$graphics.DrawString('center axis', $fontSmall, $brushMuted, (X 0) + 8, (Y 37))

function HorizontalArrowHead([double]$x, [double]$z, [double]$direction) {
    $size = 5.0
    $graphics.DrawLine($penDimension, (P $x $z), (P ($x + $direction * $size) ($z + 1.5)))
    $graphics.DrawLine($penDimension, (P $x $z), (P ($x + $direction * $size) ($z - 1.5)))
}

function VerticalArrowHead([double]$x, [double]$z, [double]$direction) {
    $size = 1.5
    $graphics.DrawLine($penDimension, (P $x $z), (P ($x - $size) ($z + $direction * 5.0)))
    $graphics.DrawLine($penDimension, (P $x $z), (P ($x + $size) ($z + $direction * 5.0)))
}

function HorizontalDimension([double]$x1, [double]$x2, [double]$z, [string]$label, [double]$referenceZ) {
    $graphics.DrawLine($penDimensionDash, (P $x1 $referenceZ), (P $x1 ($z + 1)))
    $graphics.DrawLine($penDimensionDash, (P $x2 $referenceZ), (P $x2 ($z + 1)))
    $graphics.DrawLine($penDimension, (P $x1 $z), (P $x2 $z))
    HorizontalArrowHead $x1 $z 1
    HorizontalArrowHead $x2 $z -1
    $middle = ((X $x1) + (X $x2)) / 2
    $size = $graphics.MeasureString($label, $fontDimension)
    $graphics.FillRectangle($brushInk, $middle - $size.Width / 2 - 4, (Y $z) - $size.Height - 3, $size.Width + 8, $size.Height + 4)
    $graphics.DrawString($label, $fontDimension, [System.Drawing.Brushes]::White, $middle - $size.Width / 2, (Y $z) - $size.Height - 1)
}

function VerticalDimension([double]$z1, [double]$z2, [double]$x, [string]$label) {
    $graphics.DrawLine($penDimension, (P $x $z1), (P $x $z2))
    VerticalArrowHead $x $z1 1
    VerticalArrowHead $x $z2 -1
    $middle = ((Y $z1) + (Y $z2)) / 2
    $graphics.DrawString($label, $fontDimension, $brushDimension, (X $x) + 8, $middle - 9)
}

$brushDimension = [System.Drawing.SolidBrush]::new($dimension)

# Dimensions and callouts.
HorizontalDimension (-$skirtInnerDiameter / 2) ($skirtInnerDiameter / 2) 40 'Dia 89.0 mm - skirt bore' $bodyTop
HorizontalDimension (-$sealBeamInnerRadius) $sealBeamInnerRadius 45 'Dia 96.6 mm - TPU insert inner' ($sealLowerZ + $sealBeamHeight / 2)
HorizontalDimension (-$pocketInnerRadius) $pocketInnerRadius 50 'Dia 97.0 mm - pocket back' ($sealLowerZ + $pocketHeight / 2)
HorizontalDimension (-$skirtOuterDiameter / 2) ($skirtOuterDiameter / 2) 55 'Dia 101.0 mm - PETG skirt outer' $bodyTop
HorizontalDimension (-$pipeInnerDiameter / 2) ($pipeInnerDiameter / 2) 60 'Dia 101.8 mm - pipe inner (reference)' $pipeTop
HorizontalDimension (-$sealOuterDiameter / 2) ($sealOuterDiameter / 2) 65 'Dia 102.6 mm - TPU seal outer' $sealLowerZ
HorizontalDimension (-$flangeDiameter / 2) ($flangeDiameter / 2) -8 'Dia 113.8 mm - flange outer' $flangeThickness
VerticalDimension $flangeThickness $bodyTop -70 '32 mm skirt'
$graphics.DrawString('PETG body', $fontSmallBold, $brushInk, (X 51), (Y 17))
$graphics.DrawString('6 mm wall', $fontSmall, $brushInk, (X 51), (Y 14.5))
$graphics.DrawString('TPU seals', $fontSmallBold, $brushInk, (X 52), (Y 27))
$graphics.DrawString('6 mm high / 2 mm deep insert', $fontSmall, $brushInk, (X 52), (Y 24.5))
$graphics.DrawString('Pipe inner wall reference', $fontSmall, $brushMuted, (X 51), (Y 35))

# Legend.
$legendX = 70
$legendY = 930
$graphics.FillRectangle($brushPetg, $legendX, $legendY, 24, 18)
$graphics.DrawRectangle($penEdge, $legendX, $legendY, 24, 18)
$graphics.DrawString('PETG cap body', $fontSmall, $brushInk, $legendX + 34, $legendY - 1)
$graphics.FillEllipse($brushTpu, $legendX + 205, $legendY, 24, 18)
$graphics.DrawEllipse([System.Drawing.Pen]::new($tpuEdge, 1.2), $legendX + 205, $legendY, 24, 18)
$graphics.DrawString('TPU seals', $fontSmall, $brushInk, $legendX + 239, $legendY - 1)
$graphics.DrawLine($penPipe, $legendX + 390, $legendY + 9, $legendX + 414, $legendY + 9)
$graphics.DrawString('pipe ID reference', $fontSmall, $brushInk, $legendX + 424, $legendY - 1)

$graphics.DrawString('Design reference only - verify fit with a printed coupon.', $fontSmall, $brushMuted, 70, 990)

$bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bitmap.Dispose()

Write-Output "Wrote $OutputPath"
