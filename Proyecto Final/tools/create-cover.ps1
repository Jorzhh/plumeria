Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'public\assets\earth_atmos_2048.jpg'
$outputPath = Join-Path $projectRoot 'itch\cover-630x500.png'
$width = 630
$height = 500

$bitmap = [System.Drawing.Bitmap]::new($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    [System.Drawing.Rectangle]::new(0, 0, $width, $height),
    [System.Drawing.Color]::FromArgb(7, 28, 23),
    [System.Drawing.Color]::FromArgb(12, 51, 46),
    90
)
$graphics.FillRectangle($background, 0, 0, $width, $height)

$earth = [System.Drawing.Image]::FromFile($sourcePath)
$graphics.DrawImage($earth, [System.Drawing.Rectangle]::new(0, 120, $width, 295))
$earth.Dispose()

$shade = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(165, 5, 22, 20))
$graphics.FillRectangle($shade, 0, 0, $width, 120)
$graphics.FillRectangle($shade, 0, 415, $width, 85)

$green = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(168, 240, 96))
$white = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(238, 246, 239))
$muted = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(184, 208, 193))
$dark = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(15, 55, 43))
$fontTop = [System.Drawing.Font]::new('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$fontTitle = [System.Drawing.Font]::new('Segoe UI', 25, [System.Drawing.FontStyle]::Bold)
$fontSub = [System.Drawing.Font]::new('Segoe UI', 12, [System.Drawing.FontStyle]::Regular)
$fontTag = [System.Drawing.Font]::new('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)

$graphics.DrawString('BIOLAB 3D  |  PROYECTO FINAL', $fontTop, $green, 28, 21)
$graphics.DrawString('Observatorio Global', $fontTitle, $white, 25, 43)
$graphics.DrawString('de Cultivos', $fontTitle, $white, 25, 76)

# Marcadores de ubicaciones de referencia sobre el mapa.
foreach ($point in @(@(181, 251), @(259, 279), @(315, 300), @(420, 267), @(490, 317))) {
    $x = [int]$point[0]
    $y = [int]$point[1]
    $graphics.FillEllipse($dark, $x - 8, $y - 8, 19, 19)
    $graphics.FillEllipse($green, $x - 4, $y - 4, 11, 11)
}

$graphics.DrawString('CLIMA  |  SUELO  |  BIODIVERSIDAD', $fontTag, $green, 28, 432)
$graphics.DrawString('Explora mapas y simula escenarios de cultivo', $fontSub, $muted, 28, 456)

$fontTop.Dispose(); $fontTitle.Dispose(); $fontSub.Dispose(); $fontTag.Dispose()
$green.Dispose(); $white.Dispose(); $muted.Dispose(); $dark.Dispose(); $shade.Dispose(); $background.Dispose()
$graphics.Dispose()
$bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()
Write-Output "Portada creada: $outputPath ($width x $height)"
