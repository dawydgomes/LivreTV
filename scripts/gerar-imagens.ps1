# Gera os ícones, splash e elementos visuais do LivreTV em images/.
# Uso: powershell -ExecutionPolicy Bypass -File scripts\gerar-imagens.ps1
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'images'
New-Item -ItemType Directory -Force $out | Out-Null

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }
$bg = C '#0B0F14'
$accent = C '#5B8CFF'
$accent2 = C '#8B5CF6'
$white = [System.Drawing.Color]::White

function New-Canvas([int]$w, [int]$h) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.InterpolationMode = 'HighQualityBicubic'
    @{ Bmp = $bmp; G = $g }
}

function Save-Canvas($c, [string]$name) {
    $c.G.Dispose()
    $c.Bmp.Save((Join-Path $out $name), [System.Drawing.Imaging.ImageFormat]::Png)
    $c.Bmp.Dispose()
}

function New-RoundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    $p
}

# Televisor com botão de play no centro
function Draw-TvGlyph($g, [float]$cx, [float]$cy, [float]$w, $color, [float]$stroke) {
    $h = $w * 0.64
    $x = $cx - $w / 2
    $y = $cy - $h / 2
    $pen = [System.Drawing.Pen]::new($color, $stroke)
    $pen.LineJoin = 'Round'
    $pen.StartCap = 'Round'
    $pen.EndCap = 'Round'
    $g.DrawPath($pen, (New-RoundedPath $x $y $w $h ($w * 0.12)))
    $g.DrawLine($pen, $cx - $w * 0.2, $y - $w * 0.16, $cx, $y - $stroke)
    $g.DrawLine($pen, $cx + $w * 0.2, $y - $w * 0.16, $cx, $y - $stroke)
    $t = $w * 0.13
    $tri = [System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new($cx - $t * 0.8, $cy - $t),
        [System.Drawing.PointF]::new($cx - $t * 0.8, $cy + $t),
        [System.Drawing.PointF]::new($cx + $t * 1.1, $cy)
    )
    $g.FillPolygon([System.Drawing.SolidBrush]::new($color), $tri)
}

function Draw-Text($g, [string]$text, [float]$size, [string]$style, $color, [float]$cx, [float]$cy) {
    $font = [System.Drawing.Font]::new('Segoe UI', $size, [System.Drawing.FontStyle]$style, [System.Drawing.GraphicsUnit]::Pixel)
    $fmt = [System.Drawing.StringFormat]::new()
    $fmt.Alignment = 'Center'
    $fmt.LineAlignment = 'Center'
    $g.DrawString($text, $font, [System.Drawing.SolidBrush]::new($color), [System.Drawing.PointF]::new($cx, $cy), $fmt)
}

# Ícone do app (aparece na tela inicial do Roku)
function Make-Icon([int]$w, [int]$h, [string]$name) {
    $c = New-Canvas $w $h
    $grad = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.Point]::new(0, 0), [System.Drawing.Point]::new($w, $h), $accent, $accent2)
    $c.G.FillRectangle($grad, 0, 0, $w, $h)
    Draw-TvGlyph $c.G ($w / 2) ($h * 0.40) ($h * 0.36) $white ($h * 0.03)
    Draw-Text $c.G 'LivreTV' ($h * 0.17) 'Bold' $white ($w / 2) ($h * 0.78)
    Save-Canvas $c $name
}

function Make-Splash([int]$w, [int]$h, [string]$name) {
    $c = New-Canvas $w $h
    $c.G.Clear($bg)
    Draw-TvGlyph $c.G ($w / 2) ($h * 0.40) ($h * 0.20) $accent ($h * 0.012)
    Draw-Text $c.G 'LivreTV' ($h * 0.09) 'Bold' $white ($w / 2) ($h * 0.60)
    Draw-Text $c.G 'IPTV livre e gratuito' ($h * 0.03) 'Regular' (C '#6B7888') ($w / 2) ($h * 0.68)
    Save-Canvas $c $name
}

# 9-patch: borda de 1px com pixels pretos marcando a área que estica
function Make-NinePatch([string]$name, $color, [int]$size, [int]$radius, [float]$stroke) {
    $c = New-Canvas ($size + 2) ($size + 2)
    $c.G.SetClip([System.Drawing.RectangleF]::new(1, 1, $size, $size))
    if ($stroke -gt 0) {
        $half = $stroke / 2
        $path = New-RoundedPath (1 + $half) (1 + $half) ($size - $stroke) ($size - $stroke) ($radius - $half)
        $c.G.DrawPath([System.Drawing.Pen]::new($color, $stroke), $path)
    } else {
        $c.G.FillPath([System.Drawing.SolidBrush]::new($color), (New-RoundedPath 1 1 $size $size $radius))
    }
    $c.G.Dispose()
    $black = [System.Drawing.Color]::FromArgb(255, 0, 0, 0)
    for ($i = $radius + 1; $i -le $size - $radius; $i++) {
        $c.Bmp.SetPixel($i, 0, $black)
        $c.Bmp.SetPixel(0, $i, $black)
    }
    $c.Bmp.Save((Join-Path $out $name), [System.Drawing.Imaging.ImageFormat]::Png)
    $c.Bmp.Dispose()
}

Make-Icon 290 218 'icon_focus_hd.png'
Make-Icon 246 140 'icon_focus_sd.png'
Make-Splash 1920 1080 'splash_fhd.png'
Make-Splash 1280 720 'splash_hd.png'

Make-NinePatch 'round.9.png' $white 48 14 0
Make-NinePatch 'ring.9.png' $white 48 14 4
Make-NinePatch 'btn_focus.9.png' $accent 48 14 0
Make-NinePatch 'btn_idle.9.png' (C '#19212C') 48 14 0

# Logo genérica para canais sem imagem
$c = New-Canvas 220 140
Draw-TvGlyph $c.G 110 76 92 (C '#3A4553') 6
Save-Canvas $c 'tv.png'

# Spinner de carregamento
$c = New-Canvas 96 96
$pen = [System.Drawing.Pen]::new($accent, 9)
$pen.StartCap = 'Round'
$pen.EndCap = 'Round'
$c.G.DrawArc($pen, 8, 8, 80, 80, 0, 280)
Save-Canvas $c 'spinner.png'

# Estrela de favorito
$c = New-Canvas 40 40
$pts = for ($i = 0; $i -lt 10; $i++) {
    $r = if ($i % 2 -eq 0) { 19 } else { 8 }
    $a = [Math]::PI * (-90 + $i * 36) / 180
    [System.Drawing.PointF]::new(20 + $r * [Math]::Cos($a), 21 + $r * [Math]::Sin($a))
}
$c.G.FillPolygon([System.Drawing.SolidBrush]::new((C '#FFC940')), [System.Drawing.PointF[]]$pts)
Save-Canvas $c 'star.png'

Write-Host "Imagens geradas em $out"
