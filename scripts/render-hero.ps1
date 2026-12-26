$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$outputPath = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets/profile-hero.png'

function Get-HexColor([string]$hex, [int]$alpha = 255) {
    $color = [System.Drawing.ColorTranslator]::FromHtml($hex)
    return [System.Drawing.Color]::FromArgb($alpha, $color.R, $color.G, $color.B)
}
function Get-Point([float]$x, [float]$y) { return [System.Drawing.PointF]::new($x, $y) }
function Draw-Label($graphics, [string]$label, [string]$family, [float]$size, [string]$color, [float]$x, [float]$y, [bool]$bold = $false) {
    $style = [System.Drawing.FontStyle]::Regular
    if ($bold) { $style = [System.Drawing.FontStyle]::Bold }
    $font = [System.Drawing.Font]::new($family, $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
    $brush = [System.Drawing.SolidBrush]::new((Get-HexColor $color))
    try { $graphics.DrawString($label, $font, $brush, $x, $y) } finally { $font.Dispose(); $brush.Dispose() }
}
function Draw-Polygon($graphics, [System.Drawing.PointF[]]$points, [string]$fill, [string]$stroke, [float]$width) {
    $brush = [System.Drawing.SolidBrush]::new((Get-HexColor $fill))
    $pen = [System.Drawing.Pen]::new((Get-HexColor $stroke), $width)
    try { $graphics.FillPolygon($brush, $points); $graphics.DrawPolygon($pen, $points) } finally { $brush.Dispose(); $pen.Dispose() }
}
function Get-SurfacePoint([float]$u, [float]$v, [float]$top) {
    return Get-Point (746 + 164 * $u + 164 * $v) ($top - 76 * $u + 76 * $v)
}

$scale = 2
$bitmap = [System.Drawing.Bitmap]::new((1200 * $scale), (360 * $scale))
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.ScaleTransform($scale, $scale)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    [System.Drawing.Rectangle]::new(0,0,1200,360), (Get-HexColor '#071510'), (Get-HexColor '#163B29'), 15.0)
$g.FillRectangle($background, 0, 0, 1200, 360)
$background.Dispose()

$grid = [System.Drawing.Pen]::new((Get-HexColor '#6FC894' 22), 0.7)
for ($x = 0; $x -le 1200; $x += 32) { $g.DrawLine($grid, $x, 0, $x, 360) }
for ($y = 0; $y -le 360; $y += 32) { $g.DrawLine($grid, 0, $y, 1200, $y) }
$grid.Dispose()
$rule = [System.Drawing.Pen]::new((Get-HexColor '#5D9D73' 125), 1)
$g.DrawLine($rule, 58, 59, 682, 59)
$g.DrawLine($rule, 58, 302, 682, 302)
$rule.Dispose()
$bar = [System.Drawing.SolidBrush]::new((Get-HexColor '#7AF2AA'))
$g.FillRectangle($bar, 58, 35, 7, 13)
$bar.Dispose()
Draw-Label $g 'MERTOMEREZER  /  DEVELOPER PROFILE' 'Consolas' 16 '#94C5A5' 77 31
Draw-Label $g 'Mert Ömer Ezer' 'Segoe UI' 64 '#E6FFF0' 53 87 $true
Draw-Label $g 'Backend Developer in Progress' 'Segoe UI' 27 '#7AF2AA' 58 175
Draw-Label $g 'Computer Engineering Student' 'Segoe UI' 20 '#A7C8B2' 58 220
Draw-Label $g 'JAVA     /     SPRING BOOT     /     PYTHON' 'Consolas' 16 '#94C5A5' 58 317

# Draw the layers from the bottom up.
foreach ($top in @(207, 170, 133, 96)) {
    $left = Get-SurfacePoint 0 0 $top
    $back = Get-SurfacePoint 1 0 $top
    $right = Get-SurfacePoint 1 1 $top
    $front = Get-SurfacePoint 0 1 $top
    $leftDown = Get-Point $left.X ($left.Y + 13)
    $rightDown = Get-Point $right.X ($right.Y + 13)
    $frontDown = Get-Point $front.X ($front.Y + 13)
    Draw-Polygon $g @($left,$front,$frontDown,$leftDown) '#173F2A' '#3C8856' 1.2
    Draw-Polygon $g @($front,$right,$rightDown,$frontDown) '#102E20' '#3C8856' 1.2
    Draw-Polygon $g @($left,$back,$right,$front) '#16452D' '#71E99F' 1.5
    $trace = [System.Drawing.Pen]::new((Get-HexColor '#71E99F' 105), 0.8)
    for ($i = 1; $i -lt 10; $i++) {
        $fraction = $i / 10.0
        $a = Get-SurfacePoint $fraction 0 $top
        $b = Get-SurfacePoint $fraction 1 $top
        $c = Get-SurfacePoint 0 $fraction $top
        $d = Get-SurfacePoint 1 $fraction $top
        $g.DrawLine($trace, $a, $b)
        $g.DrawLine($trace, $c, $d)
    }
    $trace.Dispose()
}

$bright = [System.Drawing.SolidBrush]::new((Get-HexColor '#A4FFC3'))
foreach ($uv in @(@(0.2,0.2),@(0.4,0.4),@(0.6,0.4),@(0.6,0.7),@(0.8,0.7))) {
    $point = Get-SurfacePoint $uv[0] $uv[1] 96
    $g.FillEllipse($bright, ($point.X - 2.5), ($point.Y - 2.5), 5, 5)
}
$bright.Dispose()
$border = [System.Drawing.Pen]::new((Get-HexColor '#37684A'), 1)
$g.DrawRectangle($border, 0.5, 0.5, 1199, 359)
$border.Dispose()
$g.Dispose()
$bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()
