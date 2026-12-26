$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$assetPath = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets'
New-Item -ItemType Directory -Path $assetPath -Force | Out-Null

function Get-ColorBrush([string]$hex) {
    return [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($hex))
}
function Write-CanvasText($graphics, [string]$value, [string]$fontName, [float]$size, [string]$color, [float]$x, [float]$y, [bool]$bold = $false) {
    $style = [System.Drawing.FontStyle]::Regular
    if ($bold) { $style = [System.Drawing.FontStyle]::Bold }
    $font = [System.Drawing.Font]::new($fontName, $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
    $brush = Get-ColorBrush $color
    try { $graphics.DrawString($value, $font, $brush, $x, $y) } finally { $font.Dispose(); $brush.Dispose() }
}
function New-Canvas([int]$width, [int]$height) {
    $bitmap = [System.Drawing.Bitmap]::new($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    return @($bitmap, $graphics)
}
function Save-Canvas($bitmap, $graphics, [string]$name) {
    $graphics.Dispose()
    try { $bitmap.Save((Join-Path $assetPath $name), [System.Drawing.Imaging.ImageFormat]::Png) } finally { $bitmap.Dispose() }
}

$canvas = New-Canvas 1000 300
$bitmap, $g = $canvas
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#0A1910'))
$grid = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#143422'), 1)
for ($x = 0; $x -lt 1000; $x += 28) { $g.DrawLine($grid, $x, 0, $x, 300) }
for ($y = 0; $y -lt 300; $y += 28) { $g.DrawLine($grid, 0, $y, 1000, $y) }
$grid.Dispose()
$panel = Get-ColorBrush '#09170F'
$g.FillRectangle($panel, 25, 22, 600, 256)
$panel.Dispose()
$line = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#27563A'), 2)
$g.DrawRectangle($line, 25, 22, 600, 256)
$g.DrawLine($line, 25, 59, 625, 59)
$line.Dispose()
$accent = Get-ColorBrush '#72F1A4'
foreach ($x in @(43, 58, 73)) { $g.FillEllipse($accent, $x, 37, 8, 8) }
$accent.Dispose()
Write-CanvasText $g 'mert@github: ~' 'Consolas' 14 '#8CB99A' 98 31
Write-CanvasText $g '$ whoami' 'Consolas' 18 '#72F1A4' 46 76
Write-CanvasText $g 'Mert Ömer Ezer' 'Consolas' 43 '#D9FFE5' 44 110 $true
Write-CanvasText $g 'Backend Developer in Progress' 'Consolas' 20 '#72F1A4' 46 173
Write-CanvasText $g 'Java | Spring Boot | Python' 'Consolas' 15 '#8CB99A' 46 225
$wire = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#3E945C'), 2)
foreach ($y in @(130, 170, 210)) {
    $points = [System.Drawing.Point[]]@([System.Drawing.Point]::new(710,$y),[System.Drawing.Point]::new(820,($y-62)),[System.Drawing.Point]::new(931,$y),[System.Drawing.Point]::new(820,($y+62)),[System.Drawing.Point]::new(710,$y))
    $g.DrawLines($wire,$points)
}
$g.DrawLine($wire,710,130,710,210)
$g.DrawLine($wire,931,130,931,210)
$g.DrawLine($wire,820,192,820,272)
$wire.Dispose()
Save-Canvas $bitmap $g 'terminal-banner.png'

$canvas = New-Canvas 980 88
$bitmap, $g = $canvas
$g.Clear([System.Drawing.Color]::Transparent)
$names = @('Java','Spring Boot','Python','PostgreSQL','Postman','Git','GitHub')
$widths = @(100,155,115,155,125,85,105)
$x = 40
for ($i = 0; $i -lt $names.Count; $i++) {
    $fill = Get-ColorBrush '#10251A'
    $border = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#34784C'), 2)
    $g.FillRectangle($fill, $x, 12, $widths[$i], 62)
    $g.DrawRectangle($border, $x, 12, $widths[$i], 62)
    Write-CanvasText $g $names[$i] 'Consolas' 19 '#72F1A4' ($x+10) 30 $true
    $fill.Dispose(); $border.Dispose()
    $x += $widths[$i] + 10
}
Save-Canvas $bitmap $g 'tech-stack.png'

$stats = Get-Content -Raw -Encoding utf8 (Join-Path $assetPath 'profile-stats.json') | ConvertFrom-Json
$canvas = New-Canvas 600 230
$bitmap, $g = $canvas
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#10251A'))
Write-CanvasText $g 'GitHub overview' 'Consolas' 26 '#72F1A4' 22 16 $true
Write-CanvasText $g ("Public repositories: " + $stats.publicRepos) 'Consolas' 19 '#D9FFE5' 22 62
Write-CanvasText $g 'Repositories by primary language' 'Consolas' 16 '#8CB99A' 22 100
$y = 130
foreach ($language in $stats.languages) {
    Write-CanvasText $g ($language.name + '  ' + $language.count) 'Consolas' 18 '#72F1A4' 22 $y
    $y += 25
}
Write-CanvasText $g ('Snapshot ' + $stats.date) 'Consolas' 13 '#8CB99A' 420 201
Save-Canvas $bitmap $g 'github-overview.png'
